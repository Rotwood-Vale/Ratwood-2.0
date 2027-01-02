/// How your character looks, shown when others examine them
/datum/preference_group/flavor_text
	category = "Flavor Text"
	name = "Flavor Text"
	entry_order = list(
		/datum/preference/text/profile/long/flavor_text,
		/datum/preference/text/profile/long/nsfw_flavor_text,
	)

/// What you want other players to know
/datum/preference_group/ooc_notes
	category = "Flavor Text"
	name = "OOC Notes"
	entry_order = list(
		/datum/preference/text/profile/long/ooc_notes,
		/datum/preference/text/profile/long/erp_preferences,
	)

/// What others may have heard about your character
/datum/preference_group/rumours
	category = "Flavor Text"
	name = "Rumours"
	entry_order = list(
		/datum/preference/text/profile/long/rumours,
		/datum/preference/text/profile/long/noble_gossip,
	)

/// The song others can play while they examine your character
/datum/preference_group/song
	category = "Flavor Text"
	name = "Song"
	desc = "Others can play this song while they examine your character. Abusing it will get you banned."
	entry_order = list(
		/datum/preference/text/profile/song_link,
		/datum/preference/text/profile/song_title,
		/datum/preference/text/profile/song_artist,
	)

/// Text others can read about your character, stored as it was typed. Encode it before showing it. Saves may hold text longer than max_length, which only limits what is typed
/datum/preference/text/profile
	abstract_type = /datum/preference/text/profile
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = ""
	refusal = "That is too long."

/datum/preference/text/profile/is_valid(value)
	return istext(value)

/datum/preference/text/profile/change_from_ui(datum/preferences/prefs, value)
	if(istext(value) && length_char(value) > max_length)
		to_chat(prefs.parent, span_warning(refusal))
		return FALSE
	return ..()

/// A text with a box of its own on the Flavor Text page
/datum/preference/text/profile/long
	abstract_type = /datum/preference/text/profile/long
	max_length = 20000

/datum/preference/text/profile/long/compile_constant_data()
	. = ..()
	.["multiline"] = TRUE

/// Description shown when someone examines your character
/datum/preference/text/profile/long/flavor_text
	savefile_key = "flavortext"
	group = /datum/preference_group/flavor_text
	name = "Flavor Text"
	desc = "What others see, hear or smell when they examine your character. Leave out what they could not sense, such as backstory and thoughts."

/// Description others have to ask for
/datum/preference/text/profile/long/nsfw_flavor_text
	savefile_key = "nsfwflavortext"
	group = /datum/preference_group/flavor_text
	name = "NSFW Flavor Text"
	desc = "Physical details that may be considered explicit."

/// Notes from the player
/datum/preference/text/profile/long/ooc_notes
	savefile_key = "ooc_notes"
	group = /datum/preference_group/ooc_notes
	name = "OOC Notes"
	desc = "Roleplay hooks and general information about your character."

/// Notes from the player about erotic roleplay
/datum/preference/text/profile/long/erp_preferences
	savefile_key = "erpprefs"
	group = /datum/preference_group/ooc_notes
	name = "ERP Preferences"
	desc = "If you write \"anything goes\" or \"no limits\" here, do not be surprised if people take you up on it."

/// Rumours everyone can recall
/datum/preference/text/profile/long/rumours
	savefile_key = "rumour"
	max_length = 750
	group = /datum/preference_group/rumours
	name = "Rumours"
	desc = "What others might know, or think they know, about your character. It does not have to be true, but it hints at how to treat them. Avoid explicit descriptions of the body; \"sleeps around a lot\" is fine."

/// Rumours only nobles, sleuths and gossipers can recall
/datum/preference/text/profile/long/noble_gossip
	savefile_key = "noble_gossip"
	max_length = 750
	group = /datum/preference_group/rumours
	name = "Noble Gossip"
	desc = "As Rumours, but only known in noble circles."

/// Direct link to an mp3
/datum/preference/text/profile/song_link
	savefile_key = "ooc_extra"
	max_length = 300
	group = /datum/preference_group/song
	name = "Link"
	desc = "A direct https link to an mp3, for example on Catbox. If it does not play, check that the link opens in a browser. Leave empty for no song."

/datum/preference/text/profile/song_link/change_from_ui(datum/preferences/prefs, value)
	if(value && !valid_headshot_link(prefs.parent, value, FALSE, list("mp3")))
		return FALSE
	. = ..()
	if(. && value)
		log_game("[key_name(prefs.parent)] has set their Song URL to '[value]'.")

/// Song title shown to listeners
/datum/preference/text/profile/song_title
	savefile_key = "song_title"
	max_length = 60
	group = /datum/preference_group/song
	name = "Title"

/// Song artist shown to listeners
/datum/preference/text/profile/song_artist
	savefile_key = "song_artist"
	max_length = 60
	group = /datum/preference_group/song
	name = "Artist"

/// Empties the given texts, or every text of the Flavor Text category
/datum/preferences/proc/clear_profile_texts(list/text_types)
	if(!text_types)
		text_types = list()
		for(var/datum/preference_group/group as anything in GLOB.preference_categories["Flavor Text"])
			for(var/datum/preference/entry as anything in group.entries)
				text_types += entry.type
	for(var/text_type in text_types)
		write_preference(text_type, "")

/// Shows the player the rumours and gossip about their character or gnoll in chat, as others recall them
/datum/preferences/proc/preview_rumours(gnoll = FALSE)
	var/character_name = read_preference(gnoll ? /datum/preference/text/name/gnoll : /datum/preference/text/name/character)
	var/list/sections = list()
	var/rumours = read_preference(gnoll ? /datum/preference/text/profile/long/rumours/gnoll : /datum/preference/text/profile/long/rumours)
	if(rumours)
		sections += "<b>You recall what you heard around Town about [character_name]...</b><br>[parsemarkdown_basic(html_encode(rumours), hyperlink = TRUE)]"
	var/gossip = read_preference(gnoll ? /datum/preference/text/profile/long/noble_gossip/gnoll : /datum/preference/text/profile/long/noble_gossip)
	if(gossip)
		sections += "<b>You recall what the other Blue-bloods hushed about [character_name]...</b><br>[parsemarkdown_basic(html_encode(gossip), hyperlink = TRUE)]"
	to_chat(parent, span_info(length(sections) ? sections.Join("<br><br>") : "There are no rumours or gossip about [character_name] yet."))
