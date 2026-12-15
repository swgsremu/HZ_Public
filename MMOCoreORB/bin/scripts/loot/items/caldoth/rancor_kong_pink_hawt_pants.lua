rancor_kong_pink_hawt_pants = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "Pink Hawt Pants",
	directObjectTemplate = "object/tangible/wearables/pants/pants_s26.iff",
	craftingValues = {},
	skillMods = {},
	-- Hot Pants palette; indices biased toward pink / magenta tones
	customizationStringNames = {"/private/index_color_0", "/private/index_color_1"},
	customizationValues = {
		{0, 1},
		{31, 32, 33, 34, 35, 36}
	},
	junkDealerTypeNeeded = JUNKFINERY,
	junkMinValue = 40,
	junkMaxValue = 80
}

addLootItemTemplate("rancor_kong_pink_hawt_pants", rancor_kong_pink_hawt_pants)
