#define BODYTEMP_EQUILIBRIUM 315

// Kelvin per second (10 K per minute)
#define TEMP_RECOVERY_RATE (10.0 / 60.0)
/mob/living/carbon/Life(seconds, times_fired)
	set invisibility = 0

	if(notransform)
		return
	if(isnull(loc))
		return

	. = ..()

	if(times_fired % 2 == 0) // every 2nd (other) tick, update damage hud.
		if(damageoverlaytemp)
			damageoverlaytemp = 0
			update_damage_hud()
	if(!client) // Clientless? Handle organs and wounds every THIRD tick. (carbon AI as well, we'll see how this goes.)
		if(times_fired % 3 == 0)
			handle_organs()
			handle_wounds()
			handle_blood()
	else
		handle_organs()
		handle_blood()
		handle_wounds()

	//Funny thing here, however. If they ARE skullcracked, we throw them a bone. In direct opposition to the above.
	//Passive heals until they get out of skullcrack state. Just so they're not perma skullcracked without doctors.
	//You can still break legs and the like without it passive healing. Do that instead.
	if(HAS_TRAIT(src, TRAIT_PARALYSIS))
		var/list/wounds = get_wounds()
		if(wounds.len > 0)
			heal_wounds(0.3, list(/datum/wound/fracture/head, /datum/wound/fracture/head/brain, /datum/wound/fracture/neck))

	handle_embedded_objects()
	handle_roguebreath()
	var/bprv = handle_bodyparts()
	if(bprv & BODYPART_LIFE_UPDATE_HEALTH)
		update_stamina() //needs to go before updatehealth to remove stamcrit
		updatehealth()
	if (times_fired % 3 == 0) // every 3rd tick, fire stress handler. it isn't time-critical, so we don't particularly need it to go EVERY tick
		update_stress()
	handle_nausea()

	handle_sleep()

	if(HAS_TRAIT(src, TRAIT_IN_FRENZY))
		handle_automated_frenzy()

	if(stat != DEAD)
		return 1

/mob/living/carbon/DeadLife()
	set invisibility = 0

	if(notransform)
		return

	. = ..()
	if (QDELETED(src))
		return
	handle_wounds()
	handle_embedded_objects()
	handle_blood()

	check_cremation()

/mob/living/carbon/handle_random_events()//BP/WOUND BASED PAIN
	//Being sundered will shut off no_pain trait, until the sunder flames wear off.
	if(HAS_TRAIT(src, TRAIT_NOPAIN) && \
		!has_status_effect(/datum/status_effect/fire_handler/fire_stacks/sunder) && \
		!has_status_effect(/datum/status_effect/fire_handler/fire_stacks/sunder/blessed))
		return
	if(!stat)
		var/pain_threshold = HAS_TRAIT(src, TRAIT_ADRENALINE_RUSH) ? ((STAWIL + 5) * 10) : (STAWIL * 10)
		if(has_flaw(/datum/charflaw/addiction/masochist)) // Masochists handle pain better by about 1 endurance point
			pain_threshold += 10
		if(has_status_effect(/datum/status_effect/buff/battle_cry))
			pain_threshold += 10
		var/painpercent = get_complex_pain() / pain_threshold
		painpercent = painpercent * 100

		if(world.time > mob_timers["painstun"])
			mob_timers["painstun"] = world.time + 100
			var/probby = 40 - (STAWIL * 2)
			probby = max(probby, 10)
			if(lying || IsKnockdown())
				if(prob(3) && (painpercent >= 80) )
					emote("painmoan")
			else
				if(painpercent >= 100)
					if(HAS_TRAIT(src, TRAIT_PSYDONIAN_GRIT) || STAWIL >= 15)
						if(prob(25)) // PSYDONIC WEIGHTED COINFLIP. TWEAK THIS AS THOU WILT. DON'T LET THEM BE BROKEN, PSYDON WILLING. THROW WILL-MAXXERS A BONE, TOO.
							Immobilize(15) // EAT A MICROSTUN. YOU'RE AVOIDING A PAINCRIT.
							if(HAS_TRAIT(src, TRAIT_PSYDONIAN_GRIT))
								visible_message(span_info("[src] audibly grits their teeth. ENDURING through their pain."), span_info("Through my faith in HIM, I ENDURE."))
							else
								visible_message(span_info("[src] trembled for a moment, but they remain stood."), span_info("My strong will keeps me upright."))
							stuttering += 5
							emote("painmoan")
							return
					if(prob(probby) && !HAS_TRAIT(src, TRAIT_NOPAINSTUN) && !has_status_effect(/datum/status_effect/buff/psyhealing))
						paincrit()
						mob_timers["painstun"] = world.time + 160
					if(prob(probby) && HAS_TRAIT(src, TRAIT_NOPAINSTUN) && (has_status_effect(/datum/status_effect/fire_handler/fire_stacks/sunder) || has_status_effect(/datum/status_effect/fire_handler/fire_stacks/sunder/blessed)))
						Immobilize(10)
						emote("painscream")
						to_chat(src, span_userdanger("THE SACRED FLAMES, I FEEL PAIN AGAIN!"))
						stuttering += 5
						cultslurring += 10 //To indicate this isn't a natural kind of agony
						addtimer(CALLBACK(src, PROC_REF(Stun), 110), 10)
						addtimer(CALLBACK(src, PROC_REF(Knockdown), 110), 10)
						mob_timers["painstun"] = world.time + 160
					else
						emote("painmoan")
						stuttering += 5
				else
					if(painpercent >= 80)
						if(probby)
							emote("painmoan")

		if(painpercent >= 100)
			add_stress(/datum/stressevent/painmax)

/mob/living/carbon/proc/paincrit()
	Immobilize(10)
	emote("paincrit", forced = TRUE)
	stuttering += 5
	addtimer(CALLBACK(src, PROC_REF(Stun), 110), 10)
	addtimer(CALLBACK(src, PROC_REF(Knockdown), 110), 10)

// Odds of not getting painstunned by your limbs getting ripped off.
// Scales linearly off WIL and CON. Intentionally harsh, this is supposed to be cinematic both ways.
// 10 CON 10 WIL has 20 percent to avoid paincrit, 15 CON 15 WIL has 40 percent exactly.
/mob/living/carbon/proc/get_delimb_survival_chance()
	var/con_wil = STACON + STAWIL
	var/base_chance = (con_wil - 10) * 2
	// Psydonian grit gives you a flat twenty percent extra to resist limbcrit.
	// If you succeed the roll with psydonian grit you get a protagonist moment with an adrenaline rush and some cool flavor text.
	if(HAS_TRAIT(src, TRAIT_PSYDONIAN_GRIT))
		base_chance += 20
	return max(base_chance, 0)

/mob/living/carbon/proc/delimb_pain()
	if(!client)
		return
	if(stat)
		return
	if(HAS_TRAIT(src, TRAIT_NOPAIN)) // You don't feel shit.
		return
	if(HAS_TRAIT(src, TRAIT_NUMBED_LIMBS))
		return
	var/survived = HAS_TRAIT(src, TRAIT_NOPAINSTUN) ? TRUE : prob(get_delimb_survival_chance()) // NOPAINSTUN guys simply always succeed the roll.
	if(!survived)
		paincrit()
		return
	if(HAS_TRAIT(src, TRAIT_PSYDONIAN_GRIT))
		emote("warcry", forced = TRUE)
		var/hiswill = pick(
			"THROUGH HIM, I ENDURE!!",
			"THE BELLS TOLL MY NAME, BUT I CAN STILL FIGHT!!",
			"ENDURE!!",
			"IF I AM TO FALL, THEN THEY SHALL FALL WITH ME!!",
		)
		visible_message(span_reallybig(span_danger("[src] ROARS through the pain, teeth bared in defiant fury!")), span_extremelybig(span_userdanger(hiswill)))
		playsound(src, 'sound/magic/PSYDONE.ogg', 100, FALSE)
		playsound(src, 'sound/combat/clash_struck.ogg', 100) // Kino
		var/datum/status_effect/buff/adrenaline_rush/rush = apply_status_effect(/datum/status_effect/buff/adrenaline_rush)
		if(rush) // These are actually enough to kinda stabilize you, but let's be real you're probably not winning.
			rush.duration += 4 SECONDS
		var/datum/status_effect/buff/psyhealing/stirring = apply_status_effect(/datum/status_effect/buff/psyhealing, 3)
		if(stirring)
			stirring.duration += 4 SECONDS
	else
		emote("painscream", forced = TRUE)
		visible_message(span_danger("[src] staggers back from the shock, but holds fast with fire in their eyes!"), span_reallybig(span_danger("I can still fight!")))
		if(STAWIL > 14)
			apply_status_effect(/datum/status_effect/buff/adrenaline_rush)

/mob/living/carbon/proc/handle_roguebreath()
	return

/mob/living/carbon/human/handle_roguebreath()
	..()
	if(HAS_TRAIT(src, TRAIT_NOBREATH))
		return TRUE
	if(HAS_TRAIT(src, TRAIT_HOLDBREATH))
		adjustOxyLoss(5)
	if(istype(loc, /obj/structure/closet/dirthole))
		adjustOxyLoss(5)
	if(istype(loc, /obj/structure/closet/burial_shroud))
		var/obj/O = loc
		if(istype(O.loc, /obj/structure/closet/dirthole))
			adjustOxyLoss(10)
	if(isopenturf(loc))
		var/turf/open/T = loc
		if(reagents && T.pollution)
			T.pollution.breathe_act(src)
			if(next_smell <= world.time)
				next_smell = world.time + 30 SECONDS
				T.pollution.smell_act(src)

/mob/living/proc/handle_inwater()
	extinguish_mob()

/mob/living/carbon/handle_inwater(turf/onturf, extinguish = TRUE, force_drown = FALSE)
	..()
	if(!(mobility_flags & MOBILITY_STAND) || force_drown)
		if (HAS_TRAIT(src, TRAIT_NOBREATH) || HAS_TRAIT(src, TRAIT_WATERBREATHING) || HAS_TRAIT(src, TRAIT_HOLDBREATH))
			return TRUE
		if(stat == DEAD && client)
			record_round_statistic(STATS_PEOPLE_DROWNED)
		var/drown_damage = has_world_trait(/datum/world_trait/abyssor_rage) ? 10 : 5
		adjustOxyLoss(drown_damage)
		emote("drown")

/mob/living/carbon/human/handle_inwater(turf/onturf, extinguish = TRUE, force_drown = FALSE)
	. = ..()
	if(istype(onturf, /turf/open/water/bath))
		if(!wear_armor && !wear_shirt && !wear_pants)
			add_stress(/datum/stressevent/bathwater)

/mob/living/carbon/human/handle_inwater(turf/onturf, extinguish = TRUE, force_drown = FALSE)
	. = ..()
	if(istype(onturf, /turf/open/water/sewer) && !HAS_TRAIT(src, TRAIT_NOSTINK))
		if(!HAS_TRAIT(src, TRAIT_HOLDBREATH))
			add_stress(/datum/stressevent/sewertouched)

/mob/living/carbon/proc/get_complex_pain()
	. = 0
	var/has_adrenaline = HAS_TRAIT(src, TRAIT_ADRENALINE_RUSH)
	for(var/obj/item/bodypart/limb as anything in bodyparts)
		if(limb.status == BODYPART_ROBOTIC || limb.skeletonized && !has_status_effect(/datum/status_effect/fire_handler/fire_stacks/sunder) && !has_status_effect(/datum/status_effect/fire_handler/fire_stacks/sunder/blessed))
			continue //If we're not sundered, skeletonised limbs do not hurt.
		var/bodypart_pain = ((limb.brute_dam + limb.burn_dam) / limb.max_damage) * limb.max_pain_damage
		for(var/datum/wound/wound in limb.wounds)
			bodypart_pain += wound.woundpain
		bodypart_pain = min(bodypart_pain, limb.max_pain_damage)
		if(has_adrenaline)
			bodypart_pain *= 0.5
		. += bodypart_pain
	. += chem_pain

/mob/living/carbon/human/get_complex_pain()
	. = ..()
	if(physiology)
		. *= physiology.pain_mod

///////////////
// BREATHING //
///////////////

/mob/living/carbon/proc/has_smoke_protection()
	if(HAS_TRAIT(src, TRAIT_NOBREATH))
		return TRUE
	return FALSE

/mob/living/carbon/proc/handle_bodyparts()
	var/stam_regen = stam_regen_start_time <= world.time
	if(stam_regen && stam_paralyzed)
		. |= BODYPART_LIFE_UPDATE_HEALTH
	for(var/obj/item/bodypart/BP as anything in bodyparts)
		if(!BP.needs_processing)
			continue
		. |= BP.on_life(stam_regen)

/mob/living/carbon/proc/handle_organs()
	if(stat != DEAD)
		for(var/obj/item/organ/O as anything in internal_organs)
			O.on_life()
	else
		for(var/obj/item/organ/O as anything in internal_organs)
			O.on_death()

/mob/living/carbon/handle_embedded_objects()
	for(var/obj/item/bodypart/bodypart as anything in bodyparts)
		for(var/obj/item/embedded as anything in bodypart.embedded_objects)
			if(embedded.item_flags & SURGICAL_TOOL)
				if(prob(2))
					to_chat(src, span_danger("[embedded] in my [bodypart.name] hurts!"))
				continue // surgical tools embedded as part of an ongoing operation shouldn't tick damage, This makes surgery hellish to do.
			if(embedded.on_embed_life(src, bodypart))
				continue

			if(prob(embedded.embedding.embedded_pain_chance))
				bodypart.receive_damage(embedded.w_class*embedded.embedding.embedded_pain_multiplier)
				to_chat(src, span_danger("[embedded] in my [bodypart.name] hurts!"))

			if(prob(embedded.embedding.embedded_fall_chance))
				bodypart.receive_damage(embedded.w_class*embedded.embedding.embedded_fall_pain_multiplier)
				bodypart.remove_embedded_object(embedded)
				to_chat(src,span_danger("[embedded] falls out of my [bodypart.name]!"))

/*
Alcohol Poisoning Chart
Note that all higher effects of alcohol poisoning will inherit effects for smaller amounts (i.e. light poisoning inherts from slight poisoning)
In addition, severe effects won't always trigger unless the drink is poisonously strong
All effects don't start immediately, but rather get worse over time; the rate is affected by the imbiber's alcohol tolerance

0: Non-alcoholic
1-10: Barely classifiable as alcohol - occassional slurring
11-20: Slight alcohol content - slurring
21-30: Below average - imbiber begins to look slightly drunk
31-40: Just below average - no unique effects
41-50: Average - mild disorientation, imbiber begins to look drunk
51-60: Just above average - disorientation, vomiting, imbiber begins to look heavily drunk
61-70: Above average - small chance of blurry vision, imbiber begins to look smashed
71-80: High alcohol content - blurry vision, imbiber completely shitfaced
81-90: Extremely high alcohol content - light brain damage, passing out
91-100: Dangerously toxic - swift death
*/
#define BALLMER_POINTS 5
GLOBAL_LIST_INIT(ballmer_good_msg, list("Hey guys, what if we rolled out a bluespace wiring system so mice can't destroy the powergrid anymore?",
										"Hear me out here. What if, and this is just a theory, we made R&D controllable from our PDAs?",
										"I'm thinking we should roll out a git repository for our research under the AGPLv3 license so that we can share it among the other stations freely.",
										"I dunno about you guys, but IDs and PDAs being separate is clunky as fuck. Maybe we should merge them into a chip in our arms? That way they can't be stolen easily.",
										"Why the fuck aren't we just making every pair of shoes into galoshes? We have the technology."))
GLOBAL_LIST_INIT(ballmer_windows_me_msg, list("Yo man, what if, we like, uh, put a webserver that's automatically turned on with default admin passwords into every PDA?",
												"So like, you know how we separate our codebase from the master copy that runs on our consumer boxes? What if we merged the two and undid the separation between codebase and server?",
												"Dude, radical idea: H.O.N.K mechs but with no bananium required.",
												"Best idea ever: Disposal pipes instead of hallways.",
												"We should store bank records in a webscale datastore, like /dev/null.",
												"You ever wonder if /dev/null supports sharding?",
												"Do you know who ate all the donuts?",
												"What if we use a language that was written on a napkin and created over 1 weekend for all of our servers?"))

//this updates all special effects: stun, sleeping, knockdown, druggy, stuttering, etc..
/mob/living/carbon/handle_status_effects()
	..()

	var/restingpwr = 1 + 4 * resting

	//Dizziness
	if(dizziness)
		var/client/C = client
		var/pixel_x_diff = 0
		var/pixel_y_diff = 0
		var/temp
		var/saved_dizz = dizziness
		if(C)
			var/oldsrc = src
			var/amplitude = dizziness*(sin(dizziness * world.time) + 1) // This shit is annoying at high strength
			src = null
			spawn(0)
				if(C)
					temp = amplitude * sin(saved_dizz * world.time)
					pixel_x_diff += temp
					C.pixel_x += temp
					temp = amplitude * cos(saved_dizz * world.time)
					pixel_y_diff += temp
					C.pixel_y += temp
					sleep(3)
					if(C)
						temp = amplitude * sin(saved_dizz * world.time)
						pixel_x_diff += temp
						C.pixel_x += temp
						temp = amplitude * cos(saved_dizz * world.time)
						pixel_y_diff += temp
						C.pixel_y += temp
					sleep(3)
					if(C)
						C.pixel_x -= pixel_x_diff
						C.pixel_y -= pixel_y_diff
			src = oldsrc
		dizziness = max(dizziness - restingpwr, 0)

	if(drowsyness)
		drowsyness = max(drowsyness - restingpwr, 0)
		blur_eyes(2)
		if(drowsyness >= 100)
			Sleeping(300)

	//Jitteriness
	if(jitteriness)
		do_jitter_animation(jitteriness)
		jitteriness = max(jitteriness - restingpwr, 0)

	if(stuttering)
		stuttering = max(stuttering-1, 0)

	if(slurring)
		slurring = max(slurring-1,0)

	if(cultslurring)
		cultslurring = max(cultslurring-1, 0)

	if(silent)
		silent = max(silent-1, 0)

	if(druggy)
		adjust_drugginess(-1)

	if(hallucination)
		handle_hallucinations()

	if(drunkenness)
		drunkenness = max(drunkenness - (drunkenness * 0.04) - 0.01, 0)
		if(drunkenness >= 3)
			if(prob(3))
				slurring += 2
			jitteriness = max(jitteriness - 3, 0)
			apply_status_effect(/datum/status_effect/buff/drunk)
			add_stress(/datum/stressevent/drunk)
		else
			remove_stress(/datum/stressevent/drunk)
		if(drunkenness >= 8.5) // Roughly 2 cups
			if(has_flaw(/datum/charflaw/addiction/alcoholic))
				sate_addiction(/datum/charflaw/addiction/alcoholic)
		if(drunkenness >= 11 && slurring < 5)
			slurring += 1.2

		if(drunkenness >= 41)
			if(prob(25))
				confused += 2
			Dizzy(10)

		if(drunkenness >= 51)
			adjustToxLoss(1)
			if(prob(3))
				confused += 15
				vomit() // vomiting clears toxloss, consider this a blessing
			Dizzy(25)

		if(drunkenness >= 61)
			adjustToxLoss(1)
			if(prob(50))
				blur_eyes(5)

		if(drunkenness >= 71)
			adjustToxLoss(1)
			if(prob(10))
				blur_eyes(5)

		if(drunkenness >= 81)
			adjustToxLoss(3)
			if(prob(5) && !stat)
				to_chat(src, span_warning("Maybe I should lie down for a bit..."))

		if(drunkenness >= 91)
			adjustToxLoss(5)
//			adjustOrganLoss(ORGAN_SLOT_BRAIN, 0.4)
			if(prob(20) && !stat)
				to_chat(src, span_warning("Just a quick nap..."))
				Sleeping(900)

		if(drunkenness >= 101)
			adjustToxLoss(5) //Let's be honest you shouldn't be alive by now

//WE HANDLE SUNDERSTACKS HERE
	if(sunder_stacks)
		sunder_stacks = max(sunder_stacks - 1, 0) //Takes a bit to shrug off

		apply_status_effect(/datum/status_effect/debuff/sunder_stacks) //You survived an EXTREMELY lethal blow, you might want to keep back for now

		if(sunder_stacks >= 21)
			if(cultslurring < 5) //Fucks up our ability to talk, completely until we're below 20 stacks
				cultslurring += 1.2

		if(sunder_stacks >= 31)
			adjustBruteLoss(1)
			if(prob(3)) //3% chance of blood vomiting
				vomit(blood = TRUE, stun = FALSE) // vomiting blood, because you are actually pretty fucked up sire.
				Dizzy(5) //Tiny bit of Dizzy

		if(sunder_stacks >= 41) //At this point you've taken (2) blows (or are a vampire) or more and shouldn't be escaping death this easily.
			adjustBruteLoss(1)
			if(prob(12)) //12% chance to have random movement + stun + dizziness
				confused += 8
				vomit(blood = TRUE, stun = FALSE) // vomiting blood, because you are actually pretty fucked up sire.
				Dizzy(5)

		if(sunder_stacks >= 101) //We are beyond the point of lethal, somehow. This will cripple you severely.
			adjustBruteLoss(1)
			if(prob(50))
				blur_eyes(5)
				Knockdown(5) //can't stand at all hardly, mortality almost forced upon a form that cannot sustain it.
			Dizzy(25)//You are completely fucked up at this point, any more stacks of SUNDER and you're DEAD.

//used in human and monkey handle_environment()
//Temperature system design note:
//Unlike standard SS13, We don't want a 'realistic' homeostasis. Ideally we will have 5 main 'states' of temperature that are hit and have effects.
//These states should linger long enough that players will want to effect their temperature through means that aren't simply waiting around somewhere.
/mob/living/carbon/proc/natural_bodytemperature_stabilization()
	var/delta = BODYTEMP_EQUILIBRIUM - bodytemperature
	if(delta == 0)
		return 0

	var/abs_temp = bodytemperature
	var/rate

	if(abs_temp < 300)
		rate = TEMP_RECOVERY_RATE
	else if(abs_temp > 330)
		rate = TEMP_RECOVERY_RATE
	else
		rate = TEMP_RECOVERY_RATE * 0.2

	// Convert to per-call adjustment
	var/seconds = world.tick_lag / 10
	var/max_change = rate * seconds

	return clamp(delta, -max_change, max_change)
/////////
//LIVER//
/////////

/mob/living/carbon/proc/undergoing_liver_failure()
	var/obj/item/organ/liver/liver = getorganslot(ORGAN_SLOT_LIVER)
	if(liver && (liver.organ_flags & ORGAN_FAILING))
		return TRUE

/mob/living/carbon/proc/liver_failure()
	reagents.end_metabolization(src, keep_liverless = TRUE) // Stops trait-based effects on reagents, to prevent permanent buffs
	reagents.metabolize(src, can_overdose = FALSE, liverless = TRUE)

	if(HAS_TRAIT(src, TRAIT_STABLELIVER) || HAS_TRAIT(src, TRAIT_NOMETABOLISM))
		return

	adjustToxLoss(4, TRUE,  TRUE)

/////////////
//CREMATION//
/////////////
/mob/living/carbon/proc/check_cremation()
	//Only cremate while actively on fire
	if(!on_fire)
		return

	if(stat != DEAD)
		return

	//Only starts when the chest has taken full damage
	var/obj/item/bodypart/chest = get_bodypart(BODY_ZONE_CHEST)
	if(!(chest.get_damage() >= chest.max_damage))
		return

	//Burn off limbs one by one
	var/obj/item/bodypart/limb
	var/list/limb_list = list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
	var/still_has_limbs = FALSE
	var/should_update_body = FALSE
	for(var/zone in limb_list)
		limb = get_bodypart(zone)
		if(limb && !limb.skeletonized)
			still_has_limbs = TRUE
			if(limb.get_damage() >= limb.max_damage)
				limb.cremation_progress += rand(2,5)
				if(dna && dna.species && !(NOBLOOD in dna.species.species_traits))
					adjust_blood_volume(-10)
				if(limb.cremation_progress >= 50)
					if(limb.status == BODYPART_ORGANIC) //Non-organic limbs don't burn
						limb.skeletonize()
						should_update_body = TRUE
//						limb.drop_limb()
//						limb.visible_message(span_warning("[src]'s [limb.name] crumbles into ash!"))
//						qdel(limb)
//					else
//						limb.drop_limb()
//						limb.visible_message(span_warning("[src]'s [limb.name] detaches from [p_their()] body!"))
	if(still_has_limbs)
		return

	//Burn the head last
	var/obj/item/bodypart/head = get_bodypart(BODY_ZONE_HEAD)
	if(head && !head.skeletonized)
		if(head.get_damage() >= head.max_damage)
			head.cremation_progress += 999
			if(head.cremation_progress >= 20)
				if(head.status == BODYPART_ORGANIC) //Non-organic limbs don't burn
					head.skeletonize()
					should_update_body = TRUE
//					head.drop_limb()
//					head.visible_message(span_warning("[src]'s head crumbles into ash!"))
//					qdel(head)
//				else
//					head.drop_limb()
//					head.visible_message(span_warning("[src]'s head detaches from [p_their()] body!"))
		return

	//Nothing left: dust the body, drop the items (if they're flammable they'll burn on their own)
	if(chest && !chest.skeletonized)
		if(chest.get_damage() >= chest.max_damage)
			chest.cremation_progress += 999
			if(chest.cremation_progress >= 19)
		//		visible_message(span_warning("[src]'s body crumbles into a pile of ash!"))
		//		dust(TRUE, TRUE)
				chest.skeletonized = TRUE
				if(ishuman(src))
					var/mob/living/carbon/human/H = src
					qdel(H.underwear)
				should_update_body = TRUE
				if(dna && dna.species)
					if(dna && dna.species && !(NOBLOOD in dna.species.species_traits))
						set_blood_volume(0)
					dna.species.species_traits |= NOBLOOD

	if(should_update_body)
		update_body()

/////////////////////////////////////
//MONKEYS WITH TOO MUCH CHOLOESTROL//
/////////////////////////////////////

/mob/living/carbon/proc/can_heartattack()
	if(!needs_heart())
		return FALSE
	var/obj/item/organ/heart/heart = getorganslot(ORGAN_SLOT_HEART)
	if(!heart || (heart.organ_flags & ORGAN_SYNTHETIC))
		return FALSE
	return TRUE

/mob/living/carbon/proc/needs_heart()
	if(HAS_TRAIT(src, TRAIT_STABLEHEART))
		return FALSE
	if(dna && dna.species && (NOBLOOD in dna.species.species_traits)) //not all carbons have species!
		return FALSE
	return TRUE

/*
 * The mob is having a heart attack
 *
 * NOTE: this is true if the mob has no heart and needs one, which can be suprising,
 * you are meant to use it in combination with can_heartattack for heart attack
 * related situations (i.e not just cardiac arrest)
 */
/mob/living/carbon/proc/undergoing_cardiac_arrest()
	var/obj/item/organ/heart/heart = getorganslot(ORGAN_SLOT_HEART)
	if(istype(heart) && heart.beating)
		return FALSE
	else if(!needs_heart())
		return FALSE
	return TRUE

/mob/living/carbon/proc/set_heartattack(status)
	if(!can_heartattack())
		return FALSE

	var/obj/item/organ/heart/heart = getorganslot(ORGAN_SLOT_HEART)
	if(!istype(heart))
		return

	heart.beating = !status

/// Handles sleep. Mobs with no_sleep trait cannot sleep.
/*
*	The mob tries to go to sleep or IS sleeping
*
*	Accounts for...
*	TRAIT_NOSLEEP
*	CANT_SLEEP_IN
*	Hunger and Hydration.
*/

/mob/living/carbon/proc/handle_sleep()
	if (!client) // not really relevant to NPCs at the moment
		return

	if(HAS_TRAIT(src, TRAIT_NOSLEEP))
		if(!(mobility_flags & MOBILITY_STAND))
			energy_add(5)
		if(mind?.has_antag_datum(/datum/antagonist/vampire))
			if(!(mobility_flags & MOBILITY_STAND))
				energy_add(10)
			energy_add(4)
		return
	//Healing while sleeping in a bed
	if(IsSleeping())
		SEND_SIGNAL(src, COMSIG_CARBON_HANDLE_SLEEP)
		var/sleepy_mod = 0.5
		var/doesnt_hunger = HAS_TRAIT(src, TRAIT_NOHUNGER)
		if(HAS_TRAIT(src, TRAIT_BETTER_SLEEP))
			energy_add(sleepy_mod * 4)
		if(buckled?.sleepy)
			sleepy_mod = buckled.sleepy
		var/list/sleep_spot = list()
		SEND_SIGNAL(src, COMSIG_CARBON_RATE_SLEEP_SPOT, sleep_spot)
		if(sleep_spot[SLEEP_SPOT_SLEEPY])
			sleepy_mod = sleep_spot[SLEEP_SPOT_SLEEPY]
		//OV edit
		if(HAS_TRAIT(src, TRAIT_REGROW_LIMBS))
			var/list/limb_list = list(BODY_ZONE_R_ARM, BODY_ZONE_L_ARM, BODY_ZONE_R_LEG, BODY_ZONE_L_LEG)
			for(var/zone in limb_list)
				var/obj/item/bodypart/limb = get_bodypart(zone)
				if(!limb && nutrition > 250)
					regenerate_limb(zone)
					nutrition -= 250
		//OV edit end
		else if(isturf(loc)) //No illegal tech.
			var/obj/structure/bed/rogue/bed = locate() in loc
			if(bed)
				sleepy_mod = bed.sleepy
			else
				if(HAS_TRAIT(src, TRAIT_OUTDOORSMAN))
					var/obj/structure/flora/newbranch/branch = locate() in loc
					if(branch)
						sleepy_mod = 1.6 // little worse than a bedroll
		if(sleepy_mod >= 2 && bodytemperature < BODYTEMP_NORMAL_MIN) // if we're sleeping on a bedroll or better
			adjust_bodytemperature(0.5) // not exactly the best way to regain heat but it'll keep you from freezing to death, won't protect you from a snowstorm though
		if(drunkenness)
			drunkenness *= 0.94 //reduce drunkenness by 6% per 2 seconds
		if(nutrition > 0 || doesnt_hunger)
			energy_add(sleepy_mod * 15)
		if(hydration > 0 || doesnt_hunger)
			if(!bleed_rate)
				set_blood_volume(min(blood_volume + (4 * sleepy_mod), BLOOD_VOLUME_NORMAL))
			for (var/obj/item/bodypart/affecting in bodyparts)
				if (!affecting)
					continue

				if (affecting.get_bleed_rate() >= 1)
					continue

				if (affecting.heal_damage(sleepy_mod, sleepy_mod, required_status = BODYPART_ORGANIC))
					src.update_damage_overlays()

				var/list/wlist = affecting.wounds
				if (islist(wlist))
					for (var/datum/wound/W in wlist)
						var/sh = W?.sleep_healing
						if (sh)
							W.heal_wound(sh * sleepy_mod)
			adjustToxLoss(-sleepy_mod)
			if(eyesclosed && !HAS_TRAIT(src, TRAIT_NOSLEEP))
				teleport_to_dream(src, 10000, 2)
				Sleeping(300)
		// i would love it if handle_sleep actually handled just sleep instead of also falling asleep
		// that way i could put this in an override on /mob/living/carbon/human
		if(ishuman(src))
			var/mob/living/carbon/human/human_src = src
			var/obj/item/clothing/suit/roguetown/armor/skin_armor/harpy_skin/skin = human_src.skin_armor
			if(istype(skin)) // this checks if it's harpy skin specifically
				if(skin.obj_integrity < skin.max_integrity)
					skin.obj_integrity = skin.max_integrity
					to_chat(src, "I can feel the skin on my feet mend...")
				else if((skin.obj_integrity >= skin.max_integrity) && skin.obj_broken)
					skin.obj_broken = FALSE
		// handle_dreams() // this has no functionality currently
		if(prob(10) && health > crit_threshold)
			emote("snore")
	else if(!IsSleeping() && !HAS_TRAIT(src, TRAIT_NOSLEEP))
		// Resting on a bed or something
		var/sleepy_mod = 0
		var/list/sleep_spot = list()
		SEND_SIGNAL(src, COMSIG_CARBON_RATE_SLEEP_SPOT, sleep_spot)
		var/sleep_refusal = sleep_spot[SLEEP_SPOT_REFUSAL]
		if(!isnull(sleep_spot[SLEEP_SPOT_SLEEPY]))
			sleepy_mod = sleep_spot[SLEEP_SPOT_SLEEPY]
		else if(buckled?.sleepy)
			sleepy_mod = buckled.sleepy
		else if(isturf(loc) && !(mobility_flags & MOBILITY_STAND))
			var/obj/structure/bed/rogue/bed = locate() in loc
			if(bed)
				sleepy_mod = bed.sleepy
			else
				if(HAS_TRAIT(src, TRAIT_OUTDOORSMAN))
					var/obj/structure/flora/newbranch/branch = locate() in loc
					if(branch)
						sleepy_mod = 0.8 // better than leaning against a wall, since you get this while NOT asleep
		if(sleepy_mod > 0)
			if(eyesclosed)
				var/armor_blocked = FALSE
				if(ishuman(src) && stat == CONSCIOUS)
					var/mob/living/carbon/human/H = src
					if(H.head && H.head.armor?.stab > 70)
						var/obj/item/clothing/nodrop_check = H.head
						if(!HAS_TRAIT(nodrop_check, TRAIT_NODROP))
							armor_blocked = TRUE
					if(H.wear_armor && (H.wear_armor.armor_class in list(ARMOR_CLASS_HEAVY, ARMOR_CLASS_MEDIUM)))
						var/obj/item/clothing/nodrop_check = H.wear_armor
						if(!HAS_TRAIT(nodrop_check, TRAIT_NODROP))
							armor_blocked = TRUE
					if(H.has_status_effect(/datum/status_effect/debuff/sleepytime/t3))
						armor_blocked = FALSE
					// Check nude sleeper trait
					if(HAS_TRAIT(H, TRAIT_NUDE_SLEEPER) && !H.has_status_effect(/datum/status_effect/debuff/sleepytime/t3))
						var/list/worn_items = H.get_equipped_items()
						for(var/obj/item/I in worn_items)
							// Skip abstract items
							if(HAS_TRAIT(I, ABSTRACT_ITEM_TRAIT))
								continue
							// Allow NODROP items (body modifications like skin_armor)
							if(HAS_TRAIT(I, TRAIT_NODROP))
								continue
							// Allow items approved for nude sleepers
							if(I.nudist_approved)
								continue
							// Found clothing that blocks sleeping
							armor_blocked = TRUE
							break
					if(armor_blocked && !fallingas)
						if(HAS_TRAIT(H, TRAIT_NUDE_SLEEPER))
							to_chat(src, span_warning("I can't sleep while wearing clothes!"))
						else
							to_chat(src, span_warning("I can't sleep like this. My armor is burdening me."))
						fallingas = TRUE
				if(!armor_blocked)
					if(!fallingas)
						to_chat(src, span_warning("I'll fall asleep soon..."))
					fallingas++
					if(HAS_TRAIT(src, TRAIT_FASTSLEEP))
						fallingas++
					if(has_status_effect(/datum/status_effect/debuff/sleepytime/t2)) //about time...
						fallingas++
					if(has_status_effect(/datum/status_effect/debuff/sleepytime/t3)) //falling immidiately unconcious after 3 days just makes sense
						fallingas++
						fallingas++
					if(fallingas > 12)
						teleport_to_dream(src, 10000, 2)
						Sleeping(300)
			else
				energy_add(sleepy_mod * 10)
		// Resting on the ground (not sleeping or with eyes closed and about to fall asleep)
		else if(!(mobility_flags & MOBILITY_STAND))
			if(eyesclosed)
				var/armor_blocked = FALSE
				var/trait_blocked = FALSE
				if(ishuman(src) && stat == CONSCIOUS)
					var/mob/living/carbon/human/H = src
					if(H.head && H.head.armor?.stab > 70)
						var/obj/item/clothing/nodrop_check = H.head
						if(!HAS_TRAIT(nodrop_check, TRAIT_NODROP))
							armor_blocked = TRUE
					if(H.wear_armor && (H.wear_armor.armor_class in list(ARMOR_CLASS_HEAVY, ARMOR_CLASS_MEDIUM)))
						var/obj/item/clothing/nodrop_check = H.wear_armor
						if(!HAS_TRAIT(nodrop_check, TRAIT_NODROP))
							armor_blocked = TRUE
					// Nude sleepers are forbidden from sleeping uncomfortably.
					if(HAS_TRAIT(H, TRAIT_NUDE_SLEEPER))
						trait_blocked = TRUE
					if(H.has_status_effect(/datum/status_effect/debuff/sleepytime/t3))
						armor_blocked = FALSE
						trait_blocked = FALSE
					// not even exhaustion gets past this one
					if(sleep_refusal)
						trait_blocked = TRUE
					if(trait_blocked && !fallingas)
						to_chat(src, span_warning(sleep_refusal || "I need to rest on something more comfortable!"))
						fallingas = TRUE
					else if(armor_blocked && !fallingas)
						to_chat(src, span_warning("I can't sleep like this. My armor is burdening me."))
						fallingas = TRUE
				if(!armor_blocked && !trait_blocked)
					if(!fallingas)
						to_chat(src, span_warning("I'll fall asleep soon, although a bed would be more comfortable..."))
					fallingas++
					if(HAS_TRAIT(src, TRAIT_FASTSLEEP))
						fallingas++
					if(has_status_effect(/datum/status_effect/debuff/sleepytime/t3))
						fallingas++ //at this point it's hard not to fall asleep
					if(fallingas > 25)
						teleport_to_dream(src, 10000, 2)
						Sleeping(300)
			else
				energy_add(10)
		else if(fallingas)
			fallingas = 0

	// Leaning against a wall: slowly regain stamina
	if(mobility_flags & MOBILITY_STAND && wallpressed && !IsSleeping() && !buckled && !lying && !climbing)
		energy_add(5)
