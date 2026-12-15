--[[
	Shadows of the Syndicate
	Faction-gated Crimson Dawn theme park. Hub is the existing Lok bunker.
	Does not use Kael Voss (cell 10) or the Echoes slicer terminal (cell 2).
--]]

ThemeParkCrimsonDawn = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "ThemeParkCrimsonDawn",
	className = "ThemeParkCrimsonDawn",

	STATE_M1 = 1,
	STATE_M1_DONE = 2,
	STATE_M2 = 4,
	STATE_M2_DONE = 8,
	STATE_M3 = 16,
	STATE_M3_DONE = 32,
	STATE_M4 = 64,
	STATE_M4_DONE = 128,
	STATE_M5 = 256,
	STATE_M5_DONE = 512,
	STATE_M6 = 1024,
	STATE_M6_BOSS = 2048,
	STATE_M6_DISARM = 4096,
	STATE_COMPLETE = 8192,

	FACTION = "crimson_dawn",
	REQUIRED_STANDING = 2000,
	PLANET = "lok",

	HUB_X = 4750,
	HUB_Y = -4120,

	ITEM_LOGS = "Syndicate Comm Logs",
	ITEM_CARGO = "Restricted Cargo Crate",
	ITEM_DRIVE = "Auditor Data-Drive",
	ITEM_TEMPLATE = "object/tangible/mission/quest_item/warren_evidence_s01.iff",
	CARGO_TEMPLATE = "object/tangible/mission/quest_item/warren_evidence_s02.iff",
	DRIVE_TEMPLATE = "object/tangible/mission/quest_item/warren_evidence_s03.iff",

	SWOOP_DEED = "object/tangible/deed/vehicle_deed/crimson_dawn_swoop_deed.iff",
	HOLO_TEMPLATE = "object/tangible/furniture/all/crimson_dawn_holo_terminal.iff",

	BUNKER_TEMPLATE = "object/building/general/corellia_nyax_bunker.iff",
	-- 75m west of the original cliff lip so the enclave sits on the mesa.
	ROGUE_X = 2525,
	ROGUE_Y = -1600,
	rogueBuildingKey = "cdRogueBunkerOID",
	roguePlacementVersion = 1,

	sites = {
		m1 = { x = 3480, y = -3010, name = "Cantina Slicing Terminal" },
		m2 = { x = 620, y = 5120, name = "Spaceport Merchant" },
		m3 = { x = 1900, y = -3600, name = "Hijacked Cargo" },
		m4 = { x = 900, y = 5480, name = "Corporate Auditor" },
		m5 = { x = 1400, y = -2200, name = "Abandoned Warehouse" },
		m6 = { x = 2525, y = -1600, name = "Rogue Cell Enclave" },
	},

	-- Limited rows restock to `stock` once, 14 days after that row hits zero.
	VENDOR_RESTOCK_SECONDS = 14 * 24 * 60 * 60,
	-- Rare+ pulse rows share one clock: available for 5 days, then hidden for 7.
	VENDOR_RARE_AVAILABLE_SECONDS = 5 * 24 * 60 * 60,
	VENDOR_RARE_HIDDEN_SECONDS = 7 * 24 * 60 * 60,

	vendorStock = {
		{ name = "Slicing Laser Knife", template = "object/tangible/slicing/slicing_laser_knife.iff", price = 25000 },
		{ name = "DXR6 Carbine", template = "object/weapon/ranged/carbine/carbine_dxr6.iff", price = 25000 },
		{ name = "E11 Carbine", template = "object/weapon/ranged/carbine/carbine_e11.iff", price = 25000 },
		{ name = "Composite Chest Plate", template = "object/tangible/wearables/armor/composite/armor_composite_chest_plate.iff", price = 25000 },

		{ id = "form_fitted_stock", name = "Form-fitted Weapon Stock", lootTemplate = "cd_vendor_form_fitted_stock", stack = 4, price = 150000, stock = 3, lootLevel = 0 },
		{ id = "nightsister_vibro", name = "Nightsister Vibro Blade Unit", quality = "Rare+", lootTemplate = "cd_vendor_nightsister_vibro", stack = 2, price = 250000, stock = 2, lootLevel = 300 },
		{ id = "geo_core", name = "Geonosian Reinforcement Core", quality = "Exceptional+", lootTemplate = "cd_vendor_geo_reinforcement_core", stack = 2, price = 125000, stock = 3, lootLevel = 300 },
		{ id = "bile_rancor_tooth", name = "Bile Soaked Rancor Tooth", lootTemplate = "cd_vendor_bile_rancor_tooth", stack = 4, price = 125000, stock = 4, lootLevel = 0 },
		{ id = "light_vibro", name = "Lightweight Vibro Blade Unit", lootTemplate = "cd_vendor_light_vibro", stack = 4, price = 150000, stock = 3, lootLevel = 0 },
		{ id = "precision_scope", name = "Precision Tuned Weapon Scope", lootTemplate = "cd_vendor_precision_scope", stack = 2, price = 150000, stock = 2, lootLevel = 0 },
		{ id = "hc_pistol_barrel", name = "High Caliber Projectile Pistol Barrel", lootTemplate = "cd_vendor_hc_pistol_barrel", stack = 4, price = 155000, stock = 3, lootLevel = 0 },
		{ id = "hc_rifle_barrel", name = "High Caliber Projectile Rifle Barrel", lootTemplate = "cd_vendor_hc_rifle_barrel", stack = 10, price = 200000, stock = 4, lootLevel = 0 },
		{ id = "geo_cube_yellow", name = "Geonosian Power Cube (Yellow)", lootTemplate = "cd_vendor_geo_cube_yellow", stack = 4, price = 175000, stock = 3, lootLevel = 200 },
		{ id = "berserker_stab", name = "Berserker Rifle Stabilization component", lootTemplate = "corvette_rifle_barrel", stack = 1, price = 1000000, stock = 1, lootLevel = 0 },
		{ id = "de10_barrel", name = "DE-10 Pistol Barrel", lootTemplate = "cd_vendor_de10_barrel", stack = 2, price = 120000, stock = 5, lootLevel = 200 },
		{ id = "acklay_venom", name = "Acklay Venom", lootTemplate = "cd_vendor_acklay_venom", stack = 3, price = 1100000, stock = 2, lootLevel = 0 },
		{ id = "fire_spider_venom", name = "Fire Spider Venom", lootTemplate = "cd_vendor_fire_spider_venom", stack = 3, price = 1100000, stock = 2, lootLevel = 0 },

		{ id = "krayt_scales", name = "Krayt Dragon Scale", quality = "Rare+", lootTemplate = "cd_vendor_krayt_scales", stack = 12, price = 1250000, lootLevel = 300, rotationId = "rare_pulse" },
		{ id = "ns_shards", name = "Nightsister Armor Shard", quality = "Rare+", lootTemplate = "cd_vendor_nightsister_shards", stack = 10, price = 1250000, lootLevel = 300, rotationId = "rare_pulse" },
		{ id = "kimogila_scales", name = "Kimogila Scale", quality = "Rare+", lootTemplate = "cd_vendor_kimogila_scales", stack = 12, price = 1250000, lootLevel = 300, rotationId = "rare_pulse" },
		{ id = "peko_feather", name = "Peko Peko Feather", quality = "Rare+", lootTemplate = "cd_vendor_peko_feather", stack = 3, price = 1250000, lootLevel = 300, rotationId = "rare_pulse" },
		{ id = "interwoven_appearance", name = "Interwoven Armor Appearance Enhancement", quality = "Rare+", lootTemplate = "cd_vendor_interwoven_appearance", stack = 9, price = 1250000, lootLevel = 300, rotationId = "rare_pulse" },
		{ id = "bio_effect", name = "Biological Effect Controller", quality = "Rare+", lootTemplate = "cd_vendor_bio_effect_controller", stack = 6, price = 1250000, lootLevel = 300, rotationId = "rare_pulse" },
		{ id = "chem_release", name = "Chemical Release Duration Mechanism", quality = "Rare+", lootTemplate = "cd_vendor_chem_release_duration", stack = 6, price = 1250000, lootLevel = 300, rotationId = "rare_pulse" },
	},
}

registerScreenPlay("ThemeParkCrimsonDawn", true)

function ThemeParkCrimsonDawn:start()
	if not isZoneEnabled(self.PLANET) then
		createEvent(15000, self.className, "start", nil, "")
		return
	end
	self:spawnHub()
	self:spawnRogueBunker()
	self:spawnMissionProps()
end

function ThemeParkCrimsonDawn:hasState(pPlayer, state)
	return pPlayer ~= nil and CreatureObject(pPlayer):hasScreenPlayState(state, self.className)
end

function ThemeParkCrimsonDawn:setState(pPlayer, state)
	CreatureObject(pPlayer):setScreenPlayState(state, self.className)
end

function ThemeParkCrimsonDawn:isComplete(pPlayer)
	return self:hasState(pPlayer, self.STATE_COMPLETE)
		or readScreenPlayData(pPlayer, self.className, "complete") == "1"
		or readScreenPlayData(pPlayer, "ShadowsOfTheSyndicate", "complete") == "1"
end

function ThemeParkCrimsonDawn:hasEnoughFaction(pPlayer)
	local pGhost = CreatureObject(pPlayer):getPlayerObject()
	if pGhost == nil then
		return false
	end
	return PlayerObject(pGhost):getFactionStanding(self.FACTION) >= self.REQUIRED_STANDING
end

function ThemeParkCrimsonDawn:canWork(pPlayer)
	if self:isComplete(pPlayer) or self:hasState(pPlayer, self.STATE_M1) then
		return true
	end
	return self:hasEnoughFaction(pPlayer)
end

function ThemeParkCrimsonDawn:floorZ(x, y)
	local z = getWorldFloor(x, y, self.PLANET)
	if z == nil or z ~= z then
		return 0
	end
	return z
end

function ThemeParkCrimsonDawn:setWaypoint(pPlayer, x, y, name)
	local pGhost = CreatureObject(pPlayer):getPlayerObject()
	if pGhost == nil then
		return
	end
	local oldWP = tonumber(readScreenPlayData(pPlayer, self.className, "waypoint"))
	if oldWP ~= nil and oldWP ~= 0 then
		PlayerObject(pGhost):removeWaypoint(oldWP, true)
	end
	local wpID = PlayerObject(pGhost):addWaypoint(self.PLANET, name, "", x, 0, y, WAYPOINTBLUE, true, true, 0)
	writeScreenPlayData(pPlayer, self.className, "waypoint", tostring(wpID))
end

function ThemeParkCrimsonDawn:isAlive(oid)
	local pObj = getSceneObject(tonumber(oid) or 0)
	if pObj == nil or not SceneObject(pObj):isCreatureObject() then
		return false
	end
	return not CreatureObject(pObj):isDead()
end

function ThemeParkCrimsonDawn:ownsMob(pPlayer, pNpc)
	if pPlayer == nil or pNpc == nil then
		return false
	end
	local owner = readStringData("cdtp:" .. SceneObject(pNpc):getObjectID() .. ":owner")
	return owner == tostring(SceneObject(pPlayer):getObjectID())
end

function ThemeParkCrimsonDawn:spawnOwned(pPlayer, template, x, y, role)
	local z = self:floorZ(x, y)
	local pMob = spawnMobile(self.PLANET, template, 0, x, z, y, math.random(0, 359), 0)
	if pMob == nil then
		return nil
	end
	local oid = SceneObject(pMob):getObjectID()
	writeStringData("cdtp:" .. oid .. ":owner", tostring(SceneObject(pPlayer):getObjectID()))
	writeStringData("cdtp:" .. oid .. ":role", role)
	createObserver(OBJECTDESTRUCTION, self.className, "notifyOwnedDead", pMob)
	return pMob
end

function ThemeParkCrimsonDawn:beginCombat(pNpc, pPlayer)
	if pNpc == nil or pPlayer == nil then
		return
	end
	CreatureObject(pNpc):clearOptionBit(CONVERSABLE)
	CreatureObject(pNpc):setPvpStatusBitmask(AGGRESSIVE + ATTACKABLE + ENEMY)
	AiAgent(pNpc):setDefender(pPlayer)
end

function ThemeParkCrimsonDawn:giveNamedItem(pPlayer, template, name)
	local pInv = CreatureObject(pPlayer):getSlottedObject("inventory")
	if pInv == nil or SceneObject(pInv):isContainerFullRecursive() then
		CreatureObject(pPlayer):sendSystemMessage("Your inventory is full.")
		return false
	end
	local pItem = giveItem(pInv, template, -1)
	if pItem == nil then
		CreatureObject(pPlayer):sendSystemMessage("Could not create the quest item.")
		return false
	end
	SceneObject(pItem):setCustomObjectName(name)
	return true
end

function ThemeParkCrimsonDawn:findNamedIn(pContainer, name)
	if pContainer == nil then
		return nil
	end
	local size = SceneObject(pContainer):getContainerObjectsSize()
	for i = 0, size - 1 do
		local pObj = SceneObject(pContainer):getContainerObject(i)
		if pObj ~= nil then
			if SceneObject(pObj):getCustomObjectName() == name then
				return pObj
			end
			local nested = self:findNamedIn(pObj, name)
			if nested ~= nil then
				return nested
			end
		end
	end
	return nil
end

function ThemeParkCrimsonDawn:playerHasItem(pPlayer, name)
	local pInv = CreatureObject(pPlayer):getSlottedObject("inventory")
	return self:findNamedIn(pInv, name) ~= nil
end

function ThemeParkCrimsonDawn:destroyNamedItem(pPlayer, name)
	local pInv = CreatureObject(pPlayer):getSlottedObject("inventory")
	local pObj = self:findNamedIn(pInv, name)
	if pObj == nil then
		return
	end
	SceneObject(pObj):destroyObjectFromWorld()
	SceneObject(pObj):destroyObjectFromDatabase()
end

function ThemeParkCrimsonDawn:mobPresence(oid)
	local pObj = getSceneObject(tonumber(oid) or 0)
	if pObj == nil or not SceneObject(pObj):isCreatureObject() then
		return "gone"
	end
	if CreatureObject(pObj):isDead() then
		return "dead"
	end
	return "alive"
end

function ThemeParkCrimsonDawn:grantCarriedItem(pPlayer, killedKey, template, itemName)
	writeScreenPlayData(pPlayer, self.className, killedKey, "1")
	if self:playerHasItem(pPlayer, itemName) then
		return true
	end
	return self:giveNamedItem(pPlayer, template, itemName)
end

function ThemeParkCrimsonDawn:sendHome(pPlayer, key, x, y, name, message)
	if readScreenPlayData(pPlayer, self.className, key) == "1" then
		return
	end
	writeScreenPlayData(pPlayer, self.className, key, "1")
	self:setWaypoint(pPlayer, x, y, name)
	if message ~= nil and message ~= "" then
		CreatureObject(pPlayer):sendSystemMessage(message)
	end
end

function ThemeParkCrimsonDawn:payout(pPlayer, key, credits, faction)
	if readScreenPlayData(pPlayer, self.className, key) == "1" then
		return
	end
	writeScreenPlayData(pPlayer, self.className, key, "1")
	CreatureObject(pPlayer):addCashCredits(credits, true)
	local pGhost = CreatureObject(pPlayer):getPlayerObject()
	if pGhost ~= nil then
		PlayerObject(pGhost):increaseFactionStanding(self.FACTION, faction)
	end
	CreatureObject(pPlayer):sendSystemMessage("You receive " .. credits .. " credits and " .. faction .. " Crimson Dawn faction standing.")
end

function ThemeParkCrimsonDawn:resolvePlayer(pKiller, ownerId)
	if pKiller ~= nil and SceneObject(pKiller):isPlayerCreature() then
		return pKiller
	end
	if pKiller ~= nil and SceneObject(pKiller):isCreatureObject() then
		local pOwner = CreatureObject(pKiller):getOwner()
		if pOwner ~= nil and SceneObject(pOwner):isPlayerCreature() then
			return pOwner
		end
	end
	local pStored = getSceneObject(tonumber(ownerId) or 0)
	if pStored ~= nil and SceneObject(pStored):isPlayerCreature() then
		return pStored
	end
	return nil
end

function ThemeParkCrimsonDawn:notifyOwnedDead(pMob, pKiller)
	if pMob == nil then
		return 1
	end
	local oid = SceneObject(pMob):getObjectID()
	local role = readStringData("cdtp:" .. oid .. ":role")
	local ownerId = readStringData("cdtp:" .. oid .. ":owner")
	local pPlayer = getSceneObject(tonumber(ownerId) or 0)
	if pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature() then
		pPlayer = self:resolvePlayer(pKiller, ownerId)
	end
	if pPlayer == nil or role == nil or role == "" then
		return 1
	end
	if ownerId ~= "" and tostring(SceneObject(pPlayer):getObjectID()) ~= ownerId then
		return 1
	end

	if role == "m1primary" then
		self:finishM1Kill(pPlayer)
	elseif role == "m2merchant" then
		self:finishM2(pPlayer)
	elseif role == "m3primary" or role == "m3extra" then
		self:finishM3Kill(pPlayer)
	elseif role == "m4primary" then
		writeScreenPlayData(pPlayer, self.className, "m4Killed", "1")
		if not self:playerHasItem(pPlayer, self.ITEM_DRIVE) then
			self:giveNamedItem(pPlayer, self.DRIVE_TEMPLATE, self.ITEM_DRIVE)
		end
		self:completeM4(pPlayer)
	elseif role == "m4witness" then
		return 1
	elseif role == "m5primary" then
		self:finishM5(pPlayer)
	end
	return 1
end

function ThemeParkCrimsonDawn:finishM1Kill(pPlayer)
	if pPlayer == nil or not self:hasState(pPlayer, self.STATE_M1) or self:hasState(pPlayer, self.STATE_M1_DONE) then
		return false
	end
	if not self:grantCarriedItem(pPlayer, "m1Killed", self.ITEM_TEMPLATE, self.ITEM_LOGS) then
		return false
	end
	self:sendHome(pPlayer, "m1GoKaelen", self.HUB_X, self.HUB_Y, "Overseer Kaelen", "You recover the syndicate comm logs. Return them to Overseer Kaelen.")
	return true
end

function ThemeParkCrimsonDawn:finishM2(pPlayer)
	if pPlayer == nil or self:hasState(pPlayer, self.STATE_M2_DONE) then
		return
	end
	if not self:hasState(pPlayer, self.STATE_M2) then
		return
	end
	self:setState(pPlayer, self.STATE_M2_DONE)
	self:sendHome(pPlayer, "m2GoEnforcer", self.HUB_X + 4, self.HUB_Y + 20, "Dawn Collection Enforcer", "The contract is closed. Report to the Dawn Collection Enforcer.")
end

function ThemeParkCrimsonDawn:finishM3Kill(pPlayer)
	if pPlayer == nil or not self:hasState(pPlayer, self.STATE_M3) or self:hasState(pPlayer, self.STATE_M3_DONE) then
		return false
	end
	if not self:grantCarriedItem(pPlayer, "m3Killed", self.CARGO_TEMPLATE, self.ITEM_CARGO) then
		return false
	end
	self:sendHome(pPlayer, "m3GoLogistics", self.HUB_X - 4, self.HUB_Y + 20, "Syndicate Logistics Officer", "The cargo crate is intact. Bring it to the Syndicate Logistics Officer.")
	return true
end

function ThemeParkCrimsonDawn:finishM5(pPlayer)
	if pPlayer == nil or not self:hasState(pPlayer, self.STATE_M5) or self:hasState(pPlayer, self.STATE_M5_DONE) then
		return
	end
	self:setState(pPlayer, self.STATE_M5_DONE)
	self:payout(pPlayer, "m5PaidOut", 40000, 300)
	self:sendHome(pPlayer, "m5GoKaelen", self.HUB_X, self.HUB_Y, "Overseer Kaelen", "The lieutenant is dead. Return to Overseer Kaelen.")
end

function ThemeParkCrimsonDawn:notifyM1Loot(pMob, pLooter)
	if pMob == nil or pLooter == nil or not SceneObject(pLooter):isPlayerCreature() or not self:ownsMob(pLooter, pMob) then
		return 0
	end
	self:finishM1Kill(pLooter)
	return 1
end

function ThemeParkCrimsonDawn:notifyM3Loot(pMob, pLooter)
	if pMob == nil or pLooter == nil or not SceneObject(pLooter):isPlayerCreature() or not self:ownsMob(pLooter, pMob) then
		return 0
	end
	self:finishM3Kill(pLooter)
	return 1
end

function ThemeParkCrimsonDawn:notifyM5Loot(pMob, pLooter)
	if pMob == nil or pLooter == nil or not SceneObject(pLooter):isPlayerCreature() or not self:ownsMob(pLooter, pMob) then
		return 0
	end
	self:finishM5(pLooter)
	return 1
end

function ThemeParkCrimsonDawn:spawnM1Targets(pPlayer)
	local site = self.sites.m1
	local pSlicer = self:spawnOwned(pPlayer, "cd_slicer_leak", site.x, site.y, "m1primary")
	if pSlicer ~= nil then
		writeScreenPlayData(pPlayer, self.className, "m1Oid", tostring(SceneObject(pSlicer):getObjectID()))
		createObserver(LOOTCREATURE, self.className, "notifyM1Loot", pSlicer)
	end
	self:spawnOwned(pPlayer, "cd_rival_thug", site.x + 4, site.y + 2, "m1extra")
	return pSlicer
end

function ThemeParkCrimsonDawn:recoverM1(pPlayer)
	if pPlayer == nil or not self:hasState(pPlayer, self.STATE_M1) or self:hasState(pPlayer, self.STATE_M1_DONE) then
		return
	end
	local presence = self:mobPresence(readScreenPlayData(pPlayer, self.className, "m1Oid"))
	local killed = readScreenPlayData(pPlayer, self.className, "m1Killed") == "1" or presence == "dead" or self:playerHasItem(pPlayer, self.ITEM_LOGS)
	if killed then
		writeScreenPlayData(pPlayer, self.className, "m1Killed", "1")
		if not self:playerHasItem(pPlayer, self.ITEM_LOGS) then
			self:giveNamedItem(pPlayer, self.ITEM_TEMPLATE, self.ITEM_LOGS)
		end
		if self:playerHasItem(pPlayer, self.ITEM_LOGS) then
			self:completeM1(pPlayer)
		end
		return
	end
	if presence == "alive" then
		return
	end
	local site = self.sites.m1
	self:setWaypoint(pPlayer, site.x, site.y, site.name)
	self:spawnM1Targets(pPlayer)
	CreatureObject(pPlayer):sendSystemMessage("The slicer is marked again at " .. site.x .. ", " .. site.y .. ".")
end

function ThemeParkCrimsonDawn:recoverM2(pPlayer)
	if pPlayer == nil or not self:hasState(pPlayer, self.STATE_M2) or self:hasState(pPlayer, self.STATE_M2_DONE) then
		return
	end
	local presence = self:mobPresence(readScreenPlayData(pPlayer, self.className, "m2Oid"))
	if presence == "dead" then
		self:finishM2(pPlayer)
		return
	end
	if presence == "alive" then
		return
	end
	local site = self.sites.m2
	self:setWaypoint(pPlayer, site.x, site.y, site.name)
	local pMerchant = self:spawnOwned(pPlayer, "cd_extortion_merchant", site.x, site.y, "m2merchant")
	if pMerchant ~= nil then
		AiAgent(pMerchant):addObjectFlag(AI_STATIC)
		writeScreenPlayData(pPlayer, self.className, "m2Oid", tostring(SceneObject(pMerchant):getObjectID()))
	end
	CreatureObject(pPlayer):sendSystemMessage("The merchant is marked again at " .. site.x .. ", " .. site.y .. ".")
end

function ThemeParkCrimsonDawn:recoverM3(pPlayer)
	if pPlayer == nil or not self:hasState(pPlayer, self.STATE_M3) or self:hasState(pPlayer, self.STATE_M3_DONE) then
		return
	end
	local presence = self:mobPresence(readScreenPlayData(pPlayer, self.className, "m3Oid"))
	local killed = readScreenPlayData(pPlayer, self.className, "m3Killed") == "1" or presence == "dead" or self:playerHasItem(pPlayer, self.ITEM_CARGO)
	if killed then
		self:finishM3Kill(pPlayer)
		if self:playerHasItem(pPlayer, self.ITEM_CARGO) then
			self:completeM3(pPlayer)
		end
		return
	end
	if presence == "alive" then
		return
	end
	local site = self.sites.m3
	self:setWaypoint(pPlayer, site.x, site.y, site.name)
	self:spawnM3Targets(pPlayer)
	CreatureObject(pPlayer):sendSystemMessage("The hijacked cargo is marked again at " .. site.x .. ", " .. site.y .. ".")
end

function ThemeParkCrimsonDawn:recoverM5(pPlayer)
	if pPlayer == nil or not self:hasState(pPlayer, self.STATE_M5) or self:hasState(pPlayer, self.STATE_M5_DONE) then
		return
	end
	local presence = self:mobPresence(readScreenPlayData(pPlayer, self.className, "m5Oid"))
	if presence == "dead" then
		self:finishM5(pPlayer)
		return
	end
	if presence == "alive" then
		return
	end
	local site = self.sites.m5
	self:setWaypoint(pPlayer, site.x, site.y, site.name)
	local pMob = self:spawnOwned(pPlayer, "cd_traitor_lieutenant", site.x, site.y, "m5primary")
	if pMob ~= nil then
		AiAgent(pMob):addObjectFlag(AI_STATIC)
		writeScreenPlayData(pPlayer, self.className, "m5Oid", tostring(SceneObject(pMob):getObjectID()))
		createObserver(LOOTCREATURE, self.className, "notifyM5Loot", pMob)
	end
	CreatureObject(pPlayer):sendSystemMessage("The lieutenant is marked again at " .. site.x .. ", " .. site.y .. ".")
end

function ThemeParkCrimsonDawn:acceptM1(pPlayer)
	if self:hasState(pPlayer, self.STATE_M1) then
		return
	end
	self:setState(pPlayer, self.STATE_M1)
	local site = self.sites.m1
	self:setWaypoint(pPlayer, site.x, site.y, site.name)
	self:spawnM1Targets(pPlayer)
	CreatureObject(pPlayer):sendSystemMessage("A waypoint to the cantina terminal has been added.")
end

function ThemeParkCrimsonDawn:completeM1(pPlayer)
	if self:hasState(pPlayer, self.STATE_M1_DONE) then
		return
	end
	if readScreenPlayData(pPlayer, self.className, "m1Killed") == "1" then
		self:finishM1Kill(pPlayer)
	end
	if not self:playerHasItem(pPlayer, self.ITEM_LOGS) then
		CreatureObject(pPlayer):sendSystemMessage("Bring the comm logs. If your inventory was full, clear space and speak to me again.")
		return
	end
	self:destroyNamedItem(pPlayer, self.ITEM_LOGS)
	self:setState(pPlayer, self.STATE_M1_DONE)
	self:payout(pPlayer, "m1PaidOut", 10000, 100)
	self:sendHome(pPlayer, "m1GoEnforcer", self.HUB_X + 4, self.HUB_Y + 20, "Dawn Collection Enforcer", "The enforcer outside is holding the next contract.")
end

function ThemeParkCrimsonDawn:acceptM2(pPlayer)
	if self:hasState(pPlayer, self.STATE_M2) then
		return
	end
	self:setState(pPlayer, self.STATE_M2)
	local site = self.sites.m2
	self:setWaypoint(pPlayer, site.x, site.y, site.name)
	local pMerchant = self:spawnOwned(pPlayer, "cd_extortion_merchant", site.x, site.y, "m2merchant")
	if pMerchant ~= nil then
		AiAgent(pMerchant):addObjectFlag(AI_STATIC)
		writeScreenPlayData(pPlayer, self.className, "m2Oid", tostring(SceneObject(pMerchant):getObjectID()))
	end
end

function ThemeParkCrimsonDawn:completeM2Paid(pPlayer)
	self:finishM2(pPlayer)
end

function ThemeParkCrimsonDawn:beginM2Wreck(pPlayer, pNpc)
	if self:hasState(pPlayer, self.STATE_M2_DONE) then
		return
	end
	writeScreenPlayData(pPlayer, self.className, "m2Violent", "1")
	local site = self.sites.m2
	self:spawnOwned(pPlayer, "cd_storefront_thug", site.x + 3, site.y, "m2guard")
	self:spawnOwned(pPlayer, "cd_storefront_thug", site.x - 3, site.y, "m2guard")
	self:beginCombat(pNpc, pPlayer)
end

function ThemeParkCrimsonDawn:spawnM3Targets(pPlayer)
	local site = self.sites.m3
	local pPrimary = self:spawnOwned(pPlayer, "cd_rival_thug", site.x, site.y, "m3primary")
	if pPrimary ~= nil then
		writeScreenPlayData(pPlayer, self.className, "m3Oid", tostring(SceneObject(pPrimary):getObjectID()))
		createObserver(LOOTCREATURE, self.className, "notifyM3Loot", pPrimary)
	end
	self:spawnOwned(pPlayer, "cd_rival_thug", site.x + 5, site.y + 3, "m3extra")
	self:spawnOwned(pPlayer, "cd_rival_thug", site.x - 4, site.y + 2, "m3extra")
	self:spawnOwned(pPlayer, "cd_rival_thug", site.x + 2, site.y - 4, "m3extra")
	return pPrimary
end

function ThemeParkCrimsonDawn:acceptM3(pPlayer)
	if self:hasState(pPlayer, self.STATE_M3) then
		return
	end
	self:setState(pPlayer, self.STATE_M3)
	local site = self.sites.m3
	self:setWaypoint(pPlayer, site.x, site.y, site.name)
	self:spawnM3Targets(pPlayer)
end

function ThemeParkCrimsonDawn:completeM3(pPlayer)
	if not self:hasState(pPlayer, self.STATE_M3_DONE) then
		if readScreenPlayData(pPlayer, self.className, "m3Killed") == "1" then
			self:finishM3Kill(pPlayer)
		end
		if not self:playerHasItem(pPlayer, self.ITEM_CARGO) then
			CreatureObject(pPlayer):sendSystemMessage("The cargo crate is not in your inventory.")
			return
		end
		self:destroyNamedItem(pPlayer, self.ITEM_CARGO)
		self:setState(pPlayer, self.STATE_M3_DONE)
	end
	self:payout(pPlayer, "m3PaidOut", 25000, 200)
	self:sendHome(pPlayer, "m3GoKaelen", self.HUB_X, self.HUB_Y, "Overseer Kaelen", "Take the confirmation back to Overseer Kaelen.")
end

function ThemeParkCrimsonDawn:m4WitnessesLeft(pPlayer)
	local pid = tostring(SceneObject(pPlayer):getObjectID())
	local tracked = false
	local left = 0
	for i = 1, 2 do
		local oid = readStringData("cdtp:" .. pid .. ":m4w" .. i)
		if oid ~= nil and oid ~= "" then
			tracked = true
			if self:isAlive(oid) then
				left = left + 1
			end
		end
	end
	if tracked then
		writeScreenPlayData(pPlayer, self.className, "m4Witnesses", tostring(left))
		return left
	end
	return tonumber(readScreenPlayData(pPlayer, self.className, "m4Witnesses")) or 0
end

function ThemeParkCrimsonDawn:auditorHandled(pPlayer)
	if readScreenPlayData(pPlayer, self.className, "m4Killed") == "1" then
		return true
	end
	if self:playerHasItem(pPlayer, self.ITEM_DRIVE) then
		return true
	end
	return self:mobPresence(readScreenPlayData(pPlayer, self.className, "m4AuditorOid")) == "dead"
end

function ThemeParkCrimsonDawn:tryFinishM4(pPlayer)
	if pPlayer == nil or not self:hasState(pPlayer, self.STATE_M4) or self:hasState(pPlayer, self.STATE_M4_DONE) then
		return false
	end
	if not self:auditorHandled(pPlayer) then
		return false
	end
	writeScreenPlayData(pPlayer, self.className, "m4Killed", "1")
	if not self:playerHasItem(pPlayer, self.ITEM_DRIVE) then
		self:giveNamedItem(pPlayer, self.DRIVE_TEMPLATE, self.ITEM_DRIVE)
	end
	self:completeM4(pPlayer)
	return self:hasState(pPlayer, self.STATE_M4_DONE)
end

function ThemeParkCrimsonDawn:notifyM4Loot(pMob, pLooter)
	if pMob == nil or pLooter == nil or not SceneObject(pLooter):isPlayerCreature() then
		return 0
	end
	if not self:ownsMob(pLooter, pMob) then
		return 0
	end
	writeScreenPlayData(pLooter, self.className, "m4Killed", "1")
	if not self:playerHasItem(pLooter, self.ITEM_DRIVE) then
		self:giveNamedItem(pLooter, self.DRIVE_TEMPLATE, self.ITEM_DRIVE)
	end
	self:tryFinishM4(pLooter)
	return 1
end

function ThemeParkCrimsonDawn:spawnM4Targets(pPlayer)
	local site = self.sites.m4
	local pid = tostring(SceneObject(pPlayer):getObjectID())
	local pAuditor = self:spawnOwned(pPlayer, "cd_auditor", site.x, site.y, "m4primary")
	if pAuditor ~= nil then
		writeScreenPlayData(pPlayer, self.className, "m4AuditorOid", tostring(SceneObject(pAuditor):getObjectID()))
		createObserver(LOOTCREATURE, self.className, "notifyM4Loot", pAuditor)
	end
	local witnesses = 0
	local pFirst = self:spawnOwned(pPlayer, "cd_spaceport_witness", site.x + 4, site.y, "m4witness")
	if pFirst ~= nil then
		witnesses = witnesses + 1
		writeStringData("cdtp:" .. pid .. ":m4w1", tostring(SceneObject(pFirst):getObjectID()))
	end
	local pSecond = self:spawnOwned(pPlayer, "cd_spaceport_witness", site.x - 4, site.y + 2, "m4witness")
	if pSecond ~= nil then
		witnesses = witnesses + 1
		writeStringData("cdtp:" .. pid .. ":m4w2", tostring(SceneObject(pSecond):getObjectID()))
	end
	writeScreenPlayData(pPlayer, self.className, "m4Witnesses", tostring(witnesses))
	return pAuditor
end

function ThemeParkCrimsonDawn:acceptM4(pPlayer)
	if self:hasState(pPlayer, self.STATE_M4) then
		return
	end
	self:setState(pPlayer, self.STATE_M4)
	local site = self.sites.m4
	writeScreenPlayData(pPlayer, self.className, "m4Killed", "0")
	writeScreenPlayData(pPlayer, self.className, "m4ReturnSet", "0")
	writeScreenPlayData(pPlayer, self.className, "m4WitnessWarned", "")
	self:setWaypoint(pPlayer, site.x, site.y, site.name)
	self:spawnM4Targets(pPlayer)
end

function ThemeParkCrimsonDawn:readyForM4Turnin(pPlayer)
	return self:auditorHandled(pPlayer)
end

function ThemeParkCrimsonDawn:completeM4(pPlayer)
	if pPlayer == nil or self:hasState(pPlayer, self.STATE_M4_DONE) then
		return
	end
	if not self:hasState(pPlayer, self.STATE_M4) or not self:auditorHandled(pPlayer) then
		CreatureObject(pPlayer):sendSystemMessage("The auditor is still out there. Bring me the data-drive.")
		return
	end
	writeScreenPlayData(pPlayer, self.className, "m4Killed", "1")
	if self:playerHasItem(pPlayer, self.ITEM_DRIVE) then
		self:destroyNamedItem(pPlayer, self.ITEM_DRIVE)
	end
	self:setState(pPlayer, self.STATE_M4_DONE)
	self:payout(pPlayer, "m4PaidOut", 30000, 250)
	self:setWaypoint(pPlayer, self.HUB_X, self.HUB_Y, "Overseer Kaelen")
	CreatureObject(pPlayer):sendSystemMessage("The auditor is finished. Return to Overseer Kaelen for the warehouse contract.")
end

function ThemeParkCrimsonDawn:recoverM4(pPlayer)
	if pPlayer == nil or not self:hasState(pPlayer, self.STATE_M4) or self:hasState(pPlayer, self.STATE_M4_DONE) then
		return
	end
	if self:auditorHandled(pPlayer) then
		self:completeM4(pPlayer)
		return
	end
	if self:mobPresence(readScreenPlayData(pPlayer, self.className, "m4AuditorOid")) == "alive" then
		return
	end
	local site = self.sites.m4
	self:setWaypoint(pPlayer, site.x, site.y, site.name)
	self:spawnM4Targets(pPlayer)
	CreatureObject(pPlayer):sendSystemMessage("The auditor is marked again at " .. site.x .. ", " .. site.y .. ".")
end

function ThemeParkCrimsonDawn:notifyEnteredM4(pArea, pPlayer)
	if pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature() then
		return 0
	end
	self:recoverM4(pPlayer)
	return 0
end

function ThemeParkCrimsonDawn:acceptM5(pPlayer)
	if self:hasState(pPlayer, self.STATE_M5) then
		return
	end
	self:setState(pPlayer, self.STATE_M5)
	local site = self.sites.m5
	self:setWaypoint(pPlayer, site.x, site.y, site.name)
	local pMob = self:spawnOwned(pPlayer, "cd_traitor_lieutenant", site.x, site.y, "m5primary")
	if pMob ~= nil then
		AiAgent(pMob):addObjectFlag(AI_STATIC)
		writeScreenPlayData(pPlayer, self.className, "m5Oid", tostring(SceneObject(pMob):getObjectID()))
		createObserver(LOOTCREATURE, self.className, "notifyM5Loot", pMob)
	end
	self:spawnOwned(pPlayer, "cd_rogue_guard", site.x + 6, site.y, "m5extra")
	self:spawnOwned(pPlayer, "cd_rogue_guard", site.x - 6, site.y, "m5extra")
end

function ThemeParkCrimsonDawn:acceptM6(pPlayer)
	if self:hasState(pPlayer, self.STATE_M6) then
		return
	end
	self:setState(pPlayer, self.STATE_M6)
	local site = self.sites.m6
	self:setWaypoint(pPlayer, site.x, site.y, site.name)
	CreatureObject(pPlayer):sendSystemMessage("The rogue cell enclave is marked. Kill the leader, then disarm the payload terminal.")
end

function ThemeParkCrimsonDawn:grantCompletion(pPlayer)
	if not self:hasState(pPlayer, self.STATE_M6_DISARM) and not self:isComplete(pPlayer) then
		return
	end

	local firstTime = not self:isComplete(pPlayer)
	if firstTime then
		self:setState(pPlayer, self.STATE_COMPLETE)
		writeScreenPlayData(pPlayer, self.className, "complete", "1")
		writeScreenPlayData(pPlayer, "ShadowsOfTheSyndicate", "complete", "1")
		self:payout(pPlayer, "finalPaidOut", 75000, 500)
	end

	if not self:playerHasItem(pPlayer, "Crimson Dawn Swoop Deed")
		and readScreenPlayData(pPlayer, self.className, "swoopDeedGranted") ~= "1" then
		if self:giveNamedItem(pPlayer, self.SWOOP_DEED, "Crimson Dawn Swoop Deed") then
			writeScreenPlayData(pPlayer, self.className, "swoopDeedGranted", "1")
			CreatureObject(pPlayer):sendSystemMessage("You receive a Crimson Dawn Swoop deed.")
		end
	end

	if not self:playerHasItem(pPlayer, "Crimson Dawn Holographic Terminal")
		and readScreenPlayData(pPlayer, self.className, "holoGranted") ~= "1" then
		if self:giveNamedItem(pPlayer, self.HOLO_TEMPLATE, "Crimson Dawn Holographic Terminal") then
			writeScreenPlayData(pPlayer, self.className, "holoGranted", "1")
		end
	end

	if firstTime then
		CreatureObject(pPlayer):sendSystemMessage("Black-market vendor access is now permanent. Welcome to the core, operative.")
	end
end

function ThemeParkCrimsonDawn:vendorStockKey(id)
	return "CrimsonDawnVendor:stock:" .. id
end

function ThemeParkCrimsonDawn:vendorSoldOutKey(id)
	return "CrimsonDawnVendor:soldOut:" .. id
end

function ThemeParkCrimsonDawn:vendorRotationKey(rotationId)
	return "CrimsonDawnVendor:rotation:" .. rotationId
end

function ThemeParkCrimsonDawn:vendorHasRotation(row)
	return row ~= nil and row.rotationId ~= nil
end

function ThemeParkCrimsonDawn:vendorRotationInfo(row)
	if not self:vendorHasRotation(row) then
		return nil
	end

	local available = self.VENDOR_RARE_AVAILABLE_SECONDS
	local hidden = self.VENDOR_RARE_HIDDEN_SECONDS
	local cycle = available + hidden
	local key = self:vendorRotationKey(row.rotationId)
	local startAt = tonumber(getQuestStatus(key))
	local now = os.time()

	if startAt == nil or startAt <= 0 then
		setQuestStatus(key, tostring(now))
		return { available = true, remain = available }
	end

	local elapsed = now - startAt
	if elapsed < 0 then
		setQuestStatus(key, tostring(now))
		return { available = true, remain = available }
	end

	local phase = elapsed % cycle
	if phase < available then
		return { available = true, remain = available - phase }
	end

	return { available = false, remain = cycle - phase }
end

function ThemeParkCrimsonDawn:vendorIsListed(row)
	if row == nil then
		return false
	end
	if not self:vendorHasRotation(row) then
		return true
	end
	local info = self:vendorRotationInfo(row)
	return info ~= nil and info.available == true
end

function ThemeParkCrimsonDawn:vendorStockRemaining(row)
	if row == nil or row.id == nil then
		return nil
	end

	if self:vendorHasRotation(row) then
		local info = self:vendorRotationInfo(row)
		if info == nil or not info.available then
			return 0
		end
		if row.stock == nil then
			return nil
		end
	elseif row.stock == nil then
		return nil
	end

	local key = self:vendorStockKey(row.id)
	local raw = getQuestStatus(key)
	local left

	if raw == nil then
		left = row.stock
		setQuestStatus(key, tostring(left))
		return left
	end

	left = tonumber(raw) or 0
	if left > 0 then
		return left
	end

	-- Rotation rows do not use the 14-day sold-out restock path.
	if self:vendorHasRotation(row) then
		return 0
	end

	local soldKey = self:vendorSoldOutKey(row.id)
	local soldAt = tonumber(getQuestStatus(soldKey)) or 0
	local now = os.time()

	if soldAt <= 0 then
		setQuestStatus(soldKey, tostring(now))
		return 0
	end

	if now >= soldAt + self.VENDOR_RESTOCK_SECONDS then
		left = row.stock
		setQuestStatus(key, tostring(left))
		removeQuestStatus(soldKey)
		return left
	end

	return 0
end

function ThemeParkCrimsonDawn:vendorConsumeStock(row, left)
	local nextLeft = left - 1
	if nextLeft < 0 then
		nextLeft = 0
	end
	setQuestStatus(self:vendorStockKey(row.id), tostring(nextLeft))
	if nextLeft <= 0 then
		setQuestStatus(self:vendorSoldOutKey(row.id), tostring(os.time()))
	end
end

function ThemeParkCrimsonDawn:vendorRestoreStock(row)
	if row == nil or row.stock == nil or row.id == nil then
		return
	end
	local key = self:vendorStockKey(row.id)
	local left = (tonumber(getQuestStatus(key)) or 0) + 1
	if left > row.stock then
		left = row.stock
	end
	setQuestStatus(key, tostring(left))
	if left > 0 then
		removeQuestStatus(self:vendorSoldOutKey(row.id))
	end
end

function ThemeParkCrimsonDawn:vendorRestockDelay(row)
	local soldAt = tonumber(getQuestStatus(self:vendorSoldOutKey(row.id))) or 0
	local remain = self.VENDOR_RESTOCK_SECONDS
	if soldAt > 0 then
		remain = (soldAt + self.VENDOR_RESTOCK_SECONDS) - os.time()
	end
	if remain < 0 then
		remain = 0
	end

	local days = math.floor(remain / 86400)
	local hours = math.floor((remain % 86400) / 3600)
	local minutes = math.floor((remain % 3600) / 60)
	if days > 0 then
		return days .. "d " .. hours .. "h"
	end
	if hours > 0 then
		return hours .. "h " .. minutes .. "m"
	end
	if minutes > 0 then
		return minutes .. "m"
	end
	return "a few minutes"
end

function ThemeParkCrimsonDawn:vendorRestockLabel(row)
	return "sold out, restocks in " .. self:vendorRestockDelay(row)
end

function ThemeParkCrimsonDawn:vendorFormatDuration(seconds)
	if seconds == nil or seconds < 0 then
		seconds = 0
	end
	local days = math.floor(seconds / 86400)
	local hours = math.floor((seconds % 86400) / 3600)
	local minutes = math.floor((seconds % 3600) / 60)
	if days > 0 then
		return days .. "d " .. hours .. "h"
	end
	if hours > 0 then
		return hours .. "h " .. minutes .. "m"
	end
	if minutes > 0 then
		return minutes .. "m"
	end
	return "a few minutes"
end

function ThemeParkCrimsonDawn:vendorRowLabel(row, left)
	local label = row.name
	if row.stack ~= nil and row.stack > 1 then
		label = label .. " x" .. row.stack
	end
	if row.quality ~= nil then
		label = label .. ", " .. row.quality
	end
	label = label .. " (" .. row.price .. ")"
	if self:vendorHasRotation(row) then
		local info = self:vendorRotationInfo(row)
		if info ~= nil and info.available then
			label = label .. " [leaves in " .. self:vendorFormatDuration(info.remain) .. "]"
		end
	elseif left ~= nil then
		if left > 0 then
			label = label .. " [" .. left .. " left]"
		else
			label = label .. " [" .. self:vendorRestockLabel(row) .. "]"
		end
	end
	return label
end

function ThemeParkCrimsonDawn:vendorGiveItem(pPlayer, row)
	local pInv = CreatureObject(pPlayer):getSlottedObject("inventory")
	if pInv == nil or SceneObject(pInv):isContainerFullRecursive() then
		return false
	end

	if row.lootTemplate ~= nil then
		local lootId = createLoot(pInv, row.lootTemplate, row.lootLevel or 0, true)
		return lootId ~= nil and lootId ~= 0
	end

	local pItem = giveItem(pInv, row.template, -1)
	if pItem == nil then
		return false
	end
	SceneObject(pItem):setCustomObjectName(row.name)
	return true
end

function ThemeParkCrimsonDawn:openVendor(pPlayer, pNpc)
	if not self:isComplete(pPlayer) then
		return
	end
	local sui = SuiListBox.new(self.className, "vendorPurchaseCallback")
	sui.setTitle("Crimson Dawn Black Market")
	sui.setPrompt("Restricted stock. Credits are pulled from cash on hand. Limited components restock two weeks after selling out. Rare pulse crates appear for five days, then vanish for seven.")
	if pNpc ~= nil then
		sui.setTargetNetworkId(SceneObject(pNpc):getObjectID())
	end
	sui.setForceCloseDistance(10)

	-- Map SUI index -> vendorStock index because rotation rows may be hidden.
	writeStringData(SceneObject(pPlayer):getObjectID() .. ":cdVendorMap", "")
	local map = {}
	for i = 1, #self.vendorStock do
		local row = self.vendorStock[i]
		if self:vendorIsListed(row) then
			table.insert(map, i)
			sui.add(self:vendorRowLabel(row, self:vendorStockRemaining(row)), "")
		end
	end
	writeStringData(SceneObject(pPlayer):getObjectID() .. ":cdVendorMap", table.concat(map, ","))
	sui.sendTo(pPlayer)
end

function ThemeParkCrimsonDawn:vendorResolveRow(pPlayer, args)
	local idx = (tonumber(args) or -1) + 1
	local mapRaw = readStringData(SceneObject(pPlayer):getObjectID() .. ":cdVendorMap")
	deleteStringData(SceneObject(pPlayer):getObjectID() .. ":cdVendorMap")

	if mapRaw ~= nil and mapRaw ~= "" then
		local mapIdx = 0
		for token in string.gmatch(mapRaw, "([^,]+)") do
			mapIdx = mapIdx + 1
			if mapIdx == idx then
				return self.vendorStock[tonumber(token)]
			end
		end
		return nil
	end

	return self.vendorStock[idx]
end

function ThemeParkCrimsonDawn:vendorPurchaseCallback(pPlayer, pSui, eventIndex, args)
	if pPlayer == nil then
		return
	end
	if eventIndex == 1 then
		deleteStringData(SceneObject(pPlayer):getObjectID() .. ":cdVendorMap")
		return
	end
	if not self:isComplete(pPlayer) then
		return
	end
	local row = self:vendorResolveRow(pPlayer, args)
	if row == nil then
		return
	end

	if self:vendorHasRotation(row) and not self:vendorIsListed(row) then
		local info = self:vendorRotationInfo(row)
		local delay = "soon"
		if info ~= nil then
			delay = self:vendorFormatDuration(info.remain)
		end
		CreatureObject(pPlayer):sendSystemMessage(row.name .. " is off the black market. It returns in " .. delay .. ".")
		return
	end

	local left = self:vendorStockRemaining(row)
	if left ~= nil and left <= 0 then
		if self:vendorHasRotation(row) then
			CreatureObject(pPlayer):sendSystemMessage(row.name .. " is not available right now.")
		else
			CreatureObject(pPlayer):sendSystemMessage(row.name .. " is sold out. The next shipment is in " .. self:vendorRestockDelay(row) .. ".")
		end
		return
	end
	if row.stock ~= nil then
		left = tonumber(getQuestStatus(self:vendorStockKey(row.id))) or 0
		if left <= 0 then
			CreatureObject(pPlayer):sendSystemMessage(row.name .. " is sold out. The next shipment is in " .. self:vendorRestockDelay(row) .. ".")
			return
		end
	end
	if CreatureObject(pPlayer):getCashCredits() < row.price then
		CreatureObject(pPlayer):sendSystemMessage("You do not have enough credits.")
		return
	end
	local pInv = CreatureObject(pPlayer):getSlottedObject("inventory")
	if pInv == nil or SceneObject(pInv):isContainerFullRecursive() then
		CreatureObject(pPlayer):sendSystemMessage("Your inventory is full.")
		return
	end

	if left ~= nil then
		self:vendorConsumeStock(row, left)
	end
	CreatureObject(pPlayer):subtractCashCredits(row.price)
	if not self:vendorGiveItem(pPlayer, row) then
		CreatureObject(pPlayer):addCashCredits(row.price, true)
		self:vendorRestoreStock(row)
		CreatureObject(pPlayer):sendSystemMessage("The vendor could not hand that over. Your credits were returned.")
		return
	end
	CreatureObject(pPlayer):sendSystemMessage("You purchase " .. row.name .. ".")
end

function ThemeParkCrimsonDawn:cellId(pBuilding, cellNum)
	if pBuilding == nil then
		return 0
	end
	local pCell = BuildingObject(pBuilding):getCell(cellNum)
	if pCell == nil then
		return 0
	end
	return SceneObject(pCell):getObjectID()
end

function ThemeParkCrimsonDawn:markQuestGiver(pMob)
	if pMob == nil then
		return
	end
	pcall(function()
		CreatureObject(pMob):setPvpStatusBitmask(NONE)
		CreatureObject(pMob):setOptionBit(CONVERSABLE)
		CreatureObject(pMob):setOptionBit(INTERESTING)
		CreatureObject(pMob):setOptionBit(INVULNERABLE)
		AiAgent(pMob):addObjectFlag(AI_STATIONARY)
	end)
end

function ThemeParkCrimsonDawn:spawnStatic(template, x, z, y, heading, cell)
	local pMob = spawnMobile(self.PLANET, template, 300, x, z, y, heading, cell)
	if pMob == nil then
		printLuaError("ThemeParkCrimsonDawn: failed to spawn " .. template)
		return nil
	end
	self:markQuestGiver(pMob)
	return pMob
end

function ThemeParkCrimsonDawn:ensureHubMobile(template, x, z, y, heading, cell, key)
	local pOld = getSceneObject(tonumber(readStringData(key)) or 0)
	if pOld ~= nil and SceneObject(pOld):isCreatureObject() and not CreatureObject(pOld):isDead() then
		SceneObject(pOld):teleport(x, z, y, cell or 0)
		self:markQuestGiver(pOld)
		return pOld
	end
	local pMob = self:spawnStatic(template, x, z, y, heading, cell)
	if pMob ~= nil then
		writeStringData(key, tostring(SceneObject(pMob):getObjectID()))
	end
	return pMob
end

function ThemeParkCrimsonDawn:hubGround(x, y, pBuilding)
	local z = self:floorZ(x, y)
	if pBuilding ~= nil then
		local bz = SceneObject(pBuilding):getPositionZ()
		if bz ~= nil and bz == bz and (z == nil or math.abs(z - bz) > 6) then
			return bz
		end
	end
	if z == nil or z ~= z then
		return 12
	end
	return z
end

function ThemeParkCrimsonDawn:spawnHub()
	local buildingId = tonumber(readStringData("lokCrimsonDawnBaseBuildingOID")) or 0
	local pBuilding = getSceneObject(buildingId)
	local missing = false

	-- Cell 1 only has two proven floor points, used by the bunker guards:
	-- (0.20, 5.98) and (-0.49, 6.25). Stay inside that patch.
	local c1 = self:cellId(pBuilding, 1)
	if c1 == 0 then
		missing = true
	else
		if self:ensureHubMobile("syndicate_overseer_kaelen", 0.05, 0.25, 6.08, 0, c1, "cdtp:kaelenOid") == nil then
			missing = true
		end
		if self:ensureHubMobile("cd_black_market_vendor", -0.25, 0.25, 6.12, 0, c1, "cdtp:vendorOid") == nil then
			missing = true
		end
	end

	local x, y = self.HUB_X, self.HUB_Y
	local zEast = self:hubGround(x + 4, y + 20, pBuilding)
	local zWest = self:hubGround(x - 4, y + 20, pBuilding)
	if self:ensureHubMobile("crimson_dawn_quest_enforcer", x + 4, zEast, y + 20, 180, 0, "cdtp:enforcerOid") == nil then
		missing = true
	end
	if self:ensureHubMobile("syndicate_logistics_officer", x - 4, zWest, y + 20, 180, 0, "cdtp:logisticsOid") == nil then
		missing = true
	end

	if missing then
		local tries = tonumber(readData("cdtp:hubTries")) or 0
		if tries < 20 then
			writeData("cdtp:hubTries", tries + 1)
			createEvent(10000, self.className, "spawnHub", nil, "")
		else
			printLuaError("ThemeParkCrimsonDawn: hub quest givers did not all spawn")
		end
		return
	end
	writeData("cdtp:hubSpawned", 1)
	printLuaError("ThemeParkCrimsonDawn: hub quest givers are up")
end

function ThemeParkCrimsonDawn:spawnMissionProps()
	if readData("cdtp:propsSpawned") == 1 then
		return
	end
	local site = self.sites.m1
	local z = self:floorZ(site.x + 2, site.y + 2)
	local pTerm = spawnSceneObject(self.PLANET, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", site.x + 2, z, site.y + 2, 0, 0)
	if pTerm ~= nil then
		SceneObject(pTerm):setCustomObjectName("Cantina Slicing Terminal")
	end
	self:spawnStepArea("m1", site.x, site.y)
	local m2 = self.sites.m2
	self:spawnStepArea("m2", m2.x, m2.y)
	local m3 = self.sites.m3
	self:spawnStepArea("m3", m3.x, m3.y)
	local m4 = self.sites.m4
	self:spawnStepArea("m4", m4.x, m4.y)
	local m5 = self.sites.m5
	self:spawnStepArea("m5", m5.x, m5.y)
	writeData("cdtp:propsSpawned", 1)
end

function ThemeParkCrimsonDawn:spawnStepArea(step, x, y)
	local pArea = spawnActiveArea(self.PLANET, "object/active_area.iff", x, self:floorZ(x, y), y, 80, 0)
	if pArea == nil then
		return
	end
	writeStringData("cdtp:area:" .. SceneObject(pArea):getObjectID(), step)
	createObserver(ENTEREDAREA, self.className, "notifyEnteredStep", pArea)
end

function ThemeParkCrimsonDawn:respawnStored(pPlayer, key, spawnFn, message)
	local oid = readScreenPlayData(pPlayer, self.className, key)
	if oid == nil or oid == "" or self:mobPresence(oid) ~= "gone" then
		return false
	end
	if readScreenPlayData(pPlayer, self.className, key .. "Respawned") == "1" then
		return false
	end
	writeScreenPlayData(pPlayer, self.className, key .. "Respawned", "1")
	spawnFn(self, pPlayer)
	CreatureObject(pPlayer):sendSystemMessage(message)
	return true
end

function ThemeParkCrimsonDawn:notifyEnteredStep(pArea, pPlayer)
	if pArea == nil or pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature() then
		return 0
	end
	local step = readStringData("cdtp:area:" .. SceneObject(pArea):getObjectID())
	if step == "m1" then
		if self:hasState(pPlayer, self.STATE_M1) and not self:hasState(pPlayer, self.STATE_M1_DONE) then
			if self:mobPresence(readScreenPlayData(pPlayer, self.className, "m1Oid")) == "dead" or readScreenPlayData(pPlayer, self.className, "m1Killed") == "1" then
				self:finishM1Kill(pPlayer)
			else
				self:respawnStored(pPlayer, "m1Oid", self.spawnM1Targets, "The slicer is back at the terminal.")
			end
		end
	elseif step == "m2" then
		if self:hasState(pPlayer, self.STATE_M2) and not self:hasState(pPlayer, self.STATE_M2_DONE) then
			if self:mobPresence(readScreenPlayData(pPlayer, self.className, "m2Oid")) == "dead" then
				self:finishM2(pPlayer)
			else
				self:respawnStored(pPlayer, "m2Oid", function(quest, player)
					local site = quest.sites.m2
					local pMerchant = quest:spawnOwned(player, "cd_extortion_merchant", site.x, site.y, "m2merchant")
					if pMerchant ~= nil then
						AiAgent(pMerchant):addObjectFlag(AI_STATIC)
						writeScreenPlayData(player, quest.className, "m2Oid", tostring(SceneObject(pMerchant):getObjectID()))
					end
				end, "The merchant is back at the port.")
			end
		end
	elseif step == "m3" then
		if self:hasState(pPlayer, self.STATE_M3) and not self:hasState(pPlayer, self.STATE_M3_DONE) then
			if self:mobPresence(readScreenPlayData(pPlayer, self.className, "m3Oid")) == "dead" or readScreenPlayData(pPlayer, self.className, "m3Killed") == "1" then
				self:finishM3Kill(pPlayer)
			else
				self:respawnStored(pPlayer, "m3Oid", self.spawnM3Targets, "The hijack crew is back on the crate.")
			end
		end
	elseif step == "m4" then
		self:notifyEnteredM4(pArea, pPlayer)
	elseif step == "m5" then
		if self:hasState(pPlayer, self.STATE_M5) and not self:hasState(pPlayer, self.STATE_M5_DONE) then
			if self:mobPresence(readScreenPlayData(pPlayer, self.className, "m5Oid")) == "dead" then
				self:finishM5(pPlayer)
			else
				self:respawnStored(pPlayer, "m5Oid", function(quest, player)
					local site = quest.sites.m5
					local pMob = quest:spawnOwned(player, "cd_traitor_lieutenant", site.x, site.y, "m5primary")
					if pMob ~= nil then
						AiAgent(pMob):addObjectFlag(AI_STATIC)
						writeScreenPlayData(player, quest.className, "m5Oid", tostring(SceneObject(pMob):getObjectID()))
						createObserver(LOOTCREATURE, quest.className, "notifyM5Loot", pMob)
					end
				end, "The lieutenant is back at the warehouse.")
			end
		end
	end
	return 0
end

function ThemeParkCrimsonDawn:sampleHeight(x, y)
	local z = getWorldFloor(x, y, self.PLANET)
	if z == nil or z ~= z then
		return nil
	end
	return z
end

-- Pick the densest 4m height band, preferring the higher mesa over a canyon sample.
function ThemeParkCrimsonDawn:resolveRogueZ()
	local x, y = self.ROGUE_X, self.ROGUE_Y
	local offsets = {
		{0, 0},
		{8, 0}, {-8, 0}, {0, 8}, {0, -8},
		{12, 8}, {12, -8}, {-12, 8}, {-12, -8},
		{16, 0}, {-16, 0}, {0, 16}, {0, -16},
	}
	local heights = {}
	for i = 1, #offsets do
		local z = self:sampleHeight(x + offsets[i][1], y + offsets[i][2])
		if z ~= nil then
			table.insert(heights, z)
		end
	end
	if #heights == 0 then
		return 12
	end
	table.sort(heights)
	local bestStart, bestCount = 1, 1
	for i = 1, #heights do
		local j = i
		while j <= #heights and heights[j] - heights[i] <= 4 do
			j = j + 1
		end
		local count = j - i
		if count > bestCount or (count == bestCount and heights[i] > heights[bestStart]) then
			bestStart = i
			bestCount = count
		end
	end
	return heights[bestStart + math.floor((bestCount - 1) / 2)]
end

function ThemeParkCrimsonDawn:destroyRoguePad()
	local key = self.rogueBuildingKey .. ":pad"
	local oldId = tonumber(readStringData(key))
	if oldId ~= nil and oldId ~= 0 then
		local pOld = getSceneObject(oldId)
		if pOld ~= nil then
			SceneObject(pOld):destroyObjectFromWorld()
			SceneObject(pOld):destroyObjectFromDatabase()
		end
		deleteStringData(key)
	end
end

function ThemeParkCrimsonDawn:ensureRoguePad(z)
	self:destroyRoguePad()
	local pTheater = spawnTheaterObject(self.PLANET, self.ROGUE_X, z, self.ROGUE_Y, true)
	if pTheater == nil then
		printLuaError("ThemeParkCrimsonDawn: failed to level the rogue cell pad")
		return
	end
	writeStringData(self.rogueBuildingKey .. ":pad", tostring(SceneObject(pTheater):getObjectID()))
end

function ThemeParkCrimsonDawn:spawnRogueBunker()
	local versionKey = self.rogueBuildingKey .. ":placementVersion"
	local placedVersion = tonumber(readStringData(versionKey)) or 0
	local existingID = tonumber(readStringData(self.rogueBuildingKey)) or 0
	local pExisting = nil
	if existingID ~= 0 then
		pExisting = getSceneObject(existingID)
	end
	if pExisting ~= nil and placedVersion == self.roguePlacementVersion then
		self:spawnRogueInterior(pExisting)
		return
	end
	if pExisting ~= nil then
		SceneObject(pExisting):destroyObjectFromWorld()
		SceneObject(pExisting):destroyObjectFromDatabase()
		deleteStringData(self.rogueBuildingKey)
	end
	deleteData("cdtp:rogueSpawned")
	deleteStringData("cdtp:leaderOid")
	deleteStringData("cdtp:payloadOid")

	self:destroyRoguePad()
	local x, y = self.ROGUE_X, self.ROGUE_Y
	local z = self:resolveRogueZ()
	self:ensureRoguePad(z)
	local pBuilding = spawnSceneObject(self.PLANET, self.BUNKER_TEMPLATE, x, z, y, 0, 1, 0, 0, 0)
	if pBuilding == nil then
		printLuaError("ThemeParkCrimsonDawn: failed to spawn rogue cell bunker")
		return
	end
	writeStringData(self.rogueBuildingKey, tostring(SceneObject(pBuilding):getObjectID()))
	writeStringData(versionKey, tostring(self.roguePlacementVersion))
	self:spawnRogueInterior(pBuilding)
end

function ThemeParkCrimsonDawn:spawnRogueInterior(pBuilding)
	if readData("cdtp:rogueSpawned") == 1 then
		return
	end
	local x, y = self.ROGUE_X, self.ROGUE_Y
	spawnMobile(self.PLANET, "cd_rogue_guard", 180, x + 8, self:floorZ(x + 8, y + 10), y + 10, 180, 0)
	spawnMobile(self.PLANET, "cd_rogue_guard", 180, x - 8, self:floorZ(x - 8, y + 10), y + 10, 180, 0)

	local c4 = self:cellId(pBuilding, 4)
	if c4 ~= 0 then
		spawnMobile(self.PLANET, "cd_rogue_guard", 180, 4.81, -6.75, 5.41, 0, c4)
		spawnMobile(self.PLANET, "cd_rogue_guard", 180, 3.45, -6.75, 4.35, 0, c4)
	end

	local c7 = self:cellId(pBuilding, 7)
	if c7 ~= 0 then
		spawnMobile(self.PLANET, "cd_rogue_guard", 180, -5.37, -13.75, 0.46, 0, c7)
		local pTerm = spawnSceneObject(self.PLANET, "object/tangible/furniture/all/frn_all_data_terminal_free_s1.iff", 0.2, -13.75, 3.2, c7, 0)
		if pTerm ~= nil then
			SceneObject(pTerm):setCustomObjectName("Rogue Cell Payload Terminal")
			SceneObject(pTerm):setObjectMenuComponent("CrimsonDawnPayloadMenuComponent")
			writeStringData("cdtp:payloadOid", tostring(SceneObject(pTerm):getObjectID()))
		end
	end

	self:respawnLeader()
	writeData("cdtp:rogueSpawned", 1)
end

function ThemeParkCrimsonDawn:respawnLeader()
	if self:isAlive(readStringData("cdtp:leaderOid")) then
		return
	end
	local buildingId = tonumber(readStringData(self.rogueBuildingKey)) or 0
	local pBuilding = getSceneObject(buildingId)
	local c10 = self:cellId(pBuilding, 10)
	if c10 == 0 then
		return
	end
	local pBoss = spawnMobile(self.PLANET, "cd_rogue_cell_leader", 0, 19.4, -11.4, -21.1, 0, c10)
	if pBoss == nil then
		return
	end
	AiAgent(pBoss):addObjectFlag(AI_STATIONARY)
	writeStringData("cdtp:leaderOid", tostring(SceneObject(pBoss):getObjectID()))
	createObserver(OBJECTDESTRUCTION, self.className, "notifyBossDead", pBoss)
end

function ThemeParkCrimsonDawn:notifyBossDead(pBoss, pKiller)
	local function credit(pPlayer, checkRange)
		if pPlayer == nil or not SceneObject(pPlayer):isPlayerCreature() then
			return
		end
		if not self:hasState(pPlayer, self.STATE_M6) or self:hasState(pPlayer, self.STATE_M6_BOSS) then
			return
		end
		if checkRange and pBoss ~= nil and not SceneObject(pPlayer):isInRangeWithObject(pBoss, 120) then
			return
		end
		self:setState(pPlayer, self.STATE_M6_BOSS)
		self:setWaypoint(pPlayer, self.ROGUE_X, self.ROGUE_Y, "Payload Terminal")
		CreatureObject(pPlayer):sendSystemMessage("The cell leader is down. The waypoint now marks the payload terminal inside the enclave.")
	end

	if pBoss ~= nil and SceneObject(pBoss):isCreatureObject() then
		local ok, dealers = pcall(function()
			return CreatureObject(pBoss):getDamageDealerList()
		end)
		if ok and dealers ~= nil then
			for i = 1, #dealers do
				credit(dealers[i], true)
			end
		end
	end
	credit(self:resolvePlayer(pKiller, 0), false)
	createEvent(300000, self.className, "respawnLeader", nil, "")
	return 1
end

function ThemeParkCrimsonDawn:disarmPayload(pPlayer)
	if pPlayer == nil then
		return
	end
	if self:hasState(pPlayer, self.STATE_M6_DISARM) or self:isComplete(pPlayer) then
		self:setWaypoint(pPlayer, self.HUB_X, self.HUB_Y, "Overseer Kaelen")
		CreatureObject(pPlayer):sendSystemMessage("The vault is already sealed. Report to Overseer Kaelen.")
		return
	end
	if not self:hasState(pPlayer, self.STATE_M6) or not self:hasState(pPlayer, self.STATE_M6_BOSS) then
		CreatureObject(pPlayer):sendSystemMessage("The payload is locked to the cell leader's biometrics.")
		return
	end
	self:setState(pPlayer, self.STATE_M6_DISARM)
	self:setWaypoint(pPlayer, self.HUB_X, self.HUB_Y, "Overseer Kaelen")
	CreatureObject(pPlayer):sendSystemMessage("Payload disarmed. Vault locked.")
	CreatureObject(pPlayer):sendSystemMessage("Overseer Kaelen (Hololink): Cleanly executed. The cell has been purged, and the inner circle has logged your success. Your faction clearance is now permanent. Welcome to the core, operative.")
end

CrimsonDawnPayloadMenuComponent = {}

function CrimsonDawnPayloadMenuComponent:fillObjectMenuResponse(pSceneObject, pMenuResponse, pPlayer)
	local menuResponse = LuaObjectMenuResponse(pMenuResponse)
	menuResponse:addRadialMenuItem(20, 3, "Disarm Payload and Lock Vault")
end

function CrimsonDawnPayloadMenuComponent:handleObjectMenuSelect(pSceneObject, pPlayer, selectedID)
	if pPlayer == nil or selectedID ~= 20 then
		return 0
	end
	if ThemeParkCrimsonDawn ~= nil then
		ThemeParkCrimsonDawn:disarmPayload(pPlayer)
	end
	return 0
end

CrimsonDawnHoloTerminalMenuComponent = {}

function CrimsonDawnHoloTerminalMenuComponent:fillObjectMenuResponse(pSceneObject, pMenuResponse, pPlayer)
	local menuResponse = LuaObjectMenuResponse(pMenuResponse)
	menuResponse:addRadialMenuItem(20, 3, "Read Syndicate Feed")
end

function CrimsonDawnHoloTerminalMenuComponent:handleObjectMenuSelect(pSceneObject, pPlayer, selectedID)
	if pPlayer == nil or selectedID ~= 20 then
		return 0
	end
	local feeds = {
		"Syndicate feed: CorSec intercept on the Lok relay is dark.",
		"Syndicate feed: protection contracts in the spaceport quarter are current.",
		"Syndicate feed: badlands convoy lane is clear. Armor plating accounted for.",
		"Syndicate feed: rogue cell vault sealed. Inner circle clearance permanent.",
	}
	local line = feeds[math.random(1, #feeds)]
	CreatureObject(pPlayer):sendSystemMessage(line)
	return 0
end
