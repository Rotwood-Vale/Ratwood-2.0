/// Id of the map control the preferences window draws the character on
#define WINDOW_PREVIEW_MAP "preferences_character_map"

/datum/preferences
	/// Whether the preferences window is showing the character
	var/window_preview_shown = FALSE
	/// Whether a redraw is already waiting, so several changes in a row cause only one
	var/window_preview_queued = FALSE

/// What the character stands on in the preferences window, as an icon state of roguefloor.dmi or, for the plain colors, floors.dmi
/datum/preference/choiced/preview_background
	savefile_key = "preview_background"
	default_value = "black"
	redraws_character = TRUE
	choices = list(
		"black" = "Black",
		"grey" = "Grey",
		"pure_white" = "White",
		"cobblerock" = "Cobblestone",
		"church_marble" = "Marble",
		"bathtile" = "Bath Tiles",
		"wooden_floor" = "Planks",
		"herringbonewood2" = "Herringbone",
		"carpet_c" = "Red Carpet",
		"grass" = "Grass",
		"snow" = "Snow",
	)
	group = /datum/preference_group/misc
	name = "Preview Background"
	desc = "What is behind your character in this window."

/// Starts showing the character, each time the window puts up a new map control for it. BYOND drops what is drawn on a window that is not visible yet, so this waits for that
/datum/preferences/proc/start_window_preview()
	window_preview_shown = TRUE
	var/datum/tgui/ui = SStgui.get_open_ui(parent?.mob, preferences_window)
	if(ui?.window && !ui.window.visible)
		RegisterSignal(ui.window, COMSIG_TGUI_WINDOW_VISIBLE, PROC_REF(on_preview_window_visible), override = TRUE)
	else
		queue_window_preview()

/// Draws the character once the preferences window has become visible
/datum/preferences/proc/on_preview_window_visible(datum/tgui_window/window)
	SIGNAL_HANDLER
	UnregisterSignal(window, COMSIG_TGUI_WINDOW_VISIBLE)
	queue_window_preview()

/// Draws the character in the preferences window again a moment from now, if it is shown there
/datum/preferences/proc/queue_window_preview()
	set waitfor = FALSE
	if(!window_preview_shown || window_preview_queued)
		return
	window_preview_queued = TRUE
	sleep(0.2 SECONDS)
	window_preview_queued = FALSE
	var/datum/tgui/ui = SStgui.get_open_ui(parent?.mob, preferences_window)
	if(window_preview_shown && !ui?.hidden)
		update_preview_icon()

/// Puts a drawn character on the preferences window's map from all four sides. Taurs are two tiles wide from the side, so those views get a row each
/datum/preferences/proc/show_window_preview(mutable_appearance/preview)
	var/background_state = read_preference(/datum/preference/choiced/preview_background)
	var/background_icon = (background_state in list("black", "grey", "pure_white")) ? 'icons/turf/floors.dmi' : 'icons/turf/roguefloor.dmi'
	if(read_preference(/datum/preference/choiced/by_species/taur))
		parent?.show_character_previews(preview, WINDOW_PREVIEW_MAP, "1,1 to 2,4", list("2,3:22", "1,3:22", "1:16,2:12", "1:16,1:2"), background_icon, background_state)
	else
		parent?.show_character_previews(preview, WINDOW_PREVIEW_MAP, "1,1 to 2,3", list("2,2:22", "1,2:22", "1,1:6", "2,1:6"), background_icon, background_state)

/// Removes the character from the preferences window's map
/datum/preferences/proc/hide_window_preview()
	window_preview_shown = FALSE
	feature_guide = null
	parent?.clear_character_previews(WINDOW_PREVIEW_MAP)

#undef WINDOW_PREVIEW_MAP
