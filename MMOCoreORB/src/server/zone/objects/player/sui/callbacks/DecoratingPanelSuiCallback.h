/*
 * DecoratingPanelSuiCallback.h
 *
 * Handles the Decorating Mode action panel and the item-picker re-target list.
 * Both window types share this callback; we branch on suiBox->getWindowType().
 *
 * The run() body lives in the .cpp because it calls DecorateCommand's static
 * helpers, and DecorateCommand in turn instantiates this callback. Splitting
 * the definition breaks the cycle.
 */

#ifndef DECORATINGPANELSUICALLBACK_H_
#define DECORATINGPANELSUICALLBACK_H_

#include "server/zone/objects/player/sui/SuiCallback.h"
#include "server/zone/objects/creature/CreatureObject.h"

class DecoratingPanelSuiCallback : public SuiCallback {
public:
	DecoratingPanelSuiCallback(ZoneServer* serv) : SuiCallback(serv) {
	}

	void run(CreatureObject* player, SuiBox* suiBox, uint32 eventIndex, Vector<UnicodeString>* args);
};

#endif /* DECORATINGPANELSUICALLBACK_H_ */
