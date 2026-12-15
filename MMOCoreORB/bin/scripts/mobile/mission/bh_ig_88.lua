-- IG-88: rogue IG-series assassin droid with a Nym's slugthrower carbine.
bh_ig_88 = Creature:new {
	objectName = "",
	customName = "IG-88",
	socialGroup = "bh_auto_hunter",
	faction = "",
	mobType = MOB_ANDROID,
	level = 240,
	chanceHit = 12,
	damageMin = 1900,
	damageMax = 3100,
	baseXp = 24000,
	baseHAM = 150000,
	baseHAMmax = 185000,
	armor = 2,
	resists = {70,70,80,60,70,70,70,75,40},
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
	diet = NONE,
	scale = 1.35,

	templates = {"object/mobile/ig_88.iff"},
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
			lootChance = 6400000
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
			lootChance = 6400000
		},
		{
			groups = {
				{group = "bh_high_attachments", chance = 10000000}
			},
			lootChance = 1800000
		}
	},

	primaryWeapon = "object/weapon/ranged/carbine/carbine_nym_slugthrower.iff",
	secondaryWeapon = "unarmed",
	conversationTemplate = "",

	primaryAttacks = merge(carbineermaster, bountyhuntermaster),
	secondaryAttacks = {}
}

CreatureTemplates:addCreatureTemplate(bh_ig_88, "bh_ig_88")
