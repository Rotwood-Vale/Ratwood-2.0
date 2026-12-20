/obj/item/rogueweapon/shovel
	force = 21
	possible_item_intents = list(/datum/intent/shovelscoop, /datum/intent/mace/strike/shovel, /datum/intent/irrigate)
	gripped_intents = list(/datum/intent/shovelscoop, /datum/intent/mace/strike/shovel, /datum/intent/axe/chop/stone, /datum/intent/irrigate)
	name = "shovel"
	desc = "Essential for digging (graves) in this darkened earth."
	icon_state = "shovel"
	icon = 'icons/roguetown/weapons/tools.dmi'
	sharpness = IS_BLUNT
	//dropshrink = 0.8
	wdefense = 3
	wlength = WLENGTH_LONG
	w_class = WEIGHT_CLASS_BULKY
	tool_behaviour = TOOL_SHOVEL
	associated_skill = /datum/skill/combat/maces
	slot_flags = ITEM_SLOT_HIP | ITEM_SLOT_BACK
	swingsound = list('sound/combat/wooshes/blunt/shovel_swing.ogg','sound/combat/wooshes/blunt/shovel_swing2.ogg')
	drop_sound = 'sound/foley/dropsound/shovel_drop.ogg'
	var/obj/item/natural/dirtclod/heldclod
	smeltresult = /obj/item/ingot/iron
	max_blade_int = 300
	grid_width = 32
	grid_height = 96
	is_tool = TRUE

/obj/item/rogueweapon/shovel/Destroy()
	if(heldclod)
		QDEL_NULL(heldclod)
	return ..()

/obj/item/rogueweapon/shovel/dropped(mob/user)
	if(heldclod && isturf(loc))
		heldclod.forceMove(loc)
		heldclod = null
	update_icon()
	. = ..()

/obj/item/rogueweapon/shovel/update_icon()
	if(heldclod)
		icon_state = "dirt[initial(icon_state)]"
	else
		icon_state = "[initial(icon_state)]"

/obj/item/rogueweapon/shovel/examine(mob/user)
	. = ..()
	if(/datum/intent/irrigate in possible_item_intents)
		. += span_notice("HOE intent digs an irrigation channel in bare dirt. A channel that reaches open water keeps the soil beside it watered. Fill one in with a shovel of dirt.")

/datum/intent/mace/strike/shovel
	hitsound = list('sound/combat/hits/blunt/shovel_hit.ogg', 'sound/combat/hits/blunt/shovel_hit2.ogg', 'sound/combat/hits/blunt/shovel_hit3.ogg')

/datum/intent/shovelscoop
	name = "scoop"
	icon_state = "inscoop"
	chargetime = 0
	noaa = TRUE
	dodgeable_intent = FALSE
	misscost = 0
	no_attack = TRUE

/obj/item/rogueweapon/shovel/attack(mob/living/M, mob/living/user)
	. = ..()
	if(. && heldclod && get_turf(M))
		heldclod.forceMove(get_turf(M))
		heldclod = null
		update_icon()

/obj/item/rogueweapon/shovel/attack_turf(turf/target_turf, mob/living/user)
	user.changeNext_move(user.used_intent.clickcd)

	if(user.used_intent.type == /datum/intent/irrigate)
		var/obj/structure/irrigation_channel/existing_channel = locate() in target_turf
		if(existing_channel)
			existing_channel.attackby(src, user)
			return
		dig_irrigation_channel(target_turf, user)
		return

	if(user.used_intent.type == /datum/intent/shovelscoop)
		// Clicks can pass through the channel sprite to the turf
		var/obj/structure/irrigation_channel/channel = locate() in target_turf
		if(channel)
			channel.attackby(src, user)
			return
		if(istype(target_turf, /turf/open/floor/rogue/dirt) || istype(target_turf, /turf/open/floor/rogue/grass) || istype(target_turf, /turf/open/floor/rogue/grassred) || istype(target_turf, /turf/open/floor/rogue/grassyel) || istype(target_turf, /turf/open/floor/rogue/grasscold) || istype(target_turf, /turf/open/floor/rogue/grasspurple) || istype(target_turf, /turf/open/floor/rogue/grassgrey))
			var/turf/open/floor/rogue/dirt/dirt_turf = target_turf

			if(!heldclod && user && istype(user.rmb_intent, /datum/rmb_intent/strong) && HAS_TRAIT(user, TRAIT_GRAVEROBBER))
				if(dirt_turf.holie && dirt_turf.holie.stage >= 3)
					return

				to_chat(user, span_notice("I tear into the earth, carving out a pit!"))

				if(do_after(user, 5 SECONDS, target = target_turf))
					var/obj/structure/closet/dirthole/pit = null

					if(istype(target_turf, /turf/open/floor/rogue/dirt))
						var/turf/open/floor/rogue/dirt/current_dirt = target_turf
						pit = current_dirt.holie

					if(!pit)
						if(istype(target_turf, /turf/open/floor/rogue/dirt/road))
							pit = new /obj/structure/closet/dirthole(target_turf)
						else
							target_turf.ChangeTurf(/turf/open/floor/rogue/dirt/road, flags = CHANGETURF_INHERIT_AIR)
							var/turf/open/floor/rogue/dirt/new_dirt = target_turf
							pit = new_dirt.holie

					if(pit)
						pit.stage = 3
						pit.faildirt = 0
						pit.climb_offset = 0
						pit.locked = FALSE
						pit.opened = TRUE
						pit.update_icon()

						heldclod = new(src)
						update_icon()

						var/list/spawn_turfs = list(
							get_turf(user),
							get_step(user, NORTH),
							get_step(user, SOUTH),
							get_step(user, EAST),
							get_step(user, WEST)
						)

						var/spawned = 0
						for(var/turf/spawn_turf in spawn_turfs)
							if(!spawn_turf)
								continue

							new /obj/item/natural/dirtclod(spawn_turf)
							spawned++

							if(spawned >= 3)
								break

						playsound(target_turf, 'sound/items/dig_shovel.ogg', 100, TRUE)
						user.log_message("tore open a grave-sized pit with [src]", LOG_GAME)

				return

			if(heldclod)
				if(dirt_turf.holie && dirt_turf.holie.stage < 4)
					dirt_turf.holie.attackby(src, user)
				else
					if(istype(target_turf, /turf/open/floor/rogue/dirt/road/desert))
						qdel(heldclod)
						target_turf.ChangeTurf(/turf/open/floor/rogue/dirt/desert, flags = CHANGETURF_INHERIT_AIR)
					else if(istype(target_turf, /turf/open/floor/rogue/dirt/road))
						qdel(heldclod)
						target_turf.ChangeTurf(/turf/open/floor/rogue/dirt, flags = CHANGETURF_INHERIT_AIR)
					else
						heldclod.forceMove(target_turf)

					heldclod = null
					playsound(target_turf, 'sound/items/empty_shovel.ogg', 100, TRUE)
					update_icon()
					return

			else
				if(dirt_turf.holie)
					dirt_turf.holie.attackby(src, user)
				else
					if(istype(target_turf, /turf/open/floor/rogue/dirt/road))
						new /obj/structure/closet/dirthole(target_turf)
					else
						target_turf.ChangeTurf(/turf/open/floor/rogue/dirt/road, flags = CHANGETURF_INHERIT_AIR)
					user.log_message("started digging a hole with [src]", LOG_GAME)

					heldclod = new(src)
					playsound(target_turf, 'sound/items/dig_shovel.ogg', 100, TRUE)
					update_icon()

			return

		if(istype(target_turf, /turf/open/floor/rogue/sand) || istype(target_turf, /turf/open/floor/rogue/AzureSand) || istype(target_turf, /turf/open/floor/rogue/dunes))
			if(heldclod)
				heldclod.forceMove(target_turf)
				heldclod = null
				playsound(target_turf, 'sound/items/empty_shovel.ogg', 100, TRUE)
				update_icon()
				return

			if(scoop_sand_clod(target_turf))
				return

		if(heldclod)
			if(istype(target_turf, /turf/open/water))
				qdel(heldclod)
			else
				heldclod.forceMove(target_turf)

			heldclod = null
			playsound(target_turf, 'sound/items/empty_shovel.ogg', 100, TRUE)
			update_icon()
			return

		if(istype(target_turf, /turf/open/floor/rogue/snow) || istype(target_turf, /turf/open/floor/rogue/snowrough) || istype(target_turf, /turf/open/floor/rogue/snowpatchy))
			target_turf.ChangeTurf(/turf/open/floor/rogue/dirt, flags = CHANGETURF_INHERIT_AIR)
			to_chat(user, span_warning("You scoop away the snow!"))

		return

	. = ..()

/obj/item/rogueweapon/shovel/proc/start_autodig(mob/living/L, turf/T)
	if(!isliving(L))
		return FALSE

	if(istype(T, /turf/open/floor/rogue/sand) || istype(T, /turf/open/floor/rogue/AzureSand))
		return start_autodig_sand(L, T)

	if(!istype(T, /turf/open/floor/rogue/dirt))
		return FALSE

	var/turf/open/floor/rogue/dirt/D = T
	var/start_digging = !heldclod && !D.holie

	if(!start_digging)
		return FALSE

	L.visible_message(span_notice("[L] begins digging on [T]..."))
	// Do the first dig
	if(!heldclod)
		if(istype(T, /turf/open/floor/rogue/dirt/road))
			new /obj/structure/closet/dirthole(T)
		else
			T.ChangeTurf(/turf/open/floor/rogue/dirt/road, flags = CHANGETURF_INHERIT_AIR)
		heldclod = new(src)
		playsound(T,'sound/items/dig_shovel.ogg', 100, TRUE)
		update_icon()

	// Start the continuous loop
	while(do_after(L, 1 SECONDS, target = T))
		D = get_turf(T)
		if(!(istype(D, /turf/open/floor/rogue/dirt)))
			break
		if(!(L.mobility_flags & MOBILITY_STAND))
			to_chat(L, span_warning("You are knocked down and stop digging."))
			break

		L.changeNext_move(L.used_intent.clickcd)
		if(max_blade_int)
			remove_bintegrity(2)

		// Fill the hole with the clod we have
		if(heldclod && D.holie)
			D.holie.attackby(src, L)
			playsound(D,'sound/items/empty_shovel.ogg', 100, TRUE)

		// Dig a new hole on the same tile
		D = get_turf(T)
		if(istype(D, /turf/open/floor/rogue/dirt))
			if(!D.holie)  // Only dig if there's no existing hole
				if(istype(D, /turf/open/floor/rogue/dirt/road))
					new /obj/structure/closet/dirthole(D)
				else
					D.ChangeTurf(/turf/open/floor/rogue/dirt/road, flags = CHANGETURF_INHERIT_AIR)
				if(!heldclod)
					heldclod = new(src)
				playsound(D,'sound/items/dig_shovel.ogg', 100, TRUE)
				update_icon()
			else
				break
		else
			break

	return TRUE

/obj/item/rogueweapon/shovel/proc/can_autodig_sand(turf/T)
	if(istype(T, /turf/open/floor/rogue/sand))
		var/turf/open/floor/rogue/sand/S = T
		return S.sand_amt > 0
	if(istype(T, /turf/open/floor/rogue/AzureSand) || istype(T, /turf/open/floor/rogue/dunes))
		return TRUE
	return FALSE

/obj/item/rogueweapon/shovel/proc/scoop_sand_clod(turf/T)
	if(!can_autodig_sand(T))
		return FALSE

	if(istype(T, /turf/open/floor/rogue/sand))
		var/turf/open/floor/rogue/sand/S = T
		S.sand_amt = max(S.sand_amt - 1, 0)

	heldclod = new /obj/item/natural/dirtclod/sand(src)
	playsound(T, 'sound/items/dig_shovel.ogg', 100, TRUE)
	update_icon()
	return TRUE

/obj/item/rogueweapon/shovel/proc/start_autodig_sand(mob/living/L, turf/T)
	if(!can_autodig_sand(T) || heldclod)
		return FALSE

	L.visible_message(span_notice("[L] begins shoveling sand on [T]..."))
	if(!scoop_sand_clod(T))
		return FALSE

	while(do_after(L, 1 SECONDS, target = T))
		var/turf/current_turf = get_turf(T)
		if(!can_autodig_sand(current_turf))
			break
		if(!(L.mobility_flags & MOBILITY_STAND))
			to_chat(L, span_warning("You are knocked down and stop digging."))
			break

		L.changeNext_move(L.used_intent.clickcd)
		if(max_blade_int)
			remove_bintegrity(2)

		if(heldclod)
			heldclod.forceMove(current_turf)
			heldclod = null
			playsound(current_turf, 'sound/items/empty_shovel.ogg', 100, TRUE)
			update_icon()

		if(!scoop_sand_clod(current_turf))
			break

	return TRUE

/obj/item/rogueweapon/shovel/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,
"sx" = 0,
"sy" = -10,
"nx" = 2,
"ny" = -8,
"wx" = -9,
"wy" = -8,
"ex" = 5,
"ey" = -11,
"northabove" = 0,
"southabove" = 1,
"eastabove" = 1,
"westabove" = 0,
"nturn" = 105,
"sturn" = -90,
"wturn" = 0,
"eturn" = 90,
"nflip" = 0,
"sflip" = 8,
"wflip" = 8,
"eflip" = 1)
			if("wielded")
				return list("shrink" = 0.8,
"sx" = 3,
"sy" = -5,
"nx" = -8,
"ny" = -5,
"wx" = 0,
"wy" = -5,
"ex" = 5,
"ey" = -5,
"northabove" = 0,
"southabove" = 1,
"eastabove" = 1,
"westabove" = 1,
"nturn" = 135,
"sturn" = -135,
"wturn" = 240,
"eturn" = 30,
"nflip" = 0,
"sflip" = 8,
"wflip" = 8,
"eflip" = 1)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)


/obj/item/rogueweapon/shovel/small
	force = 7
	name = "spade"
	desc = "Indispensable for tending the soil."
	icon_state = "spade"
	sharpness = IS_BLUNT
	//dropshrink = 0.8
	gripped_intents = null
	wlength = WLENGTH_SHORT
	slot_flags = ITEM_SLOT_HIP
	w_class = WEIGHT_CLASS_NORMAL
	max_blade_int = 0
	smeltresult = null
	grid_height = 64

/obj/item/rogueweapon/shovel/decrepit
	force = 8
	name = "decrepit shovel"
	desc = "A tool of wrought bronze, for burying the lyfeless. His worshippers would say that death is necessary; that the bod will nourish this world, so that more lyfe may sprout. But to those who know the truth - Her truth, it is nothing more than a mockery."
	icon_state = "ashovel"
	smeltresult = /obj/item/ingot/aaslag
	color = "#bb9696"
	sellprice = 15

/obj/item/rogueweapon/shovel/bronze
	force = 23
	name = "bronze shovel"
	desc = "Dig the mound, so that water may flow into a thirsting crop. Puncture the earth, so that its depths may be catered to your whim. Leaven the soil, so that the buried may know peace from this world's evils."
	icon_state = "bronzeshovel"
	wlength = WLENGTH_SHORT
	slot_flags = ITEM_SLOT_HIP
	w_class = WEIGHT_CLASS_NORMAL
	smeltresult = /obj/item/ingot/bronze
	max_integrity = 300
	grid_height = 64

/obj/item/rogueweapon/shovel/bronze/spade
	force = 17
	name = "bronze spade"
	desc = "Dig the mound, so that water may flow into a thirsting crop. Puncture the earth, so that its depths may be catered to your whim. Leaven the soil, so that the buried may know peace from this world's evils."
	icon_state = "bronzespade"
	wlength = WLENGTH_SHORT
	slot_flags = ITEM_SLOT_HIP
	w_class = WEIGHT_CLASS_NORMAL
	gripped_intents = null
	smeltresult = /obj/item/ingot/bronze
	max_integrity = 300
	grid_height = 64

/obj/item/rogueweapon/shovel/silver
	force = 25
	name = "silver shovel"
	desc = "The only trait that distinguishes a man from a beast is their empathy. To mutilate the dead, regardless of what they've done in lyfe, is to invoke divine wrath. See them buried beneath crossed soil; ferry their spirit to the world beyond Psydonia, and towards their final judgement."
	icon_state = "silvershovel"
	icon = 'icons/roguetown/weapons/misc32.dmi'
	is_silver = TRUE
	smeltresult = /obj/item/ingot/silver

/obj/item/rogueweapon/shovel/silver/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_TENNITE,\
		added_force = 0,\
		added_blade_int = 100,\
		added_int = 50,\
		added_def = 2,\
	)

/obj/item/rogueweapon/shovel/silver/preblessed/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_TENNITE,\
		silver_type = SILVER_TENNITE,\
		added_force = 0,\
		added_blade_int = 100,\
		added_int = 50,\
		added_def = 2,\
	)

/obj/item/rogueweapon/shovel/blacksteel
	force = 27
	name = "blacksteel shovel"
	desc = "So much for being served on a silver platter."
	icon_state = "blacksteelshovel"
	smeltresult = /obj/item/ingot/blacksteel
	max_blade_int = 450
	max_integrity = 450

/obj/item/burial_shroud
	name = "winding sheet"
	desc = "A burial veil for the deceased. It makes transporting bodies slightly more tolerable."
	icon = 'icons/obj/bodybag.dmi'
	icon_state = "shroud_folded"
	w_class = WEIGHT_CLASS_SMALL
	var/unfoldedbag_path = /obj/structure/closet/burial_shroud

/obj/item/burial_shroud/attack_self(mob/user)
	deploy_bodybag(user, user.loc)

/obj/item/burial_shroud/afterattack(atom/target, mob/user, proximity)
	. = ..()
	if(proximity)
		if(isopenturf(target))
			deploy_bodybag(user, target)

/obj/item/burial_shroud/proc/deploy_bodybag(mob/user, atom/location)
	var/obj/structure/closet/body_bag/R = new unfoldedbag_path(location)
	R.open(user)
	R.add_fingerprint(user)
	R.foldedbag_instance = src
	moveToNullspace()
	user.update_a_intents()


/obj/structure/closet/burial_shroud
	name = "winding sheet"
	desc = ""
	icon = 'icons/obj/bodybag.dmi'
	icon_state = "shroud"
	density = FALSE
	mob_storage_capacity = 1
	open_sound = 'sound/blank.ogg'
	close_sound = 'sound/blank.ogg'
	open_sound_volume = 15
	close_sound_volume = 15
	integrity_failure = 0
	delivery_icon = null //unwrappable
	anchorable = FALSE
	mouse_drag_pointer = MOUSE_ACTIVE_POINTER
	drag_slowdown = 0
	horizontal = TRUE
	var/foldedbag_path = /obj/item/burial_shroud
	var/obj/item/bodybag/foldedbag_instance = null



/obj/structure/closet/burial_shroud/Destroy()
	// If we have a stored bag, and it's in nullspace (not in someone's hand), delete it.
	if (foldedbag_instance && !foldedbag_instance.loc)
		QDEL_NULL(foldedbag_instance)
	return ..()

/obj/structure/closet/burial_shroud/open(mob/living/user)
	. = ..()
	if(.)
		mouse_drag_pointer = MOUSE_INACTIVE_POINTER

/obj/structure/closet/burial_shroud/close()
	. = ..()
	if(.)
		density = FALSE
		mouse_drag_pointer = MOUSE_ACTIVE_POINTER

/obj/structure/closet/burial_shroud/MouseDrop(over_object, src_location, over_location)
	. = ..()
	if(over_object == usr && Adjacent(usr) && (in_range(src, usr) || usr.contents.Find(src)))
		if(!ishuman(usr))
			return
		if(contents.len)
			to_chat(usr, "<span class='warning'>There are too many things inside of [src] to fold it up!</span>")
			return
		visible_message("<span class='notice'>[usr] folds up [src].</span>")
		var/obj/item/bodybag/B = foldedbag_instance || new foldedbag_path
		usr.put_in_hands(B)
		qdel(src)

/obj/item/bodybag
	name = "body bag"
	desc = ""
	icon = 'icons/obj/bodybag.dmi'
	icon_state = "bodybag_folded"
	w_class = WEIGHT_CLASS_SMALL
	var/unfoldedbag_path = /obj/structure/closet/body_bag

/obj/item/bodybag/attack_self(mob/user)
	deploy_bodybag(user, user.loc)

/obj/item/bodybag/afterattack(atom/target, mob/user, proximity)
	. = ..()
	if(proximity)
		if(isopenturf(target))
			deploy_bodybag(user, target)

/obj/item/bodybag/proc/deploy_bodybag(mob/user, atom/location)
	var/obj/structure/closet/body_bag/R = new unfoldedbag_path(location)
	R.open(user)
	R.add_fingerprint(user)
	R.foldedbag_instance = src
	moveToNullspace()

/obj/item/bodybag/suicide_act(mob/user)
	if(isopenturf(user.loc))
		user.visible_message("<span class='suicide'>[user] is crawling into [src]! It looks like [user.p_theyre()] trying to commit suicide!</span>")
		var/obj/structure/closet/body_bag/R = new unfoldedbag_path(user.loc)
		R.add_fingerprint(user)
		qdel(src)
		user.forceMove(R)
		playsound(src, 'sound/blank.ogg', 15, TRUE, -3)
		return (OXYLOSS)
	..()


/obj/structure/closet/body_bag
	name = "body bag"
	desc = ""
	icon = 'icons/obj/bodybag.dmi'
	icon_state = "bodybag"
	density = FALSE
	mob_storage_capacity = 2
	open_sound = 'sound/blank.ogg'
	close_sound = 'sound/blank.ogg'
	open_sound_volume = 15
	close_sound_volume = 15
	integrity_failure = 0
	delivery_icon = null //unwrappable
	anchorable = FALSE
	mouse_drag_pointer = MOUSE_ACTIVE_POINTER
	drag_slowdown = 0
	var/foldedbag_path = /obj/item/bodybag
	var/obj/item/bodybag/foldedbag_instance = null

/obj/structure/closet/body_bag/Destroy()
	// If we have a stored bag, and it's in nullspace (not in someone's hand), delete it.
	if (foldedbag_instance && !foldedbag_instance.loc)
		QDEL_NULL(foldedbag_instance)
	return ..()

/obj/structure/closet/body_bag/open(mob/living/user)
	. = ..()
	if(.)
		mouse_drag_pointer = MOUSE_INACTIVE_POINTER

/obj/structure/closet/body_bag/close()
	. = ..()
	if(.)
		density = FALSE
		mouse_drag_pointer = MOUSE_ACTIVE_POINTER

/obj/structure/closet/body_bag/MouseDrop(over_object, src_location, over_location)
	. = ..()
	if(over_object == usr && Adjacent(usr) && (in_range(src, usr) || usr.contents.Find(src)))
		if(!ishuman(usr))
			return
		if(opened)
			to_chat(usr, span_warning("I wrestle with [src], but it won't fold while unzipped."))
			return
		if(contents.len)
			to_chat(usr, span_warning("There are too many things inside of [src] to fold it up!"))
			return
		visible_message("<span class='notice'>[usr] folds up [src].</span>")
		var/obj/item/bodybag/B = foldedbag_instance || new foldedbag_path
		usr.put_in_hands(B)
		qdel(src)

/obj/item/rogueweapon/shovel/saperka
	name = "Saperka"
	desc = "A compact, steel-headed spade favored by pioneers. \
	Scarred by a hundred fieldworks, its socket is nicked from prying and the edge has been honed to bite through roots-or armor-in a pinch."
	force = 24
	force_wielded = 28
	possible_item_intents = list(/datum/intent/axe/cut/demolition, /datum/intent/axe/chop/demolition, /datum/intent/mace/smash, /datum/intent/shovelscoop)
	gripped_intents = list(/datum/intent/axe/cut/demolition, /datum/intent/axe/chop/demolition, /datum/intent/mace/smash, /datum/intent/pick/demolition)
	icon_state = "saperka"
	icon = 'icons/roguetown/weapons/tools.dmi'
	sharpness = IS_SHARP
	max_blade_int = 500
	max_integrity = 500
	wlength = WLENGTH_SHORT
	slot_flags = ITEM_SLOT_BACK
	w_class = WEIGHT_CLASS_NORMAL
	smeltresult = /obj/item/ingot/steel
	minstr = 9
	wdefense = 5
	swingsound = BLADEWOOSH_MED
	associated_skill = /datum/skill/combat/axes
	pickup_sound = 'modular_helmsguard/sound/sheath_sounds/draw_polearm.ogg'

/datum/intent/axe/cut/demolition
	demolition_mod = 7

/datum/intent/axe/chop/demolition // special intends for anti building specialised
	demolition_mod = 7

/datum/intent/pick/demolition
	demolition_mod = 4

/obj/item/rogueweapon/shovel/saperka/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,
"sx" = 0,
"sy" = -10,
"nx" = 2,
"ny" = -8,
"wx" = -9,
"wy" = -8,
"ex" = 5,
"ey" = -11,
"northabove" = 0,
"southabove" = 1,
"eastabove" = 1,
"westabove" = 0,
"nturn" = 105,
"sturn" = -90,
"wturn" = 0,
"eturn" = 90,
"nflip" = 0,
"sflip" = 8,
"wflip" = 8,
"eflip" = 1)
			if("wielded")
				return list("shrink" = 0.8,
"sx" = 3,
"sy" = -5,
"nx" = -8,
"ny" = -5,
"wx" = 0,
"wy" = -5,
"ex" = 5,
"ey" = -5,
"northabove" = 0,
"southabove" = 1,
"eastabove" = 1,
"westabove" = 1,
"nturn" = 135,
"sturn" = -135,
"wturn" = 240,
"eturn" = 30,
"nflip" = 0,
"sflip" = 8,
"wflip" = 8,
"eflip" = 1)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

//This is effectively an iron quarterstaff, with silver quality, arc intent and chopping. It's a weird thing, but fluff and soulful for Necrans.
/obj/item/rogueweapon/shovel/mort_staff
	name = "\improper mortician's staff"
	desc = "A heavy, silver shovel's head, paired with a length of silver and boswellia wood. \
	As with standard Necran practice in the many sects, it has been anointed in censer soot, permitting it to act as a focus."
	force = 16//Iron quarterstaff level.
	force_wielded = 22//See above.
	possible_item_intents = list(SPEAR_BASH, /datum/intent/special/magicarc, /datum/intent/shovelscoop)//One hand lets you arc divine blast and such.
	gripped_intents = list(/datum/intent/spear/bash/ranged/quarterstaff, /datum/intent/spear/thrust/quarterstaff,
	/datum/intent/shovelscoop, /datum/intent/axe/chop/stone)//Two hands to let you shovel and chop.
	icon = 'icons/roguetown/weapons/64.dmi'
	icon_state = "mortstaff"//Temp sprite.
	associated_skill = /datum/skill/combat/polearms
	wdefense = 3
	wdefense_wbonus = 3//Bless this, m'lord.
	max_integrity = 200
	resistance_flags = FLAMMABLE
	sharpness = IS_BLUNT
	slot_flags = ITEM_SLOT_BACK
	walking_stick = TRUE
	smeltresult = /obj/item/ingot/silver
	bigboy = TRUE
	anvilrepair = /datum/skill/craft/carpentry
	pickup_sound = 'modular_helmsguard/sound/sheath_sounds/draw_polearm.ogg'
	is_silver = TRUE

/obj/item/rogueweapon/shovel/mort_staff/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_TENNITE,\
		added_force = 0,\
		added_blade_int = 0,\
		added_int = 50,\
		added_def = 2,\
	)

/obj/item/rogueweapon/shovel/mort_staff/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -6,"sy" = -1,"nx" = 8,"ny" = 0,"wx" = -4,"wy" = 0,"ex" = 2,"ey" = 1,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -38,"sturn" = 37,"wturn" = 32,"eturn" = -23,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("wielded")
				return list("shrink" = 0.6,"sx" = 4,"sy" = -2,"nx" = -3,"ny" = -2,"wx" = -5,"wy" = -1,"ex" = 3,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 7,"sturn" = -7,"wturn" = 16,"eturn" = -22,"nflip" = 8,"sflip" = 0,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)
