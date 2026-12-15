-- Bounty hunter armor attachment. Same gem as a normal armor attachment.
-- setSkillMods forces every rolled stat to +20 through +25.

attachment_armor_bh = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "",
	directObjectTemplate = "object/tangible/gem/armor.iff",
	craftingValues = {
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("attachment_armor_bh", attachment_armor_bh)
