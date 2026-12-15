-- Jedi clothing attachments: lightsaber stats, Force Power Regeneration, Jedi Toughness
-- (Jedi defense vs. *.*), and Jedi State Defense.

jedi_clothing_attachments = {
	description = "",
	minimumLevel = 0,
	maximumLevel = 0,
	lootItems = {
		{itemTemplate = "attachment_clothing_jedi", weight = 10000000}
	}
}

addLootGroupTemplate("jedi_clothing_attachments", jedi_clothing_attachments)
