/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef REGENERATIONCOMMAND_H_
#define REGENERATIONCOMMAND_H_

class RegenerationCommand : public QueueCommand {
public:

	RegenerationCommand(const String& name, ZoneProcessServer* server)
		: QueueCommand(name, server) {

	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {

		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		if (!creature->isPlayerCreature())
			return GENERALERROR;

		const int species = creature->getSpecies();

		if (species != CreatureObject::TRANDOSHAN &&
			species != CreatureObject::WEEQUAY &&
			species != CreatureObject::NIKTO &&
			species != CreatureObject::NIGHTSISTER)
			return GENERALERROR;

		CreatureObject* player = cast<CreatureObject*>(creature);

		uint32 buffcrc = BuffCRC::INNATE_BUFF_REGENERATION; // 0xD1514A47

		// Check to see if "innate_regeneration" Cooldown isPast();
		if (!player->checkCooldownRecovery("innate_regeneration")) {
			StringIdChatParameter stringId;

			const Time* cdTime = player->getCooldownTime("innate_regeneration");

			// Returns -time. Multiple by -1 to return positive.
			int timeLeft = floor((float)cdTime->miliDifference() / 1000)*-1;

			stringId.setStringId("@innate:regen_wait"); // You are still recovering from your last regeneration. Command available in %DI seconds.
			stringId.setDI(timeLeft);
			player->sendSystemMessage(stringId);
			return GENERALERROR;
		}

		// Grab the species regeneration skill mod. Some custom species can be
		// allowed in the hard gate before their skill mods are fully wired.
		// SR (#924): the Weequay, Nikto and Nightsister get regeneration from server code only, with no edit to
		// skills.iff, so for them a missing mod counts as 1, the Trandoshan's value. This also overrides a mod
		// deliberately set to 0 for these three species.
		int regenMod = player->getSkillMod("private_innate_regeneration");
		if (regenMod <= 0) {
			if (species == CreatureObject::WEEQUAY ||
				species == CreatureObject::NIKTO ||
				species == CreatureObject::NIGHTSISTER) {
				regenMod = 1;
			}
		}
		float regenFoodBuff = player->getSkillMod("enhanced_regen");
		float regenBuffMod = 0;

		if (regenFoodBuff > 0) {
			if (regenFoodBuff > 100)
				regenFoodBuff = 100;
			regenBuffMod = ((regenFoodBuff / 100 ) * 175);
		}
		// Base modifier of 175, multiplied by the species skill mod, and added to enhancement from Karkan food
		int regenValue = 175 * regenMod + regenBuffMod;

		ManagedReference<Buff*> regenBuff = new Buff(player, buffcrc, 300, BuffType::INNATE); // Duration of 5min

		Locker locker(regenBuff);

		regenBuff->setAttributeModifier(CreatureAttribute::CONSTITUTION, regenValue);

		StringIdChatParameter startMsg;
		startMsg.setStringId("@innate:regen_active"); // You feel your blood course through your veins as your body begins to regenerate.

		regenBuff->setStartMessage(startMsg);

		player->addBuff(regenBuff);
		player->showFlyText("combat_effects", "innate_regeneration", 0, 255, 0); // +Regeneration+
		player->addCooldown("innate_regeneration", 3600 * 1000); // 1 hour reuse time.
		player->removeSkillMod(SkillModManager::TEMPORARYMOD,"enhanced_regen",true);

		return SUCCESS;
	}

};

#endif //REGENERATIONCOMMAND_H_
