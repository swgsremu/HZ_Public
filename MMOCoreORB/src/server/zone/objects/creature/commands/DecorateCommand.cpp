/*
 * DecorateCommand.cpp
 *
 * - Out-of-line definition of doQueueCommand. Kept out of the header so the
 *   QueueCommand framework macros (INVALIDSTATE, GENERALERROR, SUCCESS, ...)
 *   don't leak into every translation unit that pulls DecorateCommand.h via
 *   the radial-menu wiring in TangibleObjectMenuComponent.
 *
 * - Static per-player step-size state. Mutex-protected so multiple admins
 *   can edit different houses on different threads without racing on the
 *   HashTable. State is transient; cleared on logout via cleanupPlayer.
 *
 * - sendStepInputBox: pops a SuiInputBox prefilled with the current step,
 *   so the user types a number and the action panel reopens with the new
 *   step baked into all the menu labels.
 */

#include "DecorateCommand.h"
#include "server/zone/objects/player/sui/inputbox/SuiInputBox.h"
#include "system/util/HashTable.h"
#include "system/thread/Mutex.h"
#include "system/thread/Locker.h"

namespace {
	// Two parallel maps so the HashTable can serialize primitive value types
	// without us having to add toBinaryStream/parseFromBinaryStream to a struct.
	Mutex decoratingStepMutex;
	HashTable<uint64, float> decoratingTranslateMap;
	HashTable<uint64, int>   decoratingRotateMap;
}

float DecorateCommand::getTranslateStep(uint64 playerID) {
	Locker lock(&decoratingStepMutex);
	if (decoratingTranslateMap.containsKey(playerID))
		return decoratingTranslateMap.get(playerID);
	return TRANSLATE_STEP_DEFAULT;
}

int DecorateCommand::getRotateStep(uint64 playerID) {
	Locker lock(&decoratingStepMutex);
	if (decoratingRotateMap.containsKey(playerID))
		return decoratingRotateMap.get(playerID);
	return ROTATE_STEP_DEFAULT;
}

void DecorateCommand::setTranslateStep(uint64 playerID, float step) {
	if (step < TRANSLATE_STEP_MIN) step = TRANSLATE_STEP_MIN;
	if (step > TRANSLATE_STEP_MAX) step = TRANSLATE_STEP_MAX;

	Locker lock(&decoratingStepMutex);
	decoratingTranslateMap.put(playerID, step);
}

void DecorateCommand::setRotateStep(uint64 playerID, int step) {
	if (step < ROTATE_STEP_MIN) step = ROTATE_STEP_MIN;
	if (step > ROTATE_STEP_MAX) step = ROTATE_STEP_MAX;

	Locker lock(&decoratingStepMutex);
	decoratingRotateMap.put(playerID, step);
}

void DecorateCommand::cleanupPlayer(uint64 playerID) {
	Locker lock(&decoratingStepMutex);
	if (decoratingTranslateMap.containsKey(playerID))
		decoratingTranslateMap.remove(playerID);
	if (decoratingRotateMap.containsKey(playerID))
		decoratingRotateMap.remove(playerID);
}

void DecorateCommand::sendStepInputBox(CreatureObject* player, SceneObject* target, bool isTranslate) {
	if (player == nullptr || target == nullptr)
		return;

	ManagedReference<PlayerObject*> ghost = player->getPlayerObject();
	if (ghost == nullptr)
		return;

	uint32 winType = isTranslate ? SuiWindowType::DECORATING_SET_TRANSLATE_STEP
	                             : SuiWindowType::DECORATING_SET_ROTATE_STEP;

	ManagedReference<SuiInputBox*> box = new SuiInputBox(player, winType);

	String title;
	String prompt;
	String defaultStr;

	if (isTranslate) {
		title = "Set translate step";
		prompt = "Enter the per-click translate step in metres (allowed range: " + String::valueOf(TRANSLATE_STEP_MIN) + " to " + String::valueOf(TRANSLATE_STEP_MAX) + "). Decimal values are accepted.";
		defaultStr = String::valueOf(getTranslateStep(player->getObjectID()));
	} else {
		title = "Set rotate step";
		prompt = "Enter the per-click rotate step in degrees (allowed range: " + String::valueOf(ROTATE_STEP_MIN) + " to " + String::valueOf(ROTATE_STEP_MAX) + "). Whole numbers only.";
		defaultStr = String::valueOf(getRotateStep(player->getObjectID()));
	}

	box->setPromptTitle(title);
	box->setPromptText(prompt);
	box->setMaxInputSize(16);
	box->setDefaultInput(defaultStr);
	box->setUsingObject(target);
	box->setForceCloseDistance(0);
	box->setOkButton(true, "Set");
	box->setCancelButton(true, "Back");

	box->setCallback(new DecoratingPanelSuiCallback(player->getZoneServer()));

	ghost->addSuiBox(box);
	player->sendMessage(box->generateMessage());
}

int DecorateCommand::doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {
	if (!checkStateMask(creature))
		return INVALIDSTATE;

	if (!checkInvalidLocomotions(creature))
		return INVALIDLOCOMOTION;

	ManagedReference<PlayerObject*> ghost = creature->getPlayerObject();
	if (ghost == nullptr)
		return GENERALERROR;

	ZoneServer* zoneServer = creature->getZoneServer();
	if (zoneServer == nullptr)
		return GENERALERROR;

	ManagedReference<SceneObject*> obj = zoneServer->getObject(target);

	// If no usable target was passed, fall back to "any nearby furniture in
	// my current cell" so /decorate works without a manual lookat.
	if (obj == nullptr || !obj->isTangibleObject() || obj->isPlayerCreature() || obj->isPet()) {
		obj = pickFirstFurnitureInPlayersCell(creature);
	}

	if (obj == nullptr) {
		creature->sendSystemMessage("@player_structure:move_what"); // What do you want to move?
		return GENERALERROR;
	}

	if (!isValidTarget(creature, obj))
		return GENERALERROR;

	sendDecoratingPanel(creature, obj);
	return SUCCESS;
}
