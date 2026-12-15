/*
 * CraftingMissionObjectiveImplementation.cpp
 *
 *  Created on: 20/08/2010
 *      Author: dannuic
 */

#include "server/zone/objects/mission/CraftingMissionObjective.h"
#include "server/zone/managers/crafting/schematicmap/SchematicMap.h"
#include "server/zone/objects/mission/MissionObject.h"

// SR2: With four missions allowed, two held crafting missions can share a recipe: a new one only avoids the recipe of
// one held crafting mission (MissionManagerImplementation::createCraftingMissionObjectives). Their pickups share one
// rewarded schematic with a use for each, so keep it until the last held crafting mission using it ends, including
// one whose pickup hasn't happened yet. The caller's mission is still in the datapad.
static void removeUnusedMissionSchematic(MissionObject* mission, CreatureObject* player) {
	if (mission == nullptr || player == nullptr) {
		return;
	}

	Locker playerLock(player);
	SceneObject* datapad = player->getSlottedObject("datapad");

	if (datapad == nullptr) {
		return;
	}

	for (int i = 0; i < datapad->getContainerObjectsSize(); ++i) {
		ManagedReference<SceneObject*> object = datapad->getContainerObject(i);

		if (object == nullptr || !object->isMissionObject()) {
			continue;
		}

		MissionObject* otherMission = cast<MissionObject*>(object.get());

		if (otherMission != mission && otherMission->getTypeCRC() == MissionTypes::CRAFTING &&
				otherMission->getTemplateString1() == mission->getTemplateString1()) {
			return;
		}
	}

	ManagedReference<PlayerObject*> ghost = player->getPlayerObject();
	DraftSchematic* schematic = SchematicMap::instance()->get(mission->getTemplateString1().hashCode());

	// Usually crafting the item already used the schematic up; then there is nothing to remove or resend.
	if (ghost != nullptr && schematic != nullptr && ghost->hasSchematic(schematic)) {
		ghost->removeRewardedSchematic(schematic, true);
	}
}

void CraftingMissionObjectiveImplementation::updateMissionStatus(CreatureObject* player) {
	ManagedReference<MissionObject* > mission = this->mission.get();

	if(mission == nullptr)
		return;
	ManagedReference<SceneObject*> inventory = player->getSlottedObject("inventory");
	if (inventory == nullptr) {
		return;
	}

	ManagedReference<PlayerObject*> ghost = player->getPlayerObject();

	if (ghost == nullptr) {
		return;
	}

	DraftSchematic* schematic = SchematicMap::instance()->get(mission->getTemplateString1().hashCode());
	if (schematic == nullptr) {
		return;
	}

	Locker playerLock(player);

	switch (objectiveStatus) {
	case 0:
		// SR2: Every part needs room: hand nothing over and keep the mission at the pickup until there is.
		if (inventory->getCountableObjectsRecursive() + schematic->getDraftSlotCount() > inventory->getContainerVolumeLimit()) {
			player->sendSystemMessage("@error_message:inv_full"); //Your inventory is full.
			return;
		}

		//Award schematic and resources needed for it.
		ghost->addRewardedSchematic(schematic, SchematicList::MISSION, 1, true);

		//Create components for schematic and give them to the player.
		for (int i = 0; i < schematic->getDraftSlotCount(); i++) {
			ManagedReference<TangibleObject*> item = ( player->getZoneServer()->createObject(schematic->getDraftSlot(i)->getResourceType().replaceFirst("/shared_", "/").hashCode(), 2)).castTo<TangibleObject*>();
			if (item != nullptr) {
				Locker locker(item);

				if (inventory->transferObject(item, -1, true)) {
					item->sendTo(player, true);
				} else {
					item->destroyObjectFromDatabase(true);
					abort();
					return;
				}
			}
		}

		updateMissionTarget(player);

		objectiveStatus = PICKEDUPSTATUS;
		break;
	case 1:
		//Check if player has the item.
		for (int i = 0; i < inventory->getContainerObjectsSize(); i++) {
			Reference<SceneObject*> item = inventory->getContainerObject(i);

			Locker locker(item);

			if (item != nullptr && item->getObjectTemplate()->getFullTemplateString() == mission->getTemplateString2()) {
				//Delete the item.
				item->destroyObjectFromWorld(true);
				item->destroyObjectFromDatabase(true);

				complete();

				objectiveStatus = DELIVEREDSTATUS;

				// SR2: One item per mission. A second matching item (another crafting mission's, when they share a
				// recipe) was destroyed too, and complete() ran again, freeing the mission NPCs a second time.
				break;
			}
		}
		break;
	default:
		break;
	}
}

void CraftingMissionObjectiveImplementation::abort() {
	//Remove the schematic, unless another crafting mission still uses it.
	ManagedReference<MissionObject* > mission = this->mission.get();
	ManagedReference<CreatureObject*> player = getPlayerOwner();

	removeUnusedMissionSchematic(mission, player);

	//Run normal abort for deliver missions.
	DeliverMissionObjectiveImplementation::abort();
}

void CraftingMissionObjectiveImplementation::complete() {
	// SR2: The last crafting mission using a recipe also removes the uses kept for the ones that ended before it.
	ManagedReference<MissionObject* > mission = this->mission.get();
	ManagedReference<CreatureObject*> player = getPlayerOwner();

	removeUnusedMissionSchematic(mission, player);

	DeliverMissionObjectiveImplementation::complete();
}
