-- Hermit's Blessing: clothing attachment (+10 Force Regeneration).
-- Duplicate of gem/clothing attachment behavior with fixed quest skillMods.
object_tangible_gem_tulak_force_regen_attachment = object_tangible_gem_shared_clothing:new {
	objectName = "Hermit's Blessing",
	customObjectName = "Hermit's Blessing",
	noTrade = 1,
	skillMods = {
		{"jedi_force_power_regen", 10}
	},
}

ObjectTemplates:addTemplate(object_tangible_gem_tulak_force_regen_attachment, "object/tangible/gem/tulak_force_regen_attachment.iff")
