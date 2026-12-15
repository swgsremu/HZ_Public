-- Endor Treasure Hunter (Kael Voss) Conversation
-- First talk (intro): delivery mission and waypoint set; player delivers to contact northeast, then returns for reward.

endor_treasure_hunter_convo_template = ConvoTemplate:new {
	initialScreen = "intro",
	templateType = "Lua",
	luaClassHandler = "JediUnlockMysteriousRelic",
	screens = {}
}

intro = ConvoScreen:new {
	id = "intro",
	leftDialog = "",
	customDialogText = "You're after the fragment? I need something delivered to a contact of mine northeast of here, near -4219, 5132. Take this to them, get their acknowledgment, and come back. Do that and the fragment is yours.",
	stopConversation = "false",
	options = {
		{"Understood. I'll make the delivery.", "goodbye"},
		{"Maybe another time.", "goodbye"}
	}
}
endor_treasure_hunter_convo_template:addScreen(intro);

not_yet = ConvoScreen:new {
	id = "not_yet",
	leftDialog = "",
	customDialogText = "Have you made the delivery yet? Northeast of here, near -4219, 5132. Come back when it's done.",
	stopConversation = "false",
	options = {
		{"I'll be back.", "goodbye"}
	}
}
endor_treasure_hunter_convo_template:addScreen(not_yet);

return_reward = ConvoScreen:new {
	id = "return_reward",
	leftDialog = "",
	customDialogText = "Good work. Here's the fragment - and a map scrap. It shows coordinates on Dathomir near a crash site: -4438, 589. A Rogue Trader there may have the third fragment.",
	stopConversation = "true",
	options = {
		{"Thank you.", "goodbye"}
	}
}
endor_treasure_hunter_convo_template:addScreen(return_reward);

goodbye = ConvoScreen:new {
	id = "goodbye",
	leftDialog = "",
	customDialogText = "Suit yourself.",
	stopConversation = "true",
	options = {}
}
endor_treasure_hunter_convo_template:addScreen(goodbye);

addConversationTemplate("endor_treasure_hunter_convo_template", endor_treasure_hunter_convo_template);
