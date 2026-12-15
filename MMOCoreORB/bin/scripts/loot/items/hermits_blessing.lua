-- Hermit's Blessing: clothing attachment duplicate with fixed +10 Force Regeneration.
hermits_blessing = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "Hermit's Blessing",
	directObjectTemplate = "object/tangible/gem/clothing.iff",
	craftingValues = {
	},
	skillMods = {
		{"jedi_force_power_regen", 10}
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("hermits_blessing", hermits_blessing)
