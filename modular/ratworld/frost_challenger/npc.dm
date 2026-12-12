/mob/living/carbon/human/species/human/northern/frost_challenger
	name = "Frost Challenger - Regular"
	real_name = "Frost Challenger"
	desc = "An Everfrost-armored duelist of the Frozen Nexus."
	gender = MALE
	aggressive = TRUE
	wander = FALSE
	mode = NPC_AI_IDLE
	faction = list("frost_challenger")
	possible_rmb_intents = list(/datum/rmb_intent/feint, /datum/rmb_intent/aimed, /datum/rmb_intent/strong, /datum/rmb_intent/riposte, /datum/rmb_intent/weak)
	var/profile_type = /datum/frost_challenger_profile
	var/datum/frost_challenger_ai/challenger_ai
	var/challenger_equipped = FALSE
	var/next_voice = 0
	var/voice_enabled = TRUE
	var/damage_event = 0

/mob/living/carbon/human/species/human/northern/frost_challenger/noob
	name = "Frost Challenger - Noob"
	profile_type = /datum/frost_challenger_profile/noob

/mob/living/carbon/human/species/human/northern/frost_challenger/cheater
	name = "Frost Challenger - Cheater"
	profile_type = /datum/frost_challenger_profile/cheater

/mob/living/carbon/human/species/human/northern/frost_challenger/Initialize(mapload, datum/frost_challenger_setup/setup)
	if(setup)
		profile_type = setup.profile_type
	. = ..()
	if(setup && !setup.valid(get_turf(src)))
		return INITIALIZE_HINT_QDEL
	after_creation()
	challenger_ai = new(src, profile_type)
	if(!challenger_ai.apply_setup(setup))
		return INITIALIZE_HINT_QDEL
	if(setup)
		name = "Frost Challenger - [challenger_ai.profile.name]"
	handle_ai()

/mob/living/carbon/human/species/human/northern/frost_challenger/after_creation()
	if(challenger_equipped)
		return
	challenger_equipped = TRUE
	..()
	ADD_TRAIT(src, TRAIT_HEAVYARMOR, INNATE_TRAIT)
	equipOutfit(/datum/outfit/frost_challenger)
	def_intent_change(INTENT_PARRY)
	rog_intent_change(1)
	var/obj/item/rogueweapon/W = get_active_held_item()
	if(!W && get_inactive_held_item())
		swap_hand()
		W = get_active_held_item()
	if(W)
		QDEL_NULL(W.special)
		W.special = new /datum/special_intent/side_sweep/frost_challenger
		W.wield(src)


/mob/living/carbon/human/species/human/northern/frost_challenger/swap_hand(held_index)
	set waitfor = FALSE
	return ..()

/mob/living/carbon/human/species/human/northern/frost_challenger/equipOutfit(outfit, visualsOnly = FALSE)
	set waitfor = FALSE
	return ..()

/mob/living/carbon/human/species/human/northern/frost_challenger/toggle_rogmove_intent(intent, silent = FALSE)
	set waitfor = FALSE
	return ..()

/mob/living/carbon/human/species/human/northern/frost_challenger/handle_ai()
	if(challenger_ai?.configuration_ready && !challenger_ai.paused && stat != DEAD && (!client || ai_when_client))
		SSfrostchallenger.processing |= challenger_ai

/mob/living/carbon/human/species/human/northern/frost_challenger/process_ai()
	challenger_ai?.tick()
	return stat == DEAD

/mob/living/carbon/human/species/human/northern/frost_challenger/retaliate(mob/living/L)
	if(challenger_ai && !challenger_ai.paused && challenger_ai.can_engage(L) && should_target(L))
		challenger_ai?.track_hostile(L)
		if(!challenger_ai?.foe)
			challenger_ai?.set_target(L)

/mob/living/carbon/human/species/human/northern/frost_challenger/back_to_idle()
	challenger_ai?.reset_combat()
	return ..()

/mob/living/carbon/human/species/human/northern/frost_challenger/Destroy()
	QDEL_NULL(challenger_ai)
	return ..()

/mob/living/carbon/human/species/human/northern/frost_challenger/death(gibbed, nocutscene)
	. = ..()
	if(.)
		challenger_ai?.reset_combat()
		if(challenger_ai)
			SSfrostchallenger.processing -= challenger_ai
			SSfrostchallenger.currentrun -= challenger_ai
		challenger_voice('modular/ratworld/frost_challenger/audio/death.ogg', TRUE)

/mob/living/carbon/human/species/human/northern/frost_challenger/apply_damage(damage = 0, damagetype = BRUTE, def_zone = null, blocked = FALSE, forced = FALSE, spread_damage = FALSE)
	var/before = getBruteLoss() + getFireLoss() + getToxLoss() + getOxyLoss() + getCloneLoss()
	. = ..()
	if(getBruteLoss() + getFireLoss() + getToxLoss() + getOxyLoss() + getCloneLoss() > before)
		damage_event++
		challenger_ai?.combat_event("received damage", -5, damage_event, lastattacker_weakref?.resolve())
		if(challenger_ai)
			challenger_ai.note_incoming_damage(lastattacker_weakref?.resolve(), getBruteLoss() + getFireLoss() + getToxLoss() + getOxyLoss() + getCloneLoss() - before)
			challenger_ai.cancel_mockery()
			challenger_ai.last_incoming_pressure = world.time
			challenger_ai.cancel_sustain("damage")

/mob/living/carbon/human/species/human/northern/frost_challenger/attempt_parry(datum/intent/intenty, mob/living/attacker)
	var/previous = challenger_ai?.resource_action
	if(challenger_ai)
		challenger_ai.resource_action = "parry"
	. = ..()
	if(challenger_ai)
		challenger_ai.resource_action = previous
	if(. && challenger_ai && challenger_ai.threat_for(attacker))
		challenger_ai.combat_event("parry", 3, ++challenger_ai.defended_attacks, attacker)
		challenger_ai.group_defense_success(attacker)

/mob/living/carbon/human/species/human/northern/frost_challenger/process_clash(mob/user, obj/item/IM, obj/item/IU, is_bite = FALSE)
	set waitfor = FALSE
	var/had_guard = has_status_effect(/datum/status_effect/buff/clash)
	var/fatigue_before = stamina
	var/epoch = challenger_ai?.generation
	. = ..()
	if(QDELETED(src) || !challenger_ai || challenger_ai.paused || challenger_ai.generation != epoch)
		return
	if(challenger_ai)
		challenger_ai.defense_fatigue_relief += max(0, fatigue_before - stamina)
	if(had_guard && !has_status_effect(/datum/status_effect/buff/clash) && challenger_ai && challenger_ai.threat_for(user))
		challenger_ai.combat_event("perfect defend", 5, ++challenger_ai.defended_attacks, user)
		challenger_ai.group_defense_success(user)
		challenger_taunt_event("perfect defend", challenger_ai.defended_attacks)

/mob/living/carbon/human/species/human/northern/frost_challenger/attempt_dodge(datum/intent/attack_intent, mob/living/user)
	. = ..()
	if(. && challenger_ai && challenger_ai.threat_for(user) && attack_intent?.dodgeable_intent)
		challenger_ai.combat_event("dodged special", 4, ++challenger_ai.defended_attacks, user)

/mob/living/carbon/human/species/human/northern/frost_challenger/proc/challenger_voice(clip, priority = FALSE)
	return play_voice_clip(clip, priority)


/datum/outfit/frost_challenger
	name = "Frost Challenger"
	head = /obj/item/clothing/head/roguetown/helmet/heavy/everfrost
	armor = /obj/item/clothing/suit/roguetown/armor/plate/full/everfrost
	pants = /obj/item/clothing/under/roguetown/platelegs/everfrost
	gloves = /obj/item/clothing/gloves/roguetown/plate/everfrost
	shoes = /obj/item/clothing/shoes/roguetown/boots/armor/everfrost
	neck = /obj/item/clothing/neck/roguetown/bevor/everfrost
	wrists = /obj/item/clothing/wrists/roguetown/bracers/everfrost
	r_hand = /obj/item/rogueweapon/sword/long/everfrost
	belt = /obj/item/storage/belt/rogue/leather
	beltr = /obj/item/storage/belt/rogue/pouch/frost_challenger

/datum/outfit/frost_challenger/pre_equip(mob/living/carbon/human/H)
	..()
	H.STASTR = 14
	H.STACON = 14
	H.STAWIL = 14
	H.STASPD = 11
	H.STAPER = 12
	H.STAINT = 12
	H.STALUC = 10
	H.adjust_skillrank_up_to(/datum/skill/combat/swords, 4, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/unarmed, 3, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/wrestling, 3, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/shields, 3, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/misc/athletics, 4, TRUE)


/datum/special_intent/side_sweep/frost_challenger
	var/cast_generation
	var/cast_serial
	var/list/warnings = list()
	var/cast_timer
	var/datum/weakref/cast_weapon
	var/datum/weakref/cast_target
	var/cast_wielded
	var/cast_altgripped

/datum/special_intent/side_sweep/frost_challenger/proc/cancel_cast()
	cancelled = TRUE
	if(cast_timer)
		deltimer(cast_timer)
		cast_timer = null
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = howner
	if(istype(H) && H.challenger_ai?.active_special == src)
		H.challenger_ai.active_special = null
	QDEL_LIST(warnings)
	warnings = list()
	iparent = null
	howner = null
	cast_weapon = null
	cast_target = null

/datum/special_intent/side_sweep/frost_challenger/Destroy()
	cancel_cast()
	return ..()


/datum/special_intent/side_sweep/frost_challenger/_draw(list/turfs, newdelay)
	if(isnull(cast_generation))
		return ..()
	for(var/turf/T in turfs)
		var/obj/effect/temp_visual/special_intent/fx = new(T, delay)
		fx.icon = _icon
		fx.icon_state = pre_icon_state
		warnings += fx

/datum/special_intent/side_sweep/frost_challenger/deploy(mob/living/user, atom/parent, atom/target)
	cancel_cast()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = user
	cast_generation = null
	if(istype(H) && H.challenger_ai)
		var/obj/item/rogueweapon/W = parent
		if(!H.challenger_ai.weapon_special_ready(W) || W.special != src)
			return FALSE
		cast_weapon = WEAKREF(W)
		cast_target = WEAKREF(target)
		cast_wielded = W.wielded
		cast_altgripped = W.altgripped
		cast_generation = H.challenger_ai.generation
		cast_serial = H.challenger_ai.attack_serial
		H.challenger_ai.active_special = src
	return ..()


/datum/special_intent/side_sweep/frost_challenger/_delay(list/turfs, newdelay)
	if(isnull(cast_generation))
		return ..()
	if(!cancelled)
		cast_timer = addtimer(CALLBACK(src, PROC_REF(post_delay), turfs), delay, TIMER_STOPPABLE)

/datum/special_intent/side_sweep/frost_challenger/post_delay(list/turfs)
	if(isnull(cast_generation))
		return ..()
	cast_timer = null
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = howner
	var/mob/living/committed = cast_target?.resolve()
	if(!valid_weapon_cast(H) || H.challenger_ai.paused || H.challenger_ai.generation != cast_generation || !committed || committed.stat == DEAD || !H.challenger_ai.threat_for(committed))
		cancelled = TRUE
	. = ..()
	QDEL_LIST(warnings)
	warnings = list()
	if(!QDELETED(H) && H.challenger_ai?.active_special == src)
		H.challenger_ai.active_special = null
	iparent = null
	howner = null
	cast_weapon = null
	cast_target = null

/datum/special_intent/side_sweep/frost_challenger/apply_hit(turf/T)
	if(isnull(cast_generation))
		return ..()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = howner
	if(!valid_weapon_cast(H) || H.challenger_ai.generation != cast_generation || !H.challenger_ai.foe)
		return
	var/list/before = list()
	var/list/critical_before = list()
	for(var/mob/living/M in T)
		if(H.challenger_ai.threat_for(M))
			before[M] = H.challenger_ai.damage_total(M)
			critical_before[M] = H.challenger_ai.critical_wounds(M)
	. = ..()
	for(var/mob/living/M as anything in before)
		if(!QDELETED(M) && H.challenger_ai.damage_total(M) > before[M])
			if(H.challenger_ai.combat_event("successful attack", 4, "[cast_serial]-[REF(M)]", M))
				H.challenger_ai.threat_for(M)?.history?.own_attack(t_zone, TRUE)
			if(H.challenger_ai.critical_wounds(M) > critical_before[M])
				H.challenger_ai.combat_event("critical wound", 8, "[cast_serial]-[REF(M)]")

/datum/special_intent/side_sweep/frost_challenger/proc/valid_weapon_cast(mob/living/carbon/human/species/human/northern/frost_challenger/H)
	var/obj/item/rogueweapon/W = cast_weapon?.resolve()
	return !QDELETED(H) && H.stat == CONSCIOUS && H.challenger_ai && W && iparent == W && W.loc == H && (W in H.held_items) && H.get_active_held_item() == W && W.special == src && (!cast_wielded || W.wielded) && (!cast_altgripped || W.altgripped) && (!requires_wielding || W.wielded)
