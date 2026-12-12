/datum/ratworld_encounter/frozen_nexus
	active = FALSE
	var/datum/frozen_nexus_config/settings
	var/mob/living/simple_animal/hostile/ratworld_avatar/avatar
	var/turf/spawn_turf
	var/state = "idle"
	var/phase = 1
	var/invulnerable = FALSE
	var/automatic = TRUE
	var/isolated_test = FALSE
	var/list/shield_losses = list()
	var/generation = 0
	var/initial_seed = 1
	var/reserved = 0
	var/peak_projectiles = 0
	var/emitted_projectiles = 0
	var/budget_deferrals = 0
	var/last_encounter_tick = -1
	var/next_wipe_check = 0
	var/wipe_since
	var/list/attacks = list()
	var/list/running = list()
	var/list/category_ready = list()
	var/list/wave = list()
	var/list/shield = list()
	var/clearing_wave = FALSE
	var/last_rejection
	var/last_frost_description
	var/list/mechanics = list()
	var/list/mechanic_claims = list()

/datum/ratworld_encounter/frozen_nexus/New(turf/low, turf/high, random_seed = 1, turf/origin, datum/frozen_nexus_config/configuration)
	settings = configuration ? configuration : new /datum/frozen_nexus_config
	..(low, high, random_seed)
	initial_seed = seed
	spawn_turf = origin ? origin : locate(round((low.x + high.x) / 2), round((low.y + high.y) / 2), low.z)
	projectile_limit = settings.active_budget
	attacks = list(new /datum/frozen_nexus_attack/shotgun, new /datum/frozen_nexus_attack/frost, new /datum/frozen_nexus_attack/adds, new /datum/frozen_nexus_attack/lightning, new /datum/frozen_nexus_attack/tomb, new /datum/frozen_nexus_attack/bomb, new /datum/frozen_nexus_attack/bond)
	spawn_avatar()

/datum/ratworld_encounter/frozen_nexus/proc/spawn_avatar()
	if(!valid_floor(spawn_turf))
		return FALSE
	avatar = new(spawn_turf)
	avatar.nexus = src
	avatar.maxHealth = settings.boss_health
	avatar.health = settings.boss_health
	avatar.bruteloss = 0
	update_appearance()
	return TRUE

/datum/ratworld_encounter/frozen_nexus/register(mob/living/M)


	if(M == avatar || (M in wave))
		return FALSE
	var/was_active = active
	active = TRUE
	. = ..()
	active = was_active

/datum/ratworld_encounter/frozen_nexus/proc/begin()
	if(state != "idle" || QDELETED(avatar))
		return FALSE
	active = TRUE
	paused = FALSE
	state = "combat"
	last_time = world.time
	next_wipe_check = clock + settings.wipe_check_interval
	wipe_since = null
	return TRUE

/datum/ratworld_encounter/frozen_nexus/advance()
	. = ..()
	if(. && active && !paused && !run_in_progress && clock > last_encounter_tick)
		last_encounter_tick = clock
		encounter_tick()

/datum/ratworld_encounter/frozen_nexus/proc/encounter_tick()

	for(var/i = mechanics.len; i >= 1; i--)
		if(i <= mechanics.len)
			var/datum/frozen_nexus_mechanic/M = mechanics[i]
			M.tick()
	peak_projectiles = max(peak_projectiles, projectiles.len)
	if(clock >= next_wipe_check)
		next_wipe_check = clock + settings.wipe_check_interval
		for(var/mob/living/M as anything in wave.Copy())
			if(QDELETED(M) || M.stat == DEAD || !contains(get_turf(M)))
				qdel(M)
		if(wave.len)
			var/shield_alive = 0
			for(var/obj/projectile/ratworld/frozen/P as anything in shield)
				if(!QDELETED(P))
					shield_alive++
			if(shield_alive != settings.shield_count)
				clear_shield()
				create_shield()
		var/alive = FALSE
		for(var/mob/living/M as anything in members)
			if(!QDELETED(M) && M.stat == CONSCIOUS && contains(get_turf(M)))
				alive = TRUE
				break
		if(alive)
			wipe_since = null
		else if(isolated_test)
			wipe_since = null
		else if(isnull(wipe_since))
			wipe_since = clock
		else if(clock - wipe_since >= settings.wipe_grace)
			reset()
			return
	if(state == "combat" && automatic)
		scheduler_tick()

/datum/ratworld_encounter/frozen_nexus/proc/update_appearance()
	if(QDELETED(avatar))
		return
	avatar.icon = settings.avatar_icon
	avatar.icon_state = settings.phase_states[phase]
	avatar.color = state == "celestial" ? "#ffffff" : settings.phase_colors[phase]

/datum/ratworld_encounter/frozen_nexus/proc/transition()
	if(state != "combat" || phase >= 4)
		return FALSE
	clear()
	state = phase == 3 ? "celestial" : "transition"
	update_appearance()
	if(state == "celestial")
		avatar.visible_message(span_warning("The Avatar ascends into Celestial stillness! (Temporary intermission.)"))
	var/delay = state == "celestial" ? settings.celestial_duration : settings.phase_pause
	schedule(clock + max(1, delay), null, null, CALLBACK(src, PROC_REF(finish_transition), generation))
	return TRUE

/datum/ratworld_encounter/frozen_nexus/proc/finish_transition(expected_generation)
	if(expected_generation != generation || !(state in list("transition", "celestial")))
		return
	phase++
	state = "combat"
	category_ready.Cut()
	update_appearance()

/datum/ratworld_encounter/frozen_nexus/proc/force_transition()
	if(state != "combat" || phase >= 4)
		return FALSE
	avatar.bruteloss = avatar.maxHealth * phase / 4
	avatar.health = avatar.maxHealth - avatar.bruteloss
	return transition()

/datum/ratworld_encounter/frozen_nexus/proc/cancel_attacks()
	generation++
	for(var/datum/frozen_nexus_cast/C as anything in running.Copy())
		C.cancel()
		qdel(C)
	running.Cut()
	reserved = 0

/datum/ratworld_encounter/frozen_nexus/proc/stop(reason = "stopped")
	state = reason
	active = FALSE
	clear()

/datum/ratworld_encounter/frozen_nexus/clear()

	cancel_attacks()
	mechanic_claims.Cut()
	clear_wave()
	return ..()

/datum/ratworld_encounter/frozen_nexus/proc/complete()
	stop("defeated")

/datum/ratworld_encounter/frozen_nexus/reset(random_seed)
	if(isnull(random_seed))
		random_seed = initial_seed
	initial_seed = clamp(round(random_seed), 1, 65535)
	stop("resetting")
	if(avatar)
		avatar.nexus = null
		QDEL_NULL(avatar)
	..(random_seed)
	phase = 1
	projectile_limit = settings.active_budget
	state = "idle"
	active = FALSE
	invulnerable = FALSE
	isolated_test = FALSE
	shield_losses.Cut()
	peak_projectiles = 0
	emitted_projectiles = 0
	budget_deferrals = 0
	category_ready.Cut()
	last_encounter_tick = -1
	wipe_since = null
	spawn_avatar()

/datum/ratworld_encounter/frozen_nexus/projectile_ignores(obj/projectile/ratworld/P, mob/living/target)


	return target == avatar || (target in wave) || target.ratworld_encounter != src

/datum/ratworld_encounter/frozen_nexus/proc/live_shield_count()
	var/count = 0
	for(var/obj/projectile/ratworld/frozen/P as anything in shield)
		if(!QDELETED(P))
			count++
	return count

/datum/ratworld_encounter/frozen_nexus/proc/valid_floor(turf/T)
	if(!contains(T) || T.density || !isopenturf(T))
		return FALSE
	for(var/atom/movable/A in T)
		if(A.density && !istype(A, /obj/projectile))
			return FALSE
	return TRUE


/datum/ratworld_encounter/frozen_nexus/proc/clear_terrain(turf/T)
	return !terrain_reason(T)

/datum/ratworld_encounter/frozen_nexus/proc/terrain_reason(turf/T)
	if(!T)
		return "Missing map turf"
	if(!contains(T))
		return "Outside arena at ([T.x],[T.y],[T.z]); bounds ([bottom_left.x],[bottom_left.y]) to ([top_right.x],[top_right.y])"
	if(T.density || !isopenturf(T))
		return "Blocked terrain [T.type] at ([T.x],[T.y],[T.z])"
	for(var/obj/O in T)
		if(O.density && !istype(O, /obj/projectile))
			return "Dense [O.type] at ([T.x],[T.y],[T.z])"
	return null

/datum/ratworld_encounter/frozen_nexus/proc/reject(reason)
	last_rejection = reason
	return FALSE

/datum/ratworld_encounter/frozen_nexus/proc/persistent_capacity()
	return max(settings.shield_count, shield.len, settings.persistent_slots)

/datum/ratworld_encounter/frozen_nexus/proc/shield_blocks_melee()
	return active && state == "combat" && settings.shield_melee_immune && wave.len > 0

/datum/ratworld_encounter/frozen_nexus/proc/safe_launch_area()
	var/turf/C = get_turf(avatar)
	var/radius = max(1, settings.safe_lane_radius)
	for(var/dx = -radius; dx <= radius; dx++)
		for(var/dy = -radius; dy <= radius; dy++)
			if(!clear_terrain(locate(C.x + dx, C.y + dy, C.z)))
				return reject("Shotgun launch area: [terrain_reason(locate(C.x + dx, C.y + dy, C.z))]; requested ([C.x + dx],[C.y + dy],[C.z])")
	return TRUE

/datum/ratworld_encounter/frozen_nexus/Destroy()
	stop("terminated")
	if(avatar)
		avatar.nexus = null
		QDEL_NULL(avatar)
	QDEL_LIST(attacks)

	settings = null
	return ..()
