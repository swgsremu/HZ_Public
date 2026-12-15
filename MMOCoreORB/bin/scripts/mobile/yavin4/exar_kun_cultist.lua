exar_kun_cultist = Creature:new {
	objectName = "",
	customName = "Exar Kun Cultist",
	socialGroup = "dark_jedi",
	faction = "",
	mobType = MOB_NPC,
	level = 140,
	chanceHit = 4.75,
	damageMin = 945,
	damageMax = 1600,
	baseXp = 13178,
	baseHAM = 100000,
	baseHAMmax = 125000,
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

	-- Mobile vendor template (not object/creature/player — those are PLAYERCREATURE)
	templates = {"object/mobile/vendor/human_female.iff"},
	lootGroups = {
		{
			groups = {
				{group = "dark_jedi_tier_4", chance = 10000000}
			}
		}
	},

	primaryWeapon = "dark_jedi_weapons_gen2",
	secondaryWeapon = "dark_jedi_weapons_ranged",
	conversationTemplate = "",
	outfit = "exar_kun_cultist_outfit",

	primaryAttacks = lightsabermaster,
	secondaryAttacks = forcewielder
}

CreatureTemplates:addCreatureTemplate(exar_kun_cultist, "exar_kun_cultist")
