#ifndef GUILDCONTROLDEVICEMENUCOMPONENT_H_
#define GUILDCONTROLDEVICEMENUCOMPONENT_H_

#include "server/zone/objects/scene/components/ObjectMenuComponent.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/guild/GuildObject.h"
#include "server/zone/managers/guild/GuildManager.h"
#include "server/zone/ZoneServer.h"
#include "server/zone/packets/object/ObjectMenuResponse.h"

class GuildControlDeviceMenuComponent : public ObjectMenuComponent {
public:
	void fillObjectMenuResponse(SceneObject* sceneObject, ObjectMenuResponse* menuResponse, CreatureObject* player) const {
		ManagedReference<GuildObject*> guildObject = player->getGuildObject().get();

		if (guildObject == nullptr)
			return;

		if (!guildObject->hasMember(player->getObjectID()))
			return;

		// Add default Examine/Destroy
		ObjectMenuComponent::fillObjectMenuResponse(sceneObject, menuResponse, player);

		menuResponse->addRadialMenuItem(20, 3, "Guild Management");
		menuResponse->addRadialMenuItemToRadialID(20, 68, 3, "Guild Information");
		menuResponse->addRadialMenuItemToRadialID(20, 69, 3, "Guild Members");
		menuResponse->addRadialMenuItemToRadialID(20, 70, 3, "Sponsored Members");
		menuResponse->addRadialMenuItemToRadialID(20, 71, 3, "Sponsor Player");
		menuResponse->addRadialMenuItemToRadialID(20, 72, 3, "Guild Enemies");
	}

	int handleObjectMenuSelect(SceneObject* sceneObject, CreatureObject* player, byte selectedID) const {
		ManagedReference<GuildObject*> guildObject = player->getGuildObject().get();

		if (guildObject == nullptr) {
			player->sendSystemMessage("You are not in a guild.");
			return 1;
		}

		ManagedReference<GuildManager*> guildManager = sceneObject->getZoneServer()->getGuildManager();

		if (guildManager == nullptr)
			return 1;

		switch (selectedID) {
		case 20: // Guild Management (Use) - default to member list
		case 69: // Guild Members
			guildManager->sendGuildMemberListTo(player, guildObject, sceneObject);
			return 0;
		case 68: // Guild Information
			guildManager->sendGuildInformationTo(player, guildObject, sceneObject);
			return 0;
		case 70: // Sponsored Members
			guildManager->sendGuildSponsoredListTo(player, guildObject, sceneObject);
			return 0;
		case 71: // Sponsor Player
			guildManager->sendGuildSponsorTo(player, guildObject, sceneObject);
			return 0;
		case 72: // Guild Enemies
			guildManager->sendGuildWarStatusTo(player, guildObject, sceneObject);
			return 0;
		default:
			return ObjectMenuComponent::handleObjectMenuSelect(sceneObject, player, selectedID);
		}
	}
};

#endif
