--[[
	Mysterious Relic Fragment 3
	Third piece of the three-part relic needed for Jedi Unlock quest
	Found in Ancient Ruins near Bestine, Tatooine
	
	File Location in Core3:
	MMOCoreORB/bin/scripts/object/tangible/jedi/relic_fragment_03.lua
]]--

object_tangible_jedi_relic_fragment_03 = object_tangible_jedi_shared_relic_fragment_03:new {
	customName = "Mysterious Relic Fragment (3/3)",
	
	-- Item properties
	detailedDescription = "The final fragment of the mysterious relic. It seems to resonate with the other pieces.",
	
	-- Quest item - cannot be traded
	noTrade = 1,
}

ObjectTemplates:addTemplate(object_tangible_jedi_relic_fragment_03, "object/tangible/jedi/relic_fragment_03.iff")
