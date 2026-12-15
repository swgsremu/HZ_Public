-- Jedi Unlock Requirements (replacement for Glowing-style unlock)
-- Prerequisite: Complete JediUnlockMysteriousRelic quest (Path to the Mysterious Relic).
-- Requirements: 5 themepark badges, 5 random professions mastered (per character), 25 POI badges.
-- Kill requirement: 10 kills each of 6 random types from (Nightsisters, Sith Shadows, Dark Jedi, Black Sun, etc.).
-- Based on glowing.lua structure.

local ObjectManager = require("managers.object.object_manager")
local Logger = require("utils.logger")
local RelicConstants = require("screenplays.jedi.jedi_unlock_relic_constants")

-- All 32 professions (master skill name); each character is assigned 5 random from this list.
local ALL_PROFESSIONS = {
	"crafting_architect_master",
	"crafting_armorsmith_master",
	"crafting_artisan_master",
	"outdoors_bio_engineer_master",
	"combat_bountyhunter_master",
	"combat_brawler_master",
	"combat_carbine_master",
	"crafting_chef_master",
	"science_combatmedic_master",
	"combat_commando_master",
	"outdoors_creaturehandler_master",
	"social_dancer_master",
	"science_doctor_master",
	"crafting_droidengineer_master",
	"combat_1hsword_master",
	"social_entertainer_master",
	"social_imagedesigner_master",
	"combat_marksman_master",
	"science_medic_master",
	"crafting_merchant_master",
	"social_musician_master",
	"combat_polearm_master",
	"combat_pistol_master",
	"outdoors_ranger_master",
	"combat_rifleman_master",
	"outdoors_scout_master",
	"crafting_shipwright_master",
	"combat_smuggler_master",
	"outdoors_squadleader_master",
	"combat_2hsword_master",
	"crafting_tailor_master",
	"combat_unarmed_master",
	"crafting_weaponsmith_master"
}

-- Master skill name -> BadgeList key when they differ (award uses alternate key; see SkillManager.cpp shipwright).
local PROFESSION_MASTER_BADGE_KEY = {
	["crafting_shipwright_master"] = "crafting_shipwright",
}

local function getBadgeKeyForProfessionMaster(masterSkillName)
	local alt = PROFESSION_MASTER_BADGE_KEY[masterSkillName]
	if alt ~= nil then
		return alt
	end
	return masterSkillName
end

local SCREENPLAY_DATA_KEY = "JediUnlockRequirements"
local REQUIRED_PROFESSIONS_KEY = "RequiredProfessions"  -- comma-separated list of 5 profession skill names

-- Mysterious Relic quest: must be completed before other requirements count.
local MYSTERIOUS_RELIC_QUEST_KEY = "jedi_unlock_mysterious_relic"
local MYSTERIOUS_RELIC_QUEST_STATE_KEY = "questState"
local MYSTERIOUS_RELIC_QUEST_COMPLETE_STATE = 3

-- Kill categories for unlock: 6 random from this list, killsPerCategory each.
--
-- WHERE TO GET THE PATTERN (what getObjectName() matches):
--   1. Open the creature's Lua file under bin/scripts/mobile/ (e.g. naboo/nuna.lua, tatooine/bantha.lua, endor/ewok_outcast.lua).
--   2. In the Creature:new { } block, find the line:  objectName = "@mob/creature_names:XXXX"
--   3. Use the part AFTER the colon as pattern.  E.g. "@mob/creature_names:nuna" -> pattern = "nuna"
--   Pattern is matched case-insensitively. Order matters: more specific patterns first (e.g. ancient_bull_rancor before rancor).
--
local KILL_CATEGORIES = {
	{ id = "ancient_bull_rancor", label = "Ancient Bull Rancor", pattern = "ancient_bull_rancor" },
	{ id = "greater_sludge_panther", label = "Greater Sludge Panther", pattern = "greater_sludge_panther" },
	{ id = "nightsister_elder", label = "Nightsister Elder", pattern = "nightsister_elder" }, 
	{ id = "singing_mtn_clan_councilwoman", label = "Singing Mountain Clan Councilwoman", pattern = "singing_mtn_clan_councilwoman" }, 
	{ id = "krayt_dragon_ancient", label = "Krayt Dragon Ancient", pattern = "krayt_dragon_ancient" }, 
	{ id = "baz_nitch", label = "Baz Nitch", pattern = "baz_nitch" }, 
	{ id = "cu_pa", label = "Cu Pa", pattern = "cu_pa" }, 
	{ id = "fambaa", label = "Fambaa", pattern = "fambaa" }, 
	{ id = "nuna", label = "Nuna", pattern = "nuna" }, 
	{ id = "bantha", label = "Bantha", pattern = "bantha" }, 
	{ id = "dewback", label = "Dewback", pattern = "dewback" }, 
	{ id = "falumpaset", label = "Falumpaset", pattern = "Falumpaset" }, 
	{ id = "kimogila", label = "Kimogila", pattern = "kimogila" }, 
	{ id = "tusken_executioner", label = "Tusken Executioner", pattern = "tusken_executioner" }, 
}
local REQUIRED_KILL_CATEGORIES_KEY = "RequiredKillCategories"
local KILL_COUNT_PREFIX = "KillCount_"

-- Milestone system: 25%, 50%, 75%, 100% progress. Screenplay data keys (value "1" = already shown).
local MILESTONE_25_KEY = "Milestone25"
local MILESTONE_50_KEY = "Milestone50"
local MILESTONE_75_KEY = "Milestone75"
local MILESTONE_100_KEY = "Milestone100"

-- Engine badge type indices (Badge.h): ACCUMULATION=0, INTEREST=1, EXPLORATION=2, MASTER=3, EVENT=4, CONTENT=5
-- Used to read counts from the character's badge list (PlayerObject:getBadgeTypeCount), like professions.
local BADGE_TYPE_BY_NAME = {
	["themepark"] = 5,           -- CONTENT
	["content"] = 5,
	["exploration_easy"] = 2,    -- EXPLORATION
	["exploration"] = 2,
	["accumulation"] = 0,
	["interest"] = 1,
	["master"] = 3,
	["events"] = 4,
}

JediUnlockRequirements = ScreenPlay:new {
	-- Badge requirements: 5 themepark, 15 POI (exploration_easy = POI in many servers; change type if needed)
	requiredBadges = {
		{ type = "themepark", amount = 3 }, -- 5 themepark badges
		{ type = "exploration_easy", amount = 15 },  -- 15 POI badges
	},
	requiredProfessionCount = 5, -- 5 random professions from the list
	totalProfessions = 33, -- Total number of professions in the list
	requiredKillCategories = 6, -- 6 random categories from the list
	killsPerCategory = 10, -- kills required per assigned category
}

-- True if the player has completed the Path to the Mysterious Relic quest (JediUnlockMysteriousRelic).
function JediUnlockRequirements:hasCompletedMysteriousRelicQuest(pPlayer)
	if (pPlayer == nil) then
		return false
	end
	-- Check backup key first (set by relic screenplay on completion); use pcall so /check and blue frog never error
	local ok, backupVal = pcall(function()
		local so = SceneObject(pPlayer)
		if (so == nil) then return nil end
		local pid = so:getObjectID()
		if (pid == nil) then return nil end
		return readData(tostring(pid) .. ":" .. RelicConstants.RELIC_QUEST_COMPLETE_DATA_KEY)
	end)
	if (ok and backupVal ~= nil) then
		if (backupVal == 1 or backupVal == "1" or (tonumber(backupVal) or 0) >= 1) then
			return true
		end
	end
	local state = tonumber(readScreenPlayData(pPlayer, MYSTERIOUS_RELIC_QUEST_KEY, MYSTERIOUS_RELIC_QUEST_STATE_KEY)) or 0
	return state >= MYSTERIOUS_RELIC_QUEST_COMPLETE_STATE
end

-- Returns the kill category id if victim matches one of the categories, nil otherwise.
-- Match victim by getObjectName() only (string ID, e.g. "nuna", "bantha"). Patterns must match that string ID.
function JediUnlockRequirements:getCategoryFromVictim(pVictim)
	if (pVictim == nil) then
		return nil
	end

	local objName = SceneObject(pVictim):getObjectName()
	if (objName == nil or objName == "") then
		return nil
	end

	local lower = string.lower(objName)
	for i = 1, #KILL_CATEGORIES do
		local cat = KILL_CATEGORIES[i]
		local patternLower = string.lower(cat.pattern)
		if string.find(lower, patternLower, 1, true) then
			return cat.id
		end
	end
	return nil
end

-- Returns the list of 6 kill category ids assigned to this character (generates and saves if not set).
-- Ensures kill observer is registered so KILLEDCREATURE counts for this player.
function JediUnlockRequirements:getRequiredKillCategoriesForPlayer(pPlayer)
	if (pPlayer == nil) then
		return {}
	end

	-- Ensure observer is on player so kills are counted (in case login didn't run or observer was lost)
	self:registerObservers(pPlayer)

	local stored = readScreenPlayData(pPlayer, SCREENPLAY_DATA_KEY, REQUIRED_KILL_CATEGORIES_KEY)
	if (stored ~= nil and stored ~= "") then
		local out = {}
		for token in string.gmatch(stored, "[^,]+") do
			local s = token:match("^%s*(.-)%s*$")
			if s ~= "" then
				table.insert(out, s)
			end
		end
		return out
	end

	-- Assign 6 random categories (no duplicates)
	local indices = {}
	for i = 1, #KILL_CATEGORIES do
		indices[i] = i
	end
	local selected = {}
	for i = 1, math.min(self.requiredKillCategories, #KILL_CATEGORIES) do
		local r = getRandomNumber(i, #indices)
		indices[i], indices[r] = indices[r], indices[i]
		table.insert(selected, KILL_CATEGORIES[indices[i]].id)
	end
	local csv = table.concat(selected, ",")
	writeScreenPlayData(pPlayer, SCREENPLAY_DATA_KEY, REQUIRED_KILL_CATEGORIES_KEY, csv)
	return selected
end

-- Get stored kill count for a category for this player.
function JediUnlockRequirements:getKillCount(pPlayer, categoryId)
	if (pPlayer == nil or categoryId == nil) then
		return 0
	end
	local val = readScreenPlayData(pPlayer, SCREENPLAY_DATA_KEY, KILL_COUNT_PREFIX .. categoryId)
	return tonumber(val) or 0
end

-- Increment kill count for a category (capped at killsPerCategory). Returns new count.
function JediUnlockRequirements:addKillForPlayer(pPlayer, categoryId)
	if (pPlayer == nil or categoryId == nil) then
		return 0
	end
	local cur = self:getKillCount(pPlayer, categoryId)
	if cur >= self.killsPerCategory then
		return cur
	end
	cur = cur + 1
	writeScreenPlayData(pPlayer, SCREENPLAY_DATA_KEY, KILL_COUNT_PREFIX .. categoryId, tostring(cur))
	return cur
end

-- True if this player has 10 kills in each of their 6 required categories.
function JediUnlockRequirements:hasKillRequirementsMet(pPlayer)
	if (pPlayer == nil) then
		return false
	end
	local required = self:getRequiredKillCategoriesForPlayer(pPlayer)
	for i = 1, #required do
		if self:getKillCount(pPlayer, required[i]) < self.killsPerCategory then
			return false
		end
	end
	return true
end

-- Progress points: relic(0/1) + themepark(capped) + POI(capped) + professions(capped) + kill categories completed. Max = 1 + badge1 + badge2 + profCount + killCategories.
function JediUnlockRequirements:getJediUnlockProgress(pPlayer)
	if (pPlayer == nil) then
		return 0, 1
	end
	local relic = self:hasCompletedMysteriousRelicQuest(pPlayer) and 1 or 0
	local themepark = math.min(self:getThemeparkBadgeCount(pPlayer), self.requiredBadges[1].amount)
	local poi = math.min(self:getPoiBadgeCount(pPlayer), self.requiredBadges[2].amount)
	local professions = math.min(self:getMasteredRequiredProfessionCount(pPlayer), self.requiredProfessionCount)
	local killCats = self:getRequiredKillCategoriesForPlayer(pPlayer)
	local killDone = 0
	for i = 1, #killCats do
		if self:getKillCount(pPlayer, killCats[i]) >= self.killsPerCategory then
			killDone = killDone + 1
		end
	end
	local maxProgress = 1 + self.requiredBadges[1].amount + self.requiredBadges[2].amount + self.requiredProfessionCount + self.requiredKillCategories
	local progress = relic + themepark + poi + professions + killDone
	return progress, maxProgress
end

-- Mystical milestone messages at 25%, 50%, 75%, 100%. Only sent once per player per milestone.
local MILESTONE_MESSAGES = {
	[25] = "You feel a faint disturbance... as if the galaxy briefly noticed you",
	[50] = "You feel a subtle pull, as if the Force itself is beginning to remember you",
	[75] = "You feel a deep disturbance, as if something long unseen has become aware of you",
	[100] = "You feel a stillness replace the disturbance, as if the Force has finally acknowledged you",
}

function JediUnlockRequirements:checkJediUnlockMilestones(pPlayer)
	if (pPlayer == nil) then
		return
	end
	local progress, maxProgress = self:getJediUnlockProgress(pPlayer)
	if (maxProgress <= 0) then
		return
	end
	local function alreadySent(key)
		return readScreenPlayData(pPlayer, SCREENPLAY_DATA_KEY, key) == "1"
	end
	local function markSent(key)
		writeScreenPlayData(pPlayer, SCREENPLAY_DATA_KEY, key, "1")
	end
	local thresholds = { [25] = MILESTONE_25_KEY, [50] = MILESTONE_50_KEY, [75] = MILESTONE_75_KEY, [100] = MILESTONE_100_KEY }
	for pct, dataKey in pairs(thresholds) do
		if alreadySent(dataKey) then
			-- already shown
		else
			local need = math.ceil(maxProgress * (pct / 100))
			if progress >= need then
				local msg = MILESTONE_MESSAGES[pct]
				if (msg) then
					CreatureObject(pPlayer):sendSystemMessage(msg)
				end
				markSent(dataKey)
			end
		end
	end
end

-- KILLEDCREATURE observer (on player): counts kills for listed categories regardless of where the creature spawned.
-- Called when this player kills any creature (or is in group with killer). arg1 = dead creature.
function JediUnlockRequirements:onPlayerKilledCreature(pPlayer, pVictim)
	if (pPlayer == nil or pVictim == nil) then
		return 0
	end

	local categoryId = self:getCategoryFromVictim(pVictim)
	if (categoryId == nil) then
		return 0
	end

	local required = self:getRequiredKillCategoriesForPlayer(pPlayer)
	local hasCategory = false
	for j = 1, #required do
		if required[j] == categoryId then
			hasCategory = true
			break
		end
	end
	if (not hasCategory) then
		return 0
	end

	-- When not grouped, engine only sends KILLEDCREATURE to the killer - credit them.
	-- When grouped, only credit if this player (or their pet) is in the damage dealer list.
	local isGrouped = CreatureObject(pPlayer):isGrouped()
	if (not isGrouped) then
		self:addKillForPlayer(pPlayer, categoryId)
		self:checkJediUnlockMilestones(pPlayer)
		return 0
	end

	local attackerList = CreatureObject(pVictim):getDamageDealerList()
	if (attackerList == nil or #attackerList == 0) then
		return 0
	end
	for i = 1, #attackerList do
		local pAttacker = attackerList[i]
		if (pAttacker ~= nil) then
			if (pAttacker == pPlayer) then
				self:addKillForPlayer(pPlayer, categoryId)
				self:checkJediUnlockMilestones(pPlayer)
				break
			end
			if (SceneObject(pAttacker):isCreatureObject()) then
				local pOwner = CreatureObject(pAttacker):getOwner()
				if (pOwner == pPlayer) then
					self:addKillForPlayer(pPlayer, categoryId)
					self:checkJediUnlockMilestones(pPlayer)
					break
				end
			end
		end
	end

	return 0
end

-- Legacy: OBJECTDESTRUCTION on creature (e.g. interest area spawner). Kept for backwards compatibility; KILLEDCREATURE on player is the primary path.
function JediUnlockRequirements:notifyCreatureKilled(pVictim, pKiller)
	if (pVictim == nil) then
		return 1
	end

	local categoryId = self:getCategoryFromVictim(pVictim)
	if (categoryId == nil) then
		return 1
	end

	local attackerList = CreatureObject(pVictim):getDamageDealerList()
	if (attackerList == nil or #attackerList == 0) then
		return 1
	end

	for i = 1, #attackerList do
		local pAttacker = attackerList[i]
		if (pAttacker ~= nil and SceneObject(pAttacker):isPlayerCreature()) then
			local required = self:getRequiredKillCategoriesForPlayer(pAttacker)
			for j = 1, #required do
				if required[j] == categoryId then
					self:addKillForPlayer(pAttacker, categoryId)
					self:checkJediUnlockMilestones(pAttacker)
					break
				end
			end
		end
	end

	return 1
end

-- Returns the list of 5 profession master skills assigned to this character (generates and saves if not set).
function JediUnlockRequirements:getRequiredProfessionsForPlayer(pPlayer)
	if (pPlayer == nil) then
		return {}
	end

	local stored = readScreenPlayData(pPlayer, SCREENPLAY_DATA_KEY, REQUIRED_PROFESSIONS_KEY)

	if (stored ~= nil and stored ~= "") then
		local out = {}
		for token in string.gmatch(stored, "[^,]+") do
			local s = token:match("^%s*(.-)%s*$")
			if s ~= "" then
				table.insert(out, s)
			end
		end
		return out
	end

	-- Assign 5 random professions for this character (no duplicates)
	local indices = {}
	for i = 1, #ALL_PROFESSIONS do
		indices[i] = i
	end

	-- Fisher-Yates shuffle first 5 into selection
	local selected = {}
	for i = 1, math.min(self.requiredProfessionCount, #ALL_PROFESSIONS) do
		local r = getRandomNumber(i, #indices)
		indices[i], indices[r] = indices[r], indices[i]
		table.insert(selected, ALL_PROFESSIONS[indices[i]])
	end

	local csv = table.concat(selected, ",")
	writeScreenPlayData(pPlayer, SCREENPLAY_DATA_KEY, REQUIRED_PROFESSIONS_KEY, csv)

	return selected
end

-- Count how many of this character's required 5 professions are mastered.
-- Counts as mastered if the player has the skill OR has the profession's master badge (so unlearning still counts if they have the badge).
function JediUnlockRequirements:getMasteredRequiredProfessionCount(pPlayer)
	if (pPlayer == nil) then
		return 0
	end

	local pGhost = CreatureObject(pPlayer):getPlayerObject()
	if (pGhost == nil) then
		return 0
	end

	local required = self:getRequiredProfessionsForPlayer(pPlayer)
	local count = 0

	for i = 1, #required do
		local prof = required[i]
		local hasSkill = CreatureObject(pPlayer):hasSkill(prof)
		local hasBadge = false
		if not hasSkill and type(getBadgeIndexByKey) == "function" then
			local badgeIndex = getBadgeIndexByKey(getBadgeKeyForProfessionMaster(prof))
			if (badgeIndex ~= nil) then
				hasBadge = PlayerObject(pGhost):hasBadge(badgeIndex)
			end
		end
		if hasSkill or hasBadge then
			count = count + 1
		end
	end

	return count
end

-- Count badges of a given type the player has. Uses the character's badge list (getBadgeTypeCount), like professions.
function JediUnlockRequirements:getBadgeCountByType(pPlayer, badgeType, requiredAmount)
	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	if (pGhost == nil) then
		return 0
	end

	-- Use getBadgeTypeCount if available (requires server with LuaPlayerObject::getBadgeTypeCount); else fallback.
	local typeIndex = BADGE_TYPE_BY_NAME[badgeType]
	if (typeIndex ~= nil) then
		local ok, count = pcall(function()
			return PlayerObject(pGhost):getBadgeTypeCount(typeIndex)
		end)
		if (ok and count ~= nil) then
			return count
		end
	end

	-- Fallback: global list by type + character hasBadge (works without getBadgeTypeCount C++ binding)
	local badgeListByType = getBadgeListByType(badgeType)
	if (badgeListByType == nil) then
		return 0
	end

	local count = 0
	for j = 1, #badgeListByType, 1 do
		if PlayerObject(pGhost):hasBadge(badgeListByType[j]) then
			count = count + 1
		end
	end

	return count
end

-- Number of themepark badges (first required badge type).
function JediUnlockRequirements:getThemeparkBadgeCount(pPlayer)
	return self:getBadgeCountByType(pPlayer, self.requiredBadges[1].type, self.requiredBadges[1].amount)
end

-- Number of POI badges (second required badge type).
function JediUnlockRequirements:getPoiBadgeCount(pPlayer)
	return self:getBadgeCountByType(pPlayer, self.requiredBadges[2].type, self.requiredBadges[2].amount)
end

-- True if all unlock requirements are met: Mysterious Relic, 5 themepark, 25 POI, 5 professions, 6 kill categories at 10 each.
function JediUnlockRequirements:hasAllUnlockRequirements(pPlayer)
	if (pPlayer == nil) then
		return false
	end

	if not self:hasCompletedMysteriousRelicQuest(pPlayer) then
		return false
	end

	local themeparkCount = self:getThemeparkBadgeCount(pPlayer)
	local poiCount = self:getPoiBadgeCount(pPlayer)
	local professionCount = self:getMasteredRequiredProfessionCount(pPlayer)

	local themeparkOk = (themeparkCount >= self.requiredBadges[1].amount)
	local poiOk = (poiCount >= self.requiredBadges[2].amount)
	local professionOk = (professionCount >= self.requiredProfessionCount)
	local killOk = self:hasKillRequirementsMet(pPlayer)

	return themeparkOk and poiOk and professionOk and killOk
end

-- Same as Glowing: is this player in the "glowing" state (eligible for FS intro)?
function JediUnlockRequirements:isGlowing(pPlayer)
	return VillageJediManagerCommon.hasJediProgressionScreenPlayState(pPlayer, VILLAGE_JEDI_PROGRESSION_GLOWING)
end

-- Event handler for BADGEAWARDED: re-check requirements and set glowing / start intro if met.
function JediUnlockRequirements:badgeAwardedEventHandler(pPlayer, pPlayer2, badgeNumber)
	if (pPlayer == nil) then
		return 0
	end

	self:checkJediUnlockMilestones(pPlayer)

	if self:hasAllUnlockRequirements(pPlayer) and not CreatureObject(pPlayer):hasSkill("force_title_jedi_novice") then
		VillageJediManagerCommon.setJediProgressionScreenPlayState(pPlayer, VILLAGE_JEDI_PROGRESSION_GLOWING)
		FsIntro:startPlayerOnIntro(pPlayer)
		return 1
	end

	return 0
end

-- Register observers: badge awards and kill tracking (KILLEDCREATURE = counts all kills regardless of spawn location).
function JediUnlockRequirements:registerObservers(pPlayer)
	dropObserver(BADGEAWARDED, "JediUnlockRequirements", "badgeAwardedEventHandler", pPlayer)
	createObserver(BADGEAWARDED, "JediUnlockRequirements", "badgeAwardedEventHandler", pPlayer)
	dropObserver(KILLEDCREATURE, "JediUnlockRequirements", "onPlayerKilledCreature", pPlayer)
	createObserver(KILLEDCREATURE, "JediUnlockRequirements", "onPlayerKilledCreature", pPlayer)
end

-- On login: if not glowing, check requirements and either set glowing + start intro or register observers.
function JediUnlockRequirements:onPlayerLoggedIn(pPlayer)
	if not self:isGlowing(pPlayer) then
		self:checkJediUnlockMilestones(pPlayer)
		if self:hasAllUnlockRequirements(pPlayer) then
			VillageJediManagerCommon.setJediProgressionScreenPlayState(pPlayer, VILLAGE_JEDI_PROGRESSION_GLOWING)
			FsIntro:startPlayerOnIntro(pPlayer)
		else
			self:registerObservers(pPlayer)
		end
	end
end

-- Slash /check and /checkforcestatus route here via C++; show milestones only (same as checkForceMilestonesCommand).
-- Full requirements list remains on blue frog / GM SUI (getUnlockRequirementsListForAdmin / blueFrogUnlockRequirementsList).
function JediUnlockRequirements:checkForceStatusCommand(pPlayer)
	self:checkForceMilestonesCommand(pPlayer)
end

function JediUnlockRequirements:checkForceMilestonesCommand(pPlayer)
	if (pPlayer == nil) then
		return
	end

	-- Re-evaluate first so newly met milestones are discovered before reporting.
	self:checkJediUnlockMilestones(pPlayer)

	local orderedMilestones = {
		{ pct = 25, key = MILESTONE_25_KEY },
		{ pct = 50, key = MILESTONE_50_KEY },
		{ pct = 75, key = MILESTONE_75_KEY },
		{ pct = 100, key = MILESTONE_100_KEY }
	}

	-- Show only the highest milestone achieved (not every tier below it).
	for i = #orderedMilestones, 1, -1 do
		local milestone = orderedMilestones[i]
		if (readScreenPlayData(pPlayer, SCREENPLAY_DATA_KEY, milestone.key) == "1") then
			local msg = MILESTONE_MESSAGES[milestone.pct]
			if (msg ~= nil and msg ~= "") then
				CreatureObject(pPlayer):sendSystemMessage(msg)
			end
			return
		end
	end

	CreatureObject(pPlayer):sendSystemMessage("You have not reached a Jedi unlock milestone yet.")
end

-- Resolve display label for a kill category id (handles legacy ids no longer in KILL_CATEGORIES).
function JediUnlockRequirements:getKillCategoryLabelById(categoryId)
	if (categoryId == nil or categoryId == "") then
		return ""
	end
	for i = 1, #KILL_CATEGORIES do
		if KILL_CATEGORIES[i].id == categoryId then
			return KILL_CATEGORIES[i].label
		end
	end
	return categoryId
end

-- All incomplete unlock lines for this character (empty if none).
function JediUnlockRequirements:collectIncompleteRequirementHints(pPlayer)
	local hints = {}
	if (pPlayer == nil) then
		return hints
	end

	if CreatureObject(pPlayer):hasSkill("force_title_jedi_novice") then
		table.insert(hints, "You have already opened yourself to the Force; these trials are behind you.")
		return hints
	end

	if self:isGlowing(pPlayer) and self:hasAllUnlockRequirements(pPlayer) then
		table.insert(hints, "The Force has already marked you. Follow the path that calls you next.")
		return hints
	end

	if not self:hasCompletedMysteriousRelicQuest(pPlayer) then
		table.insert(hints, "Complete the Path to the Mysterious Relic.")
	end

	local needT = self.requiredBadges[1].amount
	local tp = self:getThemeparkBadgeCount(pPlayer)
	if tp < needT then
		table.insert(hints, string.format("Earn more themepark content badges (%d of %d).", tp, needT))
	end

	local needP = self.requiredBadges[2].amount
	local poi = self:getPoiBadgeCount(pPlayer)
	if poi < needP then
		table.insert(hints, string.format("Earn more exploration (POI) badges (%d of %d).", poi, needP))
	end

	local pGhost = CreatureObject(pPlayer):getPlayerObject()
	local profList = self:getRequiredProfessionsForPlayer(pPlayer)
	for i = 1, #profList do
		local prof = profList[i]
		local hasSkill = CreatureObject(pPlayer):hasSkill(prof)
		local hasBadge = false
		if (pGhost ~= nil) and not hasSkill and type(getBadgeIndexByKey) == "function" then
			local badgeIndex = getBadgeIndexByKey(getBadgeKeyForProfessionMaster(prof))
			if (badgeIndex ~= nil) then
				hasBadge = PlayerObject(pGhost):hasBadge(badgeIndex)
			end
		end
		if not (hasSkill or hasBadge) then
			table.insert(hints, string.format("Master the profession tied to: %s.", string.gsub(prof, "_", " ")))
		end
	end

	local killCats = self:getRequiredKillCategoriesForPlayer(pPlayer)
	local kNeed = self.killsPerCategory
	for i = 1, #killCats do
		local id = killCats[i]
		local c = self:getKillCount(pPlayer, id)
		if c < kNeed then
			local label = self:getKillCategoryLabelById(id)
			table.insert(hints, string.format("Hunt %s (%d of %d kills).", label, c, kNeed))
		end
	end

	return hints
end

-- One random incomplete requirement (for NPC hints). If nothing is incomplete, returns a completion-style line.
function JediUnlockRequirements:getRandomIncompleteRequirementHint(pPlayer)
	local hints = self:collectIncompleteRequirementHints(pPlayer)
	if #hints == 0 then
		return "I find no loose thread in what you have shown the galaxy. Your listed trials appear complete."
	end
	return hints[getRandomNumber(1, #hints)]
end

-- Admin: return a short status string for the target (for GM panel / commands).
function JediUnlockRequirements:getUnlockStatusForAdmin(pTarget)
	if (pTarget == nil) then
		return "Invalid target."
	end

	local name = SceneObject(pTarget):getCustomObjectName()
	local glowing = self:isGlowing(pTarget)
	local hasNovice = CreatureObject(pTarget):hasSkill("force_title_jedi_novice")
	local relic = self:hasCompletedMysteriousRelicQuest(pTarget)
	local themepark = self:getThemeparkBadgeCount(pTarget)
	local poi = self:getPoiBadgeCount(pTarget)
	local prof = self:getMasteredRequiredProfessionCount(pTarget)
	local killMet = self:hasKillRequirementsMet(pTarget)

	local needT = self.requiredBadges[1].amount
	local needP = self.requiredBadges[2].amount

	local s = "Jedi Unlock Status: " .. name .. "\n"
	s = s .. "  Glowing: " .. (glowing and "Yes" or "No") .. "  |  Has force_title_jedi_novice: " .. (hasNovice and "Yes" or "No") .. "\n"
	s = s .. "  Mysterious Relic: " .. (relic and "Yes" or "No") .. "  |  Themepark: " .. themepark .. "/" .. needT .. "  |  POI: " .. poi .. "/" .. needP .. "\n"
	s = s .. "  Professions: " .. prof .. "/" .. self.requiredProfessionCount .. "  |  Kill requirement: " .. (killMet and "Met" or "Not met")
	return s
end

-- Admin: return full requirements list and progress for the target.
function JediUnlockRequirements:getUnlockRequirementsListForAdmin(pTarget)
	if (pTarget == nil) then
		return "Invalid target."
	end

	local name = SceneObject(pTarget):getCustomObjectName()
	local s = "Jedi Unlock Requirements: " .. name .. "\n"
	s = s .. "  1. Mysterious Relic quest: " .. (self:hasCompletedMysteriousRelicQuest(pTarget) and "DONE" or "NOT DONE") .. "\n"
	s = s .. "  2. Themepark badges: " .. self:getThemeparkBadgeCount(pTarget) .. "/" .. self.requiredBadges[1].amount .. "\n"
	s = s .. "  3. POI badges: " .. self:getPoiBadgeCount(pTarget) .. "/" .. self.requiredBadges[2].amount .. "\n"
	s = s .. "  4. Required professions (5 mastered): " .. self:getMasteredRequiredProfessionCount(pTarget) .. "/" .. self.requiredProfessionCount .. "\n"

	local pTargetGhost = CreatureObject(pTarget):getPlayerObject()
	local profList = self:getRequiredProfessionsForPlayer(pTarget)
	for i = 1, #profList do
		local prof = profList[i]
		local hasSkill = CreatureObject(pTarget):hasSkill(prof)
		local hasBadge = false
		if (pTargetGhost ~= nil) and not hasSkill and type(getBadgeIndexByKey) == "function" then
			local badgeIndex = getBadgeIndexByKey(getBadgeKeyForProfessionMaster(prof))
			if (badgeIndex ~= nil) then
				hasBadge = PlayerObject(pTargetGhost):hasBadge(badgeIndex)
			end
		end
		local has = (hasSkill or hasBadge) and "YES" or "no"
		s = s .. "     - " .. prof .. ": " .. has .. "\n"
	end

	s = s .. "  5. Kill requirement (10 each of 6 categories):\n"
	local killCats = self:getRequiredKillCategoriesForPlayer(pTarget)
	for i = 1, #killCats do
		local c = self:getKillCount(pTarget, killCats[i])
		local label = killCats[i]
		for k = 1, #KILL_CATEGORIES do
			if KILL_CATEGORIES[k].id == killCats[i] then
				label = KILL_CATEGORIES[k].label
				break
			end
		end
		s = s .. "     - " .. label .. ": " .. c .. "/" .. self.killsPerCategory .. "\n"
	end

	s = s .. "  All requirements met: " .. (self:hasAllUnlockRequirements(pTarget) and "YES" or "No") .. "\n"
	return s
end

-- Admin: reset this character's Jedi unlock progress only (clears unlock data and glowing state; does not revoke skills).
function JediUnlockRequirements:resetUnlockProgress(pTarget)
	if (pTarget == nil) then
		return false
	end

	CreatureObject(pTarget):removeScreenPlayState(VILLAGE_JEDI_PROGRESSION_GLOWING, VILLAGE_JEDI_PROGRESSION_SCREEN_PLAY_STATE_STRING)

	deleteScreenPlayData(pTarget, SCREENPLAY_DATA_KEY, REQUIRED_PROFESSIONS_KEY)
	deleteScreenPlayData(pTarget, SCREENPLAY_DATA_KEY, REQUIRED_KILL_CATEGORIES_KEY)
	for i = 1, #KILL_CATEGORIES do
		deleteScreenPlayData(pTarget, SCREENPLAY_DATA_KEY, KILL_COUNT_PREFIX .. KILL_CATEGORIES[i].id)
	end

	return true
end

-- Admin: force unlock Jedi for testing (grants force_title_jedi_novice and sets village access so they can use village).
function JediUnlockRequirements:forceUnlockJedi(pTarget)
	if (pTarget == nil) then
		return false
	end

	if not CreatureObject(pTarget):hasSkill("force_title_jedi_novice") then
		awardSkill(pTarget, "force_title_jedi_novice")
	end

	VillageJediManagerCommon.setJediProgressionScreenPlayState(pTarget, VILLAGE_JEDI_PROGRESSION_GLOWING)
	VillageJediManagerCommon.setJediProgressionScreenPlayState(pTarget, VILLAGE_JEDI_PROGRESSION_HAS_VILLAGE_ACCESS)

	return true
end

-- Blue frog terminal: return status string (C++ sends it to player).
function JediUnlockRequirements:blueFrogUnlockStatus(pPlayer)
	if (pPlayer == nil) then
		return "Invalid target."
	end
	return self:getUnlockStatusForAdmin(pPlayer)
end

-- Blue frog terminal: return full requirements list string (C++ sends it to player).
function JediUnlockRequirements:blueFrogUnlockRequirementsList(pPlayer)
	if (pPlayer == nil) then
		return "Invalid target."
	end
	return self:getUnlockRequirementsListForAdmin(pPlayer)
end

-- Blue frog terminal: reset unlock progress; always send confirmation via system message.
function JediUnlockRequirements:blueFrogResetUnlockProgress(pPlayer)
	if (pPlayer == nil) then
		return
	end
	self:resetUnlockProgress(pPlayer)
	CreatureObject(pPlayer):sendSystemMessage("Jedi unlock progress has been reset. You will need to meet all requirements again to become glowing.")
	local ok, err = pcall(function()
		local box = SuiMessageBox.new("JediUnlockRequirements", "blueFrogResetCallback")
		box.setTitle("Jedi Unlock Reset")
		box.setPrompt("Jedi unlock progress has been reset. You will need to meet all requirements again to become glowing.")
		box.sendTo(pPlayer)
	end)
	if not ok and Logger then
		Logger:log("[JediUnlockRequirements] blueFrogResetUnlockProgress SUI failed: " .. tostring(err), LT_WARNING)
	end
end

-- Blue frog terminal: force unlock Jedi; return confirmation string (C++ sends it to player).
function JediUnlockRequirements:blueFrogForceUnlockJedi(pPlayer)
	if (pPlayer == nil) then
		return "Invalid target."
	end
	self:forceUnlockJedi(pPlayer)
	return "Jedi has been force-unlocked for testing (village access and force_title_jedi_novice)."
end

-- SUI callbacks for blue frog boxes (no-op; box closes on OK).
function JediUnlockRequirements:blueFrogStatusCallback(pPlayer, pSui, eventIndex, args)
end

function JediUnlockRequirements:blueFrogRequirementsCallback(pPlayer, pSui, eventIndex, args)
end

function JediUnlockRequirements:blueFrogResetCallback(pPlayer, pSui, eventIndex, args)
end

function JediUnlockRequirements:blueFrogForceCallback(pPlayer, pSui, eventIndex, args)
end

return JediUnlockRequirements
