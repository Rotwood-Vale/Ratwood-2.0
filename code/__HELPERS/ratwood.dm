/proc/assemble_body_markings_from_set(datum/body_marking_set/BMS, list/features, datum/species/pref_species)
	return assemble_body_markings_from_list(BMS.body_marking_list, features, pref_species)

/proc/assemble_body_markings_from_list(list/passed_body_markings, list/features, datum/species/pref_species)
	var/list/body_markings = list()
	for(var/set_type in passed_body_markings)
		var/datum/body_marking/BM = GLOB.body_markings_by_type[set_type]
		var/set_name = BM.name
		for(var/zone in GLOB.body_markings_per_limb)
			var/list/marking_list = GLOB.body_markings_per_limb[zone]
			if(set_name in marking_list)
				if(!body_markings[zone])
					body_markings[zone] = list()
				body_markings[zone][set_name] = BM.get_default_color(features, pref_species)
	return body_markings

/proc/marking_list_of_zone_for_species(zone, datum/species/species)
	var/list/compiled_list = list()
	var/list/zone_list_cache = GLOB.body_markings_per_limb[zone]
	var/list/global_lookup_cache = GLOB.body_markings_by_type
	for(var/set_type in species.body_markings)
		var/datum/body_marking/body_marking = global_lookup_cache[set_type]
		if(!(body_marking.name in zone_list_cache))
			continue
		compiled_list[body_marking.name] = body_marking
	return compiled_list

/proc/marking_sets_for_species(datum/species/species)
	var/list/global_list_cache = GLOB.body_marking_sets_by_type
	var/list/compiled_list = list()
	for(var/set_type in species.body_marking_sets)
		var/datum/body_marking_set/marking_set = global_list_cache[set_type]
		compiled_list[marking_set.name] = marking_set
	return compiled_list

/proc/apply_markings_to_body_parts(list/list/markings, mob/living/carbon/human/human)
	for(var/obj/item/bodypart/bp as anything in human.bodyparts)
		var/zone = bp.body_zone
		var/aux_zone = bp.aux_zone
		if(markings[zone])
			bp.markings = markings[zone].Copy()
		else
			bp.markings = null
		if(markings[aux_zone])
			bp.aux_markings = markings[aux_zone].Copy()
		else
			bp.aux_markings = null
	human.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)

/// Turns a color string such as "#FFFFFF#00FFFF" into a list of ("#FFFFFF", #00FFFF)
/proc/color_string_to_list(color_string)
	if(!color_string)
		return null
	. = list()
	var/list/split_colors = splittext(color_string, "#")
	for(var/color in 2 to length(split_colors))
		. += "#[split_colors[color]]"

/// Turns a list such as ("#FFFFFF", #00FFFF) into a color string of "#FFFFFF#00FFFF"
/proc/color_list_to_string(list/color_list)
	if(!islist(color_list))
		return null
	. = ""
	for(var/color in color_list)
		. += color

/proc/find_key_by_value(list/list, value)
	for(var/key in list)
		var/found_value = list[key]
		if(found_value == value)
			return key
	return null

/proc/is_human_part_visible(mob/living/carbon/human/human, flags_inv)
	if(!human)
		return TRUE
	if(flags_inv == NONE)
		return TRUE
	human.rendering_bodypart?.obscured_mask |= flags_inv
	// this previously monumentally sucked and iterated over every item in a person's inventory every time their appearance needed to be checked, which was often.
	// replaced it by checking what hide slots are obscured at any given point in a /mob/'s `obscured_flags` var, so we check that instead
	return !(human.obscured_flags & flags_inv)

/mob/living/proc/rebuild_obscured_flags()
	// we do this when we equip and unequip anything to make sure all our flags are set properly
	var/list/equipped_items = get_equipped_items(FALSE)
	var/new_flags = NONE
	for(var/obj/item/thing as anything in equipped_items)
		if (thing.flags_inv)
			new_flags |= thing.flags_inv
			if((thing.flags_inv & HIDE_HEADTOP) && !(thing.flags_inv & SHOWHORNS))
				new_flags |= HIDEHORNS

	if(new_flags == obscured_flags)
		return
	var/changed_flags = obscured_flags ^ new_flags
	obscured_flags = new_flags
	if(ishuman(src))
		var/mob/living/carbon/human/H = src
		for(var/obj/item/bodypart/BP as anything in H.bodyparts)
			if(BP.obscured_mask & changed_flags)
				BP.set_render_dirty()

///Rebuilds obscured_flags and redraws the slots whose hide flag changed since previous_flags, an earlier obscured_flags value.
/mob/living/proc/refresh_obscured(previous_flags)
	rebuild_obscured_flags()
	var/changed_flags = previous_flags ^ obscured_flags
	if(changed_flags & HIDENECK)
		update_inv_neck()
	if(changed_flags & HIDEMASK)
		update_inv_wear_mask()
	if(changed_flags & HIDEGLOVES)
		update_inv_gloves()
	if(changed_flags & HIDEJUMPSUIT)
		update_inv_pants()
	if(changed_flags & HIDESHOES)
		update_inv_shoes()
	if(changed_flags & HIDEBELT)
		update_inv_belt()

/// Tries to get the mob's displayed class title, and return it as a string.
/// This should always return a string, even an empty one. CHECK ITS length()!
/mob/living/proc/get_class_title(unknown_class_if_empty = FALSE)
	if(mind?.cosmetic_class_title)
		return mind.cosmetic_class_title
	if(advjob)
		return advjob
	if(job)
		return job
	if(unknown_class_if_empty)
		return "Unknown Class"
	return ""
