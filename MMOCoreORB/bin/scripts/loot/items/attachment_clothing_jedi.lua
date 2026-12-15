-- Jedi clothing attachment: uses same .iff as regular clothing attachment but rolls only lightsaber mods (via jedi loot group + C++).

attachment_clothing_jedi = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "",
	directObjectTemplate = "object/tangible/gem/clothing.iff",
	craftingValues = {
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("attachment_clothing_jedi", attachment_clothing_jedi)
