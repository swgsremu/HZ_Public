#include "../CommandConfigManager.h"
#include "server/zone/srcustom/objects/creatures/commands/PackupStructureCommand.h"
#include "server/zone/srcustom/objects/creatures/commands/AutoInviteCommand.h"
#include "server/zone/srcustom/objects/creatures/commands/DemoteLeaderCommand.h"
#include "server/zone/srcustom/objects/creatures/commands/ForceWardCommand.h"
#include "server/zone/srcustom/objects/creatures/commands/InstallBazaarTerminalCommand.h"
#include "server/zone/srcustom/objects/creatures/commands/WipeJabbaCaveCommand.h"

using namespace server::zone::managers::objectcontroller::command;

/**
 * @brief Registers custom SR commands.
 *
 * This method is intended to register any custom commands specific
 * to the Sentinels Republic. It should be implemented to add the
 * custom commands to the command processing system.
 */
void CommandConfigManager::registerSrCommands() {
	commandFactory.registerCommand<PackupStructureCommand>(String("packupstructure").toLowerCase());
	commandFactory.registerCommand<AutoInviteCommand>(String("autoinvite").toLowerCase());
	commandFactory.registerCommand<AutoInviteCommand>(String("autogroupinvite").toLowerCase());
	commandFactory.registerCommand<DemoteLeaderCommand>(String("demoteleader").toLowerCase());

	// ExtractionMod -- Force Ward (Force Powers master defensive self-buff).
	commandFactory.registerCommand<ForceWardCommand>(String("forceward").toLowerCase());
	commandFactory.registerCommand<InstallBazaarTerminalCommand>(String("installbazaarterminal").toLowerCase());
	commandFactory.registerCommand<WipeJabbaCaveCommand>(String("wipejabbacave").toLowerCase());
}

/**
 * @brief Adds custom SR commands to the slashCommands dispatch list.
 *
 * Commands that have no entry in command_tables_shared.iff (or its ground/space
 * siblings) must be inserted manually so the client's CRC-based dispatch can
 * find them. Called from registerSpecialCommands() after slashCommands is set.
 */
void CommandConfigManager::registerSpecialSrCommands() {
	createCommand(String("demoteleader").toLowerCase());

	// ExtractionMod -- Force Ward: no server command_table row; the buff config lives
	// in the ForceWardCommand class. characterAbility "forceward" gates firing on the
	// ability granted to Force Powers masters in awardSkill.
	QueueCommand* forceWard = createCommand(String("forceward").toLowerCase());

	if (forceWard != nullptr)
		forceWard->setCharacterAbility("forceward");

	QueueCommand* installBazaar = createCommand(String("installbazaarterminal").toLowerCase());

	if (installBazaar != nullptr)
		installBazaar->setCharacterAbility("installmissionterminal");

	createCommand(String("wipejabbacave").toLowerCase());
}
