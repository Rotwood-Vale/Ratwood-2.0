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

/proc/kinesis_shove(mob/living/caster, mob/living/target, push_dir, push_dist, slam = TRUE)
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
	if(!slam)
		blocked = FALSE
	if(current == start)
		if(blocked)
			kinesis_wall_slam(caster, target)
		return
	if(target.throwing)
		target.throwing.finalize(FALSE)
	if(target.force_moving)
		qdel(target.force_moving)
	var/datum/callback/on_step = blocked ? CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(kinesis_shove_step), caster, target, current) : null
	target.set_glide_size(DELAY_TO_GLIDE_SIZE(SSfastprocess.wait))
	new /datum/forced_movement(target, current, 0.5, FALSE, on_step)

/proc/kinesis_shove_step(mob/living/caster, mob/living/target, turf/dest)
	if(QDELETED(target) || get_turf(target) != dest)
		return
	kinesis_wall_slam(caster, target)

/proc/kinesis_wall_slam(mob/living/caster, mob/living/target)
	if(QDELETED(target))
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
