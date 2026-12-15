/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef SHOWSPAWNREGIONCOMMAND_H_
#define SHOWSPAWNREGIONCOMMAND_H_

#include "server/zone/objects/region/SpawnArea.h"
#include "server/zone/managers/creature/LairSpawn.h"
#include "server/zone/objects/player/sui/messagebox/SuiMessageBox.h"

/*
 * /showSpawnRegion lists the spawn areas the caller stands in: spawned count against the limit, players in range,
 * and what can spawn there (lair template, weighting, per-type limit, difficulty range). No-spawn and no-world-spawn
 * areas the caller is in are named too. Read-only.
 */
class ShowSpawnRegionCommand : public QueueCommand {
public:

	ShowSpawnRegionCommand(const String& name, ZoneProcessServer* server)
		: QueueCommand(name, server) {

	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {

		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		if (!creature->isPlayerCreature())
			return GENERALERROR;

		Zone* zone = creature->getZone();

		if (zone == nullptr || zone->isSpaceZone()) {
			creature->sendSystemMessage("/showSpawnRegion works on ground zones.");
			return GENERALERROR;
		}

		StringBuffer msg;
		msg << "Spawn areas at " << (int) creature->getWorldPositionX() << " " << (int) creature->getWorldPositionY()
			<< " on " << zone->getZoneName() << endl;

		int spawnAreas = 0;
		SortedVector<ManagedReference<ActiveArea*>> areas;

		{
			// The zone adds and drops the caller's areas under its container lock (GroundZoneImplementation::updateActiveAreas).
			Locker clocker(creature->getContainerLock());
			areas = *creature->getActiveAreas();
		}

		for (int i = 0; i < areas.size(); ++i) {
			ManagedReference<ActiveArea*> area = areas.get(i);

			if (area == nullptr)
				continue;

			String areaName = area->getAreaName();

			if (areaName.isEmpty())
				areaName = "(unnamed)";

			if (area->isNoSpawnArea()) {
				msg << endl << "No-spawn area: " << areaName << endl;
				continue;
			}

			if (area->isNoWorldSpawnArea())
				msg << endl << "No world spawns: " << areaName << endl;

			SpawnArea* spawnArea = dynamic_cast<SpawnArea*>(area.get());

			if (spawnArea == nullptr)
				continue;

			String spawnName;
			bool world = false;
			int spawned = 0, limit = 0, players = 0, totalWeighting = 1, spawnKindCount = 0;
			struct LairRow {
				String templateName;
				int weighting, spawnLimit, minDiff, maxDiff;
			};
			LairRow lairs[20];
			int lairCount = 0;
			{
				// Shared cross-lock: ReadLocker has no (lock, alreadyHeld) ctor.
				const bool alreadyHeld = spawnArea->isLockedByCurrentThread();
				if (!alreadyHeld)
					spawnArea->rlock(creature);
				spawnName = spawnArea->getAreaName();
				world = spawnArea->isWorldSpawnArea();
				spawned = spawnArea->getTotalSpawnCount();
				limit = spawnArea->getMaxSpawnLimit();
				players = spawnArea->getPlayersInRange();
				totalWeighting = Math::max(spawnArea->getTotalWeighting(), 1);
				auto spawnList = spawnArea->getSpawnList();
				spawnKindCount = (spawnList == nullptr) ? 0 : spawnList->size();
				if (spawnList != nullptr) {
					for (int j = 0; j < spawnList->size() && lairCount < 20; ++j) {
						const LairSpawn* lair = spawnList->get(j);
						if (lair == nullptr)
							continue;
						lairs[lairCount++] = {lair->getLairTemplateName(), lair->getWeighting(),
							lair->getSpawnLimit(), lair->getMinDifficulty(), lair->getMaxDifficulty()};
					}
				}
				if (!alreadyHeld)
					spawnArea->runlock();
			}
			++spawnAreas;
			msg << endl << spawnName << (world ? " (world spawner)" : "")
				<< ": " << spawned << " spawned of " << limit
				<< " allowed; " << players << " player(s) in range" << endl;
			if (spawnKindCount == 0) {
				msg << "  nothing can spawn here" << endl;
				continue;
			}
			for (int j = 0; j < lairCount; ++j) {
				const LairRow& lair = lairs[j];
				msg << "  " << lair.templateName << ": weight " << lair.weighting
					<< " (" << (lair.weighting * 100 / totalWeighting) << "%), "
					<< (lair.spawnLimit > -1 ? "limit " + String::valueOf(lair.spawnLimit) : String("no limit"))
					<< ", difficulty " << lair.minDiff << "-" << lair.maxDiff << endl;
			}
			if (spawnKindCount > 20)
				msg << "  ... and " << (spawnKindCount - 20) << " more" << endl;
		}

		if (spawnAreas == 0)
			msg << endl << "You are not inside any spawn area." << endl;

		creature->sendSystemMessage("/showSpawnRegion: " + String::valueOf(spawnAreas) + " spawn area(s) here; details in the window.");

		ManagedReference<SuiMessageBox*> box = new SuiMessageBox(creature, SuiWindowType::NONE);
		box->setPromptTitle("Spawn areas here");
		box->setPromptText(msg.toString());
		creature->sendMessage(box->generateMessage());

		return SUCCESS;
	}

};

#endif //SHOWSPAWNREGIONCOMMAND_H_
