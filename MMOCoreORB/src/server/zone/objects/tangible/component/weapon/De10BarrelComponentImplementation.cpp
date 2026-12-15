/*
 * De10BarrelComponentImplementation.cpp
 *
 * Author: Hakry
 * Date: 11/21/2022
 */

#include "server/zone/objects/tangible/component/weapon/De10BarrelComponent.h"
#include "server/zone/packets/scene/AttributeListMessage.h"
#include "server/zone/managers/loot/LootManager.h"
#include "server/zone/objects/player/PlayerObject.h"

void De10BarrelComponentImplementation::initializeTransientMembers() {
	ComponentImplementation::initializeTransientMembers();
}

void De10BarrelComponentImplementation::fillAttributeList(AttributeListMessage* alm, CreatureObject* creature) {
	if (creature == nullptr) {
		return;
	}

	if (volume > 0) {
		alm->insertAttribute("volume", volume);
	}

	if (creature->isPlayerCreature()) {
		PlayerObject* ghost = creature->getPlayerObject();

		if (ghost != nullptr) {
			String attribute;
			String listedName;
			float value;
			int precision;
			String footer;

			for (int i = 0; i < keyList.size(); ++i) {
				footer = "";
				attribute = keyList.get(i);

				// Hide: obj_attr_n:[null], creaturelevel, and modifier
				String attrLower = attribute.toLowerCase();
				if (attrLower == "creaturelevel" || attrLower == "modifier") {
					continue;
				}

				if (titleMap.get(attribute) == "null") {
					continue;
				}

				// Only show: Minimum Damage, Maximum Damage, Attack Speed, Wound Chance,
				// Unit Integrity, Medium Range Mod, Minimum Range Modifier, Maximum Range Modifier
				if (attrLower != "mindamage" && attrLower != "maxdamage" &&
					attrLower != "attackspeed" && attrLower != "woundchance" &&
					attrLower != "hitpoints" && attrLower != "midrangemod" &&
					attrLower != "zerorangemod" && attrLower != "maxrangemod") {
					continue;
				}

				value = attributeMap.get(attribute);
				precision = precisionMap.get(attribute);

				if (precision < 0) {
					continue;
				}

				if (precision >= 10) {
					footer = "%";
					precision -= 10;
				}

				// Use same display key remapping as ComponentImplementation for client labels
				uint32 attributeHash = attrLower.hashCode();
				switch (attributeHash) {
					case STRING_HASHCODE("zerorangemod"):
						listedName = "wpn_range_attack_mod_zero";
						break;
					case STRING_HASHCODE("midrangemod"):
						listedName = "wpn_range_attack_mod_mid";
						break;
					case STRING_HASHCODE("maxrangemod"):
						listedName = "wpn_range_attack_mod_max";
						break;
					case STRING_HASHCODE("woundchance"):
						listedName = "wpn_wound_chance";
						break;
					default:
						listedName = attribute;
						break;
				}

				StringBuffer displayvalue;
				displayvalue << Math::getPrecision(value, precision);
				displayvalue << footer;

				alm->insertAttribute(listedName, displayvalue.toString());
			}
			
		}
	}
}

void De10BarrelComponentImplementation::updateCraftingValues(CraftingValues* values, bool firstUpdate) {
	String attribute, group;
	float value;
	int precision;

	attributeMap.removeAll();
	precisionMap.removeAll();
	titleMap.removeAll();
	keyList.removeAll();

	if (firstUpdate) {
		if (values->hasExperimentalAttribute("useCount")) {
			int count = values->getCurrentValue("useCount");

			// Crafting components dropped or crafted with a single use do not display a "1" (#6924)
			if (count > 1)
				setUseCount(count);
		}
	}

	for (int i = 0; i < values->getTotalExperimentalAttributes(); ++i) {
		attribute = values->getAttribute(i);

		if (attribute == "useCount")
			continue;

		value = values->getCurrentValue(attribute);
		precision = values->getPrecision(attribute);
		group = values->getAttributeGroup(attribute);

		if (!hasKey(attribute))
			keyList.add(attribute);

		attributeMap.put(attribute, value);
		precisionMap.put(attribute, precision);
		titleMap.put(attribute, group);

		if (firstUpdate) {
			// All values on DE-10 Pistol Barrels are hidden
			hiddenMap.put(attribute, true);
		}
	}
}
