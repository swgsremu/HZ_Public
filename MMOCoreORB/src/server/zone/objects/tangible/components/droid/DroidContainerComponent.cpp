/*
 * DroidContainerComponent.cpp
 */

#include "DroidContainerComponent.h"
#include "server/zone/objects/scene/SceneObject.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/creature/ai/DroidObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/tangible/pharmaceutical/PharmaceuticalObject.h"
#include "server/zone/objects/tangible/pharmaceutical/EnhancePack.h"
#include "server/zone/objects/tangible/pharmaceutical/WoundPack.h"
#include "server/zone/objects/tangible/consumable/Consumable.h"
#include "server/zone/objects/factorycrate/FactoryCrate.h"

bool DroidContainerComponent::checkContainerPermission(SceneObject* sceneObject, CreatureObject* creature, uint16 permission) const {

	ManagedReference<SceneObject*> p = sceneObject->getParent().get();

	if (p == nullptr || !p->isDroidObject()) {
		return false;
	}

	DroidObject* droid = p.castTo<DroidObject*>();

	if(droid == nullptr){
		return false;
	}

	if (!creature->getPlayerObject()->isPrivileged() && droid->getLinkedCreature() != creature){
		return false;
	}

	if(permission == ContainerPermissions::MOVEIN){
		return true;
	}else if (permission == ContainerPermissions::MOVEOUT ){
		return true;
	} else if ( permission == ContainerPermissions::OPEN  ) {
		return true;
	}
	return false;
}
int DroidContainerComponent::canAddObject(SceneObject* sceneObject, SceneObject* object, int containmentType, String& errorDescription) const {
	if (object->isContainerObject() && !object->isResourceContainer()) {
		errorDescription = "@container_error_message:container12";
		return TransferErrorCode::INVALIDTYPE;
	}

	if (object->isControlDevice() || object->isInstallationObject() || object->isBuildingObject() || object->isCraftingStation()) {
		errorDescription = "@container_error_message:container12";
		return TransferErrorCode::INVALIDTYPE;
	}

	if (object->isNoTrade() || object->containsNoTradeObjectRecursive()) {
		errorDescription = "@container_error_message:container28";
		return TransferErrorCode::CANTADD;
	}

	// SR2: Medical buff-vendor droids (SURGICAL species) are the only droids that should be
	// locked down to medical supplies. Every other droid species (combat, crafting, power,
	// PROBOT, DZ70, etc.) falls through to the normal linked-creature check below.
	ManagedReference<SceneObject*> p = sceneObject->getParent().get();
	DroidObject* droid = nullptr;

	if (p != nullptr) {
		droid = p.castTo<DroidObject*>();
	}

	if (droid != nullptr && droid->getSpecies() == DroidObject::SURGICAL) {
		bool isAllowedItem = false;

		if (object->isPharmaceuticalObject()) {
			PharmaceuticalObject* pharma = cast<PharmaceuticalObject*>(object);
			if (pharma != nullptr && (pharma->isEnhancePack() || pharma->isWoundPack())) {
				isAllowedItem = true;
			}
		}

		if (!isAllowedItem) {
			Consumable* consumable = dynamic_cast<Consumable*>(object);
			if (consumable != nullptr && consumable->isFood() && consumable->getNewNutrition() > 0) {
				SharedObjectTemplate* tmpl = object->getObjectTemplate();
				if (tmpl != nullptr) {
					String templatePath = tmpl->getTemplateFileName();
					if (templatePath.contains("bivoli")) {
						isAllowedItem = true;
					}
				}
			}
		}

		if (!isAllowedItem && object->isFactoryCrate()) {
			FactoryCrate* crate = cast<FactoryCrate*>(object);
			if (crate != nullptr) {
				Reference<TangibleObject*> proto = crate->getPrototype();
				if (proto != nullptr) {
					if (proto->isPharmaceuticalObject()) {
						PharmaceuticalObject* pharma = cast<PharmaceuticalObject*>(proto.get());
						if (pharma != nullptr && (pharma->isEnhancePack() || pharma->isWoundPack())) {
							isAllowedItem = true;
						}
					}
					if (!isAllowedItem) {
						Consumable* consumable = dynamic_cast<Consumable*>(proto.get());
						if (consumable != nullptr && consumable->isFood() && consumable->getNewNutrition() > 0) {
							SharedObjectTemplate* tmpl = proto->getObjectTemplate();
							if (tmpl != nullptr) {
								String templatePath = tmpl->getTemplateFileName();
								if (templatePath.contains("bivoli")) {
									isAllowedItem = true;
								}
							}
						}
					}
				}
			}
		}

		if (!isAllowedItem) {
			errorDescription = "You can only load enhance packs, wound packs, Bivoli Tempari food, or factory crates of those items.";
			return TransferErrorCode::INVALIDTYPE;
		}
	}

	if (droid != nullptr) {
		if (!object->isASubChildOf(droid->getLinkedCreature().get())) {
			errorDescription = "@container_error_message:container14";
			return TransferErrorCode::MUSTBEINPLAYERINVENTORY;
		}
	}

	return 0;
}
