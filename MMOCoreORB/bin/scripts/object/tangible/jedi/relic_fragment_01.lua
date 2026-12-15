--[[
	Mysterious Relic Fragment 1
	First piece of the three-part relic needed for Jedi Unlock quest
	Found in Theed Palace Archives
	
	File Location in Core3:
	MMOCoreORB/bin/scripts/object/tangible/jedi/relic_fragment_01.lua
]]--

object_tangible_jedi_relic_fragment_01 = object_tangible_jedi_shared_relic_fragment_01:new {
	customName = "Mysterious Relic Fragment (1/3)",
	
	-- Item properties
	detailedDescription = "A mysterious fragment that pulses with faint Force energy. It appears to be part of something larger.",
	
    -- Quest item - cannot be traded
	noTrade = 1,
}

ObjectTemplates:addTemplate(object_tangible_jedi_relic_fragment_01, "object/tangible/jedi/relic_fragment_01.iff")
