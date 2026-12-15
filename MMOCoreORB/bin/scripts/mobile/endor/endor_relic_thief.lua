-- Endor Relic Thief - Delivery target for Jedi Unlock Mysterious Relic (Kael's mission)
-- Spawned on Endor; player delivers from Kael, then returns to Kael for the fragment reward.

endor_relic_thief = Creature:new {
	objectName = "",
	customName = "Kael's Contact",
	socialGroup = "",
	faction = "",
	level = 25,
	chanceHit = 0.35,
	damageMin = 200,
	damageMax = 220,
	baseXp = 2200,
	baseHAM = 6500,
	baseHAMmax = 8000,
	armor = 0,
	resists = {10,10,10,10,10,10,10,-1,-1},
	meatType = "",
	meatAmount = 0,
	hideType = "",
	hideAmount = 0,
	boneType = "",
	boneAmount = 0,
	milk = 0,
	tamingChance = 0,
	ferocity = 0,
	pvpBitmask = NONE,
	creatureBitmask = NONE,
	optionsBitmask = AIENABLED + CONVERSABLE,
	diet = HERBIVORE,

	templates = {"object/mobile/dressed_plasma_thief.iff"},
	lootGroups = {},
	weapons = {},
	conversationTemplate = "endor_relic_thief_convo_template",
	attacks = {}
}

CreatureTemplates:addCreatureTemplate(endor_relic_thief, "endor_relic_thief")
