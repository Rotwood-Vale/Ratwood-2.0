/client/verb/setup_character()
	set name = "Character Preferences"
	set category = "Preferences.Options"
	set desc = ""
	prefs?.open_preferences_window(mob, "character")

/client/verb/keybindings_menu()
	set name = "Keybindings"
	set category = "Preferences.Options"
	set desc = ""

	prefs?.open_preferences_window(mob, "keybinds")

/client/verb/stop_sounds_rogue()
	set name = "StopSounds"
	set category = "Preferences.Audio"
	if(mob)
		SEND_SOUND(mob, sound(null))
	tgui_panel?.stop_music()

//Admin Preferences

/client/proc/toggleadminhelpsound()
	set name = "Hear/Silence Adminhelps"
	set desc = ""
	set hidden = 1
	if(!holder)
		return
	to_chat(src, "You will [prefs.flip_preference(/datum/preference/toggle/admin/adminhelp_sound) ? "now" : "no longer"] hear a sound when adminhelps arrive.")

/client/proc/toggledeathalarmsound()
	set name = "Hear/Silence Death Alarms"
	set category = "Admin.Preferences"
	set desc = ""
	if(!holder)
		return
	to_chat(src, "You will [prefs.flip_preference(/datum/preference/toggle/admin/death_alarm) ? "now" : "no longer"] hear a sound when deaths appear in the admin log.")

/client/proc/toggleprayers()
	set name = "Show/Hide Prayers"
	set category = "Admin.Preferences"
	set desc = ""
	if(!holder)
		return
	to_chat(src, "You will [prefs.flip_preference(/datum/preference/toggle/admin/prayers) ? "now" : "no longer"] see prayerchat.")

/client/proc/toggle_prayer_sound()
	set name = "Toggle Prayer Sounds"
	set category = "Admin.Preferences"
	set desc = ""
	if(!holder)
		return
	to_chat(src, "You will [prefs.flip_preference(/datum/preference/toggle/admin/prayer_sound) ? "now" : "no longer"] hear a sound when prayers arrive.")

/client/proc/colorasay()
	set name = "Set Asay Color"
	set category = "Admin.Preferences"
	set desc = ""
	if(!holder)
		return
	if(!CONFIG_GET(flag/allow_admin_asaycolor))
		to_chat(src, "Custom Asay color is currently disabled by the server.")
		return
	var/datum/preference/color/asay_color = GLOB.preference_entries[/datum/preference/color/asay]
	asay_color.pick_color(prefs)
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Set ASAY Color")
	return

/client/proc/resetasaycolor()
	set name = "Reset your Admin Say Color"
	set desc = ""
	set category = "Admin.Preferences"
	if(!holder)
		return
	if(!CONFIG_GET(flag/allow_admin_asaycolor))
		to_chat(src, "Custom Asay color is currently disabled by the server.")
		return
	prefs.write_preference(/datum/preference/color/asay, /datum/preference/color/asay::default_value)

/client/proc/hearallasghost()
	set category = "Admin.Preferences"
	set name = "HearAllAsAdmin"
	if(!holder)
		return
	to_chat(src, prefs.flip_preference(/datum/preference/toggle/admin/hear_all) ? span_notice("I will hear all now.") : span_info("I will hear like a mortal."))

/client/proc/hearglobalLOOC()
	set category = "Admin.Preferences"
	set name = "Show/Hide Global LOOC"
	if(!holder)
		return
	to_chat(src, prefs.flip_preference(/datum/preference/toggle/admin/global_looc) ? span_notice("I will now hear all LOOC chatter.") : span_info("I will now only hear LOOC chatter around me."))

/client/proc/togglespawnmessages()
	set category = "Admin.Preferences"
	set name = "Show/Hide Spawn Logs"
	if(!holder)
		return
	to_chat(src, "You will [prefs.flip_preference(/datum/preference/toggle/admin/spawn_logs) ? "see" : "not see any"] spawn logs.")

/client/proc/toggle_split_admin_tabs()
	set category = "Admin.Preferences"
	set name = "Toggle Split Admin Tabs"
	if(!holder)
		return
	to_chat(src, "Admin verb sections will [prefs.flip_preference(/datum/preference/toggle/admin/split_tabs) ? "now get their own tabs" : "now share the Admin tab"].")

/client/proc/toggle_fast_mc_refresh()
	set category = "Admin.Preferences"
	set name = "Toggle Fast MC Refresh"
	if(!holder)
		return
	to_chat(src, "The MC tab will now refresh [prefs.flip_preference(/datum/preference/toggle/admin/fast_mc_refresh) ? "every 0.4 seconds" : "every 2 seconds"].")
