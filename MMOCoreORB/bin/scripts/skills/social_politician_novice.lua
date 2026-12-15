social_politician_novice = {
	skillName = "social_politician_novice",
	parentName = "social_politician",
	graphType = 4,
	godOnly = 0,
	title = 1,
	profession = 0,
	hidden = 0,
	moneyRequired = 100,
	pointsRequired = 0,
	skillsRequiredCount = 0,
	skillsRequired = {},
	preclusionSkills = {},
	xpType = "",
	xpCost = 0,
	xpCap = 0,
	missionsRequired = {},
	apprenticeshipsRequired = 0,
	statsRequired = {},
	speciesRequired = {},
	jediStateRequired = 0,
	skillAbility = {},
	commands = {
		"place_cityhall",
		"manage_taxes",
		"grantZoningRights"
	},
	skillModifiers = {
		{ "private_place_cityhall", 100 }
	},
	schematicsGranted = {},
	schematicsRevoked = {},
	searchable = 1
}

addSkill(social_politician_novice)
