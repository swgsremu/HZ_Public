professor_wagglehorn = Creature:new {
	objectName = "",
	customName = "Professor Wagglehorn",
	socialGroup = "townsperson",
	faction = "townsperson",
	mobType = MOB_NPC,
	level = 30,
	chanceHit = 0.3,
	damageMin = 80,
	damageMax = 90,
	baseXp = 1500,
	baseHAM = 8000,
	baseHAMmax = 9500,
	armor = 0,
	resists = {0, 0, 0, 0, 0, 0, 0, 0, -1},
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
	-- Like cantina junk_dealer: no AIENABLED (avoids pathing vs AI_STATIC snap-back loop).
	optionsBitmask = CONVERSABLE + INTERESTING + INVULNERABLE,
	diet = HERBIVORE,

	-- Use a mobile template, not object/creature/player/* — player templates are PLAYERCREATURE
	-- (player inventory/datapad/appearance pipeline); NPCs should use object/mobile/... instead.
	templates = {"object/mobile/vendor/human_male.iff"},
	lootGroups = {},

	primaryWeapon = "unarmed",
	secondaryWeapon = "none",
	conversationTemplate = "professorWagglehornConvoTemplate",
	outfit = "professor_wagglehorn_outfit",

	primaryAttacks = {},
	secondaryAttacks = {}
}

CreatureTemplates:addCreatureTemplate(professor_wagglehorn, "professor_wagglehorn")
