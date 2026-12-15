--Copyright (C) 2010 <SWGEmu>
-- Echoes of the Blade — Fifth Generation double-blade (polearm) hilt (6 crystal slots).
-- Mirrors Caldoth's Stone (1H gen5) as a polearm variant. Client appearance reuses gen4
-- shared IFF (no custom TRE required).

object_weapon_melee_polearm_crafted_saber_sword_lightsaber_polearm_gen5 = object_weapon_melee_polearm_crafted_saber_shared_sword_lightsaber_polearm_gen5:new {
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
		"object/creature/player/zabrak_female.iff"
	},

	-- Object templates read "customName"; "customObjectName" is only honored on draft schematics.
	-- Without it the reused gen4 client IFF labels the prototype "Fourth Generation".
	customName = "Double-Bladed Fifth Generation Lightsaber",

	attackType = MELEEATTACK,
	damageType = LIGHTSABER,
	armorPiercing = MEDIUM,

	xpType = "jedi_general",

	certificationsRequired = { "cert_polearmlightsaber_gen4" },
	creatureAccuracyModifiers = { "polearmlightsaber_accuracy" },
	defenderDefenseModifiers = { "melee_defense" },
	defenderSecondaryDefenseModifiers = { "saber_block" },
	speedModifiers = { "polearmlightsaber_speed" },
	damageModifiers = { },
	defenderToughnessModifiers = { "lightsaber_toughness", "polearmlightsaber_toughness" },

	-- Same GOT as stock lightsabers (TWOHANDMELEEWEAPON). The old stub used 131090,
	-- which is unregistered and caused "no test prototype for assembly".
	gameObjectType = 131080,

	noTrade = 1,

	healthAttackCost = 55,
	actionAttackCost = 90,
	mindAttackCost = 40,
	forceCost = 42,

	pointBlankRange = 0,
	pointBlankAccuracy = 20,

	idealRange = 3,
	idealAccuracy = 15,

	maxRange = 5,
	maxRangeAccuracy = 5,

	attackSpeed = 5.1,

	woundsRatio = 40,

	childObjects = {
		{templateFile = "object/tangible/inventory/lightsaber_inventory_5.iff", x = 0, z = 0, y = 0, ox = 0, oy = 0, oz = 0, ow = 0, cellid = -1, containmentType = 4}
	},

	numberExperimentalProperties = {1, 1, 2, 2, 2, 2, 2, 1, 1, 1},
	experimentalProperties = {"XX", "XX", "CD", "OQ", "CD", "OQ", "CD", "OQ", "SR", "UT", "CD", "OQ", "OQ", "OQ", "OQ"},
	experimentalWeights = {1, 1, 1, 2, 1, 2, 1, 1, 1, 1, 1, 2, 1, 1, 1},
	experimentalGroupTitles = {"null", "null", "expDamage", "expDamage", "expDamage", "expDamage", "expEffeciency", "expEffeciency", "expEffeciency", "expEffeciency"},
	experimentalSubGroupTitles = {"null", "null", "mindamage", "maxdamage", "attackspeed", "woundchance", "forcecost", "attackhealthcost", "attackactioncost", "attackmindcost"},
	-- Polearm gen4 bumped the same way Caldoth bumps 1H gen4 → gen5
	experimentalMin = {0, 0, 240, 325, 5.1, 30, 50, 55, 90, 40},
	experimentalMax = {0, 0, 265, 355, 4.7, 55, 42, 40, 60, 35},
	experimentalPrecision = {0, 0, 0, 0, 1, 0, 1, 0, 0, 0},
	experimentalCombineType = {0, 0, 1, 1, 1, 1, 1, 1, 1, 1},
}

ObjectTemplates:addTemplate(object_weapon_melee_polearm_crafted_saber_sword_lightsaber_polearm_gen5, "object/weapon/melee/polearm/crafted_saber/sword_lightsaber_polearm_gen5.iff")
