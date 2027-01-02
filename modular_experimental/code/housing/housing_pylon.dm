// Estate pylons are construction upgrades, not ordinary Dream Pylons.
// No native infusion is given to players; the Nexus will distribute its own retainer buffs.

/proc/experimental_estate_pylon_color(plan_id)
	var/static/list/colors = list(
		"vitality" = "#5EBC70",
		"might" = "#D45C46",
		"swiftness" = "#64D5D3",
		"precision" = "#E8C06E",
		"resolve" = "#C4A5E8",
		"wisdom" = "#6F91E8",
		"restoration" = "#E6A3C5",
		"bastion" = "#A4AFBE",
		"wellspring" = "#69A6E5"
	)
	if(!istext(plan_id))
		return null
	return colors[plan_id]

// Painter and Inkbearer are the ritual specialists; Maris are their martial protectors.
/proc/experimental_estate_is_painter(mob/living/user)
	if(!ishuman(user) || !user.client || !user.mind)
		return FALSE
	var/role = user.mind.assigned_role
	if(istype(role, /datum/job))
		var/datum/job/job = role
		role = job.title
	return role in list("Painter", "Inkbearer")

/proc/experimental_estate_painter_brush(mob/living/user)
	// These paths are part of the upstream Dreamer update, which may not be merged yet.
	var/static/offensive_brush
	var/static/healing_brush
	var/static/resolved_paths = FALSE
	if(!resolved_paths)
		offensive_brush = text2path("/obj/item/rogueweapon/woodstaff/quarterstaff/steel/paint")
		healing_brush = text2path("/obj/item/rogueweapon/woodstaff/quarterstaff/steel/paint_heal")
		resolved_paths = TRUE
	for(var/obj/item/I in user.held_items)
		if(QDELETED(I) || (I.flags_1 & HOLOGRAM_1) || !user.is_holding(I))
			continue
		if((offensive_brush && istype(I, offensive_brush)) || (healing_brush && istype(I, healing_brush)))
			return I
		// Builds before the Dreamer update can be tested using the ordinary brush,
		// but the actual job gate still applies.
		if(!offensive_brush && !healing_brush && istype(I, /obj/item/paint_brush))
			return I
	return null

/datum/controller/subsystem/housing
	// Indexed by estate, then kind. The reservation survives a temporarily obstructed tile.
	var/list/estate_pylon_orders = list()
	var/list/live_estate_pylons = list()

/datum/controller/subsystem/housing/proc/get_estate_pylon_order(property_id, plan_id)
	var/list/orders = estate_pylon_orders[property_id]
	return orders ? orders[plan_id] : null

/datum/controller/subsystem/housing/proc/reserve_estate_pylon(property_id, plan_id, serial)
	if(!property_id || !experimental_estate_pylon_color(plan_id) || !experimental_construction_serial_valid(serial) || get_estate_pylon_order(property_id, plan_id))
		return FALSE
	var/list/orders = estate_pylon_orders[property_id]
	if(!orders)
		orders = list()
		estate_pylon_orders[property_id] = orders
	orders[plan_id] = serial
	return TRUE

/datum/controller/subsystem/housing/proc/load_estate_pylon(list/data)
	var/property_id = data["property_id"]
	var/plan_id = data["plan"]
	var/serial = data["serial"]
	if(!reserve_estate_pylon(property_id, plan_id, serial))
		log_world("EXPERIMENTAL HOUSING: Multiple active [plan_id] pylons for '[property_id]'. Skipping '[serial]'.")
		return
	var/turf/T = locate(data["x"], data["y"], data["z"])
	if(!T || get_property_id_at_turf(T) != property_id || !nexus_tile_clear(T))
		log_world("EXPERIMENTAL HOUSING: Pylon '[serial]' cannot be restored at its saved position. Receipt retained.")
		return
	// A pylon survives destruction or temporary absence of its Nexus.
	spawn_estate_pylon(data, T)

/datum/controller/subsystem/housing/proc/spawn_estate_pylon(list/data, turf/T)
	var/obj/structure/estate_pylon/P = new(T)
	P.pylon_order_id = data["serial"]
	P.pylon_property_id = data["property_id"]
	P.pylon_plan_id = data["plan"]
	P.refresh_estate_pylon()
	live_estate_pylons[P.pylon_order_id] = P
	return P

/datum/controller/subsystem/housing/proc/demolish_estate_pylon(obj/structure/estate_pylon/P)
	var/serial = P.pylon_order_id
	if(!serial)
		return TRUE
	var/property_id = P.pylon_property_id
	var/list/orders = estate_pylon_orders[property_id]
	if(!orders || orders[P.pylon_plan_id] != serial || live_estate_pylons[serial] != P)
		return FALSE
	if(!write_construction_marker(construction_demolition_path(serial), list("version" = 1, "serial" = serial, "property_id" = property_id)))
		log_world("EXPERIMENTAL HOUSING: Could not persist demolition of pylon '[serial]'.")
		return FALSE
	orders -= P.pylon_plan_id
	if(!length(orders))
		estate_pylon_orders -= property_id
	live_estate_pylons -= serial
	log_game("EXPERIMENTAL HOUSING: Pylon '[serial]' ([P.pylon_plan_id]) at '[property_id]' destroyed. Its blueprint remains redeemed.")
	return TRUE

/obj/structure/estate_pylon
	name = "estate pylon"
	desc = "A solid pillar of sacred paint, inscribed with sigils that channel power from the estate's Nexus."
	icon = 'icons/mob/summonable/32x32.dmi'
	icon_state = "obelisk-combined"
	anchored = TRUE
	density = TRUE
	max_integrity = 500
	resistance_flags = FIRE_PROOF
	var/pylon_order_id
	var/pylon_property_id
	var/pylon_plan_id

/obj/structure/estate_pylon/Initialize(mapload)
	. = ..()
	// Use the Painter update's native sprite when available, without requiring that
	// update as a compile-time dependency of the housing branch.
	var/obj/structure/native_pylon = text2path("/obj/structure/dream_pylon")
	if(native_pylon)
		icon = initial(native_pylon.icon)
		icon_state = initial(native_pylon.icon_state)
	else
		icon_state = initial(icon_state)
	refresh_estate_pylon()

/obj/structure/estate_pylon/proc/refresh_estate_pylon()
	if(!pylon_plan_id)
		return
	var/list/catalogue = experimental_housing_blueprint_catalogue()
	var/list/plan = catalogue[pylon_plan_id]
	if(plan)
		name = lowertext(plan["name"])
	color = experimental_estate_pylon_color(pylon_plan_id)

/obj/structure/estate_pylon/examine(mob/user)
	. = ..()
	if(!pylon_property_id)
		. += span_notice("It has not been bound to an estate.")
		return
	. += span_notice("It is bound to the estate of [pylon_property_id].")
	var/obj/structure/estate_nexus/N = SShousing ? SShousing.live_estate_nexuses[pylon_property_id] : null
	if(!N || QDELETED(N))
		. += span_notice("Its Nexus is missing. The pylon lies dormant.")
	else if(N.nexus_powered_this_round && N.nexus_fuel_loaded && (pylon_plan_id in N.nexus_linked_pylons()))
		. += span_notice("It is linked to [N]. Its runes hum with power for the household retainers.")
	else
		. += span_notice("It is linked to [N]. Its runes lie dormant.")

/obj/structure/estate_pylon/deconstruct(disassembled = TRUE)
	if(pylon_order_id && !SShousing.demolish_estate_pylon(src))
		obj_destroyed = FALSE
		obj_integrity = max(1, obj_integrity)
		return
	return ..()

/obj/structure/estate_pylon/Destroy()
	if(SShousing && pylon_order_id && SShousing.live_estate_pylons[pylon_order_id] == src)
		SShousing.live_estate_pylons -= pylon_order_id
	return ..()

/datum/controller/subsystem/housing/proc/can_build_estate_pylon(obj/item/paper/housing_blueprint/paper, turf/T, mob/living/user, property_id, plan_id)
	if(QDELETED(paper) || QDELETED(user) || !experimental_estate_is_painter(user) || user.stat != CONSCIOUS || !user.is_holding(paper) || paper.folded || paper.mailer || paper.trapped || (paper.resistance_flags & ON_FIRE))
		return FALSE
	if(SSticker.current_state != GAME_STATE_PLAYING || HAS_TRAIT(user, TRAIT_CURSE_MALUM) || !experimental_estate_painter_brush(user))
		return FALSE
	if(!T || !user.canUseTopic(T, BE_CLOSE) || get_property_id_at_turf(T) != property_id || get_property_id_at_turf(get_turf(user)) != property_id || blocked_property_saves[property_id])
		return FALSE
	if(!experimental_housing_can_build(user, T))
		return FALSE
	if(!experimental_estate_pylon_color(plan_id) || get_estate_pylon_order(property_id, plan_id) || !nexus_tile_clear(T))
		return FALSE
	var/obj/structure/estate_nexus/N = live_estate_nexuses[property_id]
	if(!N || QDELETED(N) || N.obj_destroyed || !get_usable_blueprint(paper, property_id, plan_id))
		return FALSE
	for(var/obj/structure/fluff/traveltile/TT in range(7, user))
		if(TT.craftblock)
			return FALSE
	return TRUE

/obj/item/paper/housing_blueprint/proc/build_estate_pylon(turf/T, mob/living/user, property_id, plan_id)
	if(user.doing)
		return TRUE
	if(!experimental_estate_is_painter(user))
		to_chat(user, span_warning("Only a Painter or Inkbearer can inscribe an estate pylon."))
		return TRUE
	if(!experimental_estate_painter_brush(user))
		to_chat(user, span_warning("I need to hold my painter's brush in the other hand."))
		return TRUE
	if(!SShousing.can_build_estate_pylon(src, T, user, property_id, plan_id))
		to_chat(user, span_warning("The site or blueprint is unsuitable. I need an unspent plan, a clear tile on its designated estate and a completed Nexus. Only one pylon of each kind may stand."))
		return TRUE
	user.visible_message(span_notice("[user] begins painting the foundation of an estate pylon."))
	if(!do_after(user, 10 SECONDS, target = T))
		return TRUE
	if(!SShousing.can_build_estate_pylon(src, T, user, property_id, plan_id))
		to_chat(user, span_warning("The inscription can no longer proceed."))
		return TRUE
	var/serial = blueprint_order_id
	var/list/data = list("version" = 1, "serial" = serial, "property_id" = property_id, "plan" = plan_id, "x" = T.x, "y" = T.y, "z" = T.z)
	if(!SShousing.write_construction_marker(SShousing.construction_receipt_path(serial), data))
		to_chat(user, span_warning("The estate records could not be updated. Nothing has been spent."))
		return TRUE
	SShousing.reserve_estate_pylon(property_id, plan_id, serial)
	var/obj/structure/estate_pylon/P = SShousing.spawn_estate_pylon(data, T)
	P.add_fingerprint(user)
	log_game("EXPERIMENTAL HOUSING: [key_name(user)] built pylon '[serial]' ([plan_id]) at '[property_id]'.")
	user.visible_message(span_notice("[user] finishes inscribing [P]."))
	qdel(src)
	return TRUE
