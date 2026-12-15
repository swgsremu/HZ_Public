SpaceStationScreenPlay = ScreenPlay:new {
	numberOfActs = 1,

	screenplayName = "SpaceStationScreenPlay",

	DEBUG_STATION_REPAIR = false,

	REPAIR_COST = 1,
	REPAIR_DELAY = 360 * 1000, -- 6 Minutes in miliseconds

	travelPoints = {
		coronet = {"corellia", -66, 28, -4705},
		kor_vella = {"corellia", -3155, 31, 2880},
		doaba_guerfel = {"corellia", 3349, 308, 5598},
		tyrena = {"corellia", -5001, 21, -2228},
		dantooine_mining = {"dantooine", -640, 3, 2505},
		agro = {"dantooine", 1575, 4, -6420},
		dantooine_imperial = {"dantooine", -4205, 3, -2350},
		abandoned_rebel = {"dantooine", -6792, 46, 5575},
		trade = {"dathomir", 620, 7, 3090},
		science = {"dathomir", -50, 18, -1580},
		research = {"endor", 3200, 24, -3470},
		smuggler = {"endor", -950, 73, 1550},
		nym = {"lok", 480, 9, 5510},
		theed = {"naboo", -4860, 6, 4165},
		kaadara = {"naboo", 5280, -192, 6688},
		keren = {"naboo", 1370, 13, 2750},
		moenia = {"naboo", 4730, 4.2, -4678},
		narmle = {"rori", -5372, 80, -2191},
		restuss = {"rori", 5341, 80, 5735},
		dearic = {"talus", 265, 6, -2950},
		nashal = {"talus", 4452, 2, 5355},
		talus_imperial = {"talus", -2215, 20, 2305},
		bestine = {"tatooine", -1360, 12, -3600},
		eisley = {"tatooine", 3600, 5, -4785},
		espa = {"tatooine", -2835, 5, 2105},
		entha = {"tatooine", 1265, 7, 3065},
		yavin4_mining = {"yavin4", -267, 35, 4896},
		labor = {"yavin4", -6921, 73, -5726},
		yavin4_imperial = {"yavin4", 4054, 37, -6216},
	},

	playerCityLandScreens = {
		spacestation_corellia_land = true,
		spacestation_tatooine_land = true,
		spacestation_naboo_land = true,
		spacestation_rori_land = true,
		spacestation_talus_land = true,
		spacestation_lok_land = true,
		spacestation_dantooine_land = true,
		spacestation_dathomir_land = true,
		spacestation_endor_land_other_selection = true,
		spacestation_yavin4_land = true,
	},
}

function SpaceStationScreenPlay:getGroundPlanetFromPlayer(pPlayer)
	if (pPlayer == nil) then
		return ""
	end

	local zoneName = SceneObject(pPlayer):getZoneName()

	if (string.find(zoneName, "space_") == 1) then
		return string.sub(zoneName, 7)
	end

	return zoneName
end

function SpaceStationScreenPlay:handlePlayerCityLanding(pClonedConvo, pPlayer, screenID)
	if (pClonedConvo == nil or pPlayer == nil or screenID == nil) then
		return
	end

	if (screenID == "player_city_landing") then
		self:promptPlayerCityLanding(pPlayer)
		return
	end

	if (self.playerCityLandScreens[screenID] ~= true) then
		return
	end

	local planet = self:getGroundPlanetFromPlayer(pPlayer)

	if (planet == "" or getPlayerCityTravelPoints == nil) then
		return
	end

	local cities = getPlayerCityTravelPoints(planet)

	if (cities ~= nil and #cities > 0) then
		pClonedConvo:addOption("Player City Shuttleports", "player_city_landing")
	end
end

function SpaceStationScreenPlay:promptPlayerCityLanding(pPlayer)
	if (pPlayer == nil) then
		return
	end

	if (getPlayerCityTravelPoints == nil) then
		CreatureObject(pPlayer):sendSystemMessage("There are no player city landing facilities available on this planet.")
		return
	end

	local planet = self:getGroundPlanetFromPlayer(pPlayer)
	local cities = getPlayerCityTravelPoints(planet)

	if (cities == nil or #cities == 0) then
		CreatureObject(pPlayer):sendSystemMessage("There are no player city landing facilities available on this planet.")
		return
	end

	local sui = SuiListBox.new("SpaceStationScreenPlay", "playerCityLandingCallback")
	sui.setTargetNetworkId(SceneObject(pPlayer):getObjectID())
	sui.setTitle("Player City Landing")
	sui.setPrompt("Select a player city shuttleport to land at.")

	for i = 1, #cities do
		sui.add(cities[i].name, cities[i].name)
	end

	sui.sendTo(pPlayer)
end

function SpaceStationScreenPlay:playerCityLandingCallback(pPlayer, pSui, eventIndex, args)
	local cancelPressed = (eventIndex == 1)

	if (cancelPressed or pPlayer == nil or args == nil or args == "") then
		return
	end

	local pPageData = LuaSuiBox(pSui):getSuiPageData()

	if (pPageData == nil) then
		return
	end

	local suiPageData = LuaSuiPageData(pPageData)
	local cityName = suiPageData:getStoredData(tostring(args))

	if (cityName == nil or cityName == "") then
		return
	end

	CreatureObject(pPlayer):sendSystemMessage("You are cleared for landing at " .. cityName .. ".")
	createEvent(3500, "SpaceStationScreenPlay", "landShip", pPlayer, "playercity:" .. cityName)
end

function SpaceStationScreenPlay:getPlayerCityLandingDestination(pPlayer, cityName)
	if (pPlayer == nil or cityName == nil or cityName == "" or getPlayerCityTravelPoints == nil) then
		return nil
	end

	local planet = self:getGroundPlanetFromPlayer(pPlayer)
	local cities = getPlayerCityTravelPoints(planet)

	if (cities == nil) then
		return nil
	end

	for i = 1, #cities do
		if (cities[i].name == cityName) then
			return {planet, cities[i].x, cities[i].z, cities[i].y}
		end
	end

	return nil
end

function SpaceStationScreenPlay:landShip(pPlayer, destination)
	if (pPlayer == nil or destination == nil) then
		return
	end

	local pShip = SceneObject(pPlayer):getRootParent()

	if (pShip == nil or not SceneObject(pShip):isShipObject()) then
		return
	end

	local destinationInfo = self.travelPoints[destination]

	if (destinationInfo == nil and string.find(destination, "playercity:") == 1) then
		destinationInfo = self:getPlayerCityLandingDestination(pPlayer, string.sub(destination, 12))
	end

	if (destinationInfo == nil) then
		return
	end

	-- Check if zone is disabled
	if (not isZoneEnabled(destinationInfo[1])) then
		CreatureObject(pPlayer):sendSystemMessage("You cannot land on this planet at this time.")
		return
	end

	local ownerID = ShipObject(pShip):getOwnerID()

	-- Player is the pilot of the ship or the owner
	if (CreatureObject(pPlayer):isPilotingShip() or SceneObject(pPlayer):getObjectID() == ownerID) then
		ShipObject(pShip):storeShip(pPlayer, destinationInfo[1], destinationInfo[2], destinationInfo[3], destinationInfo[4])
	else
		-- Players onboard a pob can /comm a nearby station and be transported to the ground
		SceneObject(pPlayer):switchZone(destinationInfo[1], destinationInfo[2], destinationInfo[3], destinationInfo[4], 0)
	end
end

function SpaceStationScreenPlay:hasCreditsForRepair(pPlayer, pShip, repairPercent)
	if (pPlayer == nil or pShip == nil) then
		return false
	end

	-- Calculate cost
	local totalCost = self:getRepairCost(pShip, repairPercent)

	if (totalCost <= 0) then
		return false
	end

	local playerCash = CreatureObject(pPlayer):getCashCredits()

	if (self.DEBUG_STATION_REPAIR) then
		print("hasCreditsForRepair -- Repair Percentage: " .. repairPercent .. " Total repair cost estimate = " .. totalCost .. " Player Cash Balance: " .. playerCash)
	end

	if (playerCash < totalCost) then
		return false
	end

	return true;
end

function SpaceStationScreenPlay:getRepairCost(pShip, repairPercent)
	if (pShip == nil) then
		return 0
	end

	local shipName = SceneObject(pShip):getObjectName()

	-- Get overall total damage to the ship
	local totalDamage = ShipObject(pShip):getTotalShipDamage()

	-- Adjust based on the percent chosen from conversation
	totalDamage = totalDamage * repairPercent

	local totalCost = math.floor(totalDamage * self.REPAIR_COST)

	if (string.find("basic", shipName) or string.find("prototype", shipName)) then
		totalCost = math.floor((repairPercent * 100) * self.REPAIR_COST)
	end

	if (self.DEBUG_STATION_REPAIR) then
		print("getRepairCost -- Total repair cost estimate = " .. totalCost)
	end

	return totalCost
end

function SpaceStationScreenPlay:repairShip(pPlayer, pShip, repairPercent, pSpaceStation, decay)
	if (pPlayer == nil or pShip == nil) then
		return
	end

	-- Calculate cost
	local totalCost = self:getRepairCost(pShip, repairPercent)

	if (totalCost <= 0) then
		return
	end

	local playerCash = CreatureObject(pPlayer):getCashCredits()

	if (self.DEBUG_STATION_REPAIR) then
		print("Repairing Ship -- Total Cost: " .. totalCost .. " Repair Percent: " .. repairPercent .. " Player Cash: " .. playerCash)
	end

	if (playerCash < totalCost) then
		return
	end

	-- Pass all of the information to cpp for ease of lock and trx
	ShipObject(pShip):repairShip(pPlayer, repairPercent, totalCost, decay)

	if (pSpaceStation ~= nil) then
		self:addRepairDelay(pSpaceStation)
	end
end

function SpaceStationScreenPlay:addRepairDelay(pSpaceStation)
	if (pSpaceStation == nil) then
		return
	end

	local stationID = SceneObject(pSpaceStation):getObjectID()
	local timeDelay = getTimestampMilli() + self.REPAIR_DELAY

	deleteData(stationID .. ":SpaceStation:repairDelay:")
	writeData(stationID .. ":SpaceStation:repairDelay:", timeDelay)
end
