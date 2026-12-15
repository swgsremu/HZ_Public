/*
 * MissionTerminalImplementation.cpp
 *
 *  Created on: 03/05/11
 *      Author: polonel
 */

#include "server/zone/objects/tangible/terminal/mission/MissionTerminal.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/packets/object/ObjectMenuResponse.h"
#include "server/zone/objects/region/CityRegion.h"
#include "server/zone/managers/city/CityManager.h"
#include "server/zone/managers/city/CityRemoveAmenityTask.h"
#include "server/zone/objects/player/sessions/SlicingSession.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/managers/mission/CardinalDirection.h"

// SR2: Named constants for custom radial menu IDs
static const int RADIAL_MISSION_DIRECTION = 80;
static const int RADIAL_MISSION_DIRECTION_FIRST = 81;
static const int RADIAL_MISSION_DIRECTION_LAST = 89;
static const int RADIAL_MISSION_DIFFICULTY = 100;
static const int RADIAL_MISSION_DIFFICULTY_FIRST = 101;
static const int RADIAL_MISSION_DIFFICULTY_LAST = 105;

void MissionTerminalImplementation::fillObjectMenuResponse(ObjectMenuResponse* menuResponse, CreatureObject* player) {
	TerminalImplementation::fillObjectMenuResponse(menuResponse, player);

	ManagedReference<CityRegion*> city = player->getCityRegion().get();

	if (city != nullptr && city->isMayor(player->getObjectID()) && getParent().get() == nullptr) {

		menuResponse->addRadialMenuItem(72, 3, "@city/city:mt_remove"); // Remove

		menuResponse->addRadialMenuItem(73, 3, "@city/city:align"); // Align
		menuResponse->addRadialMenuItemToRadialID(73, 74, 3, "@city/city:north"); // North
		menuResponse->addRadialMenuItemToRadialID(73, 75, 3, "@city/city:east"); // East
		menuResponse->addRadialMenuItemToRadialID(73, 76, 3, "@city/city:south"); // South
		menuResponse->addRadialMenuItemToRadialID(73, 77, 3, "@city/city:west"); // West
	}
	// Add mission direction menu options for mission terminals
	if (getTerminalName() == "@terminal_name:terminal_mission") {
		menuResponse->addRadialMenuItem(RADIAL_MISSION_DIRECTION, 3, "@ui_radial:terminal_mission_set_direction"); // Set Mission Direction
		menuResponse->addRadialMenuItemToRadialID(RADIAL_MISSION_DIRECTION, RADIAL_MISSION_DIRECTION_FIRST,     3, "@ui_radial:terminal_mission_north"); // North
		menuResponse->addRadialMenuItemToRadialID(RADIAL_MISSION_DIRECTION, RADIAL_MISSION_DIRECTION_FIRST + 1, 3, "@ui_radial:terminal_mission_northeast"); // Northeast
		menuResponse->addRadialMenuItemToRadialID(RADIAL_MISSION_DIRECTION, RADIAL_MISSION_DIRECTION_FIRST + 2, 3, "@ui_radial:terminal_mission_east"); // East
		menuResponse->addRadialMenuItemToRadialID(RADIAL_MISSION_DIRECTION, RADIAL_MISSION_DIRECTION_FIRST + 3, 3, "@ui_radial:terminal_mission_southeast"); // Southeast
		menuResponse->addRadialMenuItemToRadialID(RADIAL_MISSION_DIRECTION, RADIAL_MISSION_DIRECTION_FIRST + 4, 3, "@ui_radial:terminal_mission_south"); // South
		menuResponse->addRadialMenuItemToRadialID(RADIAL_MISSION_DIRECTION, RADIAL_MISSION_DIRECTION_FIRST + 5, 3, "@ui_radial:terminal_mission_southwest"); // Southwest
		menuResponse->addRadialMenuItemToRadialID(RADIAL_MISSION_DIRECTION, RADIAL_MISSION_DIRECTION_FIRST + 6, 3, "@ui_radial:terminal_mission_west"); // West
		menuResponse->addRadialMenuItemToRadialID(RADIAL_MISSION_DIRECTION, RADIAL_MISSION_DIRECTION_FIRST + 7, 3, "@ui_radial:terminal_mission_northwest"); // Northwest
		menuResponse->addRadialMenuItemToRadialID(RADIAL_MISSION_DIRECTION, RADIAL_MISSION_DIRECTION_LAST,      3, "@ui_radial:terminal_mission_random"); // Random
	}

	// SR2: Mission difficulty selection for all mission terminals
	menuResponse->addRadialMenuItem(RADIAL_MISSION_DIFFICULTY, 3, "Mission Difficulty");
	menuResponse->addRadialMenuItemToRadialID(RADIAL_MISSION_DIFFICULTY, RADIAL_MISSION_DIFFICULTY_FIRST,     3, "Default");
	menuResponse->addRadialMenuItemToRadialID(RADIAL_MISSION_DIFFICULTY, RADIAL_MISSION_DIFFICULTY_FIRST + 1, 3, "Low");
	menuResponse->addRadialMenuItemToRadialID(RADIAL_MISSION_DIFFICULTY, RADIAL_MISSION_DIFFICULTY_FIRST + 2, 3, "Medium");
	menuResponse->addRadialMenuItemToRadialID(RADIAL_MISSION_DIFFICULTY, RADIAL_MISSION_DIFFICULTY_FIRST + 3, 3, "Hard");
	menuResponse->addRadialMenuItemToRadialID(RADIAL_MISSION_DIFFICULTY, RADIAL_MISSION_DIFFICULTY_LAST,      3, "Hardest");
}

int MissionTerminalImplementation::handleObjectMenuSelect(CreatureObject* player, byte selectedID) {
	ManagedReference<CityRegion*> city = player->getCityRegion().get();

	if (selectedID == 69 && player->hasSkill("combat_smuggler_slicing_01")) {
		if (isBountyTerminal())
			return 0;

		if (city != nullptr && !city->isClientRegion() && city->isBanned(player->getObjectID())) {
			player->sendSystemMessage("@city/city:banned_services"); // You are banned from using this city's services.
			return 0;
		}

		if (player->containsActiveSession(SessionFacadeType::SLICING)) {
			player->sendSystemMessage("@slicing/slicing:already_slicing");
			return 0;
		}

		if (!player->checkCooldownRecovery("slicing.terminal")) {
			StringIdChatParameter message;
			message.setStringId("@slicing/slicing:not_yet"); // You will be able to hack the network again in %DI seconds.
			message.setDI(player->getCooldownTime("slicing.terminal")->getTime() - Time().getTime());
			player->sendSystemMessage(message);
			return 0;
		}

		//Create Session
		ManagedReference<SlicingSession*> session = new SlicingSession(player);
		session->initalizeSlicingMenu(player, _this.getReferenceUnsafeStaticCast());

		return 0;

	} else if (selectedID == 72) {

		if (city != nullptr && city->isMayor(player->getObjectID())) {
			CityRemoveAmenityTask* task = new CityRemoveAmenityTask(_this.getReferenceUnsafeStaticCast(), city);
			task->execute();

			player->sendSystemMessage("@city/city:mt_removed"); // The object has been removed from the city.
		}

		return 0;

	} else if (selectedID == 74 || selectedID == 75 || selectedID == 76 || selectedID == 77) {

		CityManager* cityManager = getZoneServer()->getCityManager();
		cityManager->alignAmenity(city, player, _this.getReferenceUnsafeStaticCast(), selectedID - 74);

		return 0;

	} else if (selectedID >= RADIAL_MISSION_DIRECTION_FIRST && selectedID <= RADIAL_MISSION_DIRECTION_LAST) {
		// Handle direction menu — single switch sets both enum and display name
		CardinalDirection direction = CardinalDirection::RANDOM;
		String directionName = "Random";

		switch (selectedID) {
			case RADIAL_MISSION_DIRECTION_FIRST:     direction = CardinalDirection::NORTH;     directionName = "North"; break;
			case RADIAL_MISSION_DIRECTION_FIRST + 1: direction = CardinalDirection::NORTHEAST; directionName = "Northeast"; break;
			case RADIAL_MISSION_DIRECTION_FIRST + 2: direction = CardinalDirection::EAST;      directionName = "East"; break;
			case RADIAL_MISSION_DIRECTION_FIRST + 3: direction = CardinalDirection::SOUTHEAST; directionName = "Southeast"; break;
			case RADIAL_MISSION_DIRECTION_FIRST + 4: direction = CardinalDirection::SOUTH;     directionName = "South"; break;
			case RADIAL_MISSION_DIRECTION_FIRST + 5: direction = CardinalDirection::SOUTHWEST; directionName = "Southwest"; break;
			case RADIAL_MISSION_DIRECTION_FIRST + 6: direction = CardinalDirection::WEST;      directionName = "West"; break;
			case RADIAL_MISSION_DIRECTION_FIRST + 7: direction = CardinalDirection::NORTHWEST; directionName = "Northwest"; break;
			case RADIAL_MISSION_DIRECTION_LAST:      direction = CardinalDirection::RANDOM;    directionName = "Random"; break;
		}

		// Store the selected direction in the player's screenPlayData
		Reference<PlayerObject*> ghost = player->getSlottedObject("ghost").castTo<PlayerObject*>();
		if (ghost != nullptr) {
			ghost->setScreenPlayData("mission", "mission_direction", String::valueOf((int)direction));
		}

		player->sendSystemMessage("Mission direction set to: " + directionName);
		return 0;

	// SR2: Handle mission difficulty selection
	} else if (selectedID >= RADIAL_MISSION_DIFFICULTY_FIRST && selectedID <= RADIAL_MISSION_DIFFICULTY_LAST) {
		Reference<PlayerObject*> ghost = player->getSlottedObject("ghost").castTo<PlayerObject*>();
		if (ghost != nullptr) {
			String diffValue, diffName;
			switch (selectedID) {
				case RADIAL_MISSION_DIFFICULTY_FIRST:     diffValue = MissionDifficulty::DEFAULT; diffName = "Default"; break;
				case RADIAL_MISSION_DIFFICULTY_FIRST + 1: diffValue = MissionDifficulty::LOW;     diffName = "Low"; break;
				case RADIAL_MISSION_DIFFICULTY_FIRST + 2: diffValue = MissionDifficulty::MEDIUM;  diffName = "Medium"; break;
				case RADIAL_MISSION_DIFFICULTY_FIRST + 3: diffValue = MissionDifficulty::HARD;    diffName = "Hard"; break;
				case RADIAL_MISSION_DIFFICULTY_LAST:      diffValue = MissionDifficulty::HARDEST; diffName = "Hardest"; break;
			}
			ghost->setScreenPlayData("mission", "mission_difficulty", diffValue);
			player->sendSystemMessage("Mission difficulty set to: " + diffName);
		}
		return 0;
	}

	return TangibleObjectImplementation::handleObjectMenuSelect(player, selectedID);
}

String MissionTerminalImplementation::getTerminalName() {
	String name = "@terminal_name:terminal_mission";

	if (terminalType == "artisan" || terminalType == "entertainer" || terminalType == "bounty" || terminalType == "imperial" || terminalType == "rebel" || terminalType == "scout")
		name = name + "_" + terminalType;

	return name;
}
