/datum/keybinding
	var/list/hotkey_keys
	var/list/classic_keys
	var/name
	var/full_name
	var/description = ""
	var/category = CATEGORY_MISC
	var/weight = WEIGHT_LOWEST
	var/keybind_signal
	/// Whether to track the keys that need to stay held after down().
	var/hold_binding = FALSE
	/// The /datum/speech_channel this opens the speech window in. The key then works without asking the server, see update_speech_macros()
	var/speech_channel
	/// Whether the speech window opens with room for several lines
	var/speech_big = FALSE

/datum/keybinding/New()

	// Default keys to the master "hotkey_keys"
	if(LAZYLEN(hotkey_keys) && !LAZYLEN(classic_keys))
		classic_keys = hotkey_keys.Copy()
	
/datum/keybinding/proc/down(client/user)
	return FALSE

/datum/keybinding/proc/up(client/user)
	return FALSE
