/mob/living/ratworld_benchmark_target
	name = "raid benchmark target"
	density = TRUE
	var/impacts = 0

/mob/living/ratworld_benchmark_target/bullet_act(obj/projectile/P, zone)
	impacts++
	return BULLET_ACT_HIT



/datum/ratworld_encounter/proc/benchmark(turf/origin, participant_count = 0)
	var/list/results = list()
	var/list/targets = list()
	paused = TRUE
	clear()
	for(var/i in 1 to participant_count)
		var/mob/living/ratworld_benchmark_target/M = new(origin)
		register(M)
		targets += M
	for(var/count in list(50, 100, 200, 300, 500, 1000))
		clear()
		var/datum/ratworld_pattern/pattern = new
		pattern.count = count
		pattern.damage = 0
		pattern.speed = 16
		pattern.emit(src, origin)
		var/start = REALTIMEOFDAY
		var/ticks = world.tick_usage
		var/start_checks = tile_checks
		for(var/step in 1 to 10)
			clock++
			for(var/obj/projectile/ratworld/P as anything in projectiles)
				P.advance(1)
		var/batched_time = REALTIMEOFDAY - start
		var/batched_ticks = world.tick_usage - ticks
		var/checks = tile_checks - start_checks
		var/alive = projectiles.len
		clear()
		var/list/legacy = list()
		for(var/i in 1 to count)
			var/obj/projectile/P = new(origin)
			P.damage = 0
			P.nodamage = TRUE
			P.movement_type |= UNSTOPPABLE
			P.fire((i - 1) * 360 / count)
			STOP_PROCESSING(SSprojectiles, P)
			legacy += P
		start = REALTIMEOFDAY
		ticks = world.tick_usage
		for(var/step in 1 to 10)
			for(var/obj/projectile/P as anything in legacy)
				if(!QDELETED(P))
					P.pixel_move(0.05)
		results += "participants=[participant_count] count=[count] updates=10 batched_ds=[batched_time] batched_tick_percent=[batched_ticks] legacy_ds=[REALTIMEOFDAY - start] legacy_tick_percent=[world.tick_usage - ticks] swept_checks=[checks] remaining=[alive] cleanup=[projectiles.len]"
		for(var/obj/projectile/P as anything in legacy)
			qdel(P)
			P.trajectory = null
			P.beam_index = null
		legacy.Cut()
		qdel(pattern)
		CHECK_TICK
	clear()
	QDEL_LIST(targets)
	return results
