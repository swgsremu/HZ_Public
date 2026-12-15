cdKaelenConvoHandler = conv_handler:new {}
cdEnforcerConvoHandler = conv_handler:new {}
cdLogisticsConvoHandler = conv_handler:new {}
cdVendorConvoHandler = conv_handler:new {}
cdSlicerConvoHandler = conv_handler:new {}
cdMerchantConvoHandler = conv_handler:new {}
cdTraitorConvoHandler = conv_handler:new {}
cdRogueLeaderConvoHandler = conv_handler:new {}

local function Q()
	return ThemeParkCrimsonDawn
end

function cdKaelenConvoHandler:getInitialScreen(pPlayer, pNpc, pConvTemplate)
	local convo = LuaConversationTemplate(pConvTemplate)
	local quest = Q()
	if quest == nil or pPlayer == nil then
		return convo:getScreen("busy")
	end
	if quest:isComplete(pPlayer) then
		return convo:getScreen("complete")
	end
	if not quest:canWork(pPlayer) then
		return convo:getScreen("no_faction")
	end
	if quest:hasState(pPlayer, quest.STATE_M6_DISARM) then
		return convo:getScreen("reward")
	end
	if quest:hasState(pPlayer, quest.STATE_M6) then
		if quest:hasState(pPlayer, quest.STATE_M6_BOSS) then
			return convo:getScreen("m6_terminal")
		end
		return convo:getScreen("m6_progress")
	end
	if quest:hasState(pPlayer, quest.STATE_M5) and not quest:hasState(pPlayer, quest.STATE_M5_DONE) then
		quest:recoverM5(pPlayer)
	end
	if quest:hasState(pPlayer, quest.STATE_M5_DONE) and not quest:hasState(pPlayer, quest.STATE_M6) then
		return convo:getScreen("m6_offer")
	end
	if quest:hasState(pPlayer, quest.STATE_M5) and not quest:hasState(pPlayer, quest.STATE_M5_DONE) then
		return convo:getScreen("m5_progress")
	end
	if quest:hasState(pPlayer, quest.STATE_M4) and not quest:hasState(pPlayer, quest.STATE_M4_DONE) then
		quest:recoverM4(pPlayer)
	end
	if quest:hasState(pPlayer, quest.STATE_M4_DONE) and not quest:hasState(pPlayer, quest.STATE_M5) then
		return convo:getScreen("m5_offer")
	end
	if quest:hasState(pPlayer, quest.STATE_M4) and not quest:hasState(pPlayer, quest.STATE_M4_DONE) then
		return convo:getScreen("m4_progress")
	end
	if quest:hasState(pPlayer, quest.STATE_M3) and not quest:hasState(pPlayer, quest.STATE_M3_DONE) then
		quest:recoverM3(pPlayer)
	end
	if quest:hasState(pPlayer, quest.STATE_M3_DONE) and not quest:hasState(pPlayer, quest.STATE_M4) then
		return convo:getScreen("m4_offer")
	end
	if quest:hasState(pPlayer, quest.STATE_M2) and not quest:hasState(pPlayer, quest.STATE_M2_DONE) then
		quest:recoverM2(pPlayer)
	end
	if quest:hasState(pPlayer, quest.STATE_M2_DONE) and not quest:hasState(pPlayer, quest.STATE_M3_DONE) then
		return convo:getScreen("go_logistics")
	end
	if quest:hasState(pPlayer, quest.STATE_M1) and not quest:hasState(pPlayer, quest.STATE_M1_DONE) then
		quest:recoverM1(pPlayer)
	end
	if quest:hasState(pPlayer, quest.STATE_M1_DONE) and not quest:hasState(pPlayer, quest.STATE_M2_DONE) then
		return convo:getScreen("go_enforcer")
	end
	if quest:hasState(pPlayer, quest.STATE_M1) and not quest:hasState(pPlayer, quest.STATE_M1_DONE) then
		if quest:playerHasItem(pPlayer, quest.ITEM_LOGS) then
			return convo:getScreen("m1_turnin")
		end
		if readScreenPlayData(pPlayer, quest.className, "m1Killed") == "1" then
			return convo:getScreen("m1_item")
		end
		return convo:getScreen("m1_progress")
	end
	return convo:getScreen("intro")
end

function cdKaelenConvoHandler:runScreenHandlers(pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
	local screen = LuaConversationScreen(pConvScreen)
	local id = screen:getScreenID()
	local quest = Q()
	if id == "accept_m1" then
		quest:acceptM1(pPlayer)
	elseif id == "m1_turnin" then
		quest:completeM1(pPlayer)
	elseif id == "accept_m4" then
		quest:acceptM4(pPlayer)
	elseif id == "m4_turnin" then
		quest:completeM4(pPlayer)
	elseif id == "accept_m5" then
		quest:acceptM5(pPlayer)
	elseif id == "accept_m6" then
		quest:acceptM6(pPlayer)
	elseif id == "reward" or id == "complete" then
		quest:grantCompletion(pPlayer)
	end
	return pConvScreen
end

function cdEnforcerConvoHandler:getInitialScreen(pPlayer, pNpc, pConvTemplate)
	local convo = LuaConversationTemplate(pConvTemplate)
	local quest = Q()
	if quest == nil or not quest:hasState(pPlayer, quest.STATE_M1_DONE) then
		return convo:getScreen("not_yet")
	end
	if quest:hasState(pPlayer, quest.STATE_M2) and not quest:hasState(pPlayer, quest.STATE_M2_DONE) then
		quest:recoverM2(pPlayer)
	end
	if quest:hasState(pPlayer, quest.STATE_M2_DONE) then
		if readScreenPlayData(pPlayer, quest.screenplayName, "m2PaidOut") == "1" then
			return convo:getScreen("done")
		end
		return convo:getScreen("turnin")
	end
	if quest:hasState(pPlayer, quest.STATE_M2) then
		return convo:getScreen("progress")
	end
	return convo:getScreen("offer")
end

function cdEnforcerConvoHandler:runScreenHandlers(pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
	local id = LuaConversationScreen(pConvScreen):getScreenID()
	local quest = Q()
	if id == "accept" then
		quest:acceptM2(pPlayer)
	elseif id == "turnin" then
		quest:payout(pPlayer, "m2PaidOut", 15000, 150)
		quest:sendHome(pPlayer, "m2GoLogistics", quest.HUB_X - 4, quest.HUB_Y + 20, "Syndicate Logistics Officer", "The logistics officer is outside. The stolen cargo is the next contract.")
	end
	return pConvScreen
end

function cdLogisticsConvoHandler:getInitialScreen(pPlayer, pNpc, pConvTemplate)
	local convo = LuaConversationTemplate(pConvTemplate)
	local quest = Q()
	if quest == nil or not quest:hasState(pPlayer, quest.STATE_M2_DONE) then
		return convo:getScreen("not_yet")
	end
	if quest:hasState(pPlayer, quest.STATE_M3) and not quest:hasState(pPlayer, quest.STATE_M3_DONE) then
		quest:recoverM3(pPlayer)
	end
	if quest:hasState(pPlayer, quest.STATE_M3_DONE) then
		if readScreenPlayData(pPlayer, quest.screenplayName, "m3PaidOut") == "1" then
			return convo:getScreen("done")
		end
		return convo:getScreen("turnin")
	end
	if quest:hasState(pPlayer, quest.STATE_M3) then
		if quest:playerHasItem(pPlayer, quest.ITEM_CARGO) then
			return convo:getScreen("turnin")
		end
		return convo:getScreen("progress")
	end
	return convo:getScreen("offer")
end

function cdLogisticsConvoHandler:runScreenHandlers(pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
	local id = LuaConversationScreen(pConvScreen):getScreenID()
	local quest = Q()
	if id == "accept" then
		quest:acceptM3(pPlayer)
	elseif id == "turnin" then
		quest:completeM3(pPlayer)
	end
	return pConvScreen
end

function cdVendorConvoHandler:getInitialScreen(pPlayer, pNpc, pConvTemplate)
	local convo = LuaConversationTemplate(pConvTemplate)
	local quest = Q()
	if quest == nil or not quest:isComplete(pPlayer) then
		return convo:getScreen("locked")
	end
	return convo:getScreen("shop")
end

function cdVendorConvoHandler:runScreenHandlers(pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
	local id = LuaConversationScreen(pConvScreen):getScreenID()
	if id == "browse" then
		Q():openVendor(pPlayer, pNpc)
	end
	return pConvScreen
end

function cdSlicerConvoHandler:getInitialScreen(pPlayer, pNpc, pConvTemplate)
	local convo = LuaConversationTemplate(pConvTemplate)
	local quest = Q()
	if quest == nil or not quest:ownsMob(pPlayer, pNpc) or not quest:hasState(pPlayer, quest.STATE_M1) then
		return convo:getScreen("busy")
	end
	return convo:getScreen("init")
end

function cdSlicerConvoHandler:runScreenHandlers(pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
	if LuaConversationScreen(pConvScreen):getScreenID() == "fight" then
		Q():beginCombat(pNpc, pPlayer)
	end
	return pConvScreen
end

function cdMerchantConvoHandler:getInitialScreen(pPlayer, pNpc, pConvTemplate)
	local convo = LuaConversationTemplate(pConvTemplate)
	local quest = Q()
	if quest == nil or not quest:ownsMob(pPlayer, pNpc) then
		return convo:getScreen("busy")
	end
	if quest:hasState(pPlayer, quest.STATE_M2_DONE) then
		return convo:getScreen("done")
	end
	return convo:getScreen("init")
end

function cdMerchantConvoHandler:runScreenHandlers(pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
	local id = LuaConversationScreen(pConvScreen):getScreenID()
	local quest = Q()
	if id == "pay" then
		quest:completeM2Paid(pPlayer)
	elseif id == "wreck" then
		quest:beginM2Wreck(pPlayer, pNpc)
	end
	return pConvScreen
end

function cdTraitorConvoHandler:getInitialScreen(pPlayer, pNpc, pConvTemplate)
	local convo = LuaConversationTemplate(pConvTemplate)
	local quest = Q()
	if quest == nil or not quest:ownsMob(pPlayer, pNpc) or not quest:hasState(pPlayer, quest.STATE_M5) then
		return convo:getScreen("busy")
	end
	return convo:getScreen("init")
end

function cdTraitorConvoHandler:runScreenHandlers(pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
	if LuaConversationScreen(pConvScreen):getScreenID() == "fight" then
		Q():beginCombat(pNpc, pPlayer)
	end
	return pConvScreen
end

function cdRogueLeaderConvoHandler:getInitialScreen(pPlayer, pNpc, pConvTemplate)
	local convo = LuaConversationTemplate(pConvTemplate)
	local quest = Q()
	if quest == nil or not quest:hasState(pPlayer, quest.STATE_M6) or quest:hasState(pPlayer, quest.STATE_M6_BOSS) then
		return convo:getScreen("busy")
	end
	return convo:getScreen("init")
end

function cdRogueLeaderConvoHandler:runScreenHandlers(pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
	if LuaConversationScreen(pConvScreen):getScreenID() == "fight" then
		Q():beginCombat(pNpc, pPlayer)
	end
	return pConvScreen
end
