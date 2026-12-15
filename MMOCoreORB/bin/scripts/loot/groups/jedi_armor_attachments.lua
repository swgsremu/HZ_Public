-- Jedi armor attachments: rolls only lightsaber stat mods (onehand/polearm/twohand accuracy, speed, toughness).

jedi_armor_attachments = {
	description = "",
	minimumLevel = 0,
	maximumLevel = 0,
	lootItems = {
		{itemTemplate = "attachment_armor_jedi", weight = 10000000}
	}
}

addLootGroupTemplate("jedi_armor_attachments", jedi_armor_attachments)
