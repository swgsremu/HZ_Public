--[[
	Mysterious Relic Fragment 2
	Second piece of the three-part relic needed for Jedi Unlock quest
	Found in Gungan Sacred Temple
	
	File Location in Core3:
	MMOCoreORB/bin/scripts/object/tangible/jedi/relic_fragment_02.lua
]]--

object_tangible_jedi_relic_fragment_02 = object_tangible_jedi_shared_relic_fragment_02:new {
	customName = "Mysterious Relic Fragment (2/3)",
	
	-- Item properties
	detailedDescription = "The second piece of an ancient relic. Strange symbols glow faintly on its surface.",
	
	-- Quest item - cannot be traded
	noTrade = 1,
}

ObjectTemplates:addTemplate(object_tangible_jedi_relic_fragment_02, "object/tangible/jedi/relic_fragment_02.iff")
