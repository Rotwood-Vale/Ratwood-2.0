/// Render target holding one patch of weather particles
#define WEATHER_PATCH_RENDER_TARGET "*WEATHER_PATCH"

/// Piece of the weather picture that follows the plane of whatever shows it
/obj/effect/abstract/weather_part
	icon = null
	vis_flags = VIS_INHERIT_PLANE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/// Draws the running weather's particles into WEATHER_PATCH_RENDER_TARGET, once per client. Shared by all clients
/obj/effect/abstract/weather_patch
	icon = null
	appearance_flags = KEEP_TOGETHER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	render_target = WEATHER_PATCH_RENDER_TARGET
	/// Carries the particles. A render target set on the particles' own object stays empty
	var/obj/effect/abstract/weather_part/emitter

/obj/effect/abstract/weather_patch/Initialize(mapload)
	. = ..()
	emitter = new
	vis_contents += emitter

/obj/effect/abstract/weather_patch/Destroy()
	QDEL_NULL(emitter)
	return ..()

/// The weather as it lies over the world, made of copies of the patch side by side. Shared by all clients, and wide enough to
/// fill the screen of someone looking 12 tiles away. Every client sees it through an image of their own, see [/client/proc/follow_weather].
/obj/effect/abstract/weather_part/picture

/obj/effect/abstract/weather_part/picture/Initialize(mapload)
	. = ..()
	for(var/copy_x in -2 to 2)
		for(var/copy_y in -2 to 2)
			var/mutable_appearance/copy = new
			copy.render_source = WEATHER_PATCH_RENDER_TARGET
			copy.pixel_x = copy_x * WEATHER_PATCH_SIZE
			copy.pixel_y = copy_y * WEATHER_PATCH_SIZE
			overlays += copy

/// Cuts this plane down to outdoor turfs, and to whatever else the running weather masks out
/atom/movable/screen/plane_master/weather_effect/proc/update_masks()
	var/list/masks = list(filter(type="alpha", render_source=WEATHER_RENDER_TARGET))
	if(SSParticleWeather.runningWeather?.filter_type)
		masks += SSParticleWeather.runningWeather.filter_type
	if(SSParticleWeather.runningWeather?.secondary_filter_type)
		masks += SSParticleWeather.runningWeather.secondary_filter_type
	filters = masks

/// Hangs the weather on the turf under this client's eye, shifted so that it stays in place in the world from one turf to the next.
/// It has to be that turf, as BYOND only draws an image while its turf is in sight. Never shows it in the lobby: a client that first
/// gets the picture while no map is showing does not draw it in the round either.
/client/proc/follow_weather()
	if(!SSParticleWeather.runningWeather?.running || isnewplayer(mob))
		return
	var/turf/eye_turf = get_turf(eye)
	if(!eye_turf || weather_image?.loc == eye_turf)
		return
	if(!weather_image)
		weather_image = image(null, eye_turf)
		weather_image.plane = WEATHER_EFFECT_PLANE
		weather_image.appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM | NO_CLIENT_COLOR
		weather_image.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
		weather_image.vis_contents += SSParticleWeather.picture
		images += weather_image
	weather_image.loc = eye_turf
	weather_image.pixel_w = WEATHER_PATCH_SIZE / 2 - (eye_turf.x * world.icon_size) % WEATHER_PATCH_SIZE
	weather_image.pixel_z = WEATHER_PATCH_SIZE / 2 - (eye_turf.y * world.icon_size) % WEATHER_PATCH_SIZE

#undef WEATHER_PATCH_RENDER_TARGET
