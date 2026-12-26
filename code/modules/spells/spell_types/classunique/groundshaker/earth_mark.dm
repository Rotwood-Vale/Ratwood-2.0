/datum/action/cooldown/spell/groundshaker/earth_mark
	name = "Earth Mark"
	desc = "Mark allies to prevent massive friendly fire."
	button_icon_state = "boulder_strike"
	invocations = list("Frater.")
	invocation_type = INVOCATION_WHISPER
	click_to_activate = TRUE
	self_cast_possible = FALSE
	cast_range = 7
	primary_resource_cost = SPELLCOST_CANTRIP
	cooldown_time = 2 SECONDS

/datum/action/cooldown/spell/groundshaker/earth_mark/is_valid_target(atom/cast_on)
	if(!isliving(cast_on) || cast_on == owner)
		return FALSE
	return TRUE

/datum/action/cooldown/spell/groundshaker/earth_mark/cast(atom/cast_on)
	. = ..()
	var/mob/living/caster = owner
	var/mob/living/target = cast_on
	if(!istype(caster) || !istype(target))
		return FALSE
	var/datum/status_effect/earth_mark/existing = groundshaker_get_mark(caster, target)
	if(existing)
		qdel(existing)
		to_chat(caster, span_notice("The earth forgets [target]."))
		to_chat(target, span_warning("The ground beneath me feels cold again."))
		return TRUE
	target.apply_status_effect(/datum/status_effect/earth_mark, caster)
	to_chat(caster, span_notice("The earth will spare [target]."))
	to_chat(target, span_notice("The ground beneath me feels warm. [caster]'s quakes will spare me."))
	return TRUE

// No alert since one person can carry marks from more than one Groundshaker.
/datum/status_effect/earth_mark
	id = "earth_mark"
	duration = -1
	status_type = STATUS_EFFECT_MULTIPLE
	alert_type = null
	var/datum/weakref/caster_ref

/datum/status_effect/earth_mark/on_creation(mob/living/new_owner, mob/living/caster)
	if(caster)
		caster_ref = WEAKREF(caster)
	return ..()

/// Returns the mark this caster put on the target, if there is one.
/proc/groundshaker_get_mark(mob/living/caster, mob/living/target)
	for(var/datum/status_effect/earth_mark/mark in target.status_effects)
		if(mark.caster_ref?.resolve() == caster)
			return mark
	return null
