/datum/unit_test/ratworld_challenger/proc/challenger(path = /mob/living/carbon/human/species/human/northern/frost_challenger)
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = allocate(path)
	SSfrostchallenger.processing -= H.challenger_ai

	RegisterSignal(H, COMSIG_HUMAN_LIFE, PROC_REF(manual_challenger_life))
	H.voice_enabled = FALSE
	H.challenger_ai.profile.armor_targeting = 100
	return H

/datum/unit_test/ratworld_challenger/proc/manual_challenger_life(mob/living/carbon/human/H)
	SIGNAL_HANDLER
	H.mode = NPC_AI_OFF

/datum/unit_test/ratworld_challenger/proc/opponent(mob/living/carbon/human/species/human/northern/frost_challenger/H)
	var/mob/living/carbon/human/consistent/T = allocate(/mob/living/carbon/human/consistent, get_step(get_turf(H), EAST))
	ADD_TRAIT(T, TRAIT_NODEF, "challenger_test")
	H.challenger_ai.set_target(T)
	H.cmode = TRUE
	H.face_atom(T)
	return T

/datum/unit_test/ratworld_challenger/Run()
	var/list/variants = list(/mob/living/carbon/human/species/human/northern/frost_challenger/noob, /mob/living/carbon/human/species/human/northern/frost_challenger, /mob/living/carbon/human/species/human/northern/frost_challenger/cheater)
	var/list/confidences = list(65, 50, 90)
	for(var/i in 1 to 3)
		var/mob/living/carbon/human/species/human/northern/frost_challenger/H = challenger(variants[i])
		TEST_ASSERT_EQUAL(H.STASTR, 14, "Same strength")
		TEST_ASSERT_EQUAL(H.STACON, 14, "Same constitution")
		TEST_ASSERT_EQUAL(H.STASPD, 11, "Same speed")
		TEST_ASSERT_EQUAL(H.get_skill_level(/datum/skill/combat/swords), 4, "Same native sword skill")
		TEST_ASSERT_EQUAL(H.challenger_ai.confidence, confidences[i], "Profile confidence")
		TEST_ASSERT_EQUAL(length(H.bodyparts), 6, "Real human bodyparts")
		TEST_ASSERT(istype(H.wear_armor, /obj/item/clothing/suit/roguetown/armor/plate/full/everfrost), "Identical heavy armor")
		TEST_ASSERT(istype(H.get_active_held_item(), /obj/item/rogueweapon/sword/long/everfrost), "Real equipped longsword")
		TEST_ASSERT(!HAS_TRAIT(H, TRAIT_STUCKITEMS), "No cursed stuck equipment")
		TEST_ASSERT(!(H in SShumannpc.processing), "No double scheduling")

/datum/unit_test/ratworld_challenger/privacy/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = challenger()
	var/mob/living/carbon/human/T = opponent(H)
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	T.stamina = T.max_stamina
	T.zone_selected = BODY_ZONE_HEAD
	AI.observe()
	TEST_ASSERT_NULL(AI.observation.opponent_fatigue, "Regular cannot inspect exact opponent fatigue")
	TEST_ASSERT_NULL(AI.observation.opponent_intent, "Regular cannot read opponent intent")
	TEST_ASSERT_NULL(AI.observation.opponent_zone, "Regular cannot read target zone")
	TEST_ASSERT_NULL(AI.observation.opponent_recovery, "Regular cannot read recovery clock")
	TEST_ASSERT_EQUAL(AI.observation.armor_integrity.len, 0, "Regular cannot inspect integrity")
	AI.set_profile(/datum/frost_challenger_profile/cheater)
	AI.set_target(T)
	AI.observe()
	TEST_ASSERT_EQUAL(AI.profile.reaction_delay, 0, "Cheater has no artificial reaction delay")
	TEST_ASSERT_EQUAL(AI.observation.opponent_fatigue, 1, "Cheater reads exact fatigue")
	TEST_ASSERT_EQUAL(AI.observation.opponent_zone, BODY_ZONE_HEAD, "Cheater reads target zone")
	TEST_ASSERT_EQUAL(AI.observation.opponent_recovery, T.next_move, "Cheater reads recovery")
	AI.capabilities["special"] = FALSE
	TEST_ASSERT_EQUAL(AI.choose_action(), "kick", "Exhaustion creates a native kick opportunity")
	H.stamina = H.max_stamina
	AI.observe()
	TEST_ASSERT_EQUAL(AI.choose_action(), "recover", "Own exhaustion wins over offense")

/datum/unit_test/ratworld_challenger/confidence/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = challenger()
	opponent(H)
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	TEST_ASSERT(AI.combat_event("parry", 3, 1), "Confirmed event changes confidence")
	TEST_ASSERT_EQUAL(AI.confidence, 53, "Regular event gain")
	TEST_ASSERT(!AI.combat_event("parry", 3, 1), "Duplicate event ignored")
	TEST_ASSERT_EQUAL(AI.event_counts["parry"], 1, "One parry event")
	AI.combat_event("test lower clamp", -1000, 1)
	TEST_ASSERT_EQUAL(AI.confidence, 0, "Confidence lower bound")
	AI.combat_event("test upper clamp", 1000, 1)
	TEST_ASSERT_EQUAL(AI.confidence, 100, "Confidence upper bound")
	AI.confidence = 50
	AI.observe()
	H.stamina = H.max_stamina
	AI.observe()
	AI.observe()
	TEST_ASSERT_EQUAL(AI.event_counts["own exhaustion"], 1, "Exhaustion edge counted once")
	var/value = AI.confidence
	H.apply_damage(10, BRUTE, BODY_ZONE_CHEST, 0, TRUE)
	TEST_ASSERT(AI.confidence < value, "Real incoming damage lowers confidence")
	AI.set_profile(/datum/frost_challenger_profile/cheater)
	opponent(H)
	AI.combat_event("received damage", -10, 2)
	TEST_ASSERT_EQUAL(AI.confidence, 88, "Cheater resists confidence losses")
	var/mob/living/another = allocate(/mob/living/carbon/human/consistent)
	AI.set_target(another)
	TEST_ASSERT_EQUAL(AI.confidence, 88, "Retargeting within an encounter preserves confidence")

/datum/unit_test/ratworld_challenger/native_attack/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = challenger()
	var/mob/living/carbon/human/T = opponent(H)
	var/datum/frost_challenger_ai/AI = H.challenger_ai


	for(var/datum/intent/I as anything in H.possible_a_intents)
		if(!I.no_attack && !I.swingdelay)
			H.possible_a_intents = list(I)
			break
	AI.observe()
	H.next_move = 0
	var/before = T.getBruteLoss()
	AI.attack("offense")
	TEST_ASSERT(T.getBruteLoss() > before, "Native melee chain inflicts real bodypart damage")
	TEST_ASSERT_EQUAL(AI.event_counts["successful attack"], 1, "Confirmed native hit recorded")
	var/damage = T.getBruteLoss()
	AI.attack("offense")
	TEST_ASSERT_EQUAL(T.getBruteLoss(), damage, "Native recovery prevents immediate second hit")
	var/obj/item/rogueweapon/W = H.get_active_held_item()
	TEST_ASSERT(W.wielded, "Native two-handed wielding active")

/datum/unit_test/ratworld_challenger/lifecycle/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = challenger()
	var/mob/living/T = opponent(H)
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	AI.start_taunt(TRUE)
	AI.attack_generation = AI.generation
	AI.attack_target = T
	AI.swing_pending = TRUE
	AI.set_profile(/datum/frost_challenger_profile/noob)
	TEST_ASSERT_EQUAL(AI.taunt_step, 0, "Profile change cancels taunt")
	TEST_ASSERT(!H.cmode, "Combat reset clears stance and prevents idle combat energy drain")
	TEST_ASSERT_NULL(AI.foe, "Profile change drops target")
	TEST_ASSERT(AI.validate_swing(H) & COMPONENT_ITEM_NO_ATTACK, "Stale windup cannot hit")
	AI.swing_pending = FALSE
	AI.set_target(T)
	T.death()
	TEST_ASSERT_NULL(AI.foe, "Target death synchronously cancels actions")
	T = opponent(H)
	qdel(T)
	TEST_ASSERT_NULL(AI.foe, "Target deletion releases reference")
	AI.set_target(allocate(/mob/living/carbon/human/consistent))
	H.handle_ai()
	TEST_ASSERT(AI in SSfrostchallenger.processing, "Opt-in scheduler registers")
	H.death()
	TEST_ASSERT(!(AI in SSfrostchallenger.processing), "Death removes processing")
	TEST_ASSERT_NULL(AI.foe, "Death clears duel")
	qdel(H)
	TEST_ASSERT(QDELETED(AI), "Owner deletion deletes controller")

/datum/unit_test/ratworld_challenger/guard/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = challenger()
	var/mob/living/carbon/human/T = opponent(H)
	var/obj/item/rogueweapon/sword/W = allocate(/obj/item/rogueweapon/sword)
	T.put_in_active_hand(W)
	T.cmode = TRUE
	T.rog_intent_change(1)
	T.used_intent = T.a_intent
	T.face_atom(H)
	H.swap_rmb_intent(/datum/rmb_intent/riposte)
	TEST_ASSERT(H.try_guard(), "Native guard can be raised by an NPC")
	W.melee_attack_chain(T, H)
	TEST_ASSERT(!H.has_status_effect(/datum/status_effect/buff/clash), "Incoming native attack consumes guard")
	TEST_ASSERT_EQUAL(H.challenger_ai.event_counts["perfect defend"], 1, "One confirmed native perfect defense")
	TEST_ASSERT_NULL(H.challenger_ai.event_counts["parry"], "Guard does not also count as a parry")
	TEST_ASSERT_EQUAL(H.getBruteLoss(), 0, "Native guard prevented injury")

/datum/unit_test/ratworld_challenger/special_cancel/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = challenger()
	var/mob/living/T = opponent(H)
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	var/obj/item/rogueweapon/W = H.get_active_held_item()
	var/datum/special_intent/side_sweep/frost_challenger/S = W.special
	AI.observe()
	var/before = T.getBruteLoss()
	addtimer(CALLBACK(AI, TYPE_PROC_REF(/datum/frost_challenger_ai, reset_combat)), 1)
	AI.attack("special")
	sleep(10)
	TEST_ASSERT_EQUAL(T.getBruteLoss(), before, "Reset during a native special windup prevents damage")
	TEST_ASSERT_EQUAL(S.warnings.len, 0, "Reset immediately clears owned native warnings")
	TEST_ASSERT_NULL(S.cast_timer, "Reset cancels pending native-special timer")
	TEST_ASSERT_NULL(AI.active_special, "Reset releases active cast even if the weapon moved")
	TEST_ASSERT(S.cancelled, "Old cast remains cancelled")
	TEST_ASSERT_NULL(S.iparent, "Cancelled special releases weapon reference")
	TEST_ASSERT_NULL(S.howner, "Cancelled special releases actor reference")
	TEST_ASSERT_NULL(AI.foe, "Native cast cannot resurrect a cleared target")

/datum/unit_test/ratworld_challenger/taunt/Run()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = challenger()
	var/mob/living/T = opponent(H)
	var/datum/frost_challenger_ai/AI = H.challenger_ai
	T.forceMove(locate(H.x + 4, H.y, H.z))
	AI.observe()
	AI.confidence = 100
	AI.profile.decision_accuracy = 100
	TEST_ASSERT_EQUAL(AI.choose_action(), "taunt", "Confidence-driven taunt outranks approach at safe distance")
	TEST_ASSERT(AI.start_taunt(TRUE), "Native taunt routine starts")
	AI.advance_taunt()
	TEST_ASSERT_EQUAL(AI.taunt_step, 2, "Pointing step runs")
	AI.taunt_at = 0
	AI.advance_taunt()
	TEST_ASSERT_EQUAL(AI.taunt_step, 3, "Laugh step runs")
	AI.taunt_at = 0
	AI.advance_taunt()
	TEST_ASSERT_EQUAL(AI.taunt_step, 4, "Empty-hand punch taunt runs")
	AI.cancel_mockery()
	var/obj/item/restored_weapon = H.get_active_held_item()
	TEST_ASSERT(restored_weapon?.wielded, "Interrupted routine restores a combat-ready native grip")
	AI.start_taunt(TRUE)
	T.forceMove(get_step(get_turf(H), EAST))
	AI.advance_taunt()
	TEST_ASSERT_EQUAL(AI.taunt_step, 0, "Approaching foe interrupts taunt")
	AI.start_taunt(TRUE)
	var/before = H.getBruteLoss()
	H.apply_damage(10, BRUTE, BODY_ZONE_CHEST, 0, TRUE)
	TEST_ASSERT(H.getBruteLoss() > before, "Taunts grant no damage immunity")
	TEST_ASSERT_EQUAL(AI.taunt_step, 0, "Damage interrupts routine")

/datum/unit_test/ratworld_challenger/rendering/Run()
	var/list/equipment = list(/obj/item/clothing/head/roguetown/helmet/heavy/everfrost, /obj/item/clothing/head/roguetown/helmet/heavy/everfrost/froggemund, /obj/item/clothing/head/roguetown/helmet/bascinet/everfrost, /obj/item/clothing/head/roguetown/helmet/heavy/volfplate/everfrost, /obj/item/clothing/suit/roguetown/armor/plate/full/everfrost, /obj/item/clothing/suit/roguetown/armor/plate/everfrost, /obj/item/clothing/suit/roguetown/armor/chainmail/hauberk/everfrost, /obj/item/clothing/under/roguetown/tights/everfrost, /obj/item/clothing/under/roguetown/platelegs/everfrost, /obj/item/clothing/gloves/roguetown/plate/everfrost, /obj/item/clothing/gloves/roguetown/plate/everfrost/medium, /obj/item/clothing/shoes/roguetown/boots/armor/everfrost, /obj/item/clothing/neck/roguetown/bevor/everfrost, /obj/item/clothing/wrists/roguetown/bracers/everfrost, /obj/item/clothing/mask/rogue/facemask/everfrost, /obj/item/clothing/ring/everfrost, /obj/item/clothing/ring/everfrost/ward, /obj/item/clothing/ring/everfrost/avatar)
	for(var/path in equipment)
		var/obj/item/clothing/C = allocate(path)
		TEST_ASSERT(C.icon_state in icon_states(C.icon), "[C.type] inventory state exists")
		TEST_ASSERT(C.icon_state in icon_states(C.mob_overlay_icon), "[C.type] worn state exists")
		if(C.adjustable)
			TEST_ASSERT("[C.icon_state]_t" in icon_states(C.icon), "Adjusted inventory state exists")
			TEST_ASSERT("[C.icon_state]_t" in icon_states(C.mob_overlay_icon), "Adjusted worn state exists")
			var/datum/component/adjustable_clothing/A = C.GetComponent(/datum/component/adjustable_clothing)
			TEST_ASSERT_NOTNULL(A, "Native visor component installed")
			A.toggle_open(C)
			TEST_ASSERT_EQUAL(C.icon_state, "[initial(C.icon_state)]_t", "Native visor selects adjusted art")
			A.toggle_closed(C)
			TEST_ASSERT_EQUAL(C.icon_state, initial(C.icon_state), "Native visor restores original art")
	for(var/path in list(/obj/item/rogueweapon/sword/long/everfrost, /obj/item/rogueweapon/sword/everfrost, /obj/item/rogueweapon/greatsword/everfrost, /obj/item/rogueweapon/sword/rapier/everfrost, /obj/item/rogueweapon/sword/long/kriegmesser/everfrost, /obj/item/rogueweapon/huntingknife/idagger/everfrost, /obj/item/rogueweapon/spear/billhook/everfrost, /obj/item/rogueweapon/shield/iron/everfrost))
		var/obj/item/rogueweapon/W = allocate(path)
		TEST_ASSERT(W.icon_state in icon_states(W.icon), "[W.type] inventory state exists")
		TEST_ASSERT_NOTNULL(W.getonmobprop("gen"), "Dynamic hand rendering supported")
		TEST_ASSERT_NOTNULL(W.getonmobprop("onbelt"), "Dynamic belt rendering supported")
		TEST_ASSERT_NOTNULL(W.getonmobprop("onback"), "Dynamic back rendering supported")
		if(W.gripsprite)
			TEST_ASSERT("[W.icon_state]1" in icon_states(W.icon), "Two-handed sprite exists")
		if(length(W.alt_grips))
			for(var/index in 1 to length(W.alt_grips))
				TEST_ASSERT(W.set_altgrip_state(index), "Native alternate grip applies")
				TEST_ASSERT_NOTNULL(W.getonmobprop("altgrip"), "Alternate grip has native geometry")
				TEST_ASSERT_NOTNULL(W.getmoboverlay("altgrip", W.getonmobprop("altgrip")), "Alternate grip image generates")
			W.clear_altgrip_state()
		TEST_ASSERT_NULL(W.sheathe_icon, "No unrelated legacy scabbard artwork")
		TEST_ASSERT_NOTNULL(W.getmoboverlay("gen", W.getonmobprop("gen")), "Native dynamic hand image generates")
		if(istype(W, /obj/item/rogueweapon/shield/iron/everfrost))
			TEST_ASSERT(check_state_in_icon("[W.icon_state]_behind", W.icon), "Shield rear sprite exists")
			TEST_ASSERT_NOTNULL(W.getmoboverlay("gen", W.getonmobprop("gen"), behind = TRUE), "Shield rear overlay generates")
