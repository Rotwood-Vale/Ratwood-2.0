#define BASE_GRIND_TIME 1 SECONDS

/obj/item/millstone // Previous structure path means it cannot be crafted on tables
	name = "millstone"
	desc = "A millstone used to grind grain into flour."
	icon = 'icons/roguetown/misc/structure.dmi'
	icon_state = "millstone"
	density = FALSE
	anchored = FALSE
	blade_dulling = DULLING_BASH
	max_integrity = 400
	var/list/obj/item/to_grind = list()
	/// Whether someone is already milling everything around them with it.
	var/busy = FALSE

/obj/item/millstone/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Left-click it with a millable item to grind that item. Right-click it to grind every millable item lying on the ground or tables directly around you.")
	. += span_info("Grinding gets faster with cooking skill.")

/obj/item/millstone/attackby(obj/item/milled_item, mob/living/user, params)
	if(!milled_item.mill_result)
		return ..()
	if(!grind_item(milled_item, user))
		return ..()
	return TRUE

/obj/item/millstone/attack_right(mob/user)
	. = ..()
	if(.)
		return
	if(busy)
		to_chat(user, span_warning("[src] is already being worked."))
		return TRUE
	var/list/obj/item/nearby_items = list()
	for(var/obj/item/nearby_item in range(1, user))
		if(nearby_item.mill_result && isturf(nearby_item.loc) && nearby_item.Adjacent(user))
			nearby_items += nearby_item
	if(!length(nearby_items))
		to_chat(user, span_warning("There is nothing to mill around me."))
		return TRUE
	user.visible_message(span_notice("[user] starts milling everything around [user.p_them()]."), span_notice("I start milling everything around me."))
	busy = TRUE
	for(var/obj/item/nearby_item as anything in nearby_items)
		// Someone may have picked it up while the others were being milled
		if(QDELETED(nearby_item) || !isturf(nearby_item.loc) || !nearby_item.Adjacent(user))
			continue
		if(!grind_item(nearby_item, user))
			break
	busy = FALSE
	return TRUE

/// Grinds one item into its mill_result after a delay that shrinks with cooking skill. Returns TRUE on success.
/obj/item/millstone/proc/grind_item(obj/item/milled_item, mob/living/user)
	var/atom/starting_loc = milled_item.loc
	if(!do_after(user, BASE_GRIND_TIME / get_cooktime_divisor(user.get_skill_level(/datum/skill/craft/cooking)), target = src))
		return FALSE
	// Skip an item that was taken away or already milled, without stopping the rest
	if(QDELETED(milled_item) || milled_item.loc != starting_loc)
		return TRUE
	new milled_item.mill_result(get_turf(src))
	qdel(milled_item)
	return TRUE

#undef BASE_GRIND_TIME
