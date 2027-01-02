/obj/projectile/bullet/reusable
	name = "reusable bullet"
	desc = ""
	ammo_type = /obj/item/ammo_casing/caseless
	impact_effect_type = null
	var/has_dropped = FALSE  //Flag to track if we've already dropped the ammo
	/// Retainer shots may lodge in flesh, but never produce recoverable ammunition.
	var/retainer_spent_projectile = FALSE

/obj/projectile/bullet/reusable/handle_drop()
	if(has_dropped)  //If we've already dropped an ammo, do nothing
		return
	has_dropped = TRUE  //Mark as dropped
	if(retainer_spent_projectile)
		if(dropped && !dropped.is_embedded)
			QDEL_NULL(dropped)
		return
	if(dropped)  //If it exists, move it to the turf
		dropped.forceMove(get_turf(src))
	else if(ammo_type)  //Otherwise create it if this projectile has recoverable ammo
		var/turf/T = get_turf(src)
		dropped = new ammo_type(T)
	return dropped

/obj/projectile/bullet/reusable/on_hit()
	if(ammo_type && (!retainer_spent_projectile || !has_dropped))
		dropped = new ammo_type(src)
		if(retainer_spent_projectile)
			dropped.retainer_spent_ammo = TRUE
			dropped.atc_sealed = TRUE
			dropped.sellprice = 0
			dropped.craft_blocked = TRUE
			dropped.experimental_property_persistence_override = FALSE
			dropped.experimental_safe_persistence_override = FALSE
			var/obj/item/ammo_casing/casing = dropped
			if(istype(casing))
				QDEL_NULL(casing.BB)
	..()

/obj/projectile/bullet/reusable/Destroy()
	// Do not delete ammunition that has already lodged in a victim.
	if(retainer_spent_projectile && dropped?.loc == src)
		qdel(dropped)
	// A surviving casing belongs to the world or its victim, not this shot.
	dropped = null
	return ..()

/obj/projectile/bullet/reusable/on_range()
	handle_drop()
	..()
