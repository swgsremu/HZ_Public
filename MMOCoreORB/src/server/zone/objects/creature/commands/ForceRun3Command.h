
/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions. */

		#ifndef FORCERUN3COMMAND_H_
		#define FORCERUN3COMMAND_H_
		
		#include "server/zone/objects/creature/buffs/ForceRunDamageBuff.h"
		#include "JediQueueCommand.h"
		
		class ForceRun3Command : public JediQueueCommand {
		public:
			ForceRun3Command(const String& name, ZoneProcessServer* server) : JediQueueCommand(name, server) {
				// BuffCRC's, first one is used.
				buffCRC = BuffCRC::JEDI_FORCE_RUN_3;
		
				// If these are active they will block buff use
				blockingCRCs.add(BuffCRC::JEDI_FORCE_RUN_1);
				blockingCRCs.add(BuffCRC::JEDI_FORCE_RUN_2);
		
				skillMods.put("force_run", 3);
				skillMods.put("slope_move", 99);
			}
		
			int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {
			// Toggle off if already force running.
			if (creature->hasBuff(buffCRC)) {
				creature->removeBuff(buffCRC);
				creature->updateCooldownTimer("forceRunCooldown", 90000);
				return SUCCESS;
			}
		
				// Force Run 2 and 3 share a cooldown that only begins once the buff finishes (90s after it ends).
				if (!creature->checkCooldownRecovery("forceRunCooldown")) {
					const Time* cooldownTime = creature->getCooldownTime("forceRunCooldown");
					int remain = 0;
		
					if (cooldownTime != nullptr)
						remain = floor((float)cooldownTime->miliDifference() / 1000) * -1;
		
					StringBuffer msg;
					msg << "You must wait " << remain << (remain == 1 ? " second" : " seconds") << " before using Force Run again.";
					creature->sendSystemMessage(msg.toString());
		
					return GENERALERROR;
				}
		
				int res = doJediSelfBuffCommand(creature);
		
				if (res != SUCCESS) {
					return res;
				}
		
				// need to apply the damage reduction in a separate buff so that the multiplication and division applies right
				Buff* buff = creature->getBuff(BuffCRC::JEDI_FORCE_RUN_3);
				if (buff == nullptr)
					return GENERALERROR;
		
				ManagedReference<ForceRunDamageBuff*> multBuff = new ForceRunDamageBuff(creature, name.hashCode(), duration, BuffType::JEDI);
		
				Locker locker(multBuff);
		
				// Force Run 3 reduces outgoing damage by 95% (damage / 20).
				multBuff->setSkillModifier("private_damage_divisor", 20);
		
				creature->addBuff(multBuff);
		
				locker.release();
		
				Locker blocker(buff);
		
				buff->addSecondaryBuffCRC(multBuff->getBuffCRC());
		
				if (creature->hasBuff(STRING_HASHCODE("burstrun")) || creature->hasBuff(STRING_HASHCODE("retreat"))) {
					creature->removeBuff(STRING_HASHCODE("burstrun"));
					creature->removeBuff(STRING_HASHCODE("retreat"));
				}
		
				// The 90s reuse cooldown is armed by ForceRunDamageBuff::deactivate when the run actually ends,
				// so it stays accurate even if Force Run is terminated early.
		
				return SUCCESS;
			}
		
		};
		
		#endif //FORCERUN3COMMAND_H_
