global_crimson_dawn_cell_neutral_none = Lair:new {
	mobiles = {
		{"crimson_dawn_slicer",2},
		{"crimson_dawn_enforcer",2},
		{"crimson_dawn_lieutenant",1},
	},
	spawnLimit = 12,
	-- Always a set of 4 NPCs (wild spawn and mission camp alike).
	fixedSpawnCount = 4,
	buildingsVeryEasy = {},
	buildingsEasy = {},
	buildingsMedium = {},
	buildingsHard = {},
	buildingsVeryHard = {},
	missionBuilding = "object/tangible/lair/base/objective_power_node.iff",
	mobType = "npc",
	buildingType = "none"
}

addLairTemplate("global_crimson_dawn_cell_neutral_none", global_crimson_dawn_cell_neutral_none)
