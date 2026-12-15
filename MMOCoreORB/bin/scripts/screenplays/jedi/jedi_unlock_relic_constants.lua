-- Single source of truth for Path to the Mysterious Relic shared keys (quest + Jedi unlock prerequisite).
-- Used by jedi_unlock_mysterious_relic.lua and jedi_unlock_requirements.lua.

return {
	-- writeData backup: playerObjectID .. ":" .. RELIC_QUEST_COMPLETE_DATA_KEY (set when librarian grants completion)
	RELIC_QUEST_COMPLETE_DATA_KEY = "JediUnlock_relicQuestComplete",
}
