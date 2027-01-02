/obj/item/rope
	name = "rope"
	desc = "A woven hemp rope."
	gender = PLURAL
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "rope"
	slot_flags = ITEM_SLOT_HIP|ITEM_SLOT_WRISTS
	throwforce = 5
	w_class = WEIGHT_CLASS_SMALL
	throw_speed = 1
	throw_range = 3
	breakouttime = 5 SECONDS
	slipouttime = 1 MINUTES
	legcuff_slowdown = 2
	var/cuffsound = 'sound/blank.ogg'
	possible_item_intents = list(/datum/intent/tie)
	firefuel = 5 MINUTES
	drop_sound = 'sound/foley/dropsound/cloth_drop.ogg'
	sewrepair = TRUE
	salvage_amount = 2
	salvage_result = /obj/item/natural/fibers
	grid_width = 32
	grid_height = 64
	nudist_approved = TRUE
	dropshrink = 0.9

/datum/intent/tie
	name = "tie"
	chargetime = 0
	noaa = TRUE
	dodgeable_intent = FALSE
	parriable_intent = FALSE
	misscost = 0

/obj/item/rope/Destroy()
	if(iscarbon(loc))
		var/mob/living/carbon/M = loc
		if(M.handcuffed == src)
			M.handcuffed = null
			M.update_handcuffed()
			if(M.buckled && M.buckled.buckle_requires_restraints)
				M.buckled.unbuckle_mob(M)
		if(M.legcuffed == src)
			M.set_legcuffed(null)
	return ..()

/obj/item/rope/attack(mob/living/carbon/C, mob/living/user)
	if(user.used_intent.type != /datum/intent/tie)
		..()
		return

	if(!istype(C))
		return

	if(user.aimheight > 4)
		try_cuff_arms(C, user)
		return

	if(user.aimheight <= 4)
		try_cuff_legs(C, user)
		return

/obj/item/rope/proc/still_in_reach(mob/user, mob/living/carbon/C)
	return user.Adjacent(C)

/// Time to tie someone, halved for the City Watch
/obj/item/rope/proc/get_tie_time(mob/living/user)
	return HAS_TRAIT(user, TRAIT_CITY_WATCH) ? 3 SECONDS : 6 SECONDS

/obj/item/rope/proc/try_cuff_arms(mob/living/carbon/target, mob/living/user)
	if(target.handcuffed)
		return

	if(!(target.get_num_arms(FALSE) || target.get_arm_ignore()))
		to_chat(user, span_warning("[target] has no arms to tie up."))
		return

	if(target.cmode && target.mobility_flags & MOBILITY_STAND)
		to_chat(user, span_warning("I can't tie them, they are too tense!"))
		return

	var/surrender_mod = 1
	if(target.compliance || target.surrendering || HAS_TRAIT(target, TRAIT_BAGGED))
		surrender_mod = 0.5

	target.visible_message(span_warning("[user] is trying to tie [target]'s arms with [name]!"), \
						span_userdanger("[user] is trying to tie my arms with [name]!"))
	playsound(loc, cuffsound, 100, TRUE, -2)

	var/datum/callback/in_reach = CALLBACK(src, PROC_REF(still_in_reach), user, target)
	if(!(do_mob(user, target, get_tie_time(user) * surrender_mod, extra_checks = in_reach, double_progress = TRUE) && target.get_num_arms(FALSE)))
		to_chat(user, span_warning("I fail to tie up [target]!"))
		return

	apply_cuffs(target, user)
	target.visible_message(span_warning("[user] ties [target] with [name]."), \
						span_danger("[user] ties me up with [name]."))
	SSblackbox.record_feedback("tally", "handcuffs", 1, type)
	log_combat(user, target, "handcuffed", src)

/obj/item/rope/proc/try_cuff_legs(mob/living/carbon/target, mob/living/user)
	if(target.legcuffed)
		return

	if(target.get_num_legs(FALSE) < 2)
		to_chat(user, span_warning("[target] is missing two or one legs."))
		return

	if(target.cmode && target.mobility_flags & MOBILITY_STAND)
		to_chat(user, span_warning("I can't tie them, they are too tense!"))
		return

	var/surrender_mod = 1
	if(target.compliance || target.surrendering)
		surrender_mod = 0.5

	target.visible_message(span_warning("[user] is trying to tie [target]'s legs with [name]!"), \
						span_userdanger("[user] is trying to tie my legs with [name]!"))

	playsound(loc, cuffsound, 30, TRUE, -2)

	var/datum/callback/in_reach = CALLBACK(src, PROC_REF(still_in_reach), user, target)
	if(!do_mob(user, target, get_tie_time(user) * surrender_mod, extra_checks = in_reach, double_progress = TRUE) || target.get_num_legs(FALSE) < 2)
		to_chat(user, span_warning("I fail to tie up [target]!"))
		return

	apply_cuffs(target, user, TRUE)
	target.visible_message(span_warning("[user] ties [target]'s legs with [name]."), \
						span_danger("[user] ties my legs with [name]."))
	SSblackbox.record_feedback("tally", "legcuffs", 1, type)

/obj/item/rope/proc/apply_cuffs(mob/living/carbon/target, mob/user, leg = FALSE)
	if(!leg)
		if(target.handcuffed)
			return

		if(!user.temporarilyRemoveItemFromInventory(src) )
			return

		var/obj/item/cuffs = src

		cuffs.forceMove(target)
		target.handcuffed = cuffs

		target.update_handcuffed()
		return
	else
		if(target.legcuffed)
			return

		if(!user.temporarilyRemoveItemFromInventory(src) )
			return

		var/obj/item/cuffs = src

		cuffs.forceMove(target)
		target.set_legcuffed(cuffs, user)
		return

