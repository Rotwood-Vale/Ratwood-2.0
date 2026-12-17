/datum/frost_challenger_ai
	var/datum/weakref/equipped_weapon
	var/turf/last_weapon_turf
	var/weapon_recover_at = 0
	var/recovery_state = "armed"

/datum/frost_challenger_ai/proc/weapon_special_ready(obj/item/rogueweapon/W)
	return W && W.loc == owner && (W in owner.held_items) && owner.get_active_held_item() == W && istype(W.special, /datum/special_intent/side_sweep/frost_challenger) && (!W.special.requires_wielding || W.wielded) && !owner.IsDeadOrIncap() && !active_sustain

/datum/frost_challenger_ai/proc/equipment_dropped(datum/source, obj/item/I)
	SIGNAL_HANDLER
	if(I != equipped_weapon?.resolve())
		return
	last_weapon_turf = get_turf(I)
	if(surrounded)
		combat_event("group disarmed", -5, ++tactical_serial)
	weapon_recover_at = world.time + profile.weapon_recovery_delay
	recovery_state = "dropped"
	if(active_special)
		active_special.cancel_cast()
	cancel_mockery()
	cancel_sustain("disarmed")
	pending_action = null
	next_observation = 0

/datum/frost_challenger_ai/proc/observe_equipment()
	var/obj/item/rogueweapon/W = equipped_weapon?.resolve()
	if(!W)
		recovery_state = "weapon destroyed"
		return
	if(W.loc == owner && (W in owner.held_items))
		recovery_state = "armed"
		if(!active_sustain && !taunt_step && !active_special && !owner.is_swinging())
			ready_weapon(W)
		return
	if(W.loc == owner)
		recovery_state = "stowed on self"
		return


	if(isturf(W.loc) && (W in view(7, owner)))
		last_weapon_turf = W.loc
		recovery_state = "on floor"
	else
		recovery_state = "unavailable"

/datum/frost_challenger_ai/proc/ready_weapon(obj/item/rogueweapon/W)
	if(!W || W.loc != owner || !(W in owner.held_items) || owner.stat != CONSCIOUS)
		return FALSE
	if(owner.get_active_held_item() != W)
		owner.swap_hand()
	if(!W.wielded && !owner.get_inactive_held_item())
		W.wield(owner, FALSE)
	return owner.get_active_held_item() == W

/datum/frost_challenger_ai/proc/recovery_available()
	var/obj/item/W = equipped_weapon?.resolve()
	return capabilities["weapon recovery"] && world.time >= weapon_recover_at && W && (W.loc == owner || isturf(W.loc) && (W in view(7, owner))) && get_dist(owner, W) <= 7 && !(W in owner.held_items)

/datum/frost_challenger_ai/proc/recover_weapon()
	if(active_sustain || active_special || kick_pending || !recovery_available())
		return FALSE
	var/obj/item/rogueweapon/W = equipped_weapon.resolve()
	if(hostiles.len > 1 && (tile_threat(get_turf(W)) > 75 || !group_safe(0)))
		recovery_state = "waiting: group threatens dropped weapon"
		return FALSE
	if(owner.Adjacent(W))
		if(foe.is_swinging() && get_dist(owner, foe) <= observation.opponent_reach + 1)
			return FALSE
		if(owner.get_active_held_item())
			if(owner.get_inactive_held_item())
				return FALSE
			owner.swap_hand()
		var/epoch = generation
		W.attack_hand(owner)
		if(QDELETED(src) || epoch != generation)
			return FALSE
		if(W.loc == owner && (W in owner.held_items))
			ready_weapon(W)
			recovery_state = "recovered"
			owner.clear_path()
			return TRUE
		return FALSE
	if(!can_step())
		return FALSE
	var/turf/T = get_turf(W)
	var/direction = get_dir(owner, T)
	if(!open_tile(get_step(owner, direction)))
		if(world.time >= next_path)
			var/epoch = generation
			next_path = world.time + 1 SECONDS
			owner.clear_path()
			owner.start_pathing_to(T)
			if(QDELETED(src) || epoch != generation)
				return FALSE
		T = LAZYACCESS(owner.myPath, 1)
		if(!T)
			return FALSE
		direction = get_dir(owner, T)
	recovery_state = "approaching dropped weapon"
	movement_reason = "recover actual weapon at [W.x],[W.y],[W.z]"
	return step_native(direction, observation.distance > observation.opponent_reach + 1, get_dist(owner, W) >= 4)

/datum/frost_challenger_ai/proc/unarmed_attack()
	if(owner.get_active_held_item() || !foe || !owner.Adjacent(foe) || world.time < owner.next_move || owner.has_status_effect(/datum/status_effect/debuff/clickcd))
		return FALSE
	combat_facing()
	owner.rog_intent_change(4)
	owner.used_intent = owner.a_intent
	owner.select_zone(observation.selected_zone)
	var/previous = resource_action
	resource_action = "unarmed"
	owner.UnarmedAttack(foe, TRUE)
	resource_action = previous
	return TRUE
