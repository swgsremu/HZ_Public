-- Endor Treasure Hunter Mobile - SR2 Compatible Version
-- Kael Voss - Rival treasure hunter

endor_treasure_hunter = Creature:new {
	objectName = "",
	customName = "Kael Voss",
	socialGroup = "",
	faction = "",
	level = 25,
	chanceHit = 0.36,
	damageMin = 220,
	damageMax = 230,
	baseXp = 2543,
	baseHAM = 7200,
	baseHAMmax = 8800,
	armor = 0,
	resists = {15,15,15,15,15,15,15,-1,-1},
	meatType = "",
	meatAmount = 0,
	hideType = "",
	hideAmount = 0,
	boneType = "",
	boneAmount = 0,
	milk = 0,
	tamingChance = 0,
	ferocity = 0,
	pvpBitmask = NONE,  -- Starts friendly, becomes hostile after conversation
	creatureBitmask = PACK + KILLER,
	optionsBitmask = AIENABLED + CONVERSABLE,  -- Can talk to NPC
	diet = HERBIVORE,
	
	templates = {"object/mobile/dressed_commoner_naboo_human_male_01.iff"},
	lootGroups = {
		{
			groups = {
				{group = "camp_elite_hunters_kit", chance = 10000000}
			},
			lootChance = 500000
		}
	},
	weapons = {"pirate_weapons_heavy"},
	conversationTemplate = "endor_treasure_hunter_convo_template",  -- Links to conversation
	attacks = {
		{"dizzyattack",""},
		{"stunattack",""}
	}
}

CreatureTemplates:addCreatureTemplate(endor_treasure_hunter, "endor_treasure_hunter")
