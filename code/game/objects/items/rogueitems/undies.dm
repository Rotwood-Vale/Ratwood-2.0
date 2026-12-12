/obj/item/undies
	name = "briefs"
	desc = "An absolute necessity."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "briefs"
	w_class = WEIGHT_CLASS_TINY
	resistance_flags = FLAMMABLE
	obj_flags = CAN_BE_HIT
	break_sound = 'sound/foley/cloth_rip.ogg'
	blade_dulling = DULLING_CUT
	max_integrity = 200
	integrity_failure = 0.1
	drop_sound = 'sound/foley/dropsound/cloth_drop.ogg'
	slot_flags = ITEM_SLOT_MOUTH
	var/gendered
	var/race
	var/datum/bodypart_feature/underwear/undies_feature
	var/covers_breasts = FALSE
	sewrepair = TRUE
	var/covers_rear = TRUE
	grid_height = 32
	grid_width = 32
	throw_speed = 0.5
	var/sprite_acc = /datum/sprite_accessory/underwear/briefs

/obj/item/undies/attack(mob/M, mob/user, def_zone)
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		if(!H.underwear)
			if(!get_location_accessible(H, BODY_ZONE_PRECISE_GROIN))
				return
			if(!can_be_worn_by(H, user))
				return
			if(!undies_feature)
				var/datum/bodypart_feature/underwear/undies_new = new /datum/bodypart_feature/underwear()
				undies_new.set_accessory_type(sprite_acc, color, H)
				undies_feature = undies_new
			user.visible_message(span_notice("[user] tries to put [src] on [H]..."))
			if(do_after(user, 50, needhand = 1, target = H))
				if(H.underwear || !can_be_worn_by(H, user)) // asked again, as either may have changed meanwhile
					return
				var/obj/item/bodypart/chest = H.get_bodypart(BODY_ZONE_CHEST)
				chest.add_bodypart_feature(undies_feature)
				user.dropItemToGround(src)
				forceMove(H)
				H.underwear = src
				undies_feature.accessory_colors = color

/obj/item/undies/Destroy()
	// Still worn: clear the wearer's refs so this doesn't hard-delete.
	if(iscarbon(loc))
		var/mob/living/carbon/wearer = loc
		if(wearer.underwear == src && !QDELETED(wearer))
			var/obj/item/bodypart/chest = wearer.get_bodypart(BODY_ZONE_CHEST)
			chest?.remove_bodypart_feature(undies_feature)
			wearer.underwear = null
	if(undies_feature?.underwear_item == src)
		undies_feature.underwear_item = null
	undies_feature = null
	return ..()

/// Whether these can be put on new_wearer. Called before and after putting them on takes its time.
/obj/item/undies/proc/can_be_worn_by(mob/living/carbon/human/new_wearer, mob/user)
	return TRUE

/// Whether these can be taken off right now. Called by both ways of stripping underwear.
/obj/item/undies/proc/can_be_removed(mob/user)
	return TRUE

/// Called after these come off a wearer.
/obj/item/undies/proc/on_removed(mob/living/carbon/human/old_wearer)
	return

/obj/item/undies/bikini
	name = "bikini"
	icon_state = "bikini"
	covers_breasts = TRUE
	sprite_acc = /datum/sprite_accessory/underwear/bikini

/obj/item/undies/panties
	name = "panties"
	icon_state = "panties"
	sprite_acc = /datum/sprite_accessory/underwear/panties

/obj/item/undies/leotard
	name = "leotard"
	icon_state = "leotard"
	covers_breasts = TRUE
	sprite_acc = /datum/sprite_accessory/underwear/leotard

/obj/item/undies/athletic_leotard
	name = "athletic leotard"
	icon_state = "athletic_leotard"
	covers_breasts = TRUE
	sprite_acc = /datum/sprite_accessory/underwear/athletic_leotard

/obj/item/undies/braies
	name = "braies"
	desc = "A pair of linen underpants; Psydonia's most common."
	icon_state = "braies"
	sprite_acc = /datum/sprite_accessory/underwear/braies

/obj/item/undies/loinclothunder
	name = "Small Loincloth"
	desc = "A tight loincloth adjusted to fit like underwear, for those who like a breeze."
	icon_state = "loinclothunder"
	covers_rear = FALSE

// Craft

/datum/crafting_recipe/roguetown/sewing/loinclothunder
	name = "Small Loincloth (1 cloth)"
	result = list(/obj/item/undies/loinclothunder)
	reqs = list(/obj/item/natural/cloth = 1)
	craftdiff = 0

/datum/crafting_recipe/roguetown/sewing/loinclothadjusttwo
	name = "Adjust Small Loincloth to be looser (trousers)"
	result = list(/obj/item/clothing/under/roguetown/loincloth)
	reqs = list(/obj/item/undies/loinclothunder = 1)
	craftdiff = 0

/datum/crafting_recipe/roguetown/sewing/undies
	name = "briefs (1 fibers, 1 cloth)"
	result = list(/obj/item/undies)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/bikini
	name = "bikini (1 fibers, 2 cloth)"
	result = list(/obj/item/undies/bikini)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/panties
	name = "panties (1 cloth)"
	result = list(/obj/item/undies/panties)
	reqs = list(/obj/item/natural/cloth = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/leotard
	name = "leotard (1 fibers, 1 silk)"
	result = list(/obj/item/undies/leotard)
	reqs = list(/obj/item/natural/silk = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/athletic_leotard
	name = "athletic leotard (1 fibers, 1 silk)"
	result = list(/obj/item/undies/athletic_leotard)
	reqs = list(/obj/item/natural/silk = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/braies
	name = "braies (1 cloth)"
	result = list(/obj/item/undies/braies)
	reqs = list(/obj/item/natural/cloth = 1)
	craftdiff = 2
