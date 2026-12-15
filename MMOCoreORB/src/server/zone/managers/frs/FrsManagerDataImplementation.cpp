#include "server/zone/managers/frs/FrsManagerData.h"

void FrsManagerDataImplementation::updateChallengeTime(uint64 playerID) {
	Time current;
	challengeTimes.put(playerID, current);
}

bool FrsManagerDataImplementation::hasChallengedRecently(uint64 playerID, uint64 challengeCooldown) {
	if (!challengeTimes.contains(playerID))
		return false;

	if (getChallengeDuration(playerID) > challengeCooldown) {
		challengeTimes.drop(playerID);
		return false;
	}

	return true;
}

uint64 FrsManagerDataImplementation::getChallengeTime(uint64 playerID) const {
	return challengeTimes.get(playerID).getMiliTime();
}

uint64 FrsManagerDataImplementation::getChallengeDuration(uint64 playerID) const {
	return (Time().getMiliTime() - getChallengeTime(playerID));
}

void FrsManagerDataImplementation::updateDemoteTime(uint64 playerID) {
	Time current;
	demoteTimes.put(playerID, current);
}

bool FrsManagerDataImplementation::hasDemotedRecently(uint64 playerID, uint64 demoteCooldown) {
	if (!demoteTimes.contains(playerID))
		return false;

	if (getDemoteDuration(playerID) > demoteCooldown) {
		demoteTimes.drop(playerID);
		return false;
	}

	return true;
}

uint64 FrsManagerDataImplementation::getDemoteTime(uint64 playerID) const {
	return demoteTimes.get(playerID).getMiliTime();
}

uint64 FrsManagerDataImplementation::getDemoteDuration(uint64 playerID) const {
	return (Time().getMiliTime() - getDemoteTime(playerID));
}

void FrsManagerDataImplementation::updateAutoAdvanceDecline(uint64 playerID, int xpAtDecline, int targetRank) {
	Time current;
	autoAdvanceDeclineTimes.put(playerID, current);
	autoAdvanceDeclineXp.put(playerID, xpAtDecline);
	autoAdvanceDeclineRank.put(playerID, targetRank);
}

void FrsManagerDataImplementation::clearAutoAdvanceDecline(uint64 playerID) {
	if (autoAdvanceDeclineTimes.contains(playerID))
		autoAdvanceDeclineTimes.drop(playerID);

	if (autoAdvanceDeclineXp.contains(playerID))
		autoAdvanceDeclineXp.drop(playerID);

	if (autoAdvanceDeclineRank.contains(playerID))
		autoAdvanceDeclineRank.drop(playerID);
}

bool FrsManagerDataImplementation::hasAutoAdvanceDecline(uint64 playerID) const {
	return autoAdvanceDeclineTimes.contains(playerID);
}

uint64 FrsManagerDataImplementation::getAutoAdvanceDeclineDuration(uint64 playerID) const {
	if (!autoAdvanceDeclineTimes.contains(playerID))
		return 0;

	return (Time().getMiliTime() - autoAdvanceDeclineTimes.get(playerID).getMiliTime());
}

int FrsManagerDataImplementation::getAutoAdvanceDeclineXp(uint64 playerID) const {
	if (!autoAdvanceDeclineXp.contains(playerID))
		return 0;

	return autoAdvanceDeclineXp.get(playerID);
}

int FrsManagerDataImplementation::getAutoAdvanceDeclineRank(uint64 playerID) const {
	if (!autoAdvanceDeclineRank.contains(playerID))
		return 0;

	return autoAdvanceDeclineRank.get(playerID);
}

void FrsManagerDataImplementation::updatePromotionGraceTime(uint64 playerID) {
	Time current;
	promotionGraceTimes.put(playerID, current);
}

bool FrsManagerDataImplementation::hasPromotionDemotionGrace(uint64 playerID, uint64 graceInterval) {
	if (!promotionGraceTimes.contains(playerID))
		return false;

	uint64 duration = Time().getMiliTime() - promotionGraceTimes.get(playerID).getMiliTime();

	if (duration >= graceInterval) {
		promotionGraceTimes.drop(playerID);
		return false;
	}

	return true;
}

void FrsManagerDataImplementation::setPendingAutoAdvance(uint64 playerID, int targetRank) {
	if (targetRank > 0)
		pendingAutoAdvanceRank.put(playerID, targetRank);
	else
		pendingAutoAdvanceRank.drop(playerID);
}

int FrsManagerDataImplementation::getPendingAutoAdvance(uint64 playerID) const {
	if (!pendingAutoAdvanceRank.contains(playerID))
		return 0;

	return pendingAutoAdvanceRank.get(playerID);
}

void FrsManagerDataImplementation::clearPendingAutoAdvance(uint64 playerID) {
	if (pendingAutoAdvanceRank.contains(playerID))
		pendingAutoAdvanceRank.drop(playerID);
}

void FrsManagerDataImplementation::clearPlayerTransientData(uint64 playerID) {
	clearAutoAdvanceDecline(playerID);
	clearPendingAutoAdvance(playerID);

	if (promotionGraceTimes.contains(playerID))
		promotionGraceTimes.drop(playerID);

	if (challengeTimes.contains(playerID))
		challengeTimes.drop(playerID);

	if (demoteTimes.contains(playerID))
		demoteTimes.drop(playerID);

	if (experienceDebt.contains(playerID))
		experienceDebt.drop(playerID);
}


