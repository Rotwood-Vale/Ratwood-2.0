/datum/unit_test/arachnid_weaving/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTH), EAST)
	var/mob/living/carbon/human/consistent/weaver = allocate(/mob/living/carbon/human/consistent, center)
	weaver.set_species(/datum/species/arachnid)
	var/list/expected_types = list(/obj/effect/proc_holder/spell/self/spin_web, /obj/effect/proc_holder/spell/self/spin_silk_bed, /obj/effect/proc_holder/spell/targeted/weave_rescue_cocoon)
	var/list/weaving_actions = list()
	for(var/obj/effect/proc_holder/spell/option as anything in weaver.mob_spell_list)
		if(!istype(option, /obj/effect/proc_holder/spell/self/spin_web) && !istype(option, /obj/effect/proc_holder/spell/self/spin_silk_bed) && !istype(option, /obj/effect/proc_holder/spell/targeted/weave_rescue_cocoon))
			continue
		TEST_ASSERT(option.type in expected_types, "Only the retained web, bed and cocoon abilities should be granted.")
		TEST_ASSERT_EQUAL(option.action.owner, weaver, "Each ability must retain its owner.")
		TEST_ASSERT(option.action in weaver.actions, "Every retained ability must have a visible button.")
		TEST_ASSERT(icon_exists(option.action_icon, option.overlay_state), "Retained ability button art is missing.")
		weaving_actions += option.action
	TEST_ASSERT_EQUAL(length(weaving_actions), 3, "Arachnids must have three retained weaving abilities.")
	var/obj/effect/proc_holder/spell/self/spin_web/web_spell = locate() in weaver.mob_spell_list
	var/obj/effect/proc_holder/spell/self/spin_silk_bed/bed_spell = locate() in weaver.mob_spell_list
	var/obj/effect/proc_holder/spell/targeted/weave_rescue_cocoon/cocoon_spell = locate() in weaver.mob_spell_list
	TEST_ASSERT_EQUAL(web_spell.spin_time, 4 SECONDS, "Normal web casting time.")
	TEST_ASSERT_EQUAL(bed_spell.spin_time, 8 SECONDS, "Normal bedding casting time.")
	web_spell.charge_counter = 0
	TEST_ASSERT(!web_spell.action.IsAvailable(), "A cooling-down web button must be unavailable.")
	TEST_ASSERT_EQUAL(web_spell.charge_counter, 0, "Checking readiness must not refund a cooldown.")
	TEST_ASSERT_EQUAL(bed_spell.charge_counter, bed_spell.recharge_time, "Web cooldown must not consume bed cooldown.")
	TEST_ASSERT_EQUAL(cocoon_spell.charge_counter, 3, "Web cooldown must not consume cocoon charges.")
	var/datum/species/arachnid/species = weaver.dna.species
	species.remove_web_spells(weaver)
	for(var/obj/effect/proc_holder/spell/spell in list(web_spell, bed_spell, cocoon_spell))
		TEST_ASSERT(!(spell in weaver.mob_spell_list), "Removing weaving must remove every retained spell.")
	for(var/datum/action/action as anything in weaving_actions)
		TEST_ASSERT(!(action in weaver.actions), "Removing weaving must remove every retained ability button.")

/datum/unit_test/arachnid_weaving_upgrades/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTH), EAST)
	var/mob/living/carbon/human/consistent/weaver = allocate(/mob/living/carbon/human/consistent, center)
	weaver.set_species(/datum/species/arachnid)
	ADD_TRAIT(weaver, TRAIT_INFINITE_STAMINA, TRAIT_GENERIC)
	var/obj/effect/proc_holder/spell/self/spin_silk_bed/spell = locate() in weaver.mob_spell_list
	spell.spin_time = 3
	allocate(/obj/structure/fluff/pillow, center)
	TEST_ASSERT(spell.cast(weaver), "Bed weaving must allow nonblocking decoration.")
	var/obj/structure/bed/rogue/silk/bed = locate() in center
	TEST_ASSERT(bed && !bed.upgraded && spell.can_place(center), "First weave must leave upgradeable bedding.")
	allocated += bed
	TEST_ASSERT(spell.cast(weaver), "Second weave must upgrade the bed.")
	TEST_ASSERT_EQUAL(locate(/obj/structure/bed/rogue/silk) in center, bed, "Upgrade must preserve the bed.")
	TEST_ASSERT(bed.upgraded && bed.sleepy == 3 && !spell.can_place(center), "Completed bedding must reject another weave.")

/datum/unit_test/arachnid_web_chain
	var/passes_started = 0
	var/cancel_mode
	var/cooldown_held = FALSE
	var/obj/effect/proc_holder/spell/self/spin_web/web_spell
	/// Mind used for framework and action-availability checks.
	var/datum/mind/test_mind

/datum/unit_test/arachnid_web_chain/Destroy()
	QDEL_NULL(test_mind)
	return ..()

/datum/unit_test/arachnid_web_chain/proc/on_pass_started(mob/source)
	SIGNAL_HANDLER
	passes_started++
	if(passes_started == 2)
		cooldown_held = web_spell.charge_counter == 0
		addtimer(CALLBACK(src, PROC_REF(interrupt_chain), source, get_turf(source)), 1)

/datum/unit_test/arachnid_web_chain/proc/interrupt_chain(mob/source, turf/start)
	switch(cancel_mode)
		if("move")
			source.forceMove(get_step(start, EAST))
		if("cancel")
			source.doing = FALSE
		if("delete")
			var/obj/structure/spider/stickyweb/web = locate() in start
			qdel(web)

/datum/unit_test/arachnid_web_chain/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTH), EAST)
	var/mob/living/carbon/human/consistent/weaver = allocate(/mob/living/carbon/human/consistent, center)
	weaver.set_species(/datum/species/arachnid)
	weaver.mind_initialize()
	test_mind = weaver.mind
	weaver.notransform = TRUE
	weaver.STAINT = SPELL_SCALING_THRESHOLD
	web_spell = locate() in weaver.mob_spell_list
	web_spell.spin_time = 3
	for(var/exhausted in list(FALSE, TRUE))
		weaver.doing = !exhausted
		weaver.stamina = exhausted ? weaver.max_stamina : 0
		var/stamina = weaver.stamina
		TEST_ASSERT(web_spell.cast_check(FALSE, weaver), "Failed attempts must pass through reservation.")
		TEST_ASSERT(!web_spell.perform(null, user = weaver), "Busy/exhausted weaving must fail.")
		TEST_ASSERT_EQUAL(weaver.stamina, stamina, "Failed weaving must not spend stamina.")
		TEST_ASSERT(!(locate(/obj/structure/spider/stickyweb) in center), "Failed weaving must not create silk.")
	weaver.doing = FALSE
	weaver.stamina = 0
	TEST_ASSERT(web_spell.action.IsAvailable(), "A failed first pass must refund its reservation.")
	ADD_TRAIT(weaver, TRAIT_INFINITE_STAMINA, TRAIT_GENERIC)
	RegisterSignal(weaver, COMSIG_DO_AFTER_BEGAN, PROC_REF(on_pass_started))
	for(var/mode in list("move", "cancel", "delete", "dense"))
		web_spell.finish_recharge()
		weaver.forceMove(center)
		passes_started = 0
		cancel_mode = mode == "dense" ? null : mode
		TEST_ASSERT(web_spell.cast_check(FALSE, weaver) && web_spell.perform(null, user = weaver), "Framework weaving failed.")
		TEST_ASSERT(cooldown_held && !weaver.doing && !web_spell.halve_next_cooldown, "Weaving must hold recharge and clean up its state.")
		TEST_ASSERT_EQUAL(web_spell.recharge_time - web_spell.charge_counter, (mode == "dense" ? 30 SECONDS : 15 SECONDS), "Incorrect partial/full cooldown.")
		var/obj/structure/spider/stickyweb/web = locate() in center
		if(mode == "delete")
			TEST_ASSERT(!web, "A deleted foundation must not be recreated.")
		else
			TEST_ASSERT(istype(web, mode == "dense" ? /obj/structure/spider/stickyweb/thick : /obj/structure/spider/stickyweb/thin), "Incorrect weaving result.")
			allocated += web
		var/obj/effect/proc_holder/spell/self/spin_silk_bed/bed_spell = locate() in weaver.mob_spell_list
		if(mode == "dense")
			TEST_ASSERT(!web_spell.can_place(center) && !bed_spell.can_place(center), "Dense silk must reject overlapping webs and bedding.")
		else if(mode == "cancel")
			TEST_ASSERT(bed_spell.can_place(center), "A single thin web must permit bedding.")
		TEST_ASSERT(web_spell in SSfastprocess.processing, "Weaving must resume recharge processing.")
		// Drive the real process() to one decisecond before its deadline without waiting 15/30 seconds.
		web_spell.last_process_time = world.time - (web_spell.recharge_time - web_spell.charge_counter - 1)
		web_spell.process()
		TEST_ASSERT(!web_spell.action.IsAvailable(), "Recharge must not finish early.")
		if(mode == "cancel")
			sleep(2 * SSfastprocess.wait + world.tick_lag)
		else
			web_spell.last_process_time = world.time - 1
			web_spell.process()
		TEST_ASSERT(web_spell.action.IsAvailable(), "Recharge must restore button availability.")
		if(mode == "cancel")
			passes_started = 0
			cancel_mode = null
			TEST_ASSERT(web_spell.cast_check(FALSE, weaver) && web_spell.perform(null, user = weaver), "Thin silk must accept reinforcement.")
			TEST_ASSERT_EQUAL(passes_started, 1, "Reinforcement needs only the remaining pass.")
			TEST_ASSERT_EQUAL(web_spell.recharge_time - web_spell.charge_counter, 30 SECONDS, "Reinforcement must not retain the partial refund.")
		for(var/obj/structure/spider/stickyweb/created in center)
			allocated += created
			qdel(created)
	for(var/hasted in list(FALSE, TRUE))
		web_spell.finish_recharge()
		weaver.forceMove(center)
		weaver.STAINT = SPELL_SCALING_THRESHOLD + 2
		if(hasted)
			ADD_TRAIT(weaver, TRAIT_LEYLINE_HASTE, TRAIT_GENERIC)
		passes_started = 0
		cancel_mode = "cancel"
		TEST_ASSERT(web_spell.cast_check(FALSE, weaver) && web_spell.perform(null, user = weaver), "Adjusted partial weaving failed.")
		TEST_ASSERT_EQUAL(web_spell.recharge_time - web_spell.charge_counter, web_spell.calculate_cooldown(weaver) / 2, "Cooldown modifiers must precede the half refund.")
		var/obj/structure/spider/stickyweb/thin/thin = locate() in center
		TEST_ASSERT(thin, "Partial weaving must leave thin silk.")
		allocated += thin
		qdel(thin)
	UnregisterSignal(weaver, COMSIG_DO_AFTER_BEGAN)

/datum/unit_test/silkweaver_virtue/Run()
	var/turf/center = get_step(get_step(run_loc_floor_bottom_left, NORTH), EAST)
	var/mob/living/carbon/human/consistent/weaver = allocate(/mob/living/carbon/human/consistent, center)
	weaver.set_species(/datum/species/human/northern)
	var/datum/virtue/utility/silkweaver/virtue = allocate(/datum/virtue/utility/silkweaver)
	TEST_ASSERT(GLOB.virtues[virtue.type], "Silkweaver must be registered for character creation.")
	TEST_ASSERT(virtue.apply_generic_effects(weaver), "A Humen must be able to receive Silkweaver.")
	TEST_ASSERT(HAS_TRAIT_FROM(weaver, TRAIT_WEBWALK, TRAIT_VIRTUE), "Silkweaver must grant Webwalk from the virtue source.")
	TEST_ASSERT(!HAS_TRAIT(weaver, TRAIT_VENOMOUS), "Silkweaver must not grant venom.")
	TEST_ASSERT(!HAS_TRAIT(weaver, TRAIT_LONGSTRIDER), "Silkweaver must not grant Longstrider.")
	TEST_ASSERT(!HAS_TRAIT(weaver, TRAIT_CALTROPIMMUNE), "Silkweaver must not grant caltrop immunity.")
	TEST_ASSERT(!(locate(/obj/effect/proc_holder/spell/targeted/weave_rescue_cocoon) in weaver.mob_spell_list), "Silkweaver must not grant a cocoon spell.")
	var/obj/effect/proc_holder/spell/self/spin_web/web_spell = locate() in weaver.mob_spell_list
	var/obj/effect/proc_holder/spell/self/spin_silk_bed/bed_spell = locate() in weaver.mob_spell_list
	TEST_ASSERT(web_spell && bed_spell && bed_spell.basic_only, "Both weaving spells must be present, with restricted bedding.")
	TEST_ASSERT(web_spell.action in weaver.actions, "Web weaving button must be visible.")
	TEST_ASSERT(bed_spell.action in weaver.actions, "Bed weaving button must be visible.")
	var/spell_count = length(weaver.mob_spell_list)
	virtue.apply_generic_effects(weaver)
	TEST_ASSERT_EQUAL(length(weaver.mob_spell_list), spell_count, "Applying Silkweaver twice must not duplicate spells.")
	ADD_TRAIT(weaver, TRAIT_INFINITE_STAMINA, TRAIT_GENERIC)
	web_spell.spin_time = 3
	bed_spell.spin_time = 3
	TEST_ASSERT(web_spell.cast(weaver), "Silkweaver must be able to weave and reinforce webs.")
	var/obj/structure/spider/stickyweb/thick/web = locate() in center
	TEST_ASSERT(web, "An uninterrupted cast must create thick webbing.")
	allocated += web
	for(var/i in 1 to 20)
		TEST_ASSERT(web.CanPass(weaver, center), "Silkweaver must be able to pass through webs.")
	qdel(web)
	TEST_ASSERT(bed_spell.cast(weaver), "Silkweaver must be able to create basic bedding.")
	var/obj/structure/bed/rogue/silk/bed = locate() in center
	TEST_ASSERT(bed && !bed.upgraded && bed.sleepy == 2, "Silkweaver bedding must have bedroll comfort.")
	allocated += bed
	var/start_stamina = weaver.stamina
	TEST_ASSERT(!bed_spell.can_place(center) && !bed_spell.cast(weaver), "Silkweaver must not be able to upgrade existing bedding.")
	TEST_ASSERT(!bed.upgraded && bed.sleepy == 2 && weaver.stamina == start_stamina, "A rejected upgrade must not alter the bed or spend stamina.")
	weaver.set_species(/datum/species/arachnid)
	TEST_ASSERT(!bed_spell.basic_only && bed_spell.can_place(center), "Arachnid form must retain natural bed upgrades.")
	TEST_ASSERT(locate(/obj/effect/proc_holder/spell/targeted/weave_rescue_cocoon) in weaver.mob_spell_list, "Arachnid form must retain its cocoon.")
	var/weaving_count = 0
	for(var/obj/effect/proc_holder/spell/option as anything in weaver.mob_spell_list)
		if(istype(option, /obj/effect/proc_holder/spell/self/spin_web) || istype(option, /obj/effect/proc_holder/spell/self/spin_silk_bed))
			weaving_count++
	TEST_ASSERT_EQUAL(weaving_count, 2, "Species gain must not duplicate Silkweaver spells.")
	TEST_ASSERT(bed_spell.cast(weaver) && bed.upgraded, "Natural Arachnid weaving must upgrade bedding.")
	weaver.set_species(/datum/species/human/northern)
	TEST_ASSERT(HAS_TRAIT(weaver, TRAIT_WEBWALK), "Losing Arachnid form must preserve virtue Webwalk.")
	TEST_ASSERT(web_spell in weaver.mob_spell_list, "Losing Arachnid form must preserve virtue web weaving.")
	TEST_ASSERT(bed_spell in weaver.mob_spell_list && bed_spell.basic_only, "Losing Arachnid form must restore the basic-only restriction.")
	TEST_ASSERT(!(locate(/obj/effect/proc_holder/spell/targeted/weave_rescue_cocoon) in weaver.mob_spell_list), "Losing Arachnid form must remove the racial cocoon.")
