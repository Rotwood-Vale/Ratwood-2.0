/// Every preference entry has a unique key and a valid default that survives a save and load
/datum/unit_test/preference_entries

/datum/unit_test/preference_entries/Run()
	var/datum/preferences/prefs = new
	var/list/seen_keys = list()
	for(var/preference_type in GLOB.preference_entries)
		var/datum/preference/entry = GLOB.preference_entries[preference_type]
		TEST_ASSERT(istext(entry.savefile_key) && length(entry.savefile_key), "[preference_type] has no savefile_key.")
		TEST_ASSERT(!(entry.savefile_key in seen_keys), "[preference_type] reuses the savefile_key [entry.savefile_key].")
		seen_keys += entry.savefile_key
		TEST_ASSERT(entry.savefile_identifier == PREFERENCE_PLAYER || entry.savefile_identifier == PREFERENCE_CHARACTER, "[preference_type] has an unknown savefile_identifier.")
		var/default_value = entry.create_default_value(prefs)
		TEST_ASSERT(entry.is_valid(default_value), "[preference_type] has an invalid default ([json_encode(default_value)]).")
		TEST_ASSERT_EQUAL(json_encode(entry.deserialize(entry.serialize(default_value))), json_encode(default_value), "[preference_type] does not load its saved default back unchanged.")

/// Loading keeps valid stored values, replaces invalid ones with the default, and write_preference() rejects invalid input
/datum/unit_test/preference_entries_load

/datum/unit_test/preference_entries_load/Run()
	var/datum/preferences/prefs = new
	var/music = /datum/preference/numeric/volume/music
	var/admin_music = /datum/preference/numeric/volume/admin_music
	prefs.load_preference_entries(list("musicvol" = 30, "adminmusicvol" = 101, "pointambience_independent" = 0, "point_ambience_toggles" = 4), PREFERENCE_PLAYER)
	TEST_ASSERT_EQUAL(prefs.read_preference(music), 30, "A valid stored volume must load.")
	TEST_ASSERT_EQUAL(prefs.read_preference(admin_music), 30, "An invalid admin music volume must fall back to the music volume.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/point_ambience_independent), FALSE, "A stored 0 must load as off.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/bitflags/point_ambience_toggles), 0, "Unknown flag bits must reset the bitfield to its default.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/numeric/volume/overall), 100, "A missing volume must load its default.")
	TEST_ASSERT(!prefs.write_preference(music, 150), "write_preference() must reject out of range values.")
	TEST_ASSERT(prefs.write_preference(music, "42.4"), "write_preference() must accept tgui text input.")
	TEST_ASSERT_EQUAL(prefs.read_preference(music), 42, "Numeric input must round to its step.")
	var/asay = /datum/preference/color/asay
	TEST_ASSERT(!prefs.write_preference(asay, "red"), "A color must be a hex code.")
	TEST_ASSERT(!prefs.write_preference(asay, "#ff000000"), "A color must have six digits.")
	TEST_ASSERT(prefs.write_preference(asay, "#FFFFFF"), "A hex color must be accepted.")
	TEST_ASSERT_EQUAL(prefs.read_preference(asay), "#666666", "Bright asay colors must be darkened.")
	prefs.write_preference(asay, "#ff4500")
	var/darkened = prefs.read_preference(asay)
	prefs.write_preference(asay, darkened)
	TEST_ASSERT_EQUAL(prefs.read_preference(asay), darkened, "A darkened asay color must not change again on the next load.")
	var/list/save_data = list()
	prefs.save_preference_entries(save_data, PREFERENCE_PLAYER)
	TEST_ASSERT_EQUAL(save_data["musicvol"], 42, "Saving must write the live value under its key.")

/// write_preference() and save_preferences() queue the save, and flush_preferences() writes it to the file
/datum/unit_test/preference_entries_flush

/datum/unit_test/preference_entries_flush/Run()
	var/json_path = "data/preference_entries_test.json"
	fdel(json_path)
	var/datum/preferences/prefs = new
	prefs.path = json_path
	prefs.write_preference(/datum/preference/numeric/volume/music, 37)
	TEST_ASSERT(PREFERENCE_PLAYER in prefs.pending_saves, "write_preference() must queue a save.")
	TEST_ASSERT(!fexists(json_path), "write_preference() must not write the file at once.")
	prefs.flush_preferences()
	TEST_ASSERT(!length(prefs.pending_saves), "Flushing must clear the queue.")
	prefs.save_preferences()
	TEST_ASSERT(PREFERENCE_PLAYER in prefs.pending_saves, "save_preferences() must queue a save.")
	prefs.save_preferences_now()
	TEST_ASSERT(!length(prefs.pending_saves), "save_preferences_now() must clear the queue.")
	var/datum/json_savefile/saved = new(json_path)
	var/datum/preferences/reloaded = new
	reloaded.load_preference_entries(saved.get_root(), PREFERENCE_PLAYER)
	TEST_ASSERT_EQUAL(reloaded.read_preference(/datum/preference/numeric/volume/music), 37, "A flushed value must load back from the file.")
	fdel(json_path)
	fdel("[json_path].bak")

/// Changing the keys of a keybinding leaves the others alone, junk in the save is dropped, and players cannot see admin keybindings
/datum/unit_test/preference_keybinds

/datum/unit_test/preference_keybinds/Run()
	var/keybinds = /datum/preference/keybinds
	var/datum/preferences/prefs = new
	prefs.load_preference_entries(list("key_bindings" = list("W" = list("North"), "North" = list("North"), "G" = list("defendtoggle", "guard"), "Q" = list("not_a_keybind"), "E" = "swap_right")), PREFERENCE_PLAYER)
	TEST_ASSERT_EQUAL(json_encode(prefs.read_preference(keybinds)), json_encode(list("W" = list("North"), "North" = list("North"), "G" = list("defendtoggle", "guard"))), "Loading must drop unknown keybindings and malformed keys only.")
	TEST_ASSERT(prefs.set_keybind_keys("guard", list("P", "G")), "Valid keys must be accepted.")
	var/list/keys = prefs.get_keys_by_keybind()
	TEST_ASSERT_EQUAL(json_encode(sortList(keys["guard"])), json_encode(list("G", "P")), "A keybinding must get the keys it was given.")
	TEST_ASSERT_EQUAL(json_encode(keys["defendtoggle"]), json_encode(list("G")), "A shared key must stay with the other keybinding.")
	TEST_ASSERT(prefs.set_keybind_keys("guard", list()), "A keybinding must accept having no keys.")
	TEST_ASSERT_NULL(prefs.get_keys_by_keybind()["guard"], "A keybinding without keys must be unbound.")
	TEST_ASSERT(!prefs.set_keybind_keys("guard", list("1", "2", "3", "4")), "Too many keys must be refused.")
	TEST_ASSERT(!prefs.set_keybind_keys("guard", list("")), "An empty key must be refused.")
	TEST_ASSERT(!prefs.set_keybind_keys("not_a_keybind", list("P")), "Unknown keybindings must be refused.")
	TEST_ASSERT(prefs.reset_keybind_keys("guard"), "A keybinding must reset.")
	TEST_ASSERT_EQUAL(json_encode(prefs.get_keys_by_keybind()["guard"]), json_encode(list("G")), "Resetting must restore the default key.")
	prefs.reset_all_keybinds()
	TEST_ASSERT_EQUAL(length(prefs.read_preference(keybinds)), length(GLOB.hotkey_keybinding_list_by_key), "Resetting everything must restore every default key.")
	var/datum/preferences_tab/keybinds/tab = new
	for(var/list/category as anything in tab.tab_static_data(prefs)["categories"])
		TEST_ASSERT_NOTEQUAL(category["name"], CATEGORY_ADMIN, "Players must not be sent admin keybindings.")

/// Every setting shown in a preferences window has a label and a kind the windows can draw, and tgui input only reaches shown settings
/datum/unit_test/preference_ui

/datum/unit_test/preference_ui/Run()
	var/datum/preferences/prefs = new
	for(var/group_type in GLOB.preference_groups)
		var/datum/preference_group/group = GLOB.preference_groups[group_type]
		TEST_ASSERT(istext(group.category) && istext(group.name), "[group_type] needs a category and a name.")
		TEST_ASSERT(length(group.entries), "[group_type] holds no settings.")
		for(var/datum/preference/entry as anything in group.entries)
			var/list/constant_data = entry.compile_constant_data(prefs)
			TEST_ASSERT(istext(entry.name), "[entry.type] is shown in [group_type] but has no name.")
			TEST_ASSERT(constant_data["kind"] in list("numeric", "toggle", "bitflags", "choiced", "color"), "[entry.type] has no kind the preferences windows can draw.")
			if(istype(entry, /datum/preference/bitflags))
				var/datum/preference/bitflags/bitflags = entry
				for(var/flag_id in bitflags.flags)
					TEST_ASSERT(istext(bitflags.flag_names[flag_id]), "[entry.type] has no name for its flag [flag_id].")
			if(entry.overridden_by)
				TEST_ASSERT(istype(GLOB.preference_entries[entry.overridden_by], /datum/preference/toggle), "[entry.type] is overridden by [entry.overridden_by], which is not a toggle.")
				TEST_ASSERT(istext(entry.override_note), "[entry.type] is overridden but has no override_note.")
	for(var/category in GLOB.preference_categories - "Admin")
		TEST_ASSERT(length(prefs.compile_preference_category(category)?["groups"]), "The [category] category compiles no groups.")
	TEST_ASSERT_NULL(prefs.compile_preference_category("Admin"), "Players must not be sent the Admin category.")
	TEST_ASSERT(!length(prefs.compile_preference_values("Admin")), "Players must not be sent admin setting values.")
	TEST_ASSERT(!prefs.set_preference_from_ui("hear_all", 1), "Players must not be able to change admin settings.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/admin/hear_all), FALSE, "A refused admin setting must keep its value.")
	TEST_ASSERT(!prefs.set_preference_from_ui("not_a_setting", 1), "set_preference_from_ui() must refuse unknown keys.")
	TEST_ASSERT(prefs.set_preference_from_ui("musicvol", "35"), "set_preference_from_ui() must accept a shown setting.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/numeric/volume/music), 35, "set_preference_from_ui() must write the setting.")

/// Settings that moved out of the packed toggle fields and the character slot keep their old values, and present keys win
/datum/unit_test/preference_legacy_migration

/datum/unit_test/preference_legacy_migration/Run()
	var/json_path = "data/preference_migration_test.json"
	fdel(json_path)
	var/datum/json_savefile/savefile = new(json_path)
	savefile.set_character(2, list("hear_barks" = 0))
	var/list/save_data = list(
		"default_slot" = 2,
		"toggles" = SOUND_LOBBY | SOUND_MUTE_ROUNDEND,
		"chat_toggles" = 0,
		"clientfps" = 60,
		"floating_text_toggles" = XP_TEXT,
		"admin_chat_toggles" = CHAT_ADMINLOOC,
		"roleplay_ads" = 1,
	)
	var/datum/preferences/prefs = new
	prefs.migrate_legacy_preferences(save_data, savefile)
	prefs.load_preference_entries(save_data, PREFERENCE_PLAYER)
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/lobby_music), TRUE, "A set SOUND_LOBBY bit must turn Lobby Music on.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/roundend_music), FALSE, "A set SOUND_MUTE_ROUNDEND bit must turn Round End Music off.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/fullscreen), FALSE, "A clear TOGGLE_FULLSCREEN bit must turn Fullscreen off.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/deadchat), FALSE, "A clear CHAT_DSAY bit must hide deadchat.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/xp_text), TRUE, "A set XP_TEXT bit must show XP text.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/floating_text), FALSE, "A clear FLOATING_TEXT bit must hide floating text.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/roleplay_ads), TRUE, "A stored key must win over the packed bit.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/hear_barks), FALSE, "Hear Vocal Barks must come from the default slot.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/admin/global_looc), TRUE, "A set CHAT_ADMINLOOC bit must turn Global LOOC on.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/admin/spawn_logs), FALSE, "A clear CHAT_ADMINSPAWN bit must hide spawn logs.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/admin/prayers), FALSE, "A clear CHAT_PRAYER bit must hide prayers.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/show_ooc), FALSE, "A clear CHAT_OOC bit must hide OOC.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/hitzone_text), FALSE, "A clear HITZONE_TEXT bit must hide hitzone text.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/admin_sounds), FALSE, "A clear SOUND_MIDI bit must mute admin sounds.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/numeric/clientfps), 60, "A stored FPS must load from its old key.")
	var/datum/preferences/fresh = new
	TEST_ASSERT_EQUAL(fresh.read_preference(/datum/preference/toggle/show_ooc), !!(TOGGLES_DEFAULT_CHAT & CHAT_OOC), "Show OOC must default as the old bit did.")
	TEST_ASSERT_EQUAL(fresh.read_preference(/datum/preference/toggle/hitzone_text), !!(TOGGLES_TEXT_DEFAULT & HITZONE_TEXT), "Hitzone text must default as the old bit did.")
	TEST_ASSERT_EQUAL(fresh.read_preference(/datum/preference/toggle/admin_sounds), !!(TOGGLES_DEFAULT & SOUND_MIDI), "Admin Sounds must default as the old bit did.")
	TEST_ASSERT_EQUAL(fresh.read_preference(/datum/preference/toggle/lobby_music), !!(TOGGLES_DEFAULT & SOUND_LOBBY), "Lobby Music must default as the old bit did.")
	TEST_ASSERT_EQUAL(fresh.read_preference(/datum/preference/toggle/fullscreen), !!(TOGGLES_DEFAULT & TOGGLE_FULLSCREEN), "Fullscreen must default as the old bit did.")
	TEST_ASSERT_EQUAL(fresh.read_preference(/datum/preference/toggle/roleplay_ads), !!(TOGGLES_DEFAULT & ROLEPLAY_ADS), "Roleplay Ads must default as the old bit did.")
	TEST_ASSERT_EQUAL(fresh.read_preference(/datum/preference/toggle/cmode_stripping), !!(TOGGLES_DEFAULT & CMODE_STRIPPING), "Combat Mode Stripping must default as the old bit did.")
	TEST_ASSERT_EQUAL(fresh.read_preference(/datum/preference/toggle/roundend_music), !(TOGGLES_DEFAULT & SOUND_MUTE_ROUNDEND), "Round End Music must default as the old bit did.")
	TEST_ASSERT_EQUAL(fresh.read_preference(/datum/preference/toggle/deadchat), !!(TOGGLES_DEFAULT_CHAT & CHAT_DSAY), "Deadchat must default as the old bit did.")
	fdel(json_path)

/// Character settings stay unsaved until save_character(), and loading the slot drops them
/datum/unit_test/preference_character_save

/datum/unit_test/preference_character_save/Run()
	var/json_path = "data/preference_character_test.json"
	fdel(json_path)
	var/pitch = /datum/preference/numeric/clamped/voice_pitch
	var/datum/preferences/prefs = new
	prefs.path = json_path
	TEST_ASSERT(prefs.save_preferences_now(), "The test savefile must be written.")
	prefs.write_preference(pitch, 0.9)
	TEST_ASSERT(prefs.has_unsaved_character(), "A changed character setting must count as unsaved.")
	TEST_ASSERT(!length(prefs.pending_saves), "A changed character setting must not queue a save.")
	prefs.save_character()
	TEST_ASSERT(!prefs.has_unsaved_character(), "Saving must clear the unsaved mark.")
	var/saved_pitch = prefs.read_preference(pitch)
	prefs.write_preference(pitch, 1.2)
	prefs.flush_preferences()
	TEST_ASSERT(prefs.load_character(), "The saved character must load.")
	TEST_ASSERT_EQUAL(json_encode(prefs.read_preference(pitch)), json_encode(saved_pitch), "Reloading the slot must drop unsaved changes, and flushing must not save them.")
	TEST_ASSERT(!prefs.has_unsaved_character(), "Loading must clear the unsaved mark.")
	prefs.write_preference(pitch, 1.2)
	prefs.load_character(2)
	TEST_ASSERT_EQUAL(json_encode(prefs.get_savefile().get_character(1)["voice_pitch"]), json_encode(saved_pitch), "Switching slots must not write the old slot.")
	prefs.slot_randomized = TRUE
	prefs.write_preference(pitch, 1.1)
	TEST_ASSERT(!prefs.has_unsaved_character(), "A character randomized on spawn must not be offered for saving.")
	prefs.path = null
	fdel(json_path)
	fdel("[json_path].bak")

/// Voice settings refuse bad input, and bark numbers stay inside the range of the chosen bark
/datum/unit_test/preference_voice

/datum/unit_test/preference_voice/Run()
	var/bark = /datum/preference/choiced/listed/bark
	var/speed = /datum/preference/numeric/clamped/bark/speed
	var/color = /datum/preference/color/bare/voice
	var/datum/preferences/prefs = new
	prefs.load_preference_entries(list("voice_color" = "FFA0A0", "voice_pack" = "Not A Pack", "voice_pitch" = 5, "bark_id" = "mutedc3", "bark_speed" = 500, "bark_volume" = 1), PREFERENCE_CHARACTER)
	TEST_ASSERT_EQUAL(prefs.read_preference(color), "ffa0a0", "A stored voice color must load without its #.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/choiced/listed/voice_pack), VOICE_PACK_DEFAULT, "An unknown voice pack must fall back to the default.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/numeric/clamped/voice_pitch), MAX_VOICE_PITCH, "An out of range pitch must be clamped.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/numeric/clamped/bark/volume), 10, "An out of range volume must be clamped.")
	TEST_ASSERT(!prefs.write_preference(color, "#101010"), "Dark voice colors must be refused.")
	TEST_ASSERT(prefs.write_preference(color, "#C0C0FF"), "The color picker's format must be accepted.")
	TEST_ASSERT_EQUAL(prefs.read_preference(color), "c0c0ff", "A picked voice color must be kept without its #.")
	TEST_ASSERT(!prefs.set_preference_from_ui("bark_id", "not_a_bark"), "Unknown barks must be refused.")
	for(var/bark_id in GLOB.bark_list)
		var/datum/bark/bark_type = GLOB.bark_list[bark_id]
		prefs.write_preference(speed, 1000)
		prefs.set_bark_id(bark_id)
		TEST_ASSERT_EQUAL(prefs.read_preference(bark), bark_id, "[bark_type] must be selectable.")
		var/value = prefs.read_preference(speed)
		TEST_ASSERT(value >= initial(bark_type.minspeed) && value <= initial(bark_type.maxspeed), "Choosing [bark_type] must move the speed into its range.")
