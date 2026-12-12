/client/proc/frost_challenger_lab()
	set name = "Frost Challenger Lab"
	set category = "Debug"
	if(!check_rights(R_DEBUG))
		return
	var/action = input(src, "Trialmaster combat controls.", "Frost Challenger") as null|anything in list("Spawn", "Inspect", "Combat mode", "Designated opponent", "Refresh threats", "Track participant", "Forget participant", "Profile", "Confidence", "Capabilities", "Force taunt", "Force fidget", "Force feint", "Force limb bait", "Force kick", "Recover weapon", "Cast Heal", "Cast Repair", "Drink potion", "Target", "Pause", "Resume", "Reset", "Despawn", "Emergency pause all", "Remove all")
	if(!action || !check_rights(R_DEBUG))
		return
	if(action == "Emergency pause all")
		var/count = SSfrostchallenger.pause_all()
		frost_challenger_log("paused all ([count])")
		return
	if(action == "Remove all")
		if(alert(src, "Remove every Frost Challenger, including paused ones? This deletes the NPCs and cancels their combat work.", "Frost Challenger", "Remove all", "Cancel") != "Remove all" || !check_rights(R_DEBUG))
			return
		var/count = SSfrostchallenger.despawn_all()
		frost_challenger_log("removed all ([count])")
		return
	if(action == "Spawn")
		var/list/variants = list("Noob" = /datum/frost_challenger_profile/noob, "Regular" = /datum/frost_challenger_profile, "Cheater" = /datum/frost_challenger_profile/cheater)
		var/variant = input(src, "Variant", "Frost Challenger") as null|anything in variants
		if(!variant || !check_rights(R_DEBUG))
			return
		var/mode = input(src, "Combat mode", "Frost Challenger") as null|anything in list(FROST_CHALLENGER_DUEL, FROST_CHALLENGER_GROUP)
		if(!mode || !check_rights(R_DEBUG))
			return
		var/datum/weakref/opponent = frost_challenger_choose_player(get_turf(mob))
		if(!opponent || !check_rights(R_DEBUG))
			return
		var/state = input(src, "Initial state", "Frost Challenger") as null|anything in list("Active", "Paused")
		if(!state || !check_rights(R_DEBUG) || !mob)
			return
		var/datum/frost_challenger_setup/setup = new
		setup.profile_type = variants[variant]
		setup.combat_mode = mode
		setup.opponent = opponent
		setup.observer = WEAKREF(mob)
		setup.paused = state == "Paused"
		setup.complete = TRUE
		var/mob/living/carbon/human/species/human/northern/frost_challenger/H = setup.spawn_at(get_step(mob, mob.dir))
		qdel(setup)
		if(H)
			frost_challenger_log("spawned [variant], [mode], [state], opponent [key_name(H.challenger_ai.designated_opponent?.resolve())]", H)
		else
			to_chat(src, span_warning("Spawn cancelled: choose a living, connected player visible within fourteen tiles of an open spawn turf."))
		return
	var/list/nearby = list()
	for(var/mob/living/carbon/human/species/human/northern/frost_challenger/H in range(14, mob))
		nearby["[H.name] ([H.x],[H.y],[H.z]) [REF(H)]"] = H
	var/selection = input(src, "Select Challenger", "Frost Challenger") as null|anything in nearby
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = nearby[selection]
	if(QDELETED(H) || !check_rights(R_DEBUG))
		return
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	if(AI.paused && (findtext(action, "Force ") == 1 || (action in list("Recover weapon", "Cast Heal", "Cast Repair", "Drink potion"))))
		to_chat(src, span_warning("Resume the Challenger before requesting combat actions."))
		return
	switch(action)
		if("Inspect")
			to_chat(src, "Combat mode: [AI.combat_mode]; designated opponent: [AI.designated_opponent?.resolve()]; available: [AI.designated_available]; configured: [AI.configuration_ready].")
			to_chat(src, AI.group_debug())
			to_chat(src, "Commit until [AI.commit_until]; last attempt [world.time - AI.last_offensive_attempt] ds ago; attempts/min [round(AI.offensive_attempts * 600 / max(1, world.time - AI.pressure_started), 0.1)], hits/min [round(AI.confirmed_attacks * 600 / max(1, world.time - AI.pressure_started), 0.1)]; dead zone [AI.dead_zone_time] ds; conversions [AI.defense_conversions]; facing changes [AI.facing_changes]; unlocked decisions [AI.unlocked_decisions]; failures [html_encode(json_encode(AI.action_failures))]; abandoned escapes [AI.abandoned_sustain]")
			to_chat(src, span_notice("[H]: [AI.profile.name]; confidence [AI.confidence]; target [AI.foe]; action [AI.current_action]; pending [AI.pending_action] at [AI.action_ready_at]; zone [H.zone_selected]."))
			to_chat(src, span_notice("Fatigue [H.stamina]/[H.max_stamina] (higher = more tired); energy [H.energy]/[H.max_energy]; next attack [H.next_move]; next step [AI.next_step_at]; guard retry [AI.next_defend]; special cooldown [!!H.has_status_effect(/datum/status_effect/debuff/specialcd)]; parry [H.last_parry + H.parrydelay]; dodge [H.last_dodge + H.dodgetime]; taunt [AI.next_taunt]; paused [AI.paused]."))
			to_chat(src, "Scores: [html_encode(json_encode(AI.scores))]<br>Events: [html_encode(json_encode(AI.event_counts))]<br>Capabilities: [html_encode(json_encode(AI.capabilities))]")
			to_chat(src, "Preferred distance: [AI.observation.preferred_distance]; movement [AI.movement_tile]: [AI.movement_reason]<br>Tiles: [html_encode(json_encode(AI.movement_scores))]<br>Defense: [AI.defense_prediction]; due [AI.defense_due]; feint available [AI.can_feint()]; kick opportunity [AI.kick_opportunity()]; last feint [AI.last_feint_outcome]; selected intent [AI.selected_intent]")
			to_chat(src, "Movement [AI.movement_mode]: direction [AI.movement_direction], facing at step [AI.movement_facing], current facing [H.dir], directional delay [AI.directional_delay] ds, total [AI.movement_delay] ds; sprint [H.m_intent == MOVE_INTENT_RUN]<br>Weapon [AI.equipped_weapon?.resolve()]: [AI.recovery_state], last seen [AI.last_weapon_turf], recovery ready [AI.weapon_recover_at]")
			to_chat(src, "Native successful-guard fatigue relief: [AI.defense_fatigue_relief]; Adrenaline Rush [!!H.has_status_effect(/datum/status_effect/buff/adrenaline_rush)]")
			to_chat(src, "Sustain: [AI.sustain_reason]; active [AI.active_sustain]; [AI.cast_state]; Heal ready [AI.next_heal], native [AI.heal_spell.charge_counter]/[AI.heal_spell.recharge_time], devotion [H.devotion?.devotion]/[H.devotion?.max_devotion]; Repair ready [AI.next_repair], native [AI.repair_spell.next_use_time]; target [AI.repair_target] integrity [AI.repair_target?.obj_integrity]/[AI.repair_target?.max_integrity]; last pressure [AI.last_incoming_pressure], approach [AI.last_approach]<br>Potions remaining [AI.remaining_potions()]/2; completed heals [AI.heals_completed], repairs [AI.repairs_completed], native gulps [AI.gulps_completed]")
			to_chat(src, "Taunt ready: combat [H.next_combat_taunt] ([AI.profile.combat_taunt_cooldown] ds), voluntary [H.next_voluntary_taunt] ([AI.profile.voluntary_taunt_cooldown] ds), mockery [H.next_mockery] ([AI.profile.mockery_cooldown] ds); voice busy until [H.voice_busy_until]; native voice events [html_encode(json_encode(H.native_voice_events))]<br>Fatigue peak [round(AI.fatigue_peak * 100)]%; regen [AI.regen_events]/[AI.regen_checks] checks, last interval [AI.last_regen_interval] ds; native resets [AI.stamina_resets], fatigue emotes [AI.fatigue_emotes]; energy spent [AI.energy_spent], recovered [AI.energy_recovered]; infinite-stamina sources [html_encode(json_encode(H.status_traits?[TRAIT_INFINITE_STAMINA]))]")
			to_chat(src, "Fatigue spent: [html_encode(json_encode(AI.fatigue_spent))]; recovered [AI.fatigue_recovered]; exhaustion events [AI.exhaustion_count]<br>Stamina traits: infinite [HAS_TRAIT(H, TRAIT_INFINITE_STAMINA)], frozen [HAS_TRAIT(H, TRAIT_FROZEN_STAMINA)], fortitude [HAS_TRAIT(H, TRAIT_FORTITUDE)], battle-ready [HAS_TRAIT(H, TRAIT_BREADY)]<br>Routine [AI.taunt_routine], step [AI.taunt_step]; audio events [html_encode(json_encode(H.taunt_audio_events))], plays [H.taunt_audio_plays], queued [H.pending_taunt_audio]")
			if(AI.memory)
				var/datum/frost_challenger_memory/M = AI.memory
				to_chat(src, "Observed committed intents: [html_encode(json_encode(M.intent_history))]; estimated recovery until [M.known_recovery_until]")
				to_chat(src, "Assessment: [html_encode(json_encode(AI.playstyle_scores))]<br>Recent tendencies (decaying): [html_encode(json_encode(M.behavior))]<br>Enemy limbs: [html_encode(json_encode(M.zone_history))]; own zones: [html_encode(json_encode(M.own_zone_history))]<br>Zone wins [html_encode(json_encode(M.zone_success))]; failures [html_encode(json_encode(M.zone_failure))]; counter penalties [html_encode(json_encode(M.countered_zones))]; until [html_encode(json_encode(M.counter_until))]<br>Bait prediction [M.predicted_zone], confidence [round(M.prediction_confidence * 100)]%; wins [M.bait_successes], failures [M.bait_failures], enemy wins [M.enemy_bait_successes]; protection known until [M.known_baited_until]; last outcome [AI.last_bait_outcome]")
		if("Profile")
			var/list/profiles = list("Noob" = /datum/frost_challenger_profile/noob, "Regular" = /datum/frost_challenger_profile, "Cheater" = /datum/frost_challenger_profile/cheater)
			var/choice = input(src, "New profile (resets combat and confidence, preserves physical state)", "Frost Challenger") as null|anything in profiles
			if(!choice || QDELETED(H) || !check_rights(R_DEBUG))
				return
			if(choice && !QDELETED(H) && check_rights(R_DEBUG))
				AI.set_profile(profiles[choice])
				H.name = "Frost Challenger - [AI.profile.name]"
		if("Confidence")
			var/value = input(src, "Confidence 0-100", "Frost Challenger", AI.confidence) as num|null
			if(isnull(value) || QDELETED(H) || !check_rights(R_DEBUG))
				return
			if(!isnull(value) && !QDELETED(H) && check_rights(R_DEBUG))
				AI.confidence = clamp(value, 0, 100)
		if("Capabilities")
			var/capability = input(src, "Toggle capability", "Frost Challenger") as null|anything in AI.capabilities
			if(!capability || QDELETED(H) || !check_rights(R_DEBUG))
				return
			if(capability && !QDELETED(H) && check_rights(R_DEBUG))
				AI.capabilities[capability] = !AI.capabilities[capability]
				AI.pending_action = null
				if(capability == "taunt" || capability == "fidgeting")
					AI.cancel_mockery()
				if(capability == "defense" || capability == "predictive defense")
					AI.cancel_reaction()
				if(capability in list("healing", "repair", "potions", "weapon recovery"))
					AI.cancel_sustain("capability changed")
		if("Refresh threats")
			AI.refresh_hostiles()
			to_chat(src, AI.group_debug())
		if("Forget participant")
			var/list/participants = list()
			for(var/key in AI.hostiles)
				var/datum/frost_challenger_threat/R = AI.hostiles[key]
				var/mob/living/M = R.actor.resolve()
				if(M)
					participants += M
			var/mob/living/choice = input(src, "Forget participant (normal acquisition may find them again)", "Frost Challenger") as null|anything in participants
			if(!choice || QDELETED(H) || !check_rights(R_DEBUG))
				return
			if(choice && !QDELETED(H) && check_rights(R_DEBUG))
				AI.untrack_hostile(choice)
				AI.select_group_target()
		if("Combat mode")
			var/mode = input(src, "Combat mode", "Frost Challenger", AI.combat_mode) as null|anything in list(FROST_CHALLENGER_DUEL, FROST_CHALLENGER_GROUP)
			if(!mode || QDELETED(H) || !check_rights(R_DEBUG))
				return
			AI.change_combat_mode(mode)
		if("Target", "Designated opponent", "Track participant")
			var/datum/weakref/choice = frost_challenger_choose_player(get_turf(H))
			if(!choice || QDELETED(H) || !check_rights(R_DEBUG))
				return
			if(action == "Track participant")
				AI.track_hostile(choice.resolve())
			else
				AI.target_requires_client = TRUE
				AI.assign_opponent(choice.resolve())
		if("Force taunt")
			if(!AI.start_taunt(TRUE))
				to_chat(src, "Select a living target first. The routine cancels if threatened.")
		if("Force fidget")
			AI.begin_mockery(TRUE, "fidget")
		if("Force feint")
			AI.feint()
		if("Force limb bait")
			AI.limb_bait()
		if("Force kick")
			AI.kick()
		if("Recover weapon")
			AI.recover_weapon()
		if("Cast Heal")
			AI.sustain("heal")
		if("Cast Repair")
			AI.sustain("repair")
		if("Drink potion")
			AI.sustain("potion")
		if("Pause")
			AI.set_paused(TRUE)
		if("Resume")
			AI.set_paused(FALSE)
		if("Reset")
			AI.reset_combat()
			AI.confidence = AI.profile.initial_confidence
		if("Despawn")
			frost_challenger_log("despawned", H)
			qdel(H)
			return
	if(!(action in list("Inspect", "Refresh threats")))
		frost_challenger_log("[action]; mode [AI.combat_mode], designated [key_name(AI.designated_opponent?.resolve())], paused [AI.paused]", H)

/client/proc/frost_challenger_choose_player(turf/origin)
	if(!check_rights(R_DEBUG) || !origin)
		return null
	var/list/players = list()
	for(var/mob/living/M in GLOB.player_list)
		if(M.client && M.stat != DEAD && M.z == origin.z && get_dist(origin, M) <= 14)
			players["[M.name] ([M.ckey])"] = WEAKREF(M)
	var/choice = input(src, "Designated living player", "Frost Challenger") as null|anything in players
	if(!choice || !check_rights(R_DEBUG))
		return null
	return players[choice]

/client/proc/frost_challenger_log(action, mob/living/carbon/human/species/human/northern/frost_challenger/H)
	log_admin("[key_name(src)] used Frost Challenger Lab: [action][H ? " on [key_name(H)] ([REF(H)])" : ""].")
	message_admins(span_adminnotice("[key_name_admin(src)] used Frost Challenger Lab: [action][H ? " on [ADMIN_LOOKUPFLW(H)]" : ""]."))

/datum/frost_challenger_ai/proc/group_debug()
	var/mob/living/committed_target = attack_target
	if(!committed_target)
		committed_target = active_special?.cast_target?.resolve()
	if(!committed_target)
		committed_target = kick_target
	var/list/lines = list("Hostiles [hostiles.len]/12; offensive [foe]; committed [committed_target]; defensive [defensive_focus?.resolve()]; target commitment [target_commitment]; switches [target_changes]: [html_encode(target_switch_reason)]; encounter resets [encounter_resets]", "Surrounded [surrounded], risk [group_risk], surrounded time [surrounded_time] ds; isolation opportunities [isolation_opportunities]; sweep targets [sweep_targets]; group sustain [html_encode(group_sustain_reason)]; defeats [group_defeats]; failed steps [failed_group_steps]; group observations [group_observations], cumulative observation tick usage [round(group_observation_cost, 0.01)]%; candidate risks [html_encode(json_encode(candidate_risks))]")
	for(var/key in hostiles)
		var/datum/frost_challenger_threat/R = hostiles[key]
		lines += "[html_encode("[R.actor?.resolve()]")] ([R.position?.x],[R.position?.y]): distance [R.distance], facing [R.facing], reach [R.reach], threat [round(R.threat_score, 0.1)], target [round(R.target_score, 0.1)], isolation [R.isolation]; injury cue [R.injury], armor layers [R.armor]; damage received [R.damage_received]; casting [R.casting_until], drinking [R.drinking_until], support [R.support_until]; incoming [R.incoming_weapon?.resolve()], impact [R.impact], reaction [R.react_at], direction [R.incoming_direction]; recent history [html_encode(json_encode(R.history?.behavior))]"
	return lines.Join("<br>")
