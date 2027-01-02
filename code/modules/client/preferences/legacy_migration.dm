/**
 * Fills the keys of settings that moved out of the packed toggle fields or a character slot, from where they were stored before.
 *
 * Runs on the player save data before load_preference_entries(), and only fills keys that are missing, so it does nothing
 * once the file has been saved with the new keys. The old bits stay in the packed fields but nothing reads them.
 */
/datum/preferences/proc/migrate_legacy_preferences(list/save_data, datum/json_savefile/savefile)
	var/static/list/legacy_bits = list(
		"fullscreen" = list("toggles", TOGGLE_FULLSCREEN, FALSE),
		"cmode_stripping" = list("toggles", CMODE_STRIPPING, FALSE),
		"roleplay_ads" = list("toggles", ROLEPLAY_ADS, FALSE),
		"be_voice" = list("toggles", SCHIZO_VOICE, FALSE),
		"lobby_music" = list("toggles", SOUND_LOBBY, FALSE),
		"roundend_music" = list("toggles", SOUND_MUTE_ROUNDEND, TRUE),
		"deadchat" = list("chat_toggles", CHAT_DSAY, FALSE),
		"floating_text" = list("floating_text_toggles", FLOATING_TEXT, FALSE),
		"xp_text" = list("floating_text_toggles", XP_TEXT, FALSE),
		"hitzone_text" = list("floating_text_toggles", HITZONE_TEXT, FALSE),
		"show_ooc" = list("chat_toggles", CHAT_OOC, FALSE),
		"admin_sounds" = list("toggles", SOUND_MIDI, FALSE),
		"sound_adminhelp" = list("toggles", SOUND_ADMINHELP, FALSE),
		"sound_prayers" = list("toggles", SOUND_PRAYERS, FALSE),
		"sound_death_alarm" = list("toggles", SOUND_DEATH_ALARM, FALSE),
		"announce_login" = list("toggles", ANNOUNCE_LOGIN, FALSE),
		"combohud_lighting" = list("toggles", COMBOHUD_LIGHTING, FALSE),
		"deadmin_always" = list("toggles", DEADMIN_ALWAYS, FALSE),
		"deadmin_antagonist" = list("toggles", DEADMIN_ANTAGONIST, FALSE),
		"show_prayers" = list("chat_toggles", CHAT_PRAYER, FALSE),
		"hear_all" = list("chat_toggles", CHAT_GHOSTEARS, FALSE),
		"global_looc" = list("admin_chat_toggles", CHAT_ADMINLOOC, FALSE),
		"spawn_logs" = list("admin_chat_toggles", CHAT_ADMINSPAWN, FALSE),
		"split_admin_tabs" = list("admin_chat_toggles", ADMIN_SPLIT_TABS, FALSE),
		"fast_mc_refresh" = list("admin_chat_toggles", ADMIN_FAST_MC_REFRESH, FALSE),
	)
	for(var/key in legacy_bits)
		var/list/legacy = legacy_bits[key]
		var/packed = save_data[legacy[1]]
		if(!isnull(save_data[key]) || !isnum(packed))
			continue
		save_data[key] = !!(packed & legacy[2]) != legacy[3]
	if(isnull(save_data["hear_barks"]) && savefile.has_character(save_data["default_slot"]))
		save_data["hear_barks"] = savefile.get_character(save_data["default_slot"])["hear_barks"]
