/obj/item/cooking/pan
	name = "frypan"
	desc = "Two in one: Cook and smash heads."
	icon = 'modular/Neu_Food/icons/cookware/pan.dmi'
	//lefthand_file = 'modular/Neu_Food/icons/food_lefthand.dmi'
	//righthand_file = 'modular/Neu_Food/icons/food_righthand.dmi'
	experimental_inhand = TRUE
	experimental_onhip = TRUE
	icon_state = "pan"
	wlength = WLENGTH_SHORT
	sharpness = IS_BLUNT
	//dropshrink = 0.8
	slot_flags = ITEM_SLOT_HIP | ITEM_SLOT_BACK
	can_parry = TRUE
	associated_skill = /datum/skill/craft/cooking // This make pan a "viable" weapon for cook with high hit / parry chance. Won't carry them alone ofc.
	swingsound = list('sound/combat/wooshes/blunt/shovel_swing.ogg','sound/combat/wooshes/blunt/shovel_swing2.ogg')
	drop_sound = 'sound/foley/dropsound/shovel_drop.ogg'
	force = 20
	throwforce = 15
	possible_item_intents = list(/datum/intent/mace/strike/pan)
	wdefense = 2
	grid_width = 32
	grid_height = 64
	anvilrepair = /datum/skill/craft/weaponsmithing
	obj_flags = CAN_BE_HIT

	COOLDOWN_DECLARE(twirl_cooldown)

/obj/item/cooking/pan/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/storage/concrete/grid/pan)

/obj/item/cooking/pan/update_icon()
	. = ..()
	if(istype(loc, /obj/machinery/light/rogue/hearth))
		loc.update_icon()

/obj/item/cooking/pan/update_overlays()
	. = ..()
	var/food_count = length(contents)
	var/food_index = 0
	for(var/obj/item/frying_item in contents)
		var/mutable_appearance/food_overlay = mutable_appearance(frying_item.icon, frying_item.icon_state)
		food_overlay.color = frying_item.color
		// A lone item is drawn at full size, several items are shrunk and spread over the four corners of the pan.
		if(food_count > 1)
			food_overlay.transform *= 0.6
			food_overlay.pixel_x = (food_index % 2) ? 5 : -5
			food_overlay.pixel_y = (food_index % 4 < 2) ? 4 : -4
		. += food_overlay
		food_index++

/obj/item/cooking/pan/attackby(obj/item/attacking_item, mob/living/user, params)
	if(!user.cmode && place_food(attacking_item, user))
		return TRUE
	return ..()

/obj/item/cooking/pan/attack_hand(mob/user)
	// Clicking a loaded pan held in the other hand opens it instead of swapping hands.
	if(loc == user && length(contents))
		SEND_SIGNAL(src, COMSIG_TRY_STORAGE_SHOW, user)
		return TRUE
	return ..()

/obj/item/cooking/pan/attack_self(mob/user)
	if(length(contents))
		flip_contents(user)
		return
	return ..()

/obj/item/cooking/pan/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	. = ..()
	if(!length(contents))
		return
	scatter_contents(get_turf(src))

/// Tries to put an item in the pan. Returns TRUE if the item was something the pan can fry, even if there was no room for it.
/obj/item/cooking/pan/proc/place_food(obj/item/ingredient, mob/living/user)
	var/datum/component/storage/pan_storage = GetComponent(/datum/component/storage)
	if(!pan_storage || !is_type_in_typecache(ingredient, pan_storage.can_hold))
		return FALSE
	if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, ingredient, user, TRUE))
		to_chat(user, span_warning("There is no room for [ingredient] on [src]."))
		return TRUE
	user.visible_message(span_notice("[user] places [ingredient] on [src]."), span_notice("I place [ingredient] on [src]."))
	return TRUE

/// Cooks everything in the pan by one step. The result of each item takes its place in the pan.
/obj/item/cooking/pan/proc/cook_contents(cook_input, burn_input, atom/heat_source)
	for(var/obj/item/frying_item in contents.Copy())
		if(istype(frying_item, /obj/item/reagent_containers/food/snacks/egg) && frying_item.icon_state != "rawegg")
			playsound(get_turf(src), 'modular/Neu_Food/sound/eggbreak.ogg', 100, TRUE, -1)
			frying_item.icon_state = "rawegg"
		var/obj/item/cooked_item = frying_item.cooking(cook_input, burn_input, heat_source)
		if(!cooked_item)
			continue
		SEND_SIGNAL(src, COMSIG_TRY_STORAGE_TAKE, frying_item, null)
		qdel(frying_item)
		if(SEND_SIGNAL(src, COMSIG_TRY_STORAGE_CAN_INSERT, cooked_item, null, TRUE))
			SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, cooked_item, null, TRUE)
		else
			cooked_item.forceMove(get_turf(src))
	update_icon()

/// Tips everything in the pan onto the tile in front of the user, or onto a tray if there is one.
/obj/item/cooking/pan/proc/flip_contents(mob/user)
	var/turf/target_turf = get_step(user, user.dir)
	if(!target_turf || target_turf.density || !user.CanReach(target_turf))
		to_chat(user, span_warning("There is no room to flip [src] there."))
		return
	var/obj/item/storage/bag/tray/serving_tray = locate() in target_turf
	var/obj/structure/table/serving_table = locate() in target_turf
	scatter_contents(target_turf, serving_tray)
	playsound(user, 'sound/foley/dropsound/shovel_drop.ogg', 40, TRUE, -1)
	user.visible_message(span_notice("[user] flips [src] over [serving_tray || serving_table || target_turf]."), span_notice("I flip [src] over [serving_tray || serving_table || target_turf]."))

/// Moves the contents of the pan to a turf, filling the given tray first while it has room.
/obj/item/cooking/pan/proc/scatter_contents(turf/target_turf, obj/item/storage/bag/tray/serving_tray)
	for(var/obj/item/spilled_item in contents.Copy())
		SEND_SIGNAL(src, COMSIG_TRY_STORAGE_TAKE, spilled_item, target_turf)
		if(serving_tray && SEND_SIGNAL(serving_tray, COMSIG_TRY_STORAGE_INSERT, spilled_item, null, TRUE))
			continue
		spilled_item.pixel_x = spilled_item.base_pixel_x + rand(-8, 8)
		spilled_item.pixel_y = spilled_item.base_pixel_y + rand(-8, 8)

/obj/item/cooking/pan/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.5,"sx" = -9,"sy" = -9,"nx" = 12,"ny" = -9,"wx" = -7,"wy" = -9,"ex" = 6,"ey" = -9,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 8,"sflip" = -1,"wflip" = -1,"eflip" = 5)
			if("wielded")
				return list("shrink" = 0.5,"sx" = 5,"sy" = -2,"nx" = -6,"ny" = -2,"wx" = -6,"wy" = -2,"ex" = 7,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -28,"sturn" = 29,"wturn" = -35,"eturn" = 32,"nflip" = 8,"sflip" = 0,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.4,"sx" = -4,"sy" = -6,"nx" = 5,"ny" = -6,"wx" = 0,"wy" = -6,"ex" = -1,"ey" = -6,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/cooking/pan/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Frying pans can be placed atop a hearth by left-clicking it. Left-click the placed frying pan with an ingredient to begin frying - so long as the hearth is lit.")
	. += span_info("A pan holds up to four ingredients, which all cook at once. Left-click a loaded pan on a hearth to take food out of it, or middle-click the hearth to take the pan itself.")
	. += span_info("Using a loaded pan in your hand flips its contents onto the tile in front of you. If there is a tray there, the food lands on the tray.")
	. += span_info("Meats, cackleberries, and sliced vegetables are the ideal choices for frying. Other ingredients and recipes might require the gentle caress of an oven, instead.")
	. += span_info("Leaving a fully baked item on the pan for too long will cause it to burn away.")
	. += span_info("You can twirl [src] by right-clicking it in your hand while in combat mode. Doing so safely requires Expert skill; anything less risks harming yourself.")

/datum/intent/mace/strike/pan
	hitsound = list('sound/combat/hits/blunt/frying_pan(1).ogg', 'sound/combat/hits/blunt/frying_pan(2).ogg', 'sound/combat/hits/blunt/frying_pan(3).ogg', 'sound/combat/hits/blunt/frying_pan(4).ogg')


/obj/item/cooking/pan/decrepit
	name = "decrepit pan"
	desc = "Frayed bronze, wrought into a handheld griddle. Just a little oil's more than enough to slicken the surprisingly-unmarred surface."
	icon_state = "apan"
	color = "#bb9696"
	sellprice = 25

/obj/item/cooking/pan/bronze
	name = "bronze pan"
	desc = "Psydonia's greatest mystery isn't the meaning of lyfe, but how these pans are able to perfectly fry a nite's meal without needing even a single drop of oil."
	icon_state = "bronzepan"
	throwforce = 30 //We both know why.
	max_integrity = 200

/obj/item/cooking/pan/rmb_self(mob/user)
	. = ..()
	if(. || !user.cmode) // don't want people to accidentally do this while cooking
		return

	SpinAnimation(4, 2) // The spin happens regardless of the cooldown

	if(!COOLDOWN_FINISHED(src, twirl_cooldown))
		return

	COOLDOWN_START(src, twirl_cooldown, 3 SECONDS)
	if((user.get_skill_level(associated_skill) < SKILL_LEVEL_EXPERT) && prob(40))
		var/crit = prob(60) // separate role to KO
		var/critmsg = " <span class='crit'><b>Critical hit!</b> [user] is knocked out!</span>"
		user.visible_message(
			span_danger("While trying to twirl [src] [user] flings it instead, hitting [user.p_themselves()] in the head![crit ? critmsg : ""]"),
			span_userdanger("While trying to twirl [src] you fling it instead, hitting yourself in the head![crit ? critmsg : ""]"),
		)
		var/mob/living/carbon/human/unfortunate_idiot = user
		unfortunate_idiot.apply_damage(src.force, BRUTE, BODY_ZONE_PRECISE_SKULL)
		if(crit)
			unfortunate_idiot.flash_fullscreen("whiteflash3")
			unfortunate_idiot.Unconscious(5 SECONDS)
		playsound(get_turf(unfortunate_idiot), 'sound/combat/hits/blunt/frying_pan(1).ogg', 100, FALSE)
		user.dropItemToGround(src, TRUE)
	else
		user.visible_message(
			span_notice("[user] twirls [src] in a dramatic flourish!"),
			span_notice("You twirl [src] dramatically."),
		)
		playsound(src, 'sound/foley/equip/swordsmall1.ogg', 20, FALSE)

	return
