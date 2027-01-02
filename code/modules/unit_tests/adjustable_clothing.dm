/datum/unit_test/adjustable_clothing_cycle

/datum/unit_test/adjustable_clothing_cycle/Run()
	for(var/clothing_type in subtypesof(/obj/item/clothing))
		var/obj/item/clothing/item = new clothing_type(run_loc_floor_bottom_left)
		var/datum/component/adjustable_clothing/adjust = item.GetComponent(/datum/component/adjustable_clothing)
		if(adjust)
			var/closed_coverage = item.body_parts_covered_dynamic
			for(var/i in 1 to length(adjust.states))
				adjust.set_stage(adjust.stage == length(adjust.states) ? 1 : adjust.stage + 1)
			if(adjust.stage != 1 || item.body_parts_covered_dynamic != closed_coverage || item.icon_state != initial(item.icon_state))
				TEST_FAIL("[clothing_type] did not return to its closed state after a full cycle")
		qdel(item)

/datum/unit_test/adjustable_clothing_damage

/datum/unit_test/adjustable_clothing_damage/Run()
	var/obj/item/clothing/coif = allocate(/obj/item/clothing/neck/roguetown/chaincoif/full)
	var/datum/component/adjustable_clothing/adjust = coif.GetComponent(/datum/component/adjustable_clothing)
	TEST_ASSERT_NOTNULL(adjust, "full chain coif has no adjustable_clothing")

	adjust.set_stage(2)
	coif.body_parts_covered_dynamic &= ~HEAD
	adjust.set_stage(3)
	adjust.set_stage(1)
	TEST_ASSERT_EQUAL(coif.body_parts_covered_dynamic, initial(coif.body_parts_covered) & ~HEAD, "zone torn while lowered should stay missing when closed")

	coif.repair_coverage()
	adjust.set_stage(2)
	TEST_ASSERT_EQUAL(coif.body_parts_covered_dynamic, NECK|HAIR|EARS|HEAD, "repaired zone should come back in other states")

///A hood in the mask slot hides the face, but only while it is up, and the hair only once tucked in by hand.
/datum/unit_test/mask_slot_hood_identity

/datum/unit_test/mask_slot_hood_identity/Run()
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human/consistent)
	wearer.real_name = "Hood Tester"
	var/obj/item/clothing/hood = allocate(/obj/item/clothing/head/roguetown/roguehood)
	TEST_ASSERT_EQUAL(wearer.get_face_name(""), wearer.real_name, "bare face should be recognizable")

	wearer.equip_to_slot(hood, SLOT_WEAR_MASK)
	TEST_ASSERT_EQUAL(wearer.get_face_name(""), "", "hood equipped in the mask slot should hide the face")
	TEST_ASSERT(!(wearer.obscured_flags & HIDEHAIR), "hood in the mask slot should not hide hair")

	var/datum/component/adjustable_clothing/adjust = hood.GetComponent(/datum/component/adjustable_clothing)
	adjust.on_attack_right(wearer)
	TEST_ASSERT_EQUAL(wearer.get_face_name(""), wearer.real_name, "lowered hood should show the face")
	adjust.on_attack_right(wearer)
	TEST_ASSERT_EQUAL(wearer.get_face_name(""), "", "raised hood should hide the face again")

	hood.MiddleClick(wearer)
	TEST_ASSERT(wearer.obscured_flags & HIDEHAIR, "middle-click should tuck the hair in")
	TEST_ASSERT_EQUAL(wearer.get_face_name(""), "", "tucking the hair in should keep the face hidden")
	adjust.on_attack_right(wearer)
	TEST_ASSERT(!(wearer.obscured_flags & HIDEHAIR), "lowering the hood should show tucked hair")
	hood.MiddleClick(wearer)
	TEST_ASSERT(!(wearer.obscured_flags & HIDEHAIR), "a lowered hood should not tuck hair in")
	adjust.on_attack_right(wearer)
	TEST_ASSERT(wearer.obscured_flags & HIDEHAIR, "raising the hood should tuck the hair back in")

	var/mob/living/carbon/human/duchess = allocate(/mob/living/carbon/human/consistent)
	duchess.equip_to_slot(allocate(/obj/item/clothing/head/roguetown/duchess_hood), SLOT_WEAR_MASK)
	TEST_ASSERT(!(duchess.obscured_flags & HIDEHAIR), "hood without adjust states should not hide hair in the mask slot either")

	var/mob/living/carbon/human/head_wearer = allocate(/mob/living/carbon/human/consistent)
	hood = allocate(/obj/item/clothing/head/roguetown/roguehood)
	adjust = hood.GetComponent(/datum/component/adjustable_clothing)
	head_wearer.equip_to_slot(hood, SLOT_HEAD)
	hood.MiddleClick(head_wearer)
	hood.MiddleClick(head_wearer)
	TEST_ASSERT(head_wearer.obscured_flags & HIDEHAIR, "middle-click should tuck the hair back in on the head")
	adjust.on_attack_right(head_wearer)
	TEST_ASSERT(!(head_wearer.obscured_flags & HIDEHAIR), "lowering the hood on the head should show tucked hair")
	hood.MiddleClick(head_wearer)
	TEST_ASSERT(!(head_wearer.obscured_flags & HIDEHAIR), "a lowered hood on the head should not tuck hair in")
