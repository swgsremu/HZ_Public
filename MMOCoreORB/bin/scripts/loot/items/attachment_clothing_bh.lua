-- Bounty hunter clothing attachment. Same gem as a normal clothing attachment.
-- setSkillMods forces every rolled stat to +20 through +25.

attachment_clothing_bh = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "",
	directObjectTemplate = "object/tangible/gem/clothing.iff",
	craftingValues = {
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("attachment_clothing_bh", attachment_clothing_bh)
