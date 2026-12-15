/*
 * ForcedWeatherRegionManager.h
 *
 * Rectangular world regions where players are sent a fixed weather index
 * (0 clear .. 4 extreme) instead of the planet weather, letting screenplays
 * pin an area to a weather condition (e.g. a snow shower over a city event).
 * The client picks the visual effect for the index from the planet's
 * environment table, and screenplays pair this with spawned particle
 * objects when they need a specific look (falling snow on Naboo).
 */

#ifndef FORCEDWEATHERREGIONMANAGER_H_
#define FORCEDWEATHERREGIONMANAGER_H_

#include <vector>

#include "engine/engine.h"
#include "engine/util/Singleton.h"

class ForcedWeatherRegionManager : public Singleton<ForcedWeatherRegionManager>, public Logger, public Object {
	struct ForcedWeatherRegion {
		String key;
		String zoneName;
		float minX;
		float minY;
		float maxX;
		float maxY;
		int weather;
	};

	std::vector<ForcedWeatherRegion> regions;
	mutable Mutex regionMutex;

public:
	ForcedWeatherRegionManager() {
		setLoggingName("ForcedWeatherRegionManager");
	}

	void setRegion(const String& key, const String& zoneName, float x1, float y1, float x2, float y2, int weather) {
		Locker locker(&regionMutex);

		ForcedWeatherRegion region;
		region.key = key;
		region.zoneName = zoneName;
		region.minX = Math::min(x1, x2);
		region.minY = Math::min(y1, y2);
		region.maxX = Math::max(x1, x2);
		region.maxY = Math::max(y1, y2);
		region.weather = Math::max(0, Math::min(4, weather));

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
	 * @return the forced weather index at the given world position, or -1 if no region applies
	 */
	int getForcedWeather(const String& zoneName, float x, float y) const {
		Locker locker(&regionMutex);

		for (const auto& region : regions) {
			if (region.zoneName == zoneName && x >= region.minX && x <= region.maxX && y >= region.minY && y <= region.maxY) {
				return region.weather;
			}
		}

		return -1;
	}
};

#endif /* FORCEDWEATHERREGIONMANAGER_H_ */
