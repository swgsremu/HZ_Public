/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef MAKELEADERCOMMAND_H_
#define MAKELEADERCOMMAND_H_

#include "server/zone/objects/scene/SceneObject.h"
#include "server/zone/objects/group/GroupObject.h"
#include "server/zone/managers/group/GroupManager.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/chat/ChatManager.h"


class MakeLeaderCommand : public QueueCommand {
public:
	MakeLeaderCommand(const String& name, ZoneProcessServer* server) : QueueCommand(name, server) {
	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {
		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		ZoneServer* zoneServer = server->getZoneServer();

		if (zoneServer == nullptr)
			return GENERALERROR;

		bool galaxyWide = ConfigManager::instance()->getBool("Core3.PlayerManager.GalaxyWideGrouping", false);

		ManagedReference<CreatureObject*> tarCreo = nullptr;

		StringTokenizer args(arguments.toString());

		String firstArg;
		String secondArg;

		if (args.hasMoreTokens())
			args.getStringToken(firstArg);

		if (args.hasMoreTokens())
			args.getStringToken(secondArg);

		String firstLower = firstArg.toLowerCase();
		String secondLower = secondArg.toLowerCase();

		bool coLeaderMode = (firstLower == "promote" || secondLower == "promote");

		// The name argument is whichever token isn't the mode flag. If the
		// first token IS "promote", the name (if any) is the second token;
		// otherwise it's the first. An empty targetName falls back to the
		// selected target below.
		String targetName = (firstLower == "promote") ? secondArg : firstArg;

		if (galaxyWide && targetName != "") {
			ChatManager* chatManager = zoneServer->getChatManager();

			if (chatManager == nullptr)
				return GENERALERROR;

			tarCreo = chatManager->getPlayer(targetName);
		} else {
			ManagedReference<SceneObject*> object = zoneServer->getObject(target);

			if (object == nullptr || !object->isCreatureObject())
				return GENERALERROR;

			tarCreo = object->asCreatureObject();
		}

		if (tarCreo == nullptr || !tarCreo->isPlayerCreature())
			return GENERALERROR;

		ManagedReference<GroupObject*> group = creature->getGroup();

		if (group == nullptr)
			return GENERALERROR;

		if (!group->isLeader(creature)) {
			creature->sendSystemMessage("@group:must_be_leader");
			return GENERALERROR;
		}

		if (coLeaderMode) {
			if (group->isLeader(tarCreo)) {
				creature->sendSystemMessage("That player is already a group leader.");
				return GENERALERROR;
			}
		} else {
			if (tarCreo->getObjectID() == group->getLeaderID()) {
				creature->sendSystemMessage("That player is already the group leader.");
				return GENERALERROR;
			}
		}

		Reference<CreatureObject*> leaderRef = creature;

		Core::getTaskManager()->executeTask([group, leaderRef, tarCreo, coLeaderMode]() {
			if (group == nullptr || leaderRef == nullptr || tarCreo == nullptr)
				return;

			GroupManager* groupManager = GroupManager::instance();

			if (groupManager == nullptr)
				return;

			Locker locker(group);

			if (coLeaderMode)
				groupManager->promoteCoLeader(group, leaderRef, tarCreo);
			else
				groupManager->makeLeader(group, leaderRef, tarCreo);
		}, "MakeGroupLeaderLambda");

		return SUCCESS;
	}

};

#endif //MAKELEADERCOMMAND_H_

