-- Advanced Field Base Kit - SR2 Custom Camp Kit
-- Spawns scout_camp_s6 (large camp with mission terminals, crafting, entertainer area)

object_tangible_scout_camp_camp_elite_hunters = object_tangible_scout_camp_shared_camp_luxury:new {
	templateType = CAMPKIT,
	objectMenuComponent = "CampKitMenuComponent",
	spawnObjectTemplate = "object/building/poi/scout_camp_s6.iff",
	customName = "Advanced Field Base Kit",
	objectName = "",
	detailedDescription = "A massive field base with mission terminals, crafting stations, and an entertainer area. This camp provides everything an experienced ranger needs in the wilderness. Requires an extreme amount of camping skill to assemble.",

	numberExperimentalProperties = {1, 1, 1, 1},
	experimentalProperties = {"XX", "XX", "XX", "XX"},
	experimentalWeights = {1, 1, 1, 1},
	experimentalGroupTitles = {"null", "null", "null", "null"},
	experimentalSubGroupTitles = {"null", "null", "hitpoints", "quality"},
	experimentalMin = {0, 0, 1000, 1},
	experimentalMax = {0, 0, 1000, 100},
	experimentalPrecision = {0, 0, 0, 0},
	experimentalCombineType = {0, 0, 4, 1},
}

ObjectTemplates:addTemplate(object_tangible_scout_camp_camp_elite_hunters, "object/tangible/scout/camp/camp_elite_hunters.iff")
