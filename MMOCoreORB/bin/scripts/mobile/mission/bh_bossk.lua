-- Bossk: towering Trandoshan hunter in silver composite armor.
-- Acid rifle applies an action DOT of 365 for 90 seconds.
bh_bossk = Creature:new {
	objectName = "",
	customName = "Bossk",
	socialGroup = "bh_auto_hunter",
	faction = "",
	mobType = MOB_NPC,
	level = 255,
	chanceHit = 14,
	damageMin = 2050,
	damageMax = 3350,
	baseXp = 25500,
	baseHAM = 175000,
	baseHAMmax = 215000,
	armor = 2,
	resists = {75,75,70,65,80,70,70,85,50},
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
	scale = 1.3,

	templates = {"object/mobile/trandoshan_male.iff"},
	outfit = "bh_bossk_outfit",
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
			lootChance = 7000000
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
			lootChance = 7000000
		},
		{
			groups = {
				{group = "bh_high_attachments", chance = 10000000}
			},
			lootChance = 1800000
		}
	},

	primaryWeapon = "object/weapon/ranged/rifle/rifle_acid_beam_bossk.iff",
	secondaryWeapon = "unarmed",
	conversationTemplate = "",

	primaryAttacks = merge(commandomaster, bountyhuntermaster),
	secondaryAttacks = {}
}

CreatureTemplates:addCreatureTemplate(bh_bossk, "bh_bossk")
