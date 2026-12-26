/datum/action/cooldown/spell/lesser_repulse
	name = "Lesser Repulse"
	desc = "Release a lesser wave of force that throws everyone adjacent to you back 3 tiles and knocks them off their feet. Has no effect on mindless creatures or anyone in combat mode."
	button_icon = 'icons/mob/actions/roguespells.dmi'
	button_icon_state = "repulse"
	sound = 'sound/magic/repulse.ogg'
	spell_color = GLOW_COLOR_DISPLACEMENT
	glow_intensity = GLOW_INTENSITY_MEDIUM

	click_to_activate = FALSE
	self_cast_possible = TRUE

	primary_resource_type = SPELL_COST_STAMINA
	primary_resource_cost = 50

	invocations = list("Obmolior!")
	invocation_type = INVOCATION_SHOUT

	charge_required = TRUE
	weapon_cast_penalized = TRUE
	charge_time = CHARGETIME_POKE
	hold_drain = 1
	charge_slowdown = CHARGING_SLOWDOWN_MEDIUM
	charge_sound = 'sound/magic/charging.ogg'
	cooldown_time = 35 SECONDS

	associated_skill = /datum/skill/magic/arcane
	spell_tier = 2
	spell_impact_intensity = SPELL_IMPACT_NONE

	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN

/datum/action/cooldown/spell/lesser_repulse/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/H = owner
	if(!istype(H))
		return FALSE

	var/list/caught = list()
	for(var/turf/T in view(1, H))
		new /obj/effect/temp_visual/kinetic_blast(T)
		for(var/mob/living/L in T)
			if(L == H || !L.ckey || L.anchored || L.cmode || L.anti_magic_check())
				continue
			caught += L

	for(var/mob/living/L in caught)
		L.set_resting(TRUE, TRUE)
		if(get_turf(L) == get_turf(H))
			to_chat(L, span_danger("You're slammed into the floor by [H]!"))
			continue
		new /obj/effect/temp_visual/gravpush(get_turf(L), get_dir(H, L))
		to_chat(L, span_danger("You're thrown back by [H]!"))
		L.safe_throw_at(get_edge_target_turf(H, get_dir(H, L)), 3, 1, H, force = MOVE_FORCE_EXTREMELY_STRONG)
	return TRUE
