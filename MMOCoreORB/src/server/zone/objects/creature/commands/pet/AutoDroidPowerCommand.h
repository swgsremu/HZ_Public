/*
 * Copyright (c) 2024 - on Wasted Potential Studios.
 * Proprietary code and work not for distribution.
 */

#ifndef AUTODROIDPOWERCOMMAND_H_
#define AUTODROIDPOWERCOMMAND_H_

#include "server/zone/objects/creature/commands/QueueCommand.h"
#include "server/zone/objects/player/PlayerObject.h"

class AutoDroidPowerCommand : public QueueCommand {
public:
	AutoDroidPowerCommand(const String& name, ZoneProcessServer* server)
		: QueueCommand(name, server) {
	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {
		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		if (creature == nullptr || !creature->isPlayerCreature())
			return GENERALERROR;

		ManagedReference<PlayerObject*> ghost = creature->getPlayerObject();
		if (ghost == nullptr)
			return GENERALERROR;

		const UnicodeString trimmedArgs = arguments.trim();

		if (trimmedArgs.isEmpty()) {
			ghost->setAutoDroidPowerEnabled(!ghost->isAutoDroidPowerEnabled());
		} else {
			String args = String::valueOf(trimmedArgs);
			args = args.toLowerCase();

			if (args == "on" || args == "1" || args == "true" || args == "enable" || args == "enabled") {
				ghost->setAutoDroidPowerEnabled(true);
			} else if (args == "off" || args == "0" || args == "false" || args == "disable" || args == "disabled") {
				ghost->setAutoDroidPowerEnabled(false);
			} else {
				creature->sendSystemMessage("Usage: /autodroidpower [on|off]");
				return INVALIDPARAMETERS;
			}
		}

		if (ghost->isAutoDroidPowerEnabled()) {
			creature->sendSystemMessage("Auto droid power enabled.");
		} else {
			creature->sendSystemMessage("Auto droid power disabled.");
		}

		return SUCCESS;
	}
};

#endif /* AUTODROIDPOWERCOMMAND_H_ */
