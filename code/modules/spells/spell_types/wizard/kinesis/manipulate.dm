/datum/action/cooldown/spell/projectile/manipulate
	button_icon = 'icons/mob/actions/mage_kinesis.dmi'
	name = "Manipulate"
	desc = "Fire a bolt of force that moves the target and leaves them off-balance. Toggle firing mode (Shift+G):\n\
	Repulse: Pushes the target up to 3 tiles away.\n\
	Pull: Pulls the target up to 2 tiles toward you.\n\
	Targets slammed into an obstacle take extra damage and are knocked down."
	button_icon_state = "repel"
	sound = 'sound/magic/repulse.ogg'
	spell_color = GLOW_COLOR_KINESIS
	glow_intensity = GLOW_INTENSITY_MEDIUM
	attunement_school = ASPECT_NAME_KINESIS

	projectile_type = /obj/projectile/magic/manipulate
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
	allow_cross_z = FALSE

	var/current_mode = 1
	var/list/modes = list(
		list("name" = "Repulse", "tag" = "PUSH", "proj" = /obj/projectile/magic/manipulate, "invocation" = "Repello!"),
		list("name" = "Pull", "tag" = "PULL", "proj" = /obj/projectile/magic/manipulate/pull, "invocation" = "Attraho!"),
	)

/datum/action/cooldown/spell/projectile/manipulate/Grant(mob/grant_to)
	. = ..()
	apply_mode(current_mode)

/datum/action/cooldown/spell/projectile/manipulate/proc/apply_mode(index)
	var/list/mode = modes[index]
	projectile_type = mode["proj"]
	invocations = list(mode["invocation"])
	update_mode_maptext(mode["tag"])

/datum/action/cooldown/spell/projectile/manipulate/toggle_arc_mode(mob/user)
	current_mode = (current_mode % length(modes)) + 1
	apply_mode(current_mode)
	to_chat(user, span_notice("[name]: [modes[current_mode]["name"]] mode."))

/datum/action/cooldown/spell/projectile/manipulate/proc/update_mode_maptext(tag)
	for(var/datum/hud/hud as anything in viewers)
		var/atom/movable/screen/movable/action_button/B = viewers[hud]
		var/atom/movable/screen/arc_maptext_holder/holder
		for(var/atom/movable/screen/arc_maptext_holder/existing in B.vis_contents)
			holder = existing
			break
		if(!holder)
			holder = new(B)
			B.vis_contents.Add(holder)
		holder.maptext = MAPTEXT(tag)
		holder.color = GLOW_COLOR_KINESIS

/datum/action/cooldown/spell/projectile/manipulate/get_spell_statistics(mob/living/user)
	var/list/stats = ..()
	stats += span_info("Firing mode (toggle with Shift+G): Repulse (push 3 tiles away) / Pull (pull 2 tiles toward you).")
	stats += span_info("Off-balances the target for 2.5 seconds. Slamming into an obstacle deals 30 damage and knocks down for 1 second.")
	return stats

/obj/projectile/magic/manipulate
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
	var/pull = FALSE
	var/offbalance_time = 2.5 SECONDS

/obj/projectile/magic/manipulate/pull
	name = "pulling force"
	push_dist = 2
	pull = TRUE

/obj/projectile/magic/manipulate/on_hit(target, blocked = FALSE)
	if(ismob(target))
		var/mob/M = target
		if(M.anti_magic_check())
			visible_message(span_warning("[src] fizzles on contact with \the [target]!"))
			playsound(get_turf(target), 'sound/magic/magic_nulled.ogg', 100)
			qdel(src)
			return BULLET_ACT_BLOCK
	. = ..()
	if(!isliving(target) || target == firer)
		return
	var/mob/living/L = target
	L.OffBalance(offbalance_time)
	L.balloon_alert_to_viewers("<font color='#7B68EE'>off balance!</font>")
	var/turf/origin = get_turf(firer) || starting
	var/turf/target_turf = get_turf(L)
	if(pull)
		var/dist = min(push_dist, get_dist(origin, target_turf) - 1)
		if(dist > 0)
			kinesis_shove(firer, L, get_dir(target_turf, origin), dist)
		return
	kinesis_shove(firer, L, get_dir(origin, target_turf) || dir, push_dist)
