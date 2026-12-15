/*
 * DecoratingPanelSuiCallback.cpp
 *
 * Out-of-line definition for the run() method. Lives in a .cpp because the
 * implementation needs the full DecorateCommand class, which in turn needs
 * the full DecoratingPanelSuiCallback class for `new`. Splitting the bodies
 * here resolves the otherwise-circular header dependency.
 */

#include "DecoratingPanelSuiCallback.h"
#include "server/zone/objects/player/sui/SuiWindowType.h"
#include "server/zone/objects/player/sui/listbox/SuiListBox.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/scene/SceneObject.h"
#include "server/zone/objects/creature/commands/DecorateCommand.h"

void DecoratingPanelSuiCallback::run(CreatureObject* player, SuiBox* suiBox, uint32 eventIndex, Vector<UnicodeString>* args) {
	if (player == nullptr || suiBox == nullptr)
		return;

	bool cancelPressed = (eventIndex == 1);
	uint32 winType = suiBox->getWindowType();

	// Cancel on the action panel just closes. Cancel on the input boxes and
	// item-picker bounces back to the action panel so the user isn't stranded.
	if (cancelPressed) {
		if (winType == SuiWindowType::DECORATING_PICK_ITEM
		 || winType == SuiWindowType::DECORATING_SET_TRANSLATE_STEP
		 || winType == SuiWindowType::DECORATING_SET_ROTATE_STEP) {
			ManagedReference<SceneObject*> target = suiBox->getUsingObject().get();
			if (target != nullptr)
				DecorateCommand::sendDecoratingPanel(player, target);
		}
		return;
	}

	if (args == nullptr || args->size() == 0)
		return;

	ManagedReference<SceneObject*> target = suiBox->getUsingObject().get();

	// --------------------------------------------------------------------
	// SuiInputBox returns: typed text in args[0]
	// --------------------------------------------------------------------
	if (winType == SuiWindowType::DECORATING_SET_TRANSLATE_STEP) {
		if (target == nullptr)
			return;

		String text = args->get(0).toString();
		float val = 0.f;
		try {
			val = Float::valueOf(text);
		} catch (...) {
			player->sendSystemMessage("Could not parse that as a number. Try again.");
			DecorateCommand::sendStepInputBox(player, target, true);
			return;
		}

		if (val < DecorateCommand::TRANSLATE_STEP_MIN || val > DecorateCommand::TRANSLATE_STEP_MAX) {
			player->sendSystemMessage("Translate step is out of range. Reverting to closest allowed value.");
		}

		DecorateCommand::setTranslateStep(player->getObjectID(), val);
		DecorateCommand::sendDecoratingPanel(player, target);
		return;
	}

	if (winType == SuiWindowType::DECORATING_SET_ROTATE_STEP) {
		if (target == nullptr)
			return;

		String text = args->get(0).toString();
		int val = 0;
		try {
			val = Integer::valueOf(text);
		} catch (...) {
			player->sendSystemMessage("Could not parse that as an integer. Try again.");
			DecorateCommand::sendStepInputBox(player, target, false);
			return;
		}

		if (val < DecorateCommand::ROTATE_STEP_MIN || val > DecorateCommand::ROTATE_STEP_MAX) {
			player->sendSystemMessage("Rotate step is out of range. Reverting to closest allowed value.");
		}

		DecorateCommand::setRotateStep(player->getObjectID(), val);
		DecorateCommand::sendDecoratingPanel(player, target);
		return;
	}

	// --------------------------------------------------------------------
	// SuiListBox returns: the picked menu index in args[0]
	// --------------------------------------------------------------------
	if (!suiBox->isListBox())
		return;

	SuiListBox* listBox = cast<SuiListBox*>(suiBox);
	if (listBox == nullptr)
		return;

	int index = Integer::valueOf(args->get(0).toString());
	if (index < 0 || index >= listBox->getMenuSize())
		return;

	uint64 actionID = listBox->getMenuObjectID(index);

	if (winType == SuiWindowType::DECORATING_PICK_ITEM) {
		// Item-picker: actionID is the chosen new target's OID.
		ManagedReference<SceneObject*> newTarget = server->getObject(actionID);

		if (newTarget == nullptr) {
			player->sendSystemMessage("That item is no longer available.");
			return;
		}

		DecorateCommand::sendDecoratingPanel(player, newTarget);
		return;
	}

	// Action-panel mode
	if (target == nullptr) {
		player->sendSystemMessage("That item is no longer available.");
		return;
	}

	if (actionID == DecorateCommand::ACTION_PICK_ITEM) {
		DecorateCommand::sendItemPicker(player, target);
		return;
	}

	if (actionID == DecorateCommand::ACTION_SET_TRANSLATE_STEP) {
		DecorateCommand::sendStepInputBox(player, target, true);
		return;
	}

	if (actionID == DecorateCommand::ACTION_SET_ROTATE_STEP) {
		DecorateCommand::sendStepInputBox(player, target, false);
		return;
	}

	if (!DecorateCommand::isValidTarget(player, target))
		return;

	DecorateCommand::applyAction(player, target, actionID);

	// Reopen the panel for the next nudge.
	DecorateCommand::sendDecoratingPanel(player, target);
}
