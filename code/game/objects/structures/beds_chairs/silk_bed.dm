/// Silk bedding needs solid ground or a real tree platform; leaves alone cannot anchor it.
/turf/proc/can_support_silk_bed()
	if(!isopenturf(src) || density)
		return FALSE
	if(isfloorturf(src))
		return TRUE
	if(!istype(src, /turf/open/transparent/openspace))
		return FALSE
	for(var/obj/structure/flora/support in src)
		if(QDELETED(support) || !(support.obj_flags & BLOCK_Z_OUT_DOWN))
			continue
		if(istype(support, /obj/structure/flora/newbranch) || istype(support, /obj/structure/flora/newbranchalt) || istype(support, /obj/structure/flora/newtree) || istype(support, /obj/structure/flora/newtreealt))
			return TRUE
	return FALSE

/obj/structure/bed/rogue/silk
	name = "silk bed"
	desc = "Soft silk bedding woven over the ground or around a supporting branch."
	icon = 'icons/roguetown/misc/silk_bed.dmi'
	icon_state = "basic"
	sleepy = 2
	max_integrity = 60
	opacity = FALSE
	debris = list(/obj/item/natural/silk = 1)
	metalizer_result = null
	attacked_sound = 'sound/foley/cloth_rip.ogg'
	break_sound = 'sound/foley/cloth_rip.ogg'
	/// A second weave adds the overhead silk veil and ordinary-bed comfort.
	var/upgraded = FALSE
	/// Translucent silk rendered above occupants after the second weave.
	var/mutable_appearance/web_foreground

/obj/structure/bed/rogue/silk/Initialize(mapload)
	. = ..()
	if(prob(50))
		static_debris = list(/obj/item/natural/silk = 1)
	refresh_silk_appearance()
	if(istype(loc, /turf/open/transparent/openspace))
		var/static/list/loc_connections = list(COMSIG_TURF_EXITED = PROC_REF(on_support_exited))
		AddElement(/datum/element/connect_loc, loc_connections)

/// Recheck after Exited() has updated the turf's platform count and the departing support is gone.
/obj/structure/bed/rogue/silk/proc/on_support_exited(datum/source, atom/movable/gone)
	SIGNAL_HANDLER
	if(gone == src || !isstructure(gone))
		return
	addtimer(CALLBACK(src, PROC_REF(check_tree_support)), 1, TIMER_UNIQUE)

/// Tear down unsupported suspended bedding and let its released sleepers fall normally.
/obj/structure/bed/rogue/silk/proc/check_tree_support()
	var/turf/T = get_turf(src)
	if(!T || T.can_support_silk_bed())
		return
	var/list/sleepers = buckled_mobs?.Copy()
	visible_message(span_warning("The silk bed tears loose as its support gives way!"))
	deconstruct(FALSE)
	for(var/mob/living/sleeper as anything in sleepers)
		if(sleeper.loc == T)
			T.zFall(sleeper)

/obj/structure/bed/rogue/silk/ComponentInitialize()
	// Keep bed rotation without the parent bed's under-bed hiding spot.
	AddComponent(/datum/component/simple_rotation, ROTATION_ALTCLICK | ROTATION_CLOCKWISE, CALLBACK(src, PROC_REF(can_user_rotate)), CALLBACK(src, PROC_REF(can_be_rotated)), null)

/obj/structure/bed/rogue/silk/proc/upgrade()
	if(upgraded)
		return FALSE
	upgraded = TRUE
	sleepy = 3
	refresh_silk_appearance()
	return TRUE

/// Both layers tile seamlessly; neighboring beds need no shared state or processing.
/obj/structure/bed/rogue/silk/proc/refresh_silk_appearance()
	icon_state = upgraded ? "complete" : "basic"
	if(upgraded && !web_foreground)
		// Like chair armrests: escape the structure's lower plane without raising the floor silk.
		web_foreground = mutable_appearance(icon, "complete_front", ABOVE_ALL_MOB_LAYER, GAME_PLANE_UPPER)
		web_foreground.appearance_flags |= KEEP_APART
		overlays += web_foreground

/obj/structure/bed/rogue/silk/examine(mob/user)
	. = ..()
	if(upgraded)
		. += span_notice("A sheltering silk veil covers this soft bedding. It offers the comfort of a proper bed.")
	else
		var/obj/effect/proc_holder/spell/self/spin_silk_bed/bed_spell
		if(user)
			bed_spell = locate(/obj/effect/proc_holder/spell/self/spin_silk_bed) in user.mob_spell_list
		if(bed_spell && !QDELETED(bed_spell) && !bed_spell.basic_only)
			. += span_notice("This silk bedding offers bedroll-level comfort. Weave a silk bed here again to add a sheltering veil and improve it.")
		else
			. += span_notice("This silk bedding offers bedroll-level comfort.")

/obj/structure/bed/rogue/silk/handle_layer()
	layer = BELOW_OBJ_LAYER

/obj/structure/bed/rogue/silk/post_buckle_mob(mob/living/M)
	. = ..()
	M.reset_offsets("bed_buckle")

// Silk has no wooden mattress to wear out independently of its integrity.
/obj/structure/bed/rogue/silk/damage_bed(dam_value)
	return

/obj/structure/bed/rogue/silk/attackby(obj/item/W, mob/user, params)
	if(W.tool_behaviour == TOOL_WRENCH)
		to_chat(user, span_notice("There are no bolts in the silk. Use a snipping tool to harvest it."))
		return TRUE
	return ..()

/obj/structure/bed/rogue/silk/attacked_by(obj/item/I, mob/living/user)
	if(user.used_intent?.type != /datum/intent/snip)
		return ..()
	var/snip_time = max(1 SECONDS, 5 SECONDS - user.get_skill_level(/datum/skill/craft/sewing) * 1 SECONDS)
	if(!do_after(user, snip_time, target = src))
		return TRUE
	if(QDELETED(src) || QDELETED(I) || !user.Adjacent(src) || user.get_active_held_item() != I)
		return TRUE
	var/turf/T = get_turf(src)
	var/amount = rand(1, 2)
	user.visible_message(span_notice("[user] snips [src] up into silk."))
	user.mind?.add_sleep_experience(/datum/skill/craft/sewing, user.STAINT / 2)
	playsound(src, 'sound/items/flint.ogg', 100, TRUE)
	qdel(src)
	for(var/i in 1 to amount)
		new /obj/item/natural/silk(T)
	return TRUE

/obj/structure/bed/rogue/silk/CanPass(atom/movable/mover, turf/target)
	if(mover in buckled_mobs)
		return TRUE
	if(isliving(mover))
		if(!HAS_TRAIT(mover, TRAIT_WEBWALK) && prob(50))
			to_chat(mover, span_warning("I get stuck in the silk for a moment."))
			return FALSE
	else if(istype(mover, /obj/projectile))
		return prob(30)
	return TRUE

/obj/structure/bed/rogue/silk/fire_act(added, maxstacks)
	var/turf/T = get_turf(src)
	visible_message(span_warning("[src] catches fire!"))
	qdel(src)
	if(T)
		new /obj/effect/hotspot(T)
