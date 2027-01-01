/obj/structure/bearpelt
	name = "Bearpelt"
	desc = "The hide of a slain bear. Once a terror of the woods; now it decorates the floor."
	icon = 'icons/turf/floors/bear.dmi'
	icon_state = "bear"
	density = FALSE
	anchored = TRUE
	plane = -8

/obj/structure/foxpelt
	name = "Venardpelt"
	desc = "A hide of a slain venard."
	icon = 'icons/turf/floors/animal_rugs.dmi'
	icon_state = "fox"
	density = FALSE
	anchored = TRUE
	plane = -8

/obj/structure/bobcatpelt
	name = "Lynxpelt"
	desc = "A hide of a slain lynx."
	icon = 'icons/turf/floors/animal_rugs.dmi'
	icon_state = "bobcat"
	density = FALSE
	anchored = TRUE
	plane = -8

/////item carpets

/// A carpet laid over the floor that joins up with matching carpets next to it.
/obj/structure/carpet
	name = "carpet"
	desc = "A length of soft carpet laid over the floor."
	icon = 'icons/obj/smooth_structures/carpet_navy.dmi'
	icon_state = "carpet_navy"
	density = FALSE
	anchored = TRUE
	plane = FLOOR_PLANE
	smooth = SMOOTH_TRUE
	resistance_flags = FLAMMABLE
	max_integrity = 100

/obj/structure/carpet/Destroy()
	var/turf/old_turf = get_turf(src)
	. = ..()
	if(old_turf)
		queue_smooth_neighbors(old_turf)

/obj/structure/carpet/navy
	name = "navy carpet"
	desc = "A length of deep navy carpet trimmed with pale thread."
	icon = 'icons/obj/smooth_structures/carpet_navy.dmi'
	icon_state = "carpet_navy"
	canSmoothWith = list(/obj/structure/carpet/navy)

