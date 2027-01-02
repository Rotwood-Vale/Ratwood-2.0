/// Checks who a targeted emote is aimed at, and that it only asks once at a time
/datum/unit_test/emote_targets

/datum/unit_test/emote_targets/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTH), EAST)
	var/mob/living/carbon/human/consistent/user = allocate(/mob/living/carbon/human/consistent, center)
	var/mob/living/carbon/human/consistent/neighbour = allocate(/mob/living/carbon/human/consistent, get_step(center, EAST))
	var/datum/emote/unit_test_target/emote = new

	TEST_ASSERT(emote.run_emote(user, intentional = TRUE, targetted = TRUE), "A targeted emote must run.")
	TEST_ASSERT_EQUAL(emote.last_target, neighbour, "The only person in sight must be picked without asking.")

	emote.last_target = null
	neighbour.rogue_sneaking = TRUE
	emote.run_emote(user, intentional = TRUE, targetted = TRUE)
	TEST_ASSERT_NULL(emote.last_target, "A sneaking person must not be picked without asking.")
	neighbour.rogue_sneaking = FALSE
	neighbour.invisibility = INVISIBILITY_MAXIMUM
	emote.run_emote(user, intentional = TRUE, targetted = TRUE)
	TEST_ASSERT_NULL(emote.last_target, "An invisible person must not be picked without asking.")
	neighbour.invisibility = initial(neighbour.invisibility)

	user.choosing_emote_target = TRUE
	TEST_ASSERT(!emote.run_emote(user, intentional = TRUE, targetted = TRUE), "A second targeted emote must not run while the list is open.")
	TEST_ASSERT_NULL(emote.last_target, "A refused emote must not pick anyone.")
	user.choosing_emote_target = FALSE

	allocate(/mob/living/carbon/human/consistent, get_step(center, NORTH))
	emote.run_emote(user, intentional = TRUE, targetted = TRUE)
	TEST_ASSERT_NULL(emote.last_target, "Nobody must be picked without asking when there is a choice.")
	TEST_ASSERT(!user.choosing_emote_target, "Closing the list must allow the next targeted emote.")

/// Remembers who it was aimed at
/datum/emote/unit_test_target
	message = "tests."
	message_param = "tests %t."
	/// Who the emote was last aimed at
	var/last_target

/datum/emote/unit_test_target/adjacentaction(mob/user, mob/target)
	last_target = target
