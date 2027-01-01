/datum/reagent/water/rosewater
	name = "rosa tea"
	description = "Steeped rosa petals with mild health regeneration and antidotal properties."
	reagent_state = LIQUID
	color = "#f398b6"
	taste_description = "floral sweetness"
	overdose_threshold = 0
	metabolization_rate = REAGENTS_METABOLISM
	alpha = 173

/datum/reagent/water/rosewater/on_mob_life(mob/living/carbon/M)
	. = ..()
	if (M.mob_biotypes & MOB_BEAST)
		M.adjustFireLoss(0.5  * REAGENTS_EFFECT_MULTIPLIER)
	else
		M.adjustBruteLoss(-0.1  * REAGENTS_EFFECT_MULTIPLIER)
		M.adjustFireLoss(-0.1  * REAGENTS_EFFECT_MULTIPLIER)
		M.adjustOxyLoss(-0.1, FALSE)
		M.adjustToxLoss(-2, FALSE)
		var/list/our_wounds = M.get_wounds()
		if (LAZYLEN(our_wounds))
			var/upd = M.heal_wounds(1)
			if (upd)
				M.update_damage_overlays()

/datum/reagent/water/rosewater/azurosa
	name = "azurosa tea"
	description = "Steeped azurosa petals with mild health regeneration and antidotal properties."
	color = "#5b7fd6"
	taste_description = "cool, faintly briny sweetness"

/datum/reagent/water/rosewater_spiced
	name = "spiced rosa tea"
	description = "Spiced rose petals that help to reinvigorate the body's humors, providing modest health regeneration and antidotal properties."
	reagent_state = LIQUID
	color = "#F2638C"
	taste_description = "floral spiciness"
	overdose_threshold = 0
	metabolization_rate = REAGENTS_METABOLISM
	alpha = 173

/datum/reagent/water/rosewater_spiced/on_mob_life(mob/living/carbon/M)
	. = ..()
	if (M.mob_biotypes & MOB_BEAST)
		M.adjustFireLoss(0.8  * REAGENTS_EFFECT_MULTIPLIER)
	else
		M.adjustBruteLoss(-0.46  * REAGENTS_EFFECT_MULTIPLIER)
		M.adjustFireLoss(-0.46  * REAGENTS_EFFECT_MULTIPLIER)
		M.adjustOxyLoss(-0.2, FALSE)
		M.adjustToxLoss(-3, FALSE)
		var/list/our_wounds = M.get_wounds()
		if (LAZYLEN(our_wounds))
			var/upd = M.heal_wounds(1)
			if (upd)
				M.update_damage_overlays()

// Reagents system don't have the idea of solute and solvent so we need a type for each
/datum/reagent/consumable/caffeine/
	name = "caffeine"
	description = "Why are you seeing this?"
	hydration_factor = 5
	overdose_threshold = 60
	var/metabolized_caffeine = 0 

/datum/reagent/consumable/caffeine/on_mob_add(mob/living/L)
	metabolized_caffeine = 0
	

/datum/reagent/consumable/caffeine/on_mob_life(mob/living/carbon/M)
	. = ..()
	M.energy_add(5) // 1/6th of mana pot
	M.apply_status_effect(/datum/status_effect/buff/vigorized)
	M.sate_addiction(/datum/charflaw/addiction/caffiend)

	metabolized_caffeine += metabolization_rate

	// Sleep depravation code, 1u clears t1, 20u clears t2, 40u clears t3
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		if(metabolized_caffeine >= metabolization_rate && M.has_status_effect(/datum/status_effect/debuff/sleepytime)) // Remove the sleepytime status effect after consumption
			H.remove_sleep_depravation()
			to_chat(M, span_green("I feel more focused from that coffee!"))
			M.visible_message(span_info("[M] gains a look of focus in their eyes, the weary expression lifting from [M.p_them()]."))
			if(M.mind?.sleep_adv)
				M.mind.sleep_adv.sleep_adv_points += 2
				M.mind.sleep_adv.advance_cycle()
		else if(M.has_status_effect(/datum/status_effect/debuff/sleepytime/t2) && metabolized_caffeine >= 20)
			H.remove_sleep_depravation(TRUE)
			to_chat(M, span_green("I feel SO much more focused from that coffee!"))
			M.visible_message(span_info("[M] visibly wakes up, their eyes opening fully and the weary tired expression lifting from [M.p_them()]."))
			if(M.mind?.sleep_adv)
				M.mind.sleep_adv.sleep_adv_points += 4
				M.mind.sleep_adv.advance_cycle()
		else if(M.has_status_effect(/datum/status_effect/debuff/sleepytime/t2) && metabolized_caffeine >= 40)
			H.remove_sleep_depravation(TRUE)
			to_chat(M, span_green("That coffee hit the spot, I can think and move again without my eyelids weighing the same as my entire body."))
			M.visible_message(span_info("[M] suddenly looks like [M.p_they()] aren't about to collapse anymore, blinking a couple of times as some conciousness comes back to [M.p_them()]."))
			if(M.mind?.sleep_adv)
				M.mind.sleep_adv.sleep_adv_points += 6
				M.mind.sleep_adv.advance_cycle()

/datum/reagent/consumable/caffeine/overdose_process(mob/living/carbon/M)
	. = ..()
	M.Jitter(2)
	if(prob(5))
		M.heart_attack()
	
/datum/reagent/consumable/caffeine/coffee
	name = "coffee"
	description = "Coffee beans brewed into a hot drink. With a hint of bitterness. Rejuvenating."
	reagent_state = LIQUID
	color = "#482000"
	taste_description = "caramelized bitterness" // coffee has so many flavors I am going for one
	metabolization_rate = REAGENTS_METABOLISM
	alpha = 200
	quality = DRINK_NICE

/datum/reagent/consumable/caffeine/coffee_spiced
	name = "spiced coffee"
	description = "Spiced offee beans brewed into a hot drink, with a hint of bitterness. Modestly rejuvenating."
	reagent_state = LIQUID
	color = "#8C4221"
	taste_description = "caramelized spiciness"
	metabolization_rate = 0.5
	alpha = 200
	quality = DRINK_GOOD

/datum/reagent/consumable/caffeine/coffee_spiced/on_mob_life(mob/living/carbon/M)
	. = ..()
	if (M.mob_biotypes & MOB_BEAST)
		M.adjustFireLoss(-0.1  * REAGENTS_EFFECT_MULTIPLIER)
	else
		M.adjustBruteLoss(-0.3  * REAGENTS_EFFECT_MULTIPLIER)
		M.adjustFireLoss(-0.3  * REAGENTS_EFFECT_MULTIPLIER)
		M.adjustOxyLoss(-0.15, FALSE)
		var/list/our_wounds = M.get_wounds()
		if (LAZYLEN(our_wounds))
			var/upd = M.heal_wounds(1)
			if (upd)
				M.update_damage_overlays()

/datum/reagent/consumable/caffeine/tea
	name = "tea"
	description = "Tea leaves brewed into a hot drink. Slight hint of bitterness. Smooth."
	reagent_state = LIQUID
	color = "#508141" // Deeper green to make it look better
	taste_description = "smooth grassiness" // Yeah, uh.
	metabolization_rate = REAGENTS_METABOLISM
	alpha = 173
	quality = DRINK_NICE

/datum/reagent/consumable/caffeine/tea_spiced
	name = "spiced tea"
	description = "Spiced tea leaves brewed into a hot drink. Slight hint of bitterness. Smoothly rejuvinating."
	reagent_state = LIQUID
	color = "#788C41" // Deeper green to make it look better
	taste_description = "spiced grassiness"
	metabolization_rate = 0.5
	alpha = 173
	quality = DRINK_GOOD

/datum/reagent/consumable/caffeine/tea_spiced/on_mob_life(mob/living/carbon/M)
	. = ..()
	if (M.mob_biotypes & MOB_BEAST)
		M.adjustFireLoss(-0.1  * REAGENTS_EFFECT_MULTIPLIER)
	else
		M.adjustBruteLoss(-0.3  * REAGENTS_EFFECT_MULTIPLIER)
		M.adjustFireLoss(-0.3  * REAGENTS_EFFECT_MULTIPLIER)
		M.adjustOxyLoss(-0.15, FALSE)
		var/list/our_wounds = M.get_wounds()
		if (LAZYLEN(our_wounds))
			var/upd = M.heal_wounds(1)
			if (upd)
				M.update_damage_overlays()

/datum/reagent/consumable/poppy_milk
	name = "poppy milk"
	description = "Infused liquid of the Poppy, this one leaves your mouth and mind numb after drinking. Drinking more than a cup might not be good for your health..."
	reagent_state = LIQUID
	color = "#dbd7d5"
	taste_description = "instant numbness"
	metabolization_rate = REAGENTS_METABOLISM
	overdose_threshold = 25 // one cup is safe, anything more and it's an OD
	alpha = 200
	quality = DRINK_NICE

/datum/reagent/consumable/poppy_milk/on_mob_life(mob/living/carbon/M)
	M.sate_addiction(/datum/charflaw/addiction/junkie)
	M.apply_status_effect(/datum/status_effect/buff/ozium)
	return ..()

/datum/reagent/consumable/poppy_milk/overdose_process(mob/living/M)
	M.adjustToxLoss(3, FALSE)
	..()
	return ..()

// Tea ported from Vanderlin from Misc Fixes PR #862
/datum/reagent/consumable/golden_calendula_tea
	name = "Golden Calendula Tea"
	description = "A refreshing tea, great to soothe wounds and relieve fatigue."
	color = "#b38e17"
	taste_description = "herbal flavor"
	quality = DRINK_VERYGOOD
	alpha = 173

/datum/reagent/consumable/golden_calendula_tea/on_mob_life(mob/living/carbon/M)
	M.energy_add(5)
	if(M.get_blood_volume() < BLOOD_VOLUME_NORMAL)
		M.adjust_blood_volume(5)
	var/list/wCount = M.get_wounds()
	if(wCount.len > 0)
		M.heal_wounds(1) //at a metabolism of .5 U a tick this translates to 120WHP healing with 20 U Most wounds are unsewn 15-100. This is powerful on single wounds but rapidly weakens at multi wounds.
	if(volume > 0.99)
		M.adjustBruteLoss(-0.75  * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		M.adjustFireLoss(-0.75  * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		M.adjustOxyLoss(-0.25, FALSE)
		M.adjustOrganLoss(ORGAN_SLOT_BRAIN, -1  * REAGENTS_EFFECT_MULTIPLIER)
		M.adjustCloneLoss(-0.75  * REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..()

/datum/reagent/consumable/chocolate
	name = "hot chocolate"
	description = "Lovingly smooth, velvety, and rich. Provides a modest portion of health regeneration, and minor stamina regeneration."
	color = "#3F291C"
	taste_description = "a throat-clinging sweetness, paired with a rich and warming aftertaste"
	quality = DRINK_GOOD
	alpha = 250

/datum/reagent/consumable/chocolate/on_mob_life(mob/living/carbon/M)
	M.energy_add(1)
	if(M.get_blood_volume() < BLOOD_VOLUME_NORMAL)
		M.adjust_blood_volume(1)
	var/list/wCount = M.get_wounds()
	if(wCount.len > 0)
		M.heal_wounds(1)
	if(volume > 0.99)
		M.adjustBruteLoss(-0.3  * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		M.adjustFireLoss(-0.3  * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		M.adjustOxyLoss(-0.15, FALSE)
		M.adjustOrganLoss(ORGAN_SLOT_BRAIN, -0.3  * REAGENTS_EFFECT_MULTIPLIER)
		M.adjustCloneLoss(-0.3  * REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..()

/datum/reagent/consumable/spiced_chocolate
	name = "spiced chocolate"
	description = "Impossibly smooth, velvety, and rich. Provides a generous portion of health regeneration, and minor stamina regeneration."
	color = "#6D472F"
	taste_description = "an impossible blemd of richness, sweetness, and a hint of throat-tingling spiciness"
	quality = DRINK_VERYGOOD
	alpha = 250

/datum/reagent/consumable/spiced_chocolate/on_mob_life(mob/living/carbon/M)
	M.energy_add(2)
	if(M.get_blood_volume() < BLOOD_VOLUME_NORMAL)
		M.adjust_blood_volume(2)
	var/list/wCount = M.get_wounds()
	if(wCount.len > 0)
		M.heal_wounds(1)
	if(volume > 0.99)
		M.adjustBruteLoss(-0.5  * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		M.adjustFireLoss(-0.5  * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		M.adjustOxyLoss(-0.15, FALSE)
		M.adjustOrganLoss(ORGAN_SLOT_BRAIN, -0.5  * REAGENTS_EFFECT_MULTIPLIER)
		M.adjustCloneLoss(-0.5  * REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..()

/datum/reagent/consumable/soothing_valerian_tea
	name = "Soothing Valerian Tea"
	description = "A refreshing tea, great to ease fatigue and relieve stress."
	color = "#3b9146"
	quality = DRINK_FANTASTIC
	taste_description = "herbal flavor"
	alpha = 173

/datum/reagent/consumable/soothing_valerian_tea/on_mob_life(mob/living/carbon/M)
	M.energy_add(3)
	return ..()
