--[[
	Tatooine Scavenger Conversation
	Fragment collector near Ben Kenobi's house
	Uses customDialogText format and built-in handler
]]--

tatooine_scavenger_convo_template = ConvoTemplate:new {
	initialScreen = "initial",
	templateType = "Lua",
	luaClassHandler = "conv_handler",
	screens = {}
}

-- Initial screen - greeting
initial = ConvoScreen:new {
	id = "initial",
	leftDialog = "",
	customDialogText = "Oh, thank the Force! I didn't expect to see anyone out here. I'm just a scavenger, been combing the sands near that old hermit's house... you know, Ben Kenobi's place? Well, I found something strange buried in the sand. An ancient artifact, glowing with some kind of energy. It gives me the shivers just holding it.",
	stopConversation = "false",
	options = {
		{"What kind of artifact?", "artifact_description"},
		{"I'm looking for ancient relics. May I see it?", "looking_for_relics"},
		{"I should go.", "deny"}
	}
}
tatooine_scavenger_convo_template:addScreen(initial)

-- Artifact description screen
artifact_description = ConvoScreen:new {
	id = "artifact_description",
	leftDialog = "",
	customDialogText = "It's a fragment of something larger, I think. Made of some material I've never seen before - not metal, not stone, but something in between. There are symbols on it that seem to shift when you're not looking directly at them. I know it's valuable, but it also feels... dangerous. Like it's watching me. I want to get it to someone who knows what to do with it - I heard there's a scholar in the Theed Library on Naboo who studies these things.",
	stopConversation = "false",
	options = {
		{"I can take it to the Librarian Elder for you.", "offer_to_help"},
		{"Sounds risky. I'll leave you to it.", "deny"}
	}
}
tatooine_scavenger_convo_template:addScreen(artifact_description)

-- Player looking for relics
looking_for_relics = ConvoScreen:new {
	id = "looking_for_relics",
	leftDialog = "",
	customDialogText = "You're looking for relics? You must be working with that scholar from Theed! The Librarian Elder, right? I was hoping someone would come. This thing is beyond my expertise, and frankly, it makes me nervous. Are you willing to take it off my hands and deliver it to the Library?",
	stopConversation = "false",
	options = {
		{"Yes, I'll take the fragment to the Librarian Elder.", "offer_to_help"},
		{"Not right now.", "deny"}
	}
}
tatooine_scavenger_convo_template:addScreen(looking_for_relics)

-- Player offers to help
offer_to_help = ConvoScreen:new {
	id = "offer_to_help",
	leftDialog = "",
	customDialogText = "Really? You'll take it? Oh, what a relief! I've been carrying this thing for days and it's been giving me nightmares. Here, take it - carefully though, it feels... alive somehow. Tell the Librarian Elder that it was found half-buried in the sand about 50 meters west of Ben Kenobi's old dwelling. Oh, and I've heard rumors of another treasure hunter - name's Kael Voss - who's been boasting about finding a similar artifact on Endor near -4724 4326 . If you're collecting these fragments, you might want to track him down. Safe travels, friend, and may the Force be with you.",
	stopConversation = "true",
	options = {}
}
tatooine_scavenger_convo_template:addScreen(offer_to_help)

-- Deny/leave screen
deny = ConvoScreen:new {
	id = "deny",
	leftDialog = "",
	customDialogText = "I understand. This desert is dangerous and everyone has their own business. I'll keep looking for someone to help me. May your path be safe.",
	stopConversation = "true",
	options = {}
}
tatooine_scavenger_convo_template:addScreen(deny)

-- Already has fragment screen
already_has = ConvoScreen:new {
	id = "already_has",
	leftDialog = "",
	customDialogText = "Thank you again for taking that artifact off my hands. I can finally sleep peacefully again! Make sure you get it to the Librarian Elder in Theed.",
	stopConversation = "true",
	options = {}
}
tatooine_scavenger_convo_template:addScreen(already_has)

-- No quest active screen
no_quest = ConvoScreen:new {
	id = "no_quest",
	leftDialog = "",
	customDialogText = "The desert heat can play tricks on the mind out here. Perhaps you should visit the Theed Library first - speak with the Librarian Elder there. Then we can discuss this strange artifact I found.",
	stopConversation = "true",
	options = {}
}
tatooine_scavenger_convo_template:addScreen(no_quest)

addConversationTemplate("tatooine_scavenger_convo", tatooine_scavenger_convo_template)

