srCoinVendorConvoTemplate = ConvoTemplate:new {
	initialScreen = "intro",
	templateType = "Lua",
	luaClassHandler = "srCoinVendorConvHandler",
	screens = {}
}

intro = ConvoScreen:new {
	id = "intro",
	customDialogText = "Welcome to the sr_coin shop, what can I help you with?",
	stopConversation = "false",
	options = {
		{"Vehicle deeds", "vehicle_deeds"},
		{"Paintings", "paintings"},
		{"Housing deeds", "housing_deeds"},
		{"Nightsister clothing", "nightsister_clothing"},
		{"Singing Mountain Clan clothing", "singing_mountain_clothing"},
		{"Never mind.", "goodbye"}
	}
}
srCoinVendorConvoTemplate:addScreen(intro)

vehicle_deeds = ConvoScreen:new {
	id = "vehicle_deeds",
	customDialogText = "Browse our selection of vehicle deeds. All purchases are paid in SR Coins.",
	stopConversation = "true",
	options = {}
}
srCoinVendorConvoTemplate:addScreen(vehicle_deeds)

paintings = ConvoScreen:new {
	id = "paintings",
	customDialogText = "Browse our selection of paintings. All purchases are paid in SR Coins.",
	stopConversation = "true",
	options = {}
}
srCoinVendorConvoTemplate:addScreen(paintings)

housing_deeds = ConvoScreen:new {
	id = "housing_deeds",
	customDialogText = "Browse our selection of housing deeds. All purchases are paid in SR Coins.",
	stopConversation = "true",
	options = {}
}
srCoinVendorConvoTemplate:addScreen(housing_deeds)

nightsister_clothing = ConvoScreen:new {
	id = "nightsister_clothing",
	customDialogText = "Browse our selection of Nightsister clothing. All purchases are paid in SR Coins.",
	stopConversation = "true",
	options = {}
}
srCoinVendorConvoTemplate:addScreen(nightsister_clothing)

singing_mountain_clothing = ConvoScreen:new {
	id = "singing_mountain_clothing",
	customDialogText = "Browse our selection of Singing Mountain Clan clothing. All purchases are paid in SR Coins.",
	stopConversation = "true",
	options = {}
}
srCoinVendorConvoTemplate:addScreen(singing_mountain_clothing)

goodbye = ConvoScreen:new {
	id = "goodbye",
	customDialogText = "Come back anytime you have SR Coins to spend.",
	stopConversation = "true",
	options = {}
}
srCoinVendorConvoTemplate:addScreen(goodbye)

addConversationTemplate("srCoinVendorConvoTemplate", srCoinVendorConvoTemplate)
