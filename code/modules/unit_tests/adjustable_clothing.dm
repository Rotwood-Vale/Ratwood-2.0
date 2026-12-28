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
