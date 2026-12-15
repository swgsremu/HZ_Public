-- Shelly: Dead Reckoning quest carbine.
-- Client appearance is the elite carbine. Combat stats are fixed on this server template.

object_weapon_ranged_carbine_carbine_shelly = object_weapon_ranged_carbine_shared_carbine_elite:new {
	playerRaces = {
		"object/creature/player/bothan_male.iff",
		"object/creature/player/bothan_female.iff",
		"object/creature/player/human_male.iff",
		"object/creature/player/human_female.iff",
		"object/creature/player/ithorian_male.iff",
		"object/creature/player/ithorian_female.iff",
		"object/creature/player/moncal_male.iff",
		"object/creature/player/moncal_female.iff",
		"object/creature/player/rodian_male.iff",
		"object/creature/player/rodian_female.iff",
		"object/creature/player/sullustan_male.iff",
		"object/creature/player/sullustan_female.iff",
		"object/creature/player/trandoshan_male.iff",
		"object/creature/player/trandoshan_female.iff",
		"object/creature/player/twilek_male.iff",
		"object/creature/player/twilek_female.iff",
		"object/creature/player/wookiee_male.iff",
		"object/creature/player/wookiee_female.iff",
		"object/creature/player/zabrak_male.iff",
		"object/creature/player/zabrak_female.iff",
		"object/creature/player/aqualish_female.iff",
		"object/creature/player/aqualish_male.iff",
		"object/creature/player/bith_female.iff",
		"object/creature/player/bith_male.iff",
		"object/creature/player/chiss_female.iff",
		"object/creature/player/chiss_male.iff",
		"object/creature/player/devaronian_male.iff",
		"object/creature/player/gotal_male.iff",
		"object/creature/player/gran_male.iff",
		"object/creature/player/ishi_tib_male.iff",
		"object/creature/player/nautolan_male.iff",
		"object/creature/player/nightsister_female.iff",
		"object/creature/player/nikto_male.iff",
		"object/creature/player/smc_female.iff",
		"object/creature/player/weequay_male.iff",
		"object/creature/player/quarren_male.iff",
	},

	attackType = RANGEDATTACK,
	damageType = ENERGY,
	armorPiercing = MEDIUM,
	xpType = "combat_rangedspecialize_carbine",
	certificationsRequired = { "cert_carbine_elite" },
	creatureAccuracyModifiers = { "carbine_accuracy" },
	creatureAimModifiers = { "carbine_aim", "aim" },
	defenderDefenseModifiers = { "ranged_defense" },
	defenderSecondaryDefenseModifiers = { "counterattack" },
	speedModifiers = { "carbine_speed" },
	damageModifiers = { },

	healthAttackCost = 25,
	actionAttackCost = 40,
	mindAttackCost = 20,
	forceCost = 0,

	pointBlankRange = 0,
	pointBlankAccuracy = 5,

	idealRange = 40,
	idealAccuracy = 10,

	maxRange = 64,
	maxRangeAccuracy = -10,

	minDamage = 455,
	maxDamage = 525,

	attackSpeed = 4.1,
	woundsRatio = 12,

	-- FIRE = 3, HEALTH = 0. Strength is damage per 10s tick. Duration is seconds.
	-- Potency 101 always passes the weapon-dot roll. Uses are consumed per application.
	dotType = {3},
	dotAttribute = {0},
	dotStrength = {235},
	dotDuration = {108},
	dotPotency = {101},
	dotUses = {10000},

	numberExperimentalProperties = {1, 1, 2, 2, 2, 2, 2, 2, 1, 1, 1, 2, 2, 2, 2},
	experimentalProperties = {"XX", "XX", "CD", "OQ", "CD", "OQ", "CD", "OQ", "CD", "OQ", "CD", "OQ", "CD", "OQ", "XX", "XX", "XX", "CD", "OQ", "CD", "OQ", "CD", "OQ", "CD", "OQ"},
	experimentalWeights = {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1},
	experimentalGroupTitles = {"null", "null", "expDamage", "expDamage", "expDamage", "expDamage", "expEffeciency", "exp_durability", "null", "null", "null", "expRange", "expEffeciency", "expEffeciency", "expEffeciency"},
	experimentalSubGroupTitles = {"null", "null", "mindamage", "maxdamage", "attackspeed", "woundchance", "roundsused", "hitpoints", "zerorangemod", "maxrangemod", "midrange", "midrangemod", "attackhealthcost", "attackactioncost", "attackmindcost"},
	experimentalMin = {0, 0, 455, 525, 4.1, 12, 65, 1500, 5, -10, 40, 10, 25, 40, 20},
	experimentalMax = {0, 0, 455, 525, 4.1, 12, 65, 1500, 5, -10, 40, 10, 25, 40, 20},
	experimentalPrecision = {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0},
	experimentalCombineType = {0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1},
}

ObjectTemplates:addTemplate(object_weapon_ranged_carbine_carbine_shelly, "object/weapon/ranged/carbine/carbine_shelly.iff")
