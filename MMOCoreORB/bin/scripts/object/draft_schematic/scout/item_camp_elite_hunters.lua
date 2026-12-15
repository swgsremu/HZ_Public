-- Advanced Field Base Kit Schematic - SR2 Custom

object_draft_schematic_scout_item_camp_elite_hunters = object_draft_schematic_scout_shared_item_camp_luxury:new {

   templateType = DRAFTSCHEMATIC,

   customObjectName = "Advanced Field Base Kit",

   craftingToolTab = 524288, -- (See DraftSchematicObjectTemplate.h)
   complexity = 20,
   size = 1,
   factoryCrateType = "object/factory/factory_crate_electronics.iff",

   xpType = "camp",
   xp = 300,

   assemblySkill = "general_assembly",
   experimentingSkill = "general_experimentation",
   customizationSkill = "general_assembly",

   customizationOptions = {},
   customizationStringNames = {},
   customizationDefaults = {},

   ingredientTemplateNames = {"craft_item_ingredients_n", "craft_item_ingredients_n", "craft_item_ingredients_n", "craft_item_ingredients_n"},
   ingredientTitleNames = {"shelter_canvas", "shelter_structure", "shelter_reinforcement", "electronics"},
   ingredientSlotType = {0, 0, 0, 0},
   resourceTypes = {"hide", "bone", "metal", "metal_ferrous"},
   resourceQuantities = {75, 50, 45, 20},
   contribution = {100, 100, 100, 100},

   targetTemplate = "object/tangible/scout/camp/camp_elite_hunters.iff",

   additionalTemplates = {
   }
}

ObjectTemplates:addTemplate(object_draft_schematic_scout_item_camp_elite_hunters, "object/draft_schematic/scout/item_camp_elite_hunters.iff")
