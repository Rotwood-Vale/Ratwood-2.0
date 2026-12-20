/// How others see your character when examining it
/datum/preference_group/character
	category = "Character"
	name = "Character"
	icon = "user"

/// Your character info shows while you wear a mask
/datum/preference/toggle/masked_examine
	savefile_key = "masked_examine"
	default_value = FALSE
	group = /datum/preference_group/character
	name = "Masked Examine"
	desc = "Allow your character info to be seen while masked."

/// The headshot, name and other main examine info come first in the examine block
/datum/preference/toggle/top_examine
	savefile_key = "top_examine"
	default_value = FALSE
	group = /datum/preference_group/character
	name = "Examine Info At Top"
	desc = "Show the headshot, name, and other main examine info at the top of the examine block instead of the bottom."

/// Your character name shows on your wildshape forms
/datum/preference/toggle/wildshape_name
	savefile_key = "wildshape_name"
	group = /datum/preference_group/character
	name = "Show Wildshape Name"
	desc = "Show your character name while in wildshape."

/// Your NSFW examine info shows even while you are clothed
/datum/preference/toggle/nsfw_examine_always
	savefile_key = "nsfw_examine_always"
	default_value = FALSE
	group = /datum/preference_group/character
	name = "Always Show NSFW Examine"
	desc = "Always display NSFW examine info, even when clothed."
