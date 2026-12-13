// Irrigation channels, dug with a shovel. Channels connected to open water keep adjacent soil watered.

/// Returns TRUE if the turf is open water that can feed an irrigation channel
/proc/is_irrigation_source(turf/candidate)
	if(!istype(candidate, /turf/open/water))
		return FALSE
	var/turf/open/water/water_turf = candidate
	return ispath(water_turf.water_reagent, /datum/reagent/water)

/// Returns TRUE if a channel can be dug on this turf
/proc/can_dig_irrigation(turf/target_turf, mob/user)
	if(!istype(target_turf, /turf/open/floor/rogue/dirt))
		to_chat(user, span_warning("I can only dig a channel in bare dirt."))
		return FALSE
	var/turf/open/floor/rogue/dirt/dirt_turf = target_turf
	if(dirt_turf.holie || (locate(/obj/structure/closet/dirthole) in target_turf))
		to_chat(user, span_warning("There's a hole in the way."))
		return FALSE
	if(locate(/obj/structure/irrigation_channel) in target_turf)
		to_chat(user, span_warning("There's already a channel here."))
		return FALSE
	if(get_soil_on_turf(target_turf))
		to_chat(user, span_warning("The soil is in the way."))
		return FALSE
	for(var/obj/structure/blocker in target_turf)
		if(blocker.density)
			to_chat(user, span_warning("[blocker] is in the way."))
			return FALSE
	return TRUE

/// A group of connected channels and the water turfs feeding them
/datum/irrigation_network
	/// Every channel in this network
	var/list/channels = list()
	/// Water turfs touching the network, checked live for clean water
	var/list/sources = list()
	/// Whether the network had water at the last check
	var/wet = FALSE

/datum/irrigation_network/Destroy()
	channels = null
	sources = null
	return ..()

/// Checks the sources live, since water can be drained or turned to blood
/datum/irrigation_network/proc/check_wet()
	var/now_wet = FALSE
	for(var/turf/source as anything in sources)
		if(is_irrigation_source(source))
			now_wet = TRUE
			break
	if(now_wet != wet)
		wet = now_wet
		for(var/obj/structure/irrigation_channel/channel as anything in channels)
			channel.update_icon()
	return wet

/// Returns the color of the first valid source, used to tint the channel water
/datum/irrigation_network/proc/get_water_color()
	for(var/turf/source as anything in sources)
		if(is_irrigation_source(source))
			var/turf/open/water/water_turf = source
			return water_turf.water_color
	return null

/// Flood fills from a channel, assigns every connected channel to a fresh network
/proc/rebuild_irrigation_network(obj/structure/irrigation_channel/start)
	if(QDELETED(start))
		return null
	var/datum/irrigation_network/old_network = start.network
	var/datum/irrigation_network/new_network = new
	var/list/to_visit = list(start)
	while(length(to_visit))
		var/obj/structure/irrigation_channel/current = to_visit[length(to_visit)]
		to_visit.len--
		if(current.network == new_network)
			continue
		current.network = new_network
		new_network.channels += current
		var/turf/current_turf = get_turf(current)
		for(var/direction in GLOB.cardinals)
			var/turf/neighbor_turf = get_step(current_turf, direction)
			if(!neighbor_turf)
				continue
			if(istype(neighbor_turf, /turf/open/water))
				new_network.sources |= neighbor_turf
				continue
			var/obj/structure/irrigation_channel/neighbor = locate() in neighbor_turf
			if(neighbor && !QDELETED(neighbor) && neighbor.network != new_network)
				to_visit += neighbor
	if(old_network && !QDELETED(old_network) && old_network != new_network)
		old_network.channels -= new_network.channels
		if(!length(old_network.channels))
			qdel(old_network)
	new_network.check_wet()
	for(var/obj/structure/irrigation_channel/channel as anything in new_network.channels)
		channel.update_icon()
	return new_network

/obj/structure/irrigation_channel
	name = "irrigation channel"
	desc = "A shallow ditch cut into the earth. Fed by open water, it keeps the soil beside it watered."
	icon = 'icons/roguetown/misc/irrigation.dmi'
	icon_state = "trench_base"
	density = FALSE
	anchored = TRUE
	climbable = FALSE
	layer = ABOVE_OPEN_TURF_LAYER
	resistance_flags = INDESTRUCTIBLE
	/// Bitflag of cardinal directions this channel connects toward
	var/connected_dirs = NONE
	/// The network this channel belongs to
	var/datum/irrigation_network/network

/obj/structure/irrigation_channel/Initialize(mapload)
	. = ..()
	update_connections()
	for(var/direction in GLOB.cardinals)
		var/obj/structure/irrigation_channel/neighbor = locate() in get_step(src, direction)
		neighbor?.update_connections()
	rebuild_irrigation_network(src)

/obj/structure/irrigation_channel/Destroy()
	var/turf/old_turf = get_turf(src)
	var/datum/irrigation_network/old_network = network
	old_network?.channels -= src
	network = null
	. = ..()
	if(!old_turf)
		return
	var/list/rebuilt_networks = list()
	for(var/direction in GLOB.cardinals)
		var/obj/structure/irrigation_channel/neighbor = locate() in get_step(old_turf, direction)
		if(!neighbor || QDELETED(neighbor))
			continue
		neighbor.update_connections()
		if(neighbor.network in rebuilt_networks)
			continue
		rebuilt_networks += rebuild_irrigation_network(neighbor)
	if(old_network && !QDELETED(old_network) && !length(old_network.channels))
		qdel(old_network)

/// Recalculates which directions connect to channels or water, then updates the sprite
/obj/structure/irrigation_channel/proc/update_connections()
	connected_dirs = NONE
	for(var/direction in GLOB.cardinals)
		var/turf/neighbor_turf = get_step(src, direction)
		if(!neighbor_turf)
			continue
		if(istype(neighbor_turf, /turf/open/water))
			connected_dirs |= direction
			continue
		var/obj/structure/irrigation_channel/neighbor = locate() in neighbor_turf
		if(neighbor && !QDELETED(neighbor))
			connected_dirs |= direction
	update_icon()

/obj/structure/irrigation_channel/update_icon()
	var/new_state = ""
	for(var/direction in GLOB.cardinals)
		if(connected_dirs & direction)
			new_state += num2text(direction)
	icon_state = new_state ? new_state : "trench_base"
	cut_overlays()
	if(!network?.wet)
		return
	var/mutable_appearance/water_overlay = mutable_appearance('icons/turf/roguefloor.dmi', "together")
	water_overlay.blend_mode = BLEND_INSET_OVERLAY
	var/water_color = network.get_water_color()
	if(water_color)
		water_overlay.color = water_color
	add_overlay(water_overlay)

/// Returns TRUE if this channel's network currently has water
/obj/structure/irrigation_channel/proc/is_wet()
	return network?.check_wet()

/obj/structure/irrigation_channel/examine(mob/user)
	. = ..()
	if(is_wet())
		. += span_info("Water runs through it.")
	else
		. += span_warning("It's dry. It needs to reach open water.")
	. += span_notice("A shovel full of dirt will fill it back in.")

/obj/structure/irrigation_channel/attackby(obj/item/attacking_item, mob/user, params)
	if(!istype(attacking_item, /obj/item/rogueweapon/shovel))
		return ..()
	var/obj/item/rogueweapon/shovel/shovel = attacking_item
	if(!shovel.heldclod)
		if(user.used_intent.type == /datum/intent/irrigate)
			to_chat(user, span_warning("There's already a channel here."))
		else
			to_chat(user, span_warning("I need dirt on my shovel to fill this in."))
		return TRUE
	user.visible_message(span_notice("[user] starts filling in [src]."), span_notice("I start filling in [src]."))
	if(!do_after(user, 2 SECONDS, target = src))
		return TRUE
	if(QDELETED(src) || !shovel.heldclod)
		return TRUE
	QDEL_NULL(shovel.heldclod)
	shovel.update_icon()
	playsound(get_turf(src), 'sound/items/empty_shovel.ogg', 100, TRUE)
	qdel(src)
	return TRUE

/datum/intent/irrigate
	name = "hoe"
	desc = "Dig an irrigation channel in bare dirt. Channels that reach open water keep nearby soil watered."
	icon_state = "inhoe"
	chargetime = 0
	noaa = TRUE
	dodgeable_intent = FALSE
	misscost = 0
	no_attack = TRUE

/// Digs an irrigation channel on the target turf after a short delay
/obj/item/rogueweapon/shovel/proc/dig_irrigation_channel(turf/target_turf, mob/living/user)
	if(heldclod)
		to_chat(user, span_warning("I need to empty my shovel first."))
		return
	if(!can_dig_irrigation(target_turf, user))
		return
	user.visible_message(span_notice("[user] starts digging a channel."), span_notice("I start digging a channel."))
	playsound(target_turf, 'sound/items/dig_shovel.ogg', 100, TRUE)
	if(!do_after(user, get_farming_do_time(user, 3 SECONDS), target = target_turf))
		return
	if(!can_dig_irrigation(target_turf, user))
		return
	apply_farming_fatigue(user, 10)
	playsound(target_turf, 'sound/items/dig_shovel.ogg', 100, TRUE)
	new /obj/structure/irrigation_channel(target_turf)
