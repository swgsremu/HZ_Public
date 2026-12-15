/*
 * 				Copyright <SWGEmu>
		See file COPYING for copying conditions. */

#ifndef DROIDMEDICALGMODULEDATACOMPONENT_H_
#define DROIDMEDICALGMODULEDATACOMPONENT_H_

#include "BaseDroidModuleComponent.h"
#include "server/zone/managers/director/ScreenPlayTask.h"

namespace server {
namespace zone {
namespace objects {
namespace tangible {
namespace components {
namespace droid {

class DroidMedicalModuleDataComponent : public BaseDroidModuleComponent {

protected:
	int rating;

private:
	// Tracks the in-flight buff-droid barker bootstrap task so onStore can
	// cancel it. Without this every onCall queues a fresh scheduler entry
	// that survives the droid going back to the datapad.
	Reference<ScreenPlayTask*> activeBarkerTask;

public:
	DroidMedicalModuleDataComponent();
	~DroidMedicalModuleDataComponent();
	String getModuleName() const;
	void initializeTransientMembers();
	void fillAttributeList(AttributeListMessage* msg, CreatureObject* droid);
	void loadSkillMods(CreatureObject* player);
	void unloadSkillMods(CreatureObject* player);
	bool skillsByRange() { return true;}
	int getBatteryDrain() { return 0;}
	String toString() const;
	// crafting droid module specific
	void onCall();
	void onStore();
	bool isStackable() { return true; }
	void copy(BaseDroidModuleComponent* other);
	void addToStack(BaseDroidModuleComponent* other);
	void updateCraftingValues(CraftingValues* values, bool firstUpdate);
	int getMedicalRating();
	void fillObjectMenuResponse(SceneObject* droidObject, ObjectMenuResponse* menuResponse, CreatureObject* player);
	int handleObjectMenuSelect(CreatureObject* player, byte selectedID, PetControlDevice* controller);
};

} // droid
} // components
} // tangible
} // objects
} // zone
} // server
using namespace server::zone::objects::tangible::components::droid;

#endif /* DROIDMEDICALGMODULEDATACOMPONENT_H_ */
