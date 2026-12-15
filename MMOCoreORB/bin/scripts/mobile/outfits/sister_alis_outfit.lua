-- Sister Alis: white hooded cloak over a shirt and long skirt.
-- robe_s05_h1 is cloak_hooded (hood up) and leaves the body slots empty,
-- so the shirt and skirt are what show through the open front.
-- Cloak color 47 is the light entry on that robe's earthtone palette.
-- Hair color 22 is a gray on the human hair palette.
sister_alis_outfit = {
	{
		{objectTemplate = "object/tangible/wearables/shirt/shirt_s08.iff", customizationVariables = {{"/private/index_color_1", 0}} },
		{objectTemplate = "object/tangible/wearables/skirt/skirt_s04.iff", customizationVariables = {{"/private/index_color_1", 0}} },
		{objectTemplate = "object/tangible/wearables/robe/robe_s05_h1.iff", customizationVariables = {{"/private/index_color_1", 47}} },
		{objectTemplate = "object/tangible/wearables/shoes/shoes_s02.iff", customizationVariables = {{"/private/index_color_1", 0}} },
		{objectTemplate = "object/tangible/hair/human/hair_human_female_s04.iff", customizationVariables = {{"/private/index_color_1", 22}} },
	}
}

addOutfitGroup("sister_alis_outfit", sister_alis_outfit)
