-- Pyke Commander boss loot (updated with H2O schematic)
pyke_boss = {
	description = "Pyke Commander boss loot",
	minimumLevel = 0,
	maximumLevel = -1,
	lootItems = {
		{groupTemplate = "armor_attachments", weight = 1500000},
		{groupTemplate = "clothing_attachments", weight = 1300000},
		{groupTemplate = "creature_handler_ca_high", weight = 200000},
		{groupTemplate = "weapons_all", weight = 1500000},
		{groupTemplate = "power_crystals", weight = 1000000},
		{itemTemplate = "pyke_syndicate_weapon", weight = 1500000},
		{groupTemplate = "wearables_rare", weight = 1000000},
		{itemTemplate = "hothian_h2o_schematic", weight = 1500000},
	}
}

addLootGroupTemplate("pyke_boss", pyke_boss)

