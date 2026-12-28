/datum/preferences/proc/validate_descriptors()
	for(var/choice_type in pref_species.descriptor_choices)
		var/datum/descriptor_choice/choice = DESCRIPTOR_CHOICE(choice_type)
		var/datum/descriptor_entry/entry = get_descriptor_entry_for_choice(choice_type)
		if(entry)
			continue
		entry = new /datum/descriptor_entry()
		if(choice.default_descriptor)
			entry.set_values(choice_type, choice.default_descriptor)
		else
			entry.set_values(choice_type, pick(choice.descriptors))
		descriptor_entries += entry

	for(var/datum/descriptor_entry/entry as anything in descriptor_entries)
		var/datum/descriptor_choice/choice = DESCRIPTOR_CHOICE(entry.descriptor_choice_type)
		if(!choice || entry.descriptor_type == null || !(entry.descriptor_type in choice.descriptors))
			if(choice && choice.default_descriptor)
				entry.descriptor_type = choice.default_descriptor
			else if(choice)
				entry.descriptor_type = pick(choice.descriptors)
	for(var/i in 1 to CUSTOM_DESCRIPTOR_AMOUNT)
		if(length(custom_descriptors) >= i)
			continue
		var/datum/custom_descriptor_entry/custom_entry = new /datum/custom_descriptor_entry()
		custom_descriptors += custom_entry
	for(var/i in 1 to CUSTOM_DESCRIPTOR_AMOUNT)
		var/datum/custom_descriptor_entry/custom_entry = custom_descriptors[i]
		custom_entry.prefix_type = sanitize_integer(custom_entry.prefix_type, 1, CUSTOM_PREFIX_AMOUNT, CUSTOM_PREFIX_HAS_A)
		custom_entry.content_text = STRIP_HTML_SIMPLE(LOWER_TEXT(custom_entry.content_text), CUSTOM_DESCRIPTOR_TEXT_LENGTH)

/datum/preferences/proc/reset_descriptors()
	descriptor_entries = list()
	custom_descriptors = list()
	for(var/choice_type in pref_species.descriptor_choices)
		var/datum/descriptor_choice/choice = DESCRIPTOR_CHOICE(choice_type)
		var/datum/descriptor_entry/entry = new /datum/descriptor_entry()
		if(choice.default_descriptor)
			entry.set_values(choice_type, choice.default_descriptor)
		else
			entry.set_values(choice_type, pick(choice.descriptors))
		descriptor_entries += entry
	for(var/i in 1 to CUSTOM_DESCRIPTOR_AMOUNT)
		var/datum/custom_descriptor_entry/custom_entry = new /datum/custom_descriptor_entry()
		custom_descriptors += custom_entry

/// Returns the descriptors as settings for the preferences window, each custom one followed by its wording. The options are in the feature_options asset
/datum/preferences/proc/compile_descriptors()
	var/static/list/custom_types = CUSTOM_DESCRIPTOR_TYPE_LIST
	var/static/list/prefixed_types = CUSTOM_DESCRIPTOR_SHOWS_PREFIX
	var/list/controls = list()
	for(var/choice_type in pref_species.descriptor_choices)
		var/datum/descriptor_choice/choice = DESCRIPTOR_CHOICE(choice_type)
		var/datum/descriptor_entry/entry = get_descriptor_entry_for_choice(choice_type)
		if(!entry)
			continue
		controls += list(feature_control("[choice_type]", choice.name, "choiced", entry.descriptor_type))
		var/index = custom_types.Find(entry.descriptor_type)
		if(!index)
			continue
		var/datum/custom_descriptor_entry/custom_entry = custom_descriptors[index]
		if(entry.descriptor_type in prefixed_types)
			controls += list(feature_control("prefix_[index]", "[choice.name] Prefix", "choiced", custom_entry.prefix_type, list("options" = compile_named_options(custom_descriptor_prefixes(index)))))
		controls += list(feature_control("content_[index]", "[choice.name] Text", "text", custom_entry.content_text, list("max_length" = CUSTOM_DESCRIPTOR_TEXT_LENGTH - 1)))
	return controls

/// Returns the prefixes a custom descriptor can start with, by name
/proc/custom_descriptor_prefixes(index)
	var/static/list/all_prefixes = CUSTOM_PREFIX_INPUT_LIST
	var/static/list/articles = CUSTOM_ARTICLE_INPUT_LIST
	var/static/list/article_only_types = CUSTOM_DESCRIPTOR_ARTICLE_ONLY
	var/static/list/custom_types = CUSTOM_DESCRIPTOR_TYPE_LIST
	return (custom_types[index] in article_only_types) ? articles : all_prefixes

/// Changes a setting listed by compile_descriptors(). Returns whether the value was accepted
/datum/preferences/proc/change_descriptor(key, value)
	var/choice_type = text2path(key)
	if(choice_type)
		var/datum/descriptor_choice/choice = DESCRIPTOR_CHOICE(choice_type)
		var/datum/descriptor_entry/entry = get_descriptor_entry_for_choice(choice_type)
		var/descriptor_type = text2path("[value]")
		if(!entry || !(choice_type in pref_species.descriptor_choices) || !(descriptor_type in choice.descriptors))
			return FALSE
		entry.descriptor_type = descriptor_type
		on_character_changed(FALSE)
		return TRUE
	for(var/index in 1 to CUSTOM_DESCRIPTOR_AMOUNT)
		var/datum/custom_descriptor_entry/custom_entry = custom_descriptors[index]
		if(key == "prefix_[index]")
			var/prefix_type = text2num("[value]")
			if(!find_key_by_value(custom_descriptor_prefixes(index), prefix_type))
				return FALSE
			custom_entry.prefix_type = prefix_type
		else if(key == "content_[index]")
			var/new_text = istext(value) && STRIP_HTML_SIMPLE(LOWER_TEXT(value), CUSTOM_DESCRIPTOR_TEXT_LENGTH)
			if(!new_text)
				return FALSE
			custom_entry.content_text = new_text
		else
			continue
		on_character_changed(FALSE)
		return TRUE
	return FALSE

/// Returns the names and lines others see for this character with the face hidden and shown, for the preferences window. Bodies under the clothes are left out
/datum/preferences/proc/compile_descriptor_preview()
	var/static/mob/living/carbon/human/dummy/stand_in
	if(QDELETED(stand_in))
		stand_in = new
		var/obj/item/organ/tail/tail = new
		tail.Insert(stand_in, TRUE, FALSE)
	stand_in.real_name = null
	stand_in.age = read_preference(/datum/preference/choiced/by_species/age)
	stand_in.gender = read_preference(/datum/preference/choiced/body_type)
	stand_in.pronouns = read_preference(/datum/preference/choiced/listed/pronouns)
	stand_in.voice_type = read_preference(/datum/preference/choiced/listed/voice_type)
	apply_descriptors(stand_in)
	if(!has_tail_enabled())
		stand_in.remove_mob_descriptor(/datum/mob_descriptor/prominent/thick_tail)
	var/list/body_descriptors = stand_in.get_extra_mob_descriptors() - /datum/mob_descriptor/age
	return list(
		"hidden_name" = stand_in.get_visible_name(),
		"voice_name" = stand_in.get_alt_name(TRUE),
		"voice_color" = "#[read_preference(/datum/preference/color/bare/voice)]",
		"hidden_lines" = build_cool_description_unknown(stand_in.get_mob_descriptors_unknown(TRUE) - body_descriptors, stand_in),
		"shown_lines" = build_cool_description(stand_in.get_mob_descriptors(FALSE) - body_descriptors, stand_in),
	)

/// Returns whether this character has a tail
/datum/preferences/proc/has_tail_enabled()
	for(var/datum/customizer_entry/entry as anything in customizer_entries)
		var/datum/customizer_choice/choice = CUSTOMIZER_CHOICE(entry.customizer_choice_type)
		if(!entry.disabled && choice.get_organ_slot() == ORGAN_SLOT_TAIL)
			return TRUE
	return FALSE

/datum/preferences/proc/get_descriptor_entry_for_choice(choice_type)
	if(length(descriptor_entries))
		for(var/datum/descriptor_entry/entry as anything in descriptor_entries)
			if(entry.descriptor_choice_type != choice_type)
				continue
			return entry
	return null

/datum/preferences/proc/apply_descriptors(mob/living/character)
	character.clear_mob_descriptors()
	for(var/choice_type in pref_species.descriptor_choices)
		var/datum/descriptor_entry/entry = get_descriptor_entry_for_choice(choice_type)
		character.add_mob_descriptor(entry.descriptor_type)
	character.custom_descriptors = list()
	for(var/datum/custom_descriptor_entry/entry as anything in custom_descriptors)
		var/datum/custom_descriptor_entry/new_entry = new /datum/custom_descriptor_entry()
		new_entry.prefix_type = entry.prefix_type
		new_entry.content_text = entry.content_text
		character.custom_descriptors += new_entry
