/*
 * 				Copyright <SWGEmu>
		See file COPYING for copying conditions. */

#ifndef DROIDHARVESTMODULEDATACOMPONENT_H_
#define DROIDHARVESTMODULEDATACOMPONENT_H_

#include "BaseDroidModuleComponent.h"
#include "server/zone/objects/tangible/components/droid/DroidHarvestObserver.h"

namespace server {
namespace zone {
namespace objects {
namespace tangible {
namespace components {
namespace droid {


class DroidHarvestModuleDataComponent : public BaseDroidModuleComponent {

protected:
	float harvestBonus;
	int interest;
	bool active;
	bool milkChanneling;
	uint32 milkChannelId;
	ManagedReference<DroidHarvestObserver*> observer;
	Vector<uint64> harvestTargets;
public:
	enum {
		INTEREST_RANDOM,
		INTEREST_BONE,
		INTEREST_MEAT,
		INTEREST_HIDE,
		INTEREST_MILK
	};

	DroidHarvestModuleDataComponent();
	~DroidHarvestModuleDataComponent();

	String getModuleName() const;
	void initializeTransientMembers();
	void fillAttributeList(AttributeListMessage* msg, CreatureObject* droid);
	void fillObjectMenuResponse(SceneObject* droidObject, ObjectMenuResponse* menuResponse, CreatureObject* player);
	int handleObjectMenuSelect(CreatureObject* player, byte selectedID, PetControlDevice* controller);
	int getBatteryDrain();
	void deactivate(bool onStore = false);
	bool activate();
	String toString() const;
	void onCall();

	int getHarvestInterest() {
		return interest;
	}

	void onStore();
	void setHarvestInterest(CreatureObject* player, int option);
	void updateCraftingValues(CraftingValues* values, bool firstUpdate);
	void setActive(bool newActive);

	bool isActive() {
		return active;
	}

	float getHarvestPower(){
		return harvestBonus;
	}

	virtual bool isStackable() {
		return true;
	}

	virtual void addToStack(BaseDroidModuleComponent* other);
	virtual void copy(BaseDroidModuleComponent* other);
	void creatureHarvestCheck(CreatureObject* target);

	bool hasMoreTargets() {
		return harvestTargets.size() > 0;
	}

	bool addHarvestTarget(uint64 target, bool first = false) {
		if (harvestTargets.contains(target))
			return false;

		if (first)
			harvestTargets.add(0,target);
		else
			harvestTargets.add(target);

		return true;
	}

	void removeHarvestTarget(uint64 target) {
		harvestTargets.remove(target);
	}

	void clearHarvestTargets() {
		harvestTargets.removeAll(0, 10);
	}

	// One live creature is milked at a time. The id lets a finished or cancelled
	// 5-second channel ignore a newer one.
	uint32 startMilkChannel() {
		milkChanneling = true;
		return ++milkChannelId;
	}

	void finishMilkChannel(uint32 id) {
		if (id == milkChannelId)
			milkChanneling = false;
	}

	void invalidateMilkChannel() {
		milkChanneling = false;
		++milkChannelId;
	}

	bool isMilkChanneling() const {
		return milkChanneling;
	}

	uint32 getMilkChannelId() const {
		return milkChannelId;
	}

	uint64 getNextHarvestTarget() {
		uint64 harvTar = 0;

		if (harvestTargets.size() > 0) {
			harvTar = harvestTargets.get(0);
			harvestTargets.remove(0);
		}

		return harvTar;
	}
};


} // droid
} // components
} // tangible
} // objects
} // zone
} // server
using namespace server::zone::objects::tangible::components::droid;
#endif /* DROIDHARVESTMODULEDATACOMPONENT_H_ */
