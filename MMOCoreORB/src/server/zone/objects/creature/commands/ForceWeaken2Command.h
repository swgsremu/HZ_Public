/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef FORCEWEAKEN2COMMAND_H_
#define FORCEWEAKEN2COMMAND_H_

#include "server/zone/objects/scene/SceneObject.h"
#include "ForcePowersQueueCommand.h"
#include "server/zone/managers/combat/CombatManager.h"
#include "server/zone/managers/combat/CreatureAttackData.h"

// REPURPOSED as Force Warcry (Powers rework Phase 2). The Lua command (forceWeaken2.lua) is a 30-deg
// cone that applies NEXTATTACKDELAY to the primary + every cone target via doCombatAction (coneAction).
// Here we add the PvE-only movement snare: setSnaredState on each AiAgent target only, so in PvP the
// attack-delay still lands but players are not snared.
class ForceWeaken2Command : public ForcePowersQueueCommand {
public:

	ForceWeaken2Command(const String& name, ZoneProcessServer* server)
		: ForcePowersQueueCommand(name, server) {

	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {

		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		if (isWearingArmor(creature)) {
			return NOJEDIARMOR;
		}

		ManagedReference<SceneObject*> targetObject = server->getZoneServer()->getObject(target);

		if (targetObject == nullptr || !targetObject->isCreatureObject()) {
			return INVALIDTARGET;
		}

		CreatureObject* tarCreo = targetObject->asCreatureObject();

		if (tarCreo == nullptr)
			return GENERALERROR;

		int res = doCombatAction(creature, target);

		if (res == SUCCESS) {
			const int snareSeconds = 9;

			// Primary target: PvE-only snare.
			if (tarCreo->isAiAgent()) {
				Locker tlock(tarCreo, creature);
				tarCreo->setSnaredState(snareSeconds);
			}

			// Every other cone target: PvE-only snare (the NEXTATTACKDELAY was already applied to
			// them by doCombatAction's coneAction path).
			CreatureAttackData data = CreatureAttackData("", this, target);
			Reference<SortedVector<ManagedReference<TangibleObject*> >* > targets = CombatManager::instance()->getAreaTargets(creature, creature->getWeapon(), tarCreo, data);

			for (int i = 0; targets != nullptr && i < targets->size(); i++) {
				TangibleObject* areaTarget = targets->get(i);

				if (areaTarget == nullptr)
					continue;

				CreatureObject* areaCreo = areaTarget->asCreatureObject();

				if (areaCreo != nullptr && areaCreo != tarCreo && areaCreo->isAiAgent()) {
					Locker alock(areaCreo, creature);
					areaCreo->setSnaredState(snareSeconds);
				}
			}
		}

		return res;
	}

};

#endif //FORCEWEAKEN2COMMAND_H_
