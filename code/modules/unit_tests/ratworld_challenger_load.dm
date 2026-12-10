/datum/unit_test/ratworld_challenger/tm_load
	priority = TEST_DEFAULT - 2
	var/saved_can_fire
	var/saved_state

/datum/unit_test/ratworld_challenger/tm_load/Destroy()
	if(!isnull(saved_can_fire))
		SSfrostchallenger.can_fire = saved_can_fire
		SSfrostchallenger.state = saved_state
	if(!CONFIG_GET(flag/auto_profile))
		world.Profile(PROFILE_STOP)
	return ..()

/datum/unit_test/ratworld_challenger/tm_load/proc/profile_sample()
	var/list/result = list()
	var/list/profile_data = json_decode(world.Profile(PROFILE_REFRESH, format = "json"))
	for(var/list/entry as anything in profile_data)
		var/proc_name = entry["name"]
		if(proc_name in list("/datum/frost_challenger_ai/proc/tick", "/datum/frost_challenger_ai/proc/refresh_hostiles", "/datum/frost_challenger_ai/proc/observe", "/obj/item/proc/melee_attack_chain", "/datum/controller/subsystem/frostchallenger/fire"))
			result[proc_name] = list("total" = entry["total"], "self" = entry["self"], "calls" = entry["calls"])
	return result

/datum/unit_test/ratworld_challenger/tm_load/proc/profile_delta(list/before, list/after, proc_name, column = "total")
	var/list/first = before[proc_name]
	var/list/last = after[proc_name]
	return (last ? last[column] : 0) - (first ? first[column] : 0)

/datum/unit_test/ratworld_challenger/tm_load/Run()
	var/datum/controller/subsystem/frostchallenger/SS = SSfrostchallenger
	saved_can_fire = SS.can_fire
	saved_state = SS.state
	SS.can_fire = FALSE
	var/registered_before = SS.controllers.len
	world.Profile(PROFILE_START)
	for(var/count in list(1, 2, 4, 8))
		var/list/actors = list()
		var/list/players = list()
		var/list/inflight = list()
		var/turf/center = locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z)
		for(var/direction in list(NORTHWEST, NORTHEAST, SOUTHWEST, SOUTHEAST))
			var/turf/at = get_step(get_step(center, direction), direction)
			var/mob/living/carbon/human/T = allocate(/mob/living/carbon/human/consistent/duel_test, at)
			ADD_TRAIT(T, TRAIT_NODEF, "load_fixture")
			T.cmode = TRUE
			duel_weapon(T)
			players += T
		for(var/i in 1 to count)
			var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist()
			H.forceMove(get_step(center, GLOB.alldirs[i]))
			var/obj/item/W = H.get_active_held_item()
			W.force = 1
			W.force_wielded = 1
			W.update_force_dynamic()
			H.challenger_ai.set_target(players[1 + ((i - 1) % players.len)])
			SS.processing |= H.challenger_ai
			actors += H
		var/list/before = profile_sample()
		var/rss_before = get_process_rss_bytes()
		var/started = world.time
		var/real_start = REALTIMEOFDAY
		var/deferrals = 0
		var/fire_calls = 0
		var/peak_queue = 0
		var/next_life = world.time
		var/life_tick = 0
		while(world.time < started + 10 SECONDS)


			SS.state = SS_RUNNING
			SS.fire(!!SS.currentrun.len)
			SS.state = SS_IDLE
			fire_calls++
			if(SS.currentrun.len)
				deferrals++
			peak_queue = max(peak_queue, SS.currentrun.len)
			for(var/mob/living/carbon/human/T as anything in players)
				if(T.IsDeadOrIncap() || inflight[T] || world.time < T.next_move || T.has_status_effect(/datum/status_effect/debuff/clickcd))
					continue
				var/mob/living/nearest
				for(var/mob/living/H as anything in actors)
					if(H.stat != DEAD && (!nearest || get_dist(T, H) < get_dist(T, nearest)))
						nearest = H
				if(nearest && T.Adjacent(nearest))
					group_attack(T, nearest, inflight)
			if(world.time >= next_life)
				for(var/mob/living/carbon/human/H as anything in actors)
					H.mode = NPC_AI_HUNT
					H.Life(SSmobs.wait * 0.1, ++life_tick)
				next_life = world.time + SSmobs.wait
			sleep(1)
		var/list/after = profile_sample()
		var/tick_cpu = profile_delta(before, after, "/datum/frost_challenger_ai/proc/tick") * 1000
		var/observations = (profile_delta(before, after, "/datum/frost_challenger_ai/proc/refresh_hostiles") + profile_delta(before, after, "/datum/frost_challenger_ai/proc/observe")) * 1000
		var/native_cpu = profile_delta(before, after, "/obj/item/proc/melee_attack_chain") * 1000
		var/fire_cpu = profile_delta(before, after, "/datum/controller/subsystem/frostchallenger/fire") * 1000
		var/tick_calls = profile_delta(before, after, "/datum/frost_challenger_ai/proc/tick", "calls")
		var/attempts = 0
		var/hits = 0
		var/list/owned_timers = list()
		for(var/mob/living/carbon/human/species/human/northern/frost_challenger/H as anything in actors)
			var/datum/frost_challenger_ai/AI = H.challenger_ai
			attempts += AI.offensive_attempts
			hits += AI.confirmed_attacks
			if(AI.defense_timer)
				owned_timers += AI.defense_timer
			if(AI.heal_flash_timer)
				owned_timers += AI.heal_flash_timer
			if(AI.active_special?.cast_timer)
				owned_timers += AI.active_special.cast_timer
			if(AI.drinking?.drink_timer)
				owned_timers += AI.drinking.drink_timer
			qdel(H)
			TEST_ASSERT(QDELETED(AI) && !AI.owner && !AI.hostiles.len && !AI.watched_weapons.len && !length(AI.signal_procs), "Concurrent despawn releases every controller-owned actor/signal reference")
		for(var/id in owned_timers)
			TEST_ASSERT(!SStimer.timer_id_dict[id], "Concurrent despawn cancels every owned stoppable timer")
		for(var/mob/living/T as anything in players)
			qdel(T)
		TEST_ASSERT_EQUAL(SS.controllers.len, registered_before, "Repeated load windows do not accumulate controller registrations")
		TEST_ASSERT(!SS.processing.len && !SS.currentrun.len, "Concurrent despawn leaves no processing or deferred entries")
		log_test("CHALLENGER LOAD count=[count] elapsed_ds=[world.time-started] wall_ds=[REALTIMEOFDAY-real_start] tick_calls=[tick_calls] controller_cpu_ms=[tick_cpu] observation_cpu_ms=[observations] native_melee_cpu_ms=[native_cpu] fire_cpu_ms=[fire_cpu] average_fire_ms=[fire_cpu/max(1,fire_calls)] fires=[fire_calls] deferrals=[deferrals] peak_remaining=[peak_queue] attempts=[attempts] hits=[hits] owned_timers_cancelled=[owned_timers.len] registered_after=[SS.controllers.len] rss_before=[rss_before] rss_after=[get_process_rss_bytes()]")
		TEST_ASSERT(tick_calls > 0 && attempts > 0 && hits > 0, "Every concurrency window profiles actual autonomous native combat")
	SS.can_fire = saved_can_fire
	SS.state = saved_state
