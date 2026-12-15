/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef INNATECOMMAND_H_
#define INNATECOMMAND_H_

class InnateCommand : public QueueCommand {
public:

	InnateCommand(const String& name, ZoneProcessServer* server)
		: QueueCommand(name, server) {

	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {

		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		String innateCommand;

		try {
			UnicodeTokenizer tokenizer(arguments);
			tokenizer.getStringToken(innateCommand);

			innateCommand = innateCommand.toLowerCase();
		} catch (Exception& e) {
			return INVALIDPARAMETERS;
		}

		ManagedReference<PlayerObject*> ghost = creature->getPlayerObject();

		if (ghost == nullptr)
			return GENERALERROR;

		String innateName;

		if (innateCommand == "vitalize")
			innateName = "@innate:vit"; //vitalize
		else if (innateCommand == "equilibrium")
			innateName = "@innate:equil"; //equilibrium
		else if (innateCommand == "regeneration")
			innateName = "@innate:regen"; //regeneration
		else if (innateCommand == "wookieeroar")
			innateName = "@innate:roar"; //wookiee roar
		else
			return INVALIDPARAMETERS;

		if (!ghost->hasAbility(innateCommand)) {
			StringIdChatParameter stringId;
			stringId.setStringId("@innate:innate_na"); // Innate Command parameter '%TO' is not available for your species.
			stringId.setTO(innateName);

			creature->sendSystemMessage(stringId);

			return GENERALERROR;
		}

		// Pass the target on: Wookiee Roar needs one, and the other three ignore it.
		creature->executeObjectControllerAction(innateCommand.hashCode(), target, "");

		return SUCCESS;
	}

};

#endif //INNATECOMMAND_H_
