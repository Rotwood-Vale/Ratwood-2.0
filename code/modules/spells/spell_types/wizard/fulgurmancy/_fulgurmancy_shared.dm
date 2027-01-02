// Shared visual types for Fulgurmancy spells (Thunderstrike, Heaven's Strike telegraphs)

/obj/effect/temp_visual/telegraph/thunderstrike
	light_color = GLOW_COLOR_LIGHTNING
	duration = 4

/obj/effect/temp_visual/thunderstrike_actual
	icon = 'icons/effects/32x96.dmi'
	icon_state = "lightning"
	light_outer_range = 2
	duration = 1 SECONDS
	layer = MASSIVE_OBJ_LAYER


/proc/apply_charged_stack(mob/living/target, stacks = 1, zone_override = null)
	if(!isliving(target) || stacks <= 0 || target.stat == DEAD)
		return
	var/datum/status_effect/debuff/charged/charge = target.has_status_effect(/datum/status_effect/debuff/charged)
	if(charge)
		charge.refresh()
	else
		charge = target.apply_status_effect(/datum/status_effect/debuff/charged)
		if(!charge)
			return
	charge.stacks += stacks
	if(charge.stacks >= 3)
		target.remove_status_effect(/datum/status_effect/debuff/charged)
		apply_charged_discharge(target, zone_override)
		return
	target.balloon_alert_to_viewers("<font color='#66ccff'>charged [charge.stacks == 1 ? "I" : "II"]</font>")

/proc/apply_charged_discharge(mob/living/target, zone_override = null)
	if(!isliving(target))
		return
	var/target_zone = zone_override ? check_zone(zone_override) : BODY_ZONE_CHEST
	if(iscarbon(target))
		var/mob/living/carbon/carbon_target = target
		if(!carbon_target.get_bodypart(target_zone))
			target_zone = BODY_ZONE_CHEST
	target.apply_damage(45, BURN, target_zone, 0)
	target.stamina_add(10)
	target.balloon_alert_to_viewers("<font color='#66ccff'>DISCHARGED!</font>")
	target.visible_message(
		span_boldwarning("Built-up lightning discharges through [target]'s [parse_zone(target_zone)]!"),
		span_userdanger("Built-up lightning discharges through my [parse_zone(target_zone)]!"))
	playsound(get_turf(target), 'sound/magic/lightning.ogg', 80, TRUE)
	new /obj/effect/temp_visual/thunderstrike_actual(get_turf(target))

/datum/status_effect/debuff/charged
	id = "charged"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/charged
	duration = 10 SECONDS
	var/stacks = 0

/atom/movable/screen/alert/status_effect/debuff/charged
	name = "Charged"
	desc = "Lightning is building up in my body. At three charges, it will discharge and burn me."
	icon_state = "debuff"
