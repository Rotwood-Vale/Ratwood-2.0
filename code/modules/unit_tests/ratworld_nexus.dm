/datum/unit_test/ratworld_nexus
	var/list/original_floors = list()
	var/datum/ratworld_encounter/frozen_nexus/nexus
	var/turf/center
	var/nexus_type = /datum/ratworld_encounter/frozen_nexus

/datum/unit_test/ratworld_nexus/New()
	..()
	center = locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z)
	SSpoint_ambience.begin_bulk_source_update("Frozen Nexus test arena")
	for(var/turf/T in block(locate(center.x - 10, center.y - 10, center.z), locate(center.x + 10, center.y + 10, center.z)))
		original_floors += list(list(T.x, T.y, T.z, T.type))
		T.ChangeTurf(/turf/open/floor/rogue/blocks)
	SSpoint_ambience.end_bulk_source_update()
	center = locate(center.x, center.y, center.z)
	nexus = new nexus_type(locate(center.x - 10, center.y - 10, center.z), locate(center.x + 10, center.y + 10, center.z), 42, center)
	allocated += nexus
	nexus.automatic = FALSE
	nexus.settings.wipe_grace = 10000
	nexus.begin()
	nexus.paused = TRUE

/datum/unit_test/ratworld_nexus/Destroy()
	. = ..()
	SSpoint_ambience.begin_bulk_source_update("Frozen Nexus arena restore")
	for(var/list/record as anything in original_floors)
		var/turf/T = locate(record[1], record[2], record[3])
		T.ChangeTurf(record[4])
	SSpoint_ambience.end_bulk_source_update()


/datum/unit_test/ratworld_nexus/proc/simulate(duration)
	for(var/tick in 1 to duration)
		if(!nexus.active)
			break
		nexus.paused = FALSE
		nexus.last_time = world.time - 1
		nexus.advance()
		while(nexus.run_in_progress && nexus.active)
			nexus.advance_projectiles()
		if(nexus.active && nexus.last_encounter_tick < nexus.clock)
			nexus.last_encounter_tick = nexus.clock
			nexus.encounter_tick()
		nexus.paused = TRUE
		CHECK_TICK

/datum/unit_test/ratworld_nexus/Run()
	TEST_ASSERT(nexus.avatar, "Avatar spawned")
	TEST_ASSERT_EQUAL(nexus.avatar.icon_state, "phase1", "Phase-one Avatar sprite")
	TEST_ASSERT(!nexus.avatar.anchored && nexus.avatar.move_resist == INFINITY, "Avatar uses native movement resistance instead of anchoring a mob")
	var/turf/old = get_turf(nexus.avatar)
	TEST_ASSERT(!nexus.avatar.Move(get_step(old, EAST)), "Ordinary movement immunity")
	TEST_ASSERT(!nexus.avatar.forceMove(get_step(old, EAST)), "Forced movement immunity")
	nexus.avatar.Stun(100)
	TEST_ASSERT(!nexus.avatar.IsStun(), "Conventional stun immunity")
	var/obj/projectile/ratworld/frozen/P = nexus.make_projectile(0, 0, 0)
	P.advance(1)
	TEST_ASSERT_EQUAL(P.rotation_cache, -90, "East-authored sprite points north at engine heading zero")
	P.set_linear(90, 0)
	P.advance(1)
	TEST_ASSERT_EQUAL(P.rotation_cache, 0, "Engine east matches original sprite orientation")

/datum/unit_test/ratworld_nexus/phases/Run()
	var/mob/living/simple_animal/hostile/ratworld_avatar/B = nexus.avatar
	nexus.invulnerable = TRUE
	B.adjustHealth(1000)
	TEST_ASSERT_EQUAL(B.health, B.maxHealth, "Manual invulnerability")
	nexus.invulnerable = FALSE
	for(var/expected_phase in 1 to 3)
		B.adjustHealth(10000000)
		TEST_ASSERT_EQUAL(B.health, B.maxHealth * (4 - expected_phase) / 4, "Overkill clamped at phase threshold")
		B.adjustHealth(10000000)
		TEST_ASSERT_EQUAL(B.health, B.maxHealth * (4 - expected_phase) / 4, "Burst cannot skip transition")
		TEST_ASSERT_EQUAL(nexus.phase, expected_phase, "Phase waits for transition gate")
		TEST_ASSERT_EQUAL(nexus.state, expected_phase == 3 ? "celestial" : "transition", "Mandatory transition state")
		simulate(expected_phase == 3 ? nexus.settings.celestial_duration : nexus.settings.phase_pause)
		TEST_ASSERT_EQUAL(nexus.phase, expected_phase + 1, "Transition completes on simulation clock")
		TEST_ASSERT_EQUAL(nexus.state, "combat", "Next phase accepts damage")
		TEST_ASSERT_EQUAL(B.icon_state, "phase[expected_phase + 1]", "Actual phase sprite selected")
	B.adjustHealth(10000000)
	TEST_ASSERT_EQUAL(nexus.state, "defeated", "Final death completes encounter")
	TEST_ASSERT_EQUAL(nexus.events.len, 0, "Death cancels events")
	TEST_ASSERT_EQUAL(nexus.projectiles.len, 0, "Death clears hazards")

/datum/unit_test/ratworld_nexus/shotguns/Run()
	for(var/phase in 1 to 4)
		nexus.reset(42)
		nexus.phase = phase
		nexus.begin()
		nexus.paused = TRUE
		TEST_ASSERT(nexus.start_attack("diagonal_shotguns"), "Shotgun starts")
		var/datum/frozen_nexus_cast/C = nexus.running[1]
		TEST_ASSERT_EQUAL(C.directions.len, min(phase, 3), "Phase-scaled distinct diagonals")
		var/list/seen = list()
		for(var/direction in C.directions)
			TEST_ASSERT(!(direction in seen), "Selection without replacement")
			seen += direction
		TEST_ASSERT_EQUAL(nexus.projectiles.len, 0, "Telegraph precedes damage")
		simulate(nexus.settings.shotgun_telegraph + 7 * nexus.settings.shotgun_row_interval + 2 * nexus.settings.shotgun_direction_stagger + 1)
		TEST_ASSERT_EQUAL(C.emitted, 72 * min(phase, 3), "Exact shotgun count, no truncated rows")
		TEST_ASSERT(nexus.peak_projectiles <= nexus.projectile_limit, "Active budget respected")
		for(var/obj/projectile/ratworld/frozen/P as anything in nexus.projectiles)
			TEST_ASSERT_EQUAL(P.hit_interval, 4, "Ordinary raid cooldown defaults to four ds")
			TEST_ASSERT_EQUAL(P.damage, 50, "Shotgun damage increased by twenty-five percent")
			TEST_ASSERT_EQUAL(P.damage_type, BURN, "Shotguns inflict native burn damage")
			TEST_ASSERT_EQUAL(P.velocity, 192, "Six tiles per second")
	var/list/first_directions = list()
	nexus.reset(42)
	nexus.phase = 4
	nexus.begin()
	nexus.start_attack("diagonal_shotguns")
	var/datum/frozen_nexus_cast/C = nexus.running[1]
	first_directions = C.directions.Copy()
	nexus.reset()
	nexus.phase = 4
	nexus.begin()
	nexus.start_attack("diagonal_shotguns")
	C = nexus.running[1]
	TEST_ASSERT_EQUAL(first_directions.Join(), C.directions.Join(), "Reset reproduces direction choices")

/datum/unit_test/ratworld_nexus/scheduler/Run()
	nexus.phase = 3
	nexus.projectile_limit = 216 + nexus.settings.shield_count - 1
	TEST_ASSERT(!nexus.start_attack("diagonal_shotguns"), "Reserve persistent slots before accepting 216 shots")
	TEST_ASSERT_EQUAL(nexus.events.len, 0, "Rejected attack queues no partial rows")
	nexus.projectile_limit = 260
	TEST_ASSERT(nexus.start_attack("diagonal_shotguns"), "Primary accepted")
	TEST_ASSERT(!nexus.start_attack("circling_frost"), "Explicit incompatibility enforced")
	TEST_ASSERT(nexus.start_attack("spawn_adds"), "Compatible secondary runs concurrently")
	TEST_ASSERT_EQUAL(nexus.running.len, 2, "Independent category slots")
	TEST_ASSERT(!nexus.start_attack("diagonal_shotguns"), "Category cannot overlap itself")
	TEST_ASSERT(nexus.force_attack("circling_frost"), "Admin can force independent attacks")
	for(var/datum/frozen_nexus_cast/running as anything in nexus.running)
		TEST_ASSERT(running.definition.id != "diagonal_shotguns", "Force cancels incompatible cast and its future rows")
	nexus.force_transition()
	TEST_ASSERT_EQUAL(nexus.state, "celestial", "Celestial preempts all categories")
	TEST_ASSERT_EQUAL(nexus.running.len, 0, "Celestial cancels active casts")
	TEST_ASSERT_EQUAL(nexus.events.len, 1, "Only intermission completion remains queued")
	TEST_ASSERT_EQUAL(nexus.projectiles.len, 0, "Celestial clears persistent hazards")
	TEST_ASSERT_EQUAL(nexus.wave.len, 0, "Celestial clears summons")
	TEST_ASSERT(!nexus.start_attack("spawn_adds"), "No attacks during Celestial")
	nexus.reset()
	TEST_ASSERT_EQUAL(nexus.events.len, 0, "Reset cancels Celestial callback")
	nexus.begin()
	var/datum/frozen_nexus_attack/A = nexus.attacks[1]
	A.min_phase = 2
	TEST_ASSERT(!nexus.start_attack("diagonal_shotguns"), "Phase eligibility enforced")
	nexus.phase = 2
	TEST_ASSERT(nexus.start_attack("diagonal_shotguns"), "Eligible phase accepted")
	var/datum/frozen_nexus_cast/C = nexus.running[1]
	C.finish()
	TEST_ASSERT(!nexus.start_attack("diagonal_shotguns"), "Cooldown remains after early cast completion")
	nexus.clock += nexus.settings.shotgun_cooldown
	TEST_ASSERT(nexus.start_attack("diagonal_shotguns"), "Cooldown expires on simulation clock")
	nexus.reset()
	nexus.phase = 3
	nexus.begin()
	var/obj/structure/blocker = allocate(/obj/structure, locate(center.x + 2, center.y + 2, center.z))
	blocker.density = TRUE
	TEST_ASSERT(!nexus.start_attack("diagonal_shotguns"), "Unsafe terrain refuses the entire attack")
	TEST_ASSERT_EQUAL(nexus.events.len, 0, "Unsafe arena does not produce partial safe lanes")

/datum/unit_test/ratworld_nexus/frost/Run()
	for(var/phase in 1 to 4)
		nexus.reset()
		nexus.phase = phase
		nexus.begin()
		nexus.paused = TRUE
		TEST_ASSERT(nexus.start_attack("circling_frost"), "Circling Frost starts")
		var/datum/frozen_nexus_cast/C = nexus.running[1]
		simulate(nexus.settings.frost_telegraph + 1)
		TEST_ASSERT_EQUAL(nexus.projectiles.len, nexus.settings.frost_count * nexus.settings.frost_phase_lines[phase], "Every phase-dependent line deploys together")
		var/obj/projectile/ratworld/frozen/first = nexus.projectiles[1]
		TEST_ASSERT_EQUAL(first.motion, "linear", "Frost initially travels south")
		simulate(8)
		TEST_ASSERT_EQUAL(first.motion, "stationary", "Frost parks at its own radius")
		var/travel_time = CEILING((nexus.settings.frost_first_radius + (nexus.settings.frost_count - 1) * nexus.settings.frost_spacing) / nexus.settings.frost_speed * 10, 1)
		simulate(travel_time + nexus.settings.frost_wait)
		for(var/obj/projectile/ratworld/frozen/P as anything in nexus.projectiles)
			TEST_ASSERT_EQUAL(P.motion, "orbital", "Frost enters orbit")
			TEST_ASSERT_EQUAL(P.orbit_radius, P.assigned_radius, "Assigned orbital radius preserved")
			var/actual_radius = sqrt((P.px - (center.x - 0.5) * world.icon_size) ** 2 + (P.py - (center.y - 0.5) * world.icon_size) ** 2)
			TEST_ASSERT(abs(actual_radius - P.assigned_radius) < 0.01, "Cosmetic Avatar offsets do not displace orbit center")
			TEST_ASSERT_EQUAL(P.angular_speed, C.frost_plan.direction * nexus.settings.frost_phase_speeds[phase], "All lines share the current phase speed and direction")

/datum/unit_test/ratworld_nexus/adds/Run()
	var/obj/structure/blocker = allocate(/obj/structure, locate(center.x + nexus.settings.add_radius, center.y, center.z))
	blocker.density = TRUE
	TEST_ASSERT(nexus.spawn_wave(), "Four valid cardinal adds spawn")
	for(var/mob/living/add as anything in nexus.wave)
		TEST_ASSERT(add.loc != blocker.loc, "Add placement avoids blocked terrain")
	var/mob/living/simple_animal/hostile/ratworld_lizicle/L = nexus.wave[1]
	TEST_ASSERT_EQUAL(L.move_to_delay, 7, "Seven-ds pursuit delay")
	L.Goto(get_step(get_turf(L), EAST), 1, 0)
	TEST_ASSERT_EQUAL(L.last_walk_delay, 7, "Inherited pursuit cannot accelerate Lizicles")
	walk(L, 0)
	TEST_ASSERT_EQUAL(L.icon_state, "idle", "Supplied Lizicle idle state")
	TEST_ASSERT_EQUAL(nexus.wave.len, 4, "Wave owns exactly four adds")
	TEST_ASSERT_EQUAL(nexus.shield.len, nexus.settings.shield_count, "Wave starts configured shield population")
	TEST_ASSERT(!nexus.spawn_wave(), "No accumulating waves")
	var/obj/projectile/ratworld/frozen/P = nexus.shield[1]
	TEST_ASSERT_EQUAL(P.lifetime, 0, "Shield has no timer-based expiration")
	TEST_ASSERT(P.repeat_hits && P.piercing, "Shield can repeat and pierce")
	TEST_ASSERT_EQUAL(nexus.shield.len, 24, "Dense default shield population")
	TEST_ASSERT_EQUAL(P.orbit_radius, 48, "Melee-range radius")
	TEST_ASSERT_EQUAL(P.angular_speed, 90, "Faster default orbit")
	TEST_ASSERT_EQUAL(P.hit_interval, 4, "Four-ds shared shield cooldown")
	TEST_ASSERT_EQUAL(P.icon_state, "frost_vortex", "Native shield sprite")
	TEST_ASSERT_EQUAL(P.damage, 35, "Shield damage")
	TEST_ASSERT_EQUAL(P.damage_type, BURN, "Shield burn damage")
	TEST_ASSERT(nexus.shield_blocks_melee(), "Melee protection enabled by default")
	var/mob/living/ratworld_test_target/unregistered = allocate(/mob/living/ratworld_test_target, get_step(center, NORTH))
	for(var/tick in 1 to 50)
		simulate(1)
		TEST_ASSERT_EQUAL(nexus.live_shield_count(), 24, "All shield projectiles remain alive around a dense unregistered body")
		var/list/positions = list()
		for(var/obj/projectile/ratworld/frozen/shot as anything in nexus.shield)
			var/key = "[round(shot.px, 0.1)],[round(shot.py, 0.1)]"
			TEST_ASSERT(!(key in positions), "Shield slots occupy distinct angular positions")
			positions += key
	TEST_ASSERT_EQUAL(unregistered.impacts, 0, "Nonparticipants neither absorb nor receive encounter hazards")
	P.advance(1)
	TEST_ASSERT(abs(sqrt((P.px - (center.x - 0.5) * 32) ** 2 + (P.py - (center.y - 0.5) * 32) ** 2) - 48) < 0.01, "Shield uses logical center")
	var/mob/living/ratworld_test_target/H = allocate(/mob/living/ratworld_test_target, get_step(center, NORTH))
	nexus.register(H)
	P.try_hit(H)
	var/obj/projectile/ratworld/frozen/other = nexus.shield[2]
	other.try_hit(H)
	TEST_ASSERT_EQUAL(H.impacts, 1, "Shield population shares one player cooldown")
	nexus.clock += 4
	P.try_hit(H)
	TEST_ASSERT_EQUAL(H.impacts, 2, "Same shield shot can hit again after four ds")
	nexus.settings.shield_melee_immune = TRUE
	TEST_ASSERT(nexus.shield_blocks_melee(), "Optional melee gate active")
	var/health_before = nexus.avatar.health
	TEST_ASSERT(!nexus.avatar.attacked_by(null, null), "Melee rejected before weapon/armor side effects")
	TEST_ASSERT_EQUAL(nexus.avatar.health, health_before, "Melee gate prevents damage")
	nexus.avatar.adjustHealth(10)
	TEST_ASSERT_EQUAL(nexus.avatar.health, health_before - 10, "Gate does not suppress other damage paths")
	nexus.settings.shield_melee_immune = FALSE
	TEST_ASSERT(!nexus.shield_blocks_melee(), "Melee immunity can be disabled while shield remains")
	nexus.settings.shield_melee_immune = TRUE
	var/mob/living/M = nexus.wave[1]
	TEST_ASSERT(nexus.projectile_ignores(P, M), "Friendly summon does not intercept shield")
	for(var/i in 1 to 3)
		M = nexus.wave[1]
		M.death()
		TEST_ASSERT_EQUAL(nexus.shield.len, nexus.settings.shield_count, "Shield persists while any wave member survives")
	M = nexus.wave[1]
	M.death()
	TEST_ASSERT_EQUAL(nexus.shield.len, 0, "Final add death clears shield synchronously")
	TEST_ASSERT_EQUAL(nexus.wave.len, 0, "Wave tracking released")
	TEST_ASSERT(!nexus.shield_blocks_melee(), "No gate after final add")
	TEST_ASSERT(nexus.spawn_wave(), "A completed wave permits the next wave")
	nexus.reset()
	TEST_ASSERT_EQUAL(nexus.wave.len, 0, "Reset removes summons")
	TEST_ASSERT(!nexus.shield_blocks_melee(), "Reset clears melee protection")
	TEST_ASSERT_EQUAL(nexus.projectiles.len, 0, "Reset removes shields")
	nexus.begin()
	nexus.settings.shield_count = 5
	TEST_ASSERT_EQUAL(nexus.persistent_capacity(), 5, "Reservation tracks configurable count")
	TEST_ASSERT(nexus.spawn_wave(), "Nondefault shield count supported")
	TEST_ASSERT_EQUAL(nexus.shield.len, 5, "No hardcoded three/twelve in emission")
	qdel(nexus.shield[1])
	nexus.clock = nexus.next_wipe_check
	nexus.encounter_tick()
	TEST_ASSERT_EQUAL(nexus.shield.len, 5, "Repair tracks configured count")
	nexus.clear_wave()
	nexus.settings.shield_count = 12
	TEST_ASSERT(nexus.spawn_wave(), "Original twelve-shot configuration remains supported")
	simulate(50)
	TEST_ASSERT_EQUAL(nexus.live_shield_count(), 12, "All twelve configured shots remain active")
	nexus.phase = 4
	nexus.avatar.adjustHealth(nexus.avatar.maxHealth)
	TEST_ASSERT(!nexus.shield_blocks_melee(), "Boss completion clears melee immunity")
	TEST_ASSERT_EQUAL(nexus.live_shield_count(), 0, "Boss completion clears shield")

/datum/unit_test/ratworld_nexus/adaptive_frost/Run()
	nexus.bottom_left = locate(center.x - 3, center.y - 3, center.z)
	nexus.top_right = locate(center.x + 3, center.y + 3, center.z)
	nexus.phase = 3
	TEST_ASSERT(nexus.start_attack("circling_frost"), "Complete safe layout fits a smaller arena")
	var/datum/frozen_nexus_cast/C = nexus.running[1]
	TEST_ASSERT_EQUAL(C.frost_plan.count, 3, "Adapt both complete lines equally")
	TEST_ASSERT(C.frost_plan.spacing >= 32, "Keep tile-sized radial spacing")
	TEST_ASSERT(C.frost_plan.outer_radius <= 111, "Full orbit fits bounds")
	var/expected = C.frost_plan.count * C.frost_plan.line_count
	TEST_ASSERT_EQUAL(C.reservation, expected, "Reserve actual complete adaptive pattern")
	simulate(nexus.settings.frost_telegraph + 40)
	TEST_ASSERT_EQUAL(C.emitted, expected, "Emit all adaptive shots")
	TEST_ASSERT_EQUAL(nexus.projectiles.len, expected, "No orbit lost to boundaries")
	C.finish()
	nexus.settings.frost_adapt_arena = FALSE
	TEST_ASSERT(!nexus.force_attack("circling_frost"), "Strict mode keeps validation")
	TEST_ASSERT(findtext(nexus.last_rejection, "boundary"), "Boundary rejection names failed condition")
	TEST_ASSERT(findtext(nexus.last_rejection, "bounds"), "Boundary diagnostics include coordinates")
	nexus.settings.frost_adapt_arena = TRUE
	var/obj/structure/blocker = allocate(/obj/structure, get_step(center, SOUTH))
	blocker.density = TRUE
	TEST_ASSERT(!nexus.force_attack("circling_frost"), "Adjacent obstacle cannot be bypassed by adapting")
	TEST_ASSERT(findtext(nexus.last_rejection, "Dense /obj/structure"), "Obstacle type in diagnostic")
	TEST_ASSERT(findtext(nexus.last_rejection, "([blocker.x],[blocker.y],[blocker.z])"), "Obstacle coordinates in diagnostic")
	qdel(blocker)
	nexus.projectile_limit = nexus.settings.shield_count + expected - 1
	TEST_ASSERT(!nexus.force_attack("circling_frost"), "Adaptive reservation enforces capacity")
	TEST_ASSERT(findtext(nexus.last_rejection, "Capacity"), "Capacity rejection is explicit")
	nexus.projectile_limit = nexus.settings.shield_count + expected
	TEST_ASSERT(nexus.force_attack("circling_frost"), "Actual adapted count fits capacity, without reserving the oversized original")

/datum/unit_test/ratworld_nexus/lizicle_scale/Run()
	TEST_ASSERT_EQUAL(nexus.settings.add_visual_scale, 1.5, "Raid Lizicles default to 1.5x scale")
	for(var/scale in list(1, 1.5, 2))
		nexus.clear_wave()
		nexus.settings.add_visual_scale = scale
		TEST_ASSERT(nexus.spawn_wave(), "Configured visual scale permits normal complete summon wave")
		var/mob/living/simple_animal/hostile/ratworld_lizicle/M = nexus.wave[1]
		var/matrix/appearance = M.transform
		TEST_ASSERT_EQUAL(appearance.a, scale, "Horizontal appearance scale")
		TEST_ASSERT_EQUAL(appearance.e, scale, "Vertical appearance scale")
		TEST_ASSERT_EQUAL(appearance.c, 0, "Scaling keeps icon horizontally centered")
		TEST_ASSERT_EQUAL(appearance.f, 0, "Scaling keeps icon vertically centered")
		TEST_ASSERT_EQUAL(M.pixel_x, initial(M.pixel_x), "No cosmetic horizontal displacement")
		TEST_ASSERT_EQUAL(M.pixel_y, initial(M.pixel_y), "No cosmetic vertical displacement")
		TEST_ASSERT_EQUAL(M.bound_width, initial(M.bound_width), "Collision width unchanged")
		TEST_ASSERT_EQUAL(M.bound_height, initial(M.bound_height), "Collision height unchanged")
		TEST_ASSERT_EQUAL(M.density, initial(M.density), "Collision density unchanged")
		TEST_ASSERT_EQUAL(M.health, nexus.settings.add_health, "Combat health unchanged")
		TEST_ASSERT_EQUAL(M.melee_damage_upper, nexus.settings.add_damage, "Combat damage unchanged")
		TEST_ASSERT_EQUAL(M.move_to_delay, 7, "Pursuit cadence unchanged")
		M.apply_visual_scale(scale)
		M.apply_visual_scale(scale)
		M.AttackingTarget()
		appearance = M.transform
		TEST_ASSERT_EQUAL(appearance.a, scale, "Repeated scaling and attack state do not compound scale")
		TEST_ASSERT_EQUAL(M.icon_state, "attack", "Original attack state remains in use")
		TEST_ASSERT_EQUAL(nexus.live_shield_count(), nexus.settings.shield_count, "Visual scale preserves shield ownership")
	nexus.reset()
	TEST_ASSERT_EQUAL(nexus.wave.len, 0, "Scaled summons clean up normally")

/datum/unit_test/ratworld_nexus/telegraphs/Run()
	TEST_ASSERT(nexus.start_attack("diagonal_shotguns"), "Telegraphed attack starts")
	var/datum/frozen_nexus_cast/C = nexus.running[1]
	TEST_ASSERT(C.markers.len > 3, "Warn the full cone, not three points")
	for(var/obj/effect/temp_visual/telegraph/indicator as anything in C.markers)
		TEST_ASSERT(istype(indicator, /obj/effect/temp_visual/telegraph/frozen_nexus), "Reuse native telegraph hierarchy")
		TEST_ASSERT_EQUAL(indicator.icon, 'icons/effects/telegraph.dmi', "Native warning artwork")
		TEST_ASSERT_EQUAL(indicator.icon_state, "warning", "Dedicated animated warning state")
		TEST_ASSERT(indicator.managed_lifetime, "Simulation owns marker lifetime")
	var/angle = C.directions[1]
	var/turf/hot = locate(center.x + round(sin(angle) * 4), center.y + round(cos(angle) * 4), center.z)
	TEST_ASSERT(hot in C.warning_turfs, "Selected diagonal warned")
	var/turf/safe = locate(center.x - round(sin(angle) * 4), center.y - round(cos(angle) * 4), center.z)
	TEST_ASSERT(!(safe in C.warning_turfs), "Opposite safe diagonal stays unmarked")

	for(var/ray in 0 to 8)
		var/heading = angle - nexus.settings.shotgun_spread / 2 + ray * nexus.settings.shotgun_spread / 8
		for(var/distance = 0; distance <= nexus.settings.shotgun_range; distance += 4)
			var/px = (center.x - 0.5) * 32 + sin(heading) * distance
			var/py = (center.y - 0.5) * 32 + cos(heading) * distance
			var/turf/T = locate(FLOOR(px / 32, 1) + 1, FLOOR(py / 32, 1) + 1, center.z)
			if(nexus.contains(T))
				TEST_ASSERT(T in C.warning_turfs, "Actual shotgun ray tiles are warned")
	var/list/markers = C.markers.Copy()
	sleep(35)
	var/obj/effect/paused_marker = markers[1]
	TEST_ASSERT(!QDELETED(paused_marker), "Paused telegraph outlives native real-time duration")
	simulate(nexus.settings.shotgun_telegraph)
	TEST_ASSERT_EQUAL(C.markers.len, 0, "Native indicators removed when firing begins")
	for(var/obj/effect/indicator as anything in markers)
		TEST_ASSERT(QDELETED(indicator), "All warning atoms deleted")
	nexus.force_attack("diagonal_shotguns")
	C = nexus.running[1]
	markers = C.markers.Copy()
	nexus.force_transition()
	for(var/obj/effect/indicator as anything in markers)
		TEST_ASSERT(QDELETED(indicator), "Phase transition cancels indicators")

/datum/unit_test/ratworld_nexus/wipe_and_cancel/Run()
	nexus.settings.wipe_grace = 3
	nexus.settings.wipe_check_interval = 1
	nexus.next_wipe_check = 0
	nexus.start_attack("diagonal_shotguns")
	simulate(5)
	TEST_ASSERT_EQUAL(nexus.state, "idle", "Empty encounter wipes after grace")
	TEST_ASSERT_EQUAL(nexus.events.len, 0, "Wipe cancels queued barrage")
	nexus.settings.wipe_grace = 10000
	nexus.begin()
	nexus.phase = 4
	nexus.start_attack("diagonal_shotguns")
	simulate(nexus.settings.shotgun_telegraph + 10)
	TEST_ASSERT(nexus.projectiles.len, "Barrage active before termination")
	nexus.stop("test termination")
	TEST_ASSERT_EQUAL(nexus.reserved, 0, "Termination releases reservations")
	TEST_ASSERT_EQUAL(nexus.running.len, 0, "Termination releases casts")
	TEST_ASSERT_EQUAL(nexus.events.len, 0, "Termination cancels all emissions")
	TEST_ASSERT_EQUAL(nexus.projectiles.len, 0, "Termination clears live barrage")


/datum/unit_test/ratworld_nexus/revolutions/Run()
	for(var/list/scenario as anything in list(list(1, 42), list(2, 400), list(3, 42), list(4, 400)))
		var/phase = scenario[1]
		nexus.reset(scenario[2])
		nexus.phase = phase
		nexus.begin()
		nexus.paused = TRUE
		TEST_ASSERT(nexus.start_attack("circling_frost"), "Sustained frost starts")
		var/datum/frozen_nexus_cast/C = nexus.running[1]
		var/start = nexus.settings.frost_telegraph + CEILING(C.frost_plan.outer_radius / nexus.settings.frost_speed * 10, 1) + nexus.settings.frost_wait
		simulate(start)
		var/list/shots = nexus.projectiles.Copy()
		var/mob/living/ratworld_test_target/A = allocate(/mob/living/ratworld_test_target, locate(center.x + 2, center.y, center.z))
		var/mob/living/ratworld_test_target/B = allocate(/mob/living/ratworld_test_target, get_turf(A))
		nexus.register(A)
		nexus.register(B)
		var/list/turns = list()
		var/cx = (center.x - 0.5) * 32
		var/cy = (center.y - 0.5) * 32
		for(var/tick in 1 to 119)
			var/list/previous = list()
			for(var/obj/projectile/ratworld/frozen/P as anything in shots)
				TEST_ASSERT(!QDELETED(P), "Every complete line survives the full orbit window")
				previous[P] = delta_to_angle(P.px - cx, P.py - cy)
			simulate(1)
			for(var/obj/projectile/ratworld/frozen/P as anything in shots)
				TEST_ASSERT(!QDELETED(P), "No premature lifetime expiration")
				var/change = closer_angle_difference(previous[P], delta_to_angle(P.px - cx, P.py - cy))
				turns[P] += change
				TEST_ASSERT(abs(sqrt((P.px - cx) ** 2 + (P.py - cy) ** 2) - P.assigned_radius) < 0.1, "Movement budget preserves exact radius for every step")
				TEST_ASSERT_EQUAL(P.damage_type, BURN, "Orbital frost damage type")
				TEST_ASSERT_EQUAL(P.damage, 30, "Orbital frost damage")
				var/obj/projectile/ratworld/frozen/reference = shots[1]
				TEST_ASSERT(abs(closer_angle_difference(reference.heading + (P.frost_line - 1) * 360 / C.frost_plan.line_count, P.heading)) < 0.01, "Equal angular separation is preserved every step")
		for(var/obj/projectile/ratworld/frozen/P as anything in shots)
			TEST_ASSERT(abs(turns[P]) > 360, "Actual position completes a full revolution at the new slower speed")
			TEST_ASSERT(abs(abs(turns[P]) - C.frost_plan.angular_speed * 11.9) < 1, "Elapsed-time angular displacement matches requested speed")
			TEST_ASSERT(turns[P] * C.frost_plan.direction > 0, "Every line keeps the cast's chosen direction")
		TEST_ASSERT(A.impacts >= 2 && B.impacts >= 2, "Repeated revolutions sweep and damage both stacked participants")
		TEST_ASSERT(A.impacts <= 30 && B.impacts <= 30, "Shared four-ds cooldown bounds orbital damage")
		qdel(A)
		qdel(B)
		simulate(3)
		TEST_ASSERT_EQUAL(nexus.projectiles.len, 0, "Orbital window finishes and clears every line")
		TEST_ASSERT_EQUAL(nexus.reserved, 0, "Finished orbit releases reservation")

	nexus.reset()
	nexus.settings.frost_phase_speeds[3] = 360
	nexus.phase = 3
	nexus.begin()
	var/datum/frozen_nexus_frost_plan/plan = nexus.resolve_frost_plan()
	TEST_ASSERT(plan.outer_radius * (360 * 0.1 * (3.14159265 / 180)) <= 64.01, "Resolved arc fits engine movement budget")
	qdel(plan)

	var/obj/projectile/ratworld/frozen/P = nexus.make_projectile(0, 0, 0)
	P.px += 64
	P.heading = 90
	P.set_orbit(center, 64, 120)
	for(var/tick in 1 to 30)
		P.advance(0.25)
		P.advance(0.75)
	TEST_ASSERT(abs(closer_angle_difference(90, delta_to_angle(P.px - (center.x - 0.5) * 32, P.py - (center.y - 0.5) * 32))) < 0.1, "Unequal elapsed steps complete an exact full revolution")

/datum/unit_test/ratworld_nexus/fast_native_collision/Run()
	var/mob/living/carbon/human/consistent/ratworld_armor_target/H = allocate(/mob/living/carbon/human/consistent/ratworld_armor_target, locate(center.x + 2, center.y, center.z))
	var/obj/projectile/ratworld/frozen/P = nexus.make_projectile(90, 192, 40)
	for(var/tick in 1 to 4)
		P.advance(1)
	TEST_ASSERT_EQUAL(H.getFireLoss(), 0, "Reproduce unregistered live body being ignored by Nexus hazards")
	TEST_ASSERT_EQUAL(H.armor_checks, 0, "Eligibility failure precedes native hit handling")
	nexus.clear()
	nexus.register_lab_participants(H)
	TEST_ASSERT_EQUAL(H.ratworld_encounter, nexus, "Lab setup enrolls current tester without a separate registration step")
	TEST_ASSERT(!nexus.register(nexus.avatar), "Encounter shooter cannot accidentally become a friendly participant")
	P = nexus.make_projectile(90, 192, 40)
	for(var/tick in 1 to 4)
		nexus.clock++
		P.advance(1)
		TEST_ASSERT_EQUAL(P.x, FLOOR(P.px / 32, 1) + 1, "Collision turf follows continuous projectile coordinates")

		TEST_ASSERT(abs((P.x - 0.5) * 32 + P.pixel_x - P.px) < 1, "Rendered endpoint matches collision endpoint within one display pixel")
	TEST_ASSERT(H.getFireLoss() > 0, "Fast projectile sweep dispatches actual native BURN damage")
	TEST_ASSERT_EQUAL(H.armor_checks, 1, "Stationary human hit exactly once along the traveled path")
	nexus.clear()
	H.forceMove(get_step(center, NORTH))
	var/turf/hot = get_step(center, EAST)
	nexus.cell(hot)
	H.forceMove(hot)
	P = nexus.make_projectile(90, 640, 40)
	P.advance(1)
	TEST_ASSERT_EQUAL(H.armor_checks, 2, "Moving player invalidates occupancy; intermediate turf hit at 640px/s")
	TEST_ASSERT(P.x > H.x, "Hit occurs before projectile final turf, preventing tunneling")
	nexus.clear()
	var/burn_before = H.getFireLoss()
	P = nexus.make_projectile(90, 640, 40)
	P.visual_only = TRUE
	P.advance(1)
	TEST_ASSERT_EQUAL(H.getFireLoss(), burn_before, "Fast visual-only projectile remains harmless")
	TEST_ASSERT_EQUAL(H.armor_checks, 2, "Harmless visual never reaches native combat callbacks")
	nexus.clear()
	H.forceMove(get_step(center, NORTH))
	P = nexus.make_projectile(0, 0, 30)
	nexus.cell(center)
	nexus.paused = FALSE
	H.forceMove(center)
	P.advance(1)
	nexus.paused = TRUE
	TEST_ASSERT_EQUAL(H.armor_checks, 3, "Moving into stationary projectile hits without waiting for projectile travel")
	TEST_ASSERT_EQUAL(H.getBruteLoss(), 0, "All swept frost impacts retain BURN type")
	nexus.clear()
	TEST_ASSERT(nexus.start_attack("diagonal_shotguns"), "Actual shotgun cast starts for collision integration")
	var/datum/frozen_nexus_cast/C = nexus.running[1]
	var/angle = C.directions[1]
	var/turf/hot_diagonal = locate(center.x + round(sin(angle) * 3), center.y + round(cos(angle) * 3), center.z)
	var/mob/living/carbon/human/consistent/ratworld_armor_target/player = allocate(/mob/living/carbon/human/consistent/ratworld_armor_target, hot_diagonal)
	nexus.register_lab_participants(player)
	simulate(nexus.settings.shotgun_telegraph - 1)
	TEST_ASSERT_EQUAL(player.getFireLoss(), 0, "Actual shotgun warnings remain harmless to registered human")
	simulate(8)
	TEST_ASSERT(player.getFireLoss() > 0 && player.armor_checks > 0, "Actual fast shotgun rows reach native human BURN handling")

/datum/unit_test/ratworld_nexus/deployment/Run()
	for(var/phase in 1 to 4)
		nexus.reset(42)
		nexus.begin()
		TEST_ASSERT(nexus.set_lab_phase(phase), "Admin can select exact isolated phase")
		nexus.paused = TRUE
		TEST_ASSERT(nexus.force_attack("circling_frost", TRUE), "Isolated current-phase frost starts")
		var/datum/frozen_nexus_cast/C = nexus.running[1]
		TEST_ASSERT_EQUAL(C.frost_plan.phase, phase, "Plan snapshots actual encounter phase")
		TEST_ASSERT_EQUAL(C.frost_plan.line_count, phase + 1, "Two/three/four/five line progression")
		TEST_ASSERT_EQUAL(C.frost_plan.angular_speed, 40 + phase * 5, "45/50/55/60 degree progression")
		TEST_ASSERT_EQUAL(C.reservation, (phase + 1) * nexus.settings.frost_count, "Reserve every projectile in every complete line")
		TEST_ASSERT(!nexus.automatic && nexus.isolated_test, "Automatic scheduling cannot overwrite isolated phase test")
		simulate(nexus.settings.frost_telegraph - 1)
		TEST_ASSERT_EQUAL(nexus.projectiles.len, 0, "All lines wait for warning deadline")
		simulate(1)
		TEST_ASSERT_EQUAL(nexus.projectiles.len, C.reservation, "Every line deploys simultaneously")
		TEST_ASSERT_EQUAL(C.markers.len, 0, "All warnings clear on common deployment")
		var/list/lines = list()
		for(var/obj/projectile/ratworld/frozen/P as anything in nexus.projectiles)
			lines |= P.frost_line
			TEST_ASSERT_EQUAL(P.line_angle, 180 + (P.frost_line - 1) * 360 / (phase + 1), "Evenly spaced initial angular positions")
			TEST_ASSERT_EQUAL(P.age, 1, "No deployment desynchronization")
		TEST_ASSERT_EQUAL(lines.len, phase + 1, "Actual spawned lines match selected phase")
		nexus.stop("phase test cleanup")
		TEST_ASSERT_EQUAL(nexus.projectiles.len, 0, "Each phase cleans up all complete lines")
		TEST_ASSERT_EQUAL(nexus.events.len, 0, "No reversal or delayed deployment callbacks survive")
		TEST_ASSERT_EQUAL(nexus.reserved, 0, "Phase reservations released")
	var/list/directions = list()
	for(var/seed in list(42, 400))
		nexus.reset(seed)
		nexus.begin()
		nexus.paused = TRUE
		nexus.force_attack("circling_frost", TRUE)
		var/datum/frozen_nexus_cast/C = nexus.running[1]
		var/direction = C.frost_plan.direction
		directions |= direction
		nexus.reset(seed)
		nexus.begin()
		nexus.paused = TRUE
		nexus.force_attack("circling_frost", TRUE)
		C = nexus.running[1]
		TEST_ASSERT_EQUAL(C.frost_plan.direction, direction, "Seed reproduces the single direction choice")
	TEST_ASSERT_EQUAL(directions.len, 2, "Both clockwise and counterclockwise casts are supported")


/datum/unit_test/ratworld_nexus/navigation/Run()
	for(var/phase in 1 to 4)
		for(var/seed in list(42, 400))
			nexus.reset(seed)
			nexus.phase = phase
			nexus.debug_collision = TRUE
			nexus.begin()
			nexus.paused = TRUE
			TEST_ASSERT(nexus.spawn_wave(), "Navigation includes persistent shield")
			TEST_ASSERT(nexus.start_attack("circling_frost"), "Phase-scaled common rotation starts")
			var/list/reachable = list(locate(center.x + 2, center.y + 2, center.z))
			for(var/interval in 1 to 60)
				for(var/turf/T as anything in nexus.painted_turfs)
					T.color = nexus.painted_turfs[T]
				nexus.painted_turfs.Cut()
				simulate(3)
				var/list/next = list()
				for(var/turf/origin as anything in reachable)
					if(origin in nexus.painted_turfs)
						continue
					for(var/turf/destination as anything in list(origin, get_step(origin, NORTH), get_step(origin, SOUTH), get_step(origin, EAST), get_step(origin, WEST)))
						var/radius = sqrt((destination.x - center.x) ** 2 + (destination.y - center.y) ** 2) * 32
						if(radius < 64 || radius > 160 || (destination in nexus.painted_turfs))
							continue
						next |= destination
				reachable = next
				TEST_ASSERT(reachable.len, "Walking route survives phase [phase], seed [seed], interval [interval], at accessible inner radii")
			TEST_ASSERT(nexus.peak_projectiles <= nexus.projectile_limit, "Walking-safe pattern and shield respect capacity")

/datum/unit_test/ratworld_nexus/native_burn/Run()
	var/mob/living/carbon/human/consistent/ratworld_armor_target/H = allocate(/mob/living/carbon/human/consistent/ratworld_armor_target, get_step(center, EAST))
	nexus.register(H)
	var/obj/projectile/ratworld/frozen/P = nexus.make_projectile(0, 0, 40)
	P.try_hit(H)
	TEST_ASSERT(H.getFireLoss() > 0, "Native human bullet_act applies BURN through armor and apply_damage")
	TEST_ASSERT_EQUAL(H.getBruteLoss(), 0, "Frost does not inflict brute damage")
	var/burn = H.getFireLoss()
	P.try_hit(H)
	TEST_ASSERT_EQUAL(H.getFireLoss(), burn, "Cooldown prevents repeated native combat side effects")
	TEST_ASSERT_EQUAL(H.armor_checks, 1, "Cooldown precedes native armor dispatch")
	TEST_ASSERT_EQUAL(P.damage, 40, "Native combat preserves piercing projectile payload")
	TEST_ASSERT(isnull(P.woundclass), "Frost does not accidentally inherit a physical puncture wound class")
	var/obj/item/clothing/suit/roguetown/armor/plate/armor = allocate(/obj/item/clothing/suit/roguetown/armor/plate, get_turf(H))
	armor.forceMove(H)
	H.wear_armor = armor
	nexus.clock += 4
	var/obj/projectile/ratworld/frozen/Q = nexus.make_projectile(0, 0, 40)
	Q.try_hit(H)
	TEST_ASSERT_EQUAL(H.armor_checks, 2, "Frost traverses actual plate armor check")
	var/integrity_after = armor.obj_integrity
	Q.try_hit(H)
	TEST_ASSERT_EQUAL(armor.obj_integrity, integrity_after, "Cooldown prevents additional armor wear")
	H.wear_armor = null
	armor.forceMove(get_turf(H))


	P.repeat_hits = TRUE
	var/reached_critical = FALSE
	for(var/hit in 1 to 100)
		nexus.clock += 4
		P.try_hit(H)
		if(H.stat == UNCONSCIOUS)
			reached_critical = TRUE
		if(H.stat == DEAD)
			break
	TEST_ASSERT(reached_critical, "Native repeated chest burns reach hard critical state")
	TEST_ASSERT_EQUAL(H.stat, DEAD, "Native mindless burn threshold reaches death")

/datum/unit_test/ratworld_nexus/isolated/Run()
	nexus.automatic = TRUE
	nexus.settings.wipe_grace = 1
	TEST_ASSERT(nexus.start_attack("spawn_adds"), "Existing compatible wave")
	TEST_ASSERT(nexus.force_attack("circling_frost", TRUE), "Lab isolates selected attack")
	TEST_ASSERT(!nexus.automatic && nexus.isolated_test, "Automatic scheduling disabled for isolated preview")
	TEST_ASSERT_EQUAL(nexus.wave.len, 0, "Other mechanics cleared for isolated preview")
	simulate(100)
	TEST_ASSERT_EQUAL(nexus.state, "combat", "Ghost preview survives ordinary empty-arena wipe grace")
	TEST_ASSERT_EQUAL(nexus.running.len, 1, "Only selected mechanic is running")
	var/datum/frozen_nexus_cast/C = nexus.running[1]
	TEST_ASSERT_EQUAL(C.definition.id, "circling_frost", "No automatic shotgun/adds interference")
	nexus.reset()
	TEST_ASSERT(!nexus.isolated_test, "Reset restores normal wipe handling")
	TEST_ASSERT_EQUAL(nexus.projectiles.len, 0, "Reset clears sustained hazards")

/datum/unit_test/ratworld_nexus/profile/Run()
	world.Profile(PROFILE_START)
	nexus.phase = 3
	nexus.settings.wipe_grace = 10000
	nexus.automatic = TRUE
	nexus.paused = FALSE
	var/mob/living/ratworld_benchmark_target/M = allocate(/mob/living/ratworld_benchmark_target, get_step(center, SOUTHEAST))
	nexus.register(M)
	var/start_cost = nexus.cost
	var/start_steps = nexus.steps

	sleep(70)
	nexus.paused = TRUE
	log_test("FROZEN NEXUS PROFILE phase=3 speed=[nexus.settings.shotgun_speed] clock=[nexus.clock] ds steps=[nexus.steps - start_steps] peak=[nexus.peak_projectiles] live=[nexus.projectiles.len] emitted=[nexus.emitted_projectiles] reserved=[nexus.reserved] adds=[nexus.wave.len] total_tick_percent=[nexus.cost - start_cost] ss_avg_ms=[SSratworld.cost] ss_tick_percent=[SSratworld.tick_usage]")
	TEST_ASSERT(nexus.peak_projectiles <= nexus.projectile_limit, "Real overlapping attacks honor budget")
	nexus.stop("profiling complete")
	TEST_ASSERT_EQUAL(nexus.projectiles.len, 0, "Profile teardown")

	nexus.reset()
	nexus.phase = 3
	nexus.begin()
	nexus.automatic = FALSE
	TEST_ASSERT(nexus.spawn_wave(), "Orbital profile shield")
	TEST_ASSERT(nexus.start_attack("circling_frost"), "Orbital profile frost")
	start_cost = nexus.cost
	start_steps = nexus.steps
	sleep(160)
	nexus.paused = TRUE
	log_test("FROZEN NEXUS ORBIT PROFILE phase=3 angular_speed=[nexus.settings.frost_phase_speeds[nexus.phase]] clock=[nexus.clock] ds steps=[nexus.steps - start_steps] peak=[nexus.peak_projectiles] live=[nexus.projectiles.len] shield=[nexus.live_shield_count()] emitted=[nexus.emitted_projectiles] total_tick_percent=[nexus.cost - start_cost] ss_avg_ms=[SSratworld.cost] ss_tick_percent=[SSratworld.tick_usage]")
	TEST_ASSERT_EQUAL(nexus.live_shield_count(), nexus.settings.shield_count, "Live orbital profile retains the complete shield")
	TEST_ASSERT(nexus.peak_projectiles <= nexus.projectile_limit, "Sustained overlapping orbits honor capacity")
	nexus.stop("orbital profiling complete")
	TEST_ASSERT_EQUAL(nexus.projectiles.len, 0, "Sustained profile teardown")
	WRITE_FILE(file("[GLOB.log_directory]/frozen_nexus_profile.json"), world.Profile(PROFILE_REFRESH, format = "json"))
	if(!CONFIG_GET(flag/auto_profile))
		world.Profile(PROFILE_STOP)
