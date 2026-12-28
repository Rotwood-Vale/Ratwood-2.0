/datum/preferences/proc/validate_body_markings()
	//validating body markings
	for(var/zone in body_markings)
		for(var/name in body_markings[zone])
			if(!(name in GLOB.body_markings_per_limb[zone]))
				body_markings[zone] -= name

/// Returns the body parts that take markings, with the names of the markings this species may put on each, for the preferences window
/datum/preferences/proc/compile_marking_zones()
	var/static/list/zone_names = list(
		BODY_ZONE_HEAD = "Head",
		BODY_ZONE_CHEST = "Chest",
		BODY_ZONE_L_LEG = "Left Leg",
		BODY_ZONE_R_LEG = "Right Leg",
		BODY_ZONE_L_ARM = "Left Arm",
		BODY_ZONE_R_ARM = "Right Arm",
		BODY_ZONE_PRECISE_L_HAND = "Left Hand",
		BODY_ZONE_PRECISE_R_HAND = "Right Hand",
	)
	var/list/zones = list()
	for(var/zone in GLOB.marking_zones)
		zones += list(list("zone" = zone, "name" = zone_names[zone], "options" = assoc_to_keys(marking_list_of_zone_for_species(zone, pref_species))))
	return zones

/// Returns the character's markings by body part, in the order they are drawn, for the preferences window
/datum/preferences/proc/compile_markings()
	var/list/compiled = list()
	var/list/dna_features = get_dna_features()
	for(var/zone in GLOB.marking_zones)
		var/list/zone_markings = list()
		for(var/name in body_markings[zone])
			var/datum/body_marking/marking = GLOB.body_markings[name]
			var/default_color = sanitize_hexcolor(marking.get_default_color(dna_features, pref_species), 6, TRUE)
			zone_markings += list(list("name" = name, "color" = sanitize_hexcolor(body_markings[zone][name], 6, TRUE, default_color), "default" = default_color))
		compiled[zone] = zone_markings
	return compiled

/// Returns whether a marking can be put on a body part that does not have it yet
/datum/preferences/proc/can_have_marking(zone, name)
	return !(name in body_markings[zone]) && (name in marking_list_of_zone_for_species(zone, pref_species))

/// Changes the markings of one body part from the preferences window. value is the new marking or color. Returns whether anything changed
/datum/preferences/proc/change_marking(zone, task, name, value)
	if(!(zone in GLOB.marking_zones))
		return FALSE
	var/list/markings = body_markings[zone]
	if(task == "add")
		if(length(markings) >= MAXIMUM_MARKINGS_PER_LIMB || !can_have_marking(zone, value))
			return FALSE
		if(!markings)
			markings = list()
			body_markings[zone] = markings
		var/datum/body_marking/added = GLOB.body_markings[value]
		markings[value] = added.get_default_color(get_dna_features(), pref_species)
		on_character_changed()
		return TRUE
	var/index = markings?.Find(name)
	if(!index)
		return FALSE
	switch(task)
		if("remove")
			markings -= name
			if(!length(markings))
				body_markings -= zone
		if("move_up")
			if(index == 1)
				return FALSE
			markings.Swap(index, index - 1)
		if("move_down")
			if(index == length(markings))
				return FALSE
			markings.Swap(index, index + 1)
		if("replace")
			if(!can_have_marking(zone, value))
				return FALSE
			var/datum/body_marking/replacement = GLOB.body_markings[value]
			markings -= name
			markings.Insert(index, value)
			markings[value] = replacement.get_default_color(get_dna_features(), pref_species)
		if("color")
			if(!value)
				INVOKE_ASYNC(src, PROC_REF(pick_marking_color), markings, zone, name)
				return FALSE
			var/datum/body_marking/marking = GLOB.body_markings[name]
			value = read_window_color(value, sanitize_hexcolor(marking.get_default_color(get_dna_features(), pref_species), 6, TRUE))
			if(!value)
				return FALSE
			markings[name] = sanitize_hexcolor(value, 6)
		else
			return FALSE
	on_character_changed()
	return TRUE

/// Opens BYOND's color picker for a marking. The pick is dropped if the markings were replaced meanwhile, such as by switching character
/datum/preferences/proc/pick_marking_color(list/markings, zone, name)
	var/new_color = input(parent, "Choose a color.", name, "#[markings[name]]") as color|null
	if(new_color && body_markings[zone] == markings)
		change_marking(zone, "color", name, new_color)

/// Replaces every marking with one of the species' sets, by name. Returns whether the set was found
/datum/preferences/proc/use_marking_set(set_name)
	var/datum/body_marking_set/marking_set = marking_sets_for_species(pref_species)[set_name]
	if(!marking_set)
		return FALSE
	body_markings = assemble_body_markings_from_set(marking_set, get_dna_features(), pref_species)
	on_character_changed()
	return TRUE

/datum/preferences/proc/reset_body_marking_colors()
	for(var/zone in body_markings)
		var/list/bml = body_markings[zone]
		for(var/key in bml)
			var/datum/body_marking/BM = GLOB.body_markings[key]
			bml[key] = BM.get_default_color(get_dna_features(), pref_species)
