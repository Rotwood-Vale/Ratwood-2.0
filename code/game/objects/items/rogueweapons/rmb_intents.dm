/datum/rmb_intent
	var/name = "intent"
	var/desc = ""
	var/icon_state = ""
	/// Whether the rclick will try to get turfs as target.
	var/prioritize_turfs = FALSE
	/// Whether this intent requires user to be adjacent to their target or not
	var/adjacency = TRUE
	/// Determines whether this intent can be used during click cd
	var/bypasses_click_cd = FALSE

/mob/living/carbon/human/on_cmode()
	drop_hiked_hem()
	if(!cmode)	//We just toggled it off.
		addtimer(CALLBACK(src, PROC_REF(purge_bait)), 30 SECONDS, TIMER_UNIQUE | TIMER_OVERRIDE)
		addtimer(CALLBACK(src, PROC_REF(reset_dodgetime), 20 SECONDS, TIMER_UNIQUE | TIMER_OVERRIDE))
	if(!HAS_TRAIT(src, TRAIT_GUARD_RAISED))
		filtered_balloon_alert(TRAIT_COMBAT_AWARE, (cmode ? ("<i><font color = '#831414'>Tense</font></i>") : ("<i><font color = '#c7c6c6'>Relaxed</font></i>")), y_offset = 32)

/datum/rmb_intent/proc/special_attack(mob/living/user, atom/target)
	return

/datum/rmb_intent/aimed
	name = "aimed"
	desc = "Your attacks are more precise but have a longer recovery time. Higher critrate with precise attacks.\n(RMB WHILE COMBAT MODE IS ACTIVE) Bait out your targeted limb to the enemy. If it matches where they're aiming, they will be thrown off balance."
	icon_state = "rmbaimed"

/datum/rmb_intent/aimed/special_attack(mob/living/user, atom/target)
	if(!user)
		return
	if(user.incapacitated())
		return
	if(!ishuman(user))
		return
	if(!ishuman(target))
		return
	if(user == target)
		return
	if(HAS_TRAIT(user, TRAIT_PACIFISM))
		to_chat(user, span_warning(pick("I will not lure another into violence.", "I refuse to tempt them into striking.", "I have no desire to coax another into violence.")))
		return

	var/mob/living/carbon/human/HT = target
	var/mob/living/carbon/human/HU = user
	var/target_zone = HT.zone_selected
	var/user_zone = HU.zone_selected
	var/guaranteed_fail = FALSE
	var/special_msg = span_danger("It didn't work! [HT.p_their(TRUE)] footing returned!")

	if(user.has_status_effect(/datum/status_effect/debuff/baitcd))
		return	//We don't do anything if either of us is affected by bait statuses
	if(user_zone == BODY_ZONE_CHEST)
		HU.balloon_alert(HU, "<font color = '#ffffff'>Can't bait their chest!</font>") //Don't waste our cooldown
		return

	HU.visible_message(span_danger("[HU] baits an attack from [HT]!"))
	HU.apply_status_effect(/datum/status_effect/debuff/baitcd)

	if(check_zone(target_zone) != check_zone(user_zone) || ((target_zone == BODY_ZONE_CHEST)))
		guaranteed_fail = TRUE

	if(HT.has_status_effect(/datum/status_effect/debuff/baited))
		special_msg = span_warning("Too soon! They were expecting it!")
		guaranteed_fail = TRUE

	if(guaranteed_fail)
		to_chat(HU, special_msg)
		to_chat(HT, span_notice("I fooled [HU.p_them()]! I've regained my footing!"))
		HU.emote("groan", forced = TRUE)
		HU.stamina_add(HU.max_stamina * 0.2)
		HT.bait_stacks = 0
		HT.apply_status_effect(/datum/status_effect/debuff/baited)
		SEND_SIGNAL(HT, COMSIG_MOB_LIMB_BAIT_RESULT, HU, user_zone, FALSE)
		return

	var/fatiguemod	//The heavier the target's armor, the more fatigue (green bar) we drain.
	var/targetac = HT.highest_ac_worn()
	switch(targetac)
		if(ARMOR_CLASS_NONE)
			fatiguemod = 5
		if(ARMOR_CLASS_LIGHT, ARMOR_CLASS_MEDIUM)
			fatiguemod = 4
		if(ARMOR_CLASS_HEAVY)
			fatiguemod = 3

	HT.interrupt_spell_channel()

	HT.apply_status_effect(/datum/status_effect/debuff/baited)
	HT.apply_status_effect(/datum/status_effect/debuff/exposed)
	HT.apply_status_effect(/datum/status_effect/debuff/clickcd, 5 SECONDS)
	if(HT.d_intent == INTENT_DODGE)
		HT.changeNext_def(clamp(HT.dodgetime + 5, 0, CLICK_CD_DODGE))
		HT.changeMaxDodge(-5)
	if(HU.d_intent == INTENT_DODGE)
		HU.changeNext_def(clamp(HU.dodgetime - 5, 0, CLICK_CD_DODGE))
		HU.changeMaxDodge(5)
	HT.bait_stacks++

	if(HT.has_status_effect(/datum/status_effect/buff/clash/limbguard))
		HT.bad_guard()

	if(HT.bait_stacks <= 1)
		HT.Immobilize(0.5 SECONDS)
		HT.stamina_add(HT.max_stamina / fatiguemod)
		HT.Slowdown(3)
		HT.emote("huh", forced = TRUE)
		HU.changeNext_move(0.1 SECONDS, override = TRUE)
		to_chat(HU, span_notice("[HT.p_they(TRUE)] fell for my bait <b>perfectly</b>! One more!"))
		to_chat(HT, span_danger("I fall for [HU.p_their()]'s bait <b>perfectly</b>! I'm losing my footing! <b>I can't let this happen again!</b>"))

	if(HU.has_duelist_ring() && HT.has_duelist_ring() || HT.bait_stacks >= 2)	//We're explicitly (hopefully non-lethally) dueling. Flavor.
		HT.emote("gasp", forced = TRUE)
		HT.OffBalance(4 SECONDS)
		HT.Immobilize(4 SECONDS)
		to_chat(HU, span_notice("[HT.p_they(TRUE)] fell for it again and is off-balanced! NOW!"))
		to_chat(HT, span_danger("I fall for [HU.p_their()] bait <b>perfectly</b>! My balance is GONE!</b>"))
		HT.bait_stacks = 0

	SEND_SIGNAL(HT, COMSIG_MOB_LIMB_BAIT_RESULT, HU, user_zone, TRUE)
	if(!HT.pulling)
		return

	HT.stop_pulling()
	to_chat(HU, span_notice("[HT.p_they(TRUE)] fell for my dirty trick! I am loose!"))
	to_chat(HT, span_danger("I fall for [HU.p_their()] dirty trick! My hold is broken!"))
	HU.OffBalance(2 SECONDS)
	HT.OffBalance(2 SECONDS)
	playsound(user, 'sound/combat/riposte.ogg', 100, TRUE)

/datum/rmb_intent/strong
	name = "strong"
	desc = "Your attacks have +1 STR extra damage that ignores limits. Your attacks will cost the enemy more sharpness and integrity to defend against. Higher critrate with brutal attacks. Intentionally fails surgery steps.\nCosts more stamina per hit."
	icon_state = "rmbstrong"
	adjacency = FALSE
	prioritize_turfs = TRUE

/datum/rmb_intent/strong/special_attack(mob/living/user, atom/target)
	if(!user)
		return
	if(user.incapacitated())
		return
	if(user.has_status_effect(/datum/status_effect/debuff/specialcd))
		return

	var/obj/item/rogueweapon/W = user.get_active_held_item()
	var/datum/special_intent/active_special = W?.special
	var/skillreq = W?.associated_skill
	if(!active_special && ishuman(user))
		var/mob/living/carbon/human/HU = user
		active_special = HU.unarmed_special
		if(active_special)
			skillreq = /datum/skill/combat/unarmed
	if(!active_special)
		return
	if(active_special.custom_skill)
		skillreq = active_special.custom_skill
	if(skillreq && user.get_skill_level(skillreq) < SKILL_LEVEL_JOURNEYMAN)
		to_chat(user, span_info("I'm not knowledgeable enough in the arts of this weapon to use this."))
		return
	if(active_special.check_range(user, target))
		if(active_special.apply_cost(user))
			active_special.deploy(user, W || user, target)

/datum/rmb_intent/swift
	name = "swift"
	desc = "Your attacks have less recovery time but are less accurate."
	icon_state = "rmbswift"

/datum/rmb_intent/special
	name = "special"
	desc = "(RMB WHILE DEFENSE IS ACTIVE) A special attack that depends on the type of weapon you are using."
	icon_state = "rmbspecial"

/datum/rmb_intent/feint
	name = "feint"
	desc = "(RMB WHILE DEFENSE IS ACTIVE) A deceptive half-attack with no follow-through, meant to force your opponent to open their guard. Will fail on targets that are relaxed and less alert."
	icon_state = "rmbfeint"

/datum/rmb_intent/feint/special_attack(mob/living/user, atom/target)
	if(!isliving(target))
		return
	if(!user)
		return
	if(user.incapacitated())
		return
	if(user.has_status_effect(/datum/status_effect/debuff/feintcd))
		return
	if(HAS_TRAIT(user, TRAIT_PACIFISM))
		to_chat(user, span_warning(pick("I will not invite violence with false intent.", "I will not provoke bloodshed through trickery.", "I cannot bring myself to threaten another, even falsely.", "I will not pretend to attack another.")))
		return
	var/mob/living/L = target
	if (L.client && !L.cmode && !L.has_status_effect(/datum/status_effect/buff/clash))
		playsound(user, 'sound/combat/feint.ogg', 100, TRUE)
		user.visible_message(span_danger("[user] attempts to feint an attack at [L], but only makes a fool of themselves!"))
		user.OffBalance(3 SECONDS)
		user.apply_status_effect(/datum/status_effect/debuff/feintcd)
		SEND_SIGNAL(L, COMSIG_MOB_FEINT_RESULT, user, FALSE, FALSE)
		for(var/mob/living/carbon/human/H in view(7, user))
			if(H == user || !H.client)
				continue
			if(HAS_TRAIT(H, TRAIT_XYLIX) && !H.has_status_effect(/datum/status_effect/buff/xylix_joy))
				H.apply_status_effect(/datum/status_effect/buff/xylix_joy)
				to_chat(H, span_info("Such a curt display of hubris amuses the Laughing God!"))
		return
	else
		user.visible_message(span_danger("[user] feints an attack at [target]!"))
	var/perc = 50
	var/obj/item/I = user.get_active_held_item()
	var/ourskill = 0
	var/theirskill = 0
	var/skill_factor = 0

	if(I?.associated_skill)
		ourskill = user.get_skill_level(I.associated_skill)
	else
		ourskill = user.get_skill_level(/datum/skill/combat/unarmed)
	if(L.mind)
		I = L.get_active_held_item()
		if(I?.associated_skill)
			theirskill = L.get_skill_level(I.associated_skill)
		else
			theirskill = L.get_skill_level(/datum/skill/combat/unarmed)
	perc += (ourskill - theirskill)*15 	//skill is of the essence
	perc += (user.STAINT - L.STAINT)*10	//but it's also mostly a mindgame
	skill_factor = (ourskill - theirskill)/2

	var/newcd = FEINT_RCLICK_CD
	var/special_msg

	if(L.has_status_effect(/datum/status_effect/debuff/exposed) || L.has_status_effect(/datum/status_effect/debuff/vulnerable))
		perc = 0

	if(L.has_status_effect(/datum/status_effect/buff/weapon_binded))
		perc = 0
		special_msg = span_warning("They had my tricks figured out and are too aware!")
		newcd = 10 SECONDS

	var/datum/status_effect/buff/clash/guard = L.has_status_effect(/datum/status_effect/buff/clash)
	if(guard)
		guard.guard_disrupted()
		to_chat(user, span_notice("I disrupt [L.p_their()] guard!"))
		perc = 100

	perc = CLAMP(perc, 10, 90)

	if(L.has_status_effect(/datum/status_effect/buff/clash))
		L.remove_status_effect(/datum/status_effect/buff/clash)
		to_chat(user, span_notice("[L.p_their(TRUE)] Guard disrupted!"))
		newcd = ((BASE_RCLICK_CD + 10 SECONDS))
		perc = 100

	user.apply_status_effect(/datum/status_effect/debuff/feintcd, newcd)

	if(!prob(perc)) //feint intent increases the immobilize duration significantly
		playsound(user, 'sound/combat/feint.ogg', 100, TRUE)
		if(special_msg)
			to_chat(user, special_msg)
		else if(user.client?.prefs.showrolls)
			to_chat(user, span_warning("[L.p_they(TRUE)] did not fall for my feint... [guarded_roll(perc, L)]%"))
		if(L.d_intent == INTENT_DODGE)
			L.changeNext_def(clamp(L.dodgetime - 2, 0, CLICK_CD_DODGE))
			L.changeMaxDodge(-2)
		SEND_SIGNAL(L, COMSIG_MOB_FEINT_RESULT, user, FALSE, !!guard && !L.has_status_effect(/datum/status_effect/buff/clash))
		return
	
	var/effect_to_apply = (L.mind ? /datum/status_effect/debuff/vulnerable : /datum/status_effect/debuff/exposed)

	L.apply_status_effect(effect_to_apply, 7 SECONDS)
	L.apply_status_effect(/datum/status_effect/debuff/clickcd, max(1.5 SECONDS + skill_factor, 2.5 SECONDS))
	L.Immobilize(0.5 SECONDS)
	L.stamina_add(L.stamina * 0.1)
	L.Slowdown(2)
	if(L.d_intent == INTENT_DODGE)
		L.changeNext_def(clamp(L.dodgetime + 3, 0, CLICK_CD_DODGE))
		L.changeMaxDodge(-3)
	if(user.d_intent == INTENT_DODGE)
		user.changeNext_def(clamp((user.dodgetime - 3), 0, CLICK_CD_DODGE))
		user.changeMaxDodge(2)
	user.changeNext_move(CLICK_CD_FAST)	//We don't want the feint effect to be popped instantly.
	to_chat(user, span_notice("[L.p_they(TRUE)] fell for my feint attack!"))
	to_chat(L, span_danger("I fall for [user.p_their()] feint attack!"))
	playsound(user, 'sound/combat/riposte.ogg', 100, TRUE)
	SEND_SIGNAL(L, COMSIG_MOB_FEINT_RESULT, user, TRUE, !!guard && !L.has_status_effect(/datum/status_effect/buff/clash))


/datum/rmb_intent/riposte
	name = "defend"
	desc = "No delay between dodge and parry rolls.\n(RMB WHILE NOT GRABBING ANYTHING AND HOLDING A WEAPON)\nEnter a defensive stance, guaranteeing the next hit is defended against.\nTwo people who hit each other with the Guard up will have their weapons Clash, potentially disarming them.\nLetting it expire or hitting someone with it who has no Guard up is tiresome."
	icon_state = "rmbdef"
	adjacency = FALSE
	bypasses_click_cd = TRUE

/datum/rmb_intent/riposte/special_attack(mob/living/user, atom/target)	//Wish we could breakline these somehow.
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	H.try_guard()

/datum/rmb_intent/guard
	name = "guarde"
	desc = "(RMB WHILE DEFENSE IS ACTIVE) Raise your weapon, ready to attack any creature who moves onto the space you are guarding."
	icon_state = "rmbguard"

/datum/rmb_intent/weak
	name = "weak"
	desc = "Your attacks have -1 strength and will never critically-hit. Useful for longer punishments, play-fighting, and bloodletting.\nRight click will attempt to steal from the target."
	icon_state = "rmbweak"

/datum/rmb_intent/weak/special_attack(mob/living/user, atom/target)
	if(!target?.Adjacent(user))
		return
	if(!ishuman(user) || !ishuman(target))
		return
	var/mob/living/carbon/human/H = user
	H.attempt_steal(user, target)
	. = ..()
