-- Librarian Elder - Quest Complete Conversation
-- When player has all 3 fragments

librarian_elder_complete = ConvoTemplate:new {
	initialScreen = "intro",
	templateType = "Lua",
	luaClassHandler = "conv_handler",
	screens = {}
}

intro = ConvoScreen:new {
	id = "intro",
	leftDialog = "",
	customDialogText = "Ah, you have returned! I sense you have been successful in your quest. Have you gathered all three fragments of the ancient relic?",
	stopConversation = "false",
	options = {
		{"Yes, I have all three fragments.", "confirm_complete"},
		{"Not yet, I am still searching.", "still_searching"}
	}
}
librarian_elder_complete:addScreen(intro);

confirm_complete = ConvoScreen:new {
	id = "confirm_complete",
	leftDialog = "",
	customDialogText = "Excellent work! The knowledge contained within this relic is invaluable to our understanding of the ancient Jedi. You have done a great service. Please, accept my gratitude and this small token of appreciation.",
	stopConversation = "true",
	options = {}
}
librarian_elder_complete:addScreen(confirm_complete);

still_searching = ConvoScreen:new {
	id = "still_searching",
	leftDialog = "",
	customDialogText = "I see. The fragments are scattered across the galaxy. Return to me when you have gathered all three pieces.",
	stopConversation = "true",
	options = {}
}
librarian_elder_complete:addScreen(still_searching);

addConversationTemplate("librarian_elder_complete", librarian_elder_complete);