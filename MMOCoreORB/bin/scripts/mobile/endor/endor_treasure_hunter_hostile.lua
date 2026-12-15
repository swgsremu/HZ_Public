-- Endor Rival Treasure Hunter - HOSTILE VERSION
-- This version spawns as already aggressive and attackable

endor_treasure_hunter_hostile = Creature:new {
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
	pvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,
	creatureBitmask = PACK + KILLER,
	optionsBitmask = ATTACKABLE,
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
	conversationTemplate = "",
	attacks = {
		{"dizzyattack",""},
		{"stunattack",""}
	}
}

CreatureTemplates:addCreatureTemplate(endor_treasure_hunter_hostile, "endor_treasure_hunter_hostile")