dathomir_nightbrother_warband_neutral_none = Lair:new {
	mobiles = {
		{"nightbrother_initiate",2},
		{"nightbrother_warrior",2},
		{"nightbrother_champion",1},
	},
	spawnLimit = 12,
	-- Always a set of 4 NPCs (wild spawn and mission camp alike).
	fixedSpawnCount = 4,
	buildingsVeryEasy = {},
	buildingsEasy = {},
	buildingsMedium = {},
	buildingsHard = {},
	buildingsVeryHard = {},
	missionBuilding = "object/tangible/lair/base/objective_banner_generic_2.iff",
	mobType = "npc",
	buildingType = "none"
}

addLairTemplate("dathomir_nightbrother_warband_neutral_none", dathomir_nightbrother_warband_neutral_none)
