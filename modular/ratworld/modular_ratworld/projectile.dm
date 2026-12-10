/obj/projectile/ratworld
	name = "raid projectile"
	light_system = STATIC_LIGHT
	hitsound = null
	impact_effect_type = null
	ricochets_max = 0
	true_aim = TRUE
	def_zone = BODY_ZONE_CHEST
	var/datum/ratworld_encounter/encounter
	var/encounter_index
	var/px
	var/py
	var/heading = 0
	var/velocity = 0
	var/vx = 0
	var/vy = 0
	var/motion = "stationary"
	var/visual_only = FALSE
	var/friendly_fire = FALSE
	var/piercing = TRUE
	var/repeat_hits = FALSE
	var/hit_interval = 10
	var/cooldown_group = "default"
	var/list/hit_times = list()
	var/age = 0
	var/activation = 0

	var/lifetime = 100
	var/max_distance = 1000
	var/distance = 0
	var/atom/orbit_center
	var/center_x
	var/center_y
	var/orbit_radius = 32
	var/angular_speed = 90
	var/radial_speed = 0
	var/datum/callback/on_arrival
	var/datum/callback/on_expiration
	var/datum/callback/on_transition
	var/arrival_x
	var/arrival_y
	var/arrival_radius = 2

	var/movement_budget = 64
	var/expiring = FALSE
	var/render_from_x
	var/render_from_y
	var/animation_duration = 1
	var/rotation_cache = 0
	var/sprite_angle_offset = 0
	var/matrix/rotation_matrix

/obj/projectile/ratworld/proc/setup(datum/ratworld_encounter/E, angle = 0, pixels_per_second = 64)
	if(encounter)
		return FALSE
	if(QDELETED(E) || !E.active || E.projectiles.len >= E.projectile_limit || !E.contains(get_turf(src)))
		qdel(src)
		return
	encounter = E
	E.projectiles += src
	encounter_index = E.projectiles.len
	px = (x - 0.5) * world.icon_size
	py = (y - 0.5) * world.icon_size
	render_from_x = px
	render_from_y = py
	rotation_matrix = matrix()
	set_linear(angle, pixels_per_second)

/obj/projectile/ratworld/proc/set_motion(new_motion)
	if(motion == new_motion)
		return
	var/old_motion = motion
	motion = new_motion
	on_transition?.Invoke(src, old_motion, new_motion)

/obj/projectile/ratworld/proc/set_linear(angle, pixels_per_second)
	heading = angle
	velocity = clamp(pixels_per_second, 0, 640)
	vx = sin(angle) * velocity
	vy = cos(angle) * velocity
	set_motion(velocity ? "linear" : "stationary")

/obj/projectile/ratworld/proc/set_orbit(atom/center, radius, degrees_per_second, expansion = 0)
	orbit_center = center
	var/turf/T = get_turf(center)
	if(T)
		center_x = (T.x - 0.5) * world.icon_size
		center_y = (T.y - 0.5) * world.icon_size
	orbit_radius = max(0, radius)
	angular_speed = clamp(degrees_per_second, -360, 360)
	radial_speed = clamp(expansion, -320, 320)
	set_motion("orbital")

/obj/projectile/ratworld/on_hit(atom/target, blocked)
	if(isliving(target))
		var/mob/living/L = target
		L.on_hit(src)
	return BULLET_ACT_HIT


/obj/projectile/ratworld/Crossed(atom/movable/AM)
	if(isliving(AM) && encounter?.active && !encounter.paused && age >= activation)
		try_hit(AM)

/obj/projectile/ratworld/Bump(atom/A)
	return

/obj/projectile/ratworld/proc/try_hit(mob/living/L)
	if(QDELETED(src) || QDELETED(encounter))
		return
	if(visual_only)
		return
	var/previous = hit_times[L]
	if(!isnull(previous) && (!repeat_hits || encounter.clock < previous + max(1, hit_interval)))
		return
	var/list/target_cooldowns = encounter.damage_cooldowns[L]
	var/next_hit = target_cooldowns ? target_cooldowns[cooldown_group] : null
	if(!isnull(next_hit) && encounter.clock < next_hit)
		return
	if(!encounter.can_damage(src, L))
		return
	if(!target_cooldowns)
		target_cooldowns = list()
		encounter.damage_cooldowns[L] = target_cooldowns

	hit_times[L] = encounter.clock
	target_cooldowns[cooldown_group] = encounter.clock + max(0, hit_interval)
	var/base_damage = damage
	var/base_zone = def_zone
	damage = encounter.modified_damage(src, L)
	encounter.hits++
	L.bullet_act(src, def_zone)
	damage = base_damage
	def_zone = base_zone
	if(!QDELETED(src) && !piercing)
		qdel(src)


/obj/projectile/ratworld/proc/check_tile(tx, ty)
	if(QDELETED(src) || QDELETED(encounter))
		return FALSE
	var/turf/T = locate(tx, ty, z)
	encounter.tile_checks++
	if(!encounter.contains(T) || T.density)
		expire("boundary or terrain")
		return FALSE
	var/datum/ratworld_cell/C = encounter.cell(T)
	for(var/obj/O as anything in C.objects)
		if(!QDELETED(O) && O.loc == T && O.density && !O.CanPass(src, get_turf(src)))
			expire("structure")
			return FALSE
	if(encounter.debug_collision)
		if(!(T in encounter.painted_turfs))
			encounter.painted_turfs[T] = T.color
		T.color = "#6688ff"


	if(C.group_ready[cooldown_group] > encounter.clock)
		return TRUE
	var/next_ready = 1e20
	for(var/mob/living/L as anything in C.targets)
		if(QDELETED(L) || L.loc != T)
			continue
		if(encounter.projectile_ignores(src, L))
			continue
		if(L.density && L != firer && L.ratworld_encounter != encounter)
			expire("nonparticipant")
			return FALSE
		try_hit(L)
		if(QDELETED(src) || QDELETED(encounter))
			return FALSE
		var/list/target_cooldowns = encounter.damage_cooldowns[L]
		next_ready = min(next_ready, target_cooldowns ? (target_cooldowns[cooldown_group] || encounter.clock) : encounter.clock)
	if(C.targets.len && !C.dirty)
		C.group_ready[cooldown_group] = next_ready
	return TRUE


/obj/projectile/ratworld/proc/sweep(nx, ny)
	if(QDELETED(src) || QDELETED(encounter))
		return FALSE
	var/size = world.icon_size
	var/tx = FLOOR(px / size, 1) + 1
	var/ty = FLOOR(py / size, 1) + 1
	var/ex = FLOOR(nx / size, 1) + 1
	var/ey = FLOOR(ny / size, 1) + 1
	var/dx = nx - px
	var/dy = ny - py
	var/sx = dx > 0 ? 1 : -1
	var/sy = dy > 0 ? 1 : -1
	var/delta_x = dx ? size / abs(dx) : 1e20
	var/delta_y = dy ? size / abs(dy) : 1e20
	var/cross_x = dx ? ((sx > 0 ? tx * size : (tx - 1) * size) - px) / dx : 1e20
	var/cross_y = dy ? ((sy > 0 ? ty * size : (ty - 1) * size) - py) / dy : 1e20
	if(!check_tile(tx, ty))
		return FALSE
	while(tx != ex || ty != ey)
		if(abs(cross_x - cross_y) < 0.00001)
			if(!check_tile(tx + sx, ty) || !check_tile(tx, ty + sy))
				return FALSE
			tx += sx
			ty += sy
			cross_x += delta_x
			cross_y += delta_y
		else if(cross_x < cross_y)
			tx += sx
			cross_x += delta_x
		else
			ty += sy
			cross_y += delta_y
		if(!check_tile(tx, ty))
			return FALSE
	return TRUE

/obj/projectile/ratworld/proc/expire(reason)
	if(expiring || QDELETED(src))
		return
	expiring = TRUE
	on_expiration?.Invoke(src, reason)
	if(!QDELETED(src))
		qdel(src)

/obj/projectile/ratworld/proc/advance(elapsed)
	if(QDELETED(src) || QDELETED(encounter) || !encounter.active)
		return
	elapsed = clamp(elapsed, 0, 1)
	animation_duration = max(world.tick_lag, elapsed)
	movement_budget = 64
	render_from_x = px
	render_from_y = py
	age += elapsed
	if(lifetime && age >= lifetime)
		expire("lifetime")
		return
	if(age < activation)
		return
	var/nx = px
	var/ny = py
	var/seconds = elapsed / 10
	if(motion == "linear")
		nx += vx * seconds
		ny += vy * seconds
	else if(motion == "orbital")
		if(QDELETED(orbit_center))
			expire("center removed")
			return
		if(orbit_center && !QDELETED(orbit_center))
			var/turf/C = get_turf(orbit_center)
			if(!encounter.contains(C))
				expire("center left arena")
				return
			center_x = (C.x - 0.5) * world.icon_size + orbit_center.pixel_x
			center_y = (C.y - 0.5) * world.icon_size + orbit_center.pixel_y

		var/substeps = clamp(CEILING(abs(angular_speed * seconds) / 5, 1), 1, 8)
		for(var/i in 1 to substeps)
			heading = MODULUS(heading + angular_speed * seconds / substeps, 360)
			orbit_radius = max(0, orbit_radius + radial_speed * seconds / substeps)
			nx = center_x + sin(heading) * orbit_radius
			ny = center_y + cos(heading) * orbit_radius
			if(!move_segment(nx, ny, i == substeps))
				return
		return
	move_segment(nx, ny)

/obj/projectile/ratworld/proc/move_segment(nx, ny, render = TRUE)
	var/travel = sqrt((nx - px) ** 2 + (ny - py) ** 2)
	if(travel > movement_budget)
		var/fraction = movement_budget / travel
		nx = px + (nx - px) * fraction
		ny = py + (ny - py) * fraction
		travel = movement_budget
	if(max_distance && distance + travel > max_distance)
		var/fraction = max(0, max_distance - distance) / max(travel, 0.0001)
		nx = px + (nx - px) * fraction
		ny = py + (ny - py) * fraction
		travel = max_distance - distance
	if(!sweep(nx, ny))
		return FALSE
	distance += travel
	movement_budget -= travel
	var/old_x = px
	var/old_y = py
	px = nx
	py = ny
	var/turf/T = locate(FLOOR(px / world.icon_size, 1) + 1, FLOOR(py / world.icon_size, 1) + 1, z)
	if(loc != T)
		forceMove(T)
	if(QDELETED(src) || QDELETED(encounter))
		return FALSE
	pixel_x = (render ? render_from_x : old_x) - (T.x - 0.5) * world.icon_size
	pixel_y = (render ? render_from_y : old_y) - (T.y - 0.5) * world.icon_size
	var/sprite_angle = heading + sprite_angle_offset
	if(render && rotation_cache != sprite_angle)
		rotation_matrix.Turn(-rotation_cache)
		rotation_matrix.Turn(sprite_angle)
		transform = rotation_matrix
		rotation_cache = sprite_angle
	if(render && (px != render_from_x || py != render_from_y))
		animate(src, pixel_x = px - (T.x - 0.5) * world.icon_size, pixel_y = py - (T.y - 0.5) * world.icon_size, time = animation_duration, flags = ANIMATION_END_NOW)
	if(!isnull(arrival_x) && !isnull(arrival_y))
		var/length_squared = (px - old_x) ** 2 + (py - old_y) ** 2
		var/projection = length_squared ? clamp(((arrival_x - old_x) * (px - old_x) + (arrival_y - old_y) * (py - old_y)) / length_squared, 0, 1) : 0
		if((old_x + projection * (px - old_x) - arrival_x) ** 2 + (old_y + projection * (py - old_y) - arrival_y) ** 2 <= arrival_radius ** 2)
			arrival_x = null
			on_arrival?.Invoke(src)
	if(QDELETED(src))
		return FALSE
	if(max_distance && distance >= max_distance)
		expire("range")
		return FALSE
	return TRUE

/obj/projectile/ratworld/Destroy()
	if(encounter && encounter_index && encounter_index <= encounter.projectiles.len)
		var/obj/projectile/ratworld/last = encounter.projectiles[encounter.projectiles.len]
		encounter.projectiles[encounter_index] = last
		last.encounter_index = encounter_index
		encounter.projectiles.len--
	encounter = null
	orbit_center = null
	on_arrival = null
	on_expiration = null
	on_transition = null
	hit_times.Cut()
	. = ..()

	trajectory = null
	beam_index = null
	firer = null
	rotation_matrix = null
