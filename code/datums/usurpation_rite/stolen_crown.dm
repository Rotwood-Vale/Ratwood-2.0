/**
 * # Rite of the Stolen Crown

 * Matthios-themed usurpation rite. Ratwood specific made for bandits.

 * Design intent: Bandits already have a route through Popular Acclaim from AP, but that one needs the town behind them.
 * This is the free men's own path. A heist, not an election. A bandit must first STEAL the crown and keep it on
 * their person, then rally the free men (anyone bearing Matthios' blessing, TRAIT_COMMIE) at the throne.

 * Bands are(normally) small, so only a few voices are needed. The real cost is the heist itself, and holding the crown
 * through the contest. If the crown is taken from or dropped by the claimant at any point before the rite completes, it fails.
 * That gives the court clear counterplay, take back the crown, or kill the thief.

 * The undead have no place among the free men. Matthios' blessing is for the living.
 */

/datum/usurpation_rite/stolen_crown
	name = "Rite of the Stolen Crown"
	desc = "What was taken by birth can be taken by hand. The Manyfaced One holds no throne sacred. Only the one bold enough to steal it deserves to wear the crown."
	explanation = {"<p>A bandit who has stolen the crown may claim the throne in the name of Matthios, with the backing of the free men.</p>\
<p><b>Who may invoke:</b> Bandits who are carrying or wearing the stolen crown.</p>\
<p><b>How it works:</b> Those blessed by Matthios, bandits and His faithful, the free men, must gather near the throne and speak the words 'I assent' to support your claim.</p>\
<p><b>Completion condition:</b> <b>3</b> free men must speak their assent. Once the threshold is reached, the realm is alerted and a contestation period begins. Survive it, stay conscious near the throne, and <b>keep the crown on your person</b>, and it is yours. You will be crowned, and pardoned of your outlawry.</p>\
<p><b>Restrictions:</b> The undead may not invoke or assent. The moment the crown leaves your person, the rite fails.</p>\
<p><b>Realm type if successful:</b> Free Realm, ruled by a Bandit King / Bandit Queen.</p>"}
	new_ruler_title = "Bandit King"
	new_ruler_title_f = "Bandit Queen"
	new_realm_type = "Free Realm"
	new_realm_type_short = "Free Realm"
	roundend_epilogue = "The crown was not inherited, nor granted, nor blessed. It was stolen. " + \
		"The free men now sit where the nobility once did, and the coffers of the keep feed the idol of Matthios. " + \
		"Some say the Manyfaced One laughed to see a thief upon the throne. " + \
		"But a crown taken by hand can be taken again, " + \
		"and there is no honor among thieves." + \
		"\n\n" + \
		"Worse for the thief, the Vale is a fief of Ferentia, and its true crown sits on Queen Alexia's head, not theirs. " + \
		"The Queen the Righteous has hanged highwaymen for far less than stealing one of her vassals' thrones. " + \
		"From Kingsfield, a noose and an army are already on the road."
	/// The crown being watched; the rite fails the instant it leaves the invoker.
	var/obj/item/watched_crown
	/// Guards against failing more than once from a burst of crown movements.
	var/crown_lost = FALSE

/datum/usurpation_rite/stolen_crown/on_begin()
	watched_crown = SSroguemachine.crown
	if(watched_crown)
		RegisterSignal(watched_crown, COMSIG_MOVABLE_MOVED, PROC_REF(on_crown_moved))
		RegisterSignal(watched_crown, COMSIG_QDELETING, PROC_REF(on_crown_deleted))

/datum/usurpation_rite/stolen_crown/proc/stop_watching_crown()
	if(watched_crown)
		UnregisterSignal(watched_crown, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING))
		watched_crown = null

/// Moving between hands, head and bags is fine, only fail once it is no longer on the invoker.
/datum/usurpation_rite/stolen_crown/proc/on_crown_moved(datum/source)
	SIGNAL_HANDLER
	if(crown_lost || stage < RITE_STAGE_GATHERING || stage >= RITE_STAGE_COMPLETE)
		return
	if(invoker && get_containing_mob(watched_crown) == invoker)
		return
	crown_lost = TRUE
	INVOKE_ASYNC(src, PROC_REF(fail), "The stolen crown has left [invoker?.real_name || "the thief"]'s grasp.")

/datum/usurpation_rite/stolen_crown/proc/on_crown_deleted(datum/source)
	SIGNAL_HANDLER
	watched_crown = null
	if(crown_lost || stage >= RITE_STAGE_COMPLETE)
		return
	crown_lost = TRUE
	INVOKE_ASYNC(src, PROC_REF(fail), "The stolen crown has been summoned away from [invoker?.real_name || "the thief"].")

/datum/usurpation_rite/stolen_crown/cleanup()
	stop_watching_crown()
	return ..()

/// Only bandits who are carrying the crown. No undead.
/datum/usurpation_rite/stolen_crown/can_invoke(mob/living/carbon/human/user)
	if(!..())
		return FALSE
	if(!is_bandit(user))
		return FALSE
	if(HAS_TRAIT(user, TRAIT_ROTMAN) || (user.mob_biotypes & MOB_UNDEAD))
		return FALSE
	if(!has_crown(user))
		return FALSE
	return TRUE

/datum/usurpation_rite/stolen_crown/on_gathering_started()
	to_chat(invoker, span_notice("The rite has begun. The free men must now speak 'I assent' near the throne. You require [STOLEN_CROWN_REQUIRED_ASSENTS] voices within [RITE_GATHERING_DURATION / (1 MINUTES)] minutes. Keep the crown on your person. Lose it, and the rite fails. Alternatively, the current ruler may say 'I abdicate' near the throne to yield."))
	phase_timer_id = addtimer(CALLBACK(src, PROC_REF(on_gathering_timeout)), RITE_GATHERING_DURATION, TIMER_STOPPABLE)

/datum/usurpation_rite/stolen_crown/on_gathering_timeout()
	fail("Too few of the free men answered the call.")

/// Override: only those bearing Matthios' blessing may assent.
/datum/usurpation_rite/stolen_crown/try_assent(mob/living/carbon/human/supporter)
	if(stage != RITE_STAGE_GATHERING)
		return FALSE
	if(!istype(supporter))
		return FALSE
	if(supporter.stat != CONSCIOUS)
		return FALSE
	if(supporter == invoker)
		to_chat(supporter, span_warning("You cannot assent to your own claim."))
		return FALSE
	if(HAS_TRAIT(supporter, TRAIT_ROTMAN) || (supporter.mob_biotypes & MOB_UNDEAD))
		to_chat(supporter, span_warning("Matthios' blessing is for the living. The dead have nothing left to steal."))
		return FALSE
	if(!HAS_TRAIT(supporter, TRAIT_COMMIE))
		to_chat(supporter, span_warning("Only the free men, blessed by Matthios, may speak assent to this rite."))
		return FALSE
	if(assenters[supporter])
		to_chat(supporter, span_warning("You have already spoken your assent."))
		return FALSE
	if(!throne || get_dist(supporter, throne) > RITE_ASSENT_RANGE)
		return FALSE
	if(!has_crown(invoker))
		fail("The stolen crown has been taken back from [invoker.real_name].")
		return FALSE
	assenters[supporter] = TRUE
	on_assent_accepted(supporter)
	check_assent_threshold()
	return TRUE

/datum/usurpation_rite/stolen_crown/on_assent_accepted(mob/living/carbon/human/supporter)
	supporter.visible_message( \
		span_notice("[supporter.real_name] speaks their assent to the Rite of the Stolen Crown."), \
		span_notice("You speak your assent. FREEDOM!"))
	to_chat(invoker, span_notice("[supporter.real_name] has assented. ([length(assenters)]/[STOLEN_CROWN_REQUIRED_ASSENTS])"))

/datum/usurpation_rite/stolen_crown/check_assent_threshold()
	if(length(assenters) >= STOLEN_CROWN_REQUIRED_ASSENTS)
		start_contesting()

/datum/usurpation_rite/stolen_crown/start_contesting()
	if(invoker && !has_crown(invoker))
		fail("The stolen crown has been taken back from [invoker.real_name].")
		return
	return ..()

/datum/usurpation_rite/stolen_crown/on_contesting_started()
	priority_announce( \
		"[invoker.real_name] has invoked the Rite of the Stolen Crown!\n\n" + \
		"The crown of [SSticker.realm_name] has been STOLEN, and in the name of Matthios, the Manyfaced, a thief lays claim to the throne.\n\n" + \
		"The free men have affirmed this claim.\n\n" + \
		"The fate of the realm shall be decided in [RITE_CONTEST_DURATION / (1 MINUTES)] minutes, unless the crown is taken back or the thief is struck down.\n\n", \
		"Rite of the Stolen Crown", \
		sound_contesting)
	to_chat(invoker, span_notice("The free men have spoken. The realm has been alerted. Stay near the throne for [RITE_CONTEST_DURATION / (1 MINUTES)] minutes, and do NOT lose the crown. You may move freely, but do not stray too far."))
	phase_timer_id = addtimer(CALLBACK(src, PROC_REF(complete)), RITE_CONTEST_DURATION, TIMER_STOPPABLE)

/datum/usurpation_rite/stolen_crown/complete()
	if(invoker && invoker.stat != DEAD && !has_crown(invoker))
		fail("The stolen crown has been taken back from [invoker.real_name].")
		return
	return ..()

/datum/usurpation_rite/stolen_crown/on_complete()
	var/mob/living/old_ruler = SSticker.rulermob
	var/old_ruler_name = old_ruler?.real_name || "Their predecessor"
	// The base transfer_power() moves the crown to the floor; stop watching it first.
	stop_watching_crown()
	..()
	// Pardon the new ruler. Bandits get TRAIT_OUTLAW from their antag datum with TRAIT_GENERIC as the source.
	REMOVE_TRAIT(invoker, TRAIT_OUTLAW, TRAIT_GENERIC)
	GLOB.outlawed_players -= invoker.real_name
	// Crown the thief.
	var/obj/item/clothing/head/roguetown/crown/serpcrown/crown = SSroguemachine.crown
	if(crown)
		if(invoker.head && invoker.head != crown)
			invoker.dropItemToGround(invoker.head, TRUE)
		if(!invoker.equip_to_slot_if_possible(crown, SLOT_HEAD))
			invoker.put_in_hands(crown)
	priority_announce( \
		"What was taken by birth has been taken by hand.\n\n" + \
		"The free men, in the name of Matthios, the Manyfaced, " + \
		"declare [invoker.real_name] the rightful [SSticker.rulertype] of [SSticker.realm_name]. The crown is theirs, for they were bold enough to STEAL it.\n\n" + \
		"[old_ruler_name], unable to keep hold of their own crown, has proven unworthy of it, " + \
		"and their unjust rule is hereby ended.\n\n" + \
		"Long live [invoker.real_name], [SSticker.rulertype] of [SSticker.realm_name]!", \
		"A New [SSticker.rulertype] Ascends", \
		sound_victory)
	to_chat(invoker, span_notice("The crown is yours by right of theft. The throne is yours."))

/datum/usurpation_rite/stolen_crown/on_fail(reason)
	if(stage >= RITE_STAGE_CONTESTING)
		priority_announce( \
			"The Rite of the Stolen Crown has failed. [reason] The thieves are thwarted, for now.", \
			"Rite Failed", \
			sound_failure)
	if(invoker)
		to_chat(invoker, span_warning("The Rite of the Stolen Crown has failed. [reason]"))

/datum/usurpation_rite/stolen_crown/get_status_text()
	switch(stage)
		if(RITE_STAGE_GATHERING)
			return "The Rite of the Stolen Crown is underway. [length(assenters)]/[STOLEN_CROWN_REQUIRED_ASSENTS] free men have spoken their assent."
		if(RITE_STAGE_CONTESTING)
			return "The free men have affirmed [invoker?.real_name]'s claim. Take back the crown, or the thief will rule."
	return null

/datum/usurpation_rite/stolen_crown/get_periodic_announcement()
	switch(stage)
		if(RITE_STAGE_GATHERING)
			return "[invoker?.real_name] claims the throne with a stolen crown. Speak your assent, or stop them. ([length(assenters)]/[STOLEN_CROWN_REQUIRED_ASSENTS] voices)"
		if(RITE_STAGE_CONTESTING)
			var/remaining = ""
			if(contest_time_remaining > 0)
				var/elapsed = world.time - contest_started_at
				var/left = max(contest_time_remaining - elapsed, 0)
				remaining = "[round(left / (1 SECONDS))] seconds"
			else
				remaining = "moments"
			return "The free men have spoken. [invoker?.real_name] will ascend in [remaining]. Take back the crown or destroy this claim!"
	return null

/datum/usurpation_rite/stolen_crown/proc/is_bandit(mob/living/carbon/human/user)
	if(user.job == "Bandit")
		return TRUE
	if(user.mind?.has_antag_datum(/datum/antagonist/bandit))
		return TRUE
	return FALSE

/// TRUE if the crown is anywhere on the mob (worn, held, or in their bags).
/datum/usurpation_rite/stolen_crown/proc/has_crown(mob/living/carbon/human/user)
	if(!user)
		return FALSE
	var/obj/item/crown = SSroguemachine.crown
	if(!crown)
		return FALSE
	return get_containing_mob(crown) == user
