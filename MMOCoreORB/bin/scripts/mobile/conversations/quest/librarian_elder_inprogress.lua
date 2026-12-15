-- Librarian Elder - Quest In Progress Conversation
-- When player has accepted quest but hasn't collected all fragments

librarian_elder_inprogress = ConvoTemplate:new {
	initialScreen = "intro",
	templateType = "Lua",
	luaClassHandler = "conv_handler",
	screens = {}
}

intro = ConvoScreen:new {
	id = "intro",
	leftDialog = "",
	customDialogText = "Have you made progress in recovering the relic fragments? The first clue leads to a scavenger on Tatooine. From there, you must follow the trail.",
	stopConversation = "false",
	options = {
		{"I am still working on it.", "still_working"},
		{"Can you remind me where to start?", "remind"}
	}
}
librarian_elder_inprogress:addScreen(intro);

still_working = ConvoScreen:new {
	id = "still_working",
	leftDialog = "",
	customDialogText = "Very well. The quest is difficult but the reward is worth the effort. Return to me when you have all three fragments.",
	stopConversation = "true",
	options = {}
}
librarian_elder_inprogress:addScreen(still_working);

remind = ConvoScreen:new {
	id = "remind",
	leftDialog = "",
	customDialogText = "Seek out the scavenger on Tatooine at coordinates -4643, -1920. He should have information about the first fragment. Good luck on your journey.",
	stopConversation = "true",
	options = {}
}
librarian_elder_inprogress:addScreen(remind);

addConversationTemplate("librarian_elder_inprogress", librarian_elder_inprogress);