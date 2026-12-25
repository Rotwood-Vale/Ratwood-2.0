// Ported from Rivermist Hollow
/datum/component/bellyriding
	/// Who is currently attached to us?
	var/mob/living/carbon/human/current_victim = null
	/// How many steps until we try another interaction tick.
	var/steps_until_interaction = 4
	/// Last action we successfully ran, used to bias repeats that are still valid.
	var/last_action_type
	/// Action explicitly selected by the harness wearer. When unset, the harness uses its automatic rotation.
	var/selected_action_type
	/// Is our ability to do interactions enabled?
	var/enable_interactions = TRUE
	/// The action last announced, and when it may be announced again.
	var/announced_action_type
	COOLDOWN_DECLARE(message_cooldown)
	/// Action used to toggle automatic bellyriding interactions.
	var/datum/action/innate/toggle_bellyriding_interactions/stored_action = new

	// Stored visuals for the current victim so we can restore them.
	var/old_victim_layer
	var/matrix/old_victim_transform

	// Stored state so we can restore the wearer after we finish buckling.
	var/old_can_buckle
	var/old_buckle_requires_restraints
	var/old_max_buckled_mobs

	/// Wearer zones the strapped victim covers; head, neck and arms stay open.
	var/static/list/shielded_zones = list(BODY_ZONE_CHEST, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)

/// Degrees either side of the wearer's facing that the victim covers; adjacent diagonals count.
#define BELLYRIDING_FRONT_ARC 50
/// Degrees either side of a taur's flank that the victim covers; adjacent diagonals do not count.
#define BELLYRIDING_FLANK_ARC 40
/// How long an unchanged action stays quiet.
#define BELLYRIDING_MESSAGE_DELAY (10 SECONDS)

/// Nearby players who have bellyriding content off, to leave out of its messages.
/proc/bellyride_hidden_from(atom/source)
	. = list()
	for(var/mob/viewer in hearers(DEFAULT_MESSAGE_RANGE, source))
		if(viewer.client?.prefs && !viewer.client.prefs.bellyriding_content)
			. += viewer

/datum/component/bellyriding/Initialize(atom/movable/buckle_relay)
	if(!ishuman(parent) || !istype(buckle_relay))
		return COMPONENT_INCOMPATIBLE

	RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(on_step))
	RegisterSignal(parent, COMSIG_ATOM_DIR_CHANGE, PROC_REF(update_visuals))
	RegisterSignal(parent, COMSIG_MOVABLE_UNBUCKLE, PROC_REF(on_any_unbuckle))

/datum/component/bellyriding/Destroy(force)
	unbuckle_victim()
	QDEL_NULL(stored_action)
	return ..()

/datum/component/bellyriding/proc/on_step(datum/_source)
	SIGNAL_HANDLER

	if(!current_victim)
		return

	steps_until_interaction -= 1
	if(steps_until_interaction <= 0)
		steps_until_interaction = initial(steps_until_interaction)
		addtimer(CALLBACK(src, PROC_REF(maybe_do_interaction)), 0)
	update_visuals()

/datum/component/bellyriding/proc/try_buckle_victim(mob/living/carbon/human/victim, mob/user)
	set waitfor = FALSE

	var/mob/living/carbon/human/wearer = parent
	if(!istype(wearer) || !istype(victim) || user.doing)
		return
	if(current_victim)
		to_chat(user, span_warning("There's already someone strapped to the harness."))
		return
	if(!victim.handcuffed || !victim.legcuffed)
		to_chat(user, span_warning("[victim] needs to be both handcuffed and legcuffed first!"))
		return
	if(victim.mob_size > wearer.mob_size)
		to_chat(user, span_warning("[victim] is too large for you to strap down like this!"))
		return

	store_old_state(victim)
	if(!can_buckle(victim, user))
		restore_old_state(victim)
		return

	var/torturer_message = span_warning("You start fastening [victim] to your harness...")
	var/victim_message = span_warning("[wearer] starts fastening you to [wearer.p_their()] harness!")
	var/observer_message = span_warning("[wearer] starts fastening [victim] to [wearer.p_their()] harness!")

	user.visible_message(observer_message, torturer_message, ignored_mobs = bellyride_hidden_from(user) + victim)
	to_chat(victim, victim_message)

	if(!do_after(user, 3 SECONDS, target = victim) || !can_buckle(victim, user))
		restore_old_state(victim)
		return

	strap_victim(victim)

/// Buckles a restrained victim to the harness at once. Call store_old_state() first.
/datum/component/bellyriding/proc/strap_victim(mob/living/carbon/human/victim)
	var/mob/living/carbon/human/wearer = parent
	// The harness owns this passenger's pose and movement, not the riding component.
	ADD_TRAIT(victim, TRAIT_BELLYRIDER, REF(src))
	if(!wearer.buckle_mob(victim, force = TRUE, check_loc = FALSE))
		restore_old_state(victim)
		return FALSE

	if(victim.buckled != wearer)
		restore_old_state(victim)
		return FALSE

	stored_action.Grant(wearer)
	if(!wearer.get_taur_tail())
		wearer.add_movespeed_modifier(MOVESPEED_ID_BELLYRIDE, multiplicative_slowdown = 0.8)
	current_victim = victim
	RegisterSignal(current_victim, COMSIG_PARENT_QDELETING, PROC_REF(on_victim_deleted))
	update_visuals()
	return TRUE

/// Returns the victim when a hit from source, aimed at zone, lands on them instead of the wearer.
/datum/component/bellyriding/proc/get_shield(atom/source, zone)
	var/mob/living/carbon/human/wearer = parent
	if(QDELETED(current_victim) || current_victim.stat == DEAD || current_victim.buckled != wearer)
		return null
	if(!source || source == wearer || source == current_victim)
		return null
	if(!(check_zone(zone) in shielded_zones))
		return null

	var/turf/wearer_turf = get_turf(wearer)
	var/turf/source_turf = get_turf(source)
	if(!wearer_turf || !source_turf || wearer_turf == source_turf)
		return null

	var/offset = abs(closer_angle_difference(dir2angle(wearer.dir), Get_Angle(wearer_turf, source_turf)))
	// A taur carries the victim under the belly, so it guards the flanks instead of the front.
	var/obj/item/bodypart/taur/taur_body = wearer.get_taur_tail()
	if(taur_body?.bellyride_quadruped)
		if(abs(offset - 90) >= BELLYRIDING_FLANK_ARC)
			return null
	else if(offset >= BELLYRIDING_FRONT_ARC)
		return null
	return current_victim

/datum/component/bellyriding/proc/try_unbuckle_victim(mob/living/carbon/human/user)
	set waitfor = FALSE

	if(!current_victim || user.doing)
		return

	var/mob/living/carbon/human/wearer = parent

	var/torturer_message = span_warning("You begin unfastening [current_victim] from your harness...")
	var/victim_message = span_warning("[wearer] starts unfastening you from [wearer.p_their()] harness.")
	var/observer_message = span_warning("[wearer] starts unfastening [current_victim] from [wearer.p_their()] harness.")

	user.visible_message(observer_message, torturer_message, ignored_mobs = bellyride_hidden_from(user) + current_victim)
	to_chat(current_victim, victim_message)

	if(!do_after(user, 3 SECONDS, target = current_victim))
		return

	unbuckle_victim()

/datum/component/bellyriding/proc/unbuckle_victim(skip_unbuckle = FALSE)
	if(!current_victim)
		return

	var/mob/living/carbon/human/wearer = parent
	var/mob/living/carbon/human/victim = current_victim
	current_victim = null
	last_action_type = null
	selected_action_type = null
	announced_action_type = null

	if(!skip_unbuckle && victim && victim.buckled == wearer)
		wearer.unbuckle_mob(victim, TRUE)

	restore_old_state(victim)
	wearer.remove_movespeed_modifier(MOVESPEED_ID_BELLYRIDE)
	stored_action.Remove(wearer)

	if(victim && !QDELETED(victim))
		victim.reset_offsets("bellyride")
		UnregisterSignal(victim, COMSIG_PARENT_QDELETING)
		INVOKE_ASYNC(victim, TYPE_PROC_REF(/mob/living, Knockdown), 0.1 SECONDS, TRUE)

/datum/component/bellyriding/proc/store_old_state(mob/living/carbon/human/victim)
	var/mob/living/carbon/human/wearer = parent
	old_can_buckle = wearer.can_buckle
	old_buckle_requires_restraints = wearer.buckle_requires_restraints
	old_max_buckled_mobs = wearer.max_buckled_mobs
	wearer.can_buckle = TRUE
	wearer.buckle_requires_restraints = TRUE
	wearer.max_buckled_mobs = max(wearer.max_buckled_mobs + 1, 1)
	if(victim)
		old_victim_layer = victim.layer
		old_victim_transform = matrix(victim.transform)
		old_victim_transform.Turn(-victim.lying_prev) // save them upright

/datum/component/bellyriding/proc/restore_old_state(mob/living/carbon/human/victim)
	if(victim)
		REMOVE_TRAIT(victim, TRAIT_BELLYRIDER, REF(src))
	var/mob/living/carbon/human/wearer = parent
	wearer.can_buckle = old_can_buckle
	wearer.buckle_requires_restraints = old_buckle_requires_restraints
	if(!isnull(old_max_buckled_mobs))
		wearer.max_buckled_mobs = old_max_buckled_mobs
	old_max_buckled_mobs = null
	if(victim && !isnull(old_victim_layer))
		victim.layer = old_victim_layer
	if(victim)
		restore_victim_transform(victim)
	old_victim_layer = null
	old_victim_transform = null

/datum/component/bellyriding/proc/restore_victim_transform(mob/living/carbon/human/victim)
	if(!victim)
		return
	victim.transform = old_victim_transform ? matrix(old_victim_transform) : null

/datum/component/bellyriding/proc/can_buckle(mob/living/carbon/human/victim, mob/user)
	var/mob/living/carbon/human/wearer = parent
	if(!istype(victim) || victim == wearer)
		return FALSE
	for(var/mob/living/carbon/human/participant as anything in list(wearer, victim, user))
		if(participant.client?.prefs && !participant.client.prefs.bellyriding_content)
			to_chat(user, span_warning("[participant == user ? "You have" : "[participant] has"] bellyriding content disabled."))
			return FALSE

	if(current_victim)
		to_chat(user, span_warning("There's already someone strapped to the harness."))
		return FALSE
	if(!victim.handcuffed || !victim.legcuffed)
		to_chat(user, span_warning("[victim] needs to be both handcuffed and legcuffed first!"))
		return FALSE
	if(victim.mob_size > wearer.mob_size)
		to_chat(user, span_warning("[victim] is too large for you to strap down like this!"))
		return FALSE

	return TRUE

/datum/component/bellyriding/proc/start_victim_escape(mob/living/carbon/human/victim)
	if(!istype(victim) || victim != current_victim || victim.buckled != parent || victim.doing)
		return
	INVOKE_ASYNC(victim, TYPE_PROC_REF(/mob/living, resist_buckle))

/datum/component/bellyriding/proc/erp_allowed()
	var/mob/living/carbon/human/wearer = parent
	if(!current_victim || !wearer.can_do_sex())
		return FALSE
	if(!wearer.client?.prefs?.bellyriding_content || !current_victim.client?.prefs?.bellyriding_content)
		return FALSE
	return wearer.client.prefs.sexable && current_victim.client.prefs.sexable

/datum/component/bellyriding/proc/set_selected_action(action_type, mob/user)
	if(action_type && !ispath(action_type, /datum/sex_action/bellyriding))
		return FALSE

	selected_action_type = action_type
	last_action_type = action_type
	if(!user)
		return TRUE

	if(action_type)
		var/datum/sex_action/action = SEX_ACTION(action_type)
		to_chat(user, span_notice("You adjust the harness for [action?.name || "automatic bellyriding"]."))
	else
		to_chat(user, span_notice("You let the harness choose bellyriding actions automatically."))
	return TRUE

/datum/component/bellyriding/proc/update_visuals()
	if(!current_victim)
		return

	var/mob/living/carbon/human/wearer = parent
	if(QDELETED(current_victim) || current_victim.buckled != wearer)
		unbuckle_victim(TRUE)
		return

	var/obj/item/bodypart/taur/taur_body = wearer.get_taur_tail()
	var/taur_mount = taur_body?.bellyride_quadruped

	current_victim.setDir(wearer.dir)
	restore_victim_transform(current_victim)

	var/x_offset = 0
	var/y_offset = 0
	if(taur_mount)
		var/taur_x_offset = 10
		var/taur_y_offset = 18
		y_offset = taur_body.bellyride_victim_y_offset

		var/matrix/taur_transform = current_victim.transform ? matrix(current_victim.transform) : matrix()
		taur_transform.Scale(0.8)

		switch(wearer.dir)
			if(EAST)
				x_offset = -taur_x_offset
				y_offset -= taur_y_offset
				taur_transform.Turn(80)
			if(WEST)
				x_offset = taur_x_offset
				y_offset -= taur_y_offset
				taur_transform.Turn(-80)
			if(NORTH, SOUTH)
				y_offset -= taur_y_offset

		current_victim.transform = taur_transform
		current_victim.layer = wearer.layer + 0.01 // over the taur sprite, so they stay visible
	else
		switch(wearer.dir)
			if(EAST)
				x_offset = 10
				y_offset = -2
			if(WEST)
				x_offset = -10
				y_offset = -2
			if(NORTH)
				y_offset = 10
			if(SOUTH)
				y_offset = -10

		var/base_layer = max(wearer.layer, ABOVE_MOB_LAYER)
		var/layer_offset = (wearer.dir == SOUTH) ? 0.1 : 0.05
		current_victim.layer = base_layer + layer_offset

	current_victim.set_mob_offsets("bellyride", _x = x_offset, _y = y_offset)

/datum/component/bellyriding/proc/maybe_do_interaction()
	var/mob/living/carbon/human/wearer = parent
	if(!current_victim || wearer.stat != CONSCIOUS || !enable_interactions || !erp_allowed())
		return
	if(current_victim.buckled != wearer)
		unbuckle_victim(TRUE)
		return

	if(!wearer.getorganslot(ORGAN_SLOT_PENIS))
		return

	// Leave the wearer's own panel action alone.
	if(!wearer.sexcon || !current_victim.sexcon || wearer.sexcon.current_action)
		return

	wearer.sexcon.update_all_accessible_body_zones()
	current_victim.sexcon.update_all_accessible_body_zones()

	if(selected_action_type)
		var/datum/sex_action/selected_action = SEX_ACTION(selected_action_type)
		if(selected_action && selected_action.can_perform(wearer, current_victim))
			last_action_type = selected_action_type
			goto perform_chosen_action

	var/fallback_action_type = /datum/sex_action/bellyriding/frot
	var/datum/sex_action/fallback_action = SEX_ACTION(fallback_action_type)
	if(!fallback_action || !fallback_action.can_perform(wearer, current_victim))
		fallback_action_type = /datum/sex_action/bellyriding/groin_rub

	var/datum/sex_action/previous_action = SEX_ACTION(last_action_type)
	if(isnull(last_action_type) || !previous_action || !previous_action.can_perform(wearer, current_victim))
		last_action_type = fallback_action_type
		goto perform_chosen_action

	if(last_action_type == fallback_action_type)
		if(prob(80))
			goto perform_chosen_action

		var/list/possible_actions = list(/datum/sex_action/bellyriding/anal, /datum/sex_action/bellyriding/vaginal)
		shuffle_inplace(possible_actions)
		for(var/candidate_type in possible_actions)
			var/datum/sex_action/candidate = SEX_ACTION(candidate_type)
			if(candidate && candidate.can_perform(wearer, current_victim))
				last_action_type = candidate_type
				break

		goto perform_chosen_action

	else if(prob(0.5))
		var/obj/item/organ/penis/penis = wearer.getorganslot(ORGAN_SLOT_PENIS)
		var/penis_name = "cock"
		if(penis)
			penis_name = penis.name
		wearer.visible_message(
			span_love("[wearer]'s [penis_name] slips out of [current_victim]'s orifice!"),
			span_love("Your [penis_name] slips out of [current_victim]'s hole!"),
			ignored_mobs = bellyride_hidden_from(wearer) + current_victim
		)
		to_chat(current_victim, span_love("[wearer]'s [penis_name] slips out of your hole!"))
		playsound(current_victim, pick('sound/vo/kiss (1).ogg', 'sound/vo/kiss (2).ogg'), 50, TRUE, -6)
		last_action_type = null
		return

	perform_chosen_action:
	var/datum/sex_action/chosen_action = SEX_ACTION(last_action_type)
	if(chosen_action && chosen_action.can_perform(wearer, current_victim) && wearer.stamina_add(chosen_action.stamina_cost))
		var/announce = last_action_type != announced_action_type || COOLDOWN_FINISHED(src, message_cooldown)
		if(announce)
			announced_action_type = last_action_type
			COOLDOWN_START(src, message_cooldown, BELLYRIDING_MESSAGE_DELAY)
		var/was_suppressed = wearer.sexcon.suppress_action_messages
		wearer.sexcon.suppress_action_messages = !announce
		// The message is sent before the action first sleeps, so the flag can be restored right away.
		INVOKE_ASYNC(chosen_action, TYPE_PROC_REF(/datum/sex_action, on_perform), wearer, current_victim)
		wearer.sexcon.suppress_action_messages = was_suppressed

/datum/component/bellyriding/proc/on_any_unbuckle(datum/source, atom/movable/M, force)
	if(M == current_victim)
		addtimer(CALLBACK(src, PROC_REF(unbuckle_victim), TRUE), 0)

/datum/component/bellyriding/proc/on_victim_deleted(datum/_source)
	SIGNAL_HANDLER
	unbuckle_victim(TRUE)

/datum/action/innate/toggle_bellyriding_interactions
	name = "Toggle Bellyriding Interactions"
	desc = "Toggle whether to actually perform bellyriding interactions on your victim or not."
	button_icon = 'icons/mob/actions/roguespells.dmi'
	button_icon_state = "shieldsparkles"
	active = TRUE

/datum/action/innate/toggle_bellyriding_interactions/Activate()
	var/datum/component/bellyriding/comp = owner.GetComponent(/datum/component/bellyriding)
	if(!comp)
		return
	comp.enable_interactions = TRUE
	active = TRUE
	build_all_button_icons(UPDATE_BUTTON_BACKGROUND)

	if(comp.erp_allowed())
		to_chat(comp.current_victim, span_notice("[owner] repositions you, your rear pressing against [owner.p_their()] eager cock.. Oh no."))
		to_chat(owner, span_notice("You reposition [comp.current_victim] to rest against your eager cock."))

/datum/action/innate/toggle_bellyriding_interactions/Deactivate()
	var/datum/component/bellyriding/comp = owner.GetComponent(/datum/component/bellyriding)
	if(!comp)
		return
	comp.enable_interactions = FALSE
	active = FALSE
	build_all_button_icons(UPDATE_BUTTON_BACKGROUND)

	if(comp.erp_allowed())
		to_chat(comp.current_victim, span_notice("[owner] moves you out of [owner.p_their()] cock's way.. relief at last."))
		to_chat(owner, span_notice("You move [comp.current_victim] out of your cock's way.. for now."))

/// Returns the bellyride victim who takes this hit, and announces it; null when the wearer takes it.
/mob/living/carbon/human/proc/bellyride_shield_for(atom/source, zone)
	var/datum/component/bellyriding/belly_comp = GetComponent(/datum/component/bellyriding)
	var/mob/living/carbon/human/shield = belly_comp?.get_shield(source, zone)
	if(shield)
		shield.visible_message(span_warning("[shield] takes the hit meant for [src]!"), span_userdanger("I take the hit meant for [src]!"))
	return shield

/// Returns the mount this mob rides; a victim strapped into the mount's harness rides nothing.
/mob/living/carbon/human/proc/get_pony_mount()
	var/mob/living/carbon/human/mount = buckled
	if(!istype(mount) || !HAS_TRAIT(mount, TRAIT_PONYGIRL_RIDEABLE))
		return null
	var/datum/component/bellyriding/belly_comp = mount.GetComponent(/datum/component/bellyriding)
	if(belly_comp?.current_victim == src)
		return null
	return mount

#undef BELLYRIDING_FRONT_ARC
#undef BELLYRIDING_FLANK_ARC
#undef BELLYRIDING_MESSAGE_DELAY
