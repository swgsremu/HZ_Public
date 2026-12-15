-- Dengar: Corellian demolisher. Attack speed matches his modified flame thrower.
bh_dengar = Creature:new {
	objectName = "",
	customName = "Dengar",
	socialGroup = "bh_auto_hunter",
	faction = "",
	mobType = MOB_NPC,
	level = 320,
	chanceHit = 18,
	damageMin = 1140,
	damageMax = 3100,
	attackSpeed = 1.4,
	baseXp = 32000,
	baseHAM = 280000,
	baseHAMmax = 340000,
	armor = 3,
	resists = {85,85,80,80,90,90,80,80,65},
	meatType = "",
	meatAmount = 0,
	hideType = "",
	hideAmount = 0,
	boneType = "",
	boneAmount = 0,
	milk = 0,
	tamingChance = 0,
	ferocity = 0,
	pvpBitmask = ATTACKABLE,
	creatureBitmask = KILLER,
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,

	templates = {"object/mobile/human_male.iff"},
	outfit = "bh_dengar_outfit",
	lootGroups = {
		{
			groups = {
				{group = "junk", chance = 2500000},
				{group = "tailor_components", chance = 500000},
				{group = "loot_kit_parts", chance = 500000},
				{group = "color_crystals", chance = 500000},
				{group = "power_crystals", chance = 1000000},
				{group = "wearables_all", chance = 1000000},
				{group = "weapons_all", chance = 1000000},
				{group = "armor_all", chance = 1000000},
				{group = "clothing_attachments", chance = 1000000},
				{group = "armor_attachments", chance = 1000000}
			},
			lootChance = 8000000
		},
		{
			groups = {
				{group = "junk", chance = 2500000},
				{group = "tailor_components", chance = 500000},
				{group = "loot_kit_parts", chance = 500000},
				{group = "color_crystals", chance = 500000},
				{group = "power_crystals", chance = 1000000},
				{group = "wearables_all", chance = 1000000},
				{group = "weapons_all", chance = 1000000},
				{group = "armor_all", chance = 1000000},
				{group = "clothing_attachments", chance = 1000000},
				{group = "armor_attachments", chance = 1000000}
			},
			lootChance = 8000000
		},
		{
			groups = {
				{group = "junk", chance = 2500000},
				{group = "tailor_components", chance = 500000},
				{group = "loot_kit_parts", chance = 500000},
				{group = "color_crystals", chance = 500000},
				{group = "power_crystals", chance = 500000},
				{group = "power_crystals", chance = 500000},
				{group = "wearables_all", chance = 1000000},
				{group = "weapons_all", chance = 1000000},
				{group = "armor_all", chance = 1000000},
				{group = "clothing_attachments", chance = 1000000},
				{group = "armor_attachments", chance = 1000000}
			},
			lootChance = 8000000
		},
		{
			groups = {
				{group = "bh_high_attachments", chance = 10000000}
			},
			lootChance = 1800000
		}
	},

	primaryWeapon = "object/weapon/ranged/rifle/rifle_flame_thrower_dengar.iff",
	secondaryWeapon = "unarmed",
	conversationTemplate = "",

	primaryAttacks = merge(commandomaster, bountyhuntermaster),
	secondaryAttacks = {}
}

CreatureTemplates:addCreatureTemplate(bh_dengar, "bh_dengar")
