/datum/unit_test/arachnid_cocoon_treatment/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, center)
	var/obj/item/bodypart/chest = patient.get_bodypart(BODY_ZONE_CHEST)
	var/datum/wound/slash/wound = new
	wound.apply_to_bodypart(chest)
	var/wound_bleeding = wound.bleed_rate
	patient.adjustBruteLoss(20)
	patient.adjustFireLoss(20)
	patient.adjustOxyLoss(20)
	patient.set_blood_volume(300)
	patient.bleedsuppress = TRUE
	patient.physiology.bleed_mod = 0.5
	var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
	TEST_ASSERT(cocoon.enclose(patient), "Wounded patient must be rescuable.")
	TEST_ASSERT_EQUAL(patient.loc, cocoon, "Patient must be contained.")
	TEST_ASSERT(!cocoon.Exit(patient), "Ordinary movement must not bypass containment.")
	var/mob/living/carbon/human/consistent/second = allocate(/mob/living/carbon/human/consistent, center)
	TEST_ASSERT(!cocoon.enclose(second), "An occupied cocoon must reject another patient.")
	patient.bleed(10)
	TEST_ASSERT_EQUAL(patient.get_blood_volume(), 300, "Compression must stop bleeding.")
	STOP_PROCESSING(SSobj, cocoon)
	var/brute = patient.getBruteLoss()
	var/burn = patient.getFireLoss()
	var/oxygen = patient.getOxyLoss()
	cocoon.process()
	TEST_ASSERT_EQUAL(patient.get_blood_volume(), 300, "Treatment must wait for its two-second cooldown.")
	// At an exact deadline SSobj must treat now, rather than skipping another two-second tick.
	COOLDOWN_START(cocoon, treatment_cooldown, 0)
	cocoon.process()
	TEST_ASSERT(patient.getBruteLoss() < brute && patient.getFireLoss() < burn, "Treatment must slowly heal brute and burns.")
	TEST_ASSERT(patient.getOxyLoss() < oxygen, "Treatment must support oxygen recovery.")
	TEST_ASSERT_EQUAL(patient.get_blood_volume(), 302, "Blood recovery must use the deliberately slow rate.")
	TEST_ASSERT(COOLDOWN_STARTED(cocoon, sensation_cooldown), "A healing sensation must start its message cooldown.")
	cocoon.process()
	TEST_ASSERT_EQUAL(patient.get_blood_volume(), 302, "Repeated processing must not bypass the treatment interval.")
	TEST_ASSERT_EQUAL(wound.bleed_rate, wound_bleeding, "Compression must not cure or rewrite bleeding wounds.")
	cocoon.open_cocoon("snipped")
	TEST_ASSERT(patient.bleedsuppress, "Release must preserve another treatment's suppression flag.")
	TEST_ASSERT_EQUAL(patient.physiology.bleed_mod, 0.5, "Release must preserve independent bleeding modifiers.")
	TEST_ASSERT(wound in patient.get_wounds(), "Opening must preserve the wound.")
	TEST_ASSERT(cocoon.opened && !cocoon.occupant && !HAS_TRAIT(patient, TRAIT_SILK_COMPRESSION), "Opening must clear containment and compression.")
	patient.bleedsuppress = FALSE
	patient.physiology.bleed_mod = 1
	var/blood_after = patient.get_blood_volume()
	patient.bleed(10)
	TEST_ASSERT(patient.get_blood_volume() < blood_after && !cocoon.enclose(patient), "Bleeding must resume and spent silk must not be reusable.")

/datum/unit_test/arachnid_cocoon_cleanup/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, center)
	var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
	cocoon.enclose(patient)
	patient.death()
	TEST_ASSERT_EQUAL(patient.loc, cocoon, "Death must leave the corpse inside.")
	TEST_ASSERT(!HAS_TRAIT(patient, TRAIT_SILK_COMPRESSION), "Death must stop restorative compression.")
	var/blood = patient.get_blood_volume()
	COOLDOWN_RESET(cocoon, treatment_cooldown)
	cocoon.process()
	TEST_ASSERT_EQUAL(patient.get_blood_volume(), blood, "A corpse must receive no healing.")
	cocoon.open_cocoon("snipped")
	TEST_ASSERT_EQUAL(patient.loc, center, "Cutting must release a corpse.")
	var/mob/living/carbon/human/consistent/other = allocate(/mob/living/carbon/human/consistent, center)
	var/obj/structure/spider/rescue_cocoon/removed = allocate(/obj/structure/spider/rescue_cocoon, center)
	removed.enclose(other)
	qdel(removed)
	TEST_ASSERT_EQUAL(other.loc, center, "Deleting a cocoon must release its occupant.")
	TEST_ASSERT(!HAS_TRAIT(other, TRAIT_SILK_COMPRESSION), "Deletion must remove only its temporary effect.")
	var/obj/structure/spider/rescue_cocoon/moved = allocate(/obj/structure/spider/rescue_cocoon, center)
	moved.enclose(other)
	other.forceMove(get_step(center, EAST))
	TEST_ASSERT(moved.opened && !moved.occupant && !HAS_TRAIT(other, TRAIT_SILK_COMPRESSION), "Forced exit must clear containment and compression.")
	var/obj/structure/spider/rescue_cocoon/empty = allocate(/obj/structure/spider/rescue_cocoon, center)
	empty.enclose(other)
	qdel(other)
	TEST_ASSERT_NULL(empty.occupant, "Deleting the patient must not leave a stale reference.")

/datum/unit_test/arachnid_cocoon_opening/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, center)
	var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
	cocoon.enclose(patient)
	cocoon.take_damage(1000, BRUTE, "blunt", FALSE)
	TEST_ASSERT(!QDELETED(cocoon), "Breaking an intact cocoon must leave a spent shell.")
	TEST_ASSERT_EQUAL(cocoon.icon_state, "smashed", "Damage must use the smashed shell art.")
	TEST_ASSERT_EQUAL(patient.loc, center, "Breaking must release the patient.")
	TEST_ASSERT(!HAS_TRAIT(patient, TRAIT_SILK_COMPRESSION), "Breaking must stop compression.")
	cocoon.take_damage(1000, BRUTE, "blunt", FALSE)
	TEST_ASSERT(QDELETED(cocoon), "A later damaging hit must remove the spent shell.")
	for(var/obj/item/natural/silk/silk in center)
		allocated += silk
	var/obj/structure/spider/rescue_cocoon/self_wrap = allocate(/obj/structure/spider/rescue_cocoon, center)
	patient.STASTR = 10
	TEST_ASSERT_EQUAL(self_wrap.escape_time(patient), 30 SECONDS, "Baseline escape must be half rope time.")
	patient.STASTR = 12
	TEST_ASSERT_EQUAL(self_wrap.escape_time(patient), 24 SECONDS, "Escape must retain Strength scaling.")
	patient.STASTR = 15
	TEST_ASSERT_EQUAL(self_wrap.escape_time(patient), 15 SECONDS, "High Strength must retain half rope timing.")

/datum/unit_test/arachnid_cocoon_snipping/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, center)
	var/mob/living/carbon/human/consistent/rescuer = allocate(/mob/living/carbon/human/consistent, center)
	rescuer.physiology.do_after_speed = 0.05
	var/obj/item/tool = allocate(/obj/item, center)
	rescuer.used_intent = allocate(/datum/intent/snip)
	var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
	cocoon.enclose(patient)
	TEST_ASSERT(cocoon.attacked_by(tool, rescuer), "Snipping an occupied cocoon must complete.")
	TEST_ASSERT(!QDELETED(cocoon) && cocoon.opened, "The first snip must leave an opened shell.")
	TEST_ASSERT_EQUAL(cocoon.icon_state, "snipped", "Cutting must use its own artwork.")
	TEST_ASSERT_EQUAL(patient.loc, center, "Cutting must release the occupant.")
	TEST_ASSERT(!HAS_TRAIT(patient, TRAIT_SILK_COMPRESSION), "Cutting must remove compression.")
	TEST_ASSERT(cocoon.attacked_by(tool, rescuer), "A second snip must harvest the spent shell.")
	TEST_ASSERT(QDELETED(cocoon), "Harvesting must remove the spent shell.")
	var/yield = 0
	for(var/obj/item/natural/silk/silk in center)
		yield++
		allocated += silk
	TEST_ASSERT(yield >= 1 && yield <= 2, "Harvesting must match ordinary web snipping yield.")
	TEST_ASSERT(!rescuer.doing, "Snipping must release its timed-action lock.")

/datum/unit_test/arachnid_cocoon_escape/Run()
	var/turf/center = run_loc_floor_bottom_left
	for(var/spider_speak in list(FALSE, TRUE))
		var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, center)
		patient.notransform = TRUE
		patient.physiology.do_after_speed = 0.05
		if(spider_speak)
			patient.apply_status_effect(/datum/status_effect/buff/spider_speak)
		else
			patient.set_species(/datum/species/arachnid)
		var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
		TEST_ASSERT(cocoon.enclose(patient), "Escape fixture failed to enclose patient.")
		patient.stat = UNCONSCIOUS
		cocoon.container_resist(patient)
		TEST_ASSERT_EQUAL(patient.loc, cocoon, "Unconscious occupants must stay contained.")
		patient.stat = CONSCIOUS
		var/start = world.time
		patient.execute_resist()
		TEST_ASSERT_EQUAL(world.time, start, "Arachnids and Spider Speak must escape instantly.")
		TEST_ASSERT(patient.loc == center && cocoon.opened && !patient.doing, "Instant escape must release the patient and clear busy state.")
		if(spider_speak)
			var/obj/structure/spider/rescue_cocoon/second = allocate(/obj/structure/spider/rescue_cocoon, center)
			second.enclose(patient)
			patient.remove_status_effect(/datum/status_effect/buff/spider_speak)
			patient.STASTR = 15
			TEST_ASSERT_EQUAL(second.escape_time(patient), 15 SECONDS, "Normal escape must regain Strength scaling.")
			second.container_resist(patient)
			TEST_ASSERT(patient.loc == center && !patient.doing && !second.struggling, "Timed escape must release its action lock.")

/datum/unit_test/arachnid_cocoon_cast_lifecycle
	var/datum/mind/test_mind
	var/mob/living/patient
	var/obj/effect/proc_holder/spell/targeted/weave_rescue_cocoon/spell
	var/busy_rejected = FALSE

/datum/unit_test/arachnid_cocoon_cast_lifecycle/Destroy()
	QDEL_NULL(test_mind)
	return ..()

/datum/unit_test/arachnid_cocoon_cast_lifecycle/proc/interrupt_weave(mob/source)
	SIGNAL_HANDLER
	busy_rejected = !spell.charge_check(source, FALSE)
	addtimer(CALLBACK(patient, TYPE_PROC_REF(/atom/movable, forceMove), get_step(patient, EAST)), 1)

/datum/unit_test/arachnid_cocoon_cast_lifecycle/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/weaver = allocate(/mob/living/carbon/human/consistent, center)
	weaver.set_species(/datum/species/arachnid)
	weaver.mind_initialize()
	test_mind = weaver.mind
	weaver.notransform = TRUE
	patient = allocate(/mob/living/carbon/human/consistent, get_step(center, EAST))
	spell = locate() in weaver.mob_spell_list
	TEST_ASSERT_EQUAL(spell.weave_time, 5 SECONDS, "Normal cocoon cast duration.")
	TEST_ASSERT_EQUAL(spell.charge_delay, 5 MINUTES, "Normal independent charge delay.")
	spell.weave_time = 3
	RegisterSignal(weaver, COMSIG_DO_AFTER_BEGAN, PROC_REF(interrupt_weave))
	TEST_ASSERT(spell.cast_check(FALSE, weaver) && !spell.perform(list(patient), user = weaver), "Moving targets must interrupt framework casting.")
	UnregisterSignal(weaver, COMSIG_DO_AFTER_BEGAN)
	spell.revert_cast(weaver)
	TEST_ASSERT(busy_rejected && !weaver.doing && !spell.weaving && spell.charge_counter == 3, "Interrupted casts must clear busy state without spending charges.")
	TEST_ASSERT_EQUAL(length(spell.active_timers), 0, "Failed casts must not schedule charge returns.")
	patient.forceMove(get_step(center, EAST))
	spell.weave_time = 0
	for(var/use in 1 to 3)
		spell.charge_delay = use * 2 SECONDS
		TEST_ASSERT(spell.cast_check(FALSE, weaver) && spell.perform(list(patient), user = weaver), "Framework wrapping failed.")
		var/obj/structure/spider/rescue_cocoon/wrap = patient.loc
		TEST_ASSERT(istype(wrap), "Successful casting must create a cocoon.")
		allocated += wrap
		wrap.open_cocoon("snipped")
		TEST_ASSERT_EQUAL(spell.charge_counter, 3 - use, "Each cast must spend exactly one charge.")
		TEST_ASSERT_EQUAL(spell.action.IsAvailable(), use < 3, "Button availability must track remaining charges.")
	TEST_ASSERT(length(spell.active_timers) == 3 && !(spell in SSfastprocess.processing), "Each charge needs its own timer, without polling.")
	var/datum/timedevent/second_return = spell.active_timers[2]
	var/datum/timedevent/third_return = spell.active_timers[3]
	var/second_deadline = second_return.timeToRun
	var/third_deadline = third_return.timeToRun
	sleep(3 SECONDS)
	TEST_ASSERT_EQUAL(spell.charge_counter, 1, "Only the first due charge must recover.")
	TEST_ASSERT(second_return.timeToRun == second_deadline && third_return.timeToRun == third_deadline, "Returning a charge must not reset later deadlines.")
	sleep(2 SECONDS)
	TEST_ASSERT_EQUAL(spell.charge_counter, 2, "The second charge must recover independently.")
	sleep(2 SECONDS)
	TEST_ASSERT(spell.charge_counter == 3 && spell.action.IsAvailable() && !length(spell.active_timers), "All charges must recover and clear their timers.")
	spell.restore_charge()
	TEST_ASSERT_EQUAL(spell.charge_counter, 3, "Recovery must be capped at capacity.")
	patient.set_species(/datum/species/arachnid)
	TEST_ASSERT(spell.cast_check(FALSE, weaver) && spell.perform(list(patient), user = weaver), "Another Arachnid must be wrappable.")
	var/obj/structure/spider/rescue_cocoon/other_wrap = patient.loc
	allocated += other_wrap
	var/start = world.time
	patient.execute_resist()
	TEST_ASSERT_EQUAL(world.time, start, "Another Arachnid must escape instantly through Resist.")
	TEST_ASSERT_EQUAL(patient.loc, get_step(center, EAST), "Instant escape must release the recipient.")
	weaver.adjust_fire_stacks(5)
	weaver.ignite_mob(TRUE)
	TEST_ASSERT(spell.cast_check(FALSE, weaver) && spell.perform(list(weaver), user = weaver), "Burning Arachnids must be able to self-wrap.")
	var/obj/structure/spider/rescue_cocoon/self_wrap = weaver.loc
	allocated += self_wrap
	TEST_ASSERT(istype(self_wrap) && !weaver.on_fire, "Self-wrapping must extinguish flames.")
	weaver.execute_resist()
	TEST_ASSERT_EQUAL(weaver.loc, center, "Self-wrapped Arachnids must escape instantly.")
	var/list/pending = spell.active_timers.Copy()
	weaver.set_species(/datum/species/human/northern)
	TEST_ASSERT(!(locate(/obj/effect/proc_holder/spell/targeted/weave_rescue_cocoon) in weaver.mob_spell_list), "Species loss must remove cocooning.")
	for(var/datum/timedevent/timer as anything in pending)
		TEST_ASSERT(QDELETED(timer), "Deleting the ability must cancel its charge returns.")

/datum/unit_test/arachnid_cocoon_fire_entry/Run()
	var/turf/center = run_loc_floor_bottom_left
	for(var/fire_type in list(/datum/status_effect/fire_handler/fire_stacks, /datum/status_effect/fire_handler/fire_stacks/divine, /datum/status_effect/fire_handler/fire_stacks/sunder, /datum/status_effect/fire_handler/fire_stacks/sunder/blessed))
		var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, center)
		patient.adjust_fire_stacks(5, fire_type)
		patient.ignite_mob(TRUE)
		TEST_ASSERT(patient.on_fire, "The test patient must actually be burning before wrapping.")
		var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
		TEST_ASSERT(cocoon.enclose(patient), "A burning patient must be rescuable.")
		TEST_ASSERT(!patient.on_fire, "Completed silk must immediately extinguish the occupant.")
		TEST_ASSERT(!patient.has_status_effect(fire_type), "Extinguishing must remove the real fire effect, not just its cached flag.")
		TEST_ASSERT(!(cocoon.resistance_flags & FIRE_PROOF), "Smothering the occupant must not make silk fireproof.")
		cocoon.open_cocoon("snipped")
		patient.adjust_fire_stacks(5)
		patient.ignite_mob(TRUE)
		TEST_ASSERT(patient.on_fire, "A released patient must not retain fire immunity.")
		patient.extinguish_mob()

/datum/unit_test/arachnid_cocoon_fire_reignition/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, center)
	var/list/fire_types = list(/datum/status_effect/fire_handler/fire_stacks, /datum/status_effect/fire_handler/fire_stacks/divine, /datum/status_effect/fire_handler/fire_stacks/sunder, /datum/status_effect/fire_handler/fire_stacks/sunder/blessed)
	for(var/exit_mode in list("open", "move", "delete"))
		var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, get_turf(patient))
		cocoon.enclose(patient)
		for(var/fire_type in fire_types)
			patient.adjust_fire_stacks(5, fire_type)
		patient.ignite_mob(TRUE)
		TEST_ASSERT(!patient.on_fire && !length(cocoon.active_timers), "Ignition must be smothered synchronously, without timers.")
		for(var/fire_type in fire_types)
			TEST_ASSERT(!patient.has_status_effect(fire_type), "Every concurrent fire effect must be removed.")
		TEST_ASSERT(COOLDOWN_TIMELEFT(cocoon, smother_notice_cooldown), "Smother feedback needs a notice cooldown.")
		patient.adjust_fire_stacks(5)
		patient.ignite_mob(TRUE)
		TEST_ASSERT(!patient.on_fire, "A notice cooldown must not prevent extinguishing.")
		switch(exit_mode)
			if("open")
				cocoon.open_cocoon("snipped")
			if("move")
				patient.forceMove(get_step(patient, EAST))
			if("delete")
				qdel(cocoon)
		patient.adjust_fire_stacks(5)
		patient.ignite_mob(TRUE)
		TEST_ASSERT(patient.on_fire, "Exiting/deleting a cocoon must unregister smothering.")
		patient.extinguish_mob()

/datum/unit_test/arachnid_cocoon_fire_exception/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/mob/living/carbon/human/consistent/patient = allocate(/mob/living/carbon/human/consistent, center)
	ADD_TRAIT(patient, TRAIT_NO_EXTINGUISH, TRAIT_SOURCE_UNIT_TESTS)
	patient.adjust_fire_stacks(5)
	patient.ignite_mob(TRUE)
	var/obj/structure/spider/rescue_cocoon/cocoon = allocate(/obj/structure/spider/rescue_cocoon, center)
	TEST_ASSERT(!cocoon.enclose(patient), "Unextinguishable fire must not be silently overridden.")
	TEST_ASSERT_EQUAL(patient.loc, center, "A patient whose flames cannot be smothered must not remain trapped.")
	TEST_ASSERT(patient.on_fire, "The existing everlasting-fire rule must be preserved.")
	TEST_ASSERT(!HAS_TRAIT(patient, TRAIT_SILK_COMPRESSION), "Failed containment must leave no treatment effect.")
	REMOVE_TRAIT(patient, TRAIT_NO_EXTINGUISH, TRAIT_SOURCE_UNIT_TESTS)
	patient.extinguish_mob()
	var/obj/structure/spider/rescue_cocoon/reignited = allocate(/obj/structure/spider/rescue_cocoon, center)
	reignited.enclose(patient)
	ADD_TRAIT(patient, TRAIT_NO_EXTINGUISH, TRAIT_SOURCE_UNIT_TESTS)
	patient.adjust_fire_stacks(5)
	patient.ignite_mob(TRUE)
	TEST_ASSERT_EQUAL(patient.loc, center, "Unsmotherable ignition inside must release the patient.")
	TEST_ASSERT(reignited.opened, "Unsmotherable ignition must open the silk.")
	TEST_ASSERT(!HAS_TRAIT(patient, TRAIT_SILK_COMPRESSION), "Emergency opening must clean up treatment.")
	REMOVE_TRAIT(patient, TRAIT_NO_EXTINGUISH, TRAIT_SOURCE_UNIT_TESTS)
	patient.extinguish_mob()
