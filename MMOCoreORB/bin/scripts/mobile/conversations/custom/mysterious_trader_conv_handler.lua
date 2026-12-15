-- Conversation handler for Mysterious Trader
-- This handles the logic for the conversation screens

mysterious_trader_conv_handler = conv_handler:new {}

function mysterious_trader_conv_handler:getInitialScreen(pPlayer, pNpc, pConvTemplate)
	local convoTemplate = LuaConversationTemplate(pConvTemplate)
	return convoTemplate:getScreen("initial")
end

function mysterious_trader_conv_handler:runScreenHandlers(pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
	local screen = LuaConversationScreen(pConvScreen)
	local screenID = screen:getScreenID()
	local pConvScreen = screen:cloneScreen()
	local clonedConversation = LuaConversationScreen(pConvScreen)

	-- You can add custom logic here based on player state, faction, level, etc.
	-- For example:
	-- if (screenID == "interested") then
	--     local playerLevel = CreatureObject(pPlayer):getLevel()
	--     if (playerLevel < 10) then
	--         clonedConversation:setDialogTextTO("You need to be at least level 10 to see my wares.")
	--     end
	-- end

	return pConvScreen
end
