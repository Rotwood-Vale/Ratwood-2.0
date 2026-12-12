/datum/frost_challenger_ai
	var/mob/living/carbon/human/species/human/northern/frost_challenger/owner
	var/mob/living/foe
	var/datum/frost_challenger_profile/profile
	var/datum/frost_challenger_observation/observation
	var/datum/special_intent/side_sweep/frost_challenger/active_special
	var/list/capabilities = list("movement" = TRUE, "offense" = TRUE, "defense" = TRUE, "special" = TRUE, "punish" = TRUE, "armor targeting" = TRUE, "taunt" = TRUE)
	var/list/scores = list()
	var/list/event_tokens = list()
	var/list/event_counts = list()
	var/confidence
	var/current_action = "disengage"
	var/pending_action
	var/action_ready_at = 0
	var/next_observation = 0
	var/next_zone_check = 0
	var/next_scan = 0
	var/next_path = 0
	var/next_step_at = 0
	var/next_taunt = 0
	var/next_defend = 0
	var/taunt_step = 0
	var/taunt_at = 0
	var/busy = FALSE
	var/paused = FALSE
	var/generation = 0
	var/attack_serial = 0
	var/attack_generation = -1
	var/attack_connected = FALSE
	var/swing_pending = FALSE
	var/mob/living/attack_target
	var/own_exhausted = FALSE
	var/own_exposed = FALSE
	var/foe_exhausted = FALSE
	var/foe_exposed = FALSE
	var/own_wound_count = 0
	var/received_attacks = 0
	var/defended_attacks = 0
	var/observed_exhaustion_until = 0
	var/in_encounter = FALSE
	var/disengage_at = 0
	var/list/opponent_memories = list()
	var/datum/frost_challenger_memory/memory
	var/list/watched_weapons = list()
	var/defense_timer
	var/defense_due = 0
	var/defense_prediction = "none"
	var/defense_serial = 0
	var/last_cadence_prediction = 0
	var/kick_pending = FALSE
	var/kick_generation = -1
	var/kick_impact_checked = FALSE
	var/kick_was_down_at_impact = FALSE
	var/mob/living/kick_target
	var/datum/intent/kick/kick_intent
	var/tactical_serial = 0
	var/last_bait_outcome
	var/last_feint_outcome
	var/punish_until = 0
	var/next_probe = 0
	var/pressure_until = 0
	var/recover_until = 0
	var/strafe_direction = 1
	var/turf/movement_tile
	var/movement_reason = "none"
	var/list/movement_scores = list()
	var/list/intent_history = list()
	var/list/playstyle_scores = list()
	var/selected_intent
	var/next_grip_change = 0
	var/resource_action = "native"
	var/list/fatigue_spent = list()
	var/fatigue_recovered = 0
	var/exhaustion_count = 0
	var/taunt_routine = "none"
	var/datum/weakref/taunt_weapon
	var/next_fidget = 0
	var/taunt_serial = 0
	var/movement_mode = "footwork"
	var/movement_direction = 0
	var/movement_facing = 0
	var/directional_delay = 0
	var/movement_delay = 0

/datum/frost_challenger_ai/New(mob/living/carbon/human/species/human/northern/frost_challenger/H, profile_type)
	owner = H
	observation = new
	kick_intent = new
	for(var/capability in list("adaptive", "kicking", "feinting", "limb baiting", "predictive defense", "advanced footwork", "fidgeting", "alternate grips", "weapon recovery", "healing", "repair", "potions"))
		capabilities[capability] = TRUE
	set_profile(profile_type)
	init_sustain()
	RegisterSignal(H, COMSIG_MOB_ITEM_ATTACK_POST_SWINGDELAY, PROC_REF(validate_swing))
	RegisterSignal(H, COMSIG_MOB_ITEM_BEING_ATTACKED, PROC_REF(incoming_swing))
	RegisterSignal(H, COMSIG_MOB_LIMB_BAIT_RESULT, PROC_REF(bait_result))
	RegisterSignal(H, COMSIG_MOB_FEINT_RESULT, PROC_REF(feint_result))
	RegisterSignal(H, COMSIG_MOB_KICK_PRE_IMPACT, PROC_REF(validate_kick))
	RegisterSignal(H, COMSIG_ITEM_DROPPED, PROC_REF(equipment_dropped))
	SSfrostchallenger.controllers |= src

/datum/frost_challenger_ai/Destroy()
	SSfrostchallenger.processing -= src
	SSfrostchallenger.currentrun -= src
	SSfrostchallenger.controllers -= src
	reset_combat()
	destroy_sustain()
	if(owner)
		owner.cancel_challenger_audio()
		UnregisterSignal(owner, list(COMSIG_MOB_ITEM_ATTACK_POST_SWINGDELAY, COMSIG_MOB_ITEM_BEING_ATTACKED, COMSIG_MOB_LIMB_BAIT_RESULT, COMSIG_MOB_FEINT_RESULT, COMSIG_MOB_KICK_PRE_IMPACT, COMSIG_ITEM_DROPPED))
	QDEL_NULL(kick_intent)
	QDEL_NULL(profile)
	QDEL_NULL(observation)
	designated_opponent = null
	tm_observer = null
	owner = null
	return ..()

/datum/frost_challenger_ai/proc/set_profile(profile_type)
	if(!ispath(profile_type, /datum/frost_challenger_profile))
		return FALSE
	reset_combat()
	QDEL_NULL(profile)
	profile = new profile_type
	confidence = profile.initial_confidence
	event_tokens.Cut()
	event_counts.Cut()
	return TRUE


/datum/frost_challenger_ai/proc/reset_combat(end_encounter = TRUE)
	encounter_resets++
	generation++
	commit_until = 0
	conversion_until = 0
	initial_target_until = 0
	escape_started = 0
	cancel_sustain("combat state changed")
	clear_heal_flash()
	if(repair_spell?.mob_charge_effect)
		owner.vis_contents -= repair_spell.mob_charge_effect
	cancel_reaction()
	cancel_mockery()
	clear_hostiles()
	for(var/obj/item/W as anything in watched_weapons)
		UnregisterSignal(W, list(COMSIG_ITEM_ATTACK_ZONE, COMSIG_QDELETING))
	watched_weapons.Cut()
	memory = null
	if(end_encounter)
		QDEL_LIST_ASSOC_VAL(opponent_memories)
		opponent_memories = list()
		intent_history.Cut()
	playstyle_scores.Cut()
	movement_scores.Cut()
	last_cadence_prediction = 0
	if(end_encounter)
		in_encounter = FALSE
	disengage_at = world.time + 3 SECONDS
	foe = null
	attack_target = null
	attack_generation = -1
	pending_action = null
	current_action = "disengage"
	taunt_step = 0
	next_observation = 0
	next_zone_check = 0
	next_path = 0
	next_defend = 0
	action_ready_at = 0
	punish_until = 0
	pressure_until = 0
	recover_until = 0
	movement_tile = null
	kick_target = null
	own_exhausted = FALSE
	own_exposed = FALSE
	foe_exhausted = FALSE
	foe_exposed = FALSE
	observed_exhaustion_until = 0
	observed_knockdown_until = 0
	if(active_special)
		active_special.cancel_cast()
		active_special = null
	if(owner)
		owner.cancel_challenger_audio()
		if(end_encounter)
			combat_mode(FALSE)
			owner.remove_status_effect(/datum/status_effect/buff/clash)
		owner.stop_attack()
		for(var/obj/item/rogueweapon/W in owner.held_items)
			if(istype(W.special, /datum/special_intent/side_sweep/frost_challenger))
				var/datum/special_intent/side_sweep/frost_challenger/S = W.special
				S.cancel_cast()
			else if(istype(W.special, /datum/special_intent))
				W.special.cancelled = TRUE
		owner.clear_path()
		owner.target = null
		owner.mode = NPC_AI_IDLE
		owner.set_tempfixeye(FALSE)
		owner.nodirchange = !!owner.fixedeye
		movement_mode = "footwork"

/datum/frost_challenger_ai/proc/set_target(mob/living/M, reason = "explicit offensive target")
	if(!can_engage(M))
		return
	if(M == foe)
		return
	var/continuing_encounter = in_encounter
	var/datum/frost_challenger_threat/R = track_hostile(M)
	if(!R)
		return
	foe = M
	memory = R.history
	target_changes++
	target_switch_reason = reason
	target_commitment = world.time + profile.target_commit_time


	pending_action = null
	next_observation = 0
	next_zone_check = 0
	foe_exhausted = FALSE
	foe_exposed = FALSE
	observed_exhaustion_until = R.exhausted_until
	in_encounter = TRUE
	owner.target = M
	owner.mode = NPC_AI_HUNT
	if(!continuing_encounter)
		confidence = profile.initial_confidence
		event_tokens.Cut()
		event_counts.Cut()
	own_wound_count = length(owner.get_wounds())
	watch_weapon(M.get_active_held_item())

/datum/frost_challenger_ai/proc/target_emote(datum/source, act)
	SIGNAL_HANDLER
	if(act == "fatigue")
		var/datum/frost_challenger_threat/R = threat_for(source)
		if(R && visible_hostile(source))
			R.exhausted_until = world.time + 3 SECONDS
		if(source != foe)
			return
		if(world.time >= observed_exhaustion_until)
			combat_event("opponent exhaustion", 6, world.time)
		observed_exhaustion_until = world.time + 3 SECONDS
		foe_exhausted = TRUE

/datum/frost_challenger_ai/proc/target_deleted(mob/living/source)
	SIGNAL_HANDLER
	if(designated_opponent && source.weak_reference == designated_opponent)
		designated_available = FALSE
	var/defeated = source.stat == DEAD && hostiles.len > 1
	untrack_hostile(source)
	select_group_target()
	if(defeated)
		group_defeats++
		combat_event("group opponent defeated", 6, ++tactical_serial)
		if(foe && group_safe(1 SECONDS) && prob(25))
			owner.linepoint(source)
			owner.challenger_taunt_event("group defeat", tactical_serial, "voluntary")

/datum/frost_challenger_ai/proc/validate_swing(datum/source)
	SIGNAL_HANDLER
	if(!swing_pending)
		return
	if(paused || attack_generation != generation || QDELETED(attack_target) || attack_target.stat == DEAD || !threat_for(attack_target) || owner.stat == DEAD)
		return COMPONENT_ITEM_NO_ATTACK

/datum/frost_challenger_ai/proc/incoming_swing(datum/source, mob/living/victim, mob/living/attacker, obj/item/weapon)
	SIGNAL_HANDLER
	if(paused || !can_engage(attacker))
		return
	received_attacks++

	last_incoming_pressure = world.time
	cancel_sustain("incoming swing")
	cancel_mockery()
	if(attacker != foe && owner.should_target(attacker))
		track_hostile(attacker)
	if(!foe && threat_for(attacker))
		set_target(attacker)
	watch_weapon(weapon)
	var/datum/frost_challenger_threat/R = threat_for(attacker)
	if(R && visible_hostile(attacker))
		R.history.attack_seen(attacker.used_intent)
		R.last_aggression = world.time
		predict_defense(attacker, weapon)

/datum/frost_challenger_ai/proc/weapon_effect(datum/source, mob/living/attacker)
	SIGNAL_HANDLER
	if(attacker == owner && source == attack_target && attack_generation == generation)
		attack_connected = TRUE


/datum/frost_challenger_ai/proc/combat_event(kind, amount, token, mob/living/opponent = foe)
	if(!foe || isnull(token) || event_tokens[kind] == token)
		return FALSE
	event_tokens[kind] = token
	event_counts[kind] = event_counts[kind] + 1
	confidence = clamp(confidence + amount * (amount >= 0 ? profile.confidence_gain : profile.confidence_loss), 0, 100)
	pressure_event(kind)
	var/datum/frost_challenger_threat/R = threat_for(opponent)
	var/datum/frost_challenger_memory/event_memory = R?.history
	switch(kind)
		if("successful attack", "parry", "perfect defend", "dodged special", "bait success", "feint success", "kick knockdown")
			event_memory?.note("wins")
		if("failed attack", "received damage", "enemy limb bait", "enemy feint", "bait failure", "feint failure")
			event_memory?.note("losses")
	return TRUE

/datum/frost_challenger_ai/proc/tick()
	var/mob/living/carbon/human/H = owner
	if(!configuration_ready || paused || QDELETED(H) || H.client && !H.ai_when_client)
		return
	if(H.stat == DEAD)
		reset_combat()
		SSfrostchallenger.processing -= src
		return
	if(world.time >= next_group_observation)
		refresh_hostiles()
		next_group_observation = world.time + max(2, profile.observation_interval)
	if(!foe)
		if(world.time < next_scan)
			return
		next_scan = world.time + 1 SECONDS
		select_group_target()
		if(!foe)
			if(world.time >= disengage_at)
				if(in_encounter)
					reset_combat()
			return
	if(H.IsDeadOrIncap())
		cancel_mockery()
		H.npc_stand()
		return
	if(!taunt_step && movement_mode == "footwork")
		H.face_atom(foe)
	if(world.time >= next_observation)
		observe()
		next_observation = world.time + profile.observation_interval
	if(!foe)
		return
	observe_equipment()
	if(active_sustain == "potion")
		advance_drinking()
		return
	if(active_sustain || active_special || kick_pending)
		return
	update_tactics()
	if(current_action != "recover" || observation.distance <= observation.opponent_reach + 1)
		combat_mode(TRUE)
	if(taunt_step)
		advance_taunt()
		return
	if(H.IsStandingStill() || H.is_swinging())
		return
	if(!pending_action)
		pending_action = choose_action()
		action_ready_at = world.time + (pending_action == current_action ? 0 : profile.reaction_delay)
	if(world.time < action_ready_at)
		return
	current_action = pending_action
	pending_action = null
	execute(current_action)



/datum/frost_challenger_ai/proc/observe()
	var/mob/living/carbon/human/H = owner
	var/mob/living/T = foe
	var/datum/frost_challenger_observation/O = observation
	if(!(T in view(14, H)))
		untrack_hostile(T)
		select_group_target()
		return
	O.distance = get_dist(H, T)
	O.fatigue = H.stamina / max(1, H.max_stamina)
	O.own_reach = own_reach()

	var/obj/item/W = T.get_active_held_item()
	O.opponent_reach = W && W.wlength >= WLENGTH_LONG ? 2 : 1
	if(W)
		for(var/datum/intent/I as anything in W.possible_item_intents)
			O.opponent_reach = max(O.opponent_reach, initial(I.reach))
	O.guarding = !!T.has_status_effect(/datum/status_effect/buff/clash)
	O.exposed = !!T.has_status_effect(/datum/status_effect/debuff/exposed)
	O.prone = !(T.mobility_flags & MOBILITY_STAND)
	O.off_balance = !!T.IsOffBalanced()
	O.vulnerable = !!T.has_status_effect(/datum/status_effect/debuff/vulnerable)
	O.winding_up = T.is_swinging()
	O.special_threat = O.winding_up && prob(profile.special_recognition)
	O.exhausted = world.time < observed_exhaustion_until
	O.opponent_fatigue = null
	O.opponent_intent = null
	O.opponent_zone = null
	O.opponent_recovery = null
	if(profile.privileged_information)
		O.opponent_fatigue = T.stamina / max(1, T.max_stamina)
		O.opponent_intent = T.a_intent?.type
		O.opponent_zone = T.zone_selected
		O.opponent_recovery = T.next_move
		O.opponent_reach = T.a_intent ? T.a_intent.reach : 1
		O.exhausted = T.stamina >= T.max_stamina
	O.nearby_opponents = 0
	for(var/mob/living/M in range(2, H))
		if(can_engage(M) && H.should_target(M))
			O.nearby_opponents++
	if(world.time >= next_zone_check)
		O.armor_integrity.Cut()
		O.selected_zone = select_zone()
		var/count = length(H.get_wounds())
		if(count > own_wound_count)
			combat_event("received wound", -6, world.time)
		own_wound_count = count
		next_zone_check = world.time + 1 SECONDS
	var/exhausted = H.stamina >= H.max_stamina
	var/exposed = !!H.has_status_effect(/datum/status_effect/debuff/exposed)
	if(exhausted && !own_exhausted)
		combat_event("own exhaustion", -12, world.time)
	if(exposed && !own_exposed)
		combat_event("own guard break", -10, world.time)
	if(O.exhausted && !foe_exhausted)
		combat_event("opponent exhaustion", 6, world.time)
	if(O.exposed && !foe_exposed)
		combat_event("opponent guard break", 6, world.time)
	own_exhausted = exhausted
	own_exposed = exposed
	foe_exhausted = O.exhausted
	foe_exposed = O.exposed
	observe_tactics()

/datum/frost_challenger_ai/proc/select_zone()
	if(!capabilities["armor targeting"] || !prob(profile.armor_targeting) || !ishuman(foe))
		return pick(BODY_ZONE_CHEST, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM)
	var/mob/living/carbon/human/T = foe
	var/best_score = INFINITY
	var/best_zone = BODY_ZONE_CHEST
	var/list/visible_armor = list(T.head, T.wear_mask, T.wear_neck, T.wear_armor, T.wear_shirt, T.wear_pants, T.gloves, T.shoes, T.wear_wrists, T.cloak)
	for(var/zone in list(BODY_ZONE_CHEST, BODY_ZONE_HEAD, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG))
		if(!T.get_bodypart(zone))
			continue
		var/coverage = 0
		for(var/obj/item/clothing/C as anything in visible_armor)
			if(!C || !zone2covered(zone, C.body_parts_covered_dynamic))
				continue

			if(profile.privileged_information)
				observation.armor_integrity[REF(C)] = C.obj_integrity
				coverage += C.obj_broken ? 0 : C.armor.getRating("slash") * C.obj_integrity / max(1, C.max_integrity)
			else
				coverage++
		coverage = zone_cost(zone, coverage)
		if(coverage < best_score)
			best_score = coverage
			best_zone = zone
	return best_zone

/datum/frost_challenger_ai/proc/choose_action()
	return choose_tactic()

/datum/frost_challenger_ai/proc/execute(action)
	if(!foe || owner.stat != CONSCIOUS || active_sustain || active_special || kick_pending)
		return
	if(action != "recover")
		combat_mode(TRUE)
	switch(action)
		if("approach")
			action_result(action, duel_step("approach"))
		if("reposition", "recover")
			if(action == "recover" && !escape_started)
				escape_started = world.time
				escape_distance = get_dist(owner, foe)
			action_result(action, duel_step(action))
		if("spacing")
			duel_step("neutral")
		if("defend")
			cadence_defense()
		if("feint")
			feint()
		if("limb bait")
			limb_bait()
		if("kick")
			kick()
		if("grip")
			choose_grip()
		if("recover weapon")
			recover_weapon()
		if("heal", "repair", "potion")
			action_result(action, sustain(action))
		if("disengage")
			if(!escape_started)
				escape_started = world.time
				escape_distance = get_dist(owner, foe)
			action_result(action, duel_step("recover"))
		if("unarmed")
			unarmed_attack()
		if("fidget")
			begin_mockery(FALSE, "fidget")
		if("offense", "punish", "special")
			attack(action)
		if("taunt")
			start_taunt()



/datum/frost_challenger_ai/proc/move(retreat)
	if(!can_step())
		return
	owner.toggle_rogmove_intent(MOVE_INTENT_WALK, TRUE)
	var/direction = get_dir(owner, foe)
	if(retreat)
		direction = turn(direction, 180)
	else if(!prob(profile.spacing_accuracy))
		direction = turn(direction, pick(-45, 45))
	var/turf/T = get_step(owner, direction)
	if(!T?.can_traverse_safely(owner) || !owner.check_dodge_turf(T))
		if(retreat)
			return
		if(world.time >= next_path)
			var/epoch = generation
			next_path = world.time + 1 SECONDS
			owner.clear_path()
			owner.start_pathing_to(foe)
			if(QDELETED(src) || epoch != generation)
				return
		T = LAZYACCESS(owner.myPath, 1)
		if(!T?.can_traverse_safely(owner) || !owner.check_dodge_turf(T))
			return
		direction = get_dir(owner, T)
	step_native(direction, retreat, retreat && observation.fatigue < 0.7)
	if(owner.loc == LAZYACCESS(owner.myPath, 1))
		owner.myPath.Cut(1, 2)


/datum/frost_challenger_ai/proc/attack(action)
	if(active_sustain || active_special || kick_pending || !capabilities["offense"] || world.time < owner.next_move || owner.has_status_effect(/datum/status_effect/debuff/clickcd) || owner.has_status_effect(/datum/status_effect/buff/clash))
		return
	var/obj/item/rogueweapon/W = owner.get_active_held_item()
	if(!istype(W))
		return
	if(action == "special" && !weapon_special_ready(W))
		return
	combat_facing()
	if(!W.wielded && !owner.get_inactive_held_item())
		W.attack_self(owner)
	if(foe.has_status_effect(/datum/status_effect/buff/clash) && (profile.privileged_information || prob(profile.decision_accuracy)))
		if(!feint())
			duel_step("neutral")
		return
	select_weapon_intent()
	owner.used_intent = owner.a_intent
	owner.select_zone(observation.selected_zone)
	if(get_dist(owner, foe) > (owner.used_intent ? owner.used_intent.reach : 1))
		combat_event("failed attack", -3, ++attack_serial)
		owner.changeNext_move(CLICK_CD_MELEE)
		return
	attack_serial++
	last_offensive_attempt = world.time
	offensive_attempts++
	attack_generation = generation
	attack_target = foe
	attack_connected = FALSE
	swing_pending = TRUE
	var/mob/living/T = foe
	var/datum/frost_challenger_memory/attack_memory = memory
	var/damage_before = damage_total(T)
	var/prone_before = !(T.mobility_flags & MOBILITY_STAND)
	var/critical_before = critical_wounds(T)
	var/epoch = generation
	var/previous_resource = resource_action
	resource_action = action
	if(action == "special")
		owner.swap_rmb_intent(/datum/rmb_intent/strong)
		owner.try_special_attack(T)
	else
		owner.swap_rmb_intent(/datum/rmb_intent/aimed)
		W.melee_attack_chain(owner, T)
	if(!QDELETED(src))
		swing_pending = FALSE
		resource_action = previous_resource
	if(QDELETED(src) || epoch != generation || QDELETED(T))
		return
	if(attack_connected && damage_total(T) > damage_before)
		attack_memory?.own_attack(owner.zone_selected, TRUE)
		combat_event("successful attack", 4, attack_serial, T)
		if(!prone_before && !(T.mobility_flags & MOBILITY_STAND))
			combat_event("knockdown", 5, attack_serial)
		if(critical_wounds(T) > critical_before)
			combat_event("critical wound", 8, attack_serial)
	else if(action != "special")
		attack_memory?.own_attack(owner.zone_selected, FALSE)
		combat_event("failed attack", -3, attack_serial, T)
	attack_target = null
	attack_generation = -1

/datum/frost_challenger_ai/proc/critical_wounds(mob/living/M)
	. = 0
	for(var/datum/wound/W as anything in M.get_wounds())
		if(W.critical)
			.++


/datum/frost_challenger_ai/proc/damage_total(mob/living/M)
	return M.getBruteLoss() + M.getFireLoss() + M.getToxLoss() + M.getOxyLoss() + M.getCloneLoss()

/datum/frost_challenger_ai/proc/start_taunt(forced = FALSE)
	return begin_mockery(forced, "mockery")

/datum/frost_challenger_ai/proc/advance_taunt()
	advance_mockery()
