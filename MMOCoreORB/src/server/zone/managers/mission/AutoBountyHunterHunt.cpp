/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.
*/

#include "server/zone/managers/mission/AutoBountyHunterHunt.h"

#include "engine/core/Core.h"
#include "engine/log/Logger.h"
#include "server/zone/Zone.h"
#include "server/zone/managers/creature/CreatureManager.h"
#include "server/zone/managers/creature/CreatureTemplateManager.h"
#include "server/zone/managers/frs/FrsManager.h"
#include "server/zone/managers/mission/AutoBountyHunterObserver.h"
#include "server/zone/managers/visibility/VisibilityManager.h"
#include "server/zone/objects/building/BuildingObject.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/creature/ai/AiAgent.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "system/lang/Exception.h"
#include "system/lang/Long.h"
#include "system/lang/Math.h"
#include "system/lang/System.h"
#include "system/thread/Locker.h"
#include "system/thread/Mutex.h"
#include "system/thread/atomic/AtomicBoolean.h"
#include "system/util/Vector.h"
#include "system/util/VectorMap.h"
#include "templates/params/ObserverEventType.h"
#include "templates/params/creature/ObjectFlag.h"

/*
 * Hunters are sent after a player who is on the bounty terminal.
 * 224999 or less: Toro Calican, and only after 7 days on the list.
 * 225000-275000: IG-88 immediately. 270001-275000 has no named band, so it stays with IG-88.
 * 275001-300000: Bossk immediately.
 * 300001 or more: Dengar immediately.
 * The same hunter can be sent after the same player once per 48 hours.
 */

namespace {
const char* SCREENPLAY = "bh_auto_hunter";
const char* LISTED_KEY = "listed";
const uint64 LISTED_MS = 7ull * 24ull * 60ull * 60ull * 1000ull;
const uint64 COOLDOWN_MS = 48ull * 60ull * 60ull * 1000ull;
const int CHECK_DELAY_MS = 10000;
const int START_DELAY_MS = 60000;
const int SOON_DELAY_MS = 3000;
const int ATTACK_DELAY_MS = 20000;

enum HunterBand {
	BAND_DENGAR = 0,
	BAND_BOSSK,
	BAND_IG88,
	BAND_TORO
};

struct HunterInfo {
	const char* templateName;
	const char* cooldownKey;
	const char* displayName;
	int frsXp;
};

const HunterInfo HUNTERS[] = {
	{"bh_dengar", "dengar", "Dengar", 1500},
	{"bh_bossk", "bossk", "Bossk", 1100},
	{"bh_ig_88", "ig88", "IG-88", 750},
	{"bh_toro_calican", "toro", "Toro Calican", 500}
};

AtomicBoolean huntTaskStarted;
Mutex autoHuntCheckMutex;
Mutex autoHuntMutex;
VectorMap<uint64, uint64> autoHuntNpcIds;
VectorMap<uint64, ManagedReference<AutoBountyHunterObserver*> > autoHuntObservers;
VectorMap<uint64, uint64> autoHuntAttackAt;
bool autoHuntMapsReady = false;

Logger& huntLogger() {
	static Logger logger("AutoBountyHunterHunt");

	return logger;
}

void prepareHuntMaps() {
	if (autoHuntMapsReady)
		return;

	autoHuntNpcIds.setNoDuplicateInsertPlan();
	autoHuntNpcIds.setNullValue(0);
	autoHuntObservers.setNoDuplicateInsertPlan();
	autoHuntObservers.setNullValue(ManagedReference<AutoBountyHunterObserver*>());
	autoHuntAttackAt.setNoDuplicateInsertPlan();
	autoHuntAttackAt.setNullValue(0);
	autoHuntMapsReady = true;
}

int selectBand(int reward) {
	if (reward >= 300001)
		return BAND_DENGAR;

	if (reward >= 275001)
		return BAND_BOSSK;

	if (reward >= 225000)
		return BAND_IG88;

	return BAND_TORO;
}

bool isReachableHuntZone(Zone* zone) {
	if (zone == nullptr || zone->isSpaceZone())
		return false;

	const String& name = zone->getZoneName();

	return name != "dungeon1" && name != "tutorial";
}

bool cooldownReady(PlayerObject* ghost, const char* key, uint64 now) {
	String raw = ghost->getScreenPlayData(SCREENPLAY, key);

	if (raw.isEmpty())
		return true;

	uint64 last = UnsignedLong::valueOf(raw);

	if (last == 0 || last > now)
		return true;

	return now - last >= COOLDOWN_MS;
}

void stampListed(CreatureObject* player) {
	auto ghost = player->getPlayerObject();

	if (ghost == nullptr)
		return;

	Locker lock(ghost, player);

	if (ghost->getScreenPlayData(SCREENPLAY, LISTED_KEY).isEmpty())
		ghost->setScreenPlayData(SCREENPLAY, LISTED_KEY, String::valueOf(System::getMiliTime()));
}

uint64 readListed(PlayerObject* ghost) {
	String raw = ghost->getScreenPlayData(SCREENPLAY, LISTED_KEY);

	if (raw.isEmpty())
		return 0;

	return UnsignedLong::valueOf(raw);
}

void dropHuntObservers(CreatureObject* player, CreatureObject* hunter, AutoBountyHunterObserver* observer) {
	if (observer == nullptr)
		return;

	if (player != nullptr)
		player->dropObserver(ObserverEventType::PLAYERKILLED, observer);

	if (hunter != nullptr) {
		hunter->dropObserver(ObserverEventType::OBJECTDESTRUCTION, observer);
		hunter->dropObserver(ObserverEventType::CREATUREDESPAWNED, observer);
	}
}

void cancelActiveHunt(ZoneServer* server, uint64 targetId, uint64 expectedHunterId, bool despawn) {
	uint64 hunterId = 0;
	ManagedReference<AutoBountyHunterObserver*> observer = nullptr;

	{
		Locker guard(&autoHuntMutex);
		prepareHuntMaps();

		if (!autoHuntNpcIds.contains(targetId))
			return;

		hunterId = autoHuntNpcIds.get(targetId);

		if (expectedHunterId != 0 && hunterId != expectedHunterId)
			return;

		observer = autoHuntObservers.get(targetId);
		autoHuntNpcIds.drop(targetId);
		autoHuntObservers.drop(targetId);
		autoHuntAttackAt.drop(targetId);
	}

	if (server == nullptr)
		return;

	ManagedReference<CreatureObject*> player = server->getObject(targetId).castTo<CreatureObject*>();
	ManagedReference<CreatureObject*> hunter = nullptr;

	if (hunterId != 0)
		hunter = server->getObject(hunterId).castTo<CreatureObject*>();

	dropHuntObservers(player, hunter, observer);

	if (!despawn || hunter == nullptr || hunter->isDead() || hunter->getZone() == nullptr)
		return;

	Core::getTaskManager()->executeTask([hunter]() {
		Locker lock(hunter);

		if (!hunter->isDead() && hunter->getZone() != nullptr)
			hunter->destroyObjectFromWorld(true);
	}, "AutoBountyHunterDespawn");
}

void deleteListedAsync(ZoneServer* server, MissionManager* manager, uint64 targetId) {
	if (server == nullptr)
		return;

	ManagedReference<ZoneServer*> serverRef = server;
	ManagedReference<MissionManager*> managerRef = manager;

	Core::getTaskManager()->executeTask([serverRef, managerRef, targetId]() {
		if (managerRef != nullptr && managerRef->hasPlayerBountyTargetInList(targetId))
			return;

		ManagedReference<CreatureObject*> player = serverRef->getObject(targetId).castTo<CreatureObject*>();

		if (player == nullptr)
			return;

		Locker lock(player);
		auto ghost = player->getPlayerObject();

		if (ghost == nullptr)
			return;

		Locker ghostLock(ghost, player);
		ghost->deleteScreenPlayData(SCREENPLAY, LISTED_KEY);
	}, "AutoBountyHunterClearListed");
}

void refreshActiveHunts(ZoneServer* server) {
	Vector<uint64> targets;

	{
		Locker guard(&autoHuntMutex);
		prepareHuntMaps();

		for (int i = 0; i < autoHuntNpcIds.size(); ++i)
			targets.add(autoHuntNpcIds.elementAt(i).getKey());
	}

	for (int i = 0; i < targets.size(); ++i) {
		uint64 targetId = targets.get(i);
		uint64 hunterId = 0;
		uint64 attackAt = 0;

		{
			Locker guard(&autoHuntMutex);

			if (!autoHuntNpcIds.contains(targetId))
				continue;

			hunterId = autoHuntNpcIds.get(targetId);

			if (autoHuntAttackAt.contains(targetId))
				attackAt = autoHuntAttackAt.get(targetId);
		}

		if (hunterId == 0 || server == nullptr) {
			cancelActiveHunt(server, targetId, 0, false);
			continue;
		}

		ManagedReference<CreatureObject*> player = server->getObject(targetId).castTo<CreatureObject*>();
		ManagedReference<AiAgent*> hunter = server->getObject(hunterId).castTo<AiAgent*>();

		if (player == nullptr || hunter == nullptr) {
			cancelActiveHunt(server, targetId, hunterId, false);
			continue;
		}

		if (hunter->isDead() || hunter->getZone() == nullptr) {
			cancelActiveHunt(server, targetId, hunterId, false);
			continue;
		}

		Locker playerLock(player);
		auto ghost = player->getPlayerObject();

		if (ghost == nullptr || player->isDead())
			continue;

		if (!ghost->isOnline()) {
			playerLock.release();
			cancelActiveHunt(server, targetId, hunterId, true);
			continue;
		}

		Zone* zone = player->getZone();

		if (zone == nullptr)
			continue;

		if (!isReachableHuntZone(zone) || zone != hunter->getZone()) {
			playerLock.release();
			cancelActiveHunt(server, targetId, hunterId, true);
			continue;
		}

		Locker hunterLock(hunter, player);
		hunter->setHomeLocation(player->getWorldPositionX(), player->getWorldPositionZ(), player->getWorldPositionY(), nullptr);

		if (System::getMiliTime() >= attackAt && !player->isInNoCombatArea() && !hunter->hasDefender(player)) {
			hunter->addDefender(player);
			hunter->setDefender(player);
		}
	}
}

void beginHuntAttack(ZoneServer* server, uint64 targetId, uint64 hunterId) {
	if (server == nullptr)
		return;

	{
		Locker guard(&autoHuntMutex);
		prepareHuntMaps();

		if (!autoHuntNpcIds.contains(targetId) || autoHuntNpcIds.get(targetId) != hunterId)
			return;

		if (autoHuntAttackAt.contains(targetId) && System::getMiliTime() < autoHuntAttackAt.get(targetId))
			return;
	}

	ManagedReference<CreatureObject*> player = server->getObject(targetId).castTo<CreatureObject*>();
	ManagedReference<AiAgent*> hunter = server->getObject(hunterId).castTo<AiAgent*>();

	if (player == nullptr || hunter == nullptr || hunter->isDead() || hunter->getZone() == nullptr)
		return;

	Locker playerLock(player);

	if (player->isDead() || player->getZone() == nullptr || player->getZone() != hunter->getZone() || player->isInNoCombatArea())
		return;

	Locker hunterLock(hunter, player);

	if (!hunter->hasDefender(player)) {
		hunter->addDefender(player);
		hunter->setDefender(player);
	}
}

class AutoBountyHunterAttackTask : public Task {
	ManagedWeakReference<ZoneServer*> serverRef;
	uint64 targetId;
	uint64 hunterId;

public:
	AutoBountyHunterAttackTask(ZoneServer* server, uint64 target, uint64 hunter) {
		serverRef = server;
		targetId = target;
		hunterId = hunter;
		setCustomTaskQueue("slowQueue");
	}

	void run() {
		auto server = serverRef.get();

		if (server == nullptr || server->isServerShuttingDown())
			return;

		beginHuntAttack(server, targetId, hunterId);
	}
};

void dispatchHunter(MissionManager* manager, ZoneServer* server, CreatureObject* player, int band, int reward) {
	const HunterInfo& info = HUNTERS[band];
	Zone* zone = player->getZone();

	if (zone == nullptr || zone->getCreatureManager() == nullptr)
		return;

	uint32 crc = (uint32)String(info.templateName).hashCode();

	if (CreatureTemplateManager::instance()->getTemplate(crc) == nullptr) {
		huntLogger().error("Auto bounty hunter template missing: " + String(info.templateName));
		return;
	}

	float angle = Math::deg2rad((float)System::random(359));
	float distance = 40.f + (float)System::random(24);
	float x = player->getWorldPositionX() + (distance * Math::cos(angle));
	float y = player->getWorldPositionY() + (distance * Math::sin(angle));
	float z = zone->getHeight(x, y);

	ManagedReference<AiAgent*> hunter = nullptr;

	try {
		CreatureObject* spawned = zone->getCreatureManager()->spawnCreatureWithAi(crc, x, z, y, 0, false);

		if (spawned != nullptr && spawned->isAiAgent())
			hunter = spawned->asAiAgent();
	} catch (Exception& e) {
		huntLogger().error("Auto bounty hunter spawn failed: " + e.getMessage());
		return;
	}

	if (hunter == nullptr) {
		huntLogger().error("Auto bounty hunter spawn failed for " + String(info.templateName));
		return;
	}

	uint64 targetId = player->getObjectID();
	ManagedReference<AutoBountyHunterObserver*> observer = new AutoBountyHunterObserver(targetId, hunter->getObjectID());

	{
		Locker guard(&autoHuntMutex);
		prepareHuntMaps();
		autoHuntNpcIds.drop(targetId);
		autoHuntObservers.drop(targetId);
		autoHuntAttackAt.drop(targetId);
		autoHuntNpcIds.put(targetId, hunter->getObjectID());
		autoHuntObservers.put(targetId, observer);
		autoHuntAttackAt.put(targetId, System::getMiliTime() + ATTACK_DELAY_MS);
	}

	Locker playerLock(player);
	Locker hunterLock(hunter, player);

	auto ghost = player->getPlayerObject();

	if (ghost == nullptr || !ghost->isOnline() || player->isDead() || player->getZone() != zone) {
		playerLock.release();
		hunterLock.release();
		cancelActiveHunt(server, targetId, hunter->getObjectID(), true);
		return;
	}

	hunter->setDespawnOnNoPlayerInRange(false);
	hunter->setRespawnTimer(0);
	hunter->setHomeLocation(player->getWorldPositionX(), player->getWorldPositionZ(), player->getWorldPositionY(), nullptr);
	hunter->setPvpStatusBitmask(ObjectFlag::ATTACKABLE | ObjectFlag::ENEMY);
	player->registerObserver(ObserverEventType::PLAYERKILLED, observer);
	hunter->registerObserver(ObserverEventType::OBJECTDESTRUCTION, observer);
	hunter->registerObserver(ObserverEventType::CREATUREDESPAWNED, observer);

	{
		Locker ghostLock(ghost, player);
		ghost->setScreenPlayData(SCREENPLAY, info.cooldownKey, String::valueOf(System::getMiliTime()));
	}

	player->sendSystemMessage(String(info.displayName) + " has taken the bounty on your head.");
	playerLock.release();
	hunterLock.release();

	Reference<Task*> attackTask = new AutoBountyHunterAttackTask(server, targetId, hunter->getObjectID());
	attackTask->schedule(ATTACK_DELAY_MS);

	huntLogger().info("Auto bounty hunter " + String(info.displayName) + " dispatched after player " + String::valueOf(targetId) + " for " + String::valueOf(reward) + " credits.", true);
}

void considerTarget(MissionManager* manager, ZoneServer* server, uint64 targetId, uint64 now) {
	if (server == nullptr || manager == nullptr)
		return;

	{
		Locker guard(&autoHuntMutex);
		prepareHuntMaps();

		if (autoHuntNpcIds.contains(targetId))
			return;
	}

	if (!manager->isPlayerBountyOnline(targetId))
		return;

	int reward = manager->getPlayerBounty(targetId);
	ManagedReference<CreatureObject*> player = server->getObject(targetId).castTo<CreatureObject*>();

	if (player == nullptr)
		return;

	int band = -1;

	{
		Locker lock(player);
		auto ghost = player->getPlayerObject();

		if (ghost == nullptr || ghost->isPrivileged() || !ghost->isOnline() || player->isDead())
			return;

		stampListed(player);

		if (player->isInNoCombatArea())
			return;

		if (!isReachableHuntZone(player->getZone()))
			return;

		if (player->getParentID() != 0) {
			ManagedReference<BuildingObject*> building = cast<BuildingObject*>(player->getRootParent());

			if (building != nullptr && building->isPrivateStructure())
				return;
		}

		Locker ghostLock(ghost, player);

		if (ghost->getVisibility() < VisibilityManager::instance()->getTerminalVisThreshold())
			return;

		uint64 listedAt = readListed(ghost);
		bool listedLongEnough = listedAt > 0 && listedAt <= now && (now - listedAt) >= LISTED_MS;
		int selected = selectBand(reward);

		if (selected == BAND_TORO && !listedLongEnough)
			return;

		if (!cooldownReady(ghost, HUNTERS[selected].cooldownKey, now))
			return;

		band = selected;
	}

	if (band < 0)
		return;

	{
		Locker guard(&autoHuntMutex);

		if (autoHuntNpcIds.contains(targetId))
			return;
	}

	dispatchHunter(manager, server, player, band, reward);
}

int frsXpForHunter(ZoneServer* server, uint64 hunterId) {
	if (server == nullptr || hunterId == 0)
		return 0;

	ManagedReference<AiAgent*> hunter = server->getObject(hunterId).castTo<AiAgent*>();

	if (hunter == nullptr || hunter->getCreatureTemplate() == nullptr)
		return 0;

	const String& templateName = hunter->getCreatureTemplate()->getTemplateName();

	for (int i = 0; i < 4; ++i) {
		if (templateName == HUNTERS[i].templateName)
			return HUNTERS[i].frsXp;
	}

	return 0;
}

uint64 jediKillerId(ZoneServer* server, uint64 killerId) {
	if (server == nullptr || killerId == 0)
		return 0;

	ManagedReference<CreatureObject*> killer = server->getObject(killerId).castTo<CreatureObject*>();

	if (killer == nullptr)
		return 0;

	if (killer->isPet()) {
		ManagedReference<CreatureObject*> owner = killer->getLinkedCreature().get();

		if (owner != nullptr)
			killer = owner;
	}

	if (!killer->isPlayerCreature())
		return 0;

	auto ghost = killer->getPlayerObject();

	if (ghost == nullptr || !ghost->isJedi())
		return 0;

	return killer->getObjectID();
}

void awardHuntFrsXp(ZoneServer* server, uint64 playerId, int amount) {
	if (server == nullptr || amount <= 0)
		return;

	ManagedReference<CreatureObject*> player = server->getObject(playerId).castTo<CreatureObject*>();
	ManagedReference<FrsManager*> frsManager = server->getFrsManager();

	if (player == nullptr || frsManager == nullptr)
		return;

	Locker lock(player);
	auto ghost = player->getPlayerObject();

	if (ghost == nullptr || !ghost->isJedi())
		return;

	frsManager->adjustFrsExperience(player, amount, true);
}

bool killedByHunter(ZoneServer* server, uint64 targetId, uint64 hunterId, uint64 killerId) {
	if (killerId == hunterId)
		return true;

	if (killerId != targetId || server == nullptr)
		return false;

	ManagedReference<CreatureObject*> player = server->getObject(targetId).castTo<CreatureObject*>();
	ManagedReference<CreatureObject*> hunter = server->getObject(hunterId).castTo<CreatureObject*>();

	if (player == nullptr || hunter == nullptr || hunter->isDead())
		return false;

	if (player->getZone() == nullptr || player->getZone() != hunter->getZone())
		return false;

	return hunter->isInCombat() && player->getWorldPosition().distanceTo(hunter->getWorldPosition()) <= 80.f;
}
}

void AutoBountyHunterTask::run() {
	auto manager = managerRef.get();
	auto server = serverRef.get();

	if (manager == nullptr || server == nullptr || server->isServerShuttingDown())
		return;

	try {
		AutoBountyHunterHunt::run(manager, server);
	} catch (Exception& e) {
		huntLogger().error("Auto bounty hunter check failed: " + e.getMessage());
	}

	if (repeat && !server->isServerShuttingDown())
		reschedule(CHECK_DELAY_MS);
}

void AutoBountyHunterHunt::start(MissionManager* manager, ZoneServer* server) {
	if (manager == nullptr || server == nullptr)
		return;

	if (!huntTaskStarted.compareAndSet(false, true))
		return;

	Reference<Task*> task = new AutoBountyHunterTask(manager, server, true);
	task->schedule(START_DELAY_MS);
}

void AutoBountyHunterHunt::scheduleSoon(MissionManager* manager, ZoneServer* server) {
	if (manager == nullptr || server == nullptr)
		return;

	Reference<Task*> task = new AutoBountyHunterTask(manager, server, false);
	task->schedule(SOON_DELAY_MS);
}

void AutoBountyHunterHunt::stampListedAsync(ZoneServer* server, uint64 targetId) {
	if (server == nullptr)
		return;

	ManagedReference<ZoneServer*> serverRef = server;

	Core::getTaskManager()->executeTask([serverRef, targetId]() {
		ManagedReference<CreatureObject*> player = serverRef->getObject(targetId).castTo<CreatureObject*>();

		if (player == nullptr)
			return;

		Locker lock(player);
		auto ghost = player->getPlayerObject();

		if (ghost == nullptr || ghost->isPrivileged())
			return;

		stampListed(player);
	}, "AutoBountyHunterStamp");
}

void AutoBountyHunterHunt::onBountyRemoved(ZoneServer* server, MissionManager* manager, uint64 targetId) {
	cancelActiveHunt(server, targetId, 0, true);
	deleteListedAsync(server, manager, targetId);
}

void AutoBountyHunterHunt::run(MissionManager* manager, ZoneServer* server) {
	Locker checkLock(&autoHuntCheckMutex);

	if (server == nullptr || manager == nullptr || server->isServerShuttingDown())
		return;

	refreshActiveHunts(server);

	Vector<uint64> targets = manager->getPlayerBountyTargetIDs();
	uint64 now = System::getMiliTime();

	for (int i = 0; i < targets.size(); ++i)
		considerTarget(manager, server, targets.get(i), now);
}

void AutoBountyHunterHunt::handleEvent(MissionManager* manager, ZoneServer* server, uint64 targetId, uint64 hunterId, int eventType, uint64 killerId) {
	Locker checkLock(&autoHuntCheckMutex);

	if (eventType == ObserverEventType::PLAYERKILLED) {
		{
			Locker guard(&autoHuntMutex);
			prepareHuntMaps();

			if (!autoHuntNpcIds.contains(targetId) || autoHuntNpcIds.get(targetId) != hunterId)
				return;
		}

		if (!killedByHunter(server, targetId, hunterId, killerId))
			return;

		String hunterName = "A bounty hunter";

		if (server != nullptr) {
			ManagedReference<CreatureObject*> hunter = server->getObject(hunterId).castTo<CreatureObject*>();

			if (hunter != nullptr && !hunter->getDisplayedName().isEmpty())
				hunterName = hunter->getDisplayedName();
		}

		if (server != nullptr) {
			ManagedReference<CreatureObject*> player = server->getObject(targetId).castTo<CreatureObject*>();

			if (player != nullptr) {
				{
					Locker lock(player);
					auto ghost = player->getPlayerObject();

					if (ghost != nullptr) {
						Locker ghostLock(ghost, player);
						ghost->deleteScreenPlayData(SCREENPLAY, LISTED_KEY);
					}

					player->sendSystemMessage(hunterName + " has claimed the bounty on your head.");
				}

				VisibilityManager::instance()->clearVisibility(player);
			}
		}

		if (manager != nullptr) {
			huntLogger().info(hunterName + " claimed the bounty on player " + String::valueOf(targetId) + ".", true);
			manager->removePlayerFromBountyList(targetId);
		} else {
			cancelActiveHunt(server, targetId, hunterId, true);
		}

		return;
	}

	int frsXp = 0;
	uint64 jediId = 0;

	if (eventType == ObserverEventType::OBJECTDESTRUCTION) {
		jediId = jediKillerId(server, killerId);
		frsXp = frsXpForHunter(server, hunterId);
	}

	cancelActiveHunt(server, targetId, hunterId, false);
	checkLock.release();

	if (frsXp > 0 && jediId != 0)
		awardHuntFrsXp(server, jediId, frsXp);
}
