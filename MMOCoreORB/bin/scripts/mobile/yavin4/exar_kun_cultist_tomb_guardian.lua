exar_kun_cultist_tomb_guardian = Creature:new {
	objectName = "",
	customName = "Exar Kun Tomb Guardian",
	socialGroup = "dark_jedi",
	faction = "",
	mobType = MOB_NPC,
	level = 291,
	chanceHit = 27.25,
	damageMin = 1800,
	damageMax = 3100,
	baseXp = 27849,
	baseHAM = 300000,
	baseHAMmax = 350000,
	armor = 2,
	resists = {80, 80, 80, 80, 80, 80, 80, 80, 25},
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

	templates = {"object/mobile/vendor/rodian_male.iff"}, -- NPC mobile, not object/creature/player
	lootGroups = {
		{
			groups = {
				{group = "dark_jedi_tier_5", chance = 10000000}
			}
		}
	},

	primaryWeapon = "dark_jedi_weapons_gen4",
	secondaryWeapon = "dark_jedi_weapons_ranged",
	conversationTemplate = "",
	outfit = "exar_kun_cultist_male_outfit",

	primaryAttacks = merge(lightsabermaster, forcepowermaster),
	secondaryAttacks = forcepowermaster
}

CreatureTemplates:addCreatureTemplate(exar_kun_cultist_tomb_guardian, "exar_kun_cultist_tomb_guardian")
