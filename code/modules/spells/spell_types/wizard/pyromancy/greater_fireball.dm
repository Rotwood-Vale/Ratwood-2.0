/datum/action/cooldown/spell/projectile/greater_fireball
	button_icon = 'icons/mob/actions/mage_pyromancy.dmi'
	name = "Greater Fireball"
	desc = "Hurl a slow, massive fireball that deals heavy burn damage and explodes on impact, setting the target alight and applying 2 stacks of scorched on a direct hit. \
	You cannot move while charging it."
	button_icon_state = "greater_fireball"
	sound = 'sound/magic/fireball.ogg'
	spell_color = GLOW_COLOR_FIRE
	glow_intensity = GLOW_INTENSITY_VERY_HIGH
	attunement_school = ASPECT_NAME_PYROMANCY

	projectile_type = /obj/projectile/magic/aoe/fireball/greater
	cast_range = SPELL_RANGE_PROJECTILE
	spell_impact_intensity = SPELL_IMPACT_HIGH

	primary_resource_type = SPELL_COST_STAMINA
	primary_resource_cost = SPELLCOST_SUPER_PROJECTILE

	invocations = list("Maior Sphaera Ignis!")
	invocation_type = INVOCATION_SHOUT

	charge_required = TRUE
	weapon_cast_penalized = TRUE
	charge_time = CHARGETIME_MAJOR
	charge_swingdelay_type = SWINGDELAY_PENALTY
	hold_drain = 1
	charge_slowdown = CHARGING_SLOWDOWN_HEAVY
	charge_sound = 'sound/magic/charging_fire.ogg'
	cooldown_time = 20 SECONDS

	associated_skill = /datum/skill/magic/arcane
	spell_tier = 4

	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_NO_MOVE

/datum/action/cooldown/spell/projectile/greater_fireball/get_spell_statistics(mob/living/user)
	var/list/stats = ..()
	stats += span_info("Scorched: 2 stacks on direct hit")
	return stats

/obj/projectile/magic/aoe/fireball/greater
	name = "greater fireball"
	expose_caster_on_deflect = TRUE
	speed = MAGE_PROJ_VERY_SLOW
	exp_heavy = 0
	exp_light = 1
	exp_flash = 2
	exp_fire = 2
	damage = 90
	damage_type = BURN
	woundclass = BCLASS_BURN
	nodamage = FALSE
	flag = "fire"
	hitsound = 'sound/blank.ogg'
	aoe_range = 0

/obj/projectile/magic/aoe/fireball/greater/on_hit(target, blocked = FALSE)
	if(ismob(target))
		var/mob/living/M = target
		if(M.anti_magic_check())
			visible_message(span_warning("[src] fizzles on contact with [target]!"))
			playsound(get_turf(target), 'sound/magic/magic_nulled.ogg', 100)
			qdel(src)
			return BULLET_ACT_BLOCK
	. = ..()
	if(!isliving(target))
		return
	var/mob/living/L = target
	L.adjust_fire_stacks(2)
	if(blocked < 100 && !out_of_effective_range())
		apply_scorch_stack(L, 2, def_zone)
