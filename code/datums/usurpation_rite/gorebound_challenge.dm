/**
 # Rite of the Gorebound Challenge

 Graggar-themed usurpation rite. Ratwood original.

 Design intent: Graggar's virtues are Martial Prowess, Dominance and Violence; his sins are Weakness, Servility and
 Cowardice. This rite is about DOMINANCE, not slaughter - a warlord challenges the throne, and the throne must answer.
 Victory comes from beating your opponent (unconscious, crit, or a spoken yield), not from killing them.
 The butchery is left implied in the flavor - the Four are evil, after all - never spelled out.

 Flow:
 1. A Graggarite (TRAIT_HORDE) with Expert weapon skill invokes. The Anointed assent as their warband.
 2. CHALLENGE: The realm is told. Anyone (the ruler, or any champion) may say "I answer" near the throne.
    If nobody answers in time, the throne is forfeit to cowardice and the challenger wins.
 3. DUEL: The challenger wins if the champion falls (unconscious/crit/dead), yields ("I yield"), or flees the throne room.
    The challenger loses if they fall, yield, or flee.

 Interference can't be prevented. But if the challenger is brought down by someone other than the champion, the
 realm is told exactly who the cowards were.

 The 'stop ascent' counter-claim does not work here - Graggar accepts only steel.
 */

/datum/usurpation_rite/gorebound_challenge
	name = "Rite of the Gorebound Challenge"
	desc = "The weak do not rule - they are ruled. Challenge the throne in the name of the Gorebound Star, and let the strongest take what is theirs."
	explanation = {"<p>One of Graggar's Anointed may challenge the throne. The realm must answer with steel, or forfeit it to cowardice.</p>\
<p><b>Who may invoke:</b> Followers of Graggar with Expert-level weapon skill or higher.</p>\
<p><b>How it works:</b> Graggar's Anointed must gather near the throne and speak the words 'I assent' to back your challenge.</p>\
<p><b>Completion condition:</b> <b>3</b> of the Anointed must speak their assent. The realm is then challenged: the ruler or any champion may say 'I answer' near the throne to fight you. Beat your opponent — knock them down, or make them say 'I yield' — and the throne is yours. If no one answers in time, the throne is forfeit to cowardice.</p>\
<p><b>Restrictions:</b> You lose if you are beaten, yield, or flee the throne room. Graggar accepts only steel — the throne cannot be held against this rite by sitting upon it.</p>\
<p><b>Realm type if successful:</b> Warhold, ruled by a Warlord.</p>"}
	new_ruler_title = "Warlord"
	new_ruler_title_f = "Warlord"
	new_realm_type = "Warhold"
	new_realm_type_short = "Warhold"
	roundend_epilogue = "The throne was not inherited. It was not granted. It was TAKEN, by the strong, from the weak. " + \
		"In the Warhold, there is only one law: what you can hold is yours. " + \
		"The feast-halls are never empty, and the Warlord's table is always laden with meat. " + \
		"Few are foolish enough to ask where it comes from. " + \
		"And somewhere, the Gorebound Star laughs."
	/// The ruler or champion who answered the challenge.
	var/mob/living/carbon/human/champion
	/// When the answer window opened.
	var/challenge_started_at = 0
	/// Names of anyone other than the champion who struck the challenger during the challenge.
	var/list/interferers
	/// Why the challenger won, for the victory announcement.
	var/victory_reason
	/// TRUE if the challenger was brought down with outside help.
	var/brought_down_by_cowards = FALSE

/datum/usurpation_rite/gorebound_challenge/New()
	. = ..()
	interferers = list()

/// Graggar's Anointed with Expert weapon skill.
/datum/usurpation_rite/gorebound_challenge/can_invoke(mob/living/carbon/human/user)
	if(!..())
		return FALSE
	if(!HAS_TRAIT(user, TRAIT_HORDE))
		return FALSE
	if(!has_expert_combat_skill(user))
		return FALSE
	return TRUE

/datum/usurpation_rite/gorebound_challenge/on_gathering_started()
	to_chat(invoker, span_notice("The rite has begun. Graggar's Anointed must now speak 'I assent' near the throne. You require [GOREBOUND_REQUIRED_ASSENTS] voices within [RITE_GATHERING_DURATION / (1 MINUTES)] minutes. Alternatively, the current ruler may say 'I abdicate' near the throne to yield."))
	phase_timer_id = addtimer(CALLBACK(src, PROC_REF(on_gathering_timeout)), RITE_GATHERING_DURATION, TIMER_STOPPABLE)

/datum/usurpation_rite/gorebound_challenge/on_gathering_timeout()
	fail("The Anointed did not rally behind the challenger.")

/// Override: only Graggar's Anointed may assent.
/datum/usurpation_rite/gorebound_challenge/try_assent(mob/living/carbon/human/supporter)
	if(stage != RITE_STAGE_GATHERING)
		return FALSE
	if(!istype(supporter))
		return FALSE
	if(supporter.stat != CONSCIOUS)
		return FALSE
	if(supporter == invoker)
		to_chat(supporter, span_warning("You cannot assent to your own challenge."))
		return FALSE
	if(!HAS_TRAIT(supporter, TRAIT_HORDE))
		to_chat(supporter, span_warning("Only Graggar's Anointed may back this challenge."))
		return FALSE
	if(assenters[supporter])
		to_chat(supporter, span_warning("You have already spoken your assent."))
		return FALSE
	if(!throne || get_dist(supporter, throne) > RITE_ASSENT_RANGE)
		return FALSE
	assenters[supporter] = TRUE
	on_assent_accepted(supporter)
	check_assent_threshold()
	return TRUE

/datum/usurpation_rite/gorebound_challenge/on_assent_accepted(mob/living/carbon/human/supporter)
	supporter.visible_message( \
		span_notice("[supporter.real_name] speaks their assent to the Gorebound Challenge."), \
		span_notice("You speak your assent. BY BLOOD AND BONE!"))
	to_chat(invoker, span_notice("[supporter.real_name] has assented. ([length(assenters)]/[GOREBOUND_REQUIRED_ASSENTS])"))

/datum/usurpation_rite/gorebound_challenge/check_assent_threshold()
	if(length(assenters) >= GOREBOUND_REQUIRED_ASSENTS)
		start_contesting()

// ---------------------------------------------------------------------------
// The challenge
// ---------------------------------------------------------------------------

/datum/usurpation_rite/gorebound_challenge/on_contesting_started()
	challenge_started_at = world.time
	invoker.lastattacker = null
	START_PROCESSING(SSprocessing, src)
	priority_announce( \
		"[invoker.real_name] has invoked the Rite of the Gorebound Challenge!\n\n" + \
		"In the name of Graggar, the Gorebound Star, the throne of [SSticker.realm_name] has been CHALLENGED.\n\n" + \
		"Let the ruler, or any champion with the stomach for it, come to the throne and say 'I answer'.\n\n" + \
		"If none answer within [GOREBOUND_ANSWER_WINDOW / (1 MINUTES)] minutes, the throne is forfeit to cowardice.", \
		"Rite of the Gorebound Challenge", \
		sound_contesting)
	to_chat(invoker, span_notice("The challenge is made. Stay near the throne. If someone answers, beat them down or make them yield. If no one answers within [GOREBOUND_ANSWER_WINDOW / (1 MINUTES)] minutes, the throne is yours."))
	phase_timer_id = addtimer(CALLBACK(src, PROC_REF(on_answer_timeout)), GOREBOUND_ANSWER_WINDOW, TIMER_STOPPABLE)

/datum/usurpation_rite/gorebound_challenge/proc/on_answer_timeout()
	phase_timer_id = null
	if(stage != RITE_STAGE_CONTESTING || champion)
		return
	victory_reason = "cowardice"
	complete()

/datum/usurpation_rite/gorebound_challenge/handle_speech(mob/living/carbon/human/speaker, raw_message)
	if(stage != RITE_STAGE_CONTESTING)
		return FALSE
	if(findtext(raw_message, "stop ascent"))
		to_chat(speaker, span_warning("Graggar accepts only steel. Say 'I answer' near the throne and fight."))
		return TRUE
	if(findtext(raw_message, "i answer"))
		try_answer(speaker)
		return TRUE
	if(findtext(raw_message, "i yield"))
		try_yield(speaker)
		return TRUE
	return FALSE

/datum/usurpation_rite/gorebound_challenge/proc/try_answer(mob/living/carbon/human/answerer)
	if(champion)
		if(answerer != champion)
			to_chat(answerer, span_warning("[champion.real_name] has already answered the challenge."))
		return FALSE
	if(answerer.stat != CONSCIOUS)
		return FALSE
	if(answerer == invoker)
		return FALSE
	if(assenters[answerer] || HAS_TRAIT(answerer, TRAIT_HORDE))
		to_chat(answerer, span_warning("The Anointed do not raise steel against their own challenger."))
		return FALSE
	if(!throne || get_dist(answerer, throne) > RITE_ASSENT_RANGE)
		return FALSE
	champion = answerer
	if(phase_timer_id)
		deltimer(phase_timer_id)
	phase_timer_id = addtimer(CALLBACK(src, PROC_REF(on_duel_timeout)), GOREBOUND_DUEL_MAX, TIMER_STOPPABLE)
	contest_started_at = world.time
	priority_announce( \
		"[champion.real_name] has answered the Gorebound Challenge!\n\n" + \
		"[champion.real_name] and [invoker.real_name] will settle the throne of [SSticker.realm_name] with steel. " + \
		"The first to fall, flee, or yield, loses.", \
		"The Challenge is Answered", \
		sound_contesting)
	to_chat(champion, span_danger("You have answered the challenge. Beat [invoker.real_name] down, or make them yield. If you fall, flee, or say 'I yield', the throne is theirs."))
	to_chat(invoker, span_danger("[champion.real_name] has answered your challenge! Beat them down, or make them say 'I yield'."))
	return TRUE

/datum/usurpation_rite/gorebound_challenge/proc/try_yield(mob/living/carbon/human/speaker)
	if(!champion)
		return FALSE
	if(speaker == champion)
		victory_reason = "yield"
		complete()
		return TRUE
	if(speaker == invoker)
		fail("[invoker.real_name] has yielded to [champion.real_name]. Graggar has no use for the weak.")
		return TRUE
	return FALSE

/datum/usurpation_rite/gorebound_challenge/proc/on_duel_timeout()
	phase_timer_id = null
	fail("Neither [invoker?.real_name] nor [champion?.real_name] could best the other. The throne holds.")

/// Watches the fight: who has fallen, who has fled, and who has interfered.
/datum/usurpation_rite/gorebound_challenge/process(delta_time)
	if(stage != RITE_STAGE_CONTESTING || !invoker)
		return PROCESS_KILL
	record_attacker()
	// Challenger first - if both drop at once, the throne holds.
	if(invoker.stat != CONSCIOUS)
		fail_challenger_fallen()
		return PROCESS_KILL
	if(!throne || get_dist(invoker, throne) > RITE_CONTEST_PROXIMITY)
		fail("[invoker.real_name] has fled from their own challenge. Cowardice is Graggar's sin.")
		return PROCESS_KILL
	if(!champion)
		return
	if(QDELETED(champion) || champion.stat != CONSCIOUS)
		victory_reason = "defeated"
		complete()
		return PROCESS_KILL
	if(get_dist(champion, throne) > RITE_CONTEST_PROXIMITY)
		victory_reason = "fled"
		complete()
		return PROCESS_KILL

/// Anyone who strikes the challenger, other than the champion, is an interferer.
/datum/usurpation_rite/gorebound_challenge/proc/record_attacker()
	if(!invoker)
		return
	var/attacker = invoker.lastattacker
	if(!attacker || attacker == invoker.real_name)
		return
	if(champion && attacker == champion.real_name)
		return
	interferers |= attacker

/datum/usurpation_rite/gorebound_challenge/on_invoker_death(datum/source)
	SIGNAL_HANDLER
	if(stage == RITE_STAGE_CONTESTING)
		fail_challenger_fallen()
		return
	return ..()

/datum/usurpation_rite/gorebound_challenge/proc/fail_challenger_fallen()
	record_attacker()
	var/challenger_name = invoker?.real_name || "The challenger"
	if(length(interferers))
		brought_down_by_cowards = TRUE
		fail("[challenger_name] was brought down by [english_list(interferers)].")
		return
	if(champion)
		fail("[champion.real_name] has beaten [challenger_name] down. The throne holds.")
		return
	fail("[challenger_name] has fallen before the challenge could be answered.")

/datum/usurpation_rite/gorebound_challenge/start_counter_claim(mob/living/carbon/human/claimant)
	return FALSE

// ---------------------------------------------------------------------------
// Outcomes
// ---------------------------------------------------------------------------

/datum/usurpation_rite/gorebound_challenge/on_complete()
	var/mob/living/old_ruler = SSticker.rulermob
	var/old_ruler_name = old_ruler?.real_name || "Their predecessor"
	var/champion_name = champion?.real_name || "their champion"
	..()
	var/how
	switch(victory_reason)
		if("cowardice")
			how = "The throne of [SSticker.realm_name] was challenged, and not one soul had the stomach to answer. " + \
				"[old_ruler_name] and their court have shown themselves for what they are: weak. And the weak are ruled."
		if("yield")
			how = "[champion_name] answered the challenge, and then begged for mercy. Mercy is granted - this once. " + \
				"Let it be remembered that [champion_name] knelt."
		if("fled")
			how = "[champion_name] answered the challenge, and then ran from it. " + \
				"[old_ruler_name]'s throne was defended by a coward, and is now lost to one who is not."
		else
			how = "[champion_name] answered the challenge, and was beaten into the dirt. " + \
				"[old_ruler_name]'s claim falls with them."
	priority_announce( \
		"Strength rules. Weakness serves.\n\n" + \
		"[how]\n\n" + \
		"By the will of Graggar, the Gorebound Star, [invoker.real_name] is the rightful [SSticker.rulertype] of [SSticker.realm_name].\n\n" + \
		"Long live [invoker.real_name], [SSticker.rulertype] of [SSticker.realm_name]!", \
		"A New [SSticker.rulertype] Ascends", \
		sound_victory)
	to_chat(invoker, span_notice("You have taken what is yours. The throne is yours."))

/datum/usurpation_rite/gorebound_challenge/on_fail(reason)
	if(stage >= RITE_STAGE_CONTESTING)
		if(brought_down_by_cowards)
			var/realm = SSticker.realm_name
			priority_announce( \
				"The Gorebound Challenge has ended - but it was never answered with honor.\n\n" + \
				"[reason] They could not face [invoker?.real_name || "the challenger"] one to one, " + \
				"and so they fell upon them together, like hounds upon a wounded stag.\n\n" + \
				"The throne of [realm] is held. Let all know the worth of those who hold it: none.\n\n" + \
				"Graggar laughs. And His Anointed have long memories - and longer appetites.", \
				"Cowards Hold the Throne", \
				sound_failure)
		else
			priority_announce( \
				"The Gorebound Challenge has failed. [reason]", \
				"Rite Failed", \
				sound_failure)
	if(invoker)
		to_chat(invoker, span_warning("The Gorebound Challenge has failed. [reason]"))

/datum/usurpation_rite/gorebound_challenge/cleanup()
	STOP_PROCESSING(SSprocessing, src)
	champion = null
	return ..()

// ---------------------------------------------------------------------------
// Status text
// ---------------------------------------------------------------------------

/datum/usurpation_rite/gorebound_challenge/proc/get_answer_seconds_left()
	return max(round((challenge_started_at + GOREBOUND_ANSWER_WINDOW - world.time) / (1 SECONDS)), 0)

/datum/usurpation_rite/gorebound_challenge/get_status_text()
	switch(stage)
		if(RITE_STAGE_GATHERING)
			return "The Gorebound Challenge is being raised. [length(assenters)]/[GOREBOUND_REQUIRED_ASSENTS] of the Anointed have spoken their assent."
		if(RITE_STAGE_CONTESTING)
			if(champion)
				return "[champion.real_name] and [invoker?.real_name] fight for the throne."
			return "[invoker?.real_name] has challenged the throne. No one has answered."
	return null

/datum/usurpation_rite/gorebound_challenge/get_contest_hint()
	if(champion)
		return "[champion.real_name] has answered [invoker?.real_name]'s challenge. The first to fall, flee, or say 'I yield' loses the throne."
	return "[invoker?.real_name] has challenged the throne! The ruler or any champion may say 'I answer' near the throne to fight them. [get_answer_seconds_left()] second(s) remain before the throne is forfeit to cowardice."

/datum/usurpation_rite/gorebound_challenge/get_periodic_announcement()
	switch(stage)
		if(RITE_STAGE_GATHERING)
			return "[invoker?.real_name] raises a challenge to the throne in Graggar's name. ([length(assenters)]/[GOREBOUND_REQUIRED_ASSENTS] of the Anointed)"
		if(RITE_STAGE_CONTESTING)
			if(champion)
				return "[champion.real_name] and [invoker?.real_name] fight for the throne. Strength will decide."
			return "[invoker?.real_name] has challenged the throne! Who will answer? ([get_answer_seconds_left()] seconds before the throne is forfeit to cowardice)"
	return null

/// Returns TRUE if the mob has Expert (4+) in any combat skill.
/datum/usurpation_rite/gorebound_challenge/proc/has_expert_combat_skill(mob/living/carbon/human/user)
	for(var/skill_type in SSskills.all_skills)
		var/datum/skill/skill_ref = SSskills.all_skills[skill_type]
		if(!istype(skill_ref, /datum/skill/combat))
			continue
		if(user.get_skill_level(skill_type) >= SKILL_LEVEL_EXPERT)
			return TRUE
	return FALSE
