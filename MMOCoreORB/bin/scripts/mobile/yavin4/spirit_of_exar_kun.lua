spirit_of_exar_kun = Creature:new {
	objectName = "",
	customName = "Spirit of Exar Kun",
	socialGroup = "dark_jedi",
	faction = "",
	mobType = MOB_NPC,
	level = 350,
	chanceHit = 27.25,
	damageMin = 1800,
	damageMax = 3800,
	baseXp = 45000,
	frsXp = 200,
	baseHAM = 1000000,
	baseHAMmax = 1200000,
	armor = 3,
	resists = {80, 80, 80, 80, 80, 80, 80, 80, 45},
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
	creatureBitmask = KILLER + NOBLIND + NODIZZY + NOSTUN + NOKNOCKDOWN + NOINTIMIDATE,
	dotImmunityMask = ONFIRE,
	optionsBitmask = AIENABLED,
	diet = HERBIVORE,
	tauntable = false,

	templates = {"object/mobile/shared_exar_kun.iff"},
	lootGroups = {
		{
			groups = {
				{group = "dark_jedi_tier_5", chance = 10000000}
			}
		},
		{
			groups = {
				{group = "spirit_of_exar_kun_robe_schematics", chance = 10000000}
			},
			lootChance = 10000000 -- 100% drop chance for the new robes
		},
		{
			groups = {
				{group = "exar_kun_color_crystal_group", chance = 10000000}
			},
			lootChance = 500000 -- 5% drop chance
		},
		{
			groups = {
				{group = "painting_heroic_exar_kun_ultra_rare_group", chance = 10000000}
			},
			lootChance = 50000 -- 0.5% drop chance
		},
		{
			groups = {
				{group = "creature_handler_skill_buffs", chance = 10000000}
			},
			lootChance = 1000000
		}
	},

	primaryWeapon = "dark_jedi_weapons_gen4",
	secondaryWeapon = "dark_jedi_weapons_ranged",
	conversationTemplate = "",

	primaryAttacks = merge(lightsabermaster, forcepowermaster),
	secondaryAttacks = forcepowermaster
}

CreatureTemplates:addCreatureTemplate(spirit_of_exar_kun, "spirit_of_exar_kun")
