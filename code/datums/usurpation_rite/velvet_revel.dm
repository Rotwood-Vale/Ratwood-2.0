/**
 * # Rite of the Velvet Revel

 * Baotha-themed usurpation rite. Made for Ratwood.

 * Design intent: Baotha's virtues are Lust, Gluttony and Thrill-Seeking. Her sins are Chastity, Temperance and Gloom.
 * This rite takes the throne by SEDUCTION of the realm, not by force. The claimant throws a revel in the throne room,
 * and anyone who has given in to indulgence (drunk or high) may lend their voice. The sober have no say.
 * Temperance is a sin, after all.

 * The mechanic is intoxication, so it is a party, not a scene. Sex is present only as flavor. Nothing here
 * requires or checks for any ERP interaction.

 * Twist: if the ruler (or regent) joins the revel while intoxicated and assents, they have fallen to temptation,
 * and the rite skips straight to contestation. Their assent is confirmed with a prompt, to guard against force-say.
 */

/datum/usurpation_rite/velvet_revel
	name = "Rite of the Velvet Revel"
	desc = "Why suffer the gloom of a sober court? Open the cellars, light the braziers, and let the realm remember what it is to want."
	explanation = {"<p>A follower of Baotha may claim the throne by seducing the realm into indulgence. Throw a revel, and let the intoxicated speak for you.</p>\
<p><b>Who may invoke:</b> Followers of Baotha.</p>\
<p><b>How it works:</b> Anyone who is drunk or under the influence of spice, dust or other druqks may gather near the throne and speak the words 'I assent' to support your claim. The sober have no voice. Drink and druqks are yours to provide.</p>\
<p><b>Completion condition:</b> <b>6</b> indulgent voices must speak their assent. If the ruler or regent is intoxicated and assents, they have fallen to temptation, and the rite moves straight to contestation. Once the threshold is reached, the realm is alerted and a contestation period begins. Survive it and stay conscious while remaining near the throne, and it is yours.</p>\
<p><b>Restrictions:</b> Only the intoxicated may assent.</p>\
<p><b>Realm type if successful:</b> Court of Revels, ruled by a Lord of Revels / Lady of Revels.</p>"}
	new_ruler_title = "Lord of Revels"
	new_ruler_title_f = "Lady of Revels"
	new_realm_type = "Court of Revels"
	new_realm_type_short = "Court"
	roundend_epilogue = "The cellars were opened, the braziers lit, and the realm forgot why it had ever said no. " + \
		"In the Court of Revels the wine never stops, the dust is passed like bread, " + \
		"and the bedchamber doors of the keep are rarely closed. " + \
		"But Baotha knows better than any what follows a feast. " + \
		"Every revel ends, every lover leaves, and the ache always returns. " + \
		"It will never be enough. It was never meant to be." + \
		"\n\n" + \
		"And this revel will end sooner than most. The Vale is a fief of Ferentia, " + \
		"and twenty years ago Queen Alexia the Righteous burned her own father on a cross " + \
		"for falling to a Baothan succubus. " + \
		"She will not be gentler with a vassal's court. " + \
		"In Kingsfield, the pyres are already being built."

/// Any follower of Baotha may invoke.
/datum/usurpation_rite/velvet_revel/can_invoke(mob/living/carbon/human/user)
	if(!..())
		return FALSE
	if(!istype(user.patron, /datum/patron/inhumen/baotha))
		return FALSE
	return TRUE

/datum/usurpation_rite/velvet_revel/on_gathering_started()
	to_chat(invoker, span_notice("The revel has begun. Those who are drunk or high must now speak 'I assent' near the throne. You require [REVEL_REQUIRED_ASSENTS] voices within [RITE_GATHERING_DURATION / (1 MINUTES)] minutes. Share your wine and your dust generously. Alternatively, the current ruler may say 'I abdicate' near the throne to yield."))
	phase_timer_id = addtimer(CALLBACK(src, PROC_REF(on_gathering_timeout)), RITE_GATHERING_DURATION, TIMER_STOPPABLE)

/datum/usurpation_rite/velvet_revel/on_gathering_timeout()
	fail("The realm stayed sober. The revel ended in gloom.")

/// Override: only the intoxicated may assent. An intoxicated ruler or regent who assents falls to temptation.
/datum/usurpation_rite/velvet_revel/try_assent(mob/living/carbon/human/reveler)
	if(stage != RITE_STAGE_GATHERING)
		return FALSE
	if(!istype(reveler))
		return FALSE
	if(reveler.stat != CONSCIOUS)
		return FALSE
	if(reveler == invoker)
		to_chat(reveler, span_warning("You cannot assent to your own claim."))
		return FALSE
	if(!is_intoxicated(reveler))
		to_chat(reveler, span_warning("You are far too sober to be swept up in this. Have a drink first."))
		return FALSE
	if(assenters[reveler])
		to_chat(reveler, span_warning("You have already spoken your assent."))
		return FALSE
	if(!throne || get_dist(reveler, throne) > RITE_ASSENT_RANGE)
		return FALSE
	if(SSticker.rulermob == reveler || SSticker.regentmob == reveler)
		return try_ruler_temptation(reveler)
	assenters[reveler] = TRUE
	on_assent_accepted(reveler)
	check_assent_threshold()
	return TRUE

/// The ruler has joined the party. Confirmed with a prompt, as with abdication, to guard against force-say.
/datum/usurpation_rite/velvet_revel/proc/try_ruler_temptation(mob/living/carbon/human/ruler)
	var/confirm = tgui_alert(ruler, "You are about to give in to the revel. This will skip directly to contestation. Are you certain?", "Temptation", list("Indulge", "Resist"))
	if(confirm != "Indulge")
		return FALSE
	if(QDELETED(ruler) || ruler.stat != CONSCIOUS)
		return FALSE
	if(stage != RITE_STAGE_GATHERING)
		return FALSE
	if(SSticker.rulermob != ruler && SSticker.regentmob != ruler)
		return FALSE
	ruler.visible_message( \
		span_notice("[ruler.real_name] raises their cup and gives in to the revel."), \
		span_notice("You give in. Why did you ever resist?"))
	to_chat(invoker, span_notice("[ruler.real_name] has fallen to temptation!"))
	start_contesting()
	return TRUE

/datum/usurpation_rite/velvet_revel/on_assent_accepted(mob/living/carbon/human/reveler)
	reveler.visible_message( \
		span_notice("[reveler.real_name] speaks their assent to the Velvet Revel."), \
		span_notice("You speak your assent. Why not? It feels wonderful."))
	to_chat(invoker, span_notice("[reveler.real_name] has assented. ([length(assenters)]/[REVEL_REQUIRED_ASSENTS])"))

/datum/usurpation_rite/velvet_revel/check_assent_threshold()
	if(length(assenters) >= REVEL_REQUIRED_ASSENTS)
		start_contesting()

/datum/usurpation_rite/velvet_revel/on_contesting_started()
	priority_announce( \
		"[invoker.real_name] has invoked the Rite of the Velvet Revel!\n\n" + \
		"In the name of Baotha, the Lady of Debauchery, the court of [SSticker.realm_name] has been seduced into revelry, and a claim is made upon its throne.\n\n" + \
		"The revelers have affirmed this claim.\n\n" + \
		"The revel shall be crowned in [RITE_CONTEST_DURATION / (1 MINUTES)] minutes, unless someone sobers it up.", \
		"Rite of the Velvet Revel", \
		sound_contesting)
	to_chat(invoker, span_notice("The revelers have spoken. The realm has been alerted. Stay near the throne for [RITE_CONTEST_DURATION / (1 MINUTES)] minutes and the succession is yours. You may move freely, but do not stray too far."))
	phase_timer_id = addtimer(CALLBACK(src, PROC_REF(complete)), RITE_CONTEST_DURATION, TIMER_STOPPABLE)

/datum/usurpation_rite/velvet_revel/on_complete()
	var/mob/living/old_ruler = SSticker.rulermob
	var/old_ruler_name = old_ruler?.real_name || "Their predecessor"
	..()
	priority_announce( \
		"Gloom is a sin. Temperance is a sin. Tonight, the realm repents.\n\n" + \
		"The revelers of [SSticker.realm_name], in the name of Baotha, the Lady of Debauchery, declare [invoker.real_name] the rightful [SSticker.rulertype], crowned amid wine, smoke and laughter.\n\n" + \
		"[old_ruler_name], too dour to hold the hearts of their court, has been left behind like an empty cup.\n\n" + \
		"Long live [invoker.real_name], [SSticker.rulertype] of [SSticker.realm_name]!", \
		"A New [SSticker.rulertype] Ascends", \
		sound_victory)
	to_chat(invoker, span_notice("The court is yours, and so is the throne. Let the revel never end."))

/datum/usurpation_rite/velvet_revel/on_fail(reason)
	if(stage >= RITE_STAGE_CONTESTING)
		priority_announce( \
			"The Rite of the Velvet Revel has failed. [reason] The music stops, and the realm wakes to a sore head. For now.", \
			"Rite Failed", \
			sound_failure)
	if(invoker)
		to_chat(invoker, span_warning("The Rite of the Velvet Revel has failed. [reason]"))

/datum/usurpation_rite/velvet_revel/get_status_text()
	switch(stage)
		if(RITE_STAGE_GATHERING)
			return "The Velvet Revel is in full swing. [length(assenters)]/[REVEL_REQUIRED_ASSENTS] revelers have spoken their assent."
		if(RITE_STAGE_CONTESTING)
			return "The revelers have affirmed [invoker?.real_name]'s claim. The revel will soon be crowned."
	return null

/datum/usurpation_rite/velvet_revel/get_periodic_announcement()
	switch(stage)
		if(RITE_STAGE_GATHERING)
			return "[invoker?.real_name] holds a revel in the throne room. Drink, indulge, and speak your assent, or stop them. ([length(assenters)]/[REVEL_REQUIRED_ASSENTS] voices)"
		if(RITE_STAGE_CONTESTING)
			var/remaining = ""
			if(contest_time_remaining > 0)
				var/elapsed = world.time - contest_started_at
				var/left = max(contest_time_remaining - elapsed, 0)
				remaining = "[round(left / (1 SECONDS))] seconds"
			else
				remaining = "moments"
			return "The revelers have spoken. [invoker?.real_name] will ascend in [remaining]. Defend or destroy this claim!"
	return null

/// TRUE if the mob is drunk or under the effect of any druqks.
/datum/usurpation_rite/velvet_revel/proc/is_intoxicated(mob/living/carbon/human/user)
	var/static/list/intoxicants = list(
		/datum/status_effect/buff/drunk,
		/datum/status_effect/buff/druqks,
		/datum/status_effect/buff/druqks/baotha,
		/datum/status_effect/buff/ozium,
		/datum/status_effect/buff/moondust,
		/datum/status_effect/buff/moondust_purest,
		/datum/status_effect/buff/herozium,
	)
	for(var/effect_type in intoxicants)
		if(user.has_status_effect(effect_type))
			return TRUE
	return FALSE
