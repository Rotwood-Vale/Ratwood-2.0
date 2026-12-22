// Portal actions: the holder of a portal light reaches the wearer of the linked portal panties at any distance.
// The wearer never learns who is on the other side, and bystanders only see the light and the twitching.
// Ported from Rivermist Hollow (sheetofseaweed/Rivermist-Hollow-Vanderlin), rewritten for this sexcon.

#define PORTAL_TWITCH_COOLDOWN (20 SECONDS)
#define PORTAL_TWITCH_RANGE 3

/// TRUE while this person is either end of a portal action or a portal knot, so lines bystanders would see stay private.
/datum/sex_controller/proc/in_portal_action()
	if(knot_portal_light) // still set while the knot comes out, after the holder may have stopped acting
		return TRUE
	var/datum/sex_action/action = current_action ? SEX_ACTION(current_action) : null
	if(action?.remote_action)
		return TRUE
	var/mob/living/carbon/human/wearer = user
	if(!istype(wearer))
		return FALSE
	var/mob/living/carbon/human/holder = wearer.get_worn_portal_panties()?.linked_light?.get_holder()
	if(holder?.sexcon.target != wearer || !holder.sexcon.current_action)
		return FALSE
	var/datum/sex_action/holder_action = SEX_ACTION(holder.sexcon.current_action)
	return holder_action?.remote_action

/// A climax line for bystanders, or private_msg to the climaxer alone during a portal action.
/datum/sex_controller/proc/climax_message(public_msg, private_msg)
	if(in_portal_action())
		to_chat(user, span_love(private_msg))
		return
	user.visible_message(span_love(public_msg), vision_distance = (suppress_moan ? 1 : DEFAULT_MESSAGE_RANGE))

/datum/sex_action/portal
	abstract_type = /datum/sex_action/portal
	check_same_tile = FALSE
	aggro_grab_instead_same_tile = FALSE
	remote_action = TRUE
	/// Whether the holder can do this to themselves while wearing the panties.
	var/allow_self = TRUE
	/// Hand actions need the hand not holding the light to be free.
	var/needs_free_hand = FALSE
	/// Whose climax ends the act when "until finished" is set: the wearer's, or else the holder's.
	var/finishes_on_wearer_climax = TRUE
	/// What people near the holder see in place of the act.
	var/holder_vague_text = "fiddles with a pulsing portal light."
	/// What people right beside the wearer see now and then.
	var/twitch_text = "twitches, hips jerking at some unseen touch."

/// The focus of the light in the user's active hand, if it opens onto the target's part this action uses.
/datum/sex_action/portal/proc/get_open_focus(mob/living/carbon/human/user, mob/living/carbon/human/target)
	var/obj/item/portal_light/light = user?.get_active_held_item()
	if(!istype(light) || !target || light.get_wearer() != target)
		return null
	if(!user.wants_portal_devices() || !target.wants_portal_devices())
		return null
	var/datum/portal_focus/focus = light.linked_underwear.focus
	if(focus.part != target_sex_part || !focus.available_on(target))
		return null
	return focus

/datum/sex_action/portal/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(user == target && !allow_self)
		return FALSE
	if(!get_open_focus(user, target))
		return FALSE
	// The holder's own parts must exist; chastity and clothing only grey the action out.
	if((user_sex_part & SEX_PART_COCK) && !user.getorganslot(ORGAN_SLOT_PENIS))
		return FALSE
	if((user_sex_part & SEX_PART_CUNT) && !user.getorganslot(ORGAN_SLOT_VAGINA))
		return FALSE
	return TRUE

/datum/sex_action/portal/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(user == target && !allow_self)
		return FALSE
	var/datum/portal_focus/focus = get_open_focus(user, target)
	if(!focus || focus.is_blocked(target, target_needs_functional))
		return FALSE
	if(needs_free_hand && user.get_inactive_held_item())
		return FALSE
	// The holder's side is ordinary: their own part has to be reachable and free.
	return user_parts_are_accessible(user, target)

/datum/sex_action/portal/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!get_open_focus(user, target))
		return TRUE
	var/mob/living/carbon/human/finisher = finishes_on_wearer_climax ? target : user
	return finisher.sexcon.finished_check()

/**
 * The wearer's passive climax during a portal action. Whatever comes from the part inside the portal
 * (their cock, or their cunt when they have no cock) spills out at the holder's end, with private lines.
 */
/datum/sex_action/portal/proc/portal_wearer_passive(mob/living/carbon/human/user, mob/living/carbon/human/target, mob/living/carbon/human/splashed = null)
	var/through_portal = target_sex_part == SEX_PART_COCK || (target_sex_part == SEX_PART_CUNT && !target.getorganslot(ORGAN_SLOT_PENIS))
	target.sexcon.handle_passive_ejaculation(splashed, portal_holder = through_portal ? user : null)

/// Sends one line to the holder and one to the wearer. Someone using it on themselves gets self_msg, or the holder line.
/datum/sex_action/portal/proc/portal_tell(mob/living/carbon/human/user, mob/living/carbon/human/target, holder_msg, wearer_msg, self_msg)
	if(user == target)
		to_chat(user, self_msg || holder_msg)
		return
	if(holder_msg)
		to_chat(user, holder_msg)
	if(wearer_msg)
		to_chat(target, wearer_msg)

/// The per-cycle action lines, which follow the sexcon's repeat suppression.
/datum/sex_action/portal/proc/portal_action_message(mob/living/carbon/human/user, mob/living/carbon/human/target, holder_msg, wearer_msg, self_msg)
	if(user.sexcon.suppress_action_messages)
		return
	var/force_adjective = user.sexcon.get_generic_force_adjective(is_stealth = user.sexcon.do_subtle_action)
	portal_tell(user, target, \
		user.sexcon.spanify_force(replacetext(holder_msg, "%FORCE%", force_adjective)), \
		user.sexcon.spanify_force(replacetext(wearer_msg, "%FORCE%", force_adjective)), \
		user.sexcon.spanify_force(replacetext(self_msg, "%FORCE%", force_adjective)))
	portal_holder_vague(user, target)

/// The vague line people around the holder see.
/datum/sex_action/portal/proc/portal_holder_vague(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!holder_vague_text)
		return
	var/range = user.sexcon.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE
	user.visible_message(span_notice("[user] [holder_vague_text]"), vision_distance = range, ignored_mobs = portal_unseen_by(user, range, list(user, target)))

/// ignored_mobs for a bystander line: the two ends, plus everyone in range with portal devices off.
/datum/sex_action/portal/proc/portal_unseen_by(atom/center, range, list/ends)
	. = ends
	for(var/mob/viewer in hearers(range, center))
		if(!viewer.wants_portal_devices())
			. |= viewer

/// Now and then, people right beside the wearer notice them twitch.
/datum/sex_action/portal/proc/portal_twitch(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(user == target || !twitch_text)
		return
	if(user.sexcon.do_subtle_action)
		return
	var/obj/item/undies/portal/panties = target.get_worn_portal_panties()
	if(!panties || world.time < panties.next_twitch)
		return
	panties.next_twitch = world.time + PORTAL_TWITCH_COOLDOWN
	target.visible_message(span_notice("[target] [twitch_text]"), vision_distance = PORTAL_TWITCH_RANGE, ignored_mobs = portal_unseen_by(target, PORTAL_TWITCH_RANGE, list(user, target)))

#undef PORTAL_TWITCH_COOLDOWN
#undef PORTAL_TWITCH_RANGE
