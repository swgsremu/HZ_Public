--[[
	Crimson Dawn Base — Lok
	Cloned from corellia_nyax_bunker (Hoth Pyke pattern).
--]]

LokCrimsonDawnBaseScreenPlay = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "LokCrimsonDawnBaseScreenPlay",

	planet = "lok",
	BUNKER_X = 4750,
	BUNKER_Z = 12,
	BUNKER_Y = -4120,
	BUILDING_TEMPLATE = "object/building/general/corellia_nyax_bunker.iff",
	buildingOIDKey = "lokCrimsonDawnBaseBuildingOID",
	bossTemplate = "kael_voss",
	bossRespawn = 3600,
	mobRespawn = 480,
}

registerScreenPlay("LokCrimsonDawnBaseScreenPlay", true)

function LokCrimsonDawnBaseScreenPlay:start()
	if not isZoneEnabled(self.planet) then
		return
	end
	self:spawnBuilding()
end

function LokCrimsonDawnBaseScreenPlay:spawnBuilding()
	local existingID = tonumber(readStringData(self.buildingOIDKey)) or 0
	if existingID ~= 0 then
		local pExisting = getSceneObject(existingID)
		if pExisting ~= nil then
			self:spawnExteriorNPCs()
			self:spawnInteriorNPCs(pExisting)
			return
		end
	end

	local z = getWorldFloor(self.BUNKER_X, self.BUNKER_Y, self.planet)
	if z == nil or z ~= z then
		z = self.BUNKER_Z
	end

	local pBuilding = spawnSceneObject(self.planet, self.BUILDING_TEMPLATE,
		self.BUNKER_X, z, self.BUNKER_Y, 0, 1, 0, 0, 0)
	if pBuilding == nil then
		printLuaError("LokCrimsonDawnBaseScreenPlay: FAILED to spawn building")
		return
	end

	writeStringData(self.buildingOIDKey, tostring(SceneObject(pBuilding):getObjectID()))
	self:spawnExteriorNPCs()
	self:spawnInteriorNPCs(pBuilding)
end

function LokCrimsonDawnBaseScreenPlay:spawnExteriorNPCs()
	local x, y = self.BUNKER_X, self.BUNKER_Y
	spawnMobile(self.planet, "crimson_dawn_enforcer", self.mobRespawn, x + 8, 0, y + 12, 180, 0)
	spawnMobile(self.planet, "crimson_dawn_enforcer", self.mobRespawn, x - 8, 0, y + 12, 180, 0)
	spawnMobile(self.planet, "crimson_dawn_slicer", self.mobRespawn, x, 0, y + 18, 180, 0)
	spawnMobile(self.planet, "crimson_dawn_lieutenant", self.mobRespawn, x + 14, 0, y - 8, 0, 0)
	spawnMobile(self.planet, "crimson_dawn_enforcer", self.mobRespawn, x - 14, 0, y - 8, 0, 0)
end

function LokCrimsonDawnBaseScreenPlay:getCellID(pBuilding, cellNum)
	local pCell = BuildingObject(pBuilding):getCell(cellNum)
	if pCell ~= nil then
		return SceneObject(pCell):getObjectID()
	end
	return 0
end

function LokCrimsonDawnBaseScreenPlay:spawnInteriorNPCs(pBuilding)
	if pBuilding == nil then
		return
	end

	local function spawnStat(template, cx, cz, cy, h, cell)
		local pMob = spawnMobile(self.planet, template, self.mobRespawn, cx, cz, cy, h, cell)
		if pMob ~= nil then
			AiAgent(pMob):addObjectFlag(AI_STATIONARY)
		end
		return pMob
	end

	local c1 = self:getCellID(pBuilding, 1)
	if c1 ~= 0 then
		spawnStat("crimson_dawn_enforcer", 0.2, 0.25, 5.98, 0, c1)
		spawnStat("crimson_dawn_slicer", -0.49, 0.25, 6.25, 0, c1)
	end

	local c2 = self:getCellID(pBuilding, 2)
	if c2 ~= 0 then
		spawnStat("crimson_dawn_lieutenant", 3.62, 0.25, -4.1, 0, c2)
		spawnStat("crimson_dawn_slicer", 2.62, 0.25, -3.45, 0, c2)
		-- Slicer terminal for quest manifests
		local pTerm = spawnSceneObject(self.planet, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 3.0, 0.25, -5.0, c2, 0)
		if pTerm ~= nil then
			writeStringData("lokCrimsonDawnTerminalOID", tostring(SceneObject(pTerm):getObjectID()))
			SceneObject(pTerm):setCustomObjectName("Crimson Dawn Slicer Terminal")
			SceneObject(pTerm):setObjectMenuComponent("EchoesSlicerTerminalMenuComponent")
		end
	end

	local c4 = self:getCellID(pBuilding, 4)
	if c4 ~= 0 then
		spawnStat("crimson_dawn_enforcer", 4.81, -6.75, 5.41, 0, c4)
		spawnStat("crimson_dawn_lieutenant", 3.45, -6.75, 4.35, 0, c4)
	end

	local c7 = self:getCellID(pBuilding, 7)
	if c7 ~= 0 then
		spawnStat("crimson_dawn_enforcer", -5.37, -13.75, 0.46, 0, c7)
		spawnStat("crimson_dawn_slicer", -3.02, -13.75, -0.89, 0, c7)
		spawnStat("crimson_dawn_lieutenant", -1.06, -13.75, -2.09, 0, c7)
	end

	local c10 = self:getCellID(pBuilding, 10)
	if c10 ~= 0 then
		local pBoss = spawnMobile(self.planet, self.bossTemplate, self.bossRespawn, 19.4, -11.4, -21.1, 0, c10)
		if pBoss ~= nil then
			AiAgent(pBoss):addObjectFlag(AI_STATIONARY)
			createObserver(OBJECTDESTRUCTION, "EchoesOfTheBladeQuest", "notifyKaelVossDead", pBoss)
		end
	end
end
