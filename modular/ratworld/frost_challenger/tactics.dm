/datum/frost_challenger_ai/proc/memory_for(mob/living/M)
	var/key = REF(M)
	var/datum/frost_challenger_memory/result = opponent_memories[key]
	if(result)
		return result
	if(opponent_memories.len >= 12)
		var/oldest_key
		for(var/entry in opponent_memories)
			if(hostiles[entry])
				continue
			var/datum/frost_challenger_memory/old = oldest_key ? opponent_memories[oldest_key] : null
			var/datum/frost_challenger_memory/candidate = opponent_memories[entry]
			if(!old || candidate.last_seen < old.last_seen)
				oldest_key = entry
		if(!oldest_key)
			return null
		qdel(opponent_memories[oldest_key])
		opponent_memories -= oldest_key
	result = new(M)
	opponent_memories[key] = result
	return result

/datum/frost_challenger_ai/proc/watch_weapon(obj/item/W)
	if(!W || (W in watched_weapons))
		return
	if(watched_weapons.len >= 24)
		var/obj/item/old = watched_weapons[1]
		UnregisterSignal(old, list(COMSIG_ITEM_ATTACK_ZONE, COMSIG_QDELETING))
		watched_weapons.Cut(1, 2)
	watched_weapons += W
	RegisterSignal(W, COMSIG_ITEM_ATTACK_ZONE, PROC_REF(observed_limb_hit))
	RegisterSignal(W, COMSIG_QDELETING, PROC_REF(observed_weapon_deleted))

/datum/frost_challenger_ai/proc/observed_limb_hit(datum/source, mob/living/victim, mob/living/attacker, obj/item/bodypart/limb)
	SIGNAL_HANDLER
	var/datum/frost_challenger_threat/R = threat_for(attacker)
	if(R && victim == owner && limb)
		R.history.limb_seen(limb.body_zone)

/datum/frost_challenger_ai/proc/opponent_swing(datum/source, mob/living/victim, mob/living/attacker, obj/item/W)
	SIGNAL_HANDLER
	var/datum/frost_challenger_threat/R = threat_for(attacker)
	if(!R || !visible_hostile(attacker))
		return
	watch_weapon(W)

	if(victim != owner)
		R.history.attack_seen(attacker.used_intent)

/datum/frost_challenger_ai/proc/own_reach()
	. = 1
	for(var/datum/intent/I as anything in owner.possible_a_intents)
		if(!I.no_attack)
			. = max(., I.reach)

/datum/frost_challenger_ai/proc/combat_mode(enabled)
	if(owner.cmode == enabled)
		return
	owner.cmode = enabled
	if(owner.stat != DEAD)
		owner.on_cmode()

/datum/frost_challenger_ai/proc/observe_tactics()
	if(!memory || !foe)
		return
	memory.decay()
	var/datum/frost_challenger_observation/O = observation
	if(memory.last_opponent_turf && memory.last_opponent_turf != get_turf(foe))
		var/previous_distance = get_dist(owner, memory.last_opponent_turf)
		if(O.distance < previous_distance)
			memory.note("forward", 0.5)
			last_approach = world.time
		else if(O.distance > previous_distance)
			memory.note("retreat", 0.5)
	memory.last_distance = O.distance
	memory.last_opponent_turf = get_turf(foe)
	if(O.guarding && !memory.last_guard)
		memory.note("guard")
	memory.last_guard = O.guarding
	memory.note(O.distance <= O.opponent_reach ? "close" : "far", profile.observation_interval / 10)
	if(wall_near(foe))
		memory.note("wall", profile.observation_interval / 10)
	playstyle_scores["aggressive"] = memory.behavior["attacks"] + memory.behavior["forward"]
	playstyle_scores["defensive"] = memory.behavior["guard"] + memory.behavior["retreat"] + memory.behavior["far"] * 0.25
	playstyle_scores["wall-hugging"] = memory.behavior["wall"]
	var/total_zones = 0
	var/repeated_zone = 0
	for(var/zone in memory.zones)
		total_zones += memory.zones[zone]
		repeated_zone = max(repeated_zone, memory.zones[zone])
	var/intent_repeats = 0
	for(var/intent in memory.intent_history)
		if(intent == memory.last_observed_intent)
			intent_repeats++
	playstyle_scores["predictable"] = max(total_zones >= 2 ? repeated_zone / total_zones : 0, memory.intent_history.len >= 2 ? intent_repeats / memory.intent_history.len : 0)
	watch_weapon(foe.get_active_held_item())
	O.preferred_distance = world.time < commit_until ? min(1, O.own_reach) : max(O.own_reach, O.opponent_reach + 1)
	if(capabilities["adaptive"] && memory.behavior["forward"] > 2)
		O.preferred_distance = max(O.preferred_distance, O.opponent_reach + 2)
	if(recover_until > world.time)
		O.preferred_distance = O.opponent_reach + 2

/datum/frost_challenger_ai/proc/update_tactics()
	if(!memory)
		return
	if(world.time >= next_probe)
		pressure_until = world.time + profile.reaction_delay + 7
		var/aggression = capabilities["adaptive"] ? memory.behavior["forward"] + memory.behavior["attacks"] : 0
		var/passivity = capabilities["adaptive"] ? memory.behavior["guard"] + memory.behavior["far"] * 0.25 : 0
		next_probe = world.time + clamp(18 + aggression * profile.adaptation * 2 - passivity * profile.adaptation * 3, 10, 40) + profile.reaction_delay
		strafe_direction *= -1
	if(capabilities["predictive defense"])
		cadence_defense()
	update_pressure()

/datum/frost_challenger_ai/proc/zone_cost(zone, coverage)
	var/cost = profile.privileged_information ? coverage / 15 : coverage * 3
	if(!capabilities["adaptive"] || !memory)
		return cost
	if(world.time < memory.counter_until[zone])
		cost += memory.countered_zones[zone] * profile.counter_avoidance
	var/repeats = 0
	for(var/previous in memory.own_zone_history)
		if(previous == zone)
			repeats++
	cost += repeats * profile.adaptation * 2
	cost += memory.zone_failure[zone] * profile.adaptation
	cost -= min(3, memory.zone_success[zone]) * 0.5

	if(profile.privileged_information && istype(foe.rmb_intent, /datum/rmb_intent/aimed) && zone != BODY_ZONE_CHEST && check_zone(foe.zone_selected) == zone)
		cost += 200
	return cost

/datum/frost_challenger_ai/proc/choose_tactic()
	var/datum/frost_challenger_observation/O = observation
	scores.Cut()
	scores["spacing"] = capabilities["movement"] ? 50 : 1
	var/can_attack = capabilities["offense"] && world.time >= owner.next_move && !owner.has_status_effect(/datum/status_effect/debuff/clickcd)
	var/aggression = capabilities["adaptive"] && memory ? memory.behavior["attacks"] + memory.behavior["forward"] : 0
	if(capabilities["movement"])
		scores["approach"] = O.distance > O.preferred_distance + 1 ? 80 : 0
		scores["reposition"] = O.nearby_opponents > 1 || (wall_near(foe) && !wall_kick_from(get_turf(owner))) ? 65 : 0
		scores["recover"] = O.fatigue >= profile.recovery_threshold || recover_until > world.time && O.fatigue > 0.2 ? 150 : 0
	if(can_attack && !O.guarding)
		scores["offense"] = O.distance <= O.own_reach ? 55 : 0
		if(O.distance > O.own_reach && world.time < pressure_until)
			scores["approach"] = 75
	if(capabilities["defense"] && capabilities["predictive defense"])
		scores["defend"] = defense_due && world.time >= defense_due && O.winding_up ? 110 + min(10, aggression) : 0
	if(can_attack && capabilities["feinting"] && O.guarding && O.distance <= 1)
		scores["feint"] = can_feint() ? 135 : 0
	if(O.guarding && profile.decision_accuracy >= 80)
		scores["offense"] = 0
		scores["spacing"] = 85
	if(can_attack && capabilities["limb baiting"] && can_bait())
		scores["limb bait"] = istype(profile, /datum/frost_challenger_profile/noob) ? (prob(20) ? 90 : 0) : 115
	if(can_attack && capabilities["punish"] && !O.guarding && (O.exposed || O.vulnerable || O.off_balance || O.prone || world.time < punish_until || recovery_window()))
		scores["punish"] = O.distance <= O.own_reach ? 100 + profile.punish_aggression / 10 : 0
		if(O.distance > O.own_reach)
			scores["approach"] = 100
	if(can_attack && capabilities["kicking"] && kick_opportunity())
		scores["kick"] = O.exhausted || O.off_balance || wall_kick_from(get_turf(owner)) ? 140 : 95
	if(can_attack && capabilities["special"] && O.distance <= O.own_reach && O.fatigue < 0.35 && !O.guarding && !owner.has_status_effect(/datum/status_effect/debuff/specialcd))
		scores["special"] = 40 + confidence / 4
	if(capabilities["taunt"] && confidence >= profile.taunt_threshold && O.distance > O.opponent_reach && O.distance <= 5 && world.time >= next_taunt && !O.winding_up)
		scores["taunt"] = 90
	if(capabilities["fidgeting"] && O.distance > O.opponent_reach + 1 && world.time >= next_fidget && !O.winding_up && prob(profile.fidget_chance))
		scores["fidget"] = 82
	if(capabilities["alternate grips"] && world.time >= next_grip_change && O.distance > O.opponent_reach + 1 && heavy_armor_target())
		scores["grip"] = 78
	sustain_scores()
	pressure_scores(can_attack)
	group_scores(can_attack)
	if(!prob(profile.decision_accuracy))
		return capabilities["offense"] ? (istype(owner.get_active_held_item(), /obj/item/rogueweapon) ? "offense" : "unarmed") : "spacing"
	var/best = "spacing"
	for(var/action in scores)
		if(world.time < action_backoff[action])
			continue
		if(scores[action] > scores[best])
			best = action
	return best

/datum/frost_challenger_ai/proc/recovery_window()
	if(profile.privileged_information)
		return foe.next_move > world.time && !foe.is_swinging()
	return memory && world.time < memory.known_recovery_until && !foe.is_swinging()

/datum/frost_challenger_ai/proc/can_feint()
	return capabilities["feinting"] && foe && owner.Adjacent(foe) && !owner.has_status_effect(/datum/status_effect/debuff/feintcd) && !owner.IsDeadOrIncap()

/datum/frost_challenger_ai/proc/feint()
	if(active_sustain || active_special || kick_pending || !can_feint() || world.time < owner.next_move || owner.has_status_effect(/datum/status_effect/debuff/clickcd))
		return FALSE
	tactical_serial++
	last_feint_outcome = null
	var/previous = resource_action
	resource_action = "feint"
	combat_facing()
	owner.swap_rmb_intent(/datum/rmb_intent/feint)
	owner.try_special_attack(foe)
	resource_action = previous
	return !isnull(last_feint_outcome)

/datum/frost_challenger_ai/proc/bait_prediction()
	if(!memory || !foe)
		return null
	if(profile.privileged_information)
		memory.predicted_zone = check_zone(foe.zone_selected)
		memory.prediction_confidence = 1
	else if(istype(profile, /datum/frost_challenger_profile/noob))
		if(!memory.predicted_zone)
			memory.predicted_zone = pick(BODY_ZONE_HEAD, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
		memory.prediction_confidence = 0.2
	else
		if(!capabilities["adaptive"])
			memory.predicted_zone = null
			memory.prediction_confidence = 0
			return null
		memory.predict_limb()
	return memory.predicted_zone != BODY_ZONE_CHEST ? memory.predicted_zone : null

/datum/frost_challenger_ai/proc/can_bait()
	if(!capabilities["limb baiting"] || !foe || !ishuman(foe) || !owner.Adjacent(foe) || owner.IsDeadOrIncap() || owner.has_status_effect(/datum/status_effect/debuff/baitcd))
		return FALSE
	if(profile.privileged_information)
		if(foe.has_status_effect(/datum/status_effect/debuff/baited))
			return FALSE
	else if(memory && world.time < memory.known_baited_until)
		return FALSE
	return bait_prediction() && memory.prediction_confidence >= profile.bait_prediction_threshold

/datum/frost_challenger_ai/proc/limb_bait()
	if(active_sustain || active_special || kick_pending || !can_bait() || world.time < owner.next_move || owner.has_status_effect(/datum/status_effect/debuff/clickcd))
		return FALSE

	var/zone = bait_prediction()
	if(!zone)
		return FALSE
	tactical_serial++
	last_bait_outcome = null
	var/previous = resource_action
	resource_action = "limb bait"
	combat_facing()
	owner.select_zone(zone)
	owner.swap_rmb_intent(/datum/rmb_intent/aimed)
	owner.try_special_attack(foe)
	resource_action = previous
	return last_bait_outcome == TRUE

/datum/frost_challenger_ai/proc/bait_result(mob/living/source, mob/living/baiter, offered_zone, success)
	SIGNAL_HANDLER
	var/datum/frost_challenger_threat/participant = threat_for(source == owner ? (baiter) : source)
	var/datum/frost_challenger_memory/history = participant?.history
	if(!history)
		return
	var/zone = check_zone(offered_zone)
	if(threat_for(source) && baiter == owner)
		last_bait_outcome = success
		foe_exposed = !!foe.has_status_effect(/datum/status_effect/debuff/exposed)
		history.known_baited_until = world.time + /datum/status_effect/debuff/baited::duration
		if(success)
			history.bait_successes++
			history.prediction_wins[zone]++
			combat_event("bait success", 7, tactical_serial)
			punish_until = world.time + 5 SECONDS
			owner.challenger_taunt_event("bait", tactical_serial)
		else
			history.bait_failures++
			history.prediction_losses[zone]++
			combat_event("bait failure", -7, tactical_serial)
			history.predicted_zone = null
	else if(source == owner && threat_for(baiter) && success)
		own_exposed = !!owner.has_status_effect(/datum/status_effect/debuff/exposed)
		history.countered(zone, profile.counter_memory)
		combat_event("enemy limb bait", -8, ++tactical_serial)
		cancel_mockery()
		next_zone_check = 0
	else
		return
	pending_action = null
	next_observation = 0
	next_zone_check = 0

/datum/frost_challenger_ai/proc/feint_result(mob/living/source, mob/living/feinter, success, guard_disrupted)
	SIGNAL_HANDLER
	var/datum/frost_challenger_threat/participant = threat_for(source == owner ? (feinter) : source)
	var/datum/frost_challenger_memory/history = participant?.history
	if(!history)
		return
	if(source == owner && threat_for(feinter))
		own_exposed = !!owner.has_status_effect(/datum/status_effect/debuff/exposed)
		history.note("feint")
		participant.react_at = 0
		reschedule_defense()
		if(success || guard_disrupted)
			combat_event("enemy feint", -6, ++tactical_serial)
	else if(threat_for(source) && feinter == owner)
		foe_exposed = !!foe.has_status_effect(/datum/status_effect/debuff/exposed)
		last_feint_outcome = success || guard_disrupted
		combat_event(last_feint_outcome ? "feint success" : "feint failure", last_feint_outcome ? 5 : -3, tactical_serial)
		if(last_feint_outcome)
			punish_until = world.time + 2 SECONDS
	else
		return
	next_observation = 0
	pending_action = null
	next_zone_check = 0

/datum/frost_challenger_ai/proc/kick_opportunity()
	if(!foe || !ishuman(foe) || !owner.Adjacent(foe) || observation.prone || owner.IsOffBalanced() || owner.stamina >= owner.max_stamina)
		return FALSE
	return observation.exhausted || observation.off_balance || observation.exposed || observation.vulnerable || wall_kick_from(get_turf(owner))

/datum/frost_challenger_ai/proc/kick()
	if(active_sustain || active_special || kick_pending || !capabilities["kicking"] || !kick_opportunity() || world.time < owner.next_move || owner.has_status_effect(/datum/status_effect/debuff/clickcd))
		return FALSE
	cancel_mockery()
	var/mob/living/T = foe
	kick_pending = TRUE
	kick_impact_checked = FALSE
	kick_generation = generation
	kick_target = T
	var/epoch = generation
	var/previous = resource_action
	resource_action = "kick"
	combat_facing()
	owner.select_zone(BODY_ZONE_CHEST)
	var/performed = owner.try_kick(T, kick_intent)
	if(QDELETED(src))
		return FALSE
	kick_pending = FALSE
	kick_target = null
	resource_action = previous
	if(epoch != generation || QDELETED(T))
		return FALSE
	if(performed && kick_impact_checked && !kick_was_down_at_impact && T.IsKnockdown())
		combat_event("kick knockdown", 8, ++tactical_serial)
		owner.challenger_taunt_event("kick knockdown", tactical_serial)
		if(!owner.IsDeadOrIncap())
			owner.linepoint(T)
		punish_until = world.time + 3 SECONDS
		observed_knockdown_until = world.time + 3 SECONDS
	next_observation = 0
	return performed

/datum/frost_challenger_ai/proc/validate_kick(datum/source, mob/living/T)
	SIGNAL_HANDLER
	if(kick_pending && (paused || kick_generation != generation || T != kick_target || !threat_for(T) || T.stat == DEAD || owner.stat == DEAD))
		return COMPONENT_ITEM_NO_ATTACK
	if(kick_pending)
		kick_impact_checked = TRUE
		kick_was_down_at_impact = !!T.IsKnockdown()

/datum/frost_challenger_ai/proc/select_weapon_intent()
	var/best = 0
	var/best_score = -INFINITY
	var/index = 0
	var/distance = get_dist(owner, foe)
	for(var/datum/intent/I as anything in owner.possible_a_intents)
		index++
		if(I.no_attack || I.tranged)
			continue
		var/score = 50 + I.damfactor * 5 - I.swingdelay * 2 - I.clickcd * 0.25
		if(distance > I.reach)
			score -= 150
		if(recovery_window() || observation.off_balance || observation.prone)
			score += I.damfactor * 15
		if(heavy_armor_target() && (I.blade_class == BCLASS_BLUNT || findtext(lowertext(I.name), "thrust")))
			score += 12
		if(observation.fatigue > 0.4)
			score -= I.releasedrain * 3 + I.swingdelay
		if(capabilities["adaptive"])
			for(var/old in intent_history)
				if(old == I.type)
					score -= 10 * profile.adaptation
		if(!prob(profile.decision_accuracy))
			score += rand(-30, 30)
		if(score > best_score)
			best_score = score
			best = index
	if(best)
		owner.rog_intent_change(best)
		selected_intent = owner.a_intent.type
		intent_history += selected_intent
		if(intent_history.len > 6)
			intent_history.Cut(1, 2)
	return best

/datum/frost_challenger_ai/proc/heavy_armor_target()
	if(!ishuman(foe))
		return FALSE
	var/mob/living/carbon/human/H = foe
	return H.wear_armor && H.wear_armor.armor_class >= ARMOR_CLASS_MEDIUM

/datum/frost_challenger_ai/proc/choose_grip()
	next_grip_change = world.time + 5 SECONDS
	var/obj/item/W = owner.get_active_held_item()
	if(W?.has_altgrip_modes() && W.knows_altgrip(owner) && !owner.is_swinging())
		W.altgrip(owner)
