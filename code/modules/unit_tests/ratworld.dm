/mob/living/ratworld_test_target
	density = TRUE
	var/impacts = 0
	var/last_damage = 0

/mob/living/ratworld_test_target/bullet_act(obj/projectile/P, zone)
	impacts++
	last_damage = P.damage
	return BULLET_ACT_HIT

/datum/ratworld_encounter/test_modifier/modified_damage(obj/projectile/ratworld/P, mob/living/target)
	return P.damage * 2

/datum/unit_test/ratworld_collision/Run()
	var/turf/T = run_loc_floor_bottom_left
	var/datum/ratworld_encounter/E = allocate(/datum/ratworld_encounter/test_modifier, T, run_loc_floor_top_right)
	E.paused = TRUE
	var/mob/living/ratworld_test_target/A = allocate(/mob/living/ratworld_test_target, T)
	var/mob/living/ratworld_test_target/B = allocate(/mob/living/ratworld_test_target, T)
	E.register(A)
	E.register(B)
	TEST_ASSERT(A.CanPass(B, T), "Registered adventurers must overlap")
	var/datum/thrownthing/thrown = allocate(/datum/thrownthing, B, null, T, NORTH, 3, 1)
	B.throwing = thrown
	TEST_ASSERT(A.CanPass(B, T), "Thrown adventurers pass friendlies")
	TEST_ASSERT(!thrown.hitcheck(), "Same-turf thrown scan passes friendlies")
	qdel(thrown)
	var/obj/projectile/ratworld/P = allocate(/obj/projectile/ratworld, T)
	P.setup(E, 0, 0)
	P.damage = 10
	P.check_tile(T.x, T.y)
	TEST_ASSERT_EQUAL(A.impacts, 1, "First stacked adventurer")
	TEST_ASSERT_EQUAL(B.impacts, 1, "Second stacked adventurer")
	TEST_ASSERT_EQUAL(A.last_damage, 20, "Modifier applied")
	TEST_ASSERT_EQUAL(P.damage, 10, "Payload restored")
	P.check_tile(T.x, T.y)
	TEST_ASSERT_EQUAL(A.impacts, 1, "No repeated hits")
	var/obj/projectile/ratworld/Q = allocate(/obj/projectile/ratworld, T)
	Q.setup(E, 0, 0)
	Q.check_tile(T.x, T.y)
	TEST_ASSERT_EQUAL(A.impacts, 1, "Shared cooldown precedes bullet_act")
	E.clock = 10
	Q.check_tile(T.x, T.y)
	TEST_ASSERT_EQUAL(A.impacts, 2, "Cooldown releases")
	P.repeat_hits = TRUE
	P.check_tile(T.x, T.y)
	TEST_ASSERT_EQUAL(A.impacts, 2, "Other shot cooldown still protects")
	E.clock = 20
	P.check_tile(T.x, T.y)
	TEST_ASSERT_EQUAL(A.impacts, 3, "Explicit repeat allowed")
	E.unregister(B)
	TEST_ASSERT(!A.CanPass(B, T), "Ordinary collision after unregister")
	E.register(B)
	E.active = FALSE
	TEST_ASSERT(!A.CanPass(B, T), "Ordinary collision after termination")
	E.active = TRUE
	E.clear()
	TEST_ASSERT_EQUAL(E.projectiles.len, 0, "Cleanup releases projectiles immediately")

/datum/unit_test/ratworld_sweep/Run()
	var/turf/T = run_loc_floor_bottom_left
	var/datum/ratworld_encounter/E = allocate(/datum/ratworld_encounter, T, run_loc_floor_top_right)
	E.paused = TRUE

	var/turf/C = locate(T.x + 2, T.y + 2, T.z)
	for(var/dx in list(-1, 1))
		for(var/dy in list(-1, 1))
			for(var/axis in 1 to 2)
				var/obj/structure/blocker = allocate(/obj/structure, locate(C.x + (axis == 1 ? dx : 0), C.y + (axis == 2 ? dy : 0), C.z))
				blocker.density = TRUE
				var/obj/projectile/ratworld/P = allocate(/obj/projectile/ratworld, C)
				P.setup(E, 0, 0)
				TEST_ASSERT(!P.sweep(P.px + dx * 64, P.py + dy * 64), "Diagonal corner blocker skipped: [dx],[dy], axis [axis]")
				qdel(blocker)
	var/obj/projectile/ratworld/fast = allocate(/obj/projectile/ratworld, T)
	fast.setup(E, 90, 640)
	var/mob/living/ratworld_test_target/target = allocate(/mob/living/ratworld_test_target, locate(T.x + 1, T.y, T.z))
	E.register(target)
	fast.advance(1)
	TEST_ASSERT_EQUAL(target.impacts, 1, "Fast projectile swept intermediate turf")
	var/obj/projectile/ratworld/stationary = allocate(/obj/projectile/ratworld, T)
	stationary.setup(E, 0, 0)
	stationary.cooldown_group = "stationary"
	E.paused = FALSE
	target.forceMove(T)
	stationary.advance(1)
	TEST_ASSERT_EQUAL(target.impacts, 2, "Entering stationary hazard hits exactly once")
	stationary.advance(1)
	TEST_ASSERT_EQUAL(target.impacts, 2, "Stationary hazard deduplicates")
	stationary.visual_only = TRUE
	stationary.hit_times.Cut()
	E.clock = 100
	stationary.advance(1)
	TEST_ASSERT_EQUAL(target.impacts, 2, "Telegraph is harmless")
	E.clear()

/datum/unit_test/ratworld_lifecycle/Run()
	var/turf/T = run_loc_floor_bottom_left
	var/datum/ratworld_encounter/E = allocate(/datum/ratworld_encounter, T, run_loc_floor_top_right, 42)
	E.paused = TRUE
	var/datum/ratworld_encounter/F = allocate(/datum/ratworld_encounter, T, run_loc_floor_top_right, 42)
	F.paused = TRUE
	for(var/i in 1 to 20)
		TEST_ASSERT_EQUAL(E.random_unit(), F.random_unit(), "Seed reproduction")
	var/turf/C = locate(T.x + 2, T.y + 2, T.z)
	var/obj/effect/center = allocate(/obj/effect, C)
	var/obj/projectile/ratworld/P = allocate(/obj/projectile/ratworld, C)
	P.setup(E, 90, 0)
	P.visual_only = TRUE
	P.px += 32
	P.set_orbit(center, 32, -90)
	P.advance(1)
	TEST_ASSERT_EQUAL(P.heading, 81, "Counterclockwise orbit")
	center.forceMove(locate(C.x + 1, C.y, C.z))
	P.advance(1)
	TEST_ASSERT_EQUAL(P.center_x, (C.x + 0.5) * world.icon_size, "Moving center tracked")
	P.set_linear(90, 32)
	TEST_ASSERT_EQUAL(P.motion, "linear", "Orbit to linear")
	P.set_linear(0, 0)
	TEST_ASSERT_EQUAL(P.motion, "stationary", "Linear to stationary")
	P.lifetime = 0
	P.max_distance = 0
	P.age = 10000
	P.advance(1)
	TEST_ASSERT(!QDELETED(P), "Explicitly unlimited stationary hazard")
	var/datum/ratworld_pattern/pattern = new
	allocated += pattern
	E.sequence(pattern, C, 3, 5)
	TEST_ASSERT_EQUAL(E.events.len, 3, "Timed queue")
	pattern.count = 216
	pattern.emit(E, C)
	TEST_ASSERT_EQUAL(E.projectiles.len, 217, "Active barrage before termination")
	qdel(E)
	TEST_ASSERT(QDELETED(P), "Encounter termination destroys active orbit/shot")
	TEST_ASSERT_EQUAL(E.events.len, 0, "Encounter termination cancels events")

/datum/unit_test/ratworld_performance/Run()
	world.Profile(PROFILE_START)
	var/turf/T = run_loc_floor_bottom_left
	var/datum/ratworld_encounter/E = allocate(/datum/ratworld_encounter, T, run_loc_floor_top_right)
	var/turf/C = locate(T.x + 2, T.y + 2, T.z)
	for(var/participants in list(0, 16))
		var/list/results = E.benchmark(C, participants)
		for(var/result in results)
			log_test("RATWORLD BENCHMARK [result]")
		TEST_ASSERT_EQUAL(E.projectiles.len, 0, "Benchmark projectiles cleaned")
		TEST_ASSERT_EQUAL(E.members.len, 0, "Simulated participants cleaned")
	WRITE_FILE(file("[GLOB.log_directory]/ratworld_profile.json"), world.Profile(PROFILE_REFRESH, format = "json"))
	if(!CONFIG_GET(flag/auto_profile))
		world.Profile(PROFILE_STOP)

/datum/unit_test/ratworld_subsystem_profile/Run()
	var/turf/T = run_loc_floor_bottom_left
	var/turf/C = locate(T.x + 2, T.y + 2, T.z)
	var/datum/ratworld_encounter/E = allocate(/datum/ratworld_encounter, T, run_loc_floor_top_right)
	E.paused = TRUE
	for(var/i in 1 to 16)
		var/mob/living/ratworld_benchmark_target/M = allocate(/mob/living/ratworld_benchmark_target, C)
		E.register(M)
	for(var/count in list(50, 100, 200, 300, 500, 1000))
		E.reset()
		var/datum/ratworld_pattern/P = new
		P.count = count
		P.speed = 16
		P.damage = 0
		P.emit(E, C)
		var/start_steps = E.steps
		var/start_cost = E.cost
		E.paused = FALSE
		sleep(10)
		E.paused = TRUE
		log_test("RATWORLD SUBSYSTEM count=[count] participants=16 steps=[E.steps - start_steps] simulation_ds=[E.clock] total_tick_percent=[E.cost - start_cost] ss_avg_ms=[SSratworld.cost] ss_tick_percent=[SSratworld.tick_usage] live=[E.projectiles.len]")
		TEST_ASSERT(E.clock <= 11, "No unlimited catch-up")
		TEST_ASSERT(E.steps > start_steps, "Subsystem made progress")
		E.clear()
		TEST_ASSERT_EQUAL(E.projectiles.len, 0, "Live subsystem cleanup")
		qdel(P)

/datum/unit_test/ratworld_callbacks
	var/arrivals = 0
	var/expirations = 0
	var/transitions = 0

/datum/unit_test/ratworld_callbacks/proc/arrived(obj/projectile/ratworld/P)
	arrivals++

/datum/unit_test/ratworld_callbacks/proc/expired(obj/projectile/ratworld/P, reason)
	expirations++

/datum/unit_test/ratworld_callbacks/proc/transitioned(obj/projectile/ratworld/P, old_state, new_state)
	transitions++

/datum/unit_test/ratworld_callbacks/Run()
	var/turf/T = run_loc_floor_bottom_left
	var/turf/C = locate(T.x + 2, T.y + 2, T.z)
	var/datum/ratworld_encounter/E = allocate(/datum/ratworld_encounter, T, run_loc_floor_top_right)
	E.paused = TRUE
	var/obj/projectile/ratworld/P = allocate(/obj/projectile/ratworld, C)
	P.setup(E, 0, 0)
	P.on_arrival = CALLBACK(src, PROC_REF(arrived))
	P.on_expiration = CALLBACK(src, PROC_REF(expired))
	P.on_transition = CALLBACK(src, PROC_REF(transitioned))
	P.set_linear(90, 640)
	P.arrival_x = P.px + 20
	P.arrival_y = P.py
	P.max_distance = 40
	P.advance(1)
	TEST_ASSERT_EQUAL(arrivals, 1, "Swept arrival callback")
	TEST_ASSERT_EQUAL(expirations, 1, "Range expiration callback")
	TEST_ASSERT_EQUAL(transitions, 1, "Movement transition callback")
	TEST_ASSERT(QDELETED(P), "Range cleanup")
	E.clock = 100
	E.last_time = world.time - 1000
	E.paused = FALSE
	E.advance()
	TEST_ASSERT_EQUAL(E.clock, 101, "Delayed subsystem clamps simulation step")

/mob/living/carbon/human/consistent/ratworld_armor_target
	var/armor_checks = 0

/mob/living/carbon/human/consistent/ratworld_armor_target/run_armor_check(def_zone, attack_flag, absorb_text, soften_text, armor_penetration, penetrated_text, damage, blade_dulling, intdamfactor, used_weapon, pen_info, no_debuff)
	armor_checks++
	return ..()

/datum/unit_test/ratworld_armor/Run()
	var/turf/T = run_loc_floor_bottom_left
	var/datum/ratworld_encounter/E = allocate(/datum/ratworld_encounter, T, run_loc_floor_top_right)
	E.paused = TRUE
	var/mob/living/carbon/human/consistent/ratworld_armor_target/H = allocate(/mob/living/carbon/human/consistent/ratworld_armor_target, T)
	E.register(H)
	var/obj/item/clothing/suit/roguetown/armor/plate/armor = allocate(/obj/item/clothing/suit/roguetown/armor/plate, T)

	armor.forceMove(H)
	H.wear_armor = armor
	TEST_ASSERT_EQUAL(H.wear_armor, armor, "Test armor equipped")
	var/obj/projectile/ratworld/P = allocate(/obj/projectile/ratworld, T)
	P.setup(E, 0, 0)
	P.damage = 10
	P.try_hit(H)
	TEST_ASSERT_EQUAL(H.armor_checks, 1, "Native human armor path used")
	var/integrity_after = armor.obj_integrity
	var/health_after = H.health
	P.try_hit(H)
	var/obj/projectile/ratworld/Q = allocate(/obj/projectile/ratworld, T)
	Q.setup(E, 0, 0)
	Q.try_hit(H)
	TEST_ASSERT_EQUAL(H.armor_checks, 1, "Duplicate and shared cooldown rejected before armor")
	TEST_ASSERT_EQUAL(armor.obj_integrity, integrity_after, "Cooldown prevented additional armor wear")
	TEST_ASSERT_EQUAL(H.health, health_after, "Cooldown prevented additional damage")

/datum/unit_test/ratworld_patterns/Run()
	var/turf/T = run_loc_floor_bottom_left
	var/turf/C = locate(T.x + 2, T.y + 2, T.z)
	var/datum/ratworld_encounter/E = allocate(/datum/ratworld_encounter, T, run_loc_floor_top_right)
	E.paused = TRUE
	var/datum/ratworld_pattern/pattern = new
	allocated += pattern
	pattern.kind = "wall"
	pattern.count = 5
	pattern.gap_start = 3
	pattern.gap_size = 1
	pattern.emit(E, C)
	TEST_ASSERT_EQUAL(E.projectiles.len, 4, "Wall excludes safe gap")
	for(var/obj/projectile/ratworld/P as anything in E.projectiles)
		TEST_ASSERT(P.x != C.x, "Safe gap remains empty")
	E.clear()
	pattern.kind = "cone"
	pattern.count = 3
	pattern.gap_size = 0
	pattern.angle = 90
	pattern.spread = 60
	pattern.emit(E, C)
	var/obj/projectile/ratworld/first = E.projectiles[1]
	var/obj/projectile/ratworld/last = E.projectiles[3]
	TEST_ASSERT_EQUAL(first.heading, 60, "Cone start angle")
	TEST_ASSERT_EQUAL(last.heading, 120, "Cone end angle")
	E.clear()
	pattern.kind = "ring"
	pattern.radius = 32
	pattern.expansion = -8
	pattern.angular_velocity = 0
	pattern.emit(E, C)
	first = E.projectiles[1]
	first.advance(1)
	TEST_ASSERT_EQUAL(first.motion, "orbital", "Contracting ring uses orbital state")
	TEST_ASSERT(abs(first.orbit_radius - 31.2) < 0.001, "Ring contracts at configured speed")
	E.clear()
	pattern.kind = "radial"
	pattern.delay = 5
	E.sequence(pattern, C, 3, 5)
	E.paused = FALSE
	E.last_time = world.time - 1
	E.advance()
	TEST_ASSERT_EQUAL(E.projectiles.len, 3, "First deterministic wave emitted")
	TEST_ASSERT_EQUAL(E.events.len, 2, "Future waves remain queued")
	while(E.run_in_progress)
		E.advance_projectiles()
	E.clock = 4
	E.last_time = world.time - 1
	E.advance()
	while(E.run_in_progress)
		E.advance_projectiles()
	TEST_ASSERT_EQUAL(E.projectiles.len, 6, "Second timed wave emitted")
	first = E.projectiles[1]
	TEST_ASSERT_EQUAL(first.distance, 0, "Delayed projectile remains stationary")
	E.clear()
	TEST_ASSERT_EQUAL(E.events.len, 0, "Phase clear cancels remaining wave")
