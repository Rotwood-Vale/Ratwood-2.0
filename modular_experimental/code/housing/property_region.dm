

/obj/effect/landmark/property_region
	name = "property region"
	icon = 'modular_experimental/sprites/landmarks.dmi'
	icon_state = "property"
	var/property_id = null
	var/region_id = "main"


/obj/effect/landmark/property_region/Initialize(mapload)
	. = ..()

	if(!istext(property_id) || !length(property_id))
		log_mapping(
			"Property region marker at [AREACOORD(src)] has no property_id."
		)

		return INITIALIZE_HINT_QDEL

	var/turf/T = get_turf(src)

	if(!T)
		log_mapping(
			"Property region marker '[property_id]' has no valid turf."
		)

		return INITIALIZE_HINT_QDEL

	if(!SShousing)
		log_mapping(
			"Property region marker '[property_id]' at [AREACOORD(src)] could not find SShousing."
		)

		return INITIALIZE_HINT_QDEL

	if(!SShousing.register_property_turf(property_id, T, region_id))
		log_mapping(
			"Property region marker '[property_id]' failed to register turf at [AREACOORD(src)]."
		)

		return INITIALIZE_HINT_QDEL

	/*
	 * This is mapper metadata only.
	 *
	 * Once its turf has been registered, there is no reason for the
	 * marker itself to remain in the live round.
	 */
	return INITIALIZE_HINT_QDEL


/obj/effect/landmark/property_definition
	name = "property definition"
	icon = 'modular_experimental/sprites/source.dmi'
	icon_state = "door"

	var/property_id = null
	// Original minimum XYZ of a pre-region DMM. Leave zero for new estates.
	var/legacy_x = 0
	var/legacy_y = 0
	var/legacy_z = 0
	var/property_type = EXP_PROPERTY_TYPE_APARTMENT
	var/rent_amount = 0
	var/max_delinquent_rounds = 2


/obj/effect/landmark/property_definition/Initialize(mapload)
	. = ..()

	if(!SShousing.register_property_definition(
		property_id,
		property_type,
		rent_amount,
		max_delinquent_rounds
	))
		log_mapping("Invalid Experimental housing definition at [AREACOORD(src)].")
	else if(legacy_x && legacy_y && legacy_z)
		SShousing.legacy_origins[property_id] = list(legacy_x, legacy_y, legacy_z)

	return INITIALIZE_HINT_QDEL

/// Place on a main-region tile inside the estate. No property_id override needed.
/obj/effect/landmark/housing_spawn
	name = "estate spawn"
	icon = 'modular_experimental/sprites/landmarks.dmi'
	icon_state = "property"

/obj/effect/landmark/housing_spawn/Initialize(mapload)
	. = ..()
	var/turf/T = get_turf(src)
	if(T && SShousing)
		SShousing.property_spawn_positions["[T.x],[T.y],[T.z]"] = list(T.x, T.y, T.z)
	return INITIALIZE_HINT_QDEL
