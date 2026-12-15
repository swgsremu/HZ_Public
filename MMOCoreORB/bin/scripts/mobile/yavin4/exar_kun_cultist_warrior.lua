exar_kun_cultist_warrior = Creature:new {
	objectName = "",
	customName = "Exar Kun Cultist Warrior",
	socialGroup = "dark_jedi",
	faction = "",
	mobType = MOB_NPC,
	level = 265,
	chanceHit = 23.5,
	damageMin = 1645,
	damageMax = 3000,
	baseXp = 25266,
	baseHAM = 261000,
	baseHAMmax = 320000,
	armor = 2,
	resists = {80, 80, 80, 80, 80, 80, 80, 80, 20},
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
	creatureBitmask = KILLER + NOBLIND + NODIZZY + NOSTUN + NOKNOCKDOWN,
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,
	tauntable = true,

	templates = {"object/mobile/vendor/zabrak_male.iff"}, -- NPC mobile, not object/creature/player
	lootGroups = {
		{
			groups = {
				{group = "dark_jedi_tier_5", chance = 10000000}
			}
		}
	},

	primaryWeapon = "dark_jedi_weapons_gen3",
	secondaryWeapon = "dark_jedi_weapons_ranged",
	conversationTemplate = "",
	outfit = "exar_kun_cultist_male_outfit",

	primaryAttacks = merge(lightsabermaster, forcepowermaster),
	secondaryAttacks = forcepowermaster
}

CreatureTemplates:addCreatureTemplate(exar_kun_cultist_warrior, "exar_kun_cultist_warrior")
