/mob/living/carbon/human/species/human/northern/frost_challenger
	var/voice_busy_until = 0
	var/pending_land_audio = FALSE
	var/list/native_voice_events = list()
	var/last_voice_clip

/mob/living/carbon/human/species/human/northern/frost_challenger/proc/pain_clip()
	var/ratio = 1 - (getBruteLoss() + getFireLoss() + getToxLoss() + getOxyLoss() + getCloneLoss()) / max(1, maxHealth)
	if(ratio <= 0.25)
		return 'modular/ratworld/frost_challenger/audio/pain25.ogg'
	if(ratio <= 0.5)
		return 'modular/ratworld/frost_challenger/audio/pain50.ogg'
	if(ratio <= 0.75)
		return 'modular/ratworld/frost_challenger/audio/pain75.ogg'
	return 'modular/ratworld/frost_challenger/audio/pain100.ogg'

/mob/living/carbon/human/species/human/northern/frost_challenger/proc/play_voice_clip(clip, priority = FALSE)
	if(!voice_enabled || !priority && world.time < voice_busy_until)
		return FALSE
	if(!voice_channel)
		voice_channel = SSsounds.reserve_sound_channel_for_datum(src)

	var/duration = 9
	if(clip == 'modular/ratworld/frost_challenger/audio/death.ogg')
		duration = 27
	else if(clip in list('modular/ratworld/frost_challenger/audio/kickeddown1.ogg', 'modular/ratworld/frost_challenger/audio/kickeddown2.ogg', 'modular/ratworld/frost_challenger/audio/kickeddown3.ogg'))
		duration = 15
	else if(clip == 'modular/ratworld/frost_challenger/audio/jump.ogg' || clip == 'modular/ratworld/frost_challenger/audio/land.ogg')
		duration = 6
	voice_busy_until = world.time + duration
	next_voice = voice_busy_until
	last_voice_clip = clip
	playsound(src, clip, 70, FALSE, channel = voice_channel)
	return TRUE

/mob/living/carbon/human/species/human/northern/frost_challenger/proc/play_native_voice(kind)
	native_voice_events[kind]++
	switch(kind)
		if("pain")
			return play_voice_clip(pain_clip())
		if("jump")
			return play_voice_clip('modular/ratworld/frost_challenger/audio/jump.ogg')
		if("land")
			if(world.time < voice_busy_until)
				pending_land_audio = TRUE
				return FALSE
			return play_voice_clip('modular/ratworld/frost_challenger/audio/land.ogg')
		if("knockdown")
			return play_voice_clip(pick('modular/ratworld/frost_challenger/audio/kickeddown1.ogg', 'modular/ratworld/frost_challenger/audio/kickeddown2.ogg', 'modular/ratworld/frost_challenger/audio/kickeddown3.ogg'), TRUE)

/mob/living/carbon/human/species/human/northern/frost_challenger/jump_action_resolve(atom/A, jadded, jrange, jextra)
	var/turf/before = get_turf(src)
	. = ..()
	if(!QDELETED(src) && stat != DEAD && !throwing && get_turf(src) != before && isopenturf(loc))
		play_native_voice("land")

/mob/living/carbon/human/species/human/northern/frost_challenger/Knockdown(amount, updating = TRUE, ignore_canstun = FALSE)
	var/was_down = !!IsKnockdown()
	. = ..()
	if(!was_down && IsKnockdown())
		challenger_ai?.cancel_sustain("knocked down")
		play_native_voice("knockdown")

/mob/living/carbon/human/species/human/northern/frost_challenger/SetKnockdown(amount, updating = TRUE, ignore_canstun = FALSE)
	var/was_down = !!IsKnockdown()
	. = ..()
	if(!was_down && IsKnockdown())
		challenger_ai?.cancel_sustain("knocked down")
		play_native_voice("knockdown")

/mob/living/carbon/human/species/human/northern/frost_challenger/AdjustKnockdown(amount, updating = TRUE, ignore_canstun = FALSE)
	var/was_down = !!IsKnockdown()
	. = ..()
	if(!was_down && IsKnockdown())
		challenger_ai?.cancel_sustain("knocked down")
		play_native_voice("knockdown")

/datum/emote/living/pain/frost_challenger
	key = "challengerpain"
	key_third_person = ""
	mob_type_allowed_typecache = /mob/living/carbon/human/species/human/northern/frost_challenger

/datum/emote/living/pain/frost_challenger/get_sound(mob/living/user)
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = user
	H.play_native_voice("pain")
	return null

/datum/emote/living/paincrit/frost_challenger
	key = "challengerpaincrit"
	key_third_person = ""
	mob_type_allowed_typecache = /mob/living/carbon/human/species/human/northern/frost_challenger

/datum/emote/living/paincrit/frost_challenger/get_sound(mob/living/user)
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = user
	H.play_native_voice("pain")
	return null

/datum/emote/living/scream/painscream/frost_challenger
	key = "challengerpainscream"
	key_third_person = ""
	mob_type_allowed_typecache = /mob/living/carbon/human/species/human/northern/frost_challenger

/datum/emote/living/scream/painscream/frost_challenger/get_sound(mob/living/user)
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = user
	H.play_native_voice("pain")
	return null

/datum/emote/living/painmoan/frost_challenger
	key = "challengerpainmoan"
	key_third_person = ""
	mob_type_allowed_typecache = /mob/living/carbon/human/species/human/northern/frost_challenger

/datum/emote/living/painmoan/frost_challenger/get_sound(mob/living/user)
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = user
	H.play_native_voice("pain")
	return null

/datum/emote/living/scream/agony/frost_challenger
	key = "challengeragony"
	key_third_person = ""
	mob_type_allowed_typecache = /mob/living/carbon/human/species/human/northern/frost_challenger

/datum/emote/living/scream/agony/frost_challenger/get_sound(mob/living/user)
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = user
	H.play_native_voice("pain")
	return null

/datum/emote/living/scream/firescream/frost_challenger
	key = "challengerfirescream"
	key_third_person = ""
	mob_type_allowed_typecache = /mob/living/carbon/human/species/human/northern/frost_challenger

/datum/emote/living/scream/firescream/frost_challenger/get_sound(mob/living/user)
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = user
	H.play_native_voice("pain")
	return null

/datum/emote/living/embed/frost_challenger
	key = "challengerembed"
	key_third_person = ""
	mob_type_allowed_typecache = /mob/living/carbon/human/species/human/northern/frost_challenger

/datum/emote/living/embed/frost_challenger/get_sound(mob/living/user)
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = user
	H.play_native_voice("pain")
	return null

/datum/emote/living/groin/frost_challenger
	key = "challengergroin"
	key_third_person = ""
	mob_type_allowed_typecache = /mob/living/carbon/human/species/human/northern/frost_challenger

/datum/emote/living/groin/frost_challenger/get_sound(mob/living/user)
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = user
	H.play_native_voice("pain")
	return null

/datum/emote/living/jump/frost_challenger
	key = "challengerjump"
	key_third_person = ""
	mob_type_allowed_typecache = /mob/living/carbon/human/species/human/northern/frost_challenger

/datum/emote/living/jump/frost_challenger/get_sound(mob/living/user)
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = user
	H.play_native_voice("jump")
	return null

/datum/emote/living/leap/frost_challenger
	key = "challengerleap"
	key_third_person = ""
	mob_type_allowed_typecache = /mob/living/carbon/human/species/human/northern/frost_challenger

/datum/emote/living/leap/frost_challenger/get_sound(mob/living/user)
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = user
	H.play_native_voice("jump")
	return null

/datum/emote/living/death/frost_challenger
	key = "challengerdeath"
	key_third_person = ""
	mob_type_allowed_typecache = /mob/living/carbon/human/species/human/northern/frost_challenger

/datum/emote/living/death/frost_challenger/get_sound(mob/living/user)
	return null
