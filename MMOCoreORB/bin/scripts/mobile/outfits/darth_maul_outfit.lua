-- Black indices from client TRE palettes (wr_cloth_general / wr_earthtones / wr_leather):
-- cloth A7->6, cloak D4->3, boots C32/D4->31/3 (see huff_darklighter / skegla).
darth_maul_outfit = {
	{
		{objectTemplate = "object/tangible/wearables/shirt/shirt_s14.iff", customizationVariables = {{"/private/index_color_1", 6}, {"/private/index_color_2", 6}}},
		{objectTemplate = "object/tangible/wearables/pants/pants_s12.iff", customizationVariables = {{"/private/index_color_1", 6}}},
		{objectTemplate = "object/tangible/wearables/robe/robe_s05.iff", customizationVariables = {{"/private/index_color_1", 3}}},
		{objectTemplate = "object/tangible/hair/zabrak/hair_zabrak_male_s02.iff", customizationVariables = {{"/private/index_color_1", 22}}},
		{objectTemplate = "object/tangible/wearables/boots/boots_s15.iff", customizationVariables = {{"/private/index_color_1", 3}, {"/private/index_color_2", 31}}},
	}
}

addOutfitGroup("darth_maul_outfit", darth_maul_outfit)
