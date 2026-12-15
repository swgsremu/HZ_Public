scholarOfTheWhillsConvoTemplate = ConvoTemplate:new {
	initialScreen = "intro",
	templateType = "Lua",
	luaClassHandler = "scholarOfTheWhillsConvoHandler",
	screens = {}
}

intro = ConvoScreen:new {
	id = "intro",
	leftDialog = "",
	stopConversation = "false",
	options = {}
}
scholarOfTheWhillsConvoTemplate:addScreen(intro)

hint_reply = ConvoScreen:new {
	id = "hint_reply",
	leftDialog = "",
	stopConversation = "true",
	options = {}
}
scholarOfTheWhillsConvoTemplate:addScreen(hint_reply)

farewell = ConvoScreen:new {
	id = "farewell",
	leftDialog = "",
	stopConversation = "true",
	options = {}
}
scholarOfTheWhillsConvoTemplate:addScreen(farewell)

addConversationTemplate("scholarOfTheWhillsConvoTemplate", scholarOfTheWhillsConvoTemplate)
