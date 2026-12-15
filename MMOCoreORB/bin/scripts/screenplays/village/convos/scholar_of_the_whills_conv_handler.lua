scholarOfTheWhillsConvoHandler = conv_handler:new {}

-- Persisted per character (screenplay data).
local SCREENPLAY_KEY = "ScholarOfTheWhills"
local DATA_HINTS_PURCHASED = "hintsPurchased"
local DATA_LAST_HINT_TIME = "lastHintTime"

-- First hint: 500,000 credits; each further hint doubles the price (500k, 1M, 2M, 4M, …).
local FIRST_HINT_COST = 500000

-- Must wait this long after receiving a hint before another can be purchased.
local HINT_COOLDOWN_SECS = 24 * 60 * 60

local function formatCredits(amount)
	local n = math.floor(amount)
	local neg = n < 0
	if neg then
		n = math.abs(n)
	end
	local s = tostring(n)
	local parts = {}
	while #s > 3 do
		table.insert(parts, 1, string.sub(s, -3))
		s = string.sub(s, 1, -4)
	end
	table.insert(parts, 1, s)
	s = table.concat(parts, ",")
	return neg and ("-" .. s) or s
end

local function getHintsPurchased(pPlayer)
	return tonumber(readScreenPlayData(pPlayer, SCREENPLAY_KEY, DATA_HINTS_PURCHASED)) or 0
end

local function getNextHintCost(pPlayer)
	local prior = getHintsPurchased(pPlayer)
	return math.floor(FIRST_HINT_COST * (2 ^ prior))
end

local function getLastHintTime(pPlayer)
	local s = readScreenPlayData(pPlayer, SCREENPLAY_KEY, DATA_LAST_HINT_TIME)
	if s == nil or s == "" then
		return 0
	end
	return tonumber(s) or 0
end

local function getHintCooldownRemaining(pPlayer)
	local last = getLastHintTime(pPlayer)
	if last <= 0 then
		return 0
	end
	local elapsed = os.difftime(os.time(), last)
	local remain = HINT_COOLDOWN_SECS - elapsed
	return remain > 0 and remain or 0
end

local function formatTimeRemaining(seconds)
	local secs = math.floor(seconds)
	if secs >= 3600 then
		local h = math.floor(secs / 3600)
		local m = math.floor((secs % 3600) / 60)
		if m > 0 then
			return tostring(h)
				.. " hour"
				.. (h ~= 1 and "s" or "")
				.. " and "
				.. tostring(m)
				.. " minute"
				.. (m ~= 1 and "s" or "")
		end
		return tostring(h) .. " hour" .. (h ~= 1 and "s" or "")
	end
	local m = math.max(1, math.floor(secs / 60))
	return tostring(m) .. " minute" .. (m ~= 1 and "s" or "")
end

local function getTotalCreditsOnCharacter(pPlayer)
	return CreatureObject(pPlayer):getCashCredits() + CreatureObject(pPlayer):getBankCredits()
end

-- Deduct amount using cash first, then bank (same order as trainers / relic trader).
local function subtractCreditsCashThenBank(pPlayer, amount)
	local cashCredits = CreatureObject(pPlayer):getCashCredits()
	if amount <= cashCredits then
		CreatureObject(pPlayer):subtractCashCredits(amount)
	else
		local fromBank = amount - cashCredits
		if cashCredits > 0 then
			CreatureObject(pPlayer):subtractCashCredits(cashCredits)
		end
		CreatureObject(pPlayer):subtractBankCredits(fromBank)
	end
end

function scholarOfTheWhillsConvoHandler:getInitialScreen(pPlayer, pNpc, pConvTemplate)
	local convoTemplate = LuaConversationTemplate(pConvTemplate)
	return convoTemplate:getScreen("intro")
end

function scholarOfTheWhillsConvoHandler:runScreenHandlers(pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
	local screen = LuaConversationScreen(pConvScreen)
	local screenID = screen:getScreenID()
	pConvScreen = screen:cloneScreen()
	local clonedConversation = LuaConversationScreen(pConvScreen)

	if screenID == "intro" then
		local hints = JediUnlockRequirements:collectIncompleteRequirementHints(pPlayer)
		if #hints == 0 or (#hints == 1 and (CreatureObject(pPlayer):hasSkill("force_title_jedi_novice") or JediUnlockRequirements:isGlowing(pPlayer))) then
			clonedConversation:setCustomDialogText(hints[1] or "I find no loose thread in what you have shown the galaxy. Your listed trials appear complete.")
			clonedConversation:addOption("Farewell.", "farewell")
			return pConvScreen
		end

		local remain = getHintCooldownRemaining(pPlayer)
		if remain > 0 then
			clonedConversation:setCustomDialogText(
				"The last vision I gave you still echoes in the Force. Return in "
					.. formatTimeRemaining(remain)
					.. ", and we may speak of the path again."
			)
			clonedConversation:addOption("Farewell.", "farewell")
		else
			local cost = getNextHintCost(pPlayer)
			local costStr = formatCredits(cost)
			clonedConversation:setCustomDialogText(
				"The Force stirs around you... it hungers to unveil what you seek. But revelation carries a price, the next truth I speak costs "
					.. costStr
					.. " credits, Each time you return, the cost will rise, as the Force teaches balance through sacrifice."
			)
			clonedConversation:addOption("Give " .. costStr .. " credits to unlock the next revelation shaped by the Force.", "hint_reply")
			clonedConversation:addOption("Farewell.", "farewell")
		end
	
	elseif screenID == "hint_reply" then
		local remain = getHintCooldownRemaining(pPlayer)
		if remain > 0 then
			clonedConversation:setCustomDialogText(
				"The Force has not yet settled from your last revelation. Wait "
					.. formatTimeRemaining(remain)
					.. " before another truth can be spoken."
			)
			return pConvScreen
		end
		local cost = getNextHintCost(pPlayer)
		if getTotalCreditsOnCharacter(pPlayer) < cost then
			clonedConversation:setCustomDialogText(
				"Between purse and bank you hold but "
					.. formatCredits(getTotalCreditsOnCharacter(pPlayer))
					.. " credits. Return when you are ready to learn more of the path shaped by the Force."
			)
		else
			subtractCreditsCashThenBank(pPlayer, cost)
			local prior = getHintsPurchased(pPlayer)
			writeScreenPlayData(pPlayer, SCREENPLAY_KEY, DATA_HINTS_PURCHASED, tostring(prior + 1))
			writeScreenPlayData(pPlayer, SCREENPLAY_KEY, DATA_LAST_HINT_TIME, tostring(os.time()))
			local hint = JediUnlockRequirements:getRandomIncompleteRequirementHint(pPlayer)
			clonedConversation:setCustomDialogText(hint)
		end
	elseif screenID == "farewell" then
		clonedConversation:setCustomDialogText("Walk with care.")
	end

	return pConvScreen
end
