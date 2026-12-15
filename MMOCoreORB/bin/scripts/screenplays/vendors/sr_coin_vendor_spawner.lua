local ObjectManager = require("managers.object.object_manager")

SrCoinVendorSpawner = ScreenPlay:new {
	numberOfActs = 1,
	npcTemplate = "sr_coin_vendor",
	spawnDelayMs = 30000,
	retryDelayMs = 30000,

	-- Format: {planet, x, z, y, heading, cellID} — outdoor (cell 0) near each city's landmark
	npcSpawns = {
		{"tatooine", 3443.18, 5, -4869.71, 83.3, 0}, 	-- Mos Eisley (outside)
		{"naboo", -4821.89, 6, 4144.4, 169.7, 0},    	-- Theed (outside)
		{"corellia", -157, 28, -4704, 90, 0},        	-- Coronet (outside)
	}
}

registerScreenPlay("SrCoinVendorSpawner", true)

function SrCoinVendorSpawner:start()
	createEvent(self.spawnDelayMs, "SrCoinVendorSpawner", "spawnMobiles", nil, "")
end

function SrCoinVendorSpawner:spawnMobiles()
	for i = 1, #self.npcSpawns do
		self:spawnVendorAt(nil, tostring(i))
	end
end

function SrCoinVendorSpawner:spawnVendorAt(pObject, index)
	index = tonumber(index)

	if index == nil then
		return
	end

	local spawn = self.npcSpawns[index]

	if spawn == nil or not isZoneEnabled(spawn[1]) then
		return
	end

	if getZoneByName(spawn[1]) == nil then
		createEvent(self.retryDelayMs, "SrCoinVendorSpawner", "spawnVendorAt", nil, tostring(index))
		return
	end

	local dataKey = "srCoinVendor:" .. spawn[1] .. ":" .. index
	local existingID = readData(dataKey)

	if existingID ~= 0 then
		local pExisting = getSceneObject(existingID)
		if pExisting ~= nil then
			return
		end
		deleteData(dataKey)
	end

	local pNpc = spawnMobile(
		spawn[1],
		self.npcTemplate,
		0,
		spawn[2],
		spawn[3],
		spawn[4],
		spawn[5],
		spawn[6]
	)

	if pNpc == nil then
		printLuaError("SrCoinVendorSpawner: failed to spawn sr_coin_vendor on " .. spawn[1] .. " (index " .. index .. ")")
		createEvent(self.retryDelayMs, "SrCoinVendorSpawner", "spawnVendorAt", nil, tostring(index))
		return
	end

	writeData(dataKey, SceneObject(pNpc):getObjectID())
	CreatureObject(pNpc):setCustomObjectName("SR Coin Shopkeeper")

	if CreatureObject(pNpc):isAiAgent() then
		AiAgent(pNpc):addObjectFlag(AI_STATIC)
	end
end
