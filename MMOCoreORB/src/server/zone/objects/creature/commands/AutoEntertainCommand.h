/*
 * Copyright (c) 2024 - on Wasted Potential Studios.
 * Proprietary code and work not for distribution.
 */

#ifndef AUTOENTERTAINCOMMAND_H_
#define AUTOENTERTAINCOMMAND_H_

#include "server/zone/objects/creature/commands/QueueCommand.h"
#include "server/zone/objects/player/sessions/EntertainingSession.h"
#include "server/zone/objects/tangible/Instrument.h"
#include "server/zone/managers/skill/SkillManager.h"
#include "server/zone/managers/skill/PerformanceManager.h"

class AutoEntertainCommand : public QueueCommand {
public:
	AutoEntertainCommand(const String& name, ZoneProcessServer* server)
		: QueueCommand(name, server) {
	}

	static String buildRemainingTokens(StringTokenizer& tokenizer) {
		StringBuffer builder;
		while (tokenizer.hasMoreTokens()) {
			String token;
			tokenizer.getStringToken(token);
			if (builder.length() > 0)
				builder.append(" ");
			builder.append(token);
		}
		return builder.toString().trim();
	}

	int doQueueCommand(CreatureObject* creature, const uint64& target, const UnicodeString& arguments) const {
		if (!checkStateMask(creature))
			return INVALIDSTATE;

		if (!checkInvalidLocomotions(creature))
			return INVALIDLOCOMOTION;

		if (!creature->isPlayerCreature())
			return GENERALERROR;

		String args = arguments.toString().trim();

		if (args.isEmpty()) {
			creature->sendSystemMessage("Usage: /autoentertain <dance> <song>");
			creature->sendSystemMessage("       /autoentertain dance <dancename>");
			creature->sendSystemMessage("       /autoentertain music <songname>");
			return GENERALERROR;
		}

		StringTokenizer tokenizer(args);
		tokenizer.setDelimeter(" ");

		String firstToken;
		tokenizer.getStringToken(firstToken);

		int mode = 0; // 0=both, 1=dance-only, 2=music-only

		if (firstToken.toLowerCase() == "dance") {
			mode = 1;
		} else if (firstToken.toLowerCase() == "music") {
			mode = 2;
		}

		PerformanceManager* performanceManager = SkillManager::instance()->getPerformanceManager();
		if (performanceManager == nullptr)
			return GENERALERROR;

		int dancePerformanceIndex = 0;
		int musicPerformanceIndex = 0;
		int instrumentType = -1;

		if (mode == 1) {
			// Dance only: /autoentertain dance <dancename>
			if (!tokenizer.hasMoreTokens()) {
				creature->sendSystemMessage("Usage: /autoentertain dance <dancename>");
				return GENERALERROR;
			}

			String danceName;
			tokenizer.getStringToken(danceName);

			dancePerformanceIndex = performanceManager->getPerformanceIndex(PerformanceType::DANCE, danceName, 0);
			if (dancePerformanceIndex == 0) {
				creature->sendSystemMessage("@performance:dance_unknown_self");
				return GENERALERROR;
			}

			if (!performanceManager->canPerformDance(creature, dancePerformanceIndex)) {
				creature->sendSystemMessage("@performance:dance_lack_skill_self");
				return GENERALERROR;
			}

		} else if (mode == 2) {
			// Music only: /autoentertain music <songname>
			if (!tokenizer.hasMoreTokens()) {
				creature->sendSystemMessage("Usage: /autoentertain music <songname>");
				return GENERALERROR;
			}

			String songName = buildRemainingTokens(tokenizer);

			Reference<Instrument*> instrument = creature->getPlayableInstrument();
			if (instrument == nullptr) {
				creature->sendSystemMessage("@performance:music_no_instrument");
				return GENERALERROR;
			}

			instrumentType = instrument->getInstrumentType();

			if (!performanceManager->canPlayInstrument(creature, instrumentType)) {
				creature->sendSystemMessage("@performance:music_lack_skill_instrument");
				return GENERALERROR;
			}

			musicPerformanceIndex = performanceManager->getPerformanceIndex(PerformanceType::MUSIC, songName, instrumentType);
			if (musicPerformanceIndex == 0) {
				creature->sendSystemMessage("@performance:music_invalid_song");
				return GENERALERROR;
			}

			if (!performanceManager->canPlaySong(creature, musicPerformanceIndex)) {
				creature->sendSystemMessage("@performance:music_lack_skill_song_self");
				return GENERALERROR;
			}

		} else {
			// Both: /autoentertain <dance> <song>
			String danceName = firstToken;

			String songName = buildRemainingTokens(tokenizer);

			if (songName.isEmpty()) {
				creature->sendSystemMessage("Usage: /autoentertain <dance> <song>");
				creature->sendSystemMessage("       /autoentertain dance <dancename>");
				creature->sendSystemMessage("       /autoentertain music <songname>");
				return GENERALERROR;
			}

			dancePerformanceIndex = performanceManager->getPerformanceIndex(PerformanceType::DANCE, danceName, 0);
			if (dancePerformanceIndex == 0) {
				creature->sendSystemMessage("@performance:dance_unknown_self");
				return GENERALERROR;
			}

			if (!performanceManager->canPerformDance(creature, dancePerformanceIndex)) {
				creature->sendSystemMessage("@performance:dance_lack_skill_self");
				return GENERALERROR;
			}

			Reference<Instrument*> instrument = creature->getPlayableInstrument();
			if (instrument == nullptr) {
				creature->sendSystemMessage("@performance:music_no_instrument");
				return GENERALERROR;
			}

			instrumentType = instrument->getInstrumentType();

			if (!performanceManager->canPlayInstrument(creature, instrumentType)) {
				creature->sendSystemMessage("@performance:music_lack_skill_instrument");
				return GENERALERROR;
			}

			musicPerformanceIndex = performanceManager->getPerformanceIndex(PerformanceType::MUSIC, songName, instrumentType);
			if (musicPerformanceIndex == 0) {
				creature->sendSystemMessage("@performance:music_invalid_song");
				return GENERALERROR;
			}

			if (!performanceManager->canPlaySong(creature, musicPerformanceIndex)) {
				creature->sendSystemMessage("@performance:music_lack_skill_song_self");
				return GENERALERROR;
			}
		}

		ManagedReference<Facade*> facade = creature->getActiveSession(SessionFacadeType::ENTERTAINING);
		ManagedReference<EntertainingSession*> session = dynamic_cast<EntertainingSession*>(facade.get());

		if (session != nullptr && (session->isPlayingMusic() || session->isDancing())) {
			creature->sendSystemMessage("@performance:already_performing_self");
			return GENERALERROR;
		}

		if (session == nullptr) {
			session = new EntertainingSession(creature);
			creature->addActiveSession(SessionFacadeType::ENTERTAINING, session);
		}

		session->enableAutoCycle(dancePerformanceIndex, musicPerformanceIndex, instrumentType, mode);

		return SUCCESS;
	}
};

#endif /* AUTOENTERTAINCOMMAND_H_ */
