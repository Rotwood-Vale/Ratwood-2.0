/datum/component/riding
	var/last_vehicle_move = 0 //used for move delays
	var/last_move_diagonal = FALSE
	var/vehicle_move_delay = 2 //tick delay between movements, lower = faster, higher = slower
	var/keytype
	var/riding_xp_move_counter = 0 //counter to reduce XP spam - award XP every 5 moves

	var/mob/living/driver = null //the first rider — only they can steer

	var/slowed = FALSE
	var/slowvalue = 1

	var/list/riding_offsets = list()	//position_of_user = list(dir = list(px, py)), or RIDING_OFFSET_ALL for a generic one.
	var/list/directional_vehicle_layers = list()	//["[DIRECTION]"] = layer. Don't set it for a direction for default, set a direction to null for no change.
	var/list/directional_vehicle_offsets = list()	//same as above but instead of layer you have a list(px, py)
	var/list/allowed_turf_typecache
	var/list/forbid_turf_typecache					//allow typecache for only certain turfs, forbid to allow all but those. allow only certain turfs will take precedence.
	var/allow_one_away_from_valid_turf = TRUE		//allow moving one tile away from a valid turf but not more.
	var/drive_verb = "paddle"//This is currently only used for the Dinghy
	var/ride_check_rider_incapacitated = FALSE
	var/ride_check_rider_restrained = FALSE
	var/ride_check_ridden_incapacitated = FALSE

	var/del_on_unbuckle_all = FALSE

/datum/component/riding/Initialize()
	if(!ismovableatom(parent))
		return COMPONENT_INCOMPATIBLE
	RegisterSignal(parent, COMSIG_MOVABLE_BUCKLE, PROC_REF(vehicle_mob_buckle))
	RegisterSignal(parent, COMSIG_MOVABLE_UNBUCKLE, PROC_REF(vehicle_mob_unbuckle))
	RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(vehicle_moved))

/datum/component/riding/proc/vehicle_mob_unbuckle(datum/source, mob/living/M, force = FALSE)
	var/atom/movable/AM = parent
	restore_position(M)
	unequip_buckle_inhands(M)
	M.updating_glide_size = TRUE
	if(del_on_unbuckle_all && !AM.has_buckled_mobs())
		qdel(src)
	if(driver == M)
		driver = null
		for(var/mob/living/rider in AM.buckled_mobs.Copy())
			rider.visible_message(span_warning("[rider] is left without a driver and tumbles off [AM]!"), span_warning("Without a driver, I fall off [AM]!"))
			AM.unbuckle_mob(rider, TRUE)

/datum/component/riding/proc/vehicle_mob_buckle(datum/source, mob/living/M, force = FALSE)
	var/atom/movable/AM = parent
	M.set_glide_size(AM.glide_size)
	M.updating_glide_size = FALSE
	if(!driver || QDELETED(driver))
		driver = M
	handle_vehicle_offsets(M)

/datum/component/riding/proc/handle_vehicle_layer()
	var/atom/movable/AM = parent
	var/static/list/defaults = list(TEXT_NORTH = OBJ_LAYER, TEXT_SOUTH = ABOVE_MOB_LAYER, TEXT_EAST = ABOVE_MOB_LAYER, TEXT_WEST = ABOVE_MOB_LAYER)
	. = defaults["[AM.dir]"]
	if(directional_vehicle_layers["[AM.dir]"])
		. = directional_vehicle_layers["[AM.dir]"]
	if(isnull(.))	//you can set it to null to not change it.
		. = AM.layer
	AM.layer = .

/datum/component/riding/proc/set_vehicle_dir_layer(dir, layer)
	directional_vehicle_layers["[dir]"] = layer

/datum/component/riding/proc/vehicle_moved(datum/source)
	var/atom/movable/AM = parent
	var/mob/living/current_driver = driver
	AM.set_glide_size(DELAY_TO_GLIDE_SIZE(vehicle_move_delay))
	var/mob/living/rider
	for(var/mob/M in AM.buckled_mobs)
		if(!istype(M, /mob/living))
			continue
		rider = M
		ride_check(M)
		M.set_glide_size(AM.glide_size)
		if(ishuman(M))
			var/mob/living/carbon/human/human_rider = M
			human_rider.vars["last_mount_move_time"] = world.time
			human_rider.update_mob_action_buttons()
			addtimer(CALLBACK(human_rider, TYPE_PROC_REF(/mob, update_mob_action_buttons)), 2 SECONDS)
	if(!ishuman(AM) || !HAS_TRAIT(AM, TRAIT_PONYGIRL_RIDEABLE))
		award_riding_experience(current_driver)
	handle_vehicle_offsets(rider)
	handle_vehicle_layer()
	if(driver && driver.IsImmobilized())
		force_dismount(driver)

/datum/component/riding/proc/award_riding_experience(mob/living/current_driver)
	var/atom/movable/AM = parent
	if(current_driver && !QDELETED(current_driver) && (current_driver in AM.buckled_mobs))
		if(current_driver.m_intent == MOVE_INTENT_RUN)
			riding_xp_move_counter++
			if(riding_xp_move_counter >= 5)
				var/xp_amt = current_driver.STAINT * 0.1
				var/riding_level = current_driver.get_skill_level(/datum/skill/misc/riding)
				if(riding_level >= SKILL_LEVEL_APPRENTICE)
					xp_amt *= 0.5
				else if(riding_level == SKILL_LEVEL_NONE)
					xp_amt *= 2
				current_driver.mind && current_driver.mind.add_sleep_experience(/datum/skill/misc/riding, xp_amt)
				riding_xp_move_counter = 0
		else
			riding_xp_move_counter = 0 //reset counter if not running
	else
		riding_xp_move_counter = 0

/datum/component/riding/proc/ride_check(mob/living/M)
	var/atom/movable/AM = parent
	var/mob/AMM = AM
	if((ride_check_rider_restrained && M.restrained(TRUE)) || (ride_check_rider_incapacitated && M.incapacitated(FALSE, TRUE)) || (ride_check_ridden_incapacitated && istype(AMM) && AMM.incapacitated(FALSE, TRUE)))
		M.visible_message(span_warning("[M] falls off of [AM]!"), \
						span_warning("I fall off of [AM]!"))
		AM.unbuckle_mob(M)
	return TRUE

/datum/component/riding/proc/force_dismount(mob/living/M)
	var/atom/movable/AM = parent
	AM.unbuckle_mob(M)

/datum/component/riding/proc/handle_vehicle_offsets(mob/living/driver)
	var/atom/movable/AM = parent
	var/AM_dir = "[AM.dir]"
	var/passindex = 0
	var/has_fixedeye = FALSE
	if(AM.has_buckled_mobs())
		for(var/m in AM.buckled_mobs)
			if(ishuman(m))
				var/mob/living/carbon/human/H = m
				if(H.fixedeye)
					has_fixedeye = TRUE
			passindex++
			var/mob/living/buckled_mob = m
			var/list/offsets = get_offsets(passindex, driver)
			var/rider_dir = get_rider_dir(passindex)
			if(!has_fixedeye)
				buckled_mob.setDir(buckled_mob.rider_look_dir || rider_dir)
				dir_loop:
					for(var/offsetdir in offsets)
						if(offsetdir == AM_dir)
							var/list/diroffsets = offsets[offsetdir]
							var/x2off
							var/y2off
							x2off = diroffsets[1]
							if(diroffsets.len >= 2)
								y2off = diroffsets[2]
							if(diroffsets.len == 3)
								buckled_mob.layer = diroffsets[3]
							buckled_mob.set_mob_offsets("riding", _x = x2off, _y = y2off)
							break dir_loop
	var/static/list/default_vehicle_pixel_offsets = list(TEXT_NORTH = list(0, 0), TEXT_SOUTH = list(0, 0), TEXT_EAST = list(0, 0), TEXT_WEST = list(0, 0))
/*	var/px = default_vehicle_pixel_offsets[AM_dir]
	var/py = default_vehicle_pixel_offsets[AM_dir]
	if(directional_vehicle_offsets[AM_dir])
		if(isnull(directional_vehicle_offsets[AM_dir]))
			px = AM.pixel_x
			py = AM.pixel_y
		else
			px = directional_vehicle_offsets[AM_dir][1]
			py = directional_vehicle_offsets[AM_dir][2]
	AM.pixel_x = px
	AM.pixel_y = py*/

/datum/component/riding/proc/set_vehicle_dir_offsets(dir, x, y)
	directional_vehicle_offsets["[dir]"] = list(x, y)

//Override this to set my vehicle's various pixel offsets
/datum/component/riding/proc/get_offsets(pass_index) // list(dir = x, y, layer)
	. = list(TEXT_NORTH = list(0, 0), TEXT_SOUTH = list(0, 0), TEXT_EAST = list(0, 0), TEXT_WEST = list(0, 0))
	if(riding_offsets["[pass_index]"])
		. = riding_offsets["[pass_index]"]
	else if(riding_offsets["[RIDING_OFFSET_ALL]"])
		. = riding_offsets["[RIDING_OFFSET_ALL]"]

/datum/component/riding/proc/set_riding_offsets(index, list/offsets)
	if(!islist(offsets))
		return FALSE
	riding_offsets["[index]"] = offsets

//Override this to set the passengers/riders dir based on which passenger they are.
//ie: rider facing the vehicle's dir, but passenger 2 facing backwards, etc.
/datum/component/riding/proc/get_rider_dir(pass_index)
	var/atom/movable/AM = parent
	return AM.dir

//KEYS
/datum/component/riding/proc/keycheck(mob/user)
	return !keytype || user.is_holding_item_of_type(keytype)

//BUCKLE HOOKS
/datum/component/riding/proc/restore_position(mob/living/buckled_mob)
	if(buckled_mob)
		buckled_mob.reset_offsets("riding")
		if(buckled_mob.client)
			buckled_mob.client.change_view(CONFIG_GET(string/default_view))

//MOVEMENT
/datum/component/riding/proc/turf_check(turf/next, turf/current)
	if(allowed_turf_typecache && !allowed_turf_typecache[next.type])
		return (allow_one_away_from_valid_turf && allowed_turf_typecache[current.type])
	else if(forbid_turf_typecache && forbid_turf_typecache[next.type])
		return (allow_one_away_from_valid_turf && !forbid_turf_typecache[current.type])
	return TRUE

/datum/component/riding/proc/handle_ride(mob/user, direction)
	user.rider_look_dir = 0 // Cancel any rider look override when movement is attempted
	var/atom/movable/AM = parent
	var/fixedeye_driver = FALSE
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(H.fixedeye)
			fixedeye_driver = TRUE
			if(AM.dir != H.dir)
				AM.setDir(H.dir)
				handle_vehicle_layer()
				handle_vehicle_offsets()
	if(user.incapacitated())
		Unbuckle(user)
		return

	if(driver && user != driver) // only the designated driver/first rider can steer
		return

	if(world.time < last_vehicle_move + ((last_move_diagonal? 2 : 1) * vehicle_move_delay))
		return
	last_vehicle_move = world.time

	if(keycheck(user))
		var/turf/next = get_step(AM, direction)
		var/turf/current = get_turf(AM)
		if(!istype(next) || !istype(current))
			return	//not happening.
		if(!turf_check(next, current))
			to_chat(user, span_warning("My [AM] can not go onto [next]!"))
			return
		if(!isturf(AM.loc))
			return
		var/stair_transit_pending = FALSE
		for(var/obj/structure/stairs/stair in current)
			if(stair.get_target_loc(direction))
				stair_transit_pending = TRUE
				break
		step(AM, direction)
		if(AM.loc != next)
			if(stair_transit_pending)
				handle_vehicle_layer()
				handle_vehicle_offsets()
				return TRUE
			var/can_force = !next.density
			if(can_force && (!current.CanPass(AM, next) || !next.CanPass(AM, current)))
				can_force = FALSE
			if(can_force)
				for(var/atom/movable/blocker in current)
					if((blocker.flags_1 & ON_BORDER_1) && blocker.dir == direction && !blocker.CanPass(AM, next))
						can_force = FALSE
						break
			if(can_force)
				for(var/atom/movable/blocker in next)
					if((blocker.flags_1 & ON_BORDER_1) && blocker.dir == turn(direction, 180) && !blocker.CanPass(AM, current))
						can_force = FALSE
						break
			if(can_force)
				for(var/atom/movable/blocker in current)
					if(blocker.density && (blocker.flags_1 & ON_BORDER_1) && blocker.dir == direction)
						can_force = FALSE
						break
			if(can_force)
				for(var/atom/movable/blocker in next)
					if(blocker.density)
						can_force = FALSE
						break
			if(can_force)
				for(var/atom/movable/blocker in next)
					if(blocker.density && (blocker.flags_1 & ON_BORDER_1) && blocker.dir == turn(direction, 180))
						can_force = FALSE
						break
			if(can_force && !(ishuman(AM) && HAS_TRAIT(AM, TRAIT_PONYGIRL_RIDEABLE)))
				AM.forceMove(next)

		if((direction & (direction - 1)) && (AM.loc == next))		//moved diagonally
			last_move_diagonal = TRUE
		else
			last_move_diagonal = FALSE

		if(fixedeye_driver)
			// Fixed-eye riders can strafe, so movement direction and facing direction can differ.
			// Force the mount to visually face where the driver is looking.
			AM.setDir(user.dir)
		handle_vehicle_layer()
		handle_vehicle_offsets()
	else
		to_chat(user, span_warning("I'll need an oar in one of my hands to [drive_verb] [AM]."))
	return TRUE

/datum/component/riding/proc/Unbuckle(atom/movable/M)
	addtimer(CALLBACK(parent, TYPE_PROC_REF(/atom/movable, unbuckle_mob), M), 0, TIMER_UNIQUE)

/datum/component/riding/proc/account_limbs(mob/living/M)
	if(M.get_num_legs() < 2 && !slowed)
		vehicle_move_delay = vehicle_move_delay + slowvalue
		slowed = TRUE
	else if(slowed)
		vehicle_move_delay = vehicle_move_delay - slowvalue
		slowed = FALSE

/datum/component/riding/dinghy/keycheck(mob/user)
	for(var/obj/item/I in user.held_items)
		if(HAS_TRAIT(I, TRAIT_OAR))
			return TRUE
	return FALSE

/datum/component/riding/dinghy/vehicle_mob_unbuckle(datum/source, mob/living/Mob, force = FALSE)
	var/atom/movable/AtomMovable = parent
	restore_position(Mob)
	unequip_buckle_inhands(Mob)
	Mob.updating_glide_size = TRUE
	if(del_on_unbuckle_all && !AtomMovable.has_buckled_mobs())
		qdel(src)
		return
	if(driver == Mob)
		driver = null
		for(var/mob/living/rider in AtomMovable.buckled_mobs)
			driver = rider
			break

///////Yes, I said humans. No, this won't end well...//////////
/datum/component/riding/human
	del_on_unbuckle_all = TRUE
	var/steering_generation = 0

/datum/component/riding/human/Initialize()
	. = ..()
	RegisterSignal(parent, COMSIG_HUMAN_MELEE_UNARMED_ATTACK, PROC_REF(on_host_unarmed_melee))

/// Player passengers request actions from the mount; they never supply its stats.
/datum/component/riding/human/proc/can_rider_steer(mob/user)
	var/mob/living/carbon/human/mount = parent
	if(QDELETED(mount) || QDELETED(user) || !HAS_TRAIT(mount, TRAIT_PONYGIRL_RIDEABLE) || !mount.allow_rider_steering)
		return FALSE
	if(user != driver || user.buckled != mount || !(user in mount.buckled_mobs) || !isturf(mount.loc) || user.loc != mount.loc)
		return FALSE
	var/mob/living/carried = user
	if(istype(carried) && carried.has_status_effect(/datum/status_effect/debuff/harpy_passenger))
		return FALSE
	if(user.incapacitated() || user.restrained() || mount.incapacitated() || !(mount.mobility_flags & MOBILITY_MOVE) || !(mount.mobility_flags & MOBILITY_STAND))
		return FALSE
	return !mount.IsKnockdown() && !mount.IsImmobilized() && !mount.IsFrozen() && !mount.buckled && !mount.throwing && !mount.remote_control && !mount.control_object

/datum/component/riding/human/handle_ride(mob/user, direction)
	var/mob/living/carbon/human/mount = parent
	if(!HAS_TRAIT(mount, TRAIT_PONYGIRL_RIDEABLE))
		return ..()
	if(!can_rider_steer(user) || mount.doing)
		return FALSE
	user.rider_look_dir = 0
	// Both keyboards use the same client Move timer, stamina and collision path.
	// A disconnected player cannot be driven through a separate, faster NPC path.
	. = mount.execute_piloted_move(direction)

/// Only rider-requested Sneak is shared; internal fatigue/rest changes stay local.
/datum/component/riding/human/proc/handle_movement_intent(mob/living/user, intent)
	if(!can_rider_steer(user))
		return FALSE
	var/mob/living/carbon/human/mount = parent
	var/was_sneaking = mount.m_intent == MOVE_INTENT_SNEAK
	var/rider_was_sneaking = user.m_intent == MOVE_INTENT_SNEAK
	mount.toggle_rogmove_intent(intent)
	if(mount.m_intent != intent)
		return FALSE
	if(intent == MOVE_INTENT_SNEAK)
		user.toggle_rogmove_intent(MOVE_INTENT_SNEAK, TRUE)
		if(!was_sneaking || !rider_was_sneaking)
			var/message = span_notice("[user] urges [mount] to lower their stance and walk more cautiously.")
			to_chat(user, message)
			to_chat(mount, message)
	else if(rider_was_sneaking)
		user.toggle_rogmove_intent(MOVE_INTENT_WALK, TRUE)
	user.update_sneak_invis()
	mount.update_sneak_invis()
	if(intent != MOVE_INTENT_SNEAK && was_sneaking)
		user.visible_message(span_notice("[user] guides [mount] to relax their posture again."), span_notice("I guide [mount] to relax their posture again."))
	return TRUE

/datum/component/riding/human/proc/can_rider_act(mob/user)
	var/mob/living/carbon/human/mount = parent
	return can_rider_steer(user) && !mount.doing && mount.next_move <= world.time && !mount.is_swinging()

/datum/component/riding/human/proc/handle_jump(mob/user, atom/target)
	if(!can_rider_act(user))
		return FALSE
	var/mob/living/carbon/human/mount = parent
	return mount.jump_action(target)

/datum/component/riding/human/proc/handle_climb(mob/user, atom/target, along_wall = FALSE)
	if(!can_rider_act(user) || !target || !target.Adjacent(parent))
		return FALSE
	var/mob/living/carbon/human/mount = parent
	if(!(mount.mobility_flags & MOBILITY_USE))
		return FALSE
	if(!along_wall && mount.get_active_held_item())
		to_chat(user, span_warning("[mount] needs an empty active hand to climb here."))
		return FALSE
	var/datum/callback/still_steering = CALLBACK(src, PROC_REF(continue_climb), user, steering_generation)
	mount.changeNext_move(CLICK_CD_MELEE)
	if(along_wall)
		var/turf/open/transparent/openspace/space = target
		if(istype(space))
			. = space.climb_from_openspace(mount, still_steering)
	else if(isturf(target))
		var/turf/climb_target = target
		. = climb_target.attack_hand(mount, null, still_steering)
	else if(istype(target, /obj/structure/flora/newtree) || istype(target, /obj/structure/flora/newtreealt))
		var/obj/structure/flora/tree = target
		. = tree.climb_tree(mount, still_steering)
	qdel(still_steering)

/datum/component/riding/human/proc/continue_climb(mob/user, generation)
	return !QDELETED(src) && generation == steering_generation && can_rider_steer(user)

/datum/component/riding/human/vehicle_moved(datum/source, atom/old_loc, direction, forced = FALSE)
	var/mob/living/carbon/human/mount = parent
	// Normal Move carries buckled mobs already. Cliff climbing and wall
	// traversal use forceMove, which otherwise leaves passengers behind.
	if(forced && HAS_TRAIT(mount, TRAIT_PONYGIRL_RIDEABLE) && isturf(mount.loc) && mount.has_buckled_mobs())
		for(var/mob/living/rider in mount.buckled_mobs.Copy())
			if(!QDELETED(rider) && rider.buckled == mount && rider.loc != mount.loc)
				rider.forceMove(mount.loc)
	return ..()

/datum/component/riding/human/vehicle_mob_unbuckle(datum/source, mob/living/M, force = FALSE)
	var/mob/living/carbon/human/H = parent
	steering_generation++
	H.remove_movespeed_modifier(MOVESPEED_ID_HUMAN_CARRYING)
	. = ..()
	M.refresh_movement_buttons()

/datum/component/riding/human/vehicle_mob_buckle(datum/source, mob/living/M, force = FALSE)
	. = ..()
	var/mob/living/carbon/human/H = parent
	var/amt2use = HUMAN_CARRY_SLOWDOWN
	var/reqstrength = HAS_TRAIT(H, TRAIT_PONYGIRL_RIDEABLE) ? 0 : 10
	if(H.r_grab && H.l_grab)
		if(H.r_grab.grabbed == M)
			if(H.l_grab.grabbed == M)
				reqstrength -= 2
	if(H.STASTR < reqstrength)
		amt2use += 2
	H.add_movespeed_modifier(MOVESPEED_ID_HUMAN_CARRYING, multiplicative_slowdown = amt2use)
	M.refresh_movement_buttons()

/datum/component/riding/human/proc/on_host_unarmed_melee(atom/target)
	var/mob/living/carbon/human/H = parent
	if(H.used_intent.type == INTENT_DISARM && (target in H.buckled_mobs))
		force_dismount(target)

/datum/component/riding/human/handle_vehicle_layer()
	var/atom/movable/AM = parent
	if(AM.has_buckled_mobs())
		for(var/mob/M in AM.buckled_mobs) //ensure proper layering of piggyback and carry, sometimes weird offsets get applied
			M.layer = MOB_LAYER
		if(!AM.buckle_lying)
			if(AM.dir == SOUTH)
				AM.layer = ABOVE_MOB_LAYER
			else
				AM.layer = OBJ_LAYER
		else
			if(AM.dir == NORTH)
				AM.layer = OBJ_LAYER
			else
				AM.layer = ABOVE_MOB_LAYER
	else
		AM.layer = MOB_LAYER

/datum/component/riding/human/get_offsets(pass_index, mob/living/driver)
	var/mob/living/carbon/human/H = parent
	if(H.buckle_lying)
		return list(TEXT_NORTH = list(0, 6), TEXT_SOUTH = list(0, 6), TEXT_EAST = list(0, 6), TEXT_WEST = list(0, 6))
	else if(istype(parent, /mob/living/carbon/human/species/wildshape)) //Snowflake druid travel
		return list(TEXT_NORTH = list(8, 6), TEXT_SOUTH = list(8, 6), TEXT_EAST = list(8, 6), TEXT_WEST = list(8, 6))
	else if(H.has_status_effect(/datum/status_effect/debuff/harpy_flight) && driver?.has_status_effect(/datum/status_effect/debuff/harpy_passenger))
		return list(TEXT_NORTH = list(0, -24), TEXT_SOUTH = list(0, -24), TEXT_EAST = list(0, -24), TEXT_WEST = list(0, -24))
	else
		return list(TEXT_NORTH = list(0, 6), TEXT_SOUTH = list(0, 6), TEXT_EAST = list(-6, 4), TEXT_WEST = list(6, 4))


/datum/component/riding/human/force_dismount(mob/living/user)
	var/atom/movable/AM = parent
	AM.unbuckle_mob(user)
	user.Paralyze(60)
	user.visible_message(span_warning("[user] is knocked off of [AM]!"), span_danger("I am knocked off of [AM]!"))
	playsound(AM.loc, 'sound/combat/grabbreak.ogg', 50, TRUE, -1)

/datum/component/riding/cyborg
	del_on_unbuckle_all = TRUE

/datum/component/riding/cyborg/ride_check(mob/user)
	var/atom/movable/AM = parent
	if(user.incapacitated())
		var/kick = TRUE
		if(kick)
			to_chat(user, span_danger("I fall off of [AM]!"))
			Unbuckle(user)
			return
	if(iscarbon(user))
		var/mob/living/carbon/carbonuser = user
		if(!carbonuser.get_num_arms())
			Unbuckle(user)
			to_chat(user, span_warning("I can't grab onto [AM] with no hands!"))
			return

/datum/component/riding/cyborg/handle_vehicle_layer()
	var/atom/movable/AM = parent
	if(AM.has_buckled_mobs())
		if(AM.dir == SOUTH)
			AM.layer = ABOVE_MOB_LAYER
		else
			AM.layer = OBJ_LAYER
	else
		AM.layer = MOB_LAYER

/datum/component/riding/cyborg/get_offsets(pass_index) // list(dir = x, y, layer)
	return list(TEXT_NORTH = list(0, 4), TEXT_SOUTH = list(0, 4), TEXT_EAST = list(-6, 3), TEXT_WEST = list( 6, 3))

/datum/component/riding/cyborg/handle_vehicle_offsets()
	var/atom/movable/AM = parent
	if(AM.has_buckled_mobs())
		for(var/mob/living/M in AM.buckled_mobs)
			M.setDir(AM.dir)
			..()

/datum/component/riding/cyborg/force_dismount(mob/living/M)
	var/atom/movable/AM = parent
	AM.unbuckle_mob(M)
	var/turf/target = get_edge_target_turf(AM, AM.dir)
	var/turf/targetm = get_step(get_turf(AM), AM.dir)
	M.Move(targetm)
	M.visible_message(span_warning("[M] is thrown clear of [AM]!"), \
					span_warning("You're thrown clear of [AM]!"))
	M.throw_at(target, 14, 5, AM)
	M.Paralyze(60)

/datum/component/riding/proc/equip_buckle_inhands(mob/living/carbon/human/user, amount_required = 1, riding_target_override = null)
	var/atom/movable/AM = parent
	var/amount_equipped = 0
	for(var/amount_needed = amount_required, amount_needed > 0, amount_needed--)
		var/obj/item/riding_offhand/inhand = new /obj/item/riding_offhand(user)
		if(!riding_target_override)
			inhand.rider = user
		else
			inhand.rider = riding_target_override
		inhand.parent = AM
		if(user.put_in_hands(inhand, TRUE))
			amount_equipped++
		else
			break
	if(amount_equipped >= amount_required)
		return TRUE
	else
		unequip_buckle_inhands(user)
		return FALSE

/datum/component/riding/proc/unequip_buckle_inhands(mob/living/carbon/user)
	var/atom/movable/AM = parent
	for(var/obj/item/riding_offhand/O in user.contents)
		if(O.parent != AM)
			stack_trace("RIDING OFFHAND ON WRONG MOB")
			continue
		if(O.selfdeleting)
			continue
		else
			qdel(O)
	return TRUE

/obj/item/riding_offhand
	name = "offhand"
	icon = 'icons/obj/items_and_weapons.dmi'
	icon_state = "offhand"
	w_class = WEIGHT_CLASS_HUGE
	item_flags = ABSTRACT | DROPDEL | NOBLUDGEON
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	var/mob/living/carbon/rider
	var/mob/living/parent
	var/selfdeleting = FALSE

/obj/item/riding_offhand/dropped()
	selfdeleting = TRUE
	. = ..()

/obj/item/riding_offhand/equipped()
	if(loc != rider && loc != parent)
		selfdeleting = TRUE
		qdel(src)
	. = ..()

/obj/item/riding_offhand/Destroy()
	var/atom/movable/AM = parent
	if(selfdeleting)
		if(rider in AM.buckled_mobs)
			AM.unbuckle_mob(rider)
	. = ..()
