-- Bossk: silver composite armor, no boots and no gloves.
-- Uncolored composite uses the metal finish on the armor model.
bh_bossk_outfit = {
	{
		{objectTemplate = "object/tangible/wearables/armor/composite/armor_composite_helmet.iff", customizationVariables = {} },
		{objectTemplate = "object/tangible/wearables/armor/composite/armor_composite_chest_plate.iff", customizationVariables = {} },
		{objectTemplate = "object/tangible/wearables/armor/composite/armor_composite_leggings.iff", customizationVariables = {} },
		{objectTemplate = "object/tangible/wearables/armor/composite/armor_composite_bicep_l.iff", customizationVariables = {} },
		{objectTemplate = "object/tangible/wearables/armor/composite/armor_composite_bicep_r.iff", customizationVariables = {} },
		{objectTemplate = "object/tangible/wearables/armor/composite/armor_composite_bracer_l.iff", customizationVariables = {} },
		{objectTemplate = "object/tangible/wearables/armor/composite/armor_composite_bracer_r.iff", customizationVariables = {} },
	}
}

addOutfitGroup("bh_bossk_outfit", bh_bossk_outfit)
