/// The gnoll you become as the Gnoll villain class. The statpack has a picker instead of a row
/datum/preference_group/gnoll
	category = "Gnoll"
	name = "Gnoll"
	entry_order = list(
		/datum/preference/text/name/gnoll,
		/datum/preference/choiced/form_pronouns/gnoll,
		/datum/preference/color/bare/voice/gnoll,
		/datum/preference/choiced/gnoll_pelt,
		/datum/preference/choiced/gnoll_descriptor/height,
		/datum/preference/choiced/gnoll_descriptor/body,
		/datum/preference/choiced/gnoll_descriptor/fur,
		/datum/preference/choiced/gnoll_descriptor/voice,
		/datum/preference/choiced/gnoll_descriptor/muzzle,
		/datum/preference/choiced/gnoll_descriptor/expression,
		/datum/preference/toggle/gnoll_genitals/penis,
		/datum/preference/toggle/gnoll_genitals/vagina,
		/datum/preference/toggle/gnoll_genitals/breasts,
	)

/// As the Flavor Text group of the character
/datum/preference_group/gnoll_flavor_text
	category = "Gnoll"
	name = "Flavor Text"

/// As the OOC Notes group of the character
/datum/preference_group/gnoll_ooc_notes
	category = "Gnoll"
	name = "OOC Notes"

/// As the Rumours group of the character
/datum/preference_group/gnoll_rumours
	category = "Gnoll"
	name = "Rumours"

/// As the Song group of the character
/datum/preference_group/gnoll_song
	category = "Gnoll"
	name = "Song"
	desc = "Others can play this song while they examine your gnoll. Abusing it will get you banned."
	entry_order = list(
		/datum/preference/text/profile/song_link/gnoll,
		/datum/preference/text/profile/song_title/gnoll,
		/datum/preference/text/profile/song_artist/gnoll,
	)

/// Random until the player picks one
/datum/preference/text/name/gnoll
	savefile_key = "gnoll_name"
	group = /datum/preference_group/gnoll
	name = "Name"
	random_action = "random_gnoll_name"

/datum/preference/text/name/gnoll/create_default_value(datum/preferences/prefs)
	return random_gnoll_name()

/// Returns a random name for a gnoll
/proc/random_gnoll_name()
	return "[pick(GLOB.wolf_prefixes)] [pick(GLOB.wolf_suffixes)]"

/// How others refer to the player while they are not their character
/datum/preference/choiced/form_pronouns
	abstract_type = /datum/preference/choiced/form_pronouns
	savefile_identifier = PREFERENCE_CHARACTER
	choices = list(HE_HIM = "He/Him", SHE_HER = "She/Her", THEY_THEM = "They/Them", IT_ITS = "It/Its")
	name = "Pronouns"

/// Pronouns of the gnoll
/datum/preference/choiced/form_pronouns/gnoll
	savefile_key = "gnoll_pronouns"
	default_value = HE_HIM
	group = /datum/preference_group/gnoll

/// Color of the gnoll's name when it speaks
/datum/preference/color/bare/voice/gnoll
	savefile_key = "gnoll_voice_color"
	group = /datum/preference_group/gnoll
	desc = "The color of your gnoll's name when it speaks. Dark colors are refused."

/// Icon state of the gnoll in gnoll.dmi
/datum/preference/choiced/gnoll_pelt
	savefile_key = "gnoll_pelt_type"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = "firepelt"
	choices = list(
		"firepelt" = "Firepelt",
		"rotpelt" = "Rotpelt",
		"whitepelt" = "Whitepelt",
		"bloodpelt" = "Bloodpelt",
		"nightpelt" = "Nightpelt",
		"darkpelt" = "Darkpelt",
	)
	group = /datum/preference_group/gnoll
	name = "Pelt Pattern"

/// Typepath of a /datum/mob_descriptor others see on the gnoll
/datum/preference/choiced/gnoll_descriptor
	abstract_type = /datum/preference/choiced/gnoll_descriptor
	savefile_identifier = PREFERENCE_CHARACTER
	group = /datum/preference_group/gnoll

/datum/preference/choiced/gnoll_descriptor/deserialize(input)
	return istext(input) ? text2path(input) : input

/// Height of the gnoll
/datum/preference/choiced/gnoll_descriptor/height
	savefile_key = "gnoll_descriptor_height"
	default_value = /datum/mob_descriptor/height/moderate
	name = "Height"
	choices = list(
		/datum/mob_descriptor/height/moderate = "Moderate",
		/datum/mob_descriptor/height/middling = "Middling",
		/datum/mob_descriptor/height/short = "Short",
		/datum/mob_descriptor/height/tall = "Tall",
		/datum/mob_descriptor/height/towering = "Towering",
		/datum/mob_descriptor/height/giant = "Giant",
		/datum/mob_descriptor/height/tiny = "Tiny",
	)

/// Build of the gnoll
/datum/preference/choiced/gnoll_descriptor/body
	savefile_key = "gnoll_descriptor_body"
	default_value = /datum/mob_descriptor/body/muscular
	name = "Build"
	choices = list(
		/datum/mob_descriptor/body/average = "Average",
		/datum/mob_descriptor/body/athletic = "Athletic",
		/datum/mob_descriptor/body/muscular = "Muscular",
		/datum/mob_descriptor/body/herculean = "Herculean",
		/datum/mob_descriptor/body/toned = "Toned",
		/datum/mob_descriptor/body/heavy = "Heavy",
		/datum/mob_descriptor/body/lean = "Lean",
		/datum/mob_descriptor/body/burly = "Burly",
		/datum/mob_descriptor/body/gaunt = "Gaunt",
		/datum/mob_descriptor/body/lanky = "Lanky",
	)

/// Coat of the gnoll
/datum/preference/choiced/gnoll_descriptor/fur
	savefile_key = "gnoll_descriptor_fur"
	default_value = /datum/mob_descriptor/fur/coarse
	name = "Coat"
	choices = list(
		/datum/mob_descriptor/fur/plain = "Plain",
		/datum/mob_descriptor/fur/short = "Short",
		/datum/mob_descriptor/fur/coarse = "Coarse",
		/datum/mob_descriptor/fur/bristly = "Bristly",
		/datum/mob_descriptor/fur/fluffy = "Fluffy",
		/datum/mob_descriptor/fur/shaggy = "Shaggy",
		/datum/mob_descriptor/fur/silky = "Silky",
		/datum/mob_descriptor/fur/lank = "Lank",
		/datum/mob_descriptor/fur/mangy = "Mangy",
		/datum/mob_descriptor/fur/velvety = "Velvety",
		/datum/mob_descriptor/fur/dense = "Dense",
		/datum/mob_descriptor/fur/matted = "Matted",
	)

/// Voice of the gnoll
/datum/preference/choiced/gnoll_descriptor/voice
	savefile_key = "gnoll_descriptor_voice"
	default_value = /datum/mob_descriptor/voice/growly
	name = "Voice"
	choices = list(
		/datum/mob_descriptor/voice/growly = "Growly",
		/datum/mob_descriptor/voice/deep = "Deep",
		/datum/mob_descriptor/voice/booming = "Booming",
		/datum/mob_descriptor/voice/gravelly = "Gravelly",
		/datum/mob_descriptor/voice/commanding = "Commanding",
		/datum/mob_descriptor/voice/monotone = "Monotone",
		/datum/mob_descriptor/voice/ordinary = "Ordinary",
		/datum/mob_descriptor/voice/soft = "Soft",
		/datum/mob_descriptor/voice/grave = "Grave",
		/datum/mob_descriptor/voice/venomous = "Venomous",
		/datum/mob_descriptor/voice/dispassionate = "Dispassionate",
		/datum/mob_descriptor/voice/whiny = "Whiny",
		/datum/mob_descriptor/voice/drawling = "Drawling",
		/datum/mob_descriptor/voice/shrill = "Shrill",
		/datum/mob_descriptor/voice/stilted = "Stilted",
	)

/// Muzzle of the gnoll
/datum/preference/choiced/gnoll_descriptor/muzzle
	savefile_key = "gnoll_descriptor_muzzle"
	default_value = /datum/mob_descriptor/face/gnoll/long_muzzle
	name = "Muzzle Shape"
	choices = list(
		/datum/mob_descriptor/face/gnoll/long_muzzle = "Long",
		/datum/mob_descriptor/face/gnoll/short_muzzle = "Short",
		/datum/mob_descriptor/face/gnoll/broad_muzzle = "Broad",
		/datum/mob_descriptor/face/gnoll/narrow_muzzle = "Narrow",
		/datum/mob_descriptor/face/gnoll/scarred_muzzle = "Scarred",
		/datum/mob_descriptor/face/gnoll/sharp_muzzle = "Sharp",
		/datum/mob_descriptor/face/gnoll/worn_muzzle = "Worn",
		/datum/mob_descriptor/face/gnoll/disfigured_muzzle = "Disfigured",
	)

/// Expression of the gnoll
/datum/preference/choiced/gnoll_descriptor/expression
	savefile_key = "gnoll_descriptor_expression"
	default_value = /datum/mob_descriptor/face_exp/gnoll/alert
	name = "Expression"
	choices = list(
		/datum/mob_descriptor/face_exp/gnoll/alert = "Alert",
		/datum/mob_descriptor/face_exp/gnoll/snarling = "Snarling",
		/datum/mob_descriptor/face_exp/gnoll/predatory = "Predatory",
		/datum/mob_descriptor/face_exp/gnoll/hollow = "Hollow",
		/datum/mob_descriptor/face_exp/gnoll/fierce = "Fierce",
		/datum/mob_descriptor/face_exp/gnoll/vacant = "Vacant",
		/datum/mob_descriptor/face_exp/gnoll/groveling = "Groveling",
		/datum/mob_descriptor/face_exp/gnoll/leering = "Leering",
	)

/// Whether the gnoll has a body part
/datum/preference/toggle/gnoll_genitals
	abstract_type = /datum/preference/toggle/gnoll_genitals
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = FALSE
	group = /datum/preference_group/gnoll

/// Whether the gnoll has a penis
/datum/preference/toggle/gnoll_genitals/penis
	savefile_key = "gnoll_genitals_penis"
	name = "Penis"

/// Whether the gnoll has a vagina
/datum/preference/toggle/gnoll_genitals/vagina
	savefile_key = "gnoll_genitals_vagina"
	name = "Vagina"

/// Whether the gnoll has breasts
/datum/preference/toggle/gnoll_genitals/breasts
	savefile_key = "gnoll_genitals_breasts"
	name = "Breasts"

/// Typepath of the /datum/statpack the gnoll uses instead of the character's, looked up in GLOB.statpacks. Gnolls have no virtues, so not the one for a second virtue
/datum/preference/gnoll_statpack
	savefile_key = "gnoll_statpack"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = /datum/statpack/wildcard/fated

/datum/preference/gnoll_statpack/deserialize(input)
	return istext(input) ? text2path(input) : input

/datum/preference/gnoll_statpack/is_valid(value)
	var/datum/statpack/statpack = GLOB.statpacks[value]
	return statpack?.name && !istype(statpack, /datum/statpack/wildcard/virtuous)

/// Flavor text of the gnoll
/datum/preference/text/profile/long/flavor_text/gnoll
	savefile_key = "gnoll_flavortext"
	group = /datum/preference_group/gnoll_flavor_text

/// NSFW flavor text of the gnoll
/datum/preference/text/profile/long/nsfw_flavor_text/gnoll
	savefile_key = "gnoll_nsfwflavortext"
	group = /datum/preference_group/gnoll_flavor_text

/// OOC notes for the gnoll
/datum/preference/text/profile/long/ooc_notes/gnoll
	savefile_key = "gnoll_ooc_notes"
	group = /datum/preference_group/gnoll_ooc_notes

/// ERP preferences for the gnoll
/datum/preference/text/profile/long/erp_preferences/gnoll
	savefile_key = "gnoll_erpprefs"
	group = /datum/preference_group/gnoll_ooc_notes

/// Rumours about the gnoll
/datum/preference/text/profile/long/rumours/gnoll
	savefile_key = "gnoll_rumour"
	group = /datum/preference_group/gnoll_rumours

/// Noble gossip about the gnoll
/datum/preference/text/profile/long/noble_gossip/gnoll
	savefile_key = "gnoll_noble_gossip"
	group = /datum/preference_group/gnoll_rumours

/// Song of the gnoll
/datum/preference/text/profile/song_link/gnoll
	savefile_key = "gnoll_ooc_extra"
	group = /datum/preference_group/gnoll_song

/// Title of the gnoll's song
/datum/preference/text/profile/song_title/gnoll
	savefile_key = "gnoll_song_title"
	group = /datum/preference_group/gnoll_song

/// Artist of the gnoll's song
/datum/preference/text/profile/song_artist/gnoll
	savefile_key = "gnoll_song_artist"
	group = /datum/preference_group/gnoll_song
