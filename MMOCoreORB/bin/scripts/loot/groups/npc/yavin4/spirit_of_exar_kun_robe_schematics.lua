-- Bonus loot for spirit_of_exar_kun: one of four robe loot schematics (equal weight).

spirit_of_exar_kun_robe_schematics = {
	description = "",
	minimumLevel = 0,
	maximumLevel = -1,
	lootItems = {
		{itemTemplate = "robe_s32_loot_schematic", weight = 2500000},
		{itemTemplate = "robe_s32_h1_loot_schematic", weight = 2500000},
		{itemTemplate = "robe_s33_loot_schematic", weight = 2500000},
		{itemTemplate = "robe_s33_h1_loot_schematic", weight = 2500000},
	}
}

addLootGroupTemplate("spirit_of_exar_kun_robe_schematics", spirit_of_exar_kun_robe_schematics)
