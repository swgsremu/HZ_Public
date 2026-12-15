-- Dengar's modified flame thrower. Appearance is the stock flame thrower.
-- Combat numbers match the sliced flame thrower: heat, no armor piercing,
-- 691-1305 damage, 1.4 speed, 40% wounds, and the listed range and HAM costs.
-- NPC damage and speed are also set on bh_dengar, because agents copy those
-- two stats from the creature template when the weapon is created.

object_weapon_ranged_rifle_rifle_flame_thrower_dengar = object_weapon_ranged_rifle_rifle_flame_thrower:new {
	armorPiercing = NONE,
	damageType = HEAT,

	healthAttackCost = 74,
	actionAttackCost = 17,
	mindAttackCost = 17,
	forceCost = 0,

	pointBlankAccuracy = 12,
	pointBlankRange = 0,

	idealRange = 50,
	idealAccuracy = 20,

	maxRange = 64,
	maxRangeAccuracy = 0,

	minDamage = 691,
	maxDamage = 1305,

	attackSpeed = 1.4,
	woundsRatio = 40,

	maxCondition = 1334,
}

ObjectTemplates:addTemplate(object_weapon_ranged_rifle_rifle_flame_thrower_dengar, "object/weapon/ranged/rifle/rifle_flame_thrower_dengar.iff")
