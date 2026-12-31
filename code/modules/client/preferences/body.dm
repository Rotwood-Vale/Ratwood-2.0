/// The shape and skin of your character
/datum/preference_group/body
	category = "Body"
	name = "Body"
	icon = "person"
	entry_order = list(
		/datum/preference/choiced/by_species/skin_tone,
		/datum/preference/toggle/mutant_skin,
		/datum/preference/numeric/clamped/body_size,
		/datum/preference/choiced/by_species/taur,
	)

/// The colours other parts of the body follow
/datum/preference_group/body_colors
	category = "Body"
	name = "Mutant Colors"
	desc = "Markings and features take their default colors from these."
	icon = "palette"
	entry_order = list(
		/datum/preference/color/bare/body/mutant/first,
		/datum/preference/color/bare/body/mutant/second,
		/datum/preference/color/bare/body/mutant/third,
		/datum/preference/toggle/update_mutant_colors,
	)

/// Colours of a taur's lower body
/datum/preference_group/taur
	category = "Body"
	name = "Taur Body Colors"
	desc = "Used while your character has a taur body."
	icon = "horse"

/// The skin tone of species that pick one by name. Stored as its colour without "#"
/datum/preference/choiced/by_species/skin_tone
	savefile_key = "skin_tone"
	redraws_character = TRUE
	group = /datum/preference_group/body
	name = "Skin Tone"
	desc = "The color of your character's skin."

/datum/preference/choiced/by_species/skin_tone/get_species_choices(datum/species/species)
	var/list/skins = species.get_skin_list()
	var/list/tones = list()
	for(var/skin in skins)
		tones[skins[skin]] ||= skin
	return tones

/datum/preference/choiced/by_species/skin_tone/create_default_value(datum/preferences/prefs)
	return get_species_choices(prefs.pref_species)[1]

/datum/preference/choiced/by_species/skin_tone/is_accessible(datum/preferences/prefs)
	return prefs.pref_species.use_skintones && ..()

/datum/preference/choiced/by_species/skin_tone/change_from_ui(datum/preferences/prefs, value)
	. = ..()
	if(.)
		prefs.try_update_mutant_colors()

/datum/preference/choiced/by_species/skin_tone/compile_constant_data(datum/preferences/prefs)
	. = ..()
	.["name"] = prefs.pref_species.skin_tone_wording

/// Whether the first mutant colour is used as the skin colour instead of the skin tone
/datum/preference/toggle/mutant_skin
	savefile_key = "mutant_skin"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = FALSE
	redraws_character = TRUE
	group = /datum/preference_group/body
	name = "Mutant Skintone"
	desc = "Uses the first mutant color for your character's skin instead of the choice above."

/datum/preference/toggle/mutant_skin/fit_value(datum/preferences/prefs, value)
	return prefs.pref_species.mutant_skin_option && value

/datum/preference/toggle/mutant_skin/is_accessible(datum/preferences/prefs)
	return prefs.pref_species.use_skintones && prefs.pref_species.mutant_skin_option

/datum/preference/toggle/mutant_skin/change_from_ui(datum/preferences/prefs, value)
	. = ..()
	if(.)
		prefs.try_update_mutant_colors()

/// Size of your character's sprite, 1 for normal
/datum/preference/numeric/clamped/body_size
	savefile_key = "body_size"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = BODY_SIZE_NORMAL
	minimum = BODY_SIZE_MIN
	maximum = BODY_SIZE_MAX
	step = 0.001
	unit = "x"
	redraws_character = TRUE
	group = /datum/preference_group/body
	name = "Sprite Scale"
	desc = "How big your character is drawn. Anything but 1 may make it look distorted."

/// The taur lower body as a typepath, null for none. Stored as "None" then
/datum/preference/choiced/by_species/taur
	savefile_key = "taur_type"
	redraws_character = TRUE
	group = /datum/preference_group/body
	name = "Taur Body Type"
	desc = "Replaces your character's legs with an animal's body."

/datum/preference/choiced/by_species/taur/get_species_choices(datum/species/species)
	var/list/bodies = list()
	if(!species.forced_taur)
		bodies["None"] = "None"
	for(var/obj/item/bodypart/taur/body as anything in species.get_taur_list())
		bodies[body] = body::name
	return bodies

/datum/preference/choiced/by_species/taur/deserialize(input)
	if(input == "None")
		return null
	return istext(input) ? text2path(input) : input

/datum/preference/choiced/by_species/taur/serialize(value)
	return value || "None"

/datum/preference/choiced/by_species/taur/is_valid(value)
	return isnull(value) || ispath(value, /obj/item/bodypart/taur)

/datum/preference/choiced/by_species/taur/fit_value(datum/preferences/prefs, value)
	var/datum/species/species = prefs.pref_species
	var/list/bodies = species.get_taur_list()
	if(value in bodies)
		return value
	return species.forced_taur ? bodies[1] : null

/datum/preference/choiced/by_species/taur/change_from_ui(datum/preferences/prefs, value)
	return ..(prefs, serialize(deserialize(value)))

/// Returns whether a colour without "#" is too close to black to be picked for a body
/proc/is_too_dark_for_body(color)
	var/list/channels = rgb2num("#[color]")
	return max(channels) + min(channels) < 36

/// A colour of the character's body
/datum/preference/color/bare/body
	abstract_type = /datum/preference/color/bare/body
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = "ffffff"
	redraws_character = TRUE
	refusal = "That color is too dark, or not a color."

/datum/preference/color/bare/body/deserialize(input)
	. = ..()
	if(istext(.) && length(.) == 3)
		var/static/regex/digit = regex(".", "g")
		return digit.Replace(., "$0$0")

/datum/preference/color/bare/body/change_from_ui(datum/preferences/prefs, value)
	if(value)
		var/color = deserialize(value)
		if(is_valid(color) && is_too_dark_for_body(color))
			to_chat(prefs.parent, span_warning(refusal))
			return FALSE
	return ..()

/// A colour that markings and features can follow
/datum/preference/color/bare/body/mutant
	abstract_type = /datum/preference/color/bare/body/mutant
	group = /datum/preference_group/body_colors

/datum/preference/color/bare/body/mutant/is_accessible(datum/preferences/prefs)
	return prefs.has_mutant_colors()

/datum/preference/color/bare/body/mutant/change_from_ui(datum/preferences/prefs, value)
	. = ..()
	if(.)
		prefs.try_update_mutant_colors()

/// The first mutant colour, also the skin of species without skin tones
/datum/preference/color/bare/body/mutant/first
	savefile_key = "feature_mcolor"
	name = "Mutant Color #1"
	desc = "The main color of your character."

/// The second mutant colour
/datum/preference/color/bare/body/mutant/second
	savefile_key = "feature_mcolor2"
	name = "Mutant Color #2"
	desc = "The second color of your character."

/// The third mutant colour
/datum/preference/color/bare/body/mutant/third
	savefile_key = "feature_mcolor3"
	name = "Mutant Color #3"
	desc = "The third color of your character."

/// Whether changing a skin or mutant colour resets the colours of markings and features to follow it
/datum/preference/toggle/update_mutant_colors
	savefile_key = "update_mutant_colors"
	savefile_identifier = PREFERENCE_CHARACTER
	group = /datum/preference_group/body_colors
	name = "Update Feature Colors With Change"
	desc = "Changing your skin or a mutant color resets the colors of all your markings and features to match. Turn this off to keep colors you picked for them."

/datum/preference/toggle/update_mutant_colors/is_accessible(datum/preferences/prefs)
	return prefs.has_mutant_colors()

/// A colour of the taur body, for species that can have one
/datum/preference/color/bare/body/taur
	abstract_type = /datum/preference/color/bare/body/taur
	group = /datum/preference_group/taur

/datum/preference/color/bare/body/taur/is_accessible(datum/preferences/prefs)
	return !!length(prefs.pref_species.get_taur_list())

/// The main colour of the taur body
/datum/preference/color/bare/body/taur/base
	savefile_key = "taur_color"
	name = "Taur Color"
	desc = "The main color of the taur body."

/// The colour of the taur body's markings
/datum/preference/color/bare/body/taur/markings
	savefile_key = "taur_markings"
	name = "Taur Markings"
	desc = "The color of the taur body's markings."

/// The third colour of the taur body
/datum/preference/color/bare/body/taur/tertiary
	savefile_key = "taur_tertiary"
	name = "Taur Tertiary"
	desc = "The third color of the taur body, on bodies that have one."

/// Returns the features list a character's DNA gets, with the body settings filled in
/datum/preferences/proc/get_dna_features()
	var/list/dna_features = features.Copy()
	dna_features["mcolor"] = read_preference(/datum/preference/color/bare/body/mutant/first)
	dna_features["mcolor2"] = read_preference(/datum/preference/color/bare/body/mutant/second)
	dna_features["mcolor3"] = read_preference(/datum/preference/color/bare/body/mutant/third)
	if((MUTCOLORS in pref_species.species_traits) || (pref_species.mutant_skin_option && read_preference(/datum/preference/toggle/mutant_skin)))
		dna_features["skin_color"] = dna_features["mcolor"]
	else
		dna_features["skin_color"] = read_preference(/datum/preference/choiced/by_species/skin_tone)
	dna_features["body_size"] = read_preference(/datum/preference/numeric/clamped/body_size)
	return dna_features

/// Whether the chosen species uses mutant colors
/datum/preferences/proc/has_mutant_colors()
	return (MUTCOLORS in pref_species.species_traits) || (MUTCOLORS_PARTSONLY in pref_species.species_traits)
