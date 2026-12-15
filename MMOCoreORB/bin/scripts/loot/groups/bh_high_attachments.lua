-- Armor or clothing attachment with a stat of +20 to +25.
-- Creature loot groups use lootChance 1800000 for an 18% drop.

bh_high_attachments = {
	description = "",
	minimumLevel = 0,
	maximumLevel = 0,
	lootItems = {
		{itemTemplate = "attachment_armor_bh", weight = 5000000},
		{itemTemplate = "attachment_clothing_bh", weight = 5000000}
	}
}

addLootGroupTemplate("bh_high_attachments", bh_high_attachments)
