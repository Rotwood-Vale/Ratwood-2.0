#define SEARCHTIME 6 // Standard search cooldown = 0.6 seconds
//newtree

/obj/structure/flora/roguetree
	name = "old tree"
	desc = "An old wicked tree that not even elves could love."
	icon = 'icons/roguetown/misc/foliagetall.dmi'
	icon_state = "t1"
	opacity = 1
	density = 1
	max_integrity = 200
	blade_dulling = DULLING_CUT
	pixel_x = -16
	layer = 4.81
	attacked_sound = 'sound/misc/woodhit.ogg'
	destroy_sound = 'sound/misc/woodhit.ogg'
	debris = list(/obj/item/grown/log/tree/stick = 2)
	static_debris = list(/obj/item/grown/log/tree = 1)
	alpha = 200
	var/stump_type = /obj/structure/flora/roguetree/stump
	metalizer_result = /obj/machinery/light/rogue/lanternpost
	smeltresult = /obj/item/rogueore/coal

/obj/structure/flora/roguetree/attack_right(mob/user)
	handle_special_items_retrieval(user, src)

/obj/structure/flora/roguetree/attackby(obj/item/I, mob/living/user, params)
	if(!isliving(user) || user.used_intent.blade_class != BCLASS_CHOP)
		return ..()
	var/mob/living/L = user
	if(L.client && !L.client.prefs?.autowoodcut)
		return ..()
	if(user.doing)
		return ..()
	user.doing = FALSE
	while(!QDELETED(src) && user.Adjacent(src))
		if((L.energy > 0) && do_after(user, 1.5 SECONDS, TRUE, src))
			if(QDELETED(src))
				break
			..()
		else
			break

/obj/structure/flora/roguetree/attacked_by(obj/item/I, mob/living/user)
	var/was_destroyed = obj_destroyed
	. = ..()
	if(.)
		if(!was_destroyed && obj_destroyed)
			SEND_SIGNAL(user, COMSIG_MOB_FELL_TREE)
			record_featured_stat(FEATURED_STATS_TREE_FELLERS, user)
			record_round_statistic(STATS_TREES_CUT)

/obj/structure/flora/roguetree/spark_act()
	fire_act()

/obj/structure/flora/roguetree/Initialize(mapload)
	. = ..()

/*
	if(makevines)
		var/turf/target = get_step_multiz(src, UP)
		if(istype(target, /turf/open/transparent/openspace))
			target.ChangeTurf(/turf/open/floor/rogue/shroud)
			var/makecanopy = FALSE
			for(var/D in GLOB.cardinals)
				if(!makecanopy)
					var/turf/NT = get_step(src, D)
					for(var/obj/structure/flora/roguetree/R in NT)
						if(R.makevines)
							makecanopy = TRUE
							break
			if(makecanopy)
				for(var/D in GLOB.cardinals)
					var/turf/NT = get_step(target, D)
					if(NT)
						if(istype(NT, /turf/open/transparent/openspace) || istype(NT, /turf/open/floor/rogue/shroud))
							NT.ChangeTurf(/turf/closed/wall/shroud)
							for(var/X in GLOB.cardinals)
								var/turf/NA = get_step(NT, X)
								if(NA)
									if(istype(NA, /turf/open/transparent/openspace))
										NA.ChangeTurf(/turf/open/floor/rogue/shroud)
*/

	if(istype(loc, /turf/open/floor/rogue/grass))
		var/turf/T = loc
		T.ChangeTurf(/turf/open/floor/rogue/dirt)

/obj/structure/flora/roguetree/obj_destruction(damage_flag)
	if(stump_type)
		new stump_type(loc)
	playsound(src, 'sound/misc/treefall.ogg', 100, FALSE)
	. = ..()


/obj/structure/flora/roguetree/Initialize(mapload)
	. = ..()
	icon_state = "t[rand(1,16)]"

/obj/structure/flora/roguetree/proc/bless_tree(mob/user)
	if(obj_integrity < max_integrity)
		obj_integrity = min(max_integrity, obj_integrity + round(max_integrity / 2))
		return TRUE
	return FALSE

/obj/structure/flora/roguetree/proc/reinvigorate_tree(mob/user)
	if(type == /obj/structure/flora/roguetree)
		spawn_reinvigorated_tree()
		if(isliving(user) && user.mind)
			user.mind.add_sleep_experience(/datum/skill/magic/druidic, 20)
		return TRUE
	return FALSE

/obj/structure/flora/roguetree/proc/spawn_reinvigorated_tree()
	new /obj/structure/flora/newtree(get_turf(src))
	qdel(src)
	return TRUE

/obj/structure/flora/roguetree/evil/Initialize(mapload)
	. = ..()
	icon_state = "wv[rand(1,2)]"
	SSpoint_ambience.register_source(src, /datum/point_ambience_category/misc)

/obj/structure/flora/roguetree/evil/Destroy()
	SSpoint_ambience.unregister_source(src, /datum/point_ambience_category/misc)
	if(controller)
		controller.endvines()
		controller.tree = null
	controller = null
	. = ..()

/obj/structure/flora/roguetree/evil
	var/datum/vine_controller/controller

/obj/structure/flora/roguetree/evil/reinvigorate_tree(mob/user)
	var/turf/T = get_turf(src)
	for(var/D in GLOB.cardinals)
		var/turf/adj = get_step(T, D)
		if(!isclosedturf(adj) && !locate(/obj/structure/glowshroom) in adj)
			new /obj/structure/glowshroom(adj)
	// Evil trees cleansed by Dendor's blessing become sanctified, not merely regrown.
	new /obj/structure/flora/roguetree/wise/sanctified(T)
	qdel(src)
	if(isliving(user) && user.mind)
		user.mind.add_sleep_experience(/datum/skill/magic/druidic, 50)
	return TRUE

/obj/structure/flora/roguetree/wise
	name = "sacred tree"
	desc = "A blessed primordial tree, ancient beyond years. Said to be the very embodiment of the Tree Father himself—whose presence alone imbues druids with wild energies."
	icon_state = "mystical"
	max_integrity = 400
	var/activated = FALSE
	var/cooldown = FALSE
	var/retaliation_messages = list(
		"LEAVE FOREST ALONE!",
		"DENDOR PROTECTS!",
		"NATURE'S WRATH!",
		"BEGONE, INTERLOPER!"
	)

/obj/structure/flora/roguetree/wise/Initialize(mapload)
	. = ..()
	icon_state = "mystical"

/obj/structure/flora/roguetree/wise/attackby(obj/item/I, mob/user, params)
	. = ..()
	if(activated && !cooldown)
		retaliate(user)


/obj/structure/flora/roguetree/wise/proc/retaliate(mob/living/target)
	if(cooldown || !istype(target) || !activated)
		return

	cooldown = TRUE
	addtimer(VARSET_CALLBACK(src, cooldown, FALSE), 5 SECONDS)

	var/message = pick(retaliation_messages)
	say(span_danger("[message]"))

	var/atom/throw_target = get_edge_target_turf(src, get_dir(src, target))
	target.throw_at(throw_target, 4, 2)
	target.adjustBruteLoss(8)

/obj/structure/flora/roguetree/wise
	var/examine_plays_music = TRUE

/obj/structure/flora/roguetree/wise/examine(mob/user)
	. = ..()
	if(examine_plays_music)
		SEND_SOUND(user, sound(null))
		playsound(user, 'sound/music/tree.ogg', 80)

/obj/structure/flora/roguetree/wise/bless_tree(mob/user)
	if(obj_integrity < max_integrity)
		obj_integrity = min(max_integrity, obj_integrity + 50)
		return TRUE
	return FALSE

/// Converts an unsanctified wise tree into a sanctified wise tree.
/// Called from blesscrop when blessed seed powder is held.
/obj/structure/flora/roguetree/wise/reinvigorate_tree(mob/user)
	if(istype(src, /obj/structure/flora/roguetree/wise/sanctified))
		return FALSE  // already sanctified in some form
	var/turf/T = get_turf(src)
	new /obj/structure/flora/roguetree/wise/sanctified/wise(T)
	qdel(src)
	if(isliving(user) && user.mind)
		user.mind.add_sleep_experience(/datum/skill/magic/druidic, 50)
	return TRUE

/obj/structure/flora/roguetree/wise/proc/notify_nearby_dendorites()
	for(var/mob/living/carbon/human/H in GLOB.alive_mob_list)
		if(H.patron?.type != /datum/patron/divine/dendor)
			continue
		if(H.z != z)
			continue
		if(get_dist(H, src) > 10)
			continue
		H.add_stress(/datum/stressevent/treefather_loss)
		var/tree_dir = dir2text(get_dir(H, src))
		to_chat(H, span_boldwarning("A sacred tree has fallen to my [tree_dir]! The land's natural energies feel disrupted."))
		playsound(H, 'sound/misc/jack_killing_2.ogg', 60, FALSE)

/obj/structure/flora/roguetree/wise/proc/fling_nearby_mobs()
	for(var/mob/living/L in range(3, src))
		if(L.stat == DEAD)
			continue
		var/atom/throwtarget = get_edge_target_turf(src, get_dir(src, get_step_away(L, src)))
		if(!throwtarget)
			continue
		L.safe_throw_at(throwtarget, 4, 1, force = MOVE_FORCE_STRONG)
		L.Knockdown(2 SECONDS)

/obj/structure/flora/roguetree/wise/obj_destruction(damage_flag)
	fling_nearby_mobs()
	notify_nearby_dendorites()
	return ..()

/obj/structure/flora/roguetree/burnt
	name = "burnt tree"
	desc = "Maybe lightning, maybe war, took the life of this once lively tree."
	icon = 'icons/roguetown/misc/96x96.dmi'
	icon_state = "t1"
	stump_type = /obj/structure/flora/roguetree/stump/burnt
	pixel_x = -32

/obj/structure/flora/roguetree/burnt/Initialize(mapload)
	. = ..()
	icon_state = "t[rand(1,4)]"

/obj/structure/flora/roguetree/burnt/reinvigorate_tree(mob/user)
	spawn_reinvigorated_tree()
	if(isliving(user) && user.mind)
		user.mind.add_sleep_experience(/datum/skill/magic/druidic, 20)
	return TRUE

/obj/structure/flora/roguetree/stump/burnt
	name = "tree stump"
	desc = "This stump is burnt. Maybe someone was trying to get coal the easy way."
	icon_state = "st1"
	icon = 'icons/roguetown/misc/96x96.dmi'
	stump_type = null
	pixel_x = -32
	metalizer_result = /obj/machinery/anvil

/obj/structure/flora/roguetree/stump/burnt/Initialize(mapload)
	. = ..()
	icon_state = "st[rand(1,2)]"

/obj/structure/flora/roguetree/stump/pine
	name = "pine stump"
	icon_state = "dead4"
	icon = 'icons/obj/flora/pines.dmi'
	static_debris = list(/obj/item/rogueore/coal/charcoal = 1)
	stump_type = null
	pixel_x = -32

/obj/structure/flora/roguetree/stump/pine/Initialize(mapload)
	. = ..()
	icon_state = "dead[rand(4,5)]"

/obj/structure/flora/roguetree/underworld
	name = "screaming tree"
	desc = "Human faces everywhere."
	icon = 'icons/roguetown/misc/foliagetall.dmi'
	icon_state = "screaming1"
	opacity = 1
	density = 1

/obj/structure/flora/roguetree/underworld/Initialize(mapload)
	. = ..()
	icon_state = "screaming[rand(1,3)]"

/obj/structure/flora/roguetree/stump
	name = "tree stump"
	desc = "Someone cut this tree down."
	icon_state = "t1stump"
	opacity = 0
	max_integrity = 100
	climbable = TRUE
	climb_time = 0
	layer = TABLE_LAYER
	plane = GAME_PLANE
	pass_flags = LETPASSTHROW
	blade_dulling = DULLING_CUT
	// debris = list(/obj/item/grown/log/tree/stick = 1) // Removed for lumberjacking/handcart upgrade PR
	static_debris = list(/obj/item/grown/log/tree/small = 1)
	alpha = 255
	pixel_x = -16
	climb_offset = 14
	stump_type = FALSE
	metalizer_result = /obj/machinery/anvil
	var/lumber_amount = 1
	var/lumber = /obj/item/grown/log/tree/small

/obj/structure/flora/roguetree/stump/Initialize(mapload)
	. = ..()
	icon_state = "t[rand(1,4)]stump"

/obj/structure/flora/roguetree/stump/reinvigorate_tree(mob/user)
	if(type != /obj/structure/flora/roguetree/stump && !istype(src, /obj/structure/flora/roguetree/stump/burnt) && !istype(src, /obj/structure/flora/roguetree/stump/pine))
		return FALSE
	var/obj/structure/tree_sapling/sapling
	if(istype(src, /obj/structure/flora/roguetree/stump/pine))
		sapling = new /obj/structure/tree_sapling/pine(get_turf(src))
	else
		sapling = new /obj/structure/tree_sapling(get_turf(src))
	sapling.advance_stage()
	sapling.advance_stage()
	qdel(src)
	if(isliving(user) && user.mind)
		user.mind.add_sleep_experience(/datum/skill/magic/druidic, 20)
	return TRUE

/obj/structure/flora/roguetree/stump/attackby(obj/item/I, mob/living/user, params)
	if(istype(I, /obj/item/rogueweapon/shovel))
		var/skill_level = user.get_skill_level(/datum/skill/labor/lumberjacking)
		var/dig_time = (120 - (skill_level * 15)) / 2
		playsound(src, 'sound/items/dig_shovel.ogg', 80, TRUE)
		if(!do_after(user, dig_time, target = user))
			return
		to_chat(user, span_notice("I dig up [src]."))
		new lumber(get_turf(src))
		playsound(src, destroy_sound, 100, TRUE)
		qdel(src)
		return TRUE
	if(user.used_intent.blade_class == BCLASS_CHOP && lumber_amount)
		var/skill_level = user.get_skill_level(/datum/skill/labor/lumberjacking)
		var/lumber_time = (120 - (skill_level * 15))
		playsound(src, 'sound/misc/woodhit.ogg', 100, TRUE)
		if(!do_after(user, lumber_time, target = user))
			return
		lumber_amount = rand(lumber_amount, max(lumber_amount, round(skill_level / 2)))
		var/essense_sound_played = FALSE //This is here so the sound wont play multiple times if the essense itself spawns multiple times
		for(var/i = 0; i < lumber_amount; i++)
			if(prob(skill_level + user.goodluck(2)))
				new /obj/item/grown/log/tree/small/essence(get_turf(src))
				if(!essense_sound_played)
					essense_sound_played = TRUE
					to_chat(user, span_warning("Dendor watches over us..."))
					playsound(src,pick('sound/items/gem.ogg'), 100, FALSE)
			else
				new lumber(get_turf(src))
		if(!skill_level)
			to_chat(user, span_info("I could have gotten more timber were I more skilled..."))
		user.mind.add_sleep_experience(/datum/skill/labor/lumberjacking, (user.STAINT*0.5))
		playsound(src, destroy_sound, 100, TRUE)
		qdel(src)
		return TRUE
	if(!user.cmode)
		if(!(I.item_flags & ABSTRACT))
			if(user.transferItemToLoc(I, drop_location(), silent = FALSE))
				var/list/click_params = params2list(params)
				if(!click_params || !click_params["icon-x"] || !click_params["icon-y"])
					return TRUE
				I.pixel_x = initial(I.pixel_x) += CLAMP(text2num(click_params["icon-x"]) - 16, -(world.icon_size/2), world.icon_size/2) + pixel_x
				I.pixel_y = initial(I.pixel_y) += CLAMP(text2num(click_params["icon-y"]) - 16, -(world.icon_size/2), world.icon_size/2) + pixel_y
				return TRUE
	return ..()

/obj/structure/flora/roguetree/stump/ongive(mob/user, params)
	var/obj/item/I = user.get_active_held_item()
	if(!I || (I.item_flags & ABSTRACT))
		return
	if(user.transferItemToLoc(I, drop_location(), silent = FALSE))
		var/list/click_params = params2list(params)
		if(!click_params || !click_params["icon-x"] || !click_params["icon-y"])
			return TRUE
		I.pixel_x = initial(I.pixel_x) += CLAMP(text2num(click_params["icon-x"]) - 16, -(world.icon_size/2), world.icon_size/2) + pixel_x
		I.pixel_y = initial(I.pixel_y) += CLAMP(text2num(click_params["icon-y"]) - 16, -(world.icon_size/2), world.icon_size/2) + pixel_y
		return TRUE



/obj/structure/flora/roguetree/stump/attack_hand(mob/living/user)
	if(Adjacent(user) && user.pulling)
		if(isliving(user.pulling))
			var/mob/living/pushed_mob = user.pulling
			if(pushed_mob.buckled)
				to_chat(user, span_warning("[pushed_mob] is on [pushed_mob.buckled]!"))
				return
			if(user.used_intent.type == INTENT_GRAB)
				if(user.grab_state < GRAB_AGGRESSIVE)
					to_chat(user, span_warning("I need a better grip to do that!"))
					return
				if(user.grab_state >= GRAB_NECK)
					tableheadsmash(user, pushed_mob)
				else
					tablepush(user, pushed_mob)
			if(user.used_intent.type == INTENT_HELP)
				pushed_mob.visible_message(span_notice("[user] begins to place [pushed_mob] onto [src]..."), \
									span_danger("[user] begins to place [pushed_mob] onto [src]..."))
				if(do_after(user, 35, target = pushed_mob))
					tableplace(user, pushed_mob)
				else
					return
			user.stop_pulling()
		else if(user.pulling.pass_flags & PASSTABLE)
			user.Move_Pulled(src)
			if(user.pulling.loc == loc)
				user.visible_message(span_notice("[user] places [user.pulling] onto [src]."),
					span_notice("I place [user.pulling] onto [src]."))
				user.stop_pulling()
	return ..()

/obj/structure/flora/roguetree/stump/CanPass(atom/movable/mover, turf/target)
	if(istype(mover) && (mover.pass_flags & PASSTABLE))
		return TRUE
	if(isliving(mover))
		var/mob/living/M = mover
		if(M.movement_type & FLYING)
			return TRUE
	if(mover.throwing)
		return TRUE
	if(has_table_surface(get_turf(mover)))
		return TRUE
	return !density

/obj/structure/flora/roguetree/stump/CanAStarPass(ID, dir, caller)
	. = ..()
	if(ismovableatom(caller))
		var/atom/movable/mover = caller
		. ||= (mover.pass_flags & PASSTABLE)

/obj/structure/flora/roguetree/stump/proc/tableplace(mob/living/user, mob/living/pushed_mob)
	pushed_mob.forceMove(loc)
	pushed_mob.set_resting(TRUE, TRUE)
	pushed_mob.visible_message(span_notice("[user] places [pushed_mob] onto [src]."), \
								span_notice("[user] places [pushed_mob] onto [src]."))
	log_combat(user, pushed_mob, "places", null, "onto [src]")

/obj/structure/flora/roguetree/stump/proc/tablepush(mob/living/user, mob/living/pushed_mob)
	if(HAS_TRAIT(user, TRAIT_PACIFISM))
		to_chat(user, span_danger("Throwing [pushed_mob] onto [src] might hurt them!"))
		return
	var/added_passtable = FALSE
	if(!(pushed_mob.pass_flags & PASSTABLE))
		added_passtable = TRUE
		pushed_mob.pass_flags |= PASSTABLE
	pushed_mob.Move(src.loc)
	if(added_passtable)
		pushed_mob.pass_flags &= ~PASSTABLE
	if(pushed_mob.loc != loc)
		return
	pushed_mob.Knockdown(30)
	pushed_mob.apply_damage(10, BRUTE)
	pushed_mob.apply_damage(40, STAMINA)
	playsound(pushed_mob, "sound/effects/tableslam.ogg", 90, TRUE)
	pushed_mob.visible_message(span_danger("[user] slams [pushed_mob] onto \the [src]!"), \
								span_danger("[user] slams you onto \the [src]!"))
	log_combat(user, pushed_mob, "tabled", null, "onto [src]")

/obj/structure/flora/roguetree/stump/proc/tableheadsmash(mob/living/user, mob/living/pushed_mob)
	pushed_mob.Knockdown(30)
	pushed_mob.apply_damage(40, BRUTE, BODY_ZONE_HEAD)
	pushed_mob.apply_damage(60, STAMINA)
	take_damage(50)
	playsound(pushed_mob, "sound/effects/tableheadsmash.ogg", 90, TRUE)
	pushed_mob.visible_message(span_danger("[user] smashes [pushed_mob]'s head against \the [src]!"),
								span_danger("[user] smashes your head against \the [src]"))
	log_combat(user, pushed_mob, "head slammed", null, "against [src]")

/obj/structure/flora/roguetree/stump/log
	name = "ancient log"
	desc = "The rotten remains of a tree that suffered nature's cruelty ages ago."
	icon_state = "log1"
	opacity = 0
	max_integrity = 200
	blade_dulling = DULLING_CUT
	static_debris = list(/obj/item/grown/log/tree = 1)
	climb_offset = 14
	stump_type = FALSE

/obj/structure/flora/roguetree/stump/log/Initialize(mapload)
	. = ..()
	icon_state = "log[rand(1,2)]"

	AddComponent(/datum/component/hiding_spot, \
		"Someone is already hiding inside %LOCATION!", \
		"I hide inside %LOCATION!", \
		"I come out from inside %LOCATION!")

//newbushes

/obj/structure/flora/roguegrass
	name = "grass"
	desc = "Green, soft, and lively."
	icon = 'icons/roguetown/misc/foliage.dmi'
	icon_state = "grass1"
	attacked_sound = "plantcross"
	destroy_sound = "plantcross"
	max_integrity = 2
	blade_dulling = DULLING_CUT
	debris = list(/obj/item/natural/fibers = 1)
	plane = FLOOR_PLANE
	var/list/bush_stuck = list()	// handles mobility impairment in-tile

/obj/structure/flora/roguegrass/proc/release_bush_stuck(mob/living/L)	// Helps you get stuck in a feature for a bit. Usual slowdown is applied after you leave the tile, this is on the actual tile.
	if(!L)
		return

	bush_stuck -= L
	L.mobility_flags |= MOBILITY_MOVE

/obj/structure/flora/roguegrass/spark_act()
	fire_act()

/obj/structure/flora/roguegrass/Initialize(mapload)
	update_icon()
	AddComponent(/datum/component/roguegrass)
	. = ..()

/obj/structure/flora/roguegrass/update_icon()
	icon_state = "grass[rand(1, 6)]"

/obj/structure/flora/roguegrass/verdant
	icon = 'icons/obj/flora/ausflora.dmi'
	icon_state = "sparsegrass_1"

/obj/structure/flora/roguegrass/verdant/Initialize(mapload)
	. = ..()
	if(prob(60))
		icon_state = "sparsegrass_[rand(1, 3)]"
	else
		icon_state = "fullgrass_[rand(1, 3)]"

/obj/structure/flora/roguegrass/reedbush
	brushes_riders = TRUE
	name = "reed bush"
	icon = 'icons/obj/flora/ausflora.dmi'
	icon_state = "reedbush_1"
	max_integrity = 1
	plane = GAME_PLANE_UPPER // the default for flora so it conceals things as intended

/obj/structure/flora/roguegrass/reedbush/Initialize(mapload)
	. = ..()
	icon_state = "reedbush_[rand(1, 4)]"

/obj/structure/flora/roguegrass/water
	name = "grass"
	desc = "This grass is sodden and muddy."
	icon_state = "swampgrass"
	max_integrity = 5

/obj/structure/flora/roguegrass/water/reeds
	brushes_riders = TRUE
	name = "reeds"
	desc = "This plant thrives in water, and shelters dangers."
	icon_state = "reeds"
	opacity = 1
	max_integrity = 10
	layer = 4.1
	blade_dulling = DULLING_CUT
	plane = GAME_PLANE_UPPER // the default for flora so it conceals things as intended

/obj/structure/flora/roguegrass/water/update_icon()
	dir = pick(GLOB.cardinals)

/obj/structure/flora/roguegrass/water/reeds/update_icon()
	dir = pick(GLOB.alldirs)

/obj/structure/flora/roguegrass
	/// Tall foliage still brushes against passengers above ground level.
	var/brushes_riders = FALSE

/datum/component/roguegrass/Initialize()
	RegisterSignal(parent, list(COMSIG_MOVABLE_CROSSED), PROC_REF(Crossed))

/datum/component/roguegrass/proc/Crossed(datum/source, atom/movable/AM)
	var/obj/structure/flora/roguegrass/A = parent

	if(isliving(AM))
		var/mob/living/L = AM
		if(!A.brushes_riders && L.get_mountable_mount())
			return
		if(L.m_intent == MOVE_INTENT_SNEAK)
			return
		else
			if(!L.treads_lightly())
				playsound(A.loc, "plantcross", 100, FALSE, -1)
				var/oldx = A.pixel_x
				animate(A, pixel_x = oldx+1, time = 0.5)
				animate(pixel_x = oldx-1, time = 0.5)
				animate(pixel_x = oldx, time = 0.5)
				L.consider_ambush()
	return


/obj/structure/flora/roguegrass/bush
	brushes_riders = TRUE
	name = "bush"
	desc = "A bush. It's crawling with spiders, but maybe there's something useful inside..."
	icon_state = "bush2"
	layer = ABOVE_ALL_MOB_LAYER
	var/res_replenish
	blade_dulling = DULLING_CUT
	max_integrity = 100
	destroy_sound = "plantcross"
	climbable = FALSE
	dir = SOUTH
	debris = list(/obj/item/natural/fibers = 1, /obj/item/grown/log/tree/stick = 1, /obj/item/natural/thorn = 2)
	plane = GAME_PLANE_UPPER // the default for flora so it conceals things as intended
	var/list/looty = list()
	var/bushtype

/obj/structure/flora/roguegrass/bush/Initialize(mapload)
	AddComponent(/datum/component/hiding_spot, \
		"Someone is already hiding inside %LOCATION!", \
		"I hide inside %LOCATION!", \
		"I come out from inside %LOCATION!")
	if(isnull(bushtype))
		var/area/rogue/bush_area = get_area(src)
		if(!istype(bush_area) || !bush_area.town_area)
			if(prob(88))
				bushtype = pickweight(list(/obj/item/reagent_containers/food/snacks/grown/berries/rogue=5,
						/obj/item/reagent_containers/food/snacks/grown/berries/rogue/poison=3,
						/obj/item/reagent_containers/food/snacks/grown/rogue/pipeweed=1,
						/obj/item/reagent_containers/food/snacks/grown/bakersroot=1))
		else
			desc += "Sadly, years of harvest inside this town have left it fruitless."
	loot_replenish()
	pixel_x += rand(-3,3)
	return ..()

/obj/structure/flora/roguegrass/bush/proc/loot_replenish()
	if(bushtype)
		looty += bushtype
	if(prob(66))
		looty += /obj/item/natural/thorn
	looty += /obj/item/natural/fibers


/obj/structure/flora/roguegrass/bush/Crossed(atom/movable/AM)
	..()

	if(!isliving(AM))
		return

	var/mob/living/L = AM

	if(L.mobility_flags & MOBILITY_STAND)
		var/stuck_time = max(1, 18 - round(L.STASTR * 0.6))

		bush_stuck[L] = TRUE
		L.mobility_flags &= ~MOBILITY_MOVE

		addtimer(CALLBACK(src, PROC_REF(release_bush_stuck), L), stuck_time)

		if(L.m_intent == MOVE_INTENT_RUN || (L.buckled)) // running or riding brings injury since they sidestep the slowdown
			if(!ishuman(L))
				to_chat(L, span_warning("I'm cut on a thorn!"))
				L.apply_damage(5, BRUTE)
			else
				var/mob/living/carbon/human/H = L
				if(prob(25))
					if(!HAS_TRAIT(src, TRAIT_PIERCEIMMUNE))
						var/obj/item/bodypart/BP = pick(H.bodyparts)
						var/obj/item/natural/thorn/TH = new(src.loc)
						BP.add_embedded_object(TH, silent = TRUE)
						BP.receive_damage(10)
						to_chat(H, span_danger("\A [TH] impales my [BP.name]!"))
				else
					var/obj/item/bodypart/BP = pick(H.bodyparts)
					to_chat(H, span_warning("A thorn [pick("slices","cuts","nicks")] my [BP.name]."))
					BP.receive_damage(10)


/obj/structure/flora/roguegrass/bush/CanAStarPass(ID, travel_dir, caller)
	if(ismovableatom(caller))
		var/atom/movable/mover = caller
		if(mover.pass_flags & PASSGRILLE)
			return TRUE
	if(travel_dir == dir)
		return FALSE // just don't even try, not even if you can climb it
	return ..()

/obj/structure/flora/roguegrass/bush/CanPass(atom/movable/mover, turf/target)
	..()
	if(istype(mover) && (mover.pass_flags & PASSGRILLE))
		return 1
	if(isliving(mover) && bush_stuck[mover])
		if(get_turf(mover) == loc && target != loc)
			return FALSE
	return 1

/obj/structure/flora/roguegrass/bush/attack_hand(mob/user)
	. = ..()
	if(.)
		return
	if(isliving(user))
		var/mob/living/L = user
		user.changeNext_move(CLICK_CD_INTENTCAP)
		playsound(src.loc, "plantcross", 50, FALSE, -1)
		if(do_after(L, SEARCHTIME, target = src))
			if(!looty.len && (world.time > res_replenish))
				loot_replenish()
			if(prob(50) && looty.len)
				if(looty.len == 1)
					res_replenish = world.time + 8 MINUTES
				var/obj/item/B = pick_n_take(looty)
				if(B)
					B = new B(user.loc)
					user.put_in_hands(B)
					user.visible_message(span_notice("[user] finds [B] in [src]."))
					if(looty.len)
						attack_hand(user)
					return
			user.visible_message(span_warning("[user] searches through [src]."))
			if(looty.len)
				attack_hand(user)
			if(!looty.len)
				to_chat(user, span_warning("Picked clean... I should try later."))

/obj/structure/flora/roguegrass/bush/update_icon()
	icon_state = "bush[rand(2, 4)]"



/obj/structure/flora/roguegrass/bush/westleach
	name = "westleach bush"
	desc = "Large, red leaves peek out of it with an alluring aroma."
	icon_state = "bush1"

/obj/structure/flora/roguegrass/bush/westleach/update_icon()
	return

/obj/structure/flora/roguegrass/bush/westleach/loot_replenish()
	. = ..()
	if(prob(50))
		looty += /obj/item/reagent_containers/food/snacks/grown/rogue/pipeweed

/obj/structure/flora/roguegrass/bush/westleach/Initialize(mapload)
	bushtype = /obj/item/reagent_containers/food/snacks/grown/rogue/pipeweed
	return ..()

/obj/structure/flora/roguegrass/bush/wall
	name = "great bush"
	desc = "A bush. This one's roots are thick enough to block the way."
	opacity = TRUE
	density = TRUE
	climbable = FALSE
	icon_state = "bushwall1"
	max_integrity = 150
	debris = list(/obj/item/grown/log/tree/small = 1, /obj/item/natural/fibers = 1, /obj/item/grown/log/tree/stick = 1, /obj/item/natural/thorn = 1)
	attacked_sound = 'sound/misc/woodhit.ogg'

/obj/structure/flora/roguegrass/bush/wall/Initialize(mapload)
	. = ..()
	icon_state = "bushwall[pick(1,2)]"

/obj/structure/flora/roguegrass/bush/wall/update_icon()
	return

/obj/structure/flora/roguegrass/bush/wall/tall
	icon = 'icons/roguetown/misc/foliagetall.dmi'
	icon_state = "tallbush1"
	opacity = 1
	pixel_x = -16
	debris = null
	static_debris = null

/obj/structure/flora/roguegrass/bush/wall/tall/Initialize(mapload)
	. = ..()
	icon_state = "tallbush[pick(1,2)]"


/obj/structure/flora/roguegrass/bush/winter
	icon_state = "bush1winter"
/obj/structure/flora/roguegrass/bush/winter/Initialize(mapload)
	. = ..()
	icon_state = "bush[pick(1,2,3,4)]winter"
/obj/structure/flora/roguegrass/bush/winter/wall
	icon_state = "bush5winter"
/obj/structure/flora/roguegrass/bush/wall/winter/Initialize(mapload)
	. = ..()
	icon_state = "bush[pick(5,6)]winter"

/obj/structure/flora/rogueshroom
	name = "mushroom"
	desc = "Mushrooms are the only happy beings in this land."
	icon = 'icons/roguetown/misc/foliagetall.dmi'
	icon_state = "mush1"
	opacity = 0
	density = 0
	max_integrity = 120
	blade_dulling = DULLING_CUT
	pixel_x = -16
	layer = 4.81
	attacked_sound = 'sound/misc/woodhit.ogg'
	destroy_sound = 'sound/misc/treefall.ogg'
	static_debris = list( /obj/item/grown/log/tree/small = 1)
	layer = ABOVE_ALL_MOB_LAYER
	plane = GAME_PLANE_UPPER
	dir = SOUTH
	var/random_mush_zone = TRUE

/obj/structure/flora/rogueshroom/attack_right(mob/user)
	handle_special_items_retrieval(user, src)

/obj/structure/flora/rogueshroom/Initialize(mapload)
	. = ..()
	if(random_mush_zone)
		icon_state = "mush[rand(1,5)]"
	if(icon_state == "mush5")
		static_debris = list(/obj/item/natural/thorn=1, /obj/item/grown/log/tree/small = 1)
	pixel_x += rand(8,-8)
	var/static/list/loc_connections = list(COMSIG_ATOM_EXIT = PROC_REF(on_exit))
	AddElement(/datum/element/connect_loc, loc_connections)

/obj/structure/flora/rogueshroom/CanPass(atom/movable/mover, turf/target)
	if(istype(mover) && (mover.pass_flags & PASSGRILLE))
		return 1
	if(get_dir(loc, target) == dir)
		return 0
	return 1

/obj/structure/flora/rogueshroom/CanAStarPass(ID, travel_dir, caller)
	if(ismovableatom(caller))
		var/atom/movable/mover = caller
		if(mover.pass_flags & PASSGRILLE)
			return TRUE
	if(travel_dir == dir)
		return FALSE // just don't even try, not even if you can climb it
	return ..()

/obj/structure/flora/rogueshroom/proc/on_exit(datum/source, atom/movable/leaving, atom/new_location)
	SIGNAL_HANDLER
	if(get_dir(leaving.loc, new_location) == dir)
		leaving.Bump(src)
		return COMPONENT_ATOM_BLOCK_EXIT

/obj/structure/flora/rogueshroom/fire_act(added, maxstacks)
	if(added <= 5)
		return
	return ..()

/obj/structure/flora/rogueshroom/obj_destruction(damage_flag)
	new /obj/structure/flora/shroomstump(loc, initial(icon_state), icon)
	. = ..()

/obj/structure/flora/shroomstump
	name = "shroom stump"
	desc = "It was a very happy shroom. Not anymore."
	icon_state = "mush1stump"
	opacity = 0
	max_integrity = 100
	climbable = TRUE
	climb_time = 0
	density = TRUE
	icon = 'icons/roguetown/misc/foliagetall.dmi'
	plane = GAME_PLANE
	layer = TABLE_LAYER
	blade_dulling = DULLING_CUT
	static_debris = null
	debris = null
	alpha = 255
	pixel_x = -16
	climb_offset = 14
	attacked_sound = 'sound/misc/woodhit.ogg'
	destroy_sound = 'sound/misc/treefall.ogg'

/obj/structure/flora/shroomstump/Initialize(mapload)
	. = ..()
	icon_state = "t[rand(1,4)]stump"

/obj/structure/flora/shroomstump/obj_destruction(damage_flag)
	if(prob(50))
		new /obj/item/grown/log/tree/small(get_turf(src))
	else
		new /obj/item/grown/log/tree/stick(get_turf(src))
		new /obj/item/grown/log/tree/stick(get_turf(src))
	return ..()

/obj/structure/roguerock
	name = "rock"
	desc = "A rock protuding from the ground."
	icon_state = "rock1"
	icon = 'icons/roguetown/misc/foliage.dmi'
	opacity = 0
	max_integrity = 50
	climbable = TRUE
	climb_time = 30
	density = TRUE
	layer = TABLE_LAYER
	blade_dulling = DULLING_BASH
	static_debris = null
	debris = null
	alpha = 255
	climb_offset = 14
	destroy_sound = 'sound/foley/smash_rock.ogg'
	attacked_sound = 'sound/foley/hit_rock.ogg'
	static_debris = list(/obj/item/natural/stone = 1)

/obj/structure/roguerock/Initialize(mapload)
	. = ..()
	icon_state = "rock[rand(1,4)]"

//Thorn bush

/obj/structure/flora/roguegrass/thorn_bush
	brushes_riders = TRUE
	name = "thorn bush"
	desc = "A thorny bush. Watch your step!"
	icon_state = "thornbush"
	layer = ABOVE_ALL_MOB_LAYER
	blade_dulling = DULLING_CUT
	max_integrity = 35
	climbable = FALSE
	dir = SOUTH
	debris = list(/obj/item/natural/thorn = 3, /obj/item/grown/log/tree/stick = 1)

/obj/structure/flora/roguegrass/thorn_bush/update_icon()
	icon_state = "thornbush"

/obj/structure/flora/roguegrass/thorn_bush/Crossed(atom/movable/AM)
	..()
	if(!isliving(AM))
		return

	var/mob/living/L = AM

	// Small critters can zoom past.
	if(L.mob_size <= MOB_SIZE_SMALL)
		return

	// Dense thorn bushes briefly tangle anything large enough to trigger them.
	L.Immobilize(max(0, 36 - L.STASTR * 2))

	// Non-carbon mobs just take basic thorn damage. Another size check since the previous doesnt catch damage for some reason.
	if(!iscarbon(L))
		to_chat(L, span_warning("I'm cut on a thorn!"))
		L.apply_damage(5, BRUTE)
		return

	var/mob/living/carbon/human/H = L

	// Dendor curse causes a guaranteed thorn embedding.
	if(HAS_TRAIT(H, TRAIT_CURSE_DENDOR))
		var/obj/item/bodypart/BP = pick(H.bodyparts)
		var/obj/item/natural/thorn/TH = new(src.loc)
		BP.add_embedded_object(TH, silent = TRUE)
		BP.receive_damage(10)
		to_chat(H, span_danger("\A [TH] impales my [BP.name]!"))
		return

	// Kneestinger immunity prevents the thorn effects unless cursed.
	if(HAS_TRAIT(H, TRAIT_KNEESTINGER_IMMUNITY))
		return
	
	// Riding movestop and extra damage since it sidesteps stun. Galloping through thorn bushes shouldnt be the play. Riding skill gives a chance to escape this fate
	if(H.buckled)
		var/obj/item/bodypart/BP = pick(H.bodyparts)
		to_chat(H, span_warning("My [BP.name] snags on a thorn."))
		BP.receive_damage(10)
		var/riding_level = H.get_skill_level(/datum/skill/misc/riding)
		if(HAS_TRAIT(H, TRAIT_STEPPE_RIDER))
			riding_level += 3
		if(prob(100 - (riding_level * 5)))
			to_chat(H, span_danger("My mount goes mad with pain!"))
			H.unbuckle_mob()
			H.Paralyze(10)

	// Chance to embed a thorn, reduced by LUCK.
	if(prob(25 - H.STALUC))
		if(HAS_TRAIT(H, TRAIT_PIERCEIMMUNE))
			return

		var/obj/item/bodypart/BP = pick(H.bodyparts)
		var/obj/item/natural/thorn/TH = new(src.loc)
		BP.add_embedded_object(TH, silent = TRUE)
		BP.receive_damage(10)
		to_chat(H, span_danger("\A [TH] impales my [BP.name]!"))
		return

	// Otherwise, just take a normal cut.
	var/obj/item/bodypart/BP = pick(H.bodyparts)
	to_chat(H, span_warning("A thorn [pick("slices", "cuts", "nicks")] my [BP.name]."))
	BP.receive_damage(10)


// fyrituis bush -- STONEKEEP PORT
/obj/structure/flora/roguegrass/pyroclasticflowers
	name = "odd group of flowers"
	desc = "A cluster of dangerously combustible flowers."
	icon_state = "pyroflower1"
	layer = ABOVE_ALL_MOB_LAYER
	max_integrity = 1
	climbable = FALSE
	dir = SOUTH
	debris = list(/obj/item/natural/fibers = 1)
	max_integrity = 9999 // From base 1. So antag don't get to destroy it easily :).
	var/list/looty = list()
	var/bushtype
	var/res_replenish

/obj/structure/flora/roguegrass/pyroclasticflowers/update_icon()
	icon_state = "pyroflower[rand(1,3)]"

/obj/structure/flora/roguegrass/pyroclasticflowers/Initialize(mapload)
	. = ..()
	if(prob(88))
		bushtype = pickweight(list(/obj/item/reagent_containers/food/snacks/grown/rogue/fyritius = 1))
	loot_replenish2()
	pixel_x += rand(-3,3)

/obj/structure/flora/roguegrass/pyroclasticflowers/proc/loot_replenish2()
	if(bushtype)
		looty += bushtype
	if(prob(66))
		looty += /obj/item/reagent_containers/food/snacks/grown/rogue/fyritius

// pyroflower cluster looting
/obj/structure/flora/roguegrass/pyroclasticflowers/attack_hand(mob/user)
	if(isliving(user))
		var/mob/living/L = user
		user.changeNext_move(CLICK_CD_INTENTCAP)
		playsound(src.loc, "plantcross", 80, FALSE, -1)
		if(do_after(L, SEARCHTIME, target = src))
			if(!looty.len && (world.time > res_replenish))
				loot_replenish2()
			if(prob(50) && looty.len)
				if(looty.len == 1)
					res_replenish = world.time + 8 MINUTES
				var/obj/item/B = pick_n_take(looty)
				if(B)
					B = new B(user.loc)
					user.put_in_hands(B)
					user.visible_message("<span class='notice'>[user] finds [B] in [src].</span>")
					if(looty.len)
						attack_hand(user)
					return
			user.visible_message("<span class='warning'>[user] searches through [src].</span>")
			if(looty.len)
				attack_hand(user)
			if(!looty.len)
				to_chat(user, "<span class='warning'>Picked clean... I should try later.</span>")

// swarmpweed bush -- STONEKEEP PORT
/obj/structure/flora/roguegrass/swampweed
	name = "bunch of swampweed"
	desc = "a green root good for smoking."
	icon_state = "swampweed1"
	layer = ABOVE_ALL_MOB_LAYER
	max_integrity = 1
	climbable = FALSE
	dir = SOUTH
	debris = list(/obj/item/natural/fibers = 1)
	var/list/looty = list()
	var/bushtype
	var/res_replenish

/obj/structure/flora/roguegrass/swampweed/Initialize(mapload)
	. = ..()
	icon_state = "swampweed[rand(1,3)]"
	if(prob(88))
		bushtype = pickweight(list(/obj/item/reagent_containers/food/snacks/grown/rogue/swampweed = 1))
	loot_replenish3()
	pixel_x += rand(-3,3)

/obj/structure/flora/roguegrass/swampweed/proc/loot_replenish3()
	if(bushtype)
		looty += bushtype
	if(prob(66))
		looty += /obj/item/reagent_containers/food/snacks/grown/rogue/swampweed

/obj/structure/flora/roguegrass/swampweed/attack_hand(mob/user)
	if(isliving(user))
		var/mob/living/L = user
		user.changeNext_move(CLICK_CD_INTENTCAP)
		playsound(src.loc, "plantcross", 80, FALSE, -1)
		if(do_after(L, SEARCHTIME, target = src))
			if(!looty.len && (world.time > res_replenish))
				loot_replenish3()
			if(prob(50) && looty.len)
				if(looty.len == 1)
					res_replenish = world.time + 8 MINUTES
				var/obj/item/B = pick_n_take(looty)
				if(B)
					B = new B(user.loc)
					user.put_in_hands(B)
					if(HAS_TRAIT(user, TRAIT_WOODWALKER))
						var/obj/item/C = new B.type(user.loc)
						user.put_in_hands(C)
					user.visible_message("<span class='notice'>[user] finds [HAS_TRAIT(user, TRAIT_WOODWALKER) ? "two of " : ""][B] in [src].</span>")
					if(looty.len)
						attack_hand(user)
					return
			user.visible_message("<span class='warning'>[user] searches through [src].</span>")
			if(looty.len)
				attack_hand(user)
			if(!looty.len)
				to_chat(user, "<span class='warning'>Picked clean... I should try later.</span>")

/obj/structure/flora/roguegrass/pumpkin
	name = "bunch of wild pumpkins"
	desc = "Wild pumpkins overgrown with vines."
	icon_state = "pumpkin1"
	max_integrity = 1
	climbable = FALSE
	dir = SOUTH
	debris = list(/obj/item/natural/fibers = 2)
	var/list/looty = list(/obj/item/natural/shellplant/pumpkin, /obj/item/natural/fibers)

/obj/structure/flora/roguegrass/pumpkin/Initialize(mapload)
	. = ..()
	icon_state = "pumpkin[rand(1,2)]"
	if(prob(78))
		looty += /obj/item/natural/shellplant/pumpkin
	if(prob(32))
		looty += /obj/item/natural/shellplant/pumpkin
	if(prob(24))
		looty += /obj/item/natural/fibers
	if(prob(7))
		looty += /obj/item/natural/shellplant/pumpkin
	pixel_x += rand(-3,3)
	pixel_y += rand(0,6)

/obj/structure/flora/roguegrass/pumpkin/attack_hand(mob/user)
	if(isliving(user))
		var/mob/living/L = user
		user.changeNext_move(CLICK_CD_INTENTCAP)
		playsound(src.loc, "plantcross", 80, FALSE, -1)
		if(do_after(L, SEARCHTIME, target = src))
			if(looty.len && prob(75))
				var/obj/item/B = pick_n_take(looty)
				if(B)
					B = new B(user.loc)
					user.put_in_hands(B)
					user.visible_message("<span class='notice'>[user] finds [B] in [src].</span>")
					if(!looty.len)
						to_chat(user, "<span class='warning'>There is nothing else to find.</span>")
						qdel(src)
						return
					attack_hand(user)
					return
			user.visible_message("<span class='warning'>[user] searches through [src].</span>")
			if(looty.len)
				attack_hand(user)

// cute underdark mushrooms from dreamkeep

/obj/structure/flora/rogueshroom/unhappy
	name = "corpse fungus"
	icon_state = "scarymush"
	icon = 'icons/roguetown/misc/foliagemushroom48x64.dmi'
	desc = "This mushroom looks alive and thinking, giving you mush to think about."
	random_mush_zone = FALSE
	max_integrity = 240
	pixel_x = -8
	var/mush_light_range = 3
	var/mush_light_power = 3
	var/mush_light_color = "#850707"
	var/int_req = 14
	var/trait_required = TRAIT_WOODSMAN
	var/special_examine = "Upon closer inspection, the pulsing rhythm of its cap matches a humen heartbeat. You recall these grow atop corpses, mimicing the cadence of that specific person."
	var/list/abyssal_screams = list(
		'modular_azurepeak/sound/mobs/abyssal/abyssal_attack.ogg',
		'modular_azurepeak/sound/mobs/abyssal/abyssal_attack2.ogg',
		'modular_azurepeak/sound/mobs/abyssal/abyssal_aggro.ogg',
		'modular_azurepeak/sound/mobs/abyssal/abyssal_pain.ogg',
		'modular_azurepeak/sound/mobs/abyssal/abyssal_teleport.ogg',
		'modular_azurepeak/sound/mobs/abyssal/murderbeast.ogg'
	)
	static_debris = list(/obj/item/reagent_containers/food/snacks/rogue/meat_rotten = 1)
	var/rare_mush_bonus_drop = /obj/item/reagent_containers/powder/ozium
	var/mush_animate = TRUE
	var/mush_scream = TRUE

/obj/structure/flora/rogueshroom/unhappy/Initialize(mapload)
	. = ..()
	if(mush_animate)
		animate(src, icon_state = "[icon_state]animated", delay = rand(1, 100), loop = -1, time = 10)

/obj/structure/flora/rogueshroom/unhappy/take_damage(damage_amount, damage_type, damage_flag, sound_effect, attack_dir)
	. = ..()
	if(damage_amount > 0 && mush_scream)
		playsound(src, pick(abyssal_screams), 50, FALSE)

/obj/structure/flora/rogueshroom/unhappy/obj_destruction(damage_flag)
	playsound(src, pick(abyssal_screams), 60, FALSE)
	if(prob(7) && rare_mush_bonus_drop)
		new rare_mush_bonus_drop(loc)
	. = ..()

/obj/structure/flora/rogueshroom/unhappy/examine(mob/user)
	. = ..()

	var/can_special = FALSE
	if(user?.client?.holder || istype(user, /mob/dead/observer/admin))
		can_special = TRUE

	else if(HAS_TRAIT(user, TRAIT_WOODSMAN))
		can_special = TRUE
	else if(istype(user, /mob/living))
		if(int_req && hasvar(user, "STAINT") && user:STAINT >= int_req)
			can_special = TRUE

	if(can_special)
		. += span_infection("\n[special_examine]")

/obj/structure/flora/rogueshroom/unhappy/white
	name = "marrow-cap"
	icon_state = "scarymush1"
	desc = "You swear these mushrooms weren't so vile, it's as if Baotha herself lifted the veil."
	mush_light_range = 4
	mush_light_power = 2
	mush_light_color = "#e2e2e2"
	int_req = 0
	special_examine = "You recall the gathering of wildsmasters recently. It hasn't been long, but these mushrooms were always believed to be happy and colorful. The spores of this one are rumoured to be the cause, it's like... they collectively made a decision to stop fooling humenkind."
	static_debris = list(/obj/item/natural/fibers = 1, /obj/item/grown/log/tree/small = 1)
	rare_mush_bonus_drop = /mob/living/simple_animal/hostile/rogue/mirespider_lurker/mushroom
	mush_animate = FALSE

/obj/structure/flora/rogueshroom/unhappy/fat
	name = "canker stool"
	icon_state = "scarymush2"
	desc = "A pale mushroom with weeping sores. You feel strangely watched."
	mush_light_range = 0
	mush_light_power = 0
	mush_light_color = null
	int_req = 20
	max_integrity = 480
	special_examine = "To the world of academics, it appears as if this mushroom has many eyes, one in each sore. Yet, upon dissection, it is as if the eyes have melted away."
	static_debris = list(/obj/item/grown/log/tree = 1)
	rare_mush_bonus_drop = /obj/item/rogueore/iron
	mush_animate = TRUE

/obj/structure/flora/rogueshroom/unhappy/angel
	name = "grieving angel"
	icon_state = "angelmush"
	desc = "Each of these mushrooms is believed to have sprouted out of angel tears in the long past."
	mush_light_range = 3
	mush_light_power = 3
	mush_light_color = "#e2e2e2"
	int_req = 10
	special_examine = "This mushroom has an identical appearance to a highly murderous mushroom, called the weeping angel, but luckily that one isn't native to these lands."
	static_debris = null
	mush_animate = FALSE

/obj/structure/flora/rogueshroom/unhappy/random
	mush_light_power = 0 // don't try to make a light for us, we will just be deleted

/obj/structure/flora/rogueshroom/unhappy/random/Initialize(mapload)
	. = ..()
	var/list/mushroom_types = list(
		/obj/structure/flora/rogueshroom/unhappy       = 249,
		/obj/structure/flora/rogueshroom/unhappy/white = 249,
		/obj/structure/flora/rogueshroom/unhappy/fat   = 249,
		/obj/structure/flora/rogueshroom/unhappy/angel = 249,
		/obj/structure/flora/rogueshroom/unhappy/metal = 1,
	)
	var/mushroom_type = pickweight(mushroom_types)
	new mushroom_type(loc)
	return INITIALIZE_HINT_QDEL

/obj/structure/flora/rogueshroom/unhappy/Initialize(mapload)
	. = ..()
	if(mush_light_power > 0)
		set_light(mush_light_range, mush_light_range, mush_light_power, l_color = mush_light_color)

/obj/structure/flora/rogueshroom/happy
	name = "underdark mushroom"
	icon_state = "happymush1"
	icon = 'icons/roguetown/misc/foliagetall.dmi'
	desc = "Mushrooms might be the happiest beings in this god forsaken place."

/obj/structure/flora/rogueshroom/happy/mushroom2
	icon_state = "happymush2"

/obj/structure/flora/rogueshroom/happy/mushroom3
	icon_state = "happymush3"

/obj/structure/flora/rogueshroom/happy/mushroom4
	icon_state = "happymush4"

/obj/structure/flora/rogueshroom/happy/mushroom5
	icon_state = "happymush5"

/obj/structure/flora/rogueshroom/happy/random

/obj/structure/flora/rogueshroom/happy/random/Initialize(mapload)
	. = ..()
	icon_state = "happymush[rand(1,5)]"

/obj/structure/flora/rogueshroom/happy/Initialize(mapload)
	. = ..()
	set_light(3, 3, 3, l_color ="#5D3FD3")

/obj/structure/flora/rogueshroom/unhappy/metal
	name = "metallic mushroom"
	icon_state = "metal"
	icon = 'icons/roguetown/misc/foliagemushroom60x64.dmi'
	desc = "An incomprehensible metal mushroom. It has a strange sheen. It seems nigh indestructible, but stubbornness can fell anything."
	max_integrity = 3250
	pixel_x = -14
	blade_dulling = DULLING_PICK
	special_examine = "Huh, strange."
	mush_light_range = 0
	mush_light_power = 0
	mush_light_color = null
	int_req = 20
	mush_animate = FALSE
	static_debris = list(/obj/item/rogueore/iron = 8)
	mush_scream = FALSE

/obj/structure/flora/mushroomcluster
	name = "mushroom cluster"
	desc = "A large cluster of mushrooms with a strange glow."
	icon = 'icons/roguetown/misc/foliage.dmi'
	icon_state = "mushroomcluster"
	density = TRUE
	max_integrity = 60

/obj/structure/flora/mushroomcluster/unhappy
	desc = "A cluster of mushrooms native to the underdark."
	icon_state = "mushroomclusterunhappy"

/obj/structure/flora/mushroomcluster/Initialize(mapload)
	. = ..()
	set_light(1.5, 1.5, 1.5, l_color ="#5D3FD3")

/obj/structure/flora/tinymushrooms
	name = "small mushroom cluster"
	desc = "A cluster of tiny mushrooms that are growing in a suspicious circle shape."
	icon = 'icons/roguetown/misc/foliage.dmi'
	icon_state = "tinymushrooms"
	max_integrity = 30

/obj/structure/flora/tinymushrooms/unhappy
	icon_state = "tinymushrooms"
	desc = "A cluster of tiny mushrooms native to the underdark."
	icon_state = "tinymushroomsunhappy"

/obj/structure/flora/roguetree/pine
	name = "pine tree"
	icon_state = "pine1"
	desc = ""
	icon = 'icons/obj/flora/pines.dmi'
	pixel_w = -24
	density = 0
	static_debris = list(/obj/item/grown/log/tree = 2)
	stump_type = null

/obj/structure/flora/roguetree/pine/Initialize(mapload)
	. = ..()
	icon_state = "pine[rand(1, 4)]"

/obj/structure/flora/roguetree/pine/burn()
	new /obj/structure/flora/roguetree/pine/dead(get_turf(src))
	qdel(src)

/obj/structure/flora/roguetree/pine/dead
	name = "burnt pine tree"
	icon_state = "dead1"
	max_integrity = 50
	static_debris = list(/obj/item/rogueore/coal/charcoal = 1)
	resistance_flags = FIRE_PROOF
	stump_type = /obj/structure/flora/roguetree/stump/pine

/obj/structure/flora/roguetree/pine/dead/Initialize(mapload)
	. = ..()
	icon_state = "dead[rand(1, 3)]"

/obj/structure/flora/roguetree/pine/dead/reinvigorate_tree(mob/user)
	var/turf/tree_turf = get_turf(src)
	new /obj/structure/flora/roguetree/pine(tree_turf)
	qdel(src)
	if(isliving(user) && user.mind)
		user.mind.add_sleep_experience(/datum/skill/magic/druidic, 20)
	return TRUE

//A smattering of jungle-themed assets. The default artstyle of SS13 is far too bright so they all have a color to darken them down to more of a roguetown pallette
//trees

#define COLOR_JUNGLE			"#9bb6ae"

/obj/structure/flora/roguetree/jungle//version with mechanics this time
	name = "jungle tree"
	color = COLOR_JUNGLE
	// desc = "Scant, precious shade."
	stump_type = /obj/structure/flora/roguetree/stump/palm
	icon = 'icons/obj/flora/jungletrees.dmi'
	icon_state = "tree"
	pixel_x = -48
	pixel_y = -20
	max_integrity = 300
	debris = list(/obj/item/grown/log/tree/stick = 2)
	static_debris = list(/obj/item/grown/log/tree = 3)

/obj/structure/flora/roguetree/jungle/Initialize(mapload)
	. = ..()
	icon_state = "tree[rand(1, 6)]"

/obj/structure/flora/roguetree/jungle/small
	pixel_y = 0
	pixel_x = -32
	icon = 'icons/obj/flora/jungletreesmall.dmi'
	max_integrity = 200
	debris = list(/obj/item/grown/log/tree/stick = 2)
	static_debris = list(/obj/item/grown/log/tree = 2)

/obj/structure/flora/roguetree/jungle/small/Initialize(mapload)
	. = ..()
	icon_state = "tree[rand(1, 6)]"

//bushes

/obj/structure/flora/roguegrass/bush/jungle
	name = "jungle bush"
	desc = ""
	color = COLOR_JUNGLE
	icon = 'icons/obj/flora/jungleflora.dmi'
	icon_state = "bushb"

/obj/structure/flora/roguegrass/bush/jungle/Initialize(mapload)
	. = ..()
	if(prob(30))
		icon_state = "busha[rand(1, 3)]"
	else if(prob(50))
		icon_state = "bushb[rand(1, 3)]"
	else
		icon_state = "bushc[rand(1, 3)]"

/obj/structure/flora/roguegrass/herb/random
	name = "random herb"
	desc = "Haha, im in danger."

/obj/structure/flora/roguegrass/bush/jungle/large
	color = COLOR_JUNGLE
	icon = 'icons/obj/flora/largejungleflora.dmi'
	icon_state = "bush"
	pixel_x = -16
	pixel_y = -12
	layer = ABOVE_ALL_MOB_LAYER
	opacity = TRUE
	attacked_sound = 'sound/misc/woodhit.ogg'
	max_integrity = 100
	debris = list(/obj/item/natural/fibers = 2, /obj/item/grown/log/tree/stick = 1, /obj/item/grown/log/tree/small = 1)
	static_debris = list(/obj/item/grown/log/tree/small = 1)

/obj/structure/flora/roguegrass/bush/jungle/large/Initialize(mapload)
	. = ..()
	icon_state = "bush[pick(1,2,3)]"

//Jungle grass

/obj/structure/flora/roguegrass/jungle
	name = "jungle grass"
	desc = ""
	color = COLOR_JUNGLE
	icon = 'icons/obj/flora/jungleflora.dmi'
	icon_state = "grassa"

/obj/structure/flora/roguegrass/jungle/Initialize(mapload)
	. = ..()
	icon_state = "grassa[rand(1, 5)]"

/obj/structure/flora/roguegrass/jungle/sparse
	icon = 'icons/obj/flora/jungleflora.dmi'
	icon_state = "grassb"

/obj/structure/flora/roguegrass/jungle/sparse/Initialize(mapload)
	. = ..()
	icon_state = "grassb[rand(1, 5)]"
