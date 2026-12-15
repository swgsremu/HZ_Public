fs_chiss_fighter_tier2 = ShipAgent:new {
	template = "hutt_light_s01_tier2",
	pilotTemplate = "light_fighter_tier2",
	shipType = "fighter",

	experience = 360,

	lootChance = 0.144,
	lootRolls = 1,
	lootTable = "space_pirate_tier2",

	minCredits = 65,
	maxCredits = 130,

	-- Mission-owned survey fighters: screenplay engageShipTarget + addSpaceFactionEnemy
	-- provide aggro. Do not set aggressive/AGGRESSIVE or bystanders get attacked.
	aggressive = 0,

	spaceFaction = "pirate",
	alliedFactions = {"pirate"},
	enemyFactions = {"imperial", "rebel", "hutt", "merchant", "civilian", "nym", "blacksun"},

	color1 = 0,
	color2 = 55,
	texture = 0,
	appearance = "generic_pirate",

	tauntType = "generic",
	tauntAttackChance = 0.1,
	tauntDefendChance = 0.05,
	tauntDieChance = 0.1,

	pvpBitmask = ATTACKABLE,
	shipBitmask = NONE,
	optionsBitmask = AIENABLED,

	customShipAiMap = "",

	conversationTemplate = "",
	conversationMobile = "",
	conversationMessage = "", --Too Far Message
}

ShipAgentTemplates:addShipAgentTemplate(fs_chiss_fighter_tier2, "fs_chiss_fighter_tier2")
