
object_draft_schematic_clothing_clothing_robe_s33_h1 = object_draft_schematic_clothing_shared_robe_s33_h1:new {

   templateType = DRAFTSCHEMATIC,

   customObjectName = "Robe s33 (Hood Up)",

   craftingToolTab = 8, -- (See DraftSchematicObjectTemplate.h)
   complexity = 23, 
   size = 2, 
   factoryCrateType = "object/factory/factory_crate_clothing.iff",
   factoryCrateSize = 0,


   xpType = "crafting_clothing_general", 
   xp = 275, 

   assemblySkill = "clothing_assembly", 
   experimentingSkill = "clothing_experimentation", 
   customizationSkill = "clothing_customization", 

   customizationOptions = {2},
   customizationStringNames = {"/private/index_color_1"},
   customizationDefaults = {4},

   ingredientTemplateNames = {"craft_clothing_ingredients_n", "craft_clothing_ingredients_n"},
   ingredientTitleNames = {"body", "trim"},
   ingredientSlotType = {0, 0},
   resourceTypes = {"fiberplast", "hide"},
   resourceQuantities = {60, 50},
   contribution = {100, 100},


   targetTemplate = "object/tangible/wearables/robe/robe_s33_h1.iff",

   additionalTemplates = {
             }

}
ObjectTemplates:addTemplate(object_draft_schematic_clothing_clothing_robe_s33_h1, "object/draft_schematic/clothing/clothing_robe_s33_h1.iff")
