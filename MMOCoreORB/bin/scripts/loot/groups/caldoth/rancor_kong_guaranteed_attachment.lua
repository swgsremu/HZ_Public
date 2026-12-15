--[[
	Guaranteed CA or AA on every Rancor Kong kill (separate from bonus loot roll).
]]

rancor_kong_guaranteed_attachment = {
	description = "Rancor Kong guaranteed attachment",
	minimumLevel = 0,
	maximumLevel = -1,
	lootItems = {
		{groupTemplate = "clothing_attachments", weight = 5000000},
		{groupTemplate = "armor_attachments", weight = 5000000},
	}
}

addLootGroupTemplate("rancor_kong_guaranteed_attachment", rancor_kong_guaranteed_attachment)
