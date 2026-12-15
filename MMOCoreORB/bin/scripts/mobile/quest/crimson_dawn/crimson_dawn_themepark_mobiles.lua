-- Shadows of the Syndicate quest mobiles. Do not reuse Echoes combat templates.

local function addFriendly(name, display, template, convo, stationary)
	local options = CONVERSABLE + INTERESTING + INVULNERABLE + AIENABLED
	local mob = Creature:new {
		objectName = "",
		customName = display,
		socialGroup = "",
		faction = "",
		mobType = MOB_NPC,
		level = 100,
		chanceHit = 0.3,
		damageMin = 50,
		damageMax = 80,
		baseXp = 0,
		baseHAM = 15000,
		baseHAMmax = 15000,
		armor = 0,
		resists = {0, 0, 0, 0, 0, 0, 0, 0, -1},
		meatType = "",
		meatAmount = 0,
		hideType = "",
		hideAmount = 0,
		boneType = "",
		boneAmount = 0,
		milk = 0,
		tamingChance = 0,
		ferocity = 0,
		pvpBitmask = NONE,
		creatureBitmask = NONE,
		optionsBitmask = options,
		diet = HERBIVORE,
		templates = {template},
		lootGroups = {},
		primaryWeapon = "unarmed",
		secondaryWeapon = "none",
		conversationTemplate = convo,
		primaryAttacks = {},
		secondaryAttacks = {},
	}
	CreatureTemplates:addCreatureTemplate(mob, name)
end

-- Neutral and conversable. The bunker guards share the name "Crimson Dawn Enforcer" and cannot be talked to.
addFriendly("syndicate_overseer_kaelen", "Syndicate Overseer Kaelen", "object/mobile/dressed_tatooine_jabba_henchman.iff", "cdKaelenConvoTemplate", false)
addFriendly("crimson_dawn_quest_enforcer", "Dawn Collection Enforcer", "object/mobile/dressed_corsair_destroyer_hum_m.iff", "cdEnforcerConvoTemplate", false)
addFriendly("syndicate_logistics_officer", "Syndicate Logistics Officer", "object/mobile/dressed_criminal_thug_human_male_01.iff", "cdLogisticsConvoTemplate", false)
addFriendly("cd_black_market_vendor", "Crimson Dawn Black-Market Vendor", "object/mobile/dressed_criminal_assassin_human_female_01.iff", "cdVendorConvoTemplate", false)

local function addHostile(name, display, level, ham, dmgMin, dmgMax, template, conversable)
	local opts = AIENABLED
	local mask = AGGRESSIVE + ATTACKABLE + ENEMY
	local convo = ""
	if conversable then
		opts = AIENABLED + CONVERSABLE
		mask = ATTACKABLE
		convo = conversable
	end
	local mob = Creature:new {
		objectName = "",
		customName = display,
		socialGroup = "cd_rogue",
		faction = "",
		mobType = MOB_NPC,
		level = level,
		chanceHit = 8,
		damageMin = dmgMin,
		damageMax = dmgMax,
		baseXp = level * 80,
		baseHAM = ham,
		baseHAMmax = ham + 5000,
		armor = 1,
		resists = {40, 40, 35, 30, 35, 30, 35, 30, -1},
		meatType = "",
		meatAmount = 0,
		hideType = "",
		hideAmount = 0,
		boneType = "",
		boneAmount = 0,
		milk = 0,
		tamingChance = 0,
		ferocity = 0,
		pvpBitmask = mask,
		creatureBitmask = PACK + KILLER,
		optionsBitmask = opts,
		diet = HERBIVORE,
		templates = {template},
		lootGroups = {},
		primaryWeapon = "pirate_weapons_heavy",
		secondaryWeapon = "unarmed",
		conversationTemplate = convo,
		primaryAttacks = merge(riflemanmaster, marksmanmaster, brawlermaster),
		secondaryAttacks = brawlermaster,
	}
	CreatureTemplates:addCreatureTemplate(mob, name)
end

addHostile("cd_slicer_leak", "Syndicate Slicer", 140, 42000, 800, 1200, "object/mobile/dressed_criminal_slicer_human_male_01.iff", "cdSlicerConvoTemplate")
addHostile("cd_extortion_merchant", "Spaceport Merchant", 90, 22000, 400, 700, "object/mobile/dressed_noble_human_male_01.iff", "cdMerchantConvoTemplate")
addHostile("cd_storefront_thug", "Storefront Guard", 130, 36000, 700, 1100, "object/mobile/dressed_criminal_thug_human_male_01.iff", false)
addHostile("cd_rival_thug", "Rival Thug", 150, 48000, 900, 1400, "object/mobile/dressed_corsair_cutthroat_hum_m.iff", false)
addHostile("cd_auditor", "Corporate Auditor", 165, 55000, 1000, 1500, "object/mobile/dressed_noble_old_human_male_01.iff", false)
addHostile("cd_spaceport_witness", "Spaceport Witness", 110, 28000, 500, 800, "object/mobile/dressed_commoner_tatooine_nikto_male_01.iff", false)
addHostile("cd_traitor_lieutenant", "Traitorous Lieutenant", 185, 70000, 1100, 1700, "object/mobile/dressed_death_watch_red.iff", "cdTraitorConvoTemplate")
addHostile("cd_rogue_guard", "Rogue Cell Guard", 160, 52000, 950, 1450, "object/mobile/dressed_death_watch_gold.iff", false)
addHostile("cd_rogue_cell_leader", "Rogue Cell Leader", 210, 95000, 1400, 2100, "object/mobile/dressed_death_watch_silver.iff", "cdRogueLeaderConvoTemplate")
