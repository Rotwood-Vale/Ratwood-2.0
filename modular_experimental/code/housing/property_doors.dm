/obj/structure/mineral_door/wood/experimental_property
	keylock = TRUE
	locked = TRUE

/obj/structure/mineral_door
	var/property_id = null
	var/tmp/retainer_door_pending = FALSE
	var/tmp/retainer_door_relock = FALSE
	var/tmp/retainer_door_lockhash
	// The designation belongs to this door and tenure, not to an arbitrary coordinate.
	var/retainer_gate_revision = -1
	var/tmp/retainer_gate_hold = FALSE
	var/tmp/retainer_gate_open_order = FALSE
	var/tmp/retainer_gate_close_at = 0
	var/tmp/retainer_gate_after_siege = FALSE
	var/tmp/retainer_gate_retry_at = 0
	var/tmp/datum/weakref/retainer_gate_claim
	var/tmp/retainer_gate_claim_until = 0
	var/tmp/datum/weakref/retainer_gate_visitor
	var/tmp/retainer_gate_visitor_until = 0
	var/tmp/list/retainer_gate_seen = list()

// These are the lockable doors from the existing construction menu.
/obj/structure/mineral_door/proc/can_register_property_door()
	return type in list(
		/obj/structure/mineral_door/wood,
		/obj/structure/mineral_door/wood/fancywood,
		/obj/structure/mineral_door/wood/window,
		/obj/structure/mineral_door/wood/deadbolt,
		/obj/structure/mineral_door/wood/donjon,
		/obj/structure/mineral_door/wood/donjon/stone,
		/obj/structure/mineral_door/bars,
		/obj/structure/mineral_door/bars/tough
	)

/obj/structure/mineral_door/proc/try_register_property_door(obj/item/roguekey/experimental_property/K, mob/living/user)
	if(property_id || !SShousing?.initialized || !istype(K) || !can_register_property_door())
		return FALSE
	var/estate_id = SShousing.get_property_id_at_turf(get_turf(src))
	if(!estate_id)
		return FALSE
	if(!istype(user) || !user.client || user.incapacitated() || !Adjacent(user) || K.loc != user || !user.get_held_index_of_item(K))
		return TRUE
	var/datum/experimental_property_record/record = SShousing.get_property_record(estate_id)
	if(!record?.holder_id || record.tenure_type == EXP_PROPERTY_TENURE_VACANT || !SShousing.is_household_member(estate_id, user.client.ckey) || !SShousing.property_entry_paid(record))
		to_chat(user, span_warning("Only the lawful householder may fit an estate lock."))
		return TRUE
	var/estate_hash = SShousing.get_property_lockhash(estate_id)
	if(!estate_hash || K.lockid != record.lock_id || K.lockhash != estate_hash)
		to_chat(user, span_warning("This key does not belong to this estate."))
		return TRUE
	if(keylock || lockid || lockhash || locked || grant_resident_key)
		to_chat(user, span_warning("This door already has a lock. Fit an estate lock to an unlocked, unkeyed door."))
		return TRUE
	if(!anchored || door_opened || isSwitchingStates || brokenstate || obj_broken || obj_destroyed || lockbroken)
		to_chat(user, span_warning("The door must be sound, fastened and closed."))
		return TRUE
	property_id = estate_id
	if(!bind_property_lock())
		property_id = null
		to_chat(user, span_warning("The estate lock could not be fitted."))
		return TRUE
	lock_toggle(user)
	SShousing.persistent_properties[estate_id] = TRUE
	to_chat(user, span_notice("I fit the door with an estate lock."))
	add_forensic_action(user, "fitted an estate lock")
	log_game("EXPERIMENTAL HOUSING: [key_name(user)] registered [src.type] at [AREACOORD(src)] to '[estate_id]'.")
	return TRUE

/obj/structure/mineral_door/proc/initialize_property_door()
	// Restore physical state separately from the lock. The lock hash is round-local.
	if(brokenstate)
		density = FALSE
		set_opacity(FALSE)
		icon_state = "[base_state]br"
	else
		density = !door_opened
		set_opacity(anchored && !windowed && !door_opened)
		layer = door_opened ? OPEN_DOOR_LAYER : initial(layer)
		update_icon()
	air_update_turf(TRUE)
	if(bind_property_lock())
		if(retainer_is_front_gate() && (door_opened || !locked))
			retainer_gate_close_at = world.time + 5 SECONDS
		return
	if(SShousing && !SShousing.initialized)
		SShousing.pending_property_doors |= src
	else
		log_mapping("Experimental property door '[property_id]' at [AREACOORD(src)] could not bind its lock.")

/obj/structure/mineral_door/proc/clear_property_door()
	if(SShousing)
		SShousing.pending_property_doors -= src
		SShousing.registered_property_doors -= src
	property_id = null
	retainer_gate_revision = -1
	retainer_reset_gate_state()
	keylock = FALSE
	locked = FALSE
	lockid = null
	lockhash = 0
	retainer_door_pending = FALSE
	retainer_door_relock = FALSE
	retainer_door_lockhash = null

/obj/structure/mineral_door/Destroy(force = FALSE)
	if(property_id && SShousing)
		SShousing.pending_property_doors -= src
		SShousing.registered_property_doors -= src

	return ..()


/obj/structure/mineral_door/proc/bind_property_lock()
	if(!SShousing || !property_id)
		return FALSE
	if(!istype(src, /obj/structure/mineral_door/wood/experimental_property) && !SShousing.is_property_turf(property_id, get_turf(src)))
		return FALSE
	var/property_lockhash = SShousing.get_property_lockhash(property_id)

	if(!property_lockhash)
		return FALSE

	var/datum/experimental_property_record/record = SShousing.get_property_record(property_id)

	if(retainer_gate_revision != record.lock_revision || !record.holder_id)
		retainer_gate_revision = -1
		retainer_reset_gate_state()
	lockid = record.lock_id
	lockhash = property_lockhash
	keylock = TRUE
	if(record.tenure_type == EXP_PROPERTY_TENURE_VACANT)
		locked = FALSE
		keylock = FALSE
		lockid = null
		lockhash = 0
		retainer_door_pending = FALSE
		retainer_door_relock = FALSE
	SShousing.registered_property_doors |= src

	return TRUE


/obj/structure/mineral_door/experimental_get_save_vars()
	. = ..()
	// An ordinary crafted door must stay unkeyed even if the estate is saved before registration.
	. |= "keylock"
	if(!property_id)
		return
	. -= list("icon_state", "density", "opacity", "keylock")
	. |= list("retainer_gate_revision", "property_id", "base_state", "locked", "door_opened", "brokenstate", "lockbroken", "obj_broken", "obj_integrity", "max_integrity", "repair_state", "kickthresh", "desc", "doorname")
	if(istype(src, /obj/structure/mineral_door/wood/donjon))
		. |= "window_closed"

/datum/controller/subsystem/housing/proc/refresh_property_locks(property_id)
	for(var/obj/structure/mineral_door/door as anything in registered_property_doors.Copy())
		if(QDELETED(door) || door.property_id != property_id)
			continue
		if(!door.bind_property_lock())
			log_world("EXPERIMENTAL HOUSING: Could not rekey a door for '[property_id]'.")
			continue
		// Rekey the lock, not the physical damage. Do not shut a door on a living mob.
		if(!door.keylock || door.brokenstate || door.lockbroken)
			continue
		door.locked = TRUE
		if(door.door_opened && !door.isSwitchingStates)
			var/occupied = FALSE
			for(var/mob/living/occupant in get_turf(door))
				occupied = TRUE
				break
			if(!occupied)
				door.force_closed()

/obj/structure/mineral_door/proc/retainer_has_access(mob/living/carbon/human/species/human/northern/household_guard/G)
	if(!property_id || !istype(G) || QDELETED(G) || G.client || !G.retainer_ready || !G.retainer_holder || G.retainer_property_id != property_id)
		return FALSE
	if(G.handcuffed || G.has_status_effect(/datum/status_effect/debuff/zizo_knock) || !anchored || brokenstate || (locked && (!keylock || lockbroken)))
		return FALSE
	if(!G.retainer_contains(get_turf(src)))
		return FALSE
	// Only the specific exit used to eject a defeated intruder may be opened
	// from outside, and only while that same guard is returning home.
	if(!G.retainer_contains(get_turf(G)) && (G.retainer_eject_return != get_turf(src) || G.retainer_eject_return_outside != get_turf(G) || world.time >= G.retainer_eject_return_until || G.mode != NPC_AI_IDLE))
		return FALSE
	var/datum/experimental_property_record/record = SShousing.get_property_record(property_id)
	return record?.holder_id == G.retainer_holder && lockhash && lockhash == SShousing.get_property_lockhash(property_id)

/obj/structure/mineral_door/proc/retainer_open_for(mob/living/carbon/human/species/human/northern/household_guard/G)
	if(!retainer_has_access(G) || G.IsDeadOrIncap() || !(G.mobility_flags & MOBILITY_MOVE) || !Adjacent(G))
		return FALSE
	if(door_opened || isSwitchingStates || !density)
		return FALSE
	if(retainer_is_front_gate() && retainer_gate_hold)
		if(locked)
			lock_toggle(G)
		if(locked)
			return FALSE
		playsound(src, openSound, 100)
		force_open()
		add_forensic_action(G, "opened", routine = TRUE)
		return TRUE
	if(!retainer_door_pending)
		retainer_door_relock = locked
		retainer_door_lockhash = lockhash
	if(locked)
		lock_toggle(G)
	if(locked)
		return FALSE
	playsound(src, openSound, 100)
	force_open()
	add_forensic_action(G, "opened", routine = TRUE)
	if(!retainer_door_pending)
		retainer_door_pending = TRUE
		addtimer(CALLBACK(src, PROC_REF(retainer_shut_after_passage)), 2 SECONDS)
	return TRUE

/obj/structure/mineral_door/proc/retainer_shut_after_passage()
	if(!retainer_door_pending)
		return
	if(retainer_is_front_gate() && retainer_gate_hold)
		retainer_door_pending = FALSE
		retainer_door_relock = FALSE
		retainer_door_lockhash = null
		return
	if(!anchored || brokenstate)
		retainer_door_pending = FALSE
		retainer_door_relock = FALSE
		retainer_door_lockhash = null
		return
	if(retainer_door_lockhash != lockhash)
		retainer_door_relock = FALSE // The lease was rekeyed while we were passing through.
	if(isSwitchingStates)
		addtimer(CALLBACK(src, PROC_REF(retainer_shut_after_passage)), 1 SECONDS)
		return
	if(door_opened)
		for(var/mob/living/L in get_turf(src))
			addtimer(CALLBACK(src, PROC_REF(retainer_shut_after_passage)), 1 SECONDS)
			return
		playsound(src, closeSound, 100)
		force_closed()
	if(retainer_door_relock && !locked && keylock && !lockbroken)
		locked = TRUE
		playsound(src, locksound, 100)
	retainer_door_pending = FALSE
	retainer_door_relock = FALSE
	retainer_door_lockhash = null

/obj/structure/mineral_door/proc/retainer_reset_gate_state()
	retainer_gate_hold = FALSE
	retainer_gate_open_order = FALSE
	retainer_gate_close_at = 0
	retainer_gate_after_siege = FALSE
	retainer_gate_retry_at = 0
	retainer_gate_claim = null
	retainer_gate_claim_until = 0
	retainer_gate_visitor = null
	retainer_gate_visitor_until = 0
	retainer_gate_seen.Cut()

/obj/structure/mineral_door/proc/retainer_is_front_gate()
	if(!property_id || retainer_gate_revision < 0 || !SShousing || !SShousing.is_retainer_turf(property_id, get_turf(src)))
		return FALSE
	var/datum/experimental_property_record/R = SShousing.get_property_record(property_id)
	return R?.holder_id && retainer_gate_revision == R.lock_revision

/obj/structure/mineral_door/proc/retainer_gate_usable(mob/living/carbon/human/species/human/northern/household_guard/G)
	return retainer_is_front_gate() && anchored && keylock && !brokenstate && !obj_broken && !obj_destroyed && !lockbroken && retainer_has_access(G)

/obj/structure/mineral_door/proc/retainer_gate_operate(mob/living/carbon/human/species/human/northern/household_guard/G, opening, hold_open = FALSE)
	if(!retainer_gate_usable(G) || !Adjacent(G) || G.IsDeadOrIncap() || !(G.mobility_flags & MOBILITY_MOVE) || isSwitchingStates)
		return FALSE
	if(opening)
		// Cancel ordinary passage relocking before deliberately releasing the entrance.
		retainer_door_pending = FALSE
		retainer_door_relock = FALSE
		retainer_door_lockhash = null
		if(locked && !door_opened)
			lock_toggle(G)
		if(locked)
			return FALSE
		if(!door_opened)
			playsound(src, openSound, 100)
			force_open()
			add_forensic_action(G, "opened", routine = TRUE)
		retainer_gate_hold = hold_open
		retainer_gate_open_order = FALSE
		retainer_gate_close_at = hold_open ? 0 : world.time + 6 SECONDS
		retainer_gate_visitor = null
		retainer_gate_visitor_until = 0
		for(var/mob/living/carbon/human/H in range(1, src))
			if(H.client)
				retainer_gate_seen |= WEAKREF(H)
		return TRUE
	// A living occupant always wins over a closing order.
	if(door_opened)
		for(var/mob/living/L in get_turf(src))
			return FALSE
		playsound(src, closeSound, 100)
		force_closed()
		add_forensic_action(G, "closed", routine = TRUE)
	if(!locked)
		lock_toggle(G)
	if(!locked)
		return FALSE
	retainer_gate_hold = FALSE
	retainer_gate_open_order = FALSE
	retainer_gate_close_at = 0
	retainer_door_pending = FALSE
	retainer_door_relock = FALSE
	retainer_door_lockhash = null
	return TRUE


/// Only surviving, anchored security structures are eligible for round-end maintenance.
/// Do not recreate objects, repair loose objects, or heal anything outside the estate.
/obj/structure/proc/estate_roundend_repairable()
	return !QDELETED(src) && !obj_destroyed && obj_integrity > 0 && max_integrity > 0 && anchored && isturf(loc) && !(resistance_flags & INDESTRUCTIBLE)

/obj/structure/mineral_door/proc/estate_roundend_repair()
	if(!estate_roundend_repairable() || !repairable || isSwitchingStates)
		return FALSE
	if(!brokenstate && !obj_broken && !lockbroken && !repair_state && kickthresh >= initial(kickthresh) && obj_integrity >= max_integrity && !(resistance_flags & ON_FIRE))
		return FALSE
	// Same structural state as a completed material repair, without touching
	// lock identity, reinforcements, named doors, or the current lock setting.
	var/was_broken = brokenstate
	if(obj_broken)
		obj_fix(null, FALSE)
	obj_integrity = max(obj_integrity, max_integrity)
	brokenstate = FALSE
	repair_state = 0
	lockbroken = FALSE
	kickthresh = max(kickthresh, initial(kickthresh))
	extinguish()
	if(was_broken)
		// Avoid closing a newly solid door onto an occupant.
		if(!door_opened)
			for(var/mob/living/occupant in loc)
				door_opened = TRUE
				break
		density = !door_opened
		layer = door_opened ? OPEN_DOOR_LAYER : CLOSED_DOOR_LAYER
		set_opacity(!windowed && !door_opened)
		update_icon()
		air_update_turf(TRUE)
	return TRUE

/obj/structure/roguewindow/proc/estate_roundend_repair()
	if(!estate_roundend_repairable() || length(repair_costs) < 2 || !repair_skill)
		return FALSE
	if(!brokenstate && !obj_broken && !repair_started && obj_integrity >= max_integrity && !(resistance_flags & ON_FIRE))
		return FALSE
	var/was_broken = brokenstate
	if(obj_broken)
		obj_fix(null, FALSE)
	obj_integrity = max(obj_integrity, max_integrity)
	brokenstate = FALSE
	repair_started = FALSE
	extinguish()
	if(was_broken)
		// Restore the glass and the normal climb/opacity state, as in repairwindow().
		density = TRUE
		set_climbable(FALSE)
		set_opacity(initial(opacity))
		attacked_sound = initial(attacked_sound)
		update_icon()
		air_update_turf(TRUE)
	return TRUE

/datum/controller/subsystem/housing/proc/repair_estate_structures(property_id)
	if(!get_property_record(property_id))
		return 0
	var/repaired = 0
	for(var/turf/T as anything in get_property_turfs(property_id))
		CHECK_TICK
		if(!is_property_turf(property_id, T))
			continue
		for(var/obj/structure/mineral_door/D in T)
			// Ordinary mapped doors and barred gates are also eligible, but
			// do not maintain a registered door belonging to another estate.
			if((!D.property_id || D.property_id == property_id) && D.estate_roundend_repair())
				repaired++
		for(var/obj/structure/roguewindow/W in T)
			if(W.estate_roundend_repair())
				repaired++
	return repaired
