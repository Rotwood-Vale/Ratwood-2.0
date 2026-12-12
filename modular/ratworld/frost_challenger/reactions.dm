/datum/frost_challenger_ai/proc/cancel_reaction()
	if(defense_timer)
		deltimer(defense_timer)
		defense_timer = null
	defense_due = 0
	defense_serial++
	defensive_focus = null
	for(var/key in hostiles)
		var/datum/frost_challenger_threat/R = hostiles[key]
		R.react_at = 0
		R.impact = 0
		R.incoming_weapon = null



/datum/frost_challenger_ai/proc/predict_defense(mob/living/attacker, obj/item/W)
	var/datum/frost_challenger_threat/R = threat_for(attacker)
	if(!capabilities["defense"] || !capabilities["predictive defense"] || paused || !R || !visible_hostile(attacker))
		return
	R.react_at = 0
	R.impact = 0
	var/datum/intent/I = attacker.used_intent
	if(!I?.swingdelay || !I.swingdelay_type)
		defense_prediction = "instant attack: future cadence only"
		reschedule_defense()
		return
	var/delay = max(profile.reaction_delay, I.swingdelay - profile.defense_lead)
	if(delay >= I.swingdelay)
		defense_prediction = "windup too short for this profile"
		reschedule_defense()
		return
	if(!prob(profile.defensive_timing))
		defense_prediction = "missed committed-windup prediction"
		reschedule_defense()
		return
	R.react_at = world.time + delay
	R.impact = world.time + I.swingdelay
	R.predicted_reach = I.reach
	R.incoming_direction = get_dir(owner, attacker)
	R.incoming_weapon = WEAKREF(W)
	defense_prediction = "[attacker] [I.name]: impact [R.impact], guard [R.react_at]"
	reschedule_defense()



/datum/frost_challenger_ai/proc/reschedule_defense()
	if(defense_timer)
		deltimer(defense_timer)
		defense_timer = null
	defense_serial++
	defense_due = 0
	defensive_focus = null
	var/datum/frost_challenger_threat/best
	for(var/key in hostiles)
		var/datum/frost_challenger_threat/R = hostiles[key]
		var/mob/living/M = R.actor?.resolve()
		if(!M || !R.react_at || !R.incoming_weapon?.resolve() || world.time > R.impact + 2 || M.stat == DEAD || M.get_active_held_item() != R.incoming_weapon?.resolve())
			R.react_at = 0
			R.incoming_weapon = null
			continue
		if(!best || R.impact < best.impact)
			best = R
	if(!best || paused)
		return
	defensive_focus = best.actor
	defense_due = best.react_at
	defense_timer = addtimer(CALLBACK(src, PROC_REF(defend_committed), generation, defense_serial), max(world.tick_lag, defense_due - world.time), TIMER_STOPPABLE)

/datum/frost_challenger_ai/proc/defend_committed(epoch, serial)
	defense_timer = null
	if(epoch != generation || serial != defense_serial)
		return FALSE
	var/mob/living/M = defensive_focus?.resolve()
	var/datum/frost_challenger_threat/R = threat_for(M)
	var/valid = R && visible_hostile(M) && M.is_swinging() && M.get_active_held_item() == R.incoming_weapon?.resolve() && get_dist(owner, M) <= R.predicted_reach + 1
	if(R)
		R.react_at = 0
	var/raised = valid && !paused && capabilities["predictive defense"] && raise_native_guard(M)
	reschedule_defense()
	return raised

/datum/frost_challenger_ai/proc/raise_native_guard(mob/living/against = foe)
	if(!capabilities["defense"] || world.time < next_defend || owner.IsDeadOrIncap() || owner.stamina >= owner.max_stamina || !against || !visible_hostile(against) || get_dist(owner, against) > visible_reach(against, against.get_active_held_item()) + 1)
		return FALSE
	cancel_mockery()
	cancel_sustain("defending")
	combat_mode(TRUE)
	combat_facing(against)
	owner.swap_rmb_intent(/datum/rmb_intent/riposte)
	var/previous = resource_action
	resource_action = "defend"
	owner.try_special_attack(against)
	resource_action = previous
	var/raised = !!owner.has_status_effect(/datum/status_effect/buff/clash)
	next_defend = world.time + 3
	return raised


/datum/frost_challenger_ai/proc/cadence_defense()
	if(hostiles.len > 1)
		return group_cadence_defense()
	if(!memory || !foe || !capabilities["defense"] || !capabilities["predictive defense"] || profile.privileged_information || memory.behavior["attacks"] < 1.8 || get_dist(owner, foe) > observation.opponent_reach || foe.is_swinging())
		return FALSE
	var/expected = memory.last_attack + memory.attack_interval
	if(expected == last_cadence_prediction || world.time < expected - profile.defense_lead || world.time > expected + 2)
		return FALSE
	last_cadence_prediction = expected
	var/feint_penalty = capabilities["adaptive"] ? min(60, memory.behavior["feint"] * 20 * profile.adaptation) : 0
	if(!prob(profile.defensive_timing - feint_penalty))
		return FALSE
	defense_prediction = "future cadence: next attack near [round(expected, 0.1)]"
	return raise_native_guard()



/datum/frost_challenger_ai/proc/cheater_pre_impact(datum/source, mob/living/victim, mob/living/attacker, obj/item/W)
	SIGNAL_HANDLER
	if(!profile.privileged_information || victim != owner || !threat_for(attacker) || paused || !capabilities["predictive defense"] || !capabilities["defense"] || owner.IsDeadOrIncap())
		return
	if(!raise_native_guard(attacker))
		return
	var/obj/item/defender_weapon = owner.get_active_held_item()
	owner.process_clash(attacker, defender_weapon, W)
	defense_prediction = "Cheater: native guard resolved immediately before impact"
	return COMPONENT_ITEM_NO_ATTACK
