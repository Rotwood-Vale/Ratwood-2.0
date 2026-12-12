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

/proc/kinesis_shove(mob/living/caster, mob/living/target, push_dir, push_dist)
	if(!isliving(target) || !push_dir || push_dist <= 0)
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
	var/datum/callback/slam = blocked ? CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(kinesis_wall_slam), caster, target) : null
	target.safe_throw_at(current, get_dist(start, current), 2, caster, callback = slam, force = MOVE_FORCE_STRONG)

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
	target.Knockdown(1 SECONDS)
	target.visible_message(span_danger("[target] is slammed into the obstacle!"), span_userdanger("I'm slammed into the obstacle!"))
	target.balloon_alert_to_viewers("<font color='#7B68EE'>SLAMMED!</font>")
	playsound(get_turf(target), "genblunt", 100, TRUE)
