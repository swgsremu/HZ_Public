-- Stormtrooper armor pieces with randomized stats for Rancor Kong loot.

local stCrafting = {
	{"armor_rating", 1, 1, 0},
	{"armor_effectiveness", 10, 45, 10},
	{"kineticeffectiveness", 10, 50, 10},
	{"energyeffectiveness", 10, 50, 10},
	{"heateffectiveness", 5, 40, 10},
	{"coldeffectiveness", 5, 40, 10},
	{"acideffectiveness", 5, 40, 10},
	{"electricityeffectiveness", 5, 40, 10},
	{"armor_integrity", 30000, 55000, 0},
	{"armor_health_encumbrance", 25, 12, 0},
	{"armor_action_encumbrance", 25, 12, 0},
	{"armor_mind_encumbrance", 200, 80, 0},
}

rancor_kong_st_helmet = {
	minimumLevel = 0, maximumLevel = -1,
	customObjectName = "Stormtrooper Helmet",
	directObjectTemplate = "object/tangible/wearables/armor/stormtrooper/armor_stormtrooper_helmet.iff",
	craftingValues = stCrafting, skillMods = {}, customizationStringNames = {}, customizationValues = {},
	junkDealerTypeNeeded = JUNKGENERIC, junkMinValue = 55, junkMaxValue = 110
}
addLootItemTemplate("rancor_kong_st_helmet", rancor_kong_st_helmet)

rancor_kong_st_chest = {
	minimumLevel = 0, maximumLevel = -1,
	customObjectName = "Stormtrooper Chest Plate",
	directObjectTemplate = "object/tangible/wearables/armor/stormtrooper/armor_stormtrooper_chest_plate.iff",
	craftingValues = stCrafting, skillMods = {}, customizationStringNames = {}, customizationValues = {},
	junkDealerTypeNeeded = JUNKGENERIC, junkMinValue = 55, junkMaxValue = 110
}
addLootItemTemplate("rancor_kong_st_chest", rancor_kong_st_chest)

rancor_kong_st_leggings = {
	minimumLevel = 0, maximumLevel = -1,
	customObjectName = "Stormtrooper Leggings",
	directObjectTemplate = "object/tangible/wearables/armor/stormtrooper/armor_stormtrooper_leggings.iff",
	craftingValues = stCrafting, skillMods = {}, customizationStringNames = {}, customizationValues = {},
	junkDealerTypeNeeded = JUNKGENERIC, junkMinValue = 55, junkMaxValue = 110
}
addLootItemTemplate("rancor_kong_st_leggings", rancor_kong_st_leggings)

rancor_kong_st_boots = {
	minimumLevel = 0, maximumLevel = -1,
	customObjectName = "Stormtrooper Boots",
	directObjectTemplate = "object/tangible/wearables/armor/stormtrooper/armor_stormtrooper_boots.iff",
	craftingValues = stCrafting, skillMods = {}, customizationStringNames = {}, customizationValues = {},
	junkDealerTypeNeeded = JUNKGENERIC, junkMinValue = 55, junkMaxValue = 110
}
addLootItemTemplate("rancor_kong_st_boots", rancor_kong_st_boots)

rancor_kong_st_gloves = {
	minimumLevel = 0, maximumLevel = -1,
	customObjectName = "Stormtrooper Gloves",
	directObjectTemplate = "object/tangible/wearables/armor/stormtrooper/armor_stormtrooper_gloves.iff",
	craftingValues = stCrafting, skillMods = {}, customizationStringNames = {}, customizationValues = {},
	junkDealerTypeNeeded = JUNKGENERIC, junkMinValue = 55, junkMaxValue = 110
}
addLootItemTemplate("rancor_kong_st_gloves", rancor_kong_st_gloves)

rancor_kong_st_bicep_l = {
	minimumLevel = 0, maximumLevel = -1,
	customObjectName = "Stormtrooper Left Bicep",
	directObjectTemplate = "object/tangible/wearables/armor/stormtrooper/armor_stormtrooper_bicep_l.iff",
	craftingValues = stCrafting, skillMods = {}, customizationStringNames = {}, customizationValues = {},
	junkDealerTypeNeeded = JUNKGENERIC, junkMinValue = 55, junkMaxValue = 110
}
addLootItemTemplate("rancor_kong_st_bicep_l", rancor_kong_st_bicep_l)

rancor_kong_st_bicep_r = {
	minimumLevel = 0, maximumLevel = -1,
	customObjectName = "Stormtrooper Right Bicep",
	directObjectTemplate = "object/tangible/wearables/armor/stormtrooper/armor_stormtrooper_bicep_r.iff",
	craftingValues = stCrafting, skillMods = {}, customizationStringNames = {}, customizationValues = {},
	junkDealerTypeNeeded = JUNKGENERIC, junkMinValue = 55, junkMaxValue = 110
}
addLootItemTemplate("rancor_kong_st_bicep_r", rancor_kong_st_bicep_r)

rancor_kong_st_bracer_l = {
	minimumLevel = 0, maximumLevel = -1,
	customObjectName = "Stormtrooper Left Bracer",
	directObjectTemplate = "object/tangible/wearables/armor/stormtrooper/armor_stormtrooper_bracer_l.iff",
	craftingValues = stCrafting, skillMods = {}, customizationStringNames = {}, customizationValues = {},
	junkDealerTypeNeeded = JUNKGENERIC, junkMinValue = 55, junkMaxValue = 110
}
addLootItemTemplate("rancor_kong_st_bracer_l", rancor_kong_st_bracer_l)

rancor_kong_st_bracer_r = {
	minimumLevel = 0, maximumLevel = -1,
	customObjectName = "Stormtrooper Right Bracer",
	directObjectTemplate = "object/tangible/wearables/armor/stormtrooper/armor_stormtrooper_bracer_r.iff",
	craftingValues = stCrafting, skillMods = {}, customizationStringNames = {}, customizationValues = {},
	junkDealerTypeNeeded = JUNKGENERIC, junkMinValue = 55, junkMaxValue = 110
}
addLootItemTemplate("rancor_kong_st_bracer_r", rancor_kong_st_bracer_r)

rancor_kong_st_belt = {
	minimumLevel = 0, maximumLevel = -1,
	customObjectName = "Stormtrooper Utility Belt",
	directObjectTemplate = "object/tangible/wearables/armor/stormtrooper/armor_stormtrooper_utility_belt.iff",
	craftingValues = stCrafting, skillMods = {}, customizationStringNames = {}, customizationValues = {},
	junkDealerTypeNeeded = JUNKGENERIC, junkMinValue = 55, junkMaxValue = 110
}
addLootItemTemplate("rancor_kong_st_belt", rancor_kong_st_belt)
