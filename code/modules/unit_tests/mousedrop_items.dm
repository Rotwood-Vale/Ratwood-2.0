/datum/unit_test/mousedrop_items
	priority = TEST_PRE

/datum/unit_test/mousedrop_items/Run()
	var/turf/source = run_loc_floor_bottom_left
	var/turf/adjacent = get_step(source, EAST)
	var/turf/two_away = get_step(adjacent, EAST)
	var/obj/item/item = allocate(/obj/item, source)

	TEST_ASSERT(!item.try_mouse_drop_to_turf(source, two_away), "An item moved more than one turf")
	TEST_ASSERT_EQUAL(item.loc, source, "A refused non-adjacent drop changed the item's location")
	TEST_ASSERT(item.try_mouse_drop_to_turf(source, adjacent), "An item could not move to an adjacent turf")
	TEST_ASSERT_EQUAL(item.loc, adjacent, "An adjacent turf drop did not move the item")
	TEST_ASSERT(!item.try_mouse_drop_to_turf(source, adjacent), "An item moved after its source turf changed")

	var/turf/diagonal = get_step(source, NORTHEAST)
	var/obj/item/diagonal_item = allocate(/obj/item, source)
	TEST_ASSERT(diagonal && diagonal_item.try_mouse_drop_to_turf(source, diagonal), "An item could not move to a diagonally adjacent turf")
	TEST_ASSERT_EQUAL(diagonal_item.loc, diagonal, "A diagonal drop did not move the item")
