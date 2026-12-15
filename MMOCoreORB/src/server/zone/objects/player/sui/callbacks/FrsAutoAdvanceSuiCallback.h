#ifndef FRSAUTOADVANCESUICALLBACK_H_
#define FRSAUTOADVANCESUICALLBACK_H_

#include "server/zone/objects/player/sui/SuiCallback.h"
#include "server/zone/managers/frs/FrsManager.h"

class FrsAutoAdvanceSuiCallback : public SuiCallback {
	int targetRank;

public:
	FrsAutoAdvanceSuiCallback(ZoneServer* server, int rank) : SuiCallback(server) {
		targetRank = rank;
	}

	void run(CreatureObject* player, SuiBox* suiBox, uint32 eventIndex, Vector<UnicodeString>* args) {
		if (player == nullptr)
			return;

		FrsManager* frsMan = server->getFrsManager();

		if (frsMan == nullptr)
			return;

		Locker locker(player);

		bool otherPressed = args != nullptr && args->size() > 0 && Bool::valueOf(args->get(0).toString());

		if (eventIndex == 0 && !otherPressed)
			frsMan->handleAutoAdvanceAccept(player, targetRank);
		else if (otherPressed || eventIndex == 2)
			frsMan->handleAutoAdvanceDecline(player, targetRank);
		else
			frsMan->handleAutoAdvanceSuiClosed(player);
	}
};

#endif /* FRSAUTOADVANCESUICALLBACK_H_ */
