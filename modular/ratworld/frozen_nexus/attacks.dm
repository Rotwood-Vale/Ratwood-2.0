/obj/projectile/ratworld/frozen
	name = "frost shard"
	icon = 'modular/ratworld/sprites/frozen_nexus_bullets.dmi'
	icon_state = "frost_shard"

	sprite_angle_offset = -90
	hit_interval = 4
	cooldown_group = "frozen_damage"
	damage_type = BURN
	var/datum/frozen_nexus_cast/attack_owner
	var/assigned_radius
	var/line_index
	var/line_angle
	var/frost_line

/obj/projectile/ratworld/frozen/Destroy()
	attack_owner = null
	return ..()

/obj/projectile/ratworld/frozen/expire(reason)
	var/datum/ratworld_encounter/frozen_nexus/N = encounter
	if(!expiring && N && (src in N.shield))
		N.shield_losses[reason]++
	return ..()


/obj/projectile/ratworld/frozen/advance(elapsed)
	if(motion == "linear" && assigned_radius && !isnull(arrival_x) && !isnull(arrival_y) && elapsed > 0)
		var/seconds = min(1, elapsed) / 10
		var/remaining = sqrt((arrival_x - px) ** 2 + (arrival_y - py) ** 2)
		if(remaining < velocity * seconds)
			var/old_vx = vx
			var/old_vy = vy
			vx = (arrival_x - px) / seconds
			vy = (arrival_y - py) / seconds
			. = ..()
			if(!QDELETED(src) && motion == "linear")
				vx = old_vx
				vy = old_vy
			return
	return ..()

/obj/projectile/ratworld/frozen/setup(datum/ratworld_encounter/E, angle = 0, pixels_per_second = 64)
	. = ..()
	if(!QDELETED(src) && istype(E, /datum/ratworld_encounter/frozen_nexus))
		var/datum/ratworld_encounter/frozen_nexus/N = E
		N.emitted_projectiles++
		N.peak_projectiles = max(N.peak_projectiles, N.projectiles.len)

/obj/effect/temp_visual/telegraph/frozen_nexus
	icon = 'icons/effects/telegraph.dmi'
	icon_state = "warning"
	name = "gathering diagonal frost"
	desc = "Frost is gathering along this diagonal. Move to an unmarked diagonal!"
	managed_lifetime = TRUE
	light_outer_range = 0
	color = "#88eeff"
	alpha = 190

/datum/frozen_nexus_cast/proc/telegraph(angle, spread = 0, reach = 304)
	var/turf/center = get_turf(encounter.avatar)
	var/list/offsets = list()
	for(var/turf/T in block(encounter.bottom_left, encounter.top_right))
		var/dx = (T.x - center.x) * world.icon_size
		var/dy = (T.y - center.y) * world.icon_size
		var/distance = sqrt(dx ** 2 + dy ** 2)
		var/margin = world.icon_size / sqrt(2)
		if(distance > reach + margin)
			continue

		if(distance > margin && abs(closer_angle_difference(angle, Get_Angle(center, T))) > spread / 2 + arcsin(min(1, margin / distance)))
			continue
		offsets += list(list(T.x - center.x, T.y - center.y))
	var/list/resolved = telegraph_resolve_turfs(center, NORTH, offsets, TRUE)
	warning_turfs |= resolved
	telegraph_apply(markers, warning_turfs, /obj/effect/temp_visual/telegraph/frozen_nexus)

/datum/frozen_nexus_cast/proc/shotgun()
	var/datum/frozen_nexus_config/S = encounter.settings
	if(!encounter.safe_launch_area())
		return FALSE

	if(S.shotgun_spread < 0 || S.shotgun_spread > 60 || S.shotgun_direction_stagger < 0 || S.shotgun_row_interval <= 2 * S.shotgun_direction_stagger)
		return encounter.reject("Shotgun configuration: spread must be 0..60 degrees; row interval must exceed two direction staggers")
	var/list/available = list(45, 135, 225, 315)
	for(var/i in 1 to min(encounter.phase, 3))
		var/index = 1 + FLOOR(encounter.random_unit() * available.len, 1)
		var/angle = available[index]
		available.Cut(index, index + 1)
		directions += angle
		telegraph(angle, S.shotgun_spread, min(S.shotgun_range, S.shotgun_speed * S.shotgun_lifetime / 10))
	var/list/names = list("45" = "northeast", "135" = "southeast", "225" = "southwest", "315" = "northwest")
	var/list/marked = list()
	for(var/angle in directions)
		marked += names["[angle]"]
	encounter.avatar.visible_message(span_warning("The Avatar marks [marked.Join(", ")] with frost! Seek the unmarked diagonals!"))
	pattern = new
	pattern.kind = "cone"
	pattern.projectile_type = /obj/projectile/ratworld/frozen
	pattern.count = 9
	pattern.spread = S.shotgun_spread
	pattern.speed = S.shotgun_speed
	pattern.damage = S.shotgun_damage
	pattern.hit_interval = S.damage_cooldown
	pattern.cooldown_group = "frozen_damage"
	pattern.lifetime = S.shotgun_lifetime
	pattern.max_distance = S.shotgun_range
	pattern.firer = encounter.avatar
	for(var/row in 0 to 7)
		for(var/i in 1 to directions.len)
			queue(S.shotgun_telegraph + row * S.shotgun_row_interval + (i - 1) * S.shotgun_direction_stagger, CALLBACK(src, PROC_REF(shotgun_row), directions[i]))
	queue(S.shotgun_telegraph, CALLBACK(src, PROC_REF(clear_markers)))
	queue(S.shotgun_telegraph + 7 * S.shotgun_row_interval + (directions.len - 1) * S.shotgun_direction_stagger + S.shotgun_lifetime + 1, CALLBACK(src, PROC_REF(finish)))
	return TRUE

/datum/frozen_nexus_cast/proc/clear_markers()
	telegraph_clear(markers)
	warning_turfs.Cut()

/datum/frozen_nexus_cast/proc/shotgun_row(angle)
	if(!valid())
		return


	if(encounter.projectiles.len + 9 > encounter.projectile_limit - encounter.persistent_capacity() + encounter.shield.len)
		encounter.budget_deferrals++
		log_game("Frozen Nexus cancelled a whole shotgun cast: active projectile capacity changed during emission.")
		encounter.avatar.visible_message(span_notice("The gathering diagonal frost dissipates."))
		finish()
		return
	pattern.angle = angle
	var/first_index = encounter.projectiles.len + 1
	pattern.emit(encounter, get_turf(encounter.avatar))
	for(var/i = first_index; i <= encounter.projectiles.len; i++)
		var/obj/projectile/ratworld/frozen/P = encounter.projectiles[i]
		P.attack_owner = src
		emitted++

/datum/frozen_nexus_cast/proc/circling()
	var/datum/frozen_nexus_config/S = encounter.settings
	if(!frost_plan)
		return encounter.reject("Circling Frost has no validated line/orbit plan")
	var/travel_time = CEILING(frost_plan.outer_radius / frost_plan.launch_speed * 10, 1)

	frost_plan.direction = encounter.random_unit() < 0.5 ? -1 : 1
	for(var/line in 1 to frost_plan.line_count)
		telegraph(180 + (line - 1) * 360 / frost_plan.line_count, 0, frost_plan.outer_radius)
	queue(S.frost_telegraph, CALLBACK(src, PROC_REF(emit_frost)))
	var/orbit_start = S.frost_telegraph + travel_time + frost_plan.wait_duration
	queue(orbit_start, CALLBACK(src, PROC_REF(start_orbits)))
	queue(orbit_start + frost_plan.orbit_duration + 1, CALLBACK(src, PROC_REF(finish)))
	var/direction_name = frost_plan.direction > 0 ? "clockwise" : "counterclockwise"
	encounter.last_frost_description += "; [direction_name]"
	encounter.avatar.visible_message(span_warning("Frost gathers into [frost_plan.line_count] marked lines! Follow the gaps [direction_name]!"))
	return TRUE

/datum/frozen_nexus_cast/proc/emit_frost()
	if(!valid())
		return
	clear_markers()
	var/datum/frozen_nexus_config/S = encounter.settings
	var/travel_time = CEILING(frost_plan.outer_radius / frost_plan.launch_speed * 10, 1)
	if(encounter.projectiles.len + reservation > encounter.projectile_limit - encounter.persistent_capacity() + encounter.shield.len)
		encounter.reject("Circling Frost cancelled: reserved full line no longer fits the active budget")
		finish()
		return
	for(var/line in 1 to frost_plan.line_count)
		var/angle = 180 + (line - 1) * 360 / frost_plan.line_count
		for(var/index in 1 to frost_plan.count)
			var/obj/projectile/ratworld/frozen/P = encounter.make_projectile(angle, frost_plan.launch_speed, S.frost_damage)
			if(!P)
				finish()
				return
			P.attack_owner = src
			P.assigned_radius = frost_plan.first_radius + (index - 1) * frost_plan.spacing
			P.line_index = index
			P.line_angle = angle
			P.frost_line = line
			P.repeat_hits = TRUE


			P.lifetime = travel_time + frost_plan.wait_duration + frost_plan.orbit_duration + 1
			P.max_distance = 0
			P.arrival_x = P.px + sin(angle) * P.assigned_radius
			P.arrival_y = P.py + cos(angle) * P.assigned_radius
			P.on_arrival = CALLBACK(src, PROC_REF(park_frost))
			emitted++

/datum/frozen_nexus_cast/proc/park_frost(obj/projectile/ratworld/frozen/P)
	if(!valid() || QDELETED(P))
		return
	var/turf/C = get_turf(encounter.avatar)
	P.set_linear(P.line_angle, 0)
	P.px = (C.x - 0.5) * world.icon_size + sin(P.line_angle) * P.assigned_radius
	P.py = (C.y - 0.5) * world.icon_size + cos(P.line_angle) * P.assigned_radius
	P.forceMove(locate(FLOOR(P.px / world.icon_size, 1) + 1, FLOOR(P.py / world.icon_size, 1) + 1, C.z))
	P.pixel_x = P.px - (P.x - 0.5) * world.icon_size
	P.pixel_y = P.py - (P.y - 0.5) * world.icon_size

/datum/frozen_nexus_cast/proc/start_orbits()
	if(!valid())
		return
	for(var/obj/projectile/ratworld/frozen/P in encounter.projectiles)
		if(P.attack_owner != src)
			continue
		P.sprite_angle_offset = -90 + (frost_plan.direction < 0 ? -90 : 90)


		P.set_orbit(get_turf(encounter.avatar), P.assigned_radius, frost_plan.direction * frost_plan.angular_speed)

/datum/ratworld_encounter/frozen_nexus/proc/make_projectile(angle, speed, damage)
	if(projectiles.len >= projectile_limit)
		return null
	var/obj/projectile/ratworld/frozen/P = new(get_turf(avatar))
	P.setup(src, angle, speed)
	if(QDELETED(P))
		return null
	P.firer = avatar
	P.damage = damage
	P.hit_interval = settings.damage_cooldown
	return P
