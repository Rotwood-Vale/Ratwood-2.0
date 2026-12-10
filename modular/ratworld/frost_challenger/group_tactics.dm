/datum/frost_challenger_ai/proc/tile_threat(turf/T)
	var/risk = 0
	var/opponents = 0
	var/opposite = FALSE
	var/sectors = 0
	for(var/key in hostiles)
		var/datum/frost_challenger_threat/R = hostiles[key]
		if(!R.position || R.prone)
			continue
		var/distance = get_dist(T, R.position)
		if(distance > R.reach + 1)
			continue
		var/direction = get_dir(T, R.position)
		sectors |= 1 << (round(dir2angle(direction) / 45) % 8)
		if(distance <= R.reach)
			opponents++
			risk += 18 + (R.winding ? 24 : 0)
			if(R.facing == get_dir(R.position, T))
				risk += 8
		else
			risk += R.winding ? 10 : 3
	for(var/sector in 0 to 7)
		if((sectors & (1 << sector)) && (sectors & ((1 << ((sector + 3) % 8)) | (1 << ((sector + 4) % 8)) | (1 << ((sector + 5) % 8)))))
			opposite = TRUE
			break
	if(opposite)
		risk += 25
	if(opponents > 1)
		risk += (opponents - 1) * 12
	return risk

/datum/frost_challenger_ai/proc/assess_group()
	var/previous = surrounded
	group_risk = tile_threat(get_turf(owner))
	surrounded = group_risk >= 80
	if(group_sample && previous)
		surrounded_time += min(10, world.time - group_sample)
	group_sample = world.time
	if(world.time >= last_group_event + 5 SECONDS)
		if(previous && !surrounded)
			combat_event("group escape", 4, ++tactical_serial)
			last_group_event = world.time
		else if(surrounded && !can_group_escape())
			combat_event("group trapped", -4, ++tactical_serial)
			last_group_event = world.time

/datum/frost_challenger_ai/proc/can_group_escape()
	for(var/direction in GLOB.cardinals)
		var/turf/T = get_step(owner, direction)
		if(open_tile(T) && tile_threat(T) < group_risk - 10)
			return TRUE
	return FALSE

/datum/frost_challenger_ai/proc/group_movement_score(turf/T, action)
	if(hostiles.len <= 1)
		return 0
	var/risk = tile_threat(T)
	candidate_risks["[T.x],[T.y]"] = risk
	var/score = -risk * profile.group_risk_weight
	var/direction = get_dir(owner, T)

	for(var/key in hostiles)
		var/datum/frost_challenger_threat/R = hostiles[key]
		if(!R.prone && get_dist(T, R.position) <= R.reach && get_dir(T, R.position) == turn(direction, 180))
			score -= 10 * profile.group_risk_weight

	if(get_dist(T, foe) <= own_reach())
		score += 18
	if(surrounded && action != "recover" && get_dist(T, foe) > 5)
		score -= 35
	var/delay = owner.cached_multiplicative_slowdown
	if(NSCOMPONENT(direction) && EWCOMPONENT(direction))
		delay *= 2
	score -= delay * 2
	return score

/datum/frost_challenger_ai/proc/group_safe(duration)
	group_sustain_reason = "all additional opponents outside action window"
	for(var/key in hostiles)
		var/datum/frost_challenger_threat/R = hostiles[key]
		var/mob/living/M = R.actor?.resolve()
		if(!M || M == foe)
			continue
		var/distance = get_dist(owner, M)

		if(profile.privileged_information && M.AmountKnockdown() > duration + 5)
			continue
		if(M.is_swinging() || R.react_at || distance <= R.reach + 1 || duration >= 2 SECONDS && distance <= 7 && !R.prone)
			group_sustain_reason = "[M] at [M.x],[M.y]: reach [R.reach], distance [distance], pending [R.impact]"
			return FALSE
	return TRUE

/datum/frost_challenger_ai/proc/group_scores(can_attack)
	if(hostiles.len <= 1)
		return
	if(!group_safe(2 SECONDS))
		scores["taunt"] = 0
		scores["fidget"] = 0
		scores["repair"] = 0
	if(!istype(owner.get_active_held_item(), /obj/item/rogueweapon))
		scores["offense"] = 0
		scores["punish"] = 0
		if(owner.Adjacent(foe) && can_attack)
			scores["unarmed"] = max(scores["unarmed"], 105)
		var/obj/item/W = equipped_weapon?.resolve()
		if(W && (tile_threat(get_turf(W)) > 75 || !group_safe(0)))
			scores["recover weapon"] = 0
			recovery_state = "waiting: group threatens dropped weapon"
	if(capabilities["movement"] && surrounded && can_group_escape() && prob(profile.group_accuracy))


		scores["reposition"] = max(scores["reposition"], 118)
	if(can_attack && capabilities["special"] && weapon_special_ready(owner.get_active_held_item()) && observation.fatigue < 0.6 && !observation.guarding && !owner.has_status_effect(/datum/status_effect/debuff/specialcd))
		sweep_targets = native_sweep_targets()
		if(sweep_targets >= 2 && pending_impacts() < 2)
			scores["special"] = 132
	else
		sweep_targets = 0

/datum/frost_challenger_ai/proc/pending_impacts()
	. = 0
	for(var/key in hostiles)
		var/datum/frost_challenger_threat/R = hostiles[key]
		if(R.winding && R.distance <= R.reach + 1)
			.++



/datum/frost_challenger_ai/proc/native_sweep_targets()
	if(!foe)
		return 0
	var/facing = get_dir(owner, foe)
	var/turf/origin = get_step(owner, facing)
	var/side = owner.used_hand == 1 ? -1 : 1
	var/static/list/right_offsets = list(list(0, 0), list(1, 0), list(1, -1))
	var/static/list/left_offsets = list(list(0, 0), list(-1, 0), list(-1, -1))
	var/list/offsets = side == 1 ? right_offsets : left_offsets
	. = 0
	for(var/key in hostiles)
		var/datum/frost_challenger_threat/R = hostiles[key]
		if(R.prone)
			continue
		for(var/list/offset as anything in offsets)
			var/dx = offset[1]
			var/dy = offset[2]
			switch(facing)
				if(SOUTH)
					dx = -dx
					dy = -dy
				if(WEST)
					var/hold = dx
					dx = -dy
					dy = hold
				if(EAST)
					var/hold = dx
					dx = dy
					dy = -hold
			if(R.position == locate(origin.x + dx, origin.y + dy, origin.z))
				.++
				break

/datum/frost_challenger_ai/proc/group_cadence_defense()
	if(profile.privileged_information || !capabilities["defense"] || !capabilities["predictive defense"])
		return FALSE
	var/datum/frost_challenger_threat/best
	for(var/key in hostiles)
		var/datum/frost_challenger_threat/R = hostiles[key]
		var/mob/living/M = R.actor?.resolve()
		var/datum/frost_challenger_memory/P = R.history
		if(!M || P.behavior["attacks"] < 1.8 || get_dist(owner, M) > R.reach || M.is_swinging())
			continue
		var/expected = P.last_attack + P.attack_interval
		if(expected == R.cadence_prediction || world.time < expected - profile.defense_lead || world.time > expected + 2)
			continue
		if(!best || R.threat_score > best.threat_score)
			best = R
	if(!best)
		return FALSE
	best.cadence_prediction = best.history.last_attack + best.history.attack_interval
	if(!prob(profile.defensive_timing - min(60, best.history.behavior["feint"] * 20 * profile.adaptation)))
		return FALSE
	return raise_native_guard(best.actor.resolve())
