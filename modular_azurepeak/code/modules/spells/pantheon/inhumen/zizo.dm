// T1: (fires a bone splinter at a target for brute and bleeding if you're not holding bones in your other hand, fires a significantly stronger bone lance if you are)

/obj/effect/proc_holder/spell/invoked/projectile/profane
	name = "Profane"
	desc = "Fire forth a splinter of unholy bone, tearing flesh and causing bleeding. If you hold pieces of bone in your other hand (or are wearing a zcross around your neck), you will coax a much stronger lance of bone into being, which is capable of severing limbs. 50% stronger versus simple-minded creechers."
	clothes_req = FALSE
	overlay_icon = 'icons/mob/actions/zizomiracles.dmi'
	action_icon = 'icons/mob/actions/zizomiracles.dmi'
	overlay_state = "profane"
	range = 8
	associated_skill = /datum/skill/magic/arcane
	projectile_type = /obj/projectile/magic/profane
	chargedloop = /datum/looping_sound/invokeholy
	invocations = list("Oblino!")
	invocation_type = "whisper"
	releasedrain = 30
	chargedrain = 0
	chargetime = 1
	no_early_release = TRUE
	movement_interrupt = FALSE
	recharge_time = 4 SECONDS
	hide_charge_effect = TRUE // Left handed magick babe

/obj/effect/proc_holder/spell/invoked/projectile/profane/miracle
	miracle = TRUE
	devotion_cost = 15
	associated_skill = /datum/skill/magic/holy

/obj/effect/proc_holder/spell/invoked/projectile/profane/fire_projectile(mob/living/user, atom/target)
	current_amount--

	var/obj/item/held_item = user.get_active_held_item()
	var/big_cast = FALSE
	if (ishuman(user)) // if we're wearing a zcross, always big-cast
		var/mob/living/carbon/human/human_user = user
		if (istype(human_user.wear_neck, /obj/item/clothing/neck/roguetown/psicross/inhumen)) 
			projectile_type = /obj/projectile/magic/profane/major
			big_cast = TRUE
	
	if (!big_cast && istype(held_item, /obj/item/natural/bundle/bone))
		var/obj/item/natural/bundle/bone/bonez = held_item
		if (bonez.use(1))
			projectile_type = /obj/projectile/magic/profane/major
			big_cast = TRUE
	else if (!big_cast && istype(held_item, /obj/item/natural/bone))
		qdel(held_item)
		projectile_type = /obj/projectile/magic/profane/major
		big_cast = TRUE
	else if (!big_cast && istype(held_item, /obj/item/natural/bundle/bone))
		var/obj/item/natural/bundle/bone/boney_bundle = held_item
		if (boney_bundle.use(1))
			projectile_type = /obj/projectile/magic/profane/major
			big_cast = TRUE

	var/obj/projectile/P = new projectile_type(user.loc)
	P.firer = user
	P.preparePixelProjectile(target, user)
	P.fire()

	if (big_cast)
		user.visible_message(span_danger("[user] conjures and hurls a vicious lance of bone towards [target]!"), span_notice("I hurl forth a vicious lance of profaned bone at [target]!"))
	else
		user.visible_message(span_danger("[user] directs forth a splinter of bone towards [target]!"), span_notice("I fling forth a shard of profaned bone at [target]!"))

	projectile_type = initial(projectile_type)

/obj/projectile/magic/profane
	name = "profaned bone splinter"
	icon_state = "chronobolt"
	damage = 20
	damage_type = BRUTE
	nodamage = FALSE
	var/embed_prob = 10
	woundclass = BCLASS_PIERCE
	npc_simple_damage_mult = 1.5

/obj/projectile/magic/profane/major
	name = "profaned bone lance"
	damage = 55
	embed_prob = 30
	woundclass = BCLASS_CUT
	npc_simple_damage_mult = 2

/obj/projectile/magic/profane/on_hit(atom/target, blocked)
	. = ..()
	if (iscarbon(target) && prob(embed_prob))
		if (HAS_TRAIT(target, TRAIT_SIMPLE_WOUNDS))
			var/mob/living/simple_animal/simple_target = target
			simple_target.simple_bleeding += 10
			simple_target.visible_message(span_danger("[src] tears into [target]!"), span_userdanger("[src] tears into you, causing violent bleeding!"))
			return
		var/mob/living/carbon/carbon_target = target
		var/obj/item/bodypart/victim_limb = pick(carbon_target.bodyparts)
		var/obj/item/bone/splinter/our_splinter = new
		victim_limb.add_embedded_object(our_splinter, FALSE, TRUE)
		return

/obj/item/bone/splinter
	name = "bone splinter"
	embedding = list(
		"embed_chance" = 100,
		"embedded_pain_chance" = 25,
		"embedded_fall_chance" = 5,
		"embedded_bloodloss" = 5,
	)

/obj/item/bone/splinter/dropped(mob/user, silent)
	. = ..()
	to_chat(user, span_danger("[src] crumbles into dust..."))
	qdel(src)

// T2: just use lesser animate undead for now

/obj/effect/proc_holder/spell/invoked/raise_undead_formation/miracle
	miracle = TRUE
	devotion_cost = 75
	cabal_affine = TRUE
	to_spawn = 2

// T3: tames bio_type = undead mobs

/obj/effect/proc_holder/spell/invoked/tame_undead/miracle
	miracle = TRUE
	devotion_cost = 75

// T3 Lacrima (plunge your hand into someone's ribs to rip out their impure lux for your diabolical uses)
/datum/intent/lacrima
	chargetime = 0
	noaa = TRUE
	dodgeable_intent = FALSE
	parriable_intent = FALSE
	misscost = 0
	no_attack = TRUE
	releasedrain = 0
	blade_class = BCLASS_PUNCH

/datum/intent/lacrima/luxrip_merciful
	name = "lux acquisition"
	desc = "Channel Lacrima against a mind-inhabited victim who is alyve, floored, and whose lux is intact. You will coax out their lux and work it into a dark crystal in a softer-handed manner, rewarding those who yield to your will. It will leave their body and mind weakened for half a dae. Unpleasant, but quite manageable."
	icon_state = "intake"

/datum/intent/lacrima/luxrip_brutal
	name = "lux rip"
	desc = "Channel Lacrima against a mind-inhabited victim who is alyve, floored, and whose lux is intact. Seize the target's lux to work it into a dark crystal and utterly cripple them for a full dae. A punishment for those who dare resist your ambition."
	icon_state = "intear"

/datum/intent/lacrima/convert_lux
	name = "lux conversion"
	desc = "Convert condensed <b>pure</b> lux back into <b>impure</b> lux, in order to deprive it from those who need it or to fuel your wicked necromantic relics."
	icon_state = "inforge"

/obj/effect/proc_holder/spell/targeted/touch/lacrima
	name = "Lacrima"
	desc = "Wreath your hand in inhumen energies to manipulate lux with your will alone. Wrench lux from victim's chests and turn it into a dark crystal, or taint the <i>purification</i> of globules of lux."
	overlay_icon = 'icons/mob/actions/zizomiracles.dmi'
	action_icon = 'icons/mob/actions/zizomiracles.dmi'
	overlay_state = "lacrima"
	clothes_req = FALSE
	drawmessage = "I pray to ZIZO for but a sliver of Her power, wreathing my hand in inhumen energies!"
	dropmessage = "I allow the energies upon my hand to dissipate."
	chargedrain = 0
	chargetime = 0
	releasedrain = 5
	miracle = TRUE
	devotion_cost = 0
	chargedloop = /datum/looping_sound/invokegen
	associated_skill = /datum/skill/magic/holy
	hand_path = /obj/item/melee/touch_attack/lacrima

/obj/effect/proc_holder/spell/targeted/touch/lacrima/free
	miracle = FALSE

/obj/item/melee/touch_attack/lacrima
	name = "\improper lux ripper"
	desc = "ZIZO's will is to pervert the lux of the lyving. With but a mere shred of HER power, you will do exactly that."
	catchphrase = null
	possible_item_intents = list(/datum/intent/lacrima/luxrip_merciful, /datum/intent/lacrima/luxrip_brutal, /datum/intent/lacrima/convert_lux)
	icon = 'icons/mob/roguehudgrabs.dmi'
	icon_state = "pulling"
	icon_state = "grabbing_greyscale"
	color = "#ff0000"
	associated_skill = /datum/skill/magic/holy

/obj/item/melee/touch_attack/lacrima/attack_self()
	qdel(src)

/obj/item/melee/touch_attack/lacrima/afterattack(mob/living/carbon/human/target, mob/living/carbon/human/user, proximity)
	switch(user.used_intent.type)
		if(/datum/intent/lacrima/luxrip_merciful)
			lux_rip(target, user, FALSE)
		if(/datum/intent/lacrima/luxrip_brutal)
			lux_rip(target, user, TRUE)
		if(/datum/intent/lacrima/convert_lux)
			if(istype(target, /obj/item/reagent_containers/lux))
				perverse_lux(target, user)
			else
				to_chat(user, span_info("That's not pure lux."))

/obj/item/melee/touch_attack/lacrima/proc/lux_rip(mob/living/carbon/human/target, mob/living/carbon/human/user, harmful)
	var/break_time = 100
	var/tear_time = 50

	if(!iscarbon(target))
		return
	if(target == user)
		to_chat(user, span_alert("I shouldn't rip out my own lux! I need that."))
		return
	if(!target.mind)
		to_chat(user, span_info("This one's lux is weak and insufficient. I need a victim with higher conscious!"))
		return
	if(target.stat == DEAD || !isliving(target))
		to_chat(user, span_info("Only lyving creachers may have their lux torn."))
		return
	if(!target.Adjacent(user))
		to_chat(user, span_info("I need to be next to [target] to rip out their lux."))
		return
	if((target.mobility_flags & MOBILITY_STAND))
		to_chat(user, span_info("My target must be lying down to have their lux torn."))
		return
	if(zizo_target_error(user, target))
		return
	if(target.has_status_effect(/datum/status_effect/debuff/devitalised) || (target.has_status_effect(/datum/status_effect/debuff/devitalised/lux_ripped) || target.mob_biotypes & MOB_UNDEAD)) //can't farm your skeletons
		to_chat(user, span_notice("This one's lux is already disturbed!"))
		return
	if(HAS_TRAIT(target, TRAIT_LUX_FREAK))
		to_chat(user, span_notice("Their shifting lux slips my grip!"))
		return
	else
		to_chat(user, span_alert("I begin reaching my hand towards [target], preparing to tear their lux from their body..."))
		user.visible_message(span_alert("[user] reaches towards [target]'s chest, inhumen flames wreathing [user.p_their()] hand..."))
	var/obj/item/bodypart/chest = target.get_bodypart(BODY_ZONE_CHEST)
	if(!chest.has_wound(/datum/wound/fracture/chest))
		if(!do_after(user, break_time, target = target))
			return
		if(chest)
			if(!HAS_TRAIT(target, TRAIT_NOPAIN))
				target.emote("painscream")
			target.apply_damage(50, BRUTE, BODY_ZONE_CHEST)
			user.visible_message(span_alert("[user] plunges their fist into [target]'s ribcage, phasing through it spectacularly!"))
	if(!do_after(user, tear_time, target = target))
		return
	if(!HAS_TRAIT(target, TRAIT_NOPAIN))
		target.emote("painscream")
		if(!harmful)
			target.add_stress(/datum/stressevent/myluxman)
		if(harmful)
			target.add_stress(/datum/stressevent/myfuckingluxman)
	playsound(src, 'sound/items/blackmirror_needle.ogg', 60, FALSE, 3)
	user.visible_message(span_alert("[user] tears a glob of lux from [target]'s chest!"))
	new /obj/item/necro_relics/necro_crystal(target.loc)
	zizo_award(user, 5)
	ADD_TRAIT(target, TRAIT_LUX_RIPPED, TRAIT_GENERIC)
	SEND_SIGNAL(user, COMSIG_LUX_EXTRACTED, target)
	record_featured_stat(FEATURED_STATS_CRIMINALS, user)
	record_round_statistic(STATS_LUX_HARVESTED)
	if(!harmful)
		target.apply_status_effect(/datum/status_effect/debuff/devitalised)
	if(harmful)
		target.apply_status_effect(/datum/status_effect/debuff/devitalised/lux_ripped) // -5 omnistat. prevents harvesting lux again for much longer than regular devitalised
	qdel(src)

/datum/stressevent/myluxman
	desc = span_boldred("The essence of my lyfe has been taken from me.")
	stressadd = 7 // slightly worse than unsated vice
	timer = 5 MINUTES

/datum/stressevent/myfuckingluxman
	desc = span_boldred("THE ESSENCE OF MY LYFE HAS BEEN DEFILED!!")
	stressadd = 30
	timer = 15 MINUTES

/obj/item/melee/touch_attack/lacrima/proc/perverse_lux(atom/target, mob/living/carbon/human/user)
	var/perverse_time = 20

	if(!target.Adjacent(user))
		to_chat(user, span_info("I need to get closer."))
		return
	to_chat(user, span_alert("I begin molding the [target] in my hands, perversing it with inhumen energies..."))
	if(!do_after(user, perverse_time, target = target))
		return
	else
		qdel(target)
		qdel(src)
		user.put_in_hands(new /obj/item/reagent_containers/lux_impure, forced = TRUE)

/obj/effect/proc_holder/spell/self/zizo_snuff
	name = "Snuff Lights"
	desc = "Extinguish all lights in range, with your Miracles skill increasing range."
	overlay_icon = 'icons/mob/actions/zizomiracles.dmi'
	action_icon = 'icons/mob/actions/zizomiracles.dmi'
	overlay_state = "snuff_lights"
	releasedrain = 10
	chargedrain = 0
	chargetime = 0
	chargedloop = /datum/looping_sound/invokeholy
	invocations = list("Embrace the darkness!")
	invocation_type = "shout"
	sound = 'sound/magic/zizo_snuff.ogg'
	associated_skill = /datum/skill/magic/holy
	antimagic_allowed = FALSE
	recharge_time = 20 SECONDS
	miracle = TRUE
	devotion_cost = 30
	range = 2

/obj/effect/proc_holder/spell/self/zizo_snuff/cast(list/targets, mob/user = usr)
	. = ..()
	if(!ishuman(user))
		revert_cast()
		return FALSE
	var/checkrange = (range + user.get_skill_level(/datum/skill/magic/holy)) //+1 range per holy skill up to a potential of 8.
	for(var/obj/O in range(checkrange, user))
		O.extinguish()
	for(var/mob/M in range(checkrange, user))
		for(var/obj/O in M.contents)
			O.extinguish()
	return TRUE

// Ancient Champion-exclusive: A non-miracle variant of Snuff Lights with a fixed range of 7 and much longer CD.
/obj/effect/proc_holder/spell/self/zizo_snuff/champion
	invocations = list("Mat shal ukhadowuk!")
	associated_skill = /datum/skill/magic/arcane
	recharge_time = 60 SECONDS
	miracle = FALSE
	devotion cost = 0
	range = 7

// Ancient Champion-exclusive: An evil variant of Repulse. Longer charge time and CD, but greater maxthrow, push range and the affected people lose 50 stamina. The undead are immune.
/obj/effect/proc_holder/spell/invoked/churnliving //Repulse variant.
	name = "Churn Lyving"
	desc = "Conjure forth a wave of necrotic energy, repelling non-undead around you and greatly damaging their stamina."
	overlay_icon = 'icons/mob/actions/zizomiracles.dmi'
	action_icon = 'icons/mob/actions/zizomiracles.dmi'
	overlay_state = "churn_living"
	xp_gain = FALSE
	zizo_spell = TRUE
	releasedrain = 50
	chargedrain = 1
	chargetime = 20 //Four times longer charge.
	recharge_time = 40 SECONDS //15 seconds longer CD.
	human_req = TRUE
	ignore_los = TRUE
	warnie = "spellwarning"
	no_early_release = TRUE
	movement_interrupt = FALSE
	charging_slowdown = 2
	chargedloop = /datum/looping_sound/invokeascendant
	associated_skill = /datum/skill/magic/arcane
	spell_tier = 2
	invocations = list("Irzkrat, nullak!")
	invocation_type = "shout"
	glow_color = GLOW_COLOR_VAMPIRIC
	glow_intensity = GLOW_INTENSITY_HIGH
	gesture_required = TRUE
	var/maxthrow = 4 //1 tile more.
	var/sparkle_path = /obj/effect/temp_visual/gravpush
	var/repulse_force = MOVE_FORCE_EXTREMELY_STRONG
	var/push_range = 2 //1 tile more.

/obj/effect/proc_holder/spell/invoked/churnliving/cast(list/targets, mob/user, stun_amt = 5)
	var/list/thrownatoms = list()
	var/atom/throwtarget
	var/distfromcaster
	playsound(user, 'sound/magic/churn.ogg', 100, TRUE)
	for(var/turf/T in view(push_range, user))
		new /obj/effect/temp_visual/kinetic_blast(T)
		for(var/atom/movable/AM in T)
			thrownatoms += AM

	for(var/am in thrownatoms)
		var/atom/movable/AM = am
		if(AM == user || AM.anchored)
			continue

		if(ismob(AM))
			var/mob/M = AM
			if(M.anti_magic_check())
				continue

		if(isliving(AM))
			var/mob/living/M = AM
			if(M.mob_biotypes & MOB_UNDEAD)
				continue

		throwtarget = get_edge_target_turf(user, get_dir(user, get_step_away(AM, user)))
		distfromcaster = get_dist(user, AM)
		if(distfromcaster == 0)
			if(isliving(AM))
				var/mob/living/M = AM
				M.set_resting(TRUE, TRUE)
				M.adjustBruteLoss(20)
				M.stamina_add(50) //50 stamina drain, x2 of Frostbolt's. The spell is very telegraphed.
				to_chat(M, "<span class='danger'>You're slammed into the floor by [user]! You feel enfeebled!</span>")
		else
			new sparkle_path(get_turf(AM), get_dir(user, AM)) //created sparkles will disappear on their own
			if(isliving(AM))
				var/mob/living/M = AM
				M.set_resting(TRUE, TRUE)
				to_chat(M, "<span class='danger'>You're thrown back by [user]!</span>")
			AM.safe_throw_at(throwtarget, ((CLAMP((maxthrow - (CLAMP(distfromcaster - 2, 0, distfromcaster))), 3, maxthrow))), 1,user, force = repulse_force)//So stuff gets tossed around at the same time.
	return TRUE


// Heresiarch-exclusive: Perfect Reanimation. Anastasis but evil. Requires a heart and a zizocross structure to revive somebody.

/obj/effect/proc_holder/spell/invoked/evil_resurrect
	name = "Perfect Reanimation" //Wretch Heresiarch-exclusive variant of Anastasis
	desc = "Rip the target's soul out of Necra's grasp and revive them at a cost of a humanoid being's heart. The target's attributes will be temporarily reduced."
	overlay_icon = 'icons/mob/actions/zizomiracles.dmi'
	action_icon = 'icons/mob/actions/zizomiracles.dmi'
	overlay_state = "revivalevil"
	releasedrain = 90
	chargedrain = 0
	chargetime = 50
	range = 1
	warnie = "sydwarning"
	no_early_release = TRUE
	movement_interrupt = TRUE
	chargedloop = /datum/looping_sound/invokeascendant
	sound = 'sound/magic/zizo_snuff.ogg'
	associated_skill = /datum/skill/magic/holy
	antimagic_allowed = TRUE
	recharge_time = 10 MINUTES
	miracle = TRUE
	devotion_cost = 250
	var/revive_pq = PQ_GAIN_REVIVE
	var/required_structure = /obj/structure/fluff/psycross/zizocross
	var/required_items = list(/obj/item/organ/heart = 1)
	var/alt_required_items = list(/obj/item/organ/heart = 1)
	var/item_radius = 1
	var/debuff_type = /datum/status_effect/debuff/revived
	var/structure_range = 1

/obj/effect/proc_holder/spell/invoked/evil_resurrect/start_recharge()
	recharge_time = initial(recharge_time) * SSchimeric_tech.get_resurrection_multiplier()
	. = ..()

/obj/effect/proc_holder/spell/invoked/evil_resurrect/proc/get_current_required_items()
	if(SSchimeric_tech.has_revival_cost_reduction() && length(alt_required_items))
		return alt_required_items
	return required_items

/obj/effect/proc_holder/spell/invoked/evil_resurrect/cast(list/targets, mob/living/user)
	. = ..()
	if(isliving(targets[1]))
		var/mob/living/target = targets[1]

		var/validation_result = validate_items(target)
		if(validation_result != "")
			to_chat(user, span_warning("[validation_result] on the floor next to or on top of [target]"))
			revert_cast()
			return FALSE

		var/found_structure = FALSE
		var/list/search_area = oview(structure_range, target)

		for(var/atom/A in search_area)
			// Check if the atom itself is the required structure type
			if(istype(A, required_structure))
				found_structure = TRUE
				break

			if(istype(A, /turf))
				var/turf/T = A
				for(var/obj/O in T.contents)
					if(istype(O, required_structure))
						found_structure = TRUE
						break // Found it in the turf, no need to check further
			if(found_structure)
				break

		if(!found_structure)
			var/atom/temp_structure = required_structure
			to_chat(user, span_warning("I need an unholy [initial(temp_structure.name)] near [target]."))
			revert_cast()
			return FALSE
		var/mob/living/carbon/spirit/underworld_spirit = target.get_spirit()
		if(underworld_spirit)
			var/mob/dead/observer/ghost = underworld_spirit.ghostize()
			qdel(underworld_spirit)
			ghost.mind.transfer_to(target, TRUE)
		target.grab_ghost(force = TRUE)
		if(!target.check_revive(user))
			revert_cast()
			return FALSE
		if(target.mob_biotypes & MOB_UNDEAD) //no effect on undead
			to_chat(user, span_warning("[target] is undead. Nothing happens."))
			revert_cast()
			return FALSE
		target.adjustOxyLoss(-target.getOxyLoss()) //Ye Olde CPR
		if(!target.revive(full_heal = FALSE))
			to_chat(user, span_warning("Nothing happens."))
			revert_cast()
			return FALSE
		target.emote("agony")
		target.Jitter(100)
		target.visible_message(span_notice("[target] is reanimated by unholy magic!"), span_warning("My soul is snatched from Necra's grasp. Damnation continues."))
		if(revive_pq && !HAS_TRAIT(target, TRAIT_IWASREVIVED) && user?.ckey)
			adjust_playerquality(revive_pq, user.ckey)
			ADD_TRAIT(target, TRAIT_IWASREVIVED, "[type]")
		target.mind.remove_antag_datum(/datum/antagonist/zombie)
		target.remove_status_effect(/datum/status_effect/debuff/rotted_zombie)	//Removes the rotted-zombie debuff if they have it - Failsafe for it.
		target.apply_status_effect(debuff_type)	//Temp debuff on revive, your stats get hit temporarily. Doubly so if having rotted.
		//Due to an increased cost and cooldown, these revival types heal quite a bit.
		target.apply_status_effect(/datum/status_effect/buff/healing, 14)
		consume_items(target)
		return TRUE
	revert_cast()
	return FALSE

/obj/effect/proc_holder/spell/invoked/evil_resurrect/cast_check(skipcharge = 0,mob/user = usr)
	if(!..())
		to_chat(user, span_warning("The miracle fizzles."))
		return FALSE
	return TRUE

/obj/effect/proc_holder/spell/invoked/evil_resurrect/proc/validate_items(atom/center)
	var/list/current_required_items = get_current_required_items()
	var/list/available_items = list()
	var/list/missing_items = list()

	// Scan for items in radius
	for(var/obj/item/I in range(item_radius, center))
		if(I.type in current_required_items)
			available_items[I.type] += 1

	// Check quantities and compile missing list
	for(var/item_type in current_required_items)
		var/needed = current_required_items[item_type]
		var/have = available_items[item_type] || 0

		if(have < needed) {
			var/obj/item/I = item_type
			var/amount_needed = needed - have
			missing_items += "[amount_needed] [initial(I.name)][amount_needed > 1 ? "s" : ""] "
		}

	if(length(missing_items))
		var/string = ""
		for(var/item in missing_items)
			string += item
		return "Missing components: [string]."
	return ""

/obj/effect/proc_holder/spell/invoked/evil_resurrect/proc/consume_items(atom/center)
	var/list/current_required_items = get_current_required_items()
	for(var/item_type in current_required_items)
		var/needed = current_required_items[item_type]

		for(var/obj/item/I in range(item_radius, center))
			if(needed <= 0)
				break
			if(I.type == item_type)
				needed--
				qdel(I)

/obj/effect/proc_holder/spell/invoked/raise_spirits_vengeance
	name = "Avenging Spirits"
	desc = "Summon three spiteful skulls in Zizo's name to harry a chosen foe."
	range = 7
	sound = list('sound/magic/magnet.ogg')
	req_items = list(/obj/item/clothing/neck/roguetown/psicross)
	releasedrain = 40
	chargetime = 3
	warnie = "spellwarning"
	no_early_release = TRUE
	charging_slowdown = 1
	chargedloop = /datum/looping_sound/invokeholy
	gesture_required = TRUE
	associated_skill = /datum/skill/magic/holy
	recharge_time = 45 SECONDS
	hide_charge_effect = TRUE
	miracle = TRUE
	devotion_cost = 50
	overlay_icon = 'icons/mob/actions/zizomiracles.dmi'
	overlay_state = "spirits"
	action_icon_state = "spirits"
	action_icon = 'icons/mob/actions/zizomiracles.dmi'
	invocations = list("Woe to the restless who spite Her name!")
	invocation_type = "shout"

/obj/effect/proc_holder/spell/invoked/raise_spirits_vengeance/cast(list/targets, mob/living/user)
	. = ..()
	if(isliving(targets[1]))
		var/mob/living/target = targets[1]
		if(user.dir == SOUTH || user.dir == NORTH)
			new /mob/living/simple_animal/hostile/rogue/spirit_vengeance(get_turf(user),user)
			new /mob/living/simple_animal/hostile/rogue/spirit_vengeance(get_step(user, EAST),user)
			new /mob/living/simple_animal/hostile/rogue/spirit_vengeance(get_step(user, WEST),user)
		else
			new /mob/living/simple_animal/hostile/rogue/spirit_vengeance(get_turf(user),user)
			new /mob/living/simple_animal/hostile/rogue/spirit_vengeance(get_step(user, NORTH),user)
			new /mob/living/simple_animal/hostile/rogue/spirit_vengeance(get_step(user, SOUTH),user)
		for(var/mob/living/simple_animal/hostile/rogue/spirit_vengeance/swarm in view(2, user))
			swarm.ai_controller.set_blackboard_key(BB_BASIC_MOB_CURRENT_TARGET, target)
		return TRUE
	revert_cast()
	return FALSE


/obj/effect/proc_holder/spell/invoked/raise_spirit_respite
	name = "Summon Avatar"
	desc = "Call forth a towering skeletal aspect of Zizo, granting your foe the only respite she permits."
	range = 7
	sound = list('sound/magic/necra_sight.ogg')
	req_items = list(/obj/item/clothing/neck/roguetown/psicross)
	releasedrain = 40
	chargetime = 3
	warnie = "spellwarning"
	no_early_release = TRUE
	charging_slowdown = 1
	chargedloop = /datum/looping_sound/invokeholy
	gesture_required = TRUE
	associated_skill = /datum/skill/magic/holy
	recharge_time = 1 MINUTES
	hide_charge_effect = TRUE
	miracle = TRUE
	devotion_cost = 100
	overlay_icon = 'icons/mob/actions/zizomiracles.dmi'
	overlay_state = "raise_avatar"
	action_icon_state = "raise_avatar"
	action_icon = 'icons/mob/actions/zizomiracles.dmi'
	invocations = list("Pallida dominae, vocat!")
	invocation_type = "shout"

/obj/effect/proc_holder/spell/invoked/raise_spirit_respite/cast(list/targets, mob/living/user)
	. = ..()
	if(isliving(targets[1]))
		var/mob/living/target = targets[1]
		if(user.dir == SOUTH || user.dir == NORTH)
			new /mob/living/simple_animal/hostile/rogue/spirit_respite(get_turf(user),user)
		else
			new /mob/living/simple_animal/hostile/rogue/spirit_respite(get_turf(user),user)
		for(var/mob/living/simple_animal/hostile/rogue/spirit_respite/avatar in view(2, user))
			avatar.ai_controller.set_blackboard_key(BB_BASIC_MOB_CURRENT_TARGET, target)
		return TRUE
	revert_cast()
	return FALSE


/obj/effect/proc_holder/spell/invoked/silence/miracle/zizo
	name = "Profane Silence"
	desc = "Fill their throat with profane silence - ensure neither mage-nor-man shall interrupt you, be it invocation or insult."
	overlay_state = "silencezizo"
	overlay_icon = 'icons/mob/actions/zizomiracles.dmi'
	action_icon = 'icons/mob/actions/zizomiracles.dmi'
	overlay_state = "silencezizo"

/obj/effect/proc_holder/spell/invoked/cascade
	name = "Flensing Cataclysm"
	desc = "Woe to the despairing in the face of Ambition. Unleash a cascade of unholy devotion upon the unbeliever - the more devotion they've consumed, the stronger the effect."
	range = 7
	sound = list('sound/magic/churn.ogg')
	req_items = list(/obj/item/clothing/neck/roguetown/psicross)
	overlay_icon = 'icons/mob/actions/zizomiracles.dmi'
	action_icon = 'icons/mob/actions/zizomiracles.dmi'
	overlay_state = "cataclysm"
	releasedrain = 40
	chargedrain = 0
	chargetime = 30
	warnie = "spellwarning"
	no_early_release = TRUE
	charging_slowdown = 1
	chargedloop = /datum/looping_sound/invokeholy
	gesture_required = TRUE
	associated_skill = /datum/skill/magic/holy
	recharge_time = 90 SECONDS
	hide_charge_effect = TRUE
	movement_interrupt = FALSE
	miracle = TRUE
	devotion_cost = 100

/obj/effect/proc_holder/spell/invoked/cascade/cast(list/targets, mob/living/user)
	. = ..()

	if(!targets || !length(targets) || !ishuman(targets[1]))
		revert_cast()
		return FALSE

	var/mob/living/carbon/human/target = targets[1]

	if(user.z != target.z)
		to_chat(user, span_warning("Zizo demands that progress be witnessed on the same level."))
		revert_cast()
		return FALSE

	// target.devotion is the devotion DATUM, not a number - the numeric values are on the datum itself.
	var/datum/devotion/target_devotion = target.devotion
	var/current_devotion = target_devotion?.devotion
	var/maximum_devotion = target_devotion?.max_devotion

	if(!isnum(current_devotion) || maximum_devotion <= 0)
		to_chat(user, span_warning("[target] has no devotion for Zizo to measure."))
		revert_cast()
		return FALSE

	var/missing_devotion = maximum_devotion - current_devotion

	if(missing_devotion <= 10)
		to_chat(user, span_warning("[target]'s faith is not weakened enough to yield."))
		revert_cast()
		return FALSE

	if(missing_devotion <= 250)
		user.say("Yield to the Pale Damsel!")
		target.visible_message(span_danger("[target] is seared by Zizo's cascade!"), span_userdanger("My weakened faith burns under the weight of dark ambition!"))
		target.adjustFireLoss(30)
		playsound(user, 'sound/magic/churn.ogg', 100, TRUE)
		return TRUE

	if(missing_devotion <= 500)
		user.say("Falter in the face of TRUE FAITH!")
		target.visible_message(span_danger("[target] is burned by Zizo's cascade!"), span_userdanger("My devotion falters under searing aspiration!"))
		target.adjustFireLoss(60)
		target.adjust_fire_stacks(5, /datum/status_effect/fire_handler/fire_stacks/divine)
		playsound(user, 'sound/magic/churn.ogg', 100, TRUE)
		return TRUE

	if(missing_devotion <= 600)
		user.say("PALE IN THE PATH OF MY DAMSEL'S PROGRESS!!")
		target.visible_message(span_danger("[target] staggers as Zizo's cascade strikes them!"), span_userdanger("My faith buckles, a burning pain engulfing me!"))
		target.adjustFireLoss(80)
		target.adjust_fire_stacks(7, /datum/status_effect/fire_handler/fire_stacks/divine)
		target.Stun(20)
		playsound(user, 'sound/magic/churn.ogg', 100, TRUE)
		return TRUE

	if(missing_devotion <= 750)
		user.say("KNEEL! KNEEL AND WEEP FOR MY LADY!!")
		target.visible_message(span_danger("[target] is consumed by a cascading, unholy force!"), span_userdanger("My devotion is weakened as a looming, burning darkness fills the gap!"))
		target.adjustFireLoss(100)
		target.adjust_fire_stacks(9, /datum/status_effect/fire_handler/fire_stacks/divine)
		target.Stun(20)
		target.ignite_mob()
		explosion(get_turf(target), light_impact_range = 1, flame_range = 1, smoke = FALSE, cause = "Zizo's cascade", culprit = user, adminlog = FALSE)
		playsound(user, 'sound/magic/churn.ogg', 100, TRUE)
		return TRUE

	if(missing_devotion <= 800) //something bad happens
		user.say("YOUR GOD'S FAITH ENDS HERE!!")
		target.visible_message(span_danger("[target] is wreathed in Zizo's cascading flame!"), span_userdanger("MY SOUL IS NEARLY BURNT ASUNDER - WHERE HAS MY PATRON GONE? IT HURTS."))
		target.adjustFireLoss(120)
		target.adjust_fire_stacks(9, /datum/status_effect/fire_handler/fire_stacks/divine)
		target.ignite_mob()
		target.Stun(40)
		explosion(get_turf(target), light_impact_range = 1, flame_range = 1, smoke = FALSE, cause = "Zizo's cascade", culprit = user, adminlog = FALSE)
		playsound(user, 'sound/magic/churn.ogg', 100, TRUE)
		return TRUE

	if(missing_devotion <= 900) //NOTE - THIS IS NOT A CHURN WEALTHY INSTAKILL MOVE. YOU CAN REASONABLY SURVIVE THIS WITH PEOPLE AROUND. 
		user.say("ZIZO!! ZIZO!! ZIZO!!")
		target.visible_message(span_danger("[target] begins to SMOLDER AND SCREAM - THE SCENT IS THICK IN FAITHLESS PETRICHOR."), span_userdanger("I CAN ENDVRE NO LONGER - I BRIEFLY LOSE GRIP UPON THE FIRMAMENT OF MY FAITH - A GRAND MISTAKE. THE FINAL SIGHT UPON MYNE VISION IS A PALE FIGURE, ENCROACHING THE APPROACHING DARKNESS. SHE SMILES. I BURN INTO NAUGHT BUT BLOOD AND BONE."))
		target.Stun(60)
		target.emote("agony")
		target.adjustFireLoss(140)
		target.adjust_fire_stacks(9, /datum/status_effect/fire_handler/fire_stacks/divine)
		target.ignite_mob()
		playsound(user, 'sound/magic/churn.ogg', 100, TRUE)
		explosion(get_turf(target), heavy_impact_range = 2, light_impact_range = 3, flame_range = 4, smoke = FALSE, cause = "Zizo's cascade", culprit = user, adminlog = FALSE)
		sleep(80)
		return TRUE

	else //NOTE - THIS IS IMPOSSIBLE TO ACTUALLY ACHIEVE UNLESS YOU VAREDIT THEIR MAX DEVOTION ABOVE 1000. 
		user.say("ZIZO BLAST!!") //hilarious
		target.visible_message(span_danger("[target] begins to SMOLDER AND SCREAM - THE SCENT IS THICK IN FAITHLESS PETRICHOR."), span_userdanger("I CAN ENDVRE NO LONGER - I BRIEFLY LOSE GRIP UPON THE FIRMAMENT OF MY FAITH - A GRAND MISTAKE. THE FINAL SIGHT UPON MYNE VISION IS A PALE FIGURE, ENCROACHING THE APPROACHING DARKNESS. SHE SMILES. I BURN INTO NAUGHT BUT BLOOD AND BONE."))
		target.Stun(80)
		target.emote("agony")
		target.adjustFireLoss(160)
		target.adjust_fire_stacks(9, /datum/status_effect/fire_handler/fire_stacks/divine)
		target.ignite_mob()
		playsound(user, 'sound/magic/churn.ogg', 100, TRUE)
		explosion(get_turf(target), heavy_impact_range = 2, light_impact_range = 3, flame_range = 4, smoke = FALSE, cause = "Zizo's cascade", culprit = user, adminlog = FALSE)
		return TRUE


/// - ZIZO REVIVAL - ///

/obj/effect/proc_holder/spell/invoked/resurrect/zizo
	name = "Vita Exanimis"
	invocations = list("Surge, vita exanimis! Domina vocat!")
	invocation_type = "shout"
	desc = "Death is not the end of ambition. Place a BONE upon a fallen mortal beside her cross and return them to her service. \
	She keeps a little of the flesh as payment, one of their limbs will be stripped to bare bone... Revived too much and all that will remain is bone."
	debuff_type = null // The limb is the price.
	required_items = list(/obj/item/natural/bone = 1)
	alt_required_items = list(/obj/item/natural/bone = 1)
	recharge_time = 5 MINUTES
	sound = 'sound/magic/zizo_snuff.ogg'
	chargedloop = /datum/looping_sound/invokeascendant
	harms_undead = FALSE
	overlay_icon = 'icons/mob/actions/zizomiracles.dmi'
	overlay_state = "revivalevil"
	action_icon = 'icons/mob/actions/zizomiracles.dmi'
	action_icon_state = "revivalevil"
	required_structure = /obj/structure/fluff/psycross/zizocross

/obj/effect/proc_holder/spell/invoked/resurrect/zizo/cast(list/targets, mob/living/user)
	var/mob/living/carbon/human/target = targets[1]
	// risen deadites are hers already, she can call them back without them dying first
	if(ishuman(target) && target.stat != DEAD && target.mind?.has_antag_datum(/datum/antagonist/zombie))
		return reclaim_deadite(target, user)
	. = ..()
	if(!.)
		return
	if(!ishuman(target) || target.stat == DEAD)
		return
	target.fully_heal() // no admin_revive, so missing limbs and organs stay missing
	claim_limb(target)

/obj/effect/proc_holder/spell/invoked/resurrect/zizo/proc/reclaim_deadite(mob/living/carbon/human/target, mob/living/user)
	SEND_SIGNAL(user, COMSIG_MOB_CAST_SPELL)
	record_featured_object_stat(FEATURED_STATS_SPELLS, name)

	var/validation_result = validate_items(target)
	if(validation_result != "")
		to_chat(user, span_warning("[validation_result] on the floor next to or on top of [target]"))
		revert_cast()
		return FALSE

	var/found_structure = FALSE
	for(var/obj/structure/S in range(structure_range, target))
		if(istype(S, required_structure))
			found_structure = TRUE
			break
	if(!found_structure)
		var/atom/temp_structure = required_structure
		to_chat(user, span_warning("I need a holy [initial(temp_structure.name)] near [target]."))
		revert_cast()
		return FALSE

	if(!target.mind.active)
		to_chat(user, span_warning("They are unresponsive to my attempts. For now."))
		revert_cast()
		return FALSE

	target.mind.remove_antag_datum(/datum/antagonist/zombie)
	target.remove_status_effect(/datum/status_effect/debuff/rotted_zombie)
	target.remove_status_effect(/datum/status_effect/zombie_infection)
	target.fully_heal()
	target.emote("breathgasp")
	target.Jitter(100)
	target.visible_message(span_notice("[target] shudders as the hunger leaves them!"), span_green("The hunger fades. She has called me back."))
	if(revive_pq && !HAS_TRAIT(target, TRAIT_IWASREVIVED) && user?.ckey)
		adjust_playerquality(revive_pq, user.ckey)
		ADD_TRAIT(target, TRAIT_IWASREVIVED, "[type]")
	consume_items(target)
	claim_limb(target)
	return TRUE

/// Strips one random arm or leg to bone. Sets MOB_UNDEAD so the bone limb stays usable (see bodypart is_disabled()).
/obj/effect/proc_holder/spell/invoked/resurrect/zizo/proc/claim_limb(mob/living/carbon/human/target)
	target.mob_biotypes |= MOB_UNDEAD
	var/list/candidates = list()
	for(var/obj/item/bodypart/part as anything in target.bodyparts)
		if(part.skeletonized)
			continue
		if(part.body_zone == BODY_ZONE_HEAD || part.body_zone == BODY_ZONE_CHEST)
			continue
		candidates += part
	if(!length(candidates))
		to_chat(target, span_warning("There is no flesh left on my limbs for Her to take."))
		return
	var/obj/item/bodypart/claimed = pick(candidates)
	claimed.skeletonize(FALSE)
	playsound(target.loc, 'sound/misc/smelter_sound.ogg', 50, FALSE)
	target.visible_message(
		span_danger("The flesh sloughs from [target]'s [claimed.name], leaving only bone!"),
		span_userdanger("My [claimed.name] is bare bone. She has taken Her due.")
	)
