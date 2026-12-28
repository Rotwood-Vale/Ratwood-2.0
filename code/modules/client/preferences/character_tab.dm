/// Settings of the current character slot. Unlike player settings they are only written to disk by Save
/datum/preferences_tab/settings/character
	name = "Character"
	icon = "user"
	current_category = "Identity"

/datum/preferences_tab/settings/character/get_categories()
	return CHARACTER_PREFERENCE_CATEGORIES

/datum/preferences_tab/settings/character/get_sent_categories()
	. = ..()
	if(current_category != "Flavor Text")
		. -= "Flavor Text"

/datum/preferences_tab/settings/character/before_shown(datum/preferences/prefs)
	prefs.restore_randomized_slot()

/datum/preferences_tab/settings/character/tab_static_data(datum/preferences/prefs)
	. = ..()
	var/list/categories = list()
	var/list/headings = get_categories()
	for(var/category in headings)
		var/list/compiled_category = prefs.compile_preference_category(category) || list("name" = category, "groups" = list())
		compiled_category["heading"] = headings[category]
		categories += list(compiled_category)
	.["categories"] = categories
	.["marking_zones"] = prefs.compile_marking_zones()
	.["marking_sets"] = assoc_to_keys(marking_sets_for_species(prefs.pref_species))
	.["max_markings"] = MAXIMUM_MARKINGS_PER_LIMB
	.["species"] = prefs.compile_species_options()
	.["origins"] = prefs.compile_origin_options()
	.["relation_options"] = SSfamilytree.relation_options
	.["patrons"] = prefs.compile_patron_options()
	.["appearance_banned"] = !!(prefs.parent && is_banned_from(prefs.parent.ckey, "Appearance"))

/datum/preferences_tab/settings/character/tab_data(datum/preferences/prefs)
	. = ..()
	var/list/ranges = list()
	for(var/category in get_categories())
		ranges += prefs.compile_preference_ranges(category)
	.["ranges"] = ranges
	.["character_name"] = prefs.read_preference(/datum/preference/text/name/character)
	.["can_save"] = !!prefs.path
	.["unsaved"] = prefs.has_unsaved_character()
	.["species_name"] = prefs.pref_species.name
	.["origin"] = prefs.read_preference(/datum/preference/origin)
	.["culinary"] = prefs.read_preference(/datum/preference/culinary)
	.["relationships"] = current_category == "Relationships" ? prefs.compile_relationship_board() : null
	.["features"] = current_category == "Features" ? prefs.compile_feature_page() : null
	.["description"] = current_category == "Description" ? prefs.compile_description_page() : null
	.["traits"] = current_category == "Loadout" ? prefs.compile_traits() : null
	.["loadout"] = current_category == "Loadout" ? prefs.compile_loadout() : null
	.["trait_presets"] = (current_category in list("Loadout", "Identity")) ? prefs.compile_trait_presets() : null
	.["loadout_summary"] = current_category == "Identity" ? prefs.compile_loadout_summary() : null
	.["headshot"] = prefs.compile_headshot()
	.["hair_guide"] = prefs.hair_guide
	.["patron"] = prefs.read_preference(/datum/preference/patron)
	.["species_allowed"] = prefs.spec_check(prefs.parent?.mob)

/datum/preferences_tab/settings/character/tab_act(action, list/params, datum/preferences/prefs)
	prefs.restore_randomized_slot()
	switch(action)
		if("save")
			prefs.save_character_changes(prefs.parent?.mob)
			return TRUE
		if("undo")
			prefs.undo_character_changes(prefs.parent?.mob)
			return TRUE
		if("change_slot")
			INVOKE_ASYNC(prefs, TYPE_PROC_REF(/datum/preferences, change_character_slot), prefs.parent?.mob)
			return FALSE
		if("show_character")
			prefs.start_window_preview()
			return FALSE
		if("open_gallery")
			INVOKE_ASYNC(prefs, TYPE_PROC_REF(/datum/preferences, open_character_gallery), prefs.parent?.mob, GALLERY_FORM_CHARACTER)
			return FALSE
		if("preview_examine")
			INVOKE_ASYNC(prefs, TYPE_PROC_REF(/datum/preferences, open_examine_preview), prefs.parent?.mob, GALLERY_FORM_CHARACTER)
			return FALSE
		if("random_name")
			var/body_type = prefs.read_preference(/datum/preference/choiced/body_type)
			return prefs.set_preference_from_ui("real_name", prefs.pref_species.random_name(body_type, 1))
		if("choose_species")
			return prefs.choose_species(params["species"])
		if("choose_origin")
			return prefs.choose_origin(params["origin"])
		if("choose_patron")
			return prefs.choose_patron(params["patron"])
		if("relationship")
			return prefs.relationship_board_act(params["act"], params)
		if("choose_culinary")
			return prefs.choose_culinary(params["slot"], params["option"])
		if("change_feature")
			return prefs.change_feature(params["feature"], params["key"], params["value"])
		if("show_hair_guide")
			prefs.draw_hair_guide(params["feature"], params["dir"], params["with_hair"])
			return FALSE
		if("hide_hair_guide")
			prefs.hair_guide = null
			return FALSE
		if("change_marking")
			return prefs.change_marking(params["zone"], params["task"], params["name"], params["value"])
		if("use_marking_set")
			return prefs.use_marking_set(params["name"])
		if("reset_marking_colors")
			prefs.reset_body_marking_colors()
			prefs.on_character_changed()
			return TRUE
		if("change_descriptor")
			return prefs.change_descriptor(params["key"], params["value"])
		if("change_brand")
			return prefs.change_pref_brand(params["key"], params["value"])
		if("choose_trait")
			return prefs.choose_trait(params["kind"], params["trait"])
		if("remove_trait")
			return prefs.remove_trait(params["kind"], params["trait"])
		if("configure_trait")
			return prefs.configure_trait(params["kind"], params["trait"], params["key"], params["value"])
		if("open_loadout")
			prefs.open_loadout_window(prefs.parent?.mob)
			return FALSE
		if("change_loadout_item")
			return prefs.change_loadout_item(params["item"], params["key"], params["value"])
		if("trait_preset")
			return prefs.change_trait_preset(params["task"], params["slot"], params["name"])
		if("preview_rumours")
			prefs.preview_rumours()
			return FALSE
		if("preview_bark")
			prefs.preview_bark()
			return FALSE
	return ..()

/// Returns whether a character setting was changed through write_preference() since the slot was last loaded or saved. The old character page does not report its own changes here
/datum/preferences/proc/has_unsaved_character()
	return path && character_unsaved && !slot_randomized

/// Reloads the slot if spawning randomized the character, so the random one is neither shown nor saved over the real one
/datum/preferences/proc/restore_randomized_slot()
	if(!slot_randomized)
		return
	load_character(default_slot)
	slot_randomized = FALSE

/// Saves the character and player settings, for the Save buttons. Returns whether both were written
/datum/preferences/proc/save_character_changes(mob/user)
	if(!path || !savefile_ready(user, "saving"))
		return FALSE
	if(slot_randomized)
		to_chat(user, span_warning("Your character was randomized when it spawned, so there is nothing to save."))
		return FALSE
	COOLDOWN_START(src, savefile_cooldown, SAVEFILE_COOLDOWN_TIME)
	var/preferences_saved = save_preferences_now()
	if(!save_character() || !preferences_saved)
		to_chat(user, span_warning("Couldn't save your character!"))
		return FALSE
	to_chat(user, span_notice("CHARACTER SAVED."))
	return TRUE

/// Reloads the character slot, dropping every unsaved change to it, and refreshes the old character page if it is open
/datum/preferences/proc/undo_character_changes(mob/user)
	if(!path || !savefile_ready(user, "undoing"))
		return
	COOLDOWN_START(src, savefile_cooldown, SAVEFILE_COOLDOWN_TIME)
	load_character()
	INVOKE_ASYNC(src, PROC_REF(ShowChoices), user, TRUE)

/// Tells the player in chat that character changes are not saved yet, with a link that saves them
/datum/preferences/proc/remind_unsaved_character(mob/user)
	if(has_unsaved_character())
		to_chat(user, span_warning("Your character has unsaved changes. <a href='byond://?_src_=prefs;preference=save_changes'>Save</a>"))

/// Asks what to do with unsaved character changes before the slot is switched. Returns FALSE if the switch should not go ahead
/datum/preferences/proc/confirm_slot_switch(mob/user)
	if(!has_unsaved_character())
		return TRUE
	switch(tgui_alert(user, "[read_preference(/datum/preference/text/name/character)] has unsaved changes.", "Unsaved Changes", list("Save", "Discard", "Cancel")))
		if("Save")
			return save_character_changes(user)
		if("Discard")
			return TRUE
	return FALSE

/// Asks which character slot to load, then loads it. An empty slot gets a new random character, saved at once
/datum/preferences/proc/change_character_slot(mob/user)
	if(!COOLDOWN_FINISHED(src, slot_choice_cooldown))
		to_chat(user, span_warning("Wait a moment before changing character again."))
		return
	COOLDOWN_START(src, slot_choice_cooldown, SAVEFILE_COOLDOWN_TIME)
	var/list/choices = list()
	if(path)
		var/datum/json_savefile/savefile = get_savefile()
		if(!savefile.broken)
			for(var/i=1, i<=max_save_slots, i++)
				var/name = savefile.get_character_name(i)
				if(!name)
					name = "Slot[i]"
				choices[name] = i
	var/choice = tgui_input_list(user, "CHOOSE A HERO","ROGUETOWN", choices)
	if(!choice || !confirm_slot_switch(user))
		return
	choice = choices[choice]
	if(!load_character(choice))
		family_links = list()
		family_ad = null
		trait_presets = new /list(PRESET_SLOTS)
		random_character(null, FALSE, FALSE)
		save_character()
	SSfamilytree.RestoreAd(src)
	ShowChoices(user, TRUE)
