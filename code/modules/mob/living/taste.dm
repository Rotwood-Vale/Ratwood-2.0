#define DEFAULT_TASTE_SENSITIVITY 15

/mob/living
	var/last_taste_time
	var/last_taste_text
	/// Stops a single bite or sip from sending the Discerning Palate warning more than once.
	COOLDOWN_DECLARE(palate_warning_cooldown)

/mob/living/proc/get_taste_sensitivity()
	return DEFAULT_TASTE_SENSITIVITY

/mob/living/carbon/get_taste_sensitivity()
	var/obj/item/organ/tongue/tongue = getorganslot(ORGAN_SLOT_TONGUE)
	if(istype(tongue) && !HAS_TRAIT(src, TRAIT_AGEUSIA))
		. = tongue.taste_sensitivity
	else
		. = 101 // can't taste anything without a tongue

// non destructively tastes a reagent container
/mob/living/proc/taste(datum/reagents/from)
	// Checked before the taste cooldown, so every poisoned bite or sip warns the taster.
	if(HAS_TRAIT(src, TRAIT_DISCERNING_PALATE))
		check_palate_for_poison(from)
	if(last_taste_time + 50 < world.time)
		var/taste_sensitivity = get_taste_sensitivity()
		var/text_output = from.generate_taste_message(taste_sensitivity)
		// We dont want to spam the same message over and over again at the
		// person. Give it a bit of a buffer.
		if(hallucination > 50 && prob(25))
			text_output = pick("spiders","dreams","nightmares","the future","the past","victory",\
			"defeat","pain","bliss","revenge","poison","time","space","death","life","truth","lies","justice","memory",\
			"regrets","your soul","suffering","music","noise","blood","hunger","the american way")
		if(text_output != last_taste_text || last_taste_time + 100 < world.time)
			to_chat(src, span_info("I can taste [text_output]."))
			// "something indescribable" -> too many tastes, not enough flavor.

			last_taste_time = world.time
			last_taste_text = text_output

/// Discerning Palate. Warns the taster if anything in the tasted reagents counts as poison, using the same check as View Forensics.
/mob/living/proc/check_palate_for_poison(datum/reagents/from)
	if(!from || get_taste_sensitivity() > 100)
		return FALSE
	for(var/datum/reagent/tasted in from.reagent_list)
		if(!tasted.is_poison())
			continue
		if(COOLDOWN_FINISHED(src, palate_warning_cooldown))
			COOLDOWN_START(src, palate_warning_cooldown, 1 SECONDS)
			to_chat(src, span_userdanger("Something here is wrong. This has been poisoned!"))
		return TRUE
	return FALSE

#undef DEFAULT_TASTE_SENSITIVITY
