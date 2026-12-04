/obj/structure/roguemachine/bounty
	name = "EXCIDIUM"
	desc = "Created by a fanatical sect of devout followers of Ravox, this machine sets bounties."
	icon = 'icons/roguetown/topadd/statue1.dmi'
	icon_state = "baldguy"
	density = FALSE
	blade_dulling = DULLING_BASH
	anchored = TRUE
	max_integrity = 999999

/obj/structure/roguemachine/bounty/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Click to consult the active bounties or print a list of them.")
	. += span_info("Officials of the Crown, the Church and the Inquisition can set or remove bounties for their faction, and print keys of absolution.")
	. += span_info("Setting a bounty costs mammon from your bank account.")

/datum/bounty
	/// Real name of a named target. Null for hidden-identity bounties, which use target_hidden.
	var/target
	/// Real name of a hidden-identity target. Never shown in-round.
	var/target_hidden
	var/target_race
	var/gender
	var/target_body_type
	var/target_body
	var/target_body_prefix
	var/target_height
	var/target_voice
	var/target_voice_prefix
	var/amount
	/// html-encoded. A bounty topped up by its faction collects each reason on a new line.
	var/reason
	var/employer
	/// BOUNTY_FACTION_*. Decides which Castifico claims it and who may manage it.
	var/faction
	/// Roundstart bounties can't be struck off by faction officials.
	var/unremovable = FALSE
	/// BOUNTY_NAMED, BOUNTY_NOFACE or BOUNTY_OBSCURE.
	var/visibility = BOUNTY_NAMED

	/// Whats displayed when consulting the bounties
	var/banner

/// Whether this bounty is on the person with this real name, named or hidden.
/datum/bounty/proc/is_on(real_name)
	return real_name && (target == real_name || target_hidden == real_name)

/obj/structure/roguemachine/bounty/attack_hand(mob/user)

	if(!ishuman(user)) return

	var/mob/living/carbon/human/H = user

	// Main Menu
	var/list/choices = list("Consult Bounties", "Print List of Bounties")
	if(get_bounty_faction_for_user(H))
		choices += "Print Key of Absolution"
	var/selection = input(user, "The Excidium listens", src) as null|anything in choices

	if(!Adjacent(user, src)) // User can move while selecting, sanity check
		return

	switch(selection)

		if("Consult Bounties")
			ui_interact(H)

		if("Print List of Bounties")
			print_bounty_scroll(H)

		if("Print Key of Absolution")
			print_castifico_key(H)

/obj/structure/roguemachine/bounty/ui_state(mob/user)
	return GLOB.human_adjacent_state

/obj/structure/roguemachine/bounty/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Bounty", "Active Bounties")
		ui.open()

/obj/structure/roguemachine/bounty/ui_data(mob/user)
	return get_bounty_tgui_data(user, TRUE)

/obj/structure/roguemachine/bounty/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	return handle_bounty_ui_action(src, action, params, usr)

/// Data for the Bounty TGUI. Hidden-identity bounties never send the target's name.
/proc/get_bounty_tgui_data(mob/user, can_manage)
	var/list/data = list()
	var/list/bounties = list()
	for(var/datum/bounty/saved_bounty as anything in GLOB.head_bounties)
		var/display_reason = replacetext(html_decode(saved_bounty.reason), "<BR>", "\n")
		var/hidden = saved_bounty.visibility != BOUNTY_NAMED
		bounties += list(list(
			"ref" = REF(saved_bounty),
			"target" = hidden ? "Unknown outlaw" : saved_bounty.target,
			"hidden" = hidden,
			"employer" = saved_bounty.employer,
			"faction" = saved_bounty.faction,
			"unremovable" = saved_bounty.unremovable,
			"amount" = saved_bounty.amount,
			"reason" = display_reason,
			"race" = "[saved_bounty.target_race]",
			"height" = saved_bounty.target_height,
			"body_type" = saved_bounty.target_body_type,
			"body" = saved_bounty.target_body_prefix,
			"voice" = saved_bounty.visibility == BOUNTY_OBSCURE ? "" : saved_bounty.target_voice_prefix,
		))
	data["bounties"] = bounties
	var/faction = can_manage ? get_bounty_faction_for_user(user) : null
	data["can_manage"] = !!faction
	data["manage_faction"] = faction || ""
	data["min_new"] = BOUNTY_MIN_NEW
	data["max_total"] = BOUNTY_MAX_TOTAL
	var/list/known_targets = list()
	data["balance"] = 0
	data["has_account"] = FALSE
	if(faction && ishuman(user))
		var/mob/living/carbon/human/H = user
		if(length(H.mind?.known_people))
			for(var/mob/living/carbon/human/known_person in GLOB.human_list)
				if(known_person.real_name in H.mind.known_people)
					known_targets |= known_person.real_name
		data["has_account"] = SStreasury.has_account(H)
		if(data["has_account"])
			data["balance"] = SStreasury.get_balance(H)
	data["known_targets"] = known_targets
	return data

/// The faction this person may manage bounties for, or null.
/proc/get_bounty_faction_for_user(mob/user)
	if(!ishuman(user))
		return null
	if(user == SSticker.rulermob || user == SSticker.regentmob)
		return BOUNTY_FACTION_CROWN
	switch(user.job)
		if("Marshal", "Hand", "Knight Captain", "Steward")
			return BOUNTY_FACTION_CROWN
		if("Bishop", "Martyr")
			return BOUNTY_FACTION_CHURCH
		if("Templar")
			if(!bounty_faction_has_primary_leader(list("Bishop", "Martyr")))
				return BOUNTY_FACTION_CHURCH
		if("Inquisitor", "Absolver")
			return BOUNTY_FACTION_INQUISITION
		if("Orthodoxist")
			if(!bounty_faction_has_primary_leader(list("Inquisitor", "Absolver")))
				return BOUNTY_FACTION_INQUISITION
	return null

/// Whether someone holding one of these jobs is alive and played right now.
/proc/bounty_faction_has_primary_leader(list/primary_jobs)
	for(var/mob/living/carbon/human/leader as anything in GLOB.human_list)
		if(!(leader.job in primary_jobs))
			continue
		if(leader.stat == DEAD || !leader.client)
			continue
		return TRUE
	return FALSE

/// The faction behind a roundstart bounty's employer, or null for anyone else.
/proc/get_bounty_faction_for_employer(employer)
	if(!istext(employer))
		return null
	if(findtext(employer, "The Justiciary of ") == 1)
		return BOUNTY_FACTION_CROWN
	switch(employer)
		if("The Grenzelhoftian Holy See")
			return BOUNTY_FACTION_CHURCH
		if("The Otavan Orthodoxy")
			return BOUNTY_FACTION_INQUISITION
	return null

/// Short faction name for the Excidium and announcements.
/proc/get_bounty_faction_name(faction)
	switch(faction)
		if(BOUNTY_FACTION_CROWN)
			return "The Crown"
		if(BOUNTY_FACTION_CHURCH)
			return "The Church"
		if(BOUNTY_FACTION_INQUISITION)
			return "The Inquisition"
	return "an unknown power"

/// The faction's issuing body, as written on wanted posters and collar markings.
/proc/get_bounty_faction_issuer(faction)
	switch(faction)
		if(BOUNTY_FACTION_CROWN)
			return "the Justiciary of [SSmapping.map_adjustment?.realm_name]"
		if(BOUNTY_FACTION_CHURCH)
			return "the Grenzelhoftian Holy See"
		if(BOUNTY_FACTION_INQUISITION)
			return "the Otavan Orthodoxy"
	return "an unknown power"

/// The faction's existing bounty on this person, named or hidden.
/proc/get_bounty_for_target_faction(target_name, faction)
	for(var/datum/bounty/saved_bounty as anything in GLOB.head_bounties)
		if(saved_bounty.faction == faction && saved_bounty.is_on(target_name))
			return saved_bounty
	return null

/proc/handle_bounty_ui_action(atom/movable/source, action, list/params, mob/user)
	if(!ishuman(user))
		return FALSE
	var/mob/living/carbon/human/H = user
	var/faction = get_bounty_faction_for_user(H)
	if(!faction)
		to_chat(user, span_warning("You are not authorized to manage bounties."))
		return TRUE
	var/faction_name = get_bounty_faction_name(faction)

	switch(action)
		if("set_bounty")
			var/target_name = params["target"]
			if(!H.mind || !(target_name in H.mind.known_people))
				to_chat(user, span_warning("You may only set bounties on people you know."))
				return TRUE
			var/mob/living/carbon/human/target
			for(var/mob/living/carbon/human/known_person in GLOB.human_list)
				if(known_person.real_name == target_name)
					target = known_person
					break
			if(!target)
				to_chat(user, span_warning("That target is no longer available."))
				return TRUE

			var/datum/bounty/existing_bounty = get_bounty_for_target_faction(target.real_name, faction)
			var/amount = text2num(params["amount"])
			var/minimum_amount = existing_bounty ? 1 : BOUNTY_MIN_NEW
			var/maximum_amount = BOUNTY_MAX_TOTAL - (existing_bounty ? existing_bounty.amount : 0)
			if(!isnum(amount) || round(amount) != amount || amount < minimum_amount || amount > maximum_amount)
				if(maximum_amount < minimum_amount)
					to_chat(user, span_warning("[faction_name]'s bounty on [target.real_name] cannot be raised any further."))
				else
					to_chat(user, span_warning("The bounty must be a whole number between [minimum_amount] and [maximum_amount] mammon."))
				return TRUE

			var/reason = params["reason"]
			if(!istext(reason))
				reason = ""
			reason = trim(copytext_char(reason, 1, MAX_MESSAGE_LEN))
			if(!length(reason))
				to_chat(user, span_warning("A reason is required."))
				return TRUE

			if(!SStreasury.has_account(H))
				to_chat(user, span_warning("You have no bank account."))
				return TRUE
			if(!SStreasury.burn(SStreasury.get_account(H), amount, "bounty placement - [target.real_name]"))
				to_chat(user, span_warning("Insufficient funds."))
				return TRUE

			var/list/d_list = target.get_mob_descriptors()
			var/descriptor_height = build_coalesce_description_nofluff(d_list, target, list(MOB_DESCRIPTOR_SLOT_HEIGHT), "%DESC1%")
			var/descriptor_body = build_coalesce_description_nofluff(d_list, target, list(MOB_DESCRIPTOR_SLOT_BODY), "%DESC1%")
			var/descriptor_voice = build_coalesce_description_nofluff(d_list, target, list(MOB_DESCRIPTOR_SLOT_VOICE), "%DESC1%")
			var/datum/bounty/posted = add_bounty(target.real_name, target.dna.species, target.gender, descriptor_height, descriptor_body, descriptor_voice, amount, reason, H.real_name, faction)
			playsound(source, 'sound/misc/machinetalk.ogg', 100, FALSE, -1)
			source.say("The Excidium hungers for [target.real_name].")
			if(existing_bounty)
				scom_announce("[faction_name]'s bounty on [target.real_name] has increased by [amount] mammon to [posted.amount] mammon.")
			else
				scom_announce("[faction_name] has posted a bounty of [amount] mammon for [target.real_name].")
			message_admins("[ADMIN_LOOKUPFLW(user)] has set a [faction] bounty of [amount] on [ADMIN_LOOKUPFLW(target)] with the reason of: '[reason]'")
			log_game("[key_name(user)] set a [faction] bounty of [amount] on [key_name(target)]: '[reason]'")
			return TRUE

		if("remove_bounty")
			var/datum/bounty/removing_bounty = locate(params["ref"]) in GLOB.head_bounties
			if(!removing_bounty || removing_bounty.unremovable)
				to_chat(user, span_warning("That bounty cannot be removed."))
				return TRUE
			if(removing_bounty.faction != faction)
				to_chat(user, span_warning("You may only remove bounties from your own faction."))
				return TRUE

			var/target_name = removing_bounty.target || removing_bounty.target_hidden
			GLOB.head_bounties -= removing_bounty
			if(removing_bounty.visibility == BOUNTY_NAMED)
				scom_announce("[faction_name]'s bounty posting on [target_name] has been removed.")
			else
				scom_announce("[faction_name] has struck an unnamed outlaw from its wanted list.")
			message_admins("[ADMIN_LOOKUPFLW(user)] has removed the [faction] bounty on [target_name]")
			log_game("[key_name(user)] removed the [faction] bounty on [target_name]")
			return TRUE

	return FALSE

/**
 * Posts a bounty, or tops up the faction's existing one on the same person.
 *
 * bounty_faction defaults to the faction behind employer_name. A top-up adds to the amount (up to BOUNTY_MAX_TOTAL),
 * appends the reason, and names a hidden-identity target when the new bounty is named.
 * Returns the bounty posted or topped up.
 */
/proc/add_bounty(target_realname, race, gender, descriptor_height, descriptor_body, descriptor_voice, amount, reason, employer_name, bounty_faction = null, unremovable = FALSE, visibility = BOUNTY_NAMED)
	var/resolved_faction = bounty_faction || get_bounty_faction_for_employer(employer_name)
	var/datum/bounty/existing_bounty = get_bounty_for_target_faction(target_realname, resolved_faction)
	if(existing_bounty)
		existing_bounty.amount = min(existing_bounty.amount + amount, BOUNTY_MAX_TOTAL)
		existing_bounty.reason += "<BR>[html_encode(reason)]"
		existing_bounty.unremovable = existing_bounty.unremovable || unremovable
		if(visibility == BOUNTY_NAMED && existing_bounty.visibility != BOUNTY_NAMED)
			existing_bounty.visibility = BOUNTY_NAMED
			existing_bounty.target = target_realname
			existing_bounty.target_hidden = null
		compose_bounty_banner(existing_bounty)
		return existing_bounty

	var/datum/bounty/new_bounty = new /datum/bounty
	new_bounty.visibility = visibility
	if(visibility == BOUNTY_NAMED)
		new_bounty.target = target_realname
	else
		new_bounty.target_hidden = target_realname
	new_bounty.amount = min(amount, BOUNTY_MAX_TOTAL)
	new_bounty.reason = html_encode(reason)
	new_bounty.employer = employer_name
	new_bounty.faction = resolved_faction
	new_bounty.unremovable = unremovable
	new_bounty.target_race = race
	new_bounty.target_height = LOWER_TEXT(descriptor_height)
	new_bounty.target_body = LOWER_TEXT(descriptor_body)
	new_bounty.target_body_prefix = LOWER_TEXT("[(descriptor_body == "Average" || descriptor_body == "Athletic") ? "an" : "a"] [descriptor_body]")
	new_bounty.target_voice = LOWER_TEXT(descriptor_voice)
	new_bounty.target_voice_prefix = LOWER_TEXT("[(descriptor_voice == "Ordinary" || descriptor_voice == "Androgynous") ? "an" : "a"] [descriptor_voice]")
	if(gender == MALE)
		new_bounty.target_body_type = "masculine"
	else
		new_bounty.target_body_type = "feminine"
	compose_bounty_banner(new_bounty)
	GLOB.head_bounties += new_bounty
	queue_bounty_portrait(target_realname)
	return new_bounty

/// Makes sure a bounty target has a wanted-poster portrait, even if their job isn't in the credits.
/// Bounties only record a name, so a player-controlled match is preferred over an NPC namesake.
/proc/queue_bounty_portrait(target_realname)
	var/mob/living/carbon/human/match
	for(var/mob/living/carbon/human/target in GLOB.human_list)
		if(target.real_name != target_realname)
			continue
		match = target
		if(target.mind?.key)
			break
	if(match)
		SScrediticons.queue_wanted_capture(match)

/// Rebuilds a bounty's banner (used by the admin bounty list) for its current visibility.
/proc/compose_bounty_banner(datum/bounty/bounty)
	bounty.banner = ""
	switch(bounty.visibility)
		if(BOUNTY_NOFACE)
			compose_bounty_noface(bounty)
		if(BOUNTY_OBSCURE)
			compose_bounty_obscure(bounty)
		else
			compose_bounty(bounty)

///Composes a random bounty banner based on the given bounty info.
///@param new_bounty:  The bounty datum.
/proc/compose_bounty(datum/bounty/new_bounty)
	switch(rand(1, 3))
		if(1)
			new_bounty.banner += "A dire bounty hangs upon the capture of [new_bounty.target], for '[new_bounty.reason]'.<BR>"
			new_bounty.banner += "They are a criminal belonging to the [new_bounty.target_race] race, going by the following description: they are [new_bounty.target_height], of a [new_bounty.target_body_type] build and they have [new_bounty.target_body_prefix] physique. They speak with [new_bounty.target_voice_prefix] voice.'.<BR>"
			new_bounty.banner += "The patron, [new_bounty.employer], offers [new_bounty.amount] mammons for the task.<BR>"
		if(2)
			new_bounty.banner += "The capture of [new_bounty.target] is wanted for '[new_bounty.reason]''.<BR>"
			new_bounty.banner += "They are a reprobate belonging to the [new_bounty.target_race] race, going by the following description: they are [new_bounty.target_height], of a [new_bounty.target_body_type] build and they have [new_bounty.target_body_prefix] physique. They speak with [new_bounty.target_voice_prefix] voice.'.<BR>"
			new_bounty.banner += "The employer, [new_bounty.employer], offers [new_bounty.amount] mammons for the deed.<BR>"
		if(3)
			new_bounty.banner += "[new_bounty.employer] hath offered to pay [new_bounty.amount] mammons for the capture of [new_bounty.target].<BR>"
			new_bounty.banner += "By reason of the following: '[new_bounty.reason]'.<BR>"
			new_bounty.banner += "They are a heathen belonging to the [new_bounty.target_race] race, going by the following description: they are [new_bounty.target_height], of a [new_bounty.target_body_type] build and they have [new_bounty.target_body_prefix] physique. They speak with [new_bounty.target_voice_prefix] voice.'.<BR>"
	new_bounty.banner += "--------------<BR>"

/proc/compose_bounty_noface(datum/bounty/new_bounty_noface)
	switch(rand(1, 3))
		if(1)
			new_bounty_noface.banner += "A dire bounty hangs upon the capture of an outlaw belonging to the [new_bounty_noface.target_race] race, going by the following description: they are [new_bounty_noface.target_height], of a [new_bounty_noface.target_body_type] build and they have [new_bounty_noface.target_body_prefix] physique. They speak with [new_bounty_noface.target_voice_prefix] voice. They are wanted for '[new_bounty_noface.reason]'.<BR>"
			new_bounty_noface.banner += "The patron, [new_bounty_noface.employer], offers [new_bounty_noface.amount] mammons for the task.<BR>"
		if(2)
			new_bounty_noface.banner += "The capture of a criminal of [new_bounty_noface.target_race] ancestry. This bounty been authorised by [new_bounty_noface.employer] for '[new_bounty_noface.reason]'. Their description is as follows: they are of a [new_bounty_noface.target_height] height, of a [new_bounty_noface.target_body_type] build, they have [new_bounty_noface.target_body_prefix] physique and they speak with [new_bounty_noface.target_voice_prefix] voice.<BR>"
			new_bounty_noface.banner += "The employer, [new_bounty_noface.employer], offers [new_bounty_noface.amount] mammons for the deed, they are to be brought in dead or alive.<BR>"
		if(3)
			new_bounty_noface.banner += "[new_bounty_noface.employer] hath offered to pay [new_bounty_noface.amount] mammons for the capture of a criminal of [new_bounty_noface.target_race] ancestry. They've been described to be of a [new_bounty_noface.target_height] stature with [new_bounty_noface.target_body_prefix] physique with a [new_bounty_noface.target_body_type] build. Their voice is [new_bounty_noface.target_voice].<BR>"
			new_bounty_noface.banner += "By reason of the following: '[new_bounty_noface.reason]'.<BR>"
	new_bounty_noface.banner += "--------------<BR>"

/proc/compose_bounty_obscure(datum/bounty/new_bounty_obscure)
	switch(rand(1, 3))
		if(1)
			new_bounty_obscure.banner += "A dire bounty hangs upon the capture of an outlaw belonging to the [new_bounty_obscure.target_race] race, going by the following description: they are [new_bounty_obscure.target_height], of a [new_bounty_obscure.target_body_type] build and they have [new_bounty_obscure.target_body_prefix] physique. They are wanted for '[new_bounty_obscure.reason]'.<BR>"
			new_bounty_obscure.banner += "The patron, [new_bounty_obscure.employer], offers [new_bounty_obscure.amount] mammons for the task.<BR>"
		if(2)
			new_bounty_obscure.banner += "The capture of a criminal of [new_bounty_obscure.target_race] ancestry. This bounty been authorised by [new_bounty_obscure.employer] for '[new_bounty_obscure.reason]'. Their description is as follows: they are of a [new_bounty_obscure.target_height] height, of a [new_bounty_obscure.target_body_type] build and they have [new_bounty_obscure.target_body_prefix] physique.<BR>"
			new_bounty_obscure.banner += "The employer, [new_bounty_obscure.employer], offers [new_bounty_obscure.amount] mammons for the deed, they are to be brought in dead or alive.<BR>"
		if(3)
			new_bounty_obscure.banner += "[new_bounty_obscure.employer] hath offered to pay [new_bounty_obscure.amount] mammons for the capture of a criminal of [new_bounty_obscure.target_race] ancestry. They've been described to be of a [new_bounty_obscure.target_height] stature with [new_bounty_obscure.target_body_prefix] physique with a [new_bounty_obscure.target_body_type] build.<BR>"
			new_bounty_obscure.banner += "By reason of the following: '[new_bounty_obscure.reason]'.<BR>"
	new_bounty_obscure.banner += "--------------<BR>"

/obj/structure/roguemachine/bounty/proc/print_bounty_scroll(mob/living/carbon/human/user)
	if(!GLOB.head_bounties.len)
		say("No bounties are currently active.")
		return

	var/cost = 50
	var/choice = alert(user, "Print a continously updated list of active bounties for [cost] mammons?", "Print Bounty Scroll", "Yes", "No")
	if(choice != "Yes")
		return

	if(!SStreasury.has_account(user))
		say("You have no bank account.")
		return

	if(SStreasury.get_balance(user) < cost)
		say("Insufficient funds in account. [cost] mammons required.")
		return

	if(!SStreasury.transfer(SStreasury.get_account(user), SStreasury.discretionary_fund, cost, "bounty scroll fee"))
		say("The payment could not be processed.")
		return

	new /obj/item/bountyscroll(get_turf(src))
	playsound(src, 'sound/items/scroll_open.ogg', 100, TRUE)
	visible_message(span_notice("The [src] prints out a weathered scroll."))
	say("Your scroll is ready.")

/// Prints a key of absolution for the user's faction. The fee goes to that faction's coffers, if it has any.
/obj/structure/roguemachine/bounty/proc/print_castifico_key(mob/living/carbon/human/user)
	var/faction = get_bounty_faction_for_user(user)
	if(!faction)
		to_chat(user, span_warning("You are not authorized to issue keys of absolution."))
		return

	var/cost = 50
	var/choice = alert(user, "Print a key of absolution for [cost] mammons?", "Print Key of Absolution", "Yes", "No")
	if(choice != "Yes" || !Adjacent(user))
		return

	if(!SStreasury.has_account(user))
		say("You have no bank account.")
		return

	var/datum/fund/user_account = SStreasury.get_account(user)
	if(SStreasury.get_balance(user) < cost)
		say("Insufficient funds in account. [cost] mammons required.")
		return
	var/paid
	switch(faction)
		if(BOUNTY_FACTION_CROWN)
			paid = SStreasury.transfer(user_account, SStreasury.discretionary_fund, cost, "castifico key fee")
		if(BOUNTY_FACTION_CHURCH)
			paid = SStreasury.transfer(user_account, SStreasury.church_fund, cost, "castifico key fee")
		else
			paid = SStreasury.burn(user_account, cost, "castifico key fee")
	if(!paid)
		say("The payment could not be processed.")
		return

	var/obj/item/castifico_key/key = new(get_turf(src))
	key.set_faction(faction)
	playsound(src, 'sound/items/scroll_open.ogg', 100, TRUE)
	visible_message(span_notice("The [src] produces a key of absolution."))
	say("Your key is ready.")

/// A scroll that shows the Excidium's bounties, kept up to date. Read-only.
/obj/item/bountyscroll
	name = "enchanted bounty scroll"
	desc = "A weathered scroll enchanted to list the active bounties from the Excidium."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "scroll_prep"
	w_class = WEIGHT_CLASS_TINY
	slot_flags = ITEM_SLOT_HIP
	dropshrink = 0.6
	var/open = FALSE

/obj/item/bountyscroll/attack_self(mob/user)
	if(!open)
		attack_right(user)
	ui_interact(user)

/obj/item/bountyscroll/rmb_self(mob/user)
	attack_right(user)

/obj/item/bountyscroll/attack_right(mob/user)
	if(open)
		slot_flags |= ITEM_SLOT_HIP
		open = FALSE
		playsound(src, 'sound/items/scroll_close.ogg', 100, FALSE)
		SStgui.close_uis(src)
	else
		slot_flags &= ~ITEM_SLOT_HIP
		open = TRUE
		playsound(src, 'sound/items/scroll_open.ogg', 100, FALSE)
	update_icon_state()
	user.update_inv_hands()

/obj/item/bountyscroll/update_icon_state()
	icon_state = open ? "scrollred" : "scroll_prep"

/obj/item/bountyscroll/ui_state(mob/user)
	return GLOB.hold_or_view_state

/obj/item/bountyscroll/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Bounty", "Active Bounties")
		ui.open()

/obj/item/bountyscroll/ui_data(mob/user)
	return get_bounty_tgui_data(user, FALSE)

/obj/structure/chair/freedomchair
	name = "LIBERTAS"
	desc = "A chair-shaped machine normally used to place cursed collars onto a prisoner's neck. \
	This one's been tampered with, and now does the opposite - re-purposed to remove those wretched iron collars."
	icon = 'icons/roguetown/misc/machines.dmi'
	icon_state = "evilchair"
	blade_dulling = DULLING_BASH
	color = "#F75D59"
	item_chair = null
	anchored = TRUE

/obj/structure/chair/freedomchair/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Buckle a collared prisoner to the chair, then right-click to remove their castifico collar.")
	. += span_info("Using this will leave the subject's body weakened for some time. Dying during this time will leave them unrevivable.")

/obj/structure/chair/freedomchair/crafted
	desc = "A chair-shaped machine normally used to place cursed collars onto a prisoner's neck. This one's clearly been tampered with, and looks suspicious."

/obj/structure/chair/freedomchair/crafted/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Crafted versions are unstable and will explode when used on a prisoner.")

/obj/structure/chair/freedomchair/crafted/attack_right(mob/living/carbon/human/A)
	var/mob/living/carbon/human/M = null
	for(var/l in buckled_mobs)
		M = l
	if(!ismob(M))
		say("CANNOT BEGIN WITHOUT SUBJECT BUCKLED.")
		return
	if(!ishuman(M))
		say("NON-HUMAN ENTITY. ABORT. ABORT.")
		return
	if(!M.buckled)
		say("SUBJECT... NOT PROPERLY SECURED...")
		return
	if(!do_after(A, 5 SECONDS, TRUE, M))
		return

	playsound(src.loc, 'sound/items/pickgood1.ogg', 100, TRUE, -1)
	M.Paralyze(3 SECONDS)

	var/obj/item/clothing/neck/old_mask = M.get_item_by_slot(SLOT_NECK)
	if(old_mask)
		if(istype(old_mask, /obj/item/clothing/neck/roguetown/collar/prisoner))
			say("ERROR: UNLAWFUL SYSTEM TAMPERING DETECTED... ENGAGING SELF DESTRUCT...")
			sleep(1 SECONDS)
			explosion(src, light_impact_range = 1, flame_range = 1)
			M.dropItemToGround(old_mask, TRUE)
			qdel(src)
	else
		say("ANALYSIS COMPLETE. NO CURSED COLLAR FOUND. ABORT.")
		return

/obj/structure/chair/freedomchair/attack_right(mob/living/carbon/human/A)
	var/mob/living/carbon/human/M = null
	for(var/l in buckled_mobs)
		M = l
	if(!ismob(M))
		say("CANNOT BEGIN WITHOUT SUBJECT BUCKLED.")
		return
	if(!ishuman(M))
		say("NON-HUMAN ENTITY. ABORT. ABORT.")
		return
	if(!M.buckled)
		say("SUBJECT... NOT PROPERLY SECURED...")
		return
	if(!do_after(A, 5 SECONDS, TRUE, M))
		return

	playsound(src.loc, 'sound/items/pickgood1.ogg', 100, TRUE, -1)
	M.Paralyze(3 SECONDS)

	var/obj/item/clothing/neck/old_mask = M.get_item_by_slot(SLOT_NECK)
	if(old_mask)
		if(istype(old_mask, /obj/item/clothing/neck/roguetown/collar/prisoner))
			say("COLLAR DISCARDED. FREEDOM, AT LAST...")
			M.dropItemToGround(old_mask, TRUE)
			playsound(src.loc, 'sound/misc/chain_snap.ogg', 100, TRUE, -1)
			M.visible_message(span_warning("The collar's magic flares as it comes free, and [M] crumples, drained."))
			M.Unconscious(2 SECONDS)
			M.apply_status_effect(/datum/status_effect/debuff/devitalised)
			M.apply_status_effect(/datum/status_effect/debuff/permadeath)
			to_chat(M, span_userdanger("An otherworldly chill rolls through me. If I die before it passes, nothing will bring me back."))
	else
		say("ANALYSIS COMPLETE. NO CURSED COLLAR FOUND. ABORT.")
		return

/obj/structure/chair/arrestchair
	name = "CASTIFICO"
	desc = "A chair-shaped machine that collects bounties, for a greater reward, in exchange for a penalty that some might consider worse than death."
	icon = 'icons/roguetown/misc/machines.dmi'
	icon_state = "evilchair"
	blade_dulling = DULLING_BASH
	item_chair = null
	anchored = TRUE
	var/submission = TRUE
	/// BOUNTY_FACTION_* whose bounties this machine claims. An unbound machine claims nothing.
	var/bounty_faction
	max_integrity = 999999

/obj/structure/chair/arrestchair/crown
	name = "CROWN CASTIFICO"
	bounty_faction = BOUNTY_FACTION_CROWN

/obj/structure/chair/arrestchair/church
	name = "CHURCH CASTIFICO"
	bounty_faction = BOUNTY_FACTION_CHURCH

/obj/structure/chair/arrestchair/inquisition
	name = "INQUISITION CASTIFICO"
	bounty_faction = BOUNTY_FACTION_INQUISITION

/obj/structure/chair/arrestchair/get_mechanics_examine(mob/user)
	. = ..()
	if(!bounty_faction)
		. += span_warning("This CASTIFICO is bound to no faction, and claims no bounties.")
		return
	. += span_info("Buckle a bounty target to the chair, then right-click to process them.")
	. += span_info("This CASTIFICO only claims bounties posted by [get_bounty_faction_name(bounty_faction)].")
	. += span_info("If they have an active bounty, they will be fitted with a castifico collar whose effects scale with their bounty, and you will receive a reward.")
	. += span_info("The target can submit or resist. Resisting is fatal.")
	. += span_info("Outlaws cannot operate this machine.")

/obj/structure/chair/arrestchair/attack_right(mob/living/carbon/human/A)
	. = ..()
	submission = TRUE
	var/mob/living/carbon/human/M = null
	for(var/l in buckled_mobs)
		M = l
		if(HAS_TRAIT(A, TRAIT_OUTLAW)) // TRAIT_OUTLAW_NOFACE
			var/def_zone = "[(A.active_hand_index == 2) ? "r" : "l" ]_arm"
			playsound(A, 'sound/combat/hits/bladed/genstab (1).ogg', 100, FALSE, -1)
			loc.visible_message(span_warning("The castifico snaps at [A]'s hand!"))
			to_chat(A, span_danger("The machine wants YOU!"))
			A.fullscreen_redflash("redflash3")
			A.Stun(10)
			A.apply_damage(10, BRUTE, def_zone)
			A.emote("whimper")
			return
	if(!bounty_faction)
		say("This machine answers to no authority. Aborting...")
		playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
		return
	if(!ismob(M))
		say("Cannot begin skull structure analysis without a subject buckled to the Castifico.")
		playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
		return
	if(!ishuman(M))
		say("Subject is non-human entity. Aborting...")
		playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
		return
	if(!M.buckled)
		say("Subject is not properly secured for analysis.")
		playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
		return
	var/obj/item/bodypart/head/headcheck
	headcheck = M.get_bodypart(check_zone(BODY_ZONE_HEAD))
	if(!headcheck)
		say("Subject is missing cranium. Aborting...")
		playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
		return
	if(!do_after(A, 5 SECONDS, TRUE, M))
		return

	playsound(src.loc, 'sound/items/beartrap.ogg', 100, TRUE, -1)
	M.Paralyze(3 SECONDS)

	var/correct_head = FALSE
	var/reward_amount = 0

	for(var/datum/bounty/b as anything in GLOB.head_bounties)
		if(b.faction == bounty_faction && b.is_on(M.real_name))
			correct_head = TRUE
			reward_amount += b.amount
			GLOB.head_bounties -= b

	/// The full bounty sets the collar's strength, even when a dead subject halves the reward.
	var/collar_bounty_amount = reward_amount

	say(pick(list("Performing intra-cranial inspection...", "Analyzing skull structure...", "Commencing cephalic dissection...")))

	sleep(1 SECONDS)

	if(M.stat == DEAD)
		reward_amount = reward_amount / 2
		say("Subject is deceased. Rewarding half of posted bounty amount.")
		playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
		sleep(1 SECONDS)

	INVOKE_ASYNC(src, PROC_REF(giveup), M)
	say("Assessing value of lyfe...")
	sleep(10 SECONDS)

	var/list/headcrush = list('sound/combat/fracture/headcrush (2).ogg', 'sound/combat/fracture/headcrush (3).ogg', 'sound/combat/fracture/headcrush (4).ogg')
	playsound(src, pick_n_take(headcrush), 100, FALSE, -1)
	M.emote("scream")
	M.apply_damage(50, BRUTE, BODY_ZONE_HEAD, FALSE)
	sleep(1 SECONDS)
	playsound(src, pick(headcrush), 100, FALSE, -1)
	M.emote("agony")
	M.apply_damage(50, BRUTE, BODY_ZONE_HEAD, FALSE)

	sleep(2 SECONDS)

	if(correct_head)
		say("A bounty has been sated.")
		budget2change((reward_amount))

		var/obj/item/clothing/neck/old_mask = M.get_item_by_slot(SLOT_NECK)
		if(old_mask)
			M.dropItemToGround(old_mask, TRUE)
		var/obj/item/clothing/neck/roguetown/collar/prisoner/prisonmask = new(get_turf(M))
		prisonmask.issuing_faction = bounty_faction
		prisonmask.bounty_amount = collar_bounty_amount
		prisonmask.name = "[bounty_faction] castifico collar"
		M.equip_to_slot_or_del(prisonmask, SLOT_NECK, TRUE)
		playsound(src.loc, 'sound/items/beartrap.ogg', 100, TRUE, -1)
	else
		say("This skull carries no reward, you fool.")
		playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)

	if(!submission)
		if(M.Adjacent(src))
			say("Resistance detected...")
			src.Shake()
			var/obj/item/bodypart/head/victim_head = M.get_bodypart(BODY_ZONE_HEAD)
			message_admins("[M.real_name] was killed by the Excidium.")
			log_admin("[M.real_name] was killed by the Excidium.")
			playsound(src, 'sound/combat/vite.ogg', 100, FALSE, -1)
			victim_head.skeletonize()
			submission = TRUE
	else
		M.Unconscious(15 SECONDS)
		sleep(2 SECONDS)
		playsound(src, 'sound/combat/vite.ogg', 100, FALSE, -1)
	unbuckle_all_mobs()

/obj/structure/chair/arrestchair/proc/giveup(mob/living/carbon/human/M)
	if(alert(M, "Submit to the collar, or resist and die? You have 10 seconds to decide.", "CHOICE OF LYFE", "Submit", "Perish") == "Perish")
		message_admins("[M.real_name] chose to die to the Excidium.")
		log_admin("[M.real_name] opted to die to the Excidium.")
		if(M.Adjacent(src))	//No buffering this for later
			submission = FALSE

/obj/structure/chair/arrestchair/proc/budget2change(budget, mob/user, specify)
	var/turf/T
	if(!user || (!ismob(user)))
		T = get_turf(src)
	else
		T = get_turf(user)
	if(!budget || budget <= 0)
		return
	budget = floor(budget)
	var/type_to_put
	var/zenars_to_put
	if(specify)
		switch(specify)
			if("GOLD")
				zenars_to_put = budget/10
				type_to_put = /obj/item/roguecoin/gold
			if("SILVER")
				zenars_to_put = budget/5
				type_to_put = /obj/item/roguecoin/silver
			if("BRONZE")
				zenars_to_put = budget
				type_to_put = /obj/item/roguecoin/copper
	else
		var/highest_found = FALSE
		var/zenars = floor(budget/10)
		if(zenars)
			budget -= zenars * 10
			highest_found = TRUE
			type_to_put = /obj/item/roguecoin/gold
			zenars_to_put = zenars
		zenars = floor(budget/5)
		if(zenars)
			budget -= zenars * 5
			if(!highest_found)
				highest_found = TRUE
				type_to_put = /obj/item/roguecoin/silver
				zenars_to_put = zenars
			else
				new /obj/item/roguecoin/silver(T, zenars)
		if(budget >= 1)
			if(!highest_found)
				type_to_put = /obj/item/roguecoin/copper
				zenars_to_put = budget
			else
				new /obj/item/roguecoin/copper(T, budget)
	if(!type_to_put || zenars_to_put < 1)
		return
	new type_to_put(T, floor(zenars_to_put))
	playsound(T, 'sound/misc/coindispense.ogg', 100, FALSE, -1)

/// Single-use key that opens castifico collars issued by its faction.
/obj/item/castifico_key
	name = "key of absolution"
	desc = "A key issued by a faction of the realm, made to unlock that faction's castifico collars."
	icon = 'icons/roguetown/items/keys.dmi'
	icon_state = "castikey"
	dropshrink = 0.75
	w_class = WEIGHT_CLASS_TINY
	force = 0
	throwforce = 0
	slot_flags = ITEM_SLOT_HIP|ITEM_SLOT_MOUTH|ITEM_SLOT_NECK
	/// BOUNTY_FACTION_* whose collars this key opens.
	var/faction
	var/unlock_time = 4 SECONDS
	/// Verb for the "[user] begins [verb] [recipient]'s castifico collar" message.
	var/unlock_verb = "unlocking"

/obj/item/castifico_key/proc/set_faction(new_faction)
	faction = new_faction
	desc = "A key issued by [get_bounty_faction_issuer(faction)], made to unlock castifico collars bearing its markings."

/obj/item/castifico_key/get_mechanics_examine(mob/user)
	. = ..()
	. += unlock_info()

/// Mechanics lines describing which collars this key opens.
/obj/item/castifico_key/proc/unlock_info()
	return list(span_info("A single-use key for removing castifico collars. Use it on someone wearing a collar issued by [faction ? get_bounty_faction_issuer(faction) : "its faction"]."))

/obj/item/castifico_key/proc/can_unlock_collar(obj/item/clothing/neck/roguetown/collar/prisoner/collar)
	return faction && collar.issuing_faction == faction

/obj/item/castifico_key/proc/get_unlock_time(mob/user)
	return unlock_time

/obj/item/castifico_key/proc/play_unlock_sound(atom/target, silent_pick)
	playsound(target, pick('sound/items/pickgood1.ogg', 'sound/items/pickgood2.ogg'), silent_pick ? 2 : 5, TRUE)

/obj/item/castifico_key/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	. = ..()
	if(!proximity_flag)
		return

	var/mob/living/carbon/human/recipient
	var/obj/item/clothing/neck/roguetown/collar/prisoner/collar
	if(istype(target, /obj/item/clothing/neck/roguetown/collar/prisoner))
		collar = target
		if(ishuman(collar.loc))
			recipient = collar.loc
	else if(ishuman(target))
		recipient = target
		var/obj/item/neck_item = recipient.get_item_by_slot(SLOT_NECK)
		if(istype(neck_item, /obj/item/clothing/neck/roguetown/collar/prisoner))
			collar = neck_item
	if(!recipient || !collar || recipient.get_item_by_slot(SLOT_NECK) != collar)
		to_chat(user, span_warning("The castifico collar must be worn to unlock it."))
		return

	if(!can_unlock_collar(collar))
		to_chat(user, span_warning("This key cannot unlock a collar issued by another faction."))
		return

	var/unlock_duration = get_unlock_time(user)
	var/list/sound_timer_ids = list()
	var/silent_pick = HAS_TRAIT(user, TRAIT_SILENT_LOCKPICK)
	recipient.visible_message(span_warning("[user] begins [unlock_verb] [recipient]'s castifico collar..."))
	play_unlock_sound(recipient, silent_pick)
	for(var/sound_time = 3 SECONDS; sound_time < unlock_duration; sound_time += 3 SECONDS)
		sound_timer_ids += addtimer(CALLBACK(src, PROC_REF(play_unlock_sound), recipient, silent_pick), sound_time, TIMER_STOPPABLE)
	var/unlock_completed = do_after(user, unlock_duration, TRUE, recipient)
	for(var/timer_id in sound_timer_ids)
		deltimer(timer_id)
	if(!unlock_completed || QDELETED(src))
		return
	if(recipient.get_item_by_slot(SLOT_NECK) != collar || !can_unlock_collar(collar))
		to_chat(user, span_warning("The collar is no longer secured for unlocking."))
		return

	recipient.visible_message(span_notice("[user] uses [src] to unlock [recipient]'s collar. The key snaps in the lock and breaks."))
	playsound(recipient, 'sound/items/pickgood1.ogg', 75, TRUE)
	recipient.dropItemToGround(collar, TRUE)
	qdel(src)

/// Contraband lockpick that opens any castifico collar. Faster with lockpicking skill.
/obj/item/castifico_key/liberation
	name = "key of liberation"
	desc = "A profane instrument fashioned to undo the shackles of the condemned and downtrodden."
	icon_state = "liberkey"
	unlock_time = 25 SECONDS
	unlock_verb = "picking at"

/obj/item/castifico_key/liberation/unlock_info()
	return list(
		span_info("A single-use lockpick designed for removing castifico collars, regardless of the faction they belong to."),
		span_info("The lockpick makes noise while in use. Unlock speed scales with lockpicking skill."),
	)

/obj/item/castifico_key/liberation/can_unlock_collar(obj/item/clothing/neck/roguetown/collar/prisoner/collar)
	return TRUE

/obj/item/castifico_key/liberation/get_unlock_time(mob/user)
	var/pickskill = user.get_skill_level(/datum/skill/misc/lockpicking)
	var/picktime = max(6 SECONDS, unlock_time - pickskill * 3 SECONDS)
	if(HAS_TRAIT(user, TRAIT_GILDED_SIGHT))
		picktime = 1.5 SECONDS
	return picktime

/proc/has_bounty(mob/living/carbon/human/H)
	for (var/datum/bounty/existing_bounty in GLOB.head_bounties)
		if (existing_bounty.target == H.real_name)
			return TRUE

	return FALSE
