/turf/closed
	abstract_type = /turf/closed
	name = ""
	layer = CLOSED_TURF_LAYER
	plane = WALL_PLANE
	opacity = 1
	density = TRUE
	blocks_air = TRUE
	plane = WALL_PLANE
	var/above_floor
	var/wallpress = TRUE
	var/wallclimb = FALSE
	var/climbdiff = 0
	flags_1 = CAN_BE_DIRTY_1 | CHECK_RICOCHET_1

/turf/closed/handle_ricochet(obj/projectile/P)
	var/turf/p_turf = get_turf(P)
	var/face_direction = get_dir(src, p_turf)
	var/face_angle = dir2angle(face_direction)
	var/incidence_s = GET_ANGLE_OF_INCIDENCE(face_angle, (P.Angle + 180))
	if(abs(incidence_s) > 90 && abs(incidence_s) < 270)
		return FALSE
	var/new_angle_s = SIMPLIFY_DEGREES(face_angle + incidence_s)
	P.setAngle(new_angle_s)
	return TRUE

/turf/closed/basic
	baseturfs = /turf/closed/basic

/turf/closed/basic/New()//Do not convert to Initialize
	SHOULD_CALL_PARENT(FALSE)
	//This is used to optimize the map loader
	return

/// World grid filler (world.turf) - the cheapest possible turf: shared path baseturfs,
/// no dynamic lighting, no sunlight/weather processing
/turf/closed/void
	baseturfs = /turf/closed/void
	dynamic_lighting = FALSE

/turf/closed/void/New()//Do not convert to Initialize
	SHOULD_CALL_PARENT(FALSE)
	return

/turf/closed/void/Initialize(mapload)
	SHOULD_CALL_PARENT(FALSE)
	flags_1 |= INITIALIZED_1
	turf_integrity = max_integrity
	opaque_atom_count = 1
	return INITIALIZE_HINT_NORMAL

/turf/closed/void/get_sky_and_weather_states()
	return

/turf/closed/MouseDrop_T(atom/movable/O, mob/user)
	. = ..()
	if(!can_wallpress())
		return
	if(user == O && isliving(O))
		var/mob/living/L = O
		if(isanimal(L))
			var/mob/living/simple_animal/A = L
			if (!A.dextrous)
				return
		if(L.mobility_flags & MOBILITY_MOVE)
			wallpress(L)
			return
	else if(user != O && ishuman(user) && ishuman(O)) // check to see if user is dragging another mob onto the wall
		var/mob/living/carbon/human/us = user
		var/mob/living/carbon/human/them = O
		if((us.mobility_flags & MOBILITY_MOVE) && (them.mobility_flags & MOBILITY_MOVE) && us.get_highest_grab_state_on(them) > GRAB_PASSIVE)
			wallpress(them, us)

/turf/closed/proc/feel_turf(mob/living/user)
	to_chat(user, span_notice("I start feeling around [src]"))
	if(!do_after(user, 1.5 SECONDS, src))
		return

	for(var/obj/structure/lever/hidden/lever in contents)
		lever.feel_button(user)

/// Whether a mob can currently lean against us. Anything that returns TRUE must be dense and occupy an adjacent turf.
/atom/proc/can_wallpress()
	return FALSE

/turf/closed/can_wallpress()
	return wallpress

/// The atom in this turf that can be leaned against, if any.
/turf/proc/get_wallpress_atom()
	if(can_wallpress())
		return src
	for(var/obj/checked_obj in src)
		if(checked_obj.can_wallpress())
			return checked_obj
	return null

/atom/proc/wallpress(mob/living/user, mob/living/pressing_mob = null)
	if(user.is_wallpressed())
		return
	if(user.is_shifted)
		return
	if(!(user.mobility_flags & MOBILITY_STAND))
		return
	var/dir2wall = get_dir(user,src)
	if(pressing_mob) // step up to the wall
		user.Move(get_step(pressing_mob, user))
		user.setDir(turn(get_dir(pressing_mob, src),180))
		dir2wall = get_dir(user,src)
	if(!(dir2wall in GLOB.cardinals))
		return
	user.set_wallpressed(dir2wall)
	if(pressing_mob)
		user.visible_message(span_info("[user] is pushed against [src] by [pressing_mob]."))
	else if(user.m_intent == MOVE_INTENT_SNEAK)
		to_chat(user, span_info("You press yourself against [src]."))
	else
		user.visible_message(span_info("[user] leans against [src]."))
	switch(dir2wall)
		if(NORTH)
			user.setDir(SOUTH)
			user.set_mob_offsets("wall_press", _x = 0, _y = 20)
		if(SOUTH)
			user.setDir(NORTH)
			user.set_mob_offsets("wall_press", _x = 0, _y = -10)
		if(EAST)
			user.setDir(WEST)
			user.set_mob_offsets("wall_press", _x = 12, _y = 0)
		if(WEST)
			user.setDir(EAST)
			user.set_mob_offsets("wall_press", _x = -12, _y = 0)

/mob/living/proc/get_wallpress_alpha()
	var/skill_level = src.get_skill_level(/datum/skill/misc/sneaking)

	switch(skill_level)
		if(1)
			return 128 //50%
		if(2)
			return 115 //55%
		if(3)
			return 102 //60%
		if(4)
			return 90 //65%
		if(5)
			return 77 //70%
		if(6)
			return 64 //75%

	return 255

/turf/closed/proc/wallshove(mob/living/user)
	if(user.is_wallpressed())
		return
	if(!(user.mobility_flags & MOBILITY_STAND))
		return
	var/dir2wall = get_dir(user,src)
	if(!(dir2wall in GLOB.cardinals))
		return
	user.set_wallpressed(dir2wall)
	switch(dir2wall)
		if(NORTH)
			user.setDir(NORTH)
			user.set_mob_offsets("wall_press", _x = 0, _y = 20)
		if(SOUTH)
			user.setDir(SOUTH)
			user.set_mob_offsets("wall_press", _x = 0, _y = -10)
		if(EAST)
			user.setDir(EAST)
			user.set_mob_offsets("wall_press", _x = 12, _y = 0)
		if(WEST)
			user.setDir(WEST)
			user.set_mob_offsets("wall_press", _x = -12, _y = 0)

/// Sets wallpressed to a cardinal dir or FALSE, doing any related effects
/mob/living/proc/set_wallpressed(new_wallpressed = FALSE)
	if(wallpressed == new_wallpressed)
		return
	wallpressed = new_wallpressed
	if(!wallpressed)
		reset_offsets("wall_press")
	update_wallpress_slowdown()

/// The cardinal dir of the wall we're pressed against, or FALSE.
/mob/living/proc/is_wallpressed()
	SHOULD_BE_PURE(TRUE)
	return wallpressed

/mob/living/proc/update_wallpress_slowdown()
	if(!wallpressed)
		remove_movespeed_modifier("wallpress")
		animate(src, alpha = 255, time = 10)
		REMOVE_TRAIT(src, TRAIT_SPELLCOCKBLOCK, TRAIT_GENERIC)
		return

	add_movespeed_modifier("wallpress", TRUE, 100, override = TRUE, multiplicative_slowdown = 3)
	if(m_intent != MOVE_INTENT_SNEAK)
		return
	ADD_TRAIT(src, TRAIT_SPELLCOCKBLOCK, TRAIT_GENERIC) // spell restrictions don't seem to be working well so I'm doing it this way for now
	var/lean_alpha = get_wallpress_alpha()
	if(src.alpha != 0 && lean_alpha < src.alpha)
		var/used_time = 50
		used_time = max(used_time - (get_skill_level(/datum/skill/misc/sneaking) * 8), 10)
		animate(src, alpha = lean_alpha, time = used_time)

/turf/closed/Bumped(atom/movable/AM)
	..()
	if(density)
		if(ishuman(AM))
			var/mob/living/carbon/human/H = AM
			if(H.dir == get_dir(H,src) && H.m_intent == MOVE_INTENT_RUN && (H.mobility_flags & MOBILITY_STAND))
				H.Immobilize(10)
				H.apply_damage(15, BRUTE, "head", H.run_armor_check("head", "blunt", damage = 15))
				H.toggle_rogmove_intent(MOVE_INTENT_WALK, TRUE)
				playsound(src, "genblunt", 100, TRUE)
				H.visible_message(span_warning("[H] runs into [src]!"), span_warning("I run into [src]!"))
				addtimer(CALLBACK(H, TYPE_PROC_REF(/mob/living/carbon/human, Knockdown), 10), 10)

/turf/closed/Initialize(mapload)
	. = ..()
	if(above_floor)
		var/turf/open/transparent/openspace/target = get_step_multiz(src, UP)
		if(istype(target))
			target.ChangeTurf(above_floor)

/turf/closed/Destroy()
	if(above_floor)
		var/turf/above = get_step_multiz(src, UP)
		if(above)
			if(istype(above, above_floor))
				var/count
				for(var/D in GLOB.cardinals)
					var/turf/T = get_step(above, D)
					if(T)
						var/turf/closed/C = get_step_multiz(T, DOWN)
						if(istype(C))
							count++
					if(count >= 2)
						break
				if(count < 2)
					above.ScrapeAway()
	. = ..()

/turf/closed/attack_hand(mob/user, params, datum/callback/pilot_check = null)
	if(wallclimb && isliving(user))
		var/mob/living/passenger = user
		var/mob/living/carbon/human/mount = passenger.get_mountable_mount()
		if(mount)
			var/datum/component/riding/human/riding = mount.GetComponent(/datum/component/riding)
			return riding?.handle_climb(user, src)
	if(istype(user.buckled, /mob/living/simple_animal/hostile/retaliate/rogue/drider))
		var/mob/living/simple_animal/hostile/retaliate/rogue/drider/mount = user.buckled
		return mount.climb_terrain(src, user)
	if(wallclimb)
		if(isliving(user))
			var/mob/living/L = user
			var/climbsound = 'sound/foley/climb.ogg'
			if(L.stat != CONSCIOUS)
				return
			var/turf/target = get_step_multiz(user, UP)
			if(!istype(target, /turf/open/transparent/openspace))
				to_chat(user, span_warning("I can't climb here."))
				return
			if(!L.can_zTravel(target, UP))
				to_chat(user, span_warning("I can't climb there."))
				return
			target = get_step_multiz(src, UP)
			if(!target || istype(target, /turf/closed) || istype(target, /turf/open/transparent/openspace))
				target = get_step_multiz(user.loc, UP)
				if(!target || !istype(target, /turf/open/transparent/openspace))
					to_chat(user, span_warning("I can't climb here."))
					return
			for(var/obj/structure/F in target)
				if(F && (F.density && !F.climbable))
					to_chat(user, span_warning("I can't climb here."))
					return
			var/used_time = 0
			var/list/helping_items = list()
			if(L.mind)
				var/myskill = L.get_skill_level(/datum/skill/misc/climbing)

				var/has_step_ladder = FALSE
				var/obj/structure/table/TA = locate() in L.loc
				if(TA)
					myskill += 1
					helping_items += TA.name
					has_step_ladder = TRUE
				if(!has_step_ladder)
					var/obj/structure/chair/CH = locate() in L.loc
					if(CH)
						myskill += 1
						helping_items += CH.name
						has_step_ladder = TRUE
				if(!has_step_ladder)
					for(var/mob/living/carbon/human/human in L.loc)
						if(human == L || human.buckled == L)
							continue
						if(!human.cmode && !human.get_active_held_item() && human.mob_size >= MOB_SIZE_HUMAN)
							myskill += 1
							helping_items += human.name
							has_step_ladder = TRUE
							break
				if(!has_step_ladder)
					for(var/mob/living/simple_animal/animal in L.loc)
						if(animal == L)
							continue
						if(animal.tame && animal.mob_size >= MOB_SIZE_HUMAN)
							myskill += 1
							helping_items += animal.name
							has_step_ladder = TRUE
							break

				var/has_wall_ladder = FALSE
				for(var/obj/structure/wallladder/WL in L.loc)
					if(get_dir(WL.loc,src) == WL.dir)
						myskill += 8
						climbsound = 'sound/foley/ladder.ogg'
						helping_items += WL.name
						has_wall_ladder = TRUE
						break
				if(!has_wall_ladder)
					for(var/obj/structure/rope_ladder/rope in L.loc)
						if(get_dir(rope.loc, src) == rope.dir)
							myskill += 5
							climbsound = 'sound/foley/noose_idle.ogg'
							helping_items += rope.name
							has_wall_ladder = TRUE
							break

				if(myskill < climbdiff)
					to_chat(user, span_warning("I'm not capable of climbing this wall."))
					return
				used_time = max(70 - (myskill * 10) - (L.STASPD * 3), 30)
			if(user.m_intent != MOVE_INTENT_SNEAK)
				playsound(user, climbsound, 100, TRUE)
			user.visible_message(span_warning("[user] starts to climb [src][length(helping_items) ? " with the help of \the [english_list(helping_items)]" : ""]."), span_warning("I start to climb [src][length(helping_items) ? " with the help of \the [english_list(helping_items)]" : ""]..."))
			if(do_after(L, used_time, target = src, extra_checks = pilot_check) && (!pilot_check || pilot_check.Invoke()))
				var/pulling = user.pulling
				var/mob/living/carbon/human/climber = user
				var/baseline_stamina_cost = 30 // have to disable stamina regen while on wall bruh in energystamina.dm
				var/climbing_skill = max(climber.get_skill_level(/datum/skill/misc/climbing), SKILL_LEVEL_NOVICE)
				var/stamina_cost_final = round((baseline_stamina_cost / climbing_skill), 1)
				if(ismob(pulling))
					user.pulling.forceMove(target)
				var/climber_armor_class = climber.highest_ac_worn()
				if((climber_armor_class <= ARMOR_CLASS_LIGHT) && !(ismob(pulling))) // if our armour is not light or none OR we are pulling someone we eat shit and die and can't climb vertically at all, except for 'vaulting' aka we got a sold turf we can walk on in front of us
					user.movement_type |= FLYING
				L.stamina_add(stamina_cost_final)
				user.forceMove(target)
				user.movement_type &= ~FLYING
				if(istype(user.loc, /turf/open/transparent/openspace)) // basically only apply this slop after we moved. if we are hovering on the openspace turf, then good, we are doing an 'active climb' instead of the usual vaulting action
					var/climber2wall_dir = get_dir(climber, src)
					climber.set_wallpressed(climber2wall_dir)
					switch(climber2wall_dir)// we are pressed against the wall after all that shit and are facing it, also hugging it too bcoz sou
						if(NORTH)
							climber.setDir(NORTH)
							climber.set_mob_offsets("wall_press", _x = 0, _y = 20)
						if(SOUTH)
							climber.setDir(SOUTH)
							climber.set_mob_offsets("wall_press", _x = 0, _y = -10)
						if(EAST)
							climber.setDir(EAST)
							climber.set_mob_offsets("wall_press", _x = 12, _y = 0)
						if(WEST)
							climber.setDir(WEST)
							climber.set_mob_offsets("wall_press", _x = -12, _y = 0)
					L.apply_status_effect(/datum/status_effect/debuff/climbing_lfwb, stamina_cost_final)
				user.start_pulling(pulling,supress_message = TRUE)
				if(user.m_intent != MOVE_INTENT_SNEAK)
					playsound(user, 'sound/foley/climb.ogg', 100, TRUE)
				if(L.mind)
					L.mind.add_sleep_experience(/datum/skill/misc/climbing, (L.STAINT/2), FALSE)
				return TRUE
	else
		..()

/turf/closed/examine(mob/user)
	. = ..()
	if(wallclimb)
		var/skill = user.get_skill_level(/datum/skill/misc/climbing)
		if(skill >= climbdiff)
			. += span_info("I <b>can</b> climb this wall.")
			if(skill == 6)
				. += span_info("I <b>can</b> move along the ledge here.")
			else if(skill > climbdiff)
				. += span_info("I <b>can</b> move along the ledge here.")
			else
				. += span_info("I <b>cannot</b> move along the ledge here.")
		else if(abs(skill - climbdiff) == 1)
			. += span_info("I cannot climb this wall, but I could with the help of a table or a chair.")
			. += span_info("I <b>cannot</b> move along the ledge here.")
		else
			. += span_info("I <b>cannot</b> climb this wall.")
	else
		. += span_info("This wall cannot be climbed.")

/turf/closed/attack_ghost(mob/dead/observer/user)
	if(!user.Adjacent(src))
		return
	var/turf/target = get_step_multiz(user, UP)
	if(!target)
		to_chat(user, span_warning("I can't go there."))
		return
	if(!istype(target, /turf/open/transparent/openspace))
		to_chat(user, span_warning("I can't go there."))
		return
	user.forceMove(target)
	to_chat(user, span_warning("I crawl up the wall."))
	. = ..()

/turf/closed/get_smooth_underlay_icon(mutable_appearance/underlay_appearance, turf/asking_turf, adjacency_dir)
	return FALSE

/turf/closed/CanPass(atom/movable/mover, turf/target)
	if(istype(mover) && (mover.pass_flags & PASSCLOSEDTURF))
		return TRUE
	return ..()

/turf/closed/indestructible
	name = "wall"
	icon = 'icons/turf/walls.dmi'
	explosion_block = 50
	baseturfs = /turf/closed/indestructible

/turf/closed/indestructible/TerraformTurf(path, new_baseturf, flags, defer_change = FALSE, ignore_air = FALSE)
	return

/turf/closed/indestructible/acid_act(acidpwr, acid_volume, acid_id)
	return 0

/turf/closed/indestructible/Melt()
	to_be_destroyed = FALSE
	return src

/turf/closed/indestructible/splashscreen
	name = ""
	icon = 'icons/title_static.png'
	icon_state = ""
	layer = FLY_LAYER
	bullet_bounce_sound = null
	baseturfs = /turf/closed/indestructible/splashscreen

/turf/closed/indestructible/splashscreen/New()
	SStitle.splash_turf = src
	if(SStitle.icon)
		icon = SStitle.icon
	filters += filter(type="wave", x=0, y=2, size=0.3, offset=0)
	animate(filters[filters.len], loop=-1, time=10, offset=2)
	animate(time=0, offset=0)
	..()

/turf/closed/indestructible/splashscreen/vv_edit_var(var_name, var_value)
	. = ..()
	if(.)
		switch(var_name)
			if("icon")
				SStitle.icon = icon

/turf/closed/indestructible/riveted
	icon = 'icons/turf/walls/riveted.dmi'
	icon_state = "riveted"
	smooth = SMOOTH_TRUE
	baseturfs = /turf/closed/indestructible/riveted
