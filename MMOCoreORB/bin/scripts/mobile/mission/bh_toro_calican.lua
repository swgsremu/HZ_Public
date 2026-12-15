-- Toro Calican: aspiring bounty hunter. Master Pistoleer and Master BH.
bh_toro_calican = Creature:new {
	objectName = "",
	customName = "Toro Calican",
	socialGroup = "bh_auto_hunter",
	faction = "",
	mobType = MOB_NPC,
	level = 180,
	chanceHit = 8,
	damageMin = 1400,
	damageMax = 2200,
	baseXp = 18000,
	baseHAM = 85000,
	baseHAMmax = 105000,
	armor = 1,
	resists = {50,50,50,40,45,45,45,45,28},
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
	scale = 0.85,

	templates = {"object/mobile/human_male.iff"},
	outfit = "bh_toro_calican_outfit",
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
			lootChance = 5400000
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
			lootChance = 5400000
		},
		{
			groups = {
				{group = "bh_high_attachments", chance = 10000000}
			},
			lootChance = 1800000
		}
	},

	primaryWeapon = "object/weapon/ranged/pistol/pistol_dl44.iff",
	secondaryWeapon = "unarmed",
	conversationTemplate = "",

	primaryAttacks = merge(pistoleermaster, bountyhuntermaster),
	secondaryAttacks = {}
}

CreatureTemplates:addCreatureTemplate(bh_toro_calican, "bh_toro_calican")
