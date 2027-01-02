/// How many steps the particles take to thin out when a weather ends
#define WEATHER_TAPER_STEPS 5
/// Time between two of those steps
#define WEATHER_TAPER_INTERVAL (2 SECONDS)

/// Falling or drifting weather. New() spreads the particles over one patch of WEATHER_PATCH_SIZE that repeats across the world, so
/// spawning is per patch, and lifespan must end before they travel further than WEATHER_PATCH_SIZE
/// Clients keep the last value of any var that a new particles object leaves unset, so every var that a weather may set needs a value here
/particles/weather
	spawning = 0
	var/wind = 0 //Left/Right maximum movement increase per tick
	/// Which way the wind blows: 1 for right, -1 for left. Picked at random when left at 0
	var/wind_sign = 0
	/// Whether new particles are rotated to point along their fall. For streaks such as rain drops
	var/tilt_with_wind = FALSE
	/// Sideways gravity before wind is added
	var/calm_gravity_x = 0
	var/maxSpawning = 0 //Max spawner - Recommend you use this over Spawning, so severity can ease it in
	var/minSpawning = 0 //Weather should start with 0, but when easing, it will never go below this
	icon = 'icons/effects/particles/particle.dmi'


	spawning = 0
	width                  = WEATHER_PATCH_SIZE * 2
	height                 = WEATHER_PATCH_SIZE * 2
	count                  = 3000 // 3000 particles
	bound1                 = list(-WEATHER_PATCH_SIZE,-WEATHER_PATCH_SIZE,-10)
	bound2                 = list(WEATHER_PATCH_SIZE,WEATHER_PATCH_SIZE,10)
	lifespan               = 285   // live for 30s max (fadein + lifespan + fade)
	fade                   = 10    // 1s fade out
	fadein				   = 5     // 0.5s fade in
	color                  = "#ffffff"
	friction               = 0
	spin                   = 0
	rotation               = 0
	grow                   = list(0, 0)
	scale                  = list(1, 1)

	//Obnoxiously 3D -- INCREASE Z level to make them further away
	transform = list(
		1, 0, 0, 0,
		0, 1, 0, 0,
		0, 0, 1, 1/4, //Get twice as Small every 4 Z
		0, 0, 0, 1
	)

/particles/weather/New()
	. = ..()
	if(wind)
		calm_gravity_x = gravity[1]
		wind_sign ||= pick(-1, 1)
	spread_over_patch()

/// Spawns the particles evenly over one repeating patch, offset so that the way they travel is centered on the picture
/particles/weather/proc/spread_over_patch()
	var/half_patch = WEATHER_PATCH_SIZE / 2
	var/offset_x = clamp(get_travel(gravity[1] + wind * wind_sign) / -2, -half_patch, half_patch)
	var/offset_y = clamp(get_travel(gravity[2]) / -2, -half_patch, half_patch)
	position = generator("box", list(offset_x - half_patch, offset_y - half_patch, 0), list(offset_x + half_patch, offset_y + half_patch, 0))

/// Returns how far a particle gets in its lifespan under a constant acceleration, in pixels
/particles/weather/proc/get_travel(acceleration)
	if(!friction)
		return acceleration * lifespan ** 2 / 2
	var/kept_speed = 1 - friction
	return acceleration * kept_speed / friction * (lifespan - kept_speed * (1 - kept_speed ** lifespan) / friction)

/// Blows the particles sideways, with severityMod as the share of the maximum wind
/particles/weather/proc/apply_wind(severityMod)
	if(!wind)
		return
	var/list/new_gravity = gravity
	new_gravity[1] = calm_gravity_x + wind * wind_sign * severityMod
	gravity = new_gravity
	if(tilt_with_wind)
		rotation = arctan(-new_gravity[2], -new_gravity[1])

//Animate particle effect to a severity
/particles/weather/proc/animateSeverity(severityMod)

	//If we have no severity, just stop spawning
	if(!severityMod)
		spawning = 0
		return

	var newSpawning = max(minSpawning, maxSpawning * severityMod)

	//The higher the severity, the faster the change - elastic easing for flappy wind
	spawning = newSpawning
	apply_wind(severityMod)

/**
 * Shitty particle weather by Gomble
 * Causes weather to occur on a z level in certain area types
 *
 * The effects of weather occur across an entire z-level. For instance, lavaland has periodic ash storms that scorch most unprotected creatures.
 * Weather always occurs on different z levels at different times, regardless of weather type.
 * Can have custom durations, targets, and can automatically protect indoor areas.
 *
 */


/datum/particle_weather

	// ==== Modify these ====

	/// name of weather
	var/name = "space wind"
	/// description of weather
	var/desc = "Heavy gusts of wind blanket the area, periodically knocking down anyone caught in the open."

	//messages to send at different severities
	var/list/weather_messages = list()
	//warning message that plays when weather is picked
	var/warning_message
	//warning message just before weather fires
	var/late_warning_message = span_greenannounce("The realms wind blows as weather begins to turn.")
	// Sounds to play at different severities - order from lowest to highest
	var/list/weather_sounds = list()
	var/list/indoor_weather_sounds = list()

	//Scale volume with severity - good for if you only have 1 sound
	var/scale_vol_with_severity = FALSE

	//Our particle effect to display - min/max severity effects its wind and count
	var/particles/weather/particleEffectType = /particles/weather/rain


	/// See above - this is the lowest possible duration
	var/weather_duration_lower = 1 MINUTES
	/// See above - this is the highest possible duration
	var/weather_duration_upper = 3 MINUTES

	// Keep this between 1 and 100
	// Gentle rain shouldn't use the max rain wind speed, nor should a storm be a gentle breeze
	var/minSeverity = 1
	var/maxSeverity = 100
	//We will increase or decrease our severity by a random amount up to this value
	//If 0, we will pick a random value between min and max
	var/maxSeverityChange = 20
	//The number of times we will change our severity over the duration
	var/severitySteps = 5
	/// Used by mobs to prevent them from being affected by the weather
	var/immunity_type = TRAIT_WEATHER_IMMUNE
	/// Weight amongst other eligible weather. If zero, will never happen randomly.
	var/probability = 0

	/// The map weather type to target
	var/target_trait

	// ==== Dont modify these ====

	//Times we have stepped severity
	var/severityStepsTaken = 0

	var/running = FALSE

	//Current severity - used for scaling effects, particle appearance, etc.
	var/severity = 0

	/// Whether a barometer can predict when the weather will happen
	var/barometer_predictable = FALSE
	/// For barometers to know when the next storm will hit
	var/next_hit_time = 0

	/// In deciseconds, how long the weather lasts once it begins
	var/weather_duration = 0

	//assoc list of mob=looping_sound
	var/list/currentSounds = list()

	//assoc list of mob=timestamp -> Next time we can send a message
	var/list/messagedMobs = list()

	/// Assoc list of mob = world.time from which it can be washed again
	var/list/next_wash = list()

	var/last_message = ""

	var/filter_type
	var/secondary_filter_type
	var/forecast_tag

	var/datum/weather_effect/weather_special_effect

/datum/particle_weather/proc/severityMod()
	return max(0.3, severity / maxSeverity)
/*
* arbitrary effects to run every time the particle_weather SS ticks
* for storms this might be a random chance for lightning, etc.
*/
/datum/particle_weather/proc/tick()
	return

/datum/particle_weather/Destroy()

	// Remove particle effect if it exists
	if(SSParticleWeather?.particleEffect)
		qdel(SSParticleWeather.particleEffect)
		SSParticleWeather.particleEffect = null

	// Clear subsystem references
	if(SSParticleWeather?.runningWeather == src)
		SSParticleWeather.runningWeather = null

	if(SSParticleWeather?.queued_weather == src)
		SSParticleWeather.queued_weather = null

	for(var/S in currentSounds)
		var/datum/looping_sound/looping_sound = currentSounds[S]
		if(istype(looping_sound))
			looping_sound.stop()
			qdel(looping_sound)
	return ..()

/**
 * Starts the actual weather and effects from it
 *
 * Updates area overlays and sends sounds and messages to mobs to notify them
 * Begins dealing effects from weather to mobs in the area
 *
 */
/datum/particle_weather/proc/start(color)
	var/datum/controller/subsystem/ParticleWeather/PW = SSParticleWeather

	if(PW.queued_weather == src)	//We want to clear weather from the subsystem 'queued_weather' on start
		PW.queued_weather = null
		PW.queued_weather_start_time = null
	if(running)
		return //some cheeky git has started you early
	weather_duration = rand(weather_duration_lower, weather_duration_upper)
	running = TRUE
	addtimer(CALLBACK(src, PROC_REF(wind_down)), weather_duration)

	show_visuals(color)
	for(var/atom/movable/screen/plane_master/weather_effect/plane as anything in PW.weather_planes)
		plane.update_masks()
	for(var/client/viewer as anything in GLOB.clients)
		viewer.follow_weather()

	//Always step severity to start
	ChangeSeverity()
	// Once weather actually starts, forecast is consumed
	GLOB.forecast = null

/// Puts the weather into the shared picture, in an optional color
/datum/particle_weather/proc/show_visuals(color)
	if(!particleEffectType)
		return
	SSParticleWeather.particleEffect = new particleEffectType
	SSParticleWeather.patch.emitter.particles = SSParticleWeather.particleEffect
	SSParticleWeather.patch.emitter.color = color

/datum/particle_weather/proc/ChangeSeverity()
	if(!running)
		return
	severityStepsTaken++

	if(maxSeverityChange == 0)
		severity = rand(minSeverity, maxSeverity)
	else
		var/newSeverity = severity + rand(-maxSeverityChange,maxSeverityChange)
		newSeverity = min(max(newSeverity,minSeverity), maxSeverity)
		severity = newSeverity


	if(SSParticleWeather.particleEffect)
		SSParticleWeather.particleEffect.animateSeverity(severityMod())

	//Send new severity message if the message has changed
	if(last_message != scale_range_pick(minSeverity, maxSeverity, severity, weather_messages))
		messagedMobs = list()

	//Tick on
	if(severityStepsTaken < severitySteps)
		addtimer(CALLBACK(src, PROC_REF(ChangeSeverity)), weather_duration / severitySteps)


/**
 * Weather enters the winding down phase, stops effects
 *
 * Thins out the particles over several steps, then ends the weather once the last ones are gone
 *
 */
/datum/particle_weather/proc/wind_down(steps_left = WEATHER_TAPER_STEPS)
	if(QDELETED(src))
		return
	var/particles/weather/effect = SSParticleWeather.particleEffect
	var/remaining_share = (steps_left - 1) / steps_left
	severity *= remaining_share
	effect?.spawning *= remaining_share
	if(steps_left > 1)
		addtimer(CALLBACK(src, PROC_REF(wind_down), steps_left - 1), WEATHER_TAPER_INTERVAL)
		return

	//Wait for the last particle to fade, then qdel yourself
	addtimer(CALLBACK(src, PROC_REF(end)), effect ? effect.lifespan + effect.fade : 0)


/**
 * Fully ends the weather
 *
 * Effects no longer occur and particles are wound down
 * Removes weather from processing completely
 *
 */
/datum/particle_weather/proc/end()
	running = FALSE
	for(var/mob/living/M in currentSounds)
		if(M.client)
			stop_weather_sound_effect(M)
	SSParticleWeather.stopWeather()


/**
 * Returns TRUE if the living mob can hear the weather (you might be immune, but you get to listen to the pitter patter)
 */
/datum/particle_weather/proc/can_weather(mob/living/mob_to_check)
	var/turf/mob_turf = get_turf(mob_to_check)

	if(!mob_turf)
		return FALSE

	if(!mob_turf.outdoor_effect || mob_turf.outdoor_effect.weatherproof)
		return FALSE

	return TRUE

/**
 * Returns TRUE if the living mob can be affected by the weather
 */
/datum/particle_weather/proc/can_weather_effect(mob/living/mob_to_check)

	//If mob is not in a turf
	var/turf/mob_turf = get_turf(mob_to_check)
	var/atom/loc_to_check = mob_to_check.loc
	while(loc_to_check != mob_turf)
		if((immunity_type && HAS_TRAIT(loc_to_check, immunity_type)) || HAS_TRAIT(loc_to_check, TRAIT_WEATHER_IMMUNE))
			return
		loc_to_check = loc_to_check.loc

	return TRUE

/**
 * Try to do weather effects - if we can hear sound, play it
 * If we are affected by weather (i.e damage), do effect and send severity message
 */
/datum/particle_weather/proc/try_weather_act(mob/living/L)
	if(isnull(messagedMobs[L]))
		messagedMobs[L] = 0
		RegisterSignal(L, COMSIG_QDELETING, PROC_REF(forget_mob), override = TRUE)
	if(!can_weather(L))
		weather_sound_effect(L, FALSE)
		messagedMobs[L] = 0 //resend a message next time they go outside
		return

	weather_sound_effect(L)
	if(can_weather_effect(L))
		weather_act(L)
		if(!messagedMobs[L] || world.time > messagedMobs[L])
			weather_message(L) //Try not to spam

//Overload with weather effects
/datum/particle_weather/proc/weather_act(mob/living/L)
	return

/// Washes a mob and what it holds or carries on its back, once every few seconds
/datum/particle_weather/proc/wash(mob/living/L, clean)
	if(next_wash[L] > world.time)
		return
	next_wash[L] = world.time + rand(3 SECONDS, 5 SECONDS)
	wash_atom(L, clean)
	var/list/carried = L.held_items.Copy()
	if(iscarbon(L))
		var/mob/living/carbon/C = L
		carried += list(C.backr, C.backl)
	for(var/obj/item/I in carried)
		wash_obj(I, clean)

//weather effects for objects
/datum/particle_weather/proc/weather_obj_act(obj/L)
	if(QDELETED(L))
		return

	var/turf/obj_turf = get_turf(L)
	var/datum/outdoor_info/outdoors = obj_turf?.outdoor_effect
	if(outdoors && !outdoors.weatherproof)
		L.weather_act_on(target_trait, severity)

//Not using looping_sounds properly. somebody smart should fix this //actually this kind of works, just done a bit backwards
/datum/particle_weather/proc/weather_sound_effect(mob/living/L, outside = TRUE)
	var/datum/looping_sound/currentSound = currentSounds[L]
	if(currentSound)
		// Only changed severity needs a channel update. This runs every pass for every listener
		if(scale_vol_with_severity)
			var/severity_volume = initial(currentSound.volume) * severityMod()
			if(severity_volume != currentSound.volume)
				currentSound.set_volume(severity_volume)
		if(!currentSound.is_active()) //don't restart already playing sounds
			currentSound.start()
		return

	var/tempSound

	if(!outside)
		tempSound = scale_range_pick(minSeverity, maxSeverity, severity, indoor_weather_sounds)
	else
		tempSound = scale_range_pick(minSeverity, maxSeverity, severity, weather_sounds)

	if(tempSound)
		currentSound = new tempSound(L, FALSE, TRUE, CHANNEL_WEATHER)
		currentSounds[L] = currentSound
		// Nothing is playing yet, so initial volume needs no channel update
		if(scale_vol_with_severity)
			currentSound.volume = initial(currentSound.volume) * severityMod()
		currentSound.start()

/datum/particle_weather/proc/stop_weather_sound_effect(mob/living/L)
	var/datum/looping_sound/currentSound = currentSounds[L]
	if(currentSound)
		currentSounds -= L // Remove the key as well as deleting the loop, so the map retains no dead listener entry
		qdel(currentSound)

/datum/particle_weather/proc/forget_mob(mob/living/source)
	SIGNAL_HANDLER
	stop_weather_sound_effect(source)
	messagedMobs -= source
	next_wash -= source

/datum/particle_weather/proc/weather_message(mob/living/L)
	messagedMobs[L] = world.time + 30 SECONDS //Chunky delay - this spams otherwise - Severity changes and going indoors resets this timer
	last_message = scale_range_pick(minSeverity, maxSeverity, severity, weather_messages)
	if(last_message)
		to_chat(L, last_message)

/client/proc/run_particle_weather()
	set category = "Game Master.Events"
	set name = "Weather - Particle"
	set desc = "Triggers a particle weather"


	if(!holder)
		return

	var/weather_type = input("Choose a weather", "Weather")  as null|anything in sortList(subtypesof(/datum/particle_weather), /proc/cmp_typepaths_asc)
	if(!weather_type)
		return

	SSParticleWeather.run_weather(weather_type, TRUE)

	message_admins("[key_name_admin(usr)] started weather of type [weather_type].")
	log_admin("[key_name(usr)] started weather of type [weather_type].")
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Run Particle Weather")

/client/proc/run_custom_particle_weather()
	set category = "Game Master.Events"
	set name = "Weather - Color Particle"
	set desc = "Triggers a particle weather"



	if(!holder)
		return

	var/weather_type = input("Choose a weather", "Weather")  as null|anything in sortList(subtypesof(/datum/particle_weather), /proc/cmp_typepaths_asc)
	if(!weather_type)
		return

	var/static/list/selectable_colors = list(
	"Base Rain" = "#ccffff",
	"Base Snow" = "#ffffff",
	"Black" = "#414143",
	"Olive" = "#98bf64",
	"Green" = "#428138",
	"Magenta" = "#962e5c",
	"Red" = "#a32121",
	"Gold" = "#f9a602"
	)

	var/color = input("Choose a weather color", "Weather")  as null|anything in selectable_colors
	if(!color )
		color = "#ccffff" //base rain color

	SSParticleWeather.run_weather(weather_type, TRUE, color)

	message_admins("[key_name_admin(usr)] started weather of type [weather_type].")
	log_admin("[key_name(usr)] started weather of type [weather_type].")
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Run Custom Particle Weather")



/datum/weather_effect
	var/name = "effect"
	var/probability = 0
	var/datum/particle_weather/initiator_ref

/datum/weather_effect/proc/effect_affect(turf/target_turf)
	return FALSE

/turf/Exit(atom/movable/AM, atom/newLoc)
	. = ..()

	if(!isturf(newLoc))
		return
	if(!ishuman(AM))
		return

	var/mob/living/victim = AM

	if(!victim.mind)
		return
	if(!SSParticleWeather.runningWeather)
		return
	if(!SSParticleWeather.runningWeather.running)
		return

	var/turf/current_turfarea = loc
	var/turf/next_turfarea = newLoc.loc

	if(current_turfarea.type == next_turfarea.type)
		return

	if(
		istype(current_turfarea, /area/rogue/indoors) && istype(next_turfarea, /area/rogue/outdoors) || \
		istype(next_turfarea, /area/rogue/indoors) && istype(current_turfarea, /area/rogue/outdoors)
	)
		SSParticleWeather.runningWeather.stop_weather_sound_effect(victim)

/datum/particle_weather/proc/send_warning()
	if(!warning_message)
		return

	for(var/mob/living/M in GLOB.player_list)
		if(!M.client)
			continue
		if(can_weather(M))
			to_chat(M, warning_message)
	notify_queued()

/datum/particle_weather/proc/notify_queued()
	for (var/obj/item/barometer/B in GLOB.weather_observers)
		if (QDELETED(B))
			continue
		B.on_weather_queued(src)

/datum/particle_weather/proc/send_late_warning()
	if(!late_warning_message)
		return

	for(var/mob/living/M in GLOB.player_list)
		if(!M.client)
			continue
		if(can_weather(M))
			to_chat(M, late_warning_message)

#undef WEATHER_TAPER_STEPS
#undef WEATHER_TAPER_INTERVAL
