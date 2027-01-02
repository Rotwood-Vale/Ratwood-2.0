/// Refusal for a trait that players are never offered
#define TRAIT_NOT_OFFERED "Not available."
/// Refusal for a trait the character already has
#define TRAIT_ALREADY_PICKED "Already picked."
/// Refusal for a trait the species or body rules out
#define TRAIT_DOES_NOT_FIT "Doesn't fit your body."

/// Everything the Traits and Loadout categories can offer. The same for everyone and too long to send whenever the preferences window opens, so clients keep it as a file
/datum/asset/json/trait_options
	name = "trait_options"

/datum/asset/json/trait_options/generate()
	var/list/colors = list()
	for(var/color_name in GLOB.colorlist)
		colors += list(list("value" = GLOB.colorlist[color_name], "name" = color_name))
	return list(
		"statpacks" = compile_statpack_options(),
		"virtues" = compile_virtue_options(),
		"quirks" = compile_quirk_options(),
		"vices" = compile_vice_options(),
		"items" = compile_loadout_options(),
		"item_categories" = assoc_to_keys(GLOB.loadout_categories) + "Misc",
		"colors" = colors,
	)

/// Returns a heading for a type, from the part of its path at the given depth
/proc/type_group_name(type, depth)
	return capitalize(splittext("[type]", "/")[depth])

/// Sorts picker options by group, then by name
/proc/cmp_picker_options(list/a, list/b)
	return sorttext(b["group"], a["group"]) || sorttext(b["name"], a["name"])

/// Returns the statpacks for the picker of the preferences window
/proc/compile_statpack_options()
	var/list/options = list()
	for(var/statpack_type in GLOB.statpacks)
		var/datum/statpack/statpack = GLOB.statpacks[statpack_type]
		if(!statpack.name)
			continue
		options += list(list(
			"value" = statpack_type,
			"name" = statpack.name,
			"desc" = "<b>[statpack.name]</b><br>[statpack.desc]",
			"stats" = statpack.compile_stats(),
		))
	return sortTim(options, GLOBAL_PROC_REF(cmp_picker_options))

/// Returns the virtues for the picker of the preferences window
/proc/compile_virtue_options()
	var/list/options = list()
	for(var/virtue_type in GLOB.virtues - /datum/virtue/none)
		var/datum/virtue/virtue = GLOB.virtues[virtue_type]
		if(!virtue.name)
			continue
		options += list(list(
			"value" = virtue_type,
			"name" = virtue.name,
			"group" = type_group_name(virtue_type, 4),
			"desc" = virtue.get_description_html(),
		))
	return sortTim(options, GLOBAL_PROC_REF(cmp_picker_options))

/// Returns the quirks for the picker of the preferences window
/proc/compile_quirk_options()
	var/list/options = list()
	for(var/quirk_type in GLOB.quirks - /datum/quirk/none)
		var/datum/quirk/quirk = GLOB.quirks[quirk_type]
		if(!quirk.name)
			continue
		options += list(list(
			"value" = quirk_type,
			"name" = quirk.name,
			"note" = quirk.point_cost ? "-[quirk.point_cost]" : null,
			"desc" = quirk.get_description_html(),
		))
	return sortTim(options, GLOBAL_PROC_REF(cmp_picker_options))

/// Returns the vices for the picker of the preferences window
/proc/compile_vice_options()
	var/list/options = list()
	for(var/vice_type in get_selectable_vices())
		var/datum/charflaw/vice = GLOB.charflaw_singletons[vice_type]
		options += list(list(
			"value" = vice_type,
			"name" = vice.name,
			"note" = vice.point_value ? "+[vice.point_value]" : null,
			"desc" = "<b>[vice.name]</b><br>[vice.desc]",
		))
	return sortTim(options, GLOBAL_PROC_REF(cmp_picker_options))

/// Returns the types of the vices players may pick
/proc/get_selectable_vices()
	var/static/list/vice_types
	if(!vice_types)
		vice_types = list(/datum/charflaw/noflaw)
		for(var/vice_name in GLOB.character_flaws)
			vice_types |= GLOB.character_flaws[vice_name]
	return vice_types

/// Creates a random vice, for a new character or one saved without any
/proc/create_random_vice()
	var/vice_type = GLOB.character_flaws[pick(GLOB.character_flaws)]
	return new vice_type

/// Returns the saved choices of these virtues or quirks, by typepath
/proc/compile_trait_configs(list/traits)
	var/list/configs = list()
	for(var/datum/customization_trait/trait as anything in traits)
		var/list/config = trait.save_config()
		if(length(config))
			configs["[trait.type]"] = config
	return configs

/// Returns the settings for a number of languages of the player's choice. An empty one follows the chosen ones until there are enough
/proc/language_controls(datum/preferences/prefs, list/languages, amount)
	var/list/controls = list()
	for(var/i in 1 to min(length(languages) + 1, amount))
		var/datum/language/current = i <= length(languages) ? languages[i] : null
		var/list/choices = list("None" = "None")
		if(current)
			choices[initial(current.name)] = current
		choices += prefs.get_language_choices(languages)
		controls += list(feature_control("language[i]", "Language", "choiced", current || "None", list("options" = compile_named_options(choices))))
	return controls

/// Stores a language chosen through language_controls() in the list
/proc/set_language_control(list/languages, key, value)
	var/index = text2num(copytext(key, length("language") + 1))
	if(value == "None")
		languages.Cut(index, index + 1)
	else if(index > length(languages))
		languages += value
	else
		languages[index] = value

/// Writes the statpack, virtues, quirks, vices and loadout into the save data of a character or a preset
/datum/preferences/proc/save_traits(list/save_data)
	save_data["statpack"] = statpack.type
	save_data["virtue"] = virtue.type
	save_data["virtuetwo"] = virtuetwo.type
	save_data["virtue_configs"] = compile_trait_configs(list(virtue, virtuetwo))
	save_data["quirks"] = get_quirk_typepaths()
	save_data["quirk_configs"] = compile_trait_configs(quirks)
	var/list/vice_configs = list()
	for(var/i in 1 to VICE_SLOTS)
		var/datum/charflaw/vice = i <= length(vices) ? vices[i] : null
		save_data["vice[i]"] = vice?.type
		var/list/config = vice?.save_config()
		if(length(config))
			vice_configs["[vice.type]"] = config
	save_data["vice_configs"] = vice_configs
	for(var/i in 1 to LOADOUT_SLOTS)
		var/list/entry = i <= length(loadout) ? loadout[i] : list()
		save_data[loadout_key(i)] = entry["item"]
		save_data["loadout_[i]_name"] = entry["name"]
		save_data["loadout_[i]_desc"] = entry["desc"]
		save_data["loadout_[i]_hex"] = entry["color"]
		save_data["loadout_[i]_detail_hex"] = entry["detail_color"]
		save_data["loadout_[i]_altdetail_hex"] = entry["altdetail_color"]
		save_data["loadout_[i]_wear"] = entry["wear"]

/// Reads what save_traits() wrote. Anything that no longer exists is left out, so the vices may end up empty until validate_traits() runs
/datum/preferences/proc/load_traits(list/save_data)
	statpack = GLOB.statpacks[string_to_typepath(save_data["statpack"])] || GLOB.statpacks[/datum/statpack/wildcard/fated]
	virtue = create_saved_virtue(save_data, "virtue")
	virtuetwo = create_saved_virtue(save_data, "virtuetwo")

	quirks = list()
	var/list/quirk_configs = SANITIZE_LIST(save_data["quirk_configs"])
	for(var/saved_quirk in SANITIZE_LIST(save_data["quirks"]))
		var/quirk_type = string_to_typepath(saved_quirk)
		if(!(quirk_type in GLOB.quirks) || quirk_type == /datum/quirk/none || has_quirk(quirk_type))
			continue
		var/datum/quirk/quirk = new quirk_type
		quirk.load_config(quirk_configs["[quirk_type]"], save_data)
		quirks += quirk

	vices = list()
	var/list/vice_configs = SANITIZE_LIST(save_data["vice_configs"])
	for(var/i in 1 to VICE_SLOTS)
		var/vice_type = string_to_typepath(save_data["vice[i]"])
		if(!(vice_type in GLOB.charflaw_singletons) || get_vice(vice_type))
			continue
		var/datum/charflaw/vice = new vice_type
		vice.load_config(vice_configs["[vice_type]"])
		vices += vice

	loadout = list()
	for(var/i in 1 to LOADOUT_SLOTS)
		var/item_type = string_to_typepath(save_data[loadout_key(i)])
		if(!(item_type in GLOB.loadout_items))
			continue
		loadout += list(list(
			"item" = item_type,
			"name" = save_data["loadout_[i]_name"],
			"desc" = save_data["loadout_[i]_desc"],
			"color" = save_data["loadout_[i]_hex"],
			"detail_color" = save_data["loadout_[i]_detail_hex"],
			"altdetail_color" = save_data["loadout_[i]_altdetail_hex"],
			"wear" = save_data["loadout_[i]_wear"],
		))

/// Creates the virtue stored under a key of the save data, with its choices
/datum/preferences/proc/create_saved_virtue(list/save_data, key)
	var/virtue_type = string_to_typepath(save_data[key])
	if(!(virtue_type in GLOB.virtues))
		virtue_type = /datum/virtue/none
	var/datum/virtue/saved_virtue = new virtue_type
	var/list/configs = SANITIZE_LIST(save_data["virtue_configs"])
	saved_virtue.load_config(configs["[virtue_type]"])
	return saved_virtue

/// Returns this character's vice of exactly this type, or null
/datum/preferences/proc/get_vice(vice_type)
	for(var/datum/charflaw/vice as anything in vices)
		if(vice.type == vice_type)
			return vice

/// Returns whether the vice is one that stands for having none, which makes way for a real one
/proc/is_placeholder_vice(datum/charflaw/vice)
	return vice.type in CHARFLAWS_RANDNONE_TYPES

/datum/preferences/proc/second_virtue_allowed()
	return istype(statpack, /datum/statpack/wildcard/virtuous)

/// Drops virtues and quirks that the species or body rules out, and a second virtue without the statpack for it, telling the player. Also makes sure there is a vice
/datum/preferences/proc/validate_traits()
	var/list/dropped = list()
	if(!can_keep_trait(virtue))
		dropped += virtue.name
		virtue = new /datum/virtue/none
	if(!can_keep_trait(virtuetwo) || !second_virtue_allowed() || virtuetwo.type == virtue.type)
		if(!istype(virtuetwo, /datum/virtue/none))
			dropped += virtuetwo.name
		virtuetwo = new /datum/virtue/none
	for(var/datum/quirk/quirk as anything in quirks.Copy())
		if(!can_keep_trait(quirk))
			dropped += quirk.name
			quirks -= quirk
	if(!length(vices))
		vices += new /datum/charflaw/noflaw
	if(length(dropped) && parent)
		to_chat(parent, span_warning("No longer suits your character, so it was removed: [dropped.Join(", ")]."))

/// Returns whether the species and body allow this virtue or quirk
/datum/preferences/proc/can_keep_trait(datum/customization_trait/trait)
	return !(trait.type in pref_species.restricted_virtues) && !(trait.type in pref_species.restricted_quirks) && trait.fits_preferences(src)

/// Returns why this character can't take a trait, or null if it can. kind is "statpack", "virtue", "virtuetwo" for the second virtue, "quirk" or "vice"
/datum/preferences/proc/get_trait_refusal(kind, trait_type)
	switch(kind)
		if("statpack")
			var/datum/statpack/pick = GLOB.statpacks[trait_type]
			return pick?.name ? null : TRAIT_NOT_OFFERED
		if("virtue", "virtuetwo")
			var/datum/virtue/pick = GLOB.virtues[trait_type]
			if(!pick?.name || istype(pick, /datum/virtue/none))
				return TRAIT_NOT_OFFERED
			if(kind == "virtuetwo" && !second_virtue_allowed())
				return "Needs the Virtuous statpack."
			var/datum/virtue/replaced = kind == "virtue" ? virtue : virtuetwo
			if(replaced.type == trait_type)
				return TRAIT_ALREADY_PICKED
			return can_keep_trait(pick) ? find_trait_conflict(pick, replaced) : TRAIT_DOES_NOT_FIT
		if("quirk")
			var/datum/quirk/pick = GLOB.quirks[trait_type]
			if(!pick?.name || istype(pick, /datum/quirk/none))
				return TRAIT_NOT_OFFERED
			return can_keep_trait(pick) ? find_trait_conflict(pick) : TRAIT_DOES_NOT_FIT
		if("vice")
			return get_vice_refusal(trait_type)
	return TRAIT_NOT_OFFERED

/// Returns what stops a virtue or quirk from being picked beside the ones this character has, or null. replaced is the one it takes the place of
/datum/preferences/proc/find_trait_conflict(datum/customization_trait/pick, datum/customization_trait/replaced)
	for(var/datum/charflaw/vice as anything in vices)
		if(vice.type in pick.incompatible_vices)
			return "Conflicts with [vice.name]."
	for(var/datum/customization_trait/held as anything in list(virtue, virtuetwo) + quirks - replaced)
		if(held.type == pick.type)
			return TRAIT_ALREADY_PICKED
		if(pick.conflicts_with(held) || held.conflicts_with(pick))
			return "Conflicts with [held.name]."

/// The part of get_trait_refusal() for vices
/datum/preferences/proc/get_vice_refusal(vice_type)
	if(!(vice_type in get_selectable_vices()))
		return TRAIT_NOT_OFFERED
	if(get_vice(vice_type))
		return TRAIT_ALREADY_PICKED
	var/datum/charflaw/pick = GLOB.charflaw_singletons[vice_type]
	if(!pick.fits_preferences(src))
		return TRAIT_DOES_NOT_FIT
	for(var/datum/customization_trait/held as anything in list(virtue, virtuetwo) + quirks)
		if(vice_type in held.incompatible_vices)
			return "Conflicts with [held.name]."
	if(is_placeholder_vice(vices[1]))
		return null
	if(is_placeholder_vice(pick))
		return "Can't be combined with other vices."
	if(length(vices) >= VICE_SLOTS)
		return "You can't have more than [VICE_SLOTS] vices."
	for(var/datum/charflaw/held as anything in vices)
		if((held.type in pick.incompatible_vices) || (vice_type in held.incompatible_vices))
			return "Conflicts with [held.name]."

/// Returns why traits of one kind can't be picked, by typepath. Traits that can be are left out
/datum/preferences/proc/compile_trait_refusals(kind, list/trait_types)
	var/list/refusals = list()
	for(var/trait_type in trait_types)
		var/refusal = get_trait_refusal(kind, trait_type)
		if(refusal && refusal != TRAIT_NOT_OFFERED)
			refusals["[trait_type]"] = refusal
	return refusals

/// Returns what the Traits category shows. Names and descriptions are in the trait_options asset
/datum/preferences/proc/compile_traits()
	var/list/held_quirks = list()
	for(var/datum/quirk/quirk as anything in quirks)
		held_quirks += list(compile_held_trait(quirk))
	var/list/held_vices = list()
	for(var/datum/charflaw/vice as anything in vices)
		held_vices += list(list(
			"value" = vice.type,
			"name" = vice.name,
			"required" = istype(vice, /datum/charflaw/noflaw),
			"controls" = vice.get_controls(),
			"problem" = vice.fits_preferences(src) ? null : "This doesn't fit your current body. It has no effect and gives no points.",
		))
	var/list/refusals = list(
		"virtue" = compile_trait_refusals("virtue", GLOB.virtues),
		"quirk" = compile_trait_refusals("quirk", GLOB.quirks),
		"vice" = compile_trait_refusals("vice", get_selectable_vices()),
	)
	if(second_virtue_allowed())
		refusals["virtuetwo"] = compile_trait_refusals("virtuetwo", GLOB.virtues)
	return list(
		"statpack" = statpack.type,
		"virtue" = compile_held_trait(virtue),
		"virtuetwo" = second_virtue_allowed() ? compile_held_trait(virtuetwo) : null,
		"quirks" = held_quirks,
		"vices" = held_vices,
		"max_vices" = VICE_SLOTS,
		"points" = get_quirk_points_remaining(),
		"points_earned" = get_quirk_points_earned(),
		"triumph_cost" = get_triumph_collateral(),
		"refusals" = refusals,
	)

/// Returns a virtue or quirk of this character for the preferences window, or null for the empty virtue
/datum/preferences/proc/compile_held_trait(datum/customization_trait/trait)
	if(istype(trait, /datum/virtue/none))
		return null
	return list(
		"value" = trait.type,
		"name" = trait.name,
		"controls" = trait.get_controls(src),
		"problem" = can_keep_trait(trait) ? null : "This doesn't fit your current body. It will not be applied.",
	)

/// Picks a statpack or virtue, or adds a quirk or vice, from the preferences window. Returns whether it did
/datum/preferences/proc/choose_trait(kind, trait_name)
	var/trait_type = text2path("[trait_name]")
	if(get_trait_refusal(kind, trait_type))
		return FALSE
	switch(kind)
		if("statpack")
			statpack = GLOB.statpacks[trait_type]
		if("virtue")
			virtue = new trait_type
		if("virtuetwo")
			virtuetwo = new trait_type
		if("quirk")
			quirks += new trait_type
		if("vice")
			if(is_placeholder_vice(vices[1]))
				vices = list()
			vices += new trait_type
	on_traits_changed(kind == "vice")
	return TRUE

/// Clears a virtue or removes a quirk or vice from the preferences window. Returns whether it did
/datum/preferences/proc/remove_trait(kind, trait_name)
	switch(kind)
		if("virtue")
			virtue = new /datum/virtue/none
		if("virtuetwo")
			virtuetwo = new /datum/virtue/none
		if("quirk", "vice")
			var/datum/trait = find_held_trait(kind, trait_name)
			if(!trait)
				return FALSE
			quirks -= trait
			vices -= trait
		else
			return FALSE
	on_traits_changed(kind == "vice")
	return TRUE

/// Returns the virtue, quirk or vice this character has that the preferences window names, or null
/datum/preferences/proc/find_held_trait(kind, trait_name)
	var/list/held
	switch(kind)
		if("virtue")
			held = list(virtue)
		if("virtuetwo")
			held = list(virtuetwo)
		if("quirk")
			held = quirks
		if("vice")
			held = vices
	for(var/datum/trait as anything in held)
		if("[trait.type]" == trait_name)
			return trait

/// Changes one choice of a virtue, quirk or vice from the preferences window. Returns whether anything changed
/datum/preferences/proc/configure_trait(kind, trait_name, key, value)
	var/datum/held = find_held_trait(kind, trait_name)
	if(!held)
		return FALSE
	var/datum/customization_trait/trait = held
	var/datum/charflaw/vice = held
	for(var/list/control as anything in kind == "vice" ? vice.get_controls() : trait.get_controls(src))
		if(control["key"] != key)
			continue
		var/list/checked = check_control_value(control, value)
		if(!checked)
			return FALSE
		if(kind == "vice")
			vice.set_control(key, checked["value"])
		else
			trait.set_control(key, checked["value"])
		on_character_changed(FALSE)
		return TRUE
	return FALSE

/// Checks a value from the window against a "choiced" or "text" setting. Returns list("value" = the value to store, with text encoded), or null if it is refused
/proc/check_control_value(list/control, value)
	if(control["kind"] == "text")
		if(!istext(value))
			return null
		return list("value" = html_encode(trim(value, PREVENT_CHARACTER_TRIM_LOSS(control["max_length"]))))
	for(var/list/option as anything in control["options"])
		if("[option["value"]]" == "[value]")
			return list("value" = option["value"])

/// Checks the traits after a change and marks the character as unsaved. Vices can show on the body and add features to it
/datum/preferences/proc/on_traits_changed(vices_changed)
	validate_traits()
	if(vices_changed)
		validate_customizer_entries()
	on_character_changed(vices_changed)

#undef TRAIT_NOT_OFFERED
#undef TRAIT_ALREADY_PICKED
#undef TRAIT_DOES_NOT_FIT
