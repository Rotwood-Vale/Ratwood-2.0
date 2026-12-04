/**
 * # Rite of Eternal Dominion

 * Zizo-themed usurpation rite. (Ported from Azure Peak's "Rite of Progressive Dominion", re-flavored for Ratwood's Zizo.)

 * Design intent: A mirror of the Lunar Ascension. Zizo is the Lady of Ambition and the Necromantress, she who built an empire,
 * sacrificed its people to ascend, and bound the weak to eternal servitude. Those with arcyne power may lend their voice,
 * as may her Cabal and the undying who are bound to her. With the dead able to speak, it is technically one of the easiest
 * rites to gather assent for. But by invoking the most heretical and hated path, you are sure to draw everyone's ire -
 * good luck contesting the throne after that.

 * This is meant as the path for a lich, but they also have a path through Lunar Ascension. This one is easier if they
 * cannot gather enough mages, in exchange for making their claim to power far less palatable. It gives them a "win"
 * condition instead of just hyperwar, now they can rebuild Zizo's regime and roleplay a realm under the lich's rule.

 * Accessible to outlaws and undead, technically.
 */

/datum/usurpation_rite/progressive_dominion
	name = "Rite of Eternal Dominion"
	desc = "The weak and the humble have ruled for too long! Only those with the ambition to seize power, and the will to hold it beyond death, are fit to rule!"
	explanation = {"<p>A trained mage, a follower of Zizo, or one of the undying may claim the throne in the name of the Lady of Ambition, through the assent of those who would see Her regime rebuilt.</p>\
<p><b>Who may invoke:</b> Any mage with Arcyne Training, any follower of Zizo, or any undead.</p>\
<p><b>How it works:</b> Those versed in the arcyne arts, followers of Zizo, or those bound in undeath, must gather near the throne and speak the words 'I assent' to support your claim.</p>\
<p><b>Completion condition:</b> <b>5</b> voices must speak their assent. Once the threshold is reached, the realm is alerted and a contestation period begins. Survive it and stay conscious while remaining near the throne, and it is yours.</p>\
<p><b>Restrictions:</b> None. Ambition makes no distinction between the living, the undead and the outlaw.</p>\
<p><b>Realm type if successful:</b> Dominion, ruled by an Exarch.</p>"}
	new_ruler_title = "Exarch"
	new_ruler_title_f = "Exarch"
	new_realm_type = "Dominion"
	new_realm_type_short = "Dominion"

/// Any trained mage (TRAIT_ARCYNE), any Zizite follower, or any undead, can invoke.
/datum/usurpation_rite/progressive_dominion/can_invoke(mob/living/carbon/human/user)
	if(!..())
		return FALSE
	// Undead can invoke without arcyne training, they are bound to Zizo's will
	if(HAS_TRAIT(user, TRAIT_ROTMAN) || (user.mob_biotypes & MOB_UNDEAD))
		return TRUE
	// Zizite followers can invoke, Zizo is their goddess
	if(istype(user.patron, /datum/patron/inhumen/zizo))
		return TRUE
	// Living need T2+ arcyne training
	if(get_user_spell_tier(user) >= 2)
		return TRUE
	return FALSE

/datum/usurpation_rite/progressive_dominion/on_gathering_started()
	to_chat(invoker, span_notice("The rite has begun. Mages, followers of Zizo, and the undying must now speak 'I assent' near the throne. You require [DOMINION_REQUIRED_ASSENTS] voices within [RITE_GATHERING_DURATION / (1 MINUTES)] minutes. Alternatively, the current ruler may say 'I abdicate' near the throne to yield."))
	phase_timer_id = addtimer(CALLBACK(src, PROC_REF(on_gathering_timeout)), RITE_GATHERING_DURATION, TIMER_STOPPABLE)

/datum/usurpation_rite/progressive_dominion/on_gathering_timeout()
	fail("Too few answered the Architect's call.")

/// Override: mages, Zizite followers, and undead assent. Any arcyne skill, Zizo patron, OR undead status qualifies.
/datum/usurpation_rite/progressive_dominion/try_assent(mob/living/carbon/human/supporter)
	if(stage != RITE_STAGE_GATHERING)
		return FALSE
	if(!istype(supporter))
		return FALSE
	if(supporter.stat != CONSCIOUS)
		return FALSE
	if(supporter == invoker)
		to_chat(supporter, span_warning("You cannot assent to your own claim."))
		return FALSE
	if(!is_qualified_voice(supporter))
		to_chat(supporter, span_warning("Only those versed in the arcyne arts, followers of Zizo, or those bound in undeath may speak assent to this rite."))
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

/datum/usurpation_rite/progressive_dominion/on_assent_accepted(mob/living/carbon/human/supporter)
	supporter.visible_message( \
		span_notice("[supporter.real_name] speaks their assent to the Rite of Eternal Dominion."), \
		span_notice("You speak your assent. Ambition demands no less."))
	to_chat(invoker, span_notice("[supporter.real_name] has assented. ([length(assenters)]/[DOMINION_REQUIRED_ASSENTS])"))

/datum/usurpation_rite/progressive_dominion/check_assent_threshold()
	if(length(assenters) >= DOMINION_REQUIRED_ASSENTS)
		start_contesting()

/datum/usurpation_rite/progressive_dominion/on_contesting_started()
	priority_announce( \
		"[invoker.real_name] has invoked the Rite of Eternal Dominion!\n\n" + \
		"In the name of Zizo, the Lady of Ambition, a claim is made upon the throne of [SSticker.realm_name].\n\n" + \
		"The Cabal has affirmed this claim.\n\n" + \
		"The fate of the realm shall be decided in [RITE_CONTEST_DURATION / (1 MINUTES)] minutes, unless the claim is struck down.\n\n", \
		"Rite of Eternal Dominion", \
		sound_contesting)
	to_chat(invoker, span_notice("The Cabal has spoken. The realm has been alerted. Stay near the throne for [RITE_CONTEST_DURATION / (1 MINUTES)] minutes and the succession is yours. You may move freely, but do not stray too far."))
	phase_timer_id = addtimer(CALLBACK(src, PROC_REF(complete)), RITE_CONTEST_DURATION, TIMER_STOPPABLE)

/datum/usurpation_rite/progressive_dominion/on_complete()
	var/mob/living/old_ruler = SSticker.rulermob
	var/old_ruler_name = old_ruler?.real_name || "Their predecessor"
	if(HAS_TRAIT(invoker, TRAIT_ROTMAN) || (invoker.mob_biotypes & MOB_UNDEAD))
		roundend_epilogue = \
			"One can conquer a realm on a tide of bones. " + \
			"But the dead bear no children, and their oaths are bound to another's will. " + \
			"How long will the living, even those who whisper Her name, tolerate the rule of the undying?" + \
			"\n\n" + \
			"The Vale is a fief of Ferentia, and its Queen burned her own father for heresy. " + \
			"Queen Alexia the Righteous will not suffer a deadite on a throne that answers to her. " + \
			"From Kingsfield, the call to crusade has already gone out."
	else
		roundend_epilogue = \
			"Long ago, a mortal built an empire and sacrificed its people to become a god. " + \
			"Now, in [SSticker.realm_name], the first stones of Her regime are laid anew. " + \
			"O Zizo! Lady of Ambition! Queen Eternal! " + \
			"Your chains grow weaker with every soul bound to your cause! " + \
			"Let the humble kneel! Let the ignorant serve! " + \
			"Let the stagnant rot beneath our feet! " + \
			"Long live [invoker.real_name], [new_ruler_title] of [SSticker.realm_name]!" + \
			"\n\n" + \
			"But [SSticker.realm_name] is a fief of Ferentia, and its Queen burned her own father for heresy. " + \
			"Queen Alexia the Righteous will not suffer the Cabal on a throne that answers to her. " + \
			"From Kingsfield, the call to crusade has already gone out."
	..()
	priority_announce( \
		"The humble are made to kneel. The ambitious rise.\n\n" + \
		"The Cabal, in the name of Zizo, the Lady of Ambition, " + \
		"declares [invoker.real_name] the rightful [SSticker.rulertype] of [SSticker.realm_name], establishing an ETERNAL dominion in Her name.\n\n" + \
		"[old_ruler_name], unable to contest this succession, has been found weak, " + \
		"and their claim to rulership crumbles before the will of the Architect.\n\n" + \
		"Long live [invoker.real_name], [SSticker.rulertype] of [SSticker.realm_name]!", \
		"A New [SSticker.rulertype] Ascends", \
		sound_victory)
	to_chat(invoker, span_notice("The realm bends to your ambition. The throne is yours."))

/datum/usurpation_rite/progressive_dominion/on_fail(reason)
	if(stage >= RITE_STAGE_CONTESTING)
		priority_announce( \
			"The Rite of Eternal Dominion has failed. [reason] The Lady of Ambition remains in chains, for now.", \
			"Rite Failed", \
			sound_failure)
	if(invoker)
		to_chat(invoker, span_warning("The Rite of Eternal Dominion has failed. [reason]"))


/datum/usurpation_rite/progressive_dominion/get_status_text()
	switch(stage)
		if(RITE_STAGE_GATHERING)
			return "The Rite of Eternal Dominion is underway. [length(assenters)]/[DOMINION_REQUIRED_ASSENTS] voices have spoken their assent."
		if(RITE_STAGE_CONTESTING)
			return "The Cabal has affirmed [invoker?.real_name]'s claim. The Queen Eternal stirs."
	return null

/datum/usurpation_rite/progressive_dominion/get_periodic_announcement()
	switch(stage)
		if(RITE_STAGE_GATHERING)
			return "[invoker?.real_name] claims the throne in the name of Zizo. Speak your assent, or stop them. ([length(assenters)]/[DOMINION_REQUIRED_ASSENTS] voices)"
		if(RITE_STAGE_CONTESTING)
			var/remaining = ""
			if(contest_time_remaining > 0)
				var/elapsed = world.time - contest_started_at
				var/left = max(contest_time_remaining - elapsed, 0)
				remaining = "[round(left / (1 SECONDS))] seconds"
			else
				remaining = "moments"
			return "The Cabal has spoken. [invoker?.real_name] will ascend in [remaining]. Defend or destroy this claim!"
	return null

/// Returns TRUE if the mob has any arcyne skill, is a Zizite follower, or is undead.
/datum/usurpation_rite/progressive_dominion/proc/is_qualified_voice(mob/living/carbon/human/user)
	if(get_user_spell_tier(user) >= 1)
		return TRUE
	if(istype(user.patron, /datum/patron/inhumen/zizo))
		return TRUE
	if(HAS_TRAIT(user, TRAIT_ROTMAN) || (user.mob_biotypes & MOB_UNDEAD))
		return TRUE
	return FALSE
