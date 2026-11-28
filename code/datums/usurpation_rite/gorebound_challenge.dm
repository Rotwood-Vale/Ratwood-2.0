/**
 # Rite of the Gorebound Challenge

 Graggar-themed usurpation rite. Made specifically for Ratwood.

 Design intent: I'm trying really hard to be tactful with something a Graggarite starts. This rite is about DOMINANCE, not slaughter (yet). A warlord challenges the throne, and the throne must answer.
 Victory comes from beating your opponent: unconscious, crit, a yield, or dead. Killing them is allowed, not required.

 Flavor: a rematch of Graggar's challenge to Ravox. The challenger/usurper is that rage: a wandering
 butcher-warlord who kicks in the door and takes. Only a follower of Ravox may answer, standing in Ravox's place.
 Graggar once offered Ravox clemency to surrender, and Ravox refused. A Ravoxian who yields takes the clemency Ravox would not.

 Flow:
 1. A Graggarite (TRAIT_HORDE) with Expert weapon skill invokes. Graggar's Anointed assent as their warband.
 2. CHALLENGE: The realm is told. Only a follower of Ravox may say "I answer" near the throne.
    If no Ravoxian answers in time, the throne is forfeit to cowardice and the challenger wins.
 3. DUEL: The challenger wins if the champion falls (unconscious/crit/dead), yields ("I yield"), or flees the throne room.
    The challenger loses if they fall, yield, or flee.

 Interference can't be prevented. But if the challenger is brought down by someone other than the champion, the
 realm is told exactly who the cowards were.

 The 'stop ascent' counter-claim does not work here, Graggar accepts only steel.
 */

/datum/usurpation_rite/gorebound_challenge
	name = "Rite of the Gorebound Challenge"
	desc = "Smash the doors. Break the guards. Drag the weakling off their throne. Graggar's rage was never sated by Ravox, and it will not be sated by you."
	explanation = {"<p>Graggar once came for Ravox himself, mad with rage. Now one of His Anointed comes for the throne. Only a follower of Ravox may stand in His way. If none dare, the throne is forfeit to cowardice.</p>\
<p><b>Who may invoke:</b> Followers of Graggar with Expert-level weapon skill or higher.</p>\
<p><b>How it works:</b> Graggar's Anointed must gather near the throne and speak the words 'I assent' to back your challenge.</p>\
<p><b>Completion condition:</b> <b>3</b> of the Anointed must speak their assent. The realm is then challenged. Only a follower of Ravox may say 'I answer' near the throne to fight you, standing in Ravox's place. Beat them down, kill them, or make them say 'I yield', and the throne is yours. If no Ravoxian answers in time, the throne is forfeit to cowardice.</p>\
<p><b>Restrictions:</b> You lose if you are beaten, yield, or flee the throne room. Graggar accepts only steel. The throne cannot be held against this rite by sitting upon it.</p>\
<p><b>Realm type if successful:</b> Warhold, ruled by a Warlord.</p>"}
	new_ruler_title = "Warlord"
	new_ruler_title_f = "Warlord"
	new_realm_type = "Warhold"
	new_realm_type_short = "Warhold"
	roundend_epilogue = "The throne was not inherited. It was not granted. It was TORN from the weak by the strong. " + \
		"In the Warhold, there is only one law: break what stands in your way, and take what you can hold. " + \
		"The feast-halls are never empty, and the Warlord's table is always laden with meat. " + \
		"Few are foolish enough to ask where it comes from. " + \
		"Ravox's justice could not stop it. " + \
		"And somewhere, the Gorebound Star howls with laughter, His rage at last given a throne."
	/// The Ravoxian who answered the challenge.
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
		span_notice("[supporter.real_name] roars their assent to the Gorebound Challenge."), \
		span_notice("You roar your assent. BY BLOOD AND BONE!"))
	to_chat(invoker, span_notice("[supporter.real_name] has assented. ([length(assenters)]/[GOREBOUND_REQUIRED_ASSENTS])"))

/datum/usurpation_rite/gorebound_challenge/check_assent_threshold()
	if(length(assenters) >= GOREBOUND_REQUIRED_ASSENTS)
		start_contesting()

// The challenge

/datum/usurpation_rite/gorebound_challenge/on_contesting_started()
	challenge_started_at = world.time
	invoker.lastattacker = null
	START_PROCESSING(SSprocessing, src)
	priority_announce( \
		"[invoker.real_name] has invoked the Rite of the Gorebound Challenge!\n\n" + \
		"The Anointed of Graggar have come for the throne of [SSticker.realm_name], and they have not come to talk. " + \
		"[invoker.real_name] will break whoever sits upon it and take it for their own.\n\n" + \
		"Long ago, Graggar came for Ravox in a blind rage, and Ravox stood against Him. " + \
		"Let a follower of Ravox stand against this one. Come to the throne and say 'I answer'.\n\n" + \
		"If no Ravoxian answers within [GOREBOUND_ANSWER_WINDOW / (1 MINUTES)] minutes, the throne is forfeit to cowardice.", \
		"Rite of the Gorebound Challenge", \
		sound_contesting)
	to_chat(invoker, span_notice("The challenge is made. Stay near the throne. If a Ravoxian answers, beat them down, kill them, or make them yield. If none answer within [GOREBOUND_ANSWER_WINDOW / (1 MINUTES)] minutes, the throne is yours."))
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
		to_chat(speaker, span_warning("Graggar accepts only steel. Only a follower of Ravox may answer this challenge."))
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
	if(!istype(answerer.patron, /datum/patron/divine/ravox))
		to_chat(answerer, span_warning("Only a follower of Ravox may answer Graggar's challenge. Ravox alone has stood against Him before."))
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
		"A follower of Ravox stands where Ravox once stood, before the rage of the Gorebound Star. " + \
		"[champion.real_name] and [invoker.real_name] will settle the throne of [SSticker.realm_name] with steel.\n\n" + \
		"The first to fall, flee, or yield, loses.", \
		"The Challenge is Answered", \
		sound_contesting)
	to_chat(champion, span_danger("You stand in Ravox's place. Beat [invoker.real_name] down, kill them, or make them yield. If you fall, flee, or say 'I yield', the throne is theirs. Ravox did not yield."))
	to_chat(invoker, span_danger("[champion.real_name], a follower of Ravox, has answered your challenge! BREAK THEM. Beat them down, kill them, or make them say 'I yield'."))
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
	// Challenger first. If both drop at once, the throne holds.
	if(invoker.stat != CONSCIOUS)
		fail_challenger_fallen()
		return PROCESS_KILL
	if(!throne || get_dist(invoker, throne) > RITE_CONTEST_PROXIMITY)
		fail("[invoker.real_name] has fled from their own challenge. Cowardice is Graggar's sin.")
		return PROCESS_KILL
	if(!champion)
		return
	if(QDELETED(champion) || champion.stat != CONSCIOUS)
		victory_reason = (QDELETED(champion) || champion.stat == DEAD) ? "slain" : "defeated"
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
	// SIGNAL_HANDLER is inherited from the base definition; it may not be redeclared on an override.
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
		if(!invoker || invoker.stat == DEAD)
			fail("[champion.real_name] has slain [challenger_name], as Ravox once stood fast against Graggar. The throne holds.")
		else
			fail("[champion.real_name] has beaten [challenger_name] down, as Ravox once stood fast against Graggar. The throne holds.")
		return
	fail("[challenger_name] has fallen before the challenge could be answered.")

/datum/usurpation_rite/gorebound_challenge/start_counter_claim(mob/living/carbon/human/claimant)
	return FALSE

// Outcomes

/datum/usurpation_rite/gorebound_challenge/on_complete()
	var/mob/living/old_ruler = SSticker.rulermob
	var/old_ruler_name = old_ruler?.real_name || "Their predecessor"
	var/champion_name = champion?.real_name || "their champion"
	..()
	var/how
	switch(victory_reason)
		if("cowardice")
			how = "The throne of [SSticker.realm_name] was challenged, and not one follower of Ravox had the stomach to answer. " + \
				"[old_ruler_name] and their court hid behind their walls like whimpering dogs, and the walls did not save them."
		if("yield")
			how = "[champion_name] stood in Ravox's place, and then begged for mercy. " + \
				"Graggar once offered Ravox clemency, and Ravox refused it. [champion_name] took it. " + \
				"Let it be remembered that [champion_name] knelt where Ravox would not."
		if("fled")
			how = "[champion_name] stood in Ravox's place, and then ran from it. " + \
				"Ravox never ran. [old_ruler_name]'s throne was defended by a coward, and now it belongs to one who is not."
		if("slain")
			how = "[champion_name] stood in Ravox's place, and died there. " + \
				"Ravox once denied the Gorebound Star. [champion_name] could not. [old_ruler_name]'s claim dies with them."
		else
			how = "[champion_name] stood in Ravox's place, and was beaten bloody into the dirt. " + \
				"This time, the rage of the Gorebound Star was not denied. [old_ruler_name]'s claim falls with them."
	priority_announce( \
		"THE STRONG BEAT DOWN THE WEAK.\n\n" + \
		"[how]\n\n" + \
		"By the rage of Graggar, the Gorebound Star, [invoker.real_name] has TAKEN the throne of [SSticker.realm_name], and is its rightful [SSticker.rulertype].\n\n" + \
		"Long live [invoker.real_name], [SSticker.rulertype] of [SSticker.realm_name]!", \
		"A New [SSticker.rulertype] Ascends", \
		sound_victory)
	to_chat(invoker, span_notice("You have broken them, and taken what is yours. The throne is yours."))

/datum/usurpation_rite/gorebound_challenge/on_fail(reason)
	if(stage >= RITE_STAGE_CONTESTING)
		if(brought_down_by_cowards)
			var/realm = SSticker.realm_name
			priority_announce( \
				"The Gorebound Challenge has ended, but it was never answered with honor.\n\n" + \
				"[reason] Ravox faced Graggar alone. They could not face [invoker?.real_name || "the challenger"] one to one, " + \
				"and so they fell upon them together, like hounds upon a wounded stag.\n\n" + \
				"The throne of [realm] is held. Let all know the worth of those who hold it: none.\n\n" + \
				"Graggar laughs. And His Anointed have long memories, and longer appetites.", \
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

// Status text

/datum/usurpation_rite/gorebound_challenge/proc/get_answer_seconds_left()
	return max(round((challenge_started_at + GOREBOUND_ANSWER_WINDOW - world.time) / (1 SECONDS)), 0)

/datum/usurpation_rite/gorebound_challenge/get_status_text()
	switch(stage)
		if(RITE_STAGE_GATHERING)
			return "The Gorebound Challenge is being raised. [length(assenters)]/[GOREBOUND_REQUIRED_ASSENTS] of the Anointed have roared their assent."
		if(RITE_STAGE_CONTESTING)
			if(champion)
				return "[champion.real_name] stands in Ravox's place against [invoker?.real_name]."
			return "[invoker?.real_name] has challenged the throne. No follower of Ravox has answered."
	return null

/datum/usurpation_rite/gorebound_challenge/get_contest_hint()
	if(champion)
		return "[champion.real_name] has answered [invoker?.real_name]'s challenge in Ravox's name. The first to fall, die, flee, or say 'I yield' loses the throne."
	return "[invoker?.real_name] has challenged the throne! Only a follower of Ravox may say 'I answer' near the throne to fight them. [get_answer_seconds_left()] second(s) remain before the throne is forfeit to cowardice."

/datum/usurpation_rite/gorebound_challenge/get_periodic_announcement()
	switch(stage)
		if(RITE_STAGE_GATHERING)
			return "[invoker?.real_name] raises a challenge to the throne in Graggar's name. BLOOD AND BONE! ([length(assenters)]/[GOREBOUND_REQUIRED_ASSENTS] of the Anointed)"
		if(RITE_STAGE_CONTESTING)
			if(champion)
				return "[champion.real_name] stands in Ravox's place against [invoker?.real_name]. Strength will decide."
			return "[invoker?.real_name] has come for the throne! Will any follower of Ravox answer? ([get_answer_seconds_left()] seconds before the throne is forfeit to cowardice)"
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
