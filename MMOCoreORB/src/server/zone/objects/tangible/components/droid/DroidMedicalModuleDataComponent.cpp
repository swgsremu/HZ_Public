/*
 * 				Copyright <SWGEmu>
		See file COPYING for copying conditions. */

#include "DroidMedicalModuleDataComponent.h"
#include "server/zone/objects/tangible/component/droid/DroidComponent.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/creature/ai/DroidObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/packets/object/ObjectMenuResponse.h"
#include "server/zone/objects/tangible/pharmaceutical/EnhancePack.h"
#include "server/zone/objects/tangible/consumable/Consumable.h"
#include "server/zone/objects/intangible/PetControlDevice.h"
#include "server/zone/objects/tangible/pharmaceutical/WoundPack.h"
#include "server/zone/managers/director/DirectorManager.h"
#include "server/zone/managers/director/ScreenPlayTask.h"

DroidMedicalModuleDataComponent::DroidMedicalModuleDataComponent() {
	setLoggingName("DroidMedicalModule");
	rating = 0;
}

DroidMedicalModuleDataComponent::~DroidMedicalModuleDataComponent() {

}

String DroidMedicalModuleDataComponent::getModuleName() const {
	return String("medical_module");
}

void DroidMedicalModuleDataComponent::initializeTransientMembers() {
	DroidComponent* droidComponent = cast<DroidComponent*>(getParent());
	if (droidComponent == nullptr) {
		info("droidComponent was null");
		return;
	}
	if(droidComponent->hasKey( "medical_module")) {
		rating = droidComponent->getAttributeValue( "medical_module");
	}
}

void DroidMedicalModuleDataComponent::updateCraftingValues(CraftingValues* values, bool firstUpdate) {
	rating = values->getCurrentValue("medical_module");
}

int DroidMedicalModuleDataComponent::getMedicalRating() {
	switch(rating) {
		case 1:
		case 2:
			return 55;
		case 3:
		case 4:
			return 65;
		case 5:
		case 6:
			return 75;
		case 7:
		case 8:
			return 85;
		case 9:
		case 10:
			return 100;
	}
	return 110;
}
void DroidMedicalModuleDataComponent::fillAttributeList(AttributeListMessage* alm, CreatureObject* droid) {
	// convert module rating to actual rating
	alm->insertAttribute( "medical_module", getMedicalRating() );
}

String DroidMedicalModuleDataComponent::toString() const {
	return BaseDroidModuleComponent::toString();
}

void DroidMedicalModuleDataComponent::addToStack(BaseDroidModuleComponent* other) {
	DroidMedicalModuleDataComponent* otherModule = cast<DroidMedicalModuleDataComponent*>(other);
	if(otherModule == nullptr)
		return;
	rating = rating + otherModule->rating;
	DroidComponent* droidComponent = cast<DroidComponent*>(getParent());
	if (droidComponent != nullptr)
		droidComponent->changeAttributeValue("medical_module",(float)rating);
}

void DroidMedicalModuleDataComponent::copy(BaseDroidModuleComponent* other) {
	DroidMedicalModuleDataComponent* otherModule = cast<DroidMedicalModuleDataComponent*>(other);
	if(otherModule == nullptr)
		return;
	rating = otherModule->rating;
	DroidComponent* droidComponent = cast<DroidComponent*>(getParent());
	if (droidComponent != nullptr)
		droidComponent->addProperty("medical_module",(float)rating,0,"exp_effectiveness");
}

void DroidMedicalModuleDataComponent::onCall() {
	// SR2: Make medical droids conversable for buff vendor system
	ManagedReference<DroidObject*> droid = getDroidObject();
	if (droid == nullptr)
		return;

	// SR2: Only SURGICAL chassis become buff-vendor droids. A medical module on
	// any other chassis still grants the private_medical_rating skill mod via
	// loadSkillMods(), but the droid stays a normal pet.
	if (droid->getSpecies() != DroidObject::SURGICAL) {
		// Reconcile non-SURGICAL droids that were turned into buff bots before
		// this gate existed. Four pieces of state are persisted by the original
		// buff-bot setup:
		//   - the CONVERSABLE option bit on the droid
		//   - convoTemplateCRC on the droid (resolves the buff-vendor convo)
		//   - inventory containerVolumeLimit on the droid (bumped to 50)
		//   - BuffDroidVendor:* keys on the OWNER's screenplay data
		//     (active flag, prices, snapshots, totalEarned, barker, droidName)
		// Clear CONVERSE and convoTemplate unconditionally — without those, the
		// vendor is unreachable. Shrink the inventory volume back to the stock
		// template default ONLY when current contents already fit; otherwise
		// leave the volume alone so the owner's items stay accessible. The
		// store-time gate in PetControlDeviceImplementation::storeObject blocks
		// manual store while the inventory is over-full, forcing the owner
		// down the drain-then-store-then-recall path that ends with a clean
		// shrink on the next call.
		//
		// Owner-side cleanup (clearScreenPlayData("BuffDroidVendor")) only
		// fires on the FIRST cleanup pass — gated on the CONVERSABLE bit
		// being set going in. Subsequent recalls of the same now-pristine
		// droid skip the clear so a SURGICAL buff bot belonging to the same
		// owner that was configured AFTER the R3 cleanup keeps its settings.
		//
		// Personality chip coexistence: DroidPersonalityModuleDataComponent
		// also flips OptionBitmask::CONVERSE in its own onCall and routes
		// chat via DroidObject::sendConversationStartTo's fallback path
		// (used when convoTemplateCRC == 0). So when the droid has a
		// personality chip:
		//   - skip clearOptionBit(CONVERSE) — the chip needs that bit set
		//   - still call setConvoTemplate("") because sendConversationStartTo
		//     checks convoTemplateCRC first; leaving it as "buffDroidVendor…"
		//     would route to the vendor convo before reaching the chip path
		//   - skip the screenplay-data wipe — wasBuffBot can't be inferred
		//     from CONVERSE alone when the chip also sets it
		bool hasPersonalityChip = (droid->getModule("personality_chip") != nullptr);
		bool wasBuffBot = !hasPersonalityChip && (droid->getOptionsBitmask() & 0x00000008) != 0;

		if (!hasPersonalityChip)
			droid->clearOptionBit(0x00000008);
		droid->setConvoTemplate("");

		SceneObject* inventory = droid->getSlottedObject("inventory");
		if (inventory != nullptr) {
			SharedObjectTemplate* invTemplate = inventory->getObjectTemplate();
			if (invTemplate != nullptr) {
				int stockLimit = invTemplate->getContainerVolumeLimit();
				int currentLimit = (int)inventory->getContainerVolumeLimit();
				int currentCount = inventory->getContainerObjectsSize();
				if (stockLimit > 0 && currentLimit > stockLimit && currentCount <= stockLimit) {
					Locker invLocker(inventory, droid);
					inventory->setContainerVolumeLimit(stockLimit);
				}
			}
		}

		if (wasBuffBot) {
			ManagedReference<CreatureObject*> owner = droid->getLinkedCreature().get();
			if (owner != nullptr) {
				Reference<PlayerObject*> ownerGhost = owner->getSlottedObject("ghost").castTo<PlayerObject*>();
				if (ownerGhost != nullptr) {
					Locker ownerLock(ownerGhost);
					ownerGhost->clearScreenPlayData("BuffDroidVendor");
				}
			}
		}
		return;
	}

	// Set CONVERSABLE option bit (0x00000008) so players can talk to the droid
	droid->setOptionBit(0x00000008, true);

	// Assign the buff droid vendor conversation template (registered in Lua)
	droid->setConvoTemplate("buffDroidVendorConvoTemplate");

	// Expand droid inventory to hold enhance packs and food (50 slots)
	SceneObject* inventory = droid->getSlottedObject("inventory");
	if (inventory != nullptr) {
		Locker invLocker(inventory, droid);
		inventory->setContainerVolumeLimit(50);
	}

	// Resume the buff droid vendor barker loop if the owner had it
	// configured before logout. The owner's "active" flag and
	// "barkerPhrase" persist via writeScreenPlayData; the Lua tick
	// gates on those and self-dedups via lastBark, so a no-op tick is
	// harmless for owners who never configured barking.
	//
	// Cancel any previously-scheduled bootstrap before queueing a new
	// one. Combined with the cancel in onStore this keeps at most one
	// in flight per droid — without it every onCall would queue a fresh
	// scheduler entry that outlives the droid being stored.
	//
	// Short initial delay so barking resumes promptly after the droid is
	// called back out; the Lua tick reschedules itself at the full 180s
	// interval thereafter.
	if (activeBarkerTask != nullptr) {
		activeBarkerTask->cancel();
		activeBarkerTask = nullptr;
	}
	activeBarkerTask = new ScreenPlayTask(droid, "barkerTick", "BuffDroidVendor", "");
	activeBarkerTask->schedule(5000);
}

void DroidMedicalModuleDataComponent::onStore() {
	// Cancel the barker-bootstrap task. The Lua-side barkerTick already
	// exits cleanly when the droid is stored (it gates on
	// SceneObject:getZoneName() == ""), but the scheduler entry still
	// consumes a queue slot until it fires; cancelling here releases it
	// immediately.
	if (activeBarkerTask != nullptr) {
		activeBarkerTask->cancel();
		activeBarkerTask = nullptr;
	}
}

void DroidMedicalModuleDataComponent::loadSkillMods(CreatureObject* player) {
	// add the rating to the player as a private medical center for right now we ignore the part about not usable in a static cantina we will handle that in the injury treatment task
	// only add this is the payer didnt have it already.
	player->removeAllSkillModsOfType(SkillModManager::DROID,true);
	player->addSkillMod(SkillModManager::DROID,"private_medical_rating",getMedicalRating(),true);
}

void DroidMedicalModuleDataComponent::unloadSkillMods(CreatureObject* player) {
	player->removeAllSkillModsOfType(SkillModManager::DROID,true);
	//player->removeSkillMod(SkillModManager::DROID,"private_medical_rating",true);
}

void DroidMedicalModuleDataComponent::fillObjectMenuResponse(SceneObject* droidObject, ObjectMenuResponse* menuResponse, CreatureObject* player) {
	// SR2: Radial loading removed - use conversation "Load supplies" or drag-and-drop into droid inventory instead
}

int DroidMedicalModuleDataComponent::handleObjectMenuSelect(CreatureObject* player, byte selectedID, PetControlDevice* controller) {
	// SR2: Radial loading removed - use conversation "Load supplies" or drag-and-drop into droid inventory instead
	return 0;
}

