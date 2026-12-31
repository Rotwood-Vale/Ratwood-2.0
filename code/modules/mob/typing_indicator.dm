/// state = overlay/image/object/type/whatever add_overlay will accept
GLOBAL_LIST_EMPTY(typing_indicator_overlays)

/// Fetches the typing indicator we'll use from GLOB.typing_indicator_overlays
/mob/proc/get_indicator_overlay(state)
	. = GLOB.typing_indicator_overlays[state]
	if(.)
		return
	// doesn't exist, make it and cache it
	if(ispath(state))
		. = GLOB.typing_indicator_overlays[state] = state
	// We only support paths for now because anything else isn't necessary yet.


/// Gets the state we will use for typing indicators. Defaults to src.typing_indicator_state
/mob/proc/get_typing_indicator_icon_state()
	return typing_indicator_state

/// Generates the mutable appearance for typing indicator. Should prevent stuck overlays.
/mob/proc/generate_typing_indicator()
	var/state = get_typing_indicator_icon_state()
	if(ispath(state))
		var/atom/thing = new state(null)
		var/mutable_appearance/generated = new(thing)
		generated.plane = FULLSCREEN_PLANE
		return generated
	else
		CRASH("Unsupported typing indicator state: [state]")

/**
 * Displays typing indicator.
 * @param timeout_override - Sets how long until this will disappear on its own without the user finishing their message or logging out. Defaults to src.typing_indicator_timeout
 * @param state_override - Sets the state that we will fetch. Defaults to src.get_typing_indicator_icon_state()
 * @param force - shows even if src.typing_indcator_enabled is FALSE.
 */
/mob/proc/display_typing_indicator(timeout_override = TYPING_INDICATOR_TIMEOUT, state_override = generate_typing_indicator(), force = FALSE)
	if(((!typing_indicator_enabled || (stat != CONSCIOUS)) && !force) || typing_indicator_current)
		return
	typing_indicator_current = state_override
	// panel context only, like its stop below. On disk it would bury the combat an admin is grepping for
	log_message("started typing", LOG_ATTACK, log_globally = FALSE)
	add_overlay(state_override)
	update_vision_cone()
	// The blind cannot see the overlay under their darkness, so they are given their own copy of it above.
	for(var/mob/living/blind_watcher in get_hearers_in_view(world.view, src))
		if(blind_watcher != src && HAS_TRAIT(blind_watcher, TRAIT_BLIND_SENSES))
			SEND_SIGNAL(blind_watcher, COMSIG_MOB_SENSE_TYPING, src, state_override)
	typing_indicator_timerid = addtimer(CALLBACK(src, PROC_REF(clear_typing_indicator), "timed out"), timeout_override, TIMER_STOPPABLE)

/**
 * Removes typing indicator. reason, if given, is appended to the stopped typing log entry.
 */
/mob/proc/clear_typing_indicator(reason)
	if(typing_indicator_current)
		log_message("stopped typing[reason ? " ([reason])" : ""]", LOG_ATTACK, log_globally = FALSE)
		SEND_SIGNAL(src, COMSIG_MOB_TYPING_INDICATOR_CLEARED)
	cut_overlay(typing_indicator_current)
	update_vision_cone()
	typing_indicator_current = null
	if(typing_indicator_timerid)
		deltimer(typing_indicator_timerid)
		typing_indicator_timerid = null

/// Default typing indicator
/obj/effect/overlay/typing_indicator
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	icon = 'icons/mob/typing_indicator.dmi'
	icon_state = "default0"
	appearance_flags = RESET_COLOR | TILE_BOUND | PIXEL_SCALE
	layer = HUD_LAYER
	plane = FULLSCREEN_PLANE
	alpha = 175
