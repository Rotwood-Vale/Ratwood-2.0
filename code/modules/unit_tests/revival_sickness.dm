/// Sets every stat on a test mob to the same value.
/proc/revival_sickness_test_set_stats(mob/living/carbon/human/target, value)
	for(var/stat in MOBSTATS)
		target.change_stat(stat, value - target.get_stat(stat))

/// Winds a sickness back as if its revival happened `elapsed` deciseconds ago with no recovery bonuses (5 minute grace period).
/proc/revival_sickness_test_rewind(datum/status_effect/debuff/revival_sickness/sickness, elapsed)
	sickness.recovery_progress = 0
	sickness.last_accrued_at = world.time - elapsed
	sickness.grace_ends_at = world.time + 5 MINUTES - elapsed

/// Each Revival Tier starts at its own penalty and recovery time, holds, then fades evenly to nothing.
/datum/unit_test/revival_sickness_tiers/Run()
	var/list/tiers = list(
		/datum/status_effect/debuff/revival_sickness = list(3, 20 MINUTES),
		/datum/status_effect/debuff/revival_sickness/lux = list(2, 10 MINUTES),
		/datum/status_effect/debuff/revival_sickness/chair = list(1, 5 MINUTES),
	)
	for(var/tier in tiers)
		var/expected_penalty = tiers[tier][1]
		var/expected_time = tiers[tier][2]
		var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
		revival_sickness_test_set_stats(patient, 12)
		var/datum/status_effect/debuff/revival_sickness/sickness = patient.apply_revival_sickness(tier)
		TEST_ASSERT(sickness, "[tier] was not applied")
		TEST_ASSERT_EQUAL(sickness.recovery_time, expected_time, "[tier] has the wrong recovery time")
		for(var/stat in MOBSTATS)
			TEST_ASSERT_EQUAL(patient.get_stat(stat), 12 - expected_penalty, "[tier] lowered [stat] by the wrong amount")
		TEST_ASSERT_EQUAL(sickness.penalty_for_progress(5 MINUTES - 1), expected_penalty, "[tier] faded during its hold")
		TEST_ASSERT_EQUAL(sickness.penalty_for_progress(expected_time - 1), 1, "[tier] is not at its last point just before recovery")
		patient.remove_status_effect(/datum/status_effect/debuff/revival_sickness)
		for(var/stat in MOBSTATS)
			TEST_ASSERT_EQUAL(patient.get_stat(stat), 12, "Removing [tier] did not restore [stat]")

	// Church tier steps: -3 until 10 minutes, -2 until 15, -1 until 20.
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
	var/datum/status_effect/debuff/revival_sickness/sickness = patient.apply_revival_sickness()
	TEST_ASSERT_EQUAL(sickness.penalty_for_progress(10 MINUTES - 1), 3, "Church sickness eased before 10 minutes")
	TEST_ASSERT_EQUAL(sickness.penalty_for_progress(10 MINUTES), 2, "Church sickness was not -2 at 10 minutes")
	TEST_ASSERT_EQUAL(sickness.penalty_for_progress(15 MINUTES), 1, "Church sickness was not -1 at 15 minutes")

	// The fade reaches the mob's stats through tick().
	patient.remove_status_effect(/datum/status_effect/debuff/revival_sickness)
	revival_sickness_test_set_stats(patient, 12)
	sickness = patient.apply_revival_sickness()
	revival_sickness_test_rewind(sickness, 12 MINUTES)
	sickness.tick(0, 0)
	TEST_ASSERT_EQUAL(patient.get_stat(STATKEY_STR), 10, "Church sickness at 12 minutes did not lower strength by 2")

/// Revival Sickness never takes a stat below 7, measured without other effects' stat changes.
/datum/unit_test/revival_sickness_stat_floor/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
	revival_sickness_test_set_stats(patient, 12)
	patient.change_stat(STATKEY_STR, 8 - patient.get_stat(STATKEY_STR))
	patient.change_stat(STATKEY_CON, 6 - patient.get_stat(STATKEY_CON))
	patient.apply_revival_sickness()
	TEST_ASSERT_EQUAL(patient.get_stat(STATKEY_STR), 7, "Strength 8 was not floored at 7")
	TEST_ASSERT_EQUAL(patient.get_stat(STATKEY_CON), 6, "A stat already below 7 was lowered")
	TEST_ASSERT_EQUAL(patient.get_stat(STATKEY_PER), 9, "An ordinary stat did not take the full penalty")
	patient.remove_status_effect(/datum/status_effect/debuff/revival_sickness)
	TEST_ASSERT_EQUAL(patient.get_stat(STATKEY_STR), 8, "Floored strength was not restored")
	TEST_ASSERT_EQUAL(patient.get_stat(STATKEY_CON), 6, "An untouched stat changed on removal")

	// Body rot is applied before the revival; the sickness still takes its full share on top.
	var/mob/living/carbon/human/rotted = allocate(/mob/living/carbon/human/consistent)
	revival_sickness_test_set_stats(rotted, 10)
	rotted.apply_status_effect(/datum/status_effect/debuff/rotted)
	rotted.apply_revival_sickness()
	TEST_ASSERT_EQUAL(rotted.get_stat(STATKEY_STR), 5, "Rot and Revival Sickness did not stack in full")

	// A buff active at revival can't let the sickness pass the floor once it wears off.
	var/mob/living/carbon/human/buffed = allocate(/mob/living/carbon/human/consistent)
	revival_sickness_test_set_stats(buffed, 7)
	buffed.apply_status_effect(/datum/status_effect/buff/vigorized)
	buffed.apply_revival_sickness()
	buffed.remove_status_effect(/datum/status_effect/buff/vigorized)
	TEST_ASSERT_EQUAL(buffed.get_stat(STATKEY_SPD), 7, "Revival Sickness passed the floor after a buff wore off")

/// Dying in the grace period leaves the body revivable; dying in the risk window does not.
/datum/unit_test/revival_sickness_death/Run()
	var/mob/living/carbon/human/grace_death = allocate(/mob/living/carbon/human/consistent)
	var/datum/status_effect/debuff/revival_sickness/sickness = grace_death.apply_revival_sickness()
	revival_sickness_test_rewind(sickness, 5 MINUTES - 1)
	grace_death.death()
	TEST_ASSERT(!HAS_TRAIT(grace_death, TRAIT_DNR), "Dying in the grace period made the body DNR")
	TEST_ASSERT(!grace_death.has_status_effect(/datum/status_effect/debuff/revival_sickness), "Revival Sickness survived the death")
	TEST_ASSERT_NULL(grace_death.apply_revival_sickness(), "Revival Sickness was applied to a corpse")

	var/mob/living/carbon/human/risk_death = allocate(/mob/living/carbon/human/consistent)
	sickness = risk_death.apply_revival_sickness()
	revival_sickness_test_rewind(sickness, 5 MINUTES)
	risk_death.death()
	TEST_ASSERT(HAS_TRAIT_FROM(risk_death, TRAIT_DNR, REVIVAL_RISK_TRAIT), "Dying in the risk window did not make the body DNR")
	REMOVE_TRAIT(risk_death, TRAIT_DNR, TRAIT_GENERIC)
	TEST_ASSERT(HAS_TRAIT(risk_death, TRAIT_DNR), "Removing generic DNR cleared risk window DNR")

	// Even with no tick since, a death after the full recovery time is safe.
	var/mob/living/carbon/human/late_death = allocate(/mob/living/carbon/human/consistent)
	sickness = late_death.apply_revival_sickness()
	revival_sickness_test_rewind(sickness, 20 MINUTES)
	late_death.death()
	TEST_ASSERT(!HAS_TRAIT(late_death, TRAIT_DNR), "Dying after recovery, before the next tick, made the body DNR")

	// The Chair tier never has a risk window, whatever the tick timing.
	var/mob/living/carbon/human/chair_death = allocate(/mob/living/carbon/human/consistent)
	sickness = chair_death.apply_revival_sickness(/datum/status_effect/debuff/revival_sickness/chair)
	revival_sickness_test_rewind(sickness, 5 MINUTES)
	TEST_ASSERT(!sickness.in_risk_window(), "The Chair tier had a risk window as its grace period ended")
	chair_death.death()
	TEST_ASSERT(!HAS_TRAIT(chair_death, TRAIT_DNR), "Dying as a Chair revival's grace period ended made the body DNR")

	var/mob/living/carbon/human/survivor = allocate(/mob/living/carbon/human/consistent)
	sickness = survivor.apply_revival_sickness()
	revival_sickness_test_rewind(sickness, 20 MINUTES)
	sickness.tick(0, 0)
	TEST_ASSERT(!survivor.has_status_effect(/datum/status_effect/debuff/revival_sickness), "Revival Sickness did not end at full recovery")
	survivor.death()
	TEST_ASSERT(!HAS_TRAIT(survivor, TRAIT_DNR), "Dying after the risk window made the body DNR")

/// Rot cure lifts the stat penalty but not the risk window.
/datum/unit_test/revival_sickness_rot_cure/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
	revival_sickness_test_set_stats(patient, 12)
	var/datum/status_effect/debuff/revival_sickness/sickness = patient.apply_revival_sickness()
	var/datum/reagent/rotcure/cure = new
	cure.volume = 10
	cure.on_mob_life(patient)
	qdel(cure)
	TEST_ASSERT(patient.has_status_effect(/datum/status_effect/debuff/revival_sickness), "Rot cure removed Revival Sickness outright")
	for(var/stat in MOBSTATS)
		TEST_ASSERT_EQUAL(patient.get_stat(stat), 12, "Rot cure did not restore [stat]")
	sickness.tick(0, 0)
	TEST_ASSERT_EQUAL(patient.get_stat(STATKEY_STR), 12, "The stat penalty came back after rot cure")
	revival_sickness_test_rewind(sickness, 6 MINUTES)
	patient.death()
	TEST_ASSERT(HAS_TRAIT(patient, TRAIT_DNR), "Rot cure ended the risk window")

/// Resting, food and vigor speed recovery, capped.
/datum/unit_test/revival_sickness_recovery_rate/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
	var/datum/status_effect/debuff/revival_sickness/sickness = patient.apply_revival_sickness()
	TEST_ASSERT_EQUAL(sickness.get_recovery_rate(), 1, "Recovery ran faster with no bonuses")
	patient.apply_status_effect(/datum/status_effect/buff/vigorized)
	TEST_ASSERT(abs(sickness.get_recovery_rate() - 1.1) < 0.001, "Vigorized did not speed recovery")
	var/obj/structure/chair/seat = allocate(/obj/structure/chair, run_loc_floor_bottom_left)
	patient.forceMove(seat.loc)
	seat.buckle_mob(patient, force = TRUE)
	TEST_ASSERT(abs(sickness.get_recovery_rate() - 1.3) < 0.001, "Sitting did not speed recovery")
	seat.unbuckle_mob(patient, force = TRUE)

/// A death that turns the corpse deadite still settles Revival Sickness, and the deadite's stat snapshot leaves the penalty out.
/datum/unit_test/revival_sickness_deadite_death
	var/datum/mind/test_mind

/datum/unit_test/revival_sickness_deadite_death/Destroy()
	QDEL_NULL(test_mind)
	return ..()

/datum/unit_test/revival_sickness_deadite_death/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
	patient.mind_initialize()
	test_mind = patient.mind
	revival_sickness_test_set_stats(patient, 12)
	var/datum/status_effect/debuff/revival_sickness/sickness = patient.apply_revival_sickness()
	revival_sickness_test_rewind(sickness, 6 MINUTES)
	patient.death()
	TEST_ASSERT(test_mind.has_antag_datum(/datum/antagonist/zombie), "The corpse did not turn deadite, so this test exercised nothing")
	TEST_ASSERT(HAS_TRAIT_FROM(patient, TRAIT_DNR, REVIVAL_RISK_TRAIT), "Dying in the risk window outside town did not make the body DNR")
	test_mind.remove_antag_datum(/datum/antagonist/zombie)
	TEST_ASSERT_EQUAL(patient.get_stat(STATKEY_STR), 12, "Curing the deadite restored a strength snapshot that kept the sickness penalty")

/// A living mob that still has Revival Sickness never died: re-applying it, as an ooze reform does, keeps the one it has.
/datum/unit_test/revival_sickness_no_reset/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human/consistent)
	var/datum/status_effect/debuff/revival_sickness/sickness = patient.apply_revival_sickness(/datum/status_effect/debuff/revival_sickness/lux)
	revival_sickness_test_rewind(sickness, 6 MINUTES)
	TEST_ASSERT_EQUAL(patient.apply_revival_sickness(), sickness, "Re-applying replaced a living mob's Revival Sickness")
	TEST_ASSERT(sickness.in_risk_window(), "Re-applying reset the grace period")
