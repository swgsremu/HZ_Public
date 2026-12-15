/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.
*/

#include "server/zone/managers/mission/AutoBountyHunterObserver.h"

#include "engine/core/Core.h"
#include "server/zone/managers/mission/AutoBountyHunterHunt.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "templates/params/ObserverEventType.h"

int AutoBountyHunterObserverImplementation::notifyObserverEvent(unsigned int eventType, Observable* observable, ManagedObject* arg1, int64 arg2) {
	if (eventType != ObserverEventType::PLAYERKILLED && eventType != ObserverEventType::OBJECTDESTRUCTION && eventType != ObserverEventType::CREATUREDESPAWNED)
		return 0;

	CreatureObject* creature = cast<CreatureObject*>(observable);

	if (creature == nullptr)
		return 0;

	auto zoneServer = creature->getZoneServer();

	if (zoneServer == nullptr)
		return 0;

	ManagedReference<MissionManager*> missionManager = zoneServer->getMissionManager();
	ManagedReference<ZoneServer*> serverRef = zoneServer;
	uint64 capturedTarget = targetId;
	uint64 capturedHunter = hunterId;
	uint64 killerId = arg1 != nullptr ? arg1->_getObjectID() : 0;
	int capturedEvent = eventType;

	Core::getTaskManager()->executeTask([missionManager, serverRef, capturedTarget, capturedHunter, capturedEvent, killerId]() {
		AutoBountyHunterHunt::handleEvent(missionManager, serverRef, capturedTarget, capturedHunter, capturedEvent, killerId);
	}, "AutoBountyHunterEvent");

	return 0;
}
