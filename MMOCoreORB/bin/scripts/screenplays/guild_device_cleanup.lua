-- Guild Control Device cleanup is handled in C++ by GuildManager::removeGuildControlDevice()
-- Called automatically on leaveGuild() and kickMember()
-- This file is kept as a no-op to avoid breaking screenplays.lua includes

guild_device_cleanup = ScreenPlay:new {
    numberOfActs = 1,
}

registerScreenPlay("guild_device_cleanup", true)

function guild_device_cleanup:start()
end
