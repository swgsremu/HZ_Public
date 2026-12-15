pyke_common = {
	description = "Common Pyke Syndicate loot",
	minimumLevel = 0,
	maximumLevel = -1,
	lootItems = {
		{groupTemplate = "junk", weight = 4000000},
		{groupTemplate = "weapons_all", weight = 2000000},
		{groupTemplate = "armor_attachments", weight = 500000},
		{groupTemplate = "clothing_attachments", weight = 350000},
		{groupTemplate = "creature_handler_ca_mid", weight = 150000},
		{groupTemplate = "crafting_component", weight = 1000000},
		{itemTemplate = "pyke_spice_crate", weight = 1000000},
		{groupTemplate = "wearables_common", weight = 1000000},
	}
}

addLootGroupTemplate("pyke_common", pyke_common)

