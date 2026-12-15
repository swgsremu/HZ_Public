/*
 * CrystalShardAttributeListComponent.h
 *
 * Adds the flavor description for the "Crystal Shard" loot dropped in the
 * Forgotten Crystal Mine (Naboo).
 */

#ifndef CRYSTALSHARDATTRIBUTELISTCOMPONENT_H_
#define CRYSTALSHARDATTRIBUTELISTCOMPONENT_H_

#include "server/zone/objects/scene/components/AttributeListComponent.h"
#include "server/zone/objects/scene/SceneObject.h"
#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/packets/scene/AttributeListMessage.h"

class CrystalShardAttributeListComponent : public AttributeListComponent {
public:
	void fillAttributeList(AttributeListMessage* alm, CreatureObject* creature, SceneObject* object) const {
		if (object == nullptr || alm == nullptr)
			return;

		// Keep all of the standard tangible attributes (condition/No-Trade tag, volume, serial, etc.)
		object->fillAttributeList(alm, creature);

		alm->insertAttribute("description", "Used to create a rare ancient artifact");
	}
};

#endif /* CRYSTALSHARDATTRIBUTELISTCOMPONENT_H_ */
