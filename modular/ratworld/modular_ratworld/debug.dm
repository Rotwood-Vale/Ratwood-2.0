/client
	var/datum/ratworld_encounter/ratworld_debug


/client/proc/ratworld_projectiles()
	set name = "Ratworld Projectile Lab"
	set category = "Debug"
	if(!check_rights(R_DEBUG))
		return
	var/action = input(src, "Arena is a bounded 21x21 square around your position. Use a disposable test area.", "Ratworld") as null|anything in list("Create", "Register self", "Spawn", "Pause", "Resume", "Inspect", "Seed", "Clear", "Destroy", "Collision overlay", "Benchmark")
	if(!action || !check_rights(R_DEBUG))
		return
	if(action == "Create")
		var/turf/T = get_turf(mob)
		if(!T)
			return
		if(ratworld_debug)
			qdel(ratworld_debug)
		ratworld_debug = new(locate(max(1, T.x - 10), max(1, T.y - 10), T.z), locate(min(world.maxx, T.x + 10), min(world.maxy, T.y + 10), T.z))
		ratworld_debug.RegisterSignal(src, COMSIG_QDELETING, TYPE_PROC_REF(/datum/ratworld_encounter, debug_owner_deleted))
		return
	var/datum/ratworld_encounter/E = ratworld_debug
	if(QDELETED(E))
		to_chat(src, "Create an arena first.")
		return
	switch(action)
		if("Seed")
			var/new_seed = input(src, "Deterministic seed (1-65535)", "Ratworld", E.seed) as num|null
			if(!isnull(new_seed) && !QDELETED(E) && check_rights(R_DEBUG))
				E.seed = clamp(round(new_seed), 1, 65535)
		if("Register self")
			if(isliving(mob))
				E.register(mob)
		if("Pause")
			E.paused = TRUE
		if("Resume")
			E.last_time = world.time
			E.paused = FALSE
		if("Clear")
			E.clear()
		if("Destroy")
			qdel(E)
			ratworld_debug = null
		if("Inspect")
			to_chat(src, "Shots: [E.projectiles.len]; members: [E.members.len]; events: [E.events.len]; clock: [E.clock]; steps: [E.steps]; tile checks: [E.tile_checks]; hits: [E.hits]; cumulative tick %: [E.cost]; seed: [E.seed]")
			to_chat(src, "Subsystem average: [SSratworld.cost] ms; [SSratworld.tick_usage]% tick. Paused: [E.paused]; spatial cells: [E.cells.len]")
		if("Collision overlay")
			E.debug_collision = !E.debug_collision
		if("Spawn")
			var/kind = input(src, "Pattern", "Ratworld") as null|anything in list("radial", "cone", "row", "wall", "ring", "orbit")
			var/count = input(src, "Projectile count", "Ratworld", 200) as num|null
			var/speed = input(src, "Speed in pixels/second (0 = stationary)", "Ratworld", 64) as num|null
			var/damage = input(src, "Damage (0 = harmless telegraph)", "Ratworld", 0) as num|null
			var/lifetime = input(src, "Lifetime in deciseconds (0 = until cleared)", "Ratworld", 100) as num|null
			if(!kind || !count || isnull(speed) || isnull(damage) || isnull(lifetime) || QDELETED(E) || !check_rights(R_DEBUG))
				return
			var/datum/ratworld_pattern/P = new
			P.kind = kind
			P.count = clamp(round(count), 1, 1000)
			P.speed = clamp(speed, 0, 640)
			P.damage = clamp(damage, 0, 1000)
			P.lifetime = max(0, lifetime)
			P.visual_only = !damage
			P.center = kind == "orbit" ? mob : null
			P.jitter = 2
			P.spread = 90
			if(kind == "wall")
				P.gap_start = max(1, round(P.count / 2))
				P.gap_size = 3
			P.radius = kind == "ring" || kind == "orbit" ? 96 : 0
			P.emit(E, get_turf(mob))
			qdel(P)
		if("Benchmark")
			ratworld_benchmark()

/client/proc/ratworld_benchmark()
	if(!check_rights(R_DEBUG) || QDELETED(ratworld_debug))
		return
	var/datum/ratworld_encounter/E = ratworld_debug
	for(var/participants in list(0, 16))
		var/list/results = E.benchmark(get_turf(mob), participants)
		for(var/result in results)
			to_chat(src, result)
			log_game("RATWORLD BENCHMARK [result]")

/datum/ratworld_encounter/proc/debug_owner_deleted()
	SIGNAL_HANDLER
	qdel(src)
