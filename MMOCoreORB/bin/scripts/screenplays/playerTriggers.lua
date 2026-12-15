PlayerTriggers = { }

function PlayerTriggers:playerLoggedIn(pPlayer)
	if (pPlayer == nil) then
		return
	end

	-- Isolate each hook so one failure cannot block the others (including loyalty grant backup).
	local hooks = {
		{ "ServerEventAutomation", ServerEventAutomation },
		{ "BestineElection", BestineElection },
		{ "GeoAcklayArena", GeoAcklayArena },
		{ "SRLoyaltyPackage", SRLoyaltyPackage },
		{ "DungeonSafetyNet", DungeonSafetyNet },
		{ "SyndicateBountyContracts", SyndicateBountyContracts },
		{ "RoriMissionToRori", RoriMissionToRori },
		{ "RoriBattleOfRestuss", RoriBattleOfRestuss },
	}

	for i = 1, #hooks do
		local name = hooks[i][1]
		local sp = hooks[i][2]

		if sp ~= nil and sp.playerLoggedIn ~= nil then
			local ok, err = pcall(function()
				sp:playerLoggedIn(pPlayer)
			end)

			if not ok then
				print("[PlayerTriggers] " .. name .. ":playerLoggedIn failed: " .. tostring(err))
			end
		else
			print("[PlayerTriggers] missing screenplay hook: " .. name)
		end
	end
end

function PlayerTriggers:playerLoggedOut(pPlayer)
	if (pPlayer == nil) then
		return
	end
	ServerEventAutomation:playerLoggedOut(pPlayer)
	GeoAcklayArena:playerLoggedOut(pPlayer)
	NabooForgottenCrystalMineScreenPlay:playerLoggedOut(pPlayer)
	if RoriStarCoreVault ~= nil and RoriStarCoreVault.playerLoggedOut ~= nil then
		local ok, err = pcall(function()
			RoriStarCoreVault:playerLoggedOut(pPlayer)
		end)
		if not ok then
			print("[PlayerTriggers] RoriStarCoreVault:playerLoggedOut failed: " .. tostring(err))
		end
	end
	if SyndicateBountyContracts ~= nil and SyndicateBountyContracts.playerLoggedOut ~= nil then
		local ok, err = pcall(function()
			SyndicateBountyContracts:playerLoggedOut(pPlayer)
		end)
		if not ok then
			print("[PlayerTriggers] SyndicateBountyContracts:playerLoggedOut failed: " .. tostring(err))
		end
	end
end
