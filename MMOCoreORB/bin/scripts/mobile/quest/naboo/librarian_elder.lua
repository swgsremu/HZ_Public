--[[
	NPC configuration for Librarian Elder (Quest NPC)
	
	File Location:
	MMOCoreORB/bin/scripts/mobile/quest/naboo/librarian_elder.lua
]]--

librarian_elder = Creature:new {
	objectName = "@mob/creature_names:librarian_elder",
	customName = "Elder Librarian",
	socialGroup = "theed",
	faction = "theed",
	level = 100,
	chanceHit = 1,
	damageMin = 645,
	damageMax = 1000,
	baseXp = 9429,
	baseHAM = 24000,
	baseHAMmax = 30000,
	armor = 0,
	resists = {0,0,0,0,0,0,0,0,-1},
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
	creatureBitmask = NONE,
	optionsBitmask = CONVERSABLE,
	diet = HERBIVORE,

	templates = {"object/mobile/dressed_noble_human_male_01.iff"},
	lootGroups = {},
	weapons = {},
	conversationTemplate = "librarian_elder_convo",  -- Links to the conversation
	attacks = {}
}

CreatureTemplates:addCreatureTemplate(librarian_elder, "librarian_elder")