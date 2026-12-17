/datum/ratworld_pattern
	var/kind = "radial"
	var/projectile_type = /obj/projectile/ratworld
	var/count = 16
	var/angle = 0
	var/spread = 360
	var/speed = 64
	var/radius = 0
	var/spacing = 32
	var/gap_start = 0
	var/gap_size = 0
	var/angular_velocity = 90
	var/expansion = 0
	var/delay = 0
	var/lifetime = 100
	var/max_distance = 1000
	var/damage = 10
	var/visual_only = FALSE
	var/piercing = TRUE
	var/repeat_hits = FALSE
	var/hit_interval = 10
	var/cooldown_group = "default"
	var/jitter = 0
	var/atom/center
	var/atom/movable/firer
	var/friendly_fire = FALSE

/datum/ratworld_pattern/proc/emit(datum/ratworld_encounter/E, turf/origin)
	if(QDELETED(E) || !E.active || count <= 0 || !E.contains(origin) || !ispath(projectile_type, /obj/projectile/ratworld))
		return
	for(var/i in 1 to clamp(count, 1, 1000))
		if(QDELETED(E) || !E.active || E.projectiles.len >= E.projectile_limit)
			break
		if(i >= gap_start && i < gap_start + gap_size)
			continue
		var/firing_angle = angle
		if(kind == "radial" || kind == "ring" || kind == "orbit")
			firing_angle += (i - 1) * 360 / max(1, count)
		else if(kind == "cone")
			firing_angle += count > 1 ? -spread / 2 + (i - 1) * spread / (count - 1) : 0
		if(jitter)
			firing_angle += (E.random_unit() - 0.5) * jitter
		var/obj/projectile/ratworld/P = new projectile_type(origin)
		P.setup(E, firing_angle, speed)
		if(QDELETED(P))
			continue
		P.activation = delay
		P.lifetime = lifetime
		P.max_distance = max_distance
		P.damage = damage
		P.firer = firer
		P.friendly_fire = friendly_fire
		P.visual_only = visual_only
		P.piercing = piercing
		P.repeat_hits = repeat_hits
		P.hit_interval = hit_interval
		P.cooldown_group = cooldown_group
		var/offset_x = 0
		var/offset_y = 0
		if(kind == "wall" || kind == "row")
			var/offset = (i - (count + 1) / 2) * spacing
			var/axis = kind == "wall" ? angle + 90 : angle
			offset_x = sin(axis) * offset
			offset_y = cos(axis) * offset
		else if(kind == "ring" || kind == "orbit")
			offset_x = sin(firing_angle) * radius
			offset_y = cos(firing_angle) * radius

		P.px += offset_x
		P.py += offset_y
		var/turf/T = locate(FLOOR(P.px / world.icon_size, 1) + 1, FLOOR(P.py / world.icon_size, 1) + 1, origin.z)
		if(!E.contains(T))
			qdel(P)
			continue
		P.forceMove(T)
		P.pixel_x = P.px - (T.x - 0.5) * world.icon_size
		P.pixel_y = P.py - (T.y - 0.5) * world.icon_size
		if(kind == "orbit" || (kind == "ring" && (angular_velocity || expansion)))
			P.set_orbit(center ? center : origin, radius, angular_velocity, expansion)

/datum/ratworld_pattern/Destroy()
	center = null
	firer = null
	return ..()

/datum/ratworld_event
	var/datum/event_owner
	var/at
	var/datum/ratworld_pattern/pattern
	var/turf/origin
	var/datum/callback/action

/datum/ratworld_event/proc/execute(datum/ratworld_encounter/E)
	if(!QDELETED(pattern))
		pattern.emit(E, origin)
	action?.Invoke(E)

/datum/ratworld_event/Destroy()
	event_owner = null
	pattern = null
	origin = null
	action = null
	return ..()


/datum/ratworld_encounter/proc/schedule(at, datum/ratworld_pattern/pattern, turf/origin, datum/callback/action)
	if(!active || events.len >= 10000)
		return null
	var/datum/ratworld_event/event = new
	event.at = max(clock, at)
	event.pattern = pattern
	event.origin = origin
	event.action = action
	for(var/i in 1 to events.len)
		var/datum/ratworld_event/existing = events[i]
		if(existing.at > event.at)
			events.Insert(i, event)
			return event
	events += event
	return event


/datum/ratworld_encounter/proc/sequence(datum/ratworld_pattern/pattern, turf/origin, waves = 5, interval = 5)
	for(var/i in 0 to clamp(waves, 1, 100) - 1)
		schedule(clock + i * max(1, interval), pattern, origin)
