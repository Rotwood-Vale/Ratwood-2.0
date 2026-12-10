/datum/unit_test/ratworld_challenger/proc/sustain_duelist(profile = /datum/frost_challenger_profile)
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist(profile)
	var/mob/living/carbon/human/T = duel_target(H)
	H.forceMove(locate(run_loc_floor_bottom_left.x + 1, run_loc_floor_bottom_left.y + 2, H.z))
	T.forceMove(locate(H.x + 3, H.y, H.z))
	H.challenger_ai.last_incoming_pressure = world.time - 20 SECONDS
	H.challenger_ai.last_approach = world.time - 20 SECONDS
	H.challenger_ai.observe()
	return H

/datum/unit_test/ratworld_challenger/directional_movement/Run()
	for(var/profile in list(/datum/frost_challenger_profile/noob, /datum/frost_challenger_profile, /datum/frost_challenger_profile/cheater))
		var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist(profile)
		var/datum/frost_challenger_ai/AI = H.challenger_ai
		H.face_atom(AI.foe)
		var/old_facing = H.dir
		H.toggle_rogmove_intent(MOVE_INTENT_RUN, TRUE)
		TEST_ASSERT(AI.step_native(NORTH), "Native sideways footwork moves")
		TEST_ASSERT_EQUAL(H.dir, old_facing, "Footwork keeps opponent-facing orientation")
		TEST_ASSERT_EQUAL(AI.directional_delay, 2, "Sideways footwork pays native two-decisecond penalty")
		TEST_ASSERT_EQUAL(H.m_intent, MOVE_INTENT_WALK, "Locked-facing sidestep cancels sprint")
		TEST_ASSERT(AI.next_step_at >= world.time + AI.movement_delay, "Real delay is applied to subsequent movement")
		sleep(max(world.tick_lag, CEILING(AI.next_step_at - world.time, world.tick_lag)))
		log_test("CHALLENGER DIAGONAL profile=[AI.profile.name] loc=[H.x],[H.y] step=[AI.can_step()] southwest=[AI.open_tile(get_step(H, SOUTHWEST))] south=[AI.open_tile(get_step(H, SOUTH))] west=[AI.open_tile(get_step(H, WEST))] next=[AI.next_step_at] time=[world.time]")
		TEST_ASSERT(AI.step_native(SOUTHWEST), "Backward diagonal traverses a safe corner")
		TEST_ASSERT_EQUAL(AI.directional_delay, 2, "Backward diagonal receives facing penalty")
		TEST_ASSERT_EQUAL(AI.movement_delay, 2 * (H.cached_multiplicative_slowdown + 2), "Diagonal doubles native movement delay including directional penalty")
		var/turf/at = H.loc
		ADD_TRAIT(H, TRAIT_MOVEMENT_BLOCKED, "movement_test")
		AI.next_step_at = 0
		TEST_ASSERT(!AI.step_native(EAST), "Direct AI step cannot bypass native movement-blocked trait")
		TEST_ASSERT_EQUAL(H.loc, at, "Blocked actor remains on its real turf")
		REMOVE_TRAIT(H, TRAIT_MOVEMENT_BLOCKED, "movement_test")
		qdel(AI.foe)
		qdel(H)

/datum/unit_test/ratworld_challenger/disengage/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist()
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	H.face_atom(AI.foe)
	var/fatigue_before = H.stamina
	TEST_ASSERT(AI.step_native(WEST, TRUE, TRUE), "Committed retreat uses real native movement")
	TEST_ASSERT_EQUAL(H.dir, WEST, "Committed retreat exposes the actor's back to its eastern opponent")
	TEST_ASSERT_EQUAL(AI.directional_delay, 0, "Forward disengagement has no locked-facing surcharge")
	TEST_ASSERT_EQUAL(H.m_intent, MOVE_INTENT_RUN, "Forward disengagement may use native RUN")
	TEST_ASSERT(H.stamina > fatigue_before, "Real native running spends fatigue")
	AI.combat_facing()
	TEST_ASSERT_EQUAL(H.dir, EAST, "Actor turns back before defending")
	TEST_ASSERT(H.tempfixeye && H.nodirchange, "Defensive footwork restores native locked-facing state")
	TEST_ASSERT_EQUAL(H.m_intent, MOVE_INTENT_WALK, "Returning to defense stops sprinting")
	var/mob/living/T = AI.foe
	T.forceMove(get_step(H, EAST))
	T.Knockdown(10 SECONDS)
	TEST_ASSERT(!AI.cast_window(4 SECONDS), "Regular does not read an unknown opponent knockdown duration")
	AI.set_profile(/datum/frost_challenger_profile/cheater)
	AI.set_target(T)
	AI.observe()
	TEST_ASSERT(AI.cast_window(4 SECONDS), "Cheater may inspect exact remaining native knockdown time")

/datum/unit_test/ratworld_challenger/disarm_special/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist()
	var/mob/living/carbon/human/T = duel_target(H)
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	var/obj/item/rogueweapon/W = H.get_active_held_item()
	var/datum/special_intent/side_sweep/frost_challenger/S = W.special
	AI.observe()
	AI.attack("special")
	TEST_ASSERT(AI.active_special == S, "Actual held weapon starts native special windup")
	H.dropItemToGround(W)
	TEST_ASSERT(S.cancelled && !S.warnings.len && !S.cast_timer, "Native disarm cancels the bound weapon special and warnings")
	var/before = T.getBruteLoss()
	sleep(10)
	TEST_ASSERT_EQUAL(T.getBruteLoss(), before, "Disarmed special cannot apply delayed damage")
	H.remove_status_effect(/datum/status_effect/debuff/specialcd)
	H.next_move = 0
	var/fatigue = H.stamina
	AI.attack("special")
	TEST_ASSERT_NULL(AI.active_special, "Disarmed AI cannot select an unarmed fallback special")
	TEST_ASSERT_EQUAL(H.stamina, fatigue, "Rejected weapon special cannot pay for a fallback")

/datum/unit_test/ratworld_challenger/recover_weapon/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist()
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	var/obj/item/rogueweapon/W = H.get_active_held_item()
	H.dropItemToGround(W)
	sleep(AI.profile.weapon_recovery_delay)
	AI.observe_equipment()
	log_test("CHALLENGER RECOVERY weapon=[W] loc=[W.loc] original=[AI.equipped_weapon?.resolve()] active=[H.get_active_held_item()] ready=[AI.recovery_available()] at=[AI.weapon_recover_at] time=[world.time] sustain=[AI.active_sustain] special=[AI.active_special] kick=[AI.kick_pending] held=[json_encode(H.held_items)]")
	AI.choose_action()
	log_test("CHALLENGER RECOVERY SCORES [json_encode(AI.scores)]")
	TEST_ASSERT_EQUAL(AI.choose_action(), "recover weapon", "Disarmed actor prioritizes safe recovery")
	TEST_ASSERT(AI.recover_weapon(), "Real dropped item is picked up through native attack_hand")
	TEST_ASSERT(W.loc == H && (W in H.held_items) && W.wielded, "Same item returns to a usable native grip")
	TEST_ASSERT(AI.equipped_weapon.resolve() == W, "Recovery preserves original weapon identity")
	H.dropItemToGround(W)
	var/mob/living/T = AI.foe
	T.put_in_active_hand(W)
	sleep(AI.profile.weapon_recovery_delay)
	AI.observe_equipment()
	TEST_ASSERT(!AI.recovery_available(), "A stolen weapon cannot be retrieved from opponent inventory")
	TEST_ASSERT(!AI.recover_weapon(), "Recovery cannot teleport a stolen item")
	TEST_ASSERT_EQUAL(W.loc, T, "Opponent keeps the actual stolen weapon")

/datum/unit_test/ratworld_challenger/native_heal/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist()
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	TEST_ASSERT(!AI.sustain("heal"), "Full-health NPC cannot waste Heal")
	H.adjustBruteLoss(H.maxHealth * 0.4)
	var/native_charge = AI.heal_spell.charge_counter
	for(var/i in 1 to 3)
		TEST_ASSERT_EQUAL(AI.choose_action(), "heal", "Injured actor selects a native healing window")
	TEST_ASSERT_EQUAL(AI.heal_spell.charge_counter, native_charge, "Utility scoring cannot reserve or consume a native spell charge")
	var/devotion = H.devotion.devotion
	var/fatigue = H.stamina
	TEST_ASSERT(AI.sustain("heal"), "NPC performs actual native self-healing miracle")
	var/datum/status_effect/buff/healing/aura = H.has_status_effect(/datum/status_effect/buff/healing)
	TEST_ASSERT(aura, "Native miracle creates real healing status")
	TEST_ASSERT(H.devotion.devotion < devotion, "Native devotion cost is paid")
	TEST_ASSERT(H.stamina > fatigue, "Native miracle fatigue cost is paid")
	var/loss = H.getBruteLoss()
	aura.tick()
	TEST_ASSERT(H.getBruteLoss() < loss, "Native healing status actually heals injury")
	TEST_ASSERT(AI.next_heal >= world.time + 44 SECONDS, "AI reuse interval supplements native cooldown")
	var/ready = AI.next_heal
	AI.set_profile(/datum/frost_challenger_profile/cheater)
	TEST_ASSERT_EQUAL(AI.next_heal, ready, "Profile change cannot refresh healing reuse")

/datum/unit_test/ratworld_challenger/heal_interrupted/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist()
	H.adjustBruteLoss(H.maxHealth * 0.4)
	var/start = world.time
	TEST_ASSERT(H.challenger_ai.sustain("heal"), "Actual native Miracle succeeds immediately")
	TEST_ASSERT_EQUAL(world.time, start, "No artificial Miracle preparation or sleep")
	TEST_ASSERT(H.has_status_effect(/datum/status_effect/buff/healing), "Instant Miracle retains native healing aura")

/datum/unit_test/ratworld_challenger/native_repair/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist()
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	var/obj/item/rogueweapon/W = H.get_active_held_item()
	W.obj_integrity = W.max_integrity * 0.2
	H.wear_armor.obj_integrity = H.wear_armor.max_integrity * 0.4
	TEST_ASSERT_EQUAL(AI.select_repair_target(), W, "Repair includes weapon and selects most damaged important equipped item")
	TEST_ASSERT_EQUAL(AI.choose_action(), "repair", "Passive opponent creates a legitimate Repair opportunity")
	var/integ = W.obj_integrity
	var/start = world.time
	TEST_ASSERT(AI.sustain("repair"), "Actual native Mending sequence succeeds")
	TEST_ASSERT(world.time >= start + 4 SECONDS, "Native repair channel is not skipped")
	TEST_ASSERT(W.obj_integrity > integ, "Native spell repairs actual item integrity")
	TEST_ASSERT_EQUAL(AI.repairs_completed, 1, "Successful repair is confirmed")
	TEST_ASSERT(AI.next_repair >= world.time + 59 SECONDS, "AI repair reuse is enforced")
	TEST_ASSERT(H.get_active_held_item() == W && W.wielded, "Repair preserves native weapon readiness")
	AI.next_repair = 0
	AI.last_incoming_pressure = world.time
	TEST_ASSERT(!AI.repair_window(), "Fresh meaningful pressure blocks repair")

/datum/unit_test/ratworld_challenger/repair_interrupted/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist()
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	var/obj/item/W = H.wear_armor
	W.obj_integrity = W.max_integrity * 0.3
	var/before = W.obj_integrity
	addtimer(CALLBACK(AI, TYPE_PROC_REF(/datum/frost_challenger_ai, reset_combat)), 5)
	TEST_ASSERT(!AI.sustain("repair"), "Reset interrupts actual native Mending do_after")
	sleep(4 SECONDS)
	TEST_ASSERT_EQUAL(W.obj_integrity, before, "No stale repair can complete after reset")
	TEST_ASSERT_EQUAL(AI.repairs_completed, 0, "Interrupted repair earns no success")
	TEST_ASSERT_NULL(H.taunt_audio_events["repair"], "Interrupted repair triggers no mockery")

/datum/unit_test/ratworld_challenger/potions/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist()
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	TEST_ASSERT_EQUAL(AI.potion_supply.len, 2, "Spawn supplies exactly two real health potions")
	TEST_ASSERT_EQUAL(AI.remaining_potions(), 2, "Both actual bottles are present and nonempty")
	H.adjustBruteLoss(H.maxHealth * 0.6)
	var/obj/item/rogueweapon/W = H.get_active_held_item()
	var/brute_before = H.getBruteLoss()
	TEST_ASSERT(AI.sustain("potion"), "Native bottle retrieval, corking and drinking succeed")
	while(AI.active_sustain == "potion")
		AI.advance_drinking()
		sleep(1)
	TEST_ASSERT(AI.gulps_completed > 0, "Actual native delayed doses are swallowed")
	TEST_ASSERT(H.reagents.has_reagent(/datum/reagent/medicine/healthpot) || H.getBruteLoss() < brute_before, "Native potion reagent enters the actor or has already metabolized")
	TEST_ASSERT(H.get_active_held_item() == W && W.wielded, "Drinking restores actual original weapon grip")
	var/datum/weakref/ref = AI.potion_supply[1]
	var/obj/item/reagent_containers/glass/bottle/alchemical/healthpot/frost_challenger/P = ref.resolve()
	TEST_ASSERT(P.reagents.total_volume < 30, "Actual bottle volume was consumed")
	var/volume = P.reagents.total_volume
	AI.set_profile(/datum/frost_challenger_profile/noob)
	AI.reset_combat()
	TEST_ASSERT_EQUAL(AI.potion_supply.len, 2, "Profile and encounter reset never replenish potion supply")
	TEST_ASSERT_EQUAL(P.reagents.total_volume, volume, "Reset cannot refill a partly consumed bottle")

/datum/unit_test/ratworld_challenger/potion_interrupted/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist()
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	H.adjustBruteLoss(H.maxHealth * 0.6)
	addtimer(CALLBACK(AI, TYPE_PROC_REF(/datum/frost_challenger_ai, reset_combat)), 2)
	TEST_ASSERT(AI.sustain("potion"), "Native drinking starts without a blocking channel")
	sleep(8)
	var/datum/weakref/ref = AI.potion_supply[1]
	var/obj/item/reagent_containers/glass/bottle/alchemical/healthpot/frost_challenger/P = ref.resolve()
	TEST_ASSERT_EQUAL(P.reagents.total_volume, 30, "Cancelled swallow cannot consume a stale dose")
	TEST_ASSERT(!H.reagents.has_reagent(/datum/reagent/medicine/healthpot), "Cancelled native dose cannot heal later")
	TEST_ASSERT_NULL(P.drink_timer, "Cancellation releases owned swallow timer")

/datum/unit_test/ratworld_challenger/native_voice/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist()
	H.voice_enabled = TRUE
	H.emote("pain", forced = TRUE)
	TEST_ASSERT_EQUAL(H.last_voice_clip, 'modular/ratworld/frost_challenger/audio/pain100.ogg', "Native pain emote selects full-health clip")
	H.adjustBruteLoss(H.maxHealth * 0.6)
	H.voice_busy_until = 0
	H.emote("paincrit", forced = TRUE)
	TEST_ASSERT_EQUAL(H.last_voice_clip, 'modular/ratworld/frost_challenger/audio/pain50.ogg', "Native critical pain routes to injury-band custom sound")
	TEST_ASSERT_EQUAL(H.native_voice_events["pain"], 2, "Native emote dispatch reaches NPC-specific voice selector")
	H.Knockdown(3)
	TEST_ASSERT_EQUAL(H.native_voice_events["knockdown"], 1, "Actual native knockdown emits custom voice once")
	H.Knockdown(5)
	TEST_ASSERT_EQUAL(H.native_voice_events["knockdown"], 1, "Extending existing knockdown cannot duplicate voice")
	var/datum/emote/living/pain/ordinary = new
	var/mob/living/carbon/human/T = H.challenger_ai.foe
	TEST_ASSERT(ordinary.get_sound(T), "Ordinary human pain selector remains native")
	qdel(ordinary)

/datum/unit_test/ratworld_challenger/taunt_cooldowns/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist()
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	H.voice_enabled = TRUE
	H.challenger_taunt_event("perfect defend", 1)
	TEST_ASSERT_EQUAL(H.next_combat_taunt, world.time + 3 SECONDS, "Combat-event category starts configurable three-second cooldown")
	H.challenger_taunt_event("kick knockdown", 2)
	TEST_ASSERT_EQUAL(H.taunt_audio_plays, 1, "Different events in one exchange cannot duplicate audio")
	H.next_taunt_audio = 0
	H.voice_busy_until = 0
	TEST_ASSERT(!H.challenger_taunt_event("bait", 3), "Clearing clip duration cannot bypass combat cooldown")
	sleep(3 SECONDS)
	TEST_ASSERT(AI.start_taunt(TRUE), "Extended mockery may start when voice is free")
	TEST_ASSERT_EQUAL(H.next_mockery, world.time + 20 SECONDS, "Extended sequence has configurable twenty-second cooldown")
	TEST_ASSERT_EQUAL(H.next_voluntary_taunt, world.time + 12 SECONDS, "Voluntary category has configurable twelve-second cooldown")
	AI.cancel_mockery()
	TEST_ASSERT(!AI.start_taunt(TRUE), "Even admin forced voluntary mockery respects category cooldown")
	AI.reset_combat()
	TEST_ASSERT(!AI.start_taunt(TRUE), "Combat reset cannot erase taunt cooldown")

/datum/unit_test/ratworld_challenger/native_jump_voice/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist()
	var/turf/before = H.loc
	TEST_ASSERT(H.jump_action(get_step(H, NORTH)), "Actual native jump is accepted")
	TEST_ASSERT(H.loc != before && !H.throwing, "Native jump really moved and landed")
	TEST_ASSERT_EQUAL(H.native_voice_events["jump"], 1, "Native jump emote requests jump sound once")
	TEST_ASSERT_EQUAL(H.native_voice_events["land"], 1, "Confirmed native landing requests land sound once")

/datum/unit_test/ratworld_challenger/sustain_lifecycle/Run()
	for(var/kind in list("repair"))
		var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist()
		var/datum/frost_challenger_ai/AI = H.challenger_ai
		H.adjustBruteLoss(H.maxHealth * 0.4)
		H.wear_armor.obj_integrity = H.wear_armor.max_integrity * 0.3
		var/obj/item/armor = H.wear_armor
		var/integ = armor.obj_integrity
		addtimer(CALLBACK(H, TYPE_PROC_REF(/mob/living, death)), 3)
		TEST_ASSERT(!AI.sustain(kind), "Death interrupts native sustain")
		TEST_ASSERT_NULL(AI.active_sustain, "Death releases sustain ownership")
		TEST_ASSERT_EQUAL(armor.obj_integrity, integ, "Death cannot complete a pending Repair")
	var/mob/living/carbon/human/species/human/northern/frost_challenger/deleted = sustain_duelist()
	var/datum/frost_challenger_ai/controller = deleted.challenger_ai
	deleted.wear_armor.obj_integrity = deleted.wear_armor.max_integrity * 0.3
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(qdel), deleted), 3)
	controller.sustain("repair")
	TEST_ASSERT(QDELETED(controller), "Deletion cleans up controller during a native cast")


/datum/unit_test/ratworld_challenger/prolonged_duel/Run()
	for(var/profile in list(/datum/frost_challenger_profile/noob, /datum/frost_challenger_profile, /datum/frost_challenger_profile/cheater))
		var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist(profile)
		var/datum/frost_challenger_ai/AI = H.challenger_ai
		AI.profile.decision_accuracy = initial(AI.profile.decision_accuracy)
		AI.profile.spacing_accuracy = initial(AI.profile.spacing_accuracy)
		AI.profile.armor_targeting = initial(AI.profile.armor_targeting)
		var/mob/living/carbon/human/T = AI.foe
		REMOVE_TRAIT(T, TRAIT_NODEF, "duel_test")
		T.equipOutfit(/datum/outfit/frost_challenger)
		ADD_TRAIT(T, TRAIT_HEAVYARMOR, "soak_fixture")
		T.rog_intent_change(1)
		T.used_intent = T.a_intent
		for(var/mob/living/actor in list(H, T))
			var/obj/item/W = actor.get_active_held_item()
			W.force = 1
			W.force_wielded = 1
			W.update_force_dynamic()
		var/obj/item/enemy_weapon = T.get_active_held_item()
		var/start = world.time
		var/next_sample = start
		var/next_life = start
		var/life_tick = 0
		var/next_enemy_step = 0
		var/attacks = 0
		while(world.time < start + 45 SECONDS && H.stat != DEAD && T.stat != DEAD)

			if(world.time >= next_life)

				H.mode = NPC_AI_HUNT
				T.mode = NPC_AI_OFF
				H.Life(SSmobs.wait * 0.1, ++life_tick)
				T.Life(SSmobs.wait * 0.1, life_tick)
				TEST_ASSERT(AI.regen_checks > 0, "Awake native human Life actually runs resource handlers")
				next_life = world.time + SSmobs.wait
			SSfrostchallenger.process_challenger(AI)
			T.face_atom(H)
			T.cmode = TRUE
			if(!T.IsDeadOrIncap() && world.time >= T.next_move && !T.has_status_effect(/datum/status_effect/debuff/clickcd))

				if(!T.get_active_held_item() && !QDELETED(enemy_weapon))
					if(T.get_inactive_held_item() == enemy_weapon)
						T.swap_hand()
					else if(isturf(enemy_weapon.loc) && T.Adjacent(enemy_weapon))
						enemy_weapon.attack_hand(T)
				if(get_dist(T, H) > T.a_intent.reach)
					if(world.time >= next_enemy_step)
						var/direction = get_dir(T, H)
						var/turf/next = get_step(T, direction)
						if(next.can_traverse_safely(T) && T.check_dodge_turf(next))
							step(T, direction)
							next_enemy_step = world.time + max(world.tick_lag, T.cached_multiplicative_slowdown * ((NSCOMPONENT(direction) && EWCOMPONENT(direction)) ? 2 : 1))
				else if(H.has_status_effect(/datum/status_effect/buff/clash) && !T.has_status_effect(/datum/status_effect/debuff/feintcd))
					T.swap_rmb_intent(/datum/rmb_intent/feint)
					T.try_special_attack(H)
				else
					T.swap_rmb_intent(/datum/rmb_intent/aimed)
					T.select_zone(BODY_ZONE_CHEST)
					T.used_intent = T.a_intent
					var/obj/item/W = T.get_active_held_item()
					if(W)
						W.melee_attack_chain(T, H)
					else
						T.rog_intent_change(4)
						T.used_intent = T.a_intent
						T.UnarmedAttack(H, TRUE)
					attacks++
			if(world.time >= next_sample)
				log_test("CHALLENGER DUEL SAMPLE profile=[AI.profile.name] elapsed_ds=[world.time - start] fatigue=[H.stamina]/[H.max_stamina] energy=[H.energy]/[H.max_energy] action=[AI.current_action] spent=[json_encode(AI.fatigue_spent)] regen=[AI.fatigue_recovered] guard_relief=[AI.defense_fatigue_relief] resets=[AI.stamina_resets]")
				next_sample = world.time + 5 SECONDS
			sleep(1)
		AI.paused = TRUE
		AI.cancel_sustain("soak complete")
		while(AI.busy)
			sleep(1)
		log_test("CHALLENGER DUEL RESULT profile=[AI.profile.name] elapsed_ds=[world.time - start] enemy_attacks=[attacks] peak=[AI.fatigue_peak] fatigue=[H.stamina]/[H.max_stamina] energy=[H.energy]/[H.max_energy] costs=[json_encode(AI.fatigue_spent)] recovered=[AI.fatigue_recovered] regen_events=[AI.regen_events] regen_checks=[AI.regen_checks] guard_relief=[AI.defense_fatigue_relief] resets=[AI.stamina_resets] exhausted=[AI.exhaustion_count] fatigue_emotes=[AI.fatigue_emotes] infinite_sources=[json_encode(H.status_traits?[TRAIT_INFINITE_STAMINA])] events=[json_encode(AI.event_counts)]")
		TEST_ASSERT(attacks >= 3, "Prolonged duel receives actual native attacks, including after disarm")
		TEST_ASSERT(AI.energy_spent > 0, "Prolonged native combat spends energy")
		TEST_ASSERT(!HAS_TRAIT(H, TRAIT_INFINITE_STAMINA) && !HAS_TRAIT(H, TRAIT_INFINITE_ENERGY), "No profile inherits infinite resource traits")
		TEST_ASSERT_EQUAL(AI.stamina_resets, 0, "Duel does not unexpectedly reset fatigue")
		qdel(T)
		qdel(H)


/datum/unit_test/ratworld_challenger/native_endurance/Run()
	for(var/profile in list(/datum/frost_challenger_profile/noob, /datum/frost_challenger_profile, /datum/frost_challenger_profile/cheater))
		var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist(profile)
		var/datum/frost_challenger_ai/AI = H.challenger_ai
		var/mob/living/carbon/human/T = AI.foe
		H.forceMove(locate(run_loc_floor_bottom_left.x, run_loc_floor_bottom_left.y, H.z))
		T.forceMove(locate(H.x + 1, H.y + 1, H.z))
		AI.profile.footwork_interval = 0
		AI.capabilities["predictive defense"] = FALSE
		var/start = world.time
		var/steps = 0
		var/next_life = start
		var/life_tick = 0
		var/index = 0
		var/list/route = list(EAST, EAST, EAST, NORTH, NORTH, NORTH, WEST, WEST, WEST, SOUTH, SOUTH, SOUTH)
		while(!AI.exhaustion_count && world.time < start + 70 SECONDS)
			if(world.time >= next_life)
				H.mode = NPC_AI_HUNT
				H.Life(SSmobs.wait * 0.1, ++life_tick)
				TEST_ASSERT(AI.regen_checks > 0, "Endurance driver includes actual awake native Life")
				next_life = world.time + SSmobs.wait
			if(world.time >= AI.next_step_at)
				var/direction = route[(index % route.len) + 1]
				if(AI.step_native(direction, TRUE, TRUE))
					steps++
					index++
			sleep(1)
		log_test("CHALLENGER ENDURANCE profile=[AI.profile.name] elapsed_ds=[world.time - start] steps=[steps] fatigue=[H.stamina]/[H.max_stamina] energy=[H.energy]/[H.max_energy] costs=[json_encode(AI.fatigue_spent)] recovered=[AI.fatigue_recovered] exhausted=[AI.exhaustion_count] fatigue_emotes=[AI.fatigue_emotes] infinite=[HAS_TRAIT(H, TRAIT_INFINITE_STAMINA)]")
		TEST_ASSERT(AI.exhaustion_count > 0 && H.stamina >= H.max_stamina, "Continuous real native running can exhaust every profile")
		TEST_ASSERT(AI.fatigue_emotes > 0, "Native exhaustion emits its fatigue cue for a clientless human")
		TEST_ASSERT(AI.fatigue_spent["sprint"] > 0, "Exhaustion is caused by measured native movement costs")
		qdel(T)
		qdel(H)

/datum/unit_test/ratworld_challenger/initiative/Run()
	for(var/weapon_path in list(/obj/item/rogueweapon/sword, /obj/item/rogueweapon/eaglebeak, /obj/item/rogueweapon/spear))
		var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist()
		var/datum/frost_challenger_ai/AI = H.challenger_ai
		var/mob/living/carbon/human/T = AI.foe
		var/obj/item/W = duel_weapon(T, weapon_path)
		W.wield(T, FALSE)
		if(weapon_path != /obj/item/rogueweapon/sword)
			for(var/i in 1 to T.possible_a_intents.len)
				var/datum/intent/I = T.possible_a_intents[i]
				if(I.reach == 2)
					T.rog_intent_change(i)
					break
		T.used_intent = T.a_intent
		var/obj/item/own_weapon = H.get_active_held_item()
		own_weapon.force = 1
		own_weapon.force_wielded = 1
		own_weapon.update_force_dynamic()
		var/start = world.time
		var/next_enemy_step = 0
		while(world.time < start + 12 SECONDS)
			SSfrostchallenger.process_challenger(AI)
			T.face_atom(H)
			if(world.time >= T.next_move && get_dist(T, H) <= T.used_intent.reach && !T.has_status_effect(/datum/status_effect/debuff/clickcd))
				W.melee_attack_chain(T, H)
			if(weapon_path != /obj/item/rogueweapon/sword && world.time >= next_enemy_step && get_dist(T, H) < 2)
				var/turf/away = get_step(T, get_dir(H, T))
				if(away.can_traverse_safely(T) && T.check_dodge_turf(away))
					step(T, get_dir(T, away))
				next_enemy_step = world.time + max(2, T.cached_multiplicative_slowdown)
			sleep(1)
		log_test("CHALLENGER INITIATIVE weapon=[weapon_path] attempts=[AI.offensive_attempts] hits=[AI.confirmed_attacks] damage=[AI.damage_total(T)] dead_zone_ds=[AI.dead_zone_time] unlocked=[AI.unlocked_decisions]")
		TEST_ASSERT(AI.offensive_attempts > 0, "Autonomous Regular initiates against real weapon matchup")
		TEST_ASSERT(AI.confirmed_attacks > 0 && AI.damage_total(T) > 0, "Autonomous pressure actually lands native damage")
		qdel(T)
		qdel(H)

/datum/unit_test/ratworld_challenger/defense_conversion/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist()
	var/mob/living/carbon/human/T = duel_target(H)
	var/obj/item/W = duel_weapon(T)
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	AI.observe()
	TEST_ASSERT(AI.raise_native_guard(), "Real native guard is available")
	W.melee_attack_chain(T, H)
	TEST_ASSERT(AI.event_counts["perfect defend"], "Native attack really consumed the guard")
	var/end = world.time + 2 SECONDS
	while(world.time < end && !AI.defense_conversions)
		SSfrostchallenger.process_challenger(AI)
		sleep(1)
	TEST_ASSERT(AI.defense_conversions > 0 && AI.damage_total(T) > 0, "Autonomous controller converts native defense into a damaging attack")

/datum/unit_test/ratworld_challenger/failed_escape/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = sustain_duelist()
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	ADD_TRAIT(H, TRAIT_MOVEMENT_BLOCKED, "escape_test")
	AI.execute("disengage")
	AI.escape_started = world.time - AI.profile.sustain_escape_limit
	AI.update_pressure()
	TEST_ASSERT_EQUAL(AI.abandoned_sustain, 1, "A blocked escape is bounded and abandoned")
	TEST_ASSERT(AI.sustain_backoff > world.time && AI.commit_until > world.time, "Failed retreat produces backoff and renewed offensive commitment")
	REMOVE_TRAIT(H, TRAIT_MOVEMENT_BLOCKED, "escape_test")

/datum/unit_test/ratworld_challenger/special_completed/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = duelist()
	var/mob/living/carbon/human/T = duel_target(H)
	var/obj/item/rogueweapon/W = H.get_active_held_item()
	var/datum/special_intent/side_sweep/frost_challenger/S = W.special
	H.challenger_ai.observe()
	H.challenger_ai.attack("special")
	sleep(S.delay + 2)
	TEST_ASSERT(T.getBruteLoss() > 0, "Completed native special still applies its damage")
	TEST_ASSERT_NULL(S.iparent, "Completed special releases weapon reference")
	TEST_ASSERT_NULL(S.howner, "Completed special releases actor reference")
