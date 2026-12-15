--[[
	Lightsaber crystal inventory with 6 slots (5 damage + 1 color).
	Reuses the Gen4 shared client template; volume overridden server-side.
--]]

object_tangible_inventory_lightsaber_inventory_5 = object_tangible_inventory_shared_lightsaber_inventory_4:new {
	containerVolumeLimit = 6,
}

ObjectTemplates:addTemplate(object_tangible_inventory_lightsaber_inventory_5, "object/tangible/inventory/lightsaber_inventory_5.iff")
