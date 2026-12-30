// Household retainers. The contract/hiring system will spawn these at a property's post.
/datum/controller/subsystem/housing
	var/list/retainer_provisions = list()
	var/list/retainer_dialogue_cache = list()
	var/list/retainer_command_aliases
	var/list/retainer_combat_groups = list()
	var/list/retainer_protected_people = list()


/mob/living
	var/datum/weakref/retainer_provoked_by
	var/retainer_provoked_until = 0
	var/datum/weakref/retainer_recent_opponent
	var/retainer_recent_fight_until = 0
	var/datum/weakref/retainer_help_target
	var/retainer_help_until = 0
	var/datum/weakref/retainer_spar_guard
	var/datum/weakref/retainer_ejection_claim

// A hostile, AI-controlled humanoid is not a player starting a private quarrel.
/proc/experimental_retainer_hostile_npc(mob/living/carbon/human/H)
	return istype(H) && !H.client && !H.mind?.key && H.mode != NPC_AI_OFF && H.aggressive && !istype(H, /mob/living/carbon/human/species/human/northern/household_guard)

/datum/controller/subsystem/housing/proc/retainer_report_attack(mob/living/carbon/human/victim, mob/living/attacker)
	if(!istype(victim) || !istype(attacker) || victim == attacker || QDELETED(victim) || QDELETED(attacker) || !isturf(victim.loc) || !isturf(attacker.loc) || !attacker.alpha)
		return
	// A real fight always takes priority over an agreed practice bout.
	var/mob/living/carbon/human/species/human/northern/household_guard/sparring_guard = victim.retainer_spar_guard?.resolve()
	if(istype(sparring_guard))
		sparring_guard.retainer_end_spar("spar_interrupted")
	var/mob/living/carbon/human/species/human/northern/household_guard/struck_sparrer = victim
	if(istype(struck_sparrer) && struck_sparrer.retainer_spar_partner)
		struck_sparrer.retainer_end_spar("spar_interrupted")
	var/property_id = get_property_id_at_turf(get_turf(victim))
	if(!property_id)
		return
	var/datum/experimental_property_record/property = get_property_record(property_id)
	if(!property?.holder_id)
		return
	var/mob/living/carbon/human/species/human/northern/household_guard/attacking_guard = attacker
	if(istype(attacking_guard) && attacking_guard.retainer_property_id == property_id)
		if(attacking_guard.mode == NPC_AI_HUNT && attacking_guard.target == victim)
			attacking_guard.retainer_eject_hit = WEAKREF(victim)
			attacking_guard.retainer_eject_hit_until = world.time + 15 SECONDS
		return
	var/mob/living/carbon/human/species/human/northern/household_guard/struck_guard = victim
	if(is_household_member(property_id, attacker.client?.ckey))
		if(is_property_turf(property_id, get_turf(attacker)) && (!istype(struck_guard) || struck_guard.retainer_property_id != property_id))
			attacker.retainer_recent_opponent = WEAKREF(victim)
			attacker.retainer_recent_fight_until = world.time + 30 SECONDS
			if(experimental_retainer_hostile_npc(victim))
				victim.retainer_provoked_by = null
				victim.retainer_provoked_until = 0
				for(var/mob/living/carbon/human/species/human/northern/household_guard/G in view(7, attacker))
					if(G.retainer_property_id == property_id)
						INVOKE_ASYNC(G, TYPE_PROC_REF(/mob/living/carbon/human/species/human/northern/household_guard, retainer_protect_household), attacker, victim, property_id)
			else if(world.time >= attacker.retainer_help_until || attacker.retainer_help_target?.resolve() != victim)
				victim.retainer_provoked_by = WEAKREF(attacker)
				victim.retainer_provoked_until = world.time + 15 SECONDS
		return
	if(length(retainer_protected_people) && (WEAKREF(attacker) in retainer_protected_people) && is_property_turf(property_id, get_turf(attacker)) && !(world.time < attacker.retainer_provoked_until && attacker.retainer_provoked_by?.resolve() == victim))
		victim.retainer_provoked_by = WEAKREF(attacker)
		victim.retainer_provoked_until = world.time + 15 SECONDS
	if(!istype(struck_guard) || struck_guard.retainer_property_id != property_id)
		if(!is_household_member(property_id, victim.client?.ckey))
			// Only explicitly protected guests warrant a lookup; ordinary fights cost nothing extra.
			var/list/escorts = length(retainer_protected_people) ? retainer_protected_people[WEAKREF(victim)] : null
			if(length(escorts) && !(world.time < attacker.retainer_provoked_until && attacker.retainer_provoked_by?.resolve() == victim))
				for(var/mob/living/carbon/human/species/human/northern/household_guard/G as anything in escorts.Copy())
					if(!QDELETED(G) && G.retainer_property_id == property_id && G.retainer_escort_protects(victim))
						INVOKE_ASYNC(G, TYPE_PROC_REF(/mob/living/carbon/human/species/human/northern/household_guard, retainer_protect_household), victim, attacker, property_id)
			return
		victim.retainer_recent_opponent = WEAKREF(attacker)
		victim.retainer_recent_fight_until = world.time + 30 SECONDS
		if(!experimental_retainer_hostile_npc(attacker) && world.time < attacker.retainer_provoked_until && attacker.retainer_provoked_by?.resolve() == victim)
			return
	// Only check nearby guards after an attack on a member of the household.
	for(var/mob/living/carbon/human/species/human/northern/household_guard/G in view(7, victim))
		if(G.retainer_property_id == property_id)
			INVOKE_ASYNC(G, TYPE_PROC_REF(/mob/living/carbon/human/species/human/northern/household_guard, retainer_protect_household), victim, attacker, property_id)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_protect_household(mob/living/carbon/human/victim, mob/living/attacker, property_id)
	if(QDELETED(src) || QDELETED(victim) || QDELETED(attacker) || client || !retainer_ready || mode == NPC_AI_OFF || stat == DEAD || retainer_property_id != property_id)
		return
	retainer_sync_holder()
	if(QDELETED(src) || !retainer_ready || !retainer_holder || retainer_property_id != property_id || retainer_is_holder(attacker))
		return
	var/mob/living/carbon/human/species/human/northern/household_guard/struck_guard = victim
	if(!retainer_is_holder(victim) && !retainer_escort_protects(victim) && (!istype(struck_guard) || struck_guard.retainer_property_id != property_id))
		return
	if(!retainer_contains(get_turf(victim)) || !retainer_valid_target(attacker) || !retainer_target_visible(attacker))
		return
	if(victim != src && !retainer_target_visible(victim))
		return
	var/mob/living/carbon/human/H = attacker
	if(istype(H) && retainer_guest_allowed(H))
		var/list/updated_guests = retainer_guests.Copy()
		updated_guests -= H.client.ckey
		if(!retainer_contract_id || SShousing.update_retainer_contract(src, list("guests" = updated_guests)))
			retainer_guests = updated_guests
	// A landed blow gives us a limb to watch for a later bait.
	if(istype(H))
		retainer_observed_foe = WEAKREF(H)
		retainer_observed_zone = check_zone(H.zone_selected)
	// Remember the attack even when already occupied with another opponent.
	retainer_coord_report(attacker, victim)
	// The struck guard handles its own retaliation, and an ongoing fight takes priority.
	if(victim == src || (mode == NPC_AI_HUNT && target != attacker && should_target(target)))
		return
	if(mode == NPC_AI_HUNT && target == attacker && retainer_defending_self)
		return
	retaliate(attacker, TRUE, TRUE, TRUE)

/datum/controller/subsystem/housing/proc/get_retainer_dialogue(dialogue_file, category)
	if(!(dialogue_file in retainer_dialogue_cache))
		var/list/dialogue = list()
		var/raw_text = file2text(dialogue_file)
		var/list/decoded = length(raw_text) ? safe_json_decode(raw_text) : null
		if(islist(decoded))
			for(var/key in decoded)
				var/list/entries = decoded[key]
				if(!islist(entries))
					continue
				var/list/lines = list()
				for(var/line in entries)
					if(istext(line) && length(trim(line)))
						lines |= line
				dialogue[key] = lines
		else
			log_world("EXPERIMENTAL HOUSING: Could not load retainer dialogue '[dialogue_file]'.")
		// Cache failures, too, so a missing file cannot cause disk reads every AI tick.
		retainer_dialogue_cache[dialogue_file] = dialogue
	var/list/cached_dialogue = retainer_dialogue_cache[dialogue_file]
	if(!(category in cached_dialogue))
		cached_dialogue[category] = list()
		log_world("EXPERIMENTAL HOUSING: No '[category]' dialogue in '[dialogue_file]'.")
	return cached_dialogue[category]

// Spoken equivalents are shared by all retainers, regardless of their individual dialogue.
/datum/controller/subsystem/housing/proc/get_retainer_command_category(command)
	if(isnull(retainer_command_aliases))
		retainer_command_aliases = list()
		var/raw = file2text("strings/rt/retainers/commands.json")
		var/list/decoded = length(raw) ? safe_json_decode(raw) : null
		if(!islist(decoded))
			log_world("EXPERIMENTAL HOUSING: Could not load retainer command aliases.")
		else
			for(var/category in decoded)
				var/list/aliases = decoded[category]
				if(!islist(aliases))
					continue
				for(var/alias in aliases)
					var/phrase = experimental_retainer_normalize(alias)
					if(!length(phrase))
						continue
					if(retainer_command_aliases[phrase] && retainer_command_aliases[phrase] != category)
						log_world("EXPERIMENTAL HOUSING: Retainer phrase '[phrase]' belongs to two command categories.")
						continue
					retainer_command_aliases[phrase] = category
	return retainer_command_aliases[experimental_retainer_normalize(command)]

/proc/experimental_retainer_normalize(message)
	if(!istext(message))
		return ""
	var/static/regex/tags = regex(@"<[^>]+>", "g")
	var/static/regex/punctuation = regex(@"[,.;!?:]+", "g")
	var/static/regex/spaces = regex(@"\s+", "g")
	message = strip_html_simple(replacetext(message, tags, ""))
	message = replacetext(message, "’", "'")
	message = replacetext(message, "&#39;", "'")
	message = replacetext(message, "&#x27;", "'")
	message = replacetext(message, "&apos;", "'")
	message = replacetext(message, "&rsquo;", "'")
	message = replacetext(message, "&nbsp;", " ")
	message = replacetext(message, punctuation, " ")
	return lowertext(trim(replacetext(message, spaces, " ")))

/obj/effect/landmark/retainer_provisions
	name = "retainer provisions"
	icon = 'icons/effects/landmarks_static.dmi'
	icon_state = "x3"

/obj/effect/landmark/retainer_provisions/Initialize(mapload)
	. = ..()
	var/turf/T = get_turf(src)
	if(T)
		SShousing.retainer_provisions |= T
	return INITIALIZE_HINT_QDEL

/mob/living/carbon/human/species/human/northern/household_guard
	mode = NPC_AI_IDLE
	aggressive = FALSE
	faction = list("neutral")
	wander = FALSE
	ambushable = FALSE
	flee_in_pain = FALSE
	smart_combatant = TRUE
	d_intent = INTENT_PARRY
	dodgetime = 3 SECONDS
	possible_rmb_intents = list()
	find_targets_above = FALSE
	maxStepsTick = 3
	var/retainer_tier = 1
	var/retainer_profile = "watchman"
	var/retainer_job_title = "Household Watchman"
	var/retainer_property_id
	var/retainer_contract_id
	var/list/retainer_provision_coords
	var/list/retainer_bed_coords
	var/list/retainer_kit
	var/list/retainer_appearance
	// Ownership of physical equipment, including disarmed gear and nested items.
	var/list/retainer_bound_items = list()
	var/list/retainer_issued_equipment = list()
	var/list/retainer_donated_equipment = list()
	var/list/retainer_saved_equipment
	var/list/retainer_repair_supplies = list()
	var/list/retainer_saved_repair_supplies
	var/next_retainer_maintenance = 0
	var/next_retainer_table_request = 0
	var/retainer_repair_running = FALSE
	var/retainer_repair_until = 0
	var/obj/item/retainer_repair_item
	var/obj/item/repair_kit/retainer_repair_kit
	var/obj/structure/table/retainer_repair_table
	var/turf/retainer_repair_seat
	var/turf/retainer_repair_guest_seat
	var/mob/living/carbon/human/species/human/northern/household_guard/retainer_repair_recipient
	var/mob/living/carbon/human/species/human/northern/household_guard/retainer_repair_worker
	var/list/retainer_saved_decorations
	var/list/retainer_saved_arrows
	var/retainer_saved_quiver_type
	var/retainer_practicing = FALSE
	var/retainer_morale = 70
	var/retainer_loyalty = 65
	var/retainer_wage_missed = 0
	var/retainer_discontent_rounds = 0
	var/retainer_wage_balance = 0
	var/next_retainer_morale = 0
	var/retainer_desert_at = 0
	var/datum/weakref/retainer_spar_partner
	var/retainer_spar_until = 0
	var/retainer_spar_owner_hits = 0
	var/retainer_spar_guard_hits = 0
	var/next_retainer_spar_swing = 0
	var/next_retainer_spar_owner_swing = 0
	var/next_retainer_spar_defense = 0
	var/retainer_spar_original_defense
	var/retainer_spar_generation = 0
	var/datum/weakref/retainer_spar_former_partner
	var/retainer_spar_grace_until = 0
	var/retainer_ranged = FALSE
	var/retainer_ranged_range = 7
	var/retainer_base_strength = 11
	var/retainer_gear_busy = FALSE
	var/retainer_outfit_ready = FALSE
	var/retainer_dismiss_until = 0
	var/turf/retainer_post
	var/list/retainer_post_coords
	var/retainer_holder
	var/retainer_owner_strikes = 0
	var/retainer_owner_strike_limit = 3
	var/retainer_owner_apologies = 0
	var/retainer_owner_apology_limit = 2
	var/retainer_owner_last_attack = 0
	var/next_retainer_owner_strike = 0
	// ckey -> character name; permission belongs to the introduced character, not their account alone.
	var/list/retainer_guests = list()
	var/retainer_name
	var/next_retainer_order = 0
	var/next_retainer_reply = 0
	var/retainer_watch_entry = FALSE
	var/mob/living/carbon/human/retainer_warned
	var/retainer_warned_at = 0
	var/retainer_alert_until = 0
	var/retainer_dormant_since
	var/retainer_last_rest_check
	var/retainer_fatigue = 0
	var/retainer_rest_until = 0
	var/obj/structure/bed/retainer_rest_bed
	var/turf/retainer_rest_turf
	var/list/retainer_rest_equipment
	var/retainer_recover_until = 0
	var/list/retainer_roundend_equipment
	var/turf/retainer_roundend_turf
	var/datum/weakref/retainer_eject_hit
	var/retainer_eject_hit_until = 0
	var/datum/weakref/retainer_eject_target
	var/retainer_eject_until = 0
	var/turf/retainer_eject_edge
	var/turf/retainer_eject_outside
	var/turf/retainer_eject_step_out
	var/turf/retainer_eject_return
	var/turf/retainer_eject_return_outside
	var/retainer_eject_return_until = 0
	var/list/retainer_eject_failed_edges
	var/next_retainer_eject_step = 0
	var/retainer_eject_stalls = 0
	var/next_retainer_needs = 0
	var/next_retainer_banter = 0
	var/next_retainer_path = 0
	var/next_retainer_attack = 0
	var/next_retainer_combat_step = 0
	var/retainer_wall_stance = FALSE
	var/retainer_wall_owns_lock = FALSE
	var/retainer_pursuit_until = 0
	var/turf/retainer_pursuit_turf
	var/turf/retainer_chase_anchor
	var/retainer_chase_until = 0
	var/turf/retainer_encircle_turf
	var/datum/weakref/retainer_encircle_target
	var/next_retainer_footwork = 0
	var/next_retainer_tactic = 0
	var/next_retainer_evade = 0
	var/datum/weakref/retainer_observed_foe
	var/retainer_observed_zone
	var/datum/special_intent/retainer_special_cast
	var/retainer_special_until = 0
	var/next_retainer_gear_search = 0
	var/retainer_dialogue_file = "strings/rt/retainers/watchman.json"
	var/list/retainer_last_lines = list()
	var/retainer_ready = FALSE
	var/atom/retainer_errand
	var/list/retainer_benign_users = list()
	var/retainer_defending_self = FALSE
	var/retainer_defending_household = FALSE
	var/next_retainer_aggro_banter = 0
	var/retainer_errand_until = 0
	var/next_retainer_drawer_retry = 0
	var/next_retainer_coordination = 0
	var/retainer_coord_standdown_until = 0
	var/retainer_tactical_stance = 0
	var/retainer_tactical_until = 0
	var/list/retainer_patrol_route = list()
	var/retainer_patrolling = FALSE
	var/retainer_patrol_index = 1
	var/retainer_patrol_pause = 0
	var/retainer_patrol_failed_until = 0
	var/datum/weakref/retainer_patrol_editor
	var/retainer_patrol_edit_until = 0
	var/datum/weakref/retainer_escort_target
	var/retainer_escort_protect = FALSE
	var/turf/retainer_hold_turf
	var/next_retainer_escort_step = 0


/mob/living/carbon/human/species/human/northern/household_guard/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_MOB_ATTACKED_BY_HAND, PROC_REF(retainer_on_hand_attack))
	retainer_post = get_turf(src)
	if(retainer_post)
		retainer_post_coords = list(retainer_post.x, retainer_post.y, retainer_post.z)
	retainer_last_rest_check = world.time
	next_retainer_banter = world.time + rand(30 SECONDS, 75 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(after_creation)), 1 SECONDS)

/mob/living/carbon/human/species/human/northern/household_guard/after_creation()
	if(retainer_outfit_ready)
		return
	..()
	job = retainer_job_title
	if(islist(retainer_appearance))
		for(var/field in experimental_retainer_appearance_fields())
			if(istext(retainer_appearance[field]))
				vars[field] = retainer_appearance[field]
	retainer_apply_profile_appearance()
	if(!retainer_name && (retainer_tier == 4 || !real_name || (lowertext(real_name) in list("unknown", "human", "humen", "household watchman", "household guard", "watchman"))))
		retainer_name = dna.species.random_name(gender, TRUE)
	if(retainer_name)
		real_name = retainer_name
		name = retainer_name
		dna.real_name = retainer_name
	ADD_TRAIT(src, TRAIT_MEDIUMARMOR, TRAIT_GENERIC)
	if(retainer_tier >= 3 && !experimental_retainer_mage(retainer_profile))
		ADD_TRAIT(src, TRAIT_HEAVYARMOR, TRAIT_GENERIC)
	if(experimental_retainer_mage(retainer_profile))
		ADD_TRAIT(src, TRAIT_ARCYNE, TRAIT_GENERIC)
		ADD_TRAIT(src, TRAIT_MAGEDEXTERITY, TRAIT_GENERIC)
	retainer_ready = TRUE
	retainer_sync_holder()
	if(QDELETED(src))
		return
	retainer_outfit_ready = TRUE
	retainer_setup_orders()
	equipOutfit(new /datum/outfit/job/roguetown/human/species/human/northern/household_guard)
	retainer_base_strength = STASTR
	retainer_track_issued_kit()
	if(retainer_contract_id && !SShousing.retainer_hired_this_round[retainer_contract_id])
		for(var/slot in retainer_issued_equipment)
			var/obj/item/I = retainer_issued_equipment[slot]
			if(!QDELETED(I))
				I.atc_sealed = TRUE
				I.sellprice = 0
	retainer_restore_equipment()
	retainer_restore_repair_supplies()
	retainer_restore_decorations()
	if(experimental_retainer_marksman(retainer_profile))
		retainer_restore_arrows()
	for(var/obj/item/I in get_equipped_items(TRUE) + held_items + retainer_repair_supplies)
		retainer_bind_gear(I)
	if(mode == NPC_AI_IDLE && !retainer_warned && world.time >= retainer_alert_until)
		retainer_holster_weapons()
	queue_icon_update(PENDING_UPDATE_BODY_REDRAW)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_sync_holder()
	if(!SShousing)
		return
	if(retainer_post)
		retainer_post = locate(retainer_post.x, retainer_post.y, retainer_post.z)
	else if(length(retainer_post_coords) == 3)
		retainer_post = locate(retainer_post_coords[1], retainer_post_coords[2], retainer_post_coords[3])
	if(!retainer_post)
		return
	if(!retainer_property_id)
		retainer_property_id = SShousing.get_property_id_at_turf(retainer_post)
		if(retainer_property_id)
			log_world("EXPERIMENTAL HOUSING: Watchman '[real_name]' bound to '[retainer_property_id]' at [AREACOORD(retainer_post)].")
	if(retainer_property_id && !SShousing.is_property_turf(retainer_property_id, retainer_post))
		retainer_property_id = null
	var/datum/experimental_property_record/record = SShousing.get_property_record(retainer_property_id)
	if(retainer_contract_id && (!record || record.holder_id != retainer_holder || !record.retainer_contracts[retainer_contract_id]))
		retainer_ready = FALSE
		log_world("EXPERIMENTAL HOUSING: Retainer '[retainer_contract_id]' retired during holder sync (property=[retainer_property_id], record exists=[!!record], holder matches=[record?.holder_id == retainer_holder]).")
		SShousing.retire_live_retainer(retainer_contract_id)
		return
	if(record?.holder_id == retainer_holder)
		return
	// An eviction or sale must not leave the former owner's permissions in place.
	retainer_end_ejection()
	retainer_eject_return = null
	retainer_eject_return_outside = null
	retainer_cancel_gate_edit()
	retainer_release_gate()
	retainer_end_spar()
	retainer_cancel_patrol_edit()
	retainer_clear_escort()
	retainer_patrolling = FALSE
	retainer_patrol_route = list()
	retainer_hold_turf = null
	retainer_holder = record?.holder_id
	retainer_coord_standdown_until = 0
	retainer_tactical_stance = 0
	retainer_tactical_until = 0
	retainer_owner_strikes = 0
	retainer_owner_apologies = 0
	retainer_owner_last_attack = 0
	next_retainer_owner_strike = 0
	retainer_guests.Cut()
	retainer_watch_entry = FALSE
	retainer_warned = null
	if(mode == NPC_AI_HUNT)
		back_to_idle()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_contains(turf/T)
	if(!T || !retainer_post || T.z != retainer_post.z)
		return FALSE
	if(retainer_property_id)
		return SShousing.is_retainer_turf(retainer_property_id, T)
	// Unbound, admin-spawned test NPCs can defend themselves near their post.
	return get_dist(retainer_post, T) <= 3

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_valid_target(mob/living/L, self_defense = FALSE)
	if(!L || L == src || QDELETED(L) || L.stat != CONSCIOUS || L.looks_dead() || L.InFullCritical() || !isturf(L.loc) || !isturf(loc))
		return FALSE
	if(retainer_hold_turf && !retainer_gate_task && !retainer_ranged && !Adjacent(L) && retainer_horizontal_distance(retainer_hold_turf, L) > 2)
		return FALSE
	if(L.z != z)
		return retainer_ranged && retainer_above_target(L)
	if(retainer_contains(get_turf(L)) && retainer_contains(get_turf(src)))
		return TRUE
	// Only the already-engaged attacker can be pursued beyond the boundary.
	if(mode == NPC_AI_HUNT && L == target && retainer_chase_until > world.time && retainer_chase_anchor && retainer_combat_turf(get_turf(L)) && retainer_combat_turf(get_turf(src)))
		return TRUE
	// A blow from the fence can still be answered without starting a chase.
	return self_defense && retainer_contains(get_turf(src)) && Adjacent(L) && !SShousing.get_property_id_at_turf(get_turf(L))

/mob/living/carbon/human/species/human/northern/household_guard/should_target(mob/living/L)
	return L == target && retainer_valid_target(L, retainer_defending_self && !retainer_defending_household) && !(L.alpha == 0 && L.rogue_sneaking) && !HAS_TRAIT(src, TRAIT_PACIFISM)

/mob/living/carbon/human/species/human/northern/household_guard/attack_hand(mob/user)
	var/mob/living/carbon/human/H = user
	if(istype(H) && retainer_spar_partner?.resolve() == H && H.used_intent && H.used_intent.type != INTENT_HELP)
		to_chat(H, span_warning("Only ordinary melee weapon strikes are permitted in this practice bout."))
		return
	// The parent human's faction check can treat even a helping hand as an attack.
	if(istype(H) && H.used_intent?.type == INTENT_HELP)
		retainer_benign_users |= H
		. = ..()
		retainer_benign_users -= H
		return
	return ..()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_on_hand_attack(datum/source, mob/living/carbon/human/attacker, mob/living/carbon/human/victim, datum/martial_art/style)
	SIGNAL_HANDLER
	if(victim != src || !istype(attacker) || attacker == src || !attacker.used_intent)
		return
	if(istype(attacker.used_intent, /datum/intent/unarmed) || (attacker.used_intent.type in list(INTENT_HARM, INTENT_GRAB, INTENT_DISARM)))
		// Native attack_hand only retaliates against hostile factions. A punch from an ally still counts.
		INVOKE_ASYNC(src, PROC_REF(retaliate), attacker)

/mob/living/carbon/human/species/human/northern/household_guard/attackby(obj/item/W, mob/user, params)
	var/mob/living/carbon/human/H = user
	if(istype(H) && !H.cmode && H.used_intent.type != INTENT_HARM && (istype(W, /obj/item/reagent_containers/food/snacks) || istype(W, /obj/item/reagent_containers/glass)))
		retainer_benign_users |= H
		. = ..()
		retainer_benign_users -= H
		return
	return ..()

/mob/living/carbon/human/species/human/northern/household_guard/retaliate(mob/living/L, self_defense = TRUE, household_defense = FALSE, coordinated = FALSE)
	if(L in retainer_benign_users)
		var/mob/living/carbon/human/H = L
		if(istype(H) && (!H.cmode || H.used_intent?.type == INTENT_HELP))
			return
	if(client || !retainer_ready || mode == NPC_AI_OFF || stat == DEAD || !retainer_valid_target(L, self_defense && !household_defense))
		return
	if(!self_defense && !retainer_is_intruder(L))
		return
	retainer_end_spar("spar_interrupted")
	if(retainer_rest_until)
		retainer_end_rest()
	retainer_errand = null
	retainer_sync_holder()
	if(QDELETED(src) || !retainer_ready)
		return
	var/is_owner_attack = self_defense && retainer_is_holder(L)
	if(is_owner_attack && !retainer_count_owner_strike())
		return
	var/new_attacker = target != L || mode != NPC_AI_HUNT
	retainer_end_ejection()
	..(L)
	if(target == L)
		if(new_attacker)
			retainer_repair_interrupt()
			retainer_cancel_mending()
			retainer_cancel_special()
			if(retainer_contains(get_turf(src)))
				retainer_chase_anchor = null
				retainer_chase_until = 0
			retainer_clear_encircle()
			frustration = 0
			next_retainer_path = 0
			retainer_pursuit_until = world.time + 18 SECONDS
			retainer_pursuit_turf = get_turf(src)
		retainer_cancel_gate_edit()
		retainer_cancel_patrol_edit()
		retainer_cancel_practice()
		retainer_warned = null
		retainer_defending_self = self_defense
		retainer_defending_household = household_defense
		cmode = TRUE
		retainer_draw_weapons()
		if(self_defense && !coordinated && !is_owner_attack)
			retainer_coord_report(L)
		if(new_attacker && self_defense && !is_owner_attack && world.time >= next_retainer_aggro_banter)
			next_retainer_aggro_banter = world.time + 8 SECONDS
			retainer_answer(household_defense ? "household_defense" : "self_defense")
		handle_ai()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_is_holder(mob/living/carbon/human/H)
	return istype(H) && retainer_account_is_household(H.client?.ckey)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_account_is_household(account)
	if(!account || !retainer_holder)
		return FALSE
	if(account == retainer_holder)
		return TRUE
	var/datum/experimental_property_record/record = SShousing?.get_property_record(retainer_property_id)
	return record?.holder_id == retainer_holder && SShousing.is_household_member(retainer_property_id, account)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_count_owner_strike()
	retainer_owner_last_attack = world.time
	// Native retaliation and the hand-attack signal can both report the same blow.
	if(world.time < next_retainer_owner_strike)
		return FALSE
	next_retainer_owner_strike = world.time + 0.5 SECONDS
	retainer_morale = max(0, retainer_morale - 8)
	retainer_loyalty = max(0, retainer_loyalty - 3)
	if(retainer_owner_strikes >= retainer_owner_strike_limit)
		return TRUE
	retainer_owner_strikes++
	if(retainer_owner_strikes >= retainer_owner_strike_limit)
		retainer_answer("owner_strike_final")
		return TRUE
	if(retainer_owner_strikes == retainer_owner_strike_limit - 1)
		retainer_answer("owner_strike_last")
	else
		retainer_answer("owner_strike_first")
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_accept_apology(mob/living/carbon/human/H)
	if(!retainer_owner_strikes)
		retainer_answer("owner_apology_unneeded")
		return
	if(retainer_owner_apologies >= retainer_owner_apology_limit)
		retainer_answer("owner_apology_refused")
		return
	// Words between swings aren't an apology.
	if(world.time < retainer_owner_last_attack + 2 SECONDS)
		retainer_answer("owner_apology_wait")
		return
	retainer_owner_apologies++
	retainer_morale = min(100, retainer_morale + 3)
	retainer_owner_strikes = max(0, retainer_owner_strikes - 1)
	if(mode == NPC_AI_HUNT && retainer_defending_self && target == H)
		back_to_idle()
	if(retainer_owner_apologies >= retainer_owner_apology_limit)
		retainer_answer("owner_apology_last")
	else
		retainer_answer("owner_apology_accepted")

/mob/living/carbon/human/species/human/northern/household_guard/back_to_idle()
	if(mode == NPC_AI_HUNT && target == retainer_eject_hit?.resolve() && world.time < retainer_eject_hit_until)
		retainer_begin_ejection(target)
	veteran_pending_order = null
	veteran_order_target = null
	if(mode == NPC_AI_HUNT)
		retainer_alert_until = max(retainer_alert_until, world.time + 45 SECONDS)
	retainer_cancel_special()
	retainer_clear_encircle()
	retainer_leave_wall()
	retainer_walk_intent()
	retainer_chase_until = 0
	if(retainer_contains(get_turf(src)))
		retainer_chase_anchor = null
	retainer_cancel_aim()
	..()
	retainer_defending_self = FALSE
	retainer_defending_household = FALSE
	retainer_tactical_stance = 0
	retainer_tactical_until = 0
	wander = FALSE
	cmode = FALSE
	clear_path()

/mob/living/carbon/human/species/human/northern/household_guard/process_ai()
	if(!retainer_ready)
		retainer_end_ejection()
		retainer_leave_wall()
		return
	if(client || mode == NPC_AI_OFF || mode == NPC_AI_SLEEP)
		retainer_end_ejection()
		retainer_leave_wall()
		return TRUE
	if(retainer_wall_stance && (mode != NPC_AI_HUNT || IsDeadOrIncap() || !(mobility_flags & MOBILITY_STAND) || !is_wallpressed()))
		retainer_leave_wall()
	retainer_sync_holder()
	if(QDELETED(src) || !retainer_ready || retainer_rest_until || retainer_gear_busy)
		retainer_end_ejection()
		return
	retainer_recover_rest_gear()
	if(experimental_retainer_controlled(src))
		retainer_end_ejection()
		clear_path()
		return TRUE
	if(retainer_elite_tick())
		return TRUE
	retainer_check_escort()
	if(mode == NPC_AI_HUNT)
		retainer_update_chase(target)
		if(experimental_retainer_controlled(target) || !retainer_valid_target(target, retainer_defending_self && !retainer_defending_household) || (!retainer_defending_self && !retainer_is_intruder(target)))
			back_to_idle()
	retainer_coord_tick()
	steps_moved_this_turn = 0
	if(retainer_ejection_tick())
		return
	if(retainer_gate_tick())
		return
	if(mode == NPC_AI_HUNT)
		retainer_clear_encircle()
	if(retainer_special_cast)
		if(world.time < retainer_special_until && mode == NPC_AI_HUNT && should_target(target))
			clear_path()
			return TRUE
		retainer_cancel_special()
	if(retainer_spar_partner)
		// Still watch for trespass while sparring; an actual threat cancels the lesson.
		handle_combat()
		if(retainer_spar_partner && !retainer_warned && retainer_spar_tick())
			return TRUE
		retainer_end_spar("spar_interrupted")
	if(mode == NPC_AI_HUNT)
		// The stock human AI moves along old paths before choosing an attack.
		// Don't let an old pursuit path carry ranged troops into their own frontline.
		if(retainer_ranged && target && pathfinding_target == target && retainer_frontline_distance(target) && retainer_horizontal_distance(src, target) <= retainer_ranged_range)
			clear_path()
		retainer_draw_weapons()
	. = ..()
	if(mode == NPC_AI_IDLE)
		cmode = FALSE

/mob/living/carbon/human/species/human/northern/household_guard/handle_combat()
	if(mode == NPC_AI_HUNT)
		if(!should_target(target) || (!retainer_defending_self && !retainer_is_intruder(target)))
			back_to_idle()
			return TRUE
		if(retainer_try_evade_special())
			return TRUE
		if(retainer_recover_combat_gear())
			return TRUE
		if(retainer_ranged && retainer_handle_ranged(target))
			return TRUE
		return retainer_press_melee(target)
	if(mode == NPC_AI_IDLE && retainer_encircle_controlled())
		return TRUE
	// No default faction-wide aggression. A guard only watches the leased premises.
	if(mode != NPC_AI_IDLE || !retainer_watch_entry || !retainer_holder || !retainer_property_id)
		return FALSE
	if(world.time < next_seek)
		return FALSE
	next_seek = world.time + 3 SECONDS
	if(retainer_warned)
		if(!retainer_target_visible(retainer_warned) || !retainer_is_intruder(retainer_warned))
			retainer_warned = null
		else if(world.time >= retainer_warned_at + 15 SECONDS)
			var/mob/living/carbon/human/intruder = retainer_warned
			retainer_warned = null
			retainer_answer("trespass_escalate")
			retaliate(intruder, FALSE)
			return TRUE
		else
			return FALSE
	for(var/mob/living/carbon/human/H in retainer_visible_people())
		if(!retainer_is_intruder(H))
			continue
		face_atom(H)
		if(!retainer_answer("trespass_warn"))
			break
		retainer_warned = H
		retainer_warned_at = world.time
		retainer_errand = null
		clear_path()
		retainer_draw_weapons()
		break
	return FALSE

// Frost Challenger-style footwork: move directly on safe flooring, then use
// the normal door-aware route finder for obstacles. Keep normal attack cooldowns.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_walk_intent()
	if(m_intent != MOVE_INTENT_WALK)
		toggle_rogmove_intent(MOVE_INTENT_WALK, TRUE)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_leave_wall()
	if(!retainer_wall_stance)
		return
	retainer_wall_stance = FALSE
	set_wallpressed(FALSE)
	if(retainer_wall_owns_lock)
		fixedeye = FALSE
		if(!tempfixeye)
			nodirchange = FALSE
		update_eye_intent_hud()
	retainer_wall_owns_lock = FALSE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_wall_tile(turf/T, side)
	if(!T)
		return null
	var/turf/W = get_step(T, side)
	return W?.get_wallpress_atom()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_update_wall(turf/destination = null)
	// Maintain the native stance throughout the fight, not just for a single step.
	if(client || retainer_ranged || retainer_tier < 2 || mode != NPC_AI_HUNT || !target || target.z != z || get_dist(src, target) > 5 || IsDeadOrIncap() || !(mobility_flags & MOBILITY_STAND) || buckled || pulling || is_move_blocked_by_grab())
		retainer_leave_wall()
		return
	var/turf/current = get_turf(src)
	var/side = is_wallpressed()
	if(retainer_wall_stance && !side)
		retainer_leave_wall()
	if(side && retainer_wall_stance)
		if(retainer_wall_tile(current, side) && (!destination || (destination.z == z && retainer_wall_tile(destination, side))))
			// If another leaning ally blocks this step, briefly step out of our
			// lean to pass them. Never force two leaning mobs through each other.
			if(destination)
				for(var/mob/living/G in destination)
					if(G != src && G.is_wallpressed())
						retainer_leave_wall()
						break
			return
		retainer_leave_wall()
		return
	if(is_wallpressed())
		return // don't take ownership of someone else's lean
	// Two wall-pressed mobs cannot pass each other. Leave the other fighter room.
	for(var/mob/living/G in current)
		if(G != src && G.is_wallpressed())
			return
	// Check the immediate squad once; a short corner can be as cramped as a long hall.
	var/congested = FALSE
	if(destination)
		for(var/mob/living/carbon/human/species/human/northern/household_guard/G in destination)
			if(retainer_combat_ally(G))
				congested = TRUE
				break
	if(!congested)
		for(var/mob/living/carbon/human/species/human/northern/household_guard/G in range(1, src))
			if(retainer_combat_ally(G) && !G.retainer_ranged && !G.IsDeadOrIncap() && G.mode == NPC_AI_HUNT && G.target == target)
				congested = TRUE
				break
	for(var/direction in shuffle(list(NORTH, SOUTH, EAST, WEST)))
		var/atom/W = retainer_wall_tile(current, direction)
		if(!W)
			continue
		if(destination && (destination.z != z || !retainer_wall_tile(destination, direction)))
			continue
		if(!congested && !retainer_wall_tile(current, turn(direction, 180)))
			continue
		if(destination)
			var/leaned_ally = FALSE
			for(var/mob/living/G in destination)
				if(G != src && G.is_wallpressed())
					leaned_ally = TRUE
					break
			if(leaned_ally)
				continue
		retainer_walk_intent()
		W.wallpress(src)
		if(!is_wallpressed())
			continue
		retainer_wall_stance = TRUE
		retainer_wall_owns_lock = !fixedeye
		fixedeye = TRUE
		nodirchange = TRUE
		update_eye_intent_hud()
		face_atom(target)
		return

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_move_tile_clear(turf/T)
	if(!T || T.density)
		return FALSE
	for(var/atom/movable/A in T)
		if(A == src || !A.density)
			continue
		var/mob/living/carbon/human/species/human/northern/household_guard/G = A
		// Let native CanPass decide whether two allied fighters can share the tile.
		if(mode == NPC_AI_HUNT && !retainer_ranged && retainer_combat_ally(G) && G.CanPass(src, T))
			continue
		return FALSE
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_clear_corner(direction)
	if(!NSCOMPONENT(direction) || !EWCOMPONENT(direction))
		return TRUE
	var/turf/vertical = get_step(src, NSCOMPONENT(direction))
	var/turf/horizontal = get_step(src, EWCOMPONENT(direction))
	return vertical && horizontal && vertical.can_traverse_safely(src) && horizontal.can_traverse_safely(src) && check_dodge_turf(vertical) && check_dodge_turf(horizontal)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_can_sprint(direction)
	// Running into someone is a native charge, even if they are friendly.
	// Only run on a straight, empty approach, never while circling or retreating.
	var/atom/destination = target
	var/datum/retainer_combat_group/group = retainer_gate_task ? retainer_combat_group() : null
	var/gate_rush = retainer_gate_task && group && world.time < group.gate_siege_until
	if(gate_rush)
		destination = retainer_gate_task.resolve()
	if(is_wallpressed() || (mode != NPC_AI_HUNT && !gate_rush) || !destination || destination.z != z || get_dist(src, destination) < 5 || !direction || dir != direction || (NSCOMPONENT(direction) && EWCOMPONENT(direction)))
		return FALSE
	if(max_stamina && stamina >= max_stamina * 0.6)
		return FALSE
	var/turf/T = get_turf(src)
	for(var/i in 1 to 3)
		T = get_step(T, direction)
		if(!T || !retainer_combat_turf(T) || !T.can_traverse_safely(src) || !check_dodge_turf(T))
			return FALSE
		for(var/mob/living/L in T)
			return FALSE
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_set_stride(direction, pursuit = FALSE)
	if(pursuit && retainer_can_sprint(direction))
		if(m_intent != MOVE_INTENT_RUN)
			toggle_rogmove_intent(MOVE_INTENT_RUN, TRUE)
	else
		retainer_walk_intent()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_combat_step(direction, pursuit = FALSE, evade = FALSE)
	if(world.time < next_retainer_combat_step || steps_moved_this_turn >= maxStepsTick || !(mobility_flags & MOBILITY_MOVE) || IsDeadOrIncap() || IsStandingStill() || is_move_blocked_by_grab() || is_swinging())
		return FALSE
	var/turf/T = get_step(src, direction)
	if(!T || !retainer_combat_turf(T) || !SShousing.retainer_floor(T) || !T.can_traverse_safely(src) || !retainer_clear_corner(direction))
		return FALSE
	if(evade)
		retainer_leave_wall()
	else
		retainer_update_wall(T)
	if(!retainer_move_tile_clear(T))
		return FALSE
	retainer_set_stride(direction, pursuit)
	next_retainer_combat_step = world.time + max(4, cached_multiplicative_slowdown)
	if(step(src, direction, cached_multiplicative_slowdown))
		steps_moved_this_turn++
		if(!evade)
			retainer_update_wall()
		return TRUE
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_combat_footwork(mob/living/L, retreat = FALSE)
	if(!L || L.z != z || !Adjacent(L) || world.time < next_retainer_combat_step)
		return FALSE
	// Step around the target's flanks, leaving room for other household fighters.
	if(world.time < next_retainer_footwork)
		return FALSE
	next_retainer_footwork = world.time + (retainer_tier >= 3 ? 0.8 SECONDS : 1.3 SECONDS)
	var/turf/best
	var/best_score = -INFINITY
	for(var/direction in shuffle(list(NORTH, SOUTH, EAST, WEST, NORTHEAST, NORTHWEST, SOUTHEAST, SOUTHWEST)))
		var/turf/T = get_step(src, direction)
		if(!T || T == get_turf(L) || !retainer_combat_turf(T) || !SShousing.retainer_floor(T) || !T.can_traverse_safely(src) || !check_dodge_turf(T) || retainer_special_warning(T))
			continue
		var/distance = get_dist(T, L)
		if((!retreat && distance > 1) || (retreat && distance <= 1))
			continue
		var/score = retainer_flank_score(T, L)
		if(score > best_score)
			best = T
			best_score = score
	if(best && retainer_combat_step(get_dir(src, best)))
		face_atom(L)
		return TRUE
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_press_melee(mob/living/L)
	if(!should_target(L) || L.z != z)
		back_to_idle()
		return TRUE
	if(IsDeadOrIncap() || is_swinging())
		return TRUE
	retainer_update_wall()
	if(Adjacent(L))
		retainer_walk_intent()
		clear_path()
		retainer_pursuit_until = world.time + 18 SECONDS
		retainer_pursuit_turf = get_turf(src)
		face_atom(L)
		if(monkey_attack(L))
			steps_moved_this_turn++
		else if(prob(40 + retainer_tier * 12))
			retainer_combat_footwork(L)
		return TRUE
	// Give up only after genuinely failing to make progress, not after 15 AI ticks.
	if(get_turf(src) != retainer_pursuit_turf)
		retainer_pursuit_turf = get_turf(src)
		retainer_pursuit_until = world.time + 18 SECONDS
	if(world.time >= retainer_pursuit_until)
		back_to_idle()
		return TRUE
	if(length(myPath) && pathfinding_target != L)
		clear_path()
	if(!length(myPath) && retainer_target_visible(L))
		if(world.time < next_retainer_combat_step)
			return TRUE
		if(retainer_combat_step(get_dir(src, L), TRUE))
			return TRUE
	validate_path()
	if(!length(myPath))
		start_pathing_to(L)
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_is_intruder(mob/living/carbon/human/H)
	// A ghosted or disconnected body can retain a key without an active player.
	if(!istype(H) || !H.client?.ckey || !retainer_contains(get_turf(H)) || !retainer_valid_target(H) || H.alpha == 0)
		return FALSE
	if(retainer_is_holder(H))
		return FALSE
	if(retainer_gate_hostile(H))
		return TRUE
	return !retainer_guest_allowed(H) && !retainer_gate_relief(H)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_guest_allowed(mob/living/carbon/human/H)
	var/guest_key = H.client?.ckey
	if(!guest_key)
		return FALSE
	var/guest_name = retainer_guests[guest_key]
	return guest_name && cmptext(guest_name, H.real_name)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_speaker_nearby(mob/living/carbon/human/H)
	return H && !QDELETED(H) && H.client && H.z == z && get_dist(src, H) <= 5 && H.stat == CONSCIOUS && !H.incapacitated() && stat == CONSCIOUS && !IsDeadOrIncap() && can_hear() && !client && retainer_ready && mode != NPC_AI_OFF

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_owned_by(mob/living/carbon/human/H)
	retainer_sync_holder()
	return !QDELETED(src) && retainer_speaker_nearby(H) && retainer_is_holder(H)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_normalize(message)
	return experimental_retainer_normalize(message)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_first_name(full_name)
	var/list/words = splittext(retainer_normalize(full_name), " ")
	return length(words) ? words[1] : ""

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_addressed(message)
	var/normalized = retainer_normalize(message)
	var/full_name = retainer_normalize(real_name)
	var/short_name = retainer_first_name(real_name)
	if(!length(full_name))
		return null
	var/static/regex/hail = regex(@"^(?:hey|hi|hello|hail|oi|good day|good morning|greetings) ", "i")
	var/without_hail = replacetext(normalized, hail, "")
	// Full name first, allowing "Gonzalo, hello", "hey Gonzalo" and "how are you, Gonzalo".
	for(var/call_name in list(full_name, short_name))
		if(!length(call_name))
			continue
		for(var/phrase in list(normalized, without_hail))
			if(cmptext(phrase, call_name))
				return ""
			if(cmptext(copytext(phrase, 1, length(call_name) + 2), "[call_name] "))
				return trim(copytext(phrase, length(call_name) + 2))
		var/name_start = length(normalized) - length(call_name)
		if(name_start > 1 && cmptext(copytext(normalized, name_start), " [call_name]"))
			return trim(copytext(normalized, 1, name_start))
	return null

/mob/living/carbon/human/species/human/northern/household_guard/Hear(message, atom/movable/speaker, datum/language/message_language, raw_message, radio_freq, list/spans, message_mode, original_message)
	. = ..()
	if(speaker == src || radio_freq || (message_mode && message_mode != MODE_WHISPER))
		return
	var/mob/living/carbon/human/H = speaker
	if(!istype(H) || !retainer_speaker_nearby(H))
		return
	if(message_mode == MODE_WHISPER && get_dist(src, H) > 1)
		return
	if(message_language && !(has_language(message_language) || check_language_hear(message_language)))
		return
	// Parse what was actually heard, not the pre-treatment message (slurring, unintelligible speech, etc).
	var/command = retainer_addressed(raw_message)
	if(isnull(command))
		var/cry = retainer_normalize(raw_message)
		if(retainer_profile == "archmage" && H.retainer_poly_inviter?.resolve() == src && (cry in list("i accept", "i decline", "i refuse")))
			command = cry
		else if((cry in list("help", "help me")) && retainer_is_holder(H))
			command = cry
		else
			return
	// Only recognized commands consume a cooldown, and greetings don't delay an owner's orders.
	// Let the original say finish reaching listeners before we reply.
	addtimer(CALLBACK(src, PROC_REF(retainer_handle_speech), H, command), 3)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_call_for_help(mob/living/carbon/human/H)
	if(!retainer_property_id || !retainer_contains(get_turf(H)) || world.time >= H.retainer_recent_fight_until)
		return
	var/mob/living/L = H.retainer_recent_opponent?.resolve()
	if(!istype(L) || !retainer_valid_target(L) || !retainer_target_visible(L) || !retainer_target_visible(H) || retainer_is_holder(L))
		return
	var/mob/living/carbon/human/species/human/northern/household_guard/G = L
	if(istype(G) && G.retainer_property_id == retainer_property_id)
		return
	// An explicit call for aid overrides the provocation rule for this fight.
	H.retainer_help_target = WEAKREF(L)
	H.retainer_help_until = world.time + 30 SECONDS
	if(L.retainer_provoked_by?.resolve() == H)
		L.retainer_provoked_by = null
		L.retainer_provoked_until = 0
	retainer_protect_household(H, L, retainer_property_id)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_answer(category, subject = null)
	var/dialogue_file = (category in list("repair_accepted", "repair_full", "repair_table", "repair_busy", "repair_bad", "repair_hold")) ? "strings/rt/retainers/maintenance.json" : retainer_dialogue_file
	var/list/lines = SShousing.get_retainer_dialogue(dialogue_file, category)
	if(!length(lines))
		return FALSE
	var/list/choices = lines.Copy()
	if(length(choices) > 1)
		choices -= retainer_last_lines[category]
	var/line = pick(choices)
	retainer_last_lines[category] = line
	if(istext(subject))
		line = replacetext(line, "%name%", subject)
		line = replacetext(line, "%guests%", subject)
	next_retainer_banter = world.time + rand(55 SECONDS, 110 SECONDS)
	say(line)
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_handle_speech(mob/living/carbon/human/H, command)
	if(!SShousing || !retainer_speaker_nearby(H))
		return
	var/static/regex/polite_start = regex(@"^(?:(?:can|could|would|will) you(?: please)? |please )", "i")
	var/static/regex/polite_end = regex(@"(?: please| for me| if you please)$", "i")
	command = retainer_normalize(replacetext(replacetext(command, polite_start, ""), polite_end, ""))
	if(retainer_profile == "archmage" && (retainer_mending_command(H, command) || retainer_poly_command(H, command) || retainer_travel_command(H, command)))
		return
	if(command in list("help", "help me"))
		if(retainer_owned_by(H))
			retainer_call_for_help(H)
		return
	var/category = length(command) ? SShousing.get_retainer_command_category(command) : "greeting"
	var/guest_name
	if(!category)
		// Orders with a character's name need an anchored pattern instead of a fixed phrase.
		var/static/regex/protect_person = regex(@"^(?:protect|escort|look after|watch over|keep safe) (.+)$", "i")
		var/static/regex/revoke_guest = regex(@"^(?:bar|ban|deny|forget|remove|revoke access for|stop letting|(?:do not|don't|dont|never|not) (?:allow|let|admit|permit|welcome)) (.+?)(?: (?:in|inside|through|out|away|to enter|from the guest list))?(?: (?:anymore|any more|from now on))?$", "i")
		var/static/regex/revoke_out = regex(@"^(?:keep|turn|send) (.+?) (?:out|away)(?: (?:anymore|any more|from now on))?$", "i")
		var/static/regex/allow_guest = regex(@"^(?:allow|let|admit|permit|welcome|grant entry to|give access to) (.+?)(?: (?:in|inside|through|pass|enter|come in|to enter|to come in|into the house|into the property))?$", "i")
		var/static/regex/add_guest = regex(@"^add (.+?) to (?:the )?guest list$", "i")
		var/static/regex/welcome_guest = regex(@"^(.+?) (?:is welcome|is allowed in|may enter|can come in)$", "i")
		if(protect_person.Find(command))
			category = "protect_person"
			guest_name = trim(protect_person.group[1])
		else if(revoke_guest.Find(command))
			category = "revoke_guest"
			guest_name = trim(revoke_guest.group[1])
		else if(revoke_out.Find(command))
			category = "revoke_guest"
			guest_name = trim(revoke_out.group[1])
		else if(allow_guest.Find(command))
			category = "allow_guest"
			guest_name = trim(allow_guest.group[1])
		else if(add_guest.Find(command))
			category = "allow_guest"
			guest_name = trim(add_guest.group[1])
		else if(welcome_guest.Find(command))
			category = "allow_guest"
			guest_name = trim(welcome_guest.group[1])
		else
			return

	if((category in list("target_practice", "cancel_practice")) && !retainer_ranged)
		return
	var/is_owner = retainer_owned_by(H)
	if(QDELETED(src))
		return
	var/is_public = (category in list("greeting", "status", "entry_request"))
	if(is_public || !is_owner)
		if(world.time < next_retainer_reply)
			return
		next_retainer_reply = world.time + 2 SECONDS
	else
		if(world.time < next_retainer_order)
			return
		next_retainer_order = world.time + 1 SECONDS

	switch(category)
		if("greeting")
			retainer_answer("greeting")
			return
		if("status")
			if(hydration <= HYDRATION_LEVEL_THIRSTY)
				retainer_answer("status_thirsty")
			else if(nutrition <= NUTRITION_LEVEL_HUNGRY)
				retainer_answer("status_hungry")
			else if(retainer_fatigue >= 60)
				retainer_answer("status_tired")
			else if(is_owner && retainer_wage_balance < 0)
				retainer_answer("wages_overdue")
			else if(retainer_morale <= 25)
				retainer_answer("morale_low")
			else
				retainer_answer("status_well")
			return
		if("entry_request")
			if(!retainer_gate_hostile(H) && (is_owner || retainer_guest_allowed(H) || retainer_gate_relief(H) || !retainer_watch_entry))
				if(is_owner || retainer_guest_allowed(H) || retainer_gate_relief(H))
					retainer_gate_request_entry(H)
				retainer_answer("entry_allowed")
			else
				retainer_answer("entry_denied")
			return

	if(!is_owner)
		retainer_answer(category == "apology" ? "apology_other" : "not_owner")
		return

	retainer_cancel_gate_edit()
	if(category in list("dismiss", "confirm_dismiss") && H.client?.ckey != retainer_holder)
		retainer_answer("not_owner")
		return

	if(category == "spar_stop" || (retainer_spar_partner && (category in list("stand_down", "return_post"))))
		retainer_end_spar("spar_cancelled")
		return
	if(retainer_spar_partner && !(category in list("wages", "apology", "dismiss", "confirm_dismiss")))
		retainer_answer("assignment_busy")
		return
	if(retainer_morale <= 25 && retainer_loyalty <= 35 && (category in list("spar_start", "target_practice", "patrol_point", "patrol_start", "follow", "protect_me", "protect_person")))
		retainer_answer("morale_refuse")
		return
	switch(category)
		if("gate_designate", "gate_remove")
			retainer_request_gate_edit(H, category == "gate_remove")
		if("gate_open", "gate_secure", "gate_resume")
			retainer_gate_order(category)
		if("wages")
			retainer_explain_wages(H)
		if("spar_start")
			retainer_start_spar(H)
		if("target_practice")
			retainer_cancel_patrol_edit()
			retainer_request_practice(H)
		if("patrol_point")
			retainer_request_patrol_point(H)
		if("patrol_start")
			retainer_start_patrol()
		if("patrol_clear")
			retainer_clear_patrol()
		if("follow")
			retainer_set_escort(H, FALSE)
		if("protect_me")
			retainer_set_escort(H, TRUE)
		if("protect_person")
			retainer_protect_named(guest_name)
		if("hold_position")
			retainer_hold_position()
		if("return_post")
			if(retainer_duty_idle() && retainer_reset_duty())
				retainer_answer("return_post")

		if("cancel_practice")
			retainer_cancel_practice()
			retainer_answer("practice_cancelled")
		if("apology")
			retainer_accept_apology(H)
		if("assign_post", "assign_provisions", "assign_bed")
			retainer_assign_point(H, category)
		if("dismiss")
			if(!retainer_contract_id)
				retainer_answer("not_contracted")
				return
			if(mode == NPC_AI_HUNT)
				retainer_answer("assignment_busy")
				return
			retainer_dismiss_until = world.time + 30 SECONDS
			retainer_answer("dismiss_confirm")
		if("confirm_dismiss")
			if(!retainer_contract_id || !retainer_dismiss_until || world.time > retainer_dismiss_until || mode == NPC_AI_HUNT)
				return
			if(!SShousing.end_retainer_contract(retainer_property_id, retainer_contract_id, "dismissed", FALSE))
				retainer_answer("assignment_failed")
				return
			retainer_contract_id = null
			retainer_answer("dismissed")
			qdel(src)
		if("watch_order")
			if(!retainer_watch_entry && !retainer_save_changes(list("watch" = TRUE)))
				return
			retainer_watch_entry = TRUE
			retainer_answer("watch_order")
		if("stand_down")
			// Orders to stand down must not override a guard defending himself from his employer.
			if(mode == NPC_AI_HUNT && retainer_defending_self && target == H && retainer_owner_strikes >= retainer_owner_strike_limit)
				retainer_answer("owner_stand_down_refused")
				return
			if(!retainer_save_changes(list("watch" = FALSE, "patrolling" = FALSE)))
				return
			retainer_watch_entry = FALSE
			retainer_warned = null
			retainer_coord_standdown_until = world.time + 20 SECONDS
			retainer_reset_duty(FALSE)
			retainer_cancel_practice()
			if(mode == NPC_AI_HUNT)
				back_to_idle()
			retainer_clear_encircle()
			retainer_alert_until = 0
			retainer_answer("stand_down")
		if("forget_guests")
			if(length(retainer_guests) && !retainer_save_changes(list("guests" = list())))
				return
			retainer_guests.Cut()
			retainer_warned = null
			retainer_answer("forget_guests")
		if("guest_list")
			var/list/names = list()
			for(var/guest_key in retainer_guests)
				names += retainer_guests[guest_key]
			if(length(names))
				retainer_answer("guest_list", english_list(names))
			else
				retainer_answer("guest_list_empty")
		if("allow_guest")
			if(length(guest_name))
				retainer_allow_guest(guest_name)
		if("revoke_guest")
			if(length(guest_name))
				retainer_revoke_guest(guest_name)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_allow_guest(guest_name)
	var/list/matches = list()
	// An owner can authorize a currently living character by their exact full name before they arrive.
	for(var/mob/living/carbon/human/H in GLOB.player_list)
		if(!H.ckey || retainer_is_holder(H) || H.stat == DEAD)
			continue
		if(cmptext(retainer_normalize(H.real_name), guest_name))
			matches += H
	// Given names alone are only enough when an unambiguous guest is present for an introduction.
	for(var/mob/living/carbon/human/H in view(6, src))
		if(!H.ckey || retainer_is_holder(H) || H.stat == DEAD || H.alpha == 0)
			continue
		if(cmptext(retainer_first_name(H.real_name), guest_name))
			matches |= H
	if(length(matches) > 1)
		retainer_answer("guest_ambiguous")
		return
	if(!length(matches))
		retainer_answer("guest_unknown")
		return
	var/mob/living/carbon/human/guest = matches[1]
	var/list/updated_guests = retainer_guests.Copy()
	updated_guests[guest.ckey] = guest.real_name
	if(!retainer_save_changes(list("guests" = updated_guests)))
		return
	retainer_guests = updated_guests
	if(retainer_warned == guest)
		retainer_warned = null
	if(target == guest)
		back_to_idle()
	retainer_answer("guest_allowed", guest.real_name)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_revoke_guest(guest_name)
	var/list/matches = list()
	var/list/first_name_matches = list()
	for(var/guest_key in retainer_guests)
		var/registered_name = retainer_guests[guest_key]
		if(cmptext(retainer_normalize(registered_name), guest_name))
			matches += guest_key
		else if(cmptext(retainer_first_name(registered_name), guest_name))
			first_name_matches += guest_key
	if(!length(matches))
		matches = first_name_matches
	if(length(matches) > 1)
		retainer_answer("guest_ambiguous")
		return
	if(!length(matches))
		retainer_answer("guest_not_listed")
		return
	var/guest_key = matches[1]
	var/registered_name = retainer_guests[guest_key]
	var/list/updated_guests = retainer_guests.Copy()
	updated_guests -= guest_key
	if(!retainer_save_changes(list("guests" = updated_guests)))
		return
	retainer_guests = updated_guests
	retainer_answer("guest_revoked", registered_name)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_save_changes(list/changes)
	if(SShousing.update_retainer_contract(src, changes))
		return TRUE
	retainer_answer("assignment_failed")
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_assign_point(mob/living/carbon/human/H, category)
	if(mode == NPC_AI_HUNT)
		retainer_answer("assignment_busy")
		return
	var/turf/T = get_turf(H)
	if(!retainer_contains(T))
		retainer_answer("assignment_outside")
		return
	if(category == "assign_bed")
		var/list/beds = list()
		for(var/obj/structure/bed/B in T)
			beds += B
		if(!length(beds))
			for(var/obj/structure/bed/B in range(1, H))
				if(retainer_contains(get_turf(B)))
					beds |= B
		if(length(beds) != 1)
			retainer_answer("assignment_bed_unclear")
			return
		T = get_turf(beds[1])
	else if(!SShousing.retainer_floor(T))
		retainer_answer("assignment_blocked")
		return
	var/list/coords = list(T.x, T.y, T.z)
	switch(category)
		if("assign_post")
			if(!retainer_save_changes(list("post" = coords, "patrolling" = FALSE)))
				return
			retainer_reset_duty(FALSE)
			retainer_post = T
			retainer_post_coords = coords
			clear_path()
			retainer_answer("post_assigned")
		if("assign_provisions")
			if(!retainer_save_changes(list("provisions" = coords)))
				return
			retainer_provision_coords = coords
			retainer_answer("provisions_assigned")
		if("assign_bed")
			if(!retainer_save_changes(list("bed" = coords)))
				return
			retainer_bed_coords = coords
			retainer_answer("bed_assigned")

/mob/living/carbon/human/species/human/northern/household_guard/death(gibbed, nocutscene = FALSE)
	. = ..()
	if(stat == DEAD)
		retainer_end_ejection()
		retainer_clear_nexus()
		retainer_repair_interrupt()
		retainer_destroy_bound_gear()
		retainer_end_spar()
		retainer_cancel_patrol_edit()
		retainer_clear_escort()
	if(stat == DEAD && retainer_contract_id)
		if(!gibbed && SShousing.retainer_defer_death(src))
			retainer_ready = FALSE
			retainer_cancel_aim()
			clear_path()
			return
		SShousing.end_retainer_contract(retainer_property_id, retainer_contract_id, "died", FALSE)
		retainer_contract_id = null
		retainer_ready = FALSE
		retainer_watch_entry = FALSE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_track_issued_kit()
	var/list/kit = experimental_retainer_kit(retainer_profile)
	var/list/equipment = get_equipped_items(TRUE) + held_items
	var/list/slots = islist(retainer_kit) ? retainer_kit : kit
	for(var/slot in slots)
		for(var/obj/item/I in equipment)
			if(I.type == kit[slot])
				retainer_issued_equipment[slot] = I
				break
	if(experimental_retainer_marksman(retainer_profile))
		var/obj/item/B = get_item_by_slot(SLOT_BACK_R)
		var/obj/item/Q = get_item_by_slot(SLOT_BELT_L)
		var/obj/item/belt_item = get_item_by_slot(SLOT_BELT)
		if(istype(belt_item, /obj/item/storage/belt/rogue/leather))
			retainer_issued_equipment["belt"] = belt_item
		if(("backr" in slots) && (B && experimental_retainer_ranged_type(B.type, retainer_profile)))
			retainer_issued_equipment["backr"] = B
		if(("beltl" in slots) && istype(Q, /obj/item/quiver))
			retainer_issued_equipment["beltl"] = Q

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_snapshot_roundend()
	retainer_end_ejection()
	retainer_repair_interrupt()
	retainer_end_spar()
	retainer_cancel_patrol_edit()
	retainer_clear_escort()
	retainer_cancel_practice()
	retainer_cancel_aim()
	retainer_roundend_turf = get_turf(src)
	retainer_roundend_equipment = list()
	for(var/obj/item/I in held_items)
		if(I.loc == src && !QDELETED(I))
			retainer_roundend_equipment += I

// Game over stuns everyone. Only count the actual items held at that moment,
// still on the same turf when we save, never gear lost earlier in the round.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_roundend_dropped(obj/item/I)
	return I && !QDELETED(I) && retainer_roundend_turf && (I in retainer_roundend_equipment) && I.loc == retainer_roundend_turf && !I.experimental_can_persist_in_property()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_current_kit()
	retainer_record_worn_clothing()
	var/list/remaining = list()
	for(var/slot in retainer_issued_equipment)
		var/obj/item/I = retainer_issued_equipment[slot]
		if(!I || QDELETED(I) || I.obj_destroyed)
			continue
		if(I.loc == src || retainer_roundend_dropped(I) || (retainer_rest_equipment && (I in retainer_rest_equipment) && I.loc == retainer_rest_turf && retainer_contains(retainer_rest_turf) && !I.experimental_can_persist_in_property()))
			remaining += slot
	return remaining

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_current_appearance()
	var/list/appearance = list()
	for(var/field in experimental_retainer_appearance_fields())
		if(istext(vars[field]) && length(vars[field]) <= 120)
			appearance[field] = vars[field]
	return appearance

/mob/living/carbon/human/species/human/northern/household_guard/start_pathing_to(new_target)
	if(world.time < next_retainer_path || !retainer_combat_turf(get_turf(new_target)))
		return FALSE
	next_retainer_path = world.time + (mode == NPC_AI_HUNT ? 1 SECONDS : 3 SECONDS)
	. = ..()
	if(.)
		for(var/turf/T as anything in myPath)
			if(!retainer_combat_turf(T))
				clear_path()
				return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/move_along_path()
	if(mode == NPC_AI_HUNT && !retainer_valid_target(target, retainer_defending_self && !retainer_defending_household))
		back_to_idle()
		return 0
	for(var/turf/T as anything in myPath)
		if(!retainer_combat_turf(T))
			clear_path()
			return 0
	var/old_target = pathfinding_target
	var/moved = 0
	var/steps_to_take = maxStepsTick - steps_moved_this_turn
	for(var/i in 1 to steps_to_take)
		if(!length(myPath) || pathfinding_target != old_target || !validate_path())
			break
		if(mode == NPC_AI_HUNT && !retainer_valid_target(target, retainer_defending_self && !retainer_defending_household))
			back_to_idle()
			break
		if(ismovable(pathfinding_target) && z == pathfinding_target.z && Adjacent(pathfinding_target))
			clear_path()
			break
		if(!(mobility_flags & MOBILITY_MOVE) || IsDeadOrIncap() || IsStandingStill() || is_move_blocked_by_grab() || is_swinging())
			break
		var/turf/T = myPath[1]
		if(T == get_turf(src))
			myPath.Cut(1, 2)
			continue
		var/direction = get_dir(src, T)
		var/turf/next_step = get_step(src, direction)
		// Keep normal staircase travel, but don't jump gaps or climb furniture.
		if(T.z != z)
			var/obj/structure/stairs/stairs = locate() in get_turf(src)
			if(!stairs)
				clear_path()
				break
			direction = T.z > z ? stairs.dir : GLOB.reverse_dir[stairs.dir]
			next_step = stairs.get_target_loc(direction)
		if(!next_step || next_step != T || !T.can_traverse_safely(src))
			clear_path()
			break
		retainer_update_wall(T)
		retainer_set_stride(direction, ((mode == NPC_AI_HUNT && pathfinding_target == target) || retainer_gate_task) && T.z == z)
		var/delay = cached_multiplicative_slowdown
		step(src, direction, delay)
		if(get_turf(src) != T)
			retainer_walk_intent()
			// A diagonal around a corner may need to be two cardinal steps.
			if(T.z == z && NSCOMPONENT(direction) && EWCOMPONENT(direction))
				var/turf/before_step = get_turf(src)
				for(var/side in shuffle(list(NSCOMPONENT(direction), EWCOMPONENT(direction))))
					var/turf/side_turf = get_step(src, side)
					if(!side_turf || !retainer_combat_turf(side_turf) || !side_turf.can_traverse_safely(src) || !check_dodge_turf(side_turf))
						continue
					step(src, side, cached_multiplicative_slowdown)
					if(get_turf(src) != before_step)
						break
				if(get_turf(src) != before_step)
					pathing_frustration = 0
					moved++
					sleep(max(world.tick_lag, cached_multiplicative_slowdown))
					continue
			pathing_frustration++
			// A door may still be opening, or an ally might be moving out of the way.
			if(pathing_frustration >= 3)
				clear_path()
				next_retainer_path = max(next_retainer_path, world.time + 0.5 SECONDS)
			break
		if(length(myPath) && myPath[1] == T)
			myPath.Cut(1, 2)
		pathing_frustration = 0
		moved++
		retainer_update_wall()
		sleep(max(world.tick_lag, delay))
	return moved

/mob/living/carbon/human/species/human/northern/household_guard/Move(NewLoc, direct, glide_size_override)
	if(ai_currently_active && !client && retainer_ready && !throwing && !force_moving)
		var/turf/destination = get_turf(NewLoc)
		if(!retainer_combat_turf(destination))
			return FALSE
		if(mode == NPC_AI_HUNT && !retainer_gate_task && retainer_hold_turf && retainer_horizontal_distance(retainer_hold_turf, destination) > 2 && retainer_horizontal_distance(retainer_hold_turf, destination) >= retainer_horizontal_distance(retainer_hold_turf, src))
			return FALSE
		if(m_intent == MOVE_INTENT_RUN && !retainer_can_sprint(direct ? direct : get_dir(src, destination)))
			retainer_walk_intent()
		if(isturf(NewLoc) && destination.z == z && get_dist(src, destination) == 1 && (mobility_flags & MOBILITY_MOVE) && !IsDeadOrIncap() && !is_move_blocked_by_grab())
			if(!destination.can_traverse_safely(src) || !retainer_clear_corner(get_dir(src, destination)))
				return FALSE
			for(var/obj/structure/mineral_door/D in destination)
				if(D.density)
					retainer_walk_intent()
					D.retainer_open_for(src)
			if(!retainer_move_tile_clear(destination))
				return FALSE
	return ..()

/mob/living/carbon/human/species/human/northern/household_guard/MobBump(mob/M)
	// Someone can step into our path after it was checked. Don't charge them.
	if(!client && retainer_ready && ai_currently_active && !throwing && !force_moving && isliving(M))
		retainer_walk_intent()
		return TRUE
	return ..()

// Do not arm ourselves with somebody else's belongings when disarmed.
/mob/living/carbon/human/species/human/northern/household_guard/equip_item(obj/item/I)
	if(!I || QDELETED(I))
		return FALSE
	if(I.loc == src)
		return TRUE
	if(!isturf(I.loc) || !retainer_contains(get_turf(I)) || (get_turf(src) != I.loc && !Adjacent(I)))
		return FALSE
	for(var/slot in list("r_hand", "l_hand", "backr"))
		if(retainer_issued_equipment[slot] == I || retainer_donated_equipment[slot] == I)
			return retainer_equip_in_slot(I, slot)
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/npc_try_jump(force = FALSE)
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/npc_try_jump_to(atom/jump_destination)
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/npc_try_backstep()
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/monkey_attack(mob/living/L)
	if(!retainer_valid_target(L, retainer_defending_self && !retainer_defending_household) || world.time < next_retainer_attack)
		return FALSE
	// Hold the line rather than spend the last of our stamina swinging.
	if(retainer_tactics() == -1 && max_stamina && stamina / max_stamina >= 0.55)
		face_atom(L)
		return FALSE
	. = ..()
	if(.)
		retainer_eject_hit = WEAKREF(L)
		retainer_eject_hit_until = world.time + 15 SECONDS
	if(. && retainer_fatigue >= 80)
		next_retainer_attack = world.time + 2 SECONDS

/mob/living/carbon/human/species/human/northern/household_guard/do_best_melee_attack(mob/living/victim)
	if(retainer_try_tactical_attack(victim))
		return TRUE
	// Exploit the opening using ordinary weapon intents and the ordinary attack chain.
	if(retainer_tactics() == 1 && should_target(victim) && Adjacent(victim) && retainer_target_visible(victim) && retainer_enemy_open(victim) && !IsDeadOrIncap() && !is_swinging() && !has_status_effect(/datum/status_effect/debuff/clickcd) && !HAS_TRAIT(src, TRAIT_PACIFISM))
		var/obj/item/rogueweapon/W = get_active_held_item()
		if(istype(W) && !W.obj_broken && (!W.twohands_required || W.wielded) && !victim.has_status_effect(/datum/status_effect/buff/clash))
			var/best = 0
			var/best_score = -INFINITY
			var/index = 0
			for(var/datum/intent/I as anything in possible_a_intents)
				index++
				if(I.no_attack || I.tranged || I.cleave || get_dist(src, victim) > I.reach)
					continue
				var/score = I.damfactor * 15 - I.swingdelay * 2 - I.releasedrain
				if(score > best_score)
					best = index
					best_score = score
			if(best)
				rog_intent_change(best)
				used_intent = a_intent
				W.melee_attack_chain(src, victim)
				return TRUE
	return ..()

/mob/living/carbon/human/species/human/northern/household_guard/Life()
	retainer_sync_nexus()
	if(!client && retainer_ready && mode != NPC_AI_OFF)
		// Native human Life skips dormant NPCs. Charge normal hunger/thirst on wake, not every sleeping tick.
		if(mode == NPC_AI_SLEEP)
			if(isnull(retainer_dormant_since))
				retainer_dormant_since = world.time
		else if(!isnull(retainer_dormant_since))
			var/missed_ticks = max(0, (world.time - retainer_dormant_since) / max(1, SSmobs.wait))
			adjust_nutrition(-HUNGER_FACTOR * missed_ticks)
			adjust_hydration(-HUNGER_FACTOR * missed_ticks)
			retainer_dormant_since = null
		if(mode != NPC_AI_SLEEP || retainer_rest_until)
			retainer_update_rest()
			if(retainer_service_tick())
				return
	. = ..()
	if(!client && retainer_ready && retainer_rest_equipment && !retainer_rest_until)
		retainer_recover_rest_gear()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_update_rest()
	var/elapsed = max(0, world.time - retainer_last_rest_check)
	retainer_last_rest_check = world.time
	if(retainer_rest_until)
		if(QDELETED(retainer_rest_bed) || buckled != retainer_rest_bed || !IsSleeping())
			retainer_end_rest()
			return
		// A full minute in bed recovers about half an hour on watch.
		retainer_fatigue = max(0, retainer_fatigue - elapsed / (1 SECONDS))
		energy_add(elapsed / (1 SECONDS) * 5)
		if(world.time >= retainer_rest_until || retainer_fatigue <= 5)
			retainer_end_rest()
		return
	retainer_fatigue = min(100, retainer_fatigue + elapsed / (30 SECONDS))

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_end_rest()
	if(retainer_rest_bed && buckled == retainer_rest_bed)
		retainer_rest_bed.unbuckle_mob(src, force = TRUE)
	retainer_rest_until = 0
	retainer_rest_bed = null
	SetSleeping(0)
	retainer_recover_until = world.time + 8 SECONDS
	retainer_recover_rest_gear()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_recover_rest_gear()
	if(!retainer_rest_equipment || retainer_rest_until || IsSleeping() || stat == DEAD)
		return
	var/waiting = FALSE
	var/missing = FALSE
	for(var/i in 1 to length(retainer_rest_equipment))
		var/obj/item/I = retainer_rest_equipment[i]
		if(isnull(I))
			continue
		if(!QDELETED(I) && I.loc == src)
			continue
		if(QDELETED(I) || I.loc != retainer_rest_turf || !retainer_contains(retainer_rest_turf) || !retainer_contains(get_turf(src)) || (get_turf(src) != retainer_rest_turf && !Adjacent(I)))
			missing = TRUE
			continue
		if(!IsDeadOrIncap() && (mobility_flags & MOBILITY_PICKUP) && !I.anchored && put_in_hand(I, i))
			visible_message(span_notice("[src] picks up [I]."))
			continue
		if(world.time < retainer_recover_until)
			waiting = TRUE
		else
			missing = TRUE
	if(waiting)
		return
	retainer_rest_equipment = null
	retainer_rest_turf = null
	retainer_recover_until = 0
	if(missing)
		retainer_answer("rest_gear_missing")

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_bed_free(obj/structure/bed/B)
	if(!B || QDELETED(B) || !retainer_contains(get_turf(B)) || length(B.buckled_mobs))
		return FALSE
	for(var/mob/living/L in get_turf(B))
		if(L != src)
			return FALSE
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_find_bed()
	if(islist(retainer_bed_coords))
		var/turf/assigned_bed = experimental_retainer_turf(retainer_bed_coords)
		if(!retainer_contains(assigned_bed))
			return null
		for(var/obj/structure/bed/B in assigned_bed)
			if(retainer_bed_free(B))
				return B
		return null
	var/list/territory = retainer_property_id ? SShousing.get_property_turfs(retainer_property_id) : range(3, retainer_post)
	var/obj/structure/bed/closest
	for(var/turf/T as anything in territory)
		if(!isturf(T) || !retainer_contains(T))
			continue
		for(var/obj/structure/bed/B in T)
			if(retainer_bed_free(B) && (!closest || get_dist(src, B) < get_dist(src, closest)))
				closest = B
	return closest

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_food_valid(obj/item/reagent_containers/food/snacks/F)
	return F?.reagents?.total_volume && F.get_nutrition() > 0 && !(F.eat_effect in list(/datum/status_effect/debuff/rotfood, /datum/status_effect/debuff/burnedfood, /datum/status_effect/debuff/uncookedfood)) && F.canconsume(src, src, TRUE)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_water_valid(obj/item/reagent_containers/glass/G)
	if(!G?.reagents?.total_volume || !G.is_drainable() || !G.canconsume(src, src, TRUE))
		return FALSE
	return G.reagents.get_reagent_amount(/datum/reagent/water) == G.reagents.total_volume

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_provision_spot(turf/T)
	if(!retainer_contains(T))
		return FALSE
	if(islist(retainer_provision_coords))
		return T == experimental_retainer_turf(retainer_provision_coords)
	if(T in SShousing.retainer_provisions)
		return TRUE
	if(T != retainer_post)
		return FALSE
	for(var/turf/P as anything in SShousing.retainer_provisions)
		if(retainer_contains(P))
			return FALSE
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_find_provisions(thirsty)
	var/obj/structure/estate_provision_drawer/D = SShousing.live_estate_provisions[retainer_property_id]
	if(world.time >= next_retainer_drawer_retry && D?.provision_retainer_allowed(src) && (thirsty || D.provision_food_slot()))
		return D
	// Fall back to loose provisions at the designated spot, never food from pockets or ordinary storage.
	var/list/spots = list()
	if(islist(retainer_provision_coords))
		var/turf/assigned = experimental_retainer_turf(retainer_provision_coords)
		if(!retainer_contains(assigned))
			return null
		spots += assigned
	else
		for(var/turf/T as anything in SShousing.retainer_provisions)
			if(retainer_contains(T))
				spots |= T
		if(!length(spots))
			spots += retainer_post
	for(var/turf/T as anything in spots)
		if(!T || !retainer_contains(T))
			continue
		if(thirsty)
			for(var/obj/item/reagent_containers/glass/G in T)
				if(retainer_water_valid(G))
					return G
		else
			for(var/obj/item/reagent_containers/food/snacks/F in T)
				if(retainer_food_valid(F))
					return F
	return null

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_do_errand()
	if(world.time > retainer_errand_until || !retainer_errand || QDELETED(retainer_errand) || !isturf(retainer_errand.loc) || !retainer_contains(get_turf(retainer_errand)))
		if(istype(retainer_errand, /obj/structure/estate_provision_drawer))
			next_retainer_drawer_retry = world.time + 30 SECONDS
		retainer_errand = null
		clear_path()
		return FALSE
	retainer_holster_weapons()
	if(!Adjacent(retainer_errand) && get_turf(src) != get_turf(retainer_errand))
		if(!length(myPath))
			if(!start_pathing_to(retainer_errand))
				if(istype(retainer_errand, /obj/structure/estate_provision_drawer))
					next_retainer_drawer_retry = world.time + 30 SECONDS
				retainer_errand = null
				clear_path()
				return FALSE
		return TRUE
	clear_path()
	if(istype(retainer_errand, /obj/structure/estate_provision_drawer))
		var/obj/structure/estate_provision_drawer/D = retainer_errand
		retainer_errand = null
		if(D.provision_retainer_use(src))
			return TRUE
		next_retainer_drawer_retry = world.time + 30 SECONDS
		return FALSE
	if(istype(retainer_errand, /obj/structure/bed))
		var/obj/structure/bed/B = retainer_errand
		retainer_errand = null
		if(!retainer_bed_free(B))
			return FALSE
		if(get_turf(src) != get_turf(B))
			step_towards(src, B)
		if(get_turf(src) != get_turf(B) || !retainer_bed_free(B))
			return FALSE
		// Buckling or falling asleep can drop the contents of both hands.
		retainer_rest_equipment = held_items.Copy()
		retainer_rest_turf = get_turf(B)
		if(!B.buckle_mob(src))
			retainer_rest_equipment = null
			retainer_rest_turf = null
			return FALSE
		visible_message(span_notice("[src] lies down for a while."))
		retainer_rest_bed = B
		retainer_rest_until = world.time + 75 SECONDS
		Sleeping(80 SECONDS)
		return TRUE
	if(istype(retainer_errand, /obj/item/reagent_containers/food/snacks))
		var/obj/item/reagent_containers/food/snacks/F = retainer_errand
		retainer_errand = null
		if(retainer_provision_spot(get_turf(F)) && retainer_food_valid(F))
			a_intent = INTENT_HELP
			cmode = FALSE
			F.attack(src, src)
			return TRUE
	if(istype(retainer_errand, /obj/item/reagent_containers/glass))
		var/obj/item/reagent_containers/glass/G = retainer_errand
		retainer_errand = null
		if(retainer_provision_spot(get_turf(G)) && retainer_water_valid(G))
			visible_message(span_notice("[src] takes a drink from [G]."))
			G.reagents.trans_to(src, min(5, G.reagents.total_volume), transfered_by = src, method = INGEST)
			return TRUE
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_banter()
	if(world.time < next_retainer_banter)
		return
	next_retainer_banter = world.time + rand(55 SECONDS, 110 SECONDS)
	var/has_listener = FALSE
	for(var/mob/living/L in hearers(5, src))
		if(L.client)
			has_listener = TRUE
			break
	if(!has_listener)
		return
	if(retainer_desert_at)
		retainer_answer("desert_warning")
	else if(hydration <= HYDRATION_LEVEL_THIRSTY)
		retainer_answer("idle_thirsty")
	else if(nutrition <= NUTRITION_LEVEL_HUNGRY)
		retainer_answer("idle_hungry")
	else if(retainer_fatigue >= 60)
		retainer_answer("idle_tired")
	else if(retainer_wage_balance < 0)
		retainer_answer("wages_overdue")
	else if(retainer_morale <= 25)
		retainer_answer("morale_low")
	else
		retainer_answer("idle")

/mob/living/carbon/human/species/human/northern/household_guard/npc_idle()
	cmode = FALSE
	wander = FALSE
	if(retainer_rest_equipment)
		// Give ourselves a chance to stand and collect our kit before leaving the bed.
		return
	if(retainer_recover_combat_gear())
		return
	if(retainer_warned)
		retainer_draw_weapons()
		if(!QDELETED(retainer_warned))
			face_atom(retainer_warned)
		return
	if(!retainer_contains(get_turf(src)) && retainer_chase_anchor)
		retainer_draw_weapons()
		retainer_return_from_chase()
		return
	if(retainer_chase_anchor && retainer_contains(get_turf(src)))
		retainer_chase_anchor = null
	if(world.time < retainer_alert_until)
		retainer_draw_weapons()
		if(retainer_escort_target || retainer_hold_turf)
			retainer_duty_move()
		else
			clear_path()
		return
	else
		if(retainer_errand)
			if(retainer_do_errand())
				return
		if(world.time >= next_retainer_needs)
			next_retainer_needs = world.time + 15 SECONDS
			retainer_errand_until = world.time + 30 SECONDS
			if(hydration <= HYDRATION_LEVEL_SMALLTHIRST)
				retainer_errand = retainer_find_provisions(TRUE)
			if(!retainer_errand && nutrition <= NUTRITION_LEVEL_HUNGRY + 100)
				retainer_errand = retainer_find_provisions(FALSE)
			if(!retainer_errand && retainer_fatigue >= 60)
				retainer_errand = retainer_find_bed()
			if(retainer_errand)
				clear_path()
				if(retainer_do_errand())
					return
		retainer_holster_weapons()
		if(retainer_maintenance_tick())
			return
	if(retainer_duty_move())
		retainer_banter()
		return
	if(retainer_post && get_turf(src) != retainer_post && !length(myPath) && (mobility_flags & MOBILITY_MOVE))
		if(Adjacent(retainer_post))
			step_towards(src, retainer_post)
		else
			start_pathing_to(retainer_post)
	retainer_banter()

/mob/living/carbon/human/species/human/northern/household_guard/tier_one
	retainer_tier = 1

/mob/living/carbon/human/species/human/northern/household_guard/tier_two
	retainer_tier = 2

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/veteran
	retainer_profile = "veteran"
	retainer_job_title = "Household Veteran"
	retainer_dialogue_file = "strings/rt/retainers/veteran.json"
	dodgetime = 2 SECONDS

/datum/outfit/job/roguetown/human/species/human/northern/household_guard/pre_equip(mob/living/carbon/human/H)
	var/mob/living/carbon/human/species/human/northern/household_guard/G = H
	var/list/kit = experimental_retainer_kit(istype(G) ? G.retainer_profile : "watchman")
	var/list/slots = istype(G) && islist(G.retainer_kit) ? G.retainer_kit : kit
	for(var/slot in kit)
		vars[slot] = (slot in slots) ? kit[slot] : null
	var/veteran = istype(G) && G.retainer_profile == "veteran"
	var/huntsman = istype(G) && experimental_retainer_marksman(G.retainer_profile)
	var/knight = istype(G) && (G.retainer_profile in list("knight", "castellan", "paladin"))
	var/mage = istype(G) && experimental_retainer_mage(G.retainer_profile)
	if(huntsman && ("beltl" in slots) && !("belt" in slots))
		belt = /obj/item/storage/belt/rogue/leather
	if(huntsman && ("beltl" in slots) && experimental_retainer_quiver_type(G.retainer_saved_quiver_type, G.retainer_profile))
		beltl = G.retainer_saved_quiver_type
	H.STASTR = knight ? 15 : (veteran ? 13 : 11)
	H.STASPD = huntsman ? 12 : ((knight || veteran || mage) ? 11 : 10)
	H.STACON = knight ? 14 : (veteran ? 13 : (mage ? 12 : 11))
	H.STAWIL = mage ? 14 : (knight ? 13 : (veteran ? 12 : 11))
	H.STAPER = (huntsman || mage) ? 14 : (knight ? 12 : (veteran ? 11 : 10))
	H.STAINT = mage ? 15 : (knight ? 12 : 10)
	if(huntsman)
		H.adjust_skillrank(G.retainer_profile == "arbalist" ? /datum/skill/combat/crossbows : /datum/skill/combat/bows, 4, TRUE)
		H.adjust_skillrank(/datum/skill/combat/knives, 3, TRUE)
	if(mage)
		H.adjust_skillrank(/datum/skill/magic/arcane, 4, TRUE)
		H.adjust_skillrank(/datum/skill/combat/staves, 4, TRUE)
		H.adjust_skillrank(/datum/skill/combat/arcyne, 4, TRUE)
		H.adjust_skillrank(/datum/skill/misc/reading, 4, TRUE)
	if(knight)
		H.adjust_skillrank(/datum/skill/combat/axes, 4, TRUE)
		H.adjust_skillrank(/datum/skill/combat/maces, 4, TRUE)
		H.adjust_skillrank(/datum/skill/combat/polearms, 4, TRUE)
		H.adjust_skillrank(/datum/skill/combat/knives, 3, TRUE)
		H.adjust_skillrank(/datum/skill/misc/athletics, 4, TRUE)
	if(veteran)
		H.adjust_skillrank(/datum/skill/misc/athletics, 4, TRUE)
	H.adjust_skillrank(/datum/skill/combat/swords, mage ? 1 : (knight ? 5 : (veteran ? 4 : 3)), TRUE)
	H.adjust_skillrank(/datum/skill/combat/shields, (huntsman || mage) ? 1 : (veteran ? 4 : 3), TRUE)
	H.adjust_skillrank(/datum/skill/combat/unarmed, (knight || veteran) ? 3 : 2, TRUE)
	H.adjust_skillrank(/datum/skill/combat/wrestling, knight ? 4 : (veteran ? 3 : 2), TRUE)
	H.adjust_skillrank(/datum/skill/misc/swimming, 1, TRUE)
	H.adjust_skillrank(/datum/skill/misc/climbing, 1, TRUE)
	if(istype(G) && G.retainer_tier == 4)
		switch(G.retainer_profile)
			if("castellan")
				H.STASTR = 16
				H.STASPD = 13
				H.STACON = 16
				H.STAWIL = 15
				H.STAPER = 14
				H.STAINT = 13
				H.adjust_skillrank(/datum/skill/combat/axes, 2, TRUE)
				H.adjust_skillrank(/datum/skill/combat/swords, 1, TRUE)
				H.adjust_skillrank(/datum/skill/combat/polearms, 2, TRUE)
			if("paladin")
				H.STASTR = 15
				H.STASPD = 12
				H.STACON = 17
				H.STAWIL = 17
				H.STAPER = 12
				H.STAINT = 13
				H.adjust_skillrank(/datum/skill/combat/maces, 2, TRUE)
				H.adjust_skillrank(/datum/skill/combat/shields, 3, TRUE)
				H.adjust_skillrank(/datum/skill/magic/holy, 5, TRUE)
			if("arbalist")
				H.STASTR = 13
				H.STASPD = 14
				H.STACON = 13
				H.STAWIL = 14
				H.STAPER = 17
				H.STAINT = 13
				H.adjust_skillrank(/datum/skill/combat/crossbows, 2, TRUE)
				H.adjust_skillrank(/datum/skill/combat/knives, 2, TRUE)
			if("archmage")
				H.STASTR = 11
				H.STASPD = 11
				H.STACON = 13
				H.STAWIL = 17
				H.STAPER = 16
				H.STAINT = 18
				H.adjust_skillrank(/datum/skill/magic/arcane, 2, TRUE)
				H.adjust_skillrank(/datum/skill/combat/staves, 1, TRUE)
				H.adjust_skillrank(/datum/skill/combat/arcyne, 2, TRUE)
				H.adjust_skillrank(/datum/skill/misc/reading, 2, TRUE)

// Equipment is handed over through the normal offer intent. No inventory menu or direct attack needed.
/mob/living/carbon/human/offer_item(mob/living/offered_to, obj/offered_item)
	var/mob/living/carbon/human/species/human/northern/household_guard/G = offered_to
	var/obj/item/I = offered_item
	if(!istype(G) || G.client || !istype(I) || !(istype(I, /obj/item/roguecoin) || istype(I, /obj/item/repair_kit) || istype(I, /obj/item/clothing) || istype(I, /obj/item/rogueweapon) || (experimental_retainer_marksman(G.retainer_profile) && ((istype(I, /obj/item/gun/ballistic/revolver/grenadelauncher/bow) || istype(I, /obj/item/gun/ballistic/revolver/grenadelauncher/crossbow/arbalest)) || istype(I, /obj/item/ammo_casing/caseless/rogue) || istype(I, /obj/item/quiver)))))
		return ..()
	if(COOLDOWN_TIMELEFT(src, offer_cooldown))
		return ..()
	if(I.loc != src || !get_held_index_of_item(I) || !Adjacent(G))
		return FALSE
	if(offered_item_ref)
		stop_offering_item()
	COOLDOWN_START(src, offer_cooldown, 1 SECONDS)
	if(istype(I, /obj/item/roguecoin))
		return G.retainer_offer_wages(src, I)
	if(istype(I, /obj/item/repair_kit))
		return G.retainer_offer_repair_kit(src, I)
	return G.retainer_offer_equipment(src, I)

/proc/experimental_retainer_equipment_slots()
	var/static/list/slots = list(
		"shirt" = SLOT_SHIRT,
		"armor" = SLOT_ARMOR,
		"glasses" = SLOT_GLASSES,
		"pants" = SLOT_PANTS,
		"head" = SLOT_HEAD,
		"neck" = SLOT_NECK,
		"gloves" = SLOT_GLOVES,
		"wrists" = SLOT_WRISTS,
		"shoes" = SLOT_SHOES,
		"cloak" = SLOT_CLOAK,
		"mask" = SLOT_WEAR_MASK,
		"ring" = SLOT_RING,
		"backr" = SLOT_BACK_R,
		"r_hand" = -2,
		"l_hand" = -1
	)
	return slots

/proc/experimental_retainer_ring_value(obj/item/I)
	switch(I.type)
		if(/obj/item/clothing/ring/statamythortz)
			return 2
		if(/obj/item/clothing/ring/statgemerald, /obj/item/clothing/ring/statrontz)
			return 3
		if(/obj/item/clothing/ring/statonyx)
			return 4
		if(/obj/item/clothing/ring/dragon_ring)
			return 12
		if(/obj/item/clothing/ring/statdorpel)
			return 100 // Omnipotence also grants infinite stamina.
	return 0

/proc/experimental_retainer_material_value(obj/item/I)
	switch(I.smeltresult)
		if(/obj/item/ingot/blacksteel)
			return 5
		if(/obj/item/ingot/steel, /obj/item/ingot/steelholy)
			return 4
		if(/obj/item/ingot/iron, /obj/item/ingot/silver, /obj/item/ingot/silverblessed)
			return 3
		if(/obj/item/ingot/gold, /obj/item/ingot/bronze)
			return 2
		if(/obj/item/ash)
			if(istype(I, /obj/item/rogueweapon/shield))
				return 1
	var/obj/item/clothing/C = I
	if(istype(C) && C.material_category == ARMOR_MAT_LEATHER)
		return 1
	return 0

// Town stamps are checked only on incoming donations, never on a retainer's
// own bound gear or contract restoration (both deliberately apply the stamp).
/proc/experimental_retainer_unstamped_donation(obj/item/I)
	if(QDELETED(I))
		return FALSE
	for(var/obj/item/part in I.GetAllContents(/obj/item))
		if(part.atc_sealed)
			return FALSE
	return TRUE

// Material, rather than a player-editable name, determines the allowance.
// Include the blacksteel religious ornaments and bracers that smelt as steel.
/proc/experimental_retainer_blacksteel_category(obj/item/I)
	if(QDELETED(I) || I.obj_destroyed)
		return null
	if(istype(I, /obj/item/clothing))
		if(I.smeltresult == /obj/item/ingot/blacksteel || istype(I, /obj/item/clothing/head/roguetown/helmet/blacksteel) || istype(I, /obj/item/clothing/wrists/roguetown/bracers/psythorns) || istype(I, /obj/item/clothing/wrists/roguetown/bracers/arbiter))
			return "armor"
	else if(I.smeltresult == /obj/item/ingot/blacksteel && (istype(I, /obj/item/rogueweapon) || istype(I, /obj/item/gun)))
		return "weapon"
	return null

// Count owned pieces even when disarmed, holstered or set aside for sleep.
// A replacement may retire the previous piece in that same equipment slot.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_blacksteel_allowed(obj/item/incoming, slot = null, obj/item/old = null)
	if(QDELETED(incoming))
		return FALSE
	var/list/items = GetAllContents(/obj/item) | retainer_bound_items
	if(slot)
		var/obj/item/previous = retainer_donated_equipment[slot]
		if(!previous)
			previous = retainer_issued_equipment[slot]
		if(!QDELETED(previous))
			items -= previous.GetAllContents(/obj/item)
	if(!QDELETED(old))
		items -= old.GetAllContents(/obj/item)
	items |= incoming.GetAllContents(/obj/item)
	var/armor_count = 0
	var/weapon_count = 0
	for(var/obj/item/I as anything in items)
		switch(experimental_retainer_blacksteel_category(I))
			if("armor")
				if(++armor_count > 1)
					return FALSE
			if("weapon")
				if(++weapon_count > 1)
					return FALSE
	return TRUE

/proc/experimental_retainer_equipment_value(obj/item/I, two_handed = FALSE, mage_implement = FALSE)
	if(!I || QDELETED(I) || I.obj_broken || I.obj_destroyed)
		return 0
	if(istype(I, /obj/item/clothing/ring))
		return experimental_retainer_ring_value(I)
	var/obj/item/gun/ballistic/revolver/grenadelauncher/B = I
	if(istype(B))
		return (B.damfactor * 100 + B.accfactor * 50) * 10000 + B.item_quality * 100 + CLAMP(B.obj_integrity, 0, 100)
	if(mage_implement && istype(I, /obj/item/rogueweapon/woodstaff/implement))
		var/obj/item/rogueweapon/woodstaff/implement/staff = I
		if(staff.implement_tier <= 0)
			return 0
		return staff.implement_tier * 1000000 + staff.implement_refund * 100000 + (staff.item_quality - ITEM_QUALITY_LOOTED) * 1000 + CLAMP(staff.obj_integrity, 0, 999)
	var/material = experimental_retainer_material_value(I)
	if(!material)
		return 0
	var/protection = 0
	var/obj/item/clothing/C = I
	if(istype(C))
		if(C.armor)
			protection = C.armor.slash + C.armor.stab + C.armor.blunt + C.armor.piercing
	else if(istype(I, /obj/item/rogueweapon/shield))
		var/obj/item/rogueweapon/shield/S = I
		protection = S.coverage + S.wdefense * 2
	else if(istype(I, /obj/item/rogueweapon))
		protection = (two_handed ? max(I.force, I.force_wielded) : I.force) + I.wdefense * 2
	if(protection <= 0)
		return 0
	// Metal first, then workmanship, useful protection/damage and finally condition.
	var/quality = I.has_item_quality ? I.item_quality : ITEM_QUALITY_STANDARD
	var/condition = I.max_integrity ? I.obj_integrity / I.max_integrity : 0
	return material * 1000000 + (quality - ITEM_QUALITY_LOOTED) * 10000 + CLAMP(protection, 0, 999) * 10 + CLAMP(condition, 0, 1)

/proc/experimental_retainer_equipment_matches(obj/item/I, slot)
	var/list/slots = experimental_retainer_equipment_slots()
	var/slot_id = slots[slot]
	if(!slot_id)
		return FALSE
	if(slot == "backr")
		return (istype(I, /obj/item/gun/ballistic/revolver/grenadelauncher/bow) || istype(I, /obj/item/gun/ballistic/revolver/grenadelauncher/crossbow/arbalest))
	if(slot == "l_hand")
		return istype(I, /obj/item/rogueweapon/shield)
	if(slot == "r_hand")
		return istype(I, /obj/item/rogueweapon) && !istype(I, /obj/item/rogueweapon/shield)
	return istype(I, /obj/item/clothing) && (I.slot_flags & slotdefine2slotbit(slot_id))

// Only the two native aesthetic containers, never bags, pockets or weapon storage.
/proc/experimental_retainer_aesthetic_storage(obj/item/I)
	var/obj/item/clothing/head/H = I
	if(istype(H) && H.attachment_component)
		var/datum/component/storage/concrete/roguetown/hat/S = H.GetComponent(H.attachment_component)
		if(istype(S))
			return S
	var/obj/item/clothing/suit/roguetown/armor/A = I
	if(istype(A) && A.attachment_component)
		var/datum/component/storage/concrete/roguetown/armor/S = A.GetComponent(A.attachment_component)
		if(istype(S))
			return S
	return null

/proc/experimental_retainer_is_decoration(datum/component/storage/concrete/roguetown/S, obj/item/clothing/C)
	if(!istype(C) || QDELETED(C) || length(C.contents) || C.armor?.stab > 0 || C.armor?.blunt > 0)
		return FALSE
	if(istype(S, /datum/component/storage/concrete/roguetown/hat))
		return !!(C.slot_flags & (ITEM_SLOT_HEAD|ITEM_SLOT_MASK|ITEM_SLOT_NECK))
	if(istype(S, /datum/component/storage/concrete/roguetown/armor))
		return !!(C.slot_flags & (ITEM_SLOT_CLOAK|ITEM_SLOT_ARMOR|ITEM_SLOT_SHIRT))
	return FALSE

// Native storage invokes this before an item is moved. Do not let a player
// attach something that the retainer is unable to serialize and restore.
/proc/experimental_retainer_aesthetic_insert_allowed(datum/component/storage/concrete/roguetown/S, obj/item/I, mob/user)
	var/obj/item/parent_item = S.parent
	var/mob/living/carbon/human/species/human/northern/household_guard/G = parent_item?.loc
	if(!istype(G))
		return TRUE
	if(!experimental_retainer_is_decoration(S, I) || G.retainer_equipment_rejection(I) || !experimental_retainer_valid_equipment("head", experimental_retainer_serialize_equipment(I)))
		return FALSE
	if(!G.retainer_blacksteel_allowed(I) || (user && !experimental_retainer_unstamped_donation(I)))
		return FALSE
	if(!user)
		return TRUE // contract restoration
	var/mob/living/carbon/human/H = user
	return istype(H) && H.client?.ckey == G.retainer_holder && G.retainer_owned_by(H) && G.Adjacent(H) && !G.cmode && !H.cmode && G.mode == NPC_AI_IDLE && !G.retainer_rest_until && G.retainer_contains(get_turf(H)) && G.retainer_contains(get_turf(G))

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_equipment_rejection(obj/item/I)
	if(!I || QDELETED(I) || I.anchored || I.obj_destroyed || !I.retainer_gear_accessible_to(src))
		return "gear_unfit"
	var/datum/component/cursed_item/curse = I.GetComponent(/datum/component/cursed_item)
	if(curse && (!curse.required_trait || !HAS_TRAIT(src, curse.required_trait)))
		return "gear_heretical"
	if(I.craft_blocked || (I.item_flags & (ABSTRACT|DROPDEL)) || HAS_TRAIT(I, TRAIT_NODROP) || HAS_TRAIT(I, TRAIT_NO_SELF_UNEQUIP) || I.GetComponent(/datum/component/conjured_item))
		return "gear_unfit"
	// Applied enchantments have their own mutable state; don't take them until we can save that state.
	if(I.GetComponent(/datum/component/magic_item) || I.GetComponent(/datum/component/enchanted_weapon) || I.GetComponent(/datum/component/skill_blessed))
		return "gear_unfit"
	var/obj/item/gun/ballistic/revolver/grenadelauncher/B = I
	if(istype(B))
		var/obj/item/gun/ballistic/revolver/grenadelauncher/bow/longbow = B
		if(!experimental_retainer_ranged_type(B.type, retainer_profile) || (istype(longbow) && longbow.heavy_bow && retainer_base_strength < 13))
			return "gear_training"
		if(B.get_ammo() || !(B.slot_flags & ITEM_SLOT_BACK))
			return "gear_unfit"
		return null
	if(length(I.contents))
		var/datum/component/storage/concrete/roguetown/S = experimental_retainer_aesthetic_storage(I)
		if(!S || length(I.contents) > 16)
			return "gear_unfit"
		for(var/atom/movable/A in I.contents)
			var/obj/item/clothing/decoration = A
			if(!experimental_retainer_is_decoration(S, decoration) || !(decoration in S.item_to_grid_coordinates))
				return "gear_unfit"
			var/rejection = retainer_equipment_rejection(decoration)
			if(rejection)
				return rejection
			if(!experimental_retainer_valid_equipment("head", experimental_retainer_serialize_equipment(decoration)))
				return "gear_unfit"
	var/obj/item/clothing/C = I
	if(istype(C))
		if(C.armor_class == ARMOR_CLASS_HEAVY && (retainer_tier == 1 || !HAS_TRAIT(src, TRAIT_HEAVYARMOR)))
			return "gear_training"
		if(C.armor_class == ARMOR_CLASS_MEDIUM && !HAS_TRAIT(src, TRAIT_MEDIUMARMOR) && !HAS_TRAIT(src, TRAIT_HEAVYARMOR))
			return "gear_training"
	else
		var/obj/item/rogueweapon/W = I
		if(experimental_retainer_mage(retainer_profile) && (!istype(W, /obj/item/rogueweapon/woodstaff/implement) || !W.base_implement_name || !W.implement_tier))
			return "gear_training"
		if((retainer_profile in list("knight", "castellan")) && istype(W, /obj/item/rogueweapon/shield))
			return "gear_training"
		if(!istype(W) || W.is_tool || (W.twohands_required && !experimental_retainer_twohanded(retainer_profile)) || W.minstr > retainer_base_strength || !W.associated_skill || get_skill_level(W.associated_skill) < SKILL_LEVEL_APPRENTICE)
			return "gear_training"
	return null

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_equipment_at(slot)
	var/list/slots = experimental_retainer_equipment_slots()
	var/slot_id = slots[slot]
	if(slot_id < 0)
		return get_item_for_held_index(-slot_id)
	return get_item_by_slot(slot_id)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_tracked_weapon(slot)
	if(slot != "r_hand" && slot != "l_hand")
		return null
	var/obj/item/I = retainer_donated_equipment[slot]
	if(!I)
		I = retainer_issued_equipment[slot]
	if(I && !QDELETED(I) && !I.obj_destroyed && I.loc == src)
		return I

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_holstered_weapon(slot)
	var/obj/item/I = retainer_tracked_weapon(slot)
	if(!I)
		return null
	var/static/list/holster_slots = list(SLOT_BACK_R, SLOT_BACK_L, SLOT_BELT_R, SLOT_BELT_L)
	for(var/slot_id in holster_slots)
		if(get_item_by_slot(slot_id) == I)
			return I

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_holster_weapons()
	if(retainer_gear_busy || IsDeadOrIncap() || !(mobility_flags & MOBILITY_PICKUP))
		return
	var/static/list/right_slots = list(SLOT_BACK_R, SLOT_BACK_L, SLOT_BELT_R, SLOT_BELT_L)
	var/static/list/left_slots = list(SLOT_BELT_L, SLOT_BELT_R, SLOT_BACK_L, SLOT_BACK_R)
	for(var/slot in list("r_hand", "l_hand"))
		var/obj/item/I = retainer_tracked_weapon(slot)
		if(!I || !get_held_index_of_item(I) || HAS_TRAIT(I, TRAIT_NODROP) || HAS_TRAIT(I, TRAIT_NO_SELF_UNEQUIP))
			continue
		var/list/holster_slots = slot == "r_hand" ? right_slots : left_slots
		for(var/slot_id in holster_slots)
			if(get_item_by_slot(slot_id))
				continue
			if(equip_to_slot_if_possible(I, slot_id, FALSE, TRUE, TRUE, TRUE) && get_item_by_slot(slot_id) == I)
				update_inv_hands()
				visible_message(span_notice("[src] puts away [I]."))
				break

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_draw_weapons()
	if(retainer_gear_busy || IsDeadOrIncap() || !(mobility_flags & MOBILITY_PICKUP))
		return
	for(var/slot in list("r_hand", "l_hand"))
		var/obj/item/I = retainer_holstered_weapon(slot)
		var/hand = slot == "r_hand" ? 2 : 1
		if(I && !get_item_for_held_index(hand) && putItemFromInventoryInHandIfPossible(I, hand))
			visible_message(span_notice("[src] draws [I]."))
	if(!retainer_ranged && mode == NPC_AI_HUNT && !is_swinging())
		var/obj/item/W = retainer_tracked_weapon("r_hand")
		if(W && get_held_index_of_item(W) && get_active_held_item() != W)
			swap_hand()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_equip_in_slot(obj/item/I, slot)
	var/list/slots = experimental_retainer_equipment_slots()
	var/slot_id = slots[slot]
	if(!slot_id || !experimental_retainer_equipment_matches(I, slot) || retainer_equipment_at(slot))
		return FALSE
	if(slot_id < 0)
		return !!put_in_hand(I, -slot_id)
	if(!equip_to_slot_if_possible(I, slot_id, FALSE, TRUE, TRUE, TRUE))
		return FALSE
	return !QDELETED(I) && retainer_equipment_at(slot) == I

// Recover only the actual issued or donated item, never a replacement copy or loot.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_recover_combat_gear()
	if(retainer_gear_busy || retainer_rest_equipment || retainer_roundend_turf || IsDeadOrIncap() || is_swinging() || !(mobility_flags & MOBILITY_PICKUP))
		return FALSE
	for(var/slot in list("r_hand", "l_hand", "backr"))
		var/obj/item/I = retainer_donated_equipment[slot]
		if(!I)
			I = retainer_issued_equipment[slot]
		if(!I || QDELETED(I) || I.obj_destroyed || !isturf(I.loc) || I.anchored || I.z != z || !retainer_combat_turf(get_turf(I)) || retainer_equipment_at(slot))
			continue
		if(get_dist(src, I) > 5 || !(I in view(5, src)))
			continue
		if(Adjacent(I) || I.loc == loc)
			if(retainer_equip_in_slot(I, slot))
				clear_path()
				visible_message(span_notice("[src] retrieves [I]."))
				return TRUE
			continue
		// Don't abandon a close opponent or delay returning home for distant gear.
		if((mode == NPC_AI_HUNT && Adjacent(target)) || (mode != NPC_AI_HUNT && !retainer_contains(get_turf(src))))
			continue
		if(length(myPath) && pathfinding_target == I)
			return TRUE
		if(world.time >= next_retainer_gear_search)
			next_retainer_gear_search = world.time + 3 SECONDS
			clear_path()
			next_retainer_path = 0
			if(start_pathing_to(I))
				return TRUE
	return FALSE

// Shift-click the retainer with a garment in your active hand to intentionally
// replace clothing. Ordinary offers still reject inferior protective gear.
/mob/living/carbon/human/species/human/northern/household_guard/ShiftClick(mob/user)
	var/mob/living/carbon/human/H = user
	if(istype(H) && H.client?.ckey == retainer_holder && !H.cmode && Adjacent(H) && retainer_owned_by(H))
		var/obj/item/I = H.get_active_held_item()
		if(istype(I, /obj/item/clothing) && !istype(I, /obj/item/clothing/ring))
			retainer_offer_equipment(H, I, TRUE)
			return
	return ..()

// Normally shift-RMB only opens storage on the user's own inventory. Permit
// an employer to open their retainer's native hat/armour decoration menu.
/mob/living/carbon/human/ShiftRightClickOn(atom/A, params)
	var/mob/living/carbon/human/species/human/northern/household_guard/G = A
	var/obj/item/I
	if(!istype(G) && istype(A, /obj/item/clothing))
		I = A
		G = I.loc
	if(istype(G) && G.retainer_open_aesthetic_storage(src, I))
		return
	return ..()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_open_aesthetic_storage(mob/living/carbon/human/H, obj/item/I)
	if(H.client?.ckey != retainer_holder || !retainer_owned_by(H) || !Adjacent(H) || H.cmode || cmode || mode != NPC_AI_IDLE || retainer_rest_until || retainer_gear_busy || !retainer_contains(get_turf(src)) || !retainer_contains(get_turf(H)))
		return FALSE
	if(I && I != head && I != wear_armor)
		return FALSE
	if(!I)
		var/obj/item/held = H.get_active_held_item()
		var/head_selected = (H.zone_selected in list(BODY_ZONE_HEAD, BODY_ZONE_PRECISE_L_EYE, BODY_ZONE_PRECISE_R_EYE, BODY_ZONE_PRECISE_MOUTH))
		if(held && (held.slot_flags & (ITEM_SLOT_HEAD|ITEM_SLOT_MASK|ITEM_SLOT_NECK)))
			head_selected = TRUE
		I = head_selected ? head : wear_armor
		if(!experimental_retainer_aesthetic_storage(I))
			I = I == head ? wear_armor : head
	var/datum/component/storage/concrete/roguetown/S = experimental_retainer_aesthetic_storage(I)
	if(!S || I.loc != src || S.locked || !S.allow_look_inside)
		return FALSE
	if(H.active_storage == S)
		S.close(H)
	else
		S.show_to(H)
	return TRUE

// The native stripping panel would expose both worn and held equipment.
// Use the offer intent or employer shift-click to dress a retainer instead.
/mob/living/carbon/human/species/human/northern/household_guard/show_inv(mob/user)
	to_chat(user, span_warning("A retainer's equipment cannot be removed. Offer equipment to donate it permanently."))

/mob/living/carbon/human/species/human/northern/household_guard/Topic(href, href_list)
	if(href_list["item"])
		return
	return ..()

// Reconcile worn garments before serializing the issued kit.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_record_worn_clothing()
	for(var/slot in experimental_retainer_equipment_slots())
		if(slot in list("r_hand", "l_hand", "backr"))
			continue
		var/obj/item/I = retainer_equipment_at(slot)
		if(I && (retainer_issued_equipment[slot] == I || retainer_donated_equipment[slot] == I))
			continue
		retainer_issued_equipment -= slot
		retainer_donated_equipment -= slot
		if(!istype(I, /obj/item/clothing) || retainer_equipment_rejection(I) || !experimental_retainer_equipment_matches(I, slot) || (!I.retainer_gear_owner && !experimental_retainer_unstamped_donation(I)) || !retainer_blacksteel_allowed(I))
			continue
		if(experimental_retainer_valid_equipment(slot, experimental_retainer_serialize_equipment(I)))
			retainer_bind_gear(I)
			retainer_donated_equipment[slot] = I

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_offer_equipment(mob/living/carbon/human/H, obj/item/I, dress_override = FALSE)
	if(H.client?.ckey != retainer_holder || !retainer_owned_by(H))
		if(!QDELETED(src) && retainer_ready && stat == CONSCIOUS)
			retainer_answer("not_owner")
		return FALSE
	if(!Adjacent(H) || I.loc != H || !H.get_held_index_of_item(I) || !retainer_contains(get_turf(src)) || !retainer_contains(get_turf(H)) || H.cmode || H.incapacitated() || cmode || mode != NPC_AI_IDLE || retainer_warned || retainer_practicing || retainer_spar_partner || retainer_gear_busy || retainer_rest_until || retainer_rest_equipment || IsDeadOrIncap())
		retainer_answer("assignment_busy")
		return FALSE
	if(!experimental_retainer_unstamped_donation(I))
		to_chat(H, span_warning("[src] refuses town-stamped equipment."))
		return FALSE
	if(experimental_retainer_marksman(retainer_profile) && (istype(I, /obj/item/ammo_casing/caseless/rogue) || istype(I, /obj/item/quiver)))
		return retainer_offer_ammunition(H, I)
	var/rejection = retainer_equipment_rejection(I)
	if(rejection)
		retainer_answer(rejection)
		return FALSE
	var/value = experimental_retainer_equipment_value(I, (retainer_profile in list("knight", "castellan")), experimental_retainer_mage(retainer_profile))
	var/is_garment = istype(I, /obj/item/clothing) && !istype(I, /obj/item/clothing/ring)
	if(value <= 0 && !is_garment)
		retainer_answer("gear_unfit")
		return FALSE
	var/list/slots = experimental_retainer_equipment_slots()
	retainer_gear_busy = TRUE
	var/accepted = FALSE
	var/upgrade = FALSE
	var/blacksteel_rejected = FALSE
	for(var/slot in slots)
		if(!experimental_retainer_equipment_matches(I, slot) || ((experimental_retainer_marksman(retainer_profile) || experimental_retainer_twohanded(retainer_profile)) && slot == "l_hand"))
			continue
		if(!experimental_retainer_valid_equipment(slot, experimental_retainer_serialize_equipment(I)))
			continue
		var/obj/item/old = retainer_equipment_at(slot)
		var/obj/item/holstered = retainer_holstered_weapon(slot)
		if(holstered)
			if(old)
				continue
			old = holstered
		if(old && !(is_garment && dress_override))
			var/old_value = experimental_retainer_equipment_value(old, (retainer_profile in list("knight", "castellan")), experimental_retainer_mage(retainer_profile))
			if(value <= old_value && !(is_garment && value <= 0 && old_value <= 0))
				continue
		if(!retainer_blacksteel_allowed(I, slot, old))
			blacksteel_rejected = TRUE
			continue
		upgrade = TRUE
		if(retainer_swap_equipment(H, I, old, slot))
			accepted = TRUE
			break
		if(QDELETED(I) || I.loc != H)
			break
	retainer_gear_busy = FALSE
	if(!accepted)
		if(blacksteel_rejected)
			to_chat(H, span_warning("[src] may carry only one blacksteel armour piece and one blacksteel weapon."))
			return FALSE
		retainer_answer(upgrade ? "gear_unfit" : "gear_not_better")
		return FALSE
	if(value > 0 && !dress_override)
		retainer_morale = min(100, retainer_morale + 3)
	retainer_answer("gear_accepted")
	if(retainer_contract_id)
		var/list/changes = list("kit" = retainer_current_kit(), "equipment" = retainer_current_donated_equipment(), "decorations" = retainer_current_decorations())
		if(experimental_retainer_marksman(retainer_profile))
			changes["arrows"] = retainer_current_arrows()
			changes["quiver_type"] = retainer_current_quiver_type()
		if(!SShousing.update_retainer_contract(src, changes))
			to_chat(H, span_warning("The exchange went through, but the registry could not record the new equipment. It will try again at round end."))
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_swap_equipment(mob/living/carbon/human/H, obj/item/I, obj/item/old, slot)
	var/hand = H.get_held_index_of_item(I)
	if(!hand || I.loc != H || !Adjacent(H) || QDELETED(I) || !experimental_retainer_unstamped_donation(I) || !retainer_blacksteel_allowed(I, slot, old))
		return FALSE
	var/turf/T = get_turf(src)
	// A disarmed item can still be assigned to this slot even if it is not worn.
	var/obj/item/previous = retainer_donated_equipment[slot]
	if(!previous)
		previous = retainer_issued_equipment[slot]
	if(old)
		if(HAS_TRAIT(old, TRAIT_NODROP) || HAS_TRAIT(old, TRAIT_NO_SELF_UNEQUIP) || (old.item_flags & DROPDEL) || !transferItemToLoc(old, T))
			return FALSE
	if(!H.transferItemToLoc(I, T))
		if(old)
			retainer_equip_in_slot(old, slot)
		return FALSE
	if(!retainer_equip_in_slot(I, slot))
		if(!QDELETED(I))
			if(I.loc == src)
				transferItemToLoc(I, T, TRUE)
			if(!H.put_in_hand(I, hand))
				H.put_in_hands(I)
		if(old && !QDELETED(old))
			retainer_equip_in_slot(old, slot)
		return FALSE
	retainer_bind_gear(I)
	retainer_issued_equipment -= slot
	retainer_donated_equipment[slot] = I
	visible_message(span_notice("[src] accepts [I] from [H] and equips it."))
	SEND_SIGNAL(I, COMSIG_OBJ_HANDED_OVER, src, H)
	if(old && !QDELETED(old))
		visible_message(span_notice("[src] retires [old] from service."))
		retainer_destroy_gear_item(old)
	if(previous && previous != old && previous != I && !QDELETED(previous))
		retainer_destroy_gear_item(previous)
	log_game("EXPERIMENTAL HOUSING: [key_name(H)] gave [I.type] to [real_name] at '[retainer_property_id]' ([slot]).")
	return TRUE

/proc/experimental_retainer_serialize_equipment(obj/item/I)
	var/datum/component/silverbless/blessing = I.GetComponent(/datum/component/silverbless)
	return list(
		"type" = "[I.type]",
		"name" = copytext(I.name, 1, 161),
		"desc" = copytext("[I.desc]", 1, 4001),
		"original_name" = istext(I.original_name) ? copytext(I.original_name, 1, 161) : null,
		"renamed" = !!I.renamedByPlayer,
		"color" = istext(I.color) ? I.color : null,
		"quality" = I.item_quality,
		"looted" = !!I.looted,
		"integrity" = CLAMP(I.obj_integrity, 0, I.max_integrity),
		"max_integrity" = I.max_integrity,
		"broken" = !!I.obj_broken,
		"blade" = CLAMP(I.blade_int, 0, I.max_blade_int),
		"max_blade" = I.max_blade_int,
		"dismember_blade" = I.dismember_blade_int,
		"blade_dulling" = I.blade_dulling,
		"price" = max(0, I.sellprice),
		"sealed" = !!I.atc_sealed,
		"housing_sealed" = !!I.housing_sealed,
		"unmintable" = !!I.unmintable,
		"stockpile" = !!I.from_stockpile,
		"blessing" = blessing?.is_blessed ? blessing.is_blessed : 0
	)

/proc/experimental_retainer_valid_equipment(slot, list/data)
	var/list/slots = experimental_retainer_equipment_slots()
	if(!(slot in slots) || !islist(data) || !istext(data["type"]))
		return FALSE
	var/item_path = text2path(data["type"])
	if(slot == "backr")
		if(!experimental_retainer_ranged_type(item_path, "huntsman") && !experimental_retainer_ranged_type(item_path, "arbalist"))
			return FALSE
	else if(slot == "l_hand")
		if(!ispath(item_path, /obj/item/rogueweapon/shield))
			return FALSE
	else if(slot == "r_hand")
		if(!ispath(item_path, /obj/item/rogueweapon) || ispath(item_path, /obj/item/rogueweapon/shield))
			return FALSE
	else if(!ispath(item_path, /obj/item/clothing))
		return FALSE
	if(!istext(data["name"]) || length(data["name"]) > 160 || !istext(data["desc"]) || length(data["desc"]) > 4000)
		return FALSE
	if(!isnull(data["original_name"]) && (!istext(data["original_name"]) || length(data["original_name"]) > 160))
		return FALSE
	if(!isnull(data["color"]) && (!istext(data["color"]) || length(data["color"]) > 32))
		return FALSE
	if(!(data["quality"] in list(ITEM_QUALITY_LOOTED, ITEM_QUALITY_RUINED, ITEM_QUALITY_AWFUL, ITEM_QUALITY_CRUDE, ITEM_QUALITY_ROUGH, ITEM_QUALITY_STANDARD, ITEM_QUALITY_FINE, ITEM_QUALITY_FLAWLESS, ITEM_QUALITY_MASTERWORK)))
		return FALSE
	if(!isnull(data["housing_sealed"]) && !(data["housing_sealed"] in list(TRUE, FALSE)))
		return FALSE
	for(var/key in list("renamed", "looted", "broken", "sealed", "unmintable", "stockpile"))
		if(!(data[key] in list(TRUE, FALSE)))
			return FALSE
	for(var/key in list("integrity", "max_integrity", "blade", "max_blade", "dismember_blade", "price"))
		if(!isnum(data[key]) || data[key] < 0 || data[key] > 1000000)
			return FALSE
	if(data["integrity"] <= 0 || data["max_integrity"] <= 0 || data["integrity"] > data["max_integrity"] || data["blade"] > data["max_blade"])
		return FALSE
	if(!isnull(data["blade_dulling"]) && !isnum(data["blade_dulling"]))
		return FALSE
	return (data["blessing"] in list(0, BLESSING_PSYDONIAN, BLESSING_TENNITE))

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_current_donated_equipment()
	var/list/saved = list()
	for(var/slot in retainer_donated_equipment)
		var/obj/item/I = retainer_donated_equipment[slot]
		if(!I || QDELETED(I) || I.obj_destroyed)
			continue
		var/on_guard = I.loc == src && (retainer_equipment_at(slot) == I || retainer_holstered_weapon(slot) == I || (slot == "backr" && get_held_index_of_item(I)))
		var/by_bed = retainer_rest_equipment && (I in retainer_rest_equipment) && I.loc == retainer_rest_turf && retainer_contains(retainer_rest_turf) && !I.experimental_can_persist_in_property()
		if(!on_guard && !by_bed && !retainer_roundend_dropped(I))
			continue
		// Save the physical item, not transient enchantments or items placed in its pockets later.
		if(I.craft_blocked || (I.item_flags & (ABSTRACT|DROPDEL)) || I.GetComponent(/datum/component/conjured_item))
			continue
		var/list/data = experimental_retainer_serialize_equipment(I)
		if(experimental_retainer_valid_equipment(slot, data))
			saved[slot] = data
		else
			log_world("EXPERIMENTAL HOUSING: Could not serialize '[I.type]' worn by '[real_name]'.")
	return saved

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_restore_equipment()
	if(!islist(retainer_saved_equipment))
		return
	for(var/slot in retainer_saved_equipment)
		var/list/data = retainer_saved_equipment[slot]
		if(!experimental_retainer_valid_equipment(slot, data) || retainer_equipment_at(slot))
			continue
		var/item_path = text2path(data["type"])
		var/obj/item/I = new item_path(get_turf(src))
		if(QDELETED(I) || retainer_equipment_rejection(I) || !experimental_retainer_equipment_matches(I, slot) || !retainer_blacksteel_allowed(I))
			if(!QDELETED(I))
				qdel(I)
			log_world("EXPERIMENTAL HOUSING: Could not restore equipment '[data["type"]]' for '[real_name]'.")
			continue
		if(!retainer_restore_item_data(I, data))
			if(!QDELETED(I))
				qdel(I)
			continue
		if(!QDELETED(I) && retainer_equip_in_slot(I, slot))
			retainer_donated_equipment[slot] = I
		else
			if(!QDELETED(I))
				qdel(I)
			log_world("EXPERIMENTAL HOUSING: Could not equip saved '[data["type"]]' for '[real_name]'.")
	retainer_saved_equipment = null

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_restore_item_data(obj/item/I, list/data)
	var/datum/component/silverbless/blessing = I.GetComponent(/datum/component/silverbless)
	if(data["blessing"] && blessing && !blessing.is_blessed)
		blessing.apply_bless(data["blessing"])
	var/restored_blessing = blessing?.is_blessed ? blessing.is_blessed : 0
	if(restored_blessing != data["blessing"])
		return FALSE
	I.name = data["name"]
	I.desc = data["desc"]
	I.original_name = data["original_name"]
	I.renamedByPlayer = data["renamed"]
	I.color = data["color"]
	I.item_quality = data["quality"]
	I.looted = data["looted"]
	// The freshly initialized type and its known blessing set the ceiling for durable bonuses.
	I.max_integrity = min(I.max_integrity, data["max_integrity"])
	I.obj_integrity = min(I.max_integrity, data["integrity"])
	I.max_blade_int = min(I.max_blade_int, data["max_blade"])
	I.blade_int = min(I.max_blade_int, data["blade"])
	I.dismember_blade_int = min(I.dismember_blade_int, data["dismember_blade"])
	I.blade_dulling = data["blade_dulling"]
	I.sellprice = 0
	I.atc_sealed = TRUE
	I.housing_sealed = data["housing_sealed"] == TRUE
	I.unmintable = data["unmintable"]
	I.from_stockpile = data["stockpile"]
	if((data["broken"] || (I.integrity_failure && I.obj_integrity <= I.max_integrity * I.integrity_failure)) && !I.obj_broken)
		I.obj_break("blunt")
	return !QDELETED(I)

// Save only actual physical decorations in the native attachment grid. Keep
// issued armour and donated armour distinct, and never serialize nested loot.
/proc/experimental_retainer_valid_decorations(list/decorations)
	if(isnull(decorations))
		return TRUE
	if(!islist(decorations) || length(decorations) > 2)
		return FALSE
	for(var/slot in decorations)
		if(!(slot in list("head", "armor")))
			return FALSE
		var/list/entries = decorations[slot]
		if(!islist(entries) || length(entries) > 16)
			return FALSE
		for(var/list/data as anything in entries)
			if(!experimental_retainer_valid_equipment("head", data) || !(data["hidden"] in list(TRUE, FALSE)) || !(data["layer"] in list(0, 1, 2)))
				return FALSE
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_current_decorations()
	var/list/saved = list()
	for(var/slot in list("head", "armor"))
		var/obj/item/I = retainer_equipment_at(slot)
		if(!I || I.loc != src || (retainer_issued_equipment[slot] != I && retainer_donated_equipment[slot] != I))
			continue
		var/datum/component/storage/concrete/roguetown/S = experimental_retainer_aesthetic_storage(I)
		if(!S || !length(S.item_to_grid_coordinates))
			continue
		var/list/entries = list()
		for(var/obj/item/clothing/C as anything in S.item_to_grid_coordinates)
			if(length(entries) >= 16)
				break
			if(!experimental_retainer_is_decoration(S, C) || C.loc != I || retainer_equipment_rejection(C))
				continue
			var/list/data = experimental_retainer_serialize_equipment(C)
			if(!experimental_retainer_valid_equipment("head", data))
				continue
			data["hidden"] = !!(C.item_flags & NOT_SHOW_IN_STORAGE)
			data["layer"] = CLAMP(C.stored_layer_mode, 0, 2)
			entries += list(data)
		if(length(entries))
			saved[slot] = entries
	return saved

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_restore_decorations()
	if(!length(retainer_saved_decorations) || !experimental_retainer_valid_decorations(retainer_saved_decorations))
		retainer_saved_decorations = null
		return
	for(var/slot in retainer_saved_decorations)
		var/obj/item/I = retainer_equipment_at(slot)
		var/datum/component/storage/concrete/roguetown/S = experimental_retainer_aesthetic_storage(I)
		if(!S || I.loc != src)
			continue
		var/list/entries = retainer_saved_decorations[slot]
		for(var/list/data as anything in entries)
			var/item_path = text2path(data["type"])
			var/obj/item/clothing/C = new item_path(get_turf(src))
			if(!experimental_retainer_is_decoration(S, C) || retainer_equipment_rejection(C) || !retainer_blacksteel_allowed(C) || !retainer_restore_item_data(C, data))
				if(!QDELETED(C))
					qdel(C)
				continue
			C.stored_layer_mode = data["layer"]
			if(data["hidden"])
				C.item_flags |= NOT_SHOW_IN_STORAGE
			else
				C.item_flags &= ~NOT_SHOW_IN_STORAGE
			if(!S.can_be_inserted(C, TRUE) || !S.handle_item_insertion(C, TRUE))
				qdel(C)
				log_world("EXPERIMENTAL HOUSING: Could not restore decoration '[data["type"]]' for '[real_name]'.")
	retainer_saved_decorations = null

// Ranged retainers share the property and visibility checks, not the weapon implementation.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_visible_people()
	var/list/people = list()
	var/reach = retainer_ranged ? retainer_ranged_range : 6
	for(var/mob/living/carbon/human/H in view(reach, src))
		people |= H
	if(retainer_ranged)
		var/turf/above = GET_TURF_ABOVE(get_turf(src))
		if(above && istransparentturf(above))
			for(var/mob/living/carbon/human/H in view(reach, above))
				people |= H
	return people

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_target_visible(mob/living/L)
	if(!L || QDELETED(L) || L.alpha == 0)
		return FALSE
	if(L.z == z)
		return L in view(retainer_ranged ? retainer_ranged_range : 6, src)
	return retainer_ranged && retainer_above_target(L)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_horizontal_distance(atom/A, atom/B)
	var/turf/first = get_turf(A)
	var/turf/second = get_turf(B)
	if(!first || !second)
		return INFINITY
	return max(abs(first.x - second.x), abs(first.y - second.y))

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_above_target(mob/living/L)
	if(!retainer_property_id || !L || L.z != z + 1 || !retainer_contains(get_turf(src)) || retainer_horizontal_distance(src, L) > retainer_ranged_range)
		return FALSE
	// The lot's footprint, not the whole sky or neighbouring roof.
	if(!retainer_contains(locate(L.x, L.y, z)))
		return FALSE
	var/turf/above = GET_TURF_ABOVE(get_turf(src))
	return above && istransparentturf(above) && (L in view(retainer_ranged_range, above))

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_shot_turf_clear(turf/T, atom/L, over_allies = FALSE)
	if(!T || T.density || T.opacity)
		return FALSE
	var/obj/structure/target_stake/stake = L
	for(var/atom/movable/A in T)
		if(A == src || A == L || (istype(stake) && A == stake.pinned_target))
			continue
		var/mob/living/carbon/human/species/human/northern/household_guard/G = A
		if(over_allies && retainer_combat_ally(G) && !G.IsDeadOrIncap())
			continue
		// Even a prone bystander can be in the projectile's path.
		if(A.density || A.opacity || isliving(A))
			return FALSE
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_clear_shot(atom/L, turf/from, over_allies = FALSE)
	if(!L || QDELETED(L) || (!isturf(L) && !isturf(L.loc)) || L.alpha == 0)
		return FALSE
	if(!from)
		from = get_turf(src)
	var/turf/target_turf = get_turf(L)
	if(!from || !target_turf || !retainer_contains(from))
		return FALSE
	var/cross_level = target_turf.z != from.z
	var/dx = abs(target_turf.x - from.x)
	var/dy = abs(target_turf.y - from.y)
	if(max(dx, dy) > retainer_ranged_range || (dx == 0 && dy == 0))
		return FALSE
	if(cross_level)
		if(target_turf.z != from.z + 1 || !retainer_property_id || !retainer_contains(locate(target_turf.x, target_turf.y, from.z)))
			return FALSE
		var/turf/above = GET_TURF_ABOVE(from)
		if(!above || !istransparentturf(above) || !retainer_shot_turf_clear(above, L) || !(L in view(retainer_ranged_range, above)))
			return FALSE
	else if(!(L in view(retainer_ranged_range, from)))
		return FALSE
	// Check both layers for an upward shot. The projectile's diagonal z-change
	// may occur mid-flight; don't allow it to use the transition target_turf bypass a wall.
	var/line_x = from.x
	var/line_y = from.y
	var/sx = target_turf.x > from.x ? 1 : -1
	var/sy = target_turf.y > from.y ? 1 : -1
	var/error = dx - dy
	while(line_x != target_turf.x || line_y != target_turf.y)
		var/twice_error = 2 * error
		if(twice_error > -dy)
			error -= dy
			line_x += sx
		if(twice_error < dx)
			error += dx
			line_y += sy
		var/is_end = line_x == target_turf.x && line_y == target_turf.y
		if(!cross_level || !is_end)
			if(!retainer_shot_turf_clear(locate(line_x, line_y, from.z), L, over_allies && !cross_level && !is_end))
				return FALSE
		if(cross_level)
			var/turf/upper = locate(line_x, line_y, target_turf.z)
			if(!retainer_shot_turf_clear(upper, L) || (!is_end && !istransparentturf(upper)))
				return FALSE
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_frontline_distance(mob/living/L)
	if(!L || L.z != z)
		return 0
	var/closest = INFINITY
	for(var/mob/living/carbon/human/species/human/northern/household_guard/G in range(5, src))
		if(!retainer_combat_ally(G) || G.retainer_ranged || G.IsDeadOrIncap() || G.mode != NPC_AI_HUNT || G.target != L)
			continue
		closest = min(closest, get_dist(G, L))
	return closest == INFINITY ? 0 : closest + 1

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_backline_retreat(mob/living/L)
	var/front = retainer_frontline_distance(L)
	if(!front || get_dist(src, L) >= max(3, front))
		return FALSE
	var/turf/best
	var/distance = get_dist(src, L)
	for(var/direction in shuffle(GLOB.cardinals))
		var/turf/T = get_step(src, direction)
		if(!T || !retainer_contains(T) || !SShousing.retainer_floor(T) || !T.can_traverse_safely(src) || !check_dodge_turf(T) || retainer_special_warning(T) || get_dist(T, L) <= distance)
			continue
		best = T
		distance = get_dist(T, L)
	if(!best)
		return FALSE
	retainer_cancel_aim()
	clear_path()
	return retainer_combat_step(get_dir(src, best))

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_handle_ranged(mob/living/L)
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_cancel_aim()
	return

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman
	retainer_profile = "huntsman"
	retainer_job_title = "Household Huntsman"
	retainer_dialogue_file = "strings/rt/retainers/huntsman.json"
	retainer_ranged = TRUE
	find_targets_above = TRUE
	var/atom/retainer_aim_target
	var/mob/living/carbon/human/retainer_practice_owner
	var/atom/retainer_practice_target
	var/retainer_practice_expires = 0
	var/retainer_practice_listening = FALSE
	var/turf/retainer_aim_from
	var/obj/item/gun/ballistic/revolver/grenadelauncher/retainer_aim_bow
	var/retainer_aim_until = 0
	var/next_retainer_reposition = 0
	var/next_retainer_ammo_banter = 0

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/proc/retainer_arc_intent_path(obj/item/gun/ballistic/revolver/grenadelauncher/B)
	if(!B)
		return null
	for(var/intent_path in B.possible_item_intents)
		if(ispath(intent_path, /datum/intent/arc))
			return intent_path

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/proc/retainer_bow_line(atom/L, turf/from = null)
	if(retainer_clear_shot(L, from))
		return TRUE
	return !retainer_practicing && L.z == z && retainer_arc_intent_path(retainer_bow()) && retainer_clear_shot(L, from, TRUE)

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/proc/retainer_bow()
	var/obj/item/gun/ballistic/revolver/grenadelauncher/B = retainer_donated_equipment["backr"]
	if(!B)
		B = retainer_issued_equipment["backr"]
	if(istype(B) && !QDELETED(B) && B.loc == src && !B.obj_destroyed && experimental_retainer_ranged_type(B.type, retainer_profile))
		return B

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_quiver()
	var/obj/item/quiver/Q = get_item_by_slot(SLOT_BELT_L)
	if(istype(Q) && !QDELETED(Q) && Q.loc == src && !Q.obj_destroyed && experimental_retainer_quiver_type(Q.type, retainer_profile))
		retainer_issued_equipment["beltl"] = Q
		return Q

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/proc/retainer_has_ammo()
	var/obj/item/gun/ballistic/revolver/grenadelauncher/B = retainer_bow()
	if(B?.chambered?.BB)
		return TRUE
	var/obj/item/quiver/Q = retainer_quiver()
	if(Q)
		for(var/obj/item/ammo_casing/caseless/rogue/A in Q.arrows)
			if(A.loc == Q && experimental_retainer_arrow_usable(A, retainer_profile))
				return TRUE
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/retainer_above_target(mob/living/L)
	var/obj/item/gun/ballistic/revolver/grenadelauncher/B = retainer_bow()
	return B && !B.obj_broken && retainer_has_ammo() && ..()

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/proc/retainer_stow_bow()
	var/obj/item/gun/ballistic/revolver/grenadelauncher/B = retainer_bow()
	if(!B || !get_held_index_of_item(B))
		return TRUE
	if(get_item_by_slot(SLOT_BACK_R))
		return FALSE
	if(equip_to_slot_if_possible(B, SLOT_BACK_R, FALSE, TRUE, TRUE, TRUE) && get_item_by_slot(SLOT_BACK_R) == B)
		visible_message(span_notice("[src] slings [B] over their shoulder."))
		return TRUE
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/proc/retainer_stow_sidearm()
	var/obj/item/I = retainer_tracked_weapon("r_hand")
	if(!I || !get_held_index_of_item(I))
		return TRUE
	for(var/slot_id in list(SLOT_BELT_R, SLOT_BACK_L))
		if(!get_item_by_slot(slot_id) && equip_to_slot_if_possible(I, slot_id, FALSE, TRUE, TRUE, TRUE) && get_item_by_slot(slot_id) == I)
			visible_message(span_notice("[src] puts away [I]."))
			return TRUE
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/retainer_holster_weapons()
	if(retainer_gear_busy || IsDeadOrIncap() || !(mobility_flags & MOBILITY_PICKUP))
		return
	retainer_cancel_aim()
	retainer_stow_bow()
	retainer_stow_sidearm()

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/proc/retainer_ready_bow()
	var/obj/item/gun/ballistic/revolver/grenadelauncher/B = retainer_bow()
	if(!B || B.obj_broken || !retainer_stow_sidearm() || get_num_arms(FALSE) < 2)
		return FALSE
	if(!get_held_index_of_item(B))
		if(get_item_for_held_index(2) || !putItemFromInventoryInHandIfPossible(B, 2))
			return FALSE
		visible_message(span_notice("[src] takes up [B]."))
	if(get_active_held_item() != B)
		swap_hand()
	return get_active_held_item() == B && !get_inactive_held_item()

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/proc/retainer_ready_sidearm()
	retainer_cancel_aim()
	if(!retainer_stow_bow())
		return FALSE
	var/obj/item/I = retainer_holstered_weapon("r_hand")
	if(I && !get_item_for_held_index(2))
		if(putItemFromInventoryInHandIfPossible(I, 2))
			visible_message(span_notice("[src] draws [I]."))
	var/obj/item/sidearm = retainer_tracked_weapon("r_hand")
	if(sidearm && get_held_index_of_item(sidearm) && get_active_held_item() != sidearm)
		swap_hand()
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/retainer_draw_weapons()
	if(retainer_gear_busy || IsDeadOrIncap() || !(mobility_flags & MOBILITY_PICKUP))
		return
	var/mob/living/L = target ? target : retainer_warned
	if(L && retainer_practicing)
		retainer_cancel_practice()
	if(L && !retainer_bow())
		var/obj/item/B = retainer_donated_equipment["backr"]
		if(!B)
			B = retainer_issued_equipment["backr"]
		if(B && !QDELETED(B) && isturf(B.loc) && (B.loc == loc || Adjacent(B)))
			equip_item(B)
	if(L && retainer_bow() && retainer_has_ammo() && (L.z != z || (retainer_horizontal_distance(src, L) > 2 && (retainer_bow_line(L) || retainer_frontline_distance(L)))))
		if(retainer_ready_bow())
			return
	retainer_ready_sidearm()

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/retainer_cancel_aim()
	var/obj/item/gun/ballistic/revolver/grenadelauncher/B = retainer_aim_bow
	if(B && !QDELETED(B) && B.loc == src && B.magazine)
		var/obj/item/quiver/Q = retainer_quiver()
		for(var/obj/item/ammo_casing/caseless/rogue/A in B.get_ammo_list(TRUE, TRUE))
			if(A.loc != B && A.loc != B.magazine)
				continue
			if(B.chambered == A)
				B.chambered = null
			if(Q && length(Q.arrows) < Q.max_storage && experimental_retainer_arrow_usable(A, retainer_profile))
				A.forceMove(Q)
				Q.arrows |= A
			else
				A.forceMove(get_turf(src))
		if(Q)
			Q.update_icon()
		var/obj/item/gun/ballistic/revolver/grenadelauncher/crossbow/C = B
		if(istype(C))
			C.cocked = FALSE
		B.update_icon()
	retainer_clear_aim()

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/proc/retainer_clear_aim()
	retainer_aim_target = null
	retainer_aim_from = null
	retainer_aim_bow = null
	retainer_aim_until = 0

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/proc/retainer_reposition(mob/living/L, retreat = FALSE)
	if(world.time < next_retainer_reposition || next_move > world.time || !(mobility_flags & MOBILITY_MOVE))
		return FALSE
	next_retainer_reposition = world.time + 2 SECONDS
	var/distance = retainer_horizontal_distance(src, L)
	for(var/direction in shuffle(list(NORTH, SOUTH, EAST, WEST, NORTHEAST, NORTHWEST, SOUTHEAST, SOUTHWEST)))
		var/turf/T = get_step(src, direction)
		if(!T || !retainer_contains(T) || !SShousing.retainer_floor(T) || !retainer_shot_turf_clear(T, L))
			continue
		if(retainer_horizontal_distance(T, L) <= distance && (distance <= 2 || retreat))
			continue
		if(!retainer_bow_line(L, T))
			continue
		retainer_cancel_aim()
		if(retainer_combat_step(direction))
			return TRUE
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/proc/retainer_load_arrow(obj/item/gun/ballistic/revolver/grenadelauncher/B)
	if(B.chambered?.BB)
		return TRUE
	var/obj/item/quiver/Q = retainer_quiver()
	if(!Q || !B.magazine || B.chambered)
		return FALSE
	for(var/obj/item/ammo_casing/caseless/rogue/A in Q.arrows)
		if(A.loc != Q || !experimental_retainer_arrow_usable(A, retainer_profile))
			continue
		if(!B.magazine.give_round(A))
			return FALSE
		Q.arrows -= A
		Q.update_icon()
		B.chamber_round()
		B.update_icon()
		return B.chambered == A && A.BB
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/retainer_handle_ranged(mob/living/L)
	var/obj/item/gun/ballistic/revolver/grenadelauncher/B = retainer_bow()
	var/cross_level = L.z != z
	var/distance = retainer_horizontal_distance(src, L)
	if(!cross_level && retainer_backline_retreat(L))
		return TRUE
	if(!B || B.obj_broken || !retainer_has_ammo() || get_num_arms(FALSE) < 2)
		retainer_ready_sidearm()
		if(cross_level)
			back_to_idle()
			return TRUE
		if(distance > 1 && retainer_frontline_distance(L))
			clear_path()
			return TRUE
		return FALSE
	if(!cross_level && distance == 3 && retainer_tactics() == -1 && retainer_reposition(L, TRUE))
		return TRUE
	if(!cross_level && distance <= 2)
		retainer_cancel_aim()
		if(distance == 2 && retainer_reposition(L))
			return TRUE
		if(distance == 2 && retainer_frontline_distance(L))
			clear_path()
			return TRUE
		retainer_ready_sidearm()
		return FALSE
	if(!retainer_bow_line(L))
		retainer_cancel_aim()
		if(retainer_reposition(L))
			return TRUE
		if(cross_level || retainer_frontline_distance(L))
			clear_path()
			return TRUE
		retainer_ready_sidearm()
		return FALSE
	clear_path()
	retainer_aim_and_release(L)
	return TRUE

// Returns -1 on failure, 0 while aiming/cooling down, 1 once a shot is fired.
/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/proc/retainer_aim_and_release(atom/L)
	var/obj/item/gun/ballistic/revolver/grenadelauncher/bow/B = retainer_bow()
	if(!B || !retainer_ready_bow() || IsDeadOrIncap() || !(mobility_flags & MOBILITY_PICKUP))
		retainer_cancel_aim()
		return -1
	if(world.time < next_retainer_attack || next_move > world.time || stamina >= 80)
		return 0
	face_atom(L)
	if(retainer_aim_target != L || retainer_aim_from != get_turf(src) || retainer_aim_bow != B)
		retainer_cancel_aim()
		if(!retainer_load_arrow(B))
			next_retainer_attack = world.time + 2 SECONDS
			retainer_ready_sidearm()
			return -1
		retainer_aim_target = L
		retainer_aim_from = get_turf(src)
		retainer_aim_bow = B
		// The usual bow skill/perception draw time, with a minimum visible wind-up.
		retainer_aim_until = world.time + max(1 SECONDS, 30 - get_skill_level(/datum/skill/combat/bows) * 2 - STAPER + (B.heavy_bow ? 10 - STASTR / 2 : 0))
		visible_message(span_warning("[src] draws [B], aiming at [L]."))
		playsound(src, 'sound/combat/Ranged/bow-draw-01.ogg', 60, FALSE)
		return 0
	if(world.time < retainer_aim_until)
		return 0
	if(!B.chambered?.BB)
		retainer_cancel_aim()
		return -1
	// NPCs don't have client charge state. Use the same casing, damage and projectile code as players.
	if(!retainer_bow_line(L))
		retainer_cancel_aim()
		return -1
	var/datum/intent/previous_intent = used_intent
	var/datum/intent/arc/arc_intent
	if(!retainer_clear_shot(L))
		var/arc_path = retainer_arc_intent_path(B)
		if(!arc_path)
			retainer_cancel_aim()
			return -1
		arc_intent = new arc_path(src, B)
	used_intent = arc_intent
	B.chambered.BB.require_open_z_transition = TRUE
	if(retainer_practicing && L == retainer_practice_target)
		B.chambered.BB.retainer_practice_max_distance = retainer_horizontal_distance(src, L)
	var/fired = B.process_fire(L, src, TRUE, null, BODY_ZONE_CHEST)
	used_intent = previous_intent
	if(arc_intent)
		qdel(arc_intent)
	next_retainer_attack = world.time + 2 SECONDS
	if(fired)
		retainer_clear_aim()
		stamina_add(5)
		var/obj/item/quiver/Q = retainer_quiver()
		if(length(Q?.arrows) <= 3 && world.time >= next_retainer_ammo_banter)
			next_retainer_ammo_banter = world.time + 60 SECONDS
			retainer_answer(length(Q?.arrows) ? "ammo_low" : "ammo_empty")
	else
		retainer_cancel_aim()
	return fired ? 1 : -1

// Ammunition is saved independently of the bow, and only while the physical quiver is retained.
/proc/experimental_retainer_arrow_type(path, profile_id = "huntsman")
	if(profile_id == "arbalist")
		return path in list(/obj/item/ammo_casing/caseless/rogue/heavy_bolt, /obj/item/ammo_casing/caseless/rogue/heavy_bolt/silver)
	return path in list(/obj/item/ammo_casing/caseless/rogue/arrow, /obj/item/ammo_casing/caseless/rogue/arrow/blunt, /obj/item/ammo_casing/caseless/rogue/arrow/stone, /obj/item/ammo_casing/caseless/rogue/arrow/bronze, /obj/item/ammo_casing/caseless/rogue/arrow/iron, /obj/item/ammo_casing/caseless/rogue/arrow/steel, /obj/item/ammo_casing/caseless/rogue/arrow/blacksteel)

/proc/experimental_retainer_arrow_usable(obj/item/ammo_casing/caseless/rogue/A, profile_id = "huntsman")
	return A && !QDELETED(A) && A.BB && !A.obj_broken && !A.obj_destroyed && A.obj_integrity > 0 && experimental_retainer_arrow_type(A.type, profile_id) && !HAS_TRAIT(A, TRAIT_NODROP) && !(A.item_flags & (ABSTRACT|DROPDEL)) && !A.GetComponent(/datum/component/conjured_item) && !A.GetComponent(/datum/component/cursed_item) && !A.GetComponent(/datum/component/magic_item) && !A.GetComponent(/datum/component/enchanted_weapon) && !A.reagents?.total_volume

/proc/experimental_retainer_starting_arrows(profile_id = "huntsman")
	var/list/arrows = list()
	for(var/i in 1 to (profile_id == "arbalist" ? 16 : 40))
		arrows += list(list("type" = profile_id == "arbalist" ? "/obj/item/ammo_casing/caseless/rogue/heavy_bolt" : "/obj/item/ammo_casing/caseless/rogue/arrow/iron", "integrity" = 10))
	return arrows

/proc/experimental_retainer_quiver_type(path, profile_id = "huntsman")
	if(profile_id == "arbalist")
		return path in list(/obj/item/quiver/bolt/heavy, /obj/item/quiver/bolt/heavy/household)
	return path in list(/obj/item/quiver, /obj/item/quiver/household)

/proc/experimental_retainer_ammo_capacity(path, profile_id)
	if(profile_id == "arbalist")
		return path == /obj/item/quiver/bolt/heavy ? 8 : 16
	return path == /obj/item/quiver ? 20 : 40

/proc/experimental_retainer_valid_arrows(list/arrows, capacity = 40, profile_id = "huntsman")
	if(!islist(arrows) || length(arrows) > capacity)
		return FALSE
	for(var/i in 1 to length(arrows))
		var/list/entry = arrows[i]
		if(!islist(entry) || !istext(entry["type"]) || !experimental_retainer_arrow_type(text2path(entry["type"]), profile_id) || !isnum(entry["integrity"]) || entry["integrity"] <= 0 || entry["integrity"] > 100)
			return FALSE
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_restore_arrows()
	var/obj/item/quiver/Q = retainer_quiver()
	if(!Q)
		return
	var/list/arrows = retainer_contract_id ? retainer_saved_arrows : experimental_retainer_starting_arrows(retainer_profile)
	if(!experimental_retainer_valid_arrows(arrows, Q.max_storage, retainer_profile))
		return
	for(var/list/entry as anything in arrows)
		var/path = text2path(entry["type"])
		var/obj/item/ammo_casing/caseless/rogue/A = new path(Q)
		A.obj_integrity = min(A.max_integrity, entry["integrity"])
		if(retainer_contract_id && !SShousing.retainer_hired_this_round[retainer_contract_id])
			A.atc_sealed = TRUE
			A.sellprice = 0
		Q.arrows += A
	Q.update_icon()
	retainer_saved_arrows = null

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_quiver_for_save()
	var/obj/item/quiver/Q = retainer_quiver()
	if(!Q)
		Q = retainer_issued_equipment["beltl"]
	if(!istype(Q) || QDELETED(Q) || Q.obj_destroyed)
		return null
	if(Q.loc == src || retainer_roundend_dropped(Q) || (retainer_rest_equipment && (Q in retainer_rest_equipment) && Q.loc == retainer_rest_turf && retainer_contains(retainer_rest_turf) && !Q.experimental_can_persist_in_property()))
		return Q

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_current_arrows()
	var/list/arrows = list()
	var/obj/item/quiver/Q = retainer_quiver_for_save()
	if(!Q)
		return arrows
	for(var/obj/item/ammo_casing/caseless/rogue/A in Q.arrows)
		if(A.loc != Q || !experimental_retainer_arrow_usable(A, retainer_profile))
			continue
		arrows += list(list("type" = "[A.type]", "integrity" = A.obj_integrity))
		if(length(arrows) >= Q.max_storage)
			break
	return arrows

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_offer_ammunition(mob/living/carbon/human/H, obj/item/I)
	var/obj/item/quiver/Q = retainer_quiver()
	var/obj/item/quiver/supply = I
	if(!Q)
		// Replace a lost quiver with a physical quiver of either supported type.
		if(!experimental_retainer_quiver_type(I.type, retainer_profile) || get_item_by_slot(SLOT_BELT_L) || HAS_TRAIT(I, TRAIT_NODROP) || I.GetComponent(/datum/component/conjured_item))
			retainer_answer("ammo_quiver_missing")
			return FALSE
		for(var/obj/item/ammo_casing/caseless/rogue/A in supply.arrows)
			if(!experimental_retainer_arrow_usable(A, retainer_profile) || A.atc_sealed || (A.loc && A.loc != supply))
				retainer_answer("ammo_unsuitable")
				return FALSE
		if(!H.transferItemToLoc(I, get_turf(src)))
			return FALSE
		if(!equip_to_slot_if_possible(I, SLOT_BELT_L, FALSE, TRUE, TRUE, TRUE))
			H.put_in_hands(I)
			return FALSE
		var/obj/item/previous = retainer_issued_equipment["beltl"]
		retainer_bind_gear(I)
		retainer_issued_equipment["beltl"] = I
		if(previous && previous != I && !QDELETED(previous))
			retainer_destroy_gear_item(previous)
		for(var/obj/item/ammo_casing/caseless/rogue/A in supply.arrows)
			if(!A.loc)
				A.forceMove(supply)
	else
		if(length(Q.arrows) >= Q.max_storage)
			retainer_answer("ammo_full")
			return FALSE
		var/received = 0
		if(istype(supply))
			for(var/obj/item/ammo_casing/caseless/rogue/A in supply.arrows.Copy())
				if(!experimental_retainer_arrow_usable(A, retainer_profile) || A.atc_sealed || (A.loc && A.loc != supply))
					continue
				A.forceMove(Q)
				supply.arrows -= A
				Q.arrows += A
				received++
				if(length(Q.arrows) >= Q.max_storage)
					break
			supply.update_icon()
		else
			var/obj/item/ammo_casing/caseless/rogue/A = I
			if(experimental_retainer_arrow_usable(A, retainer_profile) && !A.atc_sealed && H.transferItemToLoc(A, Q))
				Q.arrows += A
				received++
		if(!received)
			retainer_answer("ammo_unsuitable")
			return FALSE
		Q.update_icon()
	retainer_answer("ammo_received")
	if(retainer_contract_id && !SShousing.update_retainer_contract(src, list("kit" = retainer_current_kit(), "equipment" = retainer_current_donated_equipment(), "decorations" = retainer_current_decorations(), "arrows" = retainer_current_arrows(), "quiver_type" = retainer_current_quiver_type())))
		to_chat(H, span_warning("The arrows were handed over, but the registry could not record them until round end."))
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_current_quiver_type()
	var/obj/item/quiver/Q = retainer_quiver_for_save()
	if(Q && experimental_retainer_quiver_type(Q.type, retainer_profile))
		return "[Q.type]"
	return null

// Non-combat practice is a single shot, not a way to bypass a retainer's aggression rules.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_request_practice(mob/living/carbon/human/H)
	return

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_cancel_practice()
	return

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/retainer_request_practice(mob/living/carbon/human/H)
	if(mode != NPC_AI_IDLE || target || retainer_warned || retainer_rest_until || retainer_rest_equipment || retainer_gear_busy || world.time < retainer_alert_until || !retainer_contains(get_turf(src)) || !retainer_contains(get_turf(H)))
		retainer_answer("assignment_busy")
		return
	var/obj/item/gun/ballistic/revolver/grenadelauncher/B = retainer_bow()
	if(!B || B.obj_broken || get_num_arms(FALSE) < 2)
		retainer_answer("practice_no_bow")
		return
	if(!retainer_has_ammo())
		retainer_answer("ammo_empty")
		return
	retainer_cancel_practice()
	retainer_practicing = TRUE
	retainer_practice_owner = H
	retainer_practice_listening = TRUE
	retainer_practice_expires = world.time + 15 SECONDS
	retainer_errand = null
	clear_path()
	RegisterSignal(H, COMSIG_MOB_POINTED, PROC_REF(retainer_practice_pointed))
	addtimer(CALLBACK(src, PROC_REF(retainer_practice_expire), retainer_practice_expires), 15 SECONDS)
	retainer_answer("practice_point")

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/proc/retainer_practice_pointed(datum/source, atom/pointed_atom)
	SIGNAL_HANDLER
	if(source == retainer_practice_owner && retainer_practice_listening)
		INVOKE_ASYNC(src, PROC_REF(retainer_practice_select), source, pointed_atom)

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/proc/retainer_practice_select(mob/living/carbon/human/H, atom/A)
	if(!retainer_practicing || !retainer_practice_listening || H != retainer_practice_owner)
		return
	if(world.time > retainer_practice_expires || !retainer_owned_by(H) || !retainer_contains(get_turf(H)) || mode != NPC_AI_IDLE || target || retainer_warned)
		retainer_cancel_practice()
		return
	// The pinned target sits on the same turf as its stake; the stake forwards arrow hits to it.
	var/obj/item/target/item_target = A
	if(istype(item_target) && item_target.pinnedLoc)
		A = item_target.pinnedLoc
	if(!retainer_practice_target_allowed(A))
		retainer_answer("practice_bad_target")
		return
	if(!retainer_clear_shot(A))
		retainer_answer("practice_blocked")
		return
	UnregisterSignal(H, COMSIG_MOB_POINTED)
	retainer_practice_listening = FALSE
	retainer_practice_target = A
	retainer_practice_expires = world.time + 10 SECONDS
	addtimer(CALLBACK(src, PROC_REF(retainer_practice_expire), retainer_practice_expires), 10 SECONDS)
	retainer_answer("practice_ready")

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/proc/retainer_practice_target_allowed(atom/A)
	if(!A || QDELETED(A) || A == src || (!isturf(A) && !isturf(A.loc)))
		return FALSE
	var/turf/T = get_turf(A)
	if(!T || !retainer_contains(T) || T.z != z || retainer_horizontal_distance(src, T) < 2 || retainer_horizontal_distance(src, T) > retainer_ranged_range)
		return FALSE
	if(isturf(A))
		return !T.density && !T.opacity
	var/obj/structure/target_stake/stake = A
	return istype(stake) && !length(stake.buckled_mobs)

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/proc/retainer_practice_expire(deadline)
	if(!retainer_practicing || deadline != retainer_practice_expires || world.time < deadline)
		return
	retainer_cancel_practice()
	if(stat == CONSCIOUS && mode == NPC_AI_IDLE && !retainer_warned && !client)
		retainer_answer("practice_expired")

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/retainer_cancel_practice()
	if(!retainer_practicing)
		return
	if(retainer_practice_listening && retainer_practice_owner && !QDELETED(retainer_practice_owner))
		UnregisterSignal(retainer_practice_owner, COMSIG_MOB_POINTED)
	if(retainer_practice_target && retainer_aim_target == retainer_practice_target)
		retainer_cancel_aim()
	retainer_practicing = FALSE
	retainer_practice_owner = null
	retainer_practice_target = null
	retainer_practice_listening = FALSE
	retainer_practice_expires = 0

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman/npc_idle()
	if(!retainer_practicing)
		return ..()
	if(retainer_warned || target || retainer_rest_until || retainer_gear_busy || IsDeadOrIncap() || world.time > retainer_practice_expires || !retainer_owned_by(retainer_practice_owner) || !retainer_contains(get_turf(retainer_practice_owner)))
		retainer_cancel_practice()
		return ..()
	clear_path()
	wander = FALSE
	if(!retainer_practice_target)
		cmode = FALSE
		return
	if(!retainer_practice_target_allowed(retainer_practice_target) || !retainer_clear_shot(retainer_practice_target))
		retainer_answer("practice_blocked")
		retainer_cancel_practice()
		return ..()
	var/result = retainer_aim_and_release(retainer_practice_target)
	if(result)
		retainer_cancel_practice()
		retainer_holster_weapons()
		if(result > 0)
			retainer_answer("practice_done")
		else
			retainer_answer("practice_no_bow")

// The knight uses the Frost Challenger's intent scoring and windup defense, without
// its boss resource pool, hidden opponent data, arena logic or special attacks.
/mob/living/carbon/human/species/human/northern/household_guard/tier_three
	retainer_tier = 3

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/knight
	retainer_profile = "knight"
	retainer_job_title = "Household Knight"
	retainer_dialogue_file = "strings/rt/retainers/knight.json"
	dodgetime = 2 SECONDS
	possible_rmb_intents = list(/datum/rmb_intent/feint, /datum/rmb_intent/riposte, /datum/rmb_intent/aimed)
	var/next_knight_defense = 0
	var/knight_recover_until = 0
	var/next_knight_recovery = 0
	var/knight_last_intent

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/knight/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_MOB_ITEM_ATTACK_POST_SWINGDELAY, PROC_REF(knight_validate_swing))

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/knight/proc/knight_validate_swing(datum/source, mob/living/victim, mob/living/attacker, obj/item/W)
	SIGNAL_HANDLER
	if(client || attacker != src)
		return
	// A lengthy swing may finish after a trespasser leaves or the master calls us off.
	if(experimental_retainer_controlled(victim) || mode != NPC_AI_HUNT || !should_target(victim) || (!retainer_defending_self && !retainer_is_intruder(victim)) || !Adjacent(victim) || !retainer_target_visible(victim) || IsDeadOrIncap() || get_active_held_item() != W)
		return COMPONENT_ITEM_NO_ATTACK

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/knight/back_to_idle()
	. = ..()
	knight_recover_until = 0
	knight_last_intent = null

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/knight/retainer_draw_weapons()
	. = ..()
	if(retainer_gear_busy || IsDeadOrIncap() || !(mobility_flags & MOBILITY_PICKUP) || is_swinging())
		return
	var/obj/item/W = retainer_tracked_weapon("r_hand")
	if(!W || !get_held_index_of_item(W))
		return
	if(get_active_held_item() != W)
		swap_hand()
	if(get_active_held_item() == W && !get_inactive_held_item() && get_num_arms() >= 2 && !W.obj_broken && W.gripped_intents && !W.wielded)
		W.wield(src, FALSE)

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/knight/retainer_holster_weapons()
	if(is_swinging())
		return
	if(!retainer_gear_busy && !IsDeadOrIncap() && (mobility_flags & MOBILITY_PICKUP))
		var/obj/item/W = retainer_tracked_weapon("r_hand")
		if(W && get_held_index_of_item(W) && (W.wielded || W.altgripped))
			W.ungrip(src, FALSE)
	return ..()

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/knight/handle_combat()
	// Keep the household guard's authorization, visibility and pursuit rules.
	if(mode != NPC_AI_HUNT || !should_target(target) || (!retainer_defending_self && !retainer_is_intruder(target)))
		return ..()
	if(!retainer_target_visible(target) || IsDeadOrIncap() || is_swinging())
		return ..()
	if(retainer_try_evade_special())
		return TRUE
	var/obj/item/W = get_active_held_item()
	if(!istype(W, /obj/item/rogueweapon) || !W.can_parry || W.obj_broken)
		return ..()
	var/fatigue = max_stamina ? stamina / max_stamina : 0
	var/recovery_threshold = retainer_tactics() == 1 ? 0.75 : (retainer_tactics() == -1 ? 0.5 : 0.65)
	if(fatigue >= recovery_threshold && world.time >= next_knight_recovery)
		knight_recover_until = world.time + (retainer_tier == 4 ? 1 SECONDS : 2 SECONDS)
		next_knight_recovery = world.time + 8 SECONDS
	if(fatigue <= 0.35)
		knight_recover_until = 0
	retainer_knight_call()
	// Like the challenger's ordinary profile, only react to a visible windup.
	// Native guard still consumes stamina, has its own cooldown and can be feinted.
	if(Adjacent(target) && target.is_swinging() && fatigue < 0.65 && world.time >= next_knight_defense && !has_status_effect(/datum/status_effect/debuff/clashcd) && !has_status_effect(/datum/status_effect/buff/clash))
		next_knight_defense = world.time + 2 SECONDS
		if(prob(70))
			face_atom(target)
			d_intent = INTENT_PARRY
			swap_rmb_intent(/datum/rmb_intent/riposte)
			if(try_special_attack(target) && has_status_effect(/datum/status_effect/buff/clash))
				return TRUE
	if(world.time < knight_recover_until && Adjacent(target) && !retainer_enemy_open(target) && !retainer_defending_household)
		clear_path()
		face_atom(target)
		retainer_combat_footwork(target, TRUE)
		return TRUE
	return ..()

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/knight/do_best_melee_attack(mob/living/victim)
	if(!should_target(victim) || (!retainer_defending_self && !retainer_is_intruder(victim)) || !Adjacent(victim) || !retainer_target_visible(victim) || is_swinging() || IsDeadOrIncap() || has_status_effect(/datum/status_effect/debuff/clickcd))
		return FALSE
	retainer_draw_weapons()
	var/obj/item/rogueweapon/W = get_active_held_item()
	if(!istype(W))
		return ..()
	if(W.obj_broken || (W.twohands_required && !W.wielded))
		return FALSE
	var/fatigue = max_stamina ? stamina / max_stamina : 0
	if(retainer_try_tactical_attack(victim))
		return TRUE
	// Aimed strikes punish an opening. Otherwise use the normal attack cadence.
	var/opening = victim.IsOffBalanced() || !(victim.mobility_flags & MOBILITY_STAND) || victim.has_status_effect(/datum/status_effect/debuff/exposed) || victim.has_status_effect(/datum/status_effect/debuff/vulnerable)
	swap_rmb_intent(opening ? /datum/rmb_intent/aimed : /datum/rmb_intent/feint)
	var/mob/living/carbon/human/H = victim
	var/armored = istype(H) && H.wear_armor && H.wear_armor.armor_class >= ARMOR_CLASS_MEDIUM
	// Adapted from select_weapon_intent() in the Frost Challenger.
	var/best = 0
	var/best_score = -INFINITY
	var/index = 0
	for(var/datum/intent/I as anything in possible_a_intents)
		index++
		// Household guards must not use sweeps that can hit their employer or guests.
		if(I.no_attack || I.tranged || I.cleave || get_dist(src, victim) > I.reach)
			continue
		var/score = 50 + I.damfactor * 5 - I.swingdelay * 2 - I.clickcd * 0.25
		if(opening)
			score += I.damfactor * 15
		if(armored && (I.blade_class == BCLASS_BLUNT || findtext(lowertext(I.name), "thrust")))
			score += 12
		if(fatigue > 0.4)
			score -= I.releasedrain * 3 + I.swingdelay
		if(knight_last_intent == I.type)
			score -= 4
		score += rand(-3, 3)
		if(score > best_score)
			best_score = score
			best = index
	if(!best)
		return FALSE
	rog_intent_change(best)
	knight_last_intent = a_intent.type
	used_intent = a_intent
	W.melee_attack_chain(src, victim)
	return TRUE

// Battlemages use the same action cooldowns, resources and casting channels as player mages.
/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage
	retainer_profile = "battlemage"
	retainer_job_title = "Household Battlemage"
	retainer_dialogue_file = "strings/rt/retainers/battlemage.json"
	retainer_ranged = TRUE
	var/list/mage_spells = list()
	var/datum/action/cooldown/spell/mage_casting
	var/atom/mage_cast_target
	var/mage_cast_cancelled = FALSE
	var/next_mage_cast = 0
	var/next_mage_step = 0

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/after_creation()
	..()
	if(QDELETED(src) || !retainer_outfit_ready || length(mage_spells))
		return
	var/static/list/spell_types = list(
		"bolt" = /datum/action/cooldown/spell/projectile/greater_arcyne_bolt/household,
		"lightning" = /datum/action/cooldown/spell/projectile/lightning_bolt/household,
		"crush" = /datum/action/cooldown/spell/crush/household,
		"geas" = /datum/action/cooldown/spell/geas/household,
		"ward" = /datum/action/cooldown/spell/conjure_arcyne_ward/household,
		"bestow" = /datum/action/cooldown/spell/bestow_ward/household,
		"defense" = /datum/action/cooldown/spell/augment_buff/augment_defense/household,
		"fortitude" = /datum/action/cooldown/spell/augment_buff/fortitude/household
	)
	for(var/spell_id in spell_types)
		var/spell_path = spell_types[spell_id]
		var/datum/action/cooldown/spell/S = new spell_path(src)
		S.Grant(src)
		if(!QDELETED(S) && S.owner == src)
			mage_spells[spell_id] = S
	if(retainer_profile == "archmage")
		var/datum/action/cooldown/spell/mending/household/M = new(src)
		M.Grant(src)
		if(!QDELETED(M) && M.owner == src)
			mage_spells["mending"] = M

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/Destroy()
	retainer_cancel_aim()
	for(var/spell_id in mage_spells)
		var/datum/action/cooldown/spell/S = mage_spells[spell_id]
		if(!QDELETED(S))
			qdel(S)
	mage_spells.Cut()
	return ..()

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/proc/mage_enemy_allowed(atom/A)
	var/mob/living/L = A
	return istype(L) && !client && retainer_ready && !retainer_roundend_turf && mode == NPC_AI_HUNT && !IsDeadOrIncap() && should_target(L) && (retainer_defending_self || retainer_is_intruder(L)) && retainer_target_visible(L) && retainer_horizontal_distance(src, L) <= retainer_ranged_range

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/proc/mage_ally_allowed(atom/A)
	var/mob/living/carbon/human/H = A
	if(!istype(H) || QDELETED(H) || client || !retainer_ready || retainer_roundend_turf || mode != NPC_AI_HUNT || IsDeadOrIncap() || H.stat != CONSCIOUS || H == target || H.z != z || !retainer_contains(get_turf(src)) || !retainer_contains(get_turf(H)) || !retainer_target_visible(H))
		return FALSE
	if(H == src || retainer_is_holder(H))
		return TRUE
	var/mob/living/carbon/human/species/human/northern/household_guard/G = H
	return istype(G) && retainer_holder && G.retainer_holder == retainer_holder && G.retainer_property_id == retainer_property_id

// Ground spells are only for isolated enemies. Recheck the actual affected tiles at impact.
/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/proc/mage_area_clear(turf/T, radius, mob/living/L)
	if(!T || !mage_enemy_allowed(L) || get_turf(L) != T || T.z != z)
		return FALSE
	for(var/turf/affected in range(radius, T))
		if(!retainer_contains(affected))
			return FALSE
		for(var/mob/living/M in affected)
			if(M != L)
				return FALSE
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/proc/mage_needs_defense(mob/living/L)
	return L.has_status_effect(/datum/status_effect/debuff/exposed) || L.has_status_effect(/datum/status_effect/debuff/vulnerable) || L.has_status_effect(/datum/status_effect/debuff/feinted) || L.has_status_effect(/datum/status_effect/debuff/cast_disrupted)

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/proc/mage_try_cast(spell_id, atom/A)
	var/datum/action/cooldown/spell/S = mage_spells[spell_id]
	if(!mage_casting && spell_id == "bolt" && !QDELETED(S))
		var/datum/action/cooldown/spell/projectile/P = S
		P.arc_mode = !retainer_clear_shot(A) && retainer_clear_shot(A, null, TRUE)
	if(mage_casting || QDELETED(S) || S.owner != src || !S.IsAvailable(FALSE) || !S.is_valid_target(A) || retainer_horizontal_distance(src, A) > S.cast_range)
		return FALSE
	mage_casting = S
	mage_cast_target = A
	mage_cast_cancelled = FALSE
	clear_path()
	if(A != src)
		face_atom(A)
	select_zone(BODY_ZONE_CHEST)
	// Trigger may sleep during the native NPC casting channel. Don't hold up the mob AI subsystem.
	INVOKE_ASYNC(src, PROC_REF(mage_run_cast), S, A)
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/proc/mage_run_cast(datum/action/cooldown/spell/S, atom/A)
	if(!mage_cast_cancelled && mage_casting == S && !QDELETED(S) && S.owner == src && S.IsAvailable(FALSE) && S.is_valid_target(A))
		S.Trigger(0, A)
	if(QDELETED(src))
		return
	if(mage_casting == S)
		mage_casting = null
		mage_cast_target = null
		mage_cast_cancelled = FALSE
		// Native spell cooldowns are per spell; keep a short shared pause between invocations.
		next_mage_cast = world.time + 2 SECONDS

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/retainer_cancel_aim()
	if(!mage_casting)
		return
	mage_cast_cancelled = TRUE
	if(!QDELETED(mage_casting) && mage_casting.currently_charging)
		mage_casting.cancel_casting()
	// mage_run_cast clears the slot when the interrupted do_after returns.

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/proc/mage_reposition(mob/living/L, retreat = FALSE)
	if(world.time < next_mage_step || !(mobility_flags & MOBILITY_MOVE) || is_move_blocked_by_grab() || is_swinging())
		return FALSE
	next_mage_step = world.time + 1.5 SECONDS
	var/distance = retainer_horizontal_distance(src, L)
	for(var/direction in shuffle(list(NORTH, SOUTH, EAST, WEST)))
		var/turf/T = get_step(src, direction)
		if(!T || !retainer_contains(T) || !SShousing.retainer_floor(T) || !retainer_shot_turf_clear(T, L))
			continue
		if(retreat && retainer_horizontal_distance(T, L) <= distance)
			continue
		if(!retainer_clear_shot(L, T, TRUE))
			continue
		clear_path()
		if(retainer_combat_step(direction))
			return TRUE
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/retainer_handle_ranged(mob/living/L)
	if(mage_casting)
		if(QDELETED(mage_casting) || !mage_casting.is_valid_target(mage_cast_target))
			retainer_cancel_aim()
		clear_path()
		return TRUE
	var/cross_level = L.z != z
	var/distance = retainer_horizontal_distance(src, L)
	if(!mage_enemy_allowed(L))
		return cross_level
	if(!cross_level && retainer_backline_retreat(L))
		return TRUE
	if((anti_magic_check() && !HAS_TRAIT(src, TRAIT_SPELL_DISPERSION)) || HAS_TRAIT(src, TRAIT_SPELLBLOCK) || HAS_TRAIT(src, TRAIT_SPELLCOCKBLOCK) || !can_speak_vocal())
		if(cross_level || (distance > 1 && retainer_frontline_distance(L)))
			clear_path()
			return TRUE
		return FALSE // staff combat if cornered
	if(!retainer_clear_shot(L, null, TRUE))
		if(mage_reposition(L))
			return TRUE
		if(cross_level || (distance > 1 && retainer_frontline_distance(L)))
			clear_path()
			return TRUE
		return FALSE
	var/fatigue = max_stamina ? stamina / max_stamina : 0
	if(fatigue >= 0.75)
		if(distance <= 2 && mage_reposition(L, TRUE))
			return TRUE
		if(distance > 2 || cross_level)
			clear_path()
			return TRUE
		return FALSE
	if(world.time < next_mage_cast || next_move > world.time || is_swinging())
		if(distance > 2 || cross_level)
			clear_path()
			return TRUE
		return FALSE
	if(cross_level)
		if(mage_try_cast("lightning", L) || mage_try_cast("bolt", L))
			return TRUE
		clear_path()
		return TRUE
	if(retainer_tactics() == -1 && distance <= 3 && mage_reposition(L, TRUE))
		return TRUE
	if(mage_needs_defense(src) && mage_try_cast("defense", src))
		return TRUE
	// A ward is costly and exposes the caster. Only conjure it when there is room to channel it.
	if(distance >= 6 && fatigue <= 0.25 && !skin_armor && mage_try_cast("ward", src))
		return TRUE
	// Don't search the map for recipients: just nearby household defenders.
	if(distance >= 3 && fatigue < 0.55 && retainer_tactics() != 1)
		for(var/mob/living/carbon/human/H in view(4, src))
			if(H == src || !mage_ally_allowed(H))
				continue
			if(mage_needs_defense(H) && mage_try_cast("defense", H))
				return TRUE
			if(!H.skin_armor && mage_try_cast("bestow", H))
				return TRUE
	if(distance >= 4 && fatigue < 0.4 && !has_status_effect(/datum/status_effect/buff/fortitude) && mage_try_cast("fortitude", src))
		return TRUE
	if(!cross_level && distance >= 2 && distance <= 4 && mage_area_clear(get_turf(L), 1, L) && mage_try_cast("geas", L))
		return TRUE
	// Lightning is particularly useful against someone closing the gap.
	if(distance <= 3 && mage_try_cast("lightning", L))
		return TRUE
	var/mob/living/carbon/human/H = L
	if(!cross_level && istype(H) && H.wear_armor && H.wear_armor.armor_class >= ARMOR_CLASS_MEDIUM && mage_try_cast("crush", L))
		return TRUE
	if(mage_try_cast("bolt", L) || mage_try_cast("lightning", L))
		return TRUE
	if(!cross_level && mage_try_cast("crush", L))
		return TRUE
	if(distance <= 2 && !cross_level)
		if(mage_reposition(L, TRUE))
			return TRUE
		return FALSE // staff fallback, using existing NPC attack logic
	clear_path()
	return TRUE

// These private spell variants retain all native costs, FX, damage, defenses and cooldowns.
// The only changes are target authorization and collateral protection.
/datum/action/cooldown/spell/proc/household_mage_allowed(atom/A, support = FALSE, release = FALSE)
	var/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/G = owner
	if(!istype(G) || (release && (G.mage_casting != src || G.mage_cast_target != A || G.mage_cast_cancelled)))
		return FALSE
	if(G.mage_casting == src && G.mage_cast_cancelled)
		return FALSE
	if(support)
		return G.mage_ally_allowed(A)
	if(!G.mage_enemy_allowed(A))
		return FALSE
	var/datum/action/cooldown/spell/projectile/P = src
	return G.retainer_clear_shot(A, null, !istype(P) || (P.arc_mode && P.projectile_type_arc))

/datum/action/cooldown/spell/projectile/greater_arcyne_bolt/household
	abstract_type = /datum/action/cooldown/spell/projectile/greater_arcyne_bolt/household
	projectile_type = /obj/projectile/magic/greater_arcyne_bolt/household
	projectile_type_arc = /obj/projectile/magic/greater_arcyne_bolt/household/arc

/datum/action/cooldown/spell/projectile/greater_arcyne_bolt/household/is_valid_target(atom/A)
	return ..() && household_mage_allowed(A)

/datum/action/cooldown/spell/projectile/greater_arcyne_bolt/household/cast(atom/A)
	if(!household_mage_allowed(A, FALSE, TRUE))
		return FALSE
	return ..()

/datum/action/cooldown/spell/projectile/lightning_bolt/household
	abstract_type = /datum/action/cooldown/spell/projectile/lightning_bolt/household
	projectile_type = /obj/projectile/magic/lightning/household

/datum/action/cooldown/spell/projectile/lightning_bolt/household/is_valid_target(atom/A)
	return ..() && household_mage_allowed(A)

/datum/action/cooldown/spell/projectile/lightning_bolt/household/cast(atom/A)
	if(!household_mage_allowed(A, FALSE, TRUE))
		return FALSE
	return ..()

// Even if someone walks into the line after release, the spell dissipates rather than hitting
// them (or a door/wall). Do this before bullet_act(), not in on_hit() after damage.
/proc/household_mage_projectile_allowed(obj/projectile/P, atom/A)
	var/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/G = P.firer
	return !QDELETED(G) && istype(G) && A == P.original && !experimental_retainer_controlled(A) && G.mage_enemy_allowed(A)

/obj/projectile/magic/greater_arcyne_bolt/household
	require_open_z_transition = TRUE

/obj/projectile/magic/greater_arcyne_bolt/household/arc
	name = "arced greater arcyne bolt"
	damage = 41 // Native arc damage, not the direct bolt's damage.
	arcshot = TRUE

/obj/projectile/magic/greater_arcyne_bolt/household/process_hit(turf/T, atom/target, qdel_self, hit_something = FALSE)
	if(target && !household_mage_projectile_allowed(src, target))
		qdel(src)
		return FALSE
	return ..()

/obj/projectile/magic/lightning/household
	require_open_z_transition = TRUE

/obj/projectile/magic/lightning/household/process_hit(turf/T, atom/target, qdel_self, hit_something = FALSE)
	if(target && !household_mage_projectile_allowed(src, target))
		qdel(src)
		return FALSE
	return ..()

/datum/action/cooldown/spell/crush/household
	abstract_type = /datum/action/cooldown/spell/crush/household
	var/mob/living/household_victim

/datum/action/cooldown/spell/crush/household/is_valid_target(atom/A)
	var/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/G = owner
	return ..() && household_mage_allowed(A) && G.mage_area_clear(get_turf(A), 0, A)

/datum/action/cooldown/spell/crush/household/cast(atom/A)
	if(!household_mage_allowed(A, FALSE, TRUE) || !is_valid_target(A))
		return FALSE
	household_victim = A
	return ..()

/datum/action/cooldown/spell/crush/household/crush_strike(turf/T, mob/living/carbon/human/caster)
	var/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/G = caster
	var/mob/living/L = household_victim
	household_victim = null
	if(istype(G) && G.mage_area_clear(T, 0, L))
		return ..()

/datum/action/cooldown/spell/geas/household
	abstract_type = /datum/action/cooldown/spell/geas/household
	var/mob/living/household_victim

/datum/action/cooldown/spell/geas/household/is_valid_target(atom/A)
	var/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/G = owner
	return ..() && household_mage_allowed(A) && G.mage_area_clear(get_turf(A), area_of_effect, A)

/datum/action/cooldown/spell/geas/household/cast(atom/A)
	if(!household_mage_allowed(A, FALSE, TRUE) || !is_valid_target(A))
		return FALSE
	household_victim = A
	return ..()

/datum/action/cooldown/spell/geas/household/apply_geas(turf/T, mob/living/caster)
	var/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/G = caster
	var/mob/living/L = household_victim
	household_victim = null
	if(istype(G) && G.mage_area_clear(T, area_of_effect, L))
		return ..()

/datum/action/cooldown/spell/conjure_arcyne_ward/household
	abstract_type = /datum/action/cooldown/spell/conjure_arcyne_ward/household

/datum/action/cooldown/spell/conjure_arcyne_ward/household/is_valid_target(atom/A)
	var/mob/living/carbon/human/H = owner
	return ..() && A == owner && household_mage_allowed(A, TRUE) && !H.skin_armor

/datum/action/cooldown/spell/conjure_arcyne_ward/household/cast(atom/A)
	if(!household_mage_allowed(A, TRUE, TRUE) || !is_valid_target(A))
		return FALSE
	return ..()

/datum/action/cooldown/spell/bestow_ward/household
	abstract_type = /datum/action/cooldown/spell/bestow_ward/household

/datum/action/cooldown/spell/bestow_ward/household/is_valid_target(atom/A)
	var/mob/living/carbon/human/H = A
	return ..() && household_mage_allowed(A, TRUE) && istype(H) && H != owner && !H.skin_armor

/datum/action/cooldown/spell/bestow_ward/household/cast(atom/A)
	if(!household_mage_allowed(A, TRUE, TRUE) || !is_valid_target(A))
		return FALSE
	return ..()

/datum/action/cooldown/spell/augment_buff/augment_defense/household
	abstract_type = /datum/action/cooldown/spell/augment_buff/augment_defense/household

/datum/action/cooldown/spell/augment_buff/augment_defense/household/is_valid_target(atom/A)
	return ..() && household_mage_allowed(A, TRUE)

/datum/action/cooldown/spell/augment_buff/augment_defense/household/cast(atom/A)
	if(!household_mage_allowed(A, TRUE, TRUE))
		return FALSE
	return ..()

/datum/action/cooldown/spell/augment_buff/fortitude/household
	abstract_type = /datum/action/cooldown/spell/augment_buff/fortitude/household

/datum/action/cooldown/spell/augment_buff/fortitude/household/is_valid_target(atom/A)
	return ..() && household_mage_allowed(A, TRUE)

/datum/action/cooldown/spell/augment_buff/fortitude/household/cast(atom/A)
	if(!household_mage_allowed(A, TRUE, TRUE))
		return FALSE
	return ..()

// Round-local combat information, never part of a property's save. Only actual
// retaliation seeds the list; hearing another guard does not renew a threat.
/datum/retainer_combat_group
	var/holder
	var/list/threats = list()
	var/list/threat_victims = list()
	var/next_knight_call = 0
	var/next_veteran_call = 0
	var/next_alarm = 0
	var/gate_siege_until = 0
	var/list/gate_hostiles = list()

/datum/retainer_combat_group/proc/prune()
	for(var/datum/weakref/threat_ref as anything in threats)
		var/mob/living/L = threat_ref.resolve()
		// Magical sleep is not a defeated foe. Allow time for the mob's
		// consciousness to update after the enchantment ends.
		if(L && !QDELETED(L) && L.stat != DEAD && world.time < L.retainer_control_until && (experimental_retainer_controlled(L) || L.stat != CONSCIOUS))
			continue
		if(!L || QDELETED(L) || L.stat != CONSCIOUS || world.time >= threats[threat_ref])
			threats -= threat_ref
			threat_victims -= threat_ref

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_combat_group(create = FALSE)
	if(!retainer_holder || !retainer_property_id || !SShousing)
		return null
	var/datum/experimental_property_record/record = SShousing.get_property_record(retainer_property_id)
	if(record?.holder_id != retainer_holder)
		return null
	var/datum/retainer_combat_group/group = SShousing.retainer_combat_groups[retainer_property_id]
	if(group && group.holder != retainer_holder)
		SShousing.retainer_combat_groups -= retainer_property_id
		qdel(group)
		group = null
	if(!group && create)
		group = new
		group.holder = retainer_holder
		SShousing.retainer_combat_groups[retainer_property_id] = group
	return group

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_combat_ally(mob/living/carbon/human/species/human/northern/household_guard/G)
	return istype(G) && G != src && !QDELETED(G) && !G.client && G.retainer_ready && G.stat != DEAD && !G.retainer_roundend_turf && retainer_holder && G.retainer_holder == retainer_holder && G.retainer_property_id == retainer_property_id && G.z == z && retainer_contains(get_turf(G))

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_shared_enemy(mob/living/L)
	if(!retainer_valid_target(L) || !retainer_target_visible(L) || retainer_is_holder(L) || experimental_retainer_controlled(L))
		return FALSE
	var/mob/living/carbon/human/H = L
	if(istype(H) && (retainer_guest_allowed(H) || retainer_gate_relief(H)) && !retainer_gate_hostile(H))
		return FALSE
	var/mob/living/carbon/human/species/human/northern/household_guard/G = L
	if(istype(G) && G.retainer_property_id == retainer_property_id)
		return FALSE
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_coord_report(mob/living/L, mob/living/victim = null, genuine_attack = TRUE)
	if(genuine_attack && !retainer_roundend_turf && !retainer_is_holder(L))
		retainer_gate_record_attack(L)
	if(!retainer_shared_enemy(L) || retainer_roundend_turf)
		if(genuine_attack && !retainer_roundend_turf && retainer_gate_hostile(L))
			retainer_raise_alarm(retainer_combat_group())
		return
	var/datum/retainer_combat_group/group = retainer_combat_group(TRUE)
	if(!group)
		return
	group.prune()
	var/datum/weakref/threat_ref = WEAKREF(L)
	if(!(threat_ref in group.threats) && length(group.threats) >= 8)
		var/datum/weakref/oldest = group.threats[1]
		group.threats -= oldest
		group.threat_victims -= oldest
	group.threats[threat_ref] = world.time + 18 SECONDS
	group.threat_victims[threat_ref] = WEAKREF(victim ? victim : src)
	retainer_raise_alarm(group)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_tactics()
	return world.time < retainer_tactical_until ? retainer_tactical_stance : 0

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_enemy_open(mob/living/L)
	return L && (L.IsOffBalanced() || !(L.mobility_flags & MOBILITY_STAND) || L.has_status_effect(/datum/status_effect/debuff/exposed) || L.has_status_effect(/datum/status_effect/debuff/vulnerable))

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_coord_tick()
	if(world.time < next_retainer_coordination || world.time < retainer_coord_standdown_until || retainer_roundend_turf || IsDeadOrIncap() || is_swinging() || retainer_practicing || HAS_TRAIT(src, TRAIT_PACIFISM))
		return
	next_retainer_coordination = world.time + 3 SECONDS
	var/datum/retainer_combat_group/group = retainer_combat_group()
	if(!group || !length(group.threats))
		return
	// Keep an already reported threat active while an ally is visibly engaging it.
	// Never seed a new threat from proximity or idle wandering.
	if(mode == NPC_AI_HUNT && retainer_shared_enemy(target))
		var/datum/weakref/current = WEAKREF(target)
		if(current in group.threats)
			group.threats[current] = world.time + 18 SECONDS
			if(current in group.gate_hostiles)
				group.gate_siege_until = world.time + 5 MINUTES
	group.prune()
	if(!length(group.threats))
		return
	// Don't abandon a close melee, an ongoing ranged attack or personal self-defense.
	if(mode == NPC_AI_HUNT && !experimental_retainer_controlled(target) && (retainer_ranged || Adjacent(target) || (retainer_defending_self && !retainer_defending_household)))
		return
	var/list/engaged = list()
	if(length(group.threats) > 1)
		for(var/mob/living/carbon/human/species/human/northern/household_guard/G in view(6, src))
			if(retainer_combat_ally(G) && G.mode == NPC_AI_HUNT && !G.retainer_ranged && G.target)
				engaged[G.target] = (isnum(engaged[G.target]) ? engaged[G.target] : 0) + 1
	var/mob/living/best
	var/best_score = -INFINITY
	for(var/datum/weakref/threat_ref as anything in group.threats)
		var/mob/living/L = threat_ref.resolve()
		if(!retainer_shared_enemy(L))
			continue
		var/score = 20 - retainer_horizontal_distance(src, L)
		var/datum/weakref/victim_ref = group.threat_victims[threat_ref]
		var/mob/living/victim = victim_ref?.resolve()
		if(victim && retainer_target_visible(victim))
			if(retainer_is_holder(victim))
				score += 6
			else
				var/mob/living/carbon/human/species/human/northern/household_guard/G = victim
				if(retainer_combat_ally(G) && G.retainer_ranged)
					score += 5
		if(!retainer_ranged && isnum(engaged[L]))
			score -= min(engaged[L], 2) * 2
		if(L == target)
			score += 4 // avoid changing targets just because another enemy stepped closer
		if(retainer_enemy_open(L))
			score += 3
		if(score > best_score)
			best = L
			best_score = score
	if(best && (mode != NPC_AI_HUNT || best != target))
		// Native retaliation handles weapons, path cancellation and defended-household flags.
		retaliate(best, TRUE, TRUE, TRUE)

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/knight/proc/retainer_knight_call()
	if(!can_speak_vocal() || retainer_roundend_turf || !retainer_shared_enemy(target))
		return
	var/datum/retainer_combat_group/group = retainer_combat_group(TRUE)
	if(!group || world.time < group.next_knight_call)
		return
	var/list/allies = list()
	var/same_target = FALSE
	var/pressure = max_stamina && stamina / max_stamina >= 0.6
	for(var/mob/living/carbon/human/species/human/northern/household_guard/G in view(6, src))
		if(!retainer_combat_ally(G) || G.mode != NPC_AI_HUNT || G.IsDeadOrIncap() || !G.can_hear() || !G.retainer_shared_enemy(G.target))
			continue
		allies += G
		if(G.target == target)
			same_target = TRUE
		if(G.max_stamina && G.stamina / G.max_stamina >= 0.6)
			pressure = TRUE
	if(!length(allies))
		return
	var/stance = 0
	if(pressure)
		stance = -1
	else if(same_target && retainer_enemy_open(target))
		stance = 1
	if(!stance)
		return
	group.next_knight_call = world.time + 22 SECONDS
	retainer_answer(stance == 1 ? "press_attack" : "hold_line")
	retainer_tactical_stance = stance
	retainer_tactical_until = world.time + 10 SECONDS
	for(var/mob/living/carbon/human/species/human/northern/household_guard/G as anything in allies)
		// A call of opportunity only concerns allies fighting this particular foe.
		if(stance == 1 && G.target != target)
			continue
		G.retainer_tactical_stance = stance
		G.retainer_tactical_until = world.time + 10 SECONDS

// A Veteran uses the five existing captain orders, one recipient at a time.
// The NPC has no mind spell UI: windup, fatigue and recharge are taken from the spell.
/mob/living/carbon/human/species/human/northern/household_guard
	var/list/veteran_orders = list()
	var/list/veteran_order_ready = list()
	var/obj/effect/proc_holder/spell/invoked/order/veteran_pending_order
	var/mob/living/veteran_order_target
	var/next_veteran_attempt = 0

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_setup_orders()
	if(QDELETED(src) || !retainer_outfit_ready || length(veteran_orders) || !(retainer_profile in list("veteran", "castellan")))
		return
	for(var/order_type in list(/obj/effect/proc_holder/spell/invoked/order/movemovemove, /obj/effect/proc_holder/spell/invoked/order/takeaim, /obj/effect/proc_holder/spell/invoked/order/onfeet, /obj/effect/proc_holder/spell/invoked/order/hold, /obj/effect/proc_holder/spell/invoked/order/focustarget))
		var/obj/effect/proc_holder/spell/invoked/order/O = new order_type
		veteran_orders[order_type] = O
		veteran_order_ready[order_type] = 0

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_destroy_orders()
	for(var/order_type in veteran_orders)
		qdel(veteran_orders[order_type])
	veteran_orders.Cut()
	veteran_pending_order = null
	veteran_order_target = null


/mob/living/carbon/human/species/human/northern/household_guard/proc/veteran_order_allowed(obj/effect/proc_holder/spell/invoked/order/O, mob/living/L)
	if(QDELETED(O) || !L || QDELETED(L) || client || !retainer_ready || !retainer_holder || retainer_roundend_turf || mode != NPC_AI_HUNT || IsDeadOrIncap() || is_swinging() || !can_speak_vocal() || !retainer_contains(get_turf(src)) || !retainer_shared_enemy(target))
		return FALSE
	if(L.z != z || !Adjacent(L) || !retainer_target_visible(L) || L.has_status_effect(O.order_status))
		return FALSE
	if(istype(O, /obj/effect/proc_holder/spell/invoked/order/focustarget))
		return L == target && retainer_shared_enemy(L)
	var/mob/living/carbon/human/species/human/northern/household_guard/G = L
	if(!retainer_combat_ally(G) || G.mode != NPC_AI_HUNT || G.retainer_rest_until || !G.can_hear())
		return FALSE
	if(istype(O, /obj/effect/proc_holder/spell/invoked/order/onfeet))
		return !(G.mobility_flags & MOBILITY_STAND) && !G.looks_dead() && !G.InFullCritical()
	return !G.IsDeadOrIncap() && G.retainer_shared_enemy(G.target)

/mob/living/carbon/human/species/human/northern/household_guard/proc/veteran_try_order(order_type, mob/living/L, datum/retainer_combat_group/group)
	var/obj/effect/proc_holder/spell/invoked/order/O = veteran_orders[order_type]
	if(!O || world.time < veteran_order_ready[order_type] || !veteran_order_allowed(O, L))
		return FALSE
	var/cost = O.calculate_fatigue_drain(src)
	if(stamina + cost + O.chargedrain >= max_stamina)
		return FALSE
	// Serialize orders across this holding and prevent interrupted windups from spamming.
	group.next_veteran_call = world.time + 25 SECONDS
	veteran_pending_order = O
	veteran_order_target = L
	clear_path()
	face_atom(L)
	addtimer(CALLBACK(src, PROC_REF(veteran_finish_order), O, WEAKREF(L), get_turf(src)), max(1, O.calculate_chargetime(src)))
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/veteran_finish_order(obj/effect/proc_holder/spell/invoked/order/O, datum/weakref/threat_ref, turf/origin)
	if(veteran_pending_order != O)
		return
	var/mob/living/L = threat_ref.resolve()
	veteran_pending_order = null
	veteran_order_target = null
	retainer_sync_holder()
	if(QDELETED(src) || get_turf(src) != origin || !veteran_order_allowed(O, L))
		return
	var/cost = O.calculate_fatigue_drain(src) + O.chargedrain
	if(stamina + cost >= max_stamina)
		return
	stamina_add(cost)
	veteran_order_ready[O.type] = world.time + O.recharge_time
	switch(O.type)
		if(/obj/effect/proc_holder/spell/invoked/order/movemovemove)
			retainer_answer("command_move")
		if(/obj/effect/proc_holder/spell/invoked/order/takeaim)
			retainer_answer("command_aim")
		if(/obj/effect/proc_holder/spell/invoked/order/onfeet)
			retainer_answer("command_feet")
		if(/obj/effect/proc_holder/spell/invoked/order/hold)
			retainer_answer("command_hold")
		if(/obj/effect/proc_holder/spell/invoked/order/focustarget)
			retainer_answer("command_focus")
	playsound(src, O.sound, 60, FALSE)
	O.apply_order_effect(L)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_handle_orders()
	if(veteran_pending_order)
		if(veteran_order_allowed(veteran_pending_order, veteran_order_target))
			clear_path()
			return TRUE
		veteran_pending_order = null
		veteran_order_target = null
	if(mode != NPC_AI_HUNT || world.time < next_veteran_attempt || !retainer_shared_enemy(target) || IsDeadOrIncap() || is_swinging() || !can_speak_vocal())
		return FALSE
	next_veteran_attempt = world.time + 3 SECONDS
	var/datum/retainer_combat_group/group = retainer_combat_group(TRUE)
	if(!group || world.time < group.next_veteran_call)
		return FALSE
	var/list/allies = list()
	for(var/mob/living/carbon/human/species/human/northern/household_guard/G in view(6, src))
		if(retainer_combat_ally(G) && G.mode == NPC_AI_HUNT && !G.retainer_rest_until)
			allies += G
			if(veteran_try_order(/obj/effect/proc_holder/spell/invoked/order/onfeet, G, group))
				return TRUE
	if(!length(allies))
		return FALSE
	for(var/mob/living/carbon/human/species/human/northern/household_guard/G as anything in allies)
		if(G.retainer_ranged && veteran_try_order(/obj/effect/proc_holder/spell/invoked/order/takeaim, G, group))
			return TRUE
		if(G.health < G.maxHealth * 0.7 && veteran_try_order(/obj/effect/proc_holder/spell/invoked/order/hold, G, group))
			return TRUE
		if(!G.retainer_ranged && G.target && get_dist(G, G.target) >= 3 && veteran_try_order(/obj/effect/proc_holder/spell/invoked/order/movemovemove, G, group))
			return TRUE
	if(veteran_try_order(/obj/effect/proc_holder/spell/invoked/order/focustarget, target, group))
		return TRUE
	for(var/mob/living/carbon/human/species/human/northern/household_guard/G as anything in allies)
		if(veteran_try_order(/obj/effect/proc_holder/spell/invoked/order/hold, G, group))
			return TRUE
	return FALSE

// Duty orders are subordinate to fighting, feeding, drinking and sleeping.
// Only the patrol route and whether it is enabled survive a round.
/mob/living/carbon/human/species/human/northern/household_guard/Destroy()
	retainer_end_ejection()
	retainer_cancel_gate_edit()
	retainer_clear_gate_claim()
	retainer_clear_nexus()
	retainer_repair_interrupt()
	retainer_poly_clear_request()
	retainer_destroy_orders()
	retainer_spell_busy = FALSE
	retainer_clear_spar()
	retainer_cancel_patrol_edit()
	retainer_clear_escort()
	retainer_destroy_bound_gear()
	return ..()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_duty_idle()
	if(mode != NPC_AI_IDLE || target || retainer_eject_target || retainer_warned || retainer_spar_partner || retainer_rest_until || retainer_rest_equipment || retainer_gear_busy || IsDeadOrIncap() || retainer_roundend_turf)
		retainer_answer("assignment_busy")
		return FALSE
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_reset_duty(persist = TRUE)
	if(persist && length(retainer_patrol_route) && !retainer_save_changes(list("patrolling" = FALSE)))
		return FALSE
	retainer_patrolling = FALSE
	retainer_cancel_patrol_edit()
	retainer_cancel_practice()
	retainer_clear_escort()
	retainer_hold_turf = null
	retainer_errand = null
	clear_path()
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_request_patrol_point(mob/living/carbon/human/H)
	if(!retainer_duty_idle())
		return
	if(length(retainer_patrol_route) >= 8)
		retainer_answer("patrol_full")
		return
	if(!retainer_contains(get_turf(H)))
		retainer_answer("assignment_outside")
		return
	retainer_cancel_practice()
	retainer_cancel_patrol_edit()
	retainer_patrol_editor = WEAKREF(H)
	retainer_patrol_edit_until = world.time + 15 SECONDS
	RegisterSignal(H, COMSIG_MOB_POINTED, PROC_REF(retainer_patrol_pointed))
	addtimer(CALLBACK(src, PROC_REF(retainer_patrol_expire), retainer_patrol_edit_until), 15 SECONDS)
	retainer_answer("patrol_point")

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_cancel_patrol_edit()
	var/mob/living/carbon/human/H = retainer_patrol_editor?.resolve()
	if(H)
		UnregisterSignal(H, COMSIG_MOB_POINTED)
	retainer_patrol_editor = null
	retainer_patrol_edit_until = 0

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_patrol_expire(deadline)
	if(deadline == retainer_patrol_edit_until)
		retainer_cancel_patrol_edit()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_patrol_pointed(datum/source, atom/pointed_atom)
	SIGNAL_HANDLER
	if(source == retainer_patrol_editor?.resolve())
		INVOKE_ASYNC(src, PROC_REF(retainer_add_patrol_point), source, pointed_atom)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_add_patrol_point(mob/living/carbon/human/H, atom/A)
	if(H != retainer_patrol_editor?.resolve())
		return
	if(world.time > retainer_patrol_edit_until || !retainer_owned_by(H) || !retainer_duty_idle() || !retainer_contains(get_turf(H)))
		retainer_cancel_patrol_edit()
		return
	var/turf/T = get_turf(A)
	if(!retainer_contains(T) || !SShousing.retainer_floor(T) || !(T in view(6, src)) || !(T in view(6, H)))
		retainer_answer("patrol_invalid")
		return
	for(var/list/coords as anything in retainer_patrol_route)
		if(experimental_retainer_turf(coords) == T)
			retainer_answer("patrol_duplicate")
			return
	if(length(retainer_patrol_route) >= 8)
		retainer_cancel_patrol_edit()
		return
	var/list/route = retainer_patrol_route.Copy()
	route += list(list(T.x, T.y, T.z))
	if(!retainer_save_changes(list("patrol" = route)))
		return
	retainer_patrol_route = route
	retainer_cancel_patrol_edit()
	retainer_answer("patrol_added")

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_start_patrol()
	if(!retainer_duty_idle())
		return
	if(!length(retainer_patrol_route))
		retainer_answer("patrol_empty")
		return
	if(!retainer_save_changes(list("patrolling" = TRUE)))
		return
	retainer_reset_duty(FALSE)
	retainer_patrolling = TRUE
	retainer_patrol_index = 1
	retainer_patrol_pause = 0
	retainer_patrol_failed_until = 0
	retainer_answer("patrol_started")

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_clear_patrol()
	if(!retainer_duty_idle() || !retainer_save_changes(list("patrol" = list(), "patrolling" = FALSE)))
		return
	retainer_reset_duty(FALSE)
	retainer_patrol_route = list()
	retainer_patrol_index = 1
	retainer_answer("patrol_cleared")

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_escort_valid(mob/living/carbon/human/H)
	return istype(H) && !QDELETED(H) && H.client?.ckey && H.stat != DEAD && H.alpha && isturf(H.loc) && retainer_contains(get_turf(H)) && (retainer_is_holder(H) || retainer_guest_allowed(H))

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_escort_protects(mob/living/carbon/human/H)
	return retainer_escort_protect && retainer_escort_target?.resolve() == H && retainer_escort_valid(H)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_clear_escort()
	if(retainer_escort_target && retainer_escort_protect && SShousing)
		var/list/escorts = SShousing.retainer_protected_people[retainer_escort_target]
		if(islist(escorts))
			escorts -= src
			if(!length(escorts))
				SShousing.retainer_protected_people -= retainer_escort_target
	retainer_escort_target = null
	retainer_escort_protect = FALSE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_set_escort(mob/living/carbon/human/H, protect)
	if(!retainer_duty_idle())
		return
	if(!retainer_escort_valid(H) || !retainer_target_visible(H))
		retainer_answer("escort_invalid")
		return
	// Temporary escorts suspend a patrol for this round, not its saved route.
	retainer_reset_duty(FALSE)
	retainer_escort_target = WEAKREF(H)
	retainer_escort_protect = protect
	if(protect)
		var/list/escorts = SShousing.retainer_protected_people[retainer_escort_target]
		if(!islist(escorts))
			escorts = list()
			SShousing.retainer_protected_people[retainer_escort_target] = escorts
		escorts |= src
	retainer_answer(protect ? "protect_order" : "follow_order", H.real_name)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_protect_named(person_name)
	var/list/full_matches = list()
	var/list/short_matches = list()
	for(var/mob/living/carbon/human/H in view(6, src))
		if(!retainer_escort_valid(H))
			continue
		if(cmptext(retainer_normalize(H.real_name), person_name))
			full_matches += H
		else if(cmptext(retainer_first_name(H.real_name), person_name))
			short_matches += H
	var/list/matches = length(full_matches) ? full_matches : short_matches
	if(length(matches) != 1)
		retainer_answer("escort_invalid")
		return
	retainer_set_escort(matches[1], TRUE)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_check_escort()
	if(!retainer_escort_target)
		return
	var/mob/living/carbon/human/H = retainer_escort_target.resolve()
	if(!retainer_escort_valid(H))
		retainer_clear_escort()
		if(mode == NPC_AI_IDLE)
			clear_path()
			retainer_answer("escort_return")

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_hold_position()
	if(!retainer_duty_idle())
		return
	var/turf/T = get_turf(src)
	if(!retainer_contains(T) || !SShousing.retainer_floor(T))
		retainer_answer("assignment_blocked")
		return
	retainer_reset_duty(FALSE)
	retainer_hold_turf = T
	retainer_answer("hold_position")

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_walk_to_duty(turf/T)
	if(!retainer_contains(T) || !SShousing.retainer_floor(T) || !(mobility_flags & MOBILITY_MOVE))
		return FALSE
	if(get_turf(src) == T)
		return TRUE
	if(length(myPath) && pathfinding_target == T)
		return TRUE
	if(world.time < next_retainer_path)
		return TRUE
	clear_path()
	if(Adjacent(T))
		next_retainer_path = world.time + 1 SECONDS
		return step_towards(src, T)
	return start_pathing_to(T)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_duty_move()
	if(retainer_escort_target)
		var/mob/living/carbon/human/H = retainer_escort_target.resolve()
		if(!retainer_escort_valid(H))
			retainer_check_escort()
			return FALSE
		if(get_dist(src, H) <= 1)
			clear_path()
			return TRUE
		if(world.time < next_retainer_escort_step)
			return TRUE
		next_retainer_escort_step = world.time + 3 SECONDS
		var/turf/best
		var/distance = INFINITY
		for(var/turf/T in range(1, H))
			if(T == get_turf(H) || !retainer_contains(T) || !SShousing.retainer_spawnable(T, retainer_property_id))
				continue
			if(get_dist(src, T) < distance)
				best = T
				distance = get_dist(src, T)
		if(best)
			retainer_walk_to_duty(best)
		else
			clear_path()
		return TRUE
	if(retainer_hold_turf)
		if(!retainer_contains(retainer_hold_turf))
			retainer_hold_turf = null
			return FALSE
		retainer_walk_to_duty(retainer_hold_turf)
		return TRUE
	if(!retainer_patrolling || !length(retainer_patrol_route))
		return FALSE
	if(world.time < retainer_patrol_pause || world.time < retainer_patrol_failed_until)
		return TRUE
	retainer_patrol_index = clamp(retainer_patrol_index, 1, length(retainer_patrol_route))
	var/turf/T = experimental_retainer_turf(retainer_patrol_route[retainer_patrol_index])
	if(get_turf(src) == T)
		retainer_patrol_index = retainer_patrol_index % length(retainer_patrol_route) + 1
		retainer_patrol_pause = world.time + (rand(25, 40) SECONDS)
		clear_path()
		return TRUE
	if(!retainer_walk_to_duty(T))
		clear_path()
		// Skip a furnished or unreachable waypoint rather than retrying every tick.
		retainer_patrol_index = retainer_patrol_index % length(retainer_patrol_route) + 1
		retainer_patrol_failed_until = world.time + 5 SECONDS
	return TRUE

// Alarm dispatch is event-driven and shared across an estate. Nobody acquires
// a target merely from hearing the bell; normal sight/authorization still apply.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_raise_alarm(datum/retainer_combat_group/group)
	if(!group || world.time < group.next_alarm || !retainer_holder || retainer_roundend_turf)
		return
	group.next_alarm = world.time + 1 MINUTES
	retainer_answer("estate_alarm")
	var/obj/structure/estate_alarm_bell/B = SShousing.live_estate_alarm_bells[retainer_property_id]
	if(!QDELETED(B))
		B.ring_estate_alarm()
	var/list/recipients = list(src)
	for(var/contract_id in SShousing.live_retainers)
		var/mob/living/carbon/human/species/human/northern/household_guard/G = SShousing.live_retainers[contract_id]
		if(!QDELETED(G) && G.retainer_property_id == retainer_property_id)
			recipients |= G
	// Also support uncontracted mapper/admin test guards.
	for(var/mob/living/carbon/human/species/human/northern/household_guard/G in range(12, src))
		if(G.retainer_property_id == retainer_property_id)
			recipients |= G
	for(var/mob/living/carbon/human/species/human/northern/household_guard/G as anything in recipients)
		if(QDELETED(G) || G.client || !G.retainer_ready || G.retainer_roundend_turf || G.stat == DEAD || G.mode == NPC_AI_OFF || G.retainer_holder != retainer_holder || !G.retainer_contains(get_turf(G)) || world.time < G.retainer_coord_standdown_until)
			continue
		G.retainer_alert_until = max(G.retainer_alert_until, world.time + 45 SECONDS)
		G.retainer_cancel_patrol_edit()
		G.retainer_cancel_practice()
		G.retainer_errand = null
		G.clear_path()
		if(G.retainer_rest_until)
			G.retainer_end_rest()
		if(G.mode == NPC_AI_SLEEP)
			G.mode = NPC_AI_IDLE
		G.handle_ai()

// Employment conditions are independent of combat AI. Sample only active guards,
// never charge morale for time the NPC subsystem left them dormant.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_refresh_service(list/contract)
	retainer_morale = experimental_retainer_service_value(contract, "morale", 70)
	retainer_loyalty = experimental_retainer_service_value(contract, "loyalty", 65)
	retainer_wage_balance = experimental_retainer_service_value(contract, "wage_balance")
	retainer_wage_missed = experimental_retainer_service_value(contract, "wage_missed")
	retainer_discontent_rounds = experimental_retainer_service_value(contract, "discontent_rounds")
	if(!retainer_wants_to_leave())
		retainer_desert_at = 0

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_load_service(list/contract)
	retainer_refresh_service(contract)
	// The grace period begins when the guard enters active service, not in the lobby.
	retainer_desert_at = 0

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_wants_to_leave()
	return (retainer_wage_missed >= 2 && retainer_wage_balance < 0 && retainer_loyalty <= 35) || (retainer_discontent_rounds >= 3 && retainer_loyalty <= 25 && retainer_morale <= 25)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_service_tick()
	if(!retainer_contract_id || SShousing.retainer_wages_closed || SSticker.current_state != GAME_STATE_PLAYING || retainer_roundend_turf || world.time < next_retainer_morale)
		return FALSE
	next_retainer_morale = world.time + 2 MINUTES
	var/neglected = hydration <= HYDRATION_LEVEL_THIRSTY || nutrition <= NUTRITION_LEVEL_HUNGRY || retainer_fatigue >= 80
	if(neglected)
		retainer_morale = max(0, retainer_morale - 3)
	else if(retainer_wage_balance >= 0)
		retainer_morale = min(100, retainer_morale + (retainer_rest_until ? 4 : 2))
	// Never disappear from a fight, a bed, or while carrying out a timed operation.
	if(!retainer_wants_to_leave())
		retainer_desert_at = 0
		return FALSE
	if(!retainer_desert_at)
		retainer_desert_at = world.time + 15 MINUTES
		retainer_answer("desert_warning")
		return FALSE
	if(world.time < retainer_desert_at || mode != NPC_AI_IDLE || target || retainer_warned || retainer_practicing || retainer_spar_partner || retainer_rest_until || retainer_rest_equipment || retainer_gear_busy || IsDeadOrIncap() || !retainer_contains(get_turf(src)))
		return FALSE
	if(!SShousing.end_retainer_contract(retainer_property_id, retainer_contract_id, "deserted", FALSE))
		return FALSE
	retainer_contract_id = null
	retainer_answer("deserted")
	qdel(src)
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_explain_wages(mob/living/carbon/human/H)
	var/datum/experimental_property_record/property = SShousing.get_property_record(retainer_property_id)
	var/list/contract = property ? property.retainer_contracts[retainer_contract_id] : null
	if(!islist(contract))
		retainer_answer("not_contracted")
		return
	retainer_answer(retainer_wage_balance < 0 ? "wages_overdue" : "wages_current")
	to_chat(H, span_notice(SShousing.retainer_wage_summary(retainer_contract_id, contract)))
	if(retainer_desert_at)
		retainer_answer("desert_warning")
	else if(retainer_morale <= 25 || retainer_loyalty <= 35)
		retainer_answer("morale_low")

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_offer_wages(mob/living/carbon/human/H, obj/item/roguecoin/coin)
	if(H.client?.ckey != retainer_holder || !retainer_owned_by(H) || !Adjacent(H) || !retainer_contains(get_turf(src)) || !retainer_contains(get_turf(H)) || H.cmode || retainer_practicing || !retainer_duty_idle())
		return FALSE
	if(!retainer_contract_id)
		retainer_answer("not_contracted")
		return FALSE
	if(!SShousing.pay_retainer_wages(retainer_property_id, retainer_contract_id, coin, H))
		return FALSE
	retainer_answer("wages_received")
	return TRUE

// A spar is a separate, consensual melee exercise, not an NPC_AI_HUNT target.
// We pull every practice blow before item hooks can inflict wounds, poison,
// durability loss, collateral damage, skill XP or an estate alarm.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_spar_valid(mob/living/carbon/human/H)
	return H && !QDELETED(H) && H.retainer_spar_guard?.resolve() == src && retainer_is_holder(H) && stat == CONSCIOUS && !IsDeadOrIncap() && H.stat == CONSCIOUS && !H.incapacitated() && H.client && !client && retainer_ready && !pulledby && !pulling && !H.pulledby && !H.pulling && !on_fire && !H.on_fire && mode == NPC_AI_IDLE && !target && !retainer_warned && !retainer_rest_until && !retainer_gear_busy && !retainer_roundend_turf && SSticker.current_state == GAME_STATE_PLAYING && !SShousing.retainer_wages_closed && SShousing.is_household_member(retainer_property_id, H.client.ckey) && retainer_contains(get_turf(src)) && retainer_contains(get_turf(H)) && get_dist(src, H) <= 5 && retainer_target_visible(H) && world.time < retainer_spar_until

/proc/experimental_retainer_spar_weapon(obj/item/W)
	return istype(W, /obj/item/rogueweapon) && !W.obj_broken && !(W.item_flags & (ABSTRACT|NOBLUDGEON)) && W.force > 0 && (!W.twohands_required || W.wielded) && ispath(W.associated_skill, /datum/skill/combat)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_start_spar(mob/living/carbon/human/H)
	if(!retainer_duty_idle() || SShousing.retainer_wages_closed || SSticker.current_state != GAME_STATE_PLAYING)
		return
	if(H.retainer_spar_guard?.resolve() || !retainer_contains(get_turf(H)) || !Adjacent(H) || !experimental_retainer_spar_weapon(H.get_active_held_item()) || !H.cmode)
		retainer_answer("spar_ready_needed")
		return
	if(stamina >= max_stamina * 0.6 || H.stamina >= H.max_stamina * 0.6 || hydration <= HYDRATION_LEVEL_THIRSTY || nutrition <= NUTRITION_LEVEL_HUNGRY || retainer_fatigue >= 80)
		retainer_answer("spar_tired")
		return
	retainer_cancel_patrol_edit()
	retainer_cancel_practice()
	retainer_errand = null
	clear_path()
	retainer_draw_weapons()
	var/obj/item/W = retainer_tracked_weapon("r_hand")
	if(W && get_held_index_of_item(W) && get_active_held_item() != W)
		swap_hand()
	if(!experimental_retainer_spar_weapon(get_active_held_item()))
		retainer_answer("spar_unarmed")
		return
	retainer_spar_former_partner = null
	retainer_spar_grace_until = 0
	retainer_spar_partner = WEAKREF(H)
	retainer_spar_generation++
	retainer_spar_original_defense = d_intent
	H.retainer_spar_guard = WEAKREF(src)
	retainer_spar_until = world.time + 60 SECONDS
	retainer_spar_owner_hits = 0
	retainer_spar_guard_hits = 0
	next_retainer_spar_owner_swing = world.time
	next_retainer_spar_swing = world.time + 2 SECONDS
	next_retainer_spar_defense = 0
	cmode = TRUE
	face_atom(H)
	retainer_answer("spar_start")
	to_chat(H, span_notice("Melee practice only. First to five clean touches. Ordinary weapon swings are pulled; spells, kicks, grabs and projectiles are not practice attacks."))

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_end_spar(category)
	if(!retainer_spar_partner)
		return
	var/mob/living/carbon/human/H = retainer_clear_spar(category)
	if(category && stat == CONSCIOUS)
		retainer_answer(category)
	if(H && category)
		to_chat(H, span_notice("Practice: [retainer_spar_owner_hits] - [retainer_spar_guard_hits]."))

/// Clear both sides of a spar without speech or other potentially blocking work.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_clear_spar(category)
	if(!retainer_spar_partner)
		return null
	var/mob/living/carbon/human/H = retainer_spar_partner.resolve()
	if(H && H.retainer_spar_guard?.resolve() == src)
		H.retainer_spar_guard = null
	if(category in list("spar_guard_wins", "spar_owner_wins", "spar_tired", "spar_cancelled"))
		retainer_spar_former_partner = retainer_spar_partner
		retainer_spar_grace_until = world.time + 2 SECONDS
	else
		retainer_spar_former_partner = null
		retainer_spar_grace_until = 0
	retainer_spar_partner = null
	retainer_spar_until = 0
	retainer_spar_generation++
	if(!isnull(retainer_spar_original_defense))
		d_intent = retainer_spar_original_defense
	retainer_spar_original_defense = null
	clear_path()
	if(mode == NPC_AI_IDLE)
		cmode = FALSE
	return H

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_spar_tick()
	var/mob/living/carbon/human/H = retainer_spar_partner?.resolve()
	if(!retainer_spar_valid(H) || !H.cmode)
		retainer_end_spar("spar_cancelled")
		return FALSE
	if(stamina >= max_stamina * 0.6 || H.stamina >= H.max_stamina * 0.6)
		retainer_end_spar("spar_tired")
		return FALSE
	if(!experimental_retainer_spar_weapon(H.get_active_held_item()) || !experimental_retainer_spar_weapon(get_active_held_item()))
		retainer_end_spar("spar_cancelled")
		return FALSE
	cmode = TRUE
	face_atom(H)
	if(!Adjacent(H))
		if(length(myPath))
			move_along_path()
		else
			start_pathing_to(H)
		return TRUE
	clear_path()
	if(world.time < next_retainer_spar_swing)
		return TRUE
	// A veteran presses an opening more quickly; a watchman telegraphs slower.
	var/delay = max(1.5 SECONDS, 4 SECONDS - retainer_tier * 0.6 SECONDS)
	next_retainer_spar_swing = world.time + delay
	var/obj/item/W = get_active_held_item()
	var/datum/intent/best
	for(var/datum/intent/I as anything in possible_a_intents)
		if(I.no_attack || I.tranged || I.cleave || I.masteritem != W)
			continue
		if(!best || (retainer_tier >= 2 && I.swingdelay < best.swingdelay))
			best = I
	if(best)
		visible_message(span_notice("[src] raises [W] for a practice swing."))
		addtimer(CALLBACK(src, PROC_REF(retainer_release_spar_swing), H, W, best, retainer_spar_generation, FALSE), clamp(best.swingdelay, 0.6 SECONDS, 1.2 SECONDS))
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_release_spar_swing(mob/living/carbon/human/H, obj/item/W, datum/intent/I, generation, owner_swing)
	if(generation != retainer_spar_generation || !retainer_spar_valid(H) || !H.cmode || QDELETED(W) || QDELETED(I))
		return
	var/mob/living/carbon/human/striker = owner_swing ? H : src
	var/mob/living/carbon/human/defender = owner_swing ? src : H
	if(striker.get_active_held_item() != W || !striker.Adjacent(defender) || !experimental_retainer_spar_weapon(W) || (owner_swing && H.used_intent != I))
		return
	if(stamina >= max_stamina * 0.6 || H.stamina >= H.max_stamina * 0.6)
		retainer_end_spar("spar_tired")
		return
	retainer_spar_exchange(striker, defender, W, I)

// This uses ordinary weapon skill, stance, facing, defensive timing and stamina,
// but intentionally does not call real attack/defense procs with their side effects.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_spar_exchange(mob/living/carbon/human/striker, mob/living/carbon/human/defender, obj/item/W, datum/intent/I)
	if(!I || !striker.Adjacent(defender) || !experimental_retainer_spar_weapon(W))
		return
	striker.do_attack_animation(defender, I.animname, used_item = W, used_intent = I, simplified = TRUE)
	striker.stamina_add(min(4, max(1, I.releasedrain)))
	var/attack_skill = striker.get_skill_level(W.associated_skill)
	var/obj/item/D = defender.get_active_held_item()
	var/obj/item/offhand = defender.get_inactive_held_item()
	if(offhand?.can_parry && (!D?.can_parry || offhand.wdefense_dynamic > D.wdefense_dynamic))
		D = offhand
	var/defense_skill = D?.associated_skill ? defender.get_skill_level(D.associated_skill) : 0
	var/chance = 0
	if(defender == src && retainer_tier >= 2)
		d_intent = (I.dodgeable_intent && STASPD > striker.STASPD && (!D?.can_parry || stamina >= max_stamina * 0.35)) ? INTENT_DODGE : INTENT_PARRY
	if(defender.cmode && defender.can_see_cone(striker) && (defender.mobility_flags & MOBILITY_MOVE) && !defender.is_swinging())
		if(defender.d_intent == INTENT_DODGE && I.dodgeable_intent && defender.mob_can_dodge && world.time >= defender.last_dodge + defender.dodgetime)
			chance = clamp(45 + (defender.STASPD - striker.STASPD) * 5 + (defense_skill - attack_skill) * 5, 5, 90)
			defender.last_dodge = world.time
		else if(defender.d_intent == INTENT_PARRY && I.parriable_intent && defender.mob_can_parry && D?.can_parry && world.time >= defender.last_parry + defender.parrydelay)
			chance = clamp(45 + (defense_skill - attack_skill) * 10 + D.wdefense_dynamic * 3, 5, 90)
			defender.last_parry = world.time
	if(defender == src && world.time < next_retainer_spar_defense)
		chance = 0
	if(prob(chance))
		defender.stamina_add(3)
		if(defender.d_intent == INTENT_PARRY && length(D?.parrysound))
			playsound(get_turf(defender), pick(D.parrysound), 60, FALSE)
		if(defender == src)
			next_retainer_spar_defense = world.time + max(1 SECONDS, 3 SECONDS - retainer_tier * 0.5 SECONDS)
		visible_message(span_notice("[defender] [defender.d_intent == INTENT_DODGE ? "evades" : "parries"] [striker]'s practice blow."))
		return
	defender.stamina_add(4)
	visible_message(span_notice("[striker] lands a light touch on [defender], pulling the blow."))
	if(striker == src)
		retainer_spar_guard_hits++
	else
		retainer_spar_owner_hits++
	if(retainer_spar_guard_hits >= 5 || retainer_spar_owner_hits >= 5)
		retainer_end_spar(retainer_spar_guard_hits >= 5 ? "spar_guard_wins" : "spar_owner_wins")

/proc/experimental_retainer_spar_intercept(obj/item/W, mob/user, atom/victim)
	var/mob/living/carbon/human/species/human/northern/household_guard/G = victim
	var/mob/living/carbon/human/H = user
	if(!istype(G) || !istype(H))
		return FALSE
	if(!G.retainer_spar_partner)
		return G.retainer_spar_grace_until > world.time && G.retainer_spar_former_partner?.resolve() == H && G.mode == NPC_AI_IDLE && G.retainer_is_holder(H) && experimental_retainer_spar_weapon(W) && H.used_intent && !H.used_intent.tranged && !H.used_intent.no_attack
	if(G.retainer_spar_partner.resolve() != H)
		return FALSE
	if(!G.retainer_spar_valid(H) || !H.cmode)
		G.retainer_end_spar("spar_cancelled")
		return TRUE
	if(!experimental_retainer_spar_weapon(W) || H.get_active_held_item() != W || !H.used_intent || H.used_intent.no_attack || H.used_intent.tranged || H.used_intent.cleave || !H.Adjacent(G))
		to_chat(H, span_warning("Only ordinary melee strikes are permitted in this practice bout."))
		return TRUE
	if(world.time < G.next_retainer_spar_owner_swing)
		return TRUE
	if(G.stamina >= G.max_stamina * 0.6 || H.stamina >= H.max_stamina * 0.6)
		G.retainer_end_spar("spar_tired")
		return TRUE
	var/datum/intent/I = H.used_intent
	G.next_retainer_spar_owner_swing = world.time + max(1 SECONDS, I.clickcd + I.swingdelay)
	H.changeNext_move(max(1 SECONDS, I.clickcd))
	addtimer(CALLBACK(G, TYPE_PROC_REF(/mob/living/carbon/human/species/human/northern/household_guard, retainer_release_spar_swing), H, W, I, G.retainer_spar_generation, TRUE), clamp(I.swingdelay, 0.2 SECONDS, 1.2 SECONDS))
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/tier_two/veteran/handle_combat()
	if(retainer_handle_orders())
		return TRUE
	return ..()

/mob/living/carbon/human/species/human/northern/household_guard/tier_four/castellan/handle_combat()
	if(retainer_handle_orders())
		return TRUE
	return ..()

// Elite retainers retain the ordinary household rules, including wages and needs.
/mob/living/carbon/human/species/human/northern/household_guard/tier_four
	retainer_tier = 4

/mob/living/carbon/human/species/human/northern/household_guard/tier_four/castellan
	parent_type = /mob/living/carbon/human/species/human/northern/household_guard/tier_three/knight
	retainer_tier = 4
	retainer_profile = "castellan"
	retainer_job_title = "Household Castellan"
	retainer_dialogue_file = "strings/rt/retainers/castellan.json"
	age = AGE_MIDDLEAGED

/mob/living/carbon/human/species/human/northern/household_guard/tier_four/paladin
	parent_type = /mob/living/carbon/human/species/human/northern/household_guard/tier_three/knight
	retainer_tier = 4
	retainer_profile = "paladin"
	retainer_job_title = "Household Paladin"
	retainer_dialogue_file = "strings/rt/retainers/paladin.json"
	age = AGE_MIDDLEAGED

/mob/living/carbon/human/species/human/northern/household_guard/tier_four/arbalist
	parent_type = /mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman
	race = /datum/species/elf/dark
	gender = FEMALE
	retainer_tier = 4
	retainer_profile = "arbalist"
	retainer_job_title = "Household Arbalist"
	retainer_dialogue_file = "strings/rt/retainers/arbalist.json"

/mob/living/carbon/human/species/human/northern/household_guard/tier_four/archmage
	parent_type = /mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage
	gender = MALE
	age = AGE_OLD
	retainer_tier = 4
	retainer_profile = "archmage"
	retainer_job_title = "Household Archmage"
	retainer_dialogue_file = "strings/rt/retainers/archmage.json"

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_apply_profile_appearance()
	switch(retainer_profile)
		if("castellan", "paladin")
			age = AGE_MIDDLEAGED
		if("arbalist")
			if(!istype(dna.species, /datum/species/elf/dark))
				set_species(/datum/species/elf/dark)
			set_gender(FEMALE)
			set_skin_tone("5f5f70")
		if("archmage")
			set_gender(MALE)
			age = AGE_OLD
		else
			return
	if(!(retainer_profile in list("arbalist", "archmage")))
		return
	var/obj/item/bodypart/head/H = get_bodypart(BODY_ZONE_HEAD)
	if(!H)
		return
	var/datum/bodypart_feature/hair/head/new_hair = new()
	new_hair.set_accessory_type(retainer_profile == "arbalist" ? /datum/sprite_accessory/hair/head/himecut : /datum/sprite_accessory/hair/head/long, null, src)
	new_hair.accessory_colors = "#FFFFFF"
	new_hair.hair_color = "#FFFFFF"
	hair_color = "#FFFFFF"
	H.add_bodypart_feature(new_hair)
	if(retainer_profile == "archmage")
		var/datum/bodypart_feature/hair/facial/beard = new()
		beard.set_accessory_type(/datum/sprite_accessory/hair/facial/vlongbeard, null, src)
		beard.accessory_colors = "#FFFFFF"
		beard.hair_color = "#FFFFFF"
		facial_hair_color = "#FFFFFF"
		H.add_bodypart_feature(beard)
	dna.update_ui_block(DNA_HAIR_COLOR_BLOCK)
	dna.species.handle_body(src)
	queue_icon_update(PENDING_UPDATE_BODY_REDRAW)

/obj/item/quiver/bolt/heavy/household
	name = "household heavy bolt pouch"
	desc = "A reinforced pouch with room for sixteen heavy bolts."
	max_storage = 16

// Wind and load the native arbalest before aiming. No client charge state is required.
/mob/living/carbon/human/species/human/northern/household_guard/tier_four/arbalist/retainer_aim_and_release(atom/L)
	var/obj/item/gun/ballistic/revolver/grenadelauncher/crossbow/B = retainer_bow()
	if(!B || !retainer_ready_bow() || IsDeadOrIncap() || !(mobility_flags & MOBILITY_PICKUP))
		retainer_cancel_aim()
		return -1
	if(world.time < next_retainer_attack || next_move > world.time || stamina >= 80)
		return 0
	face_atom(L)
	if(retainer_aim_target != L || retainer_aim_from != get_turf(src) || retainer_aim_bow != B)
		retainer_cancel_aim()
		retainer_aim_target = L
		retainer_aim_from = get_turf(src)
		retainer_aim_bow = B
		retainer_aim_until = world.time + max(2 SECONDS, B.reloadtime - STASTR)
		visible_message(span_warning("[src] begins winding [B]."))
		return 0
	if(world.time < retainer_aim_until)
		return 0
	if(!B.cocked)
		if(!retainer_load_arrow(B))
			retainer_cancel_aim()
			next_retainer_attack = world.time + 2 SECONDS
			return -1
		B.cocked = TRUE
		B.update_icon()
		playsound(src, 'sound/combat/Ranged/crossbow_medium_reload-01.ogg', 60, FALSE)
		retainer_aim_until = world.time + max(1 SECONDS, B.chargingspeed - get_skill_level(/datum/skill/combat/crossbows) * 4.25 - STAPER)
		visible_message(span_warning("[src] levels [B] at [L]."))
		return 0
	if(!B.chambered?.BB)
		retainer_cancel_aim()
		return -1
	var/obj/item/ammo_casing/loaded = B.chambered
	if(!retainer_bow_line(L))
		retainer_cancel_aim()
		return -1
	var/datum/intent/previous_intent = used_intent
	var/datum/intent/arc/arc_intent
	if(!retainer_clear_shot(L))
		var/arc_path = retainer_arc_intent_path(B)
		if(!arc_path)
			retainer_cancel_aim()
			return -1
		arc_intent = new arc_path(src, B)
	used_intent = arc_intent
	loaded.BB.require_open_z_transition = TRUE
	if(retainer_practicing && L == retainer_practice_target)
		loaded.BB.retainer_practice_max_distance = retainer_horizontal_distance(src, L)
	B.process_fire(L, src, TRUE, null, BODY_ZONE_CHEST)
	used_intent = previous_intent
	if(arc_intent)
		qdel(arc_intent)
	next_retainer_attack = world.time + 2 SECONDS
	// The native crossbow does not return the parent's process_fire result.
	if(QDELETED(loaded) || !loaded.BB)
		retainer_clear_aim()
		stamina_add(5)
		var/obj/item/quiver/Q = retainer_quiver()
		if(length(Q?.arrows) <= 3 && world.time >= next_retainer_ammo_banter)
			next_retainer_ammo_banter = world.time + 60 SECONDS
			retainer_answer(length(Q?.arrows) ? "ammo_low" : "ammo_empty")
		return 1
	retainer_cancel_aim()
	return -1

// Elite spells use the same fatigue pool as ordinary Arcyne casting. These
// effects are round-local; the retained body and its contract remain authoritative.
/datum/controller/subsystem/housing
	var/list/retainer_resurrections = list()
	var/list/retainer_pending_deaths = list()
	var/list/retainer_teleport_destinations = list()

/mob/living/carbon/human/species/human/northern/household_guard
	var/list/retainer_spell_cooldowns
	var/next_retainer_elite_think = 0
	var/retainer_spell_busy = FALSE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_spell_available(spell, cost = 0)
	return !client && retainer_ready && retainer_holder && !retainer_roundend_turf && !SShousing.retainer_wages_closed && SSticker.current_state == GAME_STATE_PLAYING && !IsDeadOrIncap() && !retainer_rest_until && !retainer_spar_partner && !retainer_gear_busy && !retainer_practicing && !retainer_spell_busy && !retainer_special_cast && !is_swinging() && can_speak_vocal() && !HAS_TRAIT(src, TRAIT_SPELLCOCKBLOCK) && !HAS_TRAIT(src, TRAIT_SPELLBLOCK) && (retainer_profile == "paladin" || !anti_magic_check()) && retainer_contains(get_turf(src)) && (!retainer_spell_cooldowns || !(spell in retainer_spell_cooldowns) || world.time >= retainer_spell_cooldowns[spell]) && stamina + cost < max_stamina

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_spell_spend(spell, cooldown, cost)
	LAZYINITLIST(retainer_spell_cooldowns)
	retainer_spell_cooldowns[spell] = world.time + cooldown
	stamina_add(cost)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_spell_ally(mob/living/carbon/human/H, dead_ok = FALSE)
	if(!istype(H) || QDELETED(H) || (!dead_ok && H.stat == DEAD) || !isturf(H.loc) || H.z != z || !retainer_contains(get_turf(H)) || !retainer_target_visible(H))
		return FALSE
	if(H == src)
		return TRUE
	var/account = H.client?.ckey
	if(!account && H.stat == DEAD && H.mind?.key)
		account = ckey(H.mind.key)
	if(retainer_account_is_household(account))
		return TRUE
	var/mob/living/carbon/human/species/human/northern/household_guard/G = H
	return istype(G) && G.retainer_holder == retainer_holder && G.retainer_property_id == retainer_property_id && ((G.retainer_contract_id && SShousing.live_retainers[G.retainer_contract_id] == G) || (!G.retainer_contract_id && G.retainer_ready))

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_spell_enemy(mob/living/L)
	return mode == NPC_AI_HUNT && retainer_shared_enemy(L) && L.z == z && retainer_contains(get_turf(L)) && retainer_horizontal_distance(src, L) <= 6 && retainer_clear_shot(L, null, retainer_ranged) && !L.anti_magic_check()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_elite_tick()
	if(retainer_tier != 4)
		return FALSE
	if(retainer_spell_busy)
		clear_path()
		return TRUE
	if(world.time < next_retainer_elite_think || !retainer_spell_available("think"))
		return FALSE
	next_retainer_elite_think = world.time + 2 SECONDS
	switch(retainer_profile)
		if("castellan")
			return retainer_bloodlust()
		if("paladin")
			return retainer_paladin_magic()
		if("arbalist")
			return retainer_arbalist_curse()
		if("archmage")
			return retainer_archmage_magic()
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_bloodlust()
	if(mode != NPC_AI_HUNT || !retainer_shared_enemy(target) || !retainer_spell_available("bloodlust", 12))
		return FALSE
	var/list/recipients = list(src)
	for(var/mob/living/carbon/human/H in view(5, src))
		if(H != src && H.stat == CONSCIOUS && retainer_spell_ally(H) && !H.has_status_effect(/datum/status_effect/buff/retainer_bloodlust))
			recipients += H
	if(length(recipients) < 2)
		return FALSE
	retainer_spell_spend("bloodlust", 60 SECONDS, 12)
	say("No quarter! Onward!")
	playsound(src, 'modular_experimental/sounds/spells/bloodlust.ogg', 75, FALSE)
	for(var/mob/living/L as anything in recipients)
		L.apply_status_effect(/datum/status_effect/buff/retainer_bloodlust)
	return TRUE

/datum/status_effect/buff/retainer_bloodlust
	id = "retainer_bloodlust"
	duration = 15 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/buff/retainer_bloodlust
	examine_text = "SUBJECTPRONOUN surges with martial fervor!"
	effectedstats = list(STATKEY_STR = 3, STATKEY_SPD = 3)

/datum/status_effect/buff/retainer_bloodlust/nextmove_modifier()
	return 0.8

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_arbalist_curse()
	if(!retainer_spell_available("curse", 8) || !retainer_spell_enemy(target) || target.has_status_effect(/datum/status_effect/debuff/retainer_curse))
		return FALSE
	retainer_spell_spend("curse", 40 SECONDS, 8)
	say("Fortune forsakes you.")
	playsound(target, 'modular_experimental/sounds/spells/curse.ogg', 70, FALSE)
	target.apply_status_effect(/datum/status_effect/debuff/retainer_curse)
	return TRUE

/datum/status_effect/debuff/retainer_curse
	id = "retainer_curse"
	duration = 20 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/debuff/retainer_curse
	examine_text = "SUBJECTPRONOUN bears a curse of ill fortune."
	effectedstats = list(STATKEY_LCK = -5)

// Paladin miracles are reserved for the employer and contracted household.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_shield_recipient()
	var/datum/retainer_combat_group/group = retainer_combat_group()
	group?.prune()
	var/list/enemies = list()
	if(group)
		for(var/datum/weakref/threat_ref as anything in group.threats)
			var/mob/living/L = threat_ref.resolve()
			if(retainer_shared_enemy(L) && L.z == z)
				enemies |= L
	if(mode == NPC_AI_HUNT && retainer_shared_enemy(target) && target.z == z)
		enemies |= target
	if(!length(enemies))
		return null
	var/list/candidates = list(src)
	for(var/mob/living/carbon/human/H in view(6, src))
		candidates |= H
	var/mob/living/carbon/human/best
	var/best_score = 0
	for(var/mob/living/carbon/human/H as anything in candidates)
		if(H.stat == DEAD || !retainer_spell_ally(H) || (H.status_flags & GODMODE) || H.has_status_effect(/datum/status_effect/buff/retainer_divine_shield))
			continue
		if(H.construct || (H.mob_biotypes & MOB_UNDEAD))
			continue
		var/mob/living/carbon/human/species/human/northern/household_guard/G = H
		var/pressure = 0
		for(var/mob/living/L as anything in enemies)
			var/distance = get_dist(H, L)
			var/datum/weakref/victim_ref
			if(group)
				victim_ref = group.threat_victims[WEAKREF(L)]
			var/engaged = victim_ref?.resolve() == H || (istype(G) && G.mode == NPC_AI_HUNT && G.target == L) || (H.retainer_recent_opponent?.resolve() == L && world.time < H.retainer_recent_fight_until)
			// Shield an ally in a real fight before damage arrives, not merely
			// because a stranger happens to be standing within spell range.
			if(distance <= 2 && engaged)
				pressure += 3
			else if(distance <= 6 && victim_ref?.resolve() == H)
				pressure += 2
			else if(distance <= 2 && L.is_swinging())
				pressure++
		if(!pressure)
			continue
		var/score = pressure * 10 + (1 - clamp(H.health / max(H.maxHealth, 1), 0, 1)) * 30
		if(retainer_is_holder(H))
			score += 25
		if(H.stat != CONSCIOUS || H.health < H.maxHealth * 0.35)
			score += 20
		if(score > best_score)
			best = H
			best_score = score
	return best

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_paladin_magic()
	if(retainer_spell_available("shield", 15))
		var/mob/living/carbon/human/shielded = retainer_shield_recipient()
		if(shielded && shielded.apply_status_effect(/datum/status_effect/buff/retainer_divine_shield))
			retainer_spell_spend("shield", 90 SECONDS, 15)
			say(shielded == src ? "Astrata, shelter me!" : "Astrata, shield [shielded.real_name]!")
			return TRUE
	var/mob/living/carbon/human/wounded
	var/worst = 0
	var/urgent = FALSE
	for(var/mob/living/carbon/human/H in view(6, src))
		if(!retainer_spell_ally(H, TRUE))
			continue
		if(H.stat == DEAD)
			if(retainer_spell_available("resurrection", 20) && retainer_resurrection_allowed(H, FALSE))
				if(!Adjacent(H))
					if(mode == NPC_AI_IDLE && retainer_walk_to_duty(get_turf(H)))
						if(length(myPath))
							move_along_path()
						return TRUE
					continue
				retainer_spell_busy = TRUE
				clear_path()
				INVOKE_ASYNC(src, PROC_REF(retainer_resurrect), H)
				return TRUE
			continue
		if(H.mob_biotypes & MOB_UNDEAD || H.construct)
			continue
		var/damage = H.getBruteLoss() + H.getFireLoss() + H.getOxyLoss()
		var/wounds = length(H.get_wounds())
		var/blood_loss = max(0, BLOOD_VOLUME_NORMAL - H.get_blood_volume())
		if(damage < 5 && !wounds && blood_loss < 20)
			continue
		var/severity = damage + wounds * 6 + blood_loss / 5
		// Tend the employer first unless they are already receiving Renew.
		if(retainer_is_holder(H) && !H.has_status_effect(/datum/status_effect/buff/retainer_renew))
			severity += 25
		if(severity > worst)
			worst = severity
			wounded = H
			urgent = damage >= 12 || wounds >= 2 || blood_loss >= 45 || H.health < H.maxHealth * 0.85
	if(!wounded)
		if(retainer_spell_available("holy_light", 12) && retainer_spell_enemy(target) && (target.mob_biotypes & MOB_UNDEAD))
			retainer_spell_spend("holy_light", 25 SECONDS, 12)
			playsound(target, 'modular_experimental/sounds/spells/holybolt.ogg', 75, FALSE)
			target.adjustFireLoss(20)
			return TRUE
		return FALSE
	if(urgent && retainer_spell_available("holy_light", 12))
		retainer_spell_spend("holy_light", 25 SECONDS, 12)
		say("By the light, stand firm!")
		playsound(wounded, 'modular_experimental/sounds/spells/holybolt.ogg', 75, FALSE)
		experimental_retainer_heal(wounded, 18)
		return TRUE
	if(!wounded.has_status_effect(/datum/status_effect/buff/retainer_renew) && retainer_spell_available("renew", 8))
		say("Let the light mend your wounds.")
		retainer_spell_spend("renew", 30 SECONDS, 8)
		playsound(wounded, 'modular_experimental/sounds/spells/basicheal.ogg', 65, FALSE)
		wounded.apply_status_effect(/datum/status_effect/buff/retainer_renew)
		return TRUE
	return FALSE

/proc/experimental_retainer_heal(mob/living/L, amount)
	if(!L || QDELETED(L) || L.stat == DEAD || L.construct || (L.mob_biotypes & MOB_UNDEAD))
		return
	L.heal_wounds(amount)
	if(L.get_blood_volume() < BLOOD_VOLUME_NORMAL)
		L.set_blood_volume(min(BLOOD_VOLUME_NORMAL, L.get_blood_volume() + amount))
	L.adjustBruteLoss(-amount, 0)
	L.adjustFireLoss(-amount, 0)
	L.adjustOxyLoss(-amount, 0)
	L.updatehealth()
	L.update_damage_overlays()
	var/obj/effect/temp_visual/heal/particle = new /obj/effect/temp_visual/heal_rogue(get_turf(L))
	particle.color = "#FFE5A0"

/datum/status_effect/buff/retainer_renew
	id = "retainer_renew"
	duration = 20 SECONDS
	tick_interval = 2 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/buff/retainer_renew
	examine_text = "SUBJECTPRONOUN is surrounded by a gentle golden light."

/datum/status_effect/buff/retainer_renew/tick()
	if(!owner || QDELETED(owner) || owner.stat == DEAD || owner.construct || (owner.mob_biotypes & MOB_UNDEAD))
		return
	experimental_retainer_heal(owner, 2)
	playsound(owner, 'modular_experimental/sounds/spells/basicheal.ogg', 65, FALSE)

/datum/status_effect/buff/retainer_divine_shield
	id = "retainer_divine_shield"
	duration = 6 SECONDS
	status_type = STATUS_EFFECT_UNIQUE
	alert_type = /atom/movable/screen/alert/status_effect/buff/retainer_divine_shield
	// Same flame animation as the Keeper's Black Rot, on its own effect.
	mob_effect_icon = 'icons/mob/onfireNEW.dmi'
	mob_effect_icon_state = "human_big_fire_long_pause"
	mob_effect_layer = ABOVE_MOB_LAYER + 0.02
	examine_text = "SUBJECTPRONOUN is enveloped by a brilliant divine shield."
	var/raised = FALSE

/datum/status_effect/buff/retainer_divine_shield/on_apply()
	if(owner.status_flags & GODMODE)
		return FALSE
	raised = TRUE
	owner.status_flags |= GODMODE
	owner.add_filter("retainer_divine_shield", 2, list("type" = "outline", "color" = "#FFD75A", "size" = 2))
	if(mob_effect)
		mob_effect.color = "#FFD75A"
		mob_effect.appearance_flags |= RESET_COLOR
	playsound(owner, 'modular_experimental/sounds/spells/divineshield.ogg', 75, FALSE)
	return TRUE

/datum/status_effect/buff/retainer_divine_shield/on_remove()
	if(raised)
		owner.status_flags &= ~GODMODE
		owner.remove_filter("retainer_divine_shield")
		playsound(owner, 'modular_experimental/sounds/spells/divineshieldexpire.ogg', 65, FALSE)
		owner.updatehealth()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_resurrection_key(mob/living/carbon/human/H)
	var/mob/living/carbon/human/species/human/northern/household_guard/G = H
	if(istype(G) && G.retainer_contract_id && SShousing.retainer_pending_deaths[G.retainer_contract_id])
		return "retainer:[G.retainer_contract_id]"
	var/account = H.client?.ckey
	if(!account && H.mind?.key)
		account = ckey(H.mind.key)
	if(account && account == retainer_holder)
		return "employer:[account]"

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_resurrection_allowed(mob/living/carbon/human/H, adjacent_required = TRUE)
	if(!retainer_spell_ally(H, TRUE) || H.stat != DEAD || (adjacent_required && !Adjacent(H)) || H.mob_biotypes & MOB_UNDEAD || HAS_TRAIT(H, TRAIT_DNR) || HAS_TRAIT(H, TRAIT_NECRAS_VOW) || H.has_foreign_brain())
		return FALSE
	var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
	if(!head || head.rotted || head.skeletonized || head.brainkill || !H.getorganslot(ORGAN_SLOT_BRAIN) || !H.getorganslot(ORGAN_SLOT_HEART))
		return FALSE
	var/revive_id = retainer_resurrection_key(H)
	return revive_id && !(revive_id in SShousing.retainer_resurrections)

/datum/controller/subsystem/housing/proc/retainer_defer_death(mob/living/carbon/human/species/human/northern/household_guard/G)
	var/id = G.retainer_contract_id
	if(!id || ("retainer:[id]" in retainer_resurrections) || retainer_wages_closed || SSticker.current_state != GAME_STATE_PLAYING || !G.retainer_contains(get_turf(G)))
		return FALSE
	if(id in retainer_pending_deaths)
		return TRUE
	var/has_paladin = FALSE
	for(var/other_id in live_retainers)
		var/mob/living/carbon/human/species/human/northern/household_guard/P = live_retainers[other_id]
		if(P && P != G && !QDELETED(P) && P.retainer_profile == "paladin" && P.stat != DEAD && P.retainer_ready && P.retainer_property_id == G.retainer_property_id && P.retainer_holder == G.retainer_holder)
			has_paladin = TRUE
			break
	if(!has_paladin || !update_retainer_contract(G, list("pending_death" = TRUE)))
		return FALSE
	retainer_pending_deaths[id] = G.retainer_property_id
	addtimer(CALLBACK(src, PROC_REF(retainer_finalize_death), id), 3 MINUTES)
	return TRUE

/datum/controller/subsystem/housing/proc/retainer_finalize_death(id)
	var/property_id = retainer_pending_deaths[id]
	if(!property_id)
		return
	retainer_pending_deaths -= id
	var/mob/living/carbon/human/species/human/northern/household_guard/G = live_retainers[id]
	end_retainer_contract(property_id, id, "died", FALSE)
	if(G && !QDELETED(G))
		G.retainer_contract_id = null
		G.retainer_ready = FALSE
		G.retainer_watch_entry = FALSE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_resurrect(mob/living/carbon/human/H)
	var/health_before = health
	var/turf/origin = get_turf(src)
	say("Return to the light. Your watch is not ended.")
	var/completed = do_after(src, 8 SECONDS, target = H)
	retainer_spell_busy = FALSE
	if(QDELETED(src) || !completed || health < health_before || get_turf(src) != origin || !retainer_spell_available("resurrection", 20) || !retainer_resurrection_allowed(H))
		return
	var/revive_id = retainer_resurrection_key(H)
	var/mob/living/carbon/human/species/human/northern/household_guard/G = H
	if(!istype(G))
		H.grab_ghost(force = TRUE)
		if(!H.check_revive(src))
			return
	// Normal revival gate, not admin revive. Restore only enough damage to live;
	// Wounds and missing limbs remain; death has already destroyed retainer gear.
	H.adjustOxyLoss(-H.getOxyLoss())
	var/recovery_health = max(15, H.maxHealth * 0.15)
	var/needed = max(0, recovery_health - H.health)
	if(needed)
		H.adjustBruteLoss(-min(needed, H.getBruteLoss()))
		needed = max(0, recovery_health - H.health)
		H.adjustFireLoss(-min(needed, H.getFireLoss()))
	if(H.get_blood_volume() < BLOOD_VOLUME_NORMAL * 0.5)
		H.set_blood_volume(BLOOD_VOLUME_NORMAL * 0.5)
	if(!H.revive(full_heal = FALSE))
		retainer_spell_spend("resurrection", 15 SECONDS, 0)
		return
	SShousing.retainer_resurrections |= revive_id
	retainer_spell_spend("resurrection", 120 SECONDS, 20)
	if(istype(G))
		SShousing.retainer_pending_deaths -= G.retainer_contract_id
		G.retainer_ready = TRUE
		var/list/changes = list("pending_death" = FALSE, "kit" = G.retainer_current_kit(), "equipment" = G.retainer_current_donated_equipment(), "decorations" = G.retainer_current_decorations(), "repair_supplies" = G.retainer_current_repair_supplies())
		if(experimental_retainer_marksman(G.retainer_profile))
			changes["arrows"] = G.retainer_current_arrows()
			changes["quiver_type"] = G.retainer_current_quiver_type()
		if(!SShousing.update_retainer_contract(G, changes))
			log_world("EXPERIMENTAL HOUSING: Revival of [G.retainer_contract_id] could not be saved immediately.")
		G.back_to_idle()
		G.consider_wakeup()
	playsound(H, 'modular_experimental/sounds/spells/revive.ogg', 85, FALSE)
	H.visible_message(span_notice("[H] draws breath once more!"))

// Magical crowd control never creates or deletes a body, so equipment and wounds
// stay on the original mob. Both hard controls share a temporary resistance.
/mob/living
	var/retainer_control_until = 0

/proc/experimental_retainer_controlled(mob/living/L)
	return isliving(L) && !QDELETED(L) && (L.has_status_effect(/datum/status_effect/debuff/retainer_sleep) || L.has_status_effect(/datum/status_effect/debuff/retainer_polymorph))

/datum/status_effect/debuff/retainer_control
	duration = 8 SECONDS
	alert_type = null
	var/last_health

/datum/status_effect/debuff/retainer_control/on_apply()
	last_health = owner.health
	RegisterSignal(owner, COMSIG_LIVING_HEALTH_UPDATE, PROC_REF(on_health_change))
	return TRUE

/datum/status_effect/debuff/retainer_control/proc/on_health_change(datum/source)
	SIGNAL_HANDLER
	if(owner.health < last_health || owner.stat == DEAD)
		qdel(src)
	else
		last_health = owner.health

/datum/status_effect/debuff/retainer_control/on_remove()
	UnregisterSignal(owner, COMSIG_LIVING_HEALTH_UPDATE)

// Keep separate typepaths for dispel and target selection.
/datum/status_effect/debuff/retainer_sleep
	parent_type = /datum/status_effect/debuff/retainer_control
	id = "retainer_sleep"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/retainer_sleep
	examine_text = "SUBJECTPRONOUN slumbers under an Arcyne enchantment."

/datum/status_effect/debuff/retainer_sleep/on_apply()
	. = ..()
	owner.SetSleeping(8 SECONDS)
	playsound(owner, 'modular_experimental/sounds/spells/sleep.ogg', 70, FALSE)

/datum/status_effect/debuff/retainer_sleep/on_remove()
	. = ..()
	if(owner.stat != DEAD)
		owner.SetSleeping(0)

/datum/status_effect/debuff/retainer_polymorph
	parent_type = /datum/status_effect/debuff/retainer_control
	id = "retainer_polymorph"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/retainer_polymorph
	examine_text = "SUBJECTPRONOUN has been transfigured into a chicken."
	var/animal_form = "chicken"
	var/animal_facing
	var/animal_frame = -1
	var/animal_bob = -1
	var/animal_walk_started = 0
	var/animal_walk_until = 0
	tick_interval = 0.2 SECONDS

/datum/status_effect/debuff/retainer_polymorph/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_PACIFISM, TRAIT_STATUS_EFFECT(id))
	ADD_TRAIT(owner, TRAIT_HANDS_BLOCKED, TRAIT_STATUS_EFFECT(id))
	ADD_TRAIT(owner, TRAIT_SPELLCOCKBLOCK, TRAIT_STATUS_EFFECT(id))
	owner.update_mobility()
	owner.visible_message(span_warning("[owner] turns into a [animal_form]!"))
	owner.add_movespeed_modifier("retainer_polymorph", multiplicative_slowdown = 1.5)
	// Render the animal over a transparent copy of the owner's normal appearance.
	// Filters are removed without touching the actual body's inventory or species.
	owner.add_filter("retainer_poly_hide", 98, list("type" = "color", "color" = list(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,0)))
	retainer_update_poly_facing(owner.dir)
	RegisterSignal(owner, COMSIG_ATOM_DIR_CHANGE, PROC_REF(retainer_poly_on_dir_change))
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(retainer_poly_on_move))
	playsound(owner, 'modular_experimental/sounds/spells/polymorph.ogg', 70, FALSE)

/datum/status_effect/debuff/retainer_polymorph/proc/retainer_update_poly_facing(facing)
	if(!owner || QDELETED(owner))
		return
	var/frame = 0
	var/bob = 0
	if(world.time < animal_walk_until)
		var/phase = floor((world.time - animal_walk_started) / 2) % 3
		if(animal_form == "frog")
			// The native frog DMI has three moving frames, each 2 deciseconds.
			frame = phase + 1
		else
			// The other animals only have idle sprites. Mimic a small step
			// without moving the underlying mob or its held items.
			bob = phase == 1 ? 2 : 0
	if(animal_facing == facing && animal_frame == frame && animal_bob == bob)
		return
	animal_facing = facing
	animal_frame = frame
	animal_bob = bob
	owner.add_filter("retainer_poly_chicken", 99, list("type" = "layer", "icon" = experimental_retainer_animal_icon(animal_form, facing, frame), "y" = bob, "flags" = FILTER_OVERLAY))

/datum/status_effect/debuff/retainer_polymorph/proc/retainer_poly_on_dir_change(datum/source, old_dir, new_dir)
	SIGNAL_HANDLER
	retainer_update_poly_facing(new_dir)

/datum/status_effect/debuff/retainer_polymorph/proc/retainer_poly_on_move(datum/source, atom/old_loc, direction, forced)
	SIGNAL_HANDLER
	if(!owner || QDELETED(owner) || forced || !isturf(old_loc) || !isturf(owner.loc) || old_loc.z != owner.z || old_loc == owner.loc)
		return
	if(world.time >= animal_walk_until)
		animal_walk_started = world.time
	animal_walk_until = world.time + 0.6 SECONDS
	retainer_update_poly_facing(owner.dir)

// Direct dir assignments and BYOND movement need not go through setDir().
// Ticking also advances the walk cycle and settles the sprite when idle.
/datum/status_effect/debuff/retainer_polymorph/tick(wait, delta_time)
	retainer_update_poly_facing(owner.dir)

/datum/status_effect/debuff/retainer_polymorph/on_remove()
	. = ..()
	UnregisterSignal(owner, list(COMSIG_ATOM_DIR_CHANGE, COMSIG_MOVABLE_MOVED))
	REMOVE_TRAIT(owner, TRAIT_PACIFISM, TRAIT_STATUS_EFFECT(id))
	REMOVE_TRAIT(owner, TRAIT_HANDS_BLOCKED, TRAIT_STATUS_EFFECT(id))
	REMOVE_TRAIT(owner, TRAIT_SPELLCOCKBLOCK, TRAIT_STATUS_EFFECT(id))
	owner.remove_movespeed_modifier("retainer_polymorph")
	owner.remove_filter("retainer_poly_chicken")
	owner.remove_filter("retainer_poly_hide")
	owner.visible_message(span_notice("[owner] returns to their proper form."))
	owner.update_mobility()
	playsound(owner, 'modular_experimental/sounds/spells/polymorphfinish.ogg', 65, FALSE)

/datum/status_effect/debuff/retainer_slow
	id = "retainer_slow"
	duration = 6 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/debuff/retainer_slow
	examine_text = "SUBJECTPRONOUN moves as though wading through mud."
	effectedstats = list(STATKEY_SPD = -4)

/datum/status_effect/debuff/retainer_slow/on_apply()
	. = ..()
	owner.add_movespeed_modifier("retainer_slow", multiplicative_slowdown = 3)

/datum/status_effect/debuff/retainer_slow/on_remove()
	owner.remove_movespeed_modifier("retainer_slow")
	return ..()

/datum/status_effect/debuff/retainer_slow/nextmove_modifier()
	return 2

// Native status effects do not universally distinguish magical, physical and
// divine sources. Opt in known Arcyne effects rather than stripping wounds,
// miracle buffs or administrative effects. Extend this list with new spell types.
/proc/experimental_retainer_dispellable(datum/status_effect/E, ally)
	if(!E || QDELETED(E))
		return FALSE
	// A willing transformation isn't a harmful spell. The explicit subtype
	// check is necessary because the hostile polymorph entry matches children.
	if(istype(E, /datum/status_effect/debuff/retainer_polymorph/recreational))
		return FALSE
	var/static/list/negative = list(
		"/datum/status_effect/debuff/retainer_curse",
		"/datum/status_effect/debuff/retainer_sleep",
		"/datum/status_effect/debuff/retainer_polymorph",
		"/datum/status_effect/debuff/retainer_slow",
		"/datum/status_effect/buff/witherd",
		"/datum/status_effect/buff/frostbite",
		"/datum/status_effect/silenced"
	)
	var/static/list/positive = list(
		"/datum/status_effect/buff/retainer_bloodlust",
		"/datum/status_effect/buff/attune_haste",
		"/datum/status_effect/buff/attune_giant",
		"/datum/status_effect/buff/attune_hawk",
		"/datum/status_effect/buff/fortitude",
		"/datum/status_effect/buff/magicknowledge",
		"/datum/status_effect/buff/magicstrength",
		"/datum/status_effect/buff/magicspeed",
		"/datum/status_effect/buff/magicwillpower",
		"/datum/status_effect/buff/magicconstitution",
		"/datum/status_effect/buff/magicperception",
		"/datum/status_effect/buff/arcyne_momentum",
		"/datum/status_effect/buff/guidance",
		"/datum/status_effect/buff/featherfall",
		"/datum/status_effect/buff/darkvision",
		"/datum/status_effect/buff/iron_skin",
		"/datum/status_effect/buff/augury",
		"/datum/status_effect/buff/empowered_strike/augury",
		"/datum/status_effect/buff/adrenaline_rush/augury",
		"/datum/status_effect/buff/second_chance"
	)
	for(var/entry in (ally ? negative : positive))
		var/path = text2path(entry)
		if(path && istype(E, path))
			return TRUE
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_dispel(mob/living/L, ally)
	if(!retainer_spell_available("dispel", 10))
		return FALSE
	var/list/remove = list()
	for(var/datum/status_effect/E as anything in L.status_effects)
		if(experimental_retainer_dispellable(E, ally))
			remove += E
	var/mob/living/carbon/human/H = L
	var/obj/item/clothing/suit/roguetown/armor/manual/arcyne_ward/ward
	if(!ally && istype(H) && istype(H.skin_armor, /obj/item/clothing/suit/roguetown/armor/manual/arcyne_ward))
		ward = H.skin_armor
	if(!length(remove) && !ward)
		return FALSE
	retainer_spell_spend("dispel", 25 SECONDS, 10)
	playsound(L, 'modular_experimental/sounds/spells/dispel.ogg', 75, FALSE)
	for(var/datum/status_effect/E as anything in remove)
		qdel(E)
	if(ward)
		qdel(ward)
	return TRUE

// Retain the actual hostile's combat record across a deliberate control spell.
// Never grant a new target from proximity alone.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_remember_control_target(mob/living/L)
	if(!retainer_shared_enemy(L))
		return
	var/datum/retainer_combat_group/group = retainer_combat_group(TRUE)
	if(!group)
		return
	var/datum/weakref/threat_ref = WEAKREF(L)
	if(!(threat_ref in group.threats))
		retainer_coord_report(L, null, FALSE)
	if(threat_ref in group.threats)
		group.threats[threat_ref] = max(group.threats[threat_ref], world.time + 35 SECONDS)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_archmage_magic()
	var/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/M = src
	if(!istype(M) || M.mage_casting)
		return FALSE
	if(retainer_spell_available("dispel", 10))
		for(var/mob/living/carbon/human/H in view(5, src))
			if(retainer_spell_ally(H) && retainer_dispel(H, TRUE))
				return TRUE
	if(!retainer_spell_enemy(target))
		return FALSE
	var/mob/living/L = target
	if(retainer_dispel(L, FALSE))
		return TRUE
	// Only previously reported threats may be chosen as a secondary control target.
	var/datum/retainer_combat_group/group = retainer_combat_group()
	var/mob/living/secondary
	if(group)
		group.prune()
		for(var/datum/weakref/ref as anything in group.threats)
			var/mob/living/other = ref.resolve()
			if(other != L && retainer_spell_enemy(other) && world.time >= other.retainer_control_until)
				secondary = other
				break
	var/mob/living/control_target = secondary ? secondary : L
	if(world.time >= control_target.retainer_control_until && !experimental_retainer_controlled(control_target) && !control_target.IsSleeping())
		if(ishuman(control_target) && retainer_spell_available("polymorph", 12))
			retainer_spell_spend("polymorph", 60 SECONDS, 12)
			retainer_remember_control_target(control_target)
			control_target.retainer_control_until = world.time + 25 SECONDS
			say("Feathers suit you better.")
			control_target.remove_status_effect(/datum/status_effect/debuff/retainer_polymorph/recreational)
			control_target.apply_status_effect(/datum/status_effect/debuff/retainer_polymorph)
			return TRUE
		if(!control_target.IsSleeping() && retainer_spell_available("slumber", 12))
			retainer_spell_spend("slumber", 45 SECONDS, 12)
			retainer_remember_control_target(control_target)
			control_target.retainer_control_until = world.time + 25 SECONDS
			control_target.apply_status_effect(/datum/status_effect/debuff/retainer_sleep)
			return TRUE
	if((HAS_TRAIT(L, TRAIT_ARCYNE) || L.get_skill_level(/datum/skill/magic/arcane) >= SKILL_LEVEL_APPRENTICE) && stamina >= 10 && retainer_spell_available("mana_drain"))
		var/drained = min(20, max(0, L.max_stamina - L.stamina), stamina)
		if(drained >= 5)
			retainer_spell_spend("mana_drain", 30 SECONDS, 0)
			L.stamina_add(drained)
			stamina_add(-drained)
			playsound(L, 'modular_experimental/sounds/spells/manadrain.ogg', 75, FALSE)
			return TRUE
	if(!L.has_status_effect(/datum/status_effect/debuff/retainer_slow) && retainer_spell_available("slow", 8))
		retainer_spell_spend("slow", 25 SECONDS, 8)
		L.apply_status_effect(/datum/status_effect/debuff/retainer_slow)
		playsound(L, 'modular_experimental/sounds/spells/slow.ogg', 75, FALSE)
		return TRUE
	return FALSE

// Map authors place one landmark at each permitted destination and give it a
// unique destination_name. Only landmarks on the running map enter the registry.
/obj/effect/landmark/retainer_teleport_destination
	name = "archmage teleport destination"
	icon = 'icons/effects/landmarks_static.dmi'
	icon_state = "x4"
	var/destination_name = "market"

/obj/effect/landmark/retainer_teleport_destination/Initialize(mapload)
	. = ..()
	var/destination_id = experimental_retainer_normalize(destination_name)
	var/turf/T = get_turf(src)
	if(length(destination_id) && T && !(destination_id in SShousing.retainer_teleport_destinations))
		SShousing.retainer_teleport_destinations[destination_id] = list(T.x, T.y, T.z)
	return INITIALIZE_HINT_QDEL

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_travel_safe(mob/living/carbon/human/H)
	return H && !QDELETED(H) && retainer_owned_by(H) && retainer_contains(get_turf(H)) && mode == NPC_AI_IDLE && !target && !retainer_warned && !retainer_rest_equipment && world.time >= retainer_alert_until && !cmode && !H.cmode && !H.is_swinging() && !H.incapacitated() && !H.pulling && !H.pulledby && !H.buckled && world.time >= H.retainer_recent_fight_until && world.time >= H.retainer_provoked_until

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_travel_command(mob/living/carbon/human/H, command)
	var/static/regex/travel = regex(@"^(?:teleport|send|transport) me to (.+)$", "i")
	var/is_query = (command in list("where can you take me", "where can you teleport me", "teleport destinations"))
	if(!is_query && !travel.Find(command))
		return FALSE
	if(!retainer_owned_by(H))
		retainer_answer("not_owner")
		return TRUE
	if(world.time < next_retainer_order)
		return TRUE
	next_retainer_order = world.time + 2 SECONDS
	if(is_query)
		var/list/destinations = SShousing.retainer_teleport_destinations
		say(length(destinations) ? "I can send you to: [jointext(destinations, ", ")]." : "I have no waypoints attuned here yet.")
		return TRUE
	var/destination_id = trim(travel.group[1])
	var/list/coords = SShousing.retainer_teleport_destinations[destination_id]
	var/turf/T = experimental_retainer_turf(coords)
	if(!T || !SShousing.retainer_floor(T))
		say("I have no safe waypoint by that name.")
		return TRUE
	var/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/M = src
	if(!istype(M) || M.mage_casting || !retainer_travel_safe(H) || !retainer_spell_available("teleport", 10))
		say("Not now. I need quiet and time to work the spell.")
		return TRUE
	retainer_spell_busy = TRUE
	clear_path()
	INVOKE_ASYNC(src, PROC_REF(retainer_teleport_owner), H, destination_id)
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_teleport_owner(mob/living/carbon/human/H, destination_id)
	var/turf/origin = get_turf(src)
	var/turf/passenger_origin = get_turf(H)
	var/health_before = health
	var/passenger_health = H.health
	say("Stand still. The way is opening.")
	var/completed = do_after(src, 5 SECONDS, target = H)
	retainer_spell_busy = FALSE
	if(QDELETED(src) || QDELETED(H) || !completed || get_turf(src) != origin || get_turf(H) != passenger_origin || health < health_before || H.health < passenger_health || !retainer_travel_safe(H) || !retainer_spell_available("teleport", 10))
		return
	var/turf/T = experimental_retainer_turf(SShousing.retainer_teleport_destinations[destination_id])
	if(!T || !SShousing.retainer_floor(T))
		return
	for(var/mob/living/L in T)
		if(L.stat != DEAD)
			say("The way is obstructed.")
			return
	retainer_spell_spend("teleport", 60 SECONDS, 10)
	playsound(H, 'modular_experimental/sounds/spells/teleport.ogg', 75, FALSE)
	H.forceMove(T)
	playsound(T, 'modular_experimental/sounds/spells/teleport.ogg', 65, FALSE)

// Social polymorph uses the familiar animal appearances, not a second mob.
// No mind transfer, gear drop, inventory reset or combat crowd-control immunity.
/proc/experimental_retainer_animal_icon(animal, facing = SOUTH, frame = 0)
	var/static/list/forms = list(
		"chicken" = /mob/living/simple_animal/hostile/retaliate/rogue/chicken,
		"rat" = /mob/living/simple_animal/hostile/retaliate/smallrat,
		"frog" = /mob/living/simple_animal/hostile/retaliate/frog,
		"cat" = /mob/living/simple_animal/hostile/retaliate/rogue/cat,
		"fox" = /mob/living/simple_animal/hostile/retaliate/rogue/fox,
		"goat" = /mob/living/simple_animal/hostile/retaliate/rogue/goat
	)
	var/mob/living/simple_animal/form = forms[animal]
	if(!form)
		animal = "chicken"
		form = forms[animal]
	// Most of these animals use four-direction sprites.
	if(facing & (NORTH|SOUTH))
		facing = (facing & NORTH) ? NORTH : SOUTH
	else if(facing & (EAST|WEST))
		facing = (facing & EAST) ? EAST : WEST
	else
		facing = SOUTH
	var/static/list/directional_icons = list()
	// Only the frog has a separate movement state in the current asset set.
	frame = animal == "frog" ? clamp(frame, 0, 3) : 0
	var/cache_key = "[animal]-[facing]-[frame]"
	if(!directional_icons[cache_key])
		if(frame)
			directional_icons[cache_key] = icon(initial(form.icon), initial(form.icon_state), facing, frame, TRUE)
		else
			directional_icons[cache_key] = icon(initial(form.icon), initial(form.icon_state), facing, 1, FALSE)
	return directional_icons[cache_key]

/datum/status_effect/debuff/retainer_polymorph/recreational
	id = "retainer_polymorph_recreational"
	duration = 60 SECONDS
	status_type = STATUS_EFFECT_UNIQUE
	var/datum/weakref/caster_ref

/datum/status_effect/debuff/retainer_polymorph/recreational/on_creation(mob/living/new_owner, form, mob/living/caster)
	animal_form = form
	examine_text = "SUBJECTPRONOUN has been transfigured into a [animal_form]."
	caster_ref = WEAKREF(caster)
	return ..()

/mob/living/carbon/human
	var/datum/weakref/retainer_poly_inviter

/mob/living/carbon/human/species/human/northern/household_guard
	var/datum/weakref/retainer_poly_requester
	var/datum/weakref/retainer_poly_guest
	var/retainer_poly_form
	var/retainer_poly_expires = 0

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_poly_clear_request()
	var/mob/living/carbon/human/H = retainer_poly_guest?.resolve()
	if(H?.retainer_poly_inviter?.resolve() == src)
		H.retainer_poly_inviter = null
	retainer_poly_requester = null
	retainer_poly_guest = null
	retainer_poly_form = null
	retainer_poly_expires = 0

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_poly_find_person(mob/living/carbon/human/H, person_name)
	if(person_name in list("me", "myself"))
		return H
	var/list/full_matches = list()
	var/list/short_matches = list()
	for(var/mob/living/carbon/human/P in view(5, src))
		if(!P.client || P.stat != CONSCIOUS || !retainer_contains(get_turf(P)))
			continue
		if(cmptext(retainer_normalize(P.real_name), person_name))
			full_matches += P
		else if(cmptext(retainer_first_name(P.real_name), person_name))
			short_matches += P
	var/list/matches = length(full_matches) ? full_matches : short_matches
	return length(matches) == 1 ? matches[1] : null

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_poly_target_safe(mob/living/carbon/human/P)
	return retainer_escort_valid(P) && retainer_target_visible(P) && get_dist(src, P) <= 5 && P.stat == CONSCIOUS && !P.incapacitated() && !P.cmode && !P.is_swinging() && !P.pulledby && !P.pulling && !P.buckled && !P.on_fire && world.time >= P.retainer_recent_fight_until && world.time >= P.retainer_provoked_until && !P.anti_magic_check() && !experimental_retainer_controlled(P) && !P.has_status_effect(/datum/status_effect/debuff/retainer_polymorph/recreational)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_poly_cast(mob/living/carbon/human/H, mob/living/carbon/human/P, form)
	var/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/M = src
	if(!istype(M) || M.mage_casting || !retainer_travel_safe(H) || !retainer_poly_target_safe(P) || !retainer_spell_available("social_polymorph", 6))
		say("Not now. I need a little peace to work the spell.")
		return FALSE
	retainer_spell_spend("social_polymorph", 15 SECONDS, 6)
	if(form == "chicken")
		say(pick("Feathers it is, then.", "Very well. Do try to avoid the innkeeper."))
	else
		say("A [form]? Very well.")
	P.apply_status_effect(/datum/status_effect/debuff/retainer_polymorph/recreational, form, src)
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_poly_command(mob/living/carbon/human/H, command)
	var/static/regex/transform = regex(@"^(?:turn|transform|polymorph) (.+?) into (?:an? )?(.+)$", "i")
	var/static/regex/simple = regex(@"^polymorph (.+)$", "i")
	var/static/regex/revert = regex(@"^(?:turn|change|transform) (.+?) back$", "i")
	var/person_name
	var/form
	var/reversing = FALSE
	if(command in list("i accept", "i decline", "i refuse"))
		if(H.retainer_poly_inviter?.resolve() != src || retainer_poly_guest?.resolve() != H)
			return FALSE
		var/mob/living/carbon/human/requester = retainer_poly_requester?.resolve()
		form = retainer_poly_form
		var/valid = world.time < retainer_poly_expires
		retainer_poly_clear_request()
		if(!valid)
			say("That offer has passed.")
		else if(command == "i accept")
			retainer_poly_cast(requester, H, form)
		else
			say("As you wish. No spell, then.")
		return TRUE
	if(command in list("polymorph forms", "what can you turn me into"))
		say("Chicken, rat, frog, cat, fox or goat. Take your pick.")
		return TRUE
	if(revert.Find(command))
		person_name = revert.group[1]
		reversing = TRUE
	else if(transform.Find(command))
		person_name = transform.group[1]
		form = transform.group[2]
	else if(simple.Find(command))
		person_name = simple.group[1]
		form = "chicken"
	else
		return FALSE
	if(world.time < next_retainer_order)
		return TRUE
	next_retainer_order = world.time + 1 SECONDS
	// Anyone can request their own return, but only the householder orders spells.
	if(!(reversing && (person_name in list("me", "myself"))) && !retainer_owned_by(H))
		retainer_answer("not_owner")
		return TRUE
	var/mob/living/carbon/human/P = retainer_poly_find_person(H, person_name)
	if(!P)
		retainer_answer("guest_unknown")
		return TRUE
	if(reversing)
		var/datum/status_effect/debuff/retainer_polymorph/recreational/E = P.has_status_effect(/datum/status_effect/debuff/retainer_polymorph/recreational)
		if(E && E.caster_ref?.resolve() == src)
			qdel(E)
			say("There. Back as you were.")
		else
			say("I've cast no such spell upon them.")
		return TRUE
	if(!(form in list("chicken", "rat", "frog", "cat", "fox", "goat")))
		say("I know chicken, rat, frog, cat, fox and goat. Nothing else.")
		return TRUE
	if(!retainer_travel_safe(H) || !retainer_poly_target_safe(P) || !retainer_spell_available("social_polymorph", 6))
		say("Not now. Bring a willing guest and let the dust settle first.")
		return TRUE
	retainer_poly_clear_request()
	if(P == H)
		retainer_poly_cast(H, P, form)
		return TRUE
	// Consent is bound to this exact player and caster, not just a spoken name.
	var/mob/living/carbon/human/species/human/northern/household_guard/other = P.retainer_poly_inviter?.resolve()
	if(other && other != src && other.retainer_poly_guest?.resolve() == P)
		other.retainer_poly_clear_request()
	retainer_poly_requester = WEAKREF(H)
	retainer_poly_guest = WEAKREF(P)
	retainer_poly_form = form
	retainer_poly_expires = world.time + 20 SECONDS
	P.retainer_poly_inviter = WEAKREF(src)
	say("[P.name], would you care to become a [form]? Say 'I accept' or 'I decline'.")
	return TRUE

// Elite spell HUD alerts use the native buff/debuff groups and countdowns.

/atom/movable/screen/alert/status_effect/buff/retainer_bloodlust
	name = "Bloodlust"
	desc = "Martial fervor grants increased strength, speed and faster attacks."
	icon_state = "buff"

/atom/movable/screen/alert/status_effect/debuff/retainer_curse
	name = "Curse"
	desc = "Ill fortune lowers my luck."
	icon_state = "debuff"

/atom/movable/screen/alert/status_effect/buff/retainer_renew
	name = "Renew"
	desc = "Divine light mends wounds and restores blood every two seconds."
	icon_state = "lesser_heal"

/atom/movable/screen/alert/status_effect/buff/retainer_divine_shield
	name = "Divine Shield"
	desc = "Divine protection prevents damage while the golden flames endure."
	icon_state = "buff"

/atom/movable/screen/alert/status_effect/debuff/retainer_sleep
	name = "Deep Slumber"
	desc = "An Arcyne enchantment holds me asleep until it expires or I take damage."
	icon_state = "sleeping"

/atom/movable/screen/alert/status_effect/debuff/retainer_polymorph
	name = "Polymorph"
	desc = "I cannot attack or cast spells in this animal form. Taking damage breaks the enchantment."
	icon_state = "debuff"

/atom/movable/screen/alert/status_effect/debuff/retainer_slow
	name = "Slow"
	desc = "My movement and attacks are greatly slowed."
	icon_state = "debuff"


// A single brief pursuit of an actual attacker. Other registered holdings are
// never part of our leash; provisions, spells, patrols and permissions stay local.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_update_chase(mob/living/L)
	if(!retainer_property_id || !retainer_holder || !retainer_defending_self || retainer_hold_turf || !L || QDELETED(L) || L.z != z || retainer_is_holder(L) || retainer_chase_anchor || !retainer_contains(get_turf(src)) || retainer_contains(get_turf(L)) || !retainer_target_visible(L))
		return
	if(SShousing.get_property_id_at_turf(get_turf(L)))
		return
	var/turf/best
	var/best_distance = 5
	for(var/turf/T in range(4, L))
		if(!retainer_contains(T) || !SShousing.retainer_floor(T) || !T.can_traverse_safely(src))
			continue
		var/distance = get_dist(T, L)
		if(distance < best_distance || (distance == best_distance && best && get_dist(src, T) < get_dist(src, best)))
			best = T
			best_distance = distance
	if(best)
		retainer_chase_anchor = best
		retainer_chase_until = world.time + 10 SECONDS

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_combat_turf(turf/T)
	if(retainer_contains(T))
		return TRUE
	if(retainer_eject_target && mode == NPC_AI_IDLE && T && (T == retainer_eject_outside || T == retainer_eject_step_out) && !SShousing.get_property_id_at_turf(T))
		return TRUE
	if(!T || !retainer_chase_anchor || T.z != retainer_chase_anchor.z || get_dist(T, retainer_chase_anchor) > 4 || !istype(T, /turf/open/floor) || SShousing.get_property_id_at_turf(T))
		return FALSE
	if(mode == NPC_AI_HUNT)
		return world.time < retainer_chase_until
	// Once the pursuit is over, permit a path home but never a new outing.
	return mode == NPC_AI_IDLE && !retainer_contains(get_turf(src))

/mob/living/carbon/human/species/human/northern/household_guard/check_dodge_turf(turf/T)
	if(retainer_ready && !client && !retainer_combat_turf(T))
		return FALSE
	return ..()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_flank_score(turf/T, mob/living/L)
	var/score = rand(0, 3)
	var/relative = get_dir(L, T)
	if(relative == turn(L.dir, 180))
		score += 8
	else if(relative != L.dir)
		score += 4
	for(var/mob/living/carbon/human/species/human/northern/household_guard/G in range(2, L))
		if(!retainer_combat_ally(G))
			continue
		var/turf/position = G.retainer_encircle_turf ? G.retainer_encircle_turf : get_turf(G)
		if(position == T)
			score -= 100
		else if(get_dir(L, position) == turn(relative, 180))
			score += 10
		else if(get_dist(position, T) <= 1)
			score -= 4
	return score

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_clear_encircle()
	if(retainer_encircle_turf && pathfinding_target == retainer_encircle_turf)
		clear_path()
	retainer_encircle_turf = null
	retainer_encircle_target = null

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_encircle_controlled()
	if(retainer_ranged || retainer_hold_turf || retainer_rest_until || retainer_practicing || retainer_spar_partner || IsDeadOrIncap() || HAS_TRAIT(src, TRAIT_PACIFISM) || world.time < retainer_coord_standdown_until || !retainer_contains(get_turf(src)))
		retainer_clear_encircle()
		return FALSE
	var/datum/retainer_combat_group/group = retainer_combat_group()
	group?.prune()
	// Don't crowd around a sleeping foe when there are others to fight.
	if(!group || length(group.threats) != 1)
		retainer_clear_encircle()
		return FALSE
	var/datum/weakref/ref = group.threats[1]
	var/mob/living/L = ref.resolve()
	if(!L || QDELETED(L) || L.stat == DEAD || !experimental_retainer_controlled(L) || !retainer_contains(get_turf(L)) || !retainer_target_visible(L) || retainer_is_holder(L))
		retainer_clear_encircle()
		return FALSE
	if(retainer_encircle_target?.resolve() != L || !retainer_encircle_turf || get_dist(retainer_encircle_turf, L) != 1 || (retainer_encircle_turf != get_turf(src) && !check_dodge_turf(retainer_encircle_turf)))
		retainer_clear_encircle()
		var/best_score = -INFINITY
		for(var/turf/T in range(1, L))
			if(T == get_turf(L) || !retainer_contains(T) || !SShousing.retainer_floor(T) || !T.can_traverse_safely(src) || (T != get_turf(src) && !check_dodge_turf(T)))
				continue
			var/score = retainer_flank_score(T, L) - get_dist(src, T) * 2
			if(score > best_score)
				retainer_encircle_turf = T
				best_score = score
		retainer_encircle_target = WEAKREF(L)
		if(best_score < -90)
			retainer_encircle_turf = null
	retainer_draw_weapons()
	cmode = TRUE
	if(retainer_encircle_turf)
		retainer_walk_to_duty(retainer_encircle_turf)
	face_atom(L)
	return TRUE

// Specials are telegraphed on the ground. React to the actual warning, not
// hidden player inputs. Ordinary stamina, movement and armor restrictions apply.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_special_warning(turf/T)
	for(var/obj/effect/temp_visual/special_intent/F in T)
		if(F.icon_state in list("trap", "blip", "fx_trap_long", "warning"))
			return TRUE
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_try_evade_special(list/threatened_turfs = null)
	if(world.time < next_retainer_evade || IsDeadOrIncap() || is_swinging() || retainer_special_cast || !max_stamina || stamina / max_stamina > 0.65)
		return FALSE
	if(threatened_turfs ? !(get_turf(src) in threatened_turfs) : !retainer_special_warning(get_turf(src)))
		return FALSE
	next_retainer_evade = world.time + 0.6 SECONDS
	if(!prob(40 + retainer_tier * 14))
		return FALSE
	var/turf/best
	var/best_score = -INFINITY
	for(var/direction in shuffle(list(NORTH, SOUTH, EAST, WEST, NORTHEAST, NORTHWEST, SOUTHEAST, SOUTHWEST)))
		var/turf/T = get_step(src, direction)
		if(!T || !retainer_combat_turf(T) || !SShousing.retainer_floor(T) || !T.can_traverse_safely(src) || !check_dodge_turf(T) || retainer_special_warning(T) || (threatened_turfs && (T in threatened_turfs)))
			continue
		var/score = target ? retainer_flank_score(T, target) : 0
		if(score > best_score)
			best = T
			best_score = score
	if(best && retainer_combat_step(get_dir(src, best), FALSE, TRUE))
		clear_path()
		if(target)
			face_atom(target)
		return TRUE
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_try_tactical_attack(mob/living/L)
	if(!should_target(L) || !Adjacent(L) || !retainer_target_visible(L) || experimental_retainer_controlled(L) || IsDeadOrIncap() || is_swinging() || next_move > world.time || has_status_effect(/datum/status_effect/debuff/clickcd) || world.time < next_retainer_tactic || !max_stamina || stamina / max_stamina >= 0.65)
		return FALSE
	var/obj/item/rogueweapon/W = get_active_held_item()
	if(!istype(W) || W.obj_broken || (W.twohands_required && !W.wielded))
		return FALSE
	next_retainer_tactic = world.time + 1.5 SECONDS
	face_atom(L)
	if(!has_status_effect(/datum/status_effect/debuff/feintcd) && (L.has_status_effect(/datum/status_effect/buff/clash) || (L.cmode && prob(12 + retainer_tier * 9))))
		swap_rmb_intent(/datum/rmb_intent/feint)
		if(try_special_attack(L))
			return TRUE
	if(retainer_tier >= 2 && ishuman(L) && !has_status_effect(/datum/status_effect/debuff/baitcd) && !L.has_status_effect(/datum/status_effect/debuff/baited) && !retainer_enemy_open(L) && prob(12 + retainer_tier * 10))
		var/zone = retainer_observed_foe?.resolve() == L && prob(35 + retainer_tier * 12) ? retainer_observed_zone : null
		if(!zone || zone == BODY_ZONE_CHEST)
			zone = pick(BODY_ZONE_HEAD, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
		zone_selected = zone
		swap_rmb_intent(/datum/rmb_intent/aimed)
		if(try_special_attack(L))
			return TRUE
	if(retainer_tier >= 2 && !has_status_effect(/datum/status_effect/debuff/specialcd) && prob(retainer_enemy_open(L) ? 75 : 15 + retainer_tier * 10))
		if(retainer_try_weapon_special(W, L))
			return TRUE
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_cancel_special()
	if(retainer_special_cast && !QDELETED(retainer_special_cast))
		retainer_special_cast.cancelled = TRUE
	retainer_special_cast = null
	retainer_special_until = 0

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_try_weapon_special(obj/item/rogueweapon/W, mob/living/L)
	if(!W.special || retainer_roundend_turf || retainer_special_cast || !retainer_contains(get_turf(src)) || !retainer_contains(get_turf(L)))
		return FALSE
	// Only known native weapon specials with guarded per-tile impact handling.
	var/static/list/special_types = list(
		/datum/special_intent/side_sweep = /datum/special_intent/side_sweep/household,
		/datum/special_intent/shin_swipe = /datum/special_intent/shin_swipe/household,
		/datum/special_intent/piercing_lunge = /datum/special_intent/piercing_lunge/household,
		/datum/special_intent/axe_swing = /datum/special_intent/axe_swing/household,
		/datum/special_intent/greatsword_swing = /datum/special_intent/greatsword_swing/household
	)
	var/special_type = special_types[W.special.type]
	if(!special_type || !(get_dir(src, L) in list(NORTH, SOUTH, EAST, WEST)))
		return FALSE
	var/skill = W.special.custom_skill ? W.special.custom_skill : W.associated_skill
	if((skill && get_skill_level(skill) < SKILL_LEVEL_JOURNEYMAN) || (W.special.requires_wielding && !W.wielded))
		return FALSE
	var/datum/special_intent/S = new special_type
	if(!S.check_range(src, L) || !S.apply_cost(src))
		qdel(S)
		return FALSE
	retainer_special_cast = S
	retainer_special_until = world.time + (istype(S, /datum/special_intent/greatsword_swing) ? 3 SECONDS : 1.5 SECONDS)
	clear_path()
	S.deploy(src, W, L)
	QDEL_IN(S, 5 SECONDS)
	return TRUE

// The native specials retain their existing visuals, windups, damage and cost.
// An impact is skipped if its tile contains any non-target living mob.
/proc/experimental_retainer_special_hit(datum/special_intent/S, turf/T)
	var/mob/living/carbon/human/species/human/northern/household_guard/G = S.howner
	if(!istype(G) || QDELETED(G) || G.client || G.retainer_roundend_turf || G.retainer_special_cast != S || G.mode != NPC_AI_HUNT || G.IsDeadOrIncap() || G.get_active_held_item() != S.iparent || !G.should_target(G.target) || experimental_retainer_controlled(G.target) || !G.retainer_contains(T) || !G.retainer_target_visible(G.target))
		return FALSE
	var/found = FALSE
	for(var/mob/living/L in get_hearers_in_view(0, T))
		if(L == G)
			continue
		if(L != G.target)
			return FALSE
		found = TRUE
	return found

/datum/special_intent/side_sweep/household/apply_hit(turf/T)
	if(experimental_retainer_special_hit(src, T))
		return ..()

/datum/special_intent/shin_swipe/household/apply_hit(turf/T)
	if(experimental_retainer_special_hit(src, T))
		return ..()

/datum/special_intent/piercing_lunge/household/apply_hit(turf/T)
	if(experimental_retainer_special_hit(src, T))
		return ..()

/datum/special_intent/axe_swing/household/apply_hit(turf/T)
	if(experimental_retainer_special_hit(src, T))
		return ..()

/datum/special_intent/greatsword_swing/household/apply_hit(turf/T)
	if(experimental_retainer_special_hit(src, T))
		return ..()


// Called from the native special telegraph so even short windups can be read.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_react_to_special(mob/living/attacker, list/threatened_turfs)
	if(client || !retainer_ready || retainer_roundend_turf || mode != NPC_AI_HUNT || !attacker || QDELETED(attacker) || attacker == src || !retainer_target_visible(attacker))
		return
	var/mob/living/carbon/human/species/human/northern/household_guard/G = attacker
	if(istype(G) && G.retainer_property_id == retainer_property_id)
		return
	retainer_try_evade_special(threatened_turfs)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_return_from_chase()
	var/turf/destination = retainer_chase_anchor
	if(!destination || !SShousing.retainer_floor(destination) || !destination.can_traverse_safely(src))
		destination = null
		var/best = INFINITY
		for(var/turf/T in range(4, src))
			if(!retainer_contains(T) || !SShousing.retainer_floor(T) || !T.can_traverse_safely(src))
				continue
			var/distance = get_dist(src, T)
			if(distance < best)
				destination = T
				best = distance
	if(destination)
		retainer_walk_to_duty(destination)

// Maintenance is downtime work. Physical kits are carried as contract supplies,
// separate from equipped items, and are never regenerated from the issued outfit.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_current_repair_supplies()
	var/list/saved = list()
	for(var/obj/item/repair_kit/K in retainer_repair_supplies.Copy())
		if(QDELETED(K) || K.loc != src || K.obj_integrity <= 0 || !experimental_retainer_repair_kit_capacity(K.type))
			retainer_repair_supplies -= K
			continue
		saved += list(list("type" = "[K.type]", "integrity" = K.obj_integrity))
	return saved

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_restore_repair_supplies()
	if(!experimental_retainer_valid_repair_supplies(retainer_saved_repair_supplies))
		return
	for(var/list/data as anything in retainer_saved_repair_supplies)
		var/kit_type = text2path(data["type"])
		var/obj/item/repair_kit/K = new kit_type(src)
		K.obj_integrity = data["integrity"]
		K.atc_sealed = TRUE
		K.sellprice = 0
		retainer_repair_supplies += K
	retainer_saved_repair_supplies = null

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_maintenance_safe()
	return !client && retainer_ready && retainer_holder && !retainer_roundend_turf && !SShousing.retainer_wages_closed && SSticker.current_state == GAME_STATE_PLAYING && mode == NPC_AI_IDLE && !target && !retainer_warned && !cmode && world.time >= retainer_alert_until && !IsDeadOrIncap() && !retainer_rest_until && !retainer_rest_equipment && !retainer_errand && !retainer_spar_partner && !retainer_practicing && !retainer_gear_busy && !retainer_spell_busy && !retainer_escort_target && !retainer_hold_turf && !is_swinging() && retainer_contains(get_turf(src))

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_offer_repair_kit(mob/living/carbon/human/H, obj/item/repair_kit/K)
	if(!retainer_owned_by(H))
		retainer_answer("not_owner")
		return FALSE
	if(!retainer_maintenance_safe() || !Adjacent(H) || !retainer_contains(get_turf(H)) || H.cmode || H.incapacitated() || K.loc != H)
		retainer_answer("repair_busy")
		return FALSE
	if(!experimental_retainer_repair_kit_capacity(K.type) || !K.can_repair || K.obj_integrity <= 0 || K.obj_integrity > experimental_retainer_repair_kit_capacity(K.type))
		retainer_answer("repair_bad")
		return FALSE
	retainer_current_repair_supplies()
	if(length(retainer_repair_supplies) >= 4)
		retainer_answer("repair_full")
		return FALSE
	if(!H.transferItemToLoc(K, src))
		return FALSE
	retainer_repair_supplies += K
	if(!SShousing.update_retainer_contract(src, list("repair_supplies" = retainer_current_repair_supplies())))
		retainer_repair_supplies -= K
		K.forceMove(get_turf(H))
		H.put_in_hands(K)
		return FALSE
	retainer_bind_gear(K)
	SEND_SIGNAL(K, COMSIG_OBJ_HANDED_OVER, src, H)
	visible_message(span_notice("[src] accepts [K] from [H]."))
	retainer_answer("repair_accepted")
	next_retainer_maintenance = 0
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_repairable(obj/item/I, threshold = 0.75)
	return !QDELETED(I) && !I.obj_destroyed && I.max_integrity > 0 && (I.anvilrepair || I.sewrepair) && (I.obj_integrity < I.max_integrity * threshold || (threshold >= 1 && I.body_parts_covered != I.body_parts_covered_dynamic))

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_repair_gear()
	var/list/gear = list()
	for(var/slot in experimental_retainer_equipment_slots())
		var/obj/item/I = retainer_equipment_at(slot)
		if(I && I.loc == src && retainer_repairable(I))
			gear |= I
		I = retainer_holstered_weapon(slot)
		if(I && I.loc == src && retainer_repairable(I))
			gear |= I
	return gear

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_kit_for(obj/item/I)
	for(var/obj/item/repair_kit/K in retainer_repair_supplies)
		if(QDELETED(K) || K.loc != src || !K.can_repair || K.obj_integrity <= 0)
			continue
		if((I.sewrepair && !I.anvilrepair && K.repair_type == 0) || (I.anvilrepair && !I.sewrepair && K.repair_type == 1))
			return K
	return null

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_repair_clear()
	if(!QDELETED(retainer_repair_recipient) && retainer_repair_recipient != src && retainer_repair_recipient.retainer_repair_worker == src)
		retainer_repair_recipient.retainer_repair_worker = null
		retainer_repair_recipient.clear_path()
	retainer_repair_recipient = null
	retainer_repair_item = null
	retainer_repair_kit = null
	retainer_repair_table = null
	retainer_repair_seat = null
	retainer_repair_guest_seat = null
	retainer_repair_until = 0
	if(mode == NPC_AI_IDLE)
		clear_path()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_repair_interrupt()
	if(retainer_repair_worker && !QDELETED(retainer_repair_worker))
		retainer_repair_worker.retainer_repair_clear()
	retainer_repair_worker = null
	if(retainer_repair_item)
		retainer_repair_clear()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_repair_table_valid()
	var/mob/living/carbon/human/species/human/northern/household_guard/G = retainer_repair_recipient
	return retainer_maintenance_safe() && !QDELETED(G) && G.retainer_maintenance_safe() && (G == src || (retainer_combat_ally(G) && G.retainer_repair_worker == src)) && world.time < retainer_repair_until && !QDELETED(retainer_repair_table) && retainer_contains(get_turf(retainer_repair_table)) && !QDELETED(retainer_repair_kit) && retainer_repair_kit.loc == src && retainer_repair_kit.obj_integrity > 0 && retainer_repairable(retainer_repair_item, 1) && retainer_repair_item.obj_integrity < retainer_repair_item.max_integrity && retainer_repair_item.loc == G

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_repair_at_table()
	return retainer_repair_table_valid() && get_turf(src) == retainer_repair_seat && get_dist(src, retainer_repair_table) <= 1 && get_dist(retainer_repair_recipient, retainer_repair_table) <= 1 && (retainer_repair_recipient == src || Adjacent(retainer_repair_recipient))

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_find_repair_table(mob/living/carbon/human/species/human/northern/household_guard/G)
	var/best = INFINITY
	for(var/turf/T as anything in SShousing.get_property_turfs(retainer_property_id))
		if(!retainer_contains(T) || get_dist(src, T) > best)
			continue
		for(var/obj/structure/table/B in T)
			for(var/turf/seat in range(1, T))
				if(seat == T || !retainer_contains(seat) || !SShousing.retainer_floor(seat) || (seat != get_turf(src) && !SShousing.retainer_spawnable(seat, retainer_property_id)))
					continue
				var/turf/guest_seat
				if(G != src)
					for(var/turf/other in range(1, T))
						if(other == T || other == seat || get_dist(other, seat) > 1 || !retainer_contains(other) || !SShousing.retainer_floor(other) || (other != get_turf(G) && !SShousing.retainer_spawnable(other, retainer_property_id)))
							continue
						if(!guest_seat || get_dist(G, other) < get_dist(G, guest_seat))
							guest_seat = other
					if(!guest_seat)
						continue
				var/score = get_dist(src, seat) + (guest_seat ? get_dist(G, guest_seat) : 0)
				if(score >= best)
					continue
				best = score
				retainer_repair_table = B
				retainer_repair_seat = seat
				retainer_repair_guest_seat = guest_seat
	return !!retainer_repair_table

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_repair_step()
	var/obj/item/repair_kit/K = retainer_repair_kit
	var/obj/item/I = retainer_repair_item
	if(QDELETED(K) || !retainer_repair_at_table())
		retainer_repair_running = FALSE
		return
	var/datum/callback/check = CALLBACK(src, PROC_REF(retainer_repair_at_table))
	var/completed = K.repair_item_step(I, src, check)
	qdel(check)
	if(QDELETED(src))
		return
	retainer_repair_running = FALSE
	if(completed && !QDELETED(K) && K.obj_integrity <= 0)
		retainer_repair_supplies -= K
		K.self_del()
	// The round-end snapshot records spent charges, just like fired arrows.
	if(retainer_repair_item == I && (!completed || !retainer_repair_table_valid()))
		retainer_repair_clear()
		next_retainer_maintenance = world.time + 5 SECONDS

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_maintenance_tick()
	if(!retainer_maintenance_safe())
		retainer_repair_interrupt()
		return FALSE
	if(retainer_repair_worker)
		var/mob/living/carbon/human/species/human/northern/household_guard/W = retainer_repair_worker
		if(QDELETED(W) || !W.retainer_repair_table_valid())
			retainer_repair_interrupt()
			return FALSE
		if(get_turf(src) != W.retainer_repair_guest_seat)
			if(!retainer_walk_to_duty(W.retainer_repair_guest_seat))
				retainer_repair_interrupt()
				return FALSE
		else
			clear_path()
		return TRUE
	if(retainer_repair_running)
		clear_path()
		return TRUE
	if(retainer_repair_item)
		if(!retainer_repair_table_valid())
			retainer_repair_clear()
			return FALSE
		if(get_turf(src) != retainer_repair_seat)
			if(!retainer_walk_to_duty(retainer_repair_seat))
				retainer_repair_clear()
				return FALSE
			return TRUE
		clear_path()
		if(retainer_repair_at_table())
			retainer_repair_running = TRUE
			INVOKE_ASYNC(src, PROC_REF(retainer_repair_step))
		return TRUE
	if(retainer_mending_in_progress())
		clear_path()
		return TRUE
	if(world.time < next_retainer_maintenance)
		return FALSE
	next_retainer_maintenance = world.time + rand(10, 15) SECONDS
	if(!length(retainer_repair_supplies) && retainer_profile != "archmage")
		return FALSE
	var/list/recipients = list(src)
	for(var/mob/living/carbon/human/species/human/northern/household_guard/G in view(7, src))
		if(retainer_combat_ally(G) && G.retainer_maintenance_safe() && !G.retainer_repair_worker && !G.retainer_repair_item && !G.retainer_repair_running && !G.retainer_mending_in_progress())
			recipients += G
	var/obj/item/best_item
	var/obj/item/repair_kit/best_kit
	var/mob/living/carbon/human/species/human/northern/household_guard/best_guard
	var/worst = 1
	for(var/mob/living/carbon/human/species/human/northern/household_guard/G as anything in recipients)
		for(var/obj/item/I as anything in G.retainer_repair_gear())
			var/ratio = I.obj_integrity / I.max_integrity
			if(ratio >= worst)
				continue
			var/obj/item/repair_kit/K = retainer_kit_for(I)
			if(!K && retainer_profile != "archmage")
				continue
			worst = ratio
			best_item = I
			best_kit = K
			best_guard = G
	if(!best_item)
		return FALSE
	if(retainer_profile == "archmage" && retainer_try_mending(best_item))
		return TRUE
	if(!best_kit)
		return FALSE
	if(!retainer_find_repair_table(best_guard))
		if(world.time >= next_retainer_table_request)
			next_retainer_table_request = world.time + 3 MINUTES
			retainer_answer("repair_table")
		return FALSE
	retainer_repair_item = best_item
	retainer_repair_kit = best_kit
	retainer_repair_recipient = best_guard
	retainer_repair_until = world.time + 45 SECONDS
	if(best_guard != src)
		best_guard.retainer_repair_worker = src
		best_guard.clear_path()
	clear_path()
	return TRUE

// Only archmages receive the native Mending action; normal battlemages keep
// their existing combat spellbook.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_mending_in_progress()
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_cancel_mending()
	return

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_try_mending(obj/item/I)
	return FALSE

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/retainer_mending_in_progress()
	return mage_casting && mage_casting == mage_spells["mending"]

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/retainer_cancel_mending()
	if(retainer_mending_in_progress())
		retainer_cancel_aim()

/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/retainer_try_mending(obj/item/I)
	if(retainer_profile != "archmage" || mage_casting || retainer_repair_item || retainer_repair_worker || retainer_repair_running || world.time < next_mage_cast || !retainer_maintenance_safe() || !retainer_spell_available("mending"))
		return FALSE
	return mage_try_cast("mending", I)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_mending_command(mob/living/carbon/human/H, command)
	if(!(command in list("repair this", "mend this", "fix this", "repair my item", "mend my item")))
		return FALSE
	if(!retainer_owned_by(H))
		retainer_answer("not_owner")
		return TRUE
	var/obj/item/I = H.get_active_held_item()
	if(!retainer_repairable(I, 1))
		retainer_answer("repair_hold")
		return TRUE
	if(!retainer_travel_safe(H) || !retainer_try_mending(I))
		retainer_answer("repair_busy")
	return TRUE

/datum/action/cooldown/spell/mending/household/is_valid_target(atom/cast_on)
	var/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/G = owner
	var/obj/item/I = cast_on
	if(!istype(G) || !istype(I) || !G.retainer_maintenance_safe() || !G.retainer_repairable(I, 1))
		return FALSE
	var/mob/living/carbon/human/H = I.loc
	if(!istype(H) || H.z != G.z || !G.retainer_contains(get_turf(H)) || get_dist(G, H) > cast_range)
		return FALSE
	if(H != G)
		if(!G.retainer_target_visible(H))
			return FALSE
		if(G.retainer_is_holder(H))
			if(!G.retainer_travel_safe(H) || H.get_active_held_item() != I)
				return FALSE
		else
			var/mob/living/carbon/human/species/human/northern/household_guard/R = H
			if(!G.retainer_combat_ally(R) || !R.retainer_maintenance_safe())
				return FALSE
	return ..()

/datum/action/cooldown/spell/mending/household/can_finish_item_mending(obj/item/I)
	var/mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage/G = owner
	return istype(G) && G.mage_casting == src && G.mage_cast_target == I && !G.mage_cast_cancelled && is_valid_target(I)

// Front-gate duty uses actual assigned jobs and real combat reports. No visitor
// receives a key, a household identity or command permissions.
/mob/living/carbon/human/species/human/northern/household_guard
	var/tmp/datum/weakref/retainer_gate_editor
	var/tmp/retainer_gate_edit_until = 0
	var/tmp/retainer_gate_edit_remove = FALSE
	var/tmp/datum/weakref/retainer_gate_task
	var/tmp/retainer_gate_task_until = 0
	var/tmp/next_retainer_gate_scan = 0

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_gate_record_attack(mob/living/L)
	if(!L || QDELETED(L) || retainer_is_holder(L))
		return
	var/mob/living/carbon/human/species/human/northern/household_guard/G = L
	if(istype(G) && G.retainer_property_id == retainer_property_id)
		return
	var/datum/retainer_combat_group/group = retainer_combat_group(TRUE)
	if(!group)
		return
	var/new_siege = world.time >= group.gate_siege_until
	if(new_siege)
		group.gate_hostiles.Cut()
	group.gate_hostiles[WEAKREF(L)] = TRUE
	group.gate_siege_until = world.time + 5 MINUTES
	if(!new_siege)
		return
	for(var/obj/structure/mineral_door/D as anything in SShousing.registered_property_doors)
		if(!QDELETED(D) && D.property_id == retainer_property_id && D.retainer_is_front_gate())
			D.retainer_gate_after_siege = TRUE
			if(!D.locked && (D.retainer_gate_close_at || D.retainer_door_pending))
				D.retainer_gate_hold = TRUE
			D.retainer_gate_close_at = 0

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_gate_hostile(mob/living/L)
	var/datum/retainer_combat_group/group = retainer_combat_group()
	return L && group && world.time < group.gate_siege_until && (WEAKREF(L) in group.gate_hostiles)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_gate_relief(mob/living/carbon/human/H)
	if(!istype(H) || !H.client || H.stat != CONSCIOUS || !H.alpha)
		return FALSE
	var/datum/retainer_combat_group/group = retainer_combat_group()
	if(!group || world.time >= group.gate_siege_until || retainer_gate_hostile(H))
		return FALSE
	var/datum/job/J = H.mind?.assigned_role
	if(!istype(J))
		return FALSE
	// Knight and its commanders are in the noble list, not garrison_positions.
	// Keep non-military roles, including Slave Master and Dungeoneer, excluded.
	var/static/list/relief_jobs = list("Knight", "Knight Captain", "Marshal", "Man at Arms", "City Guard", "Rookie", "Sergeant", "Veteran", "Squire", "Retainer", "Warden", "Master Warden", "Vanguard", "Watch Captain", "Cataphract", "Janissary", "Janissary Sergeant", "Azeb", "Azeb Agha")
	return J.title in relief_jobs

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_gate_visitor_allowed(mob/living/carbon/human/H, siege)
	if(!istype(H) || !H.client || H.stat != CONSCIOUS || !H.alpha || !isturf(H.loc) || retainer_gate_hostile(H))
		return FALSE
	return retainer_is_holder(H) || retainer_gate_relief(H) || (!siege && retainer_guest_allowed(H))

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_cancel_gate_edit()
	var/mob/living/carbon/human/H = retainer_gate_editor?.resolve()
	if(H)
		UnregisterSignal(H, COMSIG_MOB_POINTED)
	retainer_gate_editor = null
	retainer_gate_edit_until = 0
	retainer_gate_edit_remove = FALSE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_request_gate_edit(mob/living/carbon/human/H, removing)
	if(!retainer_duty_idle() || !retainer_contains(get_turf(H)))
		return
	var/datum/retainer_combat_group/group = retainer_combat_group()
	if(group && world.time < group.gate_siege_until)
		say("The gates cannot be reassigned during an attack.")
		return
	retainer_cancel_patrol_edit()
	retainer_cancel_practice()
	retainer_cancel_gate_edit()
	retainer_gate_editor = WEAKREF(H)
	retainer_gate_edit_until = world.time + 15 SECONDS
	retainer_gate_edit_remove = removing
	RegisterSignal(H, COMSIG_MOB_POINTED, PROC_REF(retainer_gate_pointed))
	addtimer(CALLBACK(src, PROC_REF(retainer_gate_edit_expire), retainer_gate_edit_until), 15 SECONDS)
	say(removing ? "Point to the entrance you want me to forget." : "Point to the estate gate I should keep watch over.")

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_gate_edit_expire(deadline)
	if(deadline == retainer_gate_edit_until)
		retainer_cancel_gate_edit()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_gate_pointed(datum/source, atom/pointed_atom)
	SIGNAL_HANDLER
	if(source == retainer_gate_editor?.resolve())
		INVOKE_ASYNC(src, PROC_REF(retainer_gate_designate), source, pointed_atom)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_gate_designate(mob/living/carbon/human/H, atom/A)
	if(H != retainer_gate_editor?.resolve())
		return
	if(world.time > retainer_gate_edit_until || !retainer_owned_by(H) || !retainer_duty_idle() || !retainer_contains(get_turf(H)))
		retainer_cancel_gate_edit()
		return
	var/datum/retainer_combat_group/group = retainer_combat_group()
	if(group && world.time < group.gate_siege_until)
		retainer_cancel_gate_edit()
		return
	var/obj/structure/mineral_door/D = A
	if(!istype(D) || QDELETED(D) || D.property_id != retainer_property_id || !D.retainer_has_access(src) || !D.keylock || D.lockbroken || D.obj_broken || D.obj_destroyed || !(D in view(6, H)) || !(D in view(6, src)))
		say("That is not a sound estate entrance I can keep.")
		return
	var/datum/experimental_property_record/R = SShousing.get_property_record(retainer_property_id)
	if(!R || !retainer_contains(get_turf(D)) || !(D in SShousing.registered_property_doors))
		return
	var/removing = retainer_gate_edit_remove
	D.retainer_gate_revision = removing ? -1 : R.lock_revision
	D.retainer_reset_gate_state()
	if(!removing && (D.door_opened || !D.locked))
		D.retainer_gate_close_at = world.time + 1 SECONDS
	SShousing.persistent_properties[retainer_property_id] = TRUE
	retainer_cancel_gate_edit()
	say(removing ? "I shall no longer keep this gate." : "This shall be a front gate of our estate.")

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_gate_order(category)
	var/datum/retainer_combat_group/group = retainer_combat_group()
	var/siege = group && world.time < group.gate_siege_until
	if(siege && category != "gate_open")
		say("The estate is still under attack. I must leave the relief passage available.")
		return
	var/found = FALSE
	for(var/obj/structure/mineral_door/D as anything in SShousing.registered_property_doors)
		if(QDELETED(D) || D.property_id != retainer_property_id || !D.retainer_is_front_gate())
			continue
		found = TRUE
		D.retainer_gate_retry_at = 0
		if(category == "gate_open")
			D.retainer_gate_open_order = TRUE
			D.retainer_gate_close_at = 0
		else
			D.retainer_gate_open_order = FALSE
			D.retainer_gate_hold = FALSE
			D.retainer_gate_close_at = world.time + 1
			D.retainer_gate_visitor = null
			D.retainer_gate_visitor_until = 0
	if(!found)
		say("We have no designated front gate.")
	else if(category == "gate_open")
		say("I shall see the gates opened and left unlocked.")
	else
		say("I shall see the gates secured.")

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_gate_request_entry(mob/living/carbon/human/H)
	var/datum/retainer_combat_group/group = retainer_combat_group()
	var/siege = group && world.time < group.gate_siege_until
	if(!retainer_gate_visitor_allowed(H, siege))
		return
	for(var/obj/structure/mineral_door/D as anything in SShousing.registered_property_doors)
		if(QDELETED(D) || D.property_id != retainer_property_id || !D.retainer_gate_usable(src) || D.z != H.z || get_dist(D,H) > 1)
			continue
		D.retainer_gate_visitor = WEAKREF(H)
		D.retainer_gate_visitor_until = world.time + 12 SECONDS
		break

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_release_gate()
	if(retainer_clear_gate_claim())
		retainer_walk_intent()

/// Release a gate claim without starting a movement transition during destruction.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_clear_gate_claim()
	var/had_task = !!retainer_gate_task
	var/obj/structure/mineral_door/D = retainer_gate_task?.resolve()
	if(D && D.retainer_gate_claim?.resolve() == src)
		D.retainer_gate_claim = null
		D.retainer_gate_claim_until = 0
	if(retainer_gate_task)
		clear_path()
		next_retainer_path = 0
	retainer_gate_task = null
	retainer_gate_task_until = 0
	return had_task

// 1 is ordinary passage, 2 is deliberately left unlocked, 3 is secure.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_gate_action(obj/structure/mineral_door/D, siege)
	if(!D.retainer_gate_usable(src))
		return 0
	if(siege)
		D.retainer_gate_after_siege = TRUE
		if(D.retainer_gate_close_at && !D.locked)
			D.retainer_gate_hold = TRUE
		D.retainer_gate_close_at = 0
	else if(D.retainer_gate_after_siege)
		D.retainer_gate_after_siege = FALSE
		D.retainer_gate_open_order = FALSE
		D.retainer_gate_hold = FALSE
		D.retainer_gate_close_at = world.time + 1
	if(D.retainer_gate_open_order)
		return 2
	if(D.retainer_gate_hold)
		if(!D.locked)
			return 0
		D.retainer_gate_hold = FALSE
	if(D.retainer_gate_close_at)
		return !siege && world.time >= D.retainer_gate_close_at ? 3 : 0
	if(D.door_opened && !D.locked)
		return 0
	// A request must be made next to this gate, not shouted from across town.
	var/mob/living/carbon/human/P = D.retainer_gate_visitor?.resolve()
	if(P && world.time < D.retainer_gate_visitor_until && P.z == D.z && get_dist(P,D) <= 1 && retainer_gate_visitor_allowed(P, siege))
		return siege ? 2 : 1
	// Inspect only people immediately beside a nearby entrance. The closed
	// opaque door itself must not prevent a guard from noticing a caller there.
	// The owner's designation also supports gates set back within the estate.
	if(get_dist(src,D) > 12)
		return 0
	for(var/datum/weakref/visitor_ref as anything in D.retainer_gate_seen.Copy())
		var/mob/living/L = visitor_ref.resolve()
		if(!L || L.z != D.z || get_dist(L,D) > 1)
			D.retainer_gate_seen -= visitor_ref
	for(var/mob/living/carbon/human/H in range(1, D))
		if(!(WEAKREF(H) in D.retainer_gate_seen) && retainer_gate_visitor_allowed(H, siege))
			return siege ? 2 : 1
	return 0

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_gate_tick()
	if(!retainer_holder || !retainer_property_id || !retainer_contains(get_turf(src)) || retainer_roundend_turf || IsDeadOrIncap() || !(mobility_flags & MOBILITY_MOVE) || retainer_spar_partner || retainer_practicing || retainer_special_cast || retainer_spell_busy || retainer_rest_until || retainer_gear_busy || handcuffed || is_move_blocked_by_grab() || is_swinging())
		retainer_release_gate()
		return FALSE
	var/datum/retainer_combat_group/group = retainer_combat_group()
	var/siege = group && world.time < group.gate_siege_until
	// Normal guest duty must not interrupt combat. The siege relief task may.
	if(mode == NPC_AI_HUNT && (!siege || (retainer_defending_self && retainer_is_holder(target))))
		retainer_release_gate()
		return FALSE
	var/obj/structure/mineral_door/D = retainer_gate_task?.resolve()
	if(!D && retainer_gate_task)
		retainer_release_gate()
	var/action = 0
	if(D)
		action = retainer_gate_action(D, siege)
		if(!action || D.retainer_gate_claim?.resolve() != src || world.time >= retainer_gate_task_until)
			if(action && D.retainer_gate_claim?.resolve() == src)
				D.retainer_gate_retry_at = world.time + 5 SECONDS
			retainer_release_gate()
			D = null
	if(!D)
		if(world.time < next_retainer_gate_scan)
			return FALSE
		next_retainer_gate_scan = world.time + 2 SECONDS
		var/best = INFINITY
		for(var/obj/structure/mineral_door/candidate as anything in SShousing.registered_property_doors)
			if(QDELETED(candidate) || candidate.property_id != retainer_property_id || !candidate.retainer_is_front_gate())
				continue
			var/wanted = retainer_gate_action(candidate, siege)
			if(!wanted || world.time < candidate.retainer_gate_retry_at)
				continue
			var/mob/living/carbon/human/species/human/northern/household_guard/other = candidate.retainer_gate_claim?.resolve()
			if(other && other != src && world.time < candidate.retainer_gate_claim_until && !other.IsDeadOrIncap() && !other.client)
				continue
			var/distance = get_dist(src,candidate)
			if(distance < best)
				best = distance
				D = candidate
				action = wanted
		if(!D)
			return FALSE
		D.retainer_gate_claim = WEAKREF(src)
		D.retainer_gate_claim_until = world.time + 20 SECONDS
		retainer_gate_task = WEAKREF(D)
		retainer_gate_task_until = D.retainer_gate_claim_until
		retainer_errand = null
		retainer_leave_wall()
		retainer_cancel_aim()
		clear_path()
		next_retainer_path = 0
	if(Adjacent(D))
		face_atom(D)
		var/success = D.retainer_gate_operate(src, action != 3, action == 2)
		if(!success)
			D.retainer_gate_retry_at = world.time + 2 SECONDS
		retainer_release_gate()
		return TRUE
	if(length(myPath))
		for(var/turf/T as anything in myPath)
			if(!retainer_contains(T))
				clear_path()
				break
		if(length(myPath))
			steps_moved_this_turn += move_along_path()
			return TRUE
	if(world.time < next_retainer_path)
		return TRUE
	// Try interior tiles beside the gate, never path to the outsider.
	var/list/approaches = list()
	for(var/turf/T in range(1, D))
		if(T != get_turf(D) && retainer_contains(T) && SShousing.retainer_spawnable(T, retainer_property_id))
			approaches += T
	while(length(approaches))
		var/turf/nearest
		var/distance = INFINITY
		for(var/turf/T as anything in approaches)
			if(get_dist(src,T) < distance)
				nearest = T
				distance = get_dist(src,T)
		approaches -= nearest
		next_retainer_path = 0
		if(retainer_walk_to_duty(nearest))
			for(var/turf/T as anything in myPath)
				if(!retainer_contains(T))
					clear_path()
					break
			if(length(myPath))
				steps_moved_this_turn += move_along_path()
			return TRUE
	D.retainer_gate_retry_at = world.time + 5 SECONDS
	retainer_release_gate()
	return FALSE


// A guard removes a defeated player as a duty, not as a finishing attack.
// Only a recently fought target is eligible; sleep, sparring and household
// members do not start an ejection.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_eject_eligible(mob/living/carbon/human/H)
	if(!istype(H) || QDELETED(H) || H.stat == DEAD || !H.InCritical() || !isturf(H.loc) || H.buckled || !H.alpha || H.retainer_spar_guard || !retainer_property_id || !retainer_holder)
		return FALSE
	var/account = H.client?.ckey
	if(!account && H.mind?.key)
		account = ckey(H.mind.key)
	return account && !retainer_account_is_household(account) && retainer_contains(get_turf(H))

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_begin_ejection(mob/living/carbon/human/H)
	if(retainer_eject_target || retainer_spar_partner || retainer_roundend_turf || IsDeadOrIncap() || !retainer_contains(get_turf(src)) || !retainer_eject_eligible(H))
		return
	if(H.pulledby && H.pulledby != src)
		return
	var/mob/living/carbon/human/species/human/northern/household_guard/G = H.retainer_ejection_claim?.resolve()
	if(G && G != src && G.retainer_eject_target?.resolve() == H && world.time < G.retainer_eject_until)
		return
	H.retainer_ejection_claim = WEAKREF(src)
	retainer_eject_target = WEAKREF(H)
	retainer_eject_until = world.time + 45 SECONDS
	retainer_eject_failed_edges = list()
	next_retainer_eject_step = 0
	retainer_eject_stalls = 0
	retainer_release_gate()
	retainer_errand = null

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_end_ejection()
	if(!retainer_eject_target)
		return
	var/mob/living/carbon/human/H = retainer_eject_target.resolve()
	if(H?.retainer_ejection_claim?.resolve() == src)
		H.retainer_ejection_claim = null
	if(H && pulling == H)
		stop_pulling()
	retainer_eject_target = null
	retainer_eject_hit = null
	retainer_eject_until = 0
	retainer_eject_edge = null
	retainer_eject_outside = null
	retainer_eject_step_out = null
	retainer_eject_failed_edges = null
	clear_path()

// A boundary tile may be an estate door. All other obstacles, unsafe
// flooring, and every neighbouring registered estate remain off limits.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_eject_tile(turf/T, allow_door = FALSE)
	if(!T || !istype(T, /turf/open/floor) || T.density || !T.can_traverse_safely(src))
		return FALSE
	for(var/atom/movable/A in T)
		if(A == src || !A.density)
			continue
		var/obj/structure/mineral_door/D = A
		if(allow_door && istype(D) && D.retainer_has_access(src))
			continue
		return FALSE
	return TRUE

// Find a walkable boundary with two exterior squares, so the second
// ordinary step pulls the prisoner fully past the estate's boundary.
/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_eject_find_exit()
	var/best = INFINITY
	for(var/turf/T as anything in SShousing.get_property_turfs(retainer_property_id))
		if((T in retainer_eject_failed_edges) || !retainer_contains(T) || !retainer_eject_tile(T, TRUE))
			continue
		for(var/direction in GLOB.cardinals)
			var/turf/outside = get_step(T, direction)
			if(!outside || SShousing.get_property_id_at_turf(outside) || !retainer_eject_tile(outside))
				continue
			for(var/next_direction in GLOB.cardinals)
				var/turf/further = get_step(outside, next_direction)
				if(!further || SShousing.get_property_id_at_turf(further) || !retainer_eject_tile(further))
					continue
				var/distance = get_dist(src, T)
				for(var/obj/structure/mineral_door/D in T)
					if(D.retainer_is_front_gate() && D.retainer_has_access(src))
						distance -= 4
						break
				if(distance < best)
					best = distance
					retainer_eject_edge = T
					retainer_eject_outside = outside
					retainer_eject_step_out = further
	return !!retainer_eject_edge

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_eject_repick()
	if(retainer_eject_edge)
		retainer_eject_failed_edges |= retainer_eject_edge
	if(retainer_contains(get_turf(src)))
		retainer_eject_return = null
		retainer_eject_return_outside = null
	retainer_eject_edge = null
	retainer_eject_outside = null
	retainer_eject_step_out = null
	retainer_eject_stalls = 0
	clear_path()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_ejection_tick()
	if(!retainer_eject_target)
		return retainer_ejection_return_tick()
	var/mob/living/carbon/human/H = retainer_eject_target.resolve()
	if(H && !QDELETED(H) && isturf(H.loc) && !SShousing.get_property_id_at_turf(get_turf(H)) && H.z == z)
		if(retainer_eject_return && (pulling == H || H.pulledby == src))
			visible_message(span_notice("[src] throws [H] out of the estate!"))
		retainer_end_ejection()
		return retainer_ejection_return_tick()
	if(mode != NPC_AI_IDLE || !retainer_eject_eligible(H) || H.retainer_ejection_claim?.resolve() != src || (H.pulledby && H.pulledby != src) || world.time >= retainer_eject_until || IsDeadOrIncap() || !(mobility_flags & MOBILITY_MOVE) || retainer_roundend_turf || pulledby || buckled || handcuffed)
		retainer_end_ejection()
		return FALSE
	if(!(mobility_flags & MOBILITY_STAND))
		retainer_end_ejection()
		return FALSE
	if(is_swinging() || IsStandingStill())
		return TRUE
	if(world.time < next_retainer_eject_step)
		return TRUE
	next_retainer_eject_step = world.time + max(0.5 SECONDS, cached_multiplicative_slowdown)
	retainer_walk_intent()
	if(pulling != H)
		if(!retainer_contains(get_turf(src)) || pulling)
			retainer_end_ejection()
			return FALSE
		if(!Adjacent(H) && get_turf(src) != get_turf(H))
			if(length(myPath) && pathfinding_target == H)
				steps_moved_this_turn = 0
				move_along_path()
			else
				clear_path()
				start_pathing_to(H)
			return TRUE
		clear_path()
		retainer_holster_weapons()
		if(get_item_for_held_index(1) && get_item_for_held_index(2))
			retainer_end_ejection()
			return FALSE
		face_atom(H)
		zone_selected = BODY_ZONE_CHEST
		start_pulling(H, GRAB_PASSIVE)
		if(pulling == H && H.pulledby == src)
			visible_message(span_notice("[src] begins dragging [H] towards the estate's exit."))
		return TRUE
	if(!retainer_eject_edge && !retainer_eject_find_exit())
		retainer_end_ejection()
		return FALSE
	var/turf/current = get_turf(src)
	var/turf/destination = retainer_eject_edge
	if(current == retainer_eject_edge)
		// Use the existing chase return leash to get back inside afterwards.
		retainer_chase_anchor = current
		retainer_eject_return = current
		retainer_eject_return_outside = retainer_eject_outside
		retainer_eject_return_until = world.time + 30 SECONDS
		destination = retainer_eject_outside
	else if(current == retainer_eject_outside)
		destination = retainer_eject_step_out
	else if(!retainer_contains(current))
		retainer_end_ejection()
		return FALSE
	if(Adjacent(destination))
		clear_path()
		step_towards(src, destination)
		if(get_turf(src) == current)
			retainer_eject_stalls++
		else
			retainer_eject_stalls = 0
	else if(length(myPath) && pathfinding_target == destination)
		steps_moved_this_turn = 0
		if(move_along_path())
			retainer_eject_stalls = 0
		else
			retainer_eject_stalls++
	else
		clear_path()
		if(!start_pathing_to(destination))
			retainer_eject_stalls++
	if(retainer_eject_stalls >= 4)
		if(retainer_contains(get_turf(src)))
			retainer_eject_repick()
		else
			retainer_end_ejection()
	return TRUE

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_ejection_return_tick()
	if(!retainer_eject_return)
		return FALSE
	if(retainer_contains(get_turf(src)) || world.time >= retainer_eject_return_until || !retainer_contains(retainer_eject_return))
		retainer_eject_return = null
		retainer_eject_return_outside = null
		return FALSE
	if(mode != NPC_AI_IDLE || IsDeadOrIncap() || !(mobility_flags & MOBILITY_MOVE) || !(mobility_flags & MOBILITY_STAND) || IsStandingStill() || is_swinging())
		return FALSE
	if(world.time < next_retainer_eject_step)
		return TRUE
	next_retainer_eject_step = world.time + max(0.5 SECONDS, cached_multiplicative_slowdown)
	var/turf/destination = get_turf(src) == retainer_eject_return_outside ? retainer_eject_return : retainer_eject_return_outside
	if(!destination || !Adjacent(destination) || (!retainer_contains(destination) && SShousing.get_property_id_at_turf(destination)))
		retainer_eject_return = null
		retainer_eject_return_outside = null
		return FALSE
	retainer_walk_intent()
	step_towards(src, destination)
	return TRUE

#include "housing_retainer_equipment.dm"
