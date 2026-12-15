professorWagglehornConvoTemplate = ConvoTemplate:new {
	initialScreen = "ask_favor",
	templateType = "Lua",
	luaClassHandler = "ProfessorWagglehornConvHandler",
	screens = {}
}

-- Favor gate
ask_favor = ConvoScreen:new {
	id = "ask_favor",
	customDialogText = "Ah, a moment of your time? I am Professor Wagglehorn. I find myself in need of a capable soul who does not frighten easily. Would you be willing to do me a favor?",
	stopConversation = "false",
	options = {
		{"Yes, what do you need?", "research_story"},
		{"No, not right now.", "decline_favor"},
	}
}
professorWagglehornConvoTemplate:addScreen(ask_favor)

-- Lore + ask to investigate (only if they said yes to the favor)
research_story = ConvoScreen:new {
	id = "research_story",
	customDialogText = "Splendid. I had assembled a small field team to follow credible rumors of a cult on Yavin 4, one that venerates the fallen Dark Lord Exar Kun. Their mandate was to document sites tied to those legends, not to pick fights. That was the idea, at any rate. I have heard nothing from them since they set course for the moon. No data burst, no courier, not even a sarcastic note. If you are still willing, would you travel to Yavin 4 and search where I last sent them at the second temple site we identified, away from the old Massassi ruins? I can mark your datapad.",
	stopConversation = "false",
	options = {
		{"I'll investigate.", "accept_investigation"},
		{"I can't help with that.", "decline_investigation"},
	}
}
professorWagglehornConvoTemplate:addScreen(research_story)

-- Player accepted: handler adds waypoint; this screen is shown after selection
accept_investigation = ConvoScreen:new {
	id = "accept_investigation",
	customDialogText = "Thank you. I have added a waypoint to your datapad, look for \"Cult of Exar Kun.\" Travel safely, and should you find my people remind them that grant proposals are due in triplicate.",
	stopConversation = "true",
	options = {}
}
professorWagglehornConvoTemplate:addScreen(accept_investigation)

-- Declined the initial favor
decline_favor = ConvoScreen:new {
	id = "decline_favor",
	customDialogText = "No matter, I shall continue muttering equations at the wall. Good day.",
	stopConversation = "true",
	options = {}
}
professorWagglehornConvoTemplate:addScreen(decline_favor)

-- Declined after hearing the story
decline_investigation = ConvoScreen:new {
	id = "decline_investigation",
	customDialogText = "I understand. Fieldwork is not for everyone. If you change your mind, you know where to find me.",
	stopConversation = "true",
	options = {}
}
professorWagglehornConvoTemplate:addScreen(decline_investigation)

addConversationTemplate("professorWagglehornConvoTemplate", professorWagglehornConvoTemplate)
