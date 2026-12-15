-- Duplicate Temple of Exar Kun (script-spawned building at ~4629, 5388).
-- Exterior cultists on a ring; add warrior / tomb_guardian / spirit rows to additionalMobiles when ready.

Yavin4ExarKunTempleDuplicateScreenPlay = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "Yavin4ExarKunTempleDuplicateScreenPlay",

	planet = "yavin4",
	-- 30 minutes (seconds) — matches loot-style POI convention (e.g. blueleaf temple)
	respawn = 1800,

	-- World center / duplicate temple spawn (keep in sync with yavin4_regions.lua no-spawn circle)
	centerX = 4628.81,
	centerZ = 103.794,
	centerY = 5388.08,

	-- Script-spawned duplicate temple (same pose as former static spawn); OID stored as string for full 64-bit precision
	duplicateTempleOIDKey = "yavin4DupExarKunTempleOID",
	duplicateTempleSpawn = {
		template = "object/building/yavin/temple_exar_kun.iff",
		x = 4628.81,
		z = 103.794,
		y = 5388.08,
		cell = 0,
		ow = 0.71213,
		ox = 0,
		oy = -0.702048,
		oz = 0,
	},
	-- Distance from center to exterior cultist ring (meters)
	ringRadius = 50,

	-- Portal cell id (from client /gcw debug "cellid") for interior placements on duplicate building
	duplicateTempleInteriorCell = 4,

	--[[ Additional spawns (world or fixed cell OID): exar_kun_cultist_tomb_guardian, spirit_of_exar_kun, etc.
	    Each row: { "template_name", x, z, y, heading, cellId } — cellId 0 for world. ]]
	additionalMobiles = {
	},

	-- spirit_of_exar_kun alternates between these two interior spots (only one alive at a time; 30m respawn after death)
	spiritOfExarKunSlots = {
		{ -22.5625, -6.5272, -6.37798, 0.374159, 0.927365, 13 },
		{ 23.3225, -6.5272, -6.26444, -0.395899, 0.918294, 12 },
	},

	-- Static decor inside the duplicate temple.
	-- Legacy format: { templatePath, x, z, y, cellObjectId, dataKey }
	-- Interior-local format: { templatePath, x, z, y, ow, ox, oy, oz, cellIndex, dataKey }
	interiorStaticObjects = {
	},
	forceRespawnInteriorStatics = false,
	spawnInteriorStaticDebugProbes = false,
}

registerScreenPlay("Yavin4ExarKunTempleDuplicateScreenPlay", true)
print("Yavin4ExarKunTempleDuplicateScreenPlay: file loaded and registerScreenPlay called")

function Yavin4ExarKunTempleDuplicateScreenPlay:quatOyOwToHeadingDeg(oy, ow)
	return math.deg(2 * math.atan2(oy, ow))
end

function Yavin4ExarKunTempleDuplicateScreenPlay:makeMobileStationary(pMobile)
	if (pMobile ~= nil) then
		AiAgent(pMobile):addObjectFlag(AI_STATIC)
	end
end

function Yavin4ExarKunTempleDuplicateScreenPlay:start()
	print("Yavin4ExarKunTempleDuplicateScreenPlay:start() called; zoneEnabled=" .. tostring(isZoneEnabled(self.planet)))
	if (isZoneEnabled(self.planet)) then
		self:spawnMobiles()
	end
end

function Yavin4ExarKunTempleDuplicateScreenPlay:spawnMobiles()
	local pTemple = self:ensureDuplicateTempleBuilding()
	if (pTemple ~= nil) then
		self:spawnInteriorOnDuplicateTemple(pTemple)
		self:spawnInteriorStaticObjects(pTemple)
	end
	self:spawnExteriorCultists()
	self:spawnAdditionalTempleMobiles()
end

-- Spawns (or reuses) the duplicate temple; persists OID via writeStringData so Lua integer limits do not corrupt getSceneObject.
function Yavin4ExarKunTempleDuplicateScreenPlay:ensureDuplicateTempleBuilding()
	local key = self.duplicateTempleOIDKey
	local oidStr = readStringData(key)

	if (oidStr ~= nil and oidStr ~= "") then
		local oid = tonumber(oidStr)
		if (oid ~= nil) then
			local pExisting = getSceneObject(oid)
			if (pExisting ~= nil and SceneObject(pExisting):isBuildingObject()) then
				return pExisting
			end
		end
	end

	local s = self.duplicateTempleSpawn
	local pObj = spawnSceneObject(self.planet, s.template, s.x, s.z, s.y, s.cell, s.ow, s.ox, s.oy, s.oz)

	if (pObj == nil) then
		printLuaError("Yavin4ExarKunTempleDuplicateScreenPlay: spawnSceneObject failed for duplicate temple")
		return nil
	end

	writeStringData(key, tostring(SceneObject(pObj):getObjectID()))
	return pObj
end

function Yavin4ExarKunTempleDuplicateScreenPlay:spawnExteriorCultists()
	local planet = self.planet
	local r = self.respawn
	local cx = self.centerX
	local cz = self.centerZ
	local cy = self.centerY
	local R = self.ringRadius
	local s = R * 0.7071067811865476 -- R / sqrt(2) for intercardinal offsets

	-- Eight compass points around the temple; headings roughly face inward
	self:makeMobileStationary(spawnMobile(planet, "exar_kun_cultist", r, cx + R, cz, cy, -90, 0))
	self:makeMobileStationary(spawnMobile(planet, "exar_kun_cultist", r, cx + s, cz, cy + s, -135, 0))
	self:makeMobileStationary(spawnMobile(planet, "exar_kun_cultist", r, cx, cz, cy + R, 180, 0))
	self:makeMobileStationary(spawnMobile(planet, "exar_kun_cultist", r, cx - s, cz, cy + s, 135, 0))
	self:makeMobileStationary(spawnMobile(planet, "exar_kun_cultist", r, cx - R, cz, cy, 90, 0))
	self:makeMobileStationary(spawnMobile(planet, "exar_kun_cultist", r, cx - s, cz, cy - s, 45, 0))
	self:makeMobileStationary(spawnMobile(planet, "exar_kun_cultist", r, cx, cz, cy - R, 0, 0))
	self:makeMobileStationary(spawnMobile(planet, "exar_kun_cultist", r, cx + s, cz, cy - s, -45, 0))
end

-- Interior mobs inside the script-spawned duplicate (pBuilding from ensureDuplicateTempleBuilding).
function Yavin4ExarKunTempleDuplicateScreenPlay:spawnInteriorOnDuplicateTemple(pBuilding)
	if (pBuilding == nil or not SceneObject(pBuilding):isBuildingObject()) then
		return
	end

	local planet = self.planet
	local r = self.respawn

	local function spawnInteriorCellMobiles(templateName, rows, labelForError)
		for i = 1, #rows do
			local w = rows[i]
			local cellNum = w[6] or self.duplicateTempleInteriorCell
			local pCell = BuildingObject(pBuilding):getCell(cellNum)
			if (pCell == nil) then
				printLuaError("Yavin4ExarKunTempleDuplicateScreenPlay: duplicate temple cell " .. tostring(cellNum) .. " is nil (" .. labelForError .. " index " .. tostring(i) .. ")")
				return
			end
			local cellId = SceneObject(pCell):getObjectID()
			local pMob = spawnMobile(planet, templateName, r, w[1], w[2], w[3], self:quatOyOwToHeadingDeg(w[4], w[5]), cellId)
			self:makeMobileStationary(pMob)
		end
	end

	local interiorWarriors = {
		{ -0.129936, 0, 9.04595, -0.0812541, 0.996693, 4 },
		{ -2.72515, 0, -6.80948, -0.0365897, 0.99933, 4 },
		{ 2.35451, 0, -6.10512, -0.00924014, 0.999957, 4 },
		{ 10.8891, 0, -5.4899, 0.999666, 0.0258352, 5 },
		{ -19.8131, 0, -2.21943, 0.696425, 0.717629, 6 },
	}

	local interiorTombGuardians = {
		{ 0.453432, 0, -23.2815, 0.725946, -0.687752, 9 },
		{ -6.89225, 0, -43.56, 0.692038, 0.721861, 9 },
		{ -3.15141, -6.00006, -23.3323, 0.999589, 0.0286723, 11 },
		{ 5.43155, -6.00004, -23.365, 0.999518, 0.0310587, 11 },
		{ 0.832023, -6.00004, -13.7841, 0.999785, 0.0207368, 11 },
	}

	spawnInteriorCellMobiles("exar_kun_cultist_warrior", interiorWarriors, "warrior")
	spawnInteriorCellMobiles("exar_kun_cultist_tomb_guardian", interiorTombGuardians, "tomb guardian")

	self:spawnRotatingSpiritOfExarKunInterior(pBuilding, planet)
end

-- Resolves a portal cell index for this building (cells are 1 .. getTotalCellNumber(); client "cellid" can exceed that).
function Yavin4ExarKunTempleDuplicateScreenPlay:getDuplicateTempleInteriorCell(pBuilding, cellIndex, contextLabel)
	if (pBuilding == nil or not SceneObject(pBuilding):isBuildingObject()) then
		return nil
	end

	local idx = math.floor(tonumber(cellIndex) or self.duplicateTempleInteriorCell)
	if (idx < 1) then
		idx = self.duplicateTempleInteriorCell
	end

	local total = BuildingObject(pBuilding):getTotalCellNumber()
	if (total == nil or total < 1) then
		printLuaError("Yavin4ExarKunTempleDuplicateScreenPlay: " .. contextLabel .. " — duplicate temple getTotalCellNumber invalid (" .. tostring(total) .. ")")
		return nil
	end

	if (idx > total) then
		printLuaError("Yavin4ExarKunTempleDuplicateScreenPlay: " .. contextLabel .. " cell " .. tostring(cellIndex) .. " exceeds totalCells " .. tostring(total) .. "; using cell " .. tostring(total) .. " instead")
		idx = total
	end

	return BuildingObject(pBuilding):getCell(idx)
end

-- One spirit at a time; alternates between spiritOfExarKunSlots on each respawn (engine respawn disabled; script uses respawn delay).
function Yavin4ExarKunTempleDuplicateScreenPlay:spawnRotatingSpiritOfExarKunInterior(pBuilding, planet)
	local slot = tonumber(readData("yavin4DupExarKun:spiritNextSlot"))
	if (slot == nil or slot < 1 or slot > 2) then
		slot = 1
		writeData("yavin4DupExarKun:spiritNextSlot", slot)
	end

	local w = self.spiritOfExarKunSlots[slot]
	if (w == nil) then
		printLuaError("Yavin4ExarKunTempleDuplicateScreenPlay: spiritOfExarKunSlots[" .. tostring(slot) .. "] is nil; resetting spiritNextSlot to 1")
		writeData("yavin4DupExarKun:spiritNextSlot", 1)
		return
	end

	local pCell = self:getDuplicateTempleInteriorCell(pBuilding, w[6], "spirit")
	if (pCell == nil) then
		printLuaError("Yavin4ExarKunTempleDuplicateScreenPlay: duplicate temple spirit cell " .. tostring(w[6]) .. " resolved to nil")
		return
	end

	local cellId = SceneObject(pCell):getObjectID()
	local pSpirit = spawnMobile(planet, "spirit_of_exar_kun", 0, w[1], w[2], w[3], self:quatOyOwToHeadingDeg(w[4], w[5]), cellId)

	if (pSpirit == nil) then
		printLuaError("Yavin4ExarKunTempleDuplicateScreenPlay: spawnMobile returned nil for spirit_of_exar_kun (check creature template / object iff)")
		return
	end

	self:makeMobileStationary(pSpirit)
	SceneObject(pSpirit):setCustomObjectName("Spirit of Exar Kun")
	writeData("yavin4DupExarKun:spiritActiveSlot", slot)
	writeStringData("yavin4DupExarKun:spiritOID", tostring(SceneObject(pSpirit):getObjectID()))
	createObserver(OBJECTDESTRUCTION, "Yavin4ExarKunTempleDuplicateScreenPlay", "onRotatingSpiritDestroyed", pSpirit)
	-- Backup quest observer (in case the temple handler is skipped / old).
	createObserver(OBJECTDESTRUCTION, "TulakDesireQuest", "onSpiritDestroyedObserver", pSpirit)
	print("Yavin4ExarKunTempleDuplicateScreenPlay: spawned spirit_of_exar_kun OID=" ..
		tostring(SceneObject(pSpirit):getObjectID()) .. " slot=" .. tostring(slot) ..
		" cell=" .. tostring(cellId) .. " with OBJECTDESTRUCTION observers")
end

function Yavin4ExarKunTempleDuplicateScreenPlay:onRotatingSpiritDestroyed(pVictim, pAttacker)
	print("Yavin4ExarKunTempleDuplicateScreenPlay:onRotatingSpiritDestroyed fired")
	if (pVictim == nil) then
		return 1
	end

	deleteStringData("yavin4DupExarKun:spiritOID")

	local active = tonumber(readData("yavin4DupExarKun:spiritActiveSlot"))
	if (active == nil or active < 1 or active > 2) then
		active = 1
	end

	local nextSlot = 3 - active
	if (nextSlot < 1 or nextSlot > 2) then
		nextSlot = 1
	end
	writeData("yavin4DupExarKun:spiritNextSlot", nextSlot)

	local pBuilding = nil
	local pCell = SceneObject(pVictim):getParent()
	if (pCell ~= nil) then
		pBuilding = SceneObject(pCell):getParent()
	end
	if (pBuilding == nil or not SceneObject(pBuilding):isBuildingObject()) then
		local oidStr = readStringData(self.duplicateTempleOIDKey)
		if (oidStr ~= nil and oidStr ~= "") then
			local oid = tonumber(oidStr)
			if (oid ~= nil) then
				pBuilding = getSceneObject(oid)
			end
		end
	end

	if (pBuilding ~= nil and SceneObject(pBuilding):isBuildingObject()) then
		createEvent(self.respawn * 1000, "Yavin4ExarKunTempleDuplicateScreenPlay", "delayedSpawnRotatingSpirit", pBuilding, "")
	end

	-- Tulak's Desire: credit kill (deferred onto player inside creditSpiritKill).
	if (TulakDesireQuest ~= nil) then
		TulakDesireQuest:onSpiritOfExarKunDestroyed(pVictim, pAttacker)
	else
		printLuaError("Yavin4ExarKunTempleDuplicateScreenPlay: TulakDesireQuest is nil on spirit death")
	end

	return 1
end

function Yavin4ExarKunTempleDuplicateScreenPlay:delayedSpawnRotatingSpirit(pBuilding, junk)
	if (pBuilding == nil) then
		return
	end

	self:spawnRotatingSpiritOfExarKunInterior(pBuilding, self.planet)
end

function Yavin4ExarKunTempleDuplicateScreenPlay:spawnAdditionalTempleMobiles()
	local planet = self.planet
	local r = self.respawn
	local rows = self.additionalMobiles

	for i = 1, #rows do
		local row = rows[i]
		self:makeMobileStationary(spawnMobile(planet, row[1], r, row[2], row[3], row[4], row[5], row[6]))
	end
end

function Yavin4ExarKunTempleDuplicateScreenPlay:spawnInteriorStaticObjects(pBuilding)
	if (pBuilding == nil or not SceneObject(pBuilding):isBuildingObject()) then
		return
	end

	local rows = self.interiorStaticObjects

	for i = 1, #rows do
		local row = rows[i]
		local template = row[1]
		local x = row[2]
		local z = row[3]
		local y = row[4]
		local cellId = row[5]
		local dataKey = row[6]
		local ow = 1
		local ox = 0
		local oy = 0
		local oz = 0

		-- New interior-local format uses portal cell index and quaternion.
		if (row[9] ~= nil) then
			local cellIndex = row[9]
			dataKey = row[10]
			ow = row[5] or 1
			ox = row[6] or 0
			oy = row[7] or 0
			oz = row[8] or 0

			local pCell = BuildingObject(pBuilding):getCell(cellIndex)
			if (pCell == nil) then
				printLuaError("Yavin4ExarKunTempleDuplicateScreenPlay: interior static cell " .. tostring(cellIndex) .. " is nil (index " .. tostring(i) .. ")")
				goto continue
			end
			cellId = SceneObject(pCell):getObjectID()
		end

		local oidStr = readStringData(dataKey)
		if (oidStr ~= nil and oidStr ~= "") then
			local oid = tonumber(oidStr)
			local pExisting = nil
			if (oid ~= nil) then
				pExisting = getSceneObject(oid)
			end
			if (pExisting ~= nil) then
				if (self.forceRespawnInteriorStatics) then
					SceneObject(pExisting):destroyObjectFromWorld()
					SceneObject(pExisting):destroyObjectFromDatabase()
					deleteStringData(dataKey)
				else
					goto continue
				end
			end
		end

		local pObj = spawnSceneObject(self.planet, template, x, z, y, cellId, ow, ox, oy, oz)
		local usedTemplate = template

		if (pObj == nil and template == "object/static/structure/exar_kun_sarcophagus.iff") then
			local fallback1 = "object/static/structure/yavin/exar_kun_sarcophagus.iff"
			pObj = spawnSceneObject(self.planet, fallback1, x, z, y, cellId, ow, ox, oy, oz)
			if (pObj ~= nil) then
				usedTemplate = fallback1
			end
		end

		if (pObj == nil and template == "object/static/structure/exar_kun_sarcophagus.iff") then
			local fallback2 = "object/static/structure/shared_exar_kun_sarcophagus.iff"
			pObj = spawnSceneObject(self.planet, fallback2, x, z, y, cellId, ow, ox, oy, oz)
			if (pObj ~= nil) then
				usedTemplate = fallback2
			end
		end

		if (pObj == nil and template == "object/static/structure/exar_kun_sarcophagus.iff") then
			local fallback3 = "object/static/structure/yavin/shared_exar_kun_sarcophagus.iff"
			pObj = spawnSceneObject(self.planet, fallback3, x, z, y, cellId, ow, ox, oy, oz)
			if (pObj ~= nil) then
				usedTemplate = fallback3
			end
		end
		if (pObj == nil) then
			printLuaError("Yavin4ExarKunTempleDuplicateScreenPlay: failed to spawn interior static " .. tostring(template) .. " (index " .. tostring(i) .. ", cellId " .. tostring(cellId) .. ", x " .. tostring(x) .. ", z " .. tostring(z) .. ", y " .. tostring(y) .. ")")
			print("Yavin4ExarKunTempleDuplicateScreenPlay: failed to spawn interior static " .. tostring(template) .. " (index " .. tostring(i) .. ")")
		else
			printLuaError("Yavin4ExarKunTempleDuplicateScreenPlay: spawned interior static " .. tostring(usedTemplate) .. " at cellId " .. tostring(cellId) .. " x " .. tostring(x) .. " z " .. tostring(z) .. " y " .. tostring(y))
			print("Yavin4ExarKunTempleDuplicateScreenPlay: spawned interior static " .. tostring(usedTemplate) .. " (index " .. tostring(i) .. ")")
			writeStringData(dataKey, tostring(SceneObject(pObj):getObjectID()))

			if (self.spawnInteriorStaticDebugProbes) then
				local probeKey = dataKey .. ":probe"
				local probeStr = readStringData(probeKey)
				if (probeStr ~= nil and probeStr ~= "") then
					local probeOid = tonumber(probeStr)
					if (probeOid ~= nil) then
						local pProbeOld = getSceneObject(probeOid)
						if (pProbeOld ~= nil) then
							SceneObject(pProbeOld):destroyObjectFromWorld()
							SceneObject(pProbeOld):destroyObjectFromDatabase()
						end
					end
					deleteStringData(probeKey)
				end

				local pProbe = spawnSceneObject(self.planet, "object/static/structure/general/droid_probedroid_powerdown.iff", x + 0.35, z, y + 0.35, cellId, 1, 0, 0, 0)
				if (pProbe ~= nil) then
					writeStringData(probeKey, tostring(SceneObject(pProbe):getObjectID()))
					print("Yavin4ExarKunTempleDuplicateScreenPlay: spawned DEBUG probe next to sarcophagus index " .. tostring(i))
				else
					print("Yavin4ExarKunTempleDuplicateScreenPlay: failed DEBUG probe spawn for sarcophagus index " .. tostring(i))
				end
			end
		end

		::continue::
	end
end
