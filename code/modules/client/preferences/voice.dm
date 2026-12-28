/// How your character sounds and how their speech is written
/datum/preference_group/voice
	category = "Voice"
	name = "Voice"
	icon = "comment"
	entry_order = list(
		/datum/preference/choiced/listed/voice_type,
		/datum/preference/choiced/listed/voice_pack,
		/datum/preference/numeric/clamped/voice_pitch,
		/datum/preference/choiced/listed/accent,
		/datum/preference/choiced/listed/mannerism,
	)

/// Shown with the preview of how others see the character
/datum/preference_group/seen_by_others
	category = "Description"
	name = "Seen by Others"

/// The blips played while your character talks
/datum/preference_group/vocal_bark
	category = "Voice"
	name = "Vocal Bark"
	desc = "The short sounds others hear while your character talks."
	icon = "volume-up"
	entry_order = list(
		/datum/preference/choiced/listed/bark,
		/datum/preference/numeric/clamped/bark/speed,
		/datum/preference/numeric/clamped/bark/pitch,
		/datum/preference/numeric/clamped/bark/variance,
		/datum/preference/numeric/clamped/bark/volume,
	)

/// Whether emotes use the masculine, feminine or androgynous sounds
/datum/preference/choiced/listed/voice_type
	savefile_key = "voice_type"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = VOICE_TYPE_MASC
	group = /datum/preference_group/voice
	name = "Voice"
	desc = "Which set of sounds your character makes when emoting, such as screams and laughs."

/datum/preference/choiced/listed/voice_type/get_choices()
	return GLOB.voice_types_list

/// Emote sounds that replace the ones from voice type, race and class
/datum/preference/choiced/listed/voice_pack
	savefile_key = "voice_pack"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = VOICE_PACK_DEFAULT
	group = /datum/preference_group/voice
	name = "Voice Pack"
	desc = "Emote sounds that replace your Voice and any racial or class voice pack. Default keeps those."

/datum/preference/choiced/listed/voice_pack/get_choices()
	return GLOB.voice_packs_list

/// Colour of your name in chat
/datum/preference/color/bare/voice
	savefile_key = "voice_color"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = "a0a0a0"
	group = /datum/preference_group/seen_by_others
	name = "Voice Color"
	desc = "The color of your character's name when they speak, and of your name in OOC. Dark colors are refused."
	refusal = "This voice color is too dark for mortals."

/datum/preference/color/bare/voice/is_valid(value)
	return ..() && color_hex2num("#[value]") >= 230

/// Pitch of your emote sounds
/datum/preference/numeric/clamped/voice_pitch
	savefile_key = "voice_pitch"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = 1
	minimum = MIN_VOICE_PITCH
	maximum = MAX_VOICE_PITCH
	step = 0.01
	group = /datum/preference_group/voice
	name = "Voice Pitch"
	desc = "The pitch of your emote sounds. Lower is deeper."

/// Text replacements and font for your speech
/datum/preference/choiced/listed/accent
	savefile_key = "char_accent"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = "No accent"
	group = /datum/preference_group/voice
	name = "Accent"
	desc = "Rewrites what you say in an accent. Picking one shows an example in chat."

/datum/preference/choiced/listed/accent/get_choices()
	return GLOB.character_accents

/datum/preference/choiced/listed/accent/change_from_ui(datum/preferences/prefs, value)
	. = ..()
	if(.)
		prefs.preview_speech()

/// A speech habit, such as a stutter
/datum/preference/choiced/listed/mannerism
	savefile_key = "char_mannerism"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = "No mannerism"
	group = /datum/preference_group/voice
	name = "Speech Mannerism"
	desc = "A habit added to what you say, on top of your accent. Picking one shows an example in chat."

/datum/preference/choiced/listed/mannerism/get_choices()
	return GLOB.character_mannerisms

/datum/preference/choiced/listed/mannerism/change_from_ui(datum/preferences/prefs, value)
	. = ..()
	if(.)
		prefs.preview_speech()

/// The id of the /datum/bark your character talks with. Change it through set_bark_id()
/datum/preference/choiced/listed/bark
	savefile_key = "bark_id"
	savefile_identifier = PREFERENCE_CHARACTER
	group = /datum/preference_group/vocal_bark
	name = "Sound"
	desc = "The sound your character makes while talking. Each sound allows its own range of speed, pitch and variance."

/datum/preference/choiced/listed/bark/get_choices()
	return GLOB.bark_list

/datum/preference/choiced/listed/bark/get_choice_name(choice)
	var/datum/bark/bark = GLOB.bark_list[choice]
	return bark::name

/datum/preference/choiced/listed/bark/is_choice_offered(datum/preferences/prefs, choice)
	var/datum/bark/bark_type = GLOB.bark_list[choice]
	if(initial(bark_type.ignore))
		return FALSE
	var/list/allowed = initial(bark_type.ckeys_allowed)
	return !allowed || (prefs?.parent?.ckey in allowed)

/datum/preference/choiced/listed/bark/create_default_value(datum/preferences/prefs)
	return pick(GLOB.bark_random_list)

/datum/preference/choiced/listed/bark/change_from_ui(datum/preferences/prefs, value)
	if(!is_valid(value) || !is_choice_offered(prefs, value))
		return FALSE
	prefs.set_bark_id(value)
	return TRUE

/// A bark number whose range depends on the chosen bark
/datum/preference/numeric/clamped/bark
	abstract_type = /datum/preference/numeric/clamped/bark
	savefile_identifier = PREFERENCE_CHARACTER
	priority = 2
	group = /datum/preference_group/vocal_bark

/// Characters per bark
/datum/preference/numeric/clamped/bark/speed
	savefile_key = "bark_speed"
	default_value = BARK_SPEED_BASELINE
	minimum = BARK_DEFAULT_MINSPEED
	maximum = BARK_DEFAULT_MAXSPEED
	name = "Speed"
	desc = "How far apart the sounds are. Higher is slower."

/datum/preference/numeric/clamped/bark/speed/get_range(datum/preferences/prefs)
	var/datum/bark/bark_type = prefs.get_bark_type()
	return list(initial(bark_type.minspeed), initial(bark_type.maxspeed))

/// Base pitch of the bark
/datum/preference/numeric/clamped/bark/pitch
	savefile_key = "bark_pitch"
	default_value = 1
	minimum = BARK_DEFAULT_MINPITCH
	maximum = BARK_DEFAULT_MAXPITCH
	step = 0.01
	name = "Pitch"
	desc = "How high the sound is. Lower is deeper."

/datum/preference/numeric/clamped/bark/pitch/get_range(datum/preferences/prefs)
	var/datum/bark/bark_type = prefs.get_bark_type()
	return list(initial(bark_type.minpitch), initial(bark_type.maxpitch))

/// Random pitch change between barks
/datum/preference/numeric/clamped/bark/variance
	savefile_key = "bark_variance"
	default_value = 0.2
	minimum = BARK_DEFAULT_MINVARY
	maximum = BARK_DEFAULT_MAXVARY
	step = 0.01
	name = "Variance"
	desc = "How much the pitch wanders from one sound to the next."

/datum/preference/numeric/clamped/bark/variance/get_range(datum/preferences/prefs)
	var/datum/bark/bark_type = prefs.get_bark_type()
	return list(initial(bark_type.minvariance), initial(bark_type.maxvariance))

/// Loudness of the bark for everyone who hears it
/datum/preference/numeric/clamped/bark/volume
	savefile_key = "bark_volume"
	default_value = 70
	minimum = 10
	maximum = 70
	name = "Volume"
	desc = "How loud your character's bark is for everyone who hears it."

/// Returns the /datum/bark typepath this character talks with
/datum/preferences/proc/get_bark_type()
	return GLOB.bark_list[read_preference(/datum/preference/choiced/listed/bark)]

/// Sets the bark, and moves its speed, pitch and variance into the new bark's ranges
/datum/preferences/proc/set_bark_id(bark_id)
	if(!write_preference(/datum/preference/choiced/listed/bark, bark_id))
		return
	for(var/entry_type in typesof(/datum/preference/numeric/clamped/bark) - /datum/preference/numeric/clamped/bark)
		write_preference(entry_type, read_preference(entry_type))

/// Shows the player an example sentence with their accent and mannerism
/datum/preferences/proc/preview_speech()
	var/accent = read_preference(/datum/preference/choiced/listed/accent)
	var/mannerism = read_preference(/datum/preference/choiced/listed/mannerism)
	var/test_message = "Hello friend, yes this is good. My Lord rides through the Duchy with servants and soldiers; the captain and sergeant guard the church while archers and cavalry hold the north road. My sword and shield are sharp, the water flows refreshingly, and we thank the Duke before saying goodbye."
	var/preview_text = apply_mannerism_preview(mannerism, apply_accent_preview(accent, test_message) || test_message)
	var/list/accent_preview_spans = GLOB.accent_spans[accent]
	if(length(accent_preview_spans))
		preview_text = "<span class='[accent_preview_spans[1]]'>[preview_text]</span>"
	to_chat(parent, span_info("<b>[accent], [mannerism]:</b> [preview_text]"))

/// Plays the bark to this player as if their character said a short line
/datum/preferences/proc/preview_bark()
	if(SSticker.current_state == GAME_STATE_STARTUP) //Timers don't tick at all during game startup, so let's just give an error message
		to_chat(parent, "<span class='warning'>Bark previews can't play during initialization!</span>")
		return
	if(!COOLDOWN_FINISHED(src, bark_previewing))
		return
	if(!parent || !parent.mob)
		return
	COOLDOWN_START(src, bark_previewing, (5 SECONDS))
	var/speed = read_preference(/datum/preference/numeric/clamped/bark/speed)
	var/pitch = read_preference(/datum/preference/numeric/clamped/bark/pitch)
	var/variance = read_preference(/datum/preference/numeric/clamped/bark/variance)
	var/volume = read_preference(/datum/preference/numeric/clamped/bark/volume)
	var/atom/movable/barkbox = new(get_turf(parent.mob))
	barkbox.set_bark(read_preference(/datum/preference/choiced/listed/bark))
	var/total_delay = 0
	for(var/i in 1 to (round((32 / speed)) + 1))
		addtimer(CALLBACK(barkbox, TYPE_PROC_REF(/atom/movable, bark), list(parent.mob), 7, volume, BARK_DO_VARY(pitch, variance)), total_delay)
		total_delay += rand(DS2TICKS(speed/4), DS2TICKS(speed/4) + DS2TICKS(speed/4)) TICKS
	QDEL_IN(barkbox, total_delay)
