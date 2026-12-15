--[[
	A Forgotten Crystal Mine  (Naboo, ~30, -885)
	-----------------------------------------------------------------
	A script-spawned duplicate of the Tatooine "Squill Cave" building
	(object/building/general/tatooine_squill_cave.iff), relocated to
	Naboo and repopulated as a dark crystal mine:

	  * Randomized dark denizens across every chamber, with hermit
	    spiders forming the bulk of the population (large hordes) and
	    nightspiders, force crystal hunters, dark jedi knights and dark
	    jedi masters mixed in.
	  * Player-lootable "crystal formations": each formation is a
	    decorative cave stalagmite with a placeable loot container
	    offset slightly above the floor beside it (co-located objects
	    were not targetable through the stalagmite mesh).
	  * Ambiance: dim flame torches and pockets of greenish poison fog.

	Building placement:
	  The Squill Cave is a snapshot building; its cell object IDs are
	  sequential after the building OID, so a spawned copy exposes the
	  same interior layout via cell INDEX. The reference layout's entry
	  chamber (snapshot OID 7125560) is cell index 1, so
	      cellIndex = origCellOID - CELL_OID_BASE   (CELL_OID_BASE = 7125559)
	  We resolve each chamber on the freshly spawned building through
	  BuildingObject:getCell(cellIndex) and read back its live OID.
--]]

NabooForgottenCrystalMineScreenPlay = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "NabooForgottenCrystalMineScreenPlay",

	planet = "naboo",

	-- Exterior world position (relocated from 638,-155 to hide exposed cave backface).
	caveX = 30,
	caveY = -885,
	-- Fallback height if the runtime terrain query fails; the real Z is
	-- resolved to Naboo terrain height at start().
	caveZFallback = 300,

	caveTemplate = "object/building/general/tatooine_squill_cave.iff",
	caveOIDKey = "nabooForgottenCrystalMineBuildingOID",
	-- Bumped when world coords change so an old building is destroyed/respawned.
	cavePlacementVersion = 2,

	-- Snapshot cell OIDs in the reference layout are sequential after the
	-- building OID; entry chamber 7125560 == cell index 1.
	CELL_OID_BASE = 7125559,

	mobRespawn = 300,
	lootContainerRespawn = 3600, -- rotate crystal loot hourly

	lootLevel = 40,
	lootGroups = {
		{
			groups = {
				{group = "color_crystals", chance = 9000000},          -- 90% random colored saber crystals
				{group = "forgotten_crystal_shards", chance = 1000000} -- 10% crystal shards
			},
			lootChance = 10000000
		}
	},

	-- Weighted mob pool (weights scaled x100). Hermit spiders dominate so every
	-- chamber reads as a "large horde"; the dark jedi are the rare, dangerous
	-- encounters. Dark Jedi weights carry the original +10%/+12% tuning
	-- (1200 -> 1320, 400 -> 448) plus a further +25% bump to their cave
	-- presence (1320 -> 1650, 448 -> 560).
	--
	-- These are cave-specific "fcm_" templates (see
	-- mobile/naboo/forgotten_crystal_mine_mobs.lua). They all share one social
	-- group, which keeps them from fighting each other without the NOAIAGGRO
	-- flag that used to leave them inert against players as well.
	mobPool = {
		{ "fcm_hermit_spider", 5000 },
		{ "fcm_nightspider", 2000 },
		{ "fcm_force_crystal_hunter", 1400 },
		-- Dark Jedi weights reduced ~30% from prior 1650 / 560.
		{ "fcm_dark_jedi_knight", 1155 },
		{ "fcm_dark_jedi_master", 392 },
	},

	-- A welcoming party of dark jedi posted ~10m out in front of the cave mouth.
	-- These are world spawns (cellId 0), NOT inside a cell. "Forward" is the
	-- horizontal unit vector from the building origin out through the entrance;
	-- the Squill layout deepens along -Y, so the mouth opens toward +Y. Flip
	-- entranceForward if the doorway ends up facing another way.
	entranceGuardDistance = 10,
	entranceForward = { 0.0, 1.0 },
	entranceGuardHeading = 180, -- face back toward the entrance
	entranceGuards = {
		-- { template, lateralOffset }
		{ "fcm_dark_jedi_master", -3.0 },
		{ "fcm_dark_jedi_knight", -1.0 },
		{ "fcm_dark_jedi_knight",  1.0 },
		{ "fcm_dark_jedi_master",  3.0 },
	},

	crystalStalagmiteTemplate = "object/static/structure/general/cave_stalagmite_tato_s01_large.iff",

	-- Lootable crystal caches. Skeleton crates are used because they read as
	-- picked-over miner remains and, unlike the stalagmite statics, they are
	-- real Container objects the client will let players open.
	crystalContainerTemplates = {
		"object/tangible/container/loot/placable_loot_crate_skeleton_human.iff",
		"object/tangible/container/loot/placable_loot_crate_skeleton_bith.iff",
		"object/tangible/container/loot/placable_loot_crate_skeleton_ithorian.iff",
	},
	crystalContainerName = "Crystal Formation",
	crystalSpawnDelayMs = 10000,

	-- Anti-AFK: disconnect/logout inside the cave sends the player to Naboo 0,0.
	logoutExitPlanet = "naboo",
	logoutExitX = 0,
	logoutExitY = 0,
	logoutExitZ = 0,

	torchTemplate = "object/tangible/furniture/all/frn_all_tiki_torch_s1.iff",
	fogTemplate = "object/static/particle/pt_miasma_of_fog_greenish.iff",

	-- Population slots copied from the Squill Cave layout:
	-- { origCellOID, x, z, y, heading }
	spawnPoints = {
		-- Cell 7125560 (entry chamber)
		{7125560, -1.0, -9.9, 3.9, 23}, {7125560, 1.0, -17.0, -9.2, -48}, {7125560, -1.3, -17.4, -9.2, 35},
		-- Cell 7125561
		{7125561, -18.2, -29.1, -14.7, -157}, {7125561, -12.9, -27.3, -25.7, -12}, {7125561, -28.7, -28.6, -29.1, -1},
		{7125561, -37.9, -30.9, -28.0, -67}, {7125561, -42.3, -32.8, -26.5, 118}, {7125561, -36.9, -31.5, -24.4, -136},
		{7125561, -47.8, -37.2, -6.3, 152}, {7125561, -7.5, -30.3, -44.4, -166}, {7125561, -7.8, -30.0, -51.0, -24},
		{7125561, -12.9, -30.2, -50.5, 49}, {7125561, -34.0, -31.6, -14.6, 124}, {7125561, -28.8, -30.5, -14.9, -108},
		{7125561, -4.9, -30.0, -47.2, -108}, {7125561, -11.6, -30.7, -45.9, 141},
		-- Cell 7125578
		{7125578, 18.3, -21.2, -16.8, -175}, {7125578, 15.7, -28.0, -41.1, 20}, {7125578, 18.5, -27.7, -39.4, -86},
		{7125578, 18.5, -33.1, -54.9, -15},
		-- Cell 7125579
		{7125579, 15.7, -35.4, -69.0, 136}, {7125579, 18.7, -35.3, -68.4, -156}, {7125579, 18.5, -35.2, -76.5, -70},
		{7125579, 14.7, -35.4, -76.8, 55}, {7125579, 17.2, -35.2, -82.1, 1}, {7125579, -10.6, -34.5, -81.7, 95},
		{7125579, -5.3, -35.1, -82.5, -82}, {7125579, -6.8, -35.1, -69.0, -64}, {7125579, -6.4, -35.1, -64.6, -125},
		{7125579, -10.7, -34.7, -62.6, 152}, {7125579, -16.3, -35.0, -76.4, 41}, {7125579, 7.4, -35.6, -83.4, 24},
		{7125579, 2.2, -35.6, -82.9, 55}, {7125579, -12.0, -34.9, -78.5, 114},
		-- Cell 7125581
		{7125581, -18.3, -43.9, -107.5, 48}, {7125581, -15.0, -43.5, -107.7, 3}, {7125581, -13.3, -43.5, -106.8, -45},
		{7125581, -11.9, -43.8, -101.6, -117}, {7125581, -17.3, -44.2, -101.8, 152}, {7125581, -32.9, -44.4, -98.8, 43},
		{7125581, -36.0, -44.0, -93.4, 90}, {7125581, -37.0, -44.0, -115.0, -58}, {7125581, -41.0, -44.5, -114.7, -10},
		{7125581, -56.7, -50.8, -96.4, 139}, {7125581, -52.5, -48.8, -95.4, -141}, {7125581, -53.5, -49.6, -99.6, -47},
		{7125581, -53.4, -49.4, -114.6, -27},
		-- Cell 7125568
		{7125568, -114.2, -69.8, -116.7, 32}, {7125568, -113.6, -69.7, -112.4, 159}, {7125568, -110.7, -69.6, -107.9, 163},
		{7125568, -103.8, -69.6, -103.5, -170}, {7125568, -97.4, -70.4, -103.4, -85}, {7125568, -89.3, -71.6, -106.5, 174},
		{7125568, -89.0, -71.6, -111.2, -5}, {7125568, -81.2, -72.1, -107.0, 61}, {7125568, -78.7, -71.3, -103.4, 133},
		{7125568, -74.5, -71.0, -108.0, -78},
		-- Cell 7125587
		{7125587, -42.8, -66.2, -153.7, -139}, {7125587, -41.9, -66.1, -157.9, -100}, {7125587, -45.7, -66.8, -158.0, 47},
		{7125587, -41.4, -66.0, -168.5, -103}, {7125587, -44.0, -65.7, -186.4, -62}, {7125587, -49.5, -66.1, -189.1, -12},
		{7125587, -55.3, -65.7, -187.0, 25}, {7125587, -57.6, -66.0, -181.7, 81}, {7125587, -54.0, -65.8, -175.4, 128},
		{7125587, -68.3, -66.3, -165.7, 20}, {7125587, -61.2, -65.8, -165.7, -24}, {7125587, -80.2, -65.0, -160.7, -43},
		{7125587, -87.8, -66.2, -160.6, 51}, {7125587, -87.4, -65.1, -199.0, 44}, {7125587, -87.1, -65.5, -191.8, 98},
		{7125587, -78.8, -66.0, -196.7, -103}, {7125587, -84.4, -66.4, -176.7, 132}, {7125587, -73.9, -65.6, -174.3, -162},
		{7125587, -80.7, -66.3, -185.9, -27},
		-- Cell 7125588 (deepest chamber -- dark jedi stronghold)
		{7125588, -57.7, -66.6, -207.2, 10}, {7125588, -50.5, -66.6, -214.0, -94}, {7125588, -60.2, -65.5, -223.7, 110},
		{7125588, -51.0, -65.0, -229.2, -81}, {7125588, -68.4, -64.6, -231.2, 113}, {7125588, -66.4, -65.9, -239.1, 67},
		{7125588, -55.4, -66.0, -238.9, -37}, {7125588, -55.2, -65.7, -232.7, -122},
		-- Cell 7125585
		{7125585, -17.1, -67.7, -115.7, 45}, {7125585, -16.1, -67.6, -102.7, -130}, {7125585, 1.1, -71.4, -114.5, 57},
		{7125585, 6.8, -71.8, -114.7, -19}, {7125585, 10.4, -72.1, -108.7, -111}, {7125585, 4.4, -71.5, -106.9, 147},
		{7125585, 9.1, -70.1, -99.6, -94}, {7125585, -1.6, -68.2, -91.1, 118}, {7125585, 9.8, -66.8, -79.8, -154},
		{7125585, 8.5, -67.2, -82.7, 25},
		-- Cell 7125564
		{7125564, -63.1, -46.8, -71.2, -91}, {7125564, -62.9, -46.6, -74.6, -63}, {7125564, -68.5, -46.8, -75.6, -30},
		{7125564, -75.2, -47.0, -74.7, -2}, {7125564, -79.8, -46.3, -72.6, 11}, {7125564, -83.3, -47.3, -67.2, 57},
		{7125564, -81.8, -46.5, -41.4, 159}, {7125564, -77.7, -46.9, -47.7, -55}, {7125564, -73.8, -29.9, -40.5, -90},
		{7125564, -75.4, -29.9, -43.3, -49}, {7125564, -80.4, -31.0, -43.7, -11}, {7125564, -82.9, -30.8, -38.7, 108},
		{7125564, -61.6, -30.2, -48.5, -125}, {7125564, -62.3, -30.9, -58.1, -58}, {7125564, -73.9, -31.8, -63.2, -86},
		{7125564, -73.0, -31.5, -71.4, -74}, {7125564, -65.6, -30.5, -75.4, 47}, {7125564, -62.0, -30.0, -74.4, -29},
		-- Cell 7125575
		{7125575, -122.5, -57.5, -24.2, 130}, {7125575, -123.3, -57.6, -29.4, 64}, {7125575, -114.6, -58.0, -34.7, 51},
		{7125575, -111.9, -57.6, -34.8, -63}, {7125575, -112.9, -58.1, -32.5, -159}, {7125575, -112.7, -57.6, -25.0, 129},
		{7125575, -106.8, -57.5, -24.9, -98}, {7125575, -106.6, -58.1, -28.7, -54}, {7125575, -101.6, -58.5, -37.1, -27},
		-- Cell 7125570
		{7125570, -121.0, -53.9, -81.2, -121}, {7125570, -123.9, -53.8, -81.3, -106}, {7125570, -128.7, -53.7, -90.7, -1},
		{7125570, -142.0, -53.8, -78.8, 135}, {7125570, -146.2, -53.8, -82.9, 64}, {7125570, -145.9, -53.8, -89.8, 53},
		{7125570, -133.5, -53.8, -78.4, 117},
		-- Cell 7125569
		{7125569, -164.9, -49.6, -63.4, 146}, {7125569, -161.6, -49.6, -64.5, -108}, {7125569, -160.1, -49.6, -71.3, -171},
		{7125569, -163.1, -50.0, -73.5, 107}, {7125569, -162.3, -49.9, -76.7, 39}, {7125569, -163.3, -49.8, -80.8, 36},
		{7125569, -159.8, -50.0, -80.6, 29}, {7125569, -163.8, -49.4, -86.8, 32}, {7125569, -161.8, -49.7, -83.5, -152},
		-- Cell 7125565
		{7125565, -135.0, -49.7, -60.2, 128}, {7125565, -132.6, -49.9, -59.7, -168}, {7125565, -130.6, -49.6, -62.0, -87},
		{7125565, -133.3, -49.5, -63.8, -6}, {7125565, -108.7, -52.4, -57.9, -144}, {7125565, -89.9, -49.6, -60.9, 84},
		{7125565, -100.6, -51.6, -64.8, -34}, {7125565, -95.4, -50.6, -54.7, -141},
		-- Cell 7125571
		{7125571, -176.7, -53.8, -122.5, 54}, {7125571, -168.3, -54.3, -116.4, -144}, {7125571, -167.5, -54.9, -123.2, 9},
		{7125571, -177.1, -52.7, -109.3, 118},
		-- Cell 7125576
		{7125576, -104.6, -42.4, -9.1, 179}, {7125576, -107.1, -42.0, -21.1, 9}, {7125576, -123.1, -47.9, -11.7, 66},
	},

	-- The 30 lootable crystal caches, scattered over every chamber. Coordinates
	-- are nudged off known-good Squill floor positions so the crates always land
	-- on walkable ground rather than inside a wall: { origCellOID, x, z, y }
	crystalContainerSpots = {
		{7125560,   2.6, -17.0,  -10.4},
		{7125561, -19.8, -29.1,  -16.1},
		{7125561, -39.4, -30.9,  -26.6},
		{7125561,  -9.3, -30.0,  -52.4},
		{7125578,  16.8, -21.2,  -18.2},
		{7125578,  17.0, -33.1,  -53.5},
		{7125579,  14.2, -35.4,  -70.4},
		{7125579, -12.1, -34.5,  -80.3},
		{7125579,   3.7, -35.6,  -84.3},
		{7125581, -19.8, -43.9, -106.1},
		{7125581, -34.5, -44.0,  -94.8},
		{7125581, -55.0, -49.6,  -98.2},
		{7125568, -112.7, -69.8, -115.3},
		{7125568,  -79.7, -72.1, -108.4},
		{7125587, -44.3, -66.2, -152.3},
		{7125587, -53.8, -65.7, -188.4},
		{7125587, -86.3, -66.2, -159.2},
		{7125588, -59.2, -66.6, -205.8},
		{7125588, -64.9, -65.9, -240.5},
		{7125585, -18.6, -67.7, -114.3},
		{7125585,   7.6, -70.1, -101.0},
		{7125564, -61.6, -46.8,  -72.6},
		{7125564, -80.3, -46.5,  -42.8},
		{7125564, -72.4, -31.8,  -61.8},
		{7125575, -121.0, -57.5, -25.6},
		{7125570, -127.2, -53.7, -89.3},
		{7125569, -161.8, -49.8, -79.4},
		{7125565, -131.8, -49.5, -62.4},
		{7125571, -169.8, -54.3, -115.0},
		{7125576, -105.6, -42.0, -22.5},
	},

	-- "Nightsister Crystal" glowing crystal deco (ice stilagmites). Full collision
	-- meshes -- keep them out of corridor / chamber centerlines entirely.
	nightsisterCrystalTemplates = {
		"object/static/structure/general/cave_stalagmite_ice_style_01.iff",
		"object/static/structure/general/cave_stalagmite_ice_style_02.iff",
		"object/static/structure/general/cave_stalagmite_ice_style_03.iff",
		"object/static/structure/general/cave_stalagmite_ice_style_04.iff",
		"object/static/structure/general/cave_stalagmite_ice_style_05.iff",
		"object/static/structure/general/cave_stalagmite_ice_style_06.iff",
		"object/static/structure/general/cave_stalagmite_ice_style_07.iff",
		"object/static/structure/general/cave_stalagmite_ice_style_08.iff",
		"object/static/structure/general/cave_stalagmite_ice_style_09.iff",
	},
	-- Alcove-only placements. No crystals in the entry (7125560) or first tunnel
	-- (7125578) -- those were blocking the path near world ~640,-163 and ~655,-190.
	-- { origCellOID, x, z, y, heading }
	nightsisterCrystalSpots = {
		{7125561, -47.5, -37.0,  -6.5, 160},
		{7125561, -36.5, -31.5, -24.0, 300},
		{7125579, -16.5, -34.7, -62.0, 140},
		{7125579,  19.0, -35.2, -82.5, 220},
		{7125581, -56.5, -50.5, -114.0,  40},
		{7125581, -11.5, -43.5, -100.5, 200},
		{7125568, -114.5, -69.8, -117.5,  30},
		{7125568,  -74.0, -71.0, -108.5, 250},
		{7125587, -87.5, -66.0, -160.0, 120},
		{7125587, -44.0, -65.5, -189.0, 200},
		{7125588, -68.5, -64.5, -239.5,  80},
		{7125588, -50.0, -66.5, -207.0, 240},
		{7125585,  10.5, -66.5, -79.0, 200},
		{7125585, -17.5, -67.5, -116.5,  40},
		{7125564, -83.5, -47.0, -41.0, 160},
		{7125564, -61.5, -30.0, -48.0, 220},
		{7125575, -123.5, -57.5, -34.5,  50},
		{7125575, -101.0, -58.5, -24.5, 200},
		{7125570, -146.5, -53.8, -89.5,  40},
		{7125569, -164.5, -49.4, -86.5,  20},
		{7125565,  -89.5, -49.6, -54.5, 240},
		{7125571, -177.5, -52.5, -109.0, 140},
		{7125576, -123.5, -47.5, -12.5, 100},
	},
	-- Prior blocking layouts: radial cm:nscrystal:i:j and corridor cm:nscrystal:v2:i
	nightsisterCrystalLegacyClusterCount = 11,
	nightsisterCrystalLegacyV2Count = 40,

	-- Cave boss, posted in the deepest chamber (cell 7125588).
	bossTemplate = "fcm_charal",
	bossRespawn = 3600,
	bossSpawn = { 7125588, -66.4, -65.9, -239.1, 20 },

	-- Decorative tato stilagmites. Kept off corridor centerlines (entry + first
	-- tunnel were stacking with nightsister crystals and blocking ~640,-163 /
	-- ~655,-190). { origCellOID, x, z, y }
	crystalFormations = {
		{7125560, 5.0, -16.5, 2.5},
		{7125561, -42.0, -32.5, -26.5},
		{7125578, 20.5, -21.5, -15.5},
		{7125579, -15.5, -34.8, -63.0},
		{7125581, -56.0, -50.0, -115.0},
		{7125568, -114.0, -69.8, -117.0},
		{7125587, -87.0, -66.0, -199.0},
		{7125588, -68.0, -64.5, -239.5},
		{7125585, 10.0, -66.8, -80.0},
		{7125564, -83.0, -47.0, -42.0},
		{7125575, -123.0, -57.5, -34.0},
		{7125570, -146.0, -53.8, -90.0},
		{7125569, -164.5, -49.4, -87.0},
		{7125565, -89.5, -49.6, -55.0},
		{7125571, -177.5, -52.5, -109.5},
		{7125576, -123.5, -47.5, -12.0},
	},

	-- Dim flame torches: { origCellOID, x, z, y }
	torches = {
		{7125560, 3.0, -17.0, -9.0},
		{7125561, -20.0, -30.0, -30.0},
		{7125578, 16.0, -33.0, -55.0},
		{7125579, -14.0, -35.0, -70.0},
		{7125581, -34.0, -44.0, -98.0},
		{7125568, -85.0, -71.5, -108.0},
		{7125587, -50.0, -66.0, -190.0},
		{7125588, -66.0, -65.0, -232.0},
		{7125585, 8.0, -67.0, -82.0},
		{7125564, -80.0, -31.0, -44.0},
		{7125575, -107.0, -58.0, -29.0},
		{7125570, -145.0, -53.8, -83.0},
		{7125569, -160.0, -50.0, -81.0},
		{7125565, -132.0, -49.7, -60.0},
		{7125571, -177.0, -53.0, -110.0},
		{7125576, -105.0, -42.0, -21.0},
	},

	-- Pockets of greenish poison fog in the deeper chambers: { origCellOID, x, z, y }
	poisonFog = {
		{7125581, -50.0, -49.0, -105.0},
		{7125587, -55.0, -66.0, -185.0},
		{7125588, -58.0, -66.0, -228.0},
		{7125585, 4.0, -71.0, -110.0},
		{7125570, -135.0, -53.8, -84.0},
		{7125569, -162.0, -49.8, -78.0},
	},

	-- Dense spider webbing draped through the chambers the spiders infest.
	-- Hermit spiders + nightspiders make up the bulk of the pool, so every
	-- chamber gets a tight cluster of web statics for a "spider den" look. Each
	-- anchor below is a representative spider spawn point in its chamber; the
	-- cluster offsets fan several webs out around it and the templates cycle for
	-- variety.
	spiderWebTemplates = {
		"object/static/structure/general/web_01.iff",
		"object/static/structure/general/web_02.iff",
		"object/static/structure/general/web_03.iff",
		"object/static/structure/general/web_04.iff",
		"object/static/structure/general/web_05.iff",
		"object/static/structure/general/web_06.iff",
		"object/static/structure/general/web_07.iff",
	},
	-- One dense patch around an anchor: { dx, dz, dy }
	spiderWebClusterOffsets = {
		{  0.0, 0.0,  0.0 },
		{  2.6, 0.0,  1.4 },
		{ -2.2, 0.0,  2.3 },
		{  1.7, 0.0, -2.6 },
		{ -2.7, 0.0, -1.6 },
		{  0.8, 1.8,  0.6 },
		{ -1.2, 1.6, -0.9 },
	},
	-- Web cluster anchors (one per chamber): { origCellOID, x, z, y }
	spiderWebs = {
		{7125560, -1.0, -9.9, 3.9},
		{7125561, -18.2, -29.1, -14.7},
		{7125578, 18.3, -21.2, -16.8},
		{7125579, 15.7, -35.4, -69.0},
		{7125581, -18.3, -43.9, -107.5},
		{7125568, -114.2, -69.8, -116.7},
		{7125587, -42.8, -66.2, -153.7},
		{7125588, -57.7, -66.6, -207.2},
		{7125585, -17.1, -67.7, -115.7},
		{7125564, -63.1, -46.8, -71.2},
		{7125575, -122.5, -57.5, -24.2},
		{7125570, -121.0, -53.9, -81.2},
		{7125569, -164.9, -49.6, -63.4},
		{7125565, -135.0, -49.7, -60.2},
		{7125571, -176.7, -53.8, -122.5},
		{7125576, -104.6, -42.4, -9.1},
	},
}

registerScreenPlay("NabooForgottenCrystalMineScreenPlay", true)

function NabooForgottenCrystalMineScreenPlay:start()
	if (not isZoneEnabled(self.planet)) then
		return
	end

	local pBuilding = self:ensureCaveBuilding()

	if (pBuilding == nil) then
		printLuaError("NabooForgottenCrystalMineScreenPlay: cave building could not be spawned; aborting population")
		return
	end

	self:spawnMobiles(pBuilding)
	self:spawnEntranceGuards()
	self:spawnCaveBoss(pBuilding)
	self:spawnAmbiance(pBuilding)
	self:spawnSpiderWebs(pBuilding)
	self:spawnNightsisterCrystals(pBuilding)
	self:wireBuildingObservers(pBuilding)

	-- Spawn crystal loot containers immediately, then retry after cells finish loading.
	self:spawnCrystalContainers(pBuilding)
	createEvent(self.crystalSpawnDelayMs, self.screenplayName, "spawnCrystalContainersRetry", pBuilding, "")
end

function NabooForgottenCrystalMineScreenPlay:spawnCrystalContainersRetry(pBuilding, args)
	pBuilding = pBuilding or self:getCaveBuilding()
	if (pBuilding == nil) then
		return
	end
	self:spawnCrystalContainers(pBuilding)
end

-- Posts the dark jedi welcoming party in the open, ~10m in front of the cave
-- mouth. Guards are spread laterally so they don't stack, and each is dropped to
-- terrain height at its own position.
function NabooForgottenCrystalMineScreenPlay:despawnEntranceGuards()
	for i = 1, #self.entranceGuards do
		local key = self.caveOIDKey .. ":guard:" .. i
		local oidStr = readStringData(key)
		if (oidStr ~= nil and oidStr ~= "") then
			local oid = tonumber(oidStr)
			if (oid ~= nil) then
				local pMob = getSceneObject(oid)
				if (pMob ~= nil) then
					SceneObject(pMob):destroyObjectFromWorld()
				end
			end
			deleteStringData(key)
		end
	end
end

function NabooForgottenCrystalMineScreenPlay:spawnEntranceGuards()
	self:despawnEntranceGuards()

	local fx, fy = self.entranceForward[1], self.entranceForward[2]
	-- Perpendicular (lateral) unit vector used to line the guards up side to side.
	local lx, ly = fy, -fx

	local baseX = self.caveX + fx * self.entranceGuardDistance
	local baseY = self.caveY + fy * self.entranceGuardDistance

	for i = 1, #self.entranceGuards do
		local g = self.entranceGuards[i]
		local lateral = g[2]
		local x = baseX + lx * lateral
		local y = baseY + ly * lateral
		local z = self:resolveGroundZ(x, y)

		local pMob = spawnMobile(self.planet, g[1], self.mobRespawn, x, z, y, self.entranceGuardHeading, 0)
		self:configureCaveMob(pMob, g[1])
		if (pMob ~= nil) then
			writeStringData(self.caveOIDKey .. ":guard:" .. i, tostring(SceneObject(pMob):getObjectID()))
		end
	end
end

-- Applies post-spawn cave rules.
--
-- Denizens are kept from fighting each other by their shared social group, set
-- on the fcm_ creature templates. Do NOT reintroduce setNoAiAggro() here:
-- NOAIAGGRO lives in the persisted creatureBitmask, and scripts/ai/templates.lua
-- maps it to the "rootStatic" tree, so once the agent is reloaded from the
-- database its whole behaviour tree goes inert and it ignores players too.
-- Existing agents carrying the flag from earlier builds are repaired here.
function NabooForgottenCrystalMineScreenPlay:configureCaveMob(pMob, mobileTemplate)
	if (pMob == nil or not SceneObject(pMob):isAiAgent()) then
		return
	end

	AiAgent(pMob):removeObjectFlag(AI_NOAIAGGRO)
	AiAgent(pMob):setAITemplate()

	if (mobileTemplate == nil) then
		mobileTemplate = CreatureObject(pMob):getCreatureTemplateName()
	end

	if (mobileTemplate == "fcm_dark_jedi_knight" or mobileTemplate == "fcm_dark_jedi_master") then
		createObserver(OBJECTDESTRUCTION, self.screenplayName, "onFcmDarkJediKilled", pMob)
	end
end

-- Posts the cave boss in the deepest chamber. Persisted by OID so restarts
-- reuse the existing boss instead of stacking a new one each boot.
function NabooForgottenCrystalMineScreenPlay:spawnCaveBoss(pBuilding)
	local b = self.bossSpawn
	local cellId = self:resolveCellId(pBuilding, b[1])

	if (cellId == nil) then
		return
	end

	local key = self:getDecorPersistenceKey(pBuilding, "cm:boss")
	local oidStr = readStringData(key)

	if (oidStr ~= nil and oidStr ~= "") then
		local oid = tonumber(oidStr)
		if (oid ~= nil and getSceneObject(oid) ~= nil) then
			return
		end
		deleteStringData(key)
	end

	local pBoss = spawnMobile(self.planet, self.bossTemplate, self.bossRespawn, b[2], b[3], b[4], b[5], cellId)

	if (pBoss == nil) then
		printLuaError("NabooForgottenCrystalMineScreenPlay: failed to spawn cave boss " .. tostring(self.bossTemplate))
		return
	end

	self:configureCaveMob(pBoss, self.bossTemplate)
	writeStringData(key, tostring(SceneObject(pBoss):getObjectID()))
end

function NabooForgottenCrystalMineScreenPlay:onFcmDarkJediKilled(pVictim, pKiller)
	if (pVictim == nil) then
		return 1
	end

	-- Run after engine death-loot; repopulate if the corpse inventory is still empty.
	self:seedDarkJediLoot(pVictim, nil)
	return 1
end

-- Safety net: if engine death-loot did not populate the corpse, roll dark_jedi_tier_5.
function NabooForgottenCrystalMineScreenPlay:seedDarkJediLoot(pVictim, args)
	if (pVictim == nil or not SceneObject(pVictim):isCreatureObject()) then
		return
	end

	local pInv = SceneObject(pVictim):getSlottedObject("inventory")
	if (pInv == nil or SceneObject(pInv):getContainerObjectsSize() > 0) then
		return
	end

	createLoot(pInv, "dark_jedi_tier_5", CreatureObject(pVictim):getLevel(), true)
end

-- Resolves Naboo terrain height at the given world coordinates (defaults to the
-- cave origin) by using a throwaway reference creature (getTerrainHeight needs a
-- zoned object). Falls back to caveZFallback if the query is unavailable.
function NabooForgottenCrystalMineScreenPlay:resolveGroundZ(x, y)
	x = x or self.caveX
	y = y or self.caveY

	local z = self.caveZFallback

	local pRef = spawnMobile(self.planet, "hermit_spider", 0, x, self.caveZFallback, y, 0, 0)

	if (pRef ~= nil) then
		local terrainZ = getTerrainHeight(pRef, x, y)
		if (terrainZ ~= nil) then
			z = terrainZ
		end
		SceneObject(pRef):destroyObjectFromWorld()
	end

	return z
end

-- Spawns (or reuses) the cave building. OID is persisted as a string so 64-bit
-- object IDs are not truncated by Lua number limits. If placement version or
-- world coords changed, destroy the old building and spawn at the new site.
function NabooForgottenCrystalMineScreenPlay:ensureCaveBuilding()
	local versionKey = self.caveOIDKey .. ":placementVersion"
	local placedVersion = tonumber(readStringData(versionKey)) or 0

	local oidStr = readStringData(self.caveOIDKey)

	if (oidStr ~= nil and oidStr ~= "") then
		local oid = tonumber(oidStr)
		if (oid ~= nil) then
			local pExisting = getSceneObject(oid)
			if (pExisting ~= nil and SceneObject(pExisting):isBuildingObject()) then
				local bx = SceneObject(pExisting):getWorldPositionX()
				local by = SceneObject(pExisting):getWorldPositionY()
				local coordsMatch = (math.abs(bx - self.caveX) < 5.0) and (math.abs(by - self.caveY) < 5.0)

				if (coordsMatch and placedVersion == self.cavePlacementVersion) then
					return pExisting
				end

				print("[ForgottenCrystalMine] Relocating cave building from (" ..
					tostring(math.floor(bx)) .. ", " .. tostring(math.floor(by)) .. ") to (" ..
					tostring(self.caveX) .. ", " .. tostring(self.caveY) .. ")")
				SceneObject(pExisting):destroyObjectFromWorld()
			end
		end
		deleteStringData(self.caveOIDKey)
	end

	local z = self:resolveGroundZ()

	local pBuilding = spawnSceneObject(self.planet, self.caveTemplate, self.caveX, z, self.caveY, 0, 1, 0, 0, 0)

	if (pBuilding == nil) then
		printLuaError("NabooForgottenCrystalMineScreenPlay: spawnSceneObject failed for cave building")
		return nil
	end

	writeStringData(self.caveOIDKey, tostring(SceneObject(pBuilding):getObjectID()))
	writeStringData(versionKey, tostring(self.cavePlacementVersion))
	return pBuilding
end

function NabooForgottenCrystalMineScreenPlay:getCaveBuilding()
	local oidStr = readStringData(self.caveOIDKey)

	if (oidStr == nil or oidStr == "") then
		return nil
	end

	local oid = tonumber(oidStr)
	if (oid == nil) then
		return nil
	end

	local pBuilding = getSceneObject(oid)
	if (pBuilding == nil or not SceneObject(pBuilding):isBuildingObject()) then
		return nil
	end

	return pBuilding
end

function NabooForgottenCrystalMineScreenPlay:isPlayerInCave(pPlayer)
	if (pPlayer == nil) then
		return false
	end

	local pBuilding = self:getCaveBuilding()
	if (pBuilding == nil) then
		return false
	end

	local buildingId = SceneObject(pBuilding):getObjectID()
	local pParent = SceneObject(pPlayer):getParent()

	while (pParent ~= nil) do
		if (SceneObject(pParent):getObjectID() == buildingId) then
			return true
		end
		pParent = SceneObject(pParent):getParent()
	end

	return false
end

function NabooForgottenCrystalMineScreenPlay:wireBuildingObservers(pBuilding)
	if (pBuilding == nil) then
		return
	end

	createObserver(ENTEREDBUILDING, self.screenplayName, "onEnteredCave", pBuilding)
end

function NabooForgottenCrystalMineScreenPlay:onEnteredCave(pBuilding, pPlayer)
	if (pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature()) then
		return 0
	end

	createObserver(LOGGEDOUT, self.screenplayName, "onPlayerLoggedOutInCave", pPlayer, 1)
	return 0
end

function NabooForgottenCrystalMineScreenPlay:onPlayerLoggedOutInCave(pPlayer)
	if (pPlayer == nil) then
		return 1
	end

	if (not self:isPlayerInCave(pPlayer)) then
		return 1
	end

	SceneObject(pPlayer):switchZone(self.logoutExitPlanet, self.logoutExitX, self.logoutExitZ, self.logoutExitY, 0)
	return 1
end

function NabooForgottenCrystalMineScreenPlay:playerLoggedOut(pPlayer)
	if (pPlayer == nil) then
		return
	end

	if (not self:isPlayerInCave(pPlayer)) then
		return
	end

	SceneObject(pPlayer):switchZone(self.logoutExitPlanet, self.logoutExitX, self.logoutExitZ, self.logoutExitY, 0)
end

-- Maps a reference-layout snapshot cell OID to the live cell OID on the spawned
-- building via cell index.
function NabooForgottenCrystalMineScreenPlay:resolveCellId(pBuilding, origCellOID)
	if (pBuilding == nil or not SceneObject(pBuilding):isBuildingObject()) then
		return nil
	end

	local cellIndex = origCellOID - self.CELL_OID_BASE
	if (cellIndex < 1) then
		return nil
	end

	local total = BuildingObject(pBuilding):getTotalCellNumber()
	if (total == nil or cellIndex > total) then
		printLuaError("NabooForgottenCrystalMineScreenPlay: cell index " .. tostring(cellIndex) .. " exceeds total cells " .. tostring(total))
		return nil
	end

	local pCell = BuildingObject(pBuilding):getCell(cellIndex)
	if (pCell == nil) then
		return nil
	end

	return SceneObject(pCell):getObjectID()
end

function NabooForgottenCrystalMineScreenPlay:pickMob()
	local total = 0
	for i = 1, #self.mobPool do
		total = total + self.mobPool[i][2]
	end

	local roll = getRandomNumber(1, total)
	local acc = 0
	for i = 1, #self.mobPool do
		acc = acc + self.mobPool[i][2]
		if (roll <= acc) then
			return self.mobPool[i][1]
		end
	end

	return self.mobPool[1][1]
end

function NabooForgottenCrystalMineScreenPlay:spawnMobiles(pBuilding)
	for i = 1, #self.spawnPoints do
		local s = self.spawnPoints[i]
		local cellId = self:resolveCellId(pBuilding, s[1])
		if (cellId ~= nil) then
			local mobTemplate = self:pickMob()
			local pMob = spawnMobile(self.planet, mobTemplate, self.mobRespawn, s[2], s[3], s[4], s[5], cellId)
			self:configureCaveMob(pMob, mobTemplate)
		end
	end
end

-- Decorative stalagmites marking the crystal seams. Purely visual; the lootable
-- caches are separate objects (see spawnCrystalContainers).
function NabooForgottenCrystalMineScreenPlay:spawnCrystalFormations(pBuilding)
	for i = 1, #self.crystalFormations do
		local f = self.crystalFormations[i]
		local cellId = self:resolveCellId(pBuilding, f[1])
		if (cellId ~= nil) then
			self:spawnPersistentDecor(pBuilding, "cm:stalagmite:v2:" .. i, self.crystalStalagmiteTemplate, f[2], f[3], f[4], cellId)
		end
	end
end

function NabooForgottenCrystalMineScreenPlay:spawnCrystalContainers(pBuilding)
	self:spawnCrystalFormations(pBuilding)

	local templateCount = #self.crystalContainerTemplates

	for i = 1, #self.crystalContainerSpots do
		local s = self.crystalContainerSpots[i]
		local cellId = self:resolveCellId(pBuilding, s[1])
		if (cellId ~= nil) then
			local template = self.crystalContainerTemplates[((i - 1) % templateCount) + 1]
			local pContainer = self:ensureCrystalContainer(pBuilding, i, template, s[2], s[3], s[4], cellId)
			if (pContainer ~= nil) then
				self:armCrystalContainer(pContainer)
			end
		end
	end
end

-- Destroys a previously persisted decor object by shared-memory key.
function NabooForgottenCrystalMineScreenPlay:destroyPersistedDecor(pBuilding, tag)
	local key = self:getDecorPersistenceKey(pBuilding, tag)
	local oidStr = readStringData(key)

	if (oidStr == nil or oidStr == "") then
		return
	end

	local oid = tonumber(oidStr)
	if (oid ~= nil) then
		local pExisting = getSceneObject(oid)
		if (pExisting ~= nil) then
			SceneObject(pExisting):destroyObjectFromWorld()
			SceneObject(pExisting):destroyObjectFromDatabase()
		end
	end

	deleteStringData(key)
end

-- Shared-memory keys are wiped on restart; orphaned crystals can remain parented
-- to building cells. Sweep every cell and remove ice / large tato stilagmites so
-- prior blocking layouts cannot survive a boot.
function NabooForgottenCrystalMineScreenPlay:sweepOrphanCrystalDecor(pBuilding)
	if (pBuilding == nil or not SceneObject(pBuilding):isBuildingObject()) then
		return
	end

	local total = BuildingObject(pBuilding):getTotalCellNumber()
	if (total == nil) then
		return
	end

	for cellIndex = 1, total do
		local pCell = BuildingObject(pBuilding):getCell(cellIndex)
		if (pCell ~= nil) then
			local size = SceneObject(pCell):getContainerObjectsSize()
			for i = size - 1, 0, -1 do
				local pObj = SceneObject(pCell):getContainerObject(i)
				if (pObj ~= nil) then
					local path = SceneObject(pObj):getTemplateObjectPath()
					if (path ~= nil and (string.find(path, "cave_stalagmite_ice_style", 1, true)
							or string.find(path, "cave_stalagmite_tato_s01_large", 1, true))) then
						SceneObject(pObj):destroyObjectFromWorld()
						SceneObject(pObj):destroyObjectFromDatabase()
					end
				end
			end
		end
	end
end

-- Removes prior nightsister / stilagmite layouts that blocked chamber routes.
function NabooForgottenCrystalMineScreenPlay:cleanupLegacyNightsisterCrystals(pBuilding)
	local formationCount = #self.crystalFormations
	local legacyCount = self.nightsisterCrystalLegacyClusterCount

	for i = 1, formationCount do
		for j = 1, legacyCount do
			self:destroyPersistedDecor(pBuilding, "cm:nscrystal:" .. i .. ":" .. j)
		end
		self:destroyPersistedDecor(pBuilding, "cm:stalagmite:" .. i)
		self:destroyPersistedDecor(pBuilding, "cm:stalagmite:v2:" .. i)
	end

	for i = 1, self.nightsisterCrystalLegacyV2Count do
		self:destroyPersistedDecor(pBuilding, "cm:nscrystal:v2:" .. i)
	end

	self:sweepOrphanCrystalDecor(pBuilding)
end

-- Places alcove-only Nightsister crystals so chamber walkways stay open.
function NabooForgottenCrystalMineScreenPlay:spawnNightsisterCrystals(pBuilding)
	self:cleanupLegacyNightsisterCrystals(pBuilding)

	local styleCount = #self.nightsisterCrystalTemplates

	for i = 1, #self.nightsisterCrystalSpots do
		local s = self.nightsisterCrystalSpots[i]
		local cellId = self:resolveCellId(pBuilding, s[1])
		if (cellId ~= nil) then
			local template = self.nightsisterCrystalTemplates[((i - 1) % styleCount) + 1]
			self:spawnPersistentDecor(pBuilding, "cm:nscrystal:v3:" .. i, template, s[2], s[3], s[4], cellId, s[5])
		end
	end
end

function NabooForgottenCrystalMineScreenPlay:getDecorPersistenceKey(pBuilding, tag)
	return self.screenplayName .. ":" .. tostring(SceneObject(pBuilding):getObjectID()) .. ":" .. tag
end

function NabooForgottenCrystalMineScreenPlay:isDecorInBuilding(pBuilding, pObj, cellId)
	if (pBuilding == nil or pObj == nil) then
		return false
	end

	if (SceneObject(pObj):getParentID() ~= cellId) then
		return false
	end

	local buildingId = SceneObject(pBuilding):getObjectID()
	local pParent = SceneObject(pObj):getParent()

	while (pParent ~= nil) do
		if (SceneObject(pParent):getObjectID() == buildingId) then
			return true
		end
		pParent = SceneObject(pParent):getParent()
	end

	return false
end

function NabooForgottenCrystalMineScreenPlay:ensureCrystalContainer(pBuilding, index, template, x, z, y, cellId)
	local key = self:getDecorPersistenceKey(pBuilding, "cm:crystal:" .. index)
	local oidStr = readStringData(key)

	if (oidStr ~= nil and oidStr ~= "") then
		local oid = tonumber(oidStr)
		if (oid ~= nil) then
			local pExisting = getSceneObject(oid)
			if (pExisting ~= nil and self:isDecorInBuilding(pBuilding, pExisting, cellId)) then
				if (SceneObject(pExisting):getTemplateObjectPath() == template) then
					return pExisting
				end
				SceneObject(pExisting):destroyObjectFromWorld()
			end
		end
		deleteStringData(key)
	end

	local pContainer = spawnSceneObject(self.planet, template, x, z, y, cellId, 1, 0, 0, 0)
	if (pContainer == nil) then
		printLuaError("NabooForgottenCrystalMineScreenPlay: failed to spawn crystal container " .. tostring(index) .. " in cell " .. tostring(cellId))
		return nil
	end

	writeStringData(key, tostring(SceneObject(pContainer):getObjectID()))
	return pContainer
end

-- Sets up a loot container: names it, opens looting permissions, refreshes loot
-- on open (respecting the hourly rotation timer), and seeds initial loot.
function NabooForgottenCrystalMineScreenPlay:armCrystalContainer(pContainer)
	local container = SceneObject(pContainer)

	container:setCustomObjectName(self.crystalContainerName)
	container:setContainerDefaultAllowPermission(MOVEOUT + OPEN)
	container:setContainerComponent("PlaceableLootContainerComponent")

	if (not hasObserver(OPENCONTAINER, self.screenplayName, "spawnContainerLoot", pContainer)) then
		createObserver(OPENCONTAINER, self.screenplayName, "spawnContainerLoot", pContainer)
	end

	self:spawnContainerLoot(pContainer, nil)
end

function NabooForgottenCrystalMineScreenPlay:spawnContainerLoot(pContainer, pPlayer)
	if (pContainer == nil) then
		return 0
	end

	local container = SceneObject(pContainer)
	local time = getTimestamp()
	local oid = container:getObjectID()

	if (readData(oid) > time) then
		return 0
	end

	writeData(oid, time + self.lootContainerRespawn)

	if (container:getContainerObjectsSize() > 0) then
		return 0
	end

	createLootFromCollection(pContainer, self.lootGroups, self.lootLevel)
	return 0
end

function NabooForgottenCrystalMineScreenPlay:spawnAmbiance(pBuilding)
	for i = 1, #self.torches do
		local t = self.torches[i]
		local cellId = self:resolveCellId(pBuilding, t[1])
		if (cellId ~= nil) then
			self:spawnPersistentDecor(pBuilding, "cm:torch:" .. i, self.torchTemplate, t[2], t[3], t[4], cellId)
		end
	end

	for i = 1, #self.poisonFog do
		local g = self.poisonFog[i]
		local cellId = self:resolveCellId(pBuilding, g[1])
		if (cellId ~= nil) then
			self:spawnPersistentDecor(pBuilding, "cm:fog:" .. i, self.fogTemplate, g[2], g[3], g[4], cellId)
		end
	end
end

-- Drapes a dense patch of spider webbing around each anchor in the spider-
-- infested chambers. Templates cycle so neighbouring webs don't look identical.
function NabooForgottenCrystalMineScreenPlay:spawnSpiderWebs(pBuilding)
	local webCount = #self.spiderWebTemplates

	for i = 1, #self.spiderWebs do
		local w = self.spiderWebs[i]
		local cellId = self:resolveCellId(pBuilding, w[1])
		if (cellId ~= nil) then
			for j = 1, #self.spiderWebClusterOffsets do
				local o = self.spiderWebClusterOffsets[j]
				local template = self.spiderWebTemplates[((i + j) % webCount) + 1]
				self:spawnPersistentDecor(pBuilding, "cm:web:" .. i .. ":" .. j, template, w[2] + o[1], w[3] + o[2], w[4] + o[3], cellId)
			end
		end
	end
end

-- Spawns a decoration/container, persisting its OID so restarts reuse the
-- object instead of stacking duplicates. Returns the object (existing or new).
-- heading is optional and given in degrees.
function NabooForgottenCrystalMineScreenPlay:spawnPersistentDecor(pBuilding, tag, template, x, z, y, cellId, heading)
	local key = self:getDecorPersistenceKey(pBuilding, tag)
	local oidStr = readStringData(key)

	if (oidStr ~= nil and oidStr ~= "") then
		local oid = tonumber(oidStr)
		if (oid ~= nil) then
			local pExisting = getSceneObject(oid)
			if (pExisting ~= nil and self:isDecorInBuilding(pBuilding, pExisting, cellId)) then
				return pExisting
			end
		end
		deleteStringData(key)
	end

	local pObj

	if (heading ~= nil and heading ~= 0) then
		pObj = spawnSceneObject(self.planet, template, x, z, y, cellId, math.rad(heading))
	else
		pObj = spawnSceneObject(self.planet, template, x, z, y, cellId, 1, 0, 0, 0)
	end

	if (pObj == nil) then
		printLuaError("NabooForgottenCrystalMineScreenPlay: failed to spawn decor " .. tostring(template) .. " (" .. tostring(tag) .. ")")
		return nil
	end

	writeStringData(key, tostring(SceneObject(pObj):getObjectID()))
	return pObj
end
