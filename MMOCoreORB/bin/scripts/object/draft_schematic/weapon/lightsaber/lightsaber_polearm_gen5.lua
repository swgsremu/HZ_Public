--Copyright (C) 2010 <SWGEmu>
-- Extended for Echoes of the Blade (Fifth Generation) quest reward.

object_draft_schematic_weapon_lightsaber_lightsaber_polearm_gen5 = object_draft_schematic_weapon_lightsaber_shared_lightsaber_polearm_gen5:new {

	templateType = DRAFTSCHEMATIC,

	-- Without this, the client IFF falls back to a wrong "2 handed" name.
	customObjectName = "Double-Bladed Fifth Generation Lightsaber",

	craftingToolTab = 2048,
	complexity = 20,
	size = 1,
	factoryCrateType = "object/factory/factory_crate_weapon.iff",

	xpType = "jedi_general",
	xp = 0,

	assemblySkill = "jedi_saber_assembly",
	experimentingSkill = "jedi_saber_experimentation",
	customizationSkill = "jedi_customization",
	factoryCrateSize = 0,

	customizationOptions = {},
	customizationStringNames = {},
	customizationDefaults = {},

	ingredientTemplateNames = {"craft_weapon_ingredients_n", "craft_weapon_ingredients_n", "craft_weapon_ingredients_n", "craft_weapon_ingredients_n", "craft_weapon_ingredients_n", "craft_weapon_ingredients_n", "craft_weapon_ingredients_n"},
	ingredientTitleNames = {"emitter_shroud", "primary_crystal", "activator", "handgrip", "focusing_crystals", "power_field_insulator", "energizers"},
	ingredientSlotType = {0, 1, 0, 0, 1, 0, 0},
	resourceTypes = {"steel_duralloy", "object/tangible/component/weapon/lightsaber/shared_lightsaber_refined_crystal_pack.iff", "aluminum_titanium", "petrochem_inert_polymer", "object/tangible/component/weapon/lightsaber/shared_lightsaber_refined_crystal_pack.iff", "gas_inert_culsion", "copper_polysteel"},
	resourceQuantities = {45, 1, 25, 32, 1, 32, 32},
	contribution = {100, 100, 100, 100, 100, 100, 100},

	targetTemplate = "object/weapon/melee/polearm/crafted_saber/sword_lightsaber_polearm_gen5.iff",

	additionalTemplates = {}
}

ObjectTemplates:addTemplate(object_draft_schematic_weapon_lightsaber_lightsaber_polearm_gen5, "object/draft_schematic/weapon/lightsaber/lightsaber_polearm_gen5.iff")
