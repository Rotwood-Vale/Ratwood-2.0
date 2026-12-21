/datum/unit_test/preferences_json/Run()
	var/sav_path = "data/preferences_json_test.sav"
	var/json_path = "data/preferences_json_test.json"
	for(var/file_path in list(sav_path, json_path, "[json_path].bak"))
		fdel(file_path)

	var/datum/descriptor_entry/entry = new
	entry.descriptor_choice_type = /datum/descriptor_entry
	var/list/values = list(
		"number" = 16777215,
		"text" = "Ünïcode \"quoted\" /datum/virtue",
		"null" = null,
		"path" = /datum/virtue/none,
		"empty" = list(),
		"paths" = list(/datum/virtue/none, /datum/virtue/none),
		"mixed" = list("positional", "assoc" = /datum/virtue/none),
		"path_keys" = list(/datum/virtue/none = 1),
		"nested" = list(list("a" = list(1, 2))),
		"entries" = list(entry),
		"virtue" = new /datum/virtue/none,
	)

	var/savefile/source = new(sav_path)
	source.cd = "/"
	source["number"] << values["number"]
	source.cd = "/character3"
	for(var/key in values)
		source[key] << values[key]

	var/datum/json_savefile/target = new(json_path)
	import_byond_savefile(source, target)
	TEST_ASSERT(target.save(), "Converted preferences must save.")

	var/datum/json_savefile/loaded = new(json_path)
	TEST_ASSERT_EQUAL(loaded.get_root()["number"], 16777215, "Root values must survive.")
	var/list/character = loaded.get_character(3)
	TEST_ASSERT_EQUAL(character["number"], values["number"], "Large integers must stay exact.")
	TEST_ASSERT_EQUAL(character["text"], values["text"], "Text must stay text.")
	TEST_ASSERT_NULL(character["null"], "Null must stay null.")
	TEST_ASSERT_EQUAL(character["path"], /datum/virtue/none, "Typepaths must load as typepaths.")
	TEST_ASSERT_EQUAL(length(character["empty"]), 0, "Empty lists must stay empty.")
	TEST_ASSERT_EQUAL(length(character["paths"]), 2, "Duplicate list items must survive.")
	TEST_ASSERT_EQUAL(character["mixed"]["assoc"], /datum/virtue/none, "Associated typepaths must survive.")
	TEST_ASSERT("positional" in character["mixed"], "Positional items in a mixed list must survive.")
	TEST_ASSERT_EQUAL(character["path_keys"][/datum/virtue/none], 1, "Typepath keys must survive.")
	TEST_ASSERT_EQUAL(character["nested"][1]["a"][2], 2, "Nested lists must survive.")
	var/datum/descriptor_entry/loaded_entry = character["entries"][1]
	TEST_ASSERT(istype(loaded_entry), "Entry datums must be rebuilt.")
	TEST_ASSERT_EQUAL(loaded_entry.descriptor_choice_type, /datum/descriptor_entry, "Entry vars must survive.")
	TEST_ASSERT_EQUAL(character["virtue"], /datum/virtue/none, "Other stored datums must load as their typepath.")

	rustg_file_write("{ not json", json_path)
	var/datum/json_savefile/broken = new(json_path)
	TEST_ASSERT(broken.broken, "An unreadable file must be marked broken.")
	TEST_ASSERT(!broken.save(), "An unreadable file must never be saved over.")
	TEST_ASSERT_EQUAL(rustg_file_read(json_path), "{ not json", "An unreadable file must be left as it was.")

	for(var/file_path in list(sav_path, json_path, "[json_path].bak"))
		fdel(file_path)
