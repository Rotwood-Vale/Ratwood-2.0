/datum/frozen_nexus_frost_plan
	var/count
	var/first_radius
	var/spacing
	var/outer_radius
	var/angular_speed
	var/phase
	var/line_count
	var/direction
	var/orbit_duration
	var/launch_speed
	var/wait_duration

/datum/ratworld_encounter/frozen_nexus/proc/resolve_frost_plan()
	var/datum/frozen_nexus_config/S = settings
	if(phase < 1 || phase > 4 || S.frost_phase_lines.len < phase || S.frost_phase_speeds.len < phase)
		reject("Circling Frost needs line counts and angular speeds for current phase [phase]")
		return null
	var/angular_speed = S.frost_phase_speeds[phase]
	var/line_count = S.frost_phase_lines[phase]
	if(line_count < 1 || line_count != round(line_count))
		reject("Circling Frost phase [phase] requires a positive integer line count")
		return null
	if(angular_speed <= 0 || angular_speed > 360 || S.frost_orbit_duration <= 0)
		reject("Circling Frost requires angular speed 0..360 exclusive of zero and positive orbital duration")
		return null
	if(S.frost_count < 1 || S.frost_count != round(S.frost_count) || S.frost_speed <= 0 || S.frost_speed > 640 || S.frost_spacing < world.icon_size || S.frost_first_radius < world.icon_size || S.frost_max_radius <= 0 || S.frost_min_spacing < world.icon_size || S.frost_min_first_radius < world.icon_size || S.frost_min_spacing > S.frost_spacing || S.frost_min_first_radius > S.frost_first_radius)
		reject("Circling Frost configuration: count must be a positive integer; speed 0..640 exclusive of zero; radii and minimum spacing at least one tile; max radius positive")
		return null
	var/turf/C = get_turf(avatar)
	var/desired = S.frost_first_radius + (S.frost_count - 1) * S.frost_spacing
	var/limit = min(S.frost_max_radius, desired)
	var/boundary = min(C.x - bottom_left.x + 0.5, top_right.x - C.x + 0.5, C.y - bottom_left.y + 0.5, top_right.y - C.y + 0.5) * world.icon_size - 1
	var/constraint = "configured outer-radius cap [S.frost_max_radius]px"


	var/motion_limit = 64 / (angular_speed * 0.1 * (3.14159265 / 180))
	if(motion_limit < limit)
		limit = motion_limit
		constraint = "64px/update swept movement budget at [angular_speed] degrees/second"
	if(boundary < limit)
		limit = boundary
		constraint = "arena boundary: center ([C.x],[C.y],[C.z]), bounds ([bottom_left.x],[bottom_left.y]) to ([top_right.x],[top_right.y]), clearance [boundary]px"


	var/tiles = CEILING(limit / world.icon_size, 1) + 1
	for(var/dx = -tiles; dx <= tiles; dx++)
		for(var/dy = -tiles; dy <= tiles; dy++)
			var/turf/T = locate(C.x + dx, C.y + dy, C.z)
			var/reason = terrain_reason(T)
			if(!reason)
				continue
			var/near_x = max(0, abs(dx * world.icon_size) - world.icon_size / 2)
			var/near_y = max(0, abs(dy * world.icon_size) - world.icon_size / 2)
			var/clearance = sqrt(near_x ** 2 + near_y ** 2) - 1
			if(clearance < limit)
				limit = clearance
				constraint = "[reason]; requested ([C.x + dx],[C.y + dy],[C.z]), orbit clearance [clearance]px"
	if(!S.frost_adapt_arena && desired > limit)
		reject("Circling Frost needs [desired]px outer radius; available [limit]px: [constraint]. Enable frost_adapt_arena or reduce line count/spacing/extent")
		return null
	var/datum/frozen_nexus_frost_plan/P = new
	P.angular_speed = angular_speed
	P.phase = phase
	P.line_count = line_count
	P.orbit_duration = S.frost_orbit_duration
	P.launch_speed = S.frost_speed
	P.wait_duration = S.frost_wait
	P.count = S.frost_count
	P.first_radius = S.frost_first_radius
	P.spacing = S.frost_spacing
	if(desired > limit)
		P.count = min(P.count, FLOOR((limit - S.frost_min_first_radius) / S.frost_min_spacing, 1) + 1)
		if(P.count < 1)
			reject("Circling Frost cannot fit even one safe orbit: minimum [S.frost_min_first_radius]px, available [limit]px: [constraint]")
			qdel(P)
			return null
		P.first_radius = min(S.frost_first_radius, limit - (P.count - 1) * S.frost_min_spacing)
		P.spacing = P.count > 1 ? min(S.frost_spacing, (limit - P.first_radius) / (P.count - 1)) : 0
	P.outer_radius = P.first_radius + (P.count - 1) * P.spacing
	last_frost_description = "Phase [P.phase]: [P.line_count] lines at [P.angular_speed] degrees/s; [P.count]/[S.frost_count] projectiles per line, first [P.first_radius]px, spacing [P.spacing]px, outer [P.outer_radius]px (available [limit]px; [constraint])"
	return P
