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

/datum/preferences/proc/preview_descriptors(mob/user)
	if(!COOLDOWN_FINISHED(src, descriptor_preview))
		to_chat(user, span_warning("You must wait before previewing descriptors again."))
		return
	COOLDOWN_START(src, descriptor_preview, 5 SECONDS)
	to_chat(user, span_notice("-- Preview of [read_preference(/datum/preference/text/name/character)]'s descriptors --"))

	var/mob/living/carbon/human/dummy/mannequin = generate_or_wait_for_human_dummy(DUMMY_HUMAN_SLOT_PREFERENCES)
	copy_to(mannequin, FALSE, TRUE, TRUE)
	apply_descriptors(mannequin)

	// Calculate speaking name
	to_chat(user, \
		"[SPAN_TOOLTIP("This will be displayed when you speak when your face is hidden or out of view range.", span_notice("Anonymous Speaking Name"))]: \
		<font color='#[read_preference(/datum/preference/color/bare/voice)]'>[get_speaking_name_preview(mannequin)]</font>")

	// Calculate visible name
	var/list/descriptors = mannequin.get_mob_descriptors(FALSE, null)
	to_chat(user, \
		"[SPAN_TOOLTIP("This will be displayed when you emote or are examined when your face is hidden.", span_notice("Anonymous Visible Name"))]: \
		<font color='#[read_preference(/datum/preference/color/bare/voice)]'>[get_visible_name_preview(mannequin, descriptors.Copy())]</font>")

	// Calculate descriptor blurb
	var/list/desc_lines = build_cool_description(descriptors, mannequin)
	unset_busy_human_dummy(DUMMY_HUMAN_SLOT_PREFERENCES)

	// Output blurb
	to_chat(user, span_notice("<b>Details</b>"))
	for(var/line in desc_lines)
		to_chat(user, span_info(line))

// This should mirror /mob/living/carbon/human/get_alt_name()
/datum/preferences/proc/get_speaking_name_preview(mob/living/carbon/human/mannequin)
	var/datum/mob_descriptor/voice/voice_descriptor = mannequin.get_descriptor_type(/datum/mob_descriptor/voice)
	if(!voice_descriptor)
		return "Unknown Person"
	var/voice_gender = "Person"
	switch(read_preference(/datum/preference/choiced/listed/voice_type))
		if(VOICE_TYPE_FEM)
			voice_gender = "Woman"
		if(VOICE_TYPE_MASC)
			voice_gender = "Man"
		if(VOICE_TYPE_ANDR)
			voice_gender = "Person"
	return voice_descriptor.get_speaking_name(voice_gender, src)

// This should mirror /mob/living/carbon/human/get_visible_name()
/datum/preferences/proc/get_visible_name_preview(mob/living/carbon/human/mannequin, list/descriptors)
	var/trait_desc = "[capitalize(build_coalesce_description_nofluff(descriptors, mannequin, list(MOB_DESCRIPTOR_SLOT_TRAIT), "%DESC1%"))]"
	var/stature_desc = "[capitalize(build_coalesce_description_nofluff(descriptors, mannequin, list(MOB_DESCRIPTOR_SLOT_STATURE), "%DESC1%"))]"
	return "[trait_desc] [stature_desc]"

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
