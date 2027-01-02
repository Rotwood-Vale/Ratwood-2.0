//These are all Vanderlin ports, simply redone values and additions to fit Azure. Credit for the code and idea goes to them!

//Divine Strike - Enhance your held weapon to have the next strike do extra damage and slow the target. Undead debuffed more.
/obj/effect/proc_holder/spell/self/divine_strike
	name = "Divine Strike"
	desc = "Bless your next strike to do extra damage and slow the target."
	overlay_icon = 'icons/mob/actions/ravoxmiracles.dmi'
	action_icon = 'icons/mob/actions/ravoxmiracles.dmi'
	overlay_state = "divine_strike"
	recharge_time = 1 MINUTES
	movement_interrupt = FALSE
	chargedrain = 0
	chargetime = 1 SECONDS
	charging_slowdown = 2
	chargedloop = null
	associated_skill = /datum/skill/magic/holy
	req_items = list(/obj/item/clothing/neck/roguetown/psicross)
	sound = 'sound/magic/timestop.ogg'
	invocations = list("By Ravox, stand and fight!")
	invocation_type = "shout"
	antimagic_allowed = TRUE
	miracle = TRUE
	devotion_cost = 30

/obj/effect/proc_holder/spell/self/divine_strike/cast(mob/living/user)
	if(!isliving(user))
		return FALSE
	user.apply_status_effect(/datum/status_effect/divine_strike, user.get_active_held_item())
	return TRUE

/datum/status_effect/divine_strike
	id = "divine_strike"
	status_type = STATUS_EFFECT_UNIQUE
	duration = 15 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/buff/divine_strike
	on_remove_on_mob_delete = TRUE
	var/datum/weakref/buffed_item

/datum/status_effect/divine_strike/on_creation(mob/living/new_owner, obj/item/I)
	. = ..()
	if(!.)
		return
	if(istype(I) && !(I.item_flags & ABSTRACT))
		buffed_item = WEAKREF(I)
		if(!I.light_outer_range && I.light_system == STATIC_LIGHT)
			I.set_light(1)
		RegisterSignal(I, COMSIG_ITEM_AFTERATTACK, PROC_REF(item_afterattack))
	else
		RegisterSignal(owner, COMSIG_MOB_ATTACK_HAND, PROC_REF(hand_attack))

/datum/status_effect/divine_strike/on_remove()
	. = ..()
	UnregisterSignal(owner, COMSIG_MOB_ATTACK_HAND)
	if(buffed_item)
		var/obj/item/I = buffed_item.resolve()
		if(istype(I))
			I.set_light(0)
		UnregisterSignal(I, COMSIG_ITEM_AFTERATTACK)

/datum/status_effect/divine_strike/proc/item_afterattack(obj/item/source, atom/target, mob/user, proximity_flag, click_parameters)
	if(!proximity_flag)
		return
	if(!isliving(target))
		return
	var/mob/living/living_target = target
	living_target.apply_status_effect(/datum/status_effect/debuff/ravox_burden)
	living_target.visible_message(span_warning("The strike from [user]'s weapon causes [living_target] to go stiff!"), vision_distance = COMBAT_MESSAGE_RANGE)
	qdel(src)

/datum/status_effect/divine_strike/proc/hand_attack(datum/source, mob/living/carbon/human/M, mob/living/carbon/human/H, datum/martial_art/attacker_style)
	if(!istype(M))
		return
	if(!istype(H))
		return
	if(!istype(M.used_intent, INTENT_HARM))
		return
	H.apply_status_effect(/datum/status_effect/debuff/ravox_burden)
	H.visible_message(span_warning("The strike from [M]'s fist causes [H] to go stiff!"), vision_distance = COMBAT_MESSAGE_RANGE)
	qdel(src)

//Call to Arms - AoE buff for all people surrounding you.
/obj/effect/proc_holder/spell/self/call_to_arms
	name = "Call to Arms"
	desc = "Grants you and all allies nearby a buff to their strength, willpower, and constitution."
	overlay_icon = 'icons/mob/actions/ravoxmiracles.dmi'
	action_icon = 'icons/mob/actions/ravoxmiracles.dmi'
	overlay_state = "call_to_arms"
	recharge_time = 5 MINUTES
	req_items = list(/obj/item/clothing/neck/roguetown/psicross)
	invocations = list("FOR GLORY AND HONOR!")
	invocation_type = "shout"
	sound = 'sound/magic/timestop.ogg'
	releasedrain = 30
	miracle = TRUE
	devotion_cost = 40

/obj/effect/proc_holder/spell/self/call_to_arms/cast(list/targets,mob/living/user = usr)
	for(var/mob/living/carbon/target in view(3, get_turf(user)))
		if(istype(target.patron, /datum/patron/inhumen))
			target.apply_status_effect(/datum/status_effect/debuff/call_to_arms)	//Debuffs inhumen worshipers.
			continue
		if(istype(target.patron, /datum/patron/old_god))
			to_chat(target, span_danger("You feel a hot-wave wash over you, leaving as quickly as it came.."))	//No effect on Psydonians!
			continue
		if(!user.faction_check_mob(target))
			continue
		if(target.mob_biotypes & MOB_UNDEAD)
			continue
		target.apply_status_effect(/datum/status_effect/buff/call_to_arms)
	return TRUE

//Persistence - Harms the shit out of an undead mob/player while causing bleeding/pain wounds to clot at higher rate for living ones. Basically a 'shittier' yet still good greater heal effect.
/obj/effect/proc_holder/spell/invoked/persistence
	name = "Persistence"
	desc = "Harms Undead and encourages the livings wounds to close faster."
	overlay_icon = 'icons/mob/actions/ravoxmiracles.dmi'
	action_icon = 'icons/mob/actions/ravoxmiracles.dmi'
	overlay_state = "persistence"
	releasedrain = 30
	chargedrain = 0
	chargetime = 0
	range = 7
	warnie = "sydwarning"
	req_items = list(/obj/item/clothing/neck/roguetown/psicross)
	sound = 'sound/magic/timestop.ogg'
	invocations = list("Ravox deems your persistence worthy!")
	invocation_type = "shout"
	associated_skill = /datum/skill/magic/holy
	antimagic_allowed = TRUE
	recharge_time = 20 SECONDS
	miracle = TRUE
	devotion_cost = 50

/obj/effect/proc_holder/spell/invoked/persistence/cast(list/targets, mob/living/user)
	if(isliving(targets[1]))
		var/mob/living/target = targets[1]
		if(target.mob_biotypes & MOB_UNDEAD)
			if(ishuman(target)) //BLEED AND PAIN
				var/mob/living/carbon/human/human_target = target
				var/datum/physiology/phy = human_target.physiology
				phy.bleed_mod *= 1.5
				phy.pain_mod *= 1.5
				addtimer(VARSET_CALLBACK(phy, bleed_mod, phy.bleed_mod /= 1.5), 19 SECONDS)
				addtimer(VARSET_CALLBACK(phy, pain_mod, phy.pain_mod /= 1.5), 19 SECONDS)
				human_target.visible_message(span_danger("[target]'s wounds become inflammed as their vitality is sapped away!"), span_userdanger("Ravox inflammes my wounds and weakens my body!"))
				return ..()
			return FALSE

		target.visible_message(span_info("Warmth radiates from [target] as their wounds seal over!"), span_notice("The pain from my wounds fade as warmth radiates from my soul!"))
		var/situational_bonus = 0.25
		for(var/obj/effect/decal/cleanable/blood/O in oview(5, target))
			situational_bonus = min(situational_bonus + 0.015, 1)
		if(situational_bonus > 0.25)
			to_chat(user, "Channeling Ravox's power is easier in these conditions!")

		if(iscarbon(target))
			var/mob/living/carbon/C = target
			var/obj/item/bodypart/affecting = C.get_bodypart(check_zone(user.zone_selected))
			if(affecting)
				for(var/datum/wound/bleeder in affecting.wounds)
					bleeder.woundpain = max(bleeder.sewn_woundpain, bleeder.woundpain * 0.25)
					if(!isnull(bleeder.clotting_threshold) && bleeder.bleed_rate > bleeder.clotting_threshold)
						var/difference = bleeder.bleed_rate - bleeder.clotting_threshold
						bleeder.set_bleed_rate(max(bleeder.clotting_threshold, bleeder.bleed_rate - difference * situational_bonus))
		else if(HAS_TRAIT(target, TRAIT_SIMPLE_WOUNDS))
			for(var/datum/wound/bleeder in target.simple_wounds)
				bleeder.woundpain = max(bleeder.sewn_woundpain, bleeder.woundpain * 0.25)
				if(!isnull(bleeder.clotting_threshold) && bleeder.bleed_rate > bleeder.clotting_threshold)
					var/difference = bleeder.bleed_rate - bleeder.clotting_threshold
					bleeder.set_bleed_rate(max(bleeder.clotting_threshold, bleeder.bleed_rate - difference * situational_bonus))
		return TRUE
	return FALSE

/atom/movable/screen/alert/status_effect/buff/divine_strike
	name = "Divine Strike"
	desc = "Your next attack deals additional damage and slows your target."
	icon_state = "stressvg"

/obj/effect/proc_holder/spell/invoked/tug_of_war
	name = "Tug of War"
	desc = "Casts out a chain that pulls the target closer. Holy skill increases its reach; superior stats strengthen the pull."
	overlay_icon = 'icons/mob/actions/ravoxmiracles.dmi'
	action_icon = 'icons/mob/actions/ravoxmiracles.dmi'
	overlay_state = "ravox_tug"
	recharge_time = 1 MINUTES
	movement_interrupt = TRUE
	chargedrain = 0
	chargetime = 1 SECONDS
	charging_slowdown = 2
	chargedloop = null
	associated_skill = /datum/skill/magic/holy
	req_items = list(/obj/item/clothing/neck/roguetown/psicross)
	sound = 'sound/magic/timestop.ogg'
	invocations = list("By Ravox, let your sins guide you to justice!")
	invocation_type = "shout"
	antimagic_allowed = FALSE
	miracle = TRUE
	devotion_cost = 25
/obj/effect/proc_holder/spell/invoked/tug_of_war/cast(list/targets, mob/living/user)
	if(!isliving(targets[1]) || targets[1] == user)
		revert_cast()
		return FALSE
	var/mob/living/target = targets[1]
	var/pull_distance = 1 + max(0, floor((user.get_skill_level(/datum/skill/magic/holy) - 1) / 2))
	var/slowdown = 1
	if(target.mob_biotypes & MOB_UNDEAD)
		pull_distance++
	if(ishuman(target))
		var/mob/living/carbon/human/H = target
		var/list/statdiffs = list(user.STASTR - H.STASTR, user.STAWIL - H.STAWIL, user.STACON - H.STACON, user.STASPD - H.STASPD, user.STALUC - H.STALUC)
		var/count = 0
		for(var/diff in statdiffs)
			if(diff > 0)
				count++
		if(count >= 3) // More than half of the five stats are in our favor.
			pull_distance++
			slowdown++
	user.visible_message(span_boldwarning("[user] yanks on a translucent chain sticking out of [target]!"))
	if(target.throw_at(user, pull_distance, 1, user, FALSE))
		target.visible_message(span_warning("[target]'s body moves on its own!"))
		user.Beam(target, icon_state = "chain", time = 5)
	else
		target.visible_message(span_warning("[target] holds firm!"))
	target.Slowdown(slowdown)
	return TRUE


/obj/effect/proc_holder/spell/invoked/challenge
	name = "Challenge"
	desc = "Bring an opponent with you to Ravoxian Trial. Engage in 3 minute combat."
	overlay_icon = 'icons/mob/actions/ravoxmiracles.dmi'
	action_icon = 'icons/mob/actions/ravoxmiracles.dmi'
	overlay_state = "ravoxchallenge"
	action_icon = 'icons/mob/actions/ravoxmiracles.dmi'
	recharge_time = 10 MINUTES
	movement_interrupt = FALSE
	chargedrain = 0
	range = 5
	chargetime = 3 SECONDS
	charging_slowdown = 2
	chargedloop = null
	associated_skill = /datum/skill/magic/holy
	req_items = list(/obj/item/clothing/neck/roguetown/psicross)
	sound = 'sound/magic/timestop.ogg'
	invocations = list("By Ravox, I challenge you!!")
	chargedloop = /datum/looping_sound/invokeholy
	invocation_type = "shout"
	antimagic_allowed = TRUE
	miracle = TRUE
	devotion_cost = 100

GLOBAL_LIST_EMPTY(arenafolks) // we're just going to use a list and add to it. Since /entered doesnt work on teleported mobs.

/obj/effect/proc_holder/spell/invoked/challenge/cast(list/targets, mob/living/user)
	var/area/rogue/indoors/ravoxarena/thearena = GLOB.areas_by_type[/area/rogue/indoors/ravoxarena]
	var/turf/challengerspawnpoint
	var/turf/challengedspawnpoint
	var/arenacount = GLOB.arenafolks.len
	if(arenacount >= 2)
		to_chat(user, span_italics("The arena is not yet ready for the next trial! Wait your turn!"))
		revert_cast()
		return FALSE

	if(isliving(targets[1]))
		var/mob/living/target = targets[1]
		var/originalcmodeuser = user.cmode_music
		var/originalcmodetarget = target.cmode_music
		var/turf/storedchallengerturf = get_turf(user)
		var/turf/storedchallengedturf = get_turf(target)
		if(user.z != target.z)
			revert_cast()
			return FALSE
		if(target == user)
			revert_cast()
			return FALSE

		for(var/obj/structure/fluff/ravox/challenger/aflag in thearena)
			challengerspawnpoint = get_turf(aflag)
		for(var/obj/structure/fluff/ravox/challenged/bflag in thearena)
			challengedspawnpoint = get_turf(bflag)

		do_teleport(user, challengerspawnpoint)
		do_teleport(target, challengedspawnpoint)
		GLOB.arenafolks += user
		GLOB.arenafolks += target
		storedchallengerturf.visible_message((span_cult("[user] calls upon the Ravoxian rite of Trial! [target] and [user] are brought to Trial!")))

		new /obj/structure/fluff/ravox/challenger/recall(storedchallengerturf)
		new /obj/structure/fluff/ravox/challenged/recall(storedchallengedturf)

		to_chat(user, span_userdanger("THE TRIAL IS CALLED, IMPRESS US, PROSECUTOR!!"))
		to_chat(target, span_userdanger("A TRIAL OF RAVOX BEGINS. IMPRESS US, DEFENDANT!!"))

		user.cmode_change('sound/music/ravoxarena.ogg')
		target.cmode_change('sound/music/ravoxarena.ogg')

		addtimer(CALLBACK(user, GLOBAL_PROC_REF(do_teleport), user, storedchallengerturf), 3 MINUTES)
		addtimer(CALLBACK(target, GLOBAL_PROC_REF(do_teleport), target, storedchallengedturf), 3 MINUTES)
		addtimer(CALLBACK(user, TYPE_PROC_REF(/mob, cmode_change), originalcmodeuser), 3 MINUTES)
		addtimer(CALLBACK(target,TYPE_PROC_REF(/mob, cmode_change), originalcmodetarget), 3 MINUTES)
		addtimer(CALLBACK(thearena, TYPE_PROC_REF(/area/rogue/indoors/ravoxarena, cleanthearena), storedchallengedturf), 3 MINUTES) // shunt all items from the arena out onto the challenged spot.

		if(iscarbon(target))
			var/mob/living/carbon/human/spawnprotectiontarget = target
			addtimer(CALLBACK(spawnprotectiontarget, TYPE_PROC_REF(/mob/living/carbon/human, do_invisibility), 10 SECONDS), 3 MINUTES)


		return TRUE
	revert_cast()
	return FALSE


/obj/structure/fluff/ravox
	icon = 'icons/roguetown/rav/obj/flags.dmi'
	density = FALSE
	anchored = TRUE
	blade_dulling = DULLING_BASHCHOP
	layer = BELOW_MOB_LAYER
	max_integrity = 0

/obj/structure/fluff/ravox/proc/spawnprotection()
	var/list/thrownatoms = list()
	var/atom/throwtarget
	var/distfromflag
	var/maxthrow = 6
	var/sparkle_path = /obj/effect/temp_visual/gravpush
	var/repulse_force = MOVE_FORCE_EXTREMELY_STRONG
	var/push_range = 3

	playsound(src, 'sound/magic/repulse.ogg', 80, TRUE)
	for(var/turf/T in view(push_range, src))
		new /obj/effect/temp_visual/kinetic_blast(T)
		for(var/atom/movable/AM in T)
			thrownatoms += AM

	for(var/am in thrownatoms)
		var/atom/movable/AM = am
		if(AM == src || AM.anchored)
			continue

		if(ismob(AM))
			var/mob/M = AM
			if(M.anti_magic_check())
				continue

		throwtarget = get_edge_target_turf(src, get_dir(src, get_step_away(AM, src)))
		distfromflag = get_dist(src, AM)
		if(distfromflag == 0)
			if(isliving(AM))
				var/mob/living/M = AM
				M.Paralyze(10)
				M.adjustBruteLoss(20)
				to_chat(M, "<span class='danger'>You're slammed into the floor by Ravox's strength!!</span>")
		else
			new sparkle_path(get_turf(AM), get_dir(src, AM)) //created sparkles will disappear on their own
			if(isliving(AM))
				var/mob/living/M = AM
				M.Paralyze(5)
				to_chat(M, "<span class='danger'>You're thrown back by Ravox's strength!!</span>")
			AM.safe_throw_at(throwtarget, ((CLAMP((maxthrow - (CLAMP(distfromflag - 2, 0, distfromflag))), 3, maxthrow))), 1,null, force = repulse_force)


/obj/structure/fluff/ravox/challenger
	name = "Flag of the challenger"
	desc = "Where the challenger will return after the trial is decided."
	icon_state = "ravoxchallenger"

/obj/structure/fluff/ravox/challenged
	name = "Flag of the challenged"
	desc = "Where the challenged will return after the trial is decided."
	icon_state = "ravoxchallenged"


/obj/structure/fluff/ravox/challenger/recall/Initialize(mapload)
	. = ..()
	addtimer(CALLBACK(src, GLOBAL_PROC_REF(qdel), src), 3 MINUTES)
	addtimer(CALLBACK(src,TYPE_PROC_REF(/obj/structure/fluff/ravox, spawnprotection)), 179 SECONDS)

/obj/structure/fluff/ravox/challenged/recall/Initialize(mapload)
	. = ..()
	addtimer(CALLBACK(src, GLOBAL_PROC_REF(qdel), src), 3 MINUTES)
	addtimer(CALLBACK(src,TYPE_PROC_REF(/obj/structure/fluff/ravox, spawnprotection)), 179 SECONDS)

/datum/action/cooldown/spell/ravox
	background_icon = 'icons/mob/actions/ravoxmiracles.dmi'
	button_icon = 'icons/mob/actions/ravoxmiracles.dmi'
	spell_color = "#7A1E30"
	ignore_armor_penalty = TRUE
	attunement_school = null
	primary_resource_type = SPELL_COST_DEVOTION
	secondary_resource_type = SPELL_COST_STAMINA
	has_visual_effects = FALSE
	spell_impact_intensity = SPELL_IMPACT_NONE
	associated_stat = null
	associated_skill = /datum/skill/magic/holy
	spell_tier = 0
	point_cost = 0
	required_items = list(
		/obj/item/clothing/neck/roguetown/psicross/ravox,
		/obj/item/clothing/neck/roguetown/psicross/undivided,
		/obj/item/clothing/neck/roguetown/psicross/silver/undivided,
	)

/datum/action/cooldown/spell/ravox/judgement
	name = "Judgement"
	desc = "Bless your next strike to apply a debilitating pressure upon your enemy. On hit, applies a status that reduces their Movement Speed by 50% for 15 seconds. Attacking the mindless will cause them to be smited, dealing bonus damage."
	fluff_desc = "A miracle wrought from willpower tempered in another's moral compass. A servant of the Justicar may channel this force through their strikes, branding their prey with their own past burdens. So they can stand and fight. So they can face their sins head on. For justice is never good nor evil, but fair."
	button_icon_state = "judgement"
	sound = 'sound/magic/battletrance.ogg'
	glow_intensity = GLOW_INTENSITY_LOW
	click_to_activate = FALSE
	cast_range = SPELL_RANGE_ADJACENT
	self_cast_possible = TRUE
	primary_resource_cost = SPELLCOST_MIRACLE
	secondary_resource_cost = SPELLCOST_CANTRIP
	invocation_type = INVOCATION_SHOUT
	invocations = list("By Ravox, face judgement!")
	charge_required = FALSE
	cooldown_time = 1 MINUTES
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z

/datum/action/cooldown/spell/ravox/judgement/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/user = owner
	if(!isliving(user))
		return FALSE
	user.apply_status_effect(/datum/status_effect/judgement, user.get_active_held_item())
	return TRUE

/atom/movable/screen/alert/status_effect/buff/judgement
	name = "Judgement"
	desc = "Your next attack will slow your target. Mindless creechers get damaged."
	icon_state = "judgement"

/datum/status_effect/judgement
	id = "judgement"
	status_type = STATUS_EFFECT_UNIQUE
	duration = 10 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/buff/judgement
	on_remove_on_mob_delete = TRUE
	var/datum/weakref/buffed_item

/datum/status_effect/judgement/on_creation(mob/living/new_owner, obj/item/I)
	. = ..()
	if(!.)
		return
	if(istype(I) && !(I.item_flags & ABSTRACT))
		buffed_item = WEAKREF(I)
		if(!I.light_outer_range && I.light_system == STATIC_LIGHT)
			I.set_light(1)
		RegisterSignal(I, COMSIG_ITEM_AFTERATTACK, PROC_REF(item_afterattack))
	else
		RegisterSignal(owner, COMSIG_MOB_ATTACK_HAND, PROC_REF(hand_attack))

/datum/status_effect/judgement/on_remove()
	. = ..()
	UnregisterSignal(owner, COMSIG_MOB_ATTACK_HAND)
	if(buffed_item)
		var/obj/item/I = buffed_item.resolve()
		if(istype(I))
			I.set_light(0)
		UnregisterSignal(I, COMSIG_ITEM_AFTERATTACK)

/datum/status_effect/judgement/proc/item_afterattack(obj/item/source, atom/target, mob/user, proximity_flag, click_parameters)
	if(!proximity_flag || !isliving(target))
		return
	var/mob/living/D = target
	if(!D.mind)
		D.adjustBruteLoss(20)
		D.adjustFireLoss(20)
		D.apply_status_effect(/datum/status_effect/debuff/judgement)
		D.visible_message(span_warning("The strike from [user]'s weapon smites [D]!"), vision_distance = COMBAT_MESSAGE_RANGE)
		var/turf/target_turf = get_turf(D)
		new /obj/effect/temp_visual/thunderstrike_actual(target_turf)
		playsound(target_turf, 'sound/magic/lightning.ogg', 50)
	else
		D.apply_status_effect(/datum/status_effect/debuff/judgement)
		D.visible_message(span_warning("The strike from [user]'s weapon causes [D] to go stiff!"), vision_distance = COMBAT_MESSAGE_RANGE)
	qdel(src)

/datum/status_effect/judgement/proc/hand_attack(datum/source, mob/living/carbon/human/user, mob/living/carbon/human/D, datum/martial_art/attacker_style)
	if(!istype(user) || !istype(D) || !istype(user.used_intent, INTENT_HARM))
		return
	if(!D.mind)
		D.adjustBruteLoss(20)
		D.adjustFireLoss(20)
		D.apply_status_effect(/datum/status_effect/debuff/judgement)
		D.visible_message(span_warning("[user]'s fist smites [D]!"), vision_distance = COMBAT_MESSAGE_RANGE)
		var/turf/target_turf = get_turf(D)
		new /obj/effect/temp_visual/thunderstrike_actual(target_turf)
		playsound(target_turf, 'sound/magic/lightning.ogg', 50)
	else
		D.apply_status_effect(/datum/status_effect/debuff/judgement)
		D.visible_message(span_warning("The strike from [user]'s fist causes [D] to go stiff!"), vision_distance = COMBAT_MESSAGE_RANGE)
	qdel(src)

/atom/movable/screen/alert/status_effect/debuff/judgement
	name = "Weight of Sins"
	desc = "My entire body is stiffened by the unseen burden of my every living sins!"
	icon_state = "restrained"

/datum/status_effect/debuff/judgement
	id = "judgement_debuff"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/judgement
	duration = 10 SECONDS

/datum/status_effect/debuff/judgement/on_apply()
	. = ..()
	owner.add_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN, multiplicative_slowdown = 1.5)

/datum/status_effect/debuff/judgement/on_remove()
	. = ..()
	owner.remove_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN)

/datum/action/cooldown/spell/projectile/ravox_tug
	name = "Tug of War"
	desc = "Divine wrought-iron is hurled out to tug back my opponent. I'm left exposed whilst I throw-and-pull."
	fluff_desc = "One's worth is determined by weight of their soul in the afterlyfe, chains of sin pushing the scale downwards to inevitable pits of damnation."
	background_icon = 'icons/mob/actions/ravoxmiracles.dmi'
	button_icon = 'icons/mob/actions/ravoxmiracles.dmi'
	button_icon_state = "ravox_tug"
	spell_color = "#7A1E30"
	sound = 'sound/magic/battletrance.ogg'
	glow_intensity = GLOW_INTENSITY_LOW
	projectile_type = /obj/projectile/magic/ravox_chain
	click_to_activate = TRUE
	cast_range = SPELL_RANGE_GROUND
	self_cast_possible = FALSE
	primary_resource_type = SPELL_COST_DEVOTION
	primary_resource_cost = SPELLCOST_MIRACLE
	secondary_resource_type = SPELL_COST_STAMINA
	secondary_resource_cost = SPELLCOST_CANTRIP
	invocation_type = INVOCATION_SHOUT
	invocations = list("Feel the weight of your sins!")
	charge_required = TRUE
	charge_time = 1 SECONDS
	hold_drain = 1
	charge_slowdown = CHARGING_SLOWDOWN_MEDIUM
	charge_sound = 'sound/magic/holycharging.ogg'
	cooldown_time = 1 MINUTES
	has_visual_effects = FALSE
	spell_impact_intensity = SPELL_IMPACT_NONE
	ignore_armor_penalty = TRUE
	attunement_school = null
	associated_stat = null
	associated_skill = /datum/skill/magic/holy
	spell_tier = 0
	point_cost = 0
	spell_flags = SPELL_PSYDON
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z | SPELL_REQUIRES_CMODE
	allow_cross_z = FALSE

/datum/action/cooldown/spell/projectile/ravox_tug/is_valid_target(atom/cast_on)
	if(owner)
		cast_range = 4 + floor(owner.get_skill_level(/datum/skill/magic/holy) / 2)
	return ..()

/datum/action/cooldown/spell/projectile/ravox_tug/ready_projectile(obj/projectile/to_fire, atom/target, mob/user, iteration)
	. = ..()
	var/obj/projectile/magic/ravox_chain/chain = to_fire
	if(!istype(chain))
		return
	chain.range = cast_range
	chain.pull_distance = 1 + floor(user.get_skill_level(/datum/skill/magic/holy) / 2)
	user.visible_message(span_boldwarning("[user] hurls out a transluscent chain!"))

/obj/projectile/magic/ravox_chain
	name = "chain of judgement"
	icon = 'icons/effects/beam.dmi'
	icon_state = "chain"
	nodamage = TRUE
	damage = 0
	range = 5
	speed = 2.5
	hitsound = 'sound/combat/hits/onmetal/metalimpact (1).ogg'
	guard_deflectable = TRUE
	var/pull_distance = 1
	var/datum/beam/chain_beam
	var/applied_exposure = FALSE

/obj/projectile/magic/ravox_chain/proc/expose_caster(expose_for)
	var/mob/living/thrower = firer
	if(!isliving(thrower))
		return
	if(!applied_exposure && thrower.has_status_effect(/datum/status_effect/debuff/exposed))
		return
	thrower.remove_status_effect(/datum/status_effect/debuff/exposed)
	thrower.apply_status_effect(/datum/status_effect/debuff/exposed, expose_for)
	applied_exposure = TRUE

/obj/projectile/magic/ravox_chain/fire(angle, atom/direct_target)
	if(firer)
		chain_beam = firer.Beam(src, icon_state = "chain", time = 10 SECONDS, maxdistance = 15)
		expose_caster((range * speed) + 2)
	return ..()

/obj/projectile/magic/ravox_chain/Destroy()
	if(chain_beam)
		qdel(chain_beam)
		chain_beam = null
	return ..()

/obj/projectile/magic/ravox_chain/on_hit(atom/target, blocked = FALSE)
	. = ..()
	if(!isliving(target) || !firer)
		return
	var/mob/living/caught = target
	firer.Beam(caught, icon_state = "chain", time = 5, maxdistance = 15)
	expose_caster(max(pull_distance, 2))
	caught.throw_at(firer, pull_distance, 1, caught, FALSE)
	caught.OffBalance(2 SECONDS)
	caught.Immobilize(1 SECONDS)
	caught.changeNext_move(1 SECONDS)
	caught.visible_message(span_warning("The chain snaps taut and hauls [caught] in!"), span_userdanger("The chain bites into me and drags me forward!"))

/datum/action/cooldown/spell/ravox/trial
	desc = "Set myself and my foe upon Ravox's scales, testing the chosen measure."
	button_icon_state = "provocation"
	sound = 'sound/magic/battletrance.ogg'
	glow_intensity = GLOW_INTENSITY_LOW
	click_to_activate = TRUE
	cast_range = SPELL_RANGE_GROUND
	self_cast_possible = FALSE
	primary_resource_cost = SPELLCOST_MIRACLE
	secondary_resource_cost = SPELLCOST_CANTRIP
	invocation_type = INVOCATION_SHOUT
	charge_required = TRUE
	charge_time = 1 SECONDS
	hold_drain = 0
	charge_slowdown = CHARGING_SLOWDOWN_NONE
	charge_sound = 'sound/magic/holycharging.ogg'
	invocations = list("By Ravox, stand and face me!")
	cooldown_time = 1 MINUTES
	spell_flags = SPELL_PSYDON
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z | SPELL_REQUIRES_CMODE | SPELL_REQUIRES_TARGET_CMODE
	var/list/weighed_stats

/datum/action/cooldown/spell/ravox/trial/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/user = owner
	if(!istype(user) || !isliving(cast_on))
		return FALSE
	var/mob/living/target = cast_on
	if(!target.mind)
		to_chat(user, span_warning("[target] is not worthy of Trial!"))
		return FALSE
	if(spell_guard_check(target, TRUE))
		target.visible_message(span_warning("[target] refuses to step onto the scales!"))
		return TRUE
	if(user.has_status_effect(/datum/status_effect/buff/ravox_provocation))
		to_chat(user, span_warning("Ravox has already weighed me."))
		return FALSE
	if(target.has_status_effect(/datum/status_effect/buff/ravox_provocation))
		to_chat(user, span_warning("[target] has already been weighed!"))
		return FALSE

	var/cap = clamp(ROUND_UP(user.get_skill_level(/datum/skill/magic/holy) / 2), 1, 3)
	var/list/user_shifts = list()
	var/list/target_shifts = list()
	var/anything_shifted = FALSE
	for(var/stat_key in weighed_stats)
		var/diff = target.get_stat(stat_key) - user.get_stat(stat_key)
		var/shift = clamp(round(abs(diff) / 2), 0, cap)
		if(!shift)
			continue
		anything_shifted = TRUE
		if(diff > 0)
			user_shifts[stat_key] = shift
			target_shifts[stat_key] = -shift
		else
			user_shifts[stat_key] = -shift
			target_shifts[stat_key] = shift
	if(!anything_shifted)
		user.visible_message(span_info("The scales between [user] and [target] do not budge."), span_notice("Ravox finds us already evenly matched."))
		return TRUE
	user.apply_status_effect(/datum/status_effect/buff/ravox_provocation, user_shifts)
	target.apply_status_effect(/datum/status_effect/buff/ravox_provocation, target_shifts)
	user.visible_message(span_boldwarning("[user] calls for a [name] against [target]!"), span_notice("Ravox sets us both upon His scales."))
	to_chat(target, span_userdanger("Ravox has weighed you against [user]!"))
	return TRUE

/datum/action/cooldown/spell/ravox/trial/glory
	name = "Trial of Glory"
	desc = "Set myself and my foe upon Ravox's scales and level our brawn. The stronger of us is brought down and the weaker brought up, in strength and constitution alike. Lasts 1.2 minutes. Both of us must be ready to fight.."
	fluff_desc = "There is no glory in felling a man who could never have felled you."
	weighed_stats = list(STATKEY_STR, STATKEY_CON)
	invocations = list("By Ravox, stand and face me!")

/datum/action/cooldown/spell/ravox/trial/wits
	name = "Trial of Wits"
	desc = "Set myself and my foe upon Ravox's scales and level our minds. The sharper of us is dulled and the duller sharpened, in intelligence and perception alike. Lasts 1.2 minutes. Both of us must be ready to fight.."
	fluff_desc = "A justicar who wins only because his foe was a fool has proven nothing at all."
	weighed_stats = list(STATKEY_INT, STATKEY_PER)
	invocations = list("By Ravox, match me in wit!")

/datum/action/cooldown/spell/ravox/trial_choice
	name = "Trial"
	desc = "Declare the measure by which Ravox will weigh me against my foes. Choose between the Trial of Glory (brawn) or the Trial of Wits (mind). This choice is made once and cannot be unmade."
	fluff_desc = "No duel pleases Him where one side was never in danger. Before He grants His judgement, He asks only which scale you would be set upon."
	button_icon_state = "provocation"
	sound = 'sound/magic/battletrance.ogg'
	glow_intensity = GLOW_INTENSITY_LOW
	click_to_activate = FALSE
	cast_range = SPELL_RANGE_ADJACENT
	self_cast_possible = TRUE
	primary_resource_cost = SPELLCOST_MIRACLE_MINOR
	secondary_resource_cost = SPELLCOST_MINOR_PROJECTILE
	invocation_type = INVOCATION_NONE
	charge_required = FALSE
	cooldown_time = 10 SECONDS
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z
	var/choosing_trial = FALSE

/datum/action/cooldown/spell/ravox/trial_choice/cast(atom/cast_on)
	if(choosing_trial)
		return FALSE
	var/mob/living/carbon/human/user = owner
	if(!istype(user) || !user.mind)
		return FALSE
	choosing_trial = TRUE
	var/choice = tgui_alert(user, "By which measure shall Ravox weigh you?", "DECLARE THE TRIAL", list("Trial of Glory", "Trial of Wits", "Cancel"))
	choosing_trial = FALSE
	if(choice != "Trial of Glory" && choice != "Trial of Wits")
		return FALSE
	if(QDELETED(user) || !user.mind)
		return FALSE
	. = ..()
	var/trial_spell_type
	switch(choice)
		if("Trial of Glory")
			trial_spell_type = /datum/action/cooldown/spell/ravox/trial/glory
		if("Trial of Wits")
			trial_spell_type = /datum/action/cooldown/spell/ravox/trial/wits
	if(!trial_spell_type)
		return FALSE
	user.mind.AddSpell(new trial_spell_type, user)
	user.mind.RemoveSpell(src)
	return TRUE

/atom/movable/screen/alert/status_effect/buff/ravox_provocation
	name = "Weighed by Ravox"
	desc = "Ravox has set me upon His scales against my foe. We have been brought toward parity."
	icon_state = "provocation"

/datum/status_effect/buff/ravox_provocation
	id = "ravox_provocation"
	status_type = STATUS_EFFECT_UNIQUE
	alert_type = /atom/movable/screen/alert/status_effect/buff/ravox_provocation
	duration = 1.2 MINUTES

/datum/status_effect/buff/ravox_provocation/on_creation(mob/living/new_owner, list/shifts)
	if(length(shifts))
		effectedstats = shifts.Copy()
	. = ..()

/datum/action/cooldown/spell/ravox/aegis
	name = "Justicar's Aegis"
	desc = "Conjure a Holy Aegis - a projected shield of divine energy designed to counter projectiles. Less effective against deliberate melee strikes, but excellent against ranged attacks. The shield vanishes when broken, when a new one is conjured, or after being left on the ground too long."
	button_icon_state = "aegis"
	sound = 'sound/magic/whiteflame.ogg'
	glow_intensity = GLOW_INTENSITY_MEDIUM
	click_to_activate = TRUE
	self_cast_possible = TRUE
	primary_resource_cost = SPELLCOST_MIRACLE
	secondary_resource_cost = SPELLCOST_CONJURE
	invocation_type = INVOCATION_SHOUT
	invocations = list("Ravox, grant me your bulwark!")
	charge_required = TRUE
	charge_time = 3 SECONDS
	hold_drain = 1
	charge_slowdown = CHARGING_SLOWDOWN_HEAVY
	charge_sound = 'sound/magic/charging.ogg'
	cooldown_time = 90 SECONDS
	ignore_armor_penalty = TRUE
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z
	var/obj/item/rogueweapon/shield/ravox_aegis/conjured_aegis

/datum/action/cooldown/spell/ravox/aegis/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/H = owner
	if(!istype(H))
		return FALSE
	if(H.get_num_arms() <= 0)
		to_chat(H, span_warning("I don't have any usable hands!"))
		return FALSE
	if(conjured_aegis && !QDELETED(conjured_aegis))
		conjured_aegis.visible_message(span_warning("[conjured_aegis] shimmers and fades away!"))
		qdel(conjured_aegis)
	var/obj/item/rogueweapon/shield/ravox_aegis/S = new(H.drop_location())
	S.linked_spell = src
	S.AddComponent(/datum/component/conjured_item, null, TRUE, H, src)
	if(!H.put_in_hands(S))
		qdel(S)
		to_chat(H, span_warning("I need a free hand to conjure the Aegis!"))
		return FALSE
	conjured_aegis = S
	H.visible_message(span_notice("[H] conjures a shimmering shield of divine energy!"))
	return TRUE

/datum/action/cooldown/spell/ravox/aegis/Destroy()
	if(conjured_aegis && !QDELETED(conjured_aegis))
		qdel(conjured_aegis)
	conjured_aegis = null
	return ..()

/obj/item/rogueweapon/shield/ravox_aegis
	name = "Justicar's Aegis"
	desc = "A projected shield of divine energy."
	icon = 'icons/roguetown/weapons/shields32.dmi'
	icon_state = "ravox_aegis"
	force = 5
	wdefense = 7
	coverage = 70
	max_integrity = 200
	special = null
	unenchantable = TRUE
	anvilrepair = /datum/skill/magic/holy
	sellprice = 0
	static_price = TRUE
	parrysound = list('sound/combat/parry/shield/magicshield (1).ogg', 'sound/combat/parry/shield/magicshield (2).ogg', 'sound/combat/parry/shield/magicshield (3).ogg')
	associated_skill = /datum/skill/magic/holy
	var/datum/action/cooldown/spell/ravox/aegis/linked_spell

/obj/item/rogueweapon/shield/ravox_aegis/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6, "sx" = -5, "sy" = -1, "nx" = 6, "ny" = -1, "wx" = 0, "wy" = -2, "ex" = 0, "ey" = -2, "northabove" = 0, "southabove" = 1, "eastabove" = 1, "westabove" = 0, "nturn" = 0, "sturn" = 0, "wturn" = 0, "eturn" = 0, "nflip" = 0, "sflip" = 0, "wflip" = 0, "eflip" = 0)
			if("onback")
				return list("shrink" = 0.6, "sx" = 1, "sy" = 4, "nx" = 1, "ny" = 2, "wx" = 3, "wy" = 3, "ex" = 0, "ey" = 2, "nturn" = 0, "sturn" = 0, "wturn" = 0, "eturn" = 0, "nflip" = 8, "sflip" = 0, "wflip" = 0, "eflip" = 0, "northabove" = 1, "southabove" = 0, "eastabove" = 0, "westabove" = 0)

/obj/item/rogueweapon/shield/ravox_aegis/Destroy()
	if(linked_spell && !QDELETED(linked_spell) && linked_spell.conjured_aegis == src)
		linked_spell.conjured_aegis = null
	linked_spell = null
	return ..()

/obj/item/rogueweapon/shield/ravox_aegis/obj_break(damage_flag)
	. = ..()
	if(!QDELETED(src))
		visible_message(span_warning("[src] shatters!"))
		playsound(get_turf(src), 'sound/magic/magic_nulled.ogg', 80)
		qdel(src)

/datum/action/cooldown/spell/ravox/withstand
	name = "Withstand"
	desc = "Regain balance and become immune to any form of stun for the next 10 seconds."
	button_icon_state = "withstand"
	sound = 'sound/magic/ravox_withstand.ogg'
	glow_intensity = GLOW_INTENSITY_LOW
	click_to_activate = FALSE
	cast_range = SPELL_RANGE_ADJACENT
	self_cast_possible = TRUE
	primary_resource_cost = SPELLCOST_MIRACLE
	secondary_resource_cost = SPELLCOST_CANTRIP
	invocation_type = INVOCATION_SHOUT
	invocations = list("I stand, by Ravox!")
	charge_required = FALSE
	cooldown_time = 1 MINUTES
	check_flags = AB_CHECK_CONSCIOUS
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z

/datum/action/cooldown/spell/ravox/withstand/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/user = owner
	if(!isliving(user))
		return FALSE
	var/skill = user.get_skill_level(/datum/skill/magic/holy)
	if(user.has_status_effect(/datum/status_effect/incapacitating/off_balanced))
		user.remove_status_effect(/datum/status_effect/incapacitating/off_balanced)
	if(skill >= 2 && !(user.mobility_flags & MOBILITY_STAND))
		user.SetUnconscious(0)
		user.SetSleeping(0)
		user.SetParalyzed(0)
		user.SetImmobilized(0)
		user.SetStun(0)
		user.SetKnockdown(0)
		user.set_resting(FALSE)
	user.apply_status_effect(/datum/status_effect/withstand)
	if(skill >= 3)
		user.apply_status_effect(/datum/status_effect/buff/order/onfeet)
	return TRUE

/atom/movable/screen/alert/status_effect/buff/withstand
	name = "Withstand"
	desc = "I hold fast for Ravox."
	icon_state = "withstand"

/datum/status_effect/withstand
	id = "withstand"
	status_type = STATUS_EFFECT_UNIQUE
	duration = 10 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/buff/withstand

/datum/status_effect/withstand/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_STUNIMMUNE, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/withstand/on_remove()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_STUNIMMUNE, TRAIT_STATUS_EFFECT(id))

/datum/action/cooldown/spell/ravox/persistence
	name = "Persistence"
	desc = "Harms Undead and encourages the livings wounds to close faster."
	button_icon_state = "persistence"
	sound = 'sound/magic/persistence.ogg'
	click_to_activate = TRUE
	cast_range = SPELL_RANGE_GROUND
	self_cast_possible = TRUE
	primary_resource_cost = SPELLCOST_MIRACLE
	secondary_resource_cost = SPELLCOST_UTILITY_BUFF
	invocation_type = INVOCATION_SHOUT
	invocations = list("Ravox deems your persistence worthy!")
	charge_required = FALSE
	cooldown_time = 30 SECONDS
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z

/datum/action/cooldown/spell/ravox/persistence/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/H = owner
	if(!istype(H) || !isliving(cast_on))
		return FALSE
	var/mob/living/target = cast_on
	if(target.mob_biotypes & MOB_UNDEAD)
		if(spell_guard_check(target, TRUE))
			target.visible_message(span_warning("[target] resists Ravox's judgment!"))
			return TRUE
		if(ishuman(target))
			var/mob/living/carbon/human/human_target = target
			var/datum/physiology/phy = human_target.physiology
			phy.bleed_mod *= 1.5
			phy.pain_mod *= 1.5
			addtimer(CALLBACK(src, PROC_REF(restore_modifiers), phy), 19 SECONDS)
			human_target.visible_message(span_danger("[target]'s wounds become inflamed as their vitality is sapped away!"), span_userdanger("Ravox inflames my wounds and weakens my body!"))
			return TRUE
		return FALSE
	target.visible_message(span_info("Warmth radiates from [target] as their wounds seal over!"), span_notice("The pain from my wounds fade as warmth radiates from my soul!"))
	var/situational_bonus = 0.25
	for(var/obj/effect/decal/cleanable/blood/O in oview(5, target))
		situational_bonus = min(situational_bonus + 0.015, 1)
	if(situational_bonus > 0.25)
		to_chat(owner, "Channeling Ravox's power is easier in these conditions!")
	if(iscarbon(target))
		var/mob/living/carbon/C = target
		var/obj/item/bodypart/affecting = C.get_bodypart(check_zone(owner.zone_selected))
		if(affecting)
			for(var/datum/wound/bleeder in affecting.wounds)
				bleeder.woundpain = max(bleeder.sewn_woundpain, bleeder.woundpain * 0.25)
				if(!isnull(bleeder.clotting_threshold) && bleeder.bleed_rate > bleeder.clotting_threshold)
					var/difference = bleeder.bleed_rate - bleeder.clotting_threshold
					bleeder.set_bleed_rate(max(bleeder.clotting_threshold, bleeder.bleed_rate - difference * situational_bonus))
	else if(HAS_TRAIT(target, TRAIT_SIMPLE_WOUNDS))
		for(var/datum/wound/bleeder in target.simple_wounds)
			bleeder.woundpain = max(bleeder.sewn_woundpain, bleeder.woundpain * 0.25)
			if(!isnull(bleeder.clotting_threshold) && bleeder.bleed_rate > bleeder.clotting_threshold)
				var/difference = bleeder.bleed_rate - bleeder.clotting_threshold
				bleeder.set_bleed_rate(max(bleeder.clotting_threshold, bleeder.bleed_rate - difference * situational_bonus))
	return TRUE

/datum/action/cooldown/spell/ravox/persistence/proc/restore_modifiers(datum/physiology/physiology)
	if(!physiology)
		return
	physiology.bleed_mod /= 1.5
	physiology.pain_mod /= 1.5

/datum/action/cooldown/spell/ravox/battlecry
	name = "Call to Arms"
	desc = "Grants you and all allies nearby a buff to their strength, willpower, and constitution while taking away willpower and constitution from ascendant worshippers."
	fluff_desc = "A yell rings out across the battlefield! Your sergeant bellows a final order before they're claimed by Necra's grasp - leave none standing before the might of Ravox! So long as you draw breath, there shall be no defeat."
	button_icon_state = "call_to_arms"
	sound = 'sound/magic/battle_cry.ogg'
	click_to_activate = FALSE
	cast_range = SPELL_RANGE_AURA
	primary_resource_cost = SPELLCOST_MIRACLE_MAJOR - 10
	secondary_resource_cost = SPELLCOST_UTILITY_BUFF
	invocation_type = INVOCATION_SHOUT
	invocations = list("By Ravox, stand and fight!")
	charge_required = TRUE
	charge_time = 1 SECONDS
	charge_slowdown = 1
	charge_swingdelay_type = SWINGDELAY_PENALTY
	cooldown_time = 5 MINUTES
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z

/datum/action/cooldown/spell/ravox/battlecry/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/H = owner
	if(!istype(H))
		return FALSE
	for(var/mob/living/carbon/target in view(cast_range, get_turf(owner)))
		if(istype(target.patron, /datum/patron/inhumen))
			target.apply_status_effect(/datum/status_effect/debuff/call_to_arms)
			continue
		if(istype(target.patron, /datum/patron/old_god))
			to_chat(target, span_danger("You feel a hot-wave wash over you, leaving as quickly as it came.."))
			continue
		if(!owner.faction_check_mob(target) || (target.mob_biotypes & MOB_UNDEAD))
			continue
		target.apply_status_effect(/datum/status_effect/buff/call_to_arms)
	return TRUE

/datum/action/cooldown/spell/ravox/challenge
	name = "Challenge"
	desc = "Bring an opponent with you to Ravoxian Trial. Engage in 3 minute combat."
	button_icon_state = "ravoxchallenge"
	sound = 'sound/magic/battletrance.ogg'
	click_to_activate = TRUE
	cast_range = SPELL_RANGE_AURA
	self_cast_possible = FALSE
	primary_resource_cost = SPELLCOST_MIRACLE_LEGENDARY
	secondary_resource_cost = SPELLCOST_UTILITY_BUFF
	invocation_type = INVOCATION_SHOUT
	invocations = list("By Ravox, I challenge you!!")
	charge_required = TRUE
	charge_time = 3 SECONDS
	hold_drain = 0
	charge_slowdown = CHARGING_SLOWDOWN_MEDIUM
	charge_sound = 'sound/magic/holycharging.ogg'
	cooldown_time = 10 MINUTES
	spell_flags = SPELL_PSYDON
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z | SPELL_REQUIRES_CMODE | SPELL_REQUIRES_TARGET_CMODE

/datum/action/cooldown/spell/ravox/challenge/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/user = owner
	if(!istype(user))
		return FALSE
	var/area/rogue/indoors/ravoxarena/thearena = GLOB.areas_by_type[/area/rogue/indoors/ravoxarena]
	if(!thearena)
		to_chat(user, span_warning("Ravox's arena cannot be reached."))
		return FALSE
	if(length(GLOB.arenafolks) >= 2)
		to_chat(user, span_italics("The arena is not yet ready for the next trial! Wait your turn!"))
		return FALSE
	if(!istype(cast_on, /mob/living/carbon))
		return FALSE
	var/mob/living/carbon/target = cast_on
	if(user.z != target.z || target == user)
		return FALSE
	if(!target.mind)
		to_chat(user, span_warning("[target] is not worthy of a duel!"))
		return FALSE
	if((target.stat > CONSCIOUS) || !(target.mobility_flags & MOBILITY_STAND) || !(target.mobility_flags & MOBILITY_MOVE) || HAS_TRAIT(target, TRAIT_PACIFISM) || target.handcuffed || target.legcuffed)
		to_chat(user, span_warning("[target] is in no shape to accept the duel!"))
		return FALSE
	var/turf/challengerspawnpoint
	var/turf/challengedspawnpoint
	for(var/obj/structure/fluff/ravox/challenger/aflag in thearena)
		challengerspawnpoint = get_turf(aflag)
	for(var/obj/structure/fluff/ravox/challenged/bflag in thearena)
		challengedspawnpoint = get_turf(bflag)
	if(!challengerspawnpoint || !challengedspawnpoint)
		to_chat(user, span_warning("The arena's trial markers are missing."))
		return FALSE
	var/originalcmodeuser = user.cmode_music
	var/originalcmodetarget = target.cmode_music
	var/turf/storedchallengerturf = get_turf(user)
	var/turf/storedchallengedturf = get_turf(target)
	do_teleport(user, challengerspawnpoint)
	do_teleport(target, challengedspawnpoint)
	GLOB.arenafolks += user
	GLOB.arenafolks += target
	storedchallengerturf.visible_message(span_cult("[user] calls upon the Ravoxian rite of Trial! [target] and [user] are brought to Trial!"))
	new /obj/structure/fluff/ravox/challenger/recall(storedchallengerturf)
	new /obj/structure/fluff/ravox/challenged/recall(storedchallengedturf)
	to_chat(user, span_userdanger("THE TRIAL IS CALLED, IMPRESS US, PROSECUTOR!!"))
	to_chat(target, span_userdanger("A TRIAL OF RAVOX BEGINS. IMPRESS US, DEFENDANT!!"))
	user.cmode_change('sound/music/ravoxarena.ogg')
	target.cmode_change('sound/music/ravoxarena.ogg')
	addtimer(CALLBACK(user, GLOBAL_PROC_REF(do_teleport), user, storedchallengerturf), 3 MINUTES)
	addtimer(CALLBACK(target, GLOBAL_PROC_REF(do_teleport), target, storedchallengedturf), 3 MINUTES)
	addtimer(CALLBACK(user, TYPE_PROC_REF(/mob, cmode_change), originalcmodeuser), 3 MINUTES)
	addtimer(CALLBACK(target, TYPE_PROC_REF(/mob, cmode_change), originalcmodetarget), 3 MINUTES)
	addtimer(CALLBACK(thearena, TYPE_PROC_REF(/area/rogue/indoors/ravoxarena, cleanthearena), storedchallengedturf), 3 MINUTES)
	return TRUE
