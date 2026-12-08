/datum/action/cooldown/spell/groundshaker/earthen_blow
	name = "Earthen Blow"
	desc = "Fill your weapon with the weight of the earth. Your next hit within ten seconds can't be parried or dodged, hits much harder and knocks the target back. Armor still protects against it."
	button_icon_state = "gravel_blast"
	sound = 'sound/magic/groundshaker/earthen_blow.ogg'
	invocations = list("Saxum!")
	click_to_activate = FALSE
	self_cast_possible = TRUE
	primary_resource_cost = SPELLCOST_MINOR_AOE
	cooldown_time = 15 SECONDS

/datum/action/cooldown/spell/groundshaker/earthen_blow/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/caster = owner
	if(!istype(caster))
		return FALSE
	caster.remove_status_effect(/datum/status_effect/buff/empowered_strike/earthen_blow)
	caster.apply_status_effect(/datum/status_effect/buff/empowered_strike/earthen_blow)
	caster.visible_message(span_danger("Stone creeps up the length of [caster]'s weapon!"))
	aftershock(caster)
	return TRUE

// Guidance's unblockable strike with more damage and a knockback on top.
/atom/movable/screen/alert/status_effect/buff/earthen_blow
	name = "Earthen Blow"
	desc = "My next melee strike will bypass parry and dodge, hit harder and knock them back."
	icon_state = "buff"

/datum/status_effect/buff/empowered_strike/earthen_blow
	id = "earthen_blow"
	alert_type = /atom/movable/screen/alert/status_effect/buff/earthen_blow
	duration = 10 SECONDS
	var/damage_mult = 1.75

/datum/status_effect/buff/empowered_strike/earthen_blow/on_attack(mob/living/source, mob/living/target, mob/living/user, obj/item/weapon)
	SIGNAL_HANDLER
	if(target != owner && target.stat != DEAD)
		INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(groundshaker_earthen_blow_followup), owner, target, weapon, damage_mult)
	return ..()

/datum/status_effect/buff/empowered_strike/earthen_blow/on_unarmed_attack(mob/living/source, atom/target, proximity)
	SIGNAL_HANDLER
	if(isliving(target) && target != owner)
		var/mob/living/victim = target
		if(victim.stat != DEAD)
			INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(groundshaker_earthen_blow_followup), owner, victim, null, damage_mult)
	return ..()

// the parent removes itself by its own id, so this one has to clear itself or it lasts the whole duration
/datum/status_effect/buff/empowered_strike/earthen_blow/consume_empower(mob/living/hit_target)
	. = ..()
	owner.remove_status_effect(type)

/// The extra damage (armor applies) and the knockback. Unarmed hits only get the knockback.
/proc/groundshaker_earthen_blow_followup(mob/living/user, mob/living/target, obj/item/weapon, damage_mult)
	if(QDELETED(user) || QDELETED(target) || groundshaker_get_mark(user, target))
		return
	if(weapon)
		var/bonus = round(get_complex_damage(weapon, user) * (damage_mult - 1))
		if(bonus > 0)
			arcyne_strike(user, target, weapon, bonus, user.zone_selected, spell_name = "Earthen Blow", skip_animation = TRUE, skip_message = TRUE)
	var/push_dir = get_dir(user, target) || user.dir
	target.safe_throw_at(get_ranged_target_turf(target, push_dir, 1), 1, 1, user, force = MOVE_FORCE_STRONG)
	playsound(get_turf(target), 'sound/foley/hit_rock.ogg', 70, TRUE)
	shake_camera(target, 2, 1)
