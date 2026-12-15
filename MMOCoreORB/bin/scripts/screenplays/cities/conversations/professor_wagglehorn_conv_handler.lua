-- Professor Wagglehorn � offers a Yavin 4 waypoint; each new chat starts at ask_favor (no "active quest" branch).

ProfessorWagglehornConvHandler = conv_handler:new {}

local SCREENPLAY = "ProfessorWagglehorn"

-- Script-spawned Second Temple of Exar Kun (see screenplays/static_spawns/yavin4_static_spawns.lua)
local YAVIN_X = 4628.81
local YAVIN_Z = 103.794
local YAVIN_Y = 5388.08

local function clearStoredWaypoint(pPlayer)
	local pGhost = CreatureObject(pPlayer):getPlayerObject()
	if pGhost == nil then
		return
	end
	local wpId = tonumber(readScreenPlayData(pPlayer, SCREENPLAY, "waypointId"))
	if wpId ~= nil and wpId ~= 0 then
		PlayerObject(pGhost):removeWaypoint(wpId, true)
	end
	writeScreenPlayData(pPlayer, SCREENPLAY, "waypointId", "0")
end

local function addCultWaypoint(pPlayer)
	local pGhost = CreatureObject(pPlayer):getPlayerObject()
	if pGhost == nil then
		return
	end
	clearStoredWaypoint(pPlayer)
	local wpId = PlayerObject(pGhost):addWaypoint("yavin4", "Cult of Exar Kun", "Professor Wagglehorn's researchers were last directed here.", YAVIN_X, YAVIN_Z, YAVIN_Y, WAYPOINT_YELLOW, true, true, 0)
	if wpId ~= nil and wpId ~= 0 then
		writeScreenPlayData(pPlayer, SCREENPLAY, "waypointId", tostring(wpId))
	end
	CreatureObject(pPlayer):sendSystemMessage("A new waypoint has been added to your datapad: Cult of Exar Kun (Yavin 4).")
end

function ProfessorWagglehornConvHandler:getInitialScreen(pPlayer, pNpc, pConvTemplate)
	local convoTemplate = LuaConversationTemplate(pConvTemplate)
	return convoTemplate:getScreen("ask_favor")
end

function ProfessorWagglehornConvHandler:runScreenHandlers(pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
	local screen = LuaConversationScreen(pConvScreen)
	local screenID = screen:getScreenID()
	pConvScreen = screen:cloneScreen()

	if pPlayer == nil then
		return pConvScreen
	end

	if screenID == "accept_investigation" then
		addCultWaypoint(pPlayer)
	end

	return pConvScreen
end
