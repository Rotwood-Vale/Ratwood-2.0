/datum/preference_group/audio
	abstract_type = /datum/preference_group/audio
	category = "Audio"

/datum/preference_group/audio/master
	name = "Master Volume"
	desc = "Adminhelp and admin PM alerts still play at 0%."
	icon = "volume-high"

/datum/preference_group/audio/gameplay
	name = "Gameplay Audio"
	icon = "volume-up"

/datum/preference_group/audio/other
	name = "Other Audio"
	icon = "music"

/datum/preference_group/audio/point_ambience
	name = "Point Ambience"
	desc = "Nearby fires, fountains, rivers, and other ambient sounds."
	icon = "fire"

/// A 0-100 volume slider. Every one but Master and Point Ambience plays under Master, see slider_volume()
/datum/preference/numeric/volume
	abstract_type = /datum/preference/numeric/volume
	default_value = 50
	unit = "%"

/// Master: scales every other slider, Point Ambience only while it is not independent
/datum/preference/numeric/volume/overall
	savefile_key = "overallvol"
	default_value = 100
	group = /datum/preference_group/audio/master
	name = "Master"
	desc = "Scales all sounds except independent Point Ambience."

/datum/preference/numeric/volume/overall/apply_to_client(client/client, value)
	client.update_slider_channels()
	SSpoint_ambience.listener_prefs_changed(client)
	client.effect_sounds_stale = TRUE

/// Sound Effects: everything sent through playsound_local but instruments
/datum/preference/numeric/volume/effects
	savefile_key = "mastervol"
	group = /datum/preference_group/audio/gameplay
	name = "Sound Effects"
	desc = "Sounds in the world: combat, footsteps, items, doors."

/datum/preference/numeric/volume/effects/apply_to_client(client/client, value)
	client.effect_sounds_stale = TRUE

/// Area ambience and rain
/datum/preference/numeric/volume/ambience
	savefile_key = "ambiencevol"
	group = /datum/preference_group/audio/gameplay
	name = "Area Ambience"
	desc = "The loop for the area you are in, and rain."

/datum/preference/numeric/volume/ambience/apply_to_client(client/client, value)
	var/ambience_volume = client.prefs.slider_volume(type)
	client.mob?.update_channel_volume(CHANNEL_AMBIENCE, ambience_volume)
	client.mob?.update_channel_volume(CHANNEL_RAIN, ambience_volume)

/// Instruments, the music box and the wax music device, which play at this in place of Sound Effects
/datum/preference/numeric/volume/instruments
	savefile_key = "instrumentvol"
	group = /datum/preference_group/audio/gameplay
	name = "Instruments"
	desc = "Bards, music boxes, and wax music devices."

/datum/preference/numeric/volume/instruments/apply_to_client(client/client, value)
	client.sync_instrument_volume()

/// World music on CHANNEL_MUSIC
/datum/preference/numeric/volume/music
	savefile_key = "musicvol"
	group = /datum/preference_group/audio/gameplay
	name = "World Music"
	desc = "The world's own music."

/datum/preference/numeric/volume/music/apply_to_client(client/client, value)
	client.mob?.update_music_volume(CHANNEL_MUSIC, client.prefs.slider_volume(type))

/// Combat music. Saves from before this slider existed start at the music volume
/datum/preference/numeric/volume/combat_music
	savefile_key = "combatmusicvol"
	priority = 2
	group = /datum/preference_group/audio/gameplay
	name = "Combat Music"
	desc = "Music while in combat mode."

/datum/preference/numeric/volume/combat_music/create_default_value(datum/preferences/prefs)
	return prefs.read_preference(/datum/preference/numeric/volume/music)

/datum/preference/numeric/volume/combat_music/apply_to_client(client/client, value)
	if(!client.mob?.cmode)
		return
	var/combat_volume = client.prefs.slider_volume(type)
	for(var/channel in list(CHANNEL_BUZZ, CHANNEL_CMUSIC1, CHANNEL_CMUSIC2, CHANNEL_CMUSIC3, CHANNEL_CMUSIC4))
		client.mob.update_music_volume(channel, combat_volume)

/// Streamed browser music. Sent to the panel after Master scaling because the browser stores its own level
/datum/preference/numeric/volume/streamed_music
	savefile_key = "streamedmusicvol"
	group = /datum/preference_group/audio/other
	name = "Streamed Music"
	desc = "Music streamed into your chat panel."

/datum/preference/numeric/volume/streamed_music/apply_to_client(client/client, value)
	client.tgui_panel?.set_streamed_volume()

/// Admin-played files on CHANNEL_ADMIN. Saves from before this slider existed start at the music volume
/datum/preference/numeric/volume/admin_music
	savefile_key = "adminmusicvol"
	priority = 2
	group = /datum/preference_group/audio/other
	name = "Admin-Played Sounds"
	desc = "Sounds played by admins. Does not affect adminhelp alerts."

/datum/preference/numeric/volume/admin_music/create_default_value(datum/preferences/prefs)
	return prefs.read_preference(/datum/preference/numeric/volume/music)

/datum/preference/numeric/volume/admin_music/apply_to_client(client/client, value)
	client.mob?.update_music_volume(CHANNEL_ADMIN, client.prefs.slider_volume(type))

/// Whether admin-played sounds are heard at all. Was the SOUND_MIDI bit of toggles
/datum/preference/toggle/admin_sounds
	savefile_key = "admin_sounds"
	group = /datum/preference_group/audio/other
	name = "Play Admin Sounds"
	desc = "Hear sounds and music played by admins. Does not affect adminhelp alerts."

/datum/preference/toggle/admin_sounds/apply_to_client(client/client, value)
	if(value)
		return
	client.mob?.stop_sound_channel(CHANNEL_ADMIN)
	client.tgui_panel?.stop_music()

/// Lobby music
/datum/preference/numeric/volume/lobby_music
	savefile_key = "lobbymusicvol"
	group = /datum/preference_group/audio/other
	name = "Lobby Music"
	desc = "The title screen."

/datum/preference/numeric/volume/lobby_music/apply_to_client(client/client, value)
	if(isnewplayer(client.mob))
		client.mob.update_music_volume(CHANNEL_LOBBYMUSIC, client.prefs.slider_volume(type))

/// Music on the title screen. Was the SOUND_LOBBY bit of toggles
/datum/preference/toggle/lobby_music
	savefile_key = "lobby_music"
	group = /datum/preference_group/audio/other
	name = "Play Lobby Music"
	desc = "Play music while in the lobby."

/datum/preference/toggle/lobby_music/apply_to_client(client/client, value)
	if(!value)
		client.mob?.stop_sound_channel(CHANNEL_LOBBYMUSIC)
	else if(isnewplayer(client.mob))
		client.playtitlemusic()

/// The round end song. Was the inverted SOUND_MUTE_ROUNDEND bit of toggles
/datum/preference/toggle/roundend_music
	savefile_key = "roundend_music"
	group = /datum/preference_group/audio/other
	name = "Round End Music"
	desc = "Play music when the round ends."

/// Point ambience, never scaled by Sound Effects and by Master only while not independent. See point_ambience_volume()
/datum/preference/numeric/volume/point_ambience
	savefile_key = "pointambiencevol"
	default_value = 100
	group = /datum/preference_group/audio/point_ambience
	name = "Volume"
	desc = "Nearby ambient sounds."

/datum/preference/numeric/volume/point_ambience/apply_to_client(client/client, value)
	SSpoint_ambience.listener_prefs_changed(client)

/// Keeps point ambience on its own slider instead of scaling it by Master
/datum/preference/toggle/point_ambience_independent
	savefile_key = "pointambience_independent"
	group = /datum/preference_group/audio/point_ambience
	name = "Independent Volume"
	desc = "Keeps Point Ambience at its chosen volume when Master Volume changes. Recommended for the intended ambience balance."

/datum/preference/toggle/point_ambience_independent/apply_to_client(client/client, value)
	SSpoint_ambience.listener_prefs_changed(client)

/// Point ambience categories the player turned off. A set bit disables, so an unset value is all on
/datum/preference/bitflags/point_ambience_toggles
	savefile_key = "point_ambience_toggles"
	group = /datum/preference_group/audio/point_ambience
	name = "Ambience Sources"
	inverted = TRUE
	flags = list(
		"point_ambience" = SOUND_DISABLE_POINT_AMBIENCE,
		"point_ambience_torch" = SOUND_DISABLE_TORCH_AMBIENCE,
	)
	flag_names = list(
		"point_ambience" = "Point Ambience",
		"point_ambience_torch" = "Torchlight",
	)
	flag_descs = list(
		"point_ambience" = "All of it, on or off.",
		"point_ambience_torch" = "Wall sconces, standing firebowls and a torch in your own hand.",
	)

/datum/preference/bitflags/point_ambience_toggles/apply_to_client(client/client, value)
	SSpoint_ambience.listener_prefs_changed(client)
