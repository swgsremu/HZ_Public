-- Librarian Elder - Post Quest Conversation
-- After quest is completed

librarian_elder_postquest = ConvoTemplate:new {
	initialScreen = "intro",
	templateType = "Lua",
	luaClassHandler = "conv_handler",
	screens = {}
}

intro = ConvoScreen:new {
	id = "intro",
	leftDialog = "",
	customDialogText = "Thank you again for recovering the ancient relic. Your contribution to our knowledge of the Jedi has been invaluable. May the Force be with you.",
	stopConversation = "true",
	options = {}
}
librarian_elder_postquest:addScreen(intro);

addConversationTemplate("librarian_elder_postquest", librarian_elder_postquest);
