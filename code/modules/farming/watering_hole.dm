// Watering holes: a dug pit filled with a bucket of clean water. Meant for irrigation

/// Units of clean water needed to fill or top up a watering hole
#define WATERING_HOLE_WATER_NEEDED 100
/// How long each fill or top up keeps the watering hole wet
#define WATERING_HOLE_DURATION 30 MINUTES
/// The most time a watering hole can have left before it dries
#define WATERING_HOLE_MAX_DURATION 60 MINUTES

/// Returns TRUE if the bucket has enough clean water to fill or top up a watering hole
/proc/has_watering_hole_water(obj/item/reagent_containers/glass/bucket/bucket)
	return bucket.reagents?.get_reagent_amount(/datum/reagent/water) >= WATERING_HOLE_WATER_NEEDED

/// Rebuilds irrigation next to a turf whose water changed
/proc/refresh_irrigation_near(turf/center)
	var/list/rebuilt_networks = list()
	for(var/direction in GLOB.cardinals)
		var/obj/structure/irrigation_channel/channel = locate() in get_step(center, direction)
		if(!channel || QDELETED(channel))
			continue
		channel.update_connections()
		if(channel.network in rebuilt_networks)
			continue
		rebuilt_networks += rebuild_irrigation_network(channel)

/// Called by timer; skips if the turf changed or was topped up since
/proc/check_watering_hole_dry(turf/open/water/watering_hole/hole)
	if(!istype(hole))
		return
	if(world.time < hole.dry_at)
		return
	hole.dry_up()

/// Fills a full pit with a bucket of clean water, turning it into a watering hole. Returns TRUE if the click was handled.
/obj/structure/closet/dirthole/proc/try_flood(obj/item/reagent_containers/glass/bucket/bucket, mob/user)
	if(!bucket.reagents?.get_reagent_amount(/datum/reagent/water))
		return FALSE
	if(stage != 3 || !opened)
		to_chat(user, span_warning("The hole needs to be dug deeper first."))
		return TRUE
	if(length(contents) || has_buckled_mobs())
		to_chat(user, span_warning("I need to empty [src] first."))
		return TRUE
	if(!has_watering_hole_water(bucket))
		to_chat(user, span_warning("I need a fuller bucket of clean water."))
		return TRUE
	if(!do_after(user, 2 SECONDS, target = src))
		return TRUE
	if(QDELETED(src) || stage != 3 || length(contents) || has_buckled_mobs() || !has_watering_hole_water(bucket))
		return TRUE
	var/turf/hole_turf = get_turf(src)
	bucket.reagents.remove_reagent(/datum/reagent/water, WATERING_HOLE_WATER_NEEDED)
	user.visible_message(span_notice("[user] fills [src] with water."), span_notice("I fill [src] with water."))
	playsound(hole_turf, 'sound/foley/waterenter.ogg', 100, FALSE)
	user.log_message("made a watering hole at [AREACOORD(hole_turf)]", LOG_GAME)
	qdel(src)
	hole_turf.ChangeTurf(/turf/open/water/watering_hole, flags = CHANGETURF_INHERIT_AIR)
	return TRUE

/turf/open/water/watering_hole
	name = "watering hole"
	desc = "A pit filled with clean water. It will dry out unless someone tops it up."
	icon_state = "pond"
	water_level = 2
	slowdown = 3
	water_color = "#367e94"
	water_reagent = /datum/reagent/water
	/// The world.time when this watering hole dries back into a pit
	var/dry_at = 0

/turf/open/water/watering_hole/Initialize(mapload)
	. = ..()
	dry_at = world.time + WATERING_HOLE_DURATION
	schedule_drying()
	refresh_irrigation_near(src)

/// Starts a timer that checks whether the watering hole should dry up
/turf/open/water/watering_hole/proc/schedule_drying()
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(check_watering_hole_dry), src), max(dry_at - world.time, 1))

/// Turns the watering hole back into an open pit and updates nearby irrigation
/turf/open/water/watering_hole/proc/dry_up()
	visible_message(span_notice("[src] dries up."))
	var/turf/open/floor/rogue/dirt/dried_turf = ChangeTurf(/turf/open/floor/rogue/dirt/road, flags = CHANGETURF_INHERIT_AIR)
	var/obj/structure/closet/dirthole/pit = new(dried_turf)
	pit.stage = 3
	pit.faildirt = 0
	pit.climb_offset = 0
	pit.locked = FALSE
	pit.opened = TRUE
	pit.update_icon()
	refresh_irrigation_near(dried_turf)

/turf/open/water/watering_hole/attackby(obj/item/attacking_item, mob/user, params)
	if(!istype(attacking_item, /obj/item/reagent_containers/glass/bucket) || user.used_intent.type != INTENT_SPLASH)
		return ..()
	if(!has_watering_hole_water(attacking_item))
		to_chat(user, span_warning("I need a fuller bucket of clean water."))
		return TRUE
	if(dry_at - world.time >= WATERING_HOLE_MAX_DURATION - 1 MINUTES)
		to_chat(user, span_warning("[src] is already full."))
		return TRUE
	if(!do_after(user, 2 SECONDS, target = src))
		return TRUE
	if(!has_watering_hole_water(attacking_item))
		return TRUE
	attacking_item.reagents.remove_reagent(/datum/reagent/water, WATERING_HOLE_WATER_NEEDED)
	dry_at = min(max(dry_at, world.time) + WATERING_HOLE_DURATION, world.time + WATERING_HOLE_MAX_DURATION)
	schedule_drying()
	user.visible_message(span_notice("[user] tops up [src]."), span_notice("I top up [src]."))
	playsound(src, 'sound/foley/waterenter.ogg', 100, FALSE)
	return TRUE

/turf/open/water/watering_hole/examine(mob/user)
	. = ..()
	var/time_left = dry_at - world.time
	if(time_left <= 10 MINUTES)
		. += span_warning("The water is getting low.")
	else
		. += span_info("It's full of water.")
	. += span_notice("Splash a bucket of clean water into it to keep it from drying out.")

#undef WATERING_HOLE_WATER_NEEDED
#undef WATERING_HOLE_DURATION
#undef WATERING_HOLE_MAX_DURATION
