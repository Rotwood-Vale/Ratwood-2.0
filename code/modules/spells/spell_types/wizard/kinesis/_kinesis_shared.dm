/proc/kinesis_cross_turfs(turf/center)
	var/list/turfs = list()
	if(!center)
		return turfs
	turfs += center
	for(var/dir in GLOB.cardinals)
		var/turf/T = get_step(center, dir)
		if(T && !T.density)
			turfs += T
	return turfs

/proc/kinesis_caster_holds_target(mob/living/caster, mob/living/target)
	return isliving(caster) && (caster.pulling == target || caster.l_grab?.grabbed == target || caster.r_grab?.grabbed == target)

/proc/kinesis_shove(mob/living/caster, mob/living/target, push_dir, push_dist)
	if(!isliving(target) || !push_dir || push_dist <= 0)
		return
	if(target.anchored || target.move_resist == INFINITY || MOVE_FORCE_STRONG < target.move_resist * MOVE_FORCE_THROW_RATIO)
		return
	var/turf/start = get_turf(target)
	var/turf/current = start
	var/blocked = FALSE
	for(var/i in 1 to push_dist)
		var/turf/next = get_step(current, push_dir)
		if(!next || next.is_blocked_turf(FALSE, target))
			blocked = TRUE
			break
		current = next
	if(current == start)
		if(blocked)
			kinesis_wall_slam(caster, target)
		return
	// Throwing can break the grab before the target lands.
	var/datum/callback/on_land
	if(blocked && !kinesis_caster_holds_target(caster, target))
		on_land = CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(kinesis_shove_land), caster, target, current)
	target.safe_throw_at(current, get_dist(start, current), 4, caster, callback = on_land, force = MOVE_FORCE_STRONG)

/proc/kinesis_shove_land(mob/living/caster, mob/living/target, turf/dest)
	if(QDELETED(target) || get_turf(target) != dest)
		return
	kinesis_wall_slam(caster, target)

/proc/kinesis_wall_slam(mob/living/caster, mob/living/target)
	if(QDELETED(target) || kinesis_caster_holds_target(caster, target))
		return
	if(ishuman(target) && ishuman(caster) && !QDELETED(caster))
		if(arcyne_strike(caster, target, null, 30, BODY_ZONE_CHEST, BCLASS_BLUNT, \
			spell_name = "Wall Slam", damage_type = BRUTE, \
			skip_animation = TRUE) == ARCYNE_STRIKE_WARDED)
			return
	else
		target.adjustBruteLoss(30)
	target.visible_message(span_danger("[target] is slammed into the obstacle!"), span_userdanger("I'm slammed into the obstacle!"))
	playsound(get_turf(target), "genblunt", 100, TRUE)
	if(target.mob_timers["kinesis_slam"] && world.time < target.mob_timers["kinesis_slam"] + 10 SECONDS)
		var/remaining = round((target.mob_timers["kinesis_slam"] + 10 SECONDS - world.time) / 10)
		target.balloon_alert_to_viewers("<font color='#7B68EE'>saw it coming! ([remaining]s)</font>")
		return
	target.mob_timers["kinesis_slam"] = world.time
	target.Knockdown(1 SECONDS)
	target.balloon_alert_to_viewers("<font color='#7B68EE'>SLAMMED!</font>")
