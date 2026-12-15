-- Corellian Antiquarian Vaelen: careful shopkeeper in a Coronet cantina.
-- Cream shirt, dark jacket, gloves, boots. Gray in the hair.
fs_vaelen_outfit = {
	{
		{objectTemplate = "object/tangible/wearables/shirt/shirt_s08.iff", customizationVariables = {{"/private/index_color_1", 42}} },
		{objectTemplate = "object/tangible/wearables/pants/pants_s12.iff", customizationVariables = {{"/private/index_color_1", 84}} },
		{objectTemplate = "object/tangible/wearables/jacket/jacket_s16.iff", customizationVariables = {{"/private/index_color_1", 84}} },
		{objectTemplate = "object/tangible/wearables/boots/boots_s05.iff", customizationVariables = {{"/private/index_color_1", 3}, {"/private/index_color_2", 31}} },
		{objectTemplate = "object/tangible/wearables/belt/belt_s04.iff", customizationVariables = {{"/private/index_color_1", 84}} },
		{objectTemplate = "object/tangible/wearables/gloves/gloves_s02.iff", customizationVariables = {{"/private/index_color_1", 3}} },
		{objectTemplate = "object/tangible/hair/human/hair_human_male_s23.iff", customizationVariables = {{"/private/index_color_1", 22}} },
	}
}

addOutfitGroup("fs_vaelen_outfit", fs_vaelen_outfit)
