
#include "PetMenuComponent.h"
#include "server/zone/objects/creature/ai/AiAgent.h"
#include "server/zone/objects/creature/ai/DroidObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/packets/object/ObjectMenuResponse.h"
#include "server/zone/objects/intangible/PetControlDevice.h"
#include "server/zone/objects/group/GroupObject.h"
#include "server/zone/managers/creature/PetManager.h"
#include "server/zone/objects/intangible/tasks/PetControlDeviceStoreTask.h"
#include "server/zone/objects/creature/buffs/Buff.h"
#include "server/zone/objects/creature/buffs/BuffType.h"
#include "server/zone/objects/creature/ai/CreatureTemplate.h"
#include "templates/params/creature/CreatureAttribute.h"
#include "server/chat/ChatManager.h"
#include "server/zone/objects/player/sessions/survey/SurveySession.h"
#include "server/zone/objects/tangible/tool/SurveyTool.h"
#include "server/zone/objects/player/sui/SuiWindowType.h"
#include "server/zone/objects/creature/events/TimmaSampleGuard.h"

void PetMenuComponent::fillObjectMenuResponse(SceneObject* sceneObject, ObjectMenuResponse* menuResponse, CreatureObject* player) const {
	if (!sceneObject->isPet())
		return;

	AiAgent* pet = cast<AiAgent*>(sceneObject);

	if (pet->getGroup() != nullptr) {
		ManagedReference<GroupObject*> group = player->getGroup();

		if (group == pet->getGroup()) {
			if (group->getLeader() == player) {
				menuResponse->addRadialMenuItem(40, 3, "@ui_radial:group_kick"); // Kick from Group
				menuResponse->addRadialMenuItemToRadialID(40, 41, 3, "@ui_radial:group_disband" ); // Disband Group
			} else {
				menuResponse->addRadialMenuItem(39, 3, "@ui_radial:group_leave"); // Leave Group
			}
		}
	}

	if (pet->isIncapacitated() && pet->isAttackableBy(player))
		menuResponse->addRadialMenuItem(6, 3, "@ui_radial:combat_death_blow"); // Death Blow

	if (!player->getPlayerObject()->isPrivileged() && pet->getLinkedCreature().get() != player) {
		return;
	}

	menuResponse->addRadialMenuItem(59, 3, "@pet/pet_menu:menu_store"); // Store

	if (pet->getLinkedCreature().get() != player || pet->isDead())
		return;

	ManagedReference<PetControlDevice*> controlDevice = pet->getControlDevice().get().castTo<PetControlDevice*>();

	if( controlDevice == nullptr )
		return;

	PetManager* petManager = pet->getZoneServer()->getPetManager();
	if (petManager == nullptr)
		return;

	// DROIDS
	if( controlDevice->getPetType() == PetManager::DROIDPET ){
		ManagedReference<DroidObject*> droidObject = dynamic_cast<DroidObject*>(controlDevice->getControlledObject());

 		if (pet->isIncapacitated()) {
			menuResponse->addRadialMenuItem(166, 3, "@pet/pet_menu:awaken" );
		// conversable droids still get the Program menu for basic commands
		} else if (pet->getOptionsBitmask() & OptionBitmask::CONVERSE) {
			menuResponse->addRadialMenuItem(132, 3, "@pet/pet_menu:droid_options"); // SERVER_ITEM_OPTIONS
			menuResponse->addRadialMenuItemToRadialID(132, 234, 3, "@pet/pet_menu:menu_recharge" ); // PET_FEED
			menuResponse->addRadialMenuItemToRadialID(132, 242, 3, "Auto Droid Power" );

			menuResponse->addRadialMenuItem(141, 3, "Commands"); // PET_COMMAND (renamed from Program for conversable droids)
			menuResponse->addRadialMenuItemToRadialID(141, 142, 3, "@pet/pet_menu:menu_follow" ); // PET_FOLLOW
			menuResponse->addRadialMenuItemToRadialID(141, 143, 3, "@pet/pet_menu:menu_stay" ); // PET_STAY

			if (droidObject != nullptr && droidObject->isCombatDroid())
				menuResponse->addRadialMenuItemToRadialID(141, 144, 3, "@pet/pet_menu:menu_guard" ); // PET_GUARD

			menuResponse->addRadialMenuItemToRadialID(141, 145, 3, "@pet/pet_menu:menu_friend" ); // PET_FRIEND

			if (droidObject != nullptr && droidObject->isCombatDroid())
				menuResponse->addRadialMenuItemToRadialID(141, 146, 3, "@pet/pet_menu:menu_attack" ); // PET_ATTACK

			menuResponse->addRadialMenuItemToRadialID(141, 147, 3, "@pet/pet_menu:menu_patrol" ); // PET_PATROL
			menuResponse->addRadialMenuItemToRadialID(141, 148, 3, "@pet/pet_menu:menu_get_patrol_point" ); // PET_GET_PATROL_POINT
			menuResponse->addRadialMenuItemToRadialID(141, 149, 3, "@pet/pet_menu:menu_clear_patrol_points" ); // PET_CLEAR_PATROL_POINTS
			menuResponse->addRadialMenuItemToRadialID(141, 150, 3, "@pet/pet_menu:menu_assume_formation_1" ); // PET_ASSUME_FORMATION_1
			menuResponse->addRadialMenuItemToRadialID(141, 151, 3, "@pet/pet_menu:menu_assume_formation_2" ); // PET_ASSUME_FORMATION_2
			menuResponse->addRadialMenuItemToRadialID(141, 158, 3, "@pet/pet_menu:menu_group" ); // PET_GROUP

			if (droidObject != nullptr && droidObject->isCombatDroid() && droidObject->hasRangedWeapon())
				menuResponse->addRadialMenuItemToRadialID(141, 163, 3, "@pet/pet_menu:menu_ranged_attack" );

			menuResponse->addRadialMenuItemToRadialID(141, 164, 3, "@pet/pet_menu:menu_store" );
			menuResponse->addRadialMenuItemToRadialID(141, 165, 3, "@pet/pet_menu:menu_follow_other" );

			if (droidObject != nullptr && droidObject->isPowerDroid()) {
				menuResponse->addRadialMenuItemToRadialID(141, 235, 3, "@pet/pet_menu:menu_recharge_other" );
			}
		} else {
			menuResponse->addRadialMenuItem(132, 3, "@pet/pet_menu:droid_options"); // SERVER_ITEM_OPTIONS
			menuResponse->addRadialMenuItemToRadialID(132, 234, 3, "@pet/pet_menu:menu_recharge" ); // PET_FEED

			menuResponse->addRadialMenuItemToRadialID(132, 242, 3, "Auto Droid Power" );

			menuResponse->addRadialMenuItem(141, 3, "@pet/pet_menu:menu_command_droid"); // PET_COMMAND
			menuResponse->addRadialMenuItemToRadialID(141, 142, 3, "@pet/pet_menu:menu_follow" ); // PET_FOLLOW
			menuResponse->addRadialMenuItemToRadialID(141, 143, 3, "@pet/pet_menu:menu_stay" ); // PET_STAY

			if (droidObject != nullptr && droidObject->isCombatDroid())
				menuResponse->addRadialMenuItemToRadialID(141, 144, 3, "@pet/pet_menu:menu_guard" ); // PET_GUARD

			menuResponse->addRadialMenuItemToRadialID(141, 145, 3, "@pet/pet_menu:menu_friend" ); // PET_FRIEND

			if (droidObject != nullptr && droidObject->isCombatDroid())
				menuResponse->addRadialMenuItemToRadialID(141, 146, 3, "@pet/pet_menu:menu_attack" ); // PET_ATTACK

			menuResponse->addRadialMenuItemToRadialID(141, 147, 3, "@pet/pet_menu:menu_patrol" ); // PET_PATROL
			menuResponse->addRadialMenuItemToRadialID(141, 148, 3, "@pet/pet_menu:menu_get_patrol_point" ); // PET_GET_PATROL_POINT
			menuResponse->addRadialMenuItemToRadialID(141, 149, 3, "@pet/pet_menu:menu_clear_patrol_points" ); // PET_CLEAR_PATROL_POINTS
			menuResponse->addRadialMenuItemToRadialID(141, 150, 3, "@pet/pet_menu:menu_assume_formation_1" ); // PET_ASSUME_FORMATION_1
			menuResponse->addRadialMenuItemToRadialID(141, 151, 3, "@pet/pet_menu:menu_assume_formation_2" ); // PET_ASSUME_FORMATION_2
			menuResponse->addRadialMenuItemToRadialID(141, 158, 3, "@pet/pet_menu:menu_group" ); // PET_GROUP

			if (droidObject != nullptr && droidObject->isCombatDroid() && droidObject->hasRangedWeapon())
				menuResponse->addRadialMenuItemToRadialID(141, 163, 3, "@pet/pet_menu:menu_ranged_attack" );

			menuResponse->addRadialMenuItemToRadialID(141, 164, 3, "@pet/pet_menu:menu_store" );
			menuResponse->addRadialMenuItemToRadialID(141, 165, 3, "@pet/pet_menu:menu_follow_other" );

			if (droidObject != nullptr && droidObject->isPowerDroid()) {
				menuResponse->addRadialMenuItemToRadialID(141, 235, 3, "@pet/pet_menu:menu_recharge_other" );
			}
		}

	// FACTION
	} else if( controlDevice->getPetType() == PetManager::FACTIONPET) {
		// future, if conversion do as droid objects above and not add this menu at all.
		//bool conversingPet = (pet->getOptionsBitmask() & OptionBitmask::CONVERSE);

		menuResponse->addRadialMenuItem(141, 3, "@pet/pet_menu:menu_command"); // PET_COMMAND
		menuResponse->addRadialMenuItemToRadialID(141, 142, 3, "@pet/pet_menu:menu_follow" ); // PET_FOLLOW
		menuResponse->addRadialMenuItemToRadialID(141, 143, 3, "@pet/pet_menu:menu_stay" ); // PET_STAY
		menuResponse->addRadialMenuItemToRadialID(141, 144, 3, "@pet/pet_menu:menu_guard" ); // PET_GUARD
		menuResponse->addRadialMenuItemToRadialID(141, 145, 3, "@pet/pet_menu:menu_friend" ); // PET_FRIEND
		menuResponse->addRadialMenuItemToRadialID(141, 146, 3, "@pet/pet_menu:menu_attack" ); // PET_ATTACK
		menuResponse->addRadialMenuItemToRadialID(141, 147, 3, "@pet/pet_menu:menu_patrol" ); // PET_PATROL
		menuResponse->addRadialMenuItemToRadialID(141, 148, 3, "@pet/pet_menu:menu_get_patrol_point" ); // PET_GET_PATROL_POINT
		menuResponse->addRadialMenuItemToRadialID(141, 149, 3, "@pet/pet_menu:menu_clear_patrol_points" ); // PET_CLEAR_PATROL_POINTS
		menuResponse->addRadialMenuItemToRadialID(141, 150, 3, "@pet/pet_menu:menu_assume_formation_1" ); // PET_ASSUME_FORMATION_1
		menuResponse->addRadialMenuItemToRadialID(141, 151, 3, "@pet/pet_menu:menu_assume_formation_2" ); // PET_ASSUME_FORMATION_2
		menuResponse->addRadialMenuItemToRadialID(141, 158, 3, "@pet/pet_menu:menu_group" ); // PET_GROUP
		menuResponse->addRadialMenuItemToRadialID(141, 163, 3, "@pet/pet_menu:menu_ranged_attack" );
		menuResponse->addRadialMenuItemToRadialID(141, 164, 3, "@pet/pet_menu:menu_store" );
		menuResponse->addRadialMenuItemToRadialID(141, 165, 3, "@pet/pet_menu:menu_follow_other" );

		if( pet->isIncapacitated() ){
			menuResponse->addRadialMenuItem(166, 3, "@pet/pet_menu:awaken" );
		}

	// COMPANIONS (quest hirelings without faction gates)
	} else if (controlDevice->getPetType() == PetManager::COMPANIONPET) {
		bool isSkegla = false;
		bool isTimma = false;
		const CreatureTemplate* companionTemplate = pet->getCreatureTemplate();

		bool isArtum = false;

		if (companionTemplate != nullptr) {
			isSkegla = companionTemplate->getTemplateName() == "companion_skegla";
			isTimma = companionTemplate->getTemplateName() == "companion_timma";
			isArtum = companionTemplate->getTemplateName() == "companion_artum";
		}

		// Use "Commands" instead of @pet/pet_menu:menu_command ("Train") — companions
		// execute radials directly and do not use voice-command training.
		menuResponse->addRadialMenuItem(141, 3, "Commands");
		menuResponse->addRadialMenuItemToRadialID(141, 142, 3, "@pet/pet_menu:menu_follow");
		menuResponse->addRadialMenuItemToRadialID(141, 143, 3, "@pet/pet_menu:menu_stay");
		menuResponse->addRadialMenuItemToRadialID(141, 145, 3, "@pet/pet_menu:menu_friend");
		menuResponse->addRadialMenuItemToRadialID(141, 147, 3, "@pet/pet_menu:menu_patrol");
		menuResponse->addRadialMenuItemToRadialID(141, 148, 3, "@pet/pet_menu:menu_get_patrol_point");
		menuResponse->addRadialMenuItemToRadialID(141, 149, 3, "@pet/pet_menu:menu_clear_patrol_points");
		menuResponse->addRadialMenuItemToRadialID(141, 150, 3, "@pet/pet_menu:menu_assume_formation_1");
		menuResponse->addRadialMenuItemToRadialID(141, 151, 3, "@pet/pet_menu:menu_assume_formation_2");
		menuResponse->addRadialMenuItemToRadialID(141, 158, 3, "@pet/pet_menu:menu_group");
		menuResponse->addRadialMenuItemToRadialID(141, 164, 3, "@pet/pet_menu:menu_store");
		menuResponse->addRadialMenuItemToRadialID(141, 165, 3, "@pet/pet_menu:menu_follow_other");

		if (isSkegla) {
			menuResponse->addRadialMenuItem(167, 3, "Dance");
		} else {
			menuResponse->addRadialMenuItemToRadialID(141, 144, 3, "@pet/pet_menu:menu_guard");
			menuResponse->addRadialMenuItemToRadialID(141, 146, 3, "@pet/pet_menu:menu_attack");
			menuResponse->addRadialMenuItemToRadialID(141, 163, 3, "@pet/pet_menu:menu_ranged_attack");
		}

		menuResponse->addRadialMenuItem(234, 3, "@pet/pet_menu:menu_feed"); // preferred meal heal

		if (isTimma)
			menuResponse->addRadialMenuItem(168, 3, "Sample");

		if (isArtum && pet->getLinkedCreature().get() == player)
			menuResponse->addRadialMenuItem(169, 3, "Speak");

	// CREATURES
	} else if( controlDevice->getPetType() == PetManager::CREATUREPET ){
		menuResponse->addRadialMenuItem(234, 3, "@pet/pet_menu:menu_feed" ); // PET_FEED

		menuResponse->addRadialMenuItem(141, 3, "@pet/pet_menu:menu_command"); // PET_COMMAND

		if( player->hasSkill( "outdoors_creaturehandler_novice" ) ){
			menuResponse->addRadialMenuItemToRadialID(141, 142, 3, "@pet/pet_menu:menu_follow" ); // PET_FOLLOW
			menuResponse->addRadialMenuItemToRadialID(141, 146, 3, "@pet/pet_menu:menu_attack" ); // PET_ATTACK
			menuResponse->addRadialMenuItemToRadialID(141, 164, 3, "@pet/pet_menu:menu_store" );
		}

		if( player->hasSkill( "outdoors_creaturehandler_training_01" ) ){
			menuResponse->addRadialMenuItemToRadialID(141, 143, 3, "@pet/pet_menu:menu_stay" ); // PET_STAY
		}

		if( player->hasSkill( "outdoors_creaturehandler_training_02" ) ){
			menuResponse->addRadialMenuItemToRadialID(141, 144, 3, "@pet/pet_menu:menu_guard" ); // PET_GUARD
		}

		if( player->hasSkill( "outdoors_creaturehandler_training_03" ) ){
			menuResponse->addRadialMenuItemToRadialID(141, 147, 3, "@pet/pet_menu:menu_patrol" ); // PET_PATROL
			menuResponse->addRadialMenuItemToRadialID(141, 148, 3, "@pet/pet_menu:menu_get_patrol_point" ); // PET_GET_PATROL_POINT
			menuResponse->addRadialMenuItemToRadialID(141, 149, 3, "@pet/pet_menu:menu_clear_patrol_points" ); // PET_CLEAR_PATROL_POINTS
		}

		if( player->hasSkill( "outdoors_creaturehandler_training_04" ) ){
			menuResponse->addRadialMenuItemToRadialID(141, 150, 3, "@pet/pet_menu:menu_assume_formation_1" ); // PET_ASSUME_FORMATION_1
			menuResponse->addRadialMenuItemToRadialID(141, 151, 3, "@pet/pet_menu:menu_assume_formation_2" ); // PET_ASSUME_FORMATION_2
		}

		if( player->hasSkill( "outdoors_creaturehandler_healing_01" ) ){
			menuResponse->addRadialMenuItemToRadialID(141, 154, 3, "@pet/pet_menu:menu_trick_1" ); // PET_TRICK_1
		}

		if( player->hasSkill( "outdoors_creaturehandler_healing_03" ) ){
			menuResponse->addRadialMenuItemToRadialID(141, 155, 3, "@pet/pet_menu:menu_trick_2" ); // PET_TRICK_2
		}

		if( player->hasSkill( "outdoors_creaturehandler_support_01" ) ){
			menuResponse->addRadialMenuItemToRadialID(141, 158, 3, "@pet/pet_menu:menu_group" ); // PET_GROUP
		}

		if( player->hasSkill( "outdoors_creaturehandler_support_02" ) ){
			menuResponse->addRadialMenuItemToRadialID(141, 165, 3, "@pet/pet_menu:menu_follow_other" );
		}

		if( player->hasSkill( "outdoors_creaturehandler_support_03" ) ){
			menuResponse->addRadialMenuItemToRadialID(141, 145, 3, "@pet/pet_menu:menu_friend" ); // PET_FRIEND
		}

		if( player->hasSkill( "outdoors_creaturehandler_taming_03" ) && pet->hasSpecialAttack(1) ){
			menuResponse->addRadialMenuItemToRadialID(141, 161, 3, "@pet/pet_menu:menu_specialattack_one" ); // PET_SPECIAL_ATTACK_ONE
		}

		if( player->hasSkill( "outdoors_creaturehandler_taming_04" ) && pet->hasSpecialAttack(2) ){
			menuResponse->addRadialMenuItemToRadialID(141, 162, 3, "@pet/pet_menu:menu_specialattack_two" ); // PET_SPECIAL_ATTACK_TWO
		}

		if( player->hasSkill( "outdoors_creaturehandler_master" ) ){
			if (pet->hasRangedWeapon()) {
				menuResponse->addRadialMenuItemToRadialID(141, 163, 3, "@pet/pet_menu:menu_ranged_attack" );
			}

			menuResponse->addRadialMenuItemToRadialID(141, 152, 3, "@pet/pet_menu:menu_transfer" ); // PET_TRANSFER
		}

		if( player->hasSkill( "outdoors_creaturehandler_support_04") && !controlDevice->isTrainedAsMount() && petManager->checkMountEligibility(controlDevice) == PetManager::CANBEMOUNTTRAINED){
			menuResponse->addRadialMenuItemToRadialID(141, 207, 3, "@pet/pet_menu:menu_train_mount" ); // Train Pet As A Mount
		}

		if( pet->isIncapacitated() ){
			menuResponse->addRadialMenuItem(166, 3, "@pet/pet_menu:awaken" );
		}

		if (controlDevice->isTrainedAsMount() && !pet->isDead() && !pet->isIncapacitated()) {
			Reference<SceneObject*> rider = pet->getSlottedObject("rider");

			if (rider == nullptr) {
				menuResponse->addRadialMenuItem(205, 3, "@pet/pet_menu:menu_mount"); // Climb Aboard Pet
			} else {
				menuResponse->addRadialMenuItem(206, 3, "@pet/pet_menu:menu_dismount"); // Climb Off Of Pet
			}
		}

	}

}

int PetMenuComponent::handleObjectMenuSelect(SceneObject* sceneObject, CreatureObject* player, byte selectedID) const {
	if (!sceneObject->isPet() || player == nullptr)
		return 0;

	AiAgent* pet = cast<AiAgent*>(sceneObject);
	ManagedReference<CreatureObject*> owner = pet->getLinkedCreature().get();

	if (!player->getPlayerObject()->isPrivileged() && owner != player)
		return 0;

	Locker crossLocker(pet, player);

	ManagedReference<PetControlDevice*> petControlDevice = pet->getControlDevice().get().castTo<PetControlDevice*>();

	if (petControlDevice == nullptr)
		return 0;

	PetManager* petManager = pet->getZoneServer()->getPetManager();
	if (petManager == nullptr)
		return 0;

	Locker locker(petControlDevice);

	// Store
	if (selectedID == 59) {
		Reference<PetControlDeviceStoreTask*> storeTask = new PetControlDeviceStoreTask(petControlDevice, player, false);

		if (storeTask != nullptr)
			storeTask->execute();

		return 0;
	}

	if (owner != player)
		return 0;

	// Conversable droids and quest companions execute commands directly (no training/voice command needed)
	// Non-conversable droids and faction pets use training mode (set command, then speak voice command)
	bool isConverseDroid = (pet->getOptionsBitmask() & OptionBitmask::CONVERSE);
	bool useDirectPetCommands = isConverseDroid || petControlDevice->getPetType() == PetManager::COMPANIONPET;
	String playerArg = String::valueOf(player->getObjectID());

	// NOTE: Do NOT pre-clear CONVERSING state here. The CONVERSING case in setDestination()
	// does nothing for non-ESCORT droids (droid stays frozen in place), which is ideal while
	// the command is queued. Each pet command handles its own state transition:
	//   - PetStayCommand calls setOblivious() directly
	//   - PetFollowCommand sets FOLLOWING (handles CONVERSING/OBLIVIOUS states)
	// Pre-clearing to OBLIVIOUS causes a race condition: the AI tick fires before the queued
	// command executes and sees OBLIVIOUS + old home location, triggering PATHING_HOME.

	switch(selectedID) {
	case 142: // Follow
		if (useDirectPetCommands) {
			petManager->enqueuePetCommand(player, pet, STRING_HASHCODE("petfollow"), playerArg, true);
		} else {
			petControlDevice->setTrainingCommand( PetManager::FOLLOW );
		}
		break;
	case 143: // Stay
		if (useDirectPetCommands) {
			petManager->enqueuePetCommand(player, pet, STRING_HASHCODE("petstay"), playerArg, true);
		} else {
			petControlDevice->setTrainingCommand( PetManager::STAY );
		}
		break;
	case 144: // Guard
		if (useDirectPetCommands) {
			petManager->enqueuePetCommand(player, pet, STRING_HASHCODE("petguard"), playerArg, true);
		} else {
			petControlDevice->setTrainingCommand( PetManager::GUARD );
		}
		break;
	case 145: // Friend
		if (useDirectPetCommands) {
			petManager->enqueueOwnerOnlyPetCommand(player, pet, STRING_HASHCODE("petfriend"), "");
		} else {
			petControlDevice->setTrainingCommand( PetManager::FRIEND );
		}
		break;
	case 146: // Attack
		if (useDirectPetCommands) {
			petManager->enqueuePetCommand(player, pet, STRING_HASHCODE("petattack"), playerArg, false);
		} else {
			petControlDevice->setTrainingCommand( PetManager::ATTACK );
		}
		break;
	case 147: // Patrol
		if (useDirectPetCommands) {
			petManager->enqueuePetCommand(player, pet, STRING_HASHCODE("petpatrol"), playerArg, true);
		} else {
			petControlDevice->setTrainingCommand( PetManager::PATROL );
		}
		break;
	case 148: // Get Patrol Point
		if (useDirectPetCommands) {
			petManager->enqueuePetCommand(player, pet, STRING_HASHCODE("petgetpatrolpoint"), playerArg, true);
		} else {
			petControlDevice->setTrainingCommand( PetManager::GETPATROLPOINT );
		}
		break;
	case 149: // Clear Patrol Points
		if (useDirectPetCommands) {
			petManager->enqueuePetCommand(player, pet, STRING_HASHCODE("petclearpatrolpoints"), playerArg, true);
		} else {
			petControlDevice->setTrainingCommand( PetManager::CLEARPATROLPOINTS );
		}
		break;
	case 150: // Wedge Formation
		if (useDirectPetCommands) {
			petManager->enqueuePetCommand(player, pet, STRING_HASHCODE("petformation"), "1 " + playerArg, true);
		} else {
			petControlDevice->setTrainingCommand( PetManager::FORMATION1 );
		}
		break;
	case 151: // Column Formation
		if (useDirectPetCommands) {
			petManager->enqueuePetCommand(player, pet, STRING_HASHCODE("petformation"), "2 " + playerArg, true);
		} else {
			petControlDevice->setTrainingCommand( PetManager::FORMATION2 );
		}
		break;
	case 152: // Transfer
		if (useDirectPetCommands) {
			petManager->enqueueOwnerOnlyPetCommand(player, pet, STRING_HASHCODE("pettransfer"), "");
		} else {
			petControlDevice->setTrainingCommand( PetManager::TRANSFER );
		}
		break;
	case 154: // Trick 1
		if (useDirectPetCommands) {
			petManager->enqueuePetCommand(player, pet, STRING_HASHCODE("pettrick"), "1 " + playerArg, true);
		} else {
			petControlDevice->setTrainingCommand( PetManager::TRICK1 );
		}
		break;
	case 155: // Trick 2
		if (useDirectPetCommands) {
			petManager->enqueuePetCommand(player, pet, STRING_HASHCODE("pettrick"), "2 " + playerArg, true);
		} else {
			petControlDevice->setTrainingCommand( PetManager::TRICK2 );
		}
		break;
	case 158: // Group
		if (useDirectPetCommands) {
			petManager->enqueueOwnerOnlyPetCommand(player, pet, STRING_HASHCODE("petgroup"), "");
		} else {
			petControlDevice->setTrainingCommand( PetManager::GROUP );
		}
		break;
	case 161: // Special Attack 1
		if (useDirectPetCommands) {
			petManager->enqueuePetCommand(player, pet, STRING_HASHCODE("petspecialattack"), "1 " + playerArg, false);
		} else {
			petControlDevice->setTrainingCommand( PetManager::SPECIAL_ATTACK1 );
		}
		break;
	case 162: // Special Attack 2
		if (useDirectPetCommands) {
			petManager->enqueuePetCommand(player, pet, STRING_HASHCODE("petspecialattack"), "2 " + playerArg, false);
		} else {
			petControlDevice->setTrainingCommand( PetManager::SPECIAL_ATTACK2 );
		}
		break;
	case 163: // Ranged Attack
		if (useDirectPetCommands) {
			petManager->enqueuePetCommand(player, pet, STRING_HASHCODE("petrangedattack"), playerArg, true);
		} else {
			petControlDevice->setTrainingCommand( PetManager::RANGED_ATTACK );
		}
		break;
	case 164: // Store
		if (useDirectPetCommands) {
			petManager->enqueueOwnerOnlyPetCommand(player, pet, STRING_HASHCODE("petstore"), "");
		} else {
			petControlDevice->setTrainingCommand( PetManager::STORE );
		}
		break;
	case 165: // Follow Other
		if (useDirectPetCommands) {
			petManager->enqueuePetCommand(player, pet, STRING_HASHCODE("petfollow"), playerArg, false);
		} else {
			petControlDevice->setTrainingCommand( PetManager::FOLLOWOTHER );
		}
		break;
	case 166: // Incapacitation Recovery
		petManager->enqueueOwnerOnlyPetCommand(player, pet, STRING_HASHCODE("petrecover"), "");
		break;
	case 167: { // Companion dance buff (Skegla)
		if (petControlDevice->getPetType() != PetManager::COMPANIONPET)
			return 0;

		const CreatureTemplate* companionTemplate = pet->getCreatureTemplate();

		if (companionTemplate == nullptr || companionTemplate->getTemplateName() != "companion_skegla")
			return 0;

		const uint32 mindCrc = 0x11C1772E; // performance_enhance_dance_mind
		const uint32 focusCrc = 0x2E77F586; // performance_enhance_music_focus
		const uint32 willCrc = 0x3EC6FCB6; // performance_enhance_music_willpower
		const int duration = 1800; // 30 minutes
		const int amount = 500;

		if (player->hasBuff(mindCrc))
			player->removeBuff(mindCrc);
		if (player->hasBuff(focusCrc))
			player->removeBuff(focusCrc);
		if (player->hasBuff(willCrc))
			player->removeBuff(willCrc);

		ManagedReference<Buff*> mindBuff = new Buff(player, mindCrc, duration, BuffType::PERFORMANCE);
		{
			Locker buffLocker(mindBuff);
			mindBuff->setAttributeModifier(CreatureAttribute::MIND, amount);
			player->addBuff(mindBuff);
		}

		ManagedReference<Buff*> focusBuff = new Buff(player, focusCrc, duration, BuffType::PERFORMANCE);
		{
			Locker buffLocker(focusBuff);
			focusBuff->setAttributeModifier(CreatureAttribute::FOCUS, amount);
			player->addBuff(focusBuff);
		}

		ManagedReference<Buff*> willBuff = new Buff(player, willCrc, duration, BuffType::PERFORMANCE);
		{
			Locker buffLocker(willBuff);
			willBuff->setAttributeModifier(CreatureAttribute::WILLPOWER, amount);
			player->addBuff(willBuff);
		}

		pet->doAnimation("dance_1");
		player->sendSystemMessage("Skegla dances for you, refreshing your mind for 30 minutes.");
		break;
	}
	case 168: { // Timma: run /sample on the resource selected in the owner's survey tool
		if (petControlDevice->getPetType() != PetManager::COMPANIONPET)
			return 0;

		const CreatureTemplate* companionTemplate = pet->getCreatureTemplate();

		if (companionTemplate == nullptr || companionTemplate->getTemplateName() != "companion_timma")
			return 0;

		ManagedReference<SurveySession*> session = player->getActiveSession(SessionFacadeType::SURVEY).castTo<SurveySession*>();

		if (session == nullptr || session->getOpenSurveyTool() == nullptr) {
			player->sendSystemMessage("Use your survey tool and choose a resource. Timma samples whatever that tool is searching for.");
			return 0;
		}

		String resName = session->getLastResourceSampleName();

		if (resName.isEmpty()) {
			player->sendSystemMessage("Survey that resource once so Timma can see which one the tool is searching for. Then ask him to sample.");
			return 0;
		}

		if (player->getPendingTask("sample") != nullptr) {
			player->sendSystemMessage("Timma is already sampling. Stand up when you want him to stop.");
			return 0;
		}

		session->setActiveSurveyTool(session->getOpenSurveyTool().get());
		session->setCompanionSampleRateBonus(90);
		session->startSample(resName);

		bool started = player->getPendingTask("sample") != nullptr;
		PlayerObject* ghost = player->getPlayerObject();
		bool minigame = ghost != nullptr && (ghost->hasSuiBoxWindowType(SuiWindowType::SURVEY_TOOL_CONCENTRATED_MINIGAME)
				|| ghost->hasSuiBoxWindowType(SuiWindowType::SURVEY_TOOL_CONCENTRATED_MINIGAME2));

		if (!started && !minigame) {
			session->setCompanionSampleRateBonus(0);
			return 0;
		}

		TimmaSampleGuard::arm(player, pet, resName);

		pet->doAnimation("manipulate_medium");

		if (player->getZoneServer() != nullptr && player->getZoneServer()->getChatManager() != nullptr)
			player->getZoneServer()->getChatManager()->broadcastChatMessage(pet, UnicodeString("I do the dirt. You stay still."), 0, 0, 0);

		player->sendSystemMessage("Timma runs /sample on " + resName + " with +90 sample rate. He keeps sampling until you stand up.");
		break;
	}
	case 169: { // Artum Wilder: Syndicate bounty brief
		if (petControlDevice->getPetType() != PetManager::COMPANIONPET)
			return 0;

		const CreatureTemplate* companionTemplate = pet->getCreatureTemplate();

		if (companionTemplate == nullptr || companionTemplate->getTemplateName() != "companion_artum")
			return 0;

		pet->setConvoTemplate("artumSyndicateConvoTemplate");

		if (!pet->sendConversationStartTo(player))
			player->sendSystemMessage("Artum will not talk right now.");

		break;
	}
	case 207: // Train Pet As A Mount
		if (petControlDevice->getPetType() != PetManager::CREATUREPET) {
			return 0;
		}
		petControlDevice->trainAsMount(player);
		break;
	case 234: // Recharge/Feed
		if (petControlDevice->getPetType() == PetManager::DROIDPET) {
			petManager->enqueueOwnerOnlyPetCommand(player, pet, STRING_HASHCODE("petrecharge"), "");
		} else if (petControlDevice->getPetType() == PetManager::CREATUREPET || petControlDevice->getPetType() == PetManager::COMPANIONPET) {
			petManager->enqueueOwnerOnlyPetCommand(player, pet, STRING_HASHCODE("petfeed"), "");
		}
		break;
	case 235: // Recharge Other
		if (isConverseDroid) {
			petManager->enqueuePetCommand(player, pet, STRING_HASHCODE("petrechargeother"), "", false);
		} else {
			petControlDevice->setTrainingCommand( PetManager::RECHARGEOTHER );
		}
		break;
	default:
		break;
	}

	return 0;
}
