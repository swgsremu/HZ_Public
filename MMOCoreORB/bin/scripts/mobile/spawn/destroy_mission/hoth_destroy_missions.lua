hoth_destroy_missions = {
	minLevelCeiling = 25,

	lairSpawns = {
		{
			lairTemplateName = "hoth_tauntaun_lair_neutral_small",
			minDifficulty = 8,
			maxDifficulty = 12,
			size = 25,
		},
		{
			lairTemplateName = "hoth_tauntaun_lair_neutral_large",
			minDifficulty = 15,
			maxDifficulty = 20,
			size = 30,
		},
		{
			lairTemplateName = "hoth_snow_mynock_lair_neutral_small",
			minDifficulty = 22,
			maxDifficulty = 28,
			size = 25,
		},
		{
			lairTemplateName = "hoth_pyke_camp_neutral_medium_theater",
			minDifficulty = 35,
			maxDifficulty = 42,
			size = 25,
		},
		{
			lairTemplateName = "hoth_whitefang_razorcat_lair_neutral_medium",
			minDifficulty = 45,
			maxDifficulty = 52,
			size = 25,
		},
		{
			lairTemplateName = "hoth_pyke_outpost_neutral_large_theater",
			minDifficulty = 55,
			maxDifficulty = 62,
			size = 30,
		},
		{
			lairTemplateName = "hoth_wampa_lair_neutral_large",
			minDifficulty = 68,
			maxDifficulty = 75,
			size = 30,
		},
		{
			lairTemplateName = "hoth_giant_wampa_lair_neutral_large",
			minDifficulty = 85,
			maxDifficulty = 91,
			size = 30,
		},
		{
			lairTemplateName = "global_dark_jedi_knight_mission_neutral_none",
			minDifficulty = 85,
			maxDifficulty = 91,
			size = 25,
			hardestOnly = true,
			missionReward = 75000,
			combatLevelFromMobiles = true,
		},
		{
			lairTemplateName = "global_dark_jedi_master_mission_neutral_none",
			minDifficulty = 85,
			maxDifficulty = 91,
			size = 25,
			hardestOnly = true,
			missionReward = 75000,
			combatLevelFromMobiles = true,
		},
	}
}

addDestroyMissionGroup("hoth_destroy_missions", hoth_destroy_missions)
