/// Window mode, screen filters and the HUD palette
/datum/preference_group/graphics
	category = "Graphics"
	name = "Graphics"
	icon = "desktop"

/// The game window fills the screen. Was the TOGGLE_FULLSCREEN bit of toggles
/datum/preference/toggle/fullscreen
	savefile_key = "fullscreen"
	group = /datum/preference_group/graphics
	name = "Fullscreen"
	desc = "Use fullscreen mode for the game window."

/datum/preference/toggle/fullscreen/apply_to_client(client/client, value)
	client.toggle_fullscreeny(value)

/// Blurred map scaling and scanlines
/datum/preference/toggle/crt
	savefile_key = "crt"
	default_value = FALSE
	group = /datum/preference_group/graphics
	name = "CRT Effect"
	desc = "Apply CRT-style blur/scanline look to the map."

/datum/preference/toggle/crt/apply_to_client(client/client, value)
	winset(client, "mapwindow.map", "zoom-mode=[value ? "blur" : "normal"]")
	for(var/atom/movable/screen/scannies/scanlines in client.screen)
		scanlines.alpha = value ? 70 : 0

/// A film grain overlay
/datum/preference/toggle/grain
	savefile_key = "grain"
	default_value = FALSE
	group = /datum/preference_group/graphics
	name = "Grain Effect"
	desc = "Overlay a subtle film grain effect."

/datum/preference/toggle/grain/apply_to_client(client/client, value)
	for(var/atom/movable/screen/grain/grain in client.screen)
		grain.alpha = value ? 55 : 0

/// Higher-contrast Rogue HUD and heat HUD icons
/datum/preference/choiced/hud_colorblind_palette
	savefile_key = "hud_colorblind_palette"
	default_value = HUD_COLORBLIND_NONE
	group = /datum/preference_group/graphics
	name = "HUD Colorblind Palette"
	desc = "Swap the Rogue HUD and heat HUD icons to a higher-contrast colorblind palette."
	choices = list(
		HUD_COLORBLIND_NONE = "Default",
		HUD_COLORBLIND_DEUTERANOPIA = "Deuteranopia",
		HUD_COLORBLIND_PROTANOPIA = "Protanopia",
		HUD_COLORBLIND_TRITANOPIA = "Tritanopia",
	)

/datum/preference/choiced/hud_colorblind_palette/apply_to_client(client/client, value)
	client.refresh_colorblind_hud_palette()
