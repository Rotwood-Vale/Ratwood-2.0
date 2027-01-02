/// Every concrete /datum/preference_group by type, in definition order, each holding its entries
GLOBAL_LIST_INIT(preference_groups, init_preference_groups())
/// Category names, mapped to their groups, both in definition order
GLOBAL_LIST_INIT(preference_categories, init_preference_categories())

/// Builds GLOB.preference_groups and fills each group's entries
/proc/init_preference_groups()
	var/list/groups = list()
	for(var/datum/preference_group/group_type as anything in subtypesof(/datum/preference_group))
		if(initial(group_type.abstract_type) != group_type)
			groups[group_type] = new group_type
	for(var/datum/preference/entry_type as anything in subtypesof(/datum/preference))
		var/datum/preference/entry = GLOB.preference_entries[entry_type]
		if(!entry?.group)
			continue
		var/datum/preference_group/group = groups[entry.group]
		if(!group)
			stack_trace("[entry_type] names [entry.group], which is not a concrete preference group")
			continue
		group.entries += entry
	for(var/group_type in groups)
		var/datum/preference_group/group = groups[group_type]
		var/list/ordered = list()
		for(var/entry_type in group.entry_order)
			ordered += GLOB.preference_entries[entry_type]
		group.entries = ordered | group.entries
	return groups

/// Builds GLOB.preference_categories. Categories follow PREFERENCE_CATEGORY_ORDER, then any others in definition order
/proc/init_preference_categories()
	var/list/categories = list()
	for(var/category in PREFERENCE_CATEGORY_ORDER)
		categories[category] = null
	for(var/group_type in GLOB.preference_groups)
		var/datum/preference_group/group = GLOB.preference_groups[group_type]
		LAZYADD(categories[group.category], group)
	for(var/category in categories)
		if(!categories[category])
			categories -= category
	return categories

/// A titled block of settings inside one category of the preferences windows
/datum/preference_group
	abstract_type = /datum/preference_group
	/// The rail entry of the preferences window this group is listed under
	var/category
	/// Heading of the group
	var/name
	/// Text shown under the heading
	var/desc
	/// Font Awesome icon name for the heading or tab
	var/icon
	/// Every /datum/preference type in this group, in the order they are shown. Without it they follow the type tree, which puts for example all colors before all texts
	var/list/entry_order
	/// The /datum/preference entries in this group, in the order they are shown
	var/list/entries = list()

/// Returns this group and the constant data of the entries this player may see, or null if there are none
/datum/preference_group/proc/compile_constant_data(datum/preferences/prefs)
	var/list/entry_data = list()
	for(var/datum/preference/entry as anything in entries)
		if(entry.is_accessible(prefs))
			entry_data += list(entry.compile_constant_data(prefs))
	if(!length(entry_data))
		return null
	return list(
		"name" = name,
		"desc" = desc,
		"icon" = icon,
		"entries" = entry_data,
	)

/// Returns what the preferences windows need to draw this setting for this player. Subtypes add their "kind" and its fields
/datum/preference/proc/compile_constant_data(datum/preferences/prefs)
	var/datum/preference/override = GLOB.preference_entries[overridden_by]
	return list(
		"key" = savefile_key,
		"name" = name,
		"desc" = desc,
		"override_key" = override?.savefile_key,
		"override_note" = override_note,
	)

/// Changes this setting from a preferences window. Settings that need the player to confirm override it, and must not sleep. Returns whether the value was accepted
/datum/preference/proc/change_from_ui(datum/preferences/prefs, value)
	return prefs.write_preference(type, value)

/// Returns one category and its groups for the preferences windows, or null if this player may see none of it
/datum/preferences/proc/compile_preference_category(category)
	var/list/group_data = list()
	for(var/datum/preference_group/group as anything in GLOB.preference_categories[category])
		var/list/compiled_group = group.compile_constant_data(src)
		if(compiled_group)
			group_data += list(compiled_group)
	if(!length(group_data))
		return null
	return list(
		"name" = category,
		"groups" = group_data,
	)

/// Returns those of the given categories this player may see, compiled for the preferences windows
/datum/preferences/proc/compile_preference_categories(list/categories)
	var/list/compiled = list()
	for(var/category in categories)
		var/list/compiled_category = compile_preference_category(category)
		if(compiled_category)
			compiled += list(compiled_category)
	return compiled

/// Returns the stored values of the settings this player may see in one category, by savefile key
/datum/preferences/proc/compile_preference_values(category)
	var/list/values = list()
	for(var/datum/preference_group/group as anything in GLOB.preference_categories[category])
		for(var/datum/preference/entry as anything in group.entries)
			if(entry.is_accessible(src))
				values[entry.savefile_key] = entry.serialize(read_preference(entry.type))
	return values

/// Returns the lowest and highest value of the clamped numbers in one category, by savefile key
/datum/preferences/proc/compile_preference_ranges(category)
	var/list/ranges = list()
	for(var/datum/preference_group/group as anything in GLOB.preference_categories[category])
		for(var/datum/preference/numeric/clamped/entry in group.entries)
			ranges[entry.savefile_key] = entry.get_range(src)
	return ranges

/// Sets a setting shown in a preferences window from its savefile key. Returns whether the value was accepted
/datum/preferences/proc/set_preference_from_ui(key, value)
	var/datum/preference/entry = GLOB.preference_entries_by_key[key]
	if(!entry?.group || !entry.is_accessible(src))
		return FALSE
	return entry.change_from_ui(src, value)

/// Flips a toggle and returns its new value, for the verbs that change one setting
/datum/preferences/proc/flip_preference(preference_type)
	write_preference(preference_type, !read_preference(preference_type))
	return read_preference(preference_type)

/// Swaps player-uploaded instrument and music box songs for built-in ones. A client setting outside the datums, shown in the audio windows
/datum/preferences/proc/toggle_uploaded_songs()
	toggles ^= SOUND_UPLOADED_SONGS
	save_preferences()
	parent?.sync_uploaded_songs()
	update_preference_windows()

/datum/preferences
	/// Whether update_preference_windows() is about to send
	var/window_update_queued = FALSE

/// Refreshes every open preferences window of this player and the examine preview, once for several changes in a row. The windows don't refresh by themselves, so whatever changes something they show must call this
/datum/preferences/proc/update_preference_windows()
	set waitfor = FALSE
	if(window_update_queued)
		return
	window_update_queued = TRUE
	sleep(0)
	window_update_queued = FALSE
	SStgui.update_uis(preferences_window)
	SStgui.update_uis(loadout_window)
	SStgui.update_uis(examine_preview_ref?.resolve())
	SStgui.update_uis(parent?.volume_power_menu)

/// Refreshes the preferences window of every player looking at one category of their character, for what other players or the round change there
/proc/refresh_character_category(category)
	for(var/client/player as anything in GLOB.clients)
		var/datum/preferences_window/window = player?.prefs?.preferences_window
		if(!length(window?.open_uis) || window.current_tab != "character")
			continue
		var/datum/preferences_tab/settings/character/tab = window.tabs["character"]
		if(tab.current_category != category)
			continue
		player.prefs.class_page = null
		player.prefs.update_preference_windows()

/// Resends sound tokens and the weather loop if Master or Sound Effects changed while a window was open. Called when one closes
/client/proc/resend_stale_effect_sounds()
	if(!effect_sounds_stale)
		return
	effect_sounds_stale = FALSE
	resend_effect_sounds()

/client/verb/open_preferences_settings()
	set category = "Preferences.Options"
	set name = "Settings"

	prefs?.open_preferences_window(mob, "settings")

/**
 * Opens the preferences window on a tab, or switches the open window to it.
 *
 * section is passed to the tab, such as a category name for the settings tab. Null keeps the tab's current section.
 */
/datum/preferences/proc/open_preferences_window(mob/user, tab_id, section)
	if(!preferences_window)
		preferences_window = new(src)
	preferences_window.open_tab(user, tab_id, section)

/// Opens the preferences window on a tab, or hides it if it already shows that tab
/datum/preferences/proc/toggle_preferences_window(mob/user, tab_id)
	var/datum/tgui/ui = SStgui.get_open_ui(user, preferences_window)
	if(ui?.window?.visible && preferences_window.current_tab == tab_id)
		ui.hide()
	else
		open_preferences_window(user, tab_id)

/// Loads the preferences window and its files without showing it, so that it opens at once later
/datum/preferences/proc/preload_preferences_window(mob/user)
	set waitfor = FALSE
	if(!preferences_window)
		preferences_window = new(src)
	if(SStgui.get_open_ui(user, preferences_window))
		return
	preferences_window.current_tab = "character"
	preferences_window.ui_interact(user, hidden = TRUE)

/// The tabbed preferences window. One per /datum/preferences, kept across reconnects
/datum/preferences_window
	/// Whose preferences this window edits
	var/datum/preferences/prefs
	/// Tab ids, mapped to their /datum/preferences_tab, in display order
	var/list/tabs
	/// Id of the tab shown
	var/current_tab = "settings"

/datum/preferences_window/New(datum/preferences/prefs)
	. = ..()
	src.prefs = prefs
	tabs = list(
		"character" = new /datum/preferences_tab/settings/character,
		"settings" = new /datum/preferences_tab/settings,
		"keybinds" = new /datum/preferences_tab/keybinds,
	)

/datum/preferences_window/Destroy(force)
	QDEL_LIST_ASSOC_VAL(tabs)
	if(prefs?.preferences_window == src)
		prefs.preferences_window = null
	prefs = null
	return ..()

/// Shows a tab, opening the window if it is closed or hidden
/datum/preferences_window/proc/open_tab(mob/user, tab_id, section)
	var/datum/preferences_tab/tab = tabs[tab_id]
	if(!tab)
		return
	current_tab = tab_id
	prefs.parent?.stop_combat_music_preview()
	tab.select_section(section)
	tab.before_shown(prefs)
	var/datum/tgui/ui = SStgui.get_open_ui(user, src)
	if(ui?.hidden)
		ui.show()
		if(prefs.window_preview_shown)
			prefs.start_window_preview()
	else if(ui)
		ui.send_update()
	else
		ui_interact(user)

/datum/preferences_window/ui_interact(mob/user, datum/tgui/ui, hidden = FALSE)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "PreferencesWindow", "Preferences")
		ui.set_state(GLOB.always_state)
		ui.set_autoupdate(FALSE)
		ui.hides_on_close = SSjob.initialized
		ui.hidden = hidden
		ui.open()
		user.client?.preload_feature_icons()

/// Returns the icon files that the pages for hair, features and markings draw from
/proc/compile_feature_icons()
	. = list()
	for(var/choice_type in GLOB.customizer_choices)
		var/datum/customizer_choice/choice = CUSTOMIZER_CHOICE(choice_type)
		for(var/accessory_type in choice.sprite_accessories)
			var/datum/sprite_accessory/accessory = SPRITE_ACCESSORY(accessory_type)
			. |= accessory.icon
	for(var/name in GLOB.body_markings)
		var/datum/body_marking/marking = GLOB.body_markings[name]
		. |= marking.icon
	. -= null

/// Sends the files of compile_feature_icons() ahead of time, once per client. The pages would fetch them one after another, each with a round trip. One file per tick, so that the windows stay responsive
/client/proc/preload_feature_icons()
	set waitfor = FALSE
	if(feature_icons_sent)
		return
	feature_icons_sent = TRUE
	for(var/icon_file in compile_feature_icons())
		src << load_resource(icon_file, 0)
		sleep(world.tick_lag)

/datum/preferences_window/ui_assets(mob/user)
	. = list(
		get_asset_datum(/datum/asset/simple/origin_map),
		get_asset_datum(/datum/asset/json/character_options),
		get_asset_datum(/datum/asset/json/combat_music_options),
		get_asset_datum(/datum/asset/json/familiar_options),
		get_asset_datum(/datum/asset/json/culinary_options),
		get_asset_datum(/datum/asset/json/feature_options),
		get_asset_datum(/datum/asset/json/trait_options),
		get_asset_datum(/datum/asset/spritesheet_batched/loadout_items),
	)
	if(SSjob.initialized)
		. += get_asset_datum(/datum/asset/json/class_options)

/datum/preferences_window/ui_hide(mob/user)
	prefs?.parent?.resend_stale_effect_sounds()
	prefs?.parent?.stop_combat_music_preview()
	prefs?.remind_unsaved_character(user)

/datum/preferences_window/ui_close(mob/user)
	var/datum/tgui/ui = SStgui.get_open_ui(user, src)
	if(!ui?.hidden)
		ui_hide(user)
	prefs?.hide_window_preview()
	return ..()

/datum/preferences_window/ui_static_data(mob/user)
	var/list/tab_data = list()
	var/list/tab_statics = list()
	for(var/tab_id in tabs)
		var/datum/preferences_tab/tab = tabs[tab_id]
		tab_data += list(list("id" = tab_id, "name" = tab.name, "icon" = tab.icon))
		tab_statics[tab_id] = tab.tab_static_data(prefs)
	return list(
		"player_quality" = get_playerquality(user.ckey, text = TRUE),
		"triumph_buys" = SStriumphs.triumph_buys_enabled,
		"tabs" = tab_data,
		"tab_statics" = tab_statics,
	)

/datum/preferences_window/ui_data(mob/user)
	var/datum/preferences_tab/tab = tabs[current_tab]
	var/triumphs = user.get_triumphs()
	return list(
		"theme" = prefs.get_preference_choice_name(/datum/preference/choiced/tgui_theme),
		"parchment" = prefs.get_preference_choice_name(/datum/preference/choiced/parchment_skin),
		"triumphs" = triumphs ? "\Roman [triumphs]" : "None",
		"current_tab" = current_tab,
		"tab_data" = tab.tab_data(prefs),
	)

/datum/preferences_window/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(. || !prefs)
		return
	switch(action)
		if("select_tab")
			open_tab(ui.user, params["tab"])
			return FALSE
		if("cycle_theme")
			prefs.cycle_preference(/datum/preference/choiced/tgui_theme, params["back"] ? -1 : 1)
			return FALSE
		if("cycle_parchment")
			prefs.cycle_preference(/datum/preference/choiced/parchment_skin, params["back"] ? -1 : 1)
			return FALSE
		if("show_player_quality")
			check_pq_menu(ui.user.ckey)
			return FALSE
		if("show_triumphs")
			ui.user.show_triumphs_list()
			return FALSE
		if("buy_triumphs")
			INVOKE_ASYNC(SStriumphs, TYPE_PROC_REF(/datum/controller/subsystem/triumphs, startup_triumphs_menu), ui.user.client)
			return FALSE
	var/datum/preferences_tab/tab = tabs[current_tab]
	if(tab.tab_act(action, params, prefs))
		prefs.update_preference_windows()
	return FALSE

/// One tab of the preferences window, with its own data and actions
/datum/preferences_tab
	abstract_type = /datum/preferences_tab
	/// Tab label
	var/name
	/// Font Awesome icon name of the tab
	var/icon

/// Moves the tab to a section given by open_tab(). Null keeps the current one
/datum/preferences_tab/proc/select_section(section)
	return

/// Called when the window opens on this tab or switches to it, before its data is sent
/datum/preferences_tab/proc/before_shown(datum/preferences/prefs)
	return

/// Data sent for every tab when the window opens. Switching tabs does not send it again, as tgui allows only one full update a second
/datum/preferences_tab/proc/tab_static_data(datum/preferences/prefs)
	return list()

/// Data sent on every update while the tab is shown
/datum/preferences_tab/proc/tab_data(datum/preferences/prefs)
	return list()

/// Handles an action from the tab. Returns TRUE to refresh the window
/datum/preferences_tab/proc/tab_act(action, list/params, datum/preferences/prefs)
	return FALSE

/// Player settings, one rail entry per preference category
/datum/preferences_tab/settings
	name = "Settings"
	icon = "cog"
	/// The category shown
	var/current_category = "Audio"

/// Returns the categories on this tab
/datum/preferences_tab/settings/proc/get_categories()
	return GLOB.preference_categories - CHARACTER_PREFERENCE_CATEGORIES

/// Returns the categories whose values are sent, which leaves out long ones that are not shown
/datum/preferences_tab/settings/proc/get_sent_categories()
	return get_categories()

/datum/preferences_tab/settings/select_section(section)
	if(section in get_categories())
		current_category = section

/datum/preferences_tab/settings/tab_static_data(datum/preferences/prefs)
	return list("categories" = prefs.compile_preference_categories(get_categories()))

/datum/preferences_tab/settings/tab_data(datum/preferences/prefs)
	var/list/values = list()
	for(var/category in get_sent_categories())
		values += prefs.compile_preference_values(category)
	return list(
		"current_category" = current_category,
		"values" = values,
		"replace_uploaded_songs" = !(prefs.toggles & SOUND_UPLOADED_SONGS),
	)

/datum/preferences_tab/settings/tab_act(action, list/params, datum/preferences/prefs)
	switch(action)
		if("select_category")
			select_section(params["category"])
			return TRUE
		if("set_preference")
			return prefs.set_preference_from_ui(params["key"], params["value"])
		if("toggle_uploaded_songs")
			prefs.toggle_uploaded_songs()
			return TRUE
	return FALSE
