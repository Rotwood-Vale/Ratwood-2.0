/// Time fog takes to fade in or out
#define FOG_FADE_TIME (10 SECONDS)

/// Two layers of a repeating fog texture that drift past each other
/obj/effect/abstract/weather_part/fog_bank
	alpha = 0

/obj/effect/abstract/weather_part/fog_bank/Initialize(mapload)
	. = ..()
	for(var/start_x in list(0, WEATHER_PATCH_SIZE))
		var/obj/effect/abstract/weather_part/layer = new
		layer.pixel_w = start_x
		layer.pixel_z = start_x / 2
		for(var/copy_x in -3 to 2)
			for(var/copy_y in -3 to 2)
				var/mutable_appearance/copy = mutable_appearance('icons/effects/weather_fog.dmi')
				copy.pixel_x = copy_x * WEATHER_PATCH_SIZE
				copy.pixel_y = copy_y * WEATHER_PATCH_SIZE
				layer.overlays += copy
		vis_contents += layer
		animate(layer, pixel_w = WEATHER_PATCH_SIZE - start_x, time = start_x ? 65 SECONDS : 40 SECONDS, loop = -1)
		animate(pixel_w = start_x, time = 0)

/obj/effect/abstract/weather_part/fog_bank/Destroy()
	QDEL_LIST(vis_contents)
	return ..()

/obj/effect/fog_parter
	icon = 'icons/effects/light_overlays/light_288.dmi'
	icon_state = "light"
	alpha = 165
	plane = PLANE_FOG_CUTTER
	invisibility = INVISIBILITY_LIGHTING
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	vis_flags = NONE
	///Cache of the possible light overlays, according to size.
	var/static/list/light_overlays = list(
		"32" = 'icons/effects/light_overlays/light_32.dmi',
		"64" = 'icons/effects/light_overlays/light_64.dmi',
		"96" = 'icons/effects/light_overlays/light_96.dmi',
		"128" = 'icons/effects/light_overlays/light_128.dmi',
		"160" = 'icons/effects/light_overlays/light_160.dmi',
		"192" = 'icons/effects/light_overlays/light_192.dmi',
		"224" = 'icons/effects/light_overlays/light_224.dmi',
		"256" = 'icons/effects/light_overlays/light_256.dmi',
		"288" = 'icons/effects/light_overlays/light_288.dmi',
		"320" = 'icons/effects/light_overlays/light_320.dmi',
		"352" = 'icons/effects/light_overlays/light_352.dmi',
	)

/obj/effect/fog_parter/Initialize(mapload, range = 5)
	. = ..()
	set_range(range)

/// Sizes the hole in the fog to a light range. A range of 0, as for a light that is out, closes it
/obj/effect/fog_parter/proc/set_range(range)
	if(range <= 0)
		icon = null
		return
	range = clamp(CEILING(range, 0.5), 1, 6)
	var/pixel_bounds = ((range - 1) * 64) + 32
	icon = light_overlays["[pixel_bounds]"]
	if(pixel_bounds == 32)
		transform = null
		return
	var/offset = (pixel_bounds - 32) * 0.5
	var/matrix/new_transform = new
	new_transform.Translate(-offset, -offset)
	transform = new_transform

/datum/particle_weather/fog
	name = "Fog"
	desc = "Gentle fog, la la description."
	particleEffectType = null
	warning_message = span_greenannounce("The air is thick and damp, and a rush of cool dry air foretells what approachs.")
	late_warning_message = span_greenannounce("A cold mist rolls in, swallowing the horizon.")
	scale_vol_with_severity = TRUE
	//weather_sounds = list(/datum/looping_sound/rain)
	//indoor_weather_sounds = list(/datum/looping_sound/indoor_rain)
	weather_messages = null

	weather_duration_upper = 10 MINUTES
	minSeverity = 5
	maxSeverity = 15
	maxSeverityChange = 2
	severitySteps = 5
	immunity_type = TRAIT_RAINSTORM_IMMUNE
	probability = 30
	forecast_tag = "fog"
	#ifndef  SPACEMAN_DMM
	filter_type = filter(type="alpha", render_source = O_LIGHTING_VISUAL_RENDER_TARGET, flags = MASK_INVERSE)
	secondary_filter_type = filter(type="alpha", render_source = FOG_RENDER_TARGET, flags = MASK_INVERSE)
	#endif

	var/old_plane
	/// Color of the fog
	var/fog_color = "#c2bfbd"
	/// The fog on everyone's screen while it lasts
	var/obj/effect/abstract/weather_part/fog_bank/fog_bank

/datum/particle_weather/fog/Destroy()
	QDEL_NULL(fog_bank)
	return ..()

/datum/particle_weather/fog/show_visuals(color)
	fog_bank = new
	fog_bank.color = color || fog_color
	SSParticleWeather.picture.vis_contents += fog_bank
	animate(fog_bank, alpha = 255, time = FOG_FADE_TIME)

/datum/particle_weather/fog/wind_down()
	animate(fog_bank, alpha = 0, time = FOG_FADE_TIME)
	addtimer(CALLBACK(src, PROC_REF(end)), FOG_FADE_TIME)

/datum/particle_weather/fog/start()
	. = ..()
	for(var/area/area as anything in GLOB.areas)
		if(area.outdoors)
			if(!old_plane)
				old_plane = area.plane
			area.icon = 'icons/effects/weather_overlay.dmi'
			area.icon_state = "weather_overlay"
			area.plane = WEATHER_OVERLAY_PLANE
			area.blend_mode = BLEND_OVERLAY
			area.invisibility = INVISIBILITY_LIGHTING

/datum/particle_weather/fog/end()
	. = ..()
	for(var/area/area as anything in GLOB.areas)
		if(area.outdoors)
			area.icon = initial(area.icon)
			area.icon_state = ""
			area.plane = old_plane
			area.blend_mode = initial(area.blend_mode)
			area.invisibility = initial(area.invisibility)
	old_plane = null

/datum/particle_weather/fog/swamp
	name = "Swamp Fog"
	fog_color = "#2a732b"
	probability = 10

/datum/particle_weather/fog/darkness
	name = "Omen of Darkness Fog"
	fog_color = "#000000"
	probability = 1
/datum/particle_weather/fog/blood
	name = "Omen of Blood Feat Fog"
	fog_color = "#400000"
	probability = 1

#undef FOG_FADE_TIME
