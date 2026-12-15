#ifndef DEMOTELEADERCOMMAND_H_
#define DEMOTELEADERCOMMAND_H_

#include "server/zone/objects/scene/SceneObject.h"
#include "server/zone/objects/group/GroupObject.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/chat/ChatManager.h"

class DemoteLeaderCommand : public QueueCommand {
public:
	DemoteLeaderCommand(const String& name, ZoneProcessServer* server) : QueueCommand(name, server) {
	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {
		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		ZoneServer* zoneServer = server->getZoneServer();

		if (zoneServer == nullptr)
			return GENERALERROR;

		ManagedReference<GroupObject*> group = creature->getGroup();

		if (group == nullptr) {
			creature->sendSystemMessage("You are not in a group.");
			return GENERALERROR;
		}

		// Only the primary leader (index 0) can demote
		Locker glock(group);

		Reference<CreatureObject*> primaryLeader = group->getLeader();

		if (primaryLeader == nullptr || primaryLeader->getObjectID() != creature->getObjectID()) {
			creature->sendSystemMessage("Only the group founder can demote leaders.");
			return GENERALERROR;
		}

		// Find the target player
		bool galaxyWide = ConfigManager::instance()->getBool("Core3.PlayerManager.GalaxyWideGrouping", false);
		ManagedReference<CreatureObject*> tarCreo = nullptr;

		StringTokenizer args(arguments.toString());

		if (galaxyWide && args.hasMoreTokens()) {
			String firstName;
			args.getStringToken(firstName);

			if (firstName != "") {
				ChatManager* chatManager = zoneServer->getChatManager();

				if (chatManager == nullptr)
					return GENERALERROR;

				tarCreo = chatManager->getPlayer(firstName);
			}
		} else {
			ManagedReference<SceneObject*> object = zoneServer->getObject(target);

			if (object == nullptr || !object->isCreatureObject())
				return GENERALERROR;

			tarCreo = object->asCreatureObject();
		}

		if (tarCreo == nullptr || !tarCreo->isPlayerCreature()) {
			creature->sendSystemMessage("Invalid target.");
			return GENERALERROR;
		}

		// Cannot demote yourself (the primary leader)
		if (tarCreo->getObjectID() == creature->getObjectID()) {
			creature->sendSystemMessage("You cannot demote yourself.");
			return GENERALERROR;
		}

		// Target must be a co-leader
		if (!group->isLeader(tarCreo)) {
			creature->sendSystemMessage("That player is not a group leader.");
			return GENERALERROR;
		}

		// Demote them
		group->removeLeader(tarCreo->getObjectID());

		// Notify the demoted player
		tarCreo->sendSystemMessage("You are no longer a group leader.");

		// Notify the rest of the group
		StringIdChatParameter message;
		message.setStringId("group", "new_leader"); // reuse existing string
		// Send a custom message instead
		String demoteMsg = tarCreo->getFirstName() + " is no longer a group leader.";

		for (int i = 0; i < group->getGroupSize(); ++i) {
			Reference<CreatureObject*> member = group->getGroupMember(i);

			if (member == nullptr || !member->isPlayerCreature())
				continue;

			if (member->getObjectID() == tarCreo->getObjectID())
				continue;

			member->sendSystemMessage(demoteMsg);
		}

		return SUCCESS;
	}
};

#endif //DEMOTELEADERCOMMAND_H_
