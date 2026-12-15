-- Screenplay to spawn Mysterious Trader NPC
-- This example places the NPC in Mos Eisley on Tatooine

MysteriousTraderScreenPlay = ScreenPlay:new {
	numberOfActs = 1,
}

registerScreenPlay("MysteriousTraderScreenPlay", true)

function MysteriousTraderScreenPlay:start()
	if (isZoneEnabled("naboo")) then
		self:spawnMobiles()
	end
end

function MysteriousTraderScreenPlay:spawnMobiles()
	-- Spawn in Theed
	-- Coordinates: X = -5509, Z = 6, Y = 4396 (example coordinates in Theed)
	-- You can adjust these coordinates to your preferred location
	
	local pNpc = spawnMobile("naboo", "mysterious_trader", 0, -5509, 6, 4396, 175, 0)
	
	if (pNpc ~= nil) then
		-- NPC spawned successfully
		print("Mysterious Trader spawned in Mos Eisley")
	else
		print("Failed to spawn Mysterious Trader")
	end
end
