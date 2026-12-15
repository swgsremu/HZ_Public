-- Force damage crystal (color 31) used when forging Tulak's Desire.
tulaks_desire = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "Tulak's Desire",
	directObjectTemplate = "object/tangible/component/weapon/lightsaber/tulaks_desire.iff",
	craftingValues = {
		{"color", 31, 31, 0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("tulaks_desire", tulaks_desire)
