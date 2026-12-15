#include "server/zone/objects/creature/buffs/ForceRunDamageBuff.h"
#include "server/zone/objects/creature/CreatureObject.h"

void ForceRunDamageBuffImplementation::deactivate(bool removeModifiers) {
	// Drop the outgoing-damage penalty exactly like the base private buff.
	PrivateSkillMultiplierBuffImplementation::deactivate(removeModifiers);

	ManagedReference<CreatureObject*> creo = creature.get();

	if (creo == nullptr)
		return;

	// Start the shared Force Run reuse cooldown the instant the run ends. This runs on every removal
	// path (natural expiry, dispel, death/clearBuffs), so the 90s downtime is timed precisely from
	// when Force Run actually stops, even when the buff is terminated early.
	creo->addCooldown("forceRunCooldown", FORCE_RUN_REUSE_COOLDOWN_MS);
}
