/datum/frost_challenger_threat
	var/datum/weakref/actor
	var/datum/weakref/weapon
	var/datum/frost_challenger_memory/history
	var/turf/position
	var/facing = 0
	var/distance = 0
	var/reach = 1
	var/exhausted_until = 0
	var/prone = FALSE
	var/exposed = FALSE
	var/exhausted = FALSE
	var/winding = FALSE
	var/guarding = FALSE
	var/injury = 0
	var/armor = 0
	var/casting_until = 0
	var/drinking_until = 0
	var/support_until = 0
	var/damage_received = 0
	var/last_aggression = 0
	var/isolation = 0
	var/threat_score = 0
	var/target_score = 0
	var/datum/weakref/incoming_weapon
	var/impact = 0
	var/react_at = 0
	var/incoming_direction = 0
	var/predicted_reach = 1
	var/cadence_prediction = 0

/datum/frost_challenger_threat/Destroy()
	actor = null
	weapon = null
	incoming_weapon = null
	history = null
	position = null
	return ..()

/datum/frost_challenger_ai
	var/list/hostiles = list()
	var/datum/weakref/defensive_focus
	var/target_commitment = 0
	var/target_switch_reason = "none"
	var/target_changes = 0
	var/encounter_resets = 0
	var/next_group_scan = 0
	var/next_group_observation = 0
	var/group_sample = 0
	var/surrounded_time = 0
	var/surrounded = FALSE
	var/group_risk = 0
	var/group_sustain_reason = "no additional threats"
	var/list/candidate_risks = list()
	var/sweep_targets = 0
	var/group_defeats = 0
	var/isolation_opportunities = 0
	var/last_group_event = 0
	var/last_defender
	var/last_defense_time = 0
	var/group_damage_received = 0
	var/failed_group_steps = 0
	var/group_observations = 0
	var/group_observation_cost = 0
	var/last_damage_direction = 0
	var/last_group_damage = 0

/datum/frost_challenger_ai/proc/threat_for(mob/living/M) as /datum/frost_challenger_threat
	return M ? hostiles[REF(M)] : null

/datum/frost_challenger_ai/proc/track_hostile(mob/living/M, known_visible = FALSE)
	if(!can_engage(M))
		return null
	if(QDELETED(M) || M == owner || M.stat == DEAD || M.z != owner.z || get_dist(owner, M) > 14)
		return null
	var/datum/frost_challenger_threat/R = threat_for(M)
	if(R)
		return R
	if(!known_visible && !(M in view(14, owner)))
		return null
	if(hostiles.len >= 12)
		return null
	R = new
	R.actor = WEAKREF(M)
	R.history = memory_for(M)
	hostiles[REF(M)] = R
	RegisterSignal(M, COMSIG_QDELETING, PROC_REF(target_deleted))
	RegisterSignal(M, COMSIG_LIVING_DEATH, PROC_REF(target_deleted))
	RegisterSignal(M, COMSIG_MOB_LOGOUT, PROC_REF(participant_disconnected))
	RegisterSignal(M, COMSIG_ITEM_ATTACK_EFFECT, PROC_REF(weapon_effect))
	RegisterSignal(M, COMSIG_MOB_EMOTED, PROC_REF(target_emote))
	RegisterSignal(M, COMSIG_MOB_LIMB_BAIT_RESULT, PROC_REF(bait_result))
	RegisterSignal(M, COMSIG_MOB_FEINT_RESULT, PROC_REF(feint_result))
	RegisterSignal(M, COMSIG_MOB_ITEM_ATTACK, PROC_REF(opponent_swing))
	RegisterSignal(M, COMSIG_MOB_ITEM_ATTACK_POST_SWINGDELAY, PROC_REF(cheater_pre_impact))
	RegisterSignal(M, COMSIG_MOB_CAST_SPELL, PROC_REF(observed_spell))
	RegisterSignal(M, COMSIG_MOB_VISIBLE_DRINK, PROC_REF(observed_drink))
	sample_hostile(R, M)
	return R

/datum/frost_challenger_ai/proc/untrack_hostile(mob/living/M, key)
	if(!key)
		key = REF(M)
	var/datum/frost_challenger_threat/R = hostiles[key]
	if(!R)
		return
	if(M)
		UnregisterSignal(M, list(COMSIG_QDELETING, COMSIG_LIVING_DEATH, COMSIG_MOB_LOGOUT, COMSIG_ITEM_ATTACK_EFFECT, COMSIG_MOB_EMOTED, COMSIG_MOB_LIMB_BAIT_RESULT, COMSIG_MOB_FEINT_RESULT, COMSIG_MOB_ITEM_ATTACK, COMSIG_MOB_ITEM_ATTACK_POST_SWINGDELAY, COMSIG_MOB_CAST_SPELL, COMSIG_MOB_VISIBLE_DRINK))
	if(M && attack_target == M)
		owner.stop_attack()
		attack_target = null
		attack_generation = -1
	if(M && kick_target == M)
		kick_generation = -1
		kick_target = null
	if(M && active_special?.cast_target && M.weak_reference == active_special.cast_target)
		active_special.cancel_cast()
	if(M && defensive_focus?.resolve() == M)
		defensive_focus = null
	if(M && foe == M)
		foe = null
		memory = null
		owner.target = null
		pending_action = null
		owner.mode = NPC_AI_IDLE
		disengage_at = world.time + 3 SECONDS
	hostiles -= key

	var/datum/frost_challenger_memory/old = opponent_memories[key]
	opponent_memories -= key
	qdel(R)
	qdel(old)
	prune_watched_weapons()
	reschedule_defense()

/datum/frost_challenger_ai/proc/clear_hostiles()
	for(var/key in hostiles.Copy())
		var/datum/frost_challenger_threat/R = hostiles[key]
		untrack_hostile(R.actor?.resolve(), key)
	defensive_focus = null
	group_sample = 0
	surrounded = FALSE
	group_risk = 0
	target_commitment = 0
	candidate_risks.Cut()
	last_defender = null

/datum/frost_challenger_ai/proc/visible_hostile(mob/living/M)
	return !QDELETED(M) && M.stat != DEAD && M.z == owner.z && get_dist(owner, M) <= 14 && (M in view(14, owner))

/datum/frost_challenger_ai/proc/participant_disconnected(mob/living/source)
	SIGNAL_HANDLER
	if(designated_opponent && source.weak_reference == designated_opponent)
		designated_available = FALSE
	untrack_hostile(source)
	select_group_target()

/datum/frost_challenger_ai/proc/visible_reach(mob/living/M, obj/item/W)
	if(profile.privileged_information)
		return M.a_intent ? M.a_intent.reach : 1
	. = W && W.wlength >= WLENGTH_LONG ? 2 : 1
	if(W)
		for(var/datum/intent/I as anything in W.possible_item_intents)
			. = max(., initial(I.reach))

/datum/frost_challenger_ai/proc/sample_hostile(datum/frost_challenger_threat/R, mob/living/M)
	var/obj/item/W = M.get_active_held_item()
	R.position = get_turf(M)
	R.facing = M.dir
	R.distance = get_dist(owner, M)
	R.reach = visible_reach(M, W)
	R.weapon = W ? WEAKREF(W) : null
	R.winding = M.is_swinging()
	R.prone = !(M.mobility_flags & MOBILITY_STAND)
	R.guarding = !!M.has_status_effect(/datum/status_effect/buff/clash)
	R.exposed = !!M.has_status_effect(/datum/status_effect/debuff/exposed) || !!M.IsOffBalanced()
	R.exhausted = profile.privileged_information ? M.stamina >= M.max_stamina : world.time < R.exhausted_until

	var/bleeding = M.get_bleed_rate()
	R.injury = profile.privileged_information ? min(40, damage_total(M) / max(1, M.maxHealth) * 40) : bleeding > 5 ? 20 : bleeding > 1 ? 10 : bleeding > 0 ? 5 : 0
	R.armor = 0
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		for(var/obj/item/clothing/C as anything in list(H.head, H.wear_armor, H.wear_shirt, H.wear_pants))
			if(C && !C.obj_broken)
				R.armor += profile.privileged_information ? C.obj_integrity / max(1, C.max_integrity) * 3 : 3
	for(var/obj/effect/spell_rune/rune in M.vis_contents)
		R.casting_until = world.time + 5
		if(rune.icon_state == "lesserheal")
			R.support_until = world.time + 20 SECONDS
	if(M != foe)
		var/datum/frost_challenger_memory/P = R.history
		if(P.last_opponent_turf && P.last_opponent_turf != R.position)
			P.note(R.distance < get_dist(owner, P.last_opponent_turf) ? "forward" : "retreat", 0.5)
		if(R.guarding && !P.last_guard)
			P.note("guard")
		P.last_guard = R.guarding
		P.last_opponent_turf = R.position
		P.last_seen = world.time
	watch_weapon(W)

/datum/frost_challenger_ai/proc/refresh_hostiles(scan = TRUE)
	var/cost = TICK_USAGE_REAL

	if(combat_mode == FROST_CHALLENGER_GROUP && scan && world.time >= next_group_scan)
		next_group_scan = world.time + 1 SECONDS
		for(var/mob/living/M in view(7, owner))
			if(!istype(M, /mob/living/carbon/human/species/human/northern/frost_challenger) && owner.should_target(M))
				track_hostile(M, TRUE)
	var/list/visible = view(14, owner)
	for(var/key in hostiles.Copy())
		var/datum/frost_challenger_threat/R = hostiles[key]
		var/mob/living/M = R.actor?.resolve()
		if(!can_engage(M) || M.z != owner.z || get_dist(owner, M) > 14 || !(M in visible))
			if(M && M == designated_opponent?.resolve())
				designated_available = FALSE
			untrack_hostile(M, key)
		else
			sample_hostile(R, M)
	if(hostiles.len > 1)
		assess_group()
	else
		surrounded = FALSE
		group_risk = 0
	prune_watched_weapons()
	group_observations++
	group_observation_cost += max(0, TICK_USAGE_REAL - cost)
	select_group_target()

/datum/frost_challenger_ai/proc/select_group_target()
	if(combat_mode == FROST_CHALLENGER_DUEL)
		return
	if(foe && world.time < initial_target_until)
		return
	if(!hostiles.len)
		return
	var/mob/living/best = foe
	var/best_score = -INFINITY
	var/current_score = -INFINITY
	for(var/key in hostiles)
		var/datum/frost_challenger_threat/R = hostiles[key]
		var/mob/living/M = R.actor?.resolve()
		if(!M)
			continue
		R.isolation = 7
		var/screen = 0
		for(var/other in hostiles)
			var/datum/frost_challenger_threat/A = hostiles[other]
			if(A == R)
				continue
			R.isolation = min(R.isolation, get_dist(R.position, A.position))
			if(!A.prone && get_dist(owner, A.position) < R.distance && get_dist(A.position, R.position) < R.distance)
				screen++
		R.threat_score = max(0, 30 - R.distance * 5) + (R.winding ? 20 : 0) + min(12, R.damage_received) + (world.time < R.last_aggression + 3 SECONDS ? 8 : 0)
		R.target_score = 65 - R.distance * 9 + R.injury + (R.exhausted ? 28 : 0) + (R.exposed ? 22 : 0) + (R.prone ? 18 : 0) - R.armor - screen * 18
		if(world.time < R.last_aggression + 5 SECONDS)
			R.target_score += 4 + min(6, R.damage_received)
		R.target_score += min(12, R.isolation * 2) + min(8, R.history.behavior["forward"]) + min(8, R.history.behavior["retreat"])
		if(world.time < R.support_until)
			R.target_score += 18 + min(18, R.history.behavior["support"] * 6)
		if(world.time < R.casting_until || world.time < R.drinking_until)
			R.target_score += 15
		if(R.reach > own_reach() && R.distance > own_reach())
			R.target_score -= 5
		if(M == foe)
			current_score = R.target_score
		if(R.target_score > best_score)
			best_score = R.target_score
			best = M
	if(best == foe || !best)
		return
	if(foe && (swing_pending || active_special || kick_pending || active_sustain || owner.is_swinging()))
		return
	var/margin = world.time < target_commitment || world.time < commit_until ? 30 : 14
	if(foe && best_score < current_score + margin)
		return
	if(foe && !prob(profile.group_accuracy))
		return
	set_target(best, foe ? "accessible opportunity exceeds commitment margin" : "available encounter participant")
	var/datum/frost_challenger_threat/R = threat_for(best)
	if(hostiles.len > 1 && R.isolation >= 3 && (R.injury || R.exposed || R.exhausted))
		isolation_opportunities++
		combat_event("group isolation", 3, ++tactical_serial)

/datum/frost_challenger_ai/proc/observed_spell(mob/living/source, datum/spell, atom/cast_on)
	SIGNAL_HANDLER
	var/datum/frost_challenger_threat/R = threat_for(source)
	if(!R || !visible_hostile(source))
		return
	R.casting_until = world.time + 1 SECONDS

	if(isliving(cast_on) && cast_on != source && threat_for(cast_on))
		R.history.note("support")
		R.support_until = world.time + 20 SECONDS

/datum/frost_challenger_ai/proc/observed_drink(mob/living/source, mob/recipient, obj/item/bottle)
	SIGNAL_HANDLER
	var/datum/frost_challenger_threat/R = threat_for(source)
	if(R && visible_hostile(source))
		R.drinking_until = world.time + 1 SECONDS
		if(recipient != source && threat_for(recipient))
			R.history.note("support")
			R.support_until = world.time + 20 SECONDS

/datum/frost_challenger_ai/proc/group_defense_success(mob/living/M)
	if(hostiles.len > 1 && last_defender && last_defender != REF(M) && world.time - last_defense_time < 3 SECONDS)
		combat_event("group successive defense", 3, ++tactical_serial)
	last_defender = REF(M)
	last_defense_time = world.time

/datum/frost_challenger_ai/proc/note_incoming_damage(mob/living/M, amount)
	var/datum/frost_challenger_threat/R = threat_for(M)
	if(R)
		R.damage_received += amount
		R.last_aggression = world.time
		var/direction = get_dir(owner, M)
		if(hostiles.len > 1 && last_damage_direction && direction != last_damage_direction && world.time < last_group_damage + 3 SECONDS && world.time >= last_group_event + 5 SECONDS)
			combat_event("group crossfire", -3, ++tactical_serial)
			last_group_event = world.time
		last_damage_direction = direction
		last_group_damage = world.time
	group_damage_received += amount

/datum/frost_challenger_ai/proc/prune_watched_weapons()
	for(var/obj/item/W as anything in watched_weapons.Copy())
		var/needed = FALSE
		for(var/key in hostiles)
			var/datum/frost_challenger_threat/R = hostiles[key]
			if(R.weapon?.resolve() == W || R.incoming_weapon?.resolve() == W)
				needed = TRUE
				break
		if(!needed)
			UnregisterSignal(W, list(COMSIG_ITEM_ATTACK_ZONE, COMSIG_QDELETING))
			watched_weapons -= W

/datum/frost_challenger_ai/proc/observed_weapon_deleted(obj/item/source)
	SIGNAL_HANDLER
	UnregisterSignal(source, list(COMSIG_ITEM_ATTACK_ZONE, COMSIG_QDELETING))
	watched_weapons -= source
	reschedule_defense()
