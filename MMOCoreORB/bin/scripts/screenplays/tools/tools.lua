StaffTools = {
	toolsMenu = {
		{ "Shuttle Dropoff", "openShuttleConfig" },
		{ "Firework Event", "openFireworkConfig" },
		{ "GCW City Landing", "openCityLandingConfig" },
		{ "GCW Formation", "openGCWFormationConfig" },
		{ "Event Active Area", "openEventActiveAreaConfig" },
		{ "Event AI Control", "openEventAiControlConfig" },
		{ "Crimson Dawn vs Jabba Battle", "openCrimsonDawnJabbaBattle" },
		{ "War of the Witches (NS vs SMC)", "openNsSmcBattle" },
		{ "Sand vs Steel (Tusken vs Corsec)", "openTuskenCorsecBattle" },
		{ "Swarm vs Shield (DWB vs GEO)", "openDwbGeoBattle" },
		{ "Theed Christmas Decorations", "openTheedChristmas" },
		{ "Theed Halloween Decorations", "openTheedHalloween" },
		{ "Theed Holiday Decorations", "openTheedHolidayDecor" },
		{ "Event Boss Spawns", "openEventBossSpawns" },
		{ "Rori Campaign (target player)", "openRoriCampaign" },
		{ "Grant Tulak's Desire (tuned to target)", "grantTulaksDesireToTarget" },
		{ "Grant Gen5 LS Schematic (to target)", "grantGen5SchematicToTarget" },
		{ "Purge Inventory Draft Schematics (by name)", "purgeInventoryDraftSchematics" },
		--{ "Sunriders Crystal Test", "openSunridersCrystalTest" },
	}
}

function StaffTools:openToolsSUI(pCreature)
	if (pCreature == nil) then
		return
	end

	self:openSUI(pCreature)
end

function StaffTools:openSUI(pCreature)
	local sui = SuiListBox.new("StaffTools", "mainSuiCallback")

	sui.setTargetNetworkId(SceneObject(pCreature):getObjectID())

	sui.setTitle("Staff Tools")
	sui.setPrompt("Select a tool below to open it.")

	for i = 1, #self.toolsMenu, 1 do
		sui.add(self.toolsMenu[i][1], "")
	end

	sui.sendTo(pCreature)
end

function StaffTools:mainSuiCallback(pPlayer, pSui, eventIndex, args)
	local cancelPressed = (eventIndex == 1)

	if (cancelPressed) then
		return
	end

	local chosenTool = args + 1

	self[self.toolsMenu[chosenTool][2]](pPlayer)
end

function StaffTools.openShuttleConfig(pPlayer)
	ShuttleDropoff:showMainUI(pPlayer)
end

function StaffTools.openFireworkConfig(pPlayer)
	FireworkEvent:showMainUI(pPlayer)
end

function StaffTools.openCityLandingConfig(pPlayer)
	CityControlLanding:showMainUI(pPlayer)
end

function StaffTools.openGCWFormationConfig(pPlayer)
	GCWFormation:showMainUI(pPlayer)
end

function StaffTools.openEventActiveAreaConfig(pPlayer)
	EventActiveArea:showMainUI(pPlayer)
end

function StaffTools.openEventAiControlConfig(pPlayer)
	EventAiControl:showMainUI(pPlayer)
end

function StaffTools.openCrimsonDawnJabbaBattle(pPlayer)
	CrimsonDawnJabbaBattle:showMainUI(pPlayer)
end

function StaffTools.openTheedHalloween(pPlayer)
	TheedHalloween:showMainUI(pPlayer)
end

function StaffTools.openTheedHolidayDecor(pPlayer)
	TheedHolidayDecor:showMainUI(pPlayer)
end

function StaffTools.openNsSmcBattle(pPlayer)
	NsSmcBattle:showMainUI(pPlayer)
end

function StaffTools.openTuskenCorsecBattle(pPlayer)
	TuskenCorsecBattle:showMainUI(pPlayer)
end

function StaffTools.openDwbGeoBattle(pPlayer)
	DwbGeoBattle:showMainUI(pPlayer)
end

function StaffTools.openEventBossSpawns(pPlayer)
	EventBossSpawns:showMainUI(pPlayer)
end

function StaffTools.openRoriCampaign(pPlayer)
	RoriCampaign:showStaffUI(pPlayer)
end

function StaffTools.openTheedChristmas(pPlayer)
	TheedChristmas:showMainUI(pPlayer)
end

function StaffTools.openSunridersCrystalTest(pPlayer)
	if (pPlayer == nil) then
		return
	end

	local pInventory = SceneObject(pPlayer):getSlottedObject("inventory")

	if (pInventory ~= nil) then
		local crystalID = createLoot(pInventory, "color_crystals", 1, true)
		local pCrystal = getSceneObject(crystalID)

		if (pCrystal == nil) then
			Logger:log("Crystal is nil. Unable to set Sunriders Crystal Color for Player ID: " .. SceneObject(pPlayer):getObjectID(), LT_ERROR)
			CreatureObject(pPlayer):sendSystemMessage("There was an error generating your Crystal Reward. Please see Support and screenshot this message.")
		else
			local colorCrystal = LuaLightsaberCrystalComponent(pCrystal)
			colorCrystal:setColor(29)
			colorCrystal:updateCrystal(29)

			CreatureObject(pPlayer):sendSystemMessage("You receive a Sunriders Destiny Color Crystal")
		end
	end
end

-- Grants a quest-equivalent Tulak's Desire (color 31) into the targeted player's
-- inventory, tuned to that player, with min 61-65 / max 65-70 damage bands.
function StaffTools.grantTulaksDesireToTarget(pStaff)
	if (pStaff == nil) then
		return
	end

	if (TulakDesireQuest == nil or TulakDesireQuest.applyTulaksDesireStats == nil) then
		CreatureObject(pStaff):sendSystemMessage("TulakDesireQuest is not loaded. Reload Lua / restart before granting.")
		return
	end

	local targetID = CreatureObject(pStaff):getTargetID()
	local pTarget = getSceneObject(targetID)

	if (pTarget == nil or not SceneObject(pTarget):isPlayerCreature()) then
		CreatureObject(pStaff):sendSystemMessage("Target a player first, then run this tool again.")
		return
	end

	if (not CreatureObject(pTarget):hasSkill("force_title_jedi_rank_01")) then
		CreatureObject(pStaff):sendSystemMessage(SceneObject(pTarget):getCustomObjectName() .. " is not Jedi Initiate+. Crystal cannot be tuned to them.")
		return
	end

	local pInv = SceneObject(pTarget):getSlottedObject("inventory")
	if (pInv == nil or SceneObject(pInv):isContainerFullRecursive()) then
		CreatureObject(pStaff):sendSystemMessage(SceneObject(pTarget):getCustomObjectName() .. "'s inventory is full.")
		return
	end

	local pCrystal = giveItem(pInv, TulakDesireQuest.tulaksDesireTemplate, -1)
	if (pCrystal == nil) then
		CreatureObject(pStaff):sendSystemMessage("Failed to create Tulak's Desire. Check the object template.")
		return
	end

	-- tuneCrystal spends Force based on quality; ensure enough so staff grants succeed.
	local pGhost = CreatureObject(pTarget):getPlayerObject()
	local oldForce = 0
	if (pGhost ~= nil) then
		oldForce = PlayerObject(pGhost):getForcePower()
		local need = 100 + (6 * 75) -- worst-case FLAWLESS tune cost
		if (oldForce <= need) then
			PlayerObject(pGhost):setForcePower(need + 1)
		end
	end

	local statsOk, statsErr = pcall(function()
		TulakDesireQuest:applyTulaksDesireStats(pCrystal, pTarget)
	end)

	if (pGhost ~= nil) then
		PlayerObject(pGhost):setForcePower(oldForce)
	end

	if (not statsOk) then
		printLuaError("StaffTools.grantTulaksDesireToTarget: applyTulaksDesireStats failed: " .. tostring(statsErr))
		pcall(function() SceneObject(pCrystal):destroyObjectFromWorld() end)
		CreatureObject(pStaff):sendSystemMessage("Failed to apply Tulak's Desire stats. Crystal was not granted.")
		return
	end

	local crystal = LuaLightsaberCrystalComponent(pCrystal)
	local ownerID = crystal:getOwnerID()
	local targetOid = SceneObject(pTarget):getObjectID()

	if (ownerID ~= targetOid) then
		CreatureObject(pStaff):sendSystemMessage("Crystal was created but not tuned to " .. SceneObject(pTarget):getCustomObjectName() .. ". Destroying it — confirm they are Jedi Initiate+ and retry.")
		pcall(function() SceneObject(pCrystal):destroyObjectFromWorld() end)
		return
	end

	local staffName = SceneObject(pStaff):getCustomObjectName()
	local targetName = SceneObject(pTarget):getCustomObjectName()
	local crystalOid = SceneObject(pCrystal):getObjectID()

	print("StaffTools: " .. staffName .. " granted Tulak's Desire oid=" .. tostring(crystalOid) .. " to " .. targetName .. " (" .. tostring(targetOid) .. ")")

	CreatureObject(pStaff):sendSystemMessage("Granted tuned Tulak's Desire to " .. targetName .. " (oid " .. tostring(crystalOid) .. "). Examine for 61-65 / 65-70 damage.")
	CreatureObject(pTarget):sendSystemMessage("Staff has granted you a tuned Tulak's Desire crystal.")
end

-- Grants the One-Handed Fifth Generation Lightsaber schematic (Caldoth's Stone)
-- into the targeted player's datapad. Bypasses Silooth quest eligibility.
function StaffTools.grantGen5SchematicToTarget(pStaff)
	if (pStaff == nil) then
		return
	end

	if (CaldothStoneQuest == nil or CaldothStoneQuest.staffGrantSchematic == nil) then
		CreatureObject(pStaff):sendSystemMessage("CaldothStoneQuest is not loaded. Reload Lua / restart before granting.")
		return
	end

	local targetID = CreatureObject(pStaff):getTargetID()
	local pTarget = getSceneObject(targetID)

	if (pTarget == nil or not SceneObject(pTarget):isPlayerCreature()) then
		CreatureObject(pStaff):sendSystemMessage("Target a player first, then run this tool again.")
		return
	end

	local targetName = SceneObject(pTarget):getCustomObjectName()
	local targetOid = SceneObject(pTarget):getObjectID()
	local alreadyHad = (readScreenPlayData(pTarget, CaldothStoneQuest.screenplayName, "gen5Granted") == "1")

	local ok = CaldothStoneQuest:staffGrantSchematic(pTarget)
	if (not ok) then
		CreatureObject(pStaff):sendSystemMessage("Failed to grant Gen5 lightsaber schematic to " .. targetName .. ". Check schematics.lua / server log.")
		return
	end

	local staffName = SceneObject(pStaff):getCustomObjectName()
	print("StaffTools: " .. staffName .. " granted Gen5 LS schematic to " .. targetName .. " (" .. tostring(targetOid) .. ")")

	if (alreadyHad) then
		CreatureObject(pStaff):sendSystemMessage(targetName .. " already had the Gen5 LS schematic (datapad flag refreshed).")
	else
		CreatureObject(pStaff):sendSystemMessage("Granted One-Handed Fifth Generation Lightsaber schematic to " .. targetName .. ".")
	end

	CreatureObject(pTarget):sendSystemMessage("Staff has granted you the One-Handed Fifth Generation Lightsaber schematic -- craft Caldoth's Stone.")
end

-- Removes draft schematic objects wrongly placed in a character's inventory
-- (causes a client crash on "Loading Objects"). Works on offline characters.
function StaffTools.purgeInventoryDraftSchematics(pStaff)
	if (pStaff == nil) then
		return
	end

	if (EchoesOfTheBladeQuest == nil or EchoesOfTheBladeQuest.openStaffPurgeSui == nil) then
		CreatureObject(pStaff):sendSystemMessage("EchoesOfTheBladeQuest is not loaded. Reload Lua / restart before purging.")
		return
	end

	EchoesOfTheBladeQuest:openStaffPurgeSui(pStaff)
end

function StaffTools:suiShuttleDropoffCallback(pPlayer, pSui, eventIndex, args)
end

return StaffTools
