local function screen(id, text, stop, options)
	return ConvoScreen:new {
		id = id,
		leftDialog = "",
		customDialogText = text,
		stopConversation = stop and "true" or "false",
		options = options or {},
	}
end

local function build(name, handler, screens)
	local tmpl = ConvoTemplate:new {
		initialScreen = "init",
		templateType = "Lua",
		luaClassHandler = handler,
		screens = {},
	}
	for i = 1, #screens do
		tmpl:addScreen(screens[i])
	end
	_G[name] = tmpl
	addConversationTemplate(name, tmpl)
end

build("cdKaelenConvoTemplate", "cdKaelenConvoHandler", {
	screen("no_faction", "You have not earned the right to cross this threshold. Two thousand standing with the Crimson Dawn, then we talk. Until then, you are just another name on a ledger.", true),
	screen("intro", "Word of your reputation reached the inner circle, and you've earned enough cred with us to cross the threshold. But loyalty in the Crimson Dawn isn't bought with past favors; it's proven daily. We have a leak in our local slicing cell. Find who's feeding our comm logs to CorSec, and make sure they never touch a keyboard again.", false, {
		{"I'll find the leak.", "accept_m1"},
		{"Not today.", "decline"},
	}),
	screen("accept_m1", "A cantina terminal west of here. The slicer still thinks the network is theirs. Bring me the comm logs, and do not leave them able to type.", true),
	screen("decline", "Then stay outside the circle. The Dawn does not chase hesitant blades.", true),
	screen("m1_progress", "The leak is still breathing. Comm logs. My desk. Do not come back with excuses.", true),
	screen("m1_item", "The slicer is done. The comm logs are not on my desk. Clear a slot in your pack and speak to me again.", true),
	screen("m1_turnin", "Logs are authentic. CorSec's feed just went dark. There's an enforcer outside who has a merchant problem. Handle it.", true),
	screen("go_enforcer", "The enforcer outside is holding an overdue ledger. Speak with them before the merchant gets comfortable.", true),
	screen("go_logistics", "Logistics is short a transport. Find the officer outside. That cargo does not stay in rival hands.", true),
	screen("m4_offer", "An off-world auditor has been looking through our ledger entries. He's booked passage off-planet tonight. Intercept him before he clears the spaceport turnstiles. Leave no witnesses, and retrieve his data-drive.", false, {
		{"Consider it done.", "accept_m4"},
		{"I need a moment.", "decline"},
	}),
	screen("accept_m4", "Nym's spaceport approach. The auditor, the drive, and anyone who saw your face. Then come back.", true),
	screen("m4_progress", "The auditor is still breathing. Kill him and bring me the data-drive.", true),
	screen("m4_turnin", "Drive's intact. The spaceport will file him as a no-show. A lieutenant of ours has been holding meetings he shouldn't. An abandoned warehouse in the wastes. End it.", true),
	screen("m5_offer", "A mid-level lieutenant is selling the sector out from under me. The warehouse is marked. He will talk. Do not let the talking last.", false, {
		{"I'll shut him down.", "accept_m5"},
	}),
	screen("accept_m5", "If he draws, you draw faster. I want the conspiracy ended, not negotiated.", true),
	screen("m5_progress", "The lieutenant is still holding a blaster somewhere that is not a grave. Correct that.", true),
	screen("m6_offer", "The rogue cell has a bunker in the badlands. Their leader would rather burn the sector than hand it back. Storm it. Kill him. Disarm whatever he armed. Lock the vault.", false, {
		{"Open the door. I'll do the rest.", "accept_m6"},
	}),
	screen("accept_m6", "The enclave is marked. When the cell is purged, the inner circle will know. Do not leave the payload live.", true),
	screen("m6_progress", "The bunker is still a problem. Leader dead, payload disarmed, vault locked. Then we talk about permanence.", true),
	screen("m6_terminal", "The leader is dead. The payload terminal inside the enclave is still live. Disarm it and lock the vault, then come back.", true),
	screen("reward", "Cleanly executed. The cell has been purged, and the inner circle has logged your success. Your faction clearance is now permanent. Welcome to the core, operative.", true),
	screen("complete", "The vendor inside answers to you now. The swoop deed is in your pack, and the holo terminal is yours to place. Do not make me audit you.", true),
	screen("busy", "I'm in the middle of a count. Come back when you have something worth my time.", true),
})

build("cdEnforcerConvoTemplate", "cdEnforcerConvoHandler", {
	screen("not_yet", "Kaelen didn't send you. Keep walking.", true),
	screen("offer", "The merchant at the spaceport thinks he can skip his quarterly dues because the local garrison shifted patrols. Show him what happens when a contract with the Syndicate expires. Collect the credits, or tear his storefront down—your choice.", false, {
		{"I'll collect.", "accept"},
	}),
	screen("accept", "Nym's port. He's expecting a customer, not a collection. Either way, I want the contract closed.", true),
	screen("progress", "The ledger is still open. Credits or wreckage. I don't mind which.", true),
	screen("turnin", "Contract's closed. Logistics lost a skiff while you were busy. The officer outside is chewing through a console. Go.", true),
	screen("done", "That merchant won't miss another quarter. Logistics still needs you.", true),
})

build("cdLogisticsConvoTemplate", "cdLogisticsConvoHandler", {
	screen("not_yet", "Unless Kaelen's enforcer cleared you, I don't have time.", true),
	screen("offer", "A local rival crew ambushed one of our high-yield transport skiffs in the badlands. That cargo contains restricted spice components and high-grade armor plating. Run them down, wipe the crew, and bring the transport back intact.", false, {
		{"I'll bring the cargo back.", "accept"},
	}),
	screen("accept", "The skiff is stripped where it stopped. The crate is what matters. Intact. Then back to me.", true),
	screen("progress", "I still don't have a crate, and I still have a hole in the manifest.", true),
	screen("turnin", "Plating's here. Spice components sealed. Take the confirmation back to Kaelen. He has something quieter.", true),
	screen("done", "Manifest's balanced. Kaelen's waiting.", true),
})

build("cdVendorConvoTemplate", "cdVendorConvoHandler", {
	screen("locked", "The black market doesn't open for tourists. Finish Kaelen's audit.", true),
	screen("shop", "Restricted weapons, slicing tools, armor components. Credits up front. No receipts.", false, {
		{"Show me the stock.", "browse"},
		{"Not now.", "later"},
	}),
	screen("later", "The case stays shut. You know where to find me.", true),
	screen("browse", "Pick something before I decide you're browsing for CorSec.", true),
})

build("cdSlicerConvoTemplate", "cdSlicerConvoHandler", {
	screen("init", "Terminal's closed. Whatever you think you saw in the logs, you didn't.", false, {
		{"Kaelen already knows it's you.", "fight"},
		{"Wrong terminal. Sorry.", "leave"},
	}),
	screen("fight", "Then you can tell him the feed died with you.", true),
	screen("leave", "Smart. Stay smart.", true),
	screen("busy", "Get away from my board.", true),
})

build("cdMerchantConvoTemplate", "cdMerchantConvoHandler", {
	screen("init", "Protection credits? The garrison moved. I'm not paying a syndicate that can't hold a street.", false, {
		{"Pay the dues. Now.", "pay"},
		{"Then I tear the storefront down.", "wreck"},
	}),
	screen("pay", "Fine. Take it. Tell your enforcer the quarter is closed, and tell them to keep the garrison off my dock.", true),
	screen("wreck", "You don't have the muscle—", true),
	screen("done", "The quarter is paid. Get out of my shop.", true),
	screen("busy", "I'm closed.", true),
})

build("cdTraitorConvoTemplate", "cdTraitorConvoHandler", {
	screen("init", "You think Kaelen cares about you? The Crimson Dawn is changing hands, outsider! You're backing a dying regime!", false, {
		{"Your timing is terrible, and your betrayal is worse.", "fight"},
		{"The syndicates don't forgive losers.", "fight"},
	}),
	screen("fight", "Then die with him.", true),
	screen("busy", "This sector isn't yours.", true),
})

build("cdRogueLeaderConvoTemplate", "cdRogueLeaderConvoHandler", {
	screen("init", "If I can't run this sector, nobody does! Welcome to your funeral, operative!", false, {
		{"Disarm it after I drop you.", "fight"},
	}),
	screen("fight", "Too late. The payload is already live.", true),
	screen("busy", "The vault isn't yours.", true),
})
