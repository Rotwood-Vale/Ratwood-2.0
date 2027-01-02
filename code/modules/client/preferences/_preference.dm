/// One instance of every concrete /datum/preference, by type, in load order
GLOBAL_LIST_INIT(preference_entries, init_preference_entries())
/// The same instances as GLOB.preference_entries, by savefile_key
GLOBAL_LIST_INIT(preference_entries_by_key, init_preference_entries_by_key())

/// Builds GLOB.preference_entries, sorted by priority so lower numbers load first
/proc/init_preference_entries()
	var/list/sorted = list()
	for(var/datum/preference/entry_type as anything in subtypesof(/datum/preference))
		if(initial(entry_type.abstract_type) != entry_type)
			sorted += new entry_type
	sortTim(sorted, GLOBAL_PROC_REF(cmp_preference_priority))
	var/list/entries = list()
	for(var/datum/preference/entry as anything in sorted)
		entries[entry.type] = entry
	return entries

/// Builds GLOB.preference_entries_by_key
/proc/init_preference_entries_by_key()
	var/list/entries = list()
	for(var/entry_type in GLOB.preference_entries)
		var/datum/preference/entry = GLOB.preference_entries[entry_type]
		entries[entry.savefile_key] = entry
	return entries

/// Sorts preference entries by load priority, lowest first
/proc/cmp_preference_priority(datum/preference/a, datum/preference/b)
	return a.priority - b.priority

/// One setting stored in preferences.json. See README.md in this folder
/datum/preference
	abstract_type = /datum/preference
	/// The key in preferences.json. Renaming it loses every stored value unless a migration moves them
	var/savefile_key
	/// PREFERENCE_PLAYER for the file root, PREFERENCE_CHARACTER for the current character slot
	var/savefile_identifier = PREFERENCE_PLAYER
	/// Load order, lowest first. A create_default_value() that reads another entry needs a higher number than it
	var/priority = 1
	/// The value used when nothing valid is stored, unless create_default_value() is overridden
	var/default_value
	/// The /datum/preference_group this setting is shown in. Null keeps it out of every preferences window
	var/datum/preference_group/group
	/// Row label in the preferences windows
	var/name
	/// What the setting does, shown in the detail card of the preferences window and as a tooltip in the small windows
	var/desc
	/// A toggle that, while on, stops this setting from having any effect. The windows then show override_note beside it
	var/datum/preference/overridden_by
	/// Shown beside the setting while overridden_by is on
	var/override_note
	/// Whether a change shows on the character, so the preferences window draws it again
	var/redraws_character = FALSE

/// Turns a stored value or tgui input into a value. is_valid() checks the result afterwards
/datum/preference/proc/deserialize(input)
	return input

/// Turns a value into what is stored in preferences.json
/datum/preference/proc/serialize(value)
	return value

/// Returns a valid value adjusted to this player's other settings, such as a range set by another entry. It may read entries with a lower priority
/datum/preference/proc/fit_value(datum/preferences/prefs, value)
	return value

/// Returns whether a value is acceptable for this setting
/datum/preference/proc/is_valid(value)
	SHOULD_CALL_PARENT(FALSE)
	CRASH("is_valid() is not implemented on [type]")

/// Returns the value used when nothing valid is stored. It may read entries with a lower priority
/datum/preference/proc/create_default_value(datum/preferences/prefs)
	return default_value

/// Returns whether this player may see and change the setting in the preferences windows. Game code still reads the stored value
/datum/preference/proc/is_accessible(datum/preferences/prefs)
	return TRUE

/// Applies a changed value to the client. Called asynchronously by write_preference(), not on load, so it may sleep (SoundQuery() does)
/datum/preference/proc/apply_to_client(client/client, value)
	return

/// Returns the live value of a preference entry, or its default if it was never loaded
/datum/preferences/proc/read_preference(preference_type)
	var/value = value_cache[preference_type]
	if(!isnull(value) || (preference_type in value_cache))
		return value
	var/datum/preference/entry = GLOB.preference_entries[preference_type]
	if(!entry)
		CRASH("[preference_type] is not a preference entry")
	value = entry.fit_value(src, entry.create_default_value(src))
	value_cache[preference_type] = value
	return value

/**
 * Sets a preference entry from a stored value or tgui input.
 *
 * Rejects values that fail is_valid(). Otherwise stores the value and starts applying it to the client
 * without waiting for that to finish. Player settings queue a save (see flush_preferences()). Character
 * settings only mark the character as unsaved, as save_character() writes the whole slot at once.
 * Returns whether the value was accepted.
 */
/datum/preferences/proc/write_preference(preference_type, input)
	SHOULD_NOT_SLEEP(TRUE)
	var/datum/preference/entry = GLOB.preference_entries[preference_type]
	if(!entry)
		CRASH("[preference_type] is not a preference entry")
	var/value = entry.deserialize(input)
	if(!entry.is_valid(value))
		return FALSE
	value = entry.fit_value(src, value)
	value_cache[preference_type] = value
	if(parent)
		INVOKE_ASYNC(entry, TYPE_PROC_REF(/datum/preference, apply_to_client), parent, value)
	if(entry.savefile_identifier == PREFERENCE_CHARACTER)
		character_unsaved = TRUE
		class_page = null
	else
		queue_save(entry.savefile_identifier)
	if(entry.redraws_character)
		queue_window_preview()
	update_preference_windows()
	return TRUE

/// Marks one savefile identifier as changed. The flush timer starts at the first change and later changes do not restart it, so a crash loses at most 3 minutes
/datum/preferences/proc/queue_save(savefile_identifier)
	pending_saves |= savefile_identifier
	addtimer(CALLBACK(src, PROC_REF(flush_preferences)), 3 MINUTES, TIMER_UNIQUE)

/// Writes queued player preference changes to disk. Runs 3 minutes after the first queued change, before any load, on logout, and on world reboot and shutdown
/datum/preferences/proc/flush_preferences()
	if(PREFERENCE_PLAYER in pending_saves)
		save_preferences_now()

/// Flushes the queued preference changes of every player, for world reboot and shutdown
/proc/flush_all_preferences()
	for(var/ckey in GLOB.preferences_datums)
		var/datum/preferences/prefs = GLOB.preferences_datums[ckey]
		prefs?.flush_preferences()

/// Loads every entry of one savefile identifier from its save data, in priority order. Invalid stored values are logged and replaced by the default
/datum/preferences/proc/load_preference_entries(list/save_data, savefile_identifier)
	for(var/preference_type in GLOB.preference_entries)
		var/datum/preference/entry = GLOB.preference_entries[preference_type]
		if(entry.savefile_identifier != savefile_identifier)
			continue
		var/stored = save_data[entry.savefile_key]
		if(!isnull(stored))
			var/value = entry.deserialize(stored)
			if(entry.is_valid(value))
				value_cache[preference_type] = entry.fit_value(src, value)
				continue
			log_game("Preferences at [path]: [entry.savefile_key] held an invalid value ([json_encode(stored)]) and was reset to its default.")
		value_cache[preference_type] = entry.fit_value(src, entry.create_default_value(src))

/// Writes every entry of one savefile identifier into its save data
/datum/preferences/proc/save_preference_entries(list/save_data, savefile_identifier)
	for(var/preference_type in GLOB.preference_entries)
		var/datum/preference/entry = GLOB.preference_entries[preference_type]
		if(entry.savefile_identifier == savefile_identifier)
			save_data[entry.savefile_key] = entry.serialize(read_preference(preference_type))
