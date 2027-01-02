// Equipment is a one-way donation to an individual retainer. Physical items
// may still be dropped by combat, sleep or limb loss, but cannot become loot.
/obj/item
	var/datum/weakref/retainer_gear_owner
	var/retainer_gear_can_drop = FALSE
	/// A fired retainer projectile can only exist inside a projectile or a wound.
	var/retainer_spent_ammo = FALSE

/obj/item/proc/retainer_gear_accessible_to(mob/user)
	return !retainer_spent_ammo && (!retainer_gear_owner || (user && retainer_gear_owner.resolve() == user))

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_bind_gear(obj/item/I, allow_drop = TRUE)
	if(QDELETED(I) || (I.item_flags & ABSTRACT) || !I.retainer_gear_accessible_to(src))
		return
	if(!I.retainer_gear_owner)
		I.retainer_gear_owner = WEAKREF(src)
		I.retainer_gear_can_drop = allow_drop
		retainer_bound_items |= I
	I.experimental_property_persistence_override = FALSE
	I.experimental_safe_persistence_override = FALSE
	I.atc_sealed = TRUE
	I.sellprice = 0
	// Bind real attachments, storage contents, magazines and arrows as well.
	for(var/obj/item/child in I.contents)
		retainer_bind_gear(child, FALSE)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_destroy_gear_item(obj/item/I)
	if(QDELETED(I))
		return
	// Some containers scatter their contents during destruction. Delete bound
	// children first so neither decorations nor ammunition survive a replacement.
	for(var/obj/item/child in I.contents.Copy())
		if(child.retainer_gear_owner?.resolve() == src)
			retainer_destroy_gear_item(child)
	qdel(I)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_destroy_bound_gear()
	for(var/obj/item/I as anything in retainer_bound_items.Copy())
		retainer_destroy_gear_item(I)
	retainer_bound_items.Cut()
	retainer_issued_equipment.Cut()
	retainer_donated_equipment.Cut()
	retainer_repair_supplies.Cut()
	retainer_rest_equipment = null
	retainer_roundend_equipment = null

// Bind items added to existing gear after a successful physical insertion,
// including decorations and ammunition offered after deployment.
/obj/item/Entered(atom/movable/arrived, atom/old_loc)
	. = ..()
	if(retainer_gear_owner && isitem(arrived))
		var/mob/living/carbon/human/species/human/northern/household_guard/G = retainer_gear_owner.resolve()
		if(G && !QDELETED(G))
			G.retainer_bind_gear(arrived, FALSE)

/obj/item/proc/retainer_gear_location_allowed(atom/destination)
	if(!retainer_gear_owner)
		return TRUE
	var/mob/living/carbon/human/species/human/northern/household_guard/G = retainer_gear_owner.resolve()
	if(!G)
		return FALSE
	if(destination == G || (retainer_gear_can_drop && isturf(destination)))
		return TRUE
	var/obj/item/container = destination
	return istype(container) && container.retainer_gear_owner?.resolve() == G

// Equipment can move between its owner's hands, worn slots and bound
// containers. A disarmed weapon can lie on the ground for its owner to recover.
// Any other forced transfer destroys it rather than releasing it as loot.
/obj/item/Moved(atom/OldLoc, Dir, Forced = FALSE)
	. = ..()
	if(QDELETED(src))
		return
	if(retainer_spent_ammo)
		// Native embedding registers the object before moving it into the wound.
		if(is_embedded && (istype(OldLoc, /obj/projectile) || OldLoc == loc))
			if(isbodypart(loc))
				var/obj/item/bodypart/part = loc
				if(part.is_object_embedded(src))
					return
			else if(isliving(loc))
				var/mob/living/host = loc
				if(host.is_object_embedded(src))
					return
		// Forced transfers must not leave a stale wound or yield ammunition.
		if(isbodypart(OldLoc))
			var/obj/item/bodypart/part = OldLoc
			part.remove_embedded_object(src)
		else if(isliving(OldLoc))
			var/mob/living/host = OldLoc
			host.simple_remove_embedded_object(src)
		if(!QDELETED(src))
			qdel(src)
		return
	if(!retainer_gear_owner || retainer_gear_location_allowed(loc))
		return
	var/mob/living/carbon/human/species/human/northern/household_guard/G = retainer_gear_owner.resolve()
	if(G)
		G.retainer_destroy_gear_item(src)
	else
		qdel(src)
