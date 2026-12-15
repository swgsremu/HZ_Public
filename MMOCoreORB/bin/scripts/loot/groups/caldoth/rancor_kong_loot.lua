--[[
	Rancor Kong loot pool (weights = 10,000,000):
	  25% CA / AA (12.5% each) — bonus on top of guaranteed attachment roll
	  25% Stormtrooper armor (random piece, random stats)
	   5% random weapon (high-level boss rolls exceptional often)
	  20% Pink Hawt Pants
	  25% R2 droid prop
--]]

rancor_kong_loot = {
	description = "Rancor Kong loot",
	minimumLevel = 0,
	maximumLevel = -1,
	lootItems = {
		{groupTemplate = "clothing_attachments", weight = 1250000},
		{groupTemplate = "armor_attachments", weight = 1250000},
		{groupTemplate = "rancor_kong_stormtrooper", weight = 2500000},
		{groupTemplate = "weapons_all", weight = 500000},
		{itemTemplate = "rancor_kong_pink_hawt_pants", weight = 2000000},
		{itemTemplate = "rancor_kong_r2_prop", weight = 2500000},
	}
}

addLootGroupTemplate("rancor_kong_loot", rancor_kong_loot)
