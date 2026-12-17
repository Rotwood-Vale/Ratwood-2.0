/datum/ratworld_encounter/frozen_nexus/headless/mechanic_player(mob/living/M)
	return istype(M, /mob/living/ratworld_test_target/nexus_player) || istype(M, /mob/living/carbon/human/consistent)

/mob/living/ratworld_test_target/nexus_player
	var/last_damage_type
	var/stop_encounter_on_hit = FALSE

/mob/living/ratworld_test_target/nexus_player/bullet_act(obj/projectile/P, zone)
	last_damage_type = P.damage_type
	. = ..()
	if(stop_encounter_on_hit)
		var/datum/ratworld_encounter/frozen_nexus/N = ratworld_encounter
		N.stop("reactive impact termination")

/datum/unit_test/ratworld_nexus/players
	nexus_type = /datum/ratworld_encounter/frozen_nexus/headless

/datum/unit_test/ratworld_nexus/players/proc/player(dx = 3, dy = 3)
	var/mob/living/ratworld_test_target/nexus_player/M = allocate(/mob/living/ratworld_test_target/nexus_player, locate(center.x + dx, center.y + dy, center.z))
	nexus.register(M)
	return M

/datum/unit_test/ratworld_nexus/players/Run()
	var/mob/living/ratworld_test_target/nexus_player/A = player()
	TEST_ASSERT(nexus.valid_mechanic_target(A), "Conscious registered player is eligible")
	A.stat = DEAD
	TEST_ASSERT(!nexus.valid_mechanic_target(A), "Dead player excluded")
	A.stat = UNCONSCIOUS
	TEST_ASSERT(!nexus.valid_mechanic_target(A), "Incapacitated player excluded")
	A.stat = CONSCIOUS
	nexus.unregister(A)
	TEST_ASSERT(!nexus.valid_mechanic_target(A), "Nonparticipant excluded")
	nexus.register(A)
	A.forceMove(locate(center.x + 11, center.y, center.z))
	TEST_ASSERT(!nexus.valid_mechanic_target(A), "Out-of-arena player excluded")
	A.forceMove(get_step(center, EAST))
	var/datum/ratworld_encounter/frozen_nexus/production = allocate(/datum/ratworld_encounter/frozen_nexus, nexus.bottom_left, nexus.top_right, 42, center)
	production.active = TRUE
	production.state = "combat"
	production.register(A)
	TEST_ASSERT(!production.valid_mechanic_target(A), "Production excludes disconnected/headless players")
	nexus.register(A)
	TEST_ASSERT(!nexus.start_attack("ice_tomb"), "Solo tomb skipped")
	TEST_ASSERT(!nexus.start_attack("frozen_bonds"), "Solo tether skipped")
	var/list/population = list(A)
	for(var/i in 2 to 12)
		population += player(4, 4)
	nexus.settings.tomb_fraction = 0.5
	for(var/count in list(2, 3, 6, 12))
		nexus.clear()
		for(var/mob/living/M as anything in population)
			nexus.unregister(M)
		for(var/i in 1 to count)
			nexus.register(population[i])
		TEST_ASSERT(nexus.force_attack("ice_tomb"), "Eligible population supports tomb selection")
		var/datum/frozen_nexus_cast/C = nexus.running[1]
		TEST_ASSERT_EQUAL(C.units.len, min(FLOOR(count / 2, 1), nexus.settings.tomb_max_targets), "Tomb count scales with free population and leaves rescuers")
		TEST_ASSERT(C.units.len * 2 <= count, "At least one available rescuer remains per captive")

/datum/unit_test/ratworld_nexus/players/lightning/Run()
	var/mob/living/ratworld_test_target/nexus_player/A = player()
	for(var/phase in 1 to 4)
		nexus.reset(42)
		nexus.phase = phase
		nexus.begin()
		nexus.paused = TRUE
		A.forceMove(locate(center.x + 3, center.y + 3, center.z))
		TEST_ASSERT(nexus.start_attack("frost_lightning"), "Phase-scaled lightning starts")
		var/datum/frozen_nexus_cast/C = nexus.running[1]
		TEST_ASSERT_EQUAL(C.units.len, phase * 2, "Two/four/six/eight strikes even with one player")
		TEST_ASSERT_EQUAL(C.reservation, phase * 8, "Four damaging cardinal shots reserved per strike")
		var/datum/frozen_nexus_mechanic/lightning/M = C.units[1]
		simulate(10)
		var/px = (M.indicator.x - 0.5) * 32 + M.indicator.pixel_x
		var/py = (M.indicator.y - 0.5) * 32 + M.indicator.pixel_y
		TEST_ASSERT(abs((px - M.start_x) * M.dy - (py - M.start_y) * M.dx) > 10, "Indicator travels on a visible curved trajectory")
		TEST_ASSERT_EQUAL(A.impacts, 0, "Traveling indicators are harmless")
		A.forceMove(locate(center.x + 4, center.y + 3, center.z))
		simulate(nexus.settings.lightning_travel - 10)
		var/list/locked = list()
		for(var/datum/frozen_nexus_mechanic/lightning/L as anything in C.units)
			TEST_ASSERT_EQUAL(L.state, "locked", "Travel transitions into ground warning")
			TEST_ASSERT(!(L.landing in locked), "Stacked/single-player targets receive distinct strike tiles")
			locked += L.landing
			TEST_ASSERT_EQUAL(L.targets.len, 0, "Position stops tracking on lock")
			TEST_ASSERT_EQUAL(L.markers[1]:name, "locked frost lightning", "Ground warning describes its actual mechanic")
		var/turf/first_lock = M.landing
		var/matrix/warning_transform = M.markers[1]:transform
		TEST_ASSERT(abs(warning_transform.a - max(1, 96 * M.strike_scale / 32)) < 0.0001, "Ground warning matches scaled strike width and never under-warns the hit tile")
		A.forceMove(locate(center.x - 4, center.y - 4, center.z))
		var/mob/living/ratworld_test_target/nexus_player/B = player()
		B.forceMove(first_lock)
		simulate(nexus.settings.lightning_warning - 1)
		TEST_ASSERT_EQUAL(M.landing, first_lock, "Moving adventurer cannot move locked strike")
		TEST_ASSERT_EQUAL(B.impacts, 0, "Locked ground warning remains harmless")
		simulate(1)
		TEST_ASSERT_EQUAL(B.last_damage_type, BURN, "Actual lightning impact uses native BURN dispatch")
		TEST_ASSERT_EQUAL(nexus.projectiles.len, phase * 8, "Every strike emits its full cardinal burst")
		TEST_ASSERT_EQUAL(M.indicator.icon, 'modular/ratworld/sprites/frost_attack.dmi', "Use the frost attack sheet for the strike")
		TEST_ASSERT_EQUAL(M.indicator.icon_state, "frost_attack", "Verified sixteen-frame strike state")
		var/matrix/strike_transform = M.indicator.transform
		TEST_ASSERT(abs(strike_transform.a - 1 / 3) < 0.0001, "Default strike reduces 96px artwork to 32px ground width")
		TEST_ASSERT_EQUAL(M.indicator.pixel_x, -32, "Large icon remains centered on marked tile")
		TEST_ASSERT_EQUAL(M.indicator.pixel_y, -48, "Scaled bolt base remains anchored to the ground marker")
		TEST_ASSERT_EQUAL(M.deadline - nexus.clock, 13, "Full animation is retained")
		for(var/obj/projectile/ratworld/frozen/P as anything in nexus.projectiles)
			TEST_ASSERT_EQUAL(P.damage_type, BURN, "Cardinal projectiles use BURN")
			TEST_ASSERT(P.heading in list(0, 90, 180, 270), "Cardinal directions only")
		simulate(4)
		TEST_ASSERT(nexus.projectiles.len, "Finishing visual states does not erase the traveling cardinal burst")
		TEST_ASSERT(nexus.peak_projectiles <= nexus.projectile_limit, "Lightning respects active budget")
		nexus.stop("lightning cleanup")
		TEST_ASSERT_EQUAL(nexus.projectiles.len, 0, "Termination clears cardinal projectiles")
		TEST_ASSERT_EQUAL(nexus.mechanics.len, 0, "Termination clears traveling/locked/impact states")
		qdel(B)
	nexus.reset(42)
	nexus.begin()
	nexus.paused = TRUE
	TEST_ASSERT(nexus.start_attack("frost_lightning"), "Reactive impact cleanup starts")
	simulate(nexus.settings.lightning_travel)
	var/datum/frozen_nexus_mechanic/lightning/M = nexus.mechanics[nexus.mechanics.len]
	var/mob/living/ratworld_test_target/nexus_player/reactive = player()
	reactive.forceMove(M.landing)
	reactive.stop_encounter_on_hit = TRUE
	simulate(nexus.settings.lightning_warning)
	TEST_ASSERT_EQUAL(nexus.state, "reactive impact termination", "Native hit callback can terminate encounter during impact")
	TEST_ASSERT_EQUAL(nexus.projectiles.len, 0, "Terminated impact cannot recreate cardinal projectiles")
	TEST_ASSERT_EQUAL(nexus.mechanics.len, 0, "Reactive termination releases all active strikes")


	nexus.reset(42)
	nexus.begin()
	nexus.paused = TRUE
	nexus.settings.lightning_strike_scale = 0.5
	nexus.start_attack("frost_lightning")
	simulate(nexus.settings.lightning_travel)
	M = nexus.mechanics[1]
	var/matrix/warning = M.markers[1]:transform
	TEST_ASSERT_EQUAL(warning.a, 1.5, "Half-scale 96px artwork gets a 48px warning")
	TEST_ASSERT_EQUAL(M.tiles.len, 1, "Cosmetic scaling does not expand damaging area")
	nexus.reset()
	TEST_ASSERT_EQUAL(nexus.mechanics.len, 0, "Scaled warning cleanup releases states")

/datum/unit_test/ratworld_nexus/players/bombs/Run()
	var/list/players = list(player(), player(), player(), player())
	for(var/phase in 1 to 4)
		nexus.reset(42)
		nexus.phase = phase
		nexus.settings.bomb_countdown = 10
		nexus.begin()
		nexus.paused = TRUE
		for(var/mob/living/ratworld_test_target/nexus_player/P as anything in players)
			P.impacts = 0
			P.forceMove(locate(center.x + 3, center.y + 3, center.z))
		TEST_ASSERT(nexus.start_attack("living_bomb"), "Phase bomb selection")
		var/datum/frozen_nexus_cast/C = nexus.running[1]
		TEST_ASSERT_EQUAL(C.units.len, phase, "One/two/three/four distinct marks")
		var/list/marked = list()
		for(var/datum/frozen_nexus_mechanic/bomb/M as anything in C.units)
			TEST_ASSERT(!(M.targets[1] in marked), "No duplicate bomb assignment")
			marked += M.targets[1]
		simulate(9)
		for(var/mob/living/ratworld_test_target/nexus_player/P as anything in players)
			TEST_ASSERT_EQUAL(P.impacts, 0, "Bomb radius telegraphs are harmless before expiry")
		simulate(1)
		for(var/mob/living/ratworld_test_target/nexus_player/P as anything in players)
			var/expected_hits = phase
			if(P in marked)
				expected_hits--
			TEST_ASSERT_EQUAL(P.impacts, expected_hits, "Phase [phase]: immune only to own bomb; independent other marks still damage")
			if(P.impacts)
				TEST_ASSERT_EQUAL(P.last_damage_type, BURN, "Bombs inflict BURN")
		TEST_ASSERT_EQUAL(nexus.mechanic_claims.len, 0, "Detonation releases every mark")
		TEST_ASSERT_EQUAL(nexus.mechanics.len, 0, "Detonation releases every countdown")
	nexus.reset()
	nexus.begin()
	nexus.paused = TRUE
	nexus.start_attack("living_bomb")
	var/datum/frozen_nexus_mechanic/bomb/M = nexus.mechanics[1]
	var/mob/living/target = M.targets[1]
	var/turf/old = M.last_turf
	target.forceMove(locate(center.x - 3, center.y - 3, center.z))
	simulate(1)
	TEST_ASSERT_EQUAL(M.indicator.loc, target.loc, "Overhead mark follows player")
	TEST_ASSERT(target.loc in M.tiles, "Radius follows actual player turf")
	TEST_ASSERT(!(old in M.tiles), "Old radius is removed after movement")
	var/list/visuals = M.markers.Copy()
	nexus.reset()
	for(var/obj/effect/V as anything in visuals)
		TEST_ASSERT(QDELETED(V), "Reset deletes all following radius effects")

/datum/unit_test/ratworld_nexus/players/native_blast/Run()
	var/mob/living/ratworld_test_target/nexus_player/owner = player()
	var/mob/living/carbon/human/consistent/victim = allocate(/mob/living/carbon/human/consistent, get_turf(owner))
	nexus.register(victim)
	nexus.settings.bomb_countdown = 10
	nexus.settings.bomb_damage = 30
	TEST_ASSERT(nexus.start_attack("living_bomb"), "Native blast starts")
	var/datum/frozen_nexus_mechanic/bomb/M = nexus.mechanics[1]
	TEST_ASSERT_EQUAL(M.targets[1], owner, "Seed selects intended self-immune owner")
	simulate(10)
	TEST_ASSERT(victim.getFireLoss() > 0, "Instant native carrier applies real human BURN damage")
	TEST_ASSERT_EQUAL(victim.getBruteLoss(), 0, "No physical brute damage substituted for frost")
	TEST_ASSERT_EQUAL(owner.impacts, 0, "Owner remains immune while nearby native human takes damage")
	TEST_ASSERT_EQUAL(nexus.projectiles.len, 0, "Instant hit carrier never enters active projectile processing")

/datum/unit_test/ratworld_nexus/players/tombs/Run()
	var/mob/living/carbon/human/consistent/A = allocate(/mob/living/carbon/human/consistent, locate(center.x + 3, center.y + 3, center.z))
	var/mob/living/carbon/human/consistent/B = allocate(/mob/living/carbon/human/consistent, locate(center.x + 4, center.y + 3, center.z))
	nexus.register(A)
	nexus.register(B)
	nexus.settings.tomb_warning = 1
	nexus.settings.tomb_duration = 20
	TEST_ASSERT(nexus.start_attack("ice_tomb"), "Two players permit one tomb")
	var/datum/frozen_nexus_mechanic/tomb/M = nexus.mechanics[1]
	var/mob/living/captive = M.targets[1]
	var/mob/living/rescuer = captive == A ? B : A
	simulate(1)
	TEST_ASSERT(HAS_TRAIT(captive, TRAIT_MOVEMENT_BLOCKED), "Tomb blocks client movement")
	TEST_ASSERT(!captive.Move(get_step(get_turf(captive), NORTH), NORTH), "Tomb blocks normal Move through pre-move signal")
	TEST_ASSERT(!M.rescue_hit(captive), "Captive cannot rescue itself")
	var/health = captive.health
	var/obj/structure/nexus_ice_tomb/shell = M.tomb
	TEST_ASSERT_EQUAL(shell.plane, captive.plane, "Ice shell shares captive render plane")
	TEST_ASSERT(shell.layer > captive.layer, "Shell remains visible and clickable above imprisoned adventurer")
	var/obj/projectile/P = allocate(/obj/projectile, get_turf(rescuer))
	P.firer = rescuer
	P.damage = 1
	TEST_ASSERT_EQUAL(shell.bullet_act(P), BULLET_ACT_BLOCK, "Shell intercepts successful ranged hit")
	TEST_ASSERT_EQUAL(M.remaining_hits, 1, "Tiny successful attack counts as one hit")
	TEST_ASSERT_EQUAL(captive.health, health, "Attacking shell never damages captive")
	P.damage = 100000
	shell.bullet_act(P)
	TEST_ASSERT_EQUAL(M.remaining_hits, 1, "Same-tick callbacks cannot double-count a single rescuer attack")
	nexus.clock += 4
	ADD_TRAIT(captive, TRAIT_MOVEMENT_BLOCKED, "test_other_restraint")
	shell.bullet_act(P)
	TEST_ASSERT(QDELETED(shell), "Second successful hit breaks tomb regardless of damage")
	TEST_ASSERT(HAS_TRAIT(captive, TRAIT_MOVEMENT_BLOCKED), "Tomb release preserves unrelated movement restraints")
	REMOVE_TRAIT(captive, TRAIT_MOVEMENT_BLOCKED, "test_other_restraint")
	TEST_ASSERT(captive.Move(get_step(get_turf(captive), NORTH), NORTH), "Movement restored after rescue")
	TEST_ASSERT_EQUAL(captive.health, health, "Huge rescue hit still cannot hurt captive")
	TEST_ASSERT_EQUAL(nexus.mechanic_claims.len, 0, "Rescue releases assignment")
	TEST_ASSERT(nexus.force_attack("ice_tomb"), "Failsafe test starts")
	M = nexus.mechanics[1]
	captive = M.targets[1]
	simulate(1 + nexus.settings.tomb_duration)
	TEST_ASSERT(!HAS_TRAIT(captive, TRAIT_MOVEMENT_BLOCKED), "Failsafe frees captive")
	TEST_ASSERT_EQUAL(nexus.mechanics.len, 0, "Failsafe removes all tomb state")
	nexus.force_attack("ice_tomb")
	M = nexus.mechanics[1]
	captive = M.targets[1]
	simulate(1)
	captive.death()
	TEST_ASSERT(!HAS_TRAIT(captive, TRAIT_MOVEMENT_BLOCKED), "Death synchronously releases tomb restraint")
	TEST_ASSERT_EQUAL(nexus.mechanics.len, 0, "Death clears tomb before next mechanic tick")

/datum/unit_test/ratworld_nexus/players/bonds/Run()
	player(-4, -4)
	player(4, 4)
	player(-4, 4)
	player(4, -4)
	player(0, 4)
	player(0, -4)
	for(var/phase in 1 to 4)
		nexus.reset(42)
		nexus.phase = phase
		nexus.begin()
		nexus.paused = TRUE
		TEST_ASSERT(nexus.start_attack("frozen_bonds"), "Phase-scaled tether starts")
		var/datum/frozen_nexus_cast/C = nexus.running[1]
		TEST_ASSERT_EQUAL(C.units.len, phase >= 3 ? 2 : 1, "One/one/two/two pair scaling")
		var/list/assigned = list()
		for(var/datum/frozen_nexus_mechanic/bond/M as anything in C.units)
			for(var/mob/living/P as anything in M.targets)
				TEST_ASSERT(!(P in assigned), "No player belongs to two pairs")
				assigned += P
			TEST_ASSERT(get_dist(M.targets[1], M.targets[2]) > nexus.settings.bond_distance, "Prefer genuinely separated pairs")
		nexus.clear()
	TEST_ASSERT(nexus.force_attack("frozen_bonds"), "Resolution tether starts")
	var/datum/frozen_nexus_mechanic/bond/M = nexus.mechanics[1]
	var/mob/living/ratworld_test_target/nexus_player/A = M.targets[1]
	var/mob/living/ratworld_test_target/nexus_player/B = M.targets[2]
	var/datum/beam/visual = M.beam
	A.forceMove(get_step(get_turf(B), NORTH))
	simulate(1)
	TEST_ASSERT(QDELETED(M) && QDELETED(visual), "Proximity harmlessly releases pair and visible tether")
	TEST_ASSERT_EQUAL(A.impacts + B.impacts, 0, "Successful pair takes no damage")
	nexus.clear()
	nexus.phase = 1
	TEST_ASSERT(nexus.force_attack("frozen_bonds"), "Failure tether starts")
	M = nexus.mechanics[1]
	A = M.targets[1]
	B = M.targets[2]
	var/mob/living/ratworld_test_target/nexus_player/bystander = player()
	bystander.forceMove(get_turf(A))
	simulate(nexus.settings.bond_countdown)
	TEST_ASSERT_EQUAL(A.impacts, 1, "Failed bond damages first adventurer once")
	TEST_ASSERT_EQUAL(B.impacts, 1, "Failed bond damages second adventurer once")
	TEST_ASSERT_EQUAL(A.last_damage_type, BURN, "Bond failure inflicts BURN")
	TEST_ASSERT_EQUAL(bystander.impacts, 0, "Bond failure has no unintended collateral damage")
	nexus.force_attack("frozen_bonds")
	M = nexus.mechanics[1]
	visual = M.beam
	var/mob/living/disconnected = M.targets[1]
	SEND_SIGNAL(disconnected, COMSIG_MOB_LOGOUT)
	TEST_ASSERT(QDELETED(M) && QDELETED(visual), "Disconnect immediately releases pair and beam")
	nexus.clear()
	nexus.force_attack("frozen_bonds")
	M = nexus.mechanics[1]
	var/mob/living/departing = M.targets[1]
	departing.forceMove(locate(center.x + 11, center.y, center.z))
	simulate(1)
	TEST_ASSERT(QDELETED(M), "Leaving arena removes tether without failure damage")
	nexus.clear()
	for(var/mob/living/P as anything in nexus.members)
		P.forceMove(locate(center.x + 3, center.y + 3, center.z))
	TEST_ASSERT(!nexus.force_attack("frozen_bonds"), "Skip when all available players already meet tether proximity")

/datum/unit_test/ratworld_nexus/players/compatibility/Run()
	for(var/dx in list(-4, 4))
		for(var/dy in list(-4, 4))
			player(dx, dy)
	TEST_ASSERT(!nexus.settings.player_mechanics_automatic, "New automatic scheduling disabled by default")
	nexus.scheduler_tick()
	for(var/datum/frozen_nexus_cast/C as anything in nexus.running)
		TEST_ASSERT(!C.definition.player_mechanic, "Existing automatic schedule does not inject new mechanics")
	nexus.clear()
	TEST_ASSERT(nexus.force_attack("living_bomb"), "Bomb starts in isolation")
	TEST_ASSERT(!nexus.start_attack("frozen_bonds"), "Initial player lane prevents overlapping new casts")

	for(var/datum/frozen_nexus_attack/A as anything in nexus.attacks)
		if(A.id == "frozen_bonds")
			A.category = "test_bond"
	TEST_ASSERT(nexus.start_attack("frozen_bonds"), "Different free players can resolve compatible assignments")
	for(var/mob/living/M as anything in nexus.mechanic_claims)
		TEST_ASSERT_EQUAL(length(nexus.mechanic_claims[M]), 1, "No adventurer receives contradictory assignments")
	TEST_ASSERT(!nexus.start_attack("ice_tomb"), "Tombs cannot overlap bombs or tethers")
	TEST_ASSERT(nexus.force_attack("ice_tomb", TRUE), "Isolated tomb cancels prior marks and beams")
	TEST_ASSERT(!nexus.start_attack("diagonal_shotguns"), "No major barrage while tombs are pending or active")
	simulate(nexus.settings.tomb_warning)
	var/list/captives = list()
	for(var/datum/frozen_nexus_mechanic/tomb/T as anything in nexus.mechanics)
		captives += T.targets[1]
	nexus.reset()
	for(var/mob/living/M as anything in captives)
		TEST_ASSERT(!HAS_TRAIT(M, TRAIT_MOVEMENT_BLOCKED), "Reset restores every imprisoned player's movement")
	TEST_ASSERT_EQUAL(nexus.mechanics.len, 0, "Reset clears all mechanic states")
	TEST_ASSERT_EQUAL(nexus.mechanic_claims.len, 0, "Reset clears all assignments")
	TEST_ASSERT_EQUAL(nexus.events.len, 0, "Reset leaves no owned countdown events")
	nexus.begin()
	nexus.paused = TRUE
	nexus.force_attack("living_bomb", TRUE)
	nexus.force_transition()
	TEST_ASSERT_EQUAL(nexus.mechanics.len, 0, "Phase transition preempts player mechanic states")
	TEST_ASSERT_EQUAL(nexus.mechanic_claims.len, 0, "Phase transition releases assignments")
	for(var/id in list("frost_lightning", "ice_tomb", "living_bomb", "frozen_bonds"))
		nexus.reset(42)
		nexus.begin()
		nexus.paused = TRUE
		TEST_ASSERT(nexus.force_attack(id, TRUE), "Boss-death cleanup test starts [id]")
		var/list/states = nexus.mechanics.Copy()
		var/list/visuals = list()
		for(var/datum/frozen_nexus_mechanic/M as anything in states)
			if(M.indicator)
				visuals += M.indicator
			visuals |= M.markers
			if(istype(M, /datum/frozen_nexus_mechanic/bond))
				var/datum/frozen_nexus_mechanic/bond/B = M
				visuals += B.beam
		nexus.phase = 4
		nexus.avatar.adjustHealth(nexus.avatar.maxHealth)
		TEST_ASSERT_EQUAL(nexus.state, "defeated", "Actual boss death terminates [id]")
		for(var/datum/D as anything in states + visuals)
			TEST_ASSERT(QDELETED(D), "Boss death deletes [id] state and owned visual")
		TEST_ASSERT_EQUAL(nexus.mechanics.len, 0, "Boss death leaves no active mechanic states")
		TEST_ASSERT_EQUAL(nexus.mechanic_claims.len, 0, "Boss death leaves no reserved players")
		TEST_ASSERT_EQUAL(nexus.events.len, 0, "Boss death cancels owned completion events")
		TEST_ASSERT_EQUAL(nexus.reserved, 0, "Boss death releases capacity reservations")

/datum/unit_test/ratworld_nexus/lizicle_animation/Run()
	TEST_ASSERT(nexus.spawn_wave(), "Animation wave starts")
	var/mob/living/simple_animal/hostile/ratworld_lizicle/M = nexus.wave[1]
	M.toggle_ai(AI_OFF)
	M.AttackingTarget()
	TEST_ASSERT_EQUAL(M.icon_state, "attack", "Attack pose begins")
	sleep(nexus.settings.add_attack_duration + 2)
	TEST_ASSERT_EQUAL(M.icon_state, "idle", "Idle restored without another AI action")
	M.AttackingTarget()
	var/old_generation = M.attack_animation_generation
	M.AttackingTarget()
	M.finish_attack_animation(old_generation)
	TEST_ASSERT_EQUAL(M.icon_state, "attack", "Stale callback cannot reset a later attack")
	sleep(nexus.settings.add_attack_duration + 2)
	TEST_ASSERT_EQUAL(M.icon_state, "idle", "Repeated attack replays and returns to idle")
	var/matrix/appearance = M.transform
	TEST_ASSERT_EQUAL(appearance.a, 1.5, "Animation lifecycle preserves scale")
	TEST_ASSERT_EQUAL(M.move_to_delay, 7, "Animation lifecycle preserves movement")
	M.AttackingTarget()
	M.death()
	TEST_ASSERT(!M.attack_reset_timer, "Death/deletion cancels pending animation callback")
	sleep(nexus.settings.add_attack_duration + 2)
	TEST_ASSERT_EQUAL(M.icon_state, "idle", "Canceled callback never changes dead Lizicle appearance")

/datum/unit_test/ratworld_nexus/lizicle_lifecycle/Run()
	for(var/die in list(FALSE, TRUE))
		var/mob/living/simple_animal/hostile/ratworld_lizicle/M = allocate(/mob/living/simple_animal/hostile/ratworld_lizicle, get_step(center, EAST))
		M.toggle_ai(AI_IDLE)
		TEST_ASSERT(M in GLOB.simple_animals[AI_IDLE], "Living Lizicles retain native AI registration")
		M.AttackingTarget()
		if(die)
			M.death()
		else
			qdel(M)
		TEST_ASSERT(QDELETED(M) && !M.attack_reset_timer, "Death and deletion cancel Lizicle animation work")
		M.toggle_ai(AI_ON)
		M.toggle_ai(AI_OFF)
		for(var/list/status_list as anything in GLOB.simple_animals)
			TEST_ASSERT(!(M in status_list), "Deleted Lizicles cannot be reinserted into native AI status lists")
		TEST_ASSERT(!(M in SSnpcpool.currentrun), "Deleted Lizicles leave no queued NPC processing entry")
