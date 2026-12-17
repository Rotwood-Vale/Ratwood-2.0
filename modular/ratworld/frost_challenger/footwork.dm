/datum/frost_challenger_ai/proc/open_tile(turf/T)
	return T && T.can_traverse_safely(owner) && owner.check_dodge_turf(T)


/datum/frost_challenger_ai/proc/wall_kick_from(turf/from)
	if(!foe || !from || get_dist(from, foe) != 1)
		return FALSE
	var/direction = get_dir(from, foe)
	var/turf/behind = get_step(foe, direction)
	if(!behind)
		return FALSE

	for(var/obj/O in get_turf(foe))
		if(O.density && O.flags_1 & ON_BORDER_1 && O.dir == direction)
			return FALSE
	for(var/obj/O in behind)
		if(O.density && O.flags_1 & ON_BORDER_1 && O.dir == direction)
			return FALSE
	if(behind.density)
		return TRUE
	for(var/atom/movable/A in behind)
		if(A.density && A != owner)
			return TRUE
	return FALSE

/datum/frost_challenger_ai/proc/wall_near(mob/living/M)
	if(!M)
		return FALSE
	for(var/direction in GLOB.cardinals)
		var/turf/T = get_step(M, direction)
		if(!T || T.density)
			return TRUE
		for(var/obj/O in T)
			if(O.density && !(O.flags_1 & ON_BORDER_1))
				return TRUE
	return FALSE

/datum/frost_challenger_ai/proc/movement_score(turf/T, action)
	var/distance = get_dist(T, foe)
	var/desired = observation.preferred_distance
	if(action == "approach" || world.time < pressure_until && action == "neutral")
		desired = world.time < commit_until ? 1 : observation.own_reach
	if(action == "recover")
		desired = observation.opponent_reach + 2
	if(action == "reposition" && observation.distance <= 2 && wall_near(foe))
		desired = 1
	var/score = 100 - abs(distance - desired) * 32
	var/dx = foe.x - owner.x
	var/dy = foe.y - owner.y
	var/tangent = dx * (T.y - owner.y) - dy * (T.x - owner.x)
	if(action == "neutral" || action == "reposition")
		score += clamp(tangent * strafe_direction, -3, 3) * 5
	if(observation.winding_up && get_dir(foe, T) == foe.dir)
		score -= 35
	if(distance <= observation.opponent_reach && !recovery_window() && action != "approach")
		score -= 30
	if(action == "reposition" && wall_kick_from(T))
		score += 70
	var/exits = 0
	for(var/direction in GLOB.cardinals)
		if(open_tile(get_step(T, direction)))
			exits++
	score += exits * 3
	if(!prob(profile.spacing_accuracy))
		score += rand(-30, 30)
	score += group_movement_score(T, action)
	return score

/datum/frost_challenger_ai/proc/duel_step(action)
	if(!can_step() || !foe)
		return FALSE
	if(!capabilities["advanced footwork"])
		move(action == "recover" || action == "reposition")
		return TRUE
	if(action == "recover")
		if(!recover_until)
			recover_until = world.time + 2 SECONDS
		if(get_dist(owner, foe) > observation.opponent_reach + 1)
			combat_mode(FALSE)
	else if(world.time >= recover_until || observation.fatigue <= 0.2)
		recover_until = 0
	var/turf/best
	var/best_score = -INFINITY
	movement_scores.Cut()
	candidate_risks.Cut()
	for(var/direction in GLOB.alldirs)
		var/turf/T = get_step(owner, direction)
		if(!open_tile(T))
			continue
		if((direction & (NORTH|SOUTH)) && (direction & (EAST|WEST)))
			if(!open_tile(get_step(owner, direction & (NORTH|SOUTH))) || !open_tile(get_step(owner, direction & (EAST|WEST))))
				continue
		var/score = movement_score(T, action)
		movement_scores["[T.x],[T.y]"] = score
		if(score > best_score)
			best_score = score
			best = T
	if(!best)
		movement_reason = "[action]: no safe neighboring tile"
		if(action == "approach" && observation.distance > 4)
			move(FALSE)
		return FALSE
	movement_tile = best
	movement_reason = "[action]: range [get_dist(best, foe)], preferred [observation.preferred_distance], exits and facing score [round(best_score, 0.1)]"
	var/sprint = action == "approach" && observation.distance >= 5 && observation.fatigue < 0.25 && owner.energy > owner.max_energy * 0.5 && prob(profile.spacing_accuracy)
	if(action == "approach" && world.time < commit_until && observation.distance > observation.own_reach && !observation.winding_up && observation.fatigue < 0.5)
		sprint = TRUE
	var/committed = action == "recover" || action == "approach" || action == "reposition" || action == "neutral" && observation.distance > observation.opponent_reach
	if(action == "recover")
		sprint = observation.fatigue < 0.7 && owner.energy > owner.max_energy * 0.25
	var/moved = step_native(get_dir(owner, best), committed, sprint)
	if(!moved && hostiles.len > 1)
		failed_group_steps++
	return moved



/datum/frost_challenger_ai/proc/can_step()
	return capabilities["movement"] && world.time >= next_step_at && isturf(owner.loc) && owner.stat == CONSCIOUS && !owner.notransform && !owner.force_moving && !owner.throwing && !owner.buckled && !owner.remote_control && !owner.control_object && !owner.shifting && !owner.incorporeal_move && !owner.has_status_effect(/datum/status_effect/ice_slide) && !HAS_TRAIT(owner, TRAIT_IN_FRENZY) && !HAS_TRAIT(owner, TRAIT_MOVEMENT_BLOCKED) && (owner.mobility_flags & MOBILITY_MOVE) && !owner.IsStandingStill() && !owner.is_move_blocked_by_grab()

/datum/frost_challenger_ai/proc/combat_facing(mob/living/against = foe)
	if(movement_mode != "footwork")
		facing_changes++
	movement_mode = "footwork"
	owner.set_tempfixeye(TRUE)
	owner.nodirchange = TRUE
	if(against)
		owner.face_atom(against)
	owner.toggle_rogmove_intent(MOVE_INTENT_WALK, TRUE)

/datum/frost_challenger_ai/proc/step_native(direction, committed = FALSE, sprint = FALSE)
	if(!direction || !can_step())
		return FALSE
	if(owner.confused)
		if(owner.confused > 40)
			direction = pick(GLOB.alldirs)
		else if(prob(owner.confused * 1.5))
			direction = angle2dir(dir2angle(direction) + pick(90, -90))
		else if(prob(owner.confused * 3))
			direction = angle2dir(dir2angle(direction) + pick(45, -45))
	var/turf/destination = get_step(owner, direction)
	if(!open_tile(destination))
		return FALSE
	if(NSCOMPONENT(direction) && EWCOMPONENT(direction))
		if(!open_tile(get_step(owner, NSCOMPONENT(direction))) || !open_tile(get_step(owner, EWCOMPONENT(direction))))
			return FALSE
	var/old_direction = owner.dir
	if(committed)
		var/new_mode = sprint ? "sprint" : "unlocked"
		if(movement_mode != new_mode)
			facing_changes++
		movement_mode = new_mode
		unlocked_decisions++
		owner.set_tempfixeye(FALSE)
		owner.fixedeye = FALSE
		owner.nodirchange = FALSE

		if(owner.m_intent == MOVE_INTENT_RUN && old_direction != direction && owner.sprinted_tiles > 0)
			sprint = FALSE
		owner.setDir(direction)
	else
		combat_facing()
		sprint = FALSE
	owner.toggle_rogmove_intent(sprint ? MOVE_INTENT_RUN : MOVE_INTENT_WALK, TRUE)
	movement_direction = direction
	movement_facing = owner.dir
	directional_delay = !committed && owner.dir != direction ? 2 : 0
	var/delay = owner.cached_multiplicative_slowdown + directional_delay
	if(NSCOMPONENT(direction) && EWCOMPONENT(direction))
		delay *= 2
	movement_delay = delay
	owner.set_glide_size(DELAY_TO_GLIDE_SIZE(delay))
	var/previous = resource_action
	resource_action = owner.m_intent == MOVE_INTENT_RUN ? "sprint" : "footwork"
	var/moved = step(owner, direction)
	resource_action = previous
	var/atom/movable/pulled = owner.pulling
	if(isliving(pulled))
		var/mob/living/L = pulled
		if(!(L.mobility_flags & MOBILITY_STAND) && !L.buckled)
			owner.setDir(turn(owner.dir, 180))
	else if(pulled?.facepull)
		owner.setDir(turn(owner.dir, 180))
	owner.set_glide_size(DELAY_TO_GLIDE_SIZE(delay))
	next_step_at = world.time + max(world.tick_lag, delay, committed && sprint ? 0 : profile.footwork_interval)
	if(owner.used_intent?.movement_interrupt && owner.atkswinging == "left")
		owner.stop_attack(FALSE)
		owner.changeNext_move(CLICK_CD_MELEE)
	if(owner.mmb_intent?.movement_interrupt && owner.atkswinging == "middle")
		owner.stop_attack(FALSE)
		owner.changeNext_move(CLICK_CD_MELEE)
	return moved
