/*
 * PlayerManagerCommand.h
 *
 *  Created on: 2/28/2012
 *      Author: Kyle
 */

#ifndef PLAYERMANAGERCOMMAND_H_
#define PLAYERMANAGERCOMMAND_H_

#include "engine/engine.h"
#include "server/zone/ZoneServer.h"
#include "server/chat/ChatManager.h"
#include "server/zone/managers/player/PlayerManager.h"

#include "server/zone/managers/collision/PathFinderManager.h"

class PlayerManagerCommand {
public:
	static int executeCommand(CreatureObject* creature, uint64 target, const UnicodeString& arguments) {
		if (!creature->isPlayerCreature())
			return 1;

		ManagedReference<CreatureObject*> player = cast<CreatureObject*>(creature);
		ManagedReference<PlayerObject*> ghost = player->getPlayerObject();

		if (ghost == nullptr || ghost->getAdminLevel() < 15) {
			return 1;
		}

		ManagedReference<PlayerManager*> playerManager = player->getZoneServer()->getPlayerManager();

		if (playerManager == nullptr) {
			creature->sendSystemMessage("playerManager not found");
			return 0;
		}

		//Parse the weather command.
		StringTokenizer tokenizer(arguments.toString());
		if (!tokenizer.hasMoreTokens()) {
			sendSyntax(player);
			return 1;
		}

		String command;
		tokenizer.getStringToken(command);
		command = command.toLowerCase();

		if (command == "path") {
			Vector3 pos = creature->getWorldPosition();
			Sphere sphere(pos, 125);
			Vector3 result;
			PathFinderManager::instance()->getSpawnPointInArea(sphere, creature->getZone(), result);
		} else if (command == "dumpcov") {
			bool showAll = false;
			uint64 oid = creature->getObjectID();

			if (tokenizer.hasMoreTokens()) {
				String arg;
				tokenizer.getStringToken(arg);

				if (arg == "all")
					showAll = true;
				else
					oid = Long::valueOf(arg);
			}

			if (tokenizer.hasMoreTokens()) {
				showAll = true;
			}

			auto resp = dumpCOV(player->getZoneServer(), oid, showAll);

			ChatManager* chatManager = player->getZoneServer()->getChatManager();

			if (chatManager != nullptr) {
				chatManager->sendMail("System", "Dump COV" , resp, player->getFirstName());
			}

			player->sendSystemMessage(resp);

			ManagedReference<SuiMessageBox*> suiBox1 = new SuiMessageBox(player, SuiWindowType::NONE);

			if (suiBox1 != nullptr) {
				suiBox1->setPromptTitle("System - Dump COV");
				suiBox1->setPromptText(resp);
				suiBox1->setForceCloseDistance(0);

				player->sendMessage(suiBox1->generateMessage());
			}

			auto resp2 = debugTree(player);

			ManagedReference<SuiMessageBox*> suiBox2 = new SuiMessageBox(player, SuiWindowType::NONE);

			if (suiBox2 != nullptr) {
				suiBox2->setPromptTitle("System - Debug inRange");
				suiBox2->setPromptText(resp2);
				suiBox2->setForceCloseDistance(0);

				player->sendMessage(suiBox2->generateMessage());
			}
#ifdef NDEBUG
			Logger::console.info(true) << "\033[32;40m" << __FILE__ << ":" << __LINE__ << " dumpcov results:\n" << resp << "\033[0m";
#endif
			return 0;
		} else if (command == "bench") {
			Reference<CreatureObject*> creo = player;
			int iterations = 40;

			if (tokenizer.hasMoreTokens())
				iterations = tokenizer.getIntToken();

			for (int i = 0; i < iterations; i++) {
				Core::getTaskManager()->scheduleTask([creo] {
					Locker locker(creo);

					creo->executeObjectControllerAction(STRING_HASHCODE("createcreature"), 0, "gorax");
					creo->executeObjectControllerAction(STRING_HASHCODE("createcreature"), 0, "nightsister_elder");
					creo->executeObjectControllerAction(STRING_HASHCODE("createcreature"), 0, "death_watch_wraith");
					creo->executeObjectControllerAction(STRING_HASHCODE("createcreature"), 0, "dark_jedi_knight");
				}, "spawnCreatureBenchmark", i * 200);
			}
		} else if (command == "listjedi") {
			player->sendSystemMessage("Please wait. This may take a while.");

			Core::getTaskManager()->executeTask([=] () {
				playerManager->sendAdminJediList(player);
			}, "ListJediLambda");

			return 0;

		} else if (command == "listfrs") {
			player->sendSystemMessage("Please wait. This may take a while.");

			Core::getTaskManager()->executeTask([=] () {
				playerManager->sendAdminFRSList(player);
			}, "ListFrsLambda");

			return 0;

		} else if (command == "listadmins") {
			player->sendSystemMessage("Please wait. This may take a while.");

			Core::getTaskManager()->executeTask([=] () {
				playerManager->sendAdminList(player);
			}, "ListAdminsLambda");

			return 0;
// Added to allow for CSR to do a account ID check on players in an area. using the following command. /server playermanager listsameaccount <distance> The distance can be up to 2048
		} else if (command == "listsameaccount") {
			float range = 256.f;

			if (tokenizer.hasMoreTokens())
				range = tokenizer.getFloatToken();

			if (range < 16.f)
				range = 16.f;
			else if (range > 2048.f)
				range = 2048.f;

			String report = findDuplicateAccountsNearby(player, range);
			player->sendSystemMessage(report);

			ChatManager* chatManager = player->getZoneServer()->getChatManager();

			if (chatManager != nullptr) {
				chatManager->sendMail("System", "Duplicate Account Scan", report, player->getFirstName());
			}

			ManagedReference<SuiMessageBox*> suiBox = new SuiMessageBox(player, SuiWindowType::NONE);

			if (suiBox != nullptr) {
				suiBox->setPromptTitle("System - Duplicate Account Scan");
				suiBox->setPromptText(report);
				suiBox->setForceCloseDistance(0);

				player->sendMessage(suiBox->generateMessage());
			}

			return 0;

		} else if (command == "setxpmodifier") {
			if (!tokenizer.hasMoreTokens()) {
				sendSyntax(player);
				return 1;
			}

			float multiplier = tokenizer.getFloatToken();

			playerManager->setExperienceMultiplier(multiplier);

			StringBuffer message;
			message << "Experience now increased by " << multiplier << "x";

			player->sendSystemMessage(message.toString());

		} else {
			sendSyntax(player);
			return 1;
		}

		return 0;

	}

	static void sendSyntax(CreatureObject* player) {
		if (player != nullptr) {
			player->sendSystemMessage("Syntax: /server playermanager [setxpmodifier] [value]");
			player->sendSystemMessage("Syntax: /server playermanager [listjedi]");
			player->sendSystemMessage("Syntax: /server playermanager [list_frsjedi]");
			player->sendSystemMessage("Syntax: /server playermanager [listadmins]");
			player->sendSystemMessage("Syntax: /server playermanager [listsameaccount] [range]");
		}
	}

	static String findDuplicateAccountsNearby(CreatureObject* player, float range) {
		if (player == nullptr)
			return "Player not found.";

		auto zone = player->getZone();

		if (zone == nullptr)
			return "You are not in a valid zone.";

		Vector3 worldPos = player->getWorldPosition();

		SortedVector<ManagedReference<TreeEntry*> > nearbyPlayers;
		zone->getInRangePlayers(worldPos.getX(), worldPos.getZ(), worldPos.getY(), range, &nearbyPlayers);

		Vector<ManagedReference<CreatureObject*> > candidates;

		for (int i = 0; i < nearbyPlayers.size(); ++i) {
			auto sceneObject = cast<SceneObject*>(nearbyPlayers.get(i).get());

			if (sceneObject == nullptr || !sceneObject->isPlayerCreature())
				continue;

			auto creature = cast<CreatureObject*>(sceneObject);
			if (creature == nullptr)
				continue;

			auto ghost = creature->getPlayerObject();
			if (ghost == nullptr || ghost->getAccountID() == 0)
				continue;

			candidates.add(creature);
		}

		StringBuffer message;
		int duplicateAccountCount = 0;
		int duplicateCharacterCount = 0;

		VectorMap<uint32, Vector<ManagedReference<CreatureObject*> > > accountMap;

		for (int i = 0; i < candidates.size(); ++i) {
			auto creature = candidates.get(i);
			if (creature == nullptr)
				continue;

			auto ghost = creature->getPlayerObject();
			if (ghost == nullptr)
				continue;

			uint32 accountId = ghost->getAccountID();
			int index = accountMap.find(accountId);

			if (index == -1) {
				index = accountMap.put(accountId, Vector<ManagedReference<CreatureObject*> >());
			}

			accountMap.elementAt(index).getValue().add(creature);
		}

		for (int i = 0; i < accountMap.size(); ++i) {
			auto accountId = accountMap.elementAt(i).getKey();
			auto& accountCharacters = accountMap.elementAt(i).getValue();

			if (accountCharacters.size() < 2)
				continue;

			duplicateAccountCount++;
			duplicateCharacterCount += accountCharacters.size();
			message << "AccountID " << accountId << " (" << accountCharacters.size() << " chars):" << endl;

			for (int k = 0; k < accountCharacters.size(); ++k) {
				auto entry = accountCharacters.get(k);
				if (entry == nullptr)
					continue;

				float distance = worldPos.distanceTo(entry->getWorldPosition());
				message << "  - " << entry->getFirstName() << " (" << entry->getObjectID() << "), " << distance << "m" << endl;
			}
		}

		if (duplicateAccountCount == 0) {
			message << "No duplicate account IDs found within " << range << "m.";
		} else {
			message << "Found " << duplicateAccountCount << " account(s) with duplicates and "
					<< duplicateCharacterCount << " character(s) total within " << range << "m.";
		}

		return message.toString();
	}

	static String dumpCOV(ZoneServer* zoneServer, uint64 oid, bool showAll) {
		StringBuffer resp;

		if (zoneServer == nullptr) {
			resp << "oid: " << oid << " zoneServer == nullptr";
			return resp.toString();
		}

		auto targetObject = zoneServer->getObject(oid);

		if (targetObject == nullptr) {
			resp << "oid: " << oid << " getObject() failed.";
			return resp.toString();
		}

		Locker locker(targetObject);

		auto vec = (CloseObjectsVector*)targetObject->getCloseObjects();

		if (vec == nullptr) {
			resp << "oid: " << oid << " does not have a close objects vector.";
			return resp.toString();
		}

		SortedVector<TreeEntry*> closeObjects;
		vec->safeCopyTo(closeObjects);
		vec = nullptr;
		locker.release();

		resp << "Total COV objects: " << closeObjects.size() << " for " << targetObject->getDisplayedName() << " (" << targetObject->getObjectID() << ")";
		resp << endl;
		resp << endl;

		auto ourPosition = targetObject->getWorldPosition();

		VectorMap<float, SceneObject*> sortedObjects;
		sortedObjects.setAllowDuplicateInsertPlan();

		for (int i = 0; i < closeObjects.size(); ++i) {
			auto obj = static_cast<SceneObject*>(closeObjects.getUnsafe(i));
			auto distance = ourPosition.distanceTo(obj->getWorldPosition());
			sortedObjects.put(distance, obj);
		}

		for (int i = 0; i < sortedObjects.size(); ++i) {
			auto obj = sortedObjects.get(i);

			if (obj == nullptr) {
				resp << i << ": " << "nullptr Object" << endl;
				continue;
			}

			if (!showAll && !obj->isPlayerCreature() && !obj->isVehicleObject() && !obj->isMount())
				continue;

			resp << i << ": ";

			auto parent = obj->getParent().get();

			resp << obj->getObjectID() << ": " << obj->getDisplayedName() << " (" << obj->getObjectTemplate()->getTemplateFileName() << ")";

			if (parent == nullptr)
				resp << " Parent: <none>";
			else
				resp << " Parent: " << parent->getObjectID();

			resp << " Receivers: " << CloseObjectsVector::receiverFlagsToString(obj->getReceiverFlags());
			resp << endl;
			resp << "    @ " << obj->getWorldPosition().toString() << " " << ourPosition.distanceTo(obj->getWorldPosition()) << "m";

			float delta = obj->getWorldPosition().distanceTo(obj->getPreviousPosition());

			if (delta != 0.0f)
				resp << " previous: " << obj->getPreviousPosition().toString() << " delta: " << delta;

			resp << endl;
		}

		auto parent = targetObject->getParent().get();

		if (parent != nullptr) {
			resp << endl << ">> Parent " << dumpCOV(zoneServer, parent->getObjectID(), showAll);

			// Compare and report differences with parent
			Locker locker(parent);

			auto vec = (CloseObjectsVector*)parent->getCloseObjects();

			if (vec != nullptr) {
				SortedVector<TreeEntry*> parentCloseObjects;
				vec->safeCopyTo(parentCloseObjects);
				vec = nullptr;
				locker.release();

				VectorMap<uint64, uint8> diff;

				for (int i = 0; i < closeObjects.size(); ++i) {
					auto obj = static_cast<SceneObject*>(closeObjects.getUnsafe(i));

					if (obj == nullptr)
						continue;

					diff.put(obj->getObjectID(), 1);
				}

				for (int i = 0; i < parentCloseObjects.size(); ++i) {
					auto obj = static_cast<SceneObject*>(parentCloseObjects.getUnsafe(i));

					if (obj == nullptr)
						continue;

					uint8 flags = 0;
					int found = diff.find(obj->getObjectID());

					if (found != -1)
						flags = diff.elementAt(found).getValue();

					diff.put(obj->getObjectID(), flags | 2);
				}

				resp << endl << ">> COV Differences found:";

				int count_diff = 0;

				for (int i = 0; i < diff.size(); ++i) {
					auto element = diff.elementAt(i);
					auto oid = element.getKey();
					auto flags = element.getValue();

					// Skip if in both lists
					if (flags == 3)
						continue;

					count_diff++;

					resp << endl << "    ";

					if (flags == 1) {
						resp << "Child Only: ";
					} else if(flags == 2) {
						resp << "Parent Only: ";
					}
					auto obj = zoneServer->getObject(oid);

					if (obj == nullptr) {
						resp << oid << ": getObject() failed";
					} else {
						resp << obj->getObjectID() << ": " << obj->getDisplayedName() << " (" << obj->getObjectTemplate()->getTemplateFileName() << ")";
						resp << " @ " << obj->getWorldPosition().toString() << " " << ourPosition.distanceTo(obj->getWorldPosition()) << "m";
					}
				}

				if (count_diff == 0)
					resp << " NONE";

				resp << endl;
			}
		}

		return resp.toString();
	}

	static String debugTree(CreatureObject* player) {
		float range = 2048.f;

		auto root = player->getRootParent();

		if (root == nullptr) {
			return "!root";
		}

		auto zone = root->getZone();

		if (zone == nullptr) {
			return "!zone";
		}

		auto ship = root->asShipObject();

		if (ship == nullptr) {
			return "!ship";
		}

		Locker pLock(player);
		Locker sLock(ship, player);

		float x = ship->getPositionX();
		float y = ship->getPositionY();
		float z = ship->getPositionZ();

		auto inRange = SortedVector<ManagedReference<TreeEntry*>>();
		inRange.setAllowDuplicateInsertPlan();
		zone->getInRangeObjects(x, z, y, range, &inRange, false, false);

		StringBuffer msg;

		auto playerCov = player->getCloseObjects();

		auto playerCopy = SortedVector<ManagedReference<TreeEntry*>>();
		playerCov->safeCopyTo(playerCopy);

		msg << endl;
		msg << "playerCov: " << playerCopy.size() << endl;

		for (int i = 0; i < playerCopy.size(); ++i) {
			auto entry = static_cast<SceneObject*>(playerCopy.get(i).get());

			if (entry->getZone() == nullptr) {
				msg << i << " cov error: !zone: " << entry->getDisplayedName() << endl;
			}

			if (entry->getNode() == nullptr) {
				msg << i << " tree error: !node: " << entry->getDisplayedName() << " Position: " << entry->getWorldPosition().toString() << endl;
			}
		}

		msg << endl << "inRangeCov: " << inRange.size() << endl;

		for (int i = 0; i < inRange.size(); ++i) {
			auto entry = static_cast<SceneObject*>(inRange.get(i).get());

			msg << i << "  " << entry->getDisplayedName() << "  " << entry->getPosition().distanceTo(ship->getPosition()) << endl;
		}

		return msg.toString();
	}
};

#endif /* PLAYERMANAGERCOMMAND_H_ */
