/// A 0-100 volume slider. Every one but Master and Point Ambience plays under Master, see slider_volume()
/datum/preference/numeric/volume
	abstract_type = /datum/preference/numeric/volume
	default_value = 50

/// Master: scales every other slider, Point Ambience only while it is not independent
/datum/preference/numeric/volume/overall
	savefile_key = "overallvol"
	default_value = 100

/datum/preference/numeric/volume/overall/apply_to_client(client/client, value)
	client.update_slider_channels()
	SSpoint_ambience.listener_prefs_changed(client)
	client.volume_power_menu?.effects_changed = TRUE

/// Sound Effects: everything sent through playsound_local but instruments
/datum/preference/numeric/volume/effects
	savefile_key = "mastervol"

/datum/preference/numeric/volume/effects/apply_to_client(client/client, value)
	client.volume_power_menu?.effects_changed = TRUE

/// Instruments, the music box and the wax music device, which play at this in place of Sound Effects
/datum/preference/numeric/volume/instruments
	savefile_key = "instrumentvol"

/datum/preference/numeric/volume/instruments/apply_to_client(client/client, value)
	client.sync_instrument_volume()

/// World music on CHANNEL_MUSIC
/datum/preference/numeric/volume/music
	savefile_key = "musicvol"

/datum/preference/numeric/volume/music/apply_to_client(client/client, value)
	client.mob?.update_music_volume(CHANNEL_MUSIC, client.prefs.slider_volume(type))

/// Admin-played files on CHANNEL_ADMIN. Saves from before this slider existed start at the music volume
/datum/preference/numeric/volume/admin_music
	savefile_key = "adminmusicvol"
	priority = 2

/datum/preference/numeric/volume/admin_music/create_default_value(datum/preferences/prefs)
	return prefs.read_preference(/datum/preference/numeric/volume/music)

/datum/preference/numeric/volume/admin_music/apply_to_client(client/client, value)
	client.mob?.update_music_volume(CHANNEL_ADMIN, client.prefs.slider_volume(type))

/// Streamed browser music. Sent to the panel after Master scaling because the browser stores its own level
/datum/preference/numeric/volume/streamed_music
	savefile_key = "streamedmusicvol"

/datum/preference/numeric/volume/streamed_music/apply_to_client(client/client, value)
	client.tgui_panel?.set_streamed_volume()

/// Combat music. Saves from before this slider existed start at the music volume
/datum/preference/numeric/volume/combat_music
	savefile_key = "combatmusicvol"
	priority = 2

/datum/preference/numeric/volume/combat_music/create_default_value(datum/preferences/prefs)
	return prefs.read_preference(/datum/preference/numeric/volume/music)

/datum/preference/numeric/volume/combat_music/apply_to_client(client/client, value)
	if(!client.mob?.cmode)
		return
	var/combat_volume = client.prefs.slider_volume(type)
	for(var/channel in list(CHANNEL_BUZZ, CHANNEL_CMUSIC1, CHANNEL_CMUSIC2, CHANNEL_CMUSIC3, CHANNEL_CMUSIC4))
		client.mob.update_music_volume(channel, combat_volume)

/// Lobby music
/datum/preference/numeric/volume/lobby_music
	savefile_key = "lobbymusicvol"

/datum/preference/numeric/volume/lobby_music/apply_to_client(client/client, value)
	if(isnewplayer(client.mob))
		client.mob.update_music_volume(CHANNEL_LOBBYMUSIC, client.prefs.slider_volume(type))

/// Area ambience and rain
/datum/preference/numeric/volume/ambience
	savefile_key = "ambiencevol"

/datum/preference/numeric/volume/ambience/apply_to_client(client/client, value)
	var/ambience_volume = client.prefs.slider_volume(type)
	client.mob?.update_channel_volume(CHANNEL_AMBIENCE, ambience_volume)
	client.mob?.update_channel_volume(CHANNEL_RAIN, ambience_volume)

/// Point ambience, never scaled by Sound Effects and by Master only while not independent. See point_ambience_volume()
/datum/preference/numeric/volume/point_ambience
	savefile_key = "pointambiencevol"
	default_value = 100

/datum/preference/numeric/volume/point_ambience/apply_to_client(client/client, value)
	SSpoint_ambience.listener_prefs_changed(client)

/// Keeps point ambience on its own slider instead of scaling it by Master
/datum/preference/toggle/point_ambience_independent
	savefile_key = "pointambience_independent"

/datum/preference/toggle/point_ambience_independent/apply_to_client(client/client, value)
	SSpoint_ambience.listener_prefs_changed(client)

/// Point ambience categories the player turned off. A set bit disables, so an unset value is all on
/datum/preference/bitflags/point_ambience_toggles
	savefile_key = "point_ambience_toggles"
	flags = list(
		"point_ambience" = SOUND_DISABLE_POINT_AMBIENCE,
		"point_ambience_torch" = SOUND_DISABLE_TORCH_AMBIENCE,
	)

/datum/preference/bitflags/point_ambience_toggles/apply_to_client(client/client, value)
	SSpoint_ambience.listener_prefs_changed(client)
