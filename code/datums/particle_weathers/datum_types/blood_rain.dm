/datum/particle_weather/blood_rain_gentle
	name = "Strange Rain"
	desc = "Gentle Rain, la la description."
	particleEffectType = /particles/weather/rain/blood
	warning_message = span_greenannounce("The air grows heavy- something is very wrong.")
	late_warning_message = span_userdanger("A metallic scent fills the air. Something is wrong with the sky...")
	scale_vol_with_severity = TRUE
	weather_sounds = list(/datum/looping_sound/rain)
	indoor_weather_sounds = list(/datum/looping_sound/indoor_rain)

	minSeverity = 1
	maxSeverity = 15
	maxSeverityChange = 2
	severitySteps = 5
	immunity_type = TRAIT_RAINSTORM_IMMUNE
	probability = 10
	target_trait = PARTICLEWEATHER_BLOODRAIN

/datum/particle_weather/blood_rain_gentle/weather_act(mob/living/L)
	L.adjust_fire_stacks(-100)
	L.SoakMob(FULL_BODY)
	if(issimple(L))
		return
	if(ishuman(L))
		var/mob/living/carbon/human/M = L
		M.stain_with_blood_rain()
		if(M.patron && (istype(M.patron, /datum/patron/inhumen/graggar)||istype(M.patron, /datum/patron/inhumen/zizo)))
			M.add_stress(/datum/stressevent/bloodrevel)
		else
			M.add_stress(/datum/stressevent/bloodrain)

/datum/particle_weather/blood_rain_storm
	name = "Strange Rainstorm"
	desc = "Gentle Rain, la la description."
	particleEffectType = /particles/weather/rain/blood
	warning_message = span_greenannounce("The air grows heavy- something is very wrong.")
	late_warning_message = span_greenannounce("A metallic scent fills the air. Something is wrong with the sky...")
	scale_vol_with_severity = TRUE
	weather_sounds = list(/datum/looping_sound/storm)
	indoor_weather_sounds = list(/datum/looping_sound/indoor_rain)

	minSeverity = 4
	maxSeverity = 100
	maxSeverityChange = 50
	severitySteps = 50
	immunity_type = TRAIT_RAINSTORM_IMMUNE
	probability = 10
	target_trait = PARTICLEWEATHER_BLOODRAIN

/datum/particle_weather/blood_rain_storm/weather_act(mob/living/L)
	L.adjust_fire_stacks(-100)
	L.SoakMob(FULL_BODY)
	if(issimple(L))
		return
	if(ishuman(L))
		var/mob/living/carbon/human/M = L
		M.stain_with_blood_rain()
		if(M.patron && (istype(M.patron, /datum/patron/inhumen/graggar)||istype(M.patron, /datum/patron/inhumen/zizo)))
			M.add_stress(/datum/stressevent/bloodrevel)
		else
			M.add_stress(/datum/stressevent/bloodrain)

/// Gradually bloodies the headwear, outermost clothing and hands, skipping whatever is already bloody
/mob/living/carbon/human/proc/stain_with_blood_rain()
	var/obj/item/outer_layer = cloak || wear_armor || wear_shirt || wear_pants
	for(var/atom/target as anything in list(head, outer_layer, gloves || src))
		if(target && prob(10) && !HAS_BLOOD_DNA(target))
			target.add_blood_DNA(list("Non-human DNA" = random_blood_type()))
			if(target == head)
				update_inv_head()
