-- Dark Ranger Spawns
-- Roaming Dark Rangers on Dathomir, Dantooine, Yavin 4, Rori, Talus
-- 2 hour (7200s) respawn after killed, guaranteed to drop Advanced Field Base Kit

DarkRangerSpawns = ScreenPlay:new {
	numberOfActs = 1,
	screenplayName = "DarkRangerSpawns",
}

registerScreenPlay("DarkRangerSpawns", true)

function DarkRangerSpawns:start()
	if isZoneEnabled("dathomir") then
		spawnMobile("dathomir", "dark_ranger", 7200, -630, 0, -1590, 45, 0)
		spawnMobile("dathomir", "dark_ranger", 7200, 3200, 0, 1600, 180, 0)
	end

	if isZoneEnabled("dantooine") then
		spawnMobile("dantooine", "dark_ranger", 7200, -3600, 0, -1200, 90, 0)
		spawnMobile("dantooine", "dark_ranger", 7200, 4200, 0, 3800, 270, 0)
	end

	if isZoneEnabled("yavin4") then
		spawnMobile("yavin4", "dark_ranger", 7200, -1500, 0, -2400, 135, 0)
		spawnMobile("yavin4", "dark_ranger", 7200, 4800, 0, -1200, 0, 0)
	end

	if isZoneEnabled("rori") then
		spawnMobile("rori", "dark_ranger", 7200, -5200, 0, -2200, 180, 0)
		spawnMobile("rori", "dark_ranger", 7200, 3800, 0, 4600, 45, 0)
	end

	if isZoneEnabled("talus") then
		spawnMobile("talus", "dark_ranger", 7200, -3800, 0, 4200, 90, 0)
		spawnMobile("talus", "dark_ranger", 7200, 4400, 0, -3400, 270, 0)
	end
end
