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
	client.apply_map_scaling()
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

/// Size of a map tile on screen, in pixels. 0 scales the view to fit the map pane
/datum/preference/choiced/icon_size
	savefile_key = "icon_size"
	default_value = "0"
	group = /datum/preference_group/graphics
	name = "Icon Size"
	desc = "Size of map tiles on your screen. Fit scales the view to fill the map pane."
	choices = list(
		"0" = "Fit",
		"32" = "32",
		"48" = "48",
		"64" = "64",
		"96" = "96",
		"128" = "128",
	)

/datum/preference/choiced/icon_size/apply_to_client(client/client, value)
	client.apply_map_scaling()

/// How the map is scaled, as a zoom-mode of the map control
/datum/preference/choiced/icon_scaling
	savefile_key = "icon_scaling"
	default_value = "normal"
	group = /datum/preference_group/graphics
	name = "Icon Scaling"
	desc = "Anti-aliased smooths pixel edges when the map is scaled. Pixel-perfect keeps them sharp."
	choices = list(
		"normal" = "Anti-aliased",
		"distort" = "Pixel-perfect",
	)
	overridden_by = /datum/preference/toggle/crt
	override_note = "blurred by CRT Effect"

/datum/preference/choiced/icon_scaling/apply_to_client(client/client, value)
	client.apply_map_scaling()

/// Sets the map's icon size and zoom mode from Icon Size, Icon Scaling and CRT Effect
/client/proc/apply_map_scaling()
	var/zoom_mode = prefs.read_preference(/datum/preference/toggle/crt) ? "blur" : prefs.read_preference(/datum/preference/choiced/icon_scaling)
	winset(src, "mapwindow.map", "icon-size=[prefs.read_preference(/datum/preference/choiced/icon_size)];zoom-mode=[zoom_mode]")

/// Soft shadows around walls, objects and mobs
/datum/preference/toggle/ambientocclusion
	savefile_key = "ambientocclusion"
	group = /datum/preference_group/graphics
	name = "Ambient Occlusion"
	desc = "Draw soft shadows around objects and walls."

/datum/preference/toggle/ambientocclusion/apply_to_client(client/client, value)
	for(var/atom/movable/screen/plane_master/plane_master in client.screen)
		plane_master.backdrop(client.mob)

/// Client frame rate. 0 follows the server tick rate
/datum/preference/numeric/clientfps
	savefile_key = "clientfps"
	default_value = 100
	maximum = 1000
	group = /datum/preference_group/graphics
	name = "FPS"
	desc = "Frame rate of your game client. 0 matches the server. Click the number to type a value."

/datum/preference/numeric/clientfps/apply_to_client(client/client, value)
	client.fps = value

/// The map pane is resized to fit the view, see /client/verb/fit_viewport()
/datum/preference/toggle/auto_fit_viewport
	savefile_key = "auto_fit_viewport"
	default_value = FALSE
	group = /datum/preference_group/graphics
	name = "Auto-fit Viewport"
	desc = "Resize the map pane to remove black bars, whenever your view changes."

/datum/preference/toggle/auto_fit_viewport/apply_to_client(client/client, value)
	if(value)
		client.fit_viewport()

/// The wide map view instead of the square one. Hidden while the config sets both to the same size
/datum/preference/toggle/widescreen
	savefile_key = "widescreenpref"
	group = /datum/preference_group/graphics
	name = "Widescreen"
	desc = "Use the wide map view instead of the square one."

/datum/preference/toggle/widescreen/is_accessible(datum/preferences/prefs)
	return CONFIG_GET(string/default_view) != CONFIG_GET(string/default_view_square)

/datum/preference/toggle/widescreen/apply_to_client(client/client, value)
	client.change_view(CONFIG_GET(string/default_view))

/// Tgui windows draw their own frame instead of the system one
/datum/preference/toggle/tgui_fancy
	savefile_key = "tgui_fancy"
	group = /datum/preference_group/graphics
	name = "Fancy Windows"
	desc = "Menus draw their own title bar. Turn it off to use normal system window frames."

/datum/preference/toggle/tgui_fancy/apply_to_client(client/client, value)
	for(var/window_id in client.tgui_windows)
		var/datum/tgui_window/window = client.tgui_windows[window_id]
		if(window.pooled)
			window.set_fancy(value)
	for(var/datum/tgui/ui as anything in client.mob?.tgui_open_uis)
		ui.send_full_update()

/// Tgui windows open inside the primary monitor
/datum/preference/toggle/tgui_lock
	savefile_key = "tgui_lock"
	group = /datum/preference_group/graphics
	name = "Windows on Main Monitor"
	desc = "Keep menus on your primary monitor when they open."
