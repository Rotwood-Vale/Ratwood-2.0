/obj/structure/vampire/scryingorb // Method of spying on the town
	name = "Eye of Night"
	icon_state = "scrying"

/obj/structure/vampire/scryingorb/attack_hand(mob/living/carbon/human/user)
	if(user?.mind.has_antag_datum(/datum/antagonist/vampire/lord))
		user.visible_message("<font color='red'>[user]'s eyes turn dark red, as they channel the [src]</font>", "<font color='red'>I begin to channel my consciousness into a Predator's Eye.</font>")
		if(do_after(user, 6 SECONDS, src))
			user.scry(can_reenter_corpse = 1, force_respawn = FALSE)
	else
		to_chat(user, span_warning("I don't have the power to use this!"))

/mob/dead/observer/rogue/arcaneeye
	sight = 0
	see_in_dark = 2
	invisibility = INVISIBILITY_OBSERVER
	see_invisible = SEE_INVISIBLE_OBSERVER

	misting = 0
	var/mob/living/carbon/human/vampirelord = null
	icon_state = "arcaneeye"
	draw_icon = FALSE
	hud_type = /datum/hud/eye

/mob/dead/observer/rogue/arcaneeye/proc/scry_tele()
	set category = "RoleUnique.Arcane Eye"
	set name = "Teleport"
	set desc= "Teleport to a location"
	set hidden = 0

	if(!isobserver(usr))
		to_chat(usr, span_warning("You're not an Eye!"))
		return
	var/list/filtered = list()
	for(var/V in GLOB.sortedAreas)
		var/area/A = V
		if(!A.hidden)
			filtered += A
	var/area/thearea  = input("Area to jump to", "BOOYEA") as null|anything in filtered

	if(!thearea)
		return

	var/list/L = list()
	for(var/turf/T in get_area_turfs(thearea.type))
		L+=T

	if(!L || !L.len)
		to_chat(usr, span_warning("No area available."))
		return

	usr.forceMove(pick(L))

/mob/dead/observer/rogue/arcaneeye/Initialize(mapload)
	. = ..()
	set_invisibility(GLOB.observer_default_invisibility)
	add_verb(src, list(
		/mob/dead/observer/rogue/arcaneeye/proc/scry_tele,
		/mob/dead/observer/rogue/arcaneeye/proc/cancel_scry,
		/mob/dead/observer/rogue/arcaneeye/proc/eye_down,
		/mob/dead/observer/rogue/arcaneeye/proc/eye_up,
		/mob/dead/observer/rogue/arcaneeye/proc/vampire_telepathy))
	name = "Arcane Eye"
	grant_all_languages()

/mob/dead/observer/rogue/arcaneeye/proc/cancel_scry()
	set category = "RoleUnique.Arcane Eye"
	set name = "Cancel Eye"
	set desc= "Return to Body"

	if(vampirelord)
		vampirelord.ckey = ckey
		qdel(src)
	else
		to_chat(src, "My body has been destroyed! I'm trapped!")

/mob/dead/observer/rogue/arcaneeye/Crossed(mob/living/L)
	if(istype(L, /mob/living/carbon/human))
		var/mob/living/carbon/human/V = L
		var/holyskill = V.get_skill_level(/datum/skill/magic/holy)
		var/magicskill = V.get_skill_level(/datum/skill/magic/arcane)
		if(magicskill >= 2)
			to_chat(V, "<font color='red'>An ancient and unusual magic looms in the air around you.</font>")
			return
		if(holyskill >= 2)
			to_chat(V, "<font color='red'>An ancient and unholy magic looms in the air around you.</font>")
			return
		if(prob(20))
			to_chat(V, "<font color='red'>You feel like someone is watching you, or something.</font>")
			return

/mob/dead/observer/rogue/arcaneeye/proc/vampire_telepathy()
	set name = "Telepathy"
	set category = "RoleUnique.Arcane Eye"

	var/msg = sanitize(input("Send a message.", "Command") as text|null)
	if(!msg)
		return
	for(var/datum/mind/V in SSmapping.retainer.vampires)
		to_chat(V, span_boldnotice("A message from [src.real_name]:[msg]"))
	for(var/datum/mind/D in SSmapping.retainer.death_knights)
		to_chat(D, span_boldnotice("A message from [src.real_name]:[msg]"))
	for(var/mob/dead/observer/rogue/arcaneeye/A in GLOB.mob_list)
		to_chat(A, span_boldnotice("A message from [src.real_name]:[msg]"))

/mob/dead/observer/rogue/arcaneeye/proc/eye_up()
	set category = "RoleUnique.Arcane Eye"
	set name = "Move Up"

	if(zMove(UP, TRUE))
		to_chat(src, span_notice("I move upwards."))

/mob/dead/observer/rogue/arcaneeye/proc/eye_down()
	set category = "RoleUnique.Arcane Eye"
	set name = "Move Down"

	if(zMove(DOWN, TRUE))
		to_chat(src, span_notice("I move down."))

/mob/dead/observer/rogue/arcaneeye/Move(NewLoc, direct)
	if(world.time < next_gmove)
		return
	next_gmove = world.time + 3

	if(updatedir)
		setDir(direct)//only update dir if we actually need it, so overlays won't spin on base sprites that don't have directions of their own
	var/oldloc = loc

	if(NewLoc)
		forceMove(NewLoc)
	else
		forceMove(get_turf(src))  //Get out of closets and such as a ghost
		if((direct & NORTH) && y < world.maxy)
			y++
		else if((direct & SOUTH) && y > 1)
			y--
		if((direct & EAST) && x < world.maxx)
			x++
		else if((direct & WEST) && x > 1)
			x--

	Moved(oldloc, direct)

/mob/proc/scry(can_reenter_corpse = 1, force_respawn = FALSE, drawskip)
	stop_sound_channel(CHANNEL_HEARTBEAT) //Stop heartbeat sounds because You Are A Ghost Now
	var/mob/dead/observer/rogue/arcaneeye/eye = new(src)	// Transfer safety to observer spawning proc.
	SStgui.on_transfer(src, eye) // Transfer NanoUIs.
	eye.can_reenter_corpse = can_reenter_corpse
	eye.vampirelord = src
	eye.ghostize_time = world.time
	eye.key = key
	return eye

/mob/dead/observer/eye/arcane
	icon_state = "arcaneeye"
	see_in_dark = 2
	hud_type = /datum/hud/eye
	var/limited_scry = FALSE
	var/turf/scry_center_turf
	var/scry_range = 2
	var/list/scry_verbs = list(/mob/dead/observer/eye/arcane/proc/cancel_scry)

/mob/dead/observer/eye/arcane/Initialize(mapload)
	. = ..()
	if(length(scry_verbs))
		add_verb(src, scry_verbs)
	name = "Arcane Eye"

/mob/dead/observer/eye/arcane/Move(NewLoc, direct)
	if(scry_center_turf && limited_scry)
		var/turf/destination = NewLoc ? get_turf(NewLoc) : get_step(src, direct)
		if(destination && get_dist(destination, scry_center_turf) > scry_range)
			to_chat(src, span_warning("The vision's power binds you to this area!"))
			return FALSE
	return ..()

/mob/dead/observer/eye/arcane/proc/cancel_scry()
	set category = "RoleUnique.Arcane Eye"
	set name = "Cancel Eye"
	set desc = "Return to Body"

	if(reenter_corpse())
		qdel(src)

/mob/dead/observer/eye/arcane/abyssor
	limited_scry = TRUE

/mob/dead/observer/eye/arcane/beach
	name = "Abyssal Inundation Eye"
	var/obj/structure/roguemachine/dream_pool/source_pool
	scry_verbs = list(/mob/dead/observer/eye/arcane/proc/cancel_scry)

/mob/dead/observer/eye/arcane/beach/Initialize(mapload)
	. = ..()
	add_verb(src, list(/mob/dead/observer/eye/arcane/beach/proc/unleash_inundation))

/mob/dead/observer/eye/arcane/beach/Move(NewLoc, direct)
	var/turf/destination = NewLoc ? get_turf(NewLoc) : get_step(src, direct)
	if(destination)
		var/area/current_area = get_area(destination)
		var/static/list/allowed_areas = list(
			/area/rogue/outdoors/beach,
			/area/rogue/outdoors/beach/north,
			/area/rogue/outdoors/beach/south
		)
		if(!current_area || !(current_area.type in allowed_areas))
			to_chat(src, span_warning("The abyssal pool binds your sight to the beach!"))
			return FALSE
	return ..()

/mob/dead/observer/eye/arcane/beach/proc/unleash_inundation()
	set category = "RoleUnique.Arcane Eye"
	set name = "Unleash Inundation"
	set desc = "Crash a tidal wave onto the water tile you are currently viewing."
	set hidden = 0

	if(!isobserver(usr))
		to_chat(usr, span_warning("You're not an Eye!"))
		return

	var/turf/target_turf = get_turf(src)
	if(!istype(target_turf, /turf/open/water/ocean))
		to_chat(src, span_warning("You must unleash the wave onto a water tile!"))
		return

	var/non_water_count = 0
	var/list/landing_spots = list()
	for(var/turf/T in range(5, target_turf))
		if(!istype(T, /turf/open/water/ocean))
			non_water_count++
			if(!T.density)
				landing_spots += T

	if(non_water_count < 5)
		to_chat(src, span_warning("This location lacks enough dry shoreline nearby!"))
		return

	if(!length(landing_spots))
		landing_spots += target_turf

	if(!source_pool || QDELETED(source_pool))
		cancel_scry()
		return

	var/list/mob/living/travelers = list()
	for(var/mob/living/M in range(2, source_pool))
		if(M.stat != DEAD)
			travelers += M

	for(var/mob/living/M in travelers)
		var/turf/landing_turf = pick(landing_spots)
		if(do_teleport(M, landing_turf))
			M.setDir(pick(NORTH, SOUTH, EAST, WEST, NORTHEAST, NORTHWEST, SOUTHEAST, SOUTHWEST))
			M.Knockdown(40)
			if(ishuman(M))
				M.apply_status_effect(/datum/status_effect/debuff/waterlogged)
			to_chat(M, span_purple("A terrifying, dark tidal wave pulls you into the pool vortex and forcefully slams you onto the shore!"))

	var/total_spawns = 5 + round(length(travelers) * 0.75)
	addtimer(CALLBACK(source_pool, TYPE_PROC_REF(/obj/structure/roguemachine/dream_pool, spawn_deep_one_wave), total_spawns, landing_spots), 4 SECONDS)
	cancel_scry()
