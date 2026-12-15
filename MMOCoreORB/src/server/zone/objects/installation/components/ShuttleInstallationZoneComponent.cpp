/*
 * ShuttleInstallationZoneComponent.cpp
 *
 * Created on: Apr 7, 2012
 *      Author: TragD
 */

#include "server/zone/objects/installation/components/ShuttleInstallationZoneComponent.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/managers/planet/PlanetManager.h"
#include "server/zone/objects/structure/StructureObject.h"
#include "server/zone/objects/installation/InstallationObject.h"
#include "server/zone/objects/region/CityRegion.h"
#include "server/zone/objects/scene/SceneObjectType.h"
#include "server/zone/objects/scene/SceneObject.h"
#include "server/zone/objects/scene/variables/ContainerPermissions.h"
#include "server/zone/Zone.h"
#include "server/zone/ZoneServer.h"

namespace {
	const float SPACE_TERMINAL_LOCAL_X = 5.5f;
	const float SPACE_TERMINAL_LOCAL_Y = 13.5f;
	const float SPACE_TERMINAL_LOCAL_Z = 0.9f;

	bool hasSpaceTerminalChild(SceneObject* sceneObject) {
		SortedVector<ManagedReference<SceneObject*> >* children = sceneObject->getChildObjects();

		if (children == nullptr)
			return false;

		for (int i = 0; i < children->size(); ++i) {
			SceneObject* child = children->get(i);

			if (child != nullptr && child->getGameObjectType() == SceneObjectType::SPACETERMINAL)
				return true;
		}

		return false;
	}

	void spawnPlayerCitySpaceTerminal(SceneObject* sceneObject, Zone* zone) {
		if (hasSpaceTerminalChild(sceneObject))
			return;

		ZoneServer* zoneServer = zone->getZoneServer();

		if (zoneServer == nullptr)
			return;

		ManagedReference<SceneObject*> terminal = zoneServer->createObject(STRING_HASHCODE("object/tangible/terminal/terminal_space.iff"), 1);

		if (terminal == nullptr)
			return;

		Locker tlocker(terminal, sceneObject);

		const float angle = sceneObject->getDirection()->getRadians();
		const float degrees = sceneObject->getDirection()->getDegrees();

		const float x = (Math::cos(angle) * SPACE_TERMINAL_LOCAL_X) + (SPACE_TERMINAL_LOCAL_Y * Math::sin(angle)) + sceneObject->getWorldPositionX();
		const float y = (Math::cos(angle) * SPACE_TERMINAL_LOCAL_Y) - (SPACE_TERMINAL_LOCAL_X * Math::sin(angle)) + sceneObject->getWorldPositionY();
		const float z = sceneObject->getWorldPositionZ() + SPACE_TERMINAL_LOCAL_Z;

		terminal->initializePosition(x, z, y);
		terminal->setDirection(Quaternion(1, 0, 0, 0).rotate(Vector3(0, 1, 0), degrees));

		sceneObject->addChildObject(terminal);
		terminal->initializeChildObject(sceneObject);

		if (!zone->transferObject(terminal, -1, true)) {
			sceneObject->removeChildObject(terminal);
			terminal->destroyObjectFromDatabase(true);
			return;
		}

		ContainerPermissions* permissions = terminal->getContainerPermissionsForUpdate();
		permissions->setOwner(sceneObject->getObjectID());
		permissions->setInheritPermissionsFromParent(false);
		permissions->setDefaultDenyPermission(ContainerPermissions::MOVECONTAINER);
		permissions->setDenyPermission("owner", ContainerPermissions::MOVECONTAINER);
	}

	void removeDuplicateSpaceTerminals(SceneObject* sceneObject) {
		SortedVector<ManagedReference<SceneObject*> >* children = sceneObject->getChildObjects();

		if (children == nullptr)
			return;

		Vector<ManagedReference<SceneObject*> > extras;
		bool found = false;

		for (int i = 0; i < children->size(); ++i) {
			ManagedReference<SceneObject*> child = children->get(i);

			if (child == nullptr || child->getGameObjectType() != SceneObjectType::SPACETERMINAL)
				continue;

			if (!found) {
				found = true;
				continue;
			}

			extras.add(child);
		}

		for (int i = 0; i < extras.size(); ++i) {
			ManagedReference<SceneObject*> extra = extras.get(i);

			sceneObject->removeChildObject(extra);

			Locker elocker(extra, sceneObject);

			extra->destroyObjectFromWorld(true);
			extra->destroyObjectFromDatabase(true);
		}
	}
}

void ShuttleInstallationZoneComponent::notifyInsertToZone(SceneObject* sceneObject, Zone* zone) const {
	StructureZoneComponent::notifyInsertToZone(sceneObject, zone);

	if (zone == nullptr) {
		return;
	}

	spawnPlayerCitySpaceTerminal(sceneObject, zone);

	int bootDelay = ConfigManager::instance()->getInt("Core3.ShuttleZoneComponent.BootDelay", 5 * 60 * 1000);
	Reference<SceneObject*> sceneRef = sceneObject;
	Reference<Zone*> zoneRef = zone;

	// Re-Schedule the registering of player city shuttles with the map after the shuttles have started post boot delay
	Core::getTaskManager()->scheduleTask([sceneRef, zoneRef] () {
		if (sceneRef == nullptr || zoneRef == nullptr) {
			return;
		}

		Locker lock(sceneRef);

		removeDuplicateSpaceTerminals(sceneRef);

		zoneRef->unregisterObjectWithPlanetaryMap(sceneRef);
		zoneRef->registerObjectWithPlanetaryMap(sceneRef);

	}, "UpdateShuttleportMapLambda", bootDelay);
}

void ShuttleInstallationZoneComponent::notifyRemoveFromZone(SceneObject* sceneObject) const {
	StructureZoneComponent::notifyRemoveFromZone(sceneObject);
}

void ShuttleInstallationZoneComponent::destroyObjectFromWorld(SceneObject* sceneObject, bool sendSelfDestroy) const {
	if (sceneObject->isStructureObject()) {

		StructureObject* structureObject = cast<StructureObject*>(sceneObject);
		ManagedReference<Zone*> zone = sceneObject->getZone();

		if (zone != nullptr && structureObject->isInstallationObject()) {

			ManagedReference<InstallationObject*> installationObject = cast<InstallationObject*>(structureObject);

			if (installationObject->isShuttleInstallation()) {

				ManagedReference<CityRegion*> cityRegion = structureObject->getCityRegion().get();
				ManagedReference<PlanetManager*> planetManager = zone->getPlanetManager();

				if (cityRegion != nullptr) {

					planetManager->removePlayerCityTravelPoint(cityRegion->getCityRegionName());

					Locker clocker(cityRegion, sceneObject);

					cityRegion->removeShuttleInstallation();
				}

				SortedVector < ManagedReference<SceneObject*> > *childObjects = structureObject->getChildObjects();

				ManagedReference<CreatureObject*> shuttle = nullptr;

				for (int i = 0; i < childObjects->size(); ++i) {

					if (!childObjects->get(i)->isTerminal()) {
						shuttle = cast<CreatureObject*>(childObjects->get(i).get());
						break;
					}
				}

				if (shuttle != nullptr)
					planetManager->removeShuttle(shuttle);

			}
		}
	}

	GroundZoneComponent::destroyObjectFromWorld(sceneObject, sendSelfDestroy);
}
