
#ifndef PETHARVESTCOMMAND_H_
#define PETHARVESTCOMMAND_H_

#include "server/zone/objects/creature/commands/QueueCommand.h"
#include "server/zone/objects/creature/ai/AiAgent.h"
#include "server/zone/objects/creature/ai/Creature.h"
#include "templates/params/creature/CreatureState.h"
#include "server/zone/objects/tangible/components/droid/DroidHarvestModuleDataComponent.h"
#include "server/zone/CloseObjectsVector.h"
#include "server/zone/managers/creature/CreatureManager.h"
#include "server/zone/objects/creature/ai/bt/BlackboardData.h"

class PetHarvestCommand : public QueueCommand {
public:
	PetHarvestCommand(const String& name, ZoneProcessServer* server) : QueueCommand(name, server) {
	}

	int doQueueCommand(CreatureObject* creature, const uint64& targetID, const UnicodeString& arguments) const {
		ManagedReference<PetControlDevice*> controlDevice = creature->getControlDevice().get().castTo<PetControlDevice*>();
		if (controlDevice == nullptr)
			return GENERALERROR;

		ManagedReference<AiAgent*> pet = cast<AiAgent*>(creature);

		if (pet == nullptr)
			return GENERALERROR;

		if (pet->hasRidingCreature())
			return GENERALERROR;

		ManagedReference<CreatureObject*> owner = pet->getLinkedCreature().get();

		if (owner == nullptr) {
			return GENERALERROR;
		}

		Locker lock(owner);

		ManagedReference<DroidObject*> droid = cast<DroidObject*>(creature);

		if (droid == nullptr)
			return GENERALERROR;

		Locker clock(droid, owner);

		// Check droid states, droids cant harvest while in combat
		if (droid->isDead() || droid->isIncapacitated() || droid->isInCombat()) {
			return GENERALERROR;
		}

		// Droid must have power
		if (!droid->hasPower()) {
			droid->showFlyText("npc_reaction/flytext", "low_power", 204, 0, 0); // "*Low Power*"
			return GENERALERROR;
		}

		auto module = droid->getModule("harvest_module").castTo<DroidHarvestModuleDataComponent*>();

		if (module == nullptr) {
			return GENERALERROR;
		}

		bool milkInterest = module->getHarvestInterest() == DroidHarvestModuleDataComponent::INTEREST_MILK;

		// Milk is taken from every live creature within 15m, one after another.
		if (milkInterest) {
			if (owner->isRidingMount()) {
				owner->sendSystemMessage("@skl_use:skl_use"); // You cannot milk while mounted.
				return GENERALERROR;
			}

			if (owner->isInCombat() || owner->isDead() || owner->isIncapacitated() || !owner->hasState(CreatureState::MASKSCENT)) {
				owner->sendSystemMessage("@skl_use:milk_not_hidden"); // The creature is spooked and won't let you milk it.
				return GENERALERROR;
			}

			SortedVector<TreeEntry*> nearbyObjects(512, 512);
			CloseObjectsVector* closeObjects = (CloseObjectsVector*) droid->getCloseObjects();

			if (closeObjects != nullptr) {
				closeObjects->safeCopyReceiversTo(nearbyObjects, CloseObjectsVector::CREOTYPE);
			} else if (droid->getZone() != nullptr) {
				droid->getZone()->getInRangeObjects(droid->getWorldPositionX(), droid->getWorldPositionZ(), droid->getWorldPositionY(), 15.f, &nearbyObjects, true);
			}

			const float milkRadius = 15.f;
			const float milkRadiusSq = milkRadius * milkRadius;
			Vector<uint64> milkTargets;
			Vector<float> milkDistanceSq;

			for (int i = 0; i < nearbyObjects.size(); ++i) {
				TreeEntry* entry = nearbyObjects.get(i);

				if (entry == nullptr)
					continue;

				SceneObject* scene = static_cast<SceneObject*>(entry);

				if (scene == nullptr || !scene->isCreatureObject())
					continue;

				CreatureObject* nearby = scene->asCreatureObject();

				if (nearby == nullptr || nearby == owner || nearby == droid || !nearby->isCreature() || nearby->isDead() || nearby->isIncapacitated() || nearby->isInCombat())
					continue;

				if (!droid->isInRange(nearby, milkRadius) || !owner->isInRange(nearby, 64.f))
					continue;

				Creature* milkCreature = cast<Creature*>(nearby);

				if (milkCreature == nullptr || milkCreature->isPet() || !milkCreature->hasMilk() || milkCreature->getMilkState() != CreatureManager::NOTMILKED)
					continue;

				float dx = droid->getWorldPositionX() - nearby->getWorldPositionX();
				float dy = droid->getWorldPositionY() - nearby->getWorldPositionY();
				float distSq = dx * dx + dy * dy;

				if (distSq > milkRadiusSq)
					continue;

				int insertAt = 0;

				for (; insertAt < milkDistanceSq.size(); ++insertAt) {
					if (distSq < milkDistanceSq.get(insertAt))
						break;
				}

				milkTargets.add(insertAt, nearby->getObjectID());
				milkDistanceSq.add(insertAt, distSq);
			}

			uint64 activeTarget = 0;

			if (pet->peekBlackboard("harvestTarget")) {
				ManagedReference<SceneObject*> current = pet->readBlackboard("harvestTarget").get<ManagedReference<SceneObject*> >();

				if (current != nullptr)
					activeTarget = current->getObjectID();
			}

			int queued = 0;

			for (int i = 0; i < milkTargets.size(); ++i) {
				uint64 milkId = milkTargets.get(i);

				if (milkId == activeTarget)
					continue;

				if (module->addHarvestTarget(milkId, false))
					queued++;
			}

			if (queued == 0 && !module->hasMoreTargets() && activeTarget == 0) {
				owner->sendSystemMessage("@pet/droid_modules:invalid_harvest_target");
				return GENERALERROR;
			}

			if (queued > 0) {
				if (queued == 1)
					owner->sendSystemMessage("Your droid is gathering milk from 1 creature within 15 meters.");
				else
					owner->sendSystemMessage("Your droid is gathering milk from " + String::valueOf(queued) + " creatures within 15 meters.");

				pet->showFlyText("npc_reaction/flytext", "threaten", 204, 0, 0);
			}

			return SUCCESS;
		}

		ZoneServer* zoneServer = server->getZoneServer();

		if (zoneServer == nullptr)
			return GENERALERROR;

		SceneObject* targetObject = zoneServer->getObject(targetID, true);

		if (targetObject == nullptr || !targetObject->isCreature()) {
			owner->sendSystemMessage("@pet/droid_modules:invalid_harvest_target");
			return GENERALERROR;
		}

		CreatureObject* tarCreo = targetObject->asCreatureObject();

		if (tarCreo == nullptr)
			return GENERALERROR;

		if (!tarCreo->isDead()) {
			owner->sendSystemMessage("@pet/droid_modules:invalid_harvest_target");
			return GENERALERROR;
		}

		if (!tarCreo->isInRange(owner, 64.f)) {
			pet->showFlyText("npc_reaction/flytext", "confused", 204, 0, 0); // "?!!?!?!"
			return GENERALERROR;
		}

		pet->showFlyText("npc_reaction/flytext", "threaten", 204, 0, 0);

		module->addHarvestTarget(targetID, true);

		return SUCCESS;
	}
};

#endif /* PETHARVESTCOMMAND_H_ */
