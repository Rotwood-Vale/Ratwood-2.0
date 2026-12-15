/datum/action/cooldown/spell/projectile/void_orb
	button_icon = 'icons/mob/actions/nocmiracles.dmi' //kinda looks like an orb lol
	name = "Void Orb"
	desc = "Fire a slow orb of void that passes through up to 2 people, dealing heavy damage and exposing them."
	button_icon_state = "noc_sight"
	sound = 'sound/magic/soulshot.ogg'
	spell_color = GLOW_COLOR_ARCANE
	glow_intensity = GLOW_INTENSITY_HIGH
	attunement_school = ASPECT_NAME_TELOMANCY

	projectile_type = /obj/projectile/magic/void_orb
	cast_range = SPELL_RANGE_PROJECTILE

	primary_resource_type = SPELL_COST_STAMINA
	primary_resource_cost = SPELLCOST_MAJOR_AOE

	invocations = list("Scintilla Magistra!")
	invocation_type = INVOCATION_SHOUT

	charge_required = TRUE
	weapon_cast_penalized = TRUE
	charge_time = CHARGETIME_MINOR
	charge_swingdelay_type = SWINGDELAY_PENALTY
	hold_drain = 1
	charge_slowdown = CHARGING_SLOWDOWN_SMALL
	charge_sound = 'sound/magic/charging.ogg'
	cooldown_time = 20 SECONDS

	associated_skill = /datum/skill/magic/arcane
	spell_tier = 3
	spell_impact_intensity = SPELL_IMPACT_MEDIUM

	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN

/datum/action/cooldown/spell/projectile/void_orb/get_spell_statistics(mob/living/user)
	var/list/stats = ..()
	stats += span_info("Hits up to 2 creatures and leaves each exposed for 6s. Punches through the armor of marked targets, consuming the mark.")
	return stats

/obj/projectile/magic/void_orb
	name = "void orb"
	icon = 'icons/obj/magic_projectiles.dmi'
	icon_state = "seeker_orb"
	color = "#9400D3"
	damage = 100
	damage_type = BRUTE
	nodamage = FALSE
	woundclass = BCLASS_PIERCE
	flag = "piercing"
	range = SPELL_RANGE_PROJECTILE
	speed = 2
	movement_type = UNSTOPPABLE
	guard_deflectable = TRUE
	expose_caster_on_deflect = FALSE
	hitsound = 'sound/magic/obeliskbeam.ogg'
	light_color = "#9400D3"
	light_outer_range = 3
	light_power = 2
	spell_impact_intensity = SPELL_IMPACT_MEDIUM
	var/hits = 0
	var/max_hits = 2

/obj/projectile/magic/void_orb/Initialize(mapload)
	. = ..()
	transform = transform.Scale(1.75)

/obj/projectile/magic/void_orb/prehit(atom/target)
	var/mob/living/L = target
	armor_penetration = (istype(L) && L.has_status_effect(/datum/status_effect/debuff/seeker_marked)) ? PEN_HEAVY : PEN_NONE
	return ..()

/obj/projectile/magic/void_orb/on_hit(atom/target, blocked = FALSE)
	if(!ismob(target))
		. = ..()
		qdel(src)
		return . || BULLET_ACT_HIT
	var/mob/living/M = target
	if(M.anti_magic_check())
		M.visible_message(span_warning("[src] passes harmlessly through [M]!"))
		playsound(get_turf(M), 'sound/magic/magic_nulled.ogg', 100)
		return BULLET_ACT_BLOCK
	. = ..()
	if(isliving(M) && M != firer)
		M.apply_status_effect(/datum/status_effect/debuff/exposed, 6 SECONDS)
		M.remove_status_effect(/datum/status_effect/debuff/seeker_marked)
	hits++
	if(hits >= max_hits)
		temporary_unstoppable_movement = FALSE
		movement_type &= ~UNSTOPPABLE
