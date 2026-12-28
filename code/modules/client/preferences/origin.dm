/// Languages a character may know besides those of their species and origin
GLOBAL_LIST_INIT(selectable_languages, list(
	/datum/language/elvish,
	/datum/language/dwarvish,
	/datum/language/orcish,
	/datum/language/hellspeak,
	/datum/language/draconic,
	/datum/language/celestial,
	/datum/language/canilunzt,
	/datum/language/grenzelhoftian,
	/datum/language/kazengunese,
	/datum/language/etruscan,
	/datum/language/gronnic,
	/datum/language/hammerholdian,
	/datum/language/otavan,
	/datum/language/aavnic,
	/datum/language/merar,
	/datum/language/thievescant/signlanguage,
	/datum/language/abyssal,
))

/// The language your character picks up. The origin and the patron have pickers of their own instead of rows
/datum/preference_group/language
	category = "Origin"
	name = "Language"

/// Typepath of the /datum/origin your character comes from, looked up in GLOB.origins. Null until chosen
/datum/preference/origin
	savefile_key = "origin"
	savefile_identifier = PREFERENCE_CHARACTER

/// Older saves hold the origin itself, which preferences_json_decode() returns as the datum
/datum/preference/origin/deserialize(input)
	if(istext(input))
		return text2path(input)
	return preferences_typepath_or_null(input)

/datum/preference/origin/is_valid(value)
	return isnull(value) || (value in GLOB.origins)

/// Typepath of the /datum/patron your character worships, looked up in GLOB.patronlist. The faith is the patron's
/datum/preference/patron
	savefile_key = "selected_patron"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = /datum/patron/divine/astrata
	redraws_character = TRUE

/datum/preference/patron/deserialize(input)
	return istext(input) ? text2path(input) : input

/datum/preference/patron/is_valid(value)
	if(!ispath(value, /datum/patron))
		return FALSE
	var/datum/patron/patron = GLOB.patronlist[value]
	return patron && !patron.disabled_patron

/// Typepath of an extra language, or "None". Unused while the origin brings a language of its own
/datum/preference/choiced/by_species/language
	savefile_key = "extra_language"
	default_value = "None"
	group = /datum/preference_group/language
	name = "Extra Language"
	desc = "A language your character knows besides those of their species."

/datum/preference/choiced/by_species/language/deserialize(input)
	return istext(input) ? (text2path(input) || input) : input

/datum/preference/choiced/by_species/language/is_valid(value)
	return value == default_value || (value in GLOB.selectable_languages)

/datum/preference/choiced/by_species/language/get_species_choices(datum/species/species)
	var/list/languages = list("None" = "None")
	for(var/datum/language/language as anything in GLOB.selectable_languages - species.languages)
		languages[language] = initial(language.name)
	return languages

/datum/preference/choiced/by_species/language/change_from_ui(datum/preferences/prefs, value)
	return ..(prefs, deserialize(value))

/// Returns the languages the species does not already know, by name, for the virtues and quirks that teach one. Leaves out those already chosen
/datum/preferences/proc/get_language_choices(list/chosen)
	var/list/choices = list()
	for(var/language in GLOB.selectable_languages - chosen)
		if(language in pref_species.languages)
			continue
		var/datum/language/a_language = language
		choices[initial(a_language.name)] = language
	return choices

/// Returns every origin with its place on the map, for the preferences window
/datum/preferences/proc/compile_origin_options()
	var/list/options = list()
	for(var/origin_type in GLOB.origins)
		var/datum/origin/origin = GLOB.origins[origin_type]
		var/datum/language/language = origin.origin_language
		var/list/traits = list()
		for(var/trait in origin.origin_traits)
			traits += list(list("name" = trait, "desc" = GLOB.roguetraits[trait]))
		options += list(list(
			"value" = "[origin_type]",
			"name" = origin.name,
			"desc" = origin.desc,
			"short_desc" = origin.short_desc,
			"map_x" = origin.map_x,
			"map_y" = origin.map_y,
			"language" = language && initial(language.name),
			"traits" = traits,
		))
	return options

/// Returns the patrons players may pick with their descriptions, grouped by faith
/datum/preferences/proc/compile_patron_options()
	var/list/options = list()
	for(var/faith_type in GLOB.preference_faiths)
		var/datum/faith/faith = GLOB.preference_faiths[faith_type]
		var/faith_text = "<b>[faith.name]</b><br>[faith.desc]<br><br><b>Likely worshippers:</b> [faith.worshippers]"
		for(var/patron_type in GLOB.patrons_by_faith[faith_type])
			var/datum/patron/patron = GLOB.patronlist[patron_type]
			if(!patron.name || patron.disabled_patron)
				continue
			options += list(list(
				"value" = "[patron_type]",
				"name" = patron.name,
				"group" = faith.name,
				"desc" = "<b>[patron.name]</b><br><i>[patron.domain]</i><br><br>[patron.desc]<br><br>\
					<b>Likely worshippers:</b> [patron.worshippers]<br><b>Virtues:</b> [patron.virtues]<br><b>Sins:</b> [patron.sins]",
				"details" = faith_text,
			))
	return options

/// Changes the origin from the preferences window. Returns whether it changed
/datum/preferences/proc/choose_origin(origin_name)
	var/origin_type = text2path(origin_name)
	if(!(origin_type in GLOB.origins) || origin_type == read_preference(/datum/preference/origin))
		return FALSE
	return write_preference(/datum/preference/origin, origin_type)

/// Changes the patron from the preferences window. Returns whether it changed
/datum/preferences/proc/choose_patron(patron_name)
	var/patron_type = text2path(patron_name)
	var/datum/patron/patron = GLOB.patronlist[patron_type]
	if(!patron?.name || !(patron.associated_faith in GLOB.preference_faiths) || patron_type == read_preference(/datum/preference/patron))
		return FALSE
	return write_preference(/datum/preference/patron, patron_type)
