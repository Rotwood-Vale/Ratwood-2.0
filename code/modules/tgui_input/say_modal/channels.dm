/// Every /datum/speech_channel by name, in the order Tab goes through them
GLOBAL_LIST_INIT(speech_channels, init_speech_channels())

/// Creates one of each speech channel
/proc/init_speech_channels()
	var/list/channels = list()
	for(var/channel_type in subtypesof(/datum/speech_channel))
		var/datum/speech_channel/channel = new channel_type
		channels[channel.name] = channel
	return channels

/// One place to speak in from the speech window (see /datum/speech_window)
/datum/speech_channel
	/// Shown in the window, and the key in GLOB.speech_channels
	var/name
	/// Color of the name in the window
	var/color
	/// The longest text it takes, in characters
	var/max_length = MAX_MESSAGE_LEN
	/// Whether the text may have line breaks
	var/multiline = FALSE
	/// Whether Tab stops here. Channels it skips are only reached with their own key
	var/cycles = TRUE
	/// Whether others see that the character is about to speak
	var/shows_typing = FALSE

/// Returns whether this player may use the channel right now, and tells them why not
/datum/speech_channel/proc/can_speak(client/user)
	return TRUE

/// Says the text. It is raw, and never empty
/datum/speech_channel/proc/speak(mob/speaker, text)
	CRASH("speak() is not implemented on [type]")

/datum/speech_channel/say
	name = "Say"
	color = "#e8dcc8"
	shows_typing = TRUE

/datum/speech_channel/say/speak(mob/speaker, text)
	speaker.say_verb(text)

/datum/speech_channel/whisper
	name = "Whisper"
	color = "#a9b8c9"

/datum/speech_channel/whisper/speak(mob/speaker, text)
	speaker.whisper_verb(text)

/datum/speech_channel/me
	name = "Me"
	color = "#c9a96e"
	max_length = MAX_MESSAGE_BIGME
	multiline = TRUE
	shows_typing = TRUE

/datum/speech_channel/me/speak(mob/speaker, text)
	if(length_char(text) > MAX_MESSAGE_LEN || findtext(text, "\n"))
		speaker.me_big_verb(text)
	else
		speaker.me_verb(text)

/datum/speech_channel/subtle
	name = "Subtle"
	color = "#b895c4"
	multiline = TRUE

/datum/speech_channel/subtle/speak(mob/speaker, text)
	speaker.subtle_emote(text)

/datum/speech_channel/looc
	name = "LOOC"
	color = "#7fb0c9"

/datum/speech_channel/looc/speak(mob/speaker, text)
	speaker.client.do_looc(text, FALSE)

/datum/speech_channel/dead
	name = "Dead"
	color = "#9a7fd1"
	cycles = FALSE

/datum/speech_channel/dead/can_speak(client/user)
	if(isobserver(user.mob) || user.holder)
		return TRUE
	to_chat(user, span_danger("I need to be a ghost to use dead-chat!"))
	return FALSE

/datum/speech_channel/dead/speak(mob/speaker, text)
	speaker.client.do_dsay(text)

/datum/speech_channel/admin
	name = "Admin"
	color = "#ff6a4d"
	cycles = FALSE

/datum/speech_channel/admin/can_speak(client/user)
	return !!user.holder

/datum/speech_channel/admin/speak(mob/speaker, text)
	speaker.client.cmd_admin_say(text)
