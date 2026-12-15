-- Dathomir Rogue Trader Conversation
-- SR2 Simple Version - Just one purchase flow

dathomir_rogue_trader_convo_template = ConvoTemplate:new {
	initialScreen = "intro",
	templateType = "Lua",
	luaClassHandler = "conv_handler",
	screens = {}
}

intro = ConvoScreen:new {
	id = "intro",
	leftDialog = "",
	customDialogText = "Greetings. I scavenge this crash site for valuable salvage. What brings you to these wreckage fields?",
	stopConversation = "false",
	options = {
		{"I am looking for an ancient relic fragment.", "fragment_inquiry"},
		{"Just exploring the crash site.", "goodbye"}
	}
}
dathomir_rogue_trader_convo_template:addScreen(intro);

fragment_inquiry = ConvoScreen:new {
	id = "fragment_inquiry",
	leftDialog = "",
	customDialogText = "Ah yes, I found a peculiar fragment in the deeper sections of the crash site. Very old, predates this wreckage by millennia. For the right price, it could be yours.",
	stopConversation = "false",
	options = {
		{"How much do you want for it?", "price_reveal"},
		{"I am not interested right now.", "goodbye"}
	}
}
dathomir_rogue_trader_convo_template:addScreen(fragment_inquiry);

price_reveal = ConvoScreen:new {
	id = "price_reveal",
	leftDialog = "",
	customDialogText = "For you, 100,000 credits. A fair price for such a rare artifact.",
	stopConversation = "false",
	options = {
		{"I will pay 100,000 credits.", "attempt_purchase"},
		{"That is too expensive.", "too_expensive"}
	}
}
dathomir_rogue_trader_convo_template:addScreen(price_reveal);

attempt_purchase = ConvoScreen:new {
	id = "attempt_purchase",
	leftDialog = "",
	customDialogText = "Very well. Let me see your credits...",
	stopConversation = "true",
	options = {}
}
dathomir_rogue_trader_convo_template:addScreen(attempt_purchase);

too_expensive = ConvoScreen:new {
	id = "too_expensive",
	leftDialog = "",
	customDialogText = "Then we have nothing more to discuss. I will continue my salvage work.",
	stopConversation = "true",
	options = {}
}
dathomir_rogue_trader_convo_template:addScreen(too_expensive);

goodbye = ConvoScreen:new {
	id = "goodbye",
	leftDialog = "",
	customDialogText = "Watch your step among the debris. This site can be dangerous.",
	stopConversation = "true",
	options = {}
}
dathomir_rogue_trader_convo_template:addScreen(goodbye);

addConversationTemplate("dathomir_rogue_trader_convo_template", dathomir_rogue_trader_convo_template)
