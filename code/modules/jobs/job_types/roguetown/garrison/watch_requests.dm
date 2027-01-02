//Anything the Watch needs signed
#define WATCH_SIGN_TIME (3 MINUTES)

/// Messages every conscious watchman
/proc/notify_watch(message)
	for(var/mob/living/carbon/human/watchman in GLOB.human_list)
		if(watchman.stat == CONSCIOUS && HAS_TRAIT(watchman, TRAIT_CITY_WATCH))
			to_chat(watchman, message)

/// The Duke, or the regent while there is one. A regent keeps their old job
/mob/living/carbon/human/proc/is_current_ruler()
	return job == "Grand Duke" || SSticker.regentmob == src

/// Base for fines and warrants
/datum/watch_request
	/// What the messages call it
	var/name = "request"
	/// Who asked, null if they are gone
	var/mob/living/carbon/human/officer
	/// Who it is about, can be null
	var/mob/living/carbon/human/target
	/// Kept in case the target is gone
	var/target_name
	/// Already html encoded
	var/reason
	/// Signed
	var/approved = FALSE
	/// Over and done with
	var/closed = FALSE

/datum/watch_request/New(mob/living/carbon/human/new_officer, mob/living/carbon/human/new_target, new_reason)
	officer = new_officer
	reason = new_reason
	RegisterSignal(officer, COMSIG_PARENT_QDELETING, PROC_REF(on_officer_deleted))
	if(new_target)
		target = new_target
		target_name = new_target.real_name
		RegisterSignal(target, COMSIG_PARENT_QDELETING, PROC_REF(close))

/// The request outlives the officer
/datum/watch_request/proc/on_officer_deleted()
	SIGNAL_HANDLER
	officer = null

/// Ends the request and lets go of everyone
/datum/watch_request/proc/close()
	SIGNAL_HANDLER
	closed = TRUE
	if(target)
		UnregisterSignal(target, COMSIG_PARENT_QDELETING)
	if(officer)
		UnregisterSignal(officer, COMSIG_PARENT_QDELETING)
	officer = null
	target = null

/// Messages whoever asked, if still around
/datum/watch_request/proc/tell_officer(message)
	if(officer)
		to_chat(officer, message)

/// What the signers read before signing, plain text
/datum/watch_request/proc/get_request_text()
	return

/// Nobody signs their own, or one against them. Only the ruler signs one against the Marshal
/datum/watch_request/proc/can_approve(mob/living/carbon/human/noble)
	if(QDELETED(noble) || noble == target || noble == officer || noble.stat != CONSCIOUS)
		return FALSE
	var/is_ruler = noble.is_current_ruler()
	if(target?.job == "Marshal")
		return is_ruler
	var/static/list/signers = list("Marshal", "Watch Captain")
	return is_ruler || (noble.job in signers)

/// Who can sign it, in words
/datum/watch_request/proc/get_signer_names()
	var/ruler_title = SSticker.regentmob ? "the Regent" : "the Duke"
	if(target?.job == "Marshal")
		return ruler_title
	if(officer?.job == "Watch Captain" || target?.job == "Watch Captain")
		return "the Marshal or [ruler_title]"
	return "the Watch Captain, the Marshal or [ruler_title]"

/// Asks every signer at once, first answer counts. No auto pass.
/datum/watch_request/proc/request_approval()
	var/list/approvers = list()
	for(var/mob/living/carbon/human/noble in GLOB.player_list)
		if(can_approve(noble))
			approvers += noble
	if(!length(approvers))
		tell_officer(span_warning("Nobody can sign this [name] right now."))
		close()
		return FALSE
	for(var/mob/living/carbon/human/noble as anything in approvers)
		INVOKE_ASYNC(src, PROC_REF(ask_approver), noble)
	addtimer(CALLBACK(src, PROC_REF(lapse)), WATCH_SIGN_TIME)
	return TRUE

/// Nobody signed in time
/datum/watch_request/proc/lapse()
	if(approved || closed)
		return
	tell_officer(span_warning("Nobody signed the [name] for [target_name]. It comes to nothing."))
	close()

/// Asks one of them
/datum/watch_request/proc/ask_approver(mob/living/carbon/human/noble)
	var/choice = tgui_alert(noble, get_request_text(), "CITY WATCH", list("Approve", "Deny"), WATCH_SIGN_TIME, FALSE)
	if(!choice)
		return
	if(approved || closed)
		to_chat(noble, span_warning("That [name] was already settled."))
		return
	if(!can_approve(noble))
		return
	if(choice == "Approve")
		approve(noble)
	else
		deny(noble)

/// Turned down
/datum/watch_request/proc/deny(mob/living/carbon/human/noble)
	tell_officer(span_warning("[noble.real_name] denied the [name] for [target_name]."))
	log_game("WATCH: [key_name(noble)] denied a [name] for [target_name] ([reason])")
	close()

/// Signed, subtypes do the rest
/datum/watch_request/proc/approve(mob/living/carbon/human/noble)
	approved = TRUE
	if(noble != officer)
		tell_officer(span_notice("[noble.real_name] approved the [name] for [target_name]."))
	log_game("WATCH: [key_name(noble)] approved a [name] for [target_name] by [key_name(officer)] ([reason])")

#undef WATCH_SIGN_TIME
