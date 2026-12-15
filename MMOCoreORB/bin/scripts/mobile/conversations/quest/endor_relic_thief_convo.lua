-- Endor Relic Thief (delivery target for Kael's mission)
-- Player delivers something from Kael; thief accepts and player returns to Kael for reward.

endor_relic_thief_convo_template = ConvoTemplate:new {
	initialScreen = "intro",
	templateType = "Lua",
	luaClassHandler = "JediUnlockMysteriousRelic",
	screens = {}
}

intro = ConvoScreen:new {
	id = "intro",
	leftDialog = "",
	customDialogText = "What do you want?",
	stopConversation = "false",
	options = {
		{"I have a delivery from Kael Voss.", "from_kael"},
		{"Nothing. Just passing through.", "goodbye"}
	}
}
endor_relic_thief_convo_template:addScreen(intro);

from_kael = ConvoScreen:new {
	id = "from_kael",
	leftDialog = "",
	customDialogText = "Kael sent you? Fine. Consider it received. Tell him we're square.",
	stopConversation = "false",
	options = {
		{"I'll let him know.", "accept_delivery"}
	}
}
endor_relic_thief_convo_template:addScreen(from_kael);

accept_delivery = ConvoScreen:new {
	id = "accept_delivery",
	leftDialog = "",
	customDialogText = "Good. Now get going.",
	stopConversation = "true",
	options = {}
}
endor_relic_thief_convo_template:addScreen(accept_delivery);

no_mission = ConvoScreen:new {
	id = "no_mission",
	leftDialog = "",
	customDialogText = "I don't know what you're talking about. Scram.",
	stopConversation = "true",
	options = {}
}
endor_relic_thief_convo_template:addScreen(no_mission);

goodbye = ConvoScreen:new {
	id = "goodbye",
	leftDialog = "",
	customDialogText = "Suit yourself.",
	stopConversation = "true",
	options = {}
}
endor_relic_thief_convo_template:addScreen(goodbye);

addConversationTemplate("endor_relic_thief_convo_template", endor_relic_thief_convo_template);
