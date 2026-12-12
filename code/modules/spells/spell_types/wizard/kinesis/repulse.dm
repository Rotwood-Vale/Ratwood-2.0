/datum/action/cooldown/spell/projectile/repulse
	button_icon = 'icons/mob/actions/mage_kinesis.dmi'
	name = "Repulse"
	desc = "PH"
	button_icon_state = "repel"
	sound = 'sound/magic/repulse.ogg'
	spell_color = GLOW_COLOR_KINESIS
	glow_intensity = GLOW_INTENSITY_MEDIUM
	attunement_school = ASPECT_NAME_KINESIS

	projectile_type = /obj/projectile/magic/repulse
	cast_range = SPELL_RANGE_PROJECTILE

	primary_resource_type = SPELL_COST_STAMINA
	primary_resource_cost = SPELLCOST_MINOR_PROJECTILE

	invocations = list("Repello!")
	invocation_type = INVOCATION_SHOUT

	charge_required = TRUE
	charge_swingdelay_type = SWINGDELAY_NORMAL
	weapon_cast_penalized = TRUE
	charge_time = CHARGETIME_POKE
	hold_drain = 1
	charge_slowdown = CHARGING_SLOWDOWN_SMALL
	charge_sound = 'sound/magic/charging.ogg'
	cooldown_time = 12 SECONDS

	associated_skill = /datum/skill/magic/arcane
	spell_tier = 2
	spell_impact_intensity = SPELL_IMPACT_MEDIUM

	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN

/datum/action/cooldown/spell/projectile/repulse/get_spell_statistics(mob/living/user)
	var/list/stats = ..()
	stats += span_info("Push: 3 tiles. Slamming into an obstacle deals 30 damage and knocks down for 1 second.")
	return stats

/obj/projectile/magic/repulse
	name = "repulsing force"
	icon = 'icons/effects/effects.dmi'
	icon_state = "curseblob"
	damage = 0
	nodamage = TRUE
	damage_type = BRUTE
	flag = "blunt"
	range = SPELL_RANGE_PROJECTILE
	speed = MAGE_PROJ_FAST
	var/push_dist = 3

/obj/projectile/magic/repulse/on_hit(target, blocked = FALSE)
	if(ismob(target))
		var/mob/M = target
		if(M.anti_magic_check())
			visible_message(span_warning("[src] fizzles on contact with \the [target]!"))
			playsound(get_turf(target), 'sound/magic/magic_nulled.ogg', 100)
			qdel(src)
			return BULLET_ACT_BLOCK
	. = ..()
	if(isliving(target) && target != firer && blocked < 100)
		var/turf/origin = get_turf(firer) || starting
		var/push_dir = get_dir(origin, get_turf(target)) || dir
		kinesis_shove(firer, target, push_dir, push_dist)
