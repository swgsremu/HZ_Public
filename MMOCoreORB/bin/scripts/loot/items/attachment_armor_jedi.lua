-- Jedi armor attachment: uses same .iff as regular armor attachment but rolls only lightsaber mods (via jedi loot group + C++).

attachment_armor_jedi = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "",
	directObjectTemplate = "object/tangible/gem/armor.iff",
	craftingValues = {
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("attachment_armor_jedi", attachment_armor_jedi)
