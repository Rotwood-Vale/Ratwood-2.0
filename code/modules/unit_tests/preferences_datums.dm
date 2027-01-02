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
		for(var/entry_type in group.entry_order)
			var/datum/preference/entry = GLOB.preference_entries[entry_type]
			TEST_ASSERT(entry?.group == group_type, "[group_type] orders [entry_type], which is not in it.")
		if(group.entry_order)
			TEST_ASSERT_EQUAL(length(group.entry_order), length(group.entries), "[group_type] must order all of its settings.")
		for(var/datum/preference/entry as anything in group.entries)
			var/list/constant_data = entry.compile_constant_data(prefs)
			TEST_ASSERT(istext(entry.name), "[entry.type] is shown in [group_type] but has no name.")
			TEST_ASSERT(constant_data["kind"] in list("numeric", "toggle", "bitflags", "choiced", "color", "text", "subset"), "[entry.type] has no kind the preferences windows can draw.")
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
	TEST_ASSERT(prefs.set_preference_from_ui("highlight_color", "#C9A96E"), "A typed hex code must be accepted.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/color/bare/nickname), "c9a96e", "A typed hex code must be stored without its #.")
	TEST_ASSERT(!prefs.set_preference_from_ui("highlight_color", "#c9a9"), "An incomplete hex code must be refused.")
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
		"toggles" = SOUND_LOBBY | SOUND_MUTE_ROUNDEND | SCHIZO_VOICE,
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
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/be_voice), TRUE, "A set SCHIZO_VOICE bit must keep a voice a voice.")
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
	prefs.change_trait_preset("save", 1)
	prefs.change_trait_preset("rename", 1, "Kept")
	TEST_ASSERT(!prefs.has_unsaved_character(), "Saving a preset must not mark the character as unsaved.")
	prefs.write_preference(pitch, 1.2)
	prefs.change_trait_preset("save", 2)
	TEST_ASSERT(prefs.has_unsaved_character(), "Saving a preset must not clear other unsaved changes.")
	prefs.trait_presets = new /list(PRESET_SLOTS)
	prefs.load_character()
	TEST_ASSERT_EQUAL(prefs.compile_trait_presets(prefs.trait_presets)[1]["name"], "Kept", "A preset must be stored without saving the character.")
	TEST_ASSERT(prefs.trait_presets[2], "A preset must be stored next to unsaved changes.")
	TEST_ASSERT_EQUAL(json_encode(prefs.read_preference(pitch)), json_encode(saved_pitch), "Saving a preset must not store other unsaved changes.")
	var/preset_statpack = prefs.statpack.type
	prefs.choose_trait("statpack", preset_statpack == /datum/statpack/agile/swift ? "/datum/statpack/wildcard/fated" : "/datum/statpack/agile/swift")
	prefs.save_character()
	var/saved_statpack = prefs.statpack.type
	TEST_ASSERT(prefs.change_trait_preset("load", 1), "A stored preset must load.")
	TEST_ASSERT_EQUAL(prefs.statpack.type, preset_statpack, "Saving the character must not change its presets.")
	TEST_ASSERT(prefs.has_unsaved_character(), "Loading a preset must wait for Save.")
	prefs.change_trait_preset("clear", 2)
	prefs.load_character()
	TEST_ASSERT_EQUAL(prefs.statpack.type, saved_statpack, "Undo must bring back what a loaded preset replaced.")
	TEST_ASSERT(prefs.trait_presets[1] && !prefs.trait_presets[2], "Undo must not touch the presets.")
	var/kept_preset = json_encode(prefs.trait_presets[1])
	prefs.change_trait_preset("save", 1)
	var/newer_preset = json_encode(prefs.trait_presets[1])
	TEST_ASSERT(newer_preset != kept_preset, "This check needs a preset that differs from the current traits.")
	prefs.change_trait_preset("save", 1)
	prefs.load_character()
	TEST_ASSERT(prefs.change_trait_preset("restore", 1), "An overwritten preset must come back, even after a reload and a second save.")
	TEST_ASSERT_EQUAL(json_encode(prefs.trait_presets[1]), kept_preset, "The preset must be as it was before it was overwritten.")
	prefs.change_trait_preset("restore", 1)
	TEST_ASSERT_EQUAL(json_encode(prefs.trait_presets[1]), newer_preset, "Restoring again must bring the newer one back.")
	prefs.change_trait_preset("restore", 1)
	TEST_ASSERT(prefs.change_trait_preset("restore", 2) && prefs.trait_presets[2], "A cleared preset must come back.")
	prefs.change_trait_preset("clear", 2)
	TEST_ASSERT(!prefs.change_trait_preset("restore", 3), "A preset that replaced nothing has nothing to restore.")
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

/// Identity settings refuse bad input, keep to what the species allows, and survive saving and loading the slot
/datum/unit_test/preference_identity

/datum/unit_test/preference_identity/Run()
	var/name = /datum/preference/text/name/character
	var/nickname = /datum/preference/text/name/nickname
	var/age = /datum/preference/choiced/by_species/age
	var/title = /datum/preference/choiced/by_species/title
	var/bonus = /datum/preference/choiced/by_species/bonus
	var/body_type = /datum/preference/choiced/body_type
	var/hand = /datum/preference/choiced/listed/dominant_hand
	var/pronouns = /datum/preference/choiced/listed/pronouns
	var/json_path = "data/preference_identity_test.json"
	fdel(json_path)
	var/datum/preferences/prefs = new
	prefs.path = json_path
	TEST_ASSERT(prefs.save_preferences_now(), "The test savefile must be written.")
	TEST_ASSERT(prefs.set_preference_from_ui("real_name", "Aldric of Rockhill"), "A good name must be accepted.")
	TEST_ASSERT(!prefs.set_preference_from_ui("real_name", "4"), "A bad name must be refused.")
	TEST_ASSERT_EQUAL(prefs.read_preference(name), "Aldric of Rockhill", "A refused name must leave the old one.")
	prefs.job_preferences = list("Adventurer" = JP_HIGH)
	TEST_ASSERT(!prefs.set_preference_from_ui("pronouns", prefs.read_preference(pronouns)), "Picking the current pronouns must do nothing.")
	TEST_ASSERT_EQUAL(length(prefs.job_preferences), 1, "Picking the current pronouns must keep the classes.")
	TEST_ASSERT(prefs.set_preference_from_ui("pronouns", SHE_HER), "Listed pronouns must be accepted.")
	TEST_ASSERT(!length(prefs.job_preferences), "New pronouns must reset the classes.")
	TEST_ASSERT(prefs.set_preference_from_ui("domhand", 1), "The left hand must be accepted.")
	TEST_ASSERT(!prefs.set_preference_from_ui("age", "Ancient"), "Unknown ages must be refused.")
	TEST_ASSERT(prefs.set_preference_from_ui("age", AGE_OLD), "A listed age must be accepted.")
	TEST_ASSERT(prefs.set_preference_from_ui("gender", FEMALE), "A listed body type must be accepted.")
	TEST_ASSERT(prefs.save_character(), "The character must save.")
	prefs.write_preference(name, "Someone Else")
	prefs.write_preference(age, AGE_ADULT)
	TEST_ASSERT(prefs.load_character(), "The saved character must load.")
	TEST_ASSERT_EQUAL(prefs.read_preference(name), "Aldric of Rockhill", "The name must load back.")
	TEST_ASSERT_EQUAL(prefs.read_preference(age), AGE_OLD, "The age must load back.")
	TEST_ASSERT_EQUAL(prefs.read_preference(body_type), FEMALE, "The body type must load back.")
	TEST_ASSERT_EQUAL(prefs.read_preference(hand), 1, "The dominant hand must load back.")
	TEST_ASSERT_EQUAL(prefs.read_preference(pronouns), SHE_HER, "The pronouns must load back.")
	prefs.path = null
	fdel(json_path)
	fdel("[json_path].bak")

	prefs.pref_species = new /datum/species/aasimar
	prefs.load_preference_entries(list("real_name" = "<b>", "nickname" = "Al", "highlight_color" = "#FF0000", "gender" = "plural", "age" = "Ancient", "race_bonus" = STATKEY_INT, "selected_title" = "Puppet"), PREFERENCE_CHARACTER)
	TEST_ASSERT(length(prefs.read_preference(name)) > 1, "A bad stored name must become a random one.")
	TEST_ASSERT_EQUAL(prefs.read_preference(nickname), "Al", "A stored nickname must load.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/color/bare/nickname), "ff0000", "A nickname color stored with its # must load without it.")
	TEST_ASSERT_EQUAL(prefs.read_preference(body_type), MALE, "An unknown body type must fall back to masculine.")
	TEST_ASSERT_EQUAL(prefs.read_preference(age), AGE_ADULT, "An unknown age must fall back to adult.")
	TEST_ASSERT_EQUAL(prefs.read_preference(bonus), STATKEY_INT, "A bonus the species offers must load.")
	TEST_ASSERT_EQUAL(prefs.read_preference(title), "None", "A title of another species must be dropped.")
	TEST_ASSERT(!prefs.set_preference_from_ui("race_bonus", "wisdom"), "A bonus the species lacks must be refused.")
	TEST_ASSERT(!prefs.set_preference_from_ui("selected_title", "Puppet"), "A species without titles must refuse them.")

/// Choosing a species resets what belongs to the old one, and only playable species can be chosen
/datum/unit_test/preference_species

/datum/unit_test/preference_species/Run()
	var/datum/preferences/prefs = new
	var/list/options = compile_species_options()
	TEST_ASSERT(length(options), "Players must be offered species.")
	TEST_ASSERT(!prefs.choose_species("Not A Species"), "Unknown species must be refused.")
	TEST_ASSERT(!prefs.choose_species(prefs.pref_species.name), "Choosing the current species must do nothing.")
	for(var/list/option as anything in options)
		if(option["value"] == prefs.pref_species.name)
			continue
		prefs.job_preferences = list("Adventurer" = JP_HIGH)
		prefs.character_unsaved = FALSE
		TEST_ASSERT(prefs.choose_species(option["value"]), "[option["value"]] is offered, so it must be selectable.")
		TEST_ASSERT_EQUAL(prefs.pref_species.name, option["value"], "Choosing [option["value"]] must set it.")
		TEST_ASSERT(!length(prefs.job_preferences), "Choosing [option["value"]] must reset the classes.")
		TEST_ASSERT(prefs.character_unsaved, "Choosing [option["value"]] must mark the character as unsaved.")
		TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/choiced/by_species/title), "None", "Choosing [option["value"]] must reset the title.")
		var/bonus = prefs.read_preference(/datum/preference/choiced/by_species/bonus)
		TEST_ASSERT(isnull(bonus) || length(prefs.pref_species.custom_selection), "[option["value"]] must not keep a bonus it does not offer.")

/// Origin, patron and extra language load from old saves, refuse bad choices, survive a save and reach the character
/datum/unit_test/preference_origin

/datum/unit_test/preference_origin/Run()
	var/origin_type = /datum/preference/origin
	var/patron_type = /datum/preference/patron
	var/language_type = /datum/preference/choiced/by_species/language
	var/json_path = "data/preference_origin_test.json"
	fdel(json_path)
	var/datum/preferences/prefs = new
	prefs.load_preference_entries(list("origin" = GLOB.origins[/datum/origin/otava], "selected_patron" = /datum/patron/divine/noc, "extra_language" = /datum/language/elvish), PREFERENCE_CHARACTER)
	TEST_ASSERT_EQUAL(prefs.read_preference(origin_type), /datum/origin/otava, "An origin stored by an older save must load.")
	TEST_ASSERT_EQUAL(prefs.read_preference(patron_type), /datum/patron/divine/noc, "A stored patron must load.")
	TEST_ASSERT_EQUAL(prefs.read_preference(language_type), /datum/language/elvish, "A stored language must load.")
	prefs.load_preference_entries(list("selected_patron" = /datum/patron, "extra_language" = /datum/language/common), PREFERENCE_CHARACTER)
	TEST_ASSERT_NULL(prefs.read_preference(origin_type), "A missing origin must stay unchosen.")
	TEST_ASSERT_EQUAL(prefs.read_preference(patron_type), /datum/patron/divine/astrata, "An unknown patron must fall back to the default.")
	TEST_ASSERT_EQUAL(prefs.read_preference(language_type), "None", "A language that is not offered must fall back to none.")

	for(var/list/option as anything in compile_patron_options())
		if(option["value"] != "[prefs.read_preference(patron_type)]")
			TEST_ASSERT(prefs.choose_patron(option["value"]), "[option["name"]] is offered, so it must be selectable.")
	for(var/list/option as anything in compile_origin_options())
		TEST_ASSERT(prefs.choose_origin(option["value"]), "[option["name"]] is offered, so it must be selectable.")
	TEST_ASSERT(!prefs.choose_patron("/datum/patron/godless"), "A patron of a hidden faith must be refused.")
	TEST_ASSERT(!prefs.choose_patron("/datum/patron/divine"), "A patron without a name must be refused.")
	TEST_ASSERT(!prefs.choose_patron("nonsense"), "Nonsense must be refused as a patron.")
	TEST_ASSERT(!prefs.choose_origin("nonsense"), "Nonsense must be refused as an origin.")
	TEST_ASSERT(!prefs.choose_origin(null), "No origin must be refused.")

	prefs.pref_species = new /datum/species/human/northern
	TEST_ASSERT(!prefs.set_preference_from_ui("extra_language", "/datum/language/common"), "A language that is not offered must be refused.")
	TEST_ASSERT(prefs.set_preference_from_ui("extra_language", "/datum/language/orcish"), "An offered language must be accepted.")
	prefs.choose_patron("/datum/patron/divine/necra")
	var/mob/living/carbon/human/consistent/character = allocate(/mob/living/carbon/human/consistent)
	prefs.write_preference(origin_type, null)
	prefs.copy_to(character, FALSE)
	TEST_ASSERT(character.has_language(/datum/language/orcish), "Without an origin the extra language must be granted.")
	TEST_ASSERT_EQUAL(character.patron, GLOB.patronlist[/datum/patron/divine/necra], "The character must worship the chosen patron.")
	character = allocate(/mob/living/carbon/human/consistent)
	prefs.choose_origin("/datum/origin/otava")
	prefs.copy_to(character, FALSE)
	TEST_ASSERT(!character.has_language(/datum/language/orcish), "An origin with its own language must replace the extra one.")
	TEST_ASSERT(HAS_TRAIT(character, TRAIT_COLD_RESISTANCE), "The character must get the traits of the origin.")

	prefs.path = json_path
	TEST_ASSERT(prefs.save_preferences_now(), "The test savefile must be written.")
	TEST_ASSERT(prefs.save_character(), "The character must save.")
	prefs.choose_origin("/datum/origin/avar")
	prefs.choose_patron("/datum/patron/divine/noc")
	prefs.write_preference(language_type, "None")
	TEST_ASSERT(prefs.load_character(), "The saved character must load.")
	TEST_ASSERT_EQUAL(prefs.read_preference(origin_type), /datum/origin/otava, "The origin must load back.")
	TEST_ASSERT_EQUAL(prefs.read_preference(patron_type), /datum/patron/divine/necra, "The patron must load back.")
	TEST_ASSERT_EQUAL(prefs.read_preference(language_type), /datum/language/orcish, "The extra language must load back.")
	prefs.path = null
	fdel(json_path)
	fdel("[json_path].bak")

/// Food and drink slots load from old saves, fill in what is missing, and refuse things that are not offered or already in another slot
/datum/unit_test/preference_culinary

/datum/unit_test/preference_culinary/Run()
	var/culinary_type = /datum/preference/culinary
	var/datum/preferences/prefs = new
	prefs.load_preference_entries(list("culinary_preferences" = list(CULINARY_HATED_FOOD = /obj/item/reagent_containers/food/snacks/rogue/bread, CULINARY_FAVOURITE_FOOD = /obj/item/rogueweapon)), PREFERENCE_CHARACTER)
	var/list/loaded = prefs.read_preference(culinary_type)
	TEST_ASSERT_EQUAL(loaded[CULINARY_HATED_FOOD], /obj/item/reagent_containers/food/snacks/rogue/bread, "A stored food must load.")
	TEST_ASSERT_EQUAL(loaded[CULINARY_FAVOURITE_FOOD], /obj/item/reagent_containers/food/snacks/rogue/bread, "Something that is not food must become the default food.")
	TEST_ASSERT_EQUAL(loaded[CULINARY_FAVOURITE_DRINK], /datum/reagent/consumable/ethanol/beer, "A missing drink must become the default.")

	prefs.load_preference_entries(list(), PREFERENCE_CHARACTER)
	var/list/foods = compile_food_options()
	var/list/drinks = compile_drink_options()
	TEST_ASSERT(length(foods) > 2 && length(drinks) > 2, "Players must be offered foods and drinks.")
	var/food = foods[length(foods)]["value"]
	var/drink = drinks[length(drinks)]["value"]
	prefs.character_unsaved = FALSE
	TEST_ASSERT(prefs.choose_culinary(CULINARY_FAVOURITE_FOOD, food), "An offered food must be accepted.")
	TEST_ASSERT(prefs.character_unsaved, "Choosing a food must mark the character as unsaved.")
	TEST_ASSERT(prefs.choose_culinary(CULINARY_HATED_DRINK, drink), "An offered drink must be accepted.")
	TEST_ASSERT(!prefs.choose_culinary(CULINARY_HATED_FOOD, food), "The favourite food must not also be hated.")
	TEST_ASSERT(!prefs.choose_culinary(CULINARY_HATED_FOOD, drink), "A drink must be refused as a food.")
	TEST_ASSERT(!prefs.choose_culinary("Nonsense", food), "An unknown slot must be refused.")
	TEST_ASSERT(!prefs.choose_culinary(CULINARY_HATED_FOOD, "/obj/item/reagent_containers/food/snacks"), "A food that is not offered must be refused.")
	var/mob/living/carbon/human/consistent/character = allocate(/mob/living/carbon/human/consistent)
	prefs.copy_to(character, FALSE)
	TEST_ASSERT_EQUAL("[character.culinary_preferences[CULINARY_FAVOURITE_FOOD]]", food, "The character must love the chosen food.")
	var/list/groups = list()
	var/last_group
	for(var/list/option as anything in foods + drinks)
		if(option["group"] == last_group)
			continue
		last_group = option["group"]
		TEST_ASSERT(!(last_group in groups), "[last_group] must be listed in one block, as the picker gives it one heading.")
		groups += last_group

/// The matchmaking settings load from old saves, refuse what is not offered, and reach the character
/datum/unit_test/preference_relationships

/datum/unit_test/preference_relationships/Run()
	var/match_type = /datum/preference/subset/random_match
	var/gender_type = /datum/preference/choiced/listed/match_gender
	var/pronouns_type = /datum/preference/choiced/listed/pronouns
	var/datum/preferences/prefs = new
	prefs.load_preference_entries(list("random_match" = list("Cousin", "Nemesis", "Lover"), "random_match_on" = 1, "gender_choice" = SAME_GENDER, "species_blacklist" = null, "pronouns" = SHE_HER), PREFERENCE_CHARACTER)
	TEST_ASSERT_EQUAL(json_encode(prefs.read_preference(match_type)), json_encode(list("Lover", "Cousin")), "Stored relationships must load without unknown ones.")
	TEST_ASSERT_EQUAL(prefs.read_preference(gender_type), SAME_GENDER, "The stored gender choice must load.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/avoid_species), TRUE, "Listed species must be avoided by default.")
	TEST_ASSERT(prefs.set_preference_from_ui("random_match", list("Spouse", "Nemesis")), "A list of relationships must be accepted.")
	TEST_ASSERT(!prefs.set_preference_from_ui("random_match", "Spouse"), "Anything but a list must be refused.")

	var/mob/living/carbon/human/consistent/character = allocate(/mob/living/carbon/human/consistent)
	prefs.copy_to(character, FALSE)
	TEST_ASSERT_EQUAL(json_encode(character.random_match), json_encode(list("Spouse")), "The character must be matched as chosen.")
	character.random_match -= "Spouse"
	TEST_ASSERT_EQUAL(length(prefs.read_preference(match_type)), 1, "Matching a character must not change the setting.")

	prefs.set_preference_from_ui("pronouns", THEY_THEM)
	TEST_ASSERT(prefs.read_preference(pronouns_type) == THEY_THEM && prefs.read_preference(gender_type) == ANY_GENDER, "Neutral pronouns must allow any gender.")
	prefs.write_preference(gender_type, SAME_GENDER)
	TEST_ASSERT_EQUAL(prefs.read_preference(gender_type), ANY_GENDER, "Neutral pronouns must keep any gender.")

/// Who may see and answer a relationship ad
/datum/unit_test/relationship_ads

/datum/unit_test/relationship_ads/Run()
	var/list/me = list("ckey" = "a", "pronouns" = "he/him", "species" = "Elf", "species_filter" = list(), "blacklist" = TRUE, "age" = AGE_ADULT)
	var/list/ad = list("ckey" = "b", "pronouns" = "she/her", "species" = "Dwarf", "species_filter" = list(), "blacklist" = TRUE, "age" = AGE_OLD, "relations" = list("Parent", "Offspring", "Nemesis"))
	TEST_ASSERT_EQUAL(json_encode(SSfamilytree.OfferedRelations(ad, AGE_ADULT)), json_encode(list("Offspring")), "An old character can only be offered as a parent to an adult.")
	TEST_ASSERT(SSfamilytree.CanRequest(me, ad), "A matching ad must be shown.")
	TEST_ASSERT(!SSfamilytree.CanRequest(ad + list("relations" = list("Sibling")), ad), "Nobody may answer their own ad.")
	ad["species_filter"] = list("Elf")
	TEST_ASSERT(!SSfamilytree.CanRequest(me, ad), "An avoided species must not see the ad.")
	ad["blacklist"] = FALSE
	TEST_ASSERT(SSfamilytree.CanRequest(me, ad), "The only species allowed must see the ad.")
	me["age"] = AGE_OLD
	TEST_ASSERT(!SSfamilytree.CanRequest(me, ad), "An ad that offers nothing at this age must not be shown.")

/// Stands in for a client on the relationship board
/datum/relationship_test_client
	/// Id of the stand-in, which its ads and links are stored under
	var/ckey
	/// Looked up when the open preferences windows are refreshed. Never set
	var/volume_power_menu
	/// The preferences of the stand-in
	var/datum/preferences/prefs

/datum/relationship_test_client/New(ckey)
	src.ckey = ckey
	prefs = new
	prefs.parent = src
	prefs.path = "data/relationship_test_[ckey].json"
	fdel(prefs.path)
	prefs.write_preference(/datum/preference/choiced/by_species/age, AGE_ADULT)
	prefs.save_preferences_now()
	prefs.save_character()
	GLOB.directory[ckey] = src

/datum/relationship_test_client/Destroy()
	SSfamilytree.RemoveAd("[ckey]/[prefs.default_slot]")
	fdel(prefs.path)
	fdel("[prefs.path].bak")
	prefs.path = null
	prefs.parent = null
	prefs = null
	GLOB.directory -= ckey
	return ..()

/// One player answers another's ad, and the relationship is saved for both, turned off and removed
/datum/unit_test/relationship_board

/datum/unit_test/relationship_board/Run()
	var/datum/relationship_test_client/poster_client = allocate(/datum/relationship_test_client, "relationshipposter")
	var/datum/relationship_test_client/asker_client = allocate(/datum/relationship_test_client, "relationshipasker")
	var/datum/preferences/poster = poster_client.prefs
	var/datum/preferences/asker = asker_client.prefs

	TEST_ASSERT(!poster.relationship_board_act("post", list("relations" = list("Nemesis"), "text" = "")), "An ad for an unknown relationship must be refused.")
	TEST_ASSERT(poster.relationship_board_act("post", list("relations" = list("Sibling", "Cousin"), "text" = "Kin & <b>kith</b>")), "An ad must be posted.")
	var/list/board = asker.compile_relationship_board()
	TEST_ASSERT(!findtext(json_encode(board), "relationshipposter"), "The board must not give away a ckey.")
	var/list/ad
	for(var/list/entry in board["ads"])
		if(entry["name"] == poster.read_preference(/datum/preference/text/name/character))
			ad = entry
	TEST_ASSERT(ad, "The ad must be on the board of the other player.")
	TEST_ASSERT_EQUAL(ad["text"], "Kin & <b>kith</b>", "The ad must read as it was typed.")

	TEST_ASSERT(asker.relationship_board_act("request", list("token" = ad["token"], "relation" = "Sibling", "text" = "Hello")), "The ad must be answered.")
	var/list/request = poster.compile_relationship_board()["requests"][1]
	TEST_ASSERT_EQUAL(request["text"], "Hello", "The request must reach the poster.")
	TEST_ASSERT(!asker.relationship_board_act("accept", list("token" = request["token"])), "Only the poster may accept the request.")
	TEST_ASSERT(poster.relationship_board_act("accept", list("token" = request["token"])), "The poster must be able to accept the request.")

	for(var/datum/preferences/prefs in list(poster, asker))
		board = prefs.compile_relationship_board()
		TEST_ASSERT_EQUAL(length(board["links"]), 1, "Both must see the relationship.")
		TEST_ASSERT_EQUAL(length(prefs.get_savefile().get_character(1)["family_links"]), 1, "The relationship must be saved for both.")
	var/token = board["links"][1]["token"]
	asker.relationship_board_act("toggle_link", list("token" = token))
	var/list/link = poster.compile_relationship_board()["links"][1]
	TEST_ASSERT(link["disabled"] && !link["disabled_by_me"], "The poster must see that the other turned it off.")
	asker.relationship_board_act("toggle_link", list("token" = token))
	link = poster.compile_relationship_board()["links"][1]
	TEST_ASSERT(!link["disabled"], "Turning it back on must show for the poster.")
	poster.relationship_board_act("unlink", list("token" = token))
	TEST_ASSERT(!length(asker.family_links) && !length(poster.family_links), "Removing the relationship must remove it for both.")

/// Old stored values of the Misc settings load, writing them queues a save without marking the character, and themes cycle through every choice
/datum/unit_test/preference_misc

/datum/unit_test/preference_misc/Run()
	var/map_type = /datum/preference/choiced/listed/preferred_map
	var/theme_type = /datum/preference/choiced/tgui_theme
	var/datum/preferences/prefs = new
	var/map_name = config.maplist[1]
	prefs.load_preference_entries(list("preferred_map" = map_name, "window_theme" = "not_a_theme", "parchment_skin" = "vellum"), PREFERENCE_PLAYER)
	TEST_ASSERT_EQUAL(prefs.read_preference(map_type), map_name, "A stored map must load.")
	TEST_ASSERT_EQUAL(prefs.read_preference(theme_type), "ratwood", "An unknown theme must fall back to the default.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/choiced/parchment_skin), "vellum", "A stored parchment look must load.")
	prefs.character_unsaved = FALSE
	TEST_ASSERT(prefs.set_preference_from_ui("preferred_map", "No Preference"), "The preferred map must be clearable.")
	TEST_ASSERT(!prefs.set_preference_from_ui("preferred_map", "Not A Map"), "An unknown map must be refused.")
	TEST_ASSERT(PREFERENCE_PLAYER in prefs.pending_saves, "Misc settings must queue a player save.")
	TEST_ASSERT(!prefs.character_unsaved, "Misc settings must not mark the character as unsaved.")
	var/datum/preference/choiced/theme = GLOB.preference_entries[theme_type]
	var/list/seen = list()
	for(var/i in 1 to length(theme.choices))
		prefs.cycle_preference(theme_type)
		seen |= prefs.read_preference(theme_type)
	TEST_ASSERT_EQUAL(length(seen), length(theme.choices), "Cycling must reach every theme.")
	TEST_ASSERT_EQUAL(prefs.read_preference(theme_type), "ratwood", "Cycling through every theme must end where it began.")
	var/list/save_data = list("tgui_theme" = "azure_lane")
	prefs.migrate_legacy_preferences(save_data, new /datum/json_savefile)
	prefs.load_preference_entries(save_data, PREFERENCE_PLAYER)
	TEST_ASSERT_EQUAL(prefs.read_preference(theme_type), "ratwood", "Old saves must start on the Ratwood theme.")
	prefs.load_preference_entries(list("tgui_theme" = "azure_lane", "window_theme" = "azure_default"), PREFERENCE_PLAYER)
	TEST_ASSERT_EQUAL(prefs.read_preference(theme_type), "azure_default", "A theme picked after the switch must stay.")
	prefs.pending_saves.Cut()

/// The body settings load from old saves, follow the species and reach the character
/datum/unit_test/preference_body

/datum/unit_test/preference_body/Run()
	var/tone_type = /datum/preference/choiced/by_species/skin_tone
	var/taur_type = /datum/preference/choiced/by_species/taur
	var/first_type = /datum/preference/color/bare/body/mutant/first
	var/datum/preferences/prefs = new
	prefs.set_new_race(new /datum/species/demihuman)
	var/list/tones = prefs.pref_species.get_skin_list()
	var/tone = tones[tones[length(tones)]]
	var/list/bodies = prefs.pref_species.get_taur_list()
	var/list/stored = list("skin_tone" = tone, "mutant_skin" = 1, "body_size" = 1.1, "taur_type" = bodies[1], "taur_color" = "abc", "feature_mcolor" = "#A1B2C3", "update_mutant_colors" = 0)
	prefs.load_preference_entries(stored, PREFERENCE_CHARACTER)
	TEST_ASSERT_EQUAL(prefs.read_preference(tone_type), tone, "The stored skin tone must load.")
	TEST_ASSERT_EQUAL(prefs.read_preference(taur_type), bodies[1], "The stored taur body must load.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/color/bare/body/taur/base), "aabbcc", "A color of 3 digits must be widened.")
	TEST_ASSERT_EQUAL(prefs.read_preference(first_type), "a1b2c3", "A stored mutant color must load without its #.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/update_mutant_colors), FALSE, "The stored toggle must load.")

	var/mob/living/carbon/human/consistent/character = allocate(/mob/living/carbon/human/consistent)
	prefs.copy_to(character, FALSE)
	TEST_ASSERT_EQUAL(character.skin_tone, tone, "The character must get the skin tone.")
	TEST_ASSERT_EQUAL(character.mutant_skin, TRUE, "The character must get the mutant skin.")
	TEST_ASSERT_EQUAL(character.dna.features["mcolor"], "a1b2c3", "The character must get the mutant color.")
	TEST_ASSERT(abs(character.dna.features["body_size"] - 1.1) < 0.001, "The character must get the sprite scale.")
	TEST_ASSERT(locate(bodies[1]) in character.bodyparts, "The character must get the taur body.")

	TEST_ASSERT(prefs.set_preference_from_ui("taur_type", "[bodies[2]]"), "The window must be able to pick a taur body.")
	TEST_ASSERT_EQUAL(prefs.read_preference(taur_type), bodies[2], "The picked taur body must be kept as a typepath.")
	TEST_ASSERT(!prefs.set_preference_from_ui("taur_type", "/obj/item/bodypart/taur"), "A body the species lacks must be refused.")
	TEST_ASSERT(prefs.set_preference_from_ui("taur_type", "None"), "The window must be able to remove the taur body.")
	TEST_ASSERT_NULL(prefs.read_preference(taur_type), "None must read as no taur body.")
	TEST_ASSERT(!prefs.set_preference_from_ui("feature_mcolor", "#010101"), "A color that is too dark must be refused.")

	var/marking = GLOB.body_markings_per_limb[BODY_ZONE_CHEST][1]
	prefs.body_markings = list(BODY_ZONE_CHEST = list())
	prefs.body_markings[BODY_ZONE_CHEST][marking] = "123456"
	prefs.set_preference_from_ui("feature_mcolor", "#445566")
	TEST_ASSERT_EQUAL(prefs.body_markings[BODY_ZONE_CHEST][marking], "123456", "Marking colors must stay when updating them is off.")
	prefs.write_preference(/datum/preference/toggle/update_mutant_colors, TRUE)
	prefs.set_preference_from_ui("feature_mcolor", "#556677")
	TEST_ASSERT(prefs.body_markings[BODY_ZONE_CHEST][marking] != "123456", "Marking colors must be reset when updating them is on.")

	prefs.set_new_race(new /datum/species/lamia)
	TEST_ASSERT(prefs.read_preference(taur_type) in prefs.pref_species.get_taur_list(), "A species that is always a taur must get a taur body.")
	prefs.write_preference(taur_type, null)
	TEST_ASSERT_NOTNULL(prefs.read_preference(taur_type), "A species that is always a taur must keep a taur body.")
	prefs.set_new_race(new /datum/species/human/northern)
	TEST_ASSERT_NULL(prefs.read_preference(taur_type), "A species without taur bodies must lose it.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/toggle/mutant_skin), FALSE, "A species without mutant skin must lose it.")
	TEST_ASSERT(!prefs.set_preference_from_ui("feature_mcolor", "#445566"), "A species without mutant colors must not offer them.")
	TEST_ASSERT(!prefs.set_preference_from_ui("update_mutant_colors", 0), "A species without mutant colors must not offer to update them.")

/// Every setting the Features category can show has a kind the window draws, a value it accepts and a place to be stored
/datum/unit_test/preference_feature_controls

/datum/unit_test/preference_feature_controls/Run()
	var/datum/preferences/prefs = new
	var/list/special_keys = list("sprite_type", "preview_erect_state")
	for(var/customizer_type in GLOB.customizers)
		var/datum/customizer/customizer = CUSTOMIZER(customizer_type)
		for(var/choice_type in customizer.customizer_choices)
			var/datum/customizer_choice/choice = CUSTOMIZER_CHOICE(choice_type)
			var/datum/customizer_entry/entry = customizer.create_customizer_entry(prefs, choice_type)
			for(var/accessory_type in choice.sprite_accessories || list(null))
				if(accessory_type)
					choice.set_accessory_type(prefs, accessory_type, entry)
				for(var/list/control as anything in choice.get_controls(prefs, entry))
					var/key = control["key"]
					TEST_ASSERT(istext(control["name"]), "[choice_type] shows [key] without a name.")
					TEST_ASSERT(control["kind"] in list("style", "color", "toggle", "choiced", "details"), "[choice_type] shows [key] as an unknown kind.")
					TEST_ASSERT(control["kind"] == "style" || control["color_index"] || (key in special_keys) || (key in entry.vars), "[entry.type] has nowhere to store [key].")
					if(control["kind"] == "color")
						TEST_ASSERT(choice.change_control(prefs, entry, key, "#a1b2c3") || control["value"] == "#a1b2c3", "[choice_type] must accept a color for [key].")
					if(control["kind"] != "choiced")
						continue
					var/found = FALSE
					for(var/list/option as anything in control["options"])
						if(option["value"] == control["value"])
							found = TRUE
					TEST_ASSERT(found, "[choice_type] shows a value of [key] that is not among its options.")

	for(var/species_id in GLOB.species_list)
		var/species_type = GLOB.species_list[species_id]
		prefs.set_new_race(new species_type)
		TEST_ASSERT(islist(prefs.compile_feature_page()), "[species_type] must have a Features page.")
		TEST_ASSERT(islist(prefs.compile_description_page()), "[species_type] must have a Description page.")
		TEST_ASSERT_EQUAL(length(prefs.compile_marking_zones()), length(GLOB.marking_zones), "[species_type] must list every body part.")

/// The Description category previews what others really see and hear of a character with a hidden face
/datum/unit_test/descriptor_preview

/datum/unit_test/descriptor_preview/Run()
	var/datum/preferences/prefs = new
	prefs.set_new_race(new /datum/species/human/northern)
	prefs.validate_descriptors()
	var/mob/living/carbon/human/dummy/human = allocate(/mob/living/carbon/human/dummy)
	prefs.copy_to(human, FALSE, TRUE, TRUE)
	prefs.apply_descriptors(human)
	human.wear_mask = allocate(/obj/item/clothing/mask/rogue)
	human.wear_mask.flags_inv |= HIDEFACE
	var/list/preview = prefs.compile_descriptor_preview()
	TEST_ASSERT_EQUAL(preview["hidden_name"], human.get_visible_name(), "The name of a masked character must match.")
	TEST_ASSERT_EQUAL(preview["voice_name"], human.get_alt_name(TRUE), "The name of an unknown voice must match.")
	var/list/body_descriptors = human.get_extra_mob_descriptors() - /datum/mob_descriptor/age
	var/list/hidden_lines = build_cool_description_unknown(human.get_mob_descriptors_unknown(TRUE) - body_descriptors, human)
	TEST_ASSERT(length(hidden_lines), "A masked character must have details.")
	TEST_ASSERT_EQUAL(json_encode(preview["hidden_lines"]), json_encode(hidden_lines), "The details of a masked character must match.")
	var/list/shown_lines = build_cool_description(human.get_mob_descriptors(FALSE) - body_descriptors, human)
	TEST_ASSERT_EQUAL(json_encode(preview["shown_lines"]), json_encode(shown_lines), "The details of an unmasked character must match.")
	human.wear_mask = null

/// Hair details are painted and cut in the right pixels, show only on the hairstyle they were made for, follow its colors and survive a dye
/datum/unit_test/hair_details

/datum/unit_test/hair_details/Run()
	var/datum/preferences/prefs = new
	prefs.set_new_race(new /datum/species/human/northern)
	var/datum/customizer_entry/hair/entry = prefs.get_customizer_entry_of_type(/datum/customizer_entry/hair)
	var/hair_type = "[entry.customizer_type]"
	var/style = /datum/sprite_accessory/hair/head/afro_large
	var/other_style = /datum/sprite_accessory/hair/head/bob
	prefs.change_feature(hair_type, "accessory_type", "[style]")
	prefs.change_feature(hair_type, "hair_color", "#c08040")

	var/pixel_count = HAIR_DETAIL_SIZE * HAIR_DETAIL_SIZE
	var/empty = repeat_string(pixel_count, "0")
	var/first_pixel = (HAIR_DETAIL_SIZE * 4) + 11
	var/drawn = copytext(empty, 1, first_pixel) + "1x3" + copytext(empty, first_pixel + 3)
	var/icon_x = HAIR_DETAIL_LEFT + 10
	var/icon_y = HAIR_DETAIL_BOTTOM + HAIR_DETAIL_SIZE - 5
	TEST_ASSERT(prefs.change_feature(hair_type, "details", list("[SOUTH]" = drawn)), "The window must be able to paint on the hair.")
	TEST_ASSERT(prefs.change_feature(hair_type, "details", list("[NORTH]" = drawn, "[EAST]" = "bad", "3" = drawn)), "The window must be able to paint another side.")
	TEST_ASSERT_EQUAL(json_encode(entry.details), json_encode(list("[NORTH]" = drawn, "[SOUTH]" = drawn)), "Sides must be kept, and invalid ones dropped.")
	prefs.change_feature(hair_type, "details", list("[NORTH]" = empty))
	TEST_ASSERT_EQUAL(json_encode(entry.details), json_encode(list("[SOUTH]" = drawn)), "Clearing one side must leave the others.")
	prefs.change_feature(hair_type, "details", list("[NORTH]" = drawn))

	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human/dummy)
	prefs.copy_to(human, FALSE, TRUE, TRUE)
	var/obj/item/bodypart/head = human.get_bodypart(BODY_ZONE_HEAD)
	var/datum/bodypart_feature/hair/head/hair = locate() in head.bodypart_features
	for(var/dir in list(SOUTH, EAST))
		var/list/overlays = hair.get_bodypart_overlay(head)
		var/icon/picture = stack_overlays(overlays, dir)
		var/painted = dir == SOUTH
		TEST_ASSERT_EQUAL(LOWER_TEXT(picture.GetPixel(icon_x, icon_y)) == "#c08040", painted, "Only the painted side must have the painted pixel.")
		TEST_ASSERT_EQUAL(isnull(picture.GetPixel(icon_x + 1, icon_y)), painted, "Only the painted side must have the cut pixel.")
		TEST_ASSERT_EQUAL(LOWER_TEXT(picture.GetPixel(icon_x + 2, icon_y)) == LOWER_TEXT(BlendRGB("#c08040", "#FFFFFF", 0.25)), painted, "A lighter shade must be painted.")
		TEST_ASSERT_NOTNULL(picture.GetPixel(icon_x + 4, icon_y), "The rest of the hairstyle must stay.")

	var/datum/customizer_choice/bodypart_feature/hair/head/choice = CUSTOMIZER_CHOICE(entry.customizer_choice_type)
	var/datum/customizer_entry/hair/dye = new
	dye.hair_color = "#4080c0"
	var/datum/bodypart_feature/hair/head/dyed = new
	dyed.set_accessory_type(style, dye.hair_color, human)
	choice.customize_feature(dyed, human, null, dye)
	var/list/dyed_overlays = dyed.get_bodypart_overlay(head)
	var/icon/dyed_picture = stack_overlays(dyed_overlays, SOUTH)
	TEST_ASSERT_EQUAL(LOWER_TEXT(dyed_picture.GetPixel(icon_x, icon_y)), "#4080c0", "Dyed hair must keep its details, in the new color.")
	var/datum/bodypart_feature/hair/head/restyled = new
	restyled.set_accessory_type(other_style, dye.hair_color, human)
	choice.customize_feature(restyled, human, null, dye)
	TEST_ASSERT_NULL(restyled.get_details(), "A haircut must drop the details.")

	prefs.change_feature(hair_type, "accessory_type", "[other_style]")
	var/datum/bodypart_feature/hair/head/other = new
	other.set_accessory_type(other_style, null, human)
	choice.customize_feature(other, human, prefs, entry)
	TEST_ASSERT_NULL(other.get_details(), "Details must not show on another hairstyle.")
	prefs.change_feature(hair_type, "accessory_type", "[style]")
	TEST_ASSERT_EQUAL(length(entry.details), 2, "Details must return with their hairstyle.")

	var/savefile/save = new
	save["entry"] << entry
	var/datum/customizer_entry/hair/loaded
	save["entry"] >> loaded
	choice.validate_entry(prefs, loaded)
	TEST_ASSERT_EQUAL(json_encode(loaded.details), json_encode(entry.details), "Details must be saved with the character.")
	TEST_ASSERT_EQUAL(loaded.details_style, style, "Details must be saved with their hairstyle.")
	TEST_ASSERT(prefs.change_feature(hair_type, "details", null), "The window must be able to clear the details.")
	TEST_ASSERT_NULL(entry.details, "Cleared details must be gone.")

/// Features, markings, descriptors and brands change from the preferences window, and refuse what the character can't have
/datum/unit_test/preference_feature_changes

/datum/unit_test/preference_feature_changes/Run()
	var/datum/preferences/prefs = new
	prefs.set_new_race(new /datum/species/demihuman)
	var/datum/customizer_entry/hair/hair = prefs.get_customizer_entry_of_type(/datum/customizer_entry/hair)
	var/hair_type = "[hair.customizer_type]"
	var/datum/customizer_choice/hair_choice = CUSTOMIZER_CHOICE(hair.customizer_choice_type)
	var/style = hair_choice.sprite_accessories[3]
	prefs.character_unsaved = FALSE
	prefs.change_feature(hair_type, "accessory_type", "[style]")
	TEST_ASSERT_EQUAL(hair.accessory_type, style, "The window must be able to pick a hairstyle.")
	TEST_ASSERT(prefs.character_unsaved, "A changed feature must be saved with the character.")
	TEST_ASSERT(!prefs.change_feature(hair_type, "accessory_type", "/datum/sprite_accessory/penis/knotted"), "A style of another feature must be refused.")
	TEST_ASSERT(prefs.change_feature(hair_type, "hair_color", "#C9A96E"), "A typed color must be accepted.")
	TEST_ASSERT_EQUAL(hair.hair_color, "#c9a96e", "The hair must get the typed color.")
	TEST_ASSERT(!prefs.change_feature(hair_type, "hair_color", "#c9a9"), "An incomplete color must be refused.")
	prefs.change_feature(hair_type, "hair_color", "#000000")
	TEST_ASSERT(hair.hair_color != "#000000" && hair.hair_color != "#c9a96e", "A black color must be made lighter.")
	hair.dye_gradient = /datum/hair_gradient/none
	TEST_ASSERT(!prefs.change_feature(hair_type, "dye_color", "#c9a96e"), "The color of a gradient that is not shown must be refused.")
	var/gradient = GLOB.hair_gradients[length(GLOB.hair_gradients)]
	TEST_ASSERT(prefs.change_feature(hair_type, "dye_gradient", "[gradient]"), "The window must be able to pick a gradient.")
	TEST_ASSERT_EQUAL(hair.dye_gradient, gradient, "The gradient must be kept as a typepath.")
	TEST_ASSERT(prefs.change_feature(hair_type, "dye_color", "#c9a96e"), "The color of a shown gradient must be accepted.")
	TEST_ASSERT(!prefs.change_feature(hair_type, "customizer_type", 1), "Variables that are not settings must be refused.")

	var/zone = BODY_ZONE_CHEST
	var/list/names = assoc_to_keys(marking_list_of_zone_for_species(zone, prefs.pref_species))
	prefs.body_markings = list()
	for(var/i in 1 to MAXIMUM_MARKINGS_PER_LIMB)
		TEST_ASSERT(prefs.change_marking(zone, "add", null, names[i]), "A free marking must be added.")
	TEST_ASSERT(!prefs.change_marking(zone, "add", null, names[MAXIMUM_MARKINGS_PER_LIMB + 1]), "A body part must not take more markings than the limit.")
	TEST_ASSERT(prefs.change_marking(zone, "color", names[1], "#a1b2c3"), "A marking must take a color.")
	TEST_ASSERT_EQUAL(prefs.body_markings[zone][names[1]], "a1b2c3", "A marking color must be stored without its #.")
	TEST_ASSERT(!prefs.change_marking(zone, "move_up", names[1]), "The first marking can't move up.")
	TEST_ASSERT(prefs.change_marking(zone, "move_down", names[1]), "The first marking must move down.")
	TEST_ASSERT_EQUAL(prefs.body_markings[zone].Find(names[1]), 2, "A moved marking must trade places with the next one.")
	TEST_ASSERT_EQUAL(prefs.body_markings[zone][names[1]], "a1b2c3", "A moved marking must keep its color.")
	TEST_ASSERT_NOTNULL(prefs.body_markings[zone][names[2]], "A marking moved past must keep its color.")
	TEST_ASSERT(!prefs.change_marking(zone, "replace", names[1], names[2]), "A marking must not be on a body part twice.")
	TEST_ASSERT(prefs.change_marking(zone, "replace", names[1], names[MAXIMUM_MARKINGS_PER_LIMB + 1]), "A marking must be replaced by a free one.")
	TEST_ASSERT_EQUAL(prefs.body_markings[zone].Find(names[MAXIMUM_MARKINGS_PER_LIMB + 1]), 2, "A replacement must keep the place.")
	for(var/name in assoc_to_keys(prefs.body_markings[zone]))
		prefs.change_marking(zone, "remove", name)
	TEST_ASSERT(!(zone in prefs.body_markings), "A body part without markings must be dropped.")

	var/datum/descriptor_entry/described = prefs.descriptor_entries[1]
	var/datum/descriptor_choice/described_choice = DESCRIPTOR_CHOICE(described.descriptor_choice_type)
	var/picked = described_choice.descriptors[length(described_choice.descriptors)]
	TEST_ASSERT(prefs.change_descriptor("[described_choice.type]", "[picked]"), "The window must be able to pick a descriptor.")
	TEST_ASSERT_EQUAL(described.descriptor_type, picked, "The picked descriptor must be kept as a typepath.")
	TEST_ASSERT(!prefs.change_descriptor("[described_choice.type]", "/datum/mob_descriptor"), "A descriptor that is not offered must be refused.")
	TEST_ASSERT(prefs.change_descriptor("content_1", "A <b>Scar"), "A custom descriptor must take text.")
	var/datum/custom_descriptor_entry/custom = prefs.custom_descriptors[1]
	TEST_ASSERT_EQUAL(custom.content_text, "a bscar", "Custom text must be lowercase and without brackets.")
	TEST_ASSERT(prefs.change_descriptor("prefix_1", "[CUSTOM_PREFIX_LOOKS]"), "A custom descriptor must take a prefix.")
	TEST_ASSERT(!prefs.change_descriptor("prefix_1", 99), "An unknown prefix must be refused.")

	TEST_ASSERT(prefs.change_pref_brand("Head", "A \"rous\" head"), "A brand must be accepted.")
	TEST_ASSERT_EQUAL(prefs.pref_brands["Head"], html_encode("A \"rous\" head"), "A brand must be stored encoded.")
	TEST_ASSERT(prefs.change_pref_brand("Head", ""), "A brand must be cleared by empty text.")
	TEST_ASSERT(!("Head" in prefs.pref_brands), "A cleared brand must be dropped.")
	TEST_ASSERT(!prefs.change_pref_brand("Mouth", "x"), "A body part that takes no brand must be refused.")

/// Traits, loadout and presets must follow their rules when changed from the window, and survive a save
/datum/unit_test/preference_traits

/datum/unit_test/preference_traits/Run()
	var/datum/preferences/prefs = new
	prefs.pref_species = new /datum/species/human/northern
	prefs.write_preference(/datum/preference/choiced/by_species/taur, null)
	prefs.vices = list(new /datum/charflaw/noflaw)
	prefs.quirks = list()
	prefs.loadout = list()
	prefs.validate_traits()

	var/datum/asset/json/trait_options/asset = new
	var/list/options = asset.generate()
	for(var/kind in list("statpacks", "virtues", "quirks", "vices", "items"))
		var/list/names = list()
		TEST_ASSERT(length(options[kind]), "There must be [kind] to pick.")
		for(var/list/option as anything in options[kind])
			TEST_ASSERT(istext(option["name"]) && option["desc"], "[option["value"]] must have a name and a description.")
			names |= option["name"]
		if(kind == "vices")
			TEST_ASSERT_EQUAL(length(names), length(options[kind]), "No two vices may share a name.")

	var/datum/statpack/fated = GLOB.statpacks[/datum/statpack/wildcard/fated]
	var/list/first_stat = fated.compile_stats()[1]
	TEST_ASSERT(first_stat["name"] == STAT_STRENGTH && first_stat["low"] == -2 && first_stat["high"] == 2, "A random change must show its range.")

	TEST_ASSERT(!prefs.choose_trait("virtuetwo", "/datum/virtue/utility/performer"), "A second virtue must need its statpack.")
	TEST_ASSERT(prefs.choose_trait("statpack", "/datum/statpack/wildcard/virtuous"), "A statpack must be accepted.")
	TEST_ASSERT(prefs.choose_trait("virtue", "/datum/virtue/utility/linguist"), "A virtue must be accepted.")
	TEST_ASSERT(!prefs.choose_trait("virtuetwo", "/datum/virtue/utility/linguist"), "The same virtue must not be taken twice.")
	TEST_ASSERT(prefs.choose_trait("virtuetwo", "/datum/virtue/utility/performer"), "A second virtue must be accepted.")
	TEST_ASSERT(!prefs.choose_trait("quirk", "/datum/quirk/fabledlover"), "A quirk that conflicts with a virtue must be refused.")
	TEST_ASSERT(!prefs.choose_trait("quirk", "/datum/quirk"), "A quirk without a name must be refused.")
	TEST_ASSERT(!prefs.choose_trait("virtue", "/datum/quirk/pretty"), "A quirk must not pass for a virtue.")

	TEST_ASSERT(prefs.configure_trait("virtue", "/datum/virtue/utility/linguist", "language1", "/datum/language/orcish"), "A language must be accepted.")
	TEST_ASSERT(prefs.configure_trait("virtue", "/datum/virtue/utility/linguist", "language2", "/datum/language/elvish"), "Another language must be accepted.")
	TEST_ASSERT(!prefs.configure_trait("virtue", "/datum/virtue/utility/linguist", "language3", "/datum/language/orcish"), "A language must not be chosen twice.")
	TEST_ASSERT(prefs.configure_trait("virtue", "/datum/virtue/utility/linguist", "language1", "None"), "A language must be cleared.")
	TEST_ASSERT(!prefs.configure_trait("virtue", "/datum/virtue/utility/linguist", "name", "x"), "Variables that are not settings must be refused.")

	TEST_ASSERT(prefs.choose_trait("vice", "/datum/charflaw/lawless"), "A vice must be accepted.")
	TEST_ASSERT_EQUAL(length(prefs.vices), 1, "A real vice must take the place of none.")
	TEST_ASSERT(!prefs.choose_trait("vice", "/datum/charflaw/noflaw"), "Having no vice must not go with a vice.")
	TEST_ASSERT(!prefs.choose_trait("quirk", "/datum/quirk/noble"), "A quirk that conflicts with a vice must be refused.")
	TEST_ASSERT(prefs.choose_trait("vice", "/datum/charflaw/badsight"), "A second vice must be accepted.")
	TEST_ASSERT(!prefs.choose_trait("vice", "/datum/charflaw/colorblind"), "Vices that conflict must be refused.")
	TEST_ASSERT(prefs.configure_trait("vice", "/datum/charflaw/lawless", "my_crime", "<b>Theft"), "A crime must be accepted.")
	var/datum/charflaw/lawless/lawless = prefs.get_vice(/datum/charflaw/lawless)
	TEST_ASSERT_EQUAL(lawless.my_crime, html_encode("<b>Theft"), "A crime must be stored encoded.")
	TEST_ASSERT_EQUAL(prefs.get_quirk_points_earned(), 2, "Vices must give their points, less one.")

	TEST_ASSERT(prefs.choose_trait("quirk", "/datum/quirk/redolent"), "A quirk must be accepted.")
	TEST_ASSERT(prefs.configure_trait("quirk", "/datum/quirk/redolent", "scent", "old \"rous\""), "A scent must be accepted.")
	TEST_ASSERT_EQUAL(prefs.get_quirk_points_remaining(), 1, "A quirk must cost its points.")

	var/plain_item
	for(var/list/option as anything in options["items"])
		if(option["donator_only"])
			TEST_ASSERT(!prefs.add_loadout_item("[option["value"]]"), "Donator items must be refused for others.")
		TEST_ASSERT(length(option["layers"]), "[option["value"]] must have a picture.")
		TEST_ASSERT(option["group"] == "Misc" || (option["group"] in GLOB.loadout_categories), "[option["value"]] must have a known category.")
		if(!option["donator_only"] && !plain_item && !option["cost"] && !option["needs_nobility"])
			plain_item = option["value"]
	TEST_ASSERT(prefs.add_loadout_item("[plain_item]"), "An item must be accepted.")
	TEST_ASSERT(!prefs.add_loadout_item("[plain_item]"), "An item must not be taken twice.")
	TEST_ASSERT(prefs.change_loadout_item("[plain_item]", "name", "Keepsake"), "An item must be renamed.")
	TEST_ASSERT(!prefs.change_loadout_item("[plain_item]", "color", "purple"), "An unknown color must be refused.")
	var/color = GLOB.colorlist[GLOB.colorlist[1]]
	TEST_ASSERT(prefs.change_loadout_item("[plain_item]", "color", color), "A color on offer must be accepted.")

	prefs.write_preference(/datum/preference/choiced/by_species/language, /datum/language/dwarvish)
	TEST_ASSERT(prefs.change_trait_preset("save", 2), "A preset must be saved.")
	TEST_ASSERT(prefs.change_trait_preset("rename", 2, "Best <set>"), "A preset must be renamed.")
	TEST_ASSERT(!prefs.change_trait_preset("rename", 1, "Nothing"), "An empty preset has no name to change.")
	prefs.change_trait_preset("save", 2)
	prefs.write_preference(/datum/preference/choiced/by_species/language, "None")
	TEST_ASSERT_EQUAL(prefs.compile_trait_presets(prefs.trait_presets)[2]["name"], "Best <set>", "A preset must keep its name when saved again.")
	TEST_ASSERT(!prefs.change_trait_preset("save", 4), "There is no fourth preset.")
	TEST_ASSERT(!prefs.change_trait_preset("load", 1), "An empty preset must not load.")
	var/list/save_data = list()
	prefs.save_traits(save_data)
	prefs.save_trait_presets(save_data)
	prefs.remove_trait("virtue", "/datum/virtue/utility/linguist")
	prefs.remove_trait("quirk", "/datum/quirk/redolent")
	prefs.remove_trait("vice", "/datum/charflaw/lawless")
	prefs.remove_trait("vice", "/datum/charflaw/badsight")
	TEST_ASSERT(prefs.clear_loadout() && !length(prefs.loadout), "The loadout must be emptied.")
	TEST_ASSERT(istype(prefs.vices[1], /datum/charflaw/noflaw), "Removing every vice must leave the one for none.")
	prefs.choose_trait("statpack", "/datum/statpack/agile/swift")
	TEST_ASSERT(istype(prefs.virtuetwo, /datum/virtue/none), "The second virtue must go with its statpack.")
	prefs.load_trait_presets(save_data)
	TEST_ASSERT(prefs.change_trait_preset("load", 2), "A saved preset must load.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/choiced/by_species/language), /datum/language/dwarvish, "A preset must bring the extra language back.")
	var/list/restored = list()
	prefs.save_traits(restored)
	var/list/preset_keys = list()
	prefs.save_trait_presets(preset_keys)
	TEST_ASSERT_EQUAL(json_encode(restored), json_encode(save_data - preset_keys), "A preset must bring everything back.")
	TEST_ASSERT(islist(prefs.compile_traits()) && islist(prefs.compile_loadout()), "The pages must compile.")
	TEST_ASSERT_EQUAL(length(prefs.compile_trait_presets(prefs.trait_presets)), PRESET_SLOTS, "Every preset must be listed.")
	TEST_ASSERT_EQUAL(json_encode(prefs.compile_loadout_summary() - "name"), json_encode(prefs.compile_trait_presets(prefs.trait_presets)[2] - "name"), "The summary must match the preset that was just loaded.")

	var/list/old_data = list("vice2" = /datum/charflaw/clingy, "loadout3" = plain_item, "loadout_3_name" = "Old", "redolent_type" = "Positive", "redolent_scent" = "roses", "quirks" = list(/datum/quirk/redolent))
	prefs.load_traits(old_data)
	TEST_ASSERT(prefs.get_vice(/datum/charflaw/clingy), "A vice in a later slot must load.")
	TEST_ASSERT_EQUAL(prefs.loadout[1]["name"], "Old", "An item in a later slot must keep its name.")
	var/datum/quirk/redolent/redolent = prefs.quirks[1]
	TEST_ASSERT_EQUAL(redolent.scent, "roses", "A scent from an old save must load.")

	var/mob/living/carbon/human/consistent/character = allocate(/mob/living/carbon/human/consistent)
	prefs.copy_to(character, FALSE)
	TEST_ASSERT(character.has_flaw(/datum/charflaw/clingy), "The character must get the vices.")

	character.mind_initialize()
	var/datum/loadout_item/boots = /datum/loadout_item/babouche
	var/boots_path = initial(boots.path)
	prefs.loadout = list()
	TEST_ASSERT(prefs.add_loadout_item("[boots]") && prefs.change_loadout_item("[boots]", "wear", TRUE), "Boots must be wearable at spawn.")
	prefs.change_loadout_item("[boots]", "name", "Keepsake")
	character.equip_to_slot(new /obj/item/clothing/shoes/roguetown/boots(character.loc), SLOT_SHOES)
	var/obj/item/role_shoes = character.shoes
	prefs.apply_loadout(character)
	TEST_ASSERT(istype(character.shoes, boots_path), "The loadout boots must take the place of the role's.")
	TEST_ASSERT_EQUAL(character.shoes.name, "Keepsake", "A worn loadout item must have its name.")
	TEST_ASSERT(character.shoes.loadout_item, "A worn loadout item must be weakened like one from the stash.")
	TEST_ASSERT(role_shoes in character.held_items, "The role's boots must be kept in hand without a bag.")
	character.dropItemToGround(character.shoes, TRUE)
	character.equip_to_slot(new /obj/item/clothing/shoes/roguetown/boots(character.loc), SLOT_SHOES)
	role_shoes = character.shoes
	character.put_in_hands(new /obj/item/natural/feather(character.loc))
	prefs.apply_loadout(character)
	TEST_ASSERT_EQUAL(character.shoes, role_shoes, "Without room the role's boots must stay on.")
	TEST_ASSERT_EQUAL(character.mind.special_items["Keepsake"], boots_path, "An item that can't be worn must wait in the stash.")
	prefs.change_loadout_item("[boots]", "wear", FALSE)
	character.dropItemToGround(character.shoes, TRUE)
	prefs.apply_loadout(character)
	TEST_ASSERT_NULL(character.shoes, "An item must not be worn unasked.")
	TEST_ASSERT(!length(get_loadout_wear_slots(/obj/item/rogueweapon/sword/short)), "Weapons must not be worn at spawn.")

	var/list/shoes = list()
	var/list/bags = list()
	for(var/item_type in GLOB.loadout_items)
		var/datum/loadout_item/item = GLOB.loadout_items[item_type]
		var/list/slots = item.path && get_loadout_wear_slots(item.path)
		if(length(slots) == 1 && (SLOT_SHOES in slots))
			shoes += list(list("item" = item_type, "wear" = TRUE))
		if(length(slots) == 2 && (SLOT_BACK_R in slots) && (SLOT_BACK_L in slots) && ispath(item.path, /obj/item/storage))
			bags += list(list("item" = item_type, "wear" = TRUE))
	prefs.loadout = shoes.Copy(1, 3)
	TEST_ASSERT_EQUAL(length(prefs.get_loadout_clashes()), 1, "The second pair of shoes must be marked.")
	prefs.apply_loadout(character)
	var/datum/loadout_item/first_shoes = GLOB.loadout_items[shoes[1]["item"]]
	TEST_ASSERT_EQUAL(character.shoes?.type, first_shoes.path, "Loadout items must not replace each other.")
	prefs.loadout[2]["wear"] = FALSE
	TEST_ASSERT(!length(prefs.get_loadout_clashes()), "An item in the stash must not clash.")
	prefs.loadout = bags.Copy(1, 3)
	TEST_ASSERT(!length(prefs.get_loadout_clashes()), "Two bags must fit on the back.")
	character.drop_all_held_items()
	character.equip_to_slot(new /obj/item/storage/backpack/rogue/satchel(character.loc), SLOT_BACK_R)
	character.equip_to_slot(new /obj/item/storage/backpack/rogue/satchel(character.loc), SLOT_BACK_L)
	prefs.apply_loadout(character)
	for(var/list/entry as anything in prefs.loadout)
		var/datum/loadout_item/bag = GLOB.loadout_items[entry["item"]]
		TEST_ASSERT(character.backr.type == bag.path || character.backl.type == bag.path, "Both bags must take the place of the role's.")

	var/datum/loadout_item/costly
	for(var/item_type in GLOB.loadout_items)
		var/datum/loadout_item/item = GLOB.loadout_items[item_type]
		if(item.path && item.triumph_cost > costly?.triumph_cost)
			costly = item
	var/list/all_vices = prefs.vices
	prefs.vices = list()
	prefs.loadout = list(list("item" = boots))
	for(var/i in 1 to ceil(prefs.get_total_points() / costly.triumph_cost) + 1)
		prefs.loadout += list(list("item" = costly.type, "name" = "Costly [i]"))
	prefs.loadout += list(list("item" = boots, "name" = "Free"))
	var/unpaid_count = length(prefs.get_unpaid_loadout())
	TEST_ASSERT(unpaid_count, "Items beyond the points must be marked.")
	TEST_ASSERT(unpaid_count < length(prefs.loadout) - 2, "Items within the points must stay.")
	character.mind.special_items = list()
	prefs.apply_loadout(character)
	TEST_ASSERT_EQUAL(length(character.mind.special_items), length(prefs.loadout) - unpaid_count, "Items beyond the points must not be handed out.")
	TEST_ASSERT(character.mind.special_items["Costly 1"] && character.mind.special_items["Free"], "Earlier items come first, and free ones are never left out.")
	prefs.vices = all_vices

	character.drop_all_held_items()
	var/obj/item/role_belt = new /obj/item/storage/belt/rogue/leather(character.loc)
	var/obj/item/role_pouch = new /obj/item/storage/belt/rogue/pouch(character.loc)
	var/obj/item/stored = new /obj/item/natural/feather(character.loc)
	character.equip_to_slot(role_belt, SLOT_BELT)
	character.equip_to_slot(role_pouch, SLOT_BELT_R)
	SEND_SIGNAL(role_belt, COMSIG_TRY_STORAGE_INSERT, stored, null, TRUE, TRUE)
	TEST_ASSERT(prefs.wear_loadout_item(character, list("item" = /datum/loadout_item/belt_rope)), "A loadout belt must take the place of the role's.")
	TEST_ASSERT_EQUAL(stored.loc, character.belt, "What the role's belt held must move to the loadout belt.")
	TEST_ASSERT_EQUAL(character.beltr, role_pouch, "What hangs on the belt must stay there.")
	TEST_ASSERT_EQUAL(get(role_belt, /mob), character, "The role's belt must be kept.")

	var/started = TICK_USAGE
	for(var/i in 1 to 20)
		prefs.compile_traits()
	log_test("compile_traits: [TICK_DELTA_TO_MS(TICK_USAGE - started) / 20] ms, trait_options [length(json_encode(options))] bytes, page [length(json_encode(prefs.compile_traits()))] bytes")

/// Texts about the character keep their characters through a save, longer stored ones are kept but not accepted when typed, and only mp3 links are taken as songs
/datum/unit_test/preference_flavor_text

/datum/unit_test/preference_flavor_text/Run()
	var/json_path = "data/preference_flavor_text_test.json"
	fdel(json_path)
	var/datum/preferences/prefs = new
	prefs.path = json_path
	var/flavor_text = /datum/preference/text/profile/long/flavor_text
	var/rumours = /datum/preference/text/profile/long/rumours
	var/song_link = /datum/preference/text/profile/song_link
	var/text = "**Bold** & \"quoted\" <b>tag</b> &lt;\nПривет"
	TEST_ASSERT(prefs.set_preference_from_ui("flavortext", text), "A typed flavor text must be accepted.")
	prefs.save_character()
	prefs.clear_profile_texts()
	TEST_ASSERT_EQUAL(prefs.read_preference(flavor_text), "", "clear_profile_texts() must empty the flavor text.")
	prefs.load_character()
	TEST_ASSERT_EQUAL(prefs.read_preference(flavor_text), text, "A saved flavor text must load unchanged.")
	var/mob/living/carbon/human/dummy/human = allocate(/mob/living/carbon/human/dummy)
	prefs.copy_to(human, FALSE, TRUE, TRUE)
	TEST_ASSERT_EQUAL(human.flavortext, text, "The character must spawn with the flavor text.")

	var/list/too_long = list()
	for(var/i in 1 to 751)
		too_long += "я"
	too_long = too_long.Join()
	TEST_ASSERT(!prefs.set_preference_from_ui("rumour", too_long), "Rumours over the limit must be refused.")
	TEST_ASSERT(prefs.set_preference_from_ui("rumour", copytext_char(too_long, 2)), "Rumours at the limit must be accepted.")
	prefs.load_preference_entries(list("rumour" = too_long), PREFERENCE_CHARACTER)
	TEST_ASSERT_EQUAL(prefs.read_preference(rumours), too_long, "Stored rumours over the limit must load.")

	TEST_ASSERT(!prefs.set_preference_from_ui("ooc_extra", "https://files.catbox.moe/song.png"), "A picture must be refused as a song.")
	TEST_ASSERT(prefs.set_preference_from_ui("ooc_extra", "https://files.catbox.moe/song.mp3"), "An mp3 link must be accepted.")
	TEST_ASSERT(prefs.set_preference_from_ui("ooc_extra", ""), "An empty link must clear the song.")
	TEST_ASSERT_EQUAL(prefs.read_preference(song_link), "", "The song must be cleared.")

	var/datum/preferences_tab/settings/character/tab = new
	var/list/data = tab.tab_data(prefs)
	TEST_ASSERT(!("flavortext" in data["values"]), "The texts must not be sent while another category is shown.")
	tab.select_section("Flavor Text")
	data = tab.tab_data(prefs)
	TEST_ASSERT("flavortext" in data["values"], "The texts must be sent while their category is shown.")
	fdel(json_path)

/// Combat music and Unrevivable load from old saves, count as unsaved changes and reach the character
/datum/unit_test/preference_other

/datum/unit_test/preference_other/Run()
	var/music = /datum/preference/combat_music
	var/unrevivable = /datum/preference/toggle/unrevivable
	var/json_path = "data/preference_other_test.json"
	fdel(json_path)
	var/datum/preferences/prefs = new
	prefs.path = json_path
	TEST_ASSERT(prefs.save_preferences_now(), "The test savefile must be written.")
	prefs.load_preference_entries(list("combat_music" = /datum/combat_music/acolyte, "dnr" = 1), PREFERENCE_CHARACTER)
	TEST_ASSERT_EQUAL(prefs.read_preference(music), /datum/combat_music/acolyte, "A stored track must load.")
	TEST_ASSERT(prefs.read_preference(unrevivable), "A stored Unrevivable must load.")
	prefs.load_preference_entries(list("combat_music" = /datum/combat_music), PREFERENCE_CHARACTER)
	TEST_ASSERT_EQUAL(prefs.read_preference(music), /datum/combat_music/default, "An unknown track must fall back to the default.")
	TEST_ASSERT(!prefs.read_preference(unrevivable), "A save without Unrevivable must load as revivable.")

	TEST_ASSERT(!prefs.write_preference(music, "/datum/combat_music"), "A track that is not on the list must be refused.")
	TEST_ASSERT(prefs.write_preference(music, "/datum/combat_music/acolyte"), "A picked track must be accepted.")
	TEST_ASSERT(prefs.set_preference_from_ui("dnr", 1), "Unrevivable must be changeable from the window.")
	prefs.save_character()
	prefs.write_preference(music, /datum/combat_music/default)
	prefs.load_character()
	TEST_ASSERT_EQUAL(prefs.read_preference(music), /datum/combat_music/acolyte, "A saved track must survive a reload.")
	TEST_ASSERT(prefs.read_preference(unrevivable), "A saved Unrevivable must survive a reload.")

	var/mob/living/carbon/human/consistent/human = allocate(/mob/living/carbon/human/consistent)
	prefs.copy_to(human, FALSE, TRUE, TRUE)
	var/datum/combat_music/track = GLOB.cmode_tracks_by_type[/datum/combat_music/acolyte]
	TEST_ASSERT_EQUAL(human.cmode_music_override_name, track.name, "The character must spawn with the picked track.")

	var/datum/asset/json/combat_music_options/asset = new
	TEST_ASSERT_EQUAL(length(asset.generate()), length(GLOB.cmode_tracks_by_type), "Every track must be offered.")
	prefs.path = null
	fdel(json_path)
	fdel("[json_path].bak")

/// Class levels, the choice for taken classes and special roles change through the window's procs and survive a reload
/datum/unit_test/preference_classes

/datum/unit_test/preference_classes/Run()
	var/json_path = "data/preference_classes_test.json"
	fdel(json_path)
	var/datum/preferences/prefs = new
	prefs.path = json_path
	TEST_ASSERT(prefs.save_preferences_now(), "The test savefile must be written.")
	prefs.ResetJobs()
	prefs.be_special = list()
	var/list/titles = assoc_to_keys(prefs.compile_class_page()["classes"])
	var/first = "Knight"
	var/second = "Squire"
	var/villain = GLOB.villain_positions[1]
	TEST_ASSERT(!length(list(first, second, villain) - titles), "Classes of this map and villain classes must be offered.")
	for(var/unused_type in SSmapping.map_adjustment?.blacklist)
		var/datum/job/unused = SSjob.GetJobType(unused_type)
		TEST_ASSERT(!(unused.title in titles), "[unused.title] is not on this map, so it must not be offered.")
		TEST_ASSERT(!prefs.choose_class_level(unused.title, JP_LOW), "[unused.title] is not on this map, so it must be refused.")

	TEST_ASSERT(prefs.choose_class_level(first, JP_HIGH), "A class must be settable to high.")
	TEST_ASSERT(prefs.choose_class_level(second, JP_HIGH), "Another class must be settable to high.")
	TEST_ASSERT_EQUAL(prefs.job_preferences[first], JP_MEDIUM, "A new high class must move the old one to medium.")
	TEST_ASSERT_EQUAL(prefs.get_top_class(), SSjob.GetJob(second), "The high class must be the top class.")
	TEST_ASSERT(prefs.choose_class_level(first, 0), "A class must be removable.")
	TEST_ASSERT(!(first in prefs.job_preferences), "A class set to never must not stay on the list.")
	TEST_ASSERT(!prefs.choose_class_level(first, 7), "An unknown level must be refused.")
	TEST_ASSERT(!prefs.choose_class_level("No Such Class", JP_LOW), "An unknown class must be refused.")
	TEST_ASSERT(prefs.choose_class_level(villain, JP_LOW), "A villain class must be settable.")

	TEST_ASSERT(prefs.toggle_villain_role(ROLE_MANIAC), "A special role must be settable.")
	TEST_ASSERT(!prefs.toggle_villain_role("no such role"), "An unknown role must be refused.")
	prefs.joblessrole = BERANDOMJOB
	prefs.save_character()
	prefs.ResetJobs()
	prefs.toggle_villain_role(ROLE_MANIAC)
	prefs.joblessrole = RETURNTOLOBBY
	prefs.load_character()
	TEST_ASSERT_EQUAL(prefs.job_preferences[second], JP_HIGH, "A saved class must survive a reload.")
	TEST_ASSERT(ROLE_MANIAC in prefs.be_special, "A saved special role must survive a reload.")
	TEST_ASSERT_EQUAL(prefs.joblessrole, BERANDOMJOB, "The choice for taken classes must survive a reload.")

	TEST_ASSERT_EQUAL(length(prefs.compile_class_page()["roles"]), length(GLOB.special_roles_rogue), "Every special role must be sent.")
	prefs.choose_class_level("Knight", JP_HIGH)
	var/outfit = "[/datum/job/roguetown/knight]"
	TEST_ASSERT(prefs.choose_preview_outfit(outfit), "The top class must be wearable by the character view.")
	TEST_ASSERT(!prefs.choose_preview_outfit("no such outfit"), "An unknown outfit must be refused.")
	prefs.choose_class_level("Knight", 0)
	TEST_ASSERT_NULL(prefs.preview_outfit, "Removing the class must take its outfit off.")

	var/datum/asset/json/class_options/asset = new
	var/list/described = list()
	for(var/list/option as anything in asset.generate())
		described += option["title"]
	TEST_ASSERT(!length(titles - described), "Every class must have a description entry.")
	prefs.path = null
	fdel(json_path)
	fdel("[json_path].bak")

/// Every look of every lobby button has an icon state, before and during the round
/datum/unit_test/lobby_buttons

/datum/unit_test/lobby_buttons/Run()
	var/old_state = SSticker.current_state
	for(var/button_type in subtypesof(/atom/movable/screen/lobby/button))
		var/atom/movable/screen/lobby/button/button = allocate(button_type)
		for(var/state in list(GAME_STATE_PREGAME, GAME_STATE_PLAYING))
			SSticker.current_state = state
			button.update_button()
			for(var/look in list("", "_highlighted", "_pressed"))
				if(!icon_exists(button.icon, "[button.button_state][look]"))
					TEST_FAIL("[button_type] has no icon state [button.button_state][look].")
	var/atom/movable/screen/lobby/button/spectate/spectate = allocate(/atom/movable/screen/lobby/button/spectate)
	SSticker.current_state = GAME_STATE_PREGAME
	spectate.update_button()
	TEST_ASSERT(!spectate.enabled && istext(spectate.get_lock_reason()), "Spectate must be locked before the round and say why.")
	var/mob/dead/new_player/player = allocate(/mob/dead/new_player)
	var/ready_before = SSticker.totalPlayersReady
	player.set_ready(PLAYER_READY_TO_PLAY)
	player.set_ready(PLAYER_READY_TO_PLAY)
	TEST_ASSERT_EQUAL(SSticker.totalPlayersReady, ready_before + 1, "Readying must count the player once.")
	TEST_ASSERT(player.toggle_ready(), "A ready player must be able to take it back.")
	TEST_ASSERT_EQUAL(SSticker.totalPlayersReady, ready_before, "Taking it back must lower the count.")
	SSticker.current_state = GAME_STATE_PLAYING
	spectate.update_button()
	TEST_ASSERT(spectate.enabled, "Spectate must open once the round has started.")
	SSticker.current_state = old_state
	var/atoms_state = SSatoms.initialized
	SSatoms.initialized = INITIALIZATION_INSSATOMS
	var/datum/hud/new_player/lobby = new(player)
	var/atom/movable/screen/lobby/button/character/character = locate() in lobby.static_inventory
	var/locked_while_loading = !character.enabled
	SSatoms.initialized = atoms_state
	SEND_SIGNAL(SSatoms, COMSIG_SUBSYSTEM_POST_INITIALIZE)
	TEST_ASSERT(locked_while_loading, "Character must be locked while the map loads.")
	TEST_ASSERT(character.enabled, "Character must open as soon as the map has loaded.")
	qdel(lobby)

/// A class says everything about a character that rules it out, with what it allows instead
/datum/unit_test/preference_class_requirements

/datum/unit_test/preference_class_requirements/Run()
	var/datum/preferences/prefs = new
	var/datum/job/roguetown/job = new
	job.allowed_races = list(prefs.pref_species.type)
	job.allowed_sexes = list(MALE, FEMALE)
	job.allowed_ages = list(AGE_ADULT)
	job.allowed_patrons = null
	prefs.write_preference(/datum/preference/choiced/by_species/age, AGE_ADULT)
	TEST_ASSERT_EQUAL(length(prefs.get_character_mismatches(job)), 0, "A fitting character must have nothing to fix.")
	job.allowed_races = null
	job.disallowed_races = list(prefs.pref_species.type)
	job.allowed_ages = list(AGE_OLD)
	job.allowed_patrons = list(/datum/patron/divine/noc)
	prefs.write_preference(/datum/preference/patron, /datum/patron/divine/astrata)
	var/list/lines = prefs.get_character_mismatches(job)
	TEST_ASSERT_EQUAL(length(lines), 3, "The species, age and patron must all be listed: [lines.Join(" ")]")
	TEST_ASSERT(findtext(lines[1], "any but [prefs.pref_species.name]"), "A class that refuses one species must name it: [lines[1]]")
	TEST_ASSERT(findtext(lines[2], AGE_OLD), "The allowed age must be named: [lines[2]]")
	TEST_ASSERT(findtext(lines[3], "Noc"), "The allowed patron must be named: [lines[3]]")
	job.allowed_patrons = GLOB.patrons_by_faith[/datum/faith/divine]
	TEST_ASSERT(findtext(describe_allowed_patrons(job), "any of the"), "A whole faith must be named as one: [describe_allowed_patrons(job)]")
	for(var/datum/job/real_job as anything in SSjob.occupations)
		describe_allowed_species(real_job)
		describe_allowed_patrons(real_job)
		real_job.get_limited_subclasses()

/// The late join and lobby windows list what they should
/datum/unit_test/lobby_windows

/datum/unit_test/lobby_windows/Run()
	var/mob/dead/new_player/player = allocate(/mob/dead/new_player)
	player.LateChoices()
	TEST_ASSERT_NULL(player.late_join, "Nobody can pick a class without a client.")
	var/datum/late_join/window = new(player)
	window.groups = list(window.compile_siege_group("Goblin", "BECOME A GOBLIN"))
	TEST_ASSERT(window.is_offered("Goblin"), "A listed class must be joinable.")
	TEST_ASSERT(!window.is_offered("Grand Duke"), "A class that is not listed must be refused.")
	window.open(FALSE)
	TEST_ASSERT(!window.has_changed(player), "The classes must not be checked again at once.")
	COOLDOWN_RESET(window, refresh_cooldown)
	TEST_ASSERT(window.has_changed(player), "The first check after opening must send the classes.")
	COOLDOWN_RESET(window, refresh_cooldown)
	TEST_ASSERT(!window.has_changed(player), "The classes must not be sent again while nothing changes.")
	qdel(window)
	TEST_ASSERT(islist(SSlobbymenu.compile_ready_departments()), "The lobby window must work with nobody ready.")
	SSlobbymenu.check_window_changes()
	var/revision = SSlobbymenu.window_revision
	SSlobbymenu.check_window_changes()
	TEST_ASSERT_EQUAL(SSlobbymenu.window_revision, revision, "The lobby window must not be sent again while nothing changes.")
	SSlobbymenu.sent_start += 5 SECONDS
	SSlobbymenu.check_window_changes()
	TEST_ASSERT_EQUAL(SSlobbymenu.window_revision, revision + 1, "The lobby window must be sent again when the start moves.")
	for(var/datum/job/job as anything in SSjob.occupations)
		TEST_ASSERT(istext(get_department_color(SSjob.bitflag_to_department(job.department_flag))), "[job.title] must have a department color.")

/// The gnoll and familiar settings load from old saves, refuse what is not on offer, survive a reload and reach the gnoll
/datum/unit_test/preference_forms

/datum/unit_test/preference_forms/Run()
	var/json_path = "data/preference_forms_test.json"
	fdel(json_path)
	var/datum/preferences/prefs = new
	prefs.path = json_path
	TEST_ASSERT(prefs.save_preferences_now(), "The test savefile must be written.")
	TEST_ASSERT(prefs.set_preference_from_ui("gnoll_name", random_gnoll_name()), "A random gnoll name must be valid.")
	for(var/prefix in GLOB.wolf_prefixes)
		for(var/suffix in GLOB.wolf_suffixes)
			if(!reject_bad_name("[prefix] [suffix]"))
				TEST_FAIL("[prefix] [suffix] must be a valid name.")

	prefs.load_preference_entries(list(
		"gnoll_name" = "Bloody Maw",
		"gnoll_pelt_type" = "nightpelt",
		"gnoll_genitals_breasts" = 1,
		"gnoll_descriptor_fur" = /datum/mob_descriptor/fur/mangy,
		"gnoll_statpack" = /datum/statpack/wildcard/virtuous,
		"gnoll_flavortext" = "Smells of blood.",
		"familiar_name" = null,
		"familiar_specie" = /mob/living/simple_animal/pet/familiar/rune_rat,
		"familiar_flavortext" = "Glows.",
	), PREFERENCE_CHARACTER)
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/gnoll_statpack), /datum/statpack/wildcard/fated, "Gnolls must not get the statpack for a second virtue.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/familiar_type), /mob/living/simple_animal/pet/familiar/rune_rat, "A stored familiar must load.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/text/profile/long/flavor_text/familiar), "Glows.", "A stored familiar text must load.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/text/profile/long/flavor_text), "", "The texts of the forms must not reach the character.")

	TEST_ASSERT(prefs.set_preference_from_ui("gnoll_descriptor_height", "/datum/mob_descriptor/height/giant"), "A listed height must be accepted.")
	TEST_ASSERT(!prefs.set_preference_from_ui("gnoll_descriptor_height", "/datum/mob_descriptor/body/lean"), "A build must be refused as a height.")
	TEST_ASSERT(!prefs.write_preference(/datum/preference/familiar_type, "/mob/living/carbon/human"), "Only familiars must be accepted.")
	TEST_ASSERT(!prefs.set_preference_from_ui("familiar_headshot_link", "https://files.catbox.moe/song.mp3"), "A song must be refused as a headshot.")
	TEST_ASSERT(prefs.set_preference_from_ui("familiar_ooc_extra_link", "https://files.catbox.moe/song.mp3"), "A song must be accepted as the extra.")
	TEST_ASSERT(prefs.write_preference(/datum/preference/gnoll_statpack, /datum/statpack/wildcard/fated), "A statpack must be accepted.")
	prefs.clear_profile_texts()
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/text/profile/long/flavor_text/gnoll), "Smells of blood.", "Clearing the character's texts must leave the gnoll's.")

	prefs.save_character()
	prefs.write_preference(/datum/preference/text/name/gnoll, "Other Name")
	prefs.write_preference(/datum/preference/choiced/gnoll_descriptor/height, /datum/mob_descriptor/height/tiny)
	prefs.load_character()
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/text/name/gnoll), "Bloody Maw", "The gnoll's name must survive a reload.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/choiced/gnoll_descriptor/height), /datum/mob_descriptor/height/giant, "The gnoll's height must survive a reload.")
	TEST_ASSERT_EQUAL(prefs.read_preference(/datum/preference/text/name/familiar), "", "A familiar without a name must stay without one.")

	var/mob/living/carbon/human/consistent/human = allocate(/mob/living/carbon/human/consistent)
	prefs.copy_to(human, FALSE, TRUE, skip_normal_prefs = TRUE)
	TEST_ASSERT_EQUAL(human.real_name, "Bloody Maw", "A gnoll must spawn with its own name.")

	var/datum/preferences_tab/settings/character/tab = new
	TEST_ASSERT(!("gnoll_flavortext" in tab.tab_data(prefs)["values"]), "The gnoll's texts must not be sent while another category is shown.")
	tab.select_section("Gnoll")
	TEST_ASSERT("gnoll_flavortext" in tab.tab_data(prefs)["values"], "The gnoll's texts must be sent while it is shown.")
	var/datum/asset/json/familiar_options/asset = new
	TEST_ASSERT_EQUAL(length(asset.generate()), length(GLOB.familiar_display_names), "Every familiar must be offered.")
	prefs.path = null
	fdel(json_path)
	fdel("[json_path].bak")

/// Every background of the character view exists, and the button goes through them both ways
/datum/unit_test/preference_preview_background

/datum/unit_test/preference_preview_background/Run()
	var/background = /datum/preference/choiced/preview_background
	var/datum/preference/choiced/entry = GLOB.preference_entries[background]
	var/list/states = icon_states('icons/turf/roguefloor.dmi') + icon_states('icons/turf/floors.dmi')
	for(var/state in entry.get_choices())
		TEST_ASSERT(state in states, "[state] must be a floor.")
	var/datum/preferences/prefs = new
	prefs.write_preference(background, "black")
	prefs.cycle_preference(background, -1)
	TEST_ASSERT_EQUAL(prefs.read_preference(background), "snow", "Going back from the first must give the last.")
	prefs.cycle_preference(background)
	TEST_ASSERT_EQUAL(prefs.read_preference(background), "black", "Going on from the last must give the first.")

/// The Actors window lists people under their department
/datum/unit_test/actors_window

/datum/unit_test/actors_window/Run()
	var/list/old_actors = GLOB.actors_list
	GLOB.actors_list = list("Church" = list("mob1" = list("name" = "Aldric", "species" = "Humen", "title" = "Bishop", "order" = 1)), "Noblemen" = list())
	var/list/departments = GLOB.actors_window.ui_data()["departments"]
	GLOB.actors_list = old_actors
	TEST_ASSERT_EQUAL(length(departments), 1, "Empty departments must be left out.")
	TEST_ASSERT_EQUAL(departments[1]["actors"][1]["name"], "Aldric", "The actor must be listed.")

/// The class details window can show every class, and none has stats that would add up with those of its subclasses
/datum/unit_test/class_details

/datum/unit_test/class_details/Run()
	for(var/datum/job/job as anything in SSjob.occupations)
		if(length(job.job_subclasses) && length(job.job_stats))
			TEST_FAIL("[job.type] has both class and subclass stats, which add up.")
		var/list/details = job.ui_static_data()
		if(length(details["subclasses"]) != length(job.get_all_subclass_types()))
			TEST_FAIL("[job.type] must show every subclass.")
		var/list/all_perks = list(details["shared"])
		for(var/list/subclass as anything in details["subclasses"])
			all_perks += list(subclass["perks"])
			for(var/list/skill as anything in subclass["skills"])
				if(!skill["name"] || !skill["level"])
					TEST_FAIL("[job.type], [subclass["name"]]: a skill has no name or level.")
		for(var/list/perks as anything in all_perks)
			for(var/list/stat as anything in perks["stats"] + perks["stat_limits"])
				if(!isnum(stat["value"]))
					TEST_FAIL("[job.type]: [stat["name"]] has no number.")

/// Loadout items offer a color for each detail that shows, and spawn with the chosen ones instead of those of the realm
/datum/unit_test/loadout_detail_colors

/datum/unit_test/loadout_detail_colors/Run()
	var/datum/preferences/prefs = new
	var/dye = GLOB.colorlist[GLOB.colorlist[length(GLOB.colorlist)]]
	var/detailed_items = 0
	for(var/item_type in GLOB.loadout_items)
		var/datum/loadout_item/item = GLOB.loadout_items[item_type]
		if(!item.path)
			continue
		var/list/entry = list("item" = item_type)
		prefs.loadout = list(entry)
		var/list/dye_keys = list()
		for(var/list/layer as anything in get_item_layers(item.path))
			dye_keys += layer["dye_key"]
		for(var/key in list("detail_color", "altdetail_color"))
			if(prefs.change_loadout_item("[item_type]", key, dye) != (key in dye_keys))
				TEST_FAIL("[item_type] must take [key] only if it has that detail.")
		if(length(dye_keys) == 1)
			continue
		detailed_items++
		var/obj/item/spawned = allocate(item.path)
		customize_loadout_item(spawned, entry)
		for(var/key in dye_keys - "color")
			if(spawned.vars[key] != dye)
				TEST_FAIL("[item_type] must spawn with its [key].")
	TEST_ASSERT(detailed_items, "Some items must have details.")
	for(var/list/option as anything in compile_loadout_options())
		for(var/list/layer as anything in option["layers"])
			if(!layer["sprite"])
				TEST_FAIL("[option["value"]] has no picture in the spritesheet.")

	prefs.loadout = list(list("item" = GLOB.loadout_items[1], "color" = dye, "detail_color" = dye, "altdetail_color" = dye))
	var/list/save_data = list()
	prefs.save_traits(save_data)
	prefs.load_traits(save_data)
	TEST_ASSERT_EQUAL(prefs.loadout[1]["detail_color"], dye, "The detail color must survive a save.")
	TEST_ASSERT_EQUAL(prefs.loadout[1]["altdetail_color"], dye, "The second detail color must survive a save.")
	TEST_ASSERT(!prefs.change_loadout_item("[GLOB.loadout_items[1]]", "detail_color", "purple"), "An unknown color must be refused.")

/// Every style of a feature with a tile area, and every marking, must have a picture that exists, and the character must be drawn for them.
/datum/unit_test/feature_pictures

/datum/unit_test/feature_pictures/Run()
	var/datum/asset/json/feature_options/asset = get_asset_datum(/datum/asset/json/feature_options)
	var/list/options = asset.generate()
	for(var/choice_type in options["styles"])
		var/datum/customizer_choice/organ/choice = CUSTOMIZER_CHOICE(text2path(choice_type))
		var/expects_picture = istype(choice) && choice.tile_area
		for(var/list/option as anything in options["styles"][choice_type])
			var/list/picture = option["picture"]
			if(!expects_picture)
				TEST_ASSERT_NULL(picture, "[choice_type] must have no pictures without a tile area.")
				continue
			var/datum/sprite_accessory/accessory = SPRITE_ACCESSORY(option["value"])
			if(accessory.icon_state && !length(picture["layers"]))
				TEST_FAIL("[accessory.type] has no icon state to show.")
	for(var/name in options["markings"])
		var/list/picture = options["markings"][name]
		var/datum/body_marking/marking = GLOB.body_markings[name]
		for(var/zone in picture["zones"])
			for(var/gender in list("m", "f"))
				if(!icon_exists(marking.icon, picture["zones"][zone][gender]))
					TEST_FAIL("[name] has no icon state [picture["zones"][zone][gender]].")
	for(var/set_name in options["marking_sets"])
		for(var/name in options["marking_sets"][set_name])
			TEST_ASSERT(name in options["markings"], "[set_name] has the unknown marking [name].")

	var/datum/preferences/prefs = new
	prefs.draw_feature_guide("markings", SOUTH)
	UNTIL(prefs.feature_guide)
	TEST_ASSERT(length(prefs.feature_guide?["bare"]), "The character must be drawn for markings.")

/// PQ is read from disk once and then kept, so an adjustment must reach both
/datum/unit_test/player_quality

/datum/unit_test/player_quality/Run()
	var/folder = "data/player_saves/u/unittestquality/"
	fdel(folder)
	GLOB.player_quality -= "unittestquality"
	TEST_ASSERT_EQUAL(get_playerquality("unittestquality"), 0, "A new player must start at 0.")
	adjust_playerquality(5, "UnitTestQuality")
	TEST_ASSERT_EQUAL(get_playerquality("unittestquality"), 5, "An adjustment must show at once.")
	GLOB.player_quality -= "unittestquality"
	TEST_ASSERT_EQUAL(get_playerquality("unittestquality"), 5, "An adjustment must be saved.")
	GLOB.player_quality -= "unittestquality"
	fdel(folder)

/// The stand-in of the character view is reused, so a limb changed by a vice must be put back for the next look
/datum/unit_test/preview_limbs

/datum/unit_test/preview_limbs/Run()
	var/datum/preferences/prefs = new
	var/mob/living/carbon/human/dummy/mannequin = allocate(/mob/living/carbon/human/dummy)
	prefs.vices = list(new /datum/charflaw/limbloss/arm_r)
	prefs.copy_to(mannequin, FALSE, TRUE, TRUE)
	TEST_ASSERT(mannequin.get_bodypart(BODY_ZONE_R_ARM)?.type != /obj/item/bodypart/r_arm, "Losing an arm must show.")
	prefs.vices = list(new /datum/charflaw/noflaw)
	prefs.copy_to(mannequin, FALSE, TRUE, TRUE)
	TEST_ASSERT_EQUAL(mannequin.get_bodypart(BODY_ZONE_R_ARM)?.type, /obj/item/bodypart/r_arm, "The arm must come back without the vice.")
	var/obj/item/bodypart/arm = mannequin.get_bodypart(BODY_ZONE_R_ARM)
	prefs.copy_to(mannequin, FALSE, TRUE, TRUE)
	TEST_ASSERT_EQUAL(mannequin.get_bodypart(BODY_ZONE_R_ARM), arm, "A plain arm must be kept.")

/// A window must be known to SStgui while its assets are sent, so that a second click finds it, but must not stay forever if opening it fails
/datum/unit_test/tgui_opening
	/// Stands in for the list of a client, which a new window adds itself to
	var/list/tgui_windows = list()

/datum/unit_test/tgui_opening/Run()
	var/mob/living/carbon/human/consistent/user = allocate(/mob/living/carbon/human/consistent)
	var/datum/preferences_window/source = allocate(/datum/preferences_window, new /datum/preferences)
	var/datum/tgui/ui = new(user, source, "PreferencesWindow")
	ui.window = new /datum/tgui_window(src, "test")
	ui.window.client = null
	usr = user
	ui.on_message("act/test", list(), list())
	TEST_ASSERT(ui.initialized, "A window the player clicks in must not be closed for a missed ping.")
	ui.opening_deadline = world.time + 1 MINUTES
	SStgui.on_open(ui)
	ui.process()
	TEST_ASSERT_EQUAL(SStgui.get_open_ui(user, source), ui, "A window that is still opening must be found.")
	ui.opening_deadline = world.time - 1
	ui.process()
	TEST_ASSERT_NULL(SStgui.get_open_ui(user, source), "A window that failed to open must be closed.")
	TEST_ASSERT(QDELETED(ui), "A window that failed to open must be deleted.")

	ui = new(user, source, "PreferencesWindow")
	ui.window = new /datum/tgui_window(src, TGUI_WINDOW_ID(1), TRUE)
	ui.window.client = null
	ui.window.status = TGUI_WINDOW_READY
	ui.window.visible = TRUE
	ui.window.acquire_lock(ui)
	ui.initialized = TRUE
	ui.hides_on_close = TRUE
	SStgui.on_open(ui)
	ui.window.on_message("suspend")
	TEST_ASSERT(ui.hidden && !ui.window.visible, "Closing the preferences window must hide it.")
	TEST_ASSERT_EQUAL(SStgui.get_open_ui(user, source), ui, "A hidden window must stay open.")
	TEST_ASSERT(ui.window.locked, "A hidden window must not be given to another UI.")
	source.open_tab(user, "keybinds")
	TEST_ASSERT(!ui.hidden, "Opening a tab must bring a hidden window back.")
	TEST_ASSERT_EQUAL(SStgui.get_open_ui(user, source), ui, "Opening a tab must not make a second window.")
	source.prefs.preferences_window = source
	ui.window.visible = TRUE
	source.prefs.toggle_preferences_window(user, "settings")
	TEST_ASSERT(!ui.hidden, "The button of another tab must switch to it.")
	source.prefs.toggle_preferences_window(user, "settings")
	TEST_ASSERT(ui.hidden, "The button of the shown tab must hide the window.")
	SStgui.close_uis(source)
	TEST_ASSERT(QDELETED(ui), "A hidden window must still close with its owner.")

	ui = new(user, new /datum/unit_test_tgui_source, "Test")
	TEST_ASSERT(islist(ui.get_payload(with_static_data = TRUE)["static_data"]), "A full update must have static data even if the source has none, as the page can only start from that.")
	TEST_ASSERT(!("static_data" in ui.get_payload(with_data = TRUE)), "A short update must not pass for a full one.")
	qdel(ui)

/// A source of a tgui window without static data
/datum/unit_test_tgui_source

/datum/unit_test_tgui_source/ui_static_data(mob/user)
	return

/// The pieces of a long text must arrive whole, without counting against the limit on clicks, which anything else still does
/datum/unit_test/tgui_long_payload
	/// Stands in for the list of a client, which a new window adds itself to
	var/list/tgui_windows = list()

/datum/unit_test/tgui_long_payload/Run()
	var/datum/preferences/prefs = new
	var/datum/tgui_window/window = new(src, "test")
	window.client = null
	var/list/chunk = list("type" = "payloadChunk", "payload" = json_encode(list("id" = "1", "chunk" = "{\"a\":")))
	TEST_ASSERT(!window.is_awaited_chunk(chunk), "A chunk nobody asked for must count as a click.")
	window.create_oversized_payload("1", "act/test", 2)
	TEST_ASSERT(window.is_awaited_chunk(chunk), "A chunk of an accepted payload must not count as a click.")
	TEST_ASSERT(!window.is_awaited_chunk(list("type" = "act/save", "payload" = chunk["payload"])), "Another action must count as a click.")
	TEST_ASSERT(!window.is_awaited_chunk(list("type" = "payloadChunk", "payload" = json_encode(list("id" = "2")))), "A chunk of an unknown payload must count as a click.")
	TEST_ASSERT(!window.is_awaited_chunk(list("type" = "payloadChunk", "payload" = "broken")), "A broken chunk must count as a click.")
	window.append_payload_chunk("1", "{\"a\":")
	window.append_payload_chunk("1", "1}")
	TEST_ASSERT(!window.is_awaited_chunk(chunk), "A chunk after the last one must count as a click.")

	var/mob/living/carbon/human/consistent/user = allocate(/mob/living/carbon/human/consistent)
	var/datum/examine_panel/panel = allocate(/datum/examine_panel, user)
	panel.pref = prefs
	panel.previewing = GALLERY_FORM_CHARACTER
	prefs.examine_preview_ref = WEAKREF(panel)
	prefs.open_examine_preview(user, GALLERY_FORM_CHARACTER)
	TEST_ASSERT_EQUAL(prefs.examine_preview_ref.resolve(), panel, "An open examine preview must be reused.")
	prefs.write_preference(/datum/preference/text/profile/long/flavor_text, "Tall")
	TEST_ASSERT_EQUAL(panel.ui_data(user)["flavor_text"], "Tall", "The examine preview must show the current text.")

/// Oozes are see-through, but the colors of one accessory must not show through each other
/datum/unit_test/ooze_accessories

/datum/unit_test/ooze_accessories/Run()
	var/mob/living/carbon/human/ooze = allocate(/mob/living/carbon/human/dummy)
	ooze.set_species(/datum/species/ooze)
	var/obj/item/organ/snout/snout = new
	snout.set_accessory_type(/datum/sprite_accessory/snout/rounddualcolor, "#c03050#30a060#4060d0")
	snout.Insert(ooze, TRUE, FALSE)
	var/list/overlays = snout.get_bodypart_overlay(ooze.get_bodypart(BODY_ZONE_HEAD))
	var/painted_pixels = 0
	for(var/mutable_appearance/overlay as anything in overlays)
		overlay.alpha = 180
		var/icon/picture = getFlatIcon(overlay, EAST)
		for(var/x in 1 to picture.Width())
			for(var/y in 1 to picture.Height())
				var/pixel = picture.GetPixel(x, y)
				if(!pixel)
					continue
				painted_pixels++
				if(length(pixel) != 9 || hex2num(copytext(pixel, 8)) > 181)
					TEST_FAIL("The pixel at [x], [y] is less see-through than the ooze: [pixel].")
	TEST_ASSERT(painted_pixels, "The snout must be drawn.")

/// Some wings are two images per layer, of which only the last must get the gradient
/datum/unit_test/wing_gradients

/datum/unit_test/wing_gradients/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human/dummy)
	var/obj/item/organ/wings/wings = new
	wings.set_accessory_type(/datum/sprite_accessory/wings/wide/succubus, "#c03050")
	wings.Insert(human, TRUE, FALSE)
	var/obj/item/bodypart/chest = human.get_bodypart(BODY_ZONE_CHEST)
	var/plain_images = length(wings.get_bodypart_overlay(chest))
	wings.wing_natural_gradient = /datum/hair_gradient/fadeup
	wings.wing_natural_color = "#4060d0"
	var/datum/sprite_accessory/accessory = SPRITE_ACCESSORY(wings.accessory_type)
	TEST_ASSERT(plain_images > length(accessory.relevant_layers), "The wings must have more than one image on a layer.")
	TEST_ASSERT_EQUAL(length(wings.get_bodypart_overlay(chest)) - plain_images, length(accessory.relevant_layers), "Each layer must get the gradient once.")

/// A hat larger than the character must neither blank the picture nor change its size, and must be drawn as in getFlatIcon()
/datum/unit_test/clipped_pictures

/datum/unit_test/clipped_pictures/Run()
	var/mob/living/carbon/human/human = allocate(/mob/living/carbon/human/dummy)
	human.set_species(/datum/species/human/northern)
	human.process_pending_icon_updates()
	var/icon/bare = get_flat_uni_icon(human.appearance, SOUTH, clip = TRUE).to_picture()
	var/icon/expected = getFlatIcon(human, SOUTH, no_anim = TRUE)
	human.equip_to_slot_or_del(new /obj/item/clothing/head/roguetown/wizhat(human), SLOT_HEAD)
	human.process_pending_icon_updates()
	var/icon/hatted = get_flat_uni_icon(human.appearance, SOUTH, clip = TRUE).to_picture()
	TEST_ASSERT_EQUAL("[hatted.Width()]x[hatted.Height()]", "32x32", "The picture must keep the size of the character.")
	var/hat_pixels = 0
	for(var/x in 1 to 32)
		for(var/y in 1 to 32)
			var/pixel = bare.GetPixel(x, y)
			if(!pixel != !expected.GetPixel(x, y))
				TEST_FAIL("The pixel at [x], [y] is not the one of getFlatIcon().")
			if(pixel != hatted.GetPixel(x, y))
				hat_pixels++
				if(y < 16)
					TEST_FAIL("The hat moved the character at [x], [y].")
	TEST_ASSERT(hat_pixels, "The hat must be in the picture.")

#ifdef UNIT_TESTS
/// The parts of an animated accessory are separate images, so they only stay in step if their animations have the same timing
/datum/unit_test/accessory_animations/Run()
	var/checked = 0
	for(var/accessory_type in GLOB.sprite_accessories)
		var/datum/sprite_accessory/accessory = SPRITE_ACCESSORY(accessory_type)
		if(!accessory.icon)
			continue
		var/list/animations = list()
		for(var/list/state_data as anything in icon_metadata(accessory.icon)["states"])
			if(length(state_data["delay"]) > 1 && !state_data["loop_count"])
				animations[state_data["name"]] = "[json_encode(state_data["delay"])][state_data["rewind"] ? " with rewind" : ""]"
		var/list/states = list()
		accessory.unit_testing_icon_states(states)
		for(var/state in states)
			for(var/layer in accessory.relevant_layers || list(accessory.layer))
				var/first_part
				for(var/part in accessory.get_color_states(accessory.relevant_layers ? "[state]_[accessory.get_layer_suffix(layer)]" : state))
					if(!animations[part])
						continue
					checked++
					first_part ||= part
					if(animations[part] != animations[first_part])
						TEST_FAIL("[part] in [accessory.icon] runs at [animations[part]], but [first_part] at [animations[first_part]].")
	TEST_ASSERT(checked, "There must be animated accessories to check.")
#endif

/// The speech window must open the right channel for each key, leave other keys alone and say what was typed
/datum/unit_test/speech_window
	/// Stands in for the list of a client, which a new window adds itself to
	var/list/tgui_windows = list()
	/// Stands in for the mob of a client
	var/mob/mob
	/// Stands in for the admin rights of a client
	var/datum/admins/holder
	/// What the test mob said or did last
	var/last_message
	/// Whether the keys were let go when the window opened
	var/released_keys = FALSE

/// Stands in for the proc of a client
/datum/unit_test/speech_window/proc/release_held_keys()
	released_keys = TRUE

/// Remembers what was said
/datum/unit_test/speech_window/proc/on_say(datum/source, list/speech_args)
	SIGNAL_HANDLER
	last_message = speech_args[SPEECH_MESSAGE]

/datum/unit_test/speech_window/Run()
	var/list/names = list()
	for(var/channel_name in GLOB.speech_channels)
		names += channel_name
	TEST_ASSERT_EQUAL(names[1], "Say", "Tab must start at Say.")
	for(var/keybind_name in GLOB.keybindings_by_name)
		var/datum/keybinding/keybind = GLOB.keybindings_by_name[keybind_name]
		var/datum/speech_channel/channel = keybind.speech_channel
		if(channel)
			TEST_ASSERT(GLOB.speech_channels[initial(channel.name)], "[keybind_name] opens a channel that does not exist.")

	var/datum/speech_window/speech = allocate(/datum/speech_window, src)
	var/datum/preferences/prefs = new
	prefs.write_preference(/datum/preference/keybinds, list("T" = list("Say"), "ShiftT" = list("Me"), "CtrlAlt" = list("Say"), "Y" = list("LOOC", "Me"), "F3" = list("admin_say")))
	var/list/macros = speech.get_macros(prefs)
	TEST_ASSERT(findtext(macros["T"], "%22Say%22"), "The key for Say must open Say.")
	TEST_ASSERT(findtext(macros["Shift+T"], "%22Me%22"), "The key for Me must open Me.")
	TEST_ASSERT_EQUAL(macros["Ctrl+T"], "\"KeyDown T\"", "Other combinations of a speech key must reach the server.")
	TEST_ASSERT_NULL(macros["Y"], "A key that does something else too must reach the server.")
	TEST_ASSERT_NULL(macros["F3"], "Admin keys must not open the window for players.")

	var/mob/living/carbon/human/consistent/user = allocate(/mob/living/carbon/human/consistent)
	mob = user
	usr = user
	RegisterSignal(user, COMSIG_MOB_SAY, PROC_REF(on_say))
	speech.window = new(src, "test_speech")
	speech.window.client = null
	speech.on_message("open", list("channel" = "Say"))
	TEST_ASSERT(released_keys, "Opening the window must let go of held keys.")
	TEST_ASSERT(user.typing_indicator_current, "Typing in Say must show.")
	speech.on_message("channel", list("channel" = "LOOC"))
	TEST_ASSERT(!user.typing_indicator_current, "Typing in LOOC must not show.")
	speech.on_message("act/entry", list("channel" = "Say", "entry" = "Hello\nthere"))
	UNTIL(last_message)
	TEST_ASSERT(findtext(last_message, "Hello there"), "Say must say the text on one line, but said [last_message].")
	TEST_ASSERT(!speech.window_open, "Sending must close the window.")

	last_message = null
	speech.on_message("act/entry", list("channel" = "Say", "entry" = "Again"))
	speech.on_message("open", list("channel" = "Say"))
	speech.on_message("open", list("channel" = "Admin"))
	TEST_ASSERT(!speech.window_open, "A player must not open the admin channel.")
	TEST_ASSERT(!user.typing_indicator_current, "A channel that is refused must end the typing.")
	speech.on_message("act/entry", list("channel" = "Admin", "entry" = "Again"))
	speech.on_message("open", list("channel" = "Nothing"))
	speech.on_message("open", null)
	stoplag(2)
	TEST_ASSERT_NULL(last_message, "Nothing may be said through a closed window.")
	UnregisterSignal(user, COMSIG_MOB_SAY)
	usr = null

	var/datum/tgui_input_text/text_box = allocate(/datum/tgui_input_text, user, "", "Say", null, 10)
	text_box.ui_interact(user)
	TEST_ASSERT(text_box.closed, "A text box that can't open must not be waited for.")
