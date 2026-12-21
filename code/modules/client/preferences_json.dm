#define PREFERENCES_JSON_PATH "!path"
#define PREFERENCES_JSON_DATUM "!datum"
#define PREFERENCES_JSON_VARS "vars"
#define PREFERENCES_JSON_ORIGIN "!origin"
#define PREFERENCES_JSON_PAIRS "!pairs"

/proc/preferences_json_encode(value)
	if(isnull(value) || isnum(value) || istext(value))
		return value
	if(ispath(value))
		return list(PREFERENCES_JSON_PATH = "[value]")
	if(islist(value))
		return preferences_json_encode_list(value)
	if(istype(value, /datum/origin))
		var/datum/origin/origin = value
		return list(PREFERENCES_JSON_ORIGIN = "[origin.type]")
	if(istype(value, /datum/customizer_entry) || istype(value, /datum/descriptor_entry) || istype(value, /datum/custom_descriptor_entry))
		var/datum/entry = value
		var/list/saved_vars = list()
		for(var/name in entry.vars)
			if(issaved(entry.vars[name]) && entry.vars[name] != initial(entry.vars[name]))
				saved_vars[name] = preferences_json_encode(entry.vars[name])
		return list(PREFERENCES_JSON_DATUM = "[entry.type]", PREFERENCES_JSON_VARS = saved_vars)
	if(istype(value, /datum))
		var/datum/stored = value
		return list(PREFERENCES_JSON_PATH = "[stored.type]")
	log_world("preferences cannot store [value]")
	return null

/proc/preferences_json_encode_list(list/value)
	var/assoc = FALSE
	var/needs_pairs = FALSE
	for(var/key in value)
		if(!isnum(key) && !isnull(value[key]))
			assoc = TRUE
		if(!istext(key) || findtext(key, "!", 1, 2))
			needs_pairs = TRUE

	var/list/output = list()
	if(!assoc)
		for(var/item in value)
			output += list(preferences_json_encode(item))
		return output

	if(needs_pairs)
		var/list/pairs = list()
		for(var/key in value)
			var/item = isnum(key) ? null : value[key]
			pairs += list(list(preferences_json_encode(key), preferences_json_encode(item)))
		return list(PREFERENCES_JSON_PAIRS = pairs)

	for(var/key in value)
		output[key] = preferences_json_encode(value[key])
	return output

/proc/preferences_json_decode(value)
	if(!islist(value))
		return value
	var/list/data = value

	if(data[PREFERENCES_JSON_PATH])
		return text2path(data[PREFERENCES_JSON_PATH])
	if(data[PREFERENCES_JSON_ORIGIN])
		return GLOB.origins[text2path(data[PREFERENCES_JSON_ORIGIN])]
	if(data[PREFERENCES_JSON_DATUM])
		var/entry_type = text2path(data[PREFERENCES_JSON_DATUM])
		if(!ispath(entry_type, /datum/customizer_entry) && !ispath(entry_type, /datum/descriptor_entry) && !ispath(entry_type, /datum/custom_descriptor_entry))
			return null
		var/datum/entry = new entry_type()
		var/list/saved_vars = data[PREFERENCES_JSON_VARS]
		for(var/name in saved_vars)
			if((name in entry.vars) && issaved(entry.vars[name]))
				entry.vars[name] = preferences_json_decode(saved_vars[name])
		return entry

	var/list/output = list()
	var/list/pairs = data[PREFERENCES_JSON_PAIRS]
	if(pairs)
		for(var/list/pair as anything in pairs)
			var/key = preferences_json_decode(pair[1])
			var/item = preferences_json_decode(pair[2])
			if(isnull(item))
				output += list(key)
			else
				output[key] = item
		return output

	for(var/key in data)
		var/item = (isnum(key) || islist(key)) ? null : data[key]
		if(isnull(item))
			output += list(preferences_json_decode(key))
		else
			output[key] = preferences_json_decode(item)
	return output

/proc/import_byond_savefile(savefile/source, datum/json_savefile/target)
	var/list/tree = list()
	var/list/dirs_to_go = list("/" = tree)
	while(length(dirs_to_go))
		var/dir = dirs_to_go[1]
		var/list/region = dirs_to_go[dir]
		dirs_to_go.Cut(1, 2)
		source.cd = dir
		for(var/entry in source.dir)
			var/entry_value
			source.cd = "[dir]/[entry]"
			//eof refers to the path you are cd'ed into, not the savefile as a whole. being false right after cding into an entry means this entry has no buffer, which only happens with nested save file directories
			if (source.eof)
				region[entry] = list()
				dirs_to_go["[dir]/[entry]"] = region[entry]
				continue
			source >> entry_value //we are cd'ed to the entry, so we don't need to specify a path to read from
			region[entry] = entry_value

	var/icon/ghost_icon = tree["admin_ghost_icon"]
	if(isicon(ghost_icon))
		tree["admin_ghost_icon"] = save_admin_ghost_icon(ghost_icon, target.path)

	var/list/root = list()
	for(var/key in tree)
		if(findtext(key, "character", 1, 10) && islist(tree[key]))
			target.set_character(copytext(key, 10), tree[key])
		else
			root[key] = tree[key]
	target.set_root(root)

/proc/admin_ghost_icon_path(savefile_path)
	return "[savefile_path].ghost_icon.dmi"

/proc/save_admin_ghost_icon(icon/ghost_icon, savefile_path)
	if(!isicon(ghost_icon) || !fcopy(fcopy_rsc(ghost_icon), admin_ghost_icon_path(savefile_path)))
		return null
	return TRUE

/proc/player_save_exists(ckey)
	var/folder = "data/player_saves/[copytext(ckey,1,2)]/[ckey]"
	return fexists("[folder]/preferences.json") || fexists("[folder]/preferences.sav")

#undef PREFERENCES_JSON_PATH
#undef PREFERENCES_JSON_DATUM
#undef PREFERENCES_JSON_VARS
#undef PREFERENCES_JSON_ORIGIN
#undef PREFERENCES_JSON_PAIRS
