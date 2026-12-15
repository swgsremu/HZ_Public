local ObjectManager = require("managers.object.object_manager")

srCoinVendorConvHandler = conv_handler:new {}

function srCoinVendorConvHandler:runScreenHandlers(pConvTemplate, pPlayer, pNpc, selectedOption, pConvScreen)
	local screen = LuaConversationScreen(pConvScreen)
	local screenID = screen:getScreenID()

	if pPlayer == nil then
		return pConvScreen
	end

	local pConvScreen = screen:cloneScreen()

	if screenID == "vehicle_deeds" or screenID == "paintings" or screenID == "housing_deeds" or screenID == "nightsister_clothing" or screenID == "singing_mountain_clothing" then
		srCoinVendorScreenplay:sendPurchaseSui(pNpc, pPlayer, screenID)
	end

	return pConvScreen
end
