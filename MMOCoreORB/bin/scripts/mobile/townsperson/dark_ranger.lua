-- Dark Ranger - challenging solo fight for Master Rangers
-- Drops Advanced Field Base Kit on every kill
-- Melee focused to counter rifleman kiting

dark_ranger = Creature:new {
	objectName = "@mob/creature_names:human",
	customName = "Dark Ranger",
	mobType = MOB_NPC,
	socialGroup = "dark_ranger",
	faction = "",
	level = 90,
	chanceHit = 0.85,
	damageMin = 600,
	damageMax = 900,
	baseXp = 8500,
	baseHAM = 44000,
	baseHAMmax = 52000,
	armor = 1,
	resists = {50,50,30,55,55,30,30,50,-1},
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
	creatureBitmask = STALKER + KILLER,
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,

	templates = {"object/mobile/dressed_dark_force_crystal_hunter.iff"},
	lootGroups = {
		{
			groups = {
				{group = "camp_elite_hunters_kit", chance = 10000000}
			},
			lootChance = 10000000
		}
	},

	primaryWeapon = "melee_weapons",
	secondaryWeapon = "unarmed",
	conversationTemplate = "",

	primaryAttacks = merge(pikemanmaster,swordsmanmaster,fencermaster,brawlermaster),
	secondaryAttacks = merge(tkamaster,brawlermaster)
}

CreatureTemplates:addCreatureTemplate(dark_ranger, "dark_ranger")
