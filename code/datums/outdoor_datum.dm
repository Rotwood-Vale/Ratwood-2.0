//todo: handle moving sunlight turfs - see various uses of get_turf in lighting_object


/*

Sunlight System

	Objects + Details
		Sunlight Objects (this file)
			- Grayscale version of lighting_object
			- Has 3 states
				- SKY_BLOCKED  (0)
					- Turfs that have an opaque turf above them. Has no light themselves but is affected by SKY_VISIBLE_BORDER
				- SKY_VISIBLE (1)
					- Turfs that with no opaque turfs above it (no roof, glass roof, etc), with no neighbouring SKY_BLOCKED tiles
					  Emits no light, but is fully white to display the overlay color
				- SKY_VISIBLE_BORDER  (2)
					- Turfs that with no opaque turfs above it (no roof, glass roof, etc), which neighbour at least one SKY_BLOCKED tile.
				     Emits light to SKY_BLOCKED tiles, and fully white to display the overlay color

*/

/obj/proc/weather_act_on(weather_trait, severity)
	return

/datum/outdoor_info
	/* misc vars */
	var/state 					 = SKY_VISIBLE	// If we can see the see the sky, are blocked, or we have a blocked neighbour (SKY_BLOCKED/VISIBLE/VISIBLE_BORDER)
	var/weatherproof			 = FALSE        // If we have a weather overlay
	var/weather_applied			 = FALSE
	var/underlays_dirty			 = TRUE
	var/turf/source_turf
	var/mutable_appearance/sunlight_overlay
	var/list/datum/lighting_corner/affecting_corners

/datum/outdoor_info/proc/reset_applied_overlays()
	underlays_dirty = TRUE

/datum/outdoor_info/Destroy(force, ...)
	if (!force)
		return QDEL_HINT_LETMELIVE
	//If we are a source of light - disable it, to fix corner refs
	disable_sunlight()
	//Remove ourselves from our turf
	if(source_turf?.outdoor_effect == src)
		source_turf.outdoor_effect = null
	return ..()

/datum/outdoor_info/New(turf/attached_turf)
	. = ..()
	source_turf = attached_turf
	if (attached_turf.outdoor_effect)
		qdel(attached_turf.outdoor_effect, force = TRUE)
		attached_turf.outdoor_effect = null
	source_turf.outdoor_effect = src


/datum/outdoor_info/proc/disable_sunlight()
	var/turf/T = list()
	for(var/datum/lighting_corner/C in affecting_corners)
		C.globAffect -= src
		if(!length(C.globAffect))
			C.globAffect = null
		C.get_sunlight_falloff()
		T |= C.masters
	T |= source_turf /* get our calculated indoor lighting */
	GLOB.SUNLIGHT_QUEUE_CORNER += T

	//Empty our affecting_corners list
	affecting_corners = null

/datum/outdoor_info/proc/process_state()
	switch(state)
		if(SKY_BLOCKED)
			disable_sunlight() /* Do our indoor processing */
		if(SKY_VISIBLE_BORDER)
			calc_sunlight_spread()

#define hardSun 0.5 /* our hyperboloidy modifyer funky times - I wrote this in like, 2020 and can't remember how it works - I think it makes a 3D cone shape with a flat top */
/* calculate the indoor corners we are affecting */
#define SUN_FALLOFF(C, T) (1 - CLAMP01(sqrt((C.x - T.x) ** 2 + (C.y - T.y) ** 2 - hardSun) / max(1, GLOB.GLOBAL_LIGHT_RANGE)))


/datum/outdoor_info/proc/calc_sunlight_spread()

	var/datum/lighting_corner/C
	var/turf/T
	var/list/tempMasterList = list() /* to mimimize double ups */
	var/list/corners  = list() /* corners we are currently affecting */

	//Set lum so we can see things
	var/oldLum = source_turf.luminosity
	source_turf.luminosity = GLOB.GLOBAL_LIGHT_RANGE

	for(T in view(CEILING(GLOB.GLOBAL_LIGHT_RANGE, 1), source_turf))
		if(T.opacity) /* get_corners used to do opacity checks for arse */
			continue
		if (!T.lighting_corners_initialised)
			T.generate_missing_corners()
		corners |= T.corners

	//restore lum
	source_turf.luminosity = oldLum

	/* fix up the lists */
	/* add ourselves and our distance to the corner */
	LAZYINITLIST(affecting_corners)
	var/list/L = corners - affecting_corners
	affecting_corners += L
	for (C in L) // new corners
		C.globAffect ||= alist() // todo: make lazyalist macros? alazylist?
		C.globAffect[src] = SUN_FALLOFF(C,source_turf)
		if(C.globAffect[src] > C.sunFalloff) /* if are closer than current dist, update the corner */
			C.sunFalloff = C.globAffect[src]
			tempMasterList |= C.masters


	L = affecting_corners - corners // Now-gone corners, remove us from the affecting.
	affecting_corners -= L
	for (C in L) // removed corners
		C.globAffect -= src // wtb lazyalist (alazylist?) macro
		if(!length(C.globAffect))
			C.globAffect = null
		C.get_sunlight_falloff()
		tempMasterList |= C.masters


	GLOB.SUNLIGHT_QUEUE_CORNER += tempMasterList /* update the boys */

/* Related object changes */
/* I moved this here to consolidate sunlight changes as much as possible, so its easily disabled */

/* area fuckery */
/area/var/turf/pseudo_roof

/* turf fuckery */
/turf/var/tmp/datum/outdoor_info/outdoor_effect /* a turf's sunlight info */
/turf/var/tmp/ceiling_status
/turf/var/tmp/ceiling_status_pass
/turf/var/turf/pseudo_roof /* our roof turf - may be a path for top z level, or a ref to the turf above*/

//non-weatherproof turfs
/turf/var/weatherproof = TRUE
/turf/open/transparent/openspace/weatherproof = FALSE

/datum/lighting_corner/var/alist/globAffect /* list of sunlight objects affecting this corner */
/datum/lighting_corner/var/sunFalloff = 0 /* smallest distance to sunlight turf, for sunlight falloff */

/* loop through and find our strongest sunlight value */
/datum/lighting_corner/proc/get_sunlight_falloff()
	sunFalloff = 0
	for(var/outdoor_info, sunlight_value in globAffect)
		sunFalloff = max(sunFalloff, sunlight_value)

/turf/proc/reassess_stack()
	if(!SSlighting.initialized)
		return

	/* remove roof refs (not path for psuedo roof) so we can recalculate it */
	if(pseudo_roof && !ispath(pseudo_roof))
		pseudo_roof = null

	var/list/SunlightUpdates = list()

	//Add ourselves (we might not have corners initialized, and this handles it)
	SunlightUpdates += src

	for(var/datum/lighting_corner/corner in corners)
		SunlightUpdates |= corner.masters

	GLOB.SUNLIGHT_QUEUE_WORK += SunlightUpdates

	var/turf/T = GET_TURF_BELOW(src)
	if(T)
		T.reassess_stack()

/* check ourselves and neighbours to see what outdoor effects we need */
/* turf won't initialize an outdoor_effect if sky_blocked*/
/turf/proc/get_sky_and_weather_states(ceiling_pass)
	if(SSmapping.level_trait(z, ZTRAIT_IGNORE_WEATHER_TRAIT))
		return
	var/TempState

	var/roofStat = get_cached_ceiling_status(ceiling_pass)
	if(roofStat & CEILING_SKY_VISIBLE)
		TempState = SKY_VISIBLE
		for(var/turf/CT in orange(1, src))
			if(!(CT.get_cached_ceiling_status(ceiling_pass) & CEILING_SKY_VISIBLE)) /* if we have a single roofed/indoor neighbour, we are a border */
				TempState = SKY_VISIBLE_BORDER
				break
	else /* roofed, so turn off the lights */
		TempState = SKY_BLOCKED

	var/weatherproof = !!(roofStat & CEILING_WEATHERPROOF)
	/* if border or outdoor, initialize. Set sunlight state if valid */
	if(!outdoor_effect && (TempState <> SKY_BLOCKED || !weatherproof))
		outdoor_effect = new /datum/outdoor_info(src)
	if(outdoor_effect)
		outdoor_effect.state = TempState
		outdoor_effect.weatherproof = weatherproof

/turf/proc/get_cached_ceiling_status(ceiling_pass)
	if(!ceiling_pass)
		return get_ceiling_status()
	if(ceiling_status_pass != ceiling_pass)
		ceiling_status_pass = ceiling_pass
		ceiling_status = get_ceiling_status()
	return ceiling_status

/* runs up the Z stack for this turf, returns CEILING_SKY_VISIBLE and CEILING_WEATHERPROOF flags */
/* pass recursionStarted=TRUE when we are checking our ceiling's stats */
/turf/proc/get_ceiling_status(recursionStarted = FALSE)
	var/sky_visible
	var/weatherproof

	//Check yourself (before you wreck yourself)
	if(isclosedturf(src)) //Closed, but we might be transparent
		sky_visible = istransparentturf(src) // a column of glass should still let the sun in
		weatherproof = TRUE
	else
		if(recursionStarted)
			// This src is acting as a ceiling - so if we are a floor we weatherproof + block the sunlight of our down-Z turf
			sky_visible = istransparentturf(src) //If we are glass floor, we don't block
			for(var/obj/structure/thing in src.contents) // Checks to see if weatherproof objects on the tile
				if(thing.weatherproof == TRUE)
					return CEILING_WEATHERPROOF // returns true to block the weather
			weatherproof = src.weatherproof //If we are air or space, we aren't weatherproof
		else //We are open, so assume open to the elements
			sky_visible = TRUE

	// Early leave if we can't see the sky - if we are an opaque turf, we already know the results
	// I can't think of a case where we would have a turf that would block light but let weather effects through - Maybe a vent?
	// fix this if that is the case
	if(!sky_visible)
		return weatherproof ? CEILING_WEATHERPROOF : NONE

	//Ceiling Check
	// Psuedo-roof, for the top of the map (no actual turf exists up here) -- We assume these are solid, if you add glass pseudo_roofs then fix this
	if(pseudo_roof)
		return CEILING_WEATHERPROOF

	// EVERY turf must be transparent for sunlight - so &=
	// ANY turf must be closed for weatherproof - so |=
	var/turf/ceiling = get_step_multiz(src, UP)
	if(!ceiling)
		var/area/turf_area = get_area(src)
		if(!turf_area.outdoors)
			return CEILING_WEATHERPROOF
		return weatherproof ? CEILING_SKY_VISIBLE | CEILING_WEATHERPROOF : CEILING_SKY_VISIBLE

	var/ceiling_status = ceiling.get_ceiling_status(TRUE) //Pass TRUE because we are now acting as a ceiling
	if(ceiling_status & CEILING_WEATHERPROOF)
		weatherproof = TRUE
	return (ceiling_status & CEILING_SKY_VISIBLE) | (weatherproof ? CEILING_WEATHERPROOF : NONE)
