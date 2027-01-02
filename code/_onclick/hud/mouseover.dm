/*
/mob/living
	var/tmp/image/move_indicator

/turf/MouseEntered(location,control,params)
	if(istype(usr, /mob/living))
		var/mob/living/p = usr
		if(!p.move_indicator)
			p.move_indicator = image('icons/mouseover.dmi',src,"mouseover",ABOVE_HUD_LAYER,null)
			p.move_indicator.pixel_x = -1
			p.move_indicator.pixel_y = -1
			p <<  p.move_indicator
		else
			world << "[src.x] [src.y]" //outputs the turf's x/y
			p.move_indicator.loc = src //set to turf I entered before this /turf
			world << "[p.move_indicator.x] [p.move_indicator.y]" //outputs the turf's x/y, they match
*/

/atom
	/// This means that the mouse over text will not be displayed when the mouse is over this atom
	var/nomouseover = FALSE

/atom/MouseEntered(location,control,params)
	. = ..()
	if(!nomouseover && name && ismob(usr) && usr.client)
		// The hovering mob may be unable to make this out, such as the blind beyond their small circle.
		if(SEND_SIGNAL(usr, COMSIG_MOB_HOVER_NAME_CHECK, src) & COMPONENT_HIDE_HOVER_NAME)
			return
		SSmouse_entered.hovers[usr.client] = list(src, location, control, params)

/atom/MouseExited(params)
	. = ..()
	if(!nomouseover && ismob(usr))
		if(usr.client)
			var/list/pending = SSmouse_entered.hovers[usr.client]
			if(pending && pending[1] == src)
				SSmouse_entered.hovers[usr.client] = null
		handle_mouseexit(params)

/atom/proc/handle_mouseover(location, control, params)
	var/mob/p = usr
	if(QDELETED(src))
		return FALSE
	if(!p)
		return FALSE
	if(p.client)
		var/atom/AT = get_turf(p.client.eye)
		if(!p.client.mouseovertext)
			p.client.genmouseobj()
			return FALSE
		if(!p.x || !p.y)
			return FALSE
		var/offset_x = 8 - (AT.x - x) - (p.client.pixel_x / world.icon_size)
		var/offset_y = 8 - (AT.y - y) - (p.client.pixel_y / world.icon_size)
		var/list/PM = list("screen-loc" = "[offset_x]:0,[offset_y]:0")
		p.client.mouseovertext.maptext_height = 32
		if(!isturf(loc))
			PM = params2list(params)
			p.client.mouseovertext.movethis(PM, TRUE)
		else
			p.client.mouseovertext.movethis(PM)
		p.client.mouseovertext.maptext = {"<span style='font-size:8pt;font-family:"Pterra";color:#ddd7df;text-shadow:0 0 10px #fff, 0 0 20px #fff, 0 0 30px #e60073, 0 0 40px #e60073, 0 0 50px #e60073, 0 0 60px #e60073, 0 0 70px #e60073;' class='center maptext '>[name]"}
		p.client.screen |= p.client.mouseovertext
	return TRUE

/obj/structure/soul/handle_mouseover(location, control, params)
	return TRUE

/obj/structure/handle_mouseover(location, control, params)
	var/mob/p = usr
	if(p.client)
		var/atom/AT = get_turf(p.client.eye)
		if(!p.client.mouseovertext)
			p.client.genmouseobj()
			return FALSE
		if(!p.x || !p.y)
			return FALSE
		var/offset_x = 8 - (AT.x - x) - (p.client.pixel_x / world.icon_size)
		var/offset_y = 8 - (AT.y - y) - (p.client.pixel_y / world.icon_size)
		var/list/PM = list("screen-loc" = "[offset_x]:0,[offset_y]:0")
		//if((((rotation_structure && rotation_network) || istype(src, /obj/structure/water_pipe)) || accepts_water_input) && HAS_TRAIT(p, TRAIT_ENGINEERING_GOGGLES))	
		if(((rotation_structure && rotation_network)) && (HAS_TRAIT(p, TRAIT_ENGINEERING_GOGGLES))) //changing this to just look at rotations and removing the trait, users just need over 3 engineering.
			var/rotation_chat = return_rotation_chat(p.client.mouseovertext)
			p.client.mouseovertext.maptext_width = 96
			p.client.mouseovertext.maptext = {"[rotation_chat]
			<span style='font-size:8pt;font-family:"Pterra";color:#ddd7df;text-shadow:0 0 1px #fff, 0 0 2px #fff, 0 0 30px #e60073, 0 0 40px #e60073, 0 0 50px #e60073, 0 0 60px #e60073, 0 0 70px #e60073;' class='center maptext '>[name]"}
		else
			p.client.mouseovertext.maptext_height = 32
			p.client.mouseovertext.maptext_width = 96
			p.client.mouseovertext.maptext = {"<span style='font-size:8pt;font-family:"Pterra";color:#ddd7df;text-shadow:0 0 10px #fff, 0 0 20px #fff, 0 0 30px #e60073, 0 0 40px #e60073, 0 0 50px #e60073, 0 0 60px #e60073, 0 0 70px #e60073;' class='center maptext '>[name]"}
		if(!isturf(loc))
			PM = params2list(params)
			p.client.mouseovertext.movethis(PM, TRUE)
		else
			p.client.mouseovertext.movethis(PM)

/atom/proc/return_rotation_chat(atom/movable/screen/movable/mouseover/mouseover)
	return

/atom/proc/handle_mouseexit(params)
	var/mob/p = usr
	if(p.client)
		if(!p.client.mouseovertext)
			p.client.genmouseobj()
			return FALSE
		p.client.mouseovertext.screen_loc = null
	return TRUE

/*
/turf/MouseEntered(location,control,params)
	. = ..()
	if(!density)
		return
	if(istype(usr, /mob) && !nomouseover)
		var/list/PM = params2list(params)
		var/mob/p = usr
		if(p.boxaim && p.client)
			p.client.mouseoverbox.movethis(PM)

/turf/MouseExited(params)
	. = ..()
	if(!density)
		return
	if(!nomouseover)
		var/mob/living/p = usr
		if(p.boxaim && p.client)
			p.client.mouseoverbox.screen_loc = null
*/

/turf/handle_mouseover(location,control,params)
	var/mob/p = usr
	if(QDELETED(src))
		return FALSE
	if(p.client)
		var/atom/AT = get_turf(p.client.eye)
		if(!p.client.mouseovertext)
			p.client.genmouseobj()
			return FALSE
		if(!p.x || !p.y)
			return FALSE
		var/offset_x = 8 - (AT.x - x) - (p.client.pixel_x / world.icon_size)
		var/offset_y = 8 - (AT.y - y) - (p.client.pixel_y / world.icon_size)
		var/list/PM = list("screen-loc" = "[offset_x]:0,[offset_y]:0")
		p.client.mouseovertext.maptext_height = 32
		p.client.mouseovertext.maptext = {"<span style='font-size:8pt;font-family:"Pterra";color:#607d65;text-shadow:0 0 10px #fff, 0 0 20px #fff, 0 0 30px #e60073, 0 0 40px #e60073, 0 0 50px #e60073, 0 0 60px #e60073, 0 0 70px #e60073;' class='center maptext '>[name]"}
		p.client.mouseovertext.movethis(PM)
		p.client.screen |= p.client.mouseovertext
	return TRUE

/turf/open
	nomouseover = TRUE

/turf/open/handle_mouseover(location, control, params)
	var/mob/p = usr
	if(QDELETED(src))
		return FALSE
	if(p.client)
		var/atom/AT = get_turf(p.client.eye)
		if(!p.client.mouseovertext)
			p.client.genmouseobj()
			return FALSE
		if(!p.x || !p.y)
			return FALSE
		var/offset_x = 8 - (AT.x - x) - (p.client.pixel_x / world.icon_size)
		var/offset_y = 8 - (AT.y - y) - (p.client.pixel_y / world.icon_size)
		var/list/PM = list("screen-loc" = "[offset_x]:0,[offset_y]:0")
		p.client.mouseovertext.maptext_height = 32
		p.client.mouseovertext.maptext = {"<span style='font-size:8pt;font-family:"Pterra";color:#6b3f3f;text-shadow:0 0 10px #fff, 0 0 20px #fff, 0 0 30px #e60073, 0 0 40px #e60073, 0 0 50px #e60073, 0 0 60px #e60073, 0 0 70px #e60073;' class='center maptext '>[name]"}
		p.client.mouseovertext.movethis(PM)
		p.client.screen |= p.client.mouseovertext
	return TRUE

/mob/handle_mouseover(location,control,params)
	var/mob/p = usr
	if(QDELETED(src))
		return FALSE
	if(p.client)
		var/atom/AT = get_turf(p.client.eye)
		if(!p.client.mouseovertext)
			p.client.genmouseobj()
			return FALSE
		if(isliving(p))
			var/mob/living/L = p
			if(!L.can_see_cone(src))
				return FALSE
		if(alpha == 0)
			return FALSE
		if(!p.x || !p.y)
			return FALSE
		var/offset_x = 8 - (AT.x - x) - (p.client.pixel_x / world.icon_size)
		var/offset_y = 8 - (AT.y - y) - (p.client.pixel_y / world.icon_size)
		var/list/PM = list("screen-loc" = "[offset_x]:0,[offset_y]:0")
		var/list/mouseover_data = get_mouseover_data(p)
		if(!mouseover_data)
			return FALSE
		p.client.mouseovertext.maptext_height = mouseover_data["height"]
		p.client.mouseovertext.maptext = mouseover_data["text"]
		p.client.mouseovertext.movethis(PM, y_shift = mouseover_data["y_shift"])
		p.client.screen |= p.client.mouseovertext
	return TRUE

/mob/proc/get_mouseover_data(mob/viewer)
	return list(
		"height" = 32,
		"text" = {"<span style='font-size:8pt;font-family:"Pterra";color:#c1aaaa;text-shadow:0 0 10px #fff, 0 0 20px #fff, 0 0 30px #e60073, 0 0 40px #e60073, 0 0 50px #e60073, 0 0 60px #e60073, 0 0 70px #e60073;' class='center maptext '>[name]"},
	)

/mob/living/carbon/human/get_mouseover_data(mob/viewer)
	// The viewer may know us by another name, such as the blind sensing a stranger's build, with no colour or role to give us away.
	var/perceived_name = name
	if(viewer && (SEND_SIGNAL(viewer, COMSIG_MOB_PERCEIVE_NAME, src, &perceived_name) & COMPONENT_NAME_PERCEIVED))
		var/list/stranger_data = ..()
		stranger_data["text"] = replacetextEx(stranger_data["text"], "[name]", perceived_name)
		return stranger_data

	var/mousecolor = "#c1aaaa"
	if(voice_color && !HAS_TRAIT(src, TRAIT_ANONYMOUS))
		if(name == real_name)
			mousecolor = "#[voice_color]"

	if(viewer?.client?.prefs?.read_preference(/datum/preference/toggle/show_mouseover_role) && get_face_name(""))
		var/role_text = get_mouseover_role_title()
		if(role_text)
			return list(
				"height" = 44,
				"y_shift" = 3,
				"text" = "<span style='font-size:8pt;font-family:\"Pterra\";color:[mousecolor];text-shadow:0 0 10px #fff,0 0 20px #fff,0 0 30px #e60073,0 0 40px #e60073,0 0 50px #e60073,0 0 60px #e60073,0 0 70px #e60073;display:block;text-align:center;' class='center maptext '>[name]</span><span style='font-size:6pt;font-family:\"Pterra\";color:#c1aaaa;text-shadow:0 0 10px #000,0 0 10px #000,0 0 10px #000;display:block;text-align:center;'>[role_text]</span>",
			)

	var/list/mouseover_data = ..()
	mouseover_data["text"] = replacetext(mouseover_data["text"], "color:#c1aaaa", "color:[mousecolor]")
	return mouseover_data

/mob/proc/get_mouseover_role_title()
	var/used_title = get_role_title()
	return used_title || mind?.assigned_role || job

/mob/living/carbon/human/get_mouseover_role_title()
	if(!migrant_type && job)
		var/datum/job/J = SSjob.GetJob(job)
		if(!J || J.wanderer_examine)
			return "Wanderer"
		if(J.lowlife_examine)
			return "Lowlife"
	return ..()

/atom/movable/screen
	nomouseover = TRUE

/atom/movable/screen/movable/mouseover
	name = ""
	icon = 'icons/mouseover.dmi'
	icon_state = "mouseover"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	layer = ABOVE_HUD_LAYER+3
	plane = HUD_PLANE + 1

/atom/movable/screen/movable/mouseover/maptext
	name = ""
	icon = null
	icon_state = null
	maptext = "MOUSEOVER"
	maptext_width = 96
	alpha = 150

/// Moves the hover text to the screen-loc in PM, keeping its whole text box inside the view and the HUD to its left so the map doesn't rescale. Set maptext_height first.
/atom/movable/screen/movable/mouseover/proc/movethis(list/PM, hudobj = FALSE, y_shift = 0)
	if(locked) //no! I am locked! begone!
		return

	//No screen-loc information? abort.
	if(!PM || !PM["screen-loc"])
//		testing("Can't find parameters for that mouseover.")
		return

	//Split screen-loc up into X+Pixel_X and Y+Pixel_Y
	var/list/screen_loc_params = splittext(PM["screen-loc"], ",")

	//Split X+Pixel_X up into list(X, Pixel_X)
	var/list/screen_loc_X = splittext(screen_loc_params[1],":")

	if(length(screen_loc_X) != 2)
		return

	//Split Y+Pixel_Y up into list(Y, Pixel_Y)
	var/list/screen_loc_Y = splittext(screen_loc_params[2],":")

	//Normalise Pixel Values (So the object drops at the center of the mouse, not 16 pixels off)
	var/pix_X = text2num(screen_loc_X[2])
	var/pix_Y = text2num(screen_loc_Y[2])

	maptext_y = 28 + y_shift
	if(hudobj)
		maptext_x = -48
		pix_Y = 0
	else
		maptext_x = -32

	var/list/view_size = view_to_pixels(usr.client.view)
	pix_X += (text2num(screen_loc_X[1]) - 1) * ICON_SIZE_X
	pix_Y += (text2num(screen_loc_Y[1]) - 1) * ICON_SIZE_Y
	pix_X = clamp(round(pix_X, 1), -5 * ICON_SIZE_X - maptext_x, view_size[1] - maptext_width - maptext_x)
	pix_Y = clamp(round(pix_Y, 1), 0, view_size[2] - maptext_height - maptext_y)

	screen_loc = "1:[pix_X],1:[pix_Y]"

	moved = screen_loc

/client/proc/genmouseobj()
	mouseovertext = new /atom/movable/screen/movable/mouseover/maptext
	mouseoverbox = new /atom/movable/screen/movable/mouseover
	//var/datum/asset/stuff = get_asset_datum(/datum/asset/simple/roguefonts)
	//stuff.send(src)
