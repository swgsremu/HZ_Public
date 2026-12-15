-- Bossk's acid rifle. Appearance and base rifle stats come from the stock acid beam.
-- Poison DOT on the action pool: 365 strength for 90 seconds.
-- Potency 101 always passes the weapon-dot roll. Uses last through a bounty fight.

object_weapon_ranged_rifle_rifle_acid_beam_bossk = object_weapon_ranged_rifle_rifle_acid_beam:new {
	dotType = {1},
	dotAttribute = {3},
	dotStrength = {365},
	dotDuration = {90},
	dotPotency = {101},
	dotUses = {500},
}

ObjectTemplates:addTemplate(object_weapon_ranged_rifle_rifle_acid_beam_bossk, "object/weapon/ranged/rifle/rifle_acid_beam_bossk.iff")
