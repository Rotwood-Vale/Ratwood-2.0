/// Who you are while you play a familiar. The type has a picker instead of a row
/datum/preference_group/familiar
	category = "Familiar"
	name = "Familiar"
	entry_order = list(
		/datum/preference/text/name/familiar,
		/datum/preference/choiced/form_pronouns/familiar,
		/datum/preference/text/profile/familiar_link/headshot,
		/datum/preference/text/profile/familiar_link/extra,
	)

/// The texts others read when they examine the familiar closer
/datum/preference_group/familiar_flavor_text
	category = "Familiar"
	name = "Flavor Text"

/// Name of the familiar, empty until chosen
/datum/preference/text/name/familiar
	savefile_key = "familiar_name"
	default_value = ""
	group = /datum/preference_group/familiar
	name = "Name"

/datum/preference/text/name/familiar/deserialize(input)
	return input == "" ? "" : ..()

/// Pronouns of the familiar
/datum/preference/choiced/form_pronouns/familiar
	savefile_key = "familiar_pronouns"
	default_value = THEY_THEM
	group = /datum/preference_group/familiar

/// Typepath of the familiar, one of GLOB.familiar_display_names. Null until chosen
/datum/preference/familiar_type
	savefile_key = "familiar_specie"
	savefile_identifier = PREFERENCE_CHARACTER

/datum/preference/familiar_type/deserialize(input)
	return istext(input) ? text2path(input) : input

/datum/preference/familiar_type/is_valid(value)
	return isnull(value) || (value in GLOB.familiar_display_names)

/// A direct link to a file others see on the familiar
/datum/preference/text/profile/familiar_link
	abstract_type = /datum/preference/text/profile/familiar_link
	max_length = 300
	group = /datum/preference_group/familiar
	/// The file types it may link to
	var/list/extensions = list("jpg", "png", "jpeg")

/datum/preference/text/profile/familiar_link/change_from_ui(datum/preferences/prefs, value)
	if(value && !valid_headshot_link(prefs.parent, value, FALSE, extensions))
		return FALSE
	. = ..()
	if(. && value)
		log_game("[key_name(prefs.parent)] has set their [savefile_key] to '[value]'.")

/// Picture of the familiar
/datum/preference/text/profile/familiar_link/headshot
	savefile_key = "familiar_headshot_link"
	name = "Headshot"
	desc = "A direct https link to a picture, shown at 325x325 pixels. Keep it relatively SFW, and use no real life photos or unserious images."

/// Picture, video or sound under the familiar's texts
/datum/preference/text/profile/familiar_link/extra
	savefile_key = "familiar_ooc_extra_link"
	extensions = list("jpg", "jpeg", "png", "gif", "mp4", "mp3")
	name = "Flavor Text Extra"
	desc = "A direct https link to a picture, video or sound, shown under your familiar's texts. Abusing it will get you banned."

/// Returns the HTML that shows the linked file, or nothing if the link is not allowed
/datum/preference/text/profile/familiar_link/extra/proc/get_html(link)
	if(!valid_headshot_link(null, link, TRUE, extensions))
		return ""
	var/list/parts = splittext(link, ".")
	switch(parts[length(parts)])
		if("mp4")
			return "<div align='center'><br><video width='288' height='288' controls><source src='[link]' type='video/mp4'></video></div>"
		if("mp3")
			return "<div align='center'><br><audio controls><source src='[link]' type='audio/mp3'>Your browser does not support the audio element.</audio></div>"
	return "<div align='center'><br><img src='[link]'/></div>"

/// Description of the familiar
/datum/preference/text/profile/long/flavor_text/familiar
	savefile_key = "familiar_flavortext"
	group = /datum/preference_group/familiar_flavor_text

/// OOC notes for the familiar
/datum/preference/text/profile/long/ooc_notes/familiar
	savefile_key = "familiar_ooc_notes"
	group = /datum/preference_group/familiar_flavor_text

/// The kinds of familiar. The same for everyone, so clients keep it as a file
/datum/asset/json/familiar_options
	name = "familiar_options"

/datum/asset/json/familiar_options/generate()
	var/list/options = list()
	for(var/mob/living/simple_animal/pet/familiar/familiar_type as anything in GLOB.familiar_display_names)
		options += list(list(
			"value" = "[familiar_type]",
			"name" = GLOB.familiar_display_names[familiar_type],
			"desc" = "<b>[GLOB.familiar_display_names[familiar_type]]</b><br>[GLOB.familiar_lore_blurbs[familiar_type]]",
			"image" = list("icon" = "[initial(familiar_type.icon)]", "icon_state" = initial(familiar_type.icon_state)),
		))
	return options
