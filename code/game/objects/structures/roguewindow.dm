
/obj/structure/roguewindow
	name = "window"
	desc = "A glass window, it separates a small slice of civilization from the savage outside world."
	icon = 'icons/roguetown/misc/roguewindow.dmi'
	icon_state = "window-solid"
	layer = TABLE_LAYER
	density = TRUE
	anchored = TRUE
	opacity = FALSE
	sound_opening = TRUE
	max_integrity = 200
	integrity_failure = 0.5
	var/base_state = "window-solid"
	var/lockdir = 0
	var/brokenstate = 0
	blade_dulling = DULLING_BASHCHOP
	pass_flags = LETPASSTHROW
	climb_time = 20
	climb_offset = 10
	attacked_sound = 'sound/combat/hits/onglass/glasshit.ogg'
	break_sound = "glassbreak"
	destroy_sound = 'sound/combat/hits/onwood/destroywalldoor.ogg'
	var/window_lock_strength
	var/wallpress = TRUE
	var/list/repair_costs = list(/obj/item/grown/log/tree/small, /obj/item/natural/glass)
	var/repair_skill = /datum/skill/craft/carpentry
	var/repair_started = FALSE

/obj/structure/roguewindow/Initialize(mapload)
	update_icon()
	return ..()

/obj/structure/roguewindow/can_wallpress()
	return wallpress && !climbable && density

/obj/structure/roguewindow/obj_destruction(damage_flag)
	..()

/obj/structure/roguewindow/attacked_by(obj/item/item, mob/living/user)
	if(..())
		add_forensic_action(user, "hit with [format_text(item.name)]")
	if(obj_broken || obj_destroyed)
		var/obj/effect/track/structure/new_track = SStracks.get_track(/obj/effect/track/structure, get_turf(src))
		message_admins("Window [obj_destroyed ? "destroyed" : "broken"] by [user?.real_name] using [item] [ADMIN_JMP(src)]")
		log_admin("Window [obj_destroyed ? "destroyed" : "broken"] by [user?.real_name] at X:[src.x] Y:[src.y] Z:[src.z] in area: [get_area(src)]")
		new_track.handle_creation(user)

/obj/structure/roguewindow/update_icon()
	if(brokenstate)
		icon_state = "[base_state]br"
		return
	icon_state = "[base_state]"

/obj/structure/roguewindow/proc/repairwindow(obj/item/I, mob/user)
	if(brokenstate)
		if(!repair_started)
			if(istype(I, repair_costs[1]))
				user.visible_message(span_notice("[user] starts repairing [src]."), \
				span_notice("I start repairing [src]."))
				playsound(user, 'sound/misc/wood_saw.ogg', 100, TRUE)
				if(do_after(user, (300 / user.get_skill_level(repair_skill)), target = src)) // 1 skill = 30 secs, 2 skill = 15 secs etc.
					qdel(I)
					playsound(user, 'sound/misc/wood_saw.ogg', 100, TRUE)
					repair_started = TRUE
					var/obj/cast_repair_cost_second = repair_costs[2]
					to_chat(user, span_notice("An additional [initial(cast_repair_cost_second.name)] is needed to finish the job."))
		else if(istype(I, repair_costs[2]))
			user.visible_message(span_notice("[user] starts repairing [src]."), \
			span_notice("I start repairing [src]."))
			playsound(user, 'sound/misc/wood_saw.ogg', 100, TRUE)
			if(do_after(user, (300 / user.get_skill_level(repair_skill)), target = src)) // 1 skill = 30 secs, 2 skill = 15 secs etc.
				qdel(I)
				playsound(user, 'sound/misc/wood_saw.ogg', 100, TRUE)
				icon_state = "[base_state]"
				density = TRUE
				set_climbable(FALSE)
				brokenstate = FALSE
				obj_broken = FALSE
				opacity = initial(opacity)
				obj_integrity = max_integrity
				repair_started = FALSE
				user.visible_message(span_notice("[user] repaired [src]."), \
				span_notice("I repaired [src]."))
	else if(obj_integrity < max_integrity && istype(I, repair_costs[1]))
		to_chat(user, span_warning("[obj_integrity]"))
		user.visible_message(span_notice("[user] starts repairing [src]."), \
		span_notice("I start repairing [src]."))
		playsound(user, 'sound/misc/wood_saw.ogg', 100, TRUE)
		if(do_after(user, (300 / user.get_skill_level(repair_skill)), target = src)) // 1 skill = 30 secs, 2 skill = 15 secs etc.
			qdel(I)
			playsound(user, 'sound/misc/wood_saw.ogg', 100, TRUE)
			obj_integrity = obj_integrity + (max_integrity/2)
			if(obj_integrity > max_integrity)
				obj_integrity = max_integrity
			user.visible_message(span_notice("[user] repaired [src]."), \
			span_notice("I repaired [src]."))

/obj/structure/roguewindow/openclose/OnCrafted(dirin)
	dirin = turn(dirin, 180)
	lockdir = dirin
	. = ..(dirin)

/obj/structure/roguewindow/stained
	icon_state = null
	base_state = null
	opacity = TRUE
	max_integrity = 200
	integrity_failure = 0.5
	repair_costs = list(/obj/item/natural/glass, /obj/item/natural/glass)

/obj/structure/roguewindow/stained/silver
	name = "psydonite window"
	desc = "A glass window stained in the silver of the Otavan Orthodoxy, it represents a time of hope long past which refuses to die."
	icon_state = "stained-silver"
	base_state = "stained-silver"

/obj/structure/roguewindow/stained/yellow
	name = "astratan window"
	desc = "A glass window stained in the gold of the Sun Cult, it represents the undying authority of their faith, ever-present as the wilting gaze of the sun above."
	icon_state = "stained-yellow"
	base_state = "stained-yellow"

/obj/structure/roguewindow/stained/zizo
	name = "zizite window"
	desc = "A glass window stained in the red of the Zizo Cabal, it represents the endless ambition of their cause and goddess, that which is unsatisfied with just one life to live."
	icon_state = "stained-zizo"
	base_state = "stained-zizo"

/obj/structure/roguewindow/stained/matthios
	name = "matthiosan window"
	desc = "Pale violet glass leaded around the Freefolk's gilded mark. Every pane was prised from some lord's chapel, and none of them were paid for."
	icon_state = "stained-matthios"
	base_state = "stained-matthios"

/obj/structure/roguewindow/openclose
	icon_state = "woodwindowdir"
	base_state = "woodwindow"
	opacity = TRUE
	max_integrity = 200
	integrity_failure = 0.5
	window_lock_strength = 100

/obj/structure/roguewindow/openclose/OnCrafted(dirin)
	dir = turn(dirin, 180)
	lockdir = dir

/obj/structure/roguewindow/openclose/Initialize(mapload)
	. = ..()
	lockdir = dir
	icon_state = base_state

/obj/structure/roguewindow/openclose/reinforced
	desc = "A glass window reinforced with a metal mesh, it still won't keep you alive tonight."
	icon_state = "reinforcedwindowdir"
	base_state = "reinforcedwindow"
	max_integrity = 800
	integrity_failure = 0.1
	window_lock_strength = 150
	repair_costs = list(/obj/item/ingot/iron, /obj/item/natural/glass)

/obj/structure/roguewindow/openclose/reinforced/OnCrafted(dirin)
	dir = turn(dirin, 180)
	lockdir = dir

/obj/structure/roguewindow/openclose/reinforced/Initialize(mapload)
	. = ..()
	lockdir = dir
	icon_state = base_state

/obj/structure/roguewindow/openclose/reinforced/brick
	desc = "A glass window reinforced with a metal frame, it should keep you safe from the outside world."
	icon_state = "brickwindowdir"
	base_state = "brickwindow"
	max_integrity = 1000	//Better than reinforced by a bit; metal frame.

/obj/structure/roguewindow/openclose/reinforced/brick/OnCrafted(dirin)
	dir = turn(dirin, 180)
	lockdir = dir

/obj/structure/roguewindow/openclose/reinforced/brick/Initialize(mapload)
	. = ..()
	lockdir = dir
	icon_state = base_state

/obj/structure/roguewindow/harem1
	name = "harem window"
	desc = "An opaque glass window, you can only imagine what is on the other side."
	icon_state = "harem1-solid"
	base_state = "harem1-solid"
	repair_costs = list(/obj/item/natural/glass, /obj/item/natural/glass)

/obj/structure/roguewindow/harem2
	name = "harem window"
	desc = "An opaque glass window, it promises delights and opportunities you may never see realized."
	icon_state = "harem2-solid"
	base_state = "harem2-solid"
	opacity = TRUE
	repair_costs = list(/obj/item/natural/glass, /obj/item/natural/glass)

/obj/structure/roguewindow/harem3
	name = "harem window"
	desc = "An opaque glass window, the blur of colors and shapes behind it serve as ever more temptation to the mind."
	icon_state = "harem3-solid"
	base_state = "harem3-solid"
	repair_costs = list(/obj/item/natural/glass, /obj/item/natural/glass)

/obj/structure/roguewindow/harem3/frosted
	name = "frosted glass window"
	desc = "A frosted glass window, it obscures the view but focuses the mind on just what could be hiding behind it."
	opacity = TRUE

/obj/structure/roguewindow/openclose/Initialize(mapload)
	lockdir = dir
	icon_state = base_state
	GLOB.TodUpdate += src
	return ..()

/obj/structure/roguewindow/openclose/Destroy()
	GLOB.TodUpdate -= src
	return ..()

/obj/structure/roguewindow/openclose/update_tod(todd)
	update_icon()

/obj/structure/roguewindow/openclose/update_icon()
	var/isnight = FALSE
	if(GLOB.tod == "night")
		isnight = TRUE
	if(brokenstate)
		if(isnight)
			icon_state = "[base_state]br"
		else
			icon_state = "w-[base_state]br"
		return
	if(climbable)
		if(isnight)
			icon_state = "[base_state]op"
		else
			icon_state = "w-[base_state]op"
	else
		if(isnight)
			icon_state = "[base_state]"
		else
			icon_state = "w-[base_state]"

/obj/structure/roguewindow/openclose/attack_right(mob/user)
	var/obj/item/active_item = user.get_active_held_item()
	if(get_dir(src,user) == lockdir)
		if(brokenstate)
			to_chat(user, span_warning("It's broken, that would be foolish."))
			return
		if(climbable)
			close_up(user)
		else
			open_up(user)
	else if(lockpick_obstructed && istype(active_item, /obj/item/rogueweapon/huntingknife))
		clear_lockpick_fragment(user, active_item)
	else if(istype(active_item, /obj/item/lockpick))
		var/difficulty = clamp(6 - round(window_lock_strength / 50) + 1, 1, 6)
		if(isliving(user))
			var/mob/living/picker = user
			picker.try_pick_lock(src, active_item, difficulty)
	else
		to_chat(user, span_warning("The window doesn't close from this side."))

/obj/structure/roguewindow/openclose/can_be_picked(mob/living/user)
	return !brokenstate && get_dir(src, user) != lockdir

/obj/structure/roguewindow/openclose/picked(mob/living/user, obj/item/pick, skill_level, difficulty)
	if(!can_be_picked(user))
		being_picked = FALSE
		return FALSE
	if(!..())
		return FALSE
	if(climbable)
		add_forensic_action(user, "pried the latch shut")
		close_up(user)
	else
		add_forensic_action(user, "pried the latch open")
		var/obj/effect/track/structure/new_track = new(get_turf(src))
		new_track.handle_creation(user)
		open_up(user)
	return TRUE

/obj/structure/roguewindow/proc/open_up(mob/user)
	visible_message(span_info("[user] opens [src]."))
	playsound(src, 'sound/foley/doors/windowup.ogg', 100, FALSE)
	set_climbable(TRUE)
	opacity = FALSE
	update_icon()

/obj/structure/roguewindow/proc/force_open()
	playsound(src, 'sound/foley/doors/windowup.ogg', 100, FALSE)
	set_climbable(TRUE)
	opacity = FALSE
	update_icon()

/obj/structure/roguewindow/proc/close_up(mob/user)
	visible_message(span_info("[user] closes [src]."))
	playsound(src, 'sound/foley/doors/windowdown.ogg', 100, FALSE)
	set_climbable(FALSE)
	opacity = TRUE
	update_icon()


/obj/structure/roguewindow/CanAStarPass(ID, to_dir, caller)
	. = ..()
	var/atom/movable/mover = caller
	if(!. && istype(mover) && (mover.pass_flags & PASSTABLE) && climbable)
		return TRUE

/obj/structure/roguewindow/CanPass(atom/movable/mover, turf/target)
	if(istype(mover) && (mover.pass_flags & PASSTABLE) && climbable)
		return 1
	if(isliving(mover))
		if(mover.throwing)
			if(!climbable)
				var/mob/living/thrown = mover
				var/mob/thrower = thrown.throwing.get_thrower()
				if(thrower && thrower != thrown)
					add_forensic_action(thrower, "threw [thrown.real_name] ([thrown.ckey || "no player"]) into it")
					add_forensic_action(thrown, "thrown into it by [thrower.real_name]")
				else
					// A jump, or no one to name
					add_forensic_action(thrown, "thrown into it")
					thrower = thrown
				if(!iscarbon(mover))
					take_damage_from(thrower, 10)
				else
					var/mob/living/carbon/dude = mover
					var/base_damage = 20
					take_damage_from(thrower, base_damage * (dude.STASTR / 10))
			if(brokenstate || climbable)
				if(ishuman(mover))
					var/mob/living/carbon/human/dude = mover
					if(prob(100 - clamp((dude.get_skill_level(/datum/skill/misc/athletics) + dude.get_skill_level(/datum/skill/misc/climbing)) * 10 - (!dude.is_jumping * 30), 10, 100)))
						var/obj/item/bodypart/head/head = dude.get_bodypart(BODY_ZONE_HEAD)
						head.receive_damage(20)
						dude.Stun(5 SECONDS)
						dude.Knockdown(5 SECONDS)
						dude.add_stress(/datum/stressevent/hithead)
						dude.visible_message(
							span_warning("[dude] hits their head as they fly through the window!"),
							span_danger("I hit my head on the window frame!"))
				return 1
	else if(isitem(mover))
		var/obj/item/I = mover
		if(I.throwforce >= 10)
			take_damage_from(I.throwing?.get_thrower(), I.throwforce, cause = "with thrown [format_text(I.name)]")
			if(brokenstate)
				return 1
		else
			return !density
	return ..()

/obj/structure/roguewindow/attackby(obj/item/W, mob/user, params)
	if(user.get_skill_level(repair_skill) > 0 && (istype(W, repair_costs[1]) || istype(W, repair_costs[2]))) // At least 1 skill level needed
		repairwindow(W, user)
	else
		return ..()

/obj/structure/roguewindow/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	if(brokenstate)
		return
	user.changeNext_move(CLICK_CD_INTENTCAP)
	if(HAS_TRAIT(user, TRAIT_BASHDOORS))
		add_forensic_action(user, "bashed")
		take_damage_from(user, 15)
		return
	src.visible_message(span_info("[user] knocks on [src]."))
	add_fingerprint(user)
	playsound(src, 'sound/misc/glassknock.ogg', 100)

/obj/structure/roguewindow/obj_break(damage_flag)
	if(!brokenstate)
		attacked_sound = list('sound/combat/hits/onwood/woodimpact (1).ogg','sound/combat/hits/onwood/woodimpact (2).ogg')
		log_admin("Window broken at X:[src.x] Y:[src.y] Z:[src.z] in area: [get_area(src)]")
		loud_message("A loud crash of a window getting broken rings out", hearing_distance = 14)
		new /obj/item/natural/glass_shard (get_turf(src))
		new /obj/effect/decal/cleanable/debris/glassy(get_turf(src))
		set_climbable(TRUE)
		brokenstate = TRUE
		opacity = FALSE
		on_forced_break(damage_flag)
	update_icon()
	..()


/obj/structure/roguewindow/examine(mob/user)
	. = ..()
	var/obj/cast_repair_cost_first = repair_costs[1]
	var/obj/cast_repair_cost_second = repair_costs[2]
	if((!repair_started) && (obj_integrity < max_integrity))
		. += span_notice("A [initial(cast_repair_cost_first.name)] can be used to repair it.")
		if(brokenstate)
			. += span_notice("An additional [initial(cast_repair_cost_second.name)] is needed to finish repairs.")
	if(repair_started)
		. += span_notice("An additional [initial(cast_repair_cost_second.name)] is needed to finish repairs.")
