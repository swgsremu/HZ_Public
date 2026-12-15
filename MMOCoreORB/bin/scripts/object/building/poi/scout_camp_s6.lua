-- Advanced Field Base - SR2 Custom Camp
-- Reuses Luxury camp visual (scout_camp_s5) with expanded childObjects:
-- mission terminals, crafting stations, entertainer area, decorations

object_building_poi_scout_camp_s6 = object_building_poi_shared_scout_camp_s5:new {
	templateType = CAMPSTRUCTURE,
	gameObjectType = 528,
	lotSize = 0,
	baseMaintenanceRate = 0,
	basePowerRate = 0,

	planetMapCategory = "",
	planetMapSubCategory = "camp",

	skillMods = {
		{"private_safe_logout", 1},
		{"private_medical_rating", 100},
		{"private_med_wound_health", 100},
		{"private_med_wound_action", 100},
		{"private_aggro_mod", 100},
		{"private_med_battle_fatigue", 5},
		{"private_buff_mind", 100},
		{"private_spec_entertainer", 10},
		{"increase_entertainer_buff", 60}
	},

	aggroMod = 100,
	duration = 5400,
	radius = 25,
	experience = 1500,
	skillRequired = 100,

	childObjects = {
		-- Control panel
		{templateFile = "object/tangible/camp/camp_control_panel.iff", x = -4.83, z = 0, y = 12.17, ox = 0, oy = -0.998, oz = 0, ow = 0.061, cellid = -1, containmentType = -1},
		-- Mission terminals
		{templateFile = "object/tangible/terminal/terminal_mission.iff", x = -8.0, z = 0, y = 10.0, ox = 0, oy = 0.707, oz = 0, ow = 0.707, cellid = -1, containmentType = -1},
		{templateFile = "object/tangible/terminal/terminal_mission_scout.iff", x = -8.0, z = 0, y = 7.5, ox = 0, oy = 0.707, oz = 0, ow = 0.707, cellid = -1, containmentType = -1},
		-- Crafting stations
		{templateFile = "object/tangible/crafting/station/public_food_station.iff", x = 6.59, z = 0, y = -3.11, ox = 0, oy = -0.501, oz = 0, ow = 0.865, cellid = -1, containmentType = -1},
		{templateFile = "object/tangible/crafting/station/public_weapon_station.iff", x = 3.66, z = 0, y = 14.53, ox = 0, oy = -0.659, oz = 0, ow = 0.752, cellid = -1, containmentType = -1},
		-- Entertainer area chairs (semicircle for watching)
		{templateFile = "object/tangible/camp/camp_chair_s3.iff", x = 8.0, z = 0, y = -2.0, ox = 0, oy = -0.924, oz = 0, ow = 0.383, cellid = -1, containmentType = -1},
		{templateFile = "object/tangible/camp/camp_chair_s3.iff", x = 10.0, z = 0, y = -1.0, ox = 0, oy = -0.866, oz = 0, ow = 0.500, cellid = -1, containmentType = -1},
		{templateFile = "object/tangible/camp/camp_chair_s3.iff", x = 11.5, z = 0, y = 1.0, ox = 0, oy = -0.707, oz = 0, ow = 0.707, cellid = -1, containmentType = -1},
		{templateFile = "object/tangible/camp/camp_chair_s3.iff", x = 11.5, z = 0, y = 3.5, ox = 0, oy = -0.500, oz = 0, ow = 0.866, cellid = -1, containmentType = -1},
		{templateFile = "object/tangible/camp/camp_chair_s3.iff", x = 10.0, z = 0, y = 5.5, ox = 0, oy = -0.259, oz = 0, ow = 0.966, cellid = -1, containmentType = -1},
		{templateFile = "object/tangible/camp/camp_chair_s3.iff", x = 8.0, z = 0, y = 6.5, ox = 0, oy = 0.0, oz = 0, ow = 1.0, cellid = -1, containmentType = -1},
		-- General seating
		{templateFile = "object/tangible/camp/camp_chair_s2.iff", x = -1.7, z = 0, y = -7.06, ox = 0, oy = -0.898, oz = 0, ow = 0.440, cellid = -1, containmentType = -1},
		{templateFile = "object/tangible/camp/camp_chair_s2.iff", x = -5.04, z = 0, y = -1.1, ox = 0, oy = 0.286, oz = 0, ow = 0.958, cellid = -1, containmentType = -1},
		-- Tent and sleeping
		{templateFile = "object/tangible/camp/camp_tent_s4.iff", x = -10.0, z = 0, y = -4.0, ox = 0, oy = 0.383, oz = 0, ow = 0.924, cellid = -1, containmentType = -1},
		{templateFile = "object/tangible/camp/camp_cot_s2.iff", x = -7.0, z = 0, y = -6.0, ox = 0, oy = 0.0, oz = 0, ow = 1.0, cellid = -1, containmentType = -1},
		{templateFile = "object/tangible/camp/camp_cot_s2.iff", x = -7.0, z = 0, y = -8.0, ox = 0, oy = 0.0, oz = 0, ow = 1.0, cellid = -1, containmentType = -1},
		-- Cooking and fire
		{templateFile = "object/tangible/camp/camp_spit_s2.iff", x = 2.0, z = 0, y = -6.0, ox = 0, oy = 0.0, oz = 0, ow = 1.0, cellid = -1, containmentType = -1},
		{templateFile = "object/tangible/camp/campfire_logs_fresh.iff", x = 0.0, z = 0, y = -5.0, ox = 0, oy = 0.0, oz = 0, ow = 1.0, cellid = -1, containmentType = -1},
		-- Lighting
		{templateFile = "object/tangible/camp/camp_lantern_s2.iff", x = -6.0, z = 0, y = 8.0, ox = 0, oy = 0.0, oz = 0, ow = 1.0, cellid = -1, containmentType = -1},
		{templateFile = "object/tangible/camp/camp_lantern_s2.iff", x = 5.0, z = 0, y = 8.0, ox = 0, oy = 0.0, oz = 0, ow = 1.0, cellid = -1, containmentType = -1},
		-- Supply crate
		{templateFile = "object/tangible/camp/camp_crate_s1.iff", x = -2.0, z = 0, y = 10.0, ox = 0, oy = 0.383, oz = 0, ow = 0.924, cellid = -1, containmentType = -1},
	}
}

ObjectTemplates:addTemplate(object_building_poi_scout_camp_s6, "object/building/poi/scout_camp_s6.iff")
