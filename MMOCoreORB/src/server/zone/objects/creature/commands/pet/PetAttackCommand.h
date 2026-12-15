
#ifndef PETATTACKCOMMAND_H_
#define PETATTACKCOMMAND_H_

#include "server/zone/objects/creature/commands/QueueCommand.h"
#include "server/zone/objects/creature/ai/AiAgent.h"
#include "server/zone/objects/creature/ai/DroidObject.h"
#include "templates/params/ObserverEventType.h"
#include "server/zone/managers/creature/PetManager.h"

class PetAttackCommand : public QueueCommand {
public:
	PetAttackCommand(const String& name, ZoneProcessServer* server) : QueueCommand(name, server) {
	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {
		ManagedReference<PetControlDevice*> controlDevice = creature->getControlDevice().get().castTo<PetControlDevice*>();
		if (controlDevice == nullptr)
			return GENERALERROR;

		ManagedReference<AiAgent*> pet = cast<AiAgent*>(creature);
		if (pet == nullptr)
			return GENERALERROR;

		if (pet->hasRidingCreature())
			return GENERALERROR;

		if (pet->getPosture() != CreaturePosture::UPRIGHT && pet->getPosture() != CreaturePosture::KNOCKEDDOWN)
			pet->setPosture(CreaturePosture::UPRIGHT);

		// Check if droid has power
		if (controlDevice->getPetType() == PetManager::DROIDPET) {
			ManagedReference<DroidObject*> droidPet = cast<DroidObject*>(pet.get());
			if (droidPet == nullptr)
				return GENERALERROR;

			if (!droidPet->hasPower()) {
				creature->showFlyText("npc_reaction/flytext", "low_power", 204, 0, 0); // "*Low Power*"
				return GENERALERROR;
			}
		}

		Reference<TangibleObject*> targetObject = server->getZoneServer()->getObject(target, true).castTo<TangibleObject*>();

		if (targetObject == nullptr || !targetObject->isAttackableBy(pet)) {
			pet->showFlyText("npc_reaction/flytext", "confused", 204, 0, 0); // "?!!?!?!"
			return INVALIDTARGET;
		}

		StringTokenizer tokenizer(arguments.toString());

		if (!tokenizer.hasMoreTokens())
			return GENERALERROR;

		uint64 playerID = tokenizer.getLongToken();

		Reference<CreatureObject*> player = server->getZoneServer()->getObject(playerID, true).castTo<CreatureObject*>();

		if (player == nullptr)
			return GENERALERROR;

		if (player->isSwimming() || pet->isSwimming()) {
			pet->showFlyText("npc_reaction/flytext", "confused", 204, 0, 0); // "?!!?!?!"
			return GENERALERROR;
		}

		if (!CollisionManager::checkLineOfSight(player, targetObject) || !playerEntryCheck(player, targetObject)) {
			pet->showFlyText("npc_reaction/flytext", "confused", 204, 0, 0); // "?!!?!?!"
			return INVALIDTARGET;
		}

		ManagedReference<WeaponObject*> primaryWeap = pet->getPrimaryWeapon();
		ManagedReference<WeaponObject*> secondaryWeap = pet->getSecondaryWeapon();
		ManagedReference<WeaponObject*> defaultWeap = pet->getDefaultWeapon();
		bool needsWeapons = false;

		if (controlDevice->getPetType() == PetManager::COMPANIONPET) {
			if (controlDevice->getUseRanged()) {
				needsWeapons = (primaryWeap == nullptr || !primaryWeap->isRangedWeapon());
			} else {
				// Melee companions keep one real knife on primary — never recreate every swing.
				needsWeapons = (primaryWeap == nullptr || primaryWeap == defaultWeap
						|| primaryWeap->isUnarmedWeapon() || !primaryWeap->isMeleeWeapon());
			}
		} else if (primaryWeap == nullptr || primaryWeap == defaultWeap) {
			needsWeapons = true;
		}

		if (needsWeapons) {
			if (primaryWeap != nullptr && primaryWeap != defaultWeap) {
				Locker pLock(primaryWeap, pet);
				primaryWeap->destroyObjectFromWorld(true);
				pet->setPrimaryWeapon(nullptr);
			}

			if (secondaryWeap != nullptr && secondaryWeap != defaultWeap) {
				Locker sLock(secondaryWeap, pet);
				secondaryWeap->destroyObjectFromWorld(true);
				pet->setSecondaryWeapon(nullptr);
			}

			pet->createWeaponsFromTemplate();
			pet->setWeaponStats();
			pet->setupAttackMaps();
			primaryWeap = pet->getPrimaryWeapon();
			secondaryWeap = pet->getSecondaryWeapon();
			defaultWeap = pet->getDefaultWeapon();
		}

		// Only equip if needed — forcing default currentWeapon first unequips through
		// loot-inventory and spams "[GROUP] looted Stone Knife" every attack tick.
		ManagedReference<WeaponObject*> desired = nullptr;

		if (controlDevice->getUseRanged()) {
			desired = primaryWeap;
		} else if (primaryWeap != nullptr && primaryWeap->isMeleeWeapon() && !primaryWeap->isUnarmedWeapon()) {
			desired = primaryWeap;
		} else if (secondaryWeap != nullptr && secondaryWeap != defaultWeap && !secondaryWeap->isUnarmedWeapon()) {
			desired = secondaryWeap;
		} else {
			desired = primaryWeap;
		}

		ManagedReference<WeaponObject*> currentWeap = pet->getCurrentWeapon();
		bool alreadyHolding = desired != nullptr && currentWeap != nullptr
				&& currentWeap->getObjectID() == desired->getObjectID()
				&& desired->getParent().get() == pet.get();

		if (!alreadyHolding) {
			if (desired == secondaryWeap && desired != primaryWeap)
				pet->equipSecondaryWeapon();
			else
				pet->equipPrimaryWeapon();

			ManagedReference<WeaponObject*> equipped = pet->getCurrentWeapon();

			if (equipped != nullptr && (defaultWeap == nullptr || equipped != defaultWeap))
				pet->broadcastObject(equipped, true);
		}

		Locker clocker(controlDevice, creature);
		controlDevice->setLastCommander(player);
		controlDevice->setLastCommand(PetManager::ATTACK);
		controlDevice->setLastCommandTarget(targetObject);
		clocker.release();

		pet->setDefender(targetObject);

		if (!pet->selectSpecialAttack(-1))
			pet->selectDefaultAttack();

		pet->enqueueAttack(QueueCommand::FRONT);
		pet->activateAiBehavior(true);

		return SUCCESS;
	}
};

#endif /* PETATTACKCOMMAND_H_ */
