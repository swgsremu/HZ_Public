#ifndef INSTALLBAZAARTERMINALCOMMAND_H_
#define INSTALLBAZAARTERMINALCOMMAND_H_

#include "server/zone/objects/creature/commands/QueueCommand.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/objects/region/CityRegion.h"
#include "server/zone/objects/structure/StructureObject.h"
#include "server/zone/managers/city/CityManager.h"
#include "server/zone/managers/object/ObjectManager.h"
#include "server/zone/Zone.h"

class InstallBazaarTerminalCommand : public QueueCommand {
public:
	InstallBazaarTerminalCommand(const String& name, ZoneProcessServer* server)
		: QueueCommand(name, server) {
	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const override {
		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		if (!creature->isPlayerCreature())
			return GENERALERROR;

		PlayerObject* ghost = creature->getPlayerObject();

		if (ghost == nullptr)
			return GENERALERROR;

		if (!ghost->hasAbility("installmissionterminal"))
			return GENERALERROR;

		if (creature->getParent() != nullptr)
			return GENERALERROR;

		ManagedReference<CityRegion*> city = creature->getCityRegion().get();

		if (city == nullptr || !city->isMayor(creature->getObjectID()))
			return GENERALERROR;

		CityManager* cityManager = creature->getZoneServer()->getCityManager();

		if (cityManager == nullptr)
			return GENERALERROR;

		if (!cityManager->canSupportMoreBazaarTerminals(city)) {
			creature->sendSystemMessage("Your city can't support any more bazaar terminals at its current rank!");
			return GENERALERROR;
		}

		Zone* zone = creature->getZone();

		if (zone == nullptr)
			return GENERALERROR;

		Locker clocker(city, creature);

		if (city->getCityTreasury() < 1000) {
			StringIdChatParameter msg;
			msg.setStringId("@city/city:action_no_money");
			msg.setDI(1000);
			creature->sendSystemMessage(msg);
			return GENERALERROR;
		}

		StructureObject* cityHall = city->getCityHall();

		if (cityHall == nullptr)
			return GENERALERROR;

		ManagedReference<SceneObject*> sceneObject = ObjectManager::instance()->createObject(String("object/tangible/terminal/terminal_bazaar.iff").hashCode(), 1, "sceneobjects");

		if (sceneObject == nullptr)
			return GENERALERROR;

		city->addCityBazaarTerminal(sceneObject);
		city->subtractFromCityTreasury(1000);

		clocker.release();

		Locker locker(sceneObject);

		sceneObject->initializePosition(creature->getWorldPositionX(), creature->getWorldPositionZ(), creature->getWorldPositionY());
		sceneObject->rotate(creature->getDirectionAngle());

		Locker clocker2(cityHall, creature);

		cityHall->addChildObject(sceneObject);
		sceneObject->initializeChildObject(cityHall);

		zone->transferObject(sceneObject, -1, true);

		if (!city->isRegistered())
			zone->unregisterObjectWithPlanetaryMap(sceneObject);

		creature->sendSystemMessage("A bazaar terminal has been installed.");

		return SUCCESS;
	}
};

#endif // INSTALLBAZAARTERMINALCOMMAND_H_
