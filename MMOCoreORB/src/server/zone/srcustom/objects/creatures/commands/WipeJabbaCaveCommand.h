/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef WIPEJABBACAVECOMMAND_H_
#define WIPEJABBACAVECOMMAND_H_

#include "server/zone/objects/creature/commands/QueueCommand.h"
#include "server/zone/objects/scene/SceneObject.h"
#include "server/zone/objects/building/BuildingObject.h"
#include "server/zone/objects/structure/StructureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/Zone.h"
#include "server/zone/managers/structure/tasks/DestroyStructureTask.h"

/**
 * Staff command: destroy Jabba cave orphan shells without targeting.
 * Usage: /wipejabbacave [range]
 *
 * Scans around the player AND every known historical placement site.
 */
class WipeJabbaCaveCommand : public QueueCommand {
public:
	WipeJabbaCaveCommand(const String& name, ZoneProcessServer* server)
		: QueueCommand(name, server) {
	}

	static bool isOrphanJabbaCave(SceneObject* object) {
		if (object == nullptr || !object->isBuildingObject())
			return false;

		SharedObjectTemplate* tmpl = object->getObjectTemplate();

		if (tmpl != nullptr) {
			const String& path = tmpl->getFullTemplateString();

			if (path.indexOf("dantooine_janta_cave") != -1)
				return true;
		}

		String name = object->getCustomObjectName().toString().toLowerCase();

		return name.indexOf("jabba") != -1 && name.indexOf("cave") != -1;
	}

	int wipeAround(Zone* zone, float x, float z, float y, float range, SortedVector<uint64>* seen, CreatureObject* reporter) const {
		int wiped = 0;
		SortedVector<ManagedReference<TreeEntry*> > objects;
		zone->getInRangeObjects(x, z, y, range, &objects, true);

		for (int i = 0; i < objects.size(); ++i) {
			ManagedReference<SceneObject*> object = cast<SceneObject*>(objects.get(i).get());

			if (!isOrphanJabbaCave(object))
				continue;

			uint64 oid = object->getObjectID();

			if (seen->contains(oid))
				continue;

			seen->put(oid);

			ManagedReference<StructureObject*> structure = object.castTo<StructureObject*>();

			if (structure == nullptr)
				continue;

			if (reporter != nullptr) {
				reporter->sendSystemMessage("Destroying Jabba cave orphan OID " + String::valueOf(oid)
					+ " at " + String::valueOf((int)structure->getWorldPositionX())
					+ ", " + String::valueOf((int)structure->getWorldPositionY()));
			}

			Reference<DestroyStructureTask*> task = new DestroyStructureTask(structure);
			task->execute();
			++wiped;
		}

		return wiped;
	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {
		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		if (!creature->isPlayerCreature())
			return GENERALERROR;

		ManagedReference<PlayerObject*> ghost = creature->getPlayerObject();

		if (ghost == nullptr || !ghost->isStaff()) {
			creature->sendSystemMessage("This command is staff-only.");
			return GENERALERROR;
		}

		Zone* zone = creature->getZone();

		if (zone == nullptr || zone->getZoneName() != "tatooine") {
			creature->sendSystemMessage("Stand on Tatooine near the orphans, then run /wipejabbacave");
			return GENERALERROR;
		}

		float range = 512.f;
		StringTokenizer args(arguments.toString());

		if (args.hasMoreTokens())
			range = args.getFloatToken();

		if (range < 32.f)
			range = 32.f;

		if (range > 2048.f)
			range = 2048.f;

		SortedVector<uint64> seen;
		seen.setNoDuplicateInsertPlan();
		int wiped = 0;

		// Around the admin first.
		wiped += wipeAround(zone, creature->getWorldPositionX(), creature->getWorldPositionZ(),
			creature->getWorldPositionY(), range, &seen, creature);

		// Every historical placement / screenshot site.
		static const float sites[][2] = {
			{ -5600.f, -4800.f },
			{ -6660.f, -5610.f },
			{ -6669.f, -5640.f },
			{ -6669.f, -5735.f },
			{ -6915.f, -6177.f },
			{ -6920.f, -6190.f },
			{ -6935.f, -6172.f },
			{ -6940.f, -6190.f },
			{ -6950.f, -6192.f },
			{ -6950.f, -6210.f },
			{ -6914.f, -6103.f },
			{ -6917.f, -6155.f },
			{ -6954.f, -6173.f },
			{ -6978.f, -6281.f },
			{ -6919.f, -6157.f },
		};

		for (size_t i = 0; i < sizeof(sites) / sizeof(sites[0]); ++i) {
			float sx = sites[i][0];
			float sy = sites[i][1];
			float sz = zone->getHeight(sx, sy);
			wiped += wipeAround(zone, sx, sz, sy, 150.f, &seen, creature);
		}

		creature->sendSystemMessage("Wipe complete. Destroyed " + String::valueOf(wiped) + " Jabba cave orphan(s).");
		creature->info(true) << "/wipejabbacave wiped=" << wiped << " by " << creature->getFirstName();

		return SUCCESS;
	}
};

#endif // WIPEJABBACAVECOMMAND_H_
