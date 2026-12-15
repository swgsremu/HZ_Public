mysterious_trader_convo_template = ConvoTemplate:new {
	initialScreen = "initial",
	templateType = "Lua",
	luaClassHandler = "mysterious_trader_conv_handler",
	screens = {}
}

-- Initial greeting
initial = ConvoScreen:new {
	id = "initial",
	leftDialog = "@conversation/mysterious_trader:s_1", -- "Greetings, traveler. I deal in rare and unusual items from across the galaxy. Are you interested in hearing what I have to offer?"
	stopConversation = "false",
	options = {
		{"@conversation/mysterious_trader:s_2", "interested"}, -- "Yes, show me what you have."
		{"@conversation/mysterious_trader:s_3", "not_interested"}, -- "Not right now."
		{"@conversation/mysterious_trader:s_4", "who_are_you"} -- "Who are you?"
	}
}
mysterious_trader_convo_template:addScreen(initial);

-- Player shows interest
interested = ConvoScreen:new {
	id = "interested",
	leftDialog = "@conversation/mysterious_trader:s_5", -- "Excellent. I have artifacts from ancient civilizations, prototype weapons, and valuable data. What interests you most?"
	stopConversation = "false",
	options = {
		{"@conversation/mysterious_trader:s_6", "artifacts"}, -- "Tell me about the artifacts."
		{"@conversation/mysterious_trader:s_7", "weapons"}, -- "What weapons do you have?"
		{"@conversation/mysterious_trader:s_8", "data"}, -- "What kind of data?"
		{"@conversation/mysterious_trader:s_9", "maybe_later"} -- "Let me think about it."
	}
}
mysterious_trader_convo_template:addScreen(interested);

-- Not interested path
not_interested = ConvoScreen:new {
	id = "not_interested",
	leftDialog = "@conversation/mysterious_trader:s_10", -- "Very well. Return when you're ready to make a deal."
	stopConversation = "true",
	options = {}
}
mysterious_trader_convo_template:addScreen(not_interested);

-- Who are you path
who_are_you = ConvoScreen:new {
	id = "who_are_you",
	leftDialog = "@conversation/mysterious_trader:s_11", -- "I'm a collector and trader of rare items. My network spans from the Core Worlds to the Outer Rim. That's all you need to know."
	stopConversation = "false",
	options = {
		{"@conversation/mysterious_trader:s_12", "interested"}, -- "I see. What do you have?"
		{"@conversation/mysterious_trader:s_13", "not_interested"} -- "Fair enough. Goodbye."
	}
}
mysterious_trader_convo_template:addScreen(who_are_you);

-- Artifacts path
artifacts = ConvoScreen:new {
	id = "artifacts",
	leftDialog = "@conversation/mysterious_trader:s_14", -- "Ancient relics from forgotten civilizations. Holocrons, statues, and other curiosities. Some say they hold power, others say they're just decorations. Credits: 5000 each."
	stopConversation = "false",
	options = {
		{"@conversation/mysterious_trader:s_15", "interested"}, -- "Interesting. What else?"
		{"@conversation/mysterious_trader:s_16", "maybe_later"} -- "I'll consider it."
	}
}
mysterious_trader_convo_template:addScreen(artifacts);

-- Weapons path
weapons = ConvoScreen:new {
	id = "weapons",
	leftDialog = "@conversation/mysterious_trader:s_17", -- "Prototype blasters, modified vibroblades, experimental technology. Not standard issue, if you know what I mean. Prices vary."
	stopConversation = "false",
	options = {
		{"@conversation/mysterious_trader:s_18", "interested"}, -- "Show me more."
		{"@conversation/mysterious_trader:s_19", "maybe_later"} -- "I need to think about it."
	}
}
mysterious_trader_convo_template:addScreen(weapons);

-- Data path
data = ConvoScreen:new {
	id = "data",
	leftDialog = "@conversation/mysterious_trader:s_20", -- "Coordinates to hidden locations, encrypted files, star charts of unexplored regions. Information is the most valuable commodity in the galaxy."
	stopConversation = "false",
	options = {
		{"@conversation/mysterious_trader:s_21", "interested"}, -- "Tell me more."
		{"@conversation/mysterious_trader:s_22", "maybe_later"} -- "Perhaps another time."
	}
}
mysterious_trader_convo_template:addScreen(data);

-- Maybe later path
maybe_later = ConvoScreen:new {
	id = "maybe_later",
	leftDialog = "@conversation/mysterious_trader:s_23", -- "Take your time. I'll be around. Good deals don't last forever though."
	stopConversation = "true",
	options = {}
}
mysterious_trader_convo_template:addScreen(maybe_later);

addConversationTemplate("mysterious_trader_convo_template", mysterious_trader_convo_template);
