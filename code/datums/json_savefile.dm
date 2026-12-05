/**
 * A savefile implementation that handles all data using json.
 * Also saves it using JSON too, fancy.
 * If you pass in a null path, it simply acts as a memory tree instead, and cannot be saved.
 */
/datum/json_savefile
	var/path = ""
	VAR_PRIVATE/list/tree
	var/broken = FALSE

GENERAL_PROTECT_DATUM(/datum/json_savefile)

/datum/json_savefile/New(path)
	src.path = path
	tree = list()
	if(path && fexists(path))
		load()

/datum/json_savefile/proc/load()
	if(!path || !fexists(path))
		return FALSE
	try
		var/list/loaded = json_decode(rustg_file_read(path))
		if(!islist(loaded))
			CRASH("root is not an object")
		tree = loaded
		return TRUE
	catch(var/exception/err)
		broken = TRUE
		log_world("failed to load json savefile at '[path]': [err]")
		return FALSE

/datum/json_savefile/proc/save()
	if(!path || broken)
		return FALSE
	if(fexists(path))
		fcopy(path, "[path].bak")
	var/error = rustg_file_write(json_encode(tree, JSON_PRETTY_PRINT), path)
	if(error)
		stack_trace("failed to write json savefile at '[path]': [error]")
		return FALSE
	return TRUE

/datum/json_savefile/proc/decode_section(list/section)
	var/list/output = list()
	for(var/key in section)
		output[key] = preferences_json_decode(section[key])
	return output

/datum/json_savefile/proc/encode_section(list/data, list/section)
	for(var/key in data)
		section[key] = preferences_json_encode(data[key])

/datum/json_savefile/proc/get_root()
	var/list/section = list()
	for(var/key in tree)
		if(!findtext(key, "character", 1, 10))
			section[key] = tree[key]
	return decode_section(section)

/datum/json_savefile/proc/set_root(list/data)
	encode_section(data, tree)

/datum/json_savefile/proc/has_character(slot)
	return islist(tree["character[slot]"])

/datum/json_savefile/proc/get_character(slot)
	return decode_section(tree["character[slot]"])

/datum/json_savefile/proc/set_character(slot, list/data)
	var/list/section = list()
	encode_section(data, section)
	tree["character[slot]"] = section

/datum/json_savefile/proc/get_character_name(slot)
	var/list/section = tree["character[slot]"]
	return section?["real_name"]
