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
		"lobby_music" = list("toggles", SOUND_LOBBY, FALSE),
		"roundend_music" = list("toggles", SOUND_MUTE_ROUNDEND, TRUE),
		"deadchat" = list("chat_toggles", CHAT_DSAY, FALSE),
		"floating_text" = list("floating_text_toggles", FLOATING_TEXT, FALSE),
		"xp_text" = list("floating_text_toggles", XP_TEXT, FALSE),
	)
	for(var/key in legacy_bits)
		var/list/legacy = legacy_bits[key]
		var/packed = save_data[legacy[1]]
		if(!isnull(save_data[key]) || !isnum(packed))
			continue
		save_data[key] = !!(packed & legacy[2]) != legacy[3]
	if(isnull(save_data["hear_barks"]) && savefile.has_character(save_data["default_slot"]))
		save_data["hear_barks"] = savefile.get_character(save_data["default_slot"])["hear_barks"]
