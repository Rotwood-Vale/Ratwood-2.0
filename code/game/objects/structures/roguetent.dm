/obj/structure/roguetent
	parent_type = /obj/structure/tent_component
	name = "tent flap"
	icon = 'icons/turf/roguewall.dmi'
	icon_state = "tent_door1"
	layer = WALL_OBJ_LAYER
	plane = GAME_PLANE
	density = TRUE
	opacity = TRUE
	sound_door = TRUE
	sound_opening = TRUE
	var/base_state = "tent_door"
	var/dismantle_dir
	var/obj/item/refund_material = /obj/item/natural/cloth

/obj/structure/roguetent/update_icon()
	icon_state = get_door_state()
	return ..()

/// Returns the icon state matching whether the flap is open or closed.
/obj/structure/roguetent/proc/get_door_state()
	return density ? "[base_state][pick("1","2")]" : "[base_state]0"

/obj/structure/roguetent/OnCrafted(dirin, mob/user)
	. = ..()
	if(user)
		dismantle_dir = get_dir(src, get_turf(user))

/obj/structure/roguetent/ShiftClick(mob/user)
	if(!parent_tent || !parent_tent.assembled)
		to_chat(user, span_warning("I need a stake to take this flap down."))
		return TRUE
	
	var/turf/T = get_turf(user)
	if(!T || !T.pseudo_roof)
		to_chat(user, span_warning("You can only dismantle the tent from the inside!"))
		return TRUE

	if(get_dist(user, src) > 1)
		to_chat(user, span_warning("You are too far away!"))
		return TRUE

	var/confirm = alert(user, "Are you sure you want to pack up the [parent_tent.name]?", "Dismantle", "Yes", "No")
	if(confirm == "Yes" && get_dist(user, src) <= 1)
		parent_tent.disassemble_tent(user)
	return TRUE

/obj/structure/roguetent/attackby(obj/item/I, mob/living/user, params)
	if(istype(I, /obj/item/grown/log/tree/stake))
		return try_dismantle(user, I)
	return ..()

/obj/structure/roguetent/proc/try_dismantle(mob/user, obj/item/I)
	if(!istype(I, /obj/item/grown/log/tree/stake))
		to_chat(user, span_warning("I need a stake to take this flap down."))
		return TRUE
	if(!dismantle_dir)
		dismantle_dir = get_dir(src, get_turf(user))
	if(get_dist(user, src) > 1 || get_dir(src, get_turf(user)) != dismantle_dir)
		to_chat(user, span_warning("I can only take this flap down from the side it was built on."))
		return TRUE
	if(alert(user, "Take down this tent flap?", "Dismantle", "Yes", "No") != "Yes")
		return TRUE
	if(get_dist(user, src) > 1 || get_dir(src, get_turf(user)) != dismantle_dir)
		return TRUE
	user.visible_message(span_notice("[user] begins taking down [src]."))
	if(!do_after(user, 4 SECONDS, target = src))
		return TRUE
	new /obj/item/grown/log/tree/stick(get_turf(user))
	new refund_material(get_turf(user))
	qdel(src)
	return TRUE

/obj/structure/roguetent/leather
	color = "#7a4a2b"
	refund_material = /obj/item/natural/hide/cured

/// Coloured tent doors, which use "-closed" and "-open" sprites.
/obj/structure/roguetent/colored
	name = "blue tent door"
	desc = "A door made from coloured fabric and wooden supports."
	icon_state = "tentdoor_blue-closed"
	base_state = "tentdoor_blue"

/obj/structure/roguetent/colored/get_door_state()
	return "[base_state]-[density ? "closed" : "open"]"

/obj/structure/roguetent/colored/cyan
	name = "cyan tent door"
	icon_state = "tentdoor_cyan-closed"
	base_state = "tentdoor_cyan"

/obj/structure/roguetent/colored/brown
	name = "brown tent door"
	icon_state = "tentdoor_brown-closed"
	base_state = "tentdoor_brown"

/obj/structure/roguetent/colored/green
	name = "green tent door"
	icon_state = "tentdoor_green-closed"
	base_state = "tentdoor_green"

/obj/structure/roguetent/colored/purple
	name = "purple tent door"
	icon_state = "tentdoor_purple-closed"
	base_state = "tentdoor_purple"

/obj/structure/roguetent/colored/red
	name = "red tent door"
	icon_state = "tentdoor_red-closed"
	base_state = "tentdoor_red"

/obj/structure/roguetent/colored/bluedeco
	name = "decorated blue tent door"
	desc = "A door made from coloured fabric and wooden supports, embossed with gold."
	icon_state = "tentdoor_bluedeco-closed"
	base_state = "tentdoor_bluedeco"

/obj/structure/roguetent/colored/cyandeco
	name = "decorated cyan tent door"
	desc = "A door made from coloured fabric and wooden supports, embossed with gold."
	icon_state = "tentdoor_cyandeco-closed"
	base_state = "tentdoor_cyandeco"

/obj/structure/roguetent/colored/browndeco
	name = "decorated brown tent door"
	desc = "A door made from coloured fabric and wooden supports, embossed with gold."
	icon_state = "tentdoor_browndeco-closed"
	base_state = "tentdoor_browndeco"

/obj/structure/roguetent/colored/greendeco
	name = "decorated green tent door"
	desc = "A door made from coloured fabric and wooden supports, embossed with gold."
	icon_state = "tentdoor_greendeco-closed"
	base_state = "tentdoor_greendeco"

/obj/structure/roguetent/colored/purpledeco
	name = "decorated purple tent door"
	desc = "A door made from coloured fabric and wooden supports, embossed with gold."
	icon_state = "tentdoor_purpledeco-closed"
	base_state = "tentdoor_purpledeco"

/obj/structure/roguetent/colored/reddeco
	name = "decorated red tent door"
	desc = "A door made from coloured fabric and wooden supports, embossed with gold."
	icon_state = "tentdoor_reddeco-closed"
	base_state = "tentdoor_reddeco"

/obj/structure/roguetent/colored/noc
	name = "decorated navy tent door"
	desc = "A door made from navy fabric and wooden supports, embossed with silver. Popular amongst Noccites."
	icon_state = "tentdoor_noc-closed"
	base_state = "tentdoor_noc"

/obj/structure/roguetent/proc/open_up(mob/user)
	visible_message(span_info("[user] opens [src]."))
	playsound(src, 'sound/foley/equip/rummaging-02.ogg', 100, FALSE)
	density = FALSE
	set_opacity(FALSE)
	update_icon()

/obj/structure/roguetent/proc/close_up(mob/user)
	visible_message(span_info("[user] closes [src]."))
	playsound(src, 'sound/foley/equip/rummaging-02.ogg', 100, FALSE)
	density = TRUE
	set_opacity(TRUE)
	update_icon()

/obj/structure/roguetent/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	if(!density)
		close_up(user)
	else
		open_up(user)
