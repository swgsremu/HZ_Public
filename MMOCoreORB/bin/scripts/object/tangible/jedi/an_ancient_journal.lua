-- Ancient journal for custom jedi unlock system.
-- Client must have object/tangible/jedi/shared_an_ancient_journal.iff in its .tre for the item to display in inventory.

object_tangible_jedi_an_ancient_journal = object_tangible_jedi_shared_an_ancient_journal:new {
	noTrade = 1,
	
}

ObjectTemplates:addTemplate(object_tangible_jedi_an_ancient_journal, "object/tangible/jedi/an_ancient_journal.iff")
