/*
				Copyright <SWGEmu>
		See file COPYING for copying conditions.*/

#ifndef DROIDPLAYBACKBUFFTASK_H_
#define DROIDPLAYBACKBUFFTASK_H_

#include "server/zone/objects/creature/ai/DroidObject.h"
#include "server/zone/objects/tangible/components/droid/DroidPlaybackModuleDataComponent.h"

namespace server {
namespace zone {
namespace objects {
namespace creature {
namespace events {

/**
 * SR2: drives entertainer buff accumulation for a droid playing back a recorded
 * track.
 *
 * Kept separate from DroidPlaybackTask on purpose. That task is a 10 second
 * power/posture watchdog and its cadence is not something the buff math should
 * inherit — the accumulation rate has to match EntertainingSession's 3 second
 * tick or listeners would take three times as long to reach a full buff.
 */
class DroidPlaybackBuffTask : public Task {

	Reference<DroidPlaybackModuleDataComponent*> module;

public:
	// Matches EntertainingSessionImplementation::startTickTask(), so a droid
	// builds a buff at exactly the rate a live musician does.
	static const int TICK_MS = 3000;

	DroidPlaybackBuffTask(DroidPlaybackModuleDataComponent* module) : Task() {
		this->module = module;
	}

	void run() {
		if (module == nullptr)
			return;

		ManagedReference<DroidObject*> droid = module->getDroidObject();

		if (droid == nullptr)
			return;

		{
			Locker locker(droid);

			if (!module->isPlayingMusic() || droid->isDead() || droid->isIncapacitated() || !droid->hasPower()) {
				droid->removePendingTask("droid_playback_buff");
				return;
			}
		}

		// Does its own locking; deliberately called outside the droid lock above
		// so it can cross-lock listeners when granting on the way out of range.
		module->tickListenerBuffs();

		Locker locker(droid);

		droid->addPendingTask("droid_playback_buff", this, TICK_MS);
	}
};

} // events
} // creature
} // objects
} // zone
} // server

using namespace server::zone::objects::creature::events;

#endif /*DROIDPLAYBACKBUFFTASK_H_*/
