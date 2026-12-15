--[[
	Tatooine Scavenger NPC - First Fragment Holder
	Found near Ben Kenobi's house
]]--

tatooine_relic_scavenger = Creature:new {
	objectName = "",
	customName = "Weary Scavenger",
	socialGroup = "",
	faction = "",
	level = 12,
	chanceHit = 0.29,
	damageMin = 130,
	damageMax = 140,
	baseXp = 514,
	baseHAM = 1200,
	baseHAMmax = 1400,
	armor = 0,
	resists = {5,5,5,5,5,5,5,-1,-1},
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
	optionsBitmask = CONVERSABLE,
	diet = HERBIVORE,
	
	templates = {"object/mobile/dressed_commoner_artisan_bith_male_01.iff"},
	lootGroups = {},
	weapons = {},
	conversationTemplate = "tatooine_scavenger_convo",
	attacks = {}
}

CreatureTemplates:addCreatureTemplate(tatooine_relic_scavenger, "tatooine_relic_scavenger")
