-- Librarian Elder Conversation - Manual Screen Routing
-- Works like Rogue Trader - tracks screens manually

librarian_elder_convo = ConvoTemplate:new {
	initialScreen = "intro",
	templateType = "Lua",
	luaClassHandler = "JediUnlockMysteriousRelic",
	screens = {}
}

-- Initial screen - routes based on quest state
intro = ConvoScreen:new {
	id = "intro",
	leftDialog = "",
	customDialogText = "Greetings, traveler. I am the Keeper of Ancient Texts and Relics here in the Theed Library.",
	stopConversation = "false",
	options = {
		{"Tell me more.", "route_quest_state"},
		{"Farewell.", "goodbye"}
	}
}
librarian_elder_convo:addScreen(intro);

-- Routing screen - never shown, screenplay detects and routes
route_quest_state = ConvoScreen:new {
	id = "route_quest_state",
	leftDialog = "",
	customDialogText = "Routing...",
	stopConversation = "false",
	options = {}
}
librarian_elder_convo:addScreen(route_quest_state);

-- STATE 0: Quest not started
quest_start_matter = ConvoScreen:new {
	id = "quest_start_matter",
	leftDialog = "",
	customDialogText = "There is a matter of great importance that requires someone with courage and determination. I seek a mysterious relic, said to be scattered in three fragments across the galaxy. Will you help me recover these fragments?",
	stopConversation = "false",
	options = {
		{"I will help you find the fragments.", "quest_accept"},
		{"This sounds too dangerous.", "quest_decline"}
	}
}
librarian_elder_convo:addScreen(quest_start_matter);

quest_accept = ConvoScreen:new {
	id = "quest_accept",
	leftDialog = "",
	customDialogText = "Excellent! I have heard rumors of a scavenger on Tatooine who may know of the first fragment. Seek him out near the coordinates -4643, -1920. Return to me when you have all three fragments.",
	stopConversation = "true",
	options = {}
}
librarian_elder_convo:addScreen(quest_accept);

quest_decline = ConvoScreen:new {
	id = "quest_decline",
	leftDialog = "",
	customDialogText = "I understand. This is not a task for everyone. Return if you change your mind.",
	stopConversation = "true",
	options = {}
}
librarian_elder_convo:addScreen(quest_decline);

-- STATE 1: Quest in progress
quest_inprogress = ConvoScreen:new {
	id = "quest_inprogress",
	leftDialog = "",
	customDialogText = "Have you made progress in recovering the relic fragments? The first clue leads to a scavenger on Tatooine at -4643, -1920. From there, you must follow the trail.",
	stopConversation = "false",
	options = {
		{"I am still working on it.", "still_working"},
		{"Can you remind me where to start?", "remind_location"}
	}
}
librarian_elder_convo:addScreen(quest_inprogress);

still_working = ConvoScreen:new {
	id = "still_working",
	leftDialog = "",
	customDialogText = "Very well. The quest is difficult but the reward is worth the effort. Return to me when you have all three fragments.",
	stopConversation = "true",
	options = {}
}
librarian_elder_convo:addScreen(still_working);

remind_location = ConvoScreen:new {
	id = "remind_location",
	leftDialog = "",
	customDialogText = "Seek out the scavenger on Tatooine at coordinates -4643, -1920. He should have information about the first fragment. Good luck on your journey.",
	stopConversation = "true",
	options = {}
}
librarian_elder_convo:addScreen(remind_location);

-- STATE 2: Ready to complete
quest_complete = ConvoScreen:new {
	id = "quest_complete",
	leftDialog = "",
	customDialogText = "Ah, you have returned! I sense you have been successful in your quest. Have you gathered all three fragments of the ancient relic?",
	stopConversation = "false",
	options = {
		{"Yes, I have all three fragments.", "confirm_complete"},
		{"Not yet, I am still searching.", "still_searching"}
	}
}
librarian_elder_convo:addScreen(quest_complete);

confirm_complete = ConvoScreen:new {
	id = "confirm_complete",
	leftDialog = "",
	customDialogText = "Excellent work! The knowledge contained within this relic is invaluable. You have done a great service. Please, accept my gratitude and this token of appreciation.",
	stopConversation = "true",
	options = {}
}
librarian_elder_convo:addScreen(confirm_complete);

still_searching = ConvoScreen:new {
	id = "still_searching",
	leftDialog = "",
	customDialogText = "I see. The fragments are scattered across the galaxy. Return to me when you have gathered all three pieces.",
	stopConversation = "true",
	options = {}
}
librarian_elder_convo:addScreen(still_searching);

-- STATE 3: Quest already completed
quest_postquest = ConvoScreen:new {
	id = "quest_postquest",
	leftDialog = "",
	customDialogText = "Thank you again for recovering the ancient relic. Your contribution to our knowledge of the Jedi has been invaluable. May the Force be with you.",
	stopConversation = "true",
	options = {}
}
librarian_elder_convo:addScreen(quest_postquest);

goodbye = ConvoScreen:new {
	id = "goodbye",
	leftDialog = "",
	customDialogText = "May the Force be with you.",
	stopConversation = "true",
	options = {}
}
librarian_elder_convo:addScreen(goodbye);

addConversationTemplate("librarian_elder_convo", librarian_elder_convo);
