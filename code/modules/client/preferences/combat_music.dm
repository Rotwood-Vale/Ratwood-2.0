/// The /datum/combat_music typepath that plays in combat instead of the music set by class, villain role and events
/datum/preference/combat_music
	savefile_key = "combat_music"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = /datum/combat_music/default

/datum/preference/combat_music/deserialize(input)
	return istext(input) ? text2path(input) : input

/datum/preference/combat_music/is_valid(value)
	return !!GLOB.cmode_tracks_by_type[value]

/// The combat tracks players may pick. The same for everyone, so clients keep it as a file
/datum/asset/json/combat_music_options
	name = "combat_music_options"

/datum/asset/json/combat_music_options/generate()
	var/list/options = list()
	for(var/track_type in GLOB.cmode_tracks_by_type)
		var/datum/combat_music/track = GLOB.cmode_tracks_by_type[track_type]
		var/list/lines = list("<b>[track.name]</b>")
		if(track.desc)
			lines += "<i>[track.desc]</i>"
		if(track.credits)
			lines += "Song: [track.credits]"
		options += list(list(
			"value" = "[track_type]",
			"name" = track.name,
			"desc" = lines.Join("<br>"),
			"has_music" = !!length(track.musicpath),
		))
	return options

/// Returns the combat track this character uses
/datum/preferences/proc/get_combat_music()
	RETURN_TYPE(/datum/combat_music)
	return GLOB.cmode_tracks_by_type[read_preference(/datum/preference/combat_music)]

/// Plays a combat track to this player until it is stopped. Without a track, stops the one playing
/datum/preferences/proc/preview_combat_music(track_name)
	if(!parent)
		return
	var/datum/combat_music/track = GLOB.cmode_tracks_by_type[text2path(track_name)]
	if(!track || !parent.start_combat_music_preview(track.name))
		parent.stop_combat_music_preview()
