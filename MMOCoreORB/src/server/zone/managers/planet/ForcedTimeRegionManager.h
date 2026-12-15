/*
 * ForcedTimeRegionManager.h
 *
 * Rectangular world regions where players are sent a fixed galactic time
 * instead of the zone clock, letting screenplays pin an area to a time of day
 * (e.g. permanent night for a city event).
 */

#ifndef FORCEDTIMEREGIONMANAGER_H_
#define FORCEDTIMEREGIONMANAGER_H_

#include <vector>

#include "engine/engine.h"
#include "engine/util/Singleton.h"

class ForcedTimeRegionManager : public Singleton<ForcedTimeRegionManager>, public Logger, public Object {
	struct ForcedTimeRegion {
		String key;
		String zoneName;
		float minX;
		float minY;
		float maxX;
		float maxY;
		int64 galacticTime;
	};

	std::vector<ForcedTimeRegion> regions;
	mutable Mutex regionMutex;

public:
	ForcedTimeRegionManager() {
		setLoggingName("ForcedTimeRegionManager");
	}

	void setRegion(const String& key, const String& zoneName, float x1, float y1, float x2, float y2, int64 galacticTime) {
		Locker locker(&regionMutex);

		ForcedTimeRegion region;
		region.key = key;
		region.zoneName = zoneName;
		region.minX = Math::min(x1, x2);
		region.minY = Math::min(y1, y2);
		region.maxX = Math::max(x1, x2);
		region.maxY = Math::max(y1, y2);
		region.galacticTime = galacticTime;

		for (auto& existing : regions) {
			if (existing.key == key) {
				existing = region;
				return;
			}
		}

		regions.push_back(region);
	}

	bool removeRegion(const String& key) {
		Locker locker(&regionMutex);

		for (auto it = regions.begin(); it != regions.end(); ++it) {
			if (it->key == key) {
				regions.erase(it);
				return true;
			}
		}

		return false;
	}

	/**
	 * @return the forced galactic time at the given world position, or -1 if no region applies
	 */
	int64 getForcedTime(const String& zoneName, float x, float y) const {
		Locker locker(&regionMutex);

		for (const auto& region : regions) {
			if (region.zoneName == zoneName && x >= region.minX && x <= region.maxX && y >= region.minY && y <= region.maxY) {
				return region.galacticTime;
			}
		}

		return -1;
	}
};

#endif /* FORCEDTIMEREGIONMANAGER_H_ */
