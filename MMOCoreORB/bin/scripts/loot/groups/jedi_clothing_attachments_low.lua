-- Lower-end Jedi clothing attachments: +2 to +15 on a random Jedi CA stat.

jedi_clothing_attachments_low = {
	description = "",
	minimumLevel = 0,
	maximumLevel = 0,
	lootItems = {
		{itemTemplate = "attachment_clothing_jedi_low", weight = 10000000}
	}
}

addLootGroupTemplate("jedi_clothing_attachments_low", jedi_clothing_attachments_low)
