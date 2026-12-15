/*
 				Copyright <SWGEmu>
		See file COPYING for copying conditions. */

#include "PlayerObjectMenuComponent.h"
#include "server/zone/packets/object/ObjectMenuResponse.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/group/GroupObject.h"
#include "server/zone/objects/player/sessions/MedicalServiceSession.h"
#include "server/zone/objects/scene/SessionFacadeType.h"
#include "server/zone/managers/group/GroupManager.h"
#include "server/zone/managers/player/PlayerManager.h"

void PlayerObjectMenuComponent::fillObjectMenuResponse(SceneObject* sceneObject, ObjectMenuResponse* menuResponse, CreatureObject* player) const {
	if (!sceneObject->isCreatureObject())
		return;

	CreatureObject* creature = cast<CreatureObject*>(sceneObject);
	GroupObject* group = creature->getGroup();
	PlayerObject* ghost = player->getPlayerObject();
	PlayerObject* targetGhost = creature->getPlayerObject();
	ManagedReference<MedicalServiceSession*> medicalSession;

	if (targetGhost != nullptr) {
		medicalSession = targetGhost->getActiveSession(SessionFacadeType::MEDICALSERVICE).castTo<MedicalServiceSession*>();
	}

	if (group != nullptr) {
		if (group->hasMember(player))
			menuResponse->addRadialMenuItem(51, 3, "@sui:teach");
	}

	if (creature->isPlayingMusic()) {
		if (!player->isListening())
			menuResponse->addRadialMenuItem(113, 3, "@radial_performance:listen");
		else
			menuResponse->addRadialMenuItem(115, 3, "@radial_performance:listen_stop");
	} else if (creature->isDancing()) {
		if (!player->isWatching())
			menuResponse->addRadialMenuItem(114, 3, "@radial_performance:watch");
		else
			menuResponse->addRadialMenuItem(116, 3, "@radial_performance:watch_stop");
	}

	// Allow admins to grant divorce to married players
	if (targetGhost != nullptr && targetGhost->isMarried() && ghost != nullptr && ghost->isPrivileged()) {
		menuResponse->addRadialMenuItem(117, 3, "@unity:mnu_divorce"); // "Divorce"
	}

	if (player != creature && targetGhost != nullptr && targetGhost->isAutoGroupInviteEnabled()) {
		GroupObject* targetGroup = creature->getGroup();
		bool canAutoJoin = (targetGroup == nullptr) || (targetGroup->getLeader() == creature);

		if (canAutoJoin)
			menuResponse->addRadialMenuItem(236, 3, "Auto Join Group");
	}

	if (medicalSession != nullptr && medicalSession->isActive()) {
		const byte MEDICAL_ROOT = 230;
		menuResponse->addRadialMenuItem(MEDICAL_ROOT, 3, "Medical Services");

		if (medicalSession->canProvideEnhancements()) {
			menuResponse->addRadialMenuItemToRadialID(MEDICAL_ROOT, 231, 3, "Request Enhancements");

			if (medicalSession->includesResists())
				menuResponse->addRadialMenuItemToRadialID(MEDICAL_ROOT, 232, 3, "Request Enhancements + Resists");

			menuResponse->addRadialMenuItemToRadialID(MEDICAL_ROOT, 233, 3, "Request Entertainer Buffs");
			menuResponse->addRadialMenuItemToRadialID(MEDICAL_ROOT, 234, 3, "Request Pet Buffs");
		}

		menuResponse->addRadialMenuItemToRadialID(MEDICAL_ROOT, 235, 3, "Request Wound Healing");
	}
}

int PlayerObjectMenuComponent::handleObjectMenuSelect(SceneObject* sceneObject, CreatureObject* player, byte selectedID) const {
	ManagedReference<CreatureObject*> ownerPlayer = dynamic_cast<CreatureObject*> (sceneObject);
	PlayerObject* ghost = player->getPlayerObject();
	ManagedReference<MedicalServiceSession*> medicalSession;

	if (ownerPlayer != nullptr) {
		ManagedReference<PlayerObject*> ownerGhost = ownerPlayer->getPlayerObject();

		if (ownerGhost != nullptr)
			medicalSession = ownerGhost->getActiveSession(SessionFacadeType::MEDICALSERVICE).castTo<MedicalServiceSession*>();
	}

	switch (selectedID) {
	case 113:
		player->executeObjectControllerAction(0x5855BB1B, sceneObject->getObjectID(), ""); // listen
		break;
	case 115:
		player->executeObjectControllerAction(0xC2E4D4D0, sceneObject->getObjectID(), ""); // stoplistening
		break;
	case 114:
		player->executeObjectControllerAction(0xEC93CA43, sceneObject->getObjectID(), ""); // watch
		break;
	case 116:
		player->executeObjectControllerAction(0x6651AD9A, sceneObject->getObjectID(), ""); // stopwatching
		break;
	case 51:
		player->executeObjectControllerAction(0x5041F83A, sceneObject->getObjectID(), ""); // teach
		break;
	case 117:
		if (ghost != nullptr && ghost->isPrivileged()) {
			PlayerManager* playerManager = player->getZoneServer()->getPlayerManager();

			Core::getTaskManager()->executeTask([=] () {
				Locker locker(ownerPlayer);

				playerManager->grantDivorce(ownerPlayer);
			}, "GrantDivorceLambda");
		}
		break;
	case 231:
		if (medicalSession != nullptr && medicalSession->isActive())
			medicalSession->beginEnhancementRequest(player);
		break;
	case 232:
		if (medicalSession != nullptr && medicalSession->isActive() && medicalSession->includesResists())
			medicalSession->beginEnhancementResistRequest(player);
		break;
	case 233:
		if (medicalSession != nullptr && medicalSession->isActive())
			medicalSession->beginEntertainerBuffRequest(player);
		break;
	case 234:
		if (medicalSession != nullptr && medicalSession->isActive())
			medicalSession->beginPetBuffRequest(player);
		break;
	case 235:
		if (medicalSession != nullptr && medicalSession->isActive())
			medicalSession->beginWoundRequest(player);
		break;
	case 236:
		if (ownerPlayer != nullptr && player != ownerPlayer) {
			auto groupManager = GroupManager::instance();
			if (groupManager != nullptr)
				groupManager->autoJoinGroup(ownerPlayer, player);
		}
		break;
	}

	return 0;
}
