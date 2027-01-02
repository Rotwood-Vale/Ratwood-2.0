//What sets the City Watch apart from the keep's men. The streets, the horn and the fines.

/// Verbs every watchman gets
/mob/living/carbon/human/proc/add_watch_verbs()
	add_verb(src, list(/mob/living/carbon/human/proc/write_fine, /mob/living/carbon/human/proc/open_watch_ledger, /mob/living/carbon/human/proc/serve_warrant))

//Home turf
/// Watch version of guardbuffone, faster on its own streets
/datum/status_effect/buff/watchbuff
	id = "watchbuff"
	alert_type = /atom/movable/screen/alert/status_effect/buff/watchbuff
	effectedstats = list(STATKEY_CON = 1, STATKEY_WIL = 2, STATKEY_SPD = 2, STATKEY_PER = 2)

/// Lowest wrestling they have in town, get_skill_level uses it
/datum/status_effect/buff/watchbuff/proc/get_wrestling_level()
	return owner.job == "Watch Captain" ? SKILL_LEVEL_MASTER : SKILL_LEVEL_EXPERT

/datum/status_effect/buff/watchbuff/process()
	. = ..()
	var/area/rogue/our_area = get_area(owner)
	if(!istype(our_area) || !our_area.town_area)
		owner.remove_status_effect(/datum/status_effect/buff/watchbuff)

/atom/movable/screen/alert/status_effect/buff/watchbuff
	name = "On My Beat"
	desc = "I know every alley and every shortcut. Nobody outruns me here, and nobody slips my grip."
	icon_state = "guardsman"

//Watch horn
#define WATCH_HORN_RANGE 10

/obj/item/watch_horn
	name = "watch horn"
	desc = "A horn carried by the City Watch. One blast, and every watchman knows where to run."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "horn"
	slot_flags = ITEM_SLOT_HIP|ITEM_SLOT_NECK
	w_class = WEIGHT_CLASS_SMALL
	dropshrink = 0.7
	grid_width = 32
	grid_height = 64
	COOLDOWN_DECLARE(horn_cooldown)

/obj/item/watch_horn/examine(mob/user)
	. = ..()
	. += span_notice("Blowing it tells the whole Watch where I am, and hurries those close by.")

/obj/item/watch_horn/attack_self(mob/living/user)
	. = ..()
	if(!COOLDOWN_FINISHED(src, horn_cooldown))
		to_chat(user, span_warning("I need to catch my breath first."))
		return
	COOLDOWN_START(src, horn_cooldown, 1 MINUTES)
	user.visible_message(span_danger("[user] blows [src]!"), span_notice("I blow [src]!"))
	sound_horn(user)

/// Alerts all living Watch, hurries the close ones
/obj/item/watch_horn/proc/sound_horn(mob/living/user)
	var/turf/horn_turf = get_turf(user)
	playsound(horn_turf, 'sound/items/horn/watchhorn.ogg', 100, FALSE, WATCH_HORN_RANGE)
	for(var/mob/living/carbon/human/watchman in GLOB.human_list)
		if(watchman.stat != CONSCIOUS || !HAS_TRAIT(watchman, TRAIT_CITY_WATCH))
			continue
		var/turf/watchman_turf = get_turf(watchman)
		if(!watchman_turf)
			continue
		var/is_near = watchman_turf.z == horn_turf.z && get_dist(watchman_turf, horn_turf) <= WATCH_HORN_RANGE
		if(is_near)
			watchman.apply_status_effect(/datum/status_effect/buff/watch_horn)
		if(watchman == user)
			continue
		if(!is_near)
			watchman.playsound_local(watchman_turf, 'sound/items/horn/watchhorn.ogg', 35, FALSE)
		var/heading = ""
		if(watchman_turf.z > horn_turf.z)
			heading = ", somewhere below me"
		else if(watchman_turf.z < horn_turf.z)
			heading = ", somewhere above me"
		else if(watchman_turf != horn_turf)
			heading = ", to the [dir2text(get_dir(watchman_turf, horn_turf))]"
		to_chat(watchman, span_userdanger("The Watch horn sounds from [get_area_name(horn_turf)][heading]!"))

#undef WATCH_HORN_RANGE

/datum/status_effect/buff/watch_horn
	id = "watch_horn"
	alert_type = /atom/movable/screen/alert/status_effect/buff/watch_horn
	effectedstats = list(STATKEY_SPD = 2)
	duration = 15 SECONDS

/atom/movable/screen/alert/status_effect/buff/watch_horn
	name = "The Horn Calls"
	desc = "One of ours needs help. Run!"
	icon_state = "guardsman"

//Fines
#define FINE_PAY_TIME (3 MINUTES)

/// Open fines, offender name = /datum/watch_request/fine
GLOBAL_LIST_EMPTY(watch_fines)

/// A fine waiting for a signature or for payment
/datum/watch_request/fine
	name = "fine"
	/// Mammon owed
	var/amount = 0
	/// They refused or ignored it
	var/wanted = FALSE

/datum/watch_request/fine/New(mob/living/carbon/human/new_officer, mob/living/carbon/human/new_target, new_reason, new_amount)
	. = ..()
	amount = new_amount
	GLOB.watch_fines[target_name] = src

/datum/watch_request/fine/close()
	GLOB.watch_fines -= target_name
	if(target)
		remove_verb(target, /mob/living/carbon/human/proc/pay_watch_fine)
	return ..()

/datum/watch_request/fine/get_request_text()
	return "[officer.real_name] of the Watch asks to fine [target_name] [amount] mammon for: [html_decode(reason)]. If they refuse to pay, the Watch will mark them as wanted."

/datum/watch_request/fine/approve(mob/living/carbon/human/noble)
	. = ..()
	add_verb(target, /mob/living/carbon/human/proc/pay_watch_fine)
	to_chat(target, span_userdanger("The Watch fines me [amount] mammon for: [reason]. It is signed by [noble.real_name]."))
	INVOKE_ASYNC(src, PROC_REF(ask_offender))

/// Pay or be wanted
/datum/watch_request/fine/proc/ask_offender()
	var/choice = tgui_alert(target, "The Watch fines you [amount] mammon for: [html_decode(reason)]. Refusing or ignoring it marks you as wanted by the Watch.", "WATCH FINE", list("Pay", "Refuse"), FINE_PAY_TIME, FALSE)
	if(closed || wanted)
		return
	if(choice == "Pay" && pay())
		return
	// Nobody is wanted for being asleep, dead or disconnected
	if(!choice && (!target.client || target.stat != CONSCIOUS))
		tell_officer(span_warning("[target_name] was in no state to answer the fine. It comes to nothing."))
		close()
		return
	mark_wanted()

/// Tells the Watch they owe
/datum/watch_request/fine/proc/mark_wanted()
	wanted = TRUE
	log_game("WATCH FINE: [key_name(target)] is wanted over an unpaid fine of [amount]m ([reason])")
	to_chat(target, span_userdanger("The Watch wants me over an unpaid fine. I can still use Pay Watch Fine to clear my name."))
	notify_watch(span_userdanger("[target_name] is wanted by the Watch. They owe [amount] mammon for: [reason]."))

/// Takes the money, TRUE if the fine is settled
/datum/watch_request/fine/proc/pay()
	if(SStreasury.has_been_fined_today(target) || SStreasury.is_tax_exempt(target, TAX_CATEGORY_FINE))
		to_chat(target, span_notice("By law I can't be fined again. The Watch lets it go."))
		notify_watch(span_notice("The law forbids fining [target_name] further. Their fine is dropped."))
		close()
		return TRUE
	if(SStreasury.get_max_fine_for(target) < amount)
		to_chat(target, span_warning("My account can't cover [amount] mammon."))
		return FALSE
	if(!SStreasury.give_money_account(-amount, target, "City Watch"))
		return FALSE
	notify_watch(span_notice("[target_name] paid their fine of [amount] mammon."))
	close()
	return TRUE

/// For those who served their time instead of paying
/datum/watch_request/fine/proc/strike_off(mob/living/carbon/human/watchman)
	if(!wanted)
		return
	log_game("WATCH FINE: [key_name(watchman)] struck off the fine of [key_name(target)] ([reason])")
	to_chat(target, span_notice("[watchman.real_name] struck my fine off. The Watch no longer wants me."))
	notify_watch(span_notice("[watchman.real_name] struck off the fine of [target_name]."))
	close()

/// Settles our own fine
/mob/living/carbon/human/proc/pay_watch_fine()
	set name = "Pay Watch Fine"
	set category = "IC"
	var/datum/watch_request/fine/fine = GLOB.watch_fines[real_name]
	if(!fine || fine.target != src || !fine.approved)
		return
	if(stat != CONSCIOUS)
		return
	fine.pay()

/mob/living/carbon/human
	COOLDOWN_DECLARE(watch_fine_cooldown)

/// Why this person can't be fined, null if they can
/mob/living/carbon/human/proc/get_fine_refusal(mob/living/carbon/human/offender)
	if(QDELETED(offender) || !(offender in view(3, src)))
		return "They are too far away."
	if(offender.get_face_name(null) != offender.real_name)
		return "I can't make out who they are."
	if(offender.is_current_ruler())
		return "I can't fine the ruler!"
	if(!offender.client || offender.stat != CONSCIOUS)
		return "They are in no state to answer a fine."
	if(GLOB.watch_fines[offender.real_name])
		return "They already have a fine to settle."
	if(SStreasury.has_been_fined_today(offender))
		return "They were already fined todae."
	if(SStreasury.get_max_fine_for(offender) < 1)
		return "They have no account to fine, or the law protects it."

/// Writes up a fine, or strikes off an old one
/mob/living/carbon/human/proc/write_fine()
	set name = "Write Fine"
	set category = "RoleUnique.Voice of Command"
	if(stat != CONSCIOUS)
		return
	if(!COOLDOWN_FINISHED(src, watch_fine_cooldown))
		to_chat(src, span_warning("I wrote a fine only a moment ago."))
		return
	var/list/people = list()
	for(var/mob/living/carbon/human/bystander in view(3, src))
		if(bystander != src && bystander.get_face_name(null) == bystander.real_name)
			people[bystander.real_name] = bystander
	if(!length(people))
		to_chat(src, span_warning("There is nobody here I can put a name to."))
		return
	var/chosen_name = input(src, "Who broke the law?", "WRITE FINE") as null|anything in people
	if(!chosen_name)
		return
	var/mob/living/carbon/human/offender = people[chosen_name]
	var/datum/watch_request/fine/old_fine = GLOB.watch_fines[chosen_name]
	if(old_fine?.wanted)
		if(alert(src, "[chosen_name] still owes [old_fine.amount] mammon for: [html_decode(old_fine.reason)]. Strike it off?", "WRITE FINE", "Strike it off", "Leave it") == "Strike it off" && stat == CONSCIOUS)
			old_fine.strike_off(src)
		return
	var/refusal = get_fine_refusal(offender)
	if(refusal)
		to_chat(src, span_warning(refusal))
		return
	var/max_fine = min(SStreasury.get_max_fine_for(offender), SStreasury.get_daily_fine_remaining(offender))
	var/amount = input(src, "How much? They can be fined up to [max_fine] mammon.", "WRITE FINE") as null|num
	if(!amount)
		return
	amount = clamp(round(amount), 1, max_fine)
	var/reason = stripped_input(src, "What did they do?", "WRITE FINE", "", 120)
	if(!reason || stat != CONSCIOUS)
		return
	refusal = get_fine_refusal(offender)
	if(refusal)
		to_chat(src, span_warning(refusal))
		return
	if(!COOLDOWN_FINISHED(src, watch_fine_cooldown))
		return
	var/datum/watch_request/fine/fine = new(src, offender, reason, amount)
	if(!fine.request_approval())
		return
	COOLDOWN_START(src, watch_fine_cooldown, 2 MINUTES)
	visible_message(span_notice("[src] writes up a fine for [offender]."), span_notice("I write up a fine of [amount] mammon for [offender]. It needs [fine.get_signer_names()] to sign it."))

//Known faces
/// What a watchman recalls about a bare face
/mob/living/carbon/human/proc/get_watch_examine_lines(mob/user, m2, m3)
	var/list/lines = list()
	if(!HAS_TRAIT(user, TRAIT_CITY_WATCH) || get_face_name(null) != real_name)
		return lines
	var/datum/watch_request/fine/fine = GLOB.watch_fines[real_name]
	if(fine?.wanted)
		lines += span_userdanger("WANTED BY THE WATCH! [m3] an unpaid fine of [fine.amount] mammon for: [fine.reason].")
	if(GLOB.watch_ledger.can_search(user, src))
		lines += span_userdanger("There is a signed warrant for their arrest.")
	var/list/arrests = GLOB.watch_ledger.get_arrests(real_name)
	if(length(arrests))
		var/datum/watch_arrest/last_arrest = arrests[length(arrests)]
		lines += span_notice("The Watch arrested them [length(arrests) > 1 ? "[length(arrests)] times, last" : "once,"] for: [last_arrest.crime].")
	if(!HAS_TRAIT(user, TRAIT_KNOWN_FACES) || HAS_TRAIT(user, TRAIT_JUSTICARSIGHT) || HAS_TRAIT(src, TRAIT_GUARD_RAISED))
		return lines
	for(var/datum/bounty/bounty as anything in GLOB.head_bounties)
		if(bounty.target == real_name)
			lines += span_syndradio("I know this face. [m3] a bounty of [bounty.amount] mammon on [m2] head for [bounty.reason].")
			break
	return lines

#undef FINE_PAY_TIME
