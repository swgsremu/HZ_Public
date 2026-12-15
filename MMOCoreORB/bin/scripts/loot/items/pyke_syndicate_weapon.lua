pyke_syndicate_weapon = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "Pyke Commander Blaster",
	directObjectTemplate = "object/weapon/ranged/pistol/pistol_power5.iff",
	craftingValues = {
		{"mindamage", 250, 450, 0},
		{"maxdamage", 500, 800, 0},
		{"attackspeed", 3.5, 2.8, 1},
		{"woundchance", 12, 24, 0},
		{"hitpoints", 1000, 1500, 0},
		{"attackhealthcost", 30, 15, 0},
		{"attackactioncost", 50, 25, 0},
		{"attackmindcost", 20, 10, 0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("pyke_syndicate_weapon", pyke_syndicate_weapon)
