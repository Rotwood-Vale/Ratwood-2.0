/// Screen effects, chat display and floating text
/datum/preference_group/visuals
	category = "Visuals"
	name = "Visuals"
	icon = "eye"

/// Camera shake during impactful events
/datum/preference/toggle/shake
	savefile_key = "shake"
	group = /datum/preference_group/visuals
	name = "Screen Shake"
	desc = "Enable camera shake during impactful events."

/// No red and white screen flashes from pain or other events
/datum/preference/toggle/no_redflash
	savefile_key = "no_redflash"
	default_value = FALSE
	group = /datum/preference_group/visuals
	name = "Anti-Eyestrain Mode"
	desc = "Disables red & white overlays flashing on screen from pain or other events."

/datum/preference/toggle/no_redflash/apply_to_client(client/client, value)
	client.mob?.update_redflash_pref(value)

/// Headshots next to examine text in chat
/datum/preference/toggle/chatheadshot
	savefile_key = "chatheadshot"
	default_value = FALSE
	group = /datum/preference_group/visuals
	name = "Headshot in Chat"
	desc = "Show a character's headshot in chat when you examine them."

/// Role text under player names on mouseover
/datum/preference/toggle/show_mouseover_role
	savefile_key = "show_mouseover_role"
	default_value = FALSE
	group = /datum/preference_group/visuals
	name = "Show Mouseover Role"
	desc = "Show role text under player names on mouseover."

/// Examine text without the surrounding box
/datum/preference/toggle/no_examine_blocks
	savefile_key = "no_examine_blocks"
	default_value = FALSE
	group = /datum/preference_group/visuals
	name = "Hide Examine Blocks"
	desc = "Show examine text as plain chat lines instead of inside a box."

/// Languages in the normal chat font
/datum/preference/toggle/no_language_fonts
	savefile_key = "no_language_fonts"
	default_value = FALSE
	group = /datum/preference_group/visuals
	name = "Disable Language Fonts"
	desc = "Use normal fonts instead of stylized language fonts."

/// No language icon in front of speech
/datum/preference/toggle/no_language_icon
	savefile_key = "no_language_icon"
	default_value = FALSE
	group = /datum/preference_group/visuals
	name = "Disable Language Icon"
	desc = "Hide language icon prefixes in chat."

/// Balloon popups over the map. Was the FLOATING_TEXT bit of floating_text_toggles
/datum/preference/toggle/floating_text
	savefile_key = "floating_text"
	group = /datum/preference_group/visuals
	name = "Show Floating Text"
	desc = "Show floating combat/feedback text popups. Turning it off hides every popup below, and those of the Combat Aware virtue."

/// XP gain popups. Was the XP_TEXT bit of floating_text_toggles
/datum/preference/toggle/xp_text
	savefile_key = "xp_text"
	group = /datum/preference_group/visuals
	name = "Show XP Text"
	desc = "Show floating XP gain popups."

/// A popup naming the body part you were hit in. Was the HITZONE_TEXT bit of floating_text_toggles
/datum/preference/toggle/hitzone_text
	savefile_key = "hitzone_text"
	group = /datum/preference_group/visuals
	name = "Show Where You Were Hit"
	desc = "Show a popup naming the body part you were hit in. Separate from the Combat Aware virtue."

/// A tooltip on hovering over carried and stored items, see /datum/tooltip
/datum/preference/toggle/examine_tooltips
	savefile_key = "enable_tips"
	group = /datum/preference_group/visuals
	name = "Examine Tooltips"
	desc = "Show an item's description and stats when you hover over it in your inventory or a container."

/// How long to hover before the tooltip shows
/datum/preference/numeric/examine_tooltip_delay
	savefile_key = "tip_delay"
	default_value = 500
	maximum = 2000
	step = 50
	unit = " ms"
	group = /datum/preference_group/visuals
	name = "Examine Tooltip Delay"
	desc = "How long you hover over an item before its tooltip shows. Needs Examine Tooltips."
