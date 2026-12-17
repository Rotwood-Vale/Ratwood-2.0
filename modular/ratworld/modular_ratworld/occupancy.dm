/datum/ratworld_cell
	var/turf/location
	var/list/objects = list()
	var/list/targets = list()
	var/dirty = TRUE
	var/list/group_ready = list()

/datum/ratworld_cell/New(turf/T)
	location = T
	RegisterSignal(T, list(COMSIG_TURF_ENTERED, COMSIG_TURF_EXITED, COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZED_ON), PROC_REF(changed))
	..()

/datum/ratworld_cell/proc/changed(turf/source, atom/movable/mover)
	SIGNAL_HANDLER
	if(!istype(mover, /obj/projectile))
		dirty = TRUE

/datum/ratworld_cell/proc/refresh()
	if(!dirty)
		return
	dirty = FALSE
	objects.Cut()
	targets.Cut()
	group_ready.Cut()
	for(var/atom/movable/A as anything in location)
		if(isliving(A))
			targets += A
		else if(isobj(A) && !istype(A, /obj/projectile))
			objects += A

/datum/ratworld_cell/Destroy()
	UnregisterSignal(location, list(COMSIG_TURF_ENTERED, COMSIG_TURF_EXITED, COMSIG_ATOM_AFTER_SUCCESSFUL_INITIALIZED_ON))
	location = null
	objects.Cut()
	targets.Cut()
	return ..()

/datum/ratworld_encounter/proc/cell(turf/T)
	var/datum/ratworld_cell/C = cells[T]
	if(!C)
		C = new(T)
		cells[T] = C
	C.refresh()
	return C
