/*
 * LairSpawn.h
 *
 *  Created on: 11/12/2011
 *      Author: victor
 */

#ifndef LAIRSPAWN_H_
#define LAIRSPAWN_H_

#include "engine/engine.h"

namespace server {
namespace zone {
namespace managers {
namespace creature {

	class LairSpawn : public Object {
	protected:
		int spawnLimit;
		int minDifficulty;
		int maxDifficulty;
		int numberToSpawn;
		int weighting;
		float size;

		// SR2: destroy mission overrides (0 / false = stock behavior)
		int missionReward;
		bool hardestOnly;
		bool combatLevelFromMobiles;

		String lairTemplateName;

	public:
		LairSpawn() : Object() {
			spawnLimit = -1;
			minDifficulty = 1;
			maxDifficulty = 1;
			numberToSpawn = 0;
			weighting = 1;
			size = 25;
			missionReward = 0;
			hardestOnly = false;
			combatLevelFromMobiles = false;
		}

		LairSpawn(const LairSpawn& sp) : Object() {
			spawnLimit = sp.spawnLimit;
			minDifficulty = sp.minDifficulty;
			maxDifficulty = sp.maxDifficulty;
			numberToSpawn = sp.numberToSpawn;
			weighting = sp.weighting;
			size = sp.size;
			missionReward = sp.missionReward;
			hardestOnly = sp.hardestOnly;
			combatLevelFromMobiles = sp.combatLevelFromMobiles;

			lairTemplateName = sp.lairTemplateName;
		}

		LairSpawn& operator=(const LairSpawn& sp) {
			if (this == &sp)
				return *this;

			spawnLimit = sp.spawnLimit;
			minDifficulty = sp.minDifficulty;
			maxDifficulty = sp.maxDifficulty;
			numberToSpawn = sp.numberToSpawn;
			weighting = sp.weighting;
			size = sp.size;
			missionReward = sp.missionReward;
			hardestOnly = sp.hardestOnly;
			combatLevelFromMobiles = sp.combatLevelFromMobiles;

			lairTemplateName = sp.lairTemplateName;

			return *this;
		}

		void readObject(LuaObject& obj) {
			spawnLimit = obj.getIntField("spawnLimit");
			minDifficulty = obj.getIntField("minDifficulty");
			maxDifficulty = obj.getIntField("maxDifficulty");
			numberToSpawn = obj.getIntField("numberToSpawn");
			weighting = obj.getIntField("weighting");
			size = obj.getFloatField("size");
			missionReward = obj.getIntField("missionReward");
			hardestOnly = obj.getBooleanField("hardestOnly");
			combatLevelFromMobiles = obj.getBooleanField("combatLevelFromMobiles");
			lairTemplateName = obj.getStringField("lairTemplateName");
		}

		int getSpawnLimit() const {
			return spawnLimit;
		}

		int getMinDifficulty() const {
			return minDifficulty;
		}

		int getMaxDifficulty() const {
			return maxDifficulty;
		}

		int getNumberToSpawn() const {
			return numberToSpawn;
		}

		int getWeighting() const {
			return weighting;
		}

		float getSize() const {
			return size;
		}

		int getMissionReward() const {
			return missionReward;
		}

		bool isHardestOnly() const {
			return hardestOnly;
		}

		bool usesMobileCombatLevel() const {
			return combatLevelFromMobiles;
		}

		const String& getLairTemplateName() const {
			return lairTemplateName;
		}
	};

}
}
}
}

using namespace server::zone::managers::creature;


#endif /* LAIRSPAWN_H_ */
