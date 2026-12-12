/mob/living
	var/datum/ratworld_encounter/ratworld_encounter

/datum/ratworld_encounter
	var/active = TRUE
	var/paused = FALSE
	var/list/members = list()
	var/list/projectiles = list()
	var/list/current_projectiles = list()
	var/projectile_limit = 4000
	var/list/events = list()
	var/list/cells = list()
	var/list/damage_cooldowns = list()
	var/turf/bottom_left
	var/turf/top_right
	var/clock = 0
	var/last_time
	var/seed = 1
	var/debug_collision = FALSE
	var/steps = 0
	var/tile_checks = 0
	var/hits = 0
	var/cost = 0
	var/list/painted_turfs = list()
	var/run_in_progress = FALSE
	var/run_elapsed = 0
	var/run_cost = 0

/datum/ratworld_encounter/New(turf/low, turf/high, random_seed = 1)
	bottom_left = low
	top_right = high
	seed = clamp(round(random_seed), 1, 65535)
	last_time = world.time
	SSratworld.encounters += src
	..()

/datum/ratworld_encounter/proc/contains(turf/T)
	return T && bottom_left && top_right && T.z == bottom_left.z && T.x >= bottom_left.x && T.x <= top_right.x && T.y >= bottom_left.y && T.y <= top_right.y

/datum/ratworld_encounter/proc/register(mob/living/M)
	if(!active || QDELETED(M) || !contains(get_turf(M)))
		return FALSE
	M.ratworld_encounter?.unregister(M)
	members |= M
	M.ratworld_encounter = src
	var/datum/ratworld_cell/C = cells[get_turf(M)]
	if(C)
		C.dirty = TRUE
	RegisterSignal(M, COMSIG_PARENT_QDELETING, PROC_REF(member_deleted))
	return TRUE

/datum/ratworld_encounter/proc/member_deleted(mob/living/M)
	SIGNAL_HANDLER
	unregister(M)

/datum/ratworld_encounter/proc/unregister(mob/living/M)
	members -= M
	damage_cooldowns -= M
	var/datum/ratworld_cell/C = cells[get_turf(M)]
	if(C)
		C.dirty = TRUE
	for(var/obj/projectile/ratworld/P as anything in projectiles)
		P.hit_times -= M
	UnregisterSignal(M, COMSIG_PARENT_QDELETING)
	if(M.ratworld_encounter == src)
		M.ratworld_encounter = null

/datum/ratworld_encounter/proc/friendly_pass(mob/living/A, mob/living/B, turf/destination)
	return active && A.ratworld_encounter == src && B.ratworld_encounter == src && contains(get_turf(A)) && contains(get_turf(B)) && contains(destination)


/datum/ratworld_encounter/proc/random_unit()
	seed = (seed * 109 + 1021) % 65536
	return seed / 65536


/datum/ratworld_encounter/proc/modified_damage(obj/projectile/ratworld/P, mob/living/target)
	return P.damage

/datum/ratworld_encounter/proc/can_damage(obj/projectile/ratworld/P, mob/living/target)
	if(isliving(P.firer))
		var/mob/living/source = P.firer
		if(source.ratworld_encounter == src && !P.friendly_fire)
			return FALSE
	return active && target != P.firer && target.ratworld_encounter == src && contains(get_turf(target)) && target.stat != DEAD


/datum/ratworld_encounter/proc/projectile_ignores(obj/projectile/ratworld/P, mob/living/target)
	return FALSE

/datum/ratworld_encounter/proc/clear()
	run_in_progress = FALSE
	current_projectiles.Cut()
	for(var/obj/projectile/ratworld/P as anything in projectiles.Copy())
		qdel(P)
	for(var/datum/ratworld_event/E as anything in events)
		qdel(E)
	events.Cut()
	damage_cooldowns.Cut()
	QDEL_LIST_ASSOC_VAL(cells)
	for(var/turf/T as anything in painted_turfs)
		T.color = painted_turfs[T]
	painted_turfs.Cut()


/datum/ratworld_encounter/proc/reset(random_seed = 1)
	clear()
	clock = 0
	last_time = world.time
	seed = clamp(round(random_seed), 1, 65535)

/datum/ratworld_encounter/Destroy()
	active = FALSE
	SSratworld.encounters -= src
	SSratworld.currentrun -= src
	clear()
	for(var/mob/living/M as anything in members.Copy())
		unregister(M)
	return ..()
