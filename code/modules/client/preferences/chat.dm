/// Speech bubbles over the map, OOC and chat notices
/datum/preference_group/chat
	category = "Chat"
	name = "Chat"
	icon = "comment"

/// Speech drawn over the speaker's head
/datum/preference/toggle/chat_on_map
	savefile_key = "chat_on_map"
	group = /datum/preference_group/chat
	name = "Runechat"
	desc = "Show speech above the speaker's head."

/// Runechat of speakers that are not mobs
/datum/preference/toggle/see_chat_non_mob
	savefile_key = "see_chat_non_mob"
	group = /datum/preference_group/chat
	name = "Runechat for Objects"
	desc = "Also show speech above objects that talk. Needs Runechat."

/// The longest runechat message shown in full
/datum/preference/numeric/max_chat_length
	savefile_key = "max_chat_length"
	default_value = CHAT_MESSAGE_MAX_LENGTH
	minimum = 1
	maximum = CHAT_MESSAGE_MAX_LENGTH
	group = /datum/preference_group/chat
	name = "Runechat Length"
	desc = "Speech above heads is cut off after this many characters. The chat log always shows all of it."

/// OOC and LOOC, both seeing and sending. Was the CHAT_OOC bit of chat_toggles
/datum/preference/toggle/show_ooc
	savefile_key = "show_ooc"
	group = /datum/preference_group/chat
	name = "Show OOC"
	desc = "See OOC and LOOC messages. While off, you cannot send them either."

/// The taskbar flashes for alerts. Adminhelp replies and the lobby opening flash it regardless
/datum/preference/toggle/windowflashing
	savefile_key = "windowflash"
	group = /datum/preference_group/chat
	name = "Window Flashing"
	desc = "Flash the game in your taskbar for alerts. Admin messages always flash it."

/// Examining a person shows their description at once instead of behind a dropdown
/datum/preference/toggle/full_examine
	savefile_key = "full_examine"
	group = /datum/preference_group/chat
	name = "Full Examine"
	desc = "Show a person's whole description when you examine them, instead of putting it behind a dropdown."

/// A made-up name replaces the player's key in OOC and public lists. GLOB.anonymize holds the connected players who have it on
/datum/preference/toggle/anonymize
	savefile_key = "anonymize"
	group = /datum/preference_group/chat
	name = "Anonymize"
	desc = "Hide your BYOND name from other players. Admins still see it."

/datum/preference/toggle/anonymize/apply_to_client(client/client, value)
	if(value)
		GLOB.anonymize |= client.ckey
	else
		GLOB.anonymize -= client.ckey
