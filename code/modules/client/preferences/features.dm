/// The styles of every feature with their pictures, the pictures of markings, and the choices of every descriptor. The same for everyone and too long to send whenever the preferences window opens, so clients keep it as a file
/datum/asset/json/feature_options
	name = "feature_options"

/datum/asset/json/feature_options/generate()
	var/list/styles = list()
	for(var/choice_type in GLOB.customizer_choices)
		var/datum/customizer_choice/choice = CUSTOMIZER_CHOICE(choice_type)
		if(length(choice.sprite_accessories) < 2)
			continue
		var/shows_pictures = istype(choice, /datum/customizer_choice/bodypart_feature/hair)
		var/datum/customizer_choice/organ/organ_choice = choice
		var/tile_area = istype(organ_choice) ? organ_choice.tile_area : null
		var/list/options = list()
		for(var/accessory_type in choice.sprite_accessories)
			var/datum/sprite_accessory/accessory = SPRITE_ACCESSORY(accessory_type)
			var/list/option = list("value" = accessory_type, "name" = accessory.name)
			if(shows_pictures && accessory.icon_state)
				option["image"] = list("icon" = "[accessory.icon]", "icon_state" = accessory.icon_state)
			if(tile_area)
				option["picture"] = compile_accessory_picture(accessory, tile_area)
			options += list(option)
		styles["[choice_type]"] = options
	var/list/descriptors = list()
	for(var/choice_type in GLOB.descriptor_choices)
		var/datum/descriptor_choice/choice = DESCRIPTOR_CHOICE(choice_type)
		var/list/options = list()
		for(var/descriptor_type in choice.descriptors)
			var/datum/mob_descriptor/descriptor = MOB_DESCRIPTOR(descriptor_type)
			options += list(list("value" = descriptor_type, "name" = descriptor.name))
		descriptors["[choice_type]"] = options
	var/list/markings = list()
	for(var/name in GLOB.body_markings)
		var/datum/body_marking/marking = GLOB.body_markings[name]
		var/list/zones = list()
		for(var/zone in GLOB.marking_zones)
			if(!(name in GLOB.body_markings_per_limb[zone]))
				continue
			var/state = "[marking.icon_state]_[zone]"
			var/is_gendered = marking.gendered && (!marking.gender_only_chest || zone == BODY_ZONE_CHEST)
			zones[zone] = is_gendered ? list("m" = "[state]_m", "f" = "[state]_f") : list("m" = state, "f" = state)
		markings[name] = list("icon" = "[marking.icon]", "zones" = zones) + get_icon_dimensions(marking.icon)
	var/list/marking_sets = list()
	for(var/name in GLOB.body_marking_sets)
		var/datum/body_marking_set/marking_set = GLOB.body_marking_sets[name]
		var/list/set_markings = list()
		for(var/marking_type in marking_set.body_marking_list)
			var/datum/body_marking/marking = GLOB.body_markings_by_type[marking_type]
			set_markings += marking.name
		marking_sets[name] = set_markings
	return list("styles" = styles, "descriptors" = descriptors, "markings" = markings, "marking_sets" = marking_sets)

/// Returns the icon states an accessory is made of, from the back to the front, and where they go. Null if it draws nothing. generate_icon_state() puts them together the same way in the game
/proc/compile_accessory_picture(datum/sprite_accessory/accessory, tile_area)
	if(!accessory.icon || !accessory.icon_state)
		return null
	var/list/layers = list()
	for(var/layer in sortTim(accessory.relevant_layers?.Copy() || list(accessory.layer), GLOBAL_PROC_REF(cmp_numeric_dsc)))
		var/state = accessory.relevant_layers ? "[accessory.icon_state]_[accessory.get_layer_suffix(layer)]" : accessory.icon_state
		var/is_behind = layer > BODYPARTS_LAYER
		for(var/index in 1 to accessory.color_keys)
			var/color_state = accessory.color_keys == 1 ? state : "[state]_[index]"
			if(icon_exists(accessory.icon, color_state))
				layers += list(list("icon_state" = color_state, "color" = accessory.color_disabled ? 0 : index, "behind" = is_behind))
		if(accessory.extra_state && icon_exists(accessory.icon, "[state]_extra"))
			layers += list(list("icon_state" = "[state]_extra", "color" = 0, "behind" = is_behind))
	return list(
		"icon" = "[accessory.icon]",
		"area" = tile_area,
		"x" = accessory.pixel_x,
		"y" = accessory.pixel_y,
		"layers" = layers,
	) + get_icon_dimensions(accessory.icon)

/// Draws the character from one side for the pictures of its features: without the one of the given choice or, without a choice, in underwear for markings. Sent as feature_guide
/datum/preferences/proc/draw_body_guide(feature, dir, datum/customizer_choice/organ/choice)
	if(choice ? (!istype(choice) || !choice.tile_area) : feature != "markings")
		return
	var/mob/living/carbon/human/dummy/mannequin = generate_or_wait_for_human_dummy(DUMMY_HUMAN_SLOT_PREFERENCES)
	copy_to(mannequin, FALSE, TRUE, TRUE)
	mannequin.setDir(SOUTH)
	var/list/removed_slots
	if(choice)
		removed_slots = list(choice.organ_slot)
		mannequin.equip_to_slot_or_del(new /obj/item/clothing/suit/roguetown/shirt/undershirt(mannequin), SLOT_SHIRT)
		mannequin.equip_to_slot_or_del(new /obj/item/clothing/under/roguetown/tights(mannequin), SLOT_PANTS)
	else
		removed_slots = list(ORGAN_SLOT_PENIS, ORGAN_SLOT_TESTICLES, ORGAN_SLOT_BREASTS, ORGAN_SLOT_VAGINA, ORGAN_SLOT_BELLY)
		mannequin.remove_all_bodypart_features()
		for(var/obj/item/bodypart/bodypart as anything in mannequin.bodyparts)
			bodypart.markings = null
			bodypart.aux_markings = null
		var/datum/bodypart_feature/underwear/underwear = new
		underwear.set_accessory_type(/datum/sprite_accessory/underwear/briefs, "#FFFFFF", mannequin)
		mannequin.add_bodypart_feature(underwear)
	for(var/slot in removed_slots)
		qdel(mannequin.getorganslot(slot))
	mannequin.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
	mannequin.process_pending_icon_updates()
	CHECK_TICK
	var/icon/picture = getFlatIcon(mannequin, dir, no_anim = TRUE)
	var/is_female = mannequin.gender == FEMALE
	var/list/offset
	switch(choice?.tile_area)
		if(FEATURE_TILE_HEAD)
			offset = mannequin.dna.species.offset_features[is_female ? OFFSET_FACE_F : OFFSET_FACE]
		if(FEATURE_TILE_BACK)
			offset = mannequin.dna.species.offset_features[is_female ? OFFSET_BACK_F : OFFSET_BACK]
		if(FEATURE_TILE_TAIL)
			offset = mannequin.dna.species.offset_features[is_female ? OFFSET_UNDIES_F : OFFSET_UNDIES]
	if(offset)
		picture.Crop(1 + offset[1], 1 + offset[2], 32 + offset[1], 32 + offset[2])
	unset_busy_human_dummy(DUMMY_HUMAN_SLOT_PREFERENCES)
	feature_guide = list("feature" = feature, "dir" = dir, "bare" = icon2base64(picture), "gender" = is_female ? "f" : "m")
	update_preference_windows()

/// Returns one setting of the Features category for the preferences window. kind is one the windows can draw, "style" for a sprite picked from feature_options, or "details" for hair_details.dm
/proc/feature_control(key, name, kind, value, list/extra = list())
	return list("key" = key, "name" = name, "kind" = kind, "value" = value) + extra

/// Turns a list of values by name into the options of a "choiced" setting
/proc/compile_named_options(list/named_values)
	var/list/options = list()
	for(var/name in named_values)
		options += list(list("value" = named_values[name], "name" = name))
	return options

/// Returns the settings of a gradient on hair or wings: its shape and, unless that is none, its color
/proc/gradient_controls(key, name, gradient_type, color_key, color)
	. = list(feature_control(key, name, "choiced", gradient_type, list("options" = compile_named_options(hair_gradient_name_to_type_list()))))
	if(gradient_type != /datum/hair_gradient/none)
		. += list(feature_control(color_key, "[name] Color", "color", color))

/// Returns the switch between standard and taur sprites of an organ, for characters with a taur body
/datum/preferences/proc/genital_sprite_controls(slot)
	if(!uses_taur_genital_sprites(read_preference(/datum/preference/choiced/by_species/taur)))
		return list()
	var/static/list/sprite_types = list("Taur" = "taur", "Standard" = "standard")
	return list(feature_control("sprite_type", "Sprites", "choiced", features["standard_[slot]"] ? "standard" : "taur", list("options" = compile_named_options(sprite_types))))

/// Marks the character as unsaved after a change outside write_preference(), and refreshes the preferences windows and the character view
/datum/preferences/proc/on_character_changed(redraw = TRUE)
	character_unsaved = TRUE
	class_page = null
	if(redraw)
		queue_window_preview()
	update_preference_windows()

/// Returns a color typed or picked in a window as "#rrggbb", or null if it is not one. Nearly black ones are made lighter, except the setting's default color
/datum/preferences/proc/read_window_color(value, default_color, any_brightness)
	var/static/regex/hex_color = regex(@"^#[0-9a-f]{6}$", "i")
	if(!istext(value) || !hex_color.Find(value))
		to_chat(parent, span_warning("That color can't be used."))
		return null
	value = lowertext(value)
	if(any_brightness || value == default_color)
		return value
	return "#[limit_color(parent, value)]"

/// Returns what the Features category shows: features and markings
/datum/preferences/proc/compile_feature_page()
	return list(
		"features" = compile_features(),
		"markings" = compile_markings(),
	)

/// Returns what the Description category shows: descriptors and brands
/datum/preferences/proc/compile_description_page()
	return list(
		"descriptors" = compile_descriptors(),
		"brands" = compile_pref_brands(),
		"preview" = compile_descriptor_preview(),
	)

/// Returns the features of this character's body, each with its settings while it is on
/datum/preferences/proc/compile_features()
	var/list/compiled = list()
	for(var/customizer_type in get_customizers())
		var/datum/customizer/customizer = CUSTOMIZER(customizer_type)
		var/datum/customizer_entry/entry = get_customizer_entry_for_customizer_type(customizer_type)
		if(!can_edit_customizer_entry(customizer, entry))
			continue
		var/list/controls = list()
		if(!entry.disabled)
			if(length(customizer.customizer_choices) > 1)
				var/list/kinds = list()
				for(var/choice_type in customizer.customizer_choices)
					var/datum/customizer_choice/kind = CUSTOMIZER_CHOICE(choice_type)
					kinds += list(list("value" = choice_type, "name" = kind.name))
				controls += list(feature_control("choice", "Type", "choiced", entry.customizer_choice_type, list("options" = kinds)))
			var/datum/customizer_choice/choice = CUSTOMIZER_CHOICE(entry.customizer_choice_type)
			controls += choice.get_controls(src, entry)
		compiled += list(list(
			"type" = customizer_type,
			"name" = customizer.name,
			"enabled" = !entry.disabled,
			"can_disable" = customizer.allows_disabling,
			"choice" = entry.customizer_choice_type,
			"controls" = controls,
		))
	return compiled

/// Returns the names of the features compile_features() lists, by type, for the search
/datum/preferences/proc/compile_feature_names()
	var/list/names = list()
	for(var/customizer_type in get_customizers())
		var/datum/customizer/customizer = CUSTOMIZER(customizer_type)
		if(can_edit_customizer_entry(customizer, get_customizer_entry_for_customizer_type(customizer_type)))
			names["[customizer_type]"] = customizer.name
	return names

/// Changes one setting of a feature from the preferences window: "enabled", "choice" for its type, or a key from get_controls(). Returns whether anything changed
/datum/preferences/proc/change_feature(feature, key, value)
	var/customizer_type = text2path(feature)
	var/datum/customizer_entry/entry = get_customizer_entry_for_customizer_type(customizer_type)
	var/datum/customizer/customizer = CUSTOMIZER(customizer_type)
	if(!can_edit_customizer_entry(customizer, entry))
		return FALSE
	if(key == "enabled")
		if(!customizer.allows_disabling)
			return FALSE
		entry.disabled = !value
		on_character_changed()
		return TRUE
	if(entry.disabled)
		return FALSE
	if(key == "choice")
		var/choice_type = text2path("[value]")
		if(choice_type == entry.customizer_choice_type || !(choice_type in customizer.customizer_choices))
			return FALSE
		var/datum/customizer_entry/replacement = customizer.create_customizer_entry(src, choice_type)
		customizer_entries -= entry
		customizer_entries += replacement
		on_character_changed()
		return TRUE
	var/datum/customizer_choice/choice = CUSTOMIZER_CHOICE(entry.customizer_choice_type)
	return choice.change_control(src, entry, key, value)
