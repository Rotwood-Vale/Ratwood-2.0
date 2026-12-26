/// Glove and wrist sleeves must use the same sprite set as the main worn sprite, or they end up at the knees on short races
/datum/unit_test/worn_sleeves

/datum/unit_test/worn_sleeves/Run()
	check_sleeves(/datum/species/kobold, MALE, "_f")
	check_sleeves(/datum/species/kobold, FEMALE, "_f")
	check_sleeves(/datum/species/dwarf/mountain, MALE, "_dwarf")
	check_sleeves(/datum/species/dwarf/mountain, FEMALE, "_f")
	check_sleeves(/datum/species/lamia, MALE, "_lamia")
	check_sleeves(/datum/species/lamia, FEMALE, "_f_lamia")

/// Dresses a dummy of the given race and gender, and checks the ending of its glove and wrist sleeve states
/datum/unit_test/worn_sleeves/proc/check_sleeves(species_type, body_gender, suffix)
	var/mob/living/carbon/human/dummy = allocate(/mob/living/carbon/human/consistent)
	dummy.gender = body_gender
	dummy.set_species(species_type)
	dummy.equip_to_slot_if_possible(allocate(/obj/item/clothing/gloves/roguetown/plate), SLOT_GLOVES, disable_warning = TRUE, bypass_equip_delay_self = TRUE)
	dummy.equip_to_slot_if_possible(allocate(/obj/item/clothing/wrists/roguetown/bracers), SLOT_WRISTS, disable_warning = TRUE, bypass_equip_delay_self = TRUE)
	dummy.update_inv_gloves_real()
	var/list/expected = list("[GLOVESLEEVE_LAYER]" = "gauntlets", "[WRISTSLEEVE_LAYER]" = "bracers")
	for(var/layer in expected)
		var/list/sleeves = dummy.overlays_standing[text2num(layer)]
		if(!length(sleeves))
			TEST_FAIL("[species_type] ([body_gender]) has no [expected[layer]] sleeves")
			continue
		var/mutable_appearance/sleeve = sleeves[1]
		TEST_ASSERT_EQUAL(sleeve.icon_state, "r_[expected[layer]][suffix]", "[species_type] ([body_gender]) uses the wrong sleeves")
