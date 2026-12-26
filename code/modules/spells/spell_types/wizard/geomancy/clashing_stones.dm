/datum/action/cooldown/spell/clashing_stones
	button_icon = 'icons/mob/actions/mage_geomancy.dmi'
	name = "Clashing Stones"
	expose_caster_on_deflect = FALSE
	desc = "Raise two boulders at the ends of a 5-tile line, perpendicular to your facing. \
	After a 1-second telegraph, they slam together, dragging anyone between them to the center and crushing them. You are unaffected."
	button_icon_state = "conjure_boulder"
	sound = 'sound/foley/stone_scrape.ogg'
	spell_color = GLOW_COLOR_EARTHEN
	glow_intensity = GLOW_INTENSITY_HIGH
	attunement_school = ASPECT_NAME_GEOMANCY

	click_to_activate = TRUE
	cast_range = SPELL_RANGE_GROUND
	self_cast_possible = TRUE

	primary_resource_type = SPELL_COST_STAMINA
	primary_resource_cost = SPELLCOST_MAJOR_AOE

	invocations = list("Collide, Terra!")
	invocation_type = INVOCATION_SHOUT

	charge_required = TRUE
	weapon_cast_penalized = TRUE
	charge_time = CHARGETIME_MINOR
	charge_swingdelay_type = SWINGDELAY_PENALTY
	hold_drain = 1
	charge_slowdown = CHARGING_SLOWDOWN_MEDIUM
	charge_sound = 'sound/magic/charging_fire.ogg'
	cooldown_time = 20 SECONDS

	associated_skill = /datum/skill/magic/arcane
	spell_tier = 2
	spell_impact_intensity = SPELL_IMPACT_HIGH

	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z

	displayed_damage = 70
	var/crush_damage = 70
	var/arm_length = 2
	var/telegraph_time = 1 SECONDS

/datum/action/cooldown/spell/clashing_stones/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/H = owner
	if(!istype(H))
		return FALSE
	var/turf/center = get_turf(cast_on)
	if(!center || center.density)
		return FALSE
	if(!(center in get_hear(cast_range, get_turf(H))))
		to_chat(H, span_warning("I can't cast where I can't see!"))
		return FALSE

	new /obj/effect/temp_visual/telegraph/geomancy(center, telegraph_time)
	var/list/rocks = list()
	for(var/dir in ((H.dir & (NORTH|SOUTH)) ? list(WEST, EAST) : list(NORTH, SOUTH)))
		var/turf/end = center
		for(var/i in 1 to arm_length)
			var/turf/next = get_step(end, dir)
			if(!next || next.density)
				break
			end = next
			new /obj/effect/temp_visual/telegraph/geomancy(end, telegraph_time)
		rocks += new /obj/effect/ramstam_boulder(end)

	playsound(center, 'sound/combat/hits/onstone/wallhit.ogg', 80, TRUE)
	addtimer(CALLBACK(src, PROC_REF(slam), center, rocks, H), telegraph_time)
	return TRUE

/datum/action/cooldown/spell/clashing_stones/proc/slam(turf/center, list/rocks, mob/living/carbon/human/H)
	var/list/checked = list(H)
	var/list/caught = list()
	for(var/i in 1 to arm_length)
		for(var/obj/effect/rock in rocks)
			if(rock.loc == center)
				continue
			for(var/mob/living/L in rock.loc)
				if(!can_crush(L, checked))
					continue
				caught += L
				L.safe_throw_at(center, get_dist(L, center), 4, H, force = MOVE_FORCE_STRONG)
			rock.forceMove(get_step_towards(rock, center))
		sleep(1)

	for(var/mob/living/L in center)
		if(can_crush(L, checked))
			caught += L
	for(var/mob/living/L in caught)
		if(QDELETED(L))
			continue
		if(ishuman(L) && !QDELETED(H))
			if(arcyne_strike(H, L, null, crush_damage, H.zone_selected || BODY_ZONE_CHEST, BCLASS_BLUNT, \
				spell_name = name, damage_type = BRUTE, skip_animation = TRUE, armor_passthrough = 0.3) == ARCYNE_STRIKE_WARDED)
				continue
		else
			L.adjustBruteLoss(crush_damage)
		L.Knockdown(0.5 SECONDS)
	for(var/obj/structure/S in center)
		S.take_damage_from(H, crush_damage * 2, BRUTE, "blunt", cause = "with [name]")

	playsound(center, 'sound/combat/hits/onstone/stonedeath.ogg', 100, TRUE, 5)
	new /obj/effect/temp_visual/kinetic_blast(center)
	new /obj/effect/temp_visual/spell_impact(center, spell_color, spell_impact_intensity)
	QDEL_LIST(rocks)

/datum/action/cooldown/spell/clashing_stones/proc/can_crush(mob/living/L, list/checked)
	if(L in checked)
		return FALSE
	checked += L
	if(L.anti_magic_check())
		L.visible_message(span_warning("The stones crumble around [L]!"))
		playsound(get_turf(L), 'sound/magic/magic_nulled.ogg', 100)
		return FALSE
	if(spell_guard_check(L, TRUE))
		L.visible_message(span_warning("[L] braces against the stones!"))
		return FALSE
	return TRUE
