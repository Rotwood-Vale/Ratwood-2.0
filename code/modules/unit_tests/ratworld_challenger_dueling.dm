/mob/living/carbon/human/species/human/northern/frost_challenger/duel_test/checkmiss(mob/living/user)
	return FALSE

/mob/living/carbon/human/consistent/duel_test/checkmiss(mob/living/user)
	return FALSE

/obj/structure/ratworld_duel_obstacle
	name = "duel test obstruction"
	density = TRUE
	anchored = TRUE

/datum/unit_test/ratworld_challenger/proc/duelist(profile = /datum/frost_challenger_profile)
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = challenger(/mob/living/carbon/human/species/human/northern/frost_challenger/duel_test)
	H.challenger_ai.set_profile(profile)
	H.challenger_ai.profile.armor_targeting = 100
	H.challenger_ai.profile.decision_accuracy = 100
	H.challenger_ai.profile.spacing_accuracy = 100
	return H

/datum/unit_test/ratworld_challenger/proc/duel_target(mob/living/carbon/human/species/human/northern/frost_challenger/H)
	var/mob/living/carbon/human/T = allocate(/mob/living/carbon/human/consistent/duel_test, get_step(get_turf(H), EAST))
	ADD_TRAIT(T, TRAIT_NODEF, "duel_test")
	H.challenger_ai.set_target(T)
	H.cmode = TRUE
	T.cmode = TRUE
	H.face_atom(T)
	T.face_atom(H)
	return T

/datum/unit_test/ratworld_challenger/proc/duel_weapon(mob/living/carbon/human/T, path = /obj/item/rogueweapon/sword)
	var/obj/item/W = allocate(path)
	W.force = 1
	W.force_wielded = 1
	W.update_force_dynamic()
	T.put_in_active_hand(W)
	T.rog_intent_change(1)
	T.used_intent = T.a_intent
	return W

/datum/unit_test/ratworld_challenger/bait_native/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist(/datum/frost_challenger_profile/cheater)
	var/mob/living/carbon/human/T = duel_target(H)
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	T.select_zone(BODY_ZONE_HEAD)
	AI.observe()
	var/before = T.stamina
	TEST_ASSERT(AI.limb_bait(), "Cheater's native matching limb bait succeeds")
	TEST_ASSERT(T.has_status_effect(/datum/status_effect/debuff/baited), "Native protection applied")
	TEST_ASSERT(T.has_status_effect(/datum/status_effect/debuff/exposed), "Native exposure applied")
	TEST_ASSERT(T.has_status_effect(/datum/status_effect/debuff/clickcd), "Native attack recovery applied")
	TEST_ASSERT(T.stamina > before, "Native bait drains target fatigue")
	TEST_ASSERT_EQUAL(AI.memory.bait_successes, 1, "Confirmed success counted once")
	TEST_ASSERT_EQUAL(AI.event_counts["bait success"], 1, "Actual outcome grants confidence")
	TEST_ASSERT(!AI.can_bait(), "Native user cooldown blocks repeat")
	H.remove_status_effect(/datum/status_effect/debuff/baitcd)
	TEST_ASSERT(!AI.can_bait(), "Cheater sees repeat-bait protection and avoids wasting an attempt")

	H.next_move = 0
	var/own_before = H.stamina
	H.try_special_attack(T)
	TEST_ASSERT(H.stamina > own_before, "Native repeat-bait failure costs fatigue")
	TEST_ASSERT_EQUAL(AI.memory.bait_failures, 1, "Invocation is not mistaken for success")

/datum/unit_test/ratworld_challenger/bait_failure_and_chest/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist(/datum/frost_challenger_profile/noob)
	var/mob/living/carbon/human/T = duel_target(H)
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	T.select_zone(BODY_ZONE_L_LEG)
	AI.memory.predicted_zone = BODY_ZONE_HEAD
	var/confidence = AI.confidence
	TEST_ASSERT(!AI.limb_bait(), "Guessed mismatched limb fails through native AIMED")
	TEST_ASSERT(H.stamina > 0, "Failed bait paid native fatigue penalty")
	TEST_ASSERT(AI.confidence < confidence, "Confirmed failure lowers confidence")
	TEST_ASSERT(!T.has_status_effect(/datum/status_effect/debuff/exposed), "Failed bait does not fabricate exposure")
	H.remove_status_effect(/datum/status_effect/debuff/baitcd)
	T.remove_status_effect(/datum/status_effect/debuff/baited)
	H.next_move = 0
	T.select_zone(BODY_ZONE_CHEST)
	H.select_zone(BODY_ZONE_HEAD)
	H.swap_rmb_intent(/datum/rmb_intent/aimed)
	H.try_special_attack(T)
	TEST_ASSERT(!T.has_status_effect(/datum/status_effect/debuff/exposed), "Chest target cannot be baited")
	H.remove_status_effect(/datum/status_effect/debuff/baitcd)
	H.select_zone(BODY_ZONE_CHEST)
	H.next_move = 0
	H.try_special_attack(T)
	TEST_ASSERT(!H.has_status_effect(/datum/status_effect/debuff/baitcd), "Offering own chest cannot start a bait or waste cooldown")

/datum/unit_test/ratworld_challenger/bait_followup/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist(/datum/frost_challenger_profile/cheater)
	var/mob/living/carbon/human/T = duel_target(H)
	T.select_zone(BODY_ZONE_R_ARM)
	TEST_ASSERT(H.challenger_ai.limb_bait(), "First actual native bait succeeds")
	sleep(1)
	H.challenger_ai.observe()
	H.challenger_ai.capabilities["special"] = FALSE
	TEST_ASSERT_EQUAL(H.challenger_ai.choose_action(), "punish", "First bait creates a real exposed-target attack opportunity")

	H.remove_status_effect(/datum/status_effect/debuff/baitcd)
	T.remove_status_effect(/datum/status_effect/debuff/baited)
	TEST_ASSERT(H.challenger_ai.limb_bait(), "Second actual native bait succeeds")
	TEST_ASSERT(T.IsOffBalanced(), "Native repeat-success rule actually removes target footing")
	sleep(1)
	H.challenger_ai.observe()
	TEST_ASSERT_EQUAL(H.challenger_ai.choose_action(), "kick", "Confirmed lost footing prioritizes genuine kick knockdown")
	H.challenger_ai.kick()
	TEST_ASSERT(T.IsKnockdown(), "Real bait-to-native-kick sequence produces actual knockdown")

/datum/unit_test/ratworld_challenger/bait_observed_history/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist()
	var/mob/living/carbon/human/T = duel_target(H)
	ADD_TRAIT(H, TRAIT_NODEF, "history_test")
	var/obj/item/W = duel_weapon(T)
	for(var/i in 1 to 3)
		T.select_zone(BODY_ZONE_HEAD)
		T.next_move = 0
		W.melee_attack_chain(T, H)
	TEST_ASSERT_EQUAL(H.challenger_ai.memory.zone_history.len, 3, "Actual native head impacts populate rolling limb history")
	T.select_zone(BODY_ZONE_R_LEG)
	TEST_ASSERT_EQUAL(H.challenger_ai.bait_prediction(), BODY_ZONE_HEAD, "Regular predicts observed history, not hidden current zone")
	TEST_ASSERT_NULL(H.challenger_ai.observation.opponent_zone, "Regular snapshot never exposes selected zone")
	H.next_move = 0
	TEST_ASSERT(!H.challenger_ai.limb_bait(), "A changed hidden selection defeats Regular's learned prediction")
	TEST_ASSERT_EQUAL(H.challenger_ai.memory.bait_failures, 1, "Prediction learns from actual native failure")
	H.challenger_ai.memory.predict_limb()
	TEST_ASSERT(H.challenger_ai.memory.prediction_confidence < H.challenger_ai.profile.bait_prediction_threshold, "Wrong prediction reduces confidence enough to stop blind repeated guesses")

/datum/unit_test/ratworld_challenger/counter_bait/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist()
	var/mob/living/carbon/human/T = duel_target(H)
	for(var/i in 1 to 2)
		T.remove_status_effect(/datum/status_effect/debuff/baitcd)
		H.remove_status_effect(/datum/status_effect/debuff/baited)
		T.next_move = 0
		H.select_zone(BODY_ZONE_HEAD)
		T.select_zone(BODY_ZONE_HEAD)
		T.swap_rmb_intent(/datum/rmb_intent/aimed)
		T.try_special_attack(H)
	TEST_ASSERT_EQUAL(H.challenger_ai.memory.enemy_bait_successes, 2, "Two actual native enemy baits observed")
	TEST_ASSERT(H.challenger_ai.select_zone() != BODY_ZONE_HEAD, "Repeated countered head attacks switch to another viable zone")
	TEST_ASSERT(H.challenger_ai.memory.counter_until[BODY_ZONE_HEAD] > world.time, "Counter avoidance persists temporarily")

/datum/unit_test/ratworld_challenger/feint_guard/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist()
	var/mob/living/carbon/human/T = duel_target(H)
	duel_weapon(T)
	TEST_ASSERT(T.try_guard(), "Opponent raises actual native guard")
	H.challenger_ai.observe()
	TEST_ASSERT_EQUAL(H.challenger_ai.choose_action(), "feint", "Raised guard triggers tactical FEINT separately from AIMED")
	TEST_ASSERT(H.challenger_ai.feint(), "Real native feint invocation has a confirmed outcome")
	TEST_ASSERT(!T.has_status_effect(/datum/status_effect/buff/clash), "Native feint disrupts actual guard")
	TEST_ASSERT(H.has_status_effect(/datum/status_effect/debuff/feintcd), "Native feint cooldown remains enforced")
	TEST_ASSERT(H.challenger_ai.punish_until > world.time, "Confirmed disruption creates punish window")
	TEST_ASSERT(!H.challenger_ai.feint(), "Cannot bypass native feint cooldown")

/datum/unit_test/ratworld_challenger/committed_defense/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist()
	var/mob/living/carbon/human/T = duel_target(H)
	var/obj/item/W = duel_weapon(T, /obj/item/rogueweapon/greatsword)
	H.challenger_ai.profile.defensive_timing = 100
	H.challenger_ai.observe()
	TEST_ASSERT(T.used_intent.swingdelay > H.challenger_ai.profile.reaction_delay, "Native Chop supplies a reactable commitment")
	W.melee_attack_chain(T, H)
	TEST_ASSERT_EQUAL(H.challenger_ai.event_counts["perfect defend"], 1, "Timed native Defend catches committed Chop")
	TEST_ASSERT_EQUAL(H.taunt_audio_events["perfect defend"], 1, "Confirmed perfect defend requests the custom taunt")
	TEST_ASSERT_EQUAL(H.challenger_ai.memory.intent_history.len, 1, "Actual visible committed intent enters bounded opponent history")
	TEST_ASSERT_NULL(H.challenger_ai.defense_timer, "Defense prediction timer completed")

/datum/unit_test/ratworld_challenger/instant_defense_privilege/Run()
	for(var/profile in list(/datum/frost_challenger_profile, /datum/frost_challenger_profile/cheater))
		var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist(profile)
		var/mob/living/carbon/human/T = duel_target(H)
		var/obj/item/W = duel_weapon(T)
		T.used_intent.swingdelay = 0
		H.challenger_ai.observe()
		W.melee_attack_chain(T, H)
		if(profile == /datum/frost_challenger_profile/cheater)
			TEST_ASSERT_EQUAL(H.challenger_ai.event_counts["perfect defend"], 1, "Cheater's isolated pre-impact hook resolves actual native guard")
		else
			TEST_ASSERT_NULL(H.challenger_ai.event_counts["perfect defend"], "Regular cannot retroactively react to first instant attack")
			TEST_ASSERT_EQUAL(H.challenger_ai.memory.intent_history.len, 0, "Regular does not learn a hidden selected intent from an instant pre-impact input")

/datum/unit_test/ratworld_challenger/kick_native/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist()
	var/mob/living/carbon/human/T = duel_target(H)
	T.OffBalance(4 SECONDS)
	H.challenger_ai.observe()
	TEST_ASSERT_EQUAL(H.challenger_ai.choose_action(), "kick", "Off-balance creates a dedicated native kick opportunity")
	TEST_ASSERT(H.challenger_ai.kick(), "Native kick executes")
	TEST_ASSERT(T.IsKnockdown(), "Real native kick produces actual knockdown")
	TEST_ASSERT_EQUAL(H.challenger_ai.event_counts["kick knockdown"], 1, "Confirmed knockdown counted once")
	TEST_ASSERT_EQUAL(H.taunt_audio_events["kick knockdown"], 1, "Actual knockdown triggers custom voice")
	TEST_ASSERT(H.challenger_ai.fatigue_spent["kick"] > 0, "Native kick's actual fatigue cost is recorded")

/datum/unit_test/ratworld_challenger/kick_cancel/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist()
	var/mob/living/carbon/human/T = duel_target(H)
	T.OffBalance(4 SECONDS)
	H.challenger_ai.observe()
	var/turf/before = get_turf(T)
	addtimer(CALLBACK(H.challenger_ai, TYPE_PROC_REF(/datum/frost_challenger_ai, reset_combat)), 1)
	H.challenger_ai.kick()
	TEST_ASSERT_EQUAL(get_turf(T), before, "Reset during native windup prevents stale shove")
	TEST_ASSERT(!T.IsKnockdown(), "Cancelled kick cannot knock down")
	TEST_ASSERT_NULL(H.taunt_audio_events["kick knockdown"], "Attempting/cancelling a kick cannot trigger success audio")

/datum/unit_test/ratworld_challenger/kick_existing_knockdown/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist()
	var/mob/living/carbon/human/T = duel_target(H)
	T.OffBalance(4 SECONDS)
	H.challenger_ai.observe()
	RegisterSignal(H, COMSIG_MOB_ON_KICK, PROC_REF(knockdown_during_windup))
	H.challenger_ai.kick()
	UnregisterSignal(H, COMSIG_MOB_ON_KICK)
	TEST_ASSERT(T.IsKnockdown(), "Separate native cause knocked down target during windup")
	TEST_ASSERT(H.challenger_ai.kick_impact_checked && H.challenger_ai.kick_was_down_at_impact, "Native pre-impact check observes the separate knockdown")
	TEST_ASSERT_NULL(H.challenger_ai.event_counts["kick knockdown"], "Kick cannot claim a knockdown that already existed at impact")
	TEST_ASSERT_NULL(H.taunt_audio_events["kick knockdown"], "Unrelated knockdown cannot produce kick success audio")

/datum/unit_test/ratworld_challenger/kick_existing_knockdown/proc/knockdown_during_windup(mob/living/carbon/human/species/human/northern/frost_challenger/source)
	SIGNAL_HANDLER
	source.challenger_ai.foe.Knockdown(10)

/datum/unit_test/ratworld_challenger/wall_kick/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist()
	var/mob/living/carbon/human/T = duel_target(H)
	H.forceMove(locate(H.x + 3, H.y + 3, H.z))
	T.forceMove(get_step(H, EAST))
	allocate(/obj/structure/ratworld_duel_obstacle, get_step(T, EAST))
	TEST_ASSERT(H.challenger_ai.wall_kick_from(get_turf(H)), "Actual attacker-through-target shove direction points into obstruction")
	TEST_ASSERT(!H.challenger_ai.wall_kick_from(get_step(T, NORTH)), "Sideways attack position does not falsely promise same wall kick")
	H.challenger_ai.observe()
	TEST_ASSERT(H.challenger_ai.movement_score(get_turf(H), "reposition") > H.challenger_ai.movement_score(get_step(T, NORTH), "reposition"), "Close wall positioning favors the actual knockdown angle")
	H.challenger_ai.kick()
	TEST_ASSERT(T.IsKnockdown(), "Native blocked shove performs wall knockdown")

/datum/unit_test/ratworld_challenger/stamina_and_outfit/Run()
	for(var/profile in list(/datum/frost_challenger_profile/noob, /datum/frost_challenger_profile, /datum/frost_challenger_profile/cheater))
		var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist(profile)
		duel_target(H)
		TEST_ASSERT(!HAS_TRAIT(H, TRAIT_INFINITE_STAMINA), "All profiles retain finite native fatigue")
		TEST_ASSERT(H.head && H.wear_armor && H.wear_pants && H.gloves && H.shoes && H.wear_neck && H.wear_wrists, "Complete outfit including wrists actually equips")
		TEST_ASSERT_EQUAL(H.wear_wrists.sleeved, 'modular/ratworld/sprites/onmob/frost_wrists.dmi', "Bracer arm sprites use sheet")
		H.update_inv_wrists()
		var/list/sleeves = H.overlays_standing[WRISTSLEEVE_LAYER]
		TEST_ASSERT(length(sleeves) > 0, "Bracer sleeve overlays remain visible over heavy armor")
		for(var/mutable_appearance/A as anything in sleeves)
			TEST_ASSERT(A.icon_state in icon_states(A.icon), "Actual selected bracer sleeve state exists")
		H.stamina_add(H.max_stamina * 0.6)
		TEST_ASSERT(H.stamina > 0, "Real native expenditure affects fatigue")
		TEST_ASSERT(!H.stamina_add(H.max_stamina), "Real native exhaustion can be reached")
		TEST_ASSERT_EQUAL(H.challenger_ai.exhaustion_count, 1, "Exhaustion telemetry records actual threshold crossing")
		log_test("CHALLENGER STAMINA profile=[H.challenger_ai.profile.name] mind=[!!H.mind] fatigue=[H.stamina]/[H.max_stamina] energy=[H.energy]/[H.max_energy] infinite=[HAS_TRAIT(H, TRAIT_INFINITE_STAMINA)] costs=[json_encode(H.challenger_ai.fatigue_spent)]")

/datum/unit_test/ratworld_challenger/footwork_and_memory/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist()
	var/mob/living/carbon/human/T = duel_target(H)
	H.forceMove(locate(run_loc_floor_bottom_left.x + 1, run_loc_floor_bottom_left.y + 2, H.z))
	T.forceMove(locate(H.x + 2, H.y, H.z))
	H.challenger_ai.observe()
	H.challenger_ai.pressure_until = 0
	var/old_x = H.x
	H.challenger_ai.duel_step("neutral")
	TEST_ASSERT(H.challenger_ai.movement_tile, "Neutral footwork evaluates and selects a real safe tile")
	TEST_ASSERT(H.x <= old_x, "Neutral spacing does not bulldoze directly into enemy reach")
	var/next_step = H.challenger_ai.next_step_at
	var/turf/after = get_turf(H)
	H.challenger_ai.duel_step("neutral")
	TEST_ASSERT_EQUAL(get_turf(H), after, "Footwork respects native and profile movement deadlines")
	TEST_ASSERT_EQUAL(H.challenger_ai.next_step_at, next_step, "No catch-up movement on repeated tick")
	H.challenger_ai.memory.note("forward", 5)
	H.challenger_ai.observe()
	TEST_ASSERT(H.challenger_ai.observation.preferred_distance >= H.challenger_ai.observation.opponent_reach + 2, "Aggressive forward pressure increases defensive spacing")
	for(var/i in 1 to 18)
		var/mob/living/M = allocate(/mob/living/carbon/human/consistent)
		H.challenger_ai.memory_for(M)
	TEST_ASSERT_EQUAL(H.challenger_ai.opponent_memories.len, 12, "Per-opponent memory is bounded by the encounter participant budget")
	TEST_ASSERT(!QDELETED(H.challenger_ai.memory), "Registry history cannot evict the active opponent's memory")

/datum/unit_test/ratworld_challenger/fidget_and_audio/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist()
	var/mob/living/carbon/human/T = duel_target(H)
	T.forceMove(locate(H.x + 4, H.y, H.z))
	H.challenger_ai.observe()
	var/obj/item/W = H.get_active_held_item()
	TEST_ASSERT(H.challenger_ai.begin_mockery(TRUE, "fidget"), "Native fidget routine begins")
	H.challenger_ai.advance_mockery()
	TEST_ASSERT(!W.wielded, "Actual native unwield changed combat grip")
	H.apply_damage(5, BRUTE, BODY_ZONE_CHEST, 0, TRUE)
	TEST_ASSERT_EQUAL(H.challenger_ai.taunt_step, 0, "Real damage interrupts fidget")
	TEST_ASSERT(W.wielded && W.loc == H && H.get_active_held_item() == W, "Interruption restores native usable grip without dropping or moving weapon")
	H.voice_enabled = TRUE
	H.next_voice = world.time + 4 SECONDS
	H.challenger_taunt_event("perfect defend", 1)
	TEST_ASSERT_EQUAL(H.taunt_audio_plays, 1, "Pain cooldown cannot suppress combat-event taunt")
	H.challenger_taunt_event("perfect defend", 1)
	TEST_ASSERT_EQUAL(H.taunt_audio_plays, 1, "Duplicate event cannot duplicate playback")
	H.challenger_taunt_event("kick knockdown", 2)
	TEST_ASSERT(!H.pending_taunt_audio, "One exchange cannot queue a second combat taunt")
	TEST_ASSERT_EQUAL(H.taunt_audio_plays, 1, "Shared combat-event cooldown coalesces the exchange")
	H.next_taunt_audio = 0
	H.voice_busy_until = 0
	H.next_combat_taunt = 0
	H.challenger_taunt_event("kick knockdown", 3)
	TEST_ASSERT_EQUAL(H.taunt_audio_plays, 2, "A later exchange may play another combat taunt")
	var/datum/emote/living/laugh/frost_challenger/laugh = new
	TEST_ASSERT_NULL(laugh.get_sound(H), "NPC-specific native laugh suppresses ordinary laugh sound")
	qdel(laugh)

/datum/unit_test/ratworld_challenger/observable_playstyles/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist()
	var/mob/living/carbon/human/T = duel_target(H)
	H.forceMove(locate(run_loc_floor_bottom_left.x + 1, run_loc_floor_bottom_left.y + 2, H.z))
	T.forceMove(locate(H.x + 2, H.y, H.z))
	var/obj/item/W = duel_weapon(T)
	ADD_TRAIT(H, TRAIT_NODEF, "playstyle_test")
	H.challenger_ai.observe()
	for(var/i in 1 to 6)
		T.Move(get_step(T, WEST), WEST)
		H.challenger_ai.observe()
		T.next_move = 0
		W.melee_attack_chain(T, H)
		T.Move(get_step(T, EAST), EAST)
		H.challenger_ai.observe()
	H.challenger_ai.next_probe = 0
	H.challenger_ai.update_tactics()
	var/aggressive_probe_delay = H.challenger_ai.next_probe - world.time
	TEST_ASSERT(H.challenger_ai.playstyle_scores["aggressive"] > H.challenger_ai.playstyle_scores["defensive"], "Real forward attacks produce aggressive tendency")
	var/mob/living/carbon/human/species/human/northern/frost_challenger/P = duelist()
	var/mob/living/carbon/human/defensive = duel_target(P)
	duel_weapon(defensive)
	for(var/i in 1 to 3)
		defensive.remove_status_effect(/datum/status_effect/debuff/clashcd)
		TEST_ASSERT(defensive.try_guard(), "Real defensive guard can be raised")
		P.challenger_ai.observe()
		defensive.remove_status_effect(/datum/status_effect/buff/clash)
		P.challenger_ai.observe()
	P.challenger_ai.next_probe = 0
	P.challenger_ai.update_tactics()
	TEST_ASSERT(P.challenger_ai.next_probe - world.time < aggressive_probe_delay, "Observed defensive passivity increases pressure while aggression favors patient spacing")

/datum/unit_test/ratworld_challenger/plain_human_control/Run()
	var/mob/living/carbon/human/A = allocate(/mob/living/carbon/human/consistent/duel_test)
	var/mob/living/carbon/human/B = allocate(/mob/living/carbon/human/consistent/duel_test, get_step(A, EAST))
	A.cmode = TRUE
	A.select_zone(BODY_ZONE_L_ARM)
	B.select_zone(BODY_ZONE_L_ARM)
	A.swap_rmb_intent(/datum/rmb_intent/aimed)
	var/before = B.stamina
	A.try_special_attack(B)
	TEST_ASSERT_EQUAL(B.bait_stacks, 1, "Plain humans retain native matching-bait stack rule")
	TEST_ASSERT(B.stamina > before, "Plain-human bait still applies native fatigue")
	TEST_ASSERT(B.has_status_effect(/datum/status_effect/debuff/exposed), "Plain-human bait retains native exposure")
	TEST_ASSERT(A.has_status_effect(/datum/status_effect/debuff/baitcd), "Plain-human cooldown is unchanged without any Challenger handler")
