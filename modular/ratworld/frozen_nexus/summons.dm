/datum/ratworld_encounter/frozen_nexus/proc/spawn_wave()
	if(wave.len || state != "combat")
		return reject("Spawn Adds requires combat and no surviving wave; state=[state], wave=[wave.len]")
	if(settings.add_visual_scale <= 0)
		return reject("Lizicle visual scale must be positive")
	if(settings.shield_count < 1 || settings.shield_count != round(settings.shield_count) || settings.shield_radius < 1)
		return reject("Frost Shield requires a positive integer shield_count and a positive radius")
	if(settings.shield_angular_speed <= 0 || settings.shield_angular_speed > 360 || settings.shield_radius * settings.shield_angular_speed * 0.1 * (3.14159265 / 180) > 64)
		return reject("Frost Shield angular speed/radius exceeds the 64px/update swept movement budget")
	if(projectiles.len + settings.shield_count > projectile_limit)
		return reject("Shield capacity: [projectiles.len] live + [settings.shield_count] shield exceeds [projectile_limit]")
	var/list/positions = list()
	var/turf/C = get_turf(avatar)

	for(var/angle = 0; angle < 360; angle += 5)
		var/turf/T = locate(FLOOR(((C.x - 0.5) * world.icon_size + sin(angle) * settings.shield_radius) / world.icon_size, 1) + 1, FLOOR(((C.y - 0.5) * world.icon_size + cos(angle) * settings.shield_radius) / world.icon_size, 1) + 1, C.z)
		if(!contains(T) || T.density || !isopenturf(T))
			return reject("Frost Shield orbit: [terrain_reason(T)]; angle [angle], radius [settings.shield_radius]px")
		for(var/obj/O in T)
			if(O.density && !istype(O, /obj/projectile))
				return reject("Frost Shield orbit blocked by [O.type] at ([T.x],[T.y],[T.z])")

	for(var/direction in list(NORTH, SOUTH, EAST, WEST))
		var/turf/preferred = get_ranged_target_turf(C, direction, settings.add_radius)
		var/turf/chosen
		if(valid_floor(preferred))
			chosen = preferred
		else
			for(var/turf/T in range(1, preferred))
				if(valid_floor(T) && !(T in positions) && get_dir(C, T) == direction)
					chosen = T
					break
		if(!chosen || (chosen in positions))
			return reject("Spawn Adds has no free cardinal position in direction [direction], near ([preferred?.x],[preferred?.y],[C.z]) at [settings.add_radius] tiles")
		positions += chosen
	for(var/turf/T as anything in positions)
		var/mob/living/simple_animal/hostile/ratworld_lizicle/M = new(T)
		M.nexus = src
		M.icon = settings.add_icon
		M.icon_state = settings.add_state
		M.icon_living = settings.add_state
		M.icon_dead = settings.add_state
		M.move_to_delay = max(1, settings.add_move_delay)
		M.apply_visual_scale(settings.add_visual_scale)
		M.health = settings.add_health
		M.maxHealth = settings.add_health
		M.melee_damage_lower = settings.add_damage
		M.melee_damage_upper = settings.add_damage
		wave += M
		RegisterSignal(M, list(COMSIG_LIVING_DEATH, COMSIG_PARENT_QDELETING), PROC_REF(wave_member_lost))
	create_shield()
	avatar.visible_message(span_warning("A dense ring of killing frost shields the Avatar! Keep your distance and slay every Lizicle to break it!"))
	return TRUE

/datum/ratworld_encounter/frozen_nexus/proc/wave_member_lost(mob/living/M)
	SIGNAL_HANDLER
	UnregisterSignal(M, list(COMSIG_LIVING_DEATH, COMSIG_PARENT_QDELETING))
	wave -= M
	if(!wave.len && !clearing_wave)
		clear_shield()

/datum/ratworld_encounter/frozen_nexus/proc/create_shield()
	var/turf/C = get_turf(avatar)
	for(var/i in 0 to settings.shield_count - 1)
		var/angle = i * 360 / settings.shield_count
		var/obj/projectile/ratworld/frozen/P = make_projectile(angle, 0, settings.shield_damage)
		if(!P)
			clear_wave()
			return
		P.icon_state = "frost_vortex"
		P.sprite_angle_offset = 0
		P.lifetime = 0
		P.max_distance = 0
		P.repeat_hits = TRUE
		P.hit_interval = settings.shield_hit_interval
		P.cooldown_group = "frost_shield"
		P.px += sin(angle) * settings.shield_radius
		P.py += cos(angle) * settings.shield_radius
		P.forceMove(locate(FLOOR(P.px / world.icon_size, 1) + 1, FLOOR(P.py / world.icon_size, 1) + 1, C.z))
		P.pixel_x = P.px - (P.x - 0.5) * world.icon_size
		P.pixel_y = P.py - (P.y - 0.5) * world.icon_size
		P.set_orbit(C, settings.shield_radius, settings.shield_angular_speed)
		shield += P

/datum/ratworld_encounter/frozen_nexus/proc/clear_shield()
	QDEL_LIST(shield)

/datum/ratworld_encounter/frozen_nexus/proc/clear_wave()
	clearing_wave = TRUE
	clear_shield()
	for(var/mob/living/simple_animal/hostile/ratworld_lizicle/M as anything in wave.Copy())
		M.nexus = null
		qdel(M)
	wave.Cut()
	clearing_wave = FALSE
