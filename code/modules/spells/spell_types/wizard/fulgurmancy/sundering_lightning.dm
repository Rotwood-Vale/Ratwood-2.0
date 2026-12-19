/datum/action/cooldown/spell/sundering_lightning
	button_icon = 'icons/mob/actions/roguespells.dmi'
	name = "Sundering Lightning"
	desc = "Call down a lightning storm over a 9x9 area. After 3 seconds, warnings spread outward from the center until every tile is marked. \
	Lightning strikes each tile 1.5 seconds after it is marked. You are not immune to your own lightning, and cannot move while charging it."
	button_icon_state = "lightning_sunder"
	sound = null
	spell_color = GLOW_COLOR_LIGHTNING
	glow_intensity = GLOW_INTENSITY_HIGH
	attunement_school = ASPECT_NAME_FULGURMANCY

	click_to_activate = TRUE
	cast_range = 4

	primary_resource_type = SPELL_COST_STAMINA
	primary_resource_cost = 50

	invocations = list("Tempestas, Descende!")
	invocation_type = INVOCATION_SHOUT

	charge_required = TRUE
	weapon_cast_penalized = TRUE
	charge_time = 5 SECONDS
	hold_drain = 1
	charge_slowdown = CHARGING_SLOWDOWN_MEDIUM
	charge_sound = 'sound/magic/charging.ogg'
	cooldown_time = 30 SECONDS

	associated_skill = /datum/skill/magic/arcane
	spell_tier = 4
	spell_impact_intensity = SPELL_IMPACT_HIGH

	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z | SPELL_REQUIRES_NO_MOVE

	var/storm_radius = 4
	var/strike_damage = 65
	displayed_damage = 65

/datum/action/cooldown/spell/sundering_lightning/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/H = owner
	if(!istype(H))
		return FALSE
	var/turf/centerpoint = get_turf(cast_on)
	if(!centerpoint)
		return FALSE
	if(!(centerpoint in get_hear(cast_range, get_turf(H))))
		to_chat(H, span_warning("I can't cast where I can't see!"))
		return FALSE
	playsound(centerpoint, 'sound/weather/rain/thunder_1.ogg', 80, TRUE)
	centerpoint.visible_message(span_boldwarning("The air feels crackling and charged!"))
	log_combat(H, centerpoint, "cast Sundering Lightning at")
	INVOKE_ASYNC(src, PROC_REF(create_lightning), centerpoint)
	return TRUE

/datum/action/cooldown/spell/sundering_lightning/proc/create_lightning(turf/targetturf)
	sleep(3 SECONDS)
	if(QDELETED(src) || !targetturf)
		return
	var/last_dist = 0
	for(var/turf/T as anything in spiral_range_turfs(storm_radius, targetturf))
		if(!T)
			continue
		var/dist = get_dist(targetturf, T)
		if(dist > last_dist)
			last_dist = dist
			sleep(2 + min(storm_radius - last_dist, 12) * 0.5)
			if(QDELETED(src))
				return
		new /obj/effect/temp_visual/telegraph/targetlightning(T)
		addtimer(CALLBACK(src, PROC_REF(lightning_strike), T), 15)

/datum/action/cooldown/spell/sundering_lightning/proc/lightning_strike(turf/T)
	playsound(T, 'sound/magic/lightning.ogg', 80, TRUE)
	new /obj/effect/temp_visual/lightning(T)
	for(var/mob/living/L in T.contents)
		if(L.anti_magic_check())
			continue
		if(spell_guard_check(L, TRUE))
			L.visible_message(span_warning("[L] weathers the lightning strike!"))
			continue
		L.electrocute_act(strike_damage, src)
		to_chat(L, span_userdanger("You're hit by lightning!!!"))
		new /obj/effect/temp_visual/spell_impact(get_turf(L), spell_color, spell_impact_intensity)

/obj/effect/temp_visual/lightning
	icon = 'icons/effects/32x96.dmi'
	icon_state = "lightning"
	name = "lightningbolt"
	desc = "ZAPP!!"
	layer = FLY_LAYER
	plane = GAME_PLANE_UPPER
	randomdir = FALSE
	duration = 7

/obj/effect/temp_visual/telegraph/targetlightning
	light_color = GLOW_COLOR_LIGHTNING
	light_outer_range = 2
	duration = 15
