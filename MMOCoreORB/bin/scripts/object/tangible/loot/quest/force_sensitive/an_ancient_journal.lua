-- Making a loot version of the ancient journal for the FS questing. Incase the librarian needs to give it via loot and not as a tangible item

object_tangible_loot_quest_force_sensitive_an_ancient_journal = object_tangible_loot_quest_force_sensitive_shared_an_ancient_journal:new {
	noTrade = 1,
}

ObjectTemplates:addTemplate(object_tangible_loot_quest_force_sensitive_an_ancient_journal, "object/tangible/loot/quest/force_sensitive/an_ancient_journal.iff")
