/// Who your character is
/datum/preference_group/identity
	category = "Identity"
	name = "Identity"
	icon = "user"
	entry_order = list(
		/datum/preference/text/name/character,
		/datum/preference/text/name/nickname,
		/datum/preference/color/bare/nickname,
		/datum/preference/choiced/listed/pronouns,
		/datum/preference/choiced/by_species/age,
		/datum/preference/choiced/body_type,
		/datum/preference/choiced/listed/dominant_hand,
		/datum/preference/toggle/unrevivable,
	)

/// What the chosen species lets you pick. The species itself is /datum/preferences/var/pref_species, changed through choose_species()
/datum/preference_group/species
	category = "Identity"
	name = "Species"
	icon = "paw"
	entry_order = list(
		/datum/preference/choiced/by_species/title,
		/datum/preference/choiced/by_species/bonus,
	)

/// A name that passes reject_bad_name()
/datum/preference/text/name
	abstract_type = /datum/preference/text/name
	savefile_identifier = PREFERENCE_CHARACTER
	max_length = MAX_NAME_LEN
	group = /datum/preference_group/identity
	refusal = "Invalid name. It should be at least 2 characters long and may only contain the characters A-Z, a-z, -, ', . and ,."

/datum/preference/text/name/deserialize(input)
	return istext(input) ? reject_bad_name(input) : input

/// The name your character spawns with. The savefile lists slots by this key
/datum/preference/text/name/character
	savefile_key = "real_name"
	priority = 2
	name = "Name"
	desc = "The name your character spawns with, unless someone in the round already has it."
	random_action = "random_name"

/datum/preference/text/name/character/create_default_value(datum/preferences/prefs)
	return prefs.pref_species.random_name(prefs.read_preference(/datum/preference/choiced/body_type), 1)

/datum/preference/text/name/character/is_accessible(datum/preferences/prefs)
	return !prefs.parent || !check_nameban(prefs.parent.ckey)

/// The word that is highlighted for you when others say it
/datum/preference/text/name/nickname
	savefile_key = "nickname"
	default_value = "Please Change Me"
	name = "Nickname"
	desc = "When someone says this name, it is highlighted for you in chat."

/// Colour nicknames are highlighted in
/datum/preference/color/bare/nickname
	savefile_key = "highlight_color"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = "ff0000"
	group = /datum/preference_group/identity
	name = "Nickname Color"
	desc = "The color your nickname is highlighted in."
	refusal = "That color is too dark to read in chat."

/datum/preference/color/bare/nickname/is_valid(value)
	if(!..())
		return FALSE
	var/list/channels = rgb2num("#[value]")
	return max(channels) + min(channels) >= 30

/// How others refer to your character
/datum/preference/choiced/listed/pronouns
	savefile_key = "pronouns"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = HE_HIM
	group = /datum/preference_group/identity
	name = "Pronouns"
	desc = "How others refer to your character, and which cut of clothes some classes give them. Changing this resets your classes."

/datum/preference/choiced/listed/pronouns/get_choices()
	return GLOB.pronouns_list

/datum/preference/choiced/listed/pronouns/change_from_ui(datum/preferences/prefs, value)
	if(value == prefs.read_preference(type))
		return FALSE
	. = ..()
	if(.)
		prefs.write_preference(/datum/preference/choiced/listed/match_gender, prefs.read_preference(/datum/preference/choiced/listed/match_gender))
		prefs.reset_classes_and_tell()

/// A choice whose options come from the chosen species. A value the species lacks becomes its first option
/datum/preference/choiced/by_species
	abstract_type = /datum/preference/choiced/by_species
	savefile_identifier = PREFERENCE_CHARACTER

/// Returns the species' valid values, mapped to their labels
/datum/preference/choiced/by_species/proc/get_species_choices(datum/species/species)
	CRASH("get_species_choices() is not implemented on [type]")

/datum/preference/choiced/by_species/is_valid(value)
	return istext(value)

/datum/preference/choiced/by_species/fit_value(datum/preferences/prefs, value)
	var/list/species_choices = get_species_choices(prefs.pref_species)
	return (value in species_choices) ? value : species_choices[1]

/datum/preference/choiced/by_species/is_accessible(datum/preferences/prefs)
	return length(get_species_choices(prefs.pref_species)) > 1

/datum/preference/choiced/by_species/change_from_ui(datum/preferences/prefs, value)
	if(!(value in get_species_choices(prefs.pref_species)))
		return FALSE
	return ..()

/datum/preference/choiced/by_species/compile_constant_data(datum/preferences/prefs)
	. = ..()
	var/list/species_choices = get_species_choices(prefs.pref_species)
	var/list/options = list()
	for(var/choice in species_choices)
		options += list(list("value" = choice, "name" = species_choices[choice]))
	.["options"] = options

/// How old your character is
/datum/preference/choiced/by_species/age
	savefile_key = "age"
	default_value = AGE_ADULT
	redraws_character = TRUE
	group = /datum/preference_group/identity
	name = "Age"
	desc = "Changing this resets your classes and picks a new hair color.\n\
		Adult: no bonus or penalty.\n\
		Middle-Aged: -1 SPD, +1 WIL, +1 FOR.\n\
		Old: -1 STR, -2 SPD, -1 PER, -2 CON, +3 INT, +1 FOR."

/datum/preference/choiced/by_species/age/get_species_choices(datum/species/species)
	var/list/ages = list()
	for(var/age in species.possible_ages)
		ages[age] = age
	return ages

/datum/preference/choiced/by_species/age/change_from_ui(datum/preferences/prefs, value)
	if(value == prefs.read_preference(type))
		return FALSE
	. = ..()
	if(!.)
		return
	var/datum/species/species = prefs.pref_species
	var/list/hairs = (value == AGE_OLD && (OLDGREY in species.species_traits)) ? species.get_oldhc_list() : species.get_hairc_list()
	prefs.hair_color = hairs[pick(hairs)]
	prefs.facial_hair_color = prefs.hair_color
	prefs.reset_classes_and_tell()

/// The name of your character's kind shown to others, for species that go by several
/datum/preference/choiced/by_species/title
	savefile_key = "selected_title"
	default_value = "None"
	group = /datum/preference_group/species
	name = "Species Title"
	desc = "What your character's kind is called. None uses the species' own name."

/datum/preference/choiced/by_species/title/get_species_choices(datum/species/species)
	var/list/titles = list("None" = "None")
	if(species.use_titles)
		for(var/title in species.race_titles)
			titles[title] = title
	return titles

/// The stat raised by a species that lets you choose one. Null until chosen
/datum/preference/choiced/by_species/bonus
	savefile_key = "race_bonus"
	group = /datum/preference_group/species
	name = "Species Bonus"
	desc = "The stat your species raises. You get no bonus until you pick one."

/datum/preference/choiced/by_species/bonus/get_species_choices(datum/species/species)
	var/list/bonuses = list()
	for(var/label in species.custom_selection)
		bonuses[species.custom_selection[label]] = label
	return bonuses

/datum/preference/choiced/by_species/bonus/is_valid(value)
	return isnull(value) || ..()

/datum/preference/choiced/by_species/bonus/fit_value(datum/preferences/prefs, value)
	return (value in get_species_choices(prefs.pref_species)) ? value : null

/// Whether your character uses the masculine or the feminine sprites
/datum/preference/choiced/body_type
	savefile_key = "gender"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = MALE
	redraws_character = TRUE
	choices = list("male" = "Masculine", "female" = "Feminine")
	group = /datum/preference_group/identity
	name = "Body Type"
	desc = "Which sprites your character uses. Changing this turns the matching body parts on and the others off."

/datum/preference/choiced/body_type/is_accessible(datum/preferences/prefs)
	return !(AGENDER in prefs.pref_species.species_traits)

/datum/preference/choiced/body_type/change_from_ui(datum/preferences/prefs, value)
	if(value == prefs.read_preference(type))
		return FALSE
	. = ..()
	if(.)
		prefs.genderize_customizer_entries()

/// The hand your character favours, 1 for left and 2 for right
/datum/preference/choiced/listed/dominant_hand
	savefile_key = "domhand"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = 2
	group = /datum/preference_group/identity
	name = "Dominant Hand"
	desc = "The hand your character is better with."

/datum/preference/choiced/listed/dominant_hand/get_choices()
	return list(1, 2)

/datum/preference/choiced/listed/dominant_hand/get_choice_name(choice)
	return choice == 1 ? "Left" : "Right"

/// Clears the class choices and says so in chat
/datum/preferences/proc/reset_classes_and_tell()
	ResetJobs()
	to_chat(parent, span_warning("Classes reset."))

/// Species, origins and patrons with their descriptions, for the pickers of the Character tab. The same for every player, and too long to send whenever the window opens
/datum/asset/json/character_options
	name = "character_options"

/datum/asset/json/character_options/generate()
	return list(
		"species" = compile_species_options(),
		"origins" = compile_origin_options(),
		"patrons" = compile_patron_options(),
	)

/// Returns the playable species with their descriptions, sorted by name
/proc/compile_species_options()
	var/list/options = list()
	for(var/species_name in sortList(get_selectable_species()))
		var/species_type = GLOB.species_list[species_name]
		var/datum/species/species = new species_type
		options += list(list(
			"value" = species_name,
			"name" = species_name,
			"desc" = species.desc,
			"details" = species.expanded_desc,
		))
	return options

/// Returns the names of the playable species this player may not pick, as they are for donators
/datum/preferences/proc/get_locked_species()
	var/patreon_level = parent ? parent.patreonlevel() : 0
	var/list/locked = list()
	for(var/species_name in get_selectable_species())
		var/datum/species/species_type = GLOB.species_list[species_name]
		if(initial(species_type.patreon_req) > patreon_level)
			locked += species_name
	return locked

/// Changes the species from the preferences window, which resets the character's looks, name and classes. Returns whether it changed
/datum/preferences/proc/choose_species(species_name)
	if(species_name == pref_species.name || !(species_name in get_selectable_species()))
		return FALSE
	var/species_type = GLOB.species_list[species_name]
	var/datum/species/species = new species_type
	if(species.patreon_req > (parent ? parent.patreonlevel() : 0))
		return FALSE
	set_new_race(species)
	to_chat(parent, span_warning("Classes reset."))
	return TRUE

/// Gives the character TRAIT_DNR at spawn
/datum/preference/toggle/unrevivable
	savefile_key = "dnr"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = FALSE
	group = /datum/preference_group/identity
	name = "Unrevivable"
	desc = "Your character can't be brought back to life after dying."
