/datum/action/cooldown/spell/projectile/frostbolt
	button_icon = 'icons/mob/actions/roguespells.dmi'
	name = "Frost Bolt"
	desc = "Fire a fast bolt of frost that burns the target and applies a stack of frost. \
	Toggle arc mode (Shift+G) while the spell is active to lob it over obstacles at reduced damage."
	button_icon_state = "ice_shard"
	sound = 'sound/spellbooks/icicle.ogg'
	spell_color = GLOW_COLOR_ICE
	glow_intensity = GLOW_INTENSITY_LOW

	projectile_type = /obj/projectile/magic/frostbolt/spell
	projectile_type_arc = /obj/projectile/magic/frostbolt/spell/arc
	cast_range = SPELL_RANGE_PROJECTILE

	primary_resource_type = SPELL_COST_STAMINA
	primary_resource_cost = SPELLCOST_MINOR_PROJECTILE

	invocations = list("Sagitta Glaciei!")
	invocation_type = INVOCATION_SHOUT

	charge_required = TRUE
	charge_swingdelay_type = SWINGDELAY_NORMAL
	weapon_cast_penalized = TRUE
	charge_time = CHARGETIME_POKE
	hold_drain = 1
	charge_slowdown = CHARGING_SLOWDOWN_SMALL
	charge_sound = 'sound/magic/charging.ogg'
	cooldown_time = 5.5 SECONDS
	attunement_school = ASPECT_NAME_CRYOMANCY

	associated_skill = /datum/skill/magic/arcane
	spell_tier = 2
	spell_impact_intensity = SPELL_IMPACT_LOW

	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN

/obj/projectile/magic/frostbolt/spell
	damage = 40

/obj/projectile/magic/frostbolt/spell/arc
	name = "arced frost bolt"
	damage = 30
	arcshot = TRUE
