--[[
	Mysterious Relic (Complete)
	The assembled relic created from combining all three fragments
	Similar to the Gong tool kit system - just a collectible/displayable item
	Future steps will add functionality to this item
	
	File Location in Core3:
	MMOCoreORB/bin/scripts/object/tangible/jedi/mysterious_relic.lua
]]--

object_tangible_jedi_mysterious_relic = object_tangible_jedi_shared_mysterious_relic:new {
	customName = "Mysterious Relic",
	
	-- Item properties
	detailedDescription = "An ancient relic assembled from three fragments. It pulses with Force energy and is covered in mysterious symbols.",
	
	-- This is a non tradeable collectible
	noTrade = 1,
}

ObjectTemplates:addTemplate(object_tangible_jedi_mysterious_relic, "object/tangible/jedi/mysterious_relic.iff")