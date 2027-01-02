/// Keep both saved catalogues; show the selected sprite set in the editor.
/datum/preferences/proc/get_customizers(include_inactive = FALSE)
	var/list/customizers = list()
	for(var/customizer_type in pref_species?.customizers)
		var/taur_customizer
		var/standard_sprites
		if(ispath(customizer_type, /datum/customizer/organ/penis))
			taur_customizer = /datum/customizer/organ/penis/taur
			standard_sprites = features["standard_penis"]
		else if(ispath(customizer_type, /datum/customizer/organ/testicles))
			taur_customizer = /datum/customizer/organ/testicles/taur
			standard_sprites = features["standard_testicles"]
		if(include_inactive)
			customizers += customizer_type
			if(taur_customizer)
				customizers += taur_customizer
		else if(taur_customizer && uses_taur_genital_sprites(read_preference(/datum/preference/choiced/by_species/taur), standard_sprites))
			customizers += taur_customizer
		else
			customizers += customizer_type
	return customizers

/datum/preferences/proc/toggle_genital_sprites(slot, datum/customizer_entry/entry)
	if(!uses_taur_genital_sprites(read_preference(/datum/preference/choiced/by_species/taur)))
		return
	var/preference = "standard_[slot]"
	features[preference] = !features[preference]
	var/list/active = get_customizers()
	for(var/datum/customizer_entry/next_entry as anything in customizer_entries)
		if(!(next_entry.customizer_type in active))
			continue
		var/datum/customizer_choice/next_choice = CUSTOMIZER_CHOICE(next_entry.customizer_choice_type)
		if(next_choice.get_organ_slot() == slot)
			next_entry.disabled = entry.disabled
			return

/datum/preferences/proc/validate_customizer_entries()
	customizer_entries = SANITIZE_LIST(customizer_entries)
	listclearnulls(customizer_entries)
	var/list/customizers = get_customizers(TRUE)
	/// Check if we have any customizer entries that don't match.
	for(var/datum/customizer_entry/entry as anything in customizer_entries)
		// Preserve saved tail choices and colors when adding the fertility setting.
		if(entry.type == /datum/customizer_entry && ispath(entry.customizer_choice_type, /datum/customizer_choice/organ/tail))
			var/datum/customizer_entry/organ/tail/tail_entry = new
			tail_entry.customizer_type = entry.customizer_type
			tail_entry.customizer_choice_type = entry.customizer_choice_type
			tail_entry.accessory_type = entry.accessory_type
			tail_entry.accessory_colors = entry.accessory_colors
			tail_entry.disabled = entry.disabled
			customizer_entries[customizer_entries.Find(entry)] = tail_entry
			entry = tail_entry
		// Migrate the earlier single-choice taur save without losing its selected shape.
		if(entry.customizer_type == /datum/customizer/organ/penis/taur && entry.customizer_choice_type == /datum/customizer_choice/organ/penis/taur)
			var/datum/customizer/taur_customizer = CUSTOMIZER(/datum/customizer/organ/penis/taur)
			for(var/choice_type in taur_customizer.customizer_choices)
				var/datum/customizer_choice/choice = CUSTOMIZER_CHOICE(choice_type)
				if(entry.accessory_type in choice.sprite_accessories)
					entry.customizer_choice_type = choice_type
					break
		var/validated = FALSE
		for(var/customizer_type as anything in customizers)
			if(customizer_type != entry.customizer_type)
				continue
			var/datum/customizer/customizer = CUSTOMIZER(customizer_type)
			if(!(entry.customizer_choice_type in customizer.customizer_choices))
				continue
			var/datum/customizer_choice/customizer_choice = CUSTOMIZER_CHOICE(entry.customizer_choice_type)
			if(entry.type != customizer_choice.customizer_entry_type)
				continue
			validated = TRUE
			break

		if(!validated)
			customizer_entries -= entry

	/// Check if we have any missing customizer entries
	for(var/customizer_type as anything in customizers)
		var/found = FALSE
		for(var/datum/customizer_entry/entry as anything in customizer_entries)
			if(entry.customizer_type != customizer_type)
				continue
			found = TRUE
			break
		var/datum/customizer/customizer = CUSTOMIZER(customizer_type)
		if(!found)
			if(customizer)
				customizer_entries += customizer.make_default_customizer_entry(src, FALSE)

	/// Validate the variables within customizer entries
	for(var/datum/customizer_entry/entry as anything in customizer_entries)
		var/datum/customizer_choice/customizer_choice = CUSTOMIZER_CHOICE(entry.customizer_choice_type)
		customizer_choice.validate_entry(src, entry)

/// We dont associate the entries just to be safer for save/load, so we can't lookup easily and we do this.
/datum/preferences/proc/get_customizer_entry_for_customizer_type(customizer_type)
	for(var/datum/customizer_entry/entry as anything in customizer_entries)
		if(entry.customizer_type == customizer_type)
			return entry

/// Inactive saved settings must never create or modify the current character's organs.
/datum/preferences/proc/get_enabled_customizer_entries()
	var/list/entries = list()
	var/list/active = get_customizers()
	for(var/datum/customizer_entry/entry as anything in customizer_entries)
		if(entry.disabled || !(entry.customizer_type in active))
			continue
		var/datum/customizer/customizer = CUSTOMIZER(entry.customizer_type)
		if(customizer.is_allowed(src))
			entries += entry
	return entries

/// Gets an associative list of organ slots to organ dna created from organ customization
/datum/preferences/proc/get_organ_dna_list()
	var/list/organ_list = list()
	for(var/datum/customizer_entry/entry as anything in get_enabled_customizer_entries())
		var/datum/customizer_choice/customizer_choice = CUSTOMIZER_CHOICE(entry.customizer_choice_type)
		var/datum/organ_dna/dna = customizer_choice.create_organ_dna(entry, src)
		if(!dna)
			continue
		organ_list[customizer_choice.get_organ_slot()] = dna

	return organ_list

/datum/preferences/proc/customize_organ(obj/item/organ/organ)
	for(var/datum/customizer_entry/entry as anything in get_enabled_customizer_entries())
		var/datum/customizer_choice/customizer_choice = CUSTOMIZER_CHOICE(entry.customizer_choice_type)
		if(!(customizer_choice.get_organ_slot() == organ.slot))
			continue
		customizer_choice.customize_organ(organ, entry)

/datum/preferences/proc/apply_customizers_to_character(mob/living/carbon/human/human)
	for(var/datum/customizer_entry/entry as anything in get_enabled_customizer_entries())
		var/datum/customizer_choice/customizer_choice = CUSTOMIZER_CHOICE(entry.customizer_choice_type)
		customizer_choice.apply_customizer_to_character(human, src, entry)

/// Dialogs can outlive the character slot, species or body they were opened for.
/datum/preferences/proc/can_edit_customizer_entry(datum/customizer/customizer, datum/customizer_entry/entry)
	if(!customizer || !entry || !pref_species)
		return FALSE
	if(!(customizer.type in get_customizers()) || !customizer.is_allowed(src))
		return FALSE
	if(entry.customizer_type != customizer.type || !(entry in customizer_entries))
		return FALSE
	return entry.customizer_choice_type in customizer.customizer_choices

/datum/preferences/proc/reset_all_customizer_accessory_colors()
	for(var/datum/customizer_entry/entry as anything in customizer_entries)
		var/datum/customizer_choice/choice = CUSTOMIZER_CHOICE(entry.customizer_choice_type)
		choice.reset_accessory_colors(src, entry)

/datum/preferences/proc/randomize_all_customizer_accessories()
	for(var/datum/customizer_entry/entry as anything in customizer_entries)
		var/datum/customizer_choice/choice = CUSTOMIZER_CHOICE(entry.customizer_choice_type)
		choice.randomize_entry(entry, src)

/datum/preferences/proc/get_hair_color()
	var/datum/customizer_entry/hair/entry = get_customizer_entry_of_type(/datum/customizer_entry/hair)
	if(entry)
		return entry.hair_color
	else
		return "FFFFFF"

/datum/preferences/proc/get_facial_hair_color()
	var/datum/customizer_entry/hair/entry = get_customizer_entry_of_type(/datum/customizer_entry/hair/facial)
	if(entry)
		return entry.hair_color
	else
		return "FFFFFF"

/datum/preferences/proc/get_eye_color()
	var/datum/customizer_entry/organ/eyes/entry = get_customizer_entry_of_type(/datum/customizer_entry/organ/eyes)
	if(entry)
		return entry.eye_color
	else
		return "FFFFFF"

/datum/preferences/proc/get_chest_color()
	var/list/zone_list = body_markings[BODY_ZONE_CHEST]
	if(!zone_list)
		return null
	for(var/marking_name in zone_list)
		var/datum/body_marking/marking = GLOB.body_markings[marking_name]
		if(!marking.covers_chest)
			continue
		var/marking_color = zone_list[marking_name]
		return marking_color
	return null

/datum/preferences/proc/get_customizer_entry_of_type(entry_type)
	for(var/datum/customizer_entry/entry as anything in customizer_entries)
		if(entry.type == entry_type)
			return entry
	return null

/datum/preferences/proc/genderize_customizer_entries()
	customizer_entries = SANITIZE_LIST(customizer_entries)
	var/list/customizers = get_customizers(TRUE)

	/// Check if we have any missing customizer entries
	for(var/datum/customizer/customizer_type as anything in customizers)
		if(customizer_type.gender_enabled == null)
			continue
		for(var/datum/customizer_entry/entry as anything in customizer_entries)
			if(entry.customizer_type != customizer_type)
				continue
			if(customizer_type.gender_enabled == read_preference(/datum/preference/choiced/body_type))
				entry.disabled = FALSE
			else
				entry.disabled = TRUE
			break
