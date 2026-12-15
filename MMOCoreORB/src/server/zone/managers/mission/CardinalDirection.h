/*
				Copyright <SRSWGEMU>
		See file COPYING for copying conditions. */

#ifndef CARDINALDIRECTION_H_
#define CARDINALDIRECTION_H_

enum CardinalDirection {
	RANDOM = 0,
	NORTH = 1,
	NORTHEAST = 2,
	EAST = 3,
	SOUTHEAST = 4,
	SOUTH = 5,
	SOUTHWEST = 6,
	WEST = 7,
	NORTHWEST = 8
};

// SR2: Shared mission difficulty preference strings (used by MissionTerminal + MissionManager)
namespace MissionDifficulty {
	static const char* DEFAULT  = "default";
	static const char* LOW      = "low";
	static const char* MEDIUM   = "medium";
	static const char* HARD     = "hard";
	static const char* HARDEST  = "hardest";
}

#endif /* CARDINALDIRECTION_H_ */
