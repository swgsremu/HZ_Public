#ifndef AUTOINVITECOMMAND_H_
#define AUTOINVITECOMMAND_H_

#include "server/zone/objects/creature/commands/QueueCommand.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/player/PlayerBitmasks.h"

class AutoInviteCommand : public QueueCommand {
public:
	AutoInviteCommand(const String& name, ZoneProcessServer* server) : QueueCommand(name, server) {
	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const override {
		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		if (!creature->isPlayerCreature())
			return GENERALERROR;

		ManagedReference<PlayerObject*> ghost = creature->getPlayerObject();

		if (ghost == nullptr)
			return GENERALERROR;

		Locker locker(creature);

		if (ghost->isAutoGroupInviteEnabled()) {
			ghost->clearPlayerBit(PlayerBitmasks::AUTO_GROUP_INVITE, true);
			creature->sendSystemMessage("Auto-invite disabled.");
		} else {
			ghost->setPlayerBit(PlayerBitmasks::AUTO_GROUP_INVITE, true);
			creature->sendSystemMessage("Auto-invite enabled. Players who send you a tell with invite will be automatically added to your group.");
		}

		return SUCCESS;
	}
};

#endif // AUTOINVITECOMMAND_H_
