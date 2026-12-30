/// Player settings kept on the Character tab
/datum/preference_group/misc
	category = "Misc"
	name = "Misc"
	desc = "These apply to all of your characters and are saved without pressing Save."
	entry_order = list(
		/datum/preference/choiced/listed/preferred_map,
		/datum/preference/toggle/be_voice,
		/datum/preference/toggle/tgui_popups,
		/datum/preference/toggle/tgui_speech,
		/datum/preference/choiced/preview_background,
	)

/// The map a player who does not vote is counted for. Stored as its map_name
/datum/preference/choiced/listed/preferred_map
	savefile_key = "preferred_map"
	default_value = "No Preference"
	group = /datum/preference_group/misc
	name = "Preferred Map"
	desc = "If you don't take part in a map vote, your vote goes to this map."

/datum/preference/choiced/listed/preferred_map/get_choices()
	return list(default_value) + config.maplist

/datum/preference/choiced/listed/preferred_map/is_choice_offered(datum/preferences/prefs, choice)
	var/datum/map_config/map = config.maplist[choice]
	return !map || map.votable

/datum/preference/choiced/listed/preferred_map/get_choice_name(choice)
	var/datum/map_config/map = config.maplist[choice]
	return map && map.voteweight <= 0 ? "[choice] (disabled)" : choice

/// Players' meditations are sent to this player, who can answer them. Was the SCHIZO_VOICE bit of toggles
/datum/preference/toggle/be_voice
	savefile_key = "be_voice"
	default_value = FALSE
	group = /datum/preference_group/misc
	name = "Be Voice"
	desc = "Receive meditations from players asking about game mechanics, and answer them. Good voices are rewarded with PQ, while bad ones are punished at the discretion of The Management."

/datum/preference/toggle/be_voice/apply_to_client(client/client, value)
	to_chat(client, span_warning(value ? "You are now a voice. You will receive meditations from players asking about game mechanics!" : "You are no longer a voice."))

/// Input popups use tgui instead of BYOND's own. Was never saved
/datum/preference/toggle/tgui_popups
	savefile_key = "tgui_popups"
	group = /datum/preference_group/misc
	name = "TGUI Popups"
	desc = "Use TGUI for popups that ask you to choose or type something. Turn off for the old BYOND ones."

/// Speech and emotes are typed into a tgui window instead of BYOND's own, see /client/proc/input_speech()
/datum/preference/toggle/tgui_speech
	savefile_key = "tgui_speech"
	default_value = FALSE
	group = /datum/preference_group/misc
	name = "TGUI Speech Input"
	desc = "Type speech, emotes and LOOC in a small window that opens at once. Enter sends, Tab changes the channel and Up brings back earlier messages. In emotes Shift+Enter starts a new line. In big emotes Enter does that too, and Tab then Enter sends, or Ctrl+Enter. Prayers use TGUI too. Turn off for the old BYOND boxes."

/datum/preference/toggle/tgui_speech/apply_to_client(client/client, value)
	client.update_speech_window()

/// Look of the tgui windows. Changed from the bar of the preferences window. The older "tgui_theme" key is not read, so that everyone starts on the Ratwood theme
/datum/preference/choiced/tgui_theme
	savefile_key = "window_theme"
	default_value = "ratwood"
	choices = list(
		"ratwood" = "Ratwood",
		"ratwood_green" = "Ratwood Green",
		"ratwood_blue" = "Ratwood Blue",
		"ratwood_purple" = "Ratwood Purple",
		"azure_default" = "Ascendant",
		"azure_green" = "Undivided",
		"azure_lane" = "Cerulean",
		"azure_purple" = "Zybantium",
		"trey_liam" = "Trey Liam",
	)

/datum/preference/choiced/tgui_theme/apply_to_client(client/client, value)
	client.speech_window?.send_props()
	SStgui.update_user_uis(client.mob)

/// Look of the tgui windows drawn as parchment, resolved in tgui's Layout. Changed from the bar of the preferences window
/datum/preference/choiced/parchment_skin
	savefile_key = "parchment_skin"
	default_value = "leatherbound"
	choices = list(
		"vellum" = "Vellum",
		"parchment" = "Parchment",
		"leatherbound" = "Leatherbound",
	)

/datum/preference/choiced/parchment_skin/apply_to_client(client/client, value)
	SStgui.update_user_uis(client.mob)

/// Moves a setting to its next choice, or to the previous one with a step of -1. Goes around at the ends
/datum/preferences/proc/cycle_preference(preference_type, step = 1)
	var/datum/preference/choiced/entry = GLOB.preference_entries[preference_type]
	var/list/choices = entry.get_choices()
	return write_preference(preference_type, choices[(choices.Find(read_preference(preference_type)) - 1 + step + length(choices)) % length(choices) + 1])

/// Returns the label of a setting's current choice
/datum/preferences/proc/get_preference_choice_name(preference_type)
	var/datum/preference/choiced/entry = GLOB.preference_entries[preference_type]
	return entry.get_choice_name(read_preference(preference_type))
