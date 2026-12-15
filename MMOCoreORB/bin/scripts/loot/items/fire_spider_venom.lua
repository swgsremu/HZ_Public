-- Fire spider venom. Same component as the Geonosian fire-breathing spider drop.

fire_spider_venom = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "Fire Spider Venom",
	directObjectTemplate = "object/tangible/component/chemistry/spider_venom.iff",
	craftingValues = {
		{"power",90,180,0},
		{"useCount",1,11,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("fire_spider_venom", fire_spider_venom)
