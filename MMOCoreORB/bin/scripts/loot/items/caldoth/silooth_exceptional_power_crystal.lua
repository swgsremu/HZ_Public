-- Silooth bonus drop: power crystal floored at Exceptional loot quality.
-- Crystal saber stats use high item level (Flawless band). Legendary can still roll above Exceptional.

silooth_exceptional_power_crystal = {
	minimumLevel = 330,
	maximumLevel = -1,
	customObjectName = "",
	minQuality = "exceptional",
	directObjectTemplate = "object/tangible/component/weapon/lightsaber/lightsaber_module_force_crystal.iff",
	craftingValues = {
		{"color", 31, 31, 0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("silooth_exceptional_power_crystal", silooth_exceptional_power_crystal)
