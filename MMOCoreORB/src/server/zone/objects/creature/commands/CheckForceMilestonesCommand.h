/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef CHECKFORCEMILESTONESCOMMAND_H_
#define CHECKFORCEMILESTONESCOMMAND_H_

#include "server/zone/managers/jedi/JediManager.h"

class CheckForceMilestonesCommand : public QueueCommand {
public:

	CheckForceMilestonesCommand(const String& name, ZoneProcessServer* server)
		: QueueCommand(name, server) {

	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {

		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		if (!creature->isPlayerCreature()) {
			return INSUFFICIENTPERMISSION;
		}

		JediManager::instance()->checkForceMilestonesCommand(creature);

		return SUCCESS;
	}

};

#endif //CHECKFORCEMILESTONESCOMMAND_H_
