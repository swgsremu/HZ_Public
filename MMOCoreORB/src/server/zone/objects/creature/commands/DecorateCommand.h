/*
 * DecorateCommand.h
 *
 * Decorating Mode: opens a SUI panel that lets a building/POB ship admin nudge
 * a piece of furniture by 0.10m increments and rotate it by 15° increments
 * without re-opening the radial menu between every action. Each click in the
 * panel applies the move and re-opens the panel, giving a continuous-feeling
 * placement workflow on top of the stock pre-CU /moveFurniture pipeline.
 *
 * Reuses the same validation, collision check (checkLineOfSightInParentCell),
 * and broadcast (teleport + incrementMovementCounter) that MoveFurnitureCommand
 * and RotateFurnitureCommand use, so persistence and anti-cheat stay identical.
 */

#ifndef DECORATECOMMAND_H_
#define DECORATECOMMAND_H_

#include "server/zone/objects/creature/commands/QueueCommand.h"
#include "server/zone/objects/scene/SceneObject.h"
#include "server/zone/objects/building/BuildingObject.h"
#include "server/zone/objects/ship/PobShipObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/player/sui/SuiWindowType.h"
#include "server/zone/objects/player/sui/listbox/SuiListBox.h"
#include "server/zone/objects/player/sui/callbacks/DecoratingPanelSuiCallback.h"
#include "server/zone/managers/collision/CollisionManager.h"

class DecorateCommand : public QueueCommand {
public:
	// Action IDs used as menu-item objectIDs in the SuiListBox.
	// Translation actions are player-relative (matches stock /moveFurniture):
	// forward/back follow the player's facing, right/left are 90 deg off it,
	// up/down are world-vertical.
	static constexpr uint64 ACTION_FORWARD = 1;
	static constexpr uint64 ACTION_BACK    = 2;
	static constexpr uint64 ACTION_RIGHT   = 3;
	static constexpr uint64 ACTION_LEFT    = 4;
	static constexpr uint64 ACTION_UP      = 5;
	static constexpr uint64 ACTION_DOWN    = 6;
	static constexpr uint64 ACTION_YAW_PLUS    = 7;
	static constexpr uint64 ACTION_YAW_MINUS   = 8;
	static constexpr uint64 ACTION_PITCH_PLUS  = 9;
	static constexpr uint64 ACTION_PITCH_MINUS = 10;
	static constexpr uint64 ACTION_ROLL_PLUS   = 11;
	static constexpr uint64 ACTION_ROLL_MINUS  = 12;
	static constexpr uint64 ACTION_RESET_ROT          = 13;
	static constexpr uint64 ACTION_PICK_ITEM          = 14;
	static constexpr uint64 ACTION_SET_TRANSLATE_STEP = 15;
	static constexpr uint64 ACTION_SET_ROTATE_STEP    = 16;
	static constexpr uint64 ACTION_SNAP_TO_FLOOR      = 17;
	static constexpr uint64 ACTION_FACE_ME            = 18;

	static constexpr float TRANSLATE_STEP_DEFAULT = 0.10f;
	static constexpr int   ROTATE_STEP_DEFAULT    = 15;

	// Per-player step-size state, kept in a static map in DecorateCommand.cpp.
	// Defaults to the *_DEFAULT constants when no entry exists for the player.
	static float getTranslateStep(uint64 playerID);
	static int   getRotateStep(uint64 playerID);
	static void  setTranslateStep(uint64 playerID, float step);
	static void  setRotateStep(uint64 playerID, int step);

	// Translate step accepted range, in metres. Rotate step in degrees.
	static constexpr float TRANSLATE_STEP_MIN = 0.01f;
	static constexpr float TRANSLATE_STEP_MAX = 10.0f;
	static constexpr int   ROTATE_STEP_MIN = 1;
	static constexpr int   ROTATE_STEP_MAX = 180;

	// Drops both step-state entries for this player. Called from
	// PlayerObjectImplementation::notifyOffline so the static maps don't
	// accumulate orphan entries over the server's lifetime.
	static void cleanupPlayer(uint64 playerID);

	DecorateCommand(const String& name, ZoneProcessServer* server) : QueueCommand(name, server) {
	}

	// Body lives in DecorateCommand.cpp so headers that #include this one
	// (e.g. TangibleObjectMenuComponent.cpp via the radial entry) don't have
	// to drag in the QueueCommand framework macros (INVALIDSTATE etc.).
	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const;

	// ------------------------------------------------------------------
	// Static helpers — also called by DecoratingPanelSuiCallback to reopen
	// the panel after each action and by TangibleObjectMenuComponent for
	// the radial entry.
	// ------------------------------------------------------------------

	// Silent boolean test. Use this for the radial-fill site so the user
	// doesn't get spammed with system messages while the menu is being
	// rendered. The verbose isValidTarget below shares this logic but adds
	// per-failure messaging for the click handler.
	static bool canDecorate(CreatureObject* player, SceneObject* obj) {
		if (player == nullptr || obj == nullptr)
			return false;

		if (obj->isPlayerCreature() || obj->isPet())
			return false;
		if (obj->isCreatureObject() && !obj->isVendor())
			return false;

		ManagedReference<SceneObject*> rootParent = player->getRootParent();
		if (rootParent == nullptr)
			return false;
		if (!rootParent->isBuildingObject() && !rootParent->isPobShip())
			return false;

		ManagedReference<SceneObject*> targetRoot = obj->getRootParent();
		if (targetRoot == nullptr || targetRoot != rootParent)
			return false;

		bool onAdmin = false;
		bool onVendor = false;

		if (rootParent->isPobShip()) {
			PobShipObject* pobShip = rootParent->asPobShip();
			if (pobShip == nullptr)
				return false;
			if (pobShip->containsChildObject(obj)) // can't manipulate the structure itself
				return false;
			onAdmin = pobShip->isOnAdminList(player);
		} else {
			BuildingObject* buildingObject = cast<BuildingObject*>(rootParent.get());
			if (buildingObject == nullptr)
				return false;
			if (buildingObject->isGCWBase())
				return false;
			if (buildingObject->containsChildObject(obj))
				return false;
			onAdmin = buildingObject->isOnAdminList(player);
			if (obj->isVendor())
				onVendor = buildingObject->isOnPermissionList("VENDOR", player);
		}

		if (obj->isVendor())
			return onAdmin || onVendor;
		return onAdmin;
	}

	// Verbose variant for the click handler: walks the same checks but also
	// sends a per-failure system message so the player understands why they
	// were rejected. Defers the underlying yes/no answer to canDecorate so
	// the two paths can't disagree.
	static bool isValidTarget(CreatureObject* player, SceneObject* obj) {
		if (canDecorate(player, obj))
			return true;

		if (player == nullptr)
			return false;

		if (obj == nullptr || obj->isPlayerCreature() || obj->isPet()
				|| (obj->isCreatureObject() && !obj->isVendor())) {
			player->sendSystemMessage("@player_structure:cant_manipulate"); // You can't manipulate that.
			return false;
		}

		ManagedReference<SceneObject*> rootParent = player->getRootParent();
		if (rootParent == nullptr || (!rootParent->isBuildingObject() && !rootParent->isPobShip())) {
			player->sendSystemMessage("@player_structure:must_be_in_building"); // You must be in a building to do that.
			return false;
		}

		ManagedReference<SceneObject*> targetRoot = obj->getRootParent();
		if (targetRoot == nullptr || targetRoot != rootParent) {
			player->sendSystemMessage("@player_structure:item_not_in_building"); // That object is not within the building.
			return false;
		}

		if (rootParent->isBuildingObject()) {
			BuildingObject* buildingObject = cast<BuildingObject*>(rootParent.get());
			if (buildingObject != nullptr && buildingObject->isGCWBase()) {
				player->sendSystemMessage("@player_structure:no_move_hq"); // You may not move or rotate objects inside a factional headquarters.
				return false;
			}
			if (buildingObject != nullptr && buildingObject->containsChildObject(obj)) {
				player->sendSystemMessage("@player_structure:cant_move_item"); // You cannot move that object.
				return false;
			}
		} else if (rootParent->isPobShip()) {
			PobShipObject* pobShip = rootParent->asPobShip();
			if (pobShip != nullptr && pobShip->containsChildObject(obj)) {
				player->sendSystemMessage("@player_structure:cant_move_item"); // You cannot move that object.
				return false;
			}
		}

		// Default: admin / vendor permission failure.
		player->sendSystemMessage("@player_structure:admin_move_only"); // You must be an admin to manipulate objects.
		return false;
	}

	static void applyAction(CreatureObject* player, SceneObject* obj, uint64 actionID) {
		if (player == nullptr || obj == nullptr)
			return;

		float x = obj->getPositionX();
		float y = obj->getPositionY();
		float z = obj->getPositionZ();

		float tStep = getTranslateStep(player->getObjectID());
		int   rStep = getRotateStep(player->getObjectID());

		// Player-relative basis vectors. Matches MoveFurnitureCommand: heading
		// 0 deg = facing north (+Y), 90 deg = facing east (+X). Right is 90 deg
		// clockwise of forward.
		float dirRad = Math::deg2rad(player->getDirectionAngle());
		float fwdX = sin(dirRad);
		float fwdY = cos(dirRad);
		float rgtX = cos(dirRad);
		float rgtY = -sin(dirRad);

		bool isTranslation = false;

		switch (actionID) {
			case ACTION_FORWARD:     x += tStep * fwdX; y += tStep * fwdY; isTranslation = true; break;
			case ACTION_BACK:        x -= tStep * fwdX; y -= tStep * fwdY; isTranslation = true; break;
			case ACTION_RIGHT:       x += tStep * rgtX; y += tStep * rgtY; isTranslation = true; break;
			case ACTION_LEFT:        x -= tStep * rgtX; y -= tStep * rgtY; isTranslation = true; break;
			case ACTION_UP:          z += tStep; isTranslation = true; break;
			case ACTION_DOWN:        z -= tStep; isTranslation = true; break;
			case ACTION_SNAP_TO_FLOOR: {
				// Use the player's Z as the floor reference. Player feet sit on
				// cell-local floor in any room, indoor or outdoor; furniture
				// pivots are also at the bottom of the model.
				z = player->getPositionZ();
				isTranslation = true;
				break;
			}
			case ACTION_FACE_ME: {
				// Set item heading to point AT the player. SWG heading 0 = +Y
				// (north), heading +90 = +X (east); the basis matches
				// MoveFurnitureCommand. Use atan2(dx, dy) so a heading of 0
				// produces forward-vector (sin 0, cos 0) = (0, 1).
				float dx = player->getPositionX() - x;
				float dy = player->getPositionY() - y;
				if (dx == 0.f && dy == 0.f) {
					// Player is exactly on top of the item; do nothing.
					return;
				}
				float headingRad = atan2(dx, dy);
				obj->setDirection(headingRad);
				break;
			}
			case ACTION_YAW_PLUS:    obj->rotate(rStep);       break;
			case ACTION_YAW_MINUS:   obj->rotate(-rStep);      break;
			case ACTION_PITCH_PLUS:  obj->rotatePitch(rStep);  break;
			case ACTION_PITCH_MINUS: obj->rotatePitch(-rStep); break;
			case ACTION_ROLL_PLUS:   obj->rotateRoll(rStep);   break;
			case ACTION_ROLL_MINUS:  obj->rotateRoll(-rStep);  break;
			case ACTION_RESET_ROT:   obj->setDirection(1, 0, 0, 0);  break;
			default:
				return;
		}

		if (isTranslation) {
			Vector3 endPoint(x, y, z);
			if (!CollisionManager::checkLineOfSightInParentCell(obj, endPoint)) {
				player->sendSystemMessage("@player_structure:not_valid_location"); // That is not a valid location.
				return;
			}
		}

		obj->incrementMovementCounter();

		// Teleport at current (or modified) coordinates re-broadcasts both
		// position and direction, so rotation cases that didn't change x/y/z
		// still get the new heading propagated to clients.
		ManagedReference<SceneObject*> objParent = obj->getParent().get();
		if (objParent != nullptr)
			obj->teleport(x, z, y, objParent->getObjectID());
		else
			obj->teleport(x, z, y);
	}

	static void sendDecoratingPanel(CreatureObject* player, SceneObject* target) {
		if (player == nullptr || target == nullptr)
			return;

		ManagedReference<PlayerObject*> ghost = player->getPlayerObject();
		if (ghost == nullptr)
			return;

		ManagedReference<SuiListBox*> box = new SuiListBox(player, SuiWindowType::DECORATING_PANEL);

		String title = "Decorating: ";

		if (target->getCustomObjectName().length() > 0)
			title = title + target->getCustomObjectName().toString();
		else
			title = title + target->getDisplayedName();

		float tStep = getTranslateStep(player->getObjectID());
		int   rStep = getRotateStep(player->getObjectID());

		String tStepStr = String::valueOf(tStep);
		String rStepStr = String::valueOf(rStep);

		// Live read-out of the item's current pose so the user can see effect
		// of each adjustment without alt-tabbing to /look or similar.
		String poseStr = "Position: (" + String::valueOf(target->getPositionX())
		               + ", " + String::valueOf(target->getPositionY())
		               + ", " + String::valueOf(target->getPositionZ())
		               + "). Heading: " + String::valueOf(target->getDirectionAngle()) + " deg.";

		box->setPromptTitle(title);
		box->setPromptText(poseStr + "\nTranslate step: " + tStepStr + " m. Rotate step: " + rStepStr + " deg.\nPanel reopens after each click. Cancel/Done to exit.");
		box->setUsingObject(target);
		box->setForceCloseDistance(0); // never auto-close on player movement
		box->setOkButton(true, "Apply");
		box->setCancelButton(true, "Done");

		box->addMenuItem("Forward (" + tStepStr + " m)", ACTION_FORWARD);
		box->addMenuItem("Back    (" + tStepStr + " m)", ACTION_BACK);
		box->addMenuItem("Right   (" + tStepStr + " m)", ACTION_RIGHT);
		box->addMenuItem("Left    (" + tStepStr + " m)", ACTION_LEFT);
		box->addMenuItem("Up      (" + tStepStr + " m)", ACTION_UP);
		box->addMenuItem("Down    (" + tStepStr + " m)", ACTION_DOWN);
		box->addMenuItem("[+]  Yaw   (rotate +" + rStepStr + " deg)", ACTION_YAW_PLUS);
		box->addMenuItem("[-]  Yaw   (rotate -" + rStepStr + " deg)", ACTION_YAW_MINUS);
		box->addMenuItem("[+]  Pitch (tilt   +" + rStepStr + " deg)", ACTION_PITCH_PLUS);
		box->addMenuItem("[-]  Pitch (tilt   -" + rStepStr + " deg)", ACTION_PITCH_MINUS);
		box->addMenuItem("[+]  Roll  (lean   +" + rStepStr + " deg)", ACTION_ROLL_PLUS);
		box->addMenuItem("[-]  Roll  (lean   -" + rStepStr + " deg)", ACTION_ROLL_MINUS);
		box->addMenuItem("Snap to floor (Z = my feet)",        ACTION_SNAP_TO_FLOOR);
		box->addMenuItem("Face me (heading -> player)",        ACTION_FACE_ME);
		box->addMenuItem("Reset rotation",                     ACTION_RESET_ROT);
		box->addMenuItem("Set translate step (current " + tStepStr + " m)...",  ACTION_SET_TRANSLATE_STEP);
		box->addMenuItem("Set rotate step (current "    + rStepStr + " deg)...", ACTION_SET_ROTATE_STEP);
		box->addMenuItem("Switch to another item...",   ACTION_PICK_ITEM);

		box->setCallback(new DecoratingPanelSuiCallback(player->getZoneServer()));

		ghost->addSuiBox(box);
		player->sendMessage(box->generateMessage());
	}

	static void sendStepInputBox(CreatureObject* player, SceneObject* target, bool isTranslate);

	static void sendItemPicker(CreatureObject* player, SceneObject* currentTarget) {
		if (player == nullptr)
			return;

		ManagedReference<PlayerObject*> ghost = player->getPlayerObject();
		if (ghost == nullptr)
			return;

		ManagedReference<SceneObject*> cell = player->getParent().get();
		if (cell == nullptr || !cell->isCellObject()) {
			player->sendSystemMessage("@player_structure:must_be_in_building"); // You must be in a building to do that.
			return;
		}

		ManagedReference<SuiListBox*> box = new SuiListBox(player, SuiWindowType::DECORATING_PICK_ITEM);
		box->setPromptTitle("Decorate — pick an item");
		box->setPromptText("Pick an item in this room to decorate.");
		box->setUsingObject(currentTarget); // not strictly needed; lets the callback know what was previous
		box->setForceCloseDistance(0);
		box->setOkButton(true, "Select");
		box->setCancelButton(true, "Back");

		int items = 0;
		int total = cell->getContainerObjectsSize();
		for (int i = 0; i < total; ++i) {
			ManagedReference<SceneObject*> child = cell->getContainerObject(i);
			if (child == nullptr)
				continue;

			if (!child->isTangibleObject())
				continue;
			// Skip player creatures, pets, and non-vendor creatures. Vendors
			// are CreatureObjects but are valid decoration targets, so they
			// must remain visible in the picker. Mirrors the canDecorate gate.
			if (child->isPlayerCreature() || child->isPet() || (child->isCreatureObject() && !child->isVendor()))
				continue;

			String name;
			if (child->getCustomObjectName().length() > 0)
				name = child->getCustomObjectName().toString();
			else
				name = child->getDisplayedName();

			if (name.isEmpty())
				name = "(unnamed item)";

			box->addMenuItem(name, child->getObjectID());
			++items;
		}

		if (items == 0) {
			player->sendSystemMessage("There are no decoratable items in this room.");
			// Reopen the action panel for the original target so the user isn't stranded.
			if (currentTarget != nullptr)
				sendDecoratingPanel(player, currentTarget);
			return;
		}

		box->setCallback(new DecoratingPanelSuiCallback(player->getZoneServer()));
		ghost->addSuiBox(box);
		player->sendMessage(box->generateMessage());
	}

private:
	static SceneObject* pickFirstFurnitureInPlayersCell(CreatureObject* player) {
		if (player == nullptr)
			return nullptr;

		ManagedReference<SceneObject*> cell = player->getParent().get();
		if (cell == nullptr || !cell->isCellObject())
			return nullptr;

		int total = cell->getContainerObjectsSize();
		for (int i = 0; i < total; ++i) {
			ManagedReference<SceneObject*> child = cell->getContainerObject(i);
			if (child == nullptr)
				continue;
			if (!child->isTangibleObject())
				continue;
			// Skip player creatures, pets, and non-vendor creatures. Vendors
			// are CreatureObjects but are valid decoration targets.
			if (child->isPlayerCreature() || child->isPet() || (child->isCreatureObject() && !child->isVendor()))
				continue;

			return child;
		}

		return nullptr;
	}
};

#endif //DECORATECOMMAND_H_
