--[[
	Forgotten Crystal Mine denizens (Naboo)
	-----------------------------------------------------------------
	Cave-specific variants of the base creatures/NPCs used by
	NabooForgottenCrystalMineScreenPlay. These bake in the cave rules so
	they survive engine respawns (respawn reloads stats from the template):

	  * +20% HAM (baseHAM / baseHAMmax) over the source creature.
	  * Every denizen shares socialGroup "fcm_crystal_mine". Same-social-group
	    agents are never aggressive to each other, so the cave does not fight
	    itself. NOAIAGGRO must NOT be used for this: it is a persisted
	    creatureBitmask flag and scripts/ai/templates.lua maps it to the
	    "rootStatic" tree, which leaves the agent inert against players too.
	  * aggroRadius is set explicitly; without it agents fall back to the 24m
	    engine default, which is easy to walk past in the wide chambers.
	  * pvpBitmask includes AGGRESSIVE so every denizen aggroes players on sight.
	  * Taming is disabled so tamable species can't be walked out of the cave.
--]]

fcm_hermit_spider = Creature:new {
	objectName = "@mob/creature_names:hermit_spider",
	socialGroup = "fcm_crystal_mine",
	faction = "",
	mobType = MOB_CARNIVORE,
	aggroRadius = 64,
	level = 105,
	chanceHit = 1,
	damageMin = 660,
	damageMax = 1020,
	baseXp = 9900,
	baseHAM = 25000,
	baseHAMmax = 31000,
	armor = 0,
	resists = {0,0,110,0,0,0,0,-1,-1},
	meatType = "meat_insect",
	meatAmount = 60,
	hideType = "",
	hideAmount = 0,
	boneType = "",
	boneAmount = 0,
	milk = 0,
	tamingChance = 0,
	ferocity = 0,
	pvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,
	creatureBitmask = STALKER + KILLER,
	optionsBitmask = AIENABLED,
	diet = CARNIVORE,

	templates = {"object/mobile/hermit_spider_hue.iff"},
	hues = { 0, 1, 2, 3, 4, 5, 6, 7 },
	lootGroups = {},

	primaryWeapon = "unarmed",
	secondaryWeapon = "none",
	conversationTemplate = "",

	primaryAttacks = {},
	secondaryAttacks = { {"milddisease",""}, {"mediumdisease",""}, {"strongdisease",""} }
}

CreatureTemplates:addCreatureTemplate(fcm_hermit_spider, "fcm_hermit_spider")

fcm_nightspider = Creature:new {
	objectName = "@mob/creature_names:nightspider",
	socialGroup = "fcm_crystal_mine",
	faction = "",
	mobType = MOB_CARNIVORE,
	aggroRadius = 64,
	level = 105,
	chanceHit = 1,
	damageMin = 660,
	damageMax = 1020,
	baseXp = 9900,
	baseHAM = 25000,
	baseHAMmax = 31000,
	armor = 0,
	resists = {0,0,0,0,0,0,0,-1,-1},
	meatType = "meat_insect",
	meatAmount = 30,
	hideType = "",
	hideAmount = 0,
	boneType = "",
	boneAmount = 0,
	milk = 0,
	tamingChance = 0,
	ferocity = 0,
	pvpBitmask = AGGRESSIVE + ATTACKABLE + ENEMY,
	creatureBitmask = STALKER + KILLER,
	optionsBitmask = AIENABLED,
	diet = CARNIVORE,

	templates = {"object/mobile/nightspider.iff"},
	hues = { 0, 1, 2, 3, 4, 5, 6, 7 },
	scale = .5,
	lootGroups = {},

	primaryWeapon = "unarmed",
	secondaryWeapon = "none",
	conversationTemplate = "",

	primaryAttacks = { {"posturedownattack",""}, {"mildpoison",""} },
	secondaryAttacks = { {"milddisease",""}, {"mediumdisease",""}, {"strongdisease",""} }
}

CreatureTemplates:addCreatureTemplate(fcm_nightspider, "fcm_nightspider")

fcm_force_crystal_hunter = Creature:new {
	objectName = "@mob/creature_names:dark_force_crystal_hunter",
	randomNameType = NAME_GENERIC,
	randomNameTag = true,
	mobType = MOB_NPC,
	socialGroup = "fcm_crystal_mine",
	faction = "",
	aggroRadius = 64,
	level = 115,
	chanceHit = 1,
	damageMin = 820,
	damageMax = 1350,
	baseXp = 10921,
	baseHAM = 28800,
	baseHAMmax = 36000,
	armor = 2,
	resists = {80,80,80,80,80,80,80,80,-1},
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
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,

	templates = {"object/mobile/dressed_dark_force_crystal_hunter.iff"},
	lootGroups = {
		{
			groups = {
				{group = "kun_tier_4", chance = 10000000}
			}
		},
		{
			groups = {
				{group = "camp_elite_hunters_kit", chance = 10000000}
			},
			lootChance = 500000
		}
	},

	primaryWeapon = "force_sword",
	secondaryWeapon = "force_sword_ranged",
	conversationTemplate = "",

	primaryAttacks = merge(pikemanmaster,brawlermaster,fencermaster,swordsmanmaster,forcewielder),
	secondaryAttacks = forcewielder
}

CreatureTemplates:addCreatureTemplate(fcm_force_crystal_hunter, "fcm_force_crystal_hunter")

fcm_dark_jedi_knight = Creature:new {
	objectName = "@mob/creature_names:dark_jedi_knight",
	randomNameType = NAME_GENERIC,
	randomNameTag = true,
	mobType = MOB_NPC,
	socialGroup = "fcm_crystal_mine",
	faction = "",
	aggroRadius = 64,
	level = 265,
	chanceHit = 23.5,
	damageMin = 1645,
	damageMax = 3000,
	baseXp = 25266,
	baseHAM = 313200,
	baseHAMmax = 384000,
	armor = 3,
	resists = {90,90,90,90,90,90,90,90,-1},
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
	creatureBitmask = KILLER + STALKER,
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,

	templates = { "dark_jedi" },
	lootGroups = {
		{
			groups = {
				{group = "dark_jedi_tier_5", chance = 10000000}
			},
			lootChance = 10000000
		}
	},

	primaryWeapon = "dark_jedi_weapons_gen3",
	secondaryWeapon = "dark_jedi_weapons_ranged",
	conversationTemplate = "",

	primaryAttacks = merge(lightsabermaster,forcepowermaster),
	secondaryAttacks = forcepowermaster
}

CreatureTemplates:addCreatureTemplate(fcm_dark_jedi_knight, "fcm_dark_jedi_knight")

fcm_dark_jedi_master = Creature:new {
	objectName = "@mob/creature_names:dark_jedi_master",
	randomNameType = NAME_GENERIC,
	randomNameTag = true,
	mobType = MOB_NPC,
	socialGroup = "fcm_crystal_mine",
	faction = "",
	aggroRadius = 64,
	level = 291,
	chanceHit = 27.25,
	damageMin = 1800,
	damageMax = 3310,
	baseXp = 27849,
	baseHAM = 385200,
	baseHAMmax = 470400,
	armor = 3,
	resists = {90,90,90,90,90,90,90,90,-1},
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
	creatureBitmask = KILLER + STALKER,
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,

	templates = { "dark_jedi" },
	lootGroups = {
		{
			groups = {
				{group = "dark_jedi_tier_5", chance = 10000000}
			},
			lootChance = 10000000
		}
	},

	primaryWeapon = "dark_jedi_weapons_gen4",
	secondaryWeapon = "dark_jedi_weapons_ranged",
	conversationTemplate = "",

	primaryAttacks = merge(lightsabermaster,forcepowermaster),
	secondaryAttacks = forcepowermaster
}

CreatureTemplates:addCreatureTemplate(fcm_dark_jedi_master, "fcm_dark_jedi_master")

-- Cave boss, posted in the deepest chamber. The stock "charal" template is an
-- invulnerable Endor themepark conversation NPC; this variant reuses only the
-- appearance and is built as a killable boss on axkva_min's stat line and loot.
fcm_charal = Creature:new {
	objectName = "@mob/creature_names:charal",
	socialGroup = "fcm_crystal_mine",
	faction = "",
	mobType = MOB_NPC,
	aggroRadius = 64,
	level = 302,
	chanceHit = 30,
	damageMin = 1645,
	damageMax = 3000,
	specialDamageMult = 7.5,
	baseXp = 28549,
	baseHAM = 385000,
	baseHAMmax = 471000,
	armor = 3,
	resists = {100,135,135,100,100,100,100,100,-1},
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
	creatureBitmask = PACK + KILLER + HEALER,
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,

	templates = {"object/mobile/charal.iff"},
	lootGroups = {
		{
			groups = {
				{group = "nightsister_tier_5", chance = 10000000}
			},
			lootChance = 10000000
		},
		{
			groups = {
				{group = "axkva_min", chance = 10000000},
			},
			lootChance = 5000000
		}
	},

	primaryWeapon = "force_sword",
	secondaryWeapon = "force_sword_ranged",
	conversationTemplate = "",

	primaryAttacks = merge(fencermaster,swordsmanmaster,pikemanmaster,brawlermaster,forcepowermaster),
	secondaryAttacks = forcepowermaster
}

CreatureTemplates:addCreatureTemplate(fcm_charal, "fcm_charal")
