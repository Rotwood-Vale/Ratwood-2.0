/mob/living/carbon/human/get_movespeed_modifiers()
	var/list/considering = ..()
	. = considering
	if(HAS_TRAIT(src, TRAIT_IGNORESLOWDOWN))
		for(var/id in .)
			var/list/data = .[id]
			if(data[MOVESPEED_DATA_INDEX_FLAGS] & IGNORE_NOSLOW)
				.[id] = data

/mob/living/carbon/human/slip(knockdown_amount, obj/O, lube, paralyze, forcedrop)
	if(HAS_TRAIT(src, TRAIT_NOSLIPALL))
		return 0
	if (!(lube&GALOSHES_DONT_HELP))
		if(HAS_TRAIT(src, TRAIT_NOSLIPWATER))
			return 0
		if(shoes && istype(shoes, /obj/item/clothing))
			var/obj/item/clothing/CS = shoes
			if (CS.clothing_flags & NOSLIP)
				return 0
	return ..()

/mob/living/carbon/human/Move(NewLoc, direct)
	if(buckled && buckled.loc != NewLoc && HAS_TRAIT(src, TRAIT_BELLYRIDER))
		var/datum/component/bellyriding/harness = buckled.GetComponent(/datum/component/bellyriding)
		if(harness?.current_victim == src)
			harness.start_victim_escape(src)
			return FALSE
/*	if(fixedeye || tempfixeye)
		switch(dir)
			if(NORTH)
				if(direct == WEST|EAST)
					OffBalance(30)
			if(SOUTH)
				if(direct == WEST|EAST)
					OffBalance(30)
			if(EAST)
				if(direct == NORTH|SOUTH)
					OffBalance(30)
			if(WEST)
				if(direct == NORTH|SOUTH)
					OffBalance(30)*/

	. = ..()
	if(loc == NewLoc)

		if(hostage) // If we have a hostage.
			hostage.hostagetaker = null
			hostage = null
			to_chat(src, "<span class='danger'>I need to stand still to make sure I don't lose concentration on my hostage!</span>")

		if(hostagetaker) // If we are TAKEN hostage. Confusing vars at first but then it makes sense.
			attackhostage()

		if(wear_armor)
			if(mobility_flags & MOBILITY_STAND)
				wear_armor.step_action()

		if(wear_neck)
			if(mobility_flags & MOBILITY_STAND)
				if(istype(wear_neck, /obj/item/clothing))
					var/obj/item/clothing/N = wear_neck
					N.step_action()

		if(wear_shirt)
			if(mobility_flags & MOBILITY_STAND)
				wear_shirt.step_action()

		if(cloak)
			if(mobility_flags & MOBILITY_STAND)
				var/obj/item/clothing/C = isclothing(cloak) ? cloak : null
				C?.step_action()

		if(shoes)
			var/obj/item/clothing/shoes/S = shoes
			if(mobility_flags & MOBILITY_STAND && istype(S))
				//Bloody footprints
				var/turf/T = get_turf(src)
				if(S.bloody_shoes && S.bloody_shoes[S.blood_state])
					for(var/obj/effect/decal/cleanable/blood/footprints/oldFP in T)
						if (oldFP.blood_state == S.blood_state)
							return
					//No oldFP or they're all a different kind of blood
					S.bloody_shoes[S.blood_state] = max(0, S.bloody_shoes[S.blood_state] - BLOOD_LOSS_PER_STEP)
					if (S.bloody_shoes[S.blood_state] > BLOOD_LOSS_IN_SPREAD)
						var/obj/effect/decal/cleanable/blood/footprints/FP = new /obj/effect/decal/cleanable/blood/footprints(T)
						FP.blood_state = S.blood_state
						FP.entered_dirs |= dir
						FP.bloodiness = S.bloody_shoes[S.blood_state] - BLOOD_LOSS_IN_SPREAD
						FP.add_blood_DNA(S.return_blood_DNA())
						FP.update_icon()
					update_inv_shoes()
				//End bloody footprints
				S.step_action()
		if(mouth)

			if(mouth.spitoutmouth && prob(5))
				visible_message(span_warning("[src] spits out [mouth]."))
				dropItemToGround(mouth, silent = FALSE)
			if(src.mind?.has_antag_datum(/datum/antagonist/zombie) && (!src.handcuffed) && prob(50))
				visible_message(span_warning("[src] spits out [mouth]."))
				dropItemToGround(mouth, silent = FALSE)
		if(istype(get_turf(src), /turf/open/floor/rogue/snow) && !HAS_TRAIT(src, TRAIT_LIGHT_STEP))
			var/obj/effect/decal/cleanable/blood/footprints/mud/mudprint = new /obj/effect/decal/cleanable/blood/footprints/mud(get_turf(src))
			mudprint.entered_dirs |= dir
			mudprint.update_icon()

		// Auto-close opened wings after moving to avoid making your sprite bigger or other janky stuff
		if(wings_force_open)
			wings_force_open = FALSE
			getorganslot(ORGAN_SLOT_WINGS)?.set_render_dirty()
		else
			var/obj/item/organ/wings/W = getorganslot(ORGAN_SLOT_WINGS)
			if(W && W.is_open)
				CloseWings()

// ===== MOUNTING PONIES =====

/mob/living/carbon/human/buckle_mob(mob/living/M, force = FALSE, check_loc = TRUE)
	if(!force && !HAS_TRAIT(src, TRAIT_PONYGIRL_RIDEABLE))
		return FALSE

	if(..()) // call parent buckle
		if(HAS_TRAIT(M, TRAIT_BELLYRIDER)) // the harness positions them, not the riding component
			return TRUE
		var/datum/component/riding/human/riding_datum = LoadComponent(/datum/component/riding/human)
		riding_datum.vehicle_move_delay = 2
		if(!HAS_TRAIT(src, TRAIT_PONYGIRL_RIDEABLE) && M.mind)
			var/riding_skill = M.get_skill_level(/datum/skill/misc/riding)
			if(riding_skill)
				riding_datum.vehicle_move_delay = max(1, 2 - (riding_skill * 0.2))

		riding_datum.set_riding_offsets(RIDING_OFFSET_ALL, list(
			TEXT_NORTH = list(0, 6),
			TEXT_SOUTH = list(0, 6),
			TEXT_EAST = list(-6, 4),
			TEXT_WEST = list(6, 4)
		))
		riding_datum.set_vehicle_dir_layer(SOUTH, ABOVE_MOB_LAYER)
		riding_datum.set_vehicle_dir_layer(NORTH, OBJ_LAYER)
		riding_datum.set_vehicle_dir_layer(EAST, OBJ_LAYER)
		riding_datum.set_vehicle_dir_layer(WEST, OBJ_LAYER)
		return TRUE
	return FALSE

/mob/living/carbon/human/relaymove(mob/user, direction)
	var/datum/component/bellyriding/harness = GetComponent(/datum/component/bellyriding)
	if(harness?.current_victim == user)
		harness.start_victim_escape(user)
		return FALSE
	if(HAS_TRAIT(src, TRAIT_PONYGIRL_RIDEABLE))
		var/datum/component/riding/riding_datum = GetComponent(/datum/component/riding)
		if(riding_datum)
			return riding_datum.handle_ride(user, direction)
	return ..()

/mob/living/carbon/human/proc/update_rider_steering_verb()
	SIGNAL_HANDLER
	var/datum/component/riding/human/riding = GetComponent(/datum/component/riding)
	if(riding)
		riding.steering_generation++
	var/static/list/mount_verbs = list(
		/mob/living/carbon/human/proc/toggle_rider_steering,
		/mob/living/carbon/human/proc/dismount_rider,
	)
	if(HAS_TRAIT(src, TRAIT_PONYGIRL_RIDEABLE))
		add_verb(src, mount_verbs)
	else
		remove_verb(src, mount_verbs)

/mob/living/carbon/human/proc/toggle_rider_steering()
	set name = "Allow Rider Steering"
	set category = "IC"
	if(!HAS_TRAIT(src, TRAIT_PONYGIRL_RIDEABLE) || incapacitated())
		return
	allow_rider_steering = !allow_rider_steering
	to_chat(src, span_notice("Rider steering is now [allow_rider_steering ? "allowed" : "disabled"]."))
	var/datum/component/riding/human/riding = GetComponent(/datum/component/riding)
	if(riding)
		riding.steering_generation++
	for(var/mob/living/rider in buckled_mobs)
		to_chat(rider, span_notice("[src] [allow_rider_steering ? "allows you to steer again" : "takes control of their own movement"]."))

/mob/living/carbon/human/proc/dismount_rider()
	set name = "Dismount Rider"
	set category = "IC"
	if(!HAS_TRAIT(src, TRAIT_PONYGIRL_RIDEABLE) || !has_buckled_mobs() || !can_resist() || surrendering || HAS_TRAIT(src, TRAIT_PARALYSIS))
		return
	var/datum/component/riding/human/riding = GetComponent(/datum/component/riding)
	if(!riding)
		return
	changeNext_move(CLICK_CD_RESIST)
	riding.force_dismount(buckled_mobs[1])

/// Called only after a disabling effect has actually been applied.
/mob/living/carbon/human/proc/dismount_on_forced_fall()
	if(!HAS_TRAIT(src, TRAIT_PONYGIRL_RIDEABLE) || !has_buckled_mobs())
		return
	if(!IsKnockdown() && !IsParalyzed())
		return
	for(var/mob/living/rider in buckled_mobs.Copy())
		unbuckle_mob(rider, TRUE)
		to_chat(rider, span_warning("You fall off [src] as they collapse!"))
		to_chat(src, span_warning("[rider] tumbles off you as you fall!"))

/mob/living/carbon/human/attackby(obj/item/I, mob/living/user, params)
	var/mob/living/carbon/human/mount = get_pony_mount()
	if(mount)
		visible_message(span_warning("[user]'s attack is redirected to [mount]'s chest!"))
		user.zone_selected = BODY_ZONE_CHEST
		return mount.attackby(I, user, params)
	return ..()

/mob/living/carbon/human/attack_animal(mob/living/simple_animal/M)
	var/mob/living/carbon/human/mount = get_pony_mount()
	if(mount)
		visible_message(span_warning("[M]'s attack is redirected to [mount]!"))
		mount.attack_animal(M)
		return TRUE
	return ..()

/mob/living/carbon/human/bullet_act(obj/projectile/P)
	var/mob/living/carbon/human/mount = get_pony_mount()
	if(mount)
		visible_message(span_warning("The [P] is redirected to [mount]!"))
		return mount.bullet_act(P)
	return ..()

/// Invoke the mount client's ordinary movement path and its shared cooldown.
/mob/living/carbon/human/proc/execute_piloted_move(direction)
	if(!client)
		return FALSE
	return client.Move(get_step(src, direction), direction)
