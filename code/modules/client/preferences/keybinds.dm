/// The keys of every keybinding: key names such as "CtrlShiftB", each mapped to the names of the keybindings it triggers
/datum/preference/keybinds
	savefile_key = "key_bindings"

/datum/preference/keybinds/create_default_value(datum/preferences/prefs)
	return deepCopyList(prefs.hotkeys ? GLOB.hotkey_keybinding_list_by_key : GLOB.classic_keybinding_list_by_key)

/datum/preference/keybinds/deserialize(input)
	if(!islist(input))
		return input
	var/list/keybinds = list()
	for(var/key in input)
		if(!istext(key) || !islist(input[key]))
			continue
		var/list/known_names = list()
		for(var/keybind_name in input[key])
			if(istext(keybind_name) && GLOB.keybindings_by_name[keybind_name])
				known_names |= keybind_name
		if(length(known_names))
			keybinds[key] = known_names
	return keybinds

/datum/preference/keybinds/is_valid(value)
	return islist(value)

/datum/preference/keybinds/apply_to_client(client/client, value)
	client.update_movement_keys()
	client.update_speech_macros()

/// Returns whether this player may see the keybinding in the Keybinds tab
/datum/keybinding/proc/is_accessible(datum/preferences/prefs)
	return category != CATEGORY_ADMIN || prefs.has_admin_rights()

/// Returns the names of all bound keybindings, each mapped to its keys
/datum/preferences/proc/get_keys_by_keybind()
	var/list/keys_by_keybind = list()
	var/list/keybinds = read_preference(/datum/preference/keybinds)
	for(var/key in keybinds)
		if(key == "Unbound")
			continue
		for(var/keybind_name in keybinds[key])
			LAZYADD(keys_by_keybind[keybind_name], key)
	return keys_by_keybind

/// Replaces the keys of one keybinding. Other keybindings on the same keys keep them. Returns whether the keys were accepted
/datum/preferences/proc/set_keybind_keys(keybind_name, list/keys)
	if(!istext(keybind_name) || !GLOB.keybindings_by_name[keybind_name] || !islist(keys) || length(keys) > MAX_KEYS_PER_KEYBIND)
		return FALSE
	for(var/key in keys)
		if(!istext(key) || !length(key) || length(key) > MAX_KEYPRESS_COMMANDLENGTH)
			return FALSE
	var/list/keybinds = list()
	var/list/old_keybinds = read_preference(/datum/preference/keybinds)
	for(var/key in old_keybinds)
		var/list/other_names = old_keybinds[key] - keybind_name
		if(length(other_names))
			keybinds[key] = other_names
	for(var/key in keys)
		var/list/names = keybinds[key] || list()
		keybinds[key] = sortList(names | keybind_name)
	return write_preference(/datum/preference/keybinds, keybinds)

/// Gives one keybinding its default keys back
/datum/preferences/proc/reset_keybind_keys(keybind_name)
	var/datum/keybinding/keybind = istext(keybind_name) && GLOB.keybindings_by_name[keybind_name]
	return keybind && set_keybind_keys(keybind_name, keybind.get_default_keys(src))

/// Gives every keybinding its default keys back and leaves classic input mode
/datum/preferences/proc/reset_all_keybinds()
	if(!hotkeys)
		hotkeys = TRUE
		parent?.ensure_keys_set(src)
		preferences_window?.update_static_data_for_all_viewers()
	return write_preference(/datum/preference/keybinds, GLOB.hotkey_keybinding_list_by_key)

/// Returns the default keys for the player's input mode, without the "Unbound" placeholder
/datum/keybinding/proc/get_default_keys(datum/preferences/prefs)
	var/list/keys = prefs.hotkeys ? hotkey_keys : classic_keys
	return keys ? keys - "Unbound" : list()

/// Keys for every keybinding, one rail entry per keybinding category
/datum/preferences_tab/keybinds
	name = "Keybinds"
	icon = "keyboard"

/datum/preferences_tab/keybinds/tab_static_data(datum/preferences/prefs)
	var/list/keybinds_by_category = list()
	for(var/category in KEYBINDING_CATEGORY_ORDER)
		keybinds_by_category[category] = list()
	for(var/keybind_name in GLOB.keybindings_by_name)
		var/datum/keybinding/keybind = GLOB.keybindings_by_name[keybind_name]
		if(!keybind.is_accessible(prefs))
			continue
		keybinds_by_category[keybind.category] += list(list(
			"id" = keybind.name,
			"name" = keybind.full_name,
			"desc" = keybind.description,
			"default_keys" = keybind.get_default_keys(prefs),
		))
	var/list/categories = list()
	for(var/category in keybinds_by_category)
		if(length(keybinds_by_category[category]))
			categories += list(list("name" = category, "keybinds" = keybinds_by_category[category]))
	return list(
		"categories" = categories,
		"max_keys" = MAX_KEYS_PER_KEYBIND,
	)

/datum/preferences_tab/keybinds/tab_data(datum/preferences/prefs)
	return list("keys" = prefs.get_keys_by_keybind())

/datum/preferences_tab/keybinds/tab_act(action, list/params, datum/preferences/prefs)
	switch(action)
		if("set_keys")
			return prefs.set_keybind_keys(params["keybind"], params["keys"])
		if("reset_keys")
			return prefs.reset_keybind_keys(params["keybind"])
		if("reset_all")
			return prefs.reset_all_keybinds()
	return FALSE
