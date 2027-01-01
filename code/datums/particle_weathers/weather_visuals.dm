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
/// fill the screen of someone looking 12 tiles away.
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

/// Cuts the weather on one client's screen down to outdoor turfs. Stays still so that the masks line up with the screen
/obj/effect/abstract/weather_mask
	icon = null
	appearance_flags = KEEP_TOGETHER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	plane = GAME_PLANE

/// Shows the shared weather picture on this screen. Never call this for lobby screens: a client that first gets the picture while no
/// map is showing does not draw it in the round either
/atom/movable/screen/plane_master/weather_effect/proc/add_picture()
	outdoor_mask = new
	camera_offset = new
	turf_offset = new
	turf_offset.vis_contents += SSParticleWeather.picture
	camera_offset.vis_contents += turf_offset
	outdoor_mask.vis_contents += camera_offset
	vis_contents = list(SSParticleWeather.patch, outdoor_mask)
	update_weather()

/// Applies the running weather's masks and puts the picture in place
/atom/movable/screen/plane_master/weather_effect/proc/update_weather()
	if(!outdoor_mask)
		return
	var/list/masks = list(filter(type="alpha", render_source=WEATHER_RENDER_TARGET))
	if(SSParticleWeather.runningWeather?.filter_type)
		masks += SSParticleWeather.runningWeather.filter_type
	if(SSParticleWeather.runningWeather?.secondary_filter_type)
		masks += SSParticleWeather.runningWeather.secondary_filter_type
	outdoor_mask.filters = masks
	follow_eye()

/// Keeps the picture in place in the world after the viewer's eye moved. Glides along with single steps
/atom/movable/screen/plane_master/weather_effect/proc/follow_eye(glide_size)
	var/turf/new_turf = get_turf(hud?.mymob?.client?.eye)
	if(!turf_offset || !new_turf || new_turf == last_turf || !SSParticleWeather.runningWeather?.running)
		return
	var/glides = glide_size && last_turf && get_dist(last_turf, new_turf) <= 1
	var/target_x = WEATHER_PATCH_SIZE / 2 - (new_turf.x * world.icon_size) % WEATHER_PATCH_SIZE
	var/target_y = WEATHER_PATCH_SIZE / 2 - (new_turf.y * world.icon_size) % WEATHER_PATCH_SIZE
	turf_offset.pixel_w = target_x + (glides ? (new_turf.x - last_turf.x) * world.icon_size : 0)
	turf_offset.pixel_z = target_y + (glides ? (new_turf.y - last_turf.y) * world.icon_size : 0)
	animate(turf_offset, pixel_w = target_x, pixel_z = target_y, time = glides ? world.icon_size / glide_size * world.tick_lag : 0)
	last_turf = new_turf

/// Keeps the weather in place in the world after this HUD's owner moved or changed their view
/datum/hud/proc/follow_weather(glide_size)
	var/atom/movable/screen/plane_master/weather_effect/weather_plane = plane_masters["[WEATHER_EFFECT_PLANE]"]
	weather_plane?.follow_eye(glide_size)

/// Shifts this client's camera by a number of pixels, while the weather stays in place in the world
/client/proc/shift_camera(shift_x, shift_y, time, easing = LINEAR_EASING)
	animate(src, pixel_x = shift_x, pixel_y = shift_y, time = time, easing = easing)
	var/atom/movable/screen/plane_master/weather_effect/weather_plane = mob?.hud_used?.plane_masters["[WEATHER_EFFECT_PLANE]"]
	var/obj/effect/abstract/weather_part/camera_offset = weather_plane?.camera_offset
	if(camera_offset && (camera_offset.pixel_w != -shift_x || camera_offset.pixel_z != -shift_y))
		animate(camera_offset, pixel_w = -shift_x, pixel_z = -shift_y, time = time, easing = easing)

#undef WEATHER_PATCH_RENDER_TARGET
