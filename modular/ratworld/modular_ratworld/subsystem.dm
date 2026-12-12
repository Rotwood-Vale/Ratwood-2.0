SUBSYSTEM_DEF(ratworld)
	name = "Ratworld"
	wait = 1
	priority = FIRE_PRIORITY_PROCESS
	ss_flags = SS_NO_INIT | SS_TICKER
	var/list/encounters = list()
	var/list/currentrun = list()

/datum/controller/subsystem/ratworld/fire(resumed)
	if(!resumed)
		currentrun = encounters.Copy()
	while(currentrun.len)
		var/datum/ratworld_encounter/E = currentrun[currentrun.len]
		if(!QDELETED(E))
			if(!E.advance())
				pause()
				return

		if(currentrun.len && currentrun[currentrun.len] == E)
			currentrun.len--
		if(MC_TICK_CHECK)
			return

/datum/ratworld_encounter/proc/advance()
	if(!active || paused)
		last_time = world.time
		return TRUE
	if(run_in_progress)
		return advance_projectiles()
	var/elapsed = min(1, max(0, world.time - last_time))
	last_time = world.time
	if(!active || paused || !elapsed)
		return TRUE
	var/start_cost = world.tick_usage
	clock += elapsed

	var/event_budget = 4
	while(events.len && event_budget--)
		var/datum/ratworld_event/E = events[1]
		if(E.at > clock)
			break
		events.Cut(1, 2)
		E.execute(src)
		qdel(E)
		if(QDELETED(src) || !active)
			return TRUE

	current_projectiles = projectiles.Copy()
	run_in_progress = TRUE
	run_elapsed = elapsed
	run_cost = max(0, world.tick_usage - start_cost)
	return advance_projectiles()

/datum/ratworld_encounter/proc/advance_projectiles()
	var/start_cost = world.tick_usage
	while(current_projectiles.len)
		var/obj/projectile/ratworld/P = current_projectiles[current_projectiles.len]
		current_projectiles.len--
		if(!QDELETED(P))
			P.advance(run_elapsed)
		if(QDELETED(src) || !active)
			return TRUE
		if(TICK_USAGE > Master.current_ticklimit)
			run_cost += max(0, world.tick_usage - start_cost)
			return FALSE
	steps++
	run_in_progress = FALSE
	cost += run_cost + max(0, world.tick_usage - start_cost)
	return TRUE
