global_dark_jedi_master_mission_neutral_none = Lair:new {
	mobiles = {
		{"dark_jedi_knight",2},
		{"dark_jedi_master",2},
	},
	spawnLimit = 15,
	-- City destroy missions always spawn this group: 2 knights and 2 masters.
	fixedSpawnCount = 4,
	buildingsVeryEasy = {},
	buildingsEasy = {},
	buildingsMedium = {},
	buildingsHard = {},
	buildingsVeryHard = {},
	missionBuilding = "object/tangible/lair/base/objective_banner_generic_2.iff",
	missionName = "dark_jedi_master",
	mobType = "npc",
	buildingType = "none"
}

addLairTemplate("global_dark_jedi_master_mission_neutral_none", global_dark_jedi_master_mission_neutral_none)
