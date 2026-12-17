/datum/unit_test/ratworld_challenger/tm_initialization
	priority = TEST_DEFAULT - 2
/datum/unit_test/ratworld_challenger/tm_duel
	priority = TEST_DEFAULT - 2
/datum/unit_test/ratworld_challenger/tm_group
	priority = TEST_DEFAULT - 2
/datum/unit_test/ratworld_challenger/tm_pause_and_cancel
	priority = TEST_DEFAULT - 2
/datum/unit_test/ratworld_challenger/tm_cleanup
	priority = TEST_DEFAULT - 2
/datum/unit_test/ratworld_challenger/tm_emergency
	priority = TEST_DEFAULT - 2
/datum/unit_test/ratworld_cleanup
	priority = TEST_DEFAULT - 2

/datum/unit_test/ratworld_challenger/proc/tm_setup(mob/living/target, mode = FROST_CHALLENGER_DUEL, paused = FALSE)
	var/datum/frost_challenger_setup/setup = new
	allocated += setup
	setup.opponent = WEAKREF(target)
	setup.combat_mode = mode
	setup.paused = paused
	setup.require_client = FALSE
	setup.complete = TRUE
	return setup

/datum/unit_test/ratworld_challenger/tm_initialization/Run()
	var/mob/living/T = allocate(/mob/living/carbon/human/consistent/duel_test, get_step(run_loc_floor_bottom_left, EAST))
	for(var/profile_path in list(/datum/frost_challenger_profile/noob, /datum/frost_challenger_profile, /datum/frost_challenger_profile/cheater))
		var/datum/frost_challenger_setup/setup = tm_setup(T)
		setup.profile_type = profile_path
		var/mob/living/carbon/human/species/human/northern/frost_challenger/H = setup.spawn_at(run_loc_floor_bottom_left)
		var/datum/frost_challenger_ai/AI = H.challenger_ai
		SSfrostchallenger.processing -= AI
		TEST_ASSERT(AI.configuration_ready && AI.foe == T && AI.designated_opponent.resolve() == T, "Controller is configured and targeted before registration can produce its first tick")
		var/obj/item/rogueweapon/initial_weapon = H.get_active_held_item()
		TEST_ASSERT(H.challenger_equipped && H.head && H.wear_armor && initial_weapon?.wielded && istype(initial_weapon.special, /datum/special_intent/side_sweep/frost_challenger), "Outfit and native weapon grip finish before the first AI tick")
		TEST_ASSERT_EQUAL(AI.profile.type, profile_path, "Selected difficulty is applied at initialization")
		TEST_ASSERT(!(H in SShumannpc.processing), "TM actor never enters the unrelated human NPC scheduler")
		var/mob/living/B = group_opponent(H, NORTH)
		AI.refresh_hostiles()
		AI.tick()
		TEST_ASSERT(AI.foe == T && !AI.threat_for(B) && AI.hostiles.len == 1, "First Duel tick ignores the spectator")
		qdel(B)
		qdel(H)

/datum/unit_test/ratworld_challenger/tm_duel/Run()
	var/mob/living/T = allocate(/mob/living/carbon/human/consistent/duel_test, get_step(run_loc_floor_bottom_left, EAST))
	var/datum/frost_challenger_setup/setup = tm_setup(T)
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = setup.spawn_at(run_loc_floor_bottom_left)
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	SSfrostchallenger.processing -= AI
	var/mob/living/B = group_opponent(H, NORTH)
	var/epoch = AI.generation
	AI.incoming_swing(H, H, B, B.get_active_held_item())
	H.retaliate(B)
	AI.set_target(B)
	AI.observe()
	TEST_ASSERT(AI.foe == T && AI.generation == epoch && AI.hostiles.len == 1 && AI.observation.nearby_opponents == 1, "Outside interference cannot change Duel targeting, threats or tactical participant counts")
	var/before = AI.damage_total(H)
	H.apply_damage(10, BRUTE, BODY_ZONE_CHEST, 0, TRUE)
	TEST_ASSERT(AI.damage_total(H) > before && AI.foe == T, "Duel mode does not veto native damage from outside the duel")
	T.death()
	AI.refresh_hostiles()
	AI.tick()
	TEST_ASSERT(!AI.foe && !AI.designated_available && !AI.hostiles.len && H.mode == NPC_AI_IDLE, "Designated death leaves Duel idle despite nearby spectators")
	TEST_ASSERT(AI.assign_opponent(B), "An administrator can designate a replacement")
	TEST_ASSERT(AI.foe == B && AI.designated_opponent.resolve() == B, "Replacement becomes the only legal offensive target")
	B.forceMove(locate(1, 1, 1))
	AI.refresh_hostiles(FALSE)
	TEST_ASSERT(!AI.foe && !AI.designated_available, "Departure latches Duel idle until manual reassignment")
	B.forceMove(get_step(H, NORTH))
	AI.refresh_hostiles()
	TEST_ASSERT(!AI.foe, "Returning spectators are not automatically reacquired")
	AI.assign_opponent(B)
	qdel(B)
	TEST_ASSERT(!AI.foe && !AI.designated_opponent.resolve() && !AI.designated_available, "Deleted designated players leave no active target reference")

/datum/unit_test/ratworld_challenger/tm_group/Run()
	var/mob/living/T = allocate(/mob/living/carbon/human/consistent/duel_test, get_step(run_loc_floor_bottom_left, EAST))
	var/datum/frost_challenger_setup/setup = tm_setup(T, FROST_CHALLENGER_GROUP)
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = setup.spawn_at(run_loc_floor_bottom_left)
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	SSfrostchallenger.processing -= AI
	AI.profile.group_accuracy = 100
	var/mob/living/B = group_opponent(H, NORTH)
	B.apply_status_effect(/datum/status_effect/debuff/exposed)
	B.stamina = B.max_stamina
	B.emote("fatigue", forced = TRUE)
	AI.refresh_hostiles()
	AI.tick()
	TEST_ASSERT(AI.foe == T && AI.threat_for(B), "Group initialization engages its selected target while observing others")
	AI.initial_target_until = 0
	AI.target_commitment = 0
	AI.commit_until = 0
	AI.refresh_hostiles(FALSE)
	TEST_ASSERT(AI.foe == B, "Group awareness can exploit a better opportunity after initial commitment")
	AI.change_combat_mode(FROST_CHALLENGER_DUEL)
	TEST_ASSERT(AI.foe == T && AI.hostiles.len == 1 && !AI.threat_for(B), "Changing to Duel clears unrelated threats and returns to the designated opponent")
	AI.change_combat_mode(FROST_CHALLENGER_GROUP)
	TEST_ASSERT(AI.foe == T && AI.combat_mode == FROST_CHALLENGER_GROUP, "Changing back to Group preserves the designated starting opponent")
	SEND_SIGNAL(T, COMSIG_MOB_LOGOUT)
	TEST_ASSERT(!AI.threat_for(T) && !AI.designated_available, "Logout immediately releases participant signals and designated availability")

/datum/unit_test/ratworld_challenger/tm_pause_and_cancel/Run()
	var/mob/living/T = allocate(/mob/living/carbon/human/consistent/duel_test, get_step(run_loc_floor_bottom_left, EAST))
	var/datum/frost_challenger_setup/setup = tm_setup(T, FROST_CHALLENGER_DUEL, TRUE)
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = setup.spawn_at(run_loc_floor_bottom_left)
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	var/turf/start = H.loc
	for(var/i in 1 to 5)
		H.handle_ai()
		SSfrostchallenger.process_challenger(AI)
	TEST_ASSERT(AI.paused && AI.foe == T && !(AI in SSfrostchallenger.processing) && H.loc == start && !AI.offensive_attempts, "Spawn Paused retains configuration without autonomous movement or attacks")
	AI.set_paused(FALSE)
	TEST_ASSERT(AI.foe == T && (AI in SSfrostchallenger.processing) && AI.combat_mode == FROST_CHALLENGER_DUEL, "Resume preserves designated target and Duel restrictions")
	AI.set_paused(TRUE)
	TEST_ASSERT(AI.foe == T && AI.designated_available && !(AI in SSfrostchallenger.processing), "Pause cancels combat work without losing its configured opponent")
	var/count = SSfrostchallenger.controllers.len
	setup.complete = FALSE
	TEST_ASSERT_NULL(setup.spawn_at(start), "Cancelled/partial setup creates no NPC")
	setup.complete = TRUE
	setup.opponent = null
	TEST_ASSERT_NULL(setup.spawn_at(start), "Expired target selection creates no NPC")
	TEST_ASSERT_EQUAL(SSfrostchallenger.controllers.len, count, "Cancelled setup never registers a controller")

/datum/unit_test/ratworld_challenger/tm_cleanup/Run()
	var/baseline = SSfrostchallenger.controllers.len
	for(var/i in 1 to 4)
		var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist()
		var/datum/frost_challenger_ai/AI = H.challenger_ai
		H.adjustBruteLoss(H.maxHealth * 0.4)
		TEST_ASSERT(AI.sustain("heal") && AI.heal_flash && AI.heal_flash_timer, "Actual instant Miracle owns its transient visual and cancellable timer")
		var/obj/effect/spell_rune/flash = AI.heal_flash
		var/flash_timer = AI.heal_flash_timer
		AI.reset_combat()
		TEST_ASSERT(QDELETED(flash) && !AI.heal_flash_timer && !SStimer.timer_id_dict[flash_timer], "Reset immediately deletes the spell flash and cancels its timer")
		var/mob/living/T = group_opponent(H, EAST)
		AI.set_target(T)
		sleep(max(1, H.next_move - world.time + 1))
		var/obj/item/rogueweapon/W = H.get_active_held_item()
		var/datum/special_intent/side_sweep/frost_challenger/S = W.special
		AI.observe()
		AI.execute("special")
		TEST_ASSERT(AI.active_special == S && S.cast_timer, "A real native special is pending before target deletion")
		var/cast_timer = S.cast_timer
		qdel(T)
		TEST_ASSERT(!AI.active_special && !S.cast_timer && !SStimer.timer_id_dict[cast_timer], "Target deletion immediately cancels the bound special even after its weak reference stops resolving")
		qdel(H)
		TEST_ASSERT(QDELETED(AI) && !AI.owner && !AI.hostiles.len && !AI.watched_weapons.len && !AI.defense_timer && !(AI in SSfrostchallenger.processing) && !(AI in SSfrostchallenger.currentrun), "Despawn releases controller, signals, timers and scheduler entries")
		TEST_ASSERT_EQUAL(SSfrostchallenger.controllers.len, baseline, "Repeated spawn/fight/despawn cycles do not accumulate registered controllers")

/datum/unit_test/ratworld_challenger/tm_emergency/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/A = duelist()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/B = duelist()
	var/mob/living/T = duel_target(A)
	B.challenger_ai.set_target(T)
	A.handle_ai()
	B.handle_ai()
	TEST_ASSERT(SSfrostchallenger.pause_all() >= 2, "Emergency pause reaches all active registered Challengers")
	TEST_ASSERT(A.challenger_ai.paused && B.challenger_ai.paused && A.challenger_ai.foe == T && B.challenger_ai.foe == T, "Emergency pause preserves each configured encounter target")
	TEST_ASSERT(SSfrostchallenger.despawn_all() >= 2 && QDELETED(A) && QDELETED(B), "Emergency removal deletes paused NPCs through complete lifecycle cleanup")

/datum/unit_test/ratworld_cleanup/Run()
	var/datum/ratworld_encounter/E = allocate(/datum/ratworld_encounter, run_loc_floor_bottom_left, run_loc_floor_top_right)
	var/obj/projectile/ratworld/P = allocate(/obj/projectile/ratworld, run_loc_floor_bottom_left)
	P.setup(E)
	qdel(P)
	TEST_ASSERT(!P.trajectory && !P.beam_index && !P.encounter && !E.projectiles.len, "Deleted raid projectiles release native trajectory, beam and encounter references")
	var/datum/ratworld_pattern/pattern = new
	allocated += pattern
	var/datum/ratworld_event/event = E.schedule(E.clock + 5, pattern, run_loc_floor_bottom_left, CALLBACK(E, TYPE_PROC_REF(/datum/ratworld_encounter, clear)))
	event.event_owner = E
	qdel(E)
	TEST_ASSERT(QDELETED(event) && !event.event_owner && !event.action && !event.pattern && !(E in SSratworld.currentrun), "Encounter deletion releases queued callback ownership and subsystem references")
	var/datum/ratworld_encounter/test_queue_survivor/live = allocate(/datum/ratworld_encounter/test_queue_survivor, run_loc_floor_bottom_left, run_loc_floor_top_right)
	var/datum/ratworld_encounter/test_queue_delete/dying = allocate(/datum/ratworld_encounter/test_queue_delete, run_loc_floor_bottom_left, run_loc_floor_top_right)
	var/datum/controller/subsystem/ratworld/SS = SSratworld
	var/list/saved_run = SS.currentrun.Copy()
	var/saved_state = SS.state
	SS.currentrun = list(live, dying)
	for(var/i in 1 to 3)
		if(!SS.currentrun.len)
			break
		SS.state = SS_RUNNING
		SS.fire(TRUE)
	var/remaining = SS.currentrun.len
	SS.currentrun = saved_run
	SS.state = saved_state
	TEST_ASSERT(QDELETED(dying) && live.advances == 1 && !remaining, "Deleting an encounter inside advance neither skips the next encounter nor pops an empty processing queue")

/datum/ratworld_encounter/test_queue_delete/advance()
	qdel(src)
	return TRUE

/datum/ratworld_encounter/test_queue_survivor
	var/advances = 0

/datum/ratworld_encounter/test_queue_survivor/advance()
	advances++
	return TRUE
