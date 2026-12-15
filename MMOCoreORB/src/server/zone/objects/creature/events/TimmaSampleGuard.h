/*
 * Timma's sample radial runs the owner's /sample loop. If something hits him
 * during that loop, stop the loop, let him draw his axe and kill it, then
 * walk back to the same spot and start the loop again.
 */

#ifndef TIMMASAMPLEGUARD_H_
#define TIMMASAMPLEGUARD_H_

#include "server/zone/managers/combat/CombatManager.h"
#include "server/zone/managers/resource/resourcespawner/SampleTask.h"
#include "server/zone/objects/creature/ai/AiAgent.h"
#include "server/zone/objects/creature/ai/CreatureTemplate.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/player/sessions/survey/SurveySession.h"
#include "server/zone/objects/player/sui/SuiWindowType.h"
#include "server/zone/objects/tangible/tool/SurveyTool.h"
#include "server/chat/ChatManager.h"
#include "server/zone/Zone.h"
#include "templates/params/creature/CreaturePosture.h"

class TimmaSampleGuard;

class TimmaSampleHitTask : public Task {
	ManagedReference<AiAgent*> pet;
	ManagedReference<TangibleObject*> attacker;

public:
	TimmaSampleHitTask(AiAgent* agent, TangibleObject* attackerObject) {
		pet = agent;
		attacker = attackerObject;
	}

	void run();
};

class TimmaSampleGuard : public Task {
public:
	static const char* taskName() {
		return "timmaSampleGuard";
	}

	static bool isTimma(AiAgent* pet) {
		if (pet == nullptr)
			return false;

		const CreatureTemplate* tmpl = pet->getCreatureTemplate();

		return tmpl != nullptr && tmpl->getTemplateName() == "companion_timma";
	}

	static void arm(CreatureObject* player, AiAgent* pet, const String& resName) {
		if (player == nullptr || pet == nullptr || player->getZone() == nullptr)
			return;

		if (player->getPendingTask(taskName()) != nullptr)
			player->removePendingTask(taskName());

		Reference<TimmaSampleGuard*> guard = new TimmaSampleGuard(player, pet, resName);
		player->addPendingTask(taskName(), guard, 2000);
	}

	// The owner stood up or closed the tool. Do not resume.
	static void noteUserCancelled(CreatureObject* player) {
		Reference<TimmaSampleGuard*> guard = getGuard(player);

		if (guard == nullptr || guard->interrupted)
			return;

		guard->drop(player);
	}

	static void abort(CreatureObject* player) {
		Reference<TimmaSampleGuard*> guard = getGuard(player);

		if (guard == nullptr)
			return;

		guard->drop(player);
	}

	// Called from damage. Schedules the interrupt so it does not cross-lock the owner inside inflictDamage.
	static void queueFromDamage(AiAgent* pet, TangibleObject* attacker) {
		if (!isTimma(pet) || attacker == nullptr || attacker == pet)
			return;

		Reference<Task*> task = new TimmaSampleHitTask(pet, attacker);
		task->schedule(100);
	}

	static void onAttacked(AiAgent* pet, TangibleObject* attacker) {
		if (!isTimma(pet) || attacker == nullptr || attacker == pet)
			return;

		if (pet->isDead() || pet->isIncapacitated())
			return;

		ManagedReference<CreatureObject*> player = pet->getLinkedCreature().get();

		if (player == nullptr)
			return;

		Locker locker(player);
		Locker clocker(pet, player);

		Reference<TimmaSampleGuard*> guard = getGuard(player);

		if (guard == nullptr || guard->handling)
			return;

		if (attacker->isCreatureObject()) {
			CreatureObject* attackerCreo = attacker->asCreatureObject();

			if (attackerCreo == player)
				return;

			if (attackerCreo->isPet()) {
				ManagedReference<CreatureObject*> attackerOwner = attackerCreo->getLinkedCreature().get();

				if (attackerOwner == player)
					return;
			}

			if (attackerCreo->isDead() || attackerCreo->isIncapacitated())
				return;
		}

		guard->handling = true;
		guard->beginInterrupt(player, pet, attacker);
		guard->handling = false;

		if (!guard->finished && !guard->isScheduled())
			guard->schedule(2000);
	}

	void run() {
		ManagedReference<CreatureObject*> player = owner.get();
		ManagedReference<AiAgent*> pet = companion.get();

		if (player == nullptr || pet == nullptr) {
			if (player != nullptr) {
				Locker locker(player);
				drop(player);
			}
			return;
		}

		Locker locker(player);
		Locker clocker(pet, player);

		if (handling) {
			if (!finished && !isScheduled())
				schedule(2000);

			return;
		}

		handling = true;

		if (!keepWatching(player, pet)) {
			handling = false;
			return;
		}

		if (!interrupted) {
			if (hasLivingThreat(pet) || pet->isInCombat()) {
				SceneObject* threat = firstThreat(pet);
				beginInterrupt(player, pet, threat);
			}
		} else if (hasLivingThreat(pet)) {
			prepareFight(pet, firstThreat(pet));
		} else {
			tryResume(player, pet);
		}

		handling = false;

		if (!finished && player->getPendingTask(taskName()) != nullptr)
			schedule(2000);
	}

private:
	ManagedReference<CreatureObject*> owner;
	ManagedReference<AiAgent*> companion;
	String resName;
	String zoneName;
	float spotX;
	float spotZ;
	float spotY;
	bool interrupted;
	bool toldReturn;
	bool finished;
	bool handling;
	int waitTicks;
	int resumeFails;

	TimmaSampleGuard(CreatureObject* player, AiAgent* pet, const String& resourceName) {
		owner = player;
		companion = pet;
		resName = resourceName;
		zoneName = player->getZone()->getZoneName();
		spotX = player->getPositionX();
		spotZ = player->getPositionZ();
		spotY = player->getPositionY();
		interrupted = false;
		toldReturn = false;
		finished = false;
		handling = false;
		waitTicks = 0;
		resumeFails = 0;
	}

	static Reference<TimmaSampleGuard*> getGuard(CreatureObject* player) {
		if (player == nullptr)
			return nullptr;

		return player->getPendingTask(taskName()).castTo<TimmaSampleGuard*>();
	}

	void drop(CreatureObject* player) {
		finished = true;
		cancel();

		if (player != nullptr && player->getPendingTask(taskName()) != nullptr)
			player->removePendingTask(taskName());
	}

	bool sampleStillRunning(CreatureObject* player) const {
		if (player->getPendingTask("sample") != nullptr || player->getPendingTask("sampleresults") != nullptr)
			return true;

		PlayerObject* ghost = player->getPlayerObject();

		if (ghost == nullptr)
			return false;

		return ghost->hasSuiBoxWindowType(SuiWindowType::SURVEY_TOOL_CONCENTRATED_MINIGAME)
				|| ghost->hasSuiBoxWindowType(SuiWindowType::SURVEY_TOOL_CONCENTRATED_MINIGAME2);
	}

	bool keepWatching(CreatureObject* player, AiAgent* pet) {
		if (pet->isDead() || pet->isIncapacitated()) {
			if (interrupted)
				player->sendSystemMessage("Timma is down. The sample stays stopped.");

			drop(player);
			return false;
		}

		if (pet->getZone() == nullptr || player->getZone() == nullptr) {
			drop(player);
			return false;
		}

		if (!interrupted && !sampleStillRunning(player) && !player->isKneeling()) {
			drop(player);
			return false;
		}

		return true;
	}

	void beginInterrupt(CreatureObject* player, AiAgent* pet, SceneObject* threat) {
		if (!interrupted) {
			interrupted = true;
			waitTicks = 0;
			resumeFails = 0;
			toldReturn = false;
			spotX = player->getPositionX();
			spotZ = player->getPositionZ();
			spotY = player->getPositionY();

			if (player->getZone() != nullptr)
				zoneName = player->getZone()->getZoneName();

			stopSample(player);
			say(pet, "They hit. I stop dirt. I hit back.");
			player->sendSystemMessage("Timma stops sampling to fight. He will come back to this spot and sample again.");
		}

		prepareFight(pet, threat);
	}

	void stopSample(CreatureObject* player) {
		Reference<SampleTask*> sampleTask = player->getPendingTask("sample").castTo<SampleTask*>();

		if (sampleTask != nullptr) {
			sampleTask->stopSampling();
			sampleTask->cancel();
			player->removePendingTask("sample");
		}

		// removePendingTask cancels the scheduled results task. Including SampleResultsTask.h
		// from here fails the build, because that header only forward-declares ResourceSpawner.
		if (player->getPendingTask("sampleresults") != nullptr)
			player->removePendingTask("sampleresults");

		PlayerObject* ghost = player->getPlayerObject();

		if (ghost != nullptr) {
			if (ghost->hasSuiBoxWindowType(SuiWindowType::SURVEY_TOOL_CONCENTRATED_MINIGAME))
				ghost->removeSuiBoxType(SuiWindowType::SURVEY_TOOL_CONCENTRATED_MINIGAME);

			if (ghost->hasSuiBoxWindowType(SuiWindowType::SURVEY_TOOL_CONCENTRATED_MINIGAME2))
				ghost->removeSuiBoxType(SuiWindowType::SURVEY_TOOL_CONCENTRATED_MINIGAME2);
		}

		ManagedReference<SurveySession*> session = player->getActiveSession(SessionFacadeType::SURVEY).castTo<SurveySession*>();

		if (session != nullptr)
			session->setCompanionSampleRateBonus(0);

		if (!player->isStanding())
			player->setPosture(CreaturePosture::UPRIGHT, true, true);
	}

	void prepareFight(AiAgent* pet, SceneObject* threat) {
		// Kneeling blocks his axe. Sampling leaves the owner crouched; Timma has to stand to swing.
		if (pet->isKneeling() || pet->isProne())
			pet->setPosture(CreaturePosture::UPRIGHT, true, true);

		pet->equipPrimaryWeapon();

		if (threat != nullptr && threat != firstThreat(pet)) {
			ManagedReference<CreatureObject*> player = owner.get();

			// Remember the owner so combat-end follow comes back to them, then chase this attacker.
			if (player != nullptr) {
				pet->setFollowObject(player);
				pet->storeFollowObject();
			}

			pet->setDefender(threat);
		}

		pet->activateRecovery();
	}

	void tryResume(CreatureObject* player, AiAgent* pet) {
		if (pet->isInCombat())
			CombatManager::instance()->attemptPeace(pet);

		if (++waitTicks > 90) {
			player->sendSystemMessage("Timma stopped waiting. Ask him to sample again.");
			returnToPlayer(player, pet);
			drop(player);
			return;
		}

		if (player->getZone() == nullptr || player->getZone()->getZoneName() != zoneName) {
			player->sendSystemMessage("Timma could not find the sample spot. Ask him to sample again.");
			returnToPlayer(player, pet);
			drop(player);
			return;
		}

		bool playerBack = nearSpot(player, 8.f);
		bool timmaBack = nearSpot(pet, 6.f) || (playerBack && pet->getDistanceTo(player) <= 4.f);

		if (!playerBack) {
			if (!toldReturn) {
				toldReturn = true;
				say(pet, "Come to the dirt. I wait.");
				player->sendSystemMessage("Timma is going back to the sample spot. Meet him there and he will sample again.");
			}

			if (!nearSpot(pet, 6.f) && (pet->getMovementState() != AiAgent::PATROLLING || pet->getPatrolPointSize() == 0))
				walkToSpot(pet);

			return;
		}

		if (player->isInCombat() || player->isDead() || player->isIncapacitated())
			return;

		if (!timmaBack) {
			pet->setFollowObject(player);
			pet->activateRecovery();
			return;
		}

		ManagedReference<SurveySession*> session = player->getActiveSession(SessionFacadeType::SURVEY).castTo<SurveySession*>();

		if (session == nullptr || session->getOpenSurveyTool() == nullptr) {
			player->sendSystemMessage("Timma won the fight. Open your survey tool and ask him to sample again.");
			returnToPlayer(player, pet);
			drop(player);
			return;
		}

		session->setActiveSurveyTool(session->getOpenSurveyTool().get());
		session->setCompanionSampleRateBonus(90);
		session->startSample(resName);

		bool started = player->getPendingTask("sample") != nullptr;
		PlayerObject* ghost = player->getPlayerObject();
		bool minigame = ghost != nullptr && (ghost->hasSuiBoxWindowType(SuiWindowType::SURVEY_TOOL_CONCENTRATED_MINIGAME)
				|| ghost->hasSuiBoxWindowType(SuiWindowType::SURVEY_TOOL_CONCENTRATED_MINIGAME2));

		if (!started && !minigame) {
			if (++resumeFails >= 8) {
				session->setCompanionSampleRateBonus(0);
				player->sendSystemMessage("Timma could not start the sample again. Ask him to sample.");
				returnToPlayer(player, pet);
				drop(player);
			}
			return;
		}

		interrupted = false;
		toldReturn = false;
		waitTicks = 0;
		resumeFails = 0;
		spotX = player->getPositionX();
		spotZ = player->getPositionZ();
		spotY = player->getPositionY();

		pet->setFollowObject(player);
		pet->doAnimation("manipulate_medium");
		say(pet, "Dirt again. You stay still.");
		player->sendSystemMessage("Timma is sampling " + resName + " again.");
	}

	void walkToSpot(AiAgent* pet) {
		pet->clearPatrolPoints();
		pet->setMovementState(AiAgent::PATROLLING);

		PatrolPoint spot(spotX, spotZ, spotY, nullptr);
		pet->addPatrolPoint(spot);
		pet->activateRecovery();
	}

	void returnToPlayer(CreatureObject* player, AiAgent* pet) {
		if (player == nullptr || pet == nullptr || pet->isDead())
			return;

		pet->setFollowObject(player);
		pet->storeFollowObject();
		pet->activateRecovery();
	}

	bool nearSpot(SceneObject* obj, float range) const {
		if (obj == nullptr || obj->getZone() == nullptr)
			return false;

		if (obj->getZone()->getZoneName() != zoneName)
			return false;

		float dx = obj->getPositionX() - spotX;
		float dy = obj->getPositionY() - spotY;

		return (dx * dx + dy * dy) <= (range * range);
	}

	bool hasLivingThreat(AiAgent* pet) const {
		return firstThreat(pet) != nullptr;
	}

	SceneObject* firstThreat(AiAgent* pet) const {
		const DeltaVector<ManagedReference<SceneObject*> >* defenders = pet->getDefenderList();

		if (defenders == nullptr)
			return nullptr;

		for (int i = 0; i < defenders->size(); ++i) {
			ManagedReference<SceneObject*> obj = defenders->get(i);

			if (obj == nullptr)
				continue;

			if (obj->isCreatureObject()) {
				CreatureObject* creo = obj->asCreatureObject();

				if (creo != nullptr && !creo->isDead() && !creo->isIncapacitated())
					return creo;
			} else if (obj->isTangibleObject()) {
				TangibleObject* tano = obj->asTangibleObject();

				if (tano != nullptr && !tano->isDestroyed())
					return tano;
			}
		}

		return nullptr;
	}

	void say(AiAgent* pet, const char* line) const {
		if (pet == nullptr || pet->getZoneServer() == nullptr)
			return;

		ChatManager* chat = pet->getZoneServer()->getChatManager();

		if (chat != nullptr)
			chat->broadcastChatMessage(pet, UnicodeString(line), 0, 0, 0);
	}
};

inline void TimmaSampleHitTask::run() {
	ManagedReference<AiAgent*> petRef = pet.get();
	ManagedReference<TangibleObject*> attackerRef = attacker.get();

	if (petRef == nullptr || attackerRef == nullptr)
		return;

	TimmaSampleGuard::onAttacked(petRef, attackerRef);
}

#endif /* TIMMASAMPLEGUARD_H_ */
