/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.
*/

#ifndef AUTOBOUNTYHUNTERHUNT_H_
#define AUTOBOUNTYHUNTERHUNT_H_

#include "engine/core/Task.h"
#include "server/zone/ZoneServer.h"
#include "server/zone/managers/mission/MissionManager.h"

class AutoBountyHunterTask : public Task {
	ManagedWeakReference<MissionManager*> managerRef;
	ManagedWeakReference<ZoneServer*> serverRef;
	bool repeat;

public:
	AutoBountyHunterTask(MissionManager* manager, ZoneServer* server, bool repeating) {
		managerRef = manager;
		serverRef = server;
		repeat = repeating;
		setCustomTaskQueue("slowQueue");
	}

	void run();
};

class AutoBountyHunterHunt {
public:
	static void start(MissionManager* manager, ZoneServer* server);
	static void scheduleSoon(MissionManager* manager, ZoneServer* server);
	static void stampListedAsync(ZoneServer* server, uint64 targetId);
	static void onBountyRemoved(ZoneServer* server, MissionManager* manager, uint64 targetId);
	static void run(MissionManager* manager, ZoneServer* server);
	static void handleEvent(MissionManager* manager, ZoneServer* server, uint64 targetId, uint64 hunterId, int eventType, uint64 killerId);
};

#endif
