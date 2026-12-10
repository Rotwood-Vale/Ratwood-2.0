/datum/frost_challenger_ai
	var/obj/effect/proc_holder/spell/invoked/lesser_heal/frost_challenger/heal_spell
	var/datum/action/cooldown/spell/mending/frost_challenger/repair_spell
	var/active_sustain
	var/sustain_serial = 0
	var/cast_state = "idle"
	var/sustain_reason = "none"
	var/obj/item/repair_target
	var/next_heal = 0
	var/next_repair = 0
	var/next_potion = 0
	var/last_incoming_pressure = 0
	var/last_approach = 0
	var/observed_knockdown_until = 0
	var/last_sustain_scan = 0
	var/datum/weakref/sustain_weapon
	var/obj/item/reagent_containers/glass/bottle/alchemical/healthpot/frost_challenger/drinking
	var/list/potion_supply = list()
	var/heals_completed = 0
	var/repairs_completed = 0
	var/gulps_completed = 0
	var/list/drink_coverings = list()
	var/next_gulp = 0
	var/potion_started = 0
	var/last_gulp_volume = -1
	var/failed_gulps = 0
	var/obj/effect/spell_rune/heal_flash
	var/heal_flash_timer

/datum/frost_challenger_ai/proc/init_sustain()
	var/obj/item/rogueweapon/W = owner.get_active_held_item()
	if(istype(W))
		equipped_weapon = WEAKREF(W)
	heal_spell = new(owner)
	owner.mob_spell_list |= heal_spell
	heal_spell.action.Grant(owner)
	repair_spell = new
	repair_spell.Grant(owner)

	if(!owner.devotion)
		new /datum/devotion(owner, owner.patron)
	owner.devotion.suppress_grants = TRUE
	owner.devotion.devotion = owner.devotion.max_devotion
	if(owner.beltr)
		for(var/obj/item/reagent_containers/glass/bottle/alchemical/healthpot/frost_challenger/P in owner.beltr.contents)
			potion_supply += WEAKREF(P)

/datum/frost_challenger_ai/proc/destroy_sustain()
	clear_heal_flash()
	QDEL_NULL(heal_spell)
	QDEL_NULL(repair_spell)
	equipped_weapon = null
	potion_supply.Cut()

/datum/frost_challenger_ai/proc/health_ratio()
	return clamp(1 - damage_total(owner) / max(1, owner.maxHealth), 0, 1)

/datum/frost_challenger_ai/proc/actively_healing()
	return owner.has_status_effect(/datum/status_effect/buff/healing) || owner.reagents?.has_reagent(/datum/reagent/medicine/healthpot) || owner.reagents?.has_reagent(/datum/reagent/medicine/stronghealth)

/datum/frost_challenger_ai/proc/needs_potion()
	var/ratio = health_ratio()
	return ratio <= profile.potion_health_threshold || ratio <= profile.potion_health_threshold + 0.15 && (owner.get_blood_volume() < BLOOD_VOLUME_NORMAL * 0.65 || critical_wounds(owner) > 0)

/datum/frost_challenger_ai/proc/heal_available()

	return heal_spell.can_cast(owner, FALSE) && owner.devotion?.check_devotion(heal_spell)

/datum/frost_challenger_ai/proc/cast_window(duration = 2 SECONDS)
	if(!group_safe(duration))
		return FALSE
	if(!foe || owner.IsDeadOrIncap() || owner.IsOffBalanced() || owner.is_swinging() || active_special || kick_pending)
		return FALSE
	if(foe.is_swinging() && get_dist(owner, foe) <= observation.opponent_reach + 1)
		return FALSE
	if(profile.privileged_information ? foe.AmountKnockdown() >= duration + 5 : !(foe.mobility_flags & MOBILITY_STAND) && observed_knockdown_until >= world.time + duration + 5)
		return TRUE
	return get_dist(owner, foe) > observation.opponent_reach + 1 && world.time - last_incoming_pressure >= 1 SECONDS && world.time - last_approach >= 1 SECONDS

/datum/frost_challenger_ai/proc/remaining_potions()
	var/count = 0
	for(var/datum/weakref/ref as anything in potion_supply)
		var/obj/item/reagent_containers/glass/bottle/alchemical/healthpot/frost_challenger/P = ref.resolve()
		if(P && (P.loc == owner || P.loc == owner.beltr) && P.reagents?.has_reagent(/datum/reagent/medicine/healthpot))
			count++
	return count

/datum/frost_challenger_ai/proc/select_repair_target()
	var/obj/item/best
	var/best_score = -INFINITY
	for(var/obj/item/I as anything in owner.get_equipped_items(TRUE) + owner.held_items)
		if(!I || !I.max_integrity || (!I.anvilrepair && !I.sewrepair) || I.obj_integrity >= I.max_integrity * profile.repair_integrity_threshold || !repair_spell.is_valid_target(I))
			continue
		var/importance = istype(I, /obj/item/rogueweapon) ? 5 : I == owner.wear_armor ? 4 : I == owner.head ? 3 : 1
		var/score = (1 - I.obj_integrity / I.max_integrity) * 100 + importance
		if(score > best_score)
			best_score = score
			best = I
	return best

/datum/frost_challenger_ai/proc/repair_window()
	return cast_window(4 SECONDS) && world.time - last_incoming_pressure >= profile.repair_inactivity && world.time - last_approach >= profile.repair_inactivity && (!memory || world.time - memory.last_attack >= profile.repair_inactivity)

/datum/frost_challenger_ai/proc/sustain_scores()
	if(active_sustain || active_special || kick_pending || owner.is_swinging())
		return
	var/ratio = health_ratio()
	var/needs_medicine = !actively_healing() && ratio < profile.heal_health_threshold
	var/can_potion = capabilities["potions"] && needs_potion() && world.time >= next_potion && remaining_potions()
	var/can_heal = needs_medicine && capabilities["healing"] && world.time >= next_heal && heal_available()
	if(needs_medicine && (can_potion || can_heal))
		if(!owner.IsDeadOrIncap())
			scores["heal"] = can_heal ? 155 : 0
			scores["potion"] = can_potion ? 165 : 0
			sustain_reason = "injured; safe native sustain window"
		else
			scores["disengage"] = capabilities["movement"] ? 152 : 0
			sustain_reason = "creating distance before medicine"
	if(capabilities["repair"] && world.time >= next_repair && repair_window() && repair_spell.IsAvailable(FALSE))
		if(world.time >= last_sustain_scan)
			repair_target = select_repair_target()
			last_sustain_scan = world.time + 1 SECONDS
		if(repair_target)
			scores["repair"] = 145
			sustain_reason = "opponent inactive; damaged equipped item"
	var/obj/item/rogueweapon/W = owner.get_active_held_item()
	if(!istype(W))
		scores["special"] = 0
		scores["offense"] = 0
		scores["punish"] = 0
		scores["unarmed"] = owner.Adjacent(foe) && !observation.guarding ? 60 : 0
		if(recovery_available())
			if(cast_window() || !foe.is_swinging() && owner.Adjacent(equipped_weapon.resolve()))
				scores["recover weapon"] = 175
			else
				scores["disengage"] = capabilities["movement"] ? 130 : 0
	else if(!weapon_special_ready(W))
		scores["special"] = 0

/datum/frost_challenger_ai/proc/sustain_valid(epoch, serial)
	return !QDELETED(src) && !QDELETED(owner) && generation == epoch && sustain_serial == serial && !paused && owner.stat == CONSCIOUS && !owner.IsDeadOrIncap() && foe && foe.stat != DEAD

/datum/frost_challenger_ai/proc/cancel_sustain(reason)
	if(active_sustain == "potion" && (reason == "incoming swing" || reason == "damage" || reason == "knocked down" || reason == "defending"))
		return
	if(!active_sustain)
		return
	sustain_serial++
	cast_state = "interrupted: [reason]"
	owner.doing = FALSE
	drinking?.cancel_drink()
	if(active_sustain == "potion")
		finish_drinking()
	if(heal_spell?.mob_charge_effect)
		owner.vis_contents -= heal_spell.mob_charge_effect
	if(repair_spell?.mob_charge_effect)
		owner.vis_contents -= repair_spell.mob_charge_effect

/datum/frost_challenger_ai/proc/return_bottle(obj/item/reagent_containers/glass/bottle/P)
	if(!P || P.loc != owner || !(P in owner.held_items))
		return
	if(P.reagents?.total_volume && owner.beltr)
		if(SEND_SIGNAL(owner.beltr, COMSIG_TRY_STORAGE_INSERT, P, owner, TRUE, FALSE))
			return
	owner.dropItemToGround(P)

/datum/frost_challenger_ai/proc/open_drinking_coverings()
	for(var/obj/item/clothing/C as anything in list(owner.head, owner.wear_mask))
		if(!C || !(C.flags_cover & (HEADCOVERSMOUTH|MASKCOVERSMOUTH)))
			continue
		var/datum/component/adjustable_clothing/adjuster = C.GetComponent(/datum/component/adjustable_clothing)
		if(adjuster && !adjuster.toggled_open)
			adjuster.on_attack_right(owner)
			if(adjuster.toggled_open)
				drink_coverings += C

/datum/frost_challenger_ai/proc/restore_drinking_coverings()
	for(var/obj/item/clothing/C as anything in drink_coverings)
		if(!QDELETED(C) && C.loc == owner)
			var/datum/component/adjustable_clothing/adjuster = C.GetComponent(/datum/component/adjustable_clothing)
			if(adjuster?.toggled_open)
				adjuster.on_attack_right(owner)
	drink_coverings.Cut()

/datum/frost_challenger_ai/proc/sustain(kind)
	if(active_sustain || active_special || kick_pending || (kind == "repair" && !cast_window(4 SECONDS)) || owner.IsDeadOrIncap() || world.time < owner.next_move || owner.has_status_effect(/datum/status_effect/debuff/clickcd))
		return FALSE
	if(kind == "heal" && (!capabilities["healing"] || world.time < next_heal || health_ratio() >= profile.heal_health_threshold || actively_healing() || !heal_available()))
		return FALSE
	if(kind == "repair" && (!capabilities["repair"] || world.time < next_repair || !repair_window() || !repair_spell.IsAvailable(FALSE)))
		return FALSE
	if(kind == "potion" && (!capabilities["potions"] || world.time < next_potion || !needs_potion() || actively_healing() || !remaining_potions()))
		return FALSE
	cancel_mockery()
	cancel_reaction()
	var/epoch = generation
	var/serial = ++sustain_serial
	var/previous = resource_action
	var/mob/living/carbon/human/H = owner
	active_sustain = kind
	cast_state = "casting [kind]"
	current_action = kind
	pending_action = null
	resource_action = kind
	var/obj/item/rogueweapon/W = owner.get_active_held_item()
	if(istype(W))
		sustain_weapon = WEAKREF(W)
	var/success = FALSE
	if(kind == "heal")
		if(sustain_valid(epoch, serial) && heal_spell.cast_check(FALSE, owner))
			success = heal_spell.perform(list(owner), user = owner)
			if(success)
				heals_completed++
				next_heal = world.time + profile.heal_reuse
	else if(kind == "repair")
		repair_target = select_repair_target()
		if(repair_target && repair_target.loc == owner)


			success = repair_spell.PreActivate(repair_target)
		if(!QDELETED(src) && sustain_valid(epoch, serial) && success)
			repairs_completed++
			next_repair = world.time + profile.repair_reuse
			combat_event("repair", 3, serial)
			owner.linepoint(foe)
			owner.challenger_taunt_event("repair", serial, "voluntary")
	else if(kind == "potion")
		var/started = drink_potion(epoch, serial)
		if(!started)
			finish_drinking()
		return started
	if(QDELETED(src) || QDELETED(H))
		return FALSE
	if(heal_spell?.mob_charge_effect)
		owner.vis_contents -= heal_spell.mob_charge_effect
	drinking?.cancel_drink()
	return_bottle(drinking)
	drinking = null
	restore_drinking_coverings()
	active_sustain = null
	if(sustain_valid(epoch, serial))
		cast_state = success ? "completed [kind]" : "failed [kind]"
	resource_action = previous
	var/obj/item/rogueweapon/held = sustain_weapon?.resolve()
	sustain_weapon = null
	ready_weapon(held)
	next_observation = 0
	return success

/datum/frost_challenger_ai/proc/drink_potion(epoch, serial)
	for(var/datum/weakref/ref as anything in potion_supply)
		var/obj/item/reagent_containers/glass/bottle/alchemical/healthpot/frost_challenger/P = ref.resolve()
		if(P && (P.loc == owner || P.loc == owner.beltr) && P.reagents?.has_reagent(/datum/reagent/medicine/healthpot))
			drinking = P
			break
	if(!drinking)
		return FALSE
	var/obj/item/rogueweapon/W = sustain_weapon?.resolve()
	if(W?.wielded || W?.altgripped)
		W.ungrip(owner)
	if(owner.get_active_held_item())
		owner.swap_hand()
	if(owner.get_active_held_item())
		return FALSE
	drinking.attack_hand(owner)
	if(!sustain_valid(epoch, serial) || drinking.loc != owner || owner.get_active_held_item() != drinking)
		return FALSE
	if(drinking.closed)
		drinking.attack_self(owner)
	open_drinking_coverings()
	owner.rog_intent_change(1)
	owner.used_intent = owner.a_intent
	if(owner.used_intent?.type != INTENT_POUR || !drinking.canconsume(owner, owner))
		return FALSE
	next_gulp = world.time
	potion_started = world.time
	last_gulp_volume = -1
	failed_gulps = 0
	return advance_drinking()

/datum/frost_challenger_ai/proc/finish_drinking()
	drinking?.cancel_drink()
	return_bottle(drinking)
	drinking = null
	restore_drinking_coverings()
	active_sustain = null
	ready_weapon(sustain_weapon?.resolve())
	sustain_weapon = null
	resource_action = "native"
	next_potion = world.time + 10 SECONDS
	return TRUE

/datum/frost_challenger_ai/proc/advance_drinking()
	if(!drinking || drinking.loc != owner || owner.get_active_held_item() != drinking || !foe)
		return finish_drinking()
	if(world.time < next_gulp)
		duel_step("reposition")
		return TRUE
	if(!drinking.drink_timer && world.time - potion_started >= 6 SECONDS)
		return finish_drinking()
	if(last_gulp_volume >= 0 && !drinking.drink_timer && drinking.reagents.total_volume >= last_gulp_volume)
		failed_gulps++
		if(failed_gulps >= 2)
			action_result("potion", FALSE)
			return finish_drinking()
	if(!drinking.reagents.total_volume || health_ratio() > 0.7 || owner.reagents?.has_reagent(/datum/reagent/medicine/healthpot, 20))
		return finish_drinking()
	if(owner.IsDeadOrIncap() || world.time < owner.next_move || owner.has_status_effect(/datum/status_effect/debuff/clickcd))
		return TRUE
	drinking.drink_generation = generation
	drinking.drink_serial = sustain_serial
	last_gulp_volume = drinking.reagents.total_volume
	owner.used_intent = owner.a_intent
	drinking.attack(owner, owner)
	owner.changeNext_move(CLICK_CD_MELEE)
	next_gulp = world.time + max(5, CLICK_CD_MELEE)
	return TRUE

/obj/item/storage/belt/rogue/pouch/frost_challenger/PopulateContents()
	new /obj/item/reagent_containers/glass/bottle/alchemical/healthpot/frost_challenger(src)
	new /obj/item/reagent_containers/glass/bottle/alchemical/healthpot/frost_challenger(src)

/obj/item/reagent_containers/glass/bottle/alchemical/healthpot/frost_challenger
	var/drink_timer
	var/drink_generation = -1
	var/drink_serial = -1

/obj/item/reagent_containers/glass/bottle/alchemical/healthpot/frost_challenger/proc/cancel_drink()
	if(drink_timer)
		deltimer(drink_timer)
		drink_timer = null

/obj/item/reagent_containers/glass/bottle/alchemical/healthpot/frost_challenger/Destroy()
	cancel_drink()
	return ..()

/obj/item/reagent_containers/glass/bottle/alchemical/healthpot/frost_challenger/queue_drink(mob/M, mob/user, sneaking)
	if(!istype(user, /mob/living/carbon/human/species/human/northern/frost_challenger) || M != user)
		return ..()
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = user
	if(H.challenger_ai?.active_sustain != "potion")
		return ..()
	cancel_drink()
	drink_timer = addtimer(CALLBACK(src, PROC_REF(swallow), user, sneaking ? 1 : amount_per_gulp, spiked, drink_generation, drink_serial), 5, TIMER_STOPPABLE)

/obj/item/reagent_containers/glass/bottle/alchemical/healthpot/frost_challenger/proc/swallow(mob/living/carbon/human/species/human/northern/frost_challenger/H, amount, was_spiked, epoch, serial)
	drink_timer = null
	if(!H?.challenger_ai || H.challenger_ai.generation != epoch || H.challenger_ai.sustain_serial != serial || loc != H || H.get_active_held_item() != src || H.challenger_ai.drinking != src)
		return

	reagents.trans_to(H, amount, TRUE, TRUE, FALSE, H, FALSE, INGEST, TRUE, was_spiked ? TRUE : FALSE)
	H.challenger_ai.gulps_completed++

/obj/effect/proc_holder/spell/invoked/lesser_heal/frost_challenger
	player_lock = FALSE

/obj/effect/proc_holder/spell/invoked/lesser_heal/frost_challenger/playMagSound()

	if(action?.owner)
		playsound(get_turf(action.owner), sound, 100, FALSE)

/datum/action/cooldown/spell/mending/frost_challenger
	retrigger_after_cooldown = FALSE

/datum/action/cooldown/spell/mending/frost_challenger/cast(atom/cast_on)
	show_cast_effect(owner)
	playsound(owner, 'sound/magic/charge_ready.ogg', 50, FALSE)
	. = ..()
	if(!QDELETED(owner))
		clear_cast_effect(owner)

/obj/effect/proc_holder/spell/invoked/lesser_heal/frost_challenger/perform(list/targets, recharge = TRUE, mob/user = usr)

	var/obj/effect/spell_rune/R = new
	R.icon = action_icon
	R.icon_state = overlay_state
	user.vis_contents += R
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = user
	H.challenger_ai.clear_heal_flash()
	H.challenger_ai.heal_flash = R
	H.challenger_ai.heal_flash_timer = addtimer(CALLBACK(H.challenger_ai, TYPE_PROC_REF(/datum/frost_challenger_ai, clear_heal_flash)), 5, TIMER_STOPPABLE)
	return ..()

/datum/frost_challenger_ai/proc/clear_heal_flash()
	if(heal_flash_timer)
		deltimer(heal_flash_timer)
		heal_flash_timer = null
	if(heal_flash && owner)
		owner.vis_contents -= heal_flash
	QDEL_NULL(heal_flash)
