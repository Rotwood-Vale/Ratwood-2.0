/mob/living/carbon/human/species/human/northern/frost_challenger
	var/voice_channel = 0
	var/next_taunt_audio = 0
	var/pending_taunt_audio = FALSE
	var/list/taunt_audio_tokens = list()
	var/list/taunt_audio_events = list()
	var/taunt_audio_plays = 0
	var/mockery_serial = 0
	var/next_combat_taunt = 0
	var/next_voluntary_taunt = 0
	var/next_mockery = 0


/mob/living/carbon/human/species/human/northern/frost_challenger/proc/challenger_taunt_event(kind, token, category = "combat")
	if(taunt_audio_tokens[kind] == token)
		return FALSE
	taunt_audio_tokens[kind] = token
	taunt_audio_events[kind]++
	if(!voice_enabled)
		return TRUE
	if(world.time < next_taunt_audio || category != "combat" && world.time < voice_busy_until)
		return FALSE
	if(category == "combat")
		if(world.time < next_combat_taunt)
			return FALSE
		next_combat_taunt = world.time + challenger_ai.profile.combat_taunt_cooldown
	else if(category == "voluntary")
		if(world.time < next_voluntary_taunt)
			return FALSE
		next_voluntary_taunt = world.time + challenger_ai.profile.voluntary_taunt_cooldown
	else if(category != "routine" || !challenger_ai.taunt_step || challenger_ai.taunt_routine != "mockery")
		return FALSE
	emit_challenger_taunt()
	return TRUE

/mob/living/carbon/human/species/human/northern/frost_challenger/proc/emit_challenger_taunt()
	if(!voice_channel)
		voice_channel = SSsounds.reserve_sound_channel_for_datum(src)
	next_taunt_audio = world.time + 27
	voice_busy_until = next_taunt_audio
	pending_taunt_audio = FALSE
	taunt_audio_plays++
	playsound(src, 'modular/ratworld/frost_challenger/audio/taunt.ogg', 70, FALSE, channel = voice_channel)

/mob/living/carbon/human/species/human/northern/frost_challenger/proc/flush_challenger_taunt()
	if(pending_land_audio && voice_enabled && stat != DEAD && world.time >= voice_busy_until)
		pending_land_audio = FALSE
		play_voice_clip('modular/ratworld/frost_challenger/audio/land.ogg')

/mob/living/carbon/human/species/human/northern/frost_challenger/proc/cancel_challenger_audio()
	pending_taunt_audio = FALSE
	pending_land_audio = FALSE
	if(voice_channel)
		for(var/mob/M in get_hearers_in_view(7, src))
			M.stop_sound_channel(voice_channel)


/mob/living/carbon/human/species/human/northern/frost_challenger/emote(act, m_type = null, message = null, intentional = FALSE, forced = FALSE, targetted = FALSE, custom_me = FALSE, anthro_noise = FALSE, travel = null, erp = FALSE)
	var/native_act = lowertext(act)
	if(native_act == "laugh" || native_act == "laughs")
		act = "challengerlaugh"
	else if(native_act in list("pain", "paincrit", "painscream", "painmoan", "agony", "firescream", "embed", "groin", "jump", "leap", "death"))
		act = "challenger[native_act]"
	if(native_act == "fatigue" && challenger_ai)
		challenger_ai.fatigue_emotes++
	return ..(act, m_type, message, intentional, forced, targetted, custom_me, anthro_noise, travel, erp)

/datum/emote/living/laugh/frost_challenger
	key = "challengerlaugh"
	key_third_person = "challengerlaughs"
	mob_type_allowed_typecache = /mob/living/carbon/human/species/human/northern/frost_challenger

/datum/emote/living/laugh/frost_challenger/get_sound(mob/living/user)
	return null

/datum/emote/living/laugh/frost_challenger/run_emote(mob/living/user, params, type_override, intentional)
	. = ..()
	if(.)
		var/mob/living/carbon/human/species/human/northern/frost_challenger/H = user
		var/in_routine = H.challenger_ai?.taunt_routine == "mockery" && H.challenger_ai.taunt_step
		H.challenger_taunt_event("mockery", in_routine ? H.challenger_ai.taunt_serial : ++H.mockery_serial, in_routine ? "routine" : "voluntary")

/mob/living/carbon/human/species/human/northern/frost_challenger/stamina_add(added as num, emote_override, force_emote = TRUE)
	var/before = stamina
	. = ..()
	if(!challenger_ai)
		return
	var/delta = stamina - before
	if(delta > 0)
		challenger_ai.fatigue_spent[challenger_ai.resource_action] += delta
	else if(delta < 0)
		challenger_ai.fatigue_recovered -= delta
	challenger_ai.fatigue_peak = max(challenger_ai.fatigue_peak, stamina / max(1, max_stamina))
	if(before < max_stamina && stamina >= max_stamina)
		challenger_ai.exhaustion_count++
		challenger_ai.own_exhausted = TRUE
		challenger_ai.combat_event("own exhaustion", -12, ++challenger_ai.tactical_serial)

/datum/frost_challenger_ai/proc/restore_weapon()
	var/obj/item/W = taunt_weapon?.resolve()
	taunt_weapon = null
	if(!W || QDELETED(owner) || owner.stat == DEAD || W.loc != owner || !(W in owner.held_items))
		return
	if(owner.get_active_held_item() != W)
		owner.swap_hand()
	if(!W.wielded && !owner.get_inactive_held_item())
		W.wield(owner, FALSE)
	owner.update_a_intents()
	owner.update_inv_hands()

/datum/frost_challenger_ai/proc/cancel_mockery()
	taunt_step = 0
	taunt_routine = "none"
	restore_weapon()

/datum/frost_challenger_ai/proc/begin_mockery(forced = FALSE, routine = "mockery")
	if(!group_safe(2 SECONDS))
		return FALSE
	if(!foe || owner.IsDeadOrIncap() || owner.is_swinging() || active_special || active_sustain || !forced && (routine == "mockery" && !capabilities["taunt"]))
		return FALSE
	if(routine == "mockery" && (world.time < owner.next_mockery || world.time < owner.next_voluntary_taunt || world.time < owner.next_taunt_audio || world.time < owner.voice_busy_until))
		return FALSE
	var/obj/item/W = owner.get_active_held_item()
	if(!istype(W, /obj/item/rogueweapon))
		return FALSE
	cancel_mockery()
	taunt_weapon = WEAKREF(W)
	taunt_routine = routine
	taunt_step = 1
	taunt_at = world.time
	taunt_serial++
	current_action = routine == "fidget" ? "fidget" : "taunt"
	pending_action = null
	owner.stop_attack()
	owner.clear_path()
	if(routine == "mockery")
		owner.next_mockery = world.time + profile.mockery_cooldown
		owner.next_voluntary_taunt = world.time + profile.voluntary_taunt_cooldown
		next_taunt = owner.next_mockery
	next_fidget = world.time + 10 SECONDS
	return TRUE

/datum/frost_challenger_ai/proc/advance_mockery()
	if(!group_safe(2 SECONDS))
		cancel_mockery()
		return
	if(!foe || owner.IsDeadOrIncap() || owner.is_swinging() || get_dist(owner, foe) <= observation.opponent_reach || foe.is_swinging() || taunt_routine == "mockery" && !capabilities["taunt"] || taunt_routine == "fidget" && !capabilities["fidgeting"])
		cancel_mockery()
		return
	if(world.time < taunt_at)
		return
	var/obj/item/W = taunt_weapon?.resolve()
	if(!W || W.loc != owner)
		cancel_mockery()
		return
	if(taunt_routine == "fidget")
		if(owner.get_active_held_item() != W)
			owner.swap_hand()
		W.attack_self(owner)
		duel_step("neutral")
		if(taunt_step >= 6)
			cancel_mockery()
		else
			taunt_step++
			taunt_at = world.time + 3
		return
	switch(taunt_step)
		if(1)
			owner.face_atom(foe)
			owner.linepoint(foe)
		if(2)
			owner.emote("laugh", forced = TRUE)
		if(3)
			if(W.wielded || W.altgripped)
				W.ungrip(owner)
			owner.swap_hand()
			if(!owner.get_active_held_item())
				owner.rog_intent_change(4)
				if(istype(owner.a_intent, /datum/intent/unarmed/punch))
					owner.a_intent.rmb_ranged(foe, owner)
		if(4)
			var/obj/item/held = taunt_weapon?.resolve()
			if(owner.get_active_held_item() != held)
				owner.swap_hand()
			held.wield(owner, FALSE)
			duel_step("neutral")
		if(5, 6, 7, 8)
			owner.setDir(turn(owner.dir, 90))
		if(9, 10, 11, 12)
			W.attack_self(owner)
			duel_step("neutral")
	if(taunt_step >= 12)
		cancel_mockery()
	else
		taunt_step++
		taunt_at = world.time + 3
