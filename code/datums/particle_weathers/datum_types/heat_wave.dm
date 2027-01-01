/particles/weather/heat
	icon = 'icons/effects/96x96.dmi'
	icon_state = "smoke-static-lowtrans"
	color      = "#ffc88a"


	// Slow vertical lift
	gravity = list(0, 0.1, 0)

	// Gentle wobble drift
	drift = generator("circle", 0, 0.3)

	lifespan = 60
	fade = 20
	fadein = 20

	friction = 0.1

	transform = null

	maxSpawning = 1.45
	minSpawning = 0.6
	wind = 0.1

/datum/particle_weather/heat_wave
	name = "Heatwave"
	desc = "The air ripples with brutal, suffocating heat."

	particleEffectType = /particles/weather/heat

	warning_message = span_greenannounce("A brutal heatwave rolls across the realm, warping the very air.")
	late_warning_message = span_greenannounce("The air becomes stifling and unbearably still.")
	scale_vol_with_severity = TRUE

	weather_sounds = list(/datum/looping_sound/sandstorm)
	indoor_weather_sounds = list(/datum/looping_sound/wind)

	minSeverity = 40
	maxSeverity = 100
	maxSeverityChange = 50
	severitySteps = 50


	probability = 1

/datum/particle_weather/heat_wave/weather_act(mob/living/L)
	if(ishuman(L))
		var/mob/living/carbon/human/H = L
		H.apply_weather_temperature(rand(1.5,4))
	else
		L.adjust_bodytemperature(rand(1.5,4))
