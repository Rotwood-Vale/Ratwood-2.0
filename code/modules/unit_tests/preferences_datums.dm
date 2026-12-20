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
		TEST_ASSERT_EQUAL(entry.deserialize(entry.serialize(default_value)), default_value, "[preference_type] does not load its saved default back unchanged.")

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
