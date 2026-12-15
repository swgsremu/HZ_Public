-- Dathomir Rogue Trader Mobile
-- Sells final relic fragment for 100k credits

dathomir_rogue_trader = Creature:new {
	objectName = "",
	customName = "Rogue Trader",
	socialGroup = "",
	faction = "",
	level = 30,
	chanceHit = 0.38,
	damageMin = 280,
	damageMax = 290,
	baseXp = 2914,
	baseHAM = 8400,
	baseHAMmax = 10200,
	armor = 0,
	resists = {20,20,20,20,20,20,20,-1,-1},
	meatType = "",
	meatAmount = 0,
	hideType = "",
	hideAmount = 0,
	boneType = "",
	boneAmount = 0,
	milk = 0,
	tamingChance = 0,
	ferocity = 0,
	pvpBitmask = NONE,
	creatureBitmask = PACK,
	optionsBitmask = AIENABLED + CONVERSABLE,
	diet = HERBIVORE,
	
	templates = {"object/mobile/dressed_patron_chiss_m_01.iff"},
	lootGroups = {},
	weapons = {},
	conversationTemplate = "dathomir_rogue_trader_convo_template",
	attacks = {}
}

CreatureTemplates:addCreatureTemplate(dathomir_rogue_trader, "dathomir_rogue_trader")
