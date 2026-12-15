#ifndef ADMINCOMMANDWHITELIST_H_
#define ADMINCOMMANDWHITELIST_H_

#include "system/lang.h"
#include <unordered_set>

class AdminCommandWhitelist {
private:
	static std::unordered_set<std::string> whitelistedCommands;
	static bool initialized;

public:
	static void initialize() {
		if (initialized) return;
		
		// Core Administration
		whitelistedCommands.insert("admin");
		
		// Teleportation & Movement
		whitelistedCommands.insert("teleport");
		whitelistedCommands.insert("teleportto");
		whitelistedCommands.insert("teleportTarget");
		whitelistedCommands.insert("goto");
		whitelistedCommands.insert("planetWarp");
		whitelistedCommands.insert("planetWarpTarget");
		
		// Player Management
		whitelistedCommands.insert("findPlayer");
		whitelistedCommands.insert("findObject");
		whitelistedCommands.insert("kick");
		whitelistedCommands.insert("killPlayer");
		whitelistedCommands.insert("kill");
		whitelistedCommands.insert("gmRevive");
		whitelistedCommands.insert("freezePlayer");
		whitelistedCommands.insert("unfreezePlayer");
		whitelistedCommands.insert("setSpeed");
		whitelistedCommands.insert("setspeed");
		whitelistedCommands.insert("invulnerable");
		
		// Player State & Attributes
		whitelistedCommands.insert("setFaction");
		whitelistedCommands.insert("setFactionStanding");
		whitelistedCommands.insert("setRank");
		whitelistedCommands.insert("getRank");
		whitelistedCommands.insert("setTEF");
		whitelistedCommands.insert("showFactionInformation");
		whitelistedCommands.insert("editAppearance");
		whitelistedCommands.insert("editStats");
		whitelistedCommands.insert("setPlayerAppearance");
		whitelistedCommands.insert("setPlayerState");
		whitelistedCommands.insert("setFirstName");
		whitelistedCommands.insert("setLastName");
		whitelistedCommands.insert("setBiographyAdmin");
		
		// Skills & Experience
		whitelistedCommands.insert("grantSkill");
		whitelistedCommands.insert("revokeSkill");
		whitelistedCommands.insert("setExperience");
		whitelistedCommands.insert("maxStats");
		whitelistedCommands.insert("maxCombatAbility");
		
		// Credits & Economy
		whitelistedCommands.insert("credits");
		whitelistedCommands.insert("money");
		whitelistedCommands.insert("editBank");
		whitelistedCommands.insert("editBankAccount");
		whitelistedCommands.insert("adjustLotCount");
		
		// Badges & Titles
		whitelistedCommands.insert("grantBadge");
		whitelistedCommands.insert("revokeBadge");
		whitelistedCommands.insert("grantTitle");
		
		// Account Management
		whitelistedCommands.insert("getAccountInfo");
		whitelistedCommands.insert("getPlayerId");
		whitelistedCommands.insert("getStationName");
		whitelistedCommands.insert("addAllowedPlayer");
		whitelistedCommands.insert("addBannedPlayer");
		whitelistedCommands.insert("removeAllowedPlayer");
		whitelistedCommands.insert("removeBannedPlayer");
		whitelistedCommands.insert("unCityBan");
		
		// Jedi Management
		whitelistedCommands.insert("gmForceRank");
		whitelistedCommands.insert("gmFsVillage");
		whitelistedCommands.insert("gmfsvillage");
		whitelistedCommands.insert("gmJediState");
		whitelistedCommands.insert("grantPadawanTrialsEligibility");
		whitelistedCommands.insert("overridePadawanTrialsEligibility");
		whitelistedCommands.insert("resetJedi");
		
		// Quest Management
		whitelistedCommands.insert("listActiveQuests");
		whitelistedCommands.insert("listCompletedQuests");
		whitelistedCommands.insert("activateQuest");
		whitelistedCommands.insert("completeQuest");
		whitelistedCommands.insert("deactivateQuest");
		whitelistedCommands.insert("clearCompletedQuest");
		
		// Spawning & NPCs
		whitelistedCommands.insert("createCreature");
		whitelistedCommands.insert("createNPC");
		whitelistedCommands.insert("createMissionElement");
		whitelistedCommands.insert("createSpawningElement");
		whitelistedCommands.insert("createSpawningElementWithDifficulty");
		whitelistedCommands.insert("setName");
		whitelistedCommands.insert("setHue");
		whitelistedCommands.insert("spawnStatus");
		whitelistedCommands.insert("getSpawnDelays");
		whitelistedCommands.insert("setMaximumSpawnTime");
		whitelistedCommands.insert("setMinimumSpawnTime");
		whitelistedCommands.insert("showSpawnRegion");
		whitelistedCommands.insert("startSpawner");
		whitelistedCommands.insert("startTargetSpawner");
		whitelistedCommands.insert("stopSpawner");
		whitelistedCommands.insert("stopTargetSpawner");
		
		// Server Administration
		whitelistedCommands.insert("broadcast");
		whitelistedCommands.insert("broadcastArea");
		whitelistedCommands.insert("broadcastGalaxy");
		whitelistedCommands.insert("broadcastPlanet");
		whitelistedCommands.insert("listGuilds");
		whitelistedCommands.insert("cityInfo");
		whitelistedCommands.insert("resendLoginMessageToAll");
		whitelistedCommands.insert("setLoginMessage");
		whitelistedCommands.insert("setLoginTitle");
		whitelistedCommands.insert("setPlanetLimit");
		
		// Items & Objects
		whitelistedCommands.insert("object");
		whitelistedCommands.insert("generateCraftedItem");
		whitelistedCommands.insert("wipeItems");
		whitelistedCommands.insert("emptyMailTarget");
		whitelistedCommands.insert("searchCorpse");
		
		// Debugging & Development
		whitelistedCommands.insert("aiIgnore");
		whitelistedCommands.insert("dumpTargetInformation");
		whitelistedCommands.insert("dumpZoneInformation");
		whitelistedCommands.insert("getObjVars");
		whitelistedCommands.insert("getGameTime");
		whitelistedCommands.insert("snoop");
		whitelistedCommands.insert("harmful");
		whitelistedCommands.insert("harmless");
		
		// Resources & Crafting
		whitelistedCommands.insert("gmCreateClassResource");
		whitelistedCommands.insert("gmCreateSpecificResource");
		whitelistedCommands.insert("resource");
		whitelistedCommands.insert("craft");
		whitelistedCommands.insert("manufacture");
		whitelistedCommands.insert("initializeComponent");
		
		// System Commands
		whitelistedCommands.insert("database");
		whitelistedCommands.insert("destroy");
		whitelistedCommands.insert("lag");
		whitelistedCommands.insert("script");
		whitelistedCommands.insert("server");
		whitelistedCommands.insert("combat");
		whitelistedCommands.insert("forceCommand");
		
		// Veteran Rewards
		whitelistedCommands.insert("clearVeteranReward");
		whitelistedCommands.insert("hasVeteranReward");
		whitelistedCommands.insert("setVeteranReward");
		whitelistedCommands.insert("setVeteranRewardTimeCs");
		
		initialized = true;
	}
	
	static bool shouldLogCommand(const std::string& commandName) {
		if (!initialized) {
			initialize();
		}
		
		// Remove leading slash if present
		std::string cleanCommand = commandName;
		if (!cleanCommand.empty() && cleanCommand[0] == '/') {
			cleanCommand = cleanCommand.substr(1);
		}
		
		// Explicitly exclude non-admin commands
		if (cleanCommand == "spatialchatinternal" || 
		    cleanCommand == "requestquesttimersandcounters" ||
		    cleanCommand == "socialinternal" ||
		    cleanCommand == "spatialchatinternal" ||
		    cleanCommand == "socialinternal" ||
		    cleanCommand == "addignore" ||
		    cleanCommand == "removeignore" ||
		    cleanCommand.find("internal") != std::string::npos) {
			return false;
		}
		
		// Check if command is in whitelist
		return whitelistedCommands.find(cleanCommand) != whitelistedCommands.end();
	}
	
	static bool shouldLogCommand(const String& commandName) {
		return shouldLogCommand(std::string(commandName.toCharArray()));
	}
};

// Static member initialization
std::unordered_set<std::string> AdminCommandWhitelist::whitelistedCommands;
bool AdminCommandWhitelist::initialized = false;

#endif // ADMINCOMMANDWHITELIST_H_