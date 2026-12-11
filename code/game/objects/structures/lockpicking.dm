/obj
	var/being_picked = FALSE
	var/lockpick_obstructed = FALSE
	var/lockpick_tamper_count = 0
	var/lockpick_tamper_time = 0
	var/lockpick_tamper_tool

/obj/item
	var/can_break_while_lockpicking = FALSE

/obj/proc/record_lockpick_tampering(obj/item/pick)
	lockpick_tamper_count++
	lockpick_tamper_time = world.time
	lockpick_tamper_tool = pick?.name

/atom/proc/can_be_picked(mob/living/user)
	return FALSE

/obj/proc/picked(mob/living/user, obj/item/pick, skill_level, difficulty)
	if(!finish_lockpicking(user))
		return FALSE

	var/break_chance = clamp(60 - (skill_level * 10) + 6 - (difficulty * 10), 0, 100)
	if(pick.can_break_while_lockpicking && prob(break_chance))
		var/pick_name = pick.name
		pick.take_damage(pick.max_integrity, BRUTE, "blunt")
		playsound(src, 'sound/items/pickbreak.ogg', 75)
		if(QDELETED(pick))
			to_chat(user, span_warning("My [pick_name] snaps apart!"))
			var/obstruction_chance = clamp(45 + (5 * (6 - difficulty)) - (5 * skill_level), 0, 75)
			if(prob(obstruction_chance))
				lockpick_obstructed = TRUE
				to_chat(user, span_warning("A fragment lodges in [src]'s keyhole!"))
			else
				drop_lockpick_debris(user)
				to_chat(user, span_notice("The broken pieces fall to the ground."))
		else
			to_chat(user, span_notice("My [pick_name] bends under the strain, but holds."))

	playsound(src, 'sound/items/pickgood1.ogg', 50, TRUE)
	add_sleep_experience(user, /datum/skill/misc/lockpicking, user.STAINT / 2)
	return TRUE

/obj/proc/finish_lockpicking(mob/living/user)
	if(!user)
		return FALSE
	user.visible_message(
		span_warning("[user] picks the lock of [src]!"),
		span_notice("I finish picking the lock of [src].")
	)
	record_featured_stat(FEATURED_STATS_CRIMINALS, user)
	record_round_statistic(STATS_LOCKS_PICKED)
	being_picked = FALSE
	return TRUE

/obj/proc/drop_lockpick_debris(mob/user)
	var/turf/lock_turf = get_turf(src)
	var/turf/drop_location
	if(lock_turf && user)
		var/side = get_dir(lock_turf, user)
		if(side)
			drop_location = get_step(lock_turf, side)
	if(!drop_location && user)
		drop_location = get_turf(user)
	if(drop_location)
		new /obj/effect/decal/cleanable/lockpick_fragments(drop_location)

/obj/proc/clear_lockpick_fragment(mob/user, obj/item/rogueweapon/huntingknife/knife)
	if(!lockpick_obstructed || !user || !knife)
		return FALSE
	if(!isliving(user))
		return FALSE
	var/mob/living/actor = user
	if(actor.get_active_held_item() != knife || !actor.Adjacent(src))
		return FALSE
	to_chat(user, span_notice("I begin carefully prying the broken fragment out of [src]'s keyhole..."))
	if(!do_after(actor, 10 SECONDS, target = src))
		return TRUE
	if(QDELETED(src) || QDELETED(actor) || QDELETED(knife) || !lockpick_obstructed || actor.get_active_held_item() != knife || !actor.Adjacent(src))
		return TRUE
	var/extraction_chance = clamp(50 + actor.get_skill_level(/datum/skill/combat/knives) * 5, 50, 85)
	if(!prob(extraction_chance))
		to_chat(actor, span_warning("The fragment refuses to come loose. The keyhole remains obstructed."))
		return TRUE
	lockpick_obstructed = FALSE
	drop_lockpick_debris(actor)
	knife.take_damage(5, BRUTE, "blunt")
	to_chat(actor, span_notice("I pull the fragment free. The keyhole is clear again."))
	return TRUE

/mob/living/proc/try_pick_lock(obj/target, obj/item/pick, difficulty)
	if(!client || !target || !pick)
		return FALSE
	if(!istype(pick, /obj/item/lockpick) && !istype(pick, /obj/item/melee/touch_attack/lesserknock))
		return FALSE
	if(get_active_held_item() != pick)
		to_chat(src, span_notice("I need the lockpick in my active hand."))
		return FALSE
	if(target.being_picked)
		to_chat(src, span_notice("Someone else is picking [target]."))
		return FALSE
	if(target.lockpick_obstructed)
		to_chat(src, span_warning("A broken fragment obstructs the keyhole. Remove it with a knife first."))
		return FALSE
	if(!target.can_be_picked(src))
		to_chat(src, span_notice("I cannot pick [target] from here."))
		return FALSE

	var/obj/item/wedge = get_inactive_held_item()
	if(!istype(wedge, /obj/item/rogueweapon/huntingknife) && !istype(wedge, /obj/item/lockpick))
		to_chat(src, span_notice("I need a knife or another lockpick in my other hand to apply leverage."))
		return FALSE
	if(!Adjacent(target))
		return FALSE

	var/pick_skill = get_skill_level(/datum/skill/misc/lockpicking)
	log_message("attempting to lockpick [target].", LOG_ATTACK)
	target.record_lockpick_tampering(pick)
	target.being_picked = TRUE
	visible_message(
		span_warning("[src] starts picking the lock of [target]!"),
		span_notice("I start picking the lock of [target]...")
	)
	client.start_lockpick_minigame(target, src, pick, wedge, clamp(difficulty, 1, 6), pick_skill)
	return TRUE

/obj/effect/decal/cleanable/lockpick_fragments
	name = "metal debris"
	desc = null
	icon = 'icons/effects/debris.dmi'
	icon_state = "pick_debris"

/obj/effect/decal/cleanable/lockpick_fragments/get_examine_name(mob/user)
	var/list/examine_name = list("some", " ", in_range(user, src) ? "tool debris" : "metal debris")
	return examine_name.Join("")

/obj/effect/decal/cleanable/lockpick_fragments/examine(mob/user)
	. = ..()
	if(in_range(user, src))
		. += span_info("A few thin metal fragments resembling a broken lockpick.")
	else
		. += span_info("A bunch of metal junk.")

/client/proc/start_lockpick_minigame(obj/target, mob/living/user, obj/item/pick, obj/item/wedge, difficulty, skill_level)
	var/atom/movable/screen/movable/snap/lockpick_ui/ui = new
	ui.target = target
	ui.picker = user
	ui.lockpick = pick
	ui.wedge = wedge
	ui.difficulty = difficulty
	ui.skill_level = skill_level
	ui.clicker = src
	ui.screen_loc = "CENTER-7,CENTER-7"
	screen += ui
	ui.begin_picking()

/atom/movable/screen/movable/snap/lockpick_ui
	name = "Lock"
	icon = 'icons/hud/lockpicking.dmi'
	icon_state = "dim"
	screen_loc = "CENTER"
	locked = TRUE
	plane = HUD_PLANE
	layer = 1
	mouse_drag_pointer = null
	mouse_opacity = MOUSE_OPACITY_OPAQUE

	var/lock_angle = 0
	var/pick_angle = 90
	var/sweet_spot = 90
	var/difficulty = 5
	var/skill_level = 0
	var/client/clicker
	var/mob/living/picker
	var/obj/target
	var/obj/item/lockpick
	var/obj/item/wedge
	var/mouse_held = FALSE
	var/breaking_pick = FALSE
	var/finished = FALSE
	var/was_near_sweet_spot = FALSE
	var/last_break_check = 0
	var/obj/linked_base
	var/obj/linked_lock
	var/obj/linked_pick
	var/obj/linked_wedge

/atom/movable/screen/movable/snap/lockpick_ui/Initialize(mapload)
	. = ..()
	sweet_spot = rand(1, 179)

	linked_base = new(src)
	linked_base.icon = 'icons/hud/lockpicking.dmi'
	linked_base.icon_state = "base"
	linked_base.plane = FLOAT_PLANE
	linked_base.layer = 2
	linked_base.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	vis_contents += linked_base

	linked_lock = new(src)
	linked_lock.icon = 'icons/hud/lockpicking.dmi'
	linked_lock.icon_state = "lock"
	linked_lock.plane = FLOAT_PLANE
	linked_lock.layer = 3
	linked_lock.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	vis_contents += linked_lock

/atom/movable/screen/movable/snap/lockpick_ui/Destroy()
	STOP_PROCESSING(SSfastprocess, src)
	UnregisterSignal(clicker, list(COMSIG_CLIENT_MOUSEDOWN, COMSIG_CLIENT_MOUSEUP))
	UnregisterSignal(picker, COMSIG_MOVABLE_MOVED)
	UnregisterSignal(lockpick, COMSIG_ITEM_DROPPED)
	UnregisterSignal(wedge, COMSIG_ITEM_DROPPED)
	if(clicker)
		clicker.screen -= src
	if(target)
		target.being_picked = FALSE
	vis_contents.Cut()
	QDEL_NULL(linked_base)
	QDEL_NULL(linked_lock)
	QDEL_NULL(linked_pick)
	QDEL_NULL(linked_wedge)
	clicker = null
	picker = null
	target = null
	lockpick = null
	wedge = null
	return ..()

/atom/movable/screen/movable/snap/lockpick_ui/proc/begin_picking()
	linked_pick = new(src)
	linked_pick.icon = 'icons/hud/lockpicking.dmi'
	linked_pick.icon_state = get_lockpick_icon_state(lockpick)
	linked_pick.plane = FLOAT_PLANE + 1
	linked_pick.layer = 4
	linked_pick.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	vis_contents += linked_pick

	linked_wedge = new(src)
	linked_wedge.icon = 'icons/hud/lockpicking.dmi'
	if(istype(wedge, /obj/item/lockpick))
		linked_wedge.icon_state = get_lockpick_icon_state(wedge)
		var/matrix/wedge_transform = matrix()
		wedge_transform.Turn(90)
		linked_wedge.transform = wedge_transform
	else
		linked_wedge.icon_state = "wedge"
	linked_wedge.plane = FLOAT_PLANE + 2
	linked_wedge.layer = 5
	linked_wedge.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	vis_contents += linked_wedge

	RegisterSignal(clicker, COMSIG_CLIENT_MOUSEDOWN, PROC_REF(on_mouse_down))
	RegisterSignal(clicker, COMSIG_CLIENT_MOUSEUP, PROC_REF(on_mouse_up))
	RegisterSignal(picker, COMSIG_MOVABLE_MOVED, PROC_REF(cancel_picking))
	RegisterSignal(lockpick, COMSIG_ITEM_DROPPED, PROC_REF(cancel_picking))
	RegisterSignal(wedge, COMSIG_ITEM_DROPPED, PROC_REF(cancel_picking))
	playsound(picker, 'sound/items/pickgood2.ogg', 60, TRUE)
	START_PROCESSING(SSfastprocess, src)

/atom/movable/screen/movable/snap/lockpick_ui/proc/get_lockpick_icon_state(obj/item/pick)
	if(istype(pick, /obj/item/melee/touch_attack/lesserknock))
		return "spectral_pick"
	if(istype(pick, /obj/item/lockpick/goldpin/silver))
		return "pick_silverpin"
	if(istype(pick, /obj/item/lockpick/goldpin))
		return "pick_goldpin"
	return "pick"

/atom/movable/screen/movable/snap/lockpick_ui/MouseMove(location, control, params)
	if(QDELETED(src) || QDELETED(linked_pick))
		return
	. = ..()
	if(QDELETED(src) || QDELETED(linked_pick))
		return
	var/list/modifiers = params2list(params)
	var/icon_x = text2num(LAZYACCESS(modifiers, ICON_X)) - 240
	var/icon_y = text2num(LAZYACCESS(modifiers, ICON_Y)) - 240
	if(icon_y < 1)
		icon_y = 1
	pick_angle = clamp(ATAN2(icon_x, icon_y), 1, 179)
	var/matrix/pick_transform = matrix()
	pick_transform.Turn(90 - pick_angle)
	linked_pick.transform = pick_transform

/atom/movable/screen/movable/snap/lockpick_ui/proc/on_mouse_down(client/source, atom/target_atom, turf/location, control, params)
	SIGNAL_HANDLER
	var/list/modifiers = params2list(params)
	if(LAZYACCESS(modifiers, MIDDLE_CLICK))
		return
	if(LAZYACCESS(modifiers, RIGHT_CLICK))
		cancel_picking()
		return
	if(source.mob?.in_throw_mode)
		return
	source.click_intercept_time = world.time
	mouse_held = TRUE
	process()

/atom/movable/screen/movable/snap/lockpick_ui/proc/on_mouse_up(datum/source, atom/target_atom, turf/location, control, params)
	SIGNAL_HANDLER
	mouse_held = FALSE
	process()

/atom/movable/screen/movable/snap/lockpick_ui/proc/cancel_picking()
	SIGNAL_HANDLER
	if(QDELETED(src))
		return
	if(breaking_pick)
		return
	if(!finished && picker)
		to_chat(picker, span_notice("I stop picking the lock of [target]."))
		if(target)
			target.add_forensic_action(picker, "tried to lockpick")
			picker.log_message("stopped/failed lockpicking [target].", LOG_ATTACK)
	qdel(src)

/atom/movable/screen/movable/snap/lockpick_ui/process()
	if(QDELETED(src))
		return PROCESS_KILL
	if(!picker || !target || !lockpick || !wedge || QDELETED(linked_lock) || QDELETED(linked_pick) || QDELETED(linked_wedge))
		qdel(src)
		return PROCESS_KILL
	if(picker.get_active_held_item() != lockpick || picker.get_inactive_held_item() != wedge)
		cancel_picking()
		return PROCESS_KILL

	if(mouse_held)
		lock_angle = min(lock_angle + 5, 90)
	else
		lock_angle = max(lock_angle - 4, 0)

	var/completion = lock_angle / 90
	var/angle_distance = abs(sweet_spot - pick_angle)
	var/is_failing = (angle_distance * completion) > (difficulty + (skill_level * 2))
	var/matrix/lock_transform = matrix()
	lock_transform.Turn(lock_angle)
	linked_lock.transform = lock_transform
	var/matrix/wedge_transform = matrix()
	wedge_transform.Turn(lock_angle + (istype(wedge, /obj/item/lockpick) ? 90 : 0))
	linked_wedge.transform = wedge_transform

	var/near_sweet_spot = angle_distance <= 8
	if(near_sweet_spot && !was_near_sweet_spot)
		playsound(picker, 'sound/items/pickgood1.ogg', 1, TRUE)
	was_near_sweet_spot = near_sweet_spot

	if(is_failing)
		if(last_break_check <= world.time)
			var/break_chance = clamp(25 - (skill_level * 4) + (6 - difficulty) * 3, 5, 60)
			if(lockpick.can_break_while_lockpicking && prob(break_chance))
				var/pick_name = lockpick.name
				breaking_pick = TRUE
				lockpick.take_damage(lockpick.max_integrity, BRUTE, "blunt")
				breaking_pick = FALSE
				if(QDELETED(src))
					return PROCESS_KILL
				if(QDELETED(target))
					qdel(src)
					return PROCESS_KILL
				if(QDELETED(lockpick))
					to_chat(picker, span_warning("My [pick_name] snaps apart!"))
					var/obstruction_chance = clamp(45 + (5 * (6 - difficulty)) - (5 * skill_level), 0, 75)
					if(prob(obstruction_chance))
						target.lockpick_obstructed = TRUE
						to_chat(picker, span_warning("A fragment lodges in [target]'s keyhole!"))
					else
						target.drop_lockpick_debris(picker)
						to_chat(picker, span_notice("The broken pieces fall to the ground."))
					target.add_forensic_action(picker, "tried to lockpick")
					picker.log_message("stopped/failed lockpicking [target].", LOG_ATTACK)
					finished = TRUE
					qdel(src)
					return PROCESS_KILL
				to_chat(picker, span_notice("My [pick_name] bends under the strain, but holds."))
			last_break_check = world.time + (2 + difficulty) SECONDS
		lock_angle = max(lock_angle - 15, 0)
		playsound(picker, 'sound/items/pickbad.ogg', 35, TRUE)
	if(completion >= 1 && !is_failing)
		finished = TRUE
		if(mouse_held && clicker)
			clicker.click_intercept_time = world.time + 1 SECONDS
		if(target.picked(picker, lockpick, skill_level, difficulty))
			qdel(src)
			return PROCESS_KILL
		cancel_picking()

	return TRUE
