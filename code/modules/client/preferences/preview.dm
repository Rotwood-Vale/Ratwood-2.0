/// Id of the map control the preferences window draws the character on
#define WINDOW_PREVIEW_MAP "preferences_character_map"

/datum/preferences
	/// Whether the preferences window is showing the character
	var/window_preview_shown = FALSE
	/// Whether a redraw is already waiting, so several changes in a row cause only one
	var/window_preview_queued = FALSE

/// Draws the character in the preferences window again a moment from now, if it is shown there
/datum/preferences/proc/queue_window_preview()
	set waitfor = FALSE
	if(!window_preview_shown || window_preview_queued)
		return
	window_preview_queued = TRUE
	sleep(1)
	window_preview_queued = FALSE
	if(window_preview_shown)
		update_preview_icon()

/// Puts a drawn character on the preferences window's map from all four sides. Taurs are two tiles wide from the side, so those views get a row each
/datum/preferences/proc/show_window_preview(mutable_appearance/preview)
	if(taur_type)
		parent?.show_character_previews(preview, WINDOW_PREVIEW_MAP, "1,1 to 2,4", list("2,3:22", "1,3:22", "1:16,2:12", "1:16,1:2"))
	else
		parent?.show_character_previews(preview, WINDOW_PREVIEW_MAP, "1,1 to 2,3", list("2,2:22", "1,2:22", "1,1:6", "2,1:6"))

/// Removes the character from the preferences window's map
/datum/preferences/proc/hide_window_preview()
	window_preview_shown = FALSE
	parent?.clear_character_previews(WINDOW_PREVIEW_MAP)

#undef WINDOW_PREVIEW_MAP
