/// How long the lobby menu takes to slide away or back
#define LOBBY_SLIDE_TIME (0.4 SECONDS)
/// How far the lobby menu slides up, which leaves only the collapse button on screen
#define LOBBY_SLIDE_DISTANCE 290
#define LOBBY_COLLAPSE_LAYER HUD_LAYER
#define LOBBY_BACKGROUND_LAYER (HUD_LAYER + 0.1)
#define LOBBY_BUTTON_LAYER (HUD_LAYER + 0.2)

/// The menu over the title screen
/datum/hud/new_player
	/// Whether the menu has been slid off the screen
	var/lobby_collapsed = FALSE

/datum/hud/new_player/New(mob/owner)
	..()
	var/atom/movable/screen/lobby/background = new(null, src)
	background.hud = src
	static_inventory += background
	for(var/button_type in subtypesof(/atom/movable/screen/lobby/button))
		var/atom/movable/screen/lobby/button/button = new button_type(null, src)
		button.hud = src
		button.update_button(owner)
		static_inventory += button
	RegisterSignal(SSatoms, COMSIG_SUBSYSTEM_POST_INITIALIZE, PROC_REF(update_buttons))

/// Updates every button to the state of the round and the player. Also called once the map has loaded, as SSlobbymenu does not run until later
/datum/hud/new_player/proc/update_buttons()
	SIGNAL_HANDLER
	for(var/atom/movable/screen/lobby/button/button in static_inventory)
		button.update_button(mymob)

/// Slides the menu off the screen or back
/datum/hud/new_player/proc/toggle_collapsed()
	lobby_collapsed = !lobby_collapsed
	var/matrix/position = matrix()
	if(lobby_collapsed)
		position.Translate(0, LOBBY_SLIDE_DISTANCE)
	for(var/atom/movable/screen/lobby/part in static_inventory)
		animate(part, transform = position, time = LOBBY_SLIDE_TIME, easing = CUBIC_EASING|EASE_IN|EASE_OUT)
	update_buttons()

/// The panel behind the lobby buttons
/atom/movable/screen/lobby
	icon = 'icons/hud/lobby/background.dmi'
	icon_state = "background"
	layer = LOBBY_BACKGROUND_LAYER
	screen_loc = "WEST:10,TOP:10"
	alpha = 150
	nomouseover = TRUE

/// A button of the lobby menu. Its icon has the states "[button_state]", "[button_state]_highlighted" and "[button_state]_pressed"
/atom/movable/screen/lobby/button
	icon = 'icons/hud/lobby/buttons.dmi'
	layer = LOBBY_BUTTON_LAYER
	alpha = 210
	/// The icon state while the button is neither hovered over nor pressed
	var/button_state
	/// Whether the button can be clicked
	var/enabled = TRUE
	/// Whether the mouse is over the button
	var/highlighted = FALSE

/// Sets the look of the button from the state of the round and the player
/atom/movable/screen/lobby/button/proc/update_button(mob/dead/new_player/player)
	enabled = !get_lock_reason(player)
	mouse_over_pointer = enabled ? MOUSE_HAND_POINTER : MOUSE_INACTIVE_POINTER
	icon_state = highlighted && enabled ? "[button_state]_highlighted" : button_state
	alpha = enabled ? initial(alpha) : 90

/// Returns why the button can't be used now, as told to the player, or null if it can
/atom/movable/screen/lobby/button/proc/get_lock_reason(mob/dead/new_player/player)
	return null

/// Shows and sounds that the button was pressed, as soon as the mouse button goes down. What it does waits for the click
/atom/movable/screen/lobby/button/proc/press_down(mob/dead/new_player/player)
	if(player.spawning || !allow_click_from(player))
		return
	update_button(player)
	if(!enabled)
		return
	flick("[button_state]_pressed", src)
	player.playsound_local(null, 'sound/menu/button_press.ogg', 50, TRUE)

/// Shows and sounds that the button did nothing
/atom/movable/screen/lobby/button/proc/refuse(mob/dead/new_player/player)
	player.playsound_local(null, 'sound/misc/fail.ogg', 30, TRUE)
	color = "#ff5050"
	animate(src, color = "#ffffff", time = 0.4 SECONDS, flags = ANIMATION_PARALLEL)

/// Does what the button is for
/atom/movable/screen/lobby/button/proc/on_pressed(mob/dead/new_player/player)
	return

/atom/movable/screen/lobby/button/handle_click(location, control, params)
	var/mob/dead/new_player/player = usr
	if(!istype(player) || player.spawning)
		return FALSE
	update_button(player)
	if(!enabled)
		to_chat(player, span_warning(get_lock_reason(player)))
		refuse(player)
		return FALSE
	on_pressed(player)
	if(!QDELETED(src))
		update_button(player)
	return TRUE

/atom/movable/screen/lobby/button/MouseEntered(location, control, params)
	. = ..()
	highlighted = TRUE
	update_button(hud?.mymob)

/atom/movable/screen/lobby/button/MouseExited(params)
	. = ..()
	highlighted = FALSE
	update_button(hud?.mymob)

/// Opens the character in the preferences window, or hides it again
/atom/movable/screen/lobby/button/character
	name = "Character"
	icon = 'icons/hud/lobby/character_sheet.dmi'
	button_state = "character_sheet"
	screen_loc = "WEST:19,TOP:-10"

/atom/movable/screen/lobby/button/character/get_lock_reason(mob/dead/new_player/player)
	return SSatoms.initialized == INITIALIZATION_INNEW_REGULAR ? null : "The game is still loading. This opens once it is done."

/atom/movable/screen/lobby/button/character/on_pressed(mob/dead/new_player/player)
	player.client.prefs.toggle_preferences_window(player, "character")

/// Readies the player before the round, and joins it once it has started
/atom/movable/screen/lobby/button/play
	name = "Ready"
	button_state = "not_ready"
	screen_loc = "WEST:20,TOP:-68"

/atom/movable/screen/lobby/button/play/update_button(mob/dead/new_player/player)
	if(SSticker.current_state > GAME_STATE_PREGAME)
		name = "Join"
		button_state = "join_game"
	else
		name = "Ready"
		button_state = player?.ready == PLAYER_READY_TO_PLAY ? "ready" : "not_ready"
	return ..()

/atom/movable/screen/lobby/button/play/on_pressed(mob/dead/new_player/player)
	if(SSticker.current_state > GAME_STATE_PREGAME)
		INVOKE_ASYNC(player, TYPE_PROC_REF(/mob/dead/new_player, try_late_join))
	else if(!player.toggle_ready())
		refuse(player)

/// Opens the migrant waves
/atom/movable/screen/lobby/button/migration
	name = "Migration"
	button_state = "migration"
	screen_loc = "WEST:20,TOP:-101"

/atom/movable/screen/lobby/button/migration/get_lock_reason(mob/dead/new_player/player)
	return SSticker.current_state > GAME_STATE_PREGAME ? null : "You can migrate once the round has started."

/atom/movable/screen/lobby/button/migration/on_pressed(mob/dead/new_player/player)
	player.client.prefs.migrant.show_ui()

/// Opens the list of who is in the round
/atom/movable/screen/lobby/button/actors
	name = "Actors"
	button_state = "actors"
	screen_loc = "WEST:20,TOP:-134"

/atom/movable/screen/lobby/button/actors/get_lock_reason(mob/dead/new_player/player)
	return SSticker.current_state > GAME_STATE_PREGAME ? null : "The actors are listed once the round has started."

/atom/movable/screen/lobby/button/actors/on_pressed(mob/dead/new_player/player)
	GLOB.actors_window.ui_interact(player)

/// Opens the villain settings before the round, and the villain classes to join as during it
/atom/movable/screen/lobby/button/villains
	name = "Villains"
	button_state = "villains"
	screen_loc = "WEST:20,TOP:-167"

/atom/movable/screen/lobby/button/villains/get_lock_reason(mob/dead/new_player/player)
	return SSatoms.initialized == INITIALIZATION_INNEW_REGULAR ? null : "The game is still loading. This opens once it is done."

/atom/movable/screen/lobby/button/villains/on_pressed(mob/dead/new_player/player)
	player.open_villains()

/// Joins the round as an observer
/atom/movable/screen/lobby/button/spectate
	name = "Spectate"
	button_state = "spectate"
	screen_loc = "WEST:20,TOP:-200"

/atom/movable/screen/lobby/button/spectate/get_lock_reason(mob/dead/new_player/player)
	return SSticker.current_state > GAME_STATE_PREGAME ? null : "You can spectate once the round has started."

/atom/movable/screen/lobby/button/spectate/on_pressed(mob/dead/new_player/player)
	INVOKE_ASYNC(player, TYPE_PROC_REF(/mob/dead/new_player, try_observe))

/// Opens the game settings, or hides them again
/atom/movable/screen/lobby/button/settings
	name = "Settings"
	button_state = "settings"
	screen_loc = "WEST:20,TOP:-233"

/atom/movable/screen/lobby/button/settings/on_pressed(mob/dead/new_player/player)
	player.client.prefs.toggle_preferences_window(player, "settings")

/// Slides the menu out of the way of the title screen
/atom/movable/screen/lobby/button/collapse
	name = "Collapse"
	icon = 'icons/hud/lobby/collapse_expand.dmi'
	button_state = "collapse"
	layer = LOBBY_COLLAPSE_LAYER
	screen_loc = "WEST:10,TOP:-280"

/atom/movable/screen/lobby/button/collapse/update_button(mob/dead/new_player/player)
	var/datum/hud/new_player/lobby = hud
	button_state = lobby?.lobby_collapsed ? "expand" : "collapse"
	return ..()

/atom/movable/screen/lobby/button/collapse/on_pressed(mob/dead/new_player/player)
	var/datum/hud/new_player/lobby = hud
	lobby.toggle_collapsed()

#undef LOBBY_SLIDE_TIME
#undef LOBBY_SLIDE_DISTANCE
#undef LOBBY_COLLAPSE_LAYER
#undef LOBBY_BACKGROUND_LAYER
#undef LOBBY_BUTTON_LAYER
