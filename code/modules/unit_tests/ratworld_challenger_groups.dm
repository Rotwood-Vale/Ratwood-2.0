/datum/unit_test/ratworld_challenger/group_lifecycle
	priority = TEST_DEFAULT - 1
/datum/unit_test/ratworld_challenger/group_committed_special
	priority = TEST_DEFAULT - 1
/datum/unit_test/ratworld_challenger/group_defense
	priority = TEST_DEFAULT - 1
/datum/unit_test/ratworld_challenger/group_safety
	priority = TEST_DEFAULT - 1
/datum/unit_test/ratworld_challenger/group_prediction
	priority = TEST_DEFAULT - 1
/datum/unit_test/ratworld_challenger/group_autonomous
	priority = TEST_DEFAULT - 1
/datum/unit_test/ratworld_challenger/group_budget
	priority = TEST_DEFAULT - 1
/datum/unit_test/ratworld_challenger/group_empty_profile
	priority = TEST_DEFAULT - 1

/datum/unit_test/ratworld_challenger/proc/group_opponent(mob/living/carbon/human/species/human/northern/frost_challenger/H, direction, path = /obj/item/rogueweapon/sword)
	var/mob/living/carbon/human/T = allocate(/mob/living/carbon/human/consistent/duel_test, get_step(H, direction))
	ADD_TRAIT(T, TRAIT_NODEF, "group_test")
	T.cmode = TRUE
	var/obj/item/W = duel_weapon(T, path)
	W.wield(T, FALSE)
	for(var/i in 1 to T.possible_a_intents.len)
		var/datum/intent/I = T.possible_a_intents[i]
		if(!I.no_attack && !I.swingdelay && !I.tranged)
			T.rog_intent_change(i)
			break
	T.used_intent = T.a_intent
	H.challenger_ai.track_hostile(T)
	return T

/datum/unit_test/ratworld_challenger/proc/group_attack(mob/living/carbon/human/T, mob/living/H, list/inflight)
	set waitfor = FALSE
	inflight[T] = TRUE
	T.face_atom(H)
	var/obj/item/W = T.get_active_held_item()
	if(W)
		W.melee_attack_chain(T, H)
	else

		T.rog_intent_change(4)
		T.used_intent = T.a_intent
		T.UnarmedAttack(H, TRUE)
	inflight[T] = FALSE

/datum/unit_test/ratworld_challenger/group_lifecycle/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist()
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	var/mob/living/A = AI.foe
	var/mob/living/B = group_opponent(H, NORTH)
	AI.commit_until = world.time + 4 SECONDS
	var/epoch = AI.generation
	var/resets = AI.encounter_resets
	var/commit = AI.commit_until
	var/datum/frost_challenger_memory/A_memory = AI.memory
	AI.confidence = 63
	AI.next_heal = world.time + 20 SECONDS
	for(var/i in 1 to 6)
		AI.incoming_swing(H, H, i % 2 ? A : B, B.get_active_held_item())
	TEST_ASSERT(AI.foe == A && AI.generation == epoch && AI.encounter_resets == resets, "Alternating attackers neither steal offensive focus nor reset encounter")
	TEST_ASSERT_EQUAL(AI.commit_until, commit, "Incoming attacks preserve offensive commitment")
	AI.set_target(B)
	TEST_ASSERT(AI.generation == epoch && AI.confidence == 63 && AI.next_heal > world.time, "Explicit offensive change preserves confidence, resources and encounter generation")
	TEST_ASSERT(AI.threat_for(A).history == A_memory, "Prior opponent retains individual memory")
	B.death()
	TEST_ASSERT(AI.foe == A && AI.hostiles.len == 1, "Target death selects remaining participant without resetting encounter")
	qdel(A)
	TEST_ASSERT(!AI.foe && !AI.hostiles.len && !AI.defense_timer, "Last deletion clears participant signals and reaction timer immediately")
	var/mob/living/C = group_opponent(H, SOUTH)
	AI.select_group_target()
	TEST_ASSERT(AI.foe == C && AI.confidence >= 63, "Reacquisition retains confidence during encounter grace")
	C.forceMove(locate(1, 1, 1))
	AI.refresh_hostiles(FALSE)
	TEST_ASSERT(!AI.foe && !AI.hostiles.len, "Departure removes participant and offensive reference")
	TEST_ASSERT_NULL(AI.signal_procs[C], "Departure unregisters every observation signal from that actor")
	AI.reset_combat()
	TEST_ASSERT(!AI.opponent_memories.len && !AI.watched_weapons.len && !AI.defensive_focus && !AI.defense_timer, "Full reset releases all histories, weapon signals and predictions")

/datum/unit_test/ratworld_challenger/group_committed_special/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist()
	var/mob/living/carbon/human/T = duel_target(H)
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	var/mob/living/B = group_opponent(H, NORTH)

	B.forceMove(get_step(T, H.used_hand == 1 ? NORTH : SOUTH))
	AI.sample_hostile(AI.threat_for(B), B)
	AI.observe()
	TEST_ASSERT_EQUAL(AI.native_sweep_targets(), 2, "Preview matches two actual native side-sweep tiles")
	AI.attack("special")
	AI.set_target(B)
	TEST_ASSERT(AI.active_special && AI.active_special.cast_target.resolve() == T, "Changing offensive selection preserves the already committed special target")
	sleep(10)
	TEST_ASSERT(T.getBruteLoss() > 0 && B.getBruteLoss() > 0, "Real native sweep damages both clustered opponents")
	TEST_ASSERT_EQUAL(AI.confirmed_attacks, 2, "Each actual multi-target hit is attributed once")
	TEST_ASSERT_NULL(AI.active_special, "Completed multi-target special releases its owned state")

/datum/unit_test/ratworld_challenger/group_defense/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist(/datum/frost_challenger_profile/cheater)
	var/mob/living/A = duel_target(H)
	var/mob/living/carbon/human/B = group_opponent(H, NORTH)
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	var/obj/item/W = B.get_active_held_item()
	AI.observe()
	var/epoch = AI.generation
	W.melee_attack_chain(B, H)
	TEST_ASSERT(AI.event_counts["perfect defend"] && AI.foe == A && AI.generation == epoch, "Cheater consumes a real native guard against a secondary attacker without replacing its offense")


	ADD_TRAIT(H, TRAIT_NODEF, "simultaneous_test")
	var/mob/living/carbon/human/C = group_opponent(H, SOUTH)
	var/obj/item/second = C.get_active_held_item()


	second.force = initial(second.force)
	second.force_wielded = initial(second.force_wielded)
	second.update_force_dynamic()

	if(H.wear_armor)
		H.dropItemToGround(H.wear_armor)
	if(H.wear_shirt)
		H.dropItemToGround(H.wear_shirt)
	C.select_zone(BODY_ZONE_CHEST)
	var/before = AI.damage_total(H)
	second.melee_attack_chain(C, H)
	log_test("CHALLENGER SIMULTANEOUS guard_retry=[AI.next_defend-world.time] intent=[C.used_intent] force=[second.force_dynamic] damage=[AI.damage_total(H)-before] guards=[AI.event_counts["perfect defend"]]")
	TEST_ASSERT(AI.damage_total(H) > before, "A second simultaneous native attack can damage the Challenger while guard retry is unavailable")
	REMOVE_TRAIT(H, TRAIT_NODEF, "simultaneous_test")

/datum/unit_test/ratworld_challenger/group_safety/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist()
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	var/mob/living/B = group_opponent(H, NORTH)
	AI.refresh_hostiles(FALSE)
	TEST_ASSERT(!AI.cast_window(4 SECONDS), "An adjacent secondary hostile blocks native four-second repair even with passive distant primary")
	TEST_ASSERT(!AI.begin_mockery(TRUE), "Forced extended mockery still respects all nearby threats")
	var/obj/item/reagent_containers/glass/bottle/alchemical/healthpot/P = allocate(/obj/item/reagent_containers/glass/bottle/alchemical/healthpot)
	var/obj/item/old = B.get_active_held_item()
	B.dropItemToGround(old)
	P.forceMove(get_turf(B))
	P.attack_hand(B)
	if(P.closed)
		P.attack_self(B)
	B.update_a_intents()
	B.rog_intent_change(1)
	B.used_intent = B.a_intent
	TEST_ASSERT(B.get_active_held_item() == P && B.used_intent.type == INTENT_POUR && P.canconsume(B, B) && P.is_drainable(), "Native bottle is held, uncorked and selected for a real gulp")
	P.attack(B, B)
	TEST_ASSERT(AI.threat_for(B).drinking_until > world.time, "Actual audible native gulp is observed without inspecting hidden reagents")
	B.zone_selected = BODY_ZONE_HEAD
	B.stamina = B.max_stamina
	AI.sample_hostile(AI.threat_for(B), B)
	TEST_ASSERT(!AI.threat_for(B).exhausted, "Regular does not infer exact hidden fatigue without a public cue")
	B.emote("fatigue", forced = TRUE)
	AI.sample_hostile(AI.threat_for(B), B)
	TEST_ASSERT(AI.threat_for(B).exhausted, "Regular learns exhaustion from a native public fatigue emote")
	AI.profile.group_accuracy = 100
	AI.select_group_target()
	TEST_ASSERT(AI.foe == B, "Accessible adjacent exhaustion can overcome commitment to a healthy distant primary")
	var/obj/effect/spell_rune/R = allocate(/obj/effect/spell_rune)
	R.icon_state = "lesserheal"
	B.vis_contents += R
	AI.sample_hostile(AI.threat_for(B), B)
	TEST_ASSERT(AI.threat_for(B).casting_until > world.time && AI.threat_for(B).support_until > world.time, "Visible native healing rune identifies a support opportunity without professions or hidden spellbook reads")

/datum/unit_test/ratworld_challenger/group_prediction/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist()
	var/mob/living/A = duel_target(H)
	var/mob/living/carbon/human/B = group_opponent(H, NORTH, /obj/item/rogueweapon/greatsword)
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	AI.profile.defensive_timing = 100


	var/obj/item/W = B.get_active_held_item()
	W.ungrip(B)
	B.update_a_intents()
	B.rog_intent_change(1)
	for(var/i in 1 to B.possible_a_intents.len)
		var/datum/intent/I = B.possible_a_intents[i]
		if(I.swingdelay > AI.profile.reaction_delay + 1 && I.swingdelay_type)
			B.rog_intent_change(i)
			break
	B.used_intent = B.a_intent
	TEST_ASSERT(B.used_intent.swingdelay > AI.profile.reaction_delay, "Real weapon exposes a reactable committed windup")
	var/list/inflight = list()
	group_attack(B, H, inflight)
	sleep(1)
	TEST_ASSERT(AI.defensive_focus?.resolve() == B && AI.defense_timer && AI.foe == A, "Regular queues a secondary attacker's real windup without stealing offensive focus")
	var/mob/living/carbon/human/C = group_opponent(H, SOUTH)

	group_attack(C, H, inflight)
	sleep(1)
	TEST_ASSERT(AI.threat_for(B).react_at > 0, "Another attack retains the earlier participant's prediction")
	sleep(B.used_intent.swingdelay + 3)
	TEST_ASSERT(AI.event_counts["perfect defend"] > 0, "Regular resolves a real native guard from the secondary committed windup")
	AI.reset_combat()
	TEST_ASSERT(!AI.defense_timer && !AI.hostiles.len, "Reset removes every pending prediction and its one timer")

/datum/unit_test/ratworld_challenger/group_autonomous/Run()
	for(var/scenario in list("two melee", "alternating", "three surround", "four directions", "mixed reach", "passive ally", "protected retreat", "visible sustain"))
		group_scenario(scenario)
	group_scenario("three surround", /datum/frost_challenger_profile/noob)
	group_scenario("three surround", /datum/frost_challenger_profile/cheater)

/datum/unit_test/ratworld_challenger/group_budget/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist()
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	var/list/actors = list()
	for(var/i in 1 to 14)
		actors += group_opponent(H, EAST)
	TEST_ASSERT_EQUAL(AI.hostiles.len, 12, "Stacked participants cannot exceed the registry budget")
	TEST_ASSERT_EQUAL(AI.opponent_memories.len, 12, "Histories share the same bounded participant budget")
	qdel(actors[6])
	TEST_ASSERT_EQUAL(AI.hostiles.len, 11, "Deletion promptly frees a participant slot")
	TEST_ASSERT(AI.track_hostile(actors[13]), "A newly available slot can admit an untracked hostile")
	AI.reset_combat()
	for(var/mob/living/M as anything in actors)
		if(!QDELETED(M))
			TEST_ASSERT_NULL(AI.signal_procs[M], "Reset unregisters every participant signal")

/datum/unit_test/ratworld_challenger/group_empty_profile/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist()
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	var/cost = 0
	var/start = REALTIMEOFDAY
	for(var/i in 1 to 100)
		var/before = TICK_USAGE_REAL
		SSfrostchallenger.process_challenger(AI)
		cost += max(0, TICK_USAGE_REAL - before)
		sleep(1)
	log_test("CHALLENGER GROUP EMPTY calls=100 wall_ds=[REALTIMEOFDAY-start] controller_tick_percent=[cost] average_ms_per_call=[cost * world.tick_lag / 100] observations=[AI.group_observations] observation_tick_percent=[AI.group_observation_cost]")
	TEST_ASSERT(!AI.hostiles.len && !AI.foe && !AI.defense_timer, "Empty-arena observation does not fabricate participants, actions or timers")

/datum/unit_test/ratworld_challenger/proc/group_scenario(scenario, profile = /datum/frost_challenger_profile)
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist(profile)
	H.forceMove(locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y + 2, H.z))
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	var/obj/item/own_weapon = H.get_active_held_item()
	own_weapon.force = 1
	own_weapon.force_wielded = 1
	own_weapon.update_force_dynamic()
	var/count = scenario == "three surround" || scenario == "protected retreat" ? 3 : scenario == "four directions" ? 4 : 2
	var/list/enemies = list()
	var/list/inflight = list()
	var/list/next_steps = list()
	for(var/i in 1 to count)
		var/mob/living/carbon/human/T = group_opponent(H, GLOB.cardinals[i], scenario == "mixed reach" && i == 2 ? /obj/item/rogueweapon/eaglebeak : /obj/item/rogueweapon/sword)
		var/obj/item/enemy_weapon = T.get_active_held_item()
		enemy_weapon.force = 12
		enemy_weapon.force_wielded = 12
		enemy_weapon.update_force_dynamic()
		if(scenario == "mixed reach" && i == 2)
			for(var/j in 1 to T.possible_a_intents.len)
				var/datum/intent/I = T.possible_a_intents[j]
				if(I.reach == 2)
					T.rog_intent_change(j)
					break
			T.used_intent = T.a_intent
		enemies += T
	if(scenario == "protected retreat")
		var/mob/living/injured = enemies[1]
		injured.adjustBruteLoss(30)
	AI.set_target(enemies[1])
	var/epoch = AI.generation
	var/resets = AI.encounter_resets
	var/start = world.time
	var/real_start = REALTIMEOFDAY
	var/controller_cost = 0
	var/controller_calls = 0
	var/next_life = start
	var/enemy_attacks = 0
	while(world.time < start + 10 SECONDS && H.stat != DEAD)
		var/cost = TICK_USAGE_REAL
		SSfrostchallenger.process_challenger(AI)
		controller_cost += max(0, TICK_USAGE_REAL - cost)
		controller_calls++
		if(world.time >= next_life)
			H.Life(SSmobs.wait * 0.1, 1)
			next_life = world.time + SSmobs.wait
		for(var/i in 1 to enemies.len)
			var/mob/living/carbon/human/T = enemies[i]
			if(T.stat == DEAD || T.IsDeadOrIncap() || inflight[T] || scenario == "passive ally" && i == 2)
				continue
			if(scenario == "alternating" && (round((world.time - start) / 5) % 2) != i - 1)
				continue
			if(scenario == "visible sustain" && i == 2)
				var/obj/effect/spell_rune/R = locate() in T.vis_contents
				if(!R)
					R = allocate(/obj/effect/spell_rune)
					R.icon_state = "lesserheal"
					T.vis_contents += R
				continue
			if(world.time >= next_steps[T])
				var/retreat = scenario == "protected retreat" && i == 1
				var/direction = retreat ? get_dir(H, T) : get_dir(T, H)
				if((retreat || get_dist(T, H) > T.used_intent.reach) && get_step(T, direction)?.can_traverse_safely(T) && T.check_dodge_turf(get_step(T, direction)))
					step(T, direction)
				next_steps[T] = world.time + max(2, T.cached_multiplicative_slowdown)
			if(get_dist(T, H) <= T.used_intent.reach && world.time >= T.next_move && !T.has_status_effect(/datum/status_effect/debuff/clickcd))
				enemy_attacks++
				group_attack(T, H, inflight)
		sleep(1)
	var/damage = 0
	for(var/mob/living/T as anything in enemies)
		damage += AI.damage_total(T)
	log_test("CHALLENGER GROUP scenario=[scenario] profile=[AI.profile.name] elapsed_ds=[world.time-start] wall_ds=[REALTIMEOFDAY-real_start] enemy_attacks=[enemy_attacks] attempts=[AI.offensive_attempts] hits=[AI.confirmed_attacks] dealt=[damage] received=[AI.damage_total(H)] defenses=[AI.defended_attacks] switches=[AI.target_changes] resets=[AI.encounter_resets-resets] surrounded_ds=[AI.surrounded_time] reach_ds=[AI.dead_zone_time] isolations=[AI.isolation_opportunities] failed_steps=[AI.failed_group_steps] fatigue=[json_encode(AI.fatigue_spent)] heal=[AI.heals_completed] repair=[AI.repairs_completed] gulps=[AI.gulps_completed] defeats=[AI.group_defeats] controller_tick_percent=[controller_cost] observation_tick_percent=[AI.group_observation_cost] observations=[AI.group_observations]")
	log_test("CHALLENGER GROUP COST scenario=[scenario] profile=[AI.profile.name] calls=[controller_calls] average_ms_per_call=[controller_cost * world.tick_lag / max(1, controller_calls)]")
	TEST_ASSERT(AI.generation == epoch && AI.encounter_resets == resets, "Autonomous group attacks do not reset the active encounter")
	TEST_ASSERT(enemy_attacks > 0 && AI.offensive_attempts > 0, "Both sides initiate real native combat")
	if(profile != /datum/frost_challenger_profile/noob)
		TEST_ASSERT(AI.confirmed_attacks > 0 && damage > 0, "Autonomous group behavior lands actual native damage")
	for(var/mob/living/T as anything in enemies)
		qdel(T)
	qdel(H)
