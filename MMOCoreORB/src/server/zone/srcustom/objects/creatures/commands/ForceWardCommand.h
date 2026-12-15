#ifndef FORCEWARDCOMMAND_H_
#define FORCEWARDCOMMAND_H_

#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/creature/buffs/Buff.h"
#include "server/zone/objects/creature/buffs/BuffType.h"

// ExtractionMod -- Force Ward (Powers rework Phase 2): a Force Powers master
// defensive self-buff "panic button". A fired self-buff (6s) carrying three
// universal Stage-1 primary defense mods, all surviving intimidate (Stage-1 has
// no isIntimidated gate; see docs/knowledge-base/combat-defense-modifiers-reference.md
// sections 2a/3/8):
//   dodge_attack    +75 -- Stage-1, universal vs any attacker weapon, added ABOVE
//                          the 125 hardcap (the pikatta "Adv Dodge" mod path).
//   melee_defense   +50 -- Stage-1 vs melee attackers (inside the level+mods cap).
//   ranged_defense  +50 -- Stage-1 vs ranged attackers (inside the level+mods cap).
// All values are within the +/-125 BUFF skill-mod bucket cap, so each lands full.
// Unlike Saber Ward, Force Ward carries NO saber-defender-only mods (no
// saber_block/lightsaber_toughness) -- it is a pure Force-discipline buff, usable
// with or without a saber drawn. Cloned from SaberWardCommand.h.
//
// Why a C++ QueueCommand and NOT "pure Lua": Core3/SR2 has no Lua command
// framework. A brand-new player verb must be a C++ class registered in
// SRCommandConfigManager (registerSrCommands + registerSpecialSrCommands ->
// createCommand) so the server gets a CRC, PLUS a client command_table_ground.iff
// row so the client computes and sends the same CRC. Both halves are required.
class ForceWardCommand : public QueueCommand {
public:
	ForceWardCommand(const String& name, ZoneProcessServer* server) : QueueCommand(name, server) {
	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {
		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		if (!creature->isPlayerCreature())
			return GENERALERROR;

		// Defense-in-depth: the engine already gates this verb on the "forceward"
		// characterAbility, granted to Force Powers masters in awardSkill, so a
		// non-Jedi cannot reach here. Verify anyway in case it is granted otherwise.
		PlayerObject* ghost = creature->getPlayerObject();

		if (ghost == nullptr || !ghost->isJedi()) {
			creature->sendSystemMessage("Only a Jedi can call upon the Force Ward.");
			return GENERALERROR;
		}

		// 60-second cooldown (vanilla checkCooldownRecovery/addCooldown pattern).
		// Transient -- resets on relog, acceptable for v1; persist via the player's
		// cooldown ODB later if PvP relog-reset abuse appears.
		if (!creature->checkCooldownRecovery("forceward")) {
			uint32 remain = 0;
			auto cooldownTime = creature->getCooldownTime("forceward");

			if (cooldownTime != nullptr) {
				Time now;
				remain = now.miliDifference(*cooldownTime) / 1000;
			}

			String msg = "Force Ward is still gathering its strength.";

			if (remain > 0) {
				String timeStr = remain >= 60
					? String::valueOf((int) (remain / 60)) + "m " + String::valueOf((int) (remain % 60)) + "s"
					: String::valueOf((int) remain) + "s";
				msg = "Force Ward is still gathering its strength. Ready in " + timeStr + ".";
			}

			creature->sendSystemMessage(msg);
			return GENERALERROR;
		}

		// One BuffType::SKILL buff (6s) carrying all three primary-defense mods.
		// Single buff = one buff-bar icon + one expiry; auto-removes on expiry.
		// Re-cast clears any lingering instance.
		uint32 wardHash = String("force_ward").hashCode();

		if (creature->hasBuff(wardHash))
			creature->removeBuff(wardHash);

		ManagedReference<Buff*> ward = new Buff(creature, wardHash, 6.0f, BuffType::SKILL);

		{
			Locker locker(ward);
			ward->setSkillModifier("dodge_attack", 75);
			ward->setSkillModifier("melee_defense", 50);
			ward->setSkillModifier("ranged_defense", 50);
		}

		creature->addBuff(ward);

		creature->addCooldown("forceward", 60000); // 60 seconds (ms)

		creature->sendSystemMessage("Force Ward flares to life. For 6 seconds you are wreathed in deflection, hard to strike.");
		creature->doAnimation("dodge");

		return SUCCESS;
	}
};

#endif //FORCEWARDCOMMAND_H_
