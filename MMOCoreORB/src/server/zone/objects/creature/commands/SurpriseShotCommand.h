/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef SURPRISESHOTCOMMAND_H_
#define SURPRISESHOTCOMMAND_H_

class SurpriseShotCommand : public CombatQueueCommand {
public:
	// The most chance in percent that the alert mod gives a target to defend against a surprise shot.
	static constexpr int MAX_ALERT_CHANCE = 50;

	SurpriseShotCommand(const String& name, ZoneProcessServer* server)
		: CombatQueueCommand(name, server) {
	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {

		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		if (!creature->hasState(CreatureState::COVER))
			return GENERALERROR;

		ZoneServer* zoneServer = creature->getZoneServer();

		if (zoneServer == nullptr)
			return GENERALERROR;

		ManagedReference<SceneObject*> targetObject = zoneServer->getObject(target);

		if (targetObject == nullptr)
			return GENERALERROR;

		if (targetObject->isCreatureObject()) {
			CreatureObject* tarCreo = targetObject->asCreatureObject();

			if (tarCreo == nullptr)
				return GENERALERROR;

			// Alertness: "a chance to defend against a surprise shot from a covered sniper" (stat_d alert).
			// An alert target isn't surprised, so the shot lands as a plain shot: no surprise damage or
			// accuracy bonus. The chance is the target's alert mod in percent, capped at MAX_ALERT_CHANCE.
			int alert = Math::min(tarCreo->getSkillMod("alert"), MAX_ALERT_CHANCE);

			if (alert > 0 && System::random(99) < (uint32)alert) {
				// The plain "attack" combat spam (the default attack's) replaces the surprise-shot spam.
				int result = doCombatAction(creature, target, "damageMultiplier=1.0;accuracyBonus=0;combatSpam=attack");

				// Sent once the shot is taken, hit or miss: the alert roll comes before the hit roll, and either
				// way the shot had no surprise bonus. Plain text, as no new client strings can ship for now.
				if (result == SUCCESS) {
					tarCreo->sendSystemMessage("You were alert to the sniper's surprise shot.");
					creature->sendSystemMessage("Your target was alert to your surprise shot.");
				}

				return result;
			}

			return doCombatAction(creature, target);
		} else {
			return doCombatAction(creature, target);
		}
	}

};

#endif //SURPRISESHOTCOMMAND_H_
