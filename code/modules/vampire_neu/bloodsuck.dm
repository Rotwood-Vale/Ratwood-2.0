/mob/living/carbon/human/proc/add_bite_animation()
	remove_overlay(SUNDER_LAYER)
	var/mutable_appearance/bite_overlay = mutable_appearance('icons/effects/clan.dmi', "bite", -SUNDER_LAYER)
	overlays_standing[SUNDER_LAYER] = bite_overlay
	apply_overlay(SUNDER_LAYER)
	addtimer(CALLBACK(src, PROC_REF(remove_bite)), 1.5 SECONDS)

/mob/living/carbon/human/proc/remove_bite()
	remove_overlay(SUNDER_LAYER)

/mob/living/proc/drinksomeblood(mob/living/carbon/victim, sublimb_grabbed)
	if(world.time <= next_move)
		return
	if(world.time < last_drinkblood_use + 2 SECONDS)
		return
	if(!istype(victim))
		to_chat(src, span_warning("I can only drink blood from living, intelligent beings!"))
		return
	if(victim.dna?.species && (NOBLOOD in victim.dna.species.species_traits))
		to_chat(src, span_warning("Sigh. No blood."))
		return
	if(!victim.can_be_blood_drunk())
		to_chat(src, span_warning("Sigh. No blood."))
		return

	if(SEND_SIGNAL(src, COMSIG_LIVING_PRE_DRINK_LIMB_BLOOD, victim) & COMPONENT_CANCEL_BLOOD_DRINK)
		return

	if(ishuman(victim))
		var/mob/living/carbon/human/human_victim = victim
		human_victim.add_bite_animation()

	last_drinkblood_use = world.time
	changeNext_move(CLICK_CD_MELEE)

	victim.set_blood_volume(max(victim.get_blood_volume() - 5, 0))
	victim.handle_blood()

	playsound(loc, 'sound/misc/drink_blood.ogg', 100, FALSE, -4)
	beast_feed_pulse()

	victim.visible_message(span_danger("[src] drinks from [victim]'s [parse_zone(sublimb_grabbed)]!"), \
					span_userdanger("[src] drinks from my [parse_zone(sublimb_grabbed)]!"), span_hear("..."), COMBAT_MESSAGE_RANGE, src)
	to_chat(src, span_warning("I drink from [victim]'s [parse_zone(sublimb_grabbed)]."))
	log_combat(src, victim, "drank blood from ")

	// what the blood does for those it does anything for is theirs to answer, see /datum/component/vampirism
	if(SEND_SIGNAL(src, COMSIG_LIVING_DRINKED_LIMB_BLOOD, victim) & COMPONENT_BLOOD_DRINK_HANDLED)
		return
	if(HAS_TRAIT(src, TRAIT_HEMOPHAGE))
		if(ishuman(src))
			var/mob/living/carbon/human/H = src // bumped up nutri and hydration to encourage drink from carbon instead of still blood.
			H.adjust_nutrition(40)
			H.adjust_hydration(40)
			if(H.reagents)
				H.reagents.add_reagent(/datum/reagent/medicine/vital_essence, 22)
			if(H.get_blood_volume() < BLOOD_VOLUME_NORMAL)
				H.set_blood_volume(min(H.get_blood_volume() + 35, BLOOD_VOLUME_NORMAL))
		return
	if(!HAS_TRAIT(src, TRAIT_HORDE))
		retch_blood()

/// Throws up the blood they had no business drinking
/mob/living/proc/retch_blood()
	to_chat(src, span_warning("I'm going to puke..."))
	addtimer(CALLBACK(src, TYPE_PROC_REF(/mob/living/carbon, vomit), 0, TRUE), rand(8 SECONDS, 15 SECONDS))

/mob/living/carbon/human/proc/vampire_conversion_prompt(mob/living/carbon/sire)
	if(!mind)
		return

	var/datum/antagonist/vampire/VDrinker = sire?.mind?.has_antag_datum(/datum/antagonist/vampire)
	if(!istype(VDrinker))
		return

	var/datum/mind/original_mind = mind

	if(alert(src, "Would you like to rise as a vampire spawn? Warning: refusal may or may not mortally wound you.", "THE CURSE OF KAIN", "MAKE IT SO", "I RESCIND") != "MAKE IT SO")
		to_chat(sire, span_danger("Your victim twitches, yet the curse fails to take over. As if something otherworldly intervenes..."))
		if(HAS_TRAIT_FROM(src, TRAIT_REFUSED_VAMP_CONVERT, REF(sire)))
			return

		to_chat(sire, span_danger("The curse fails to take hold of [src], yet you still manage to squeeze the last drop of vitae out of them."))
		sire.adjust_bloodpool(VITAE_PER_UNIQUE_CONVERSION_REJECT)
		ADD_TRAIT(src, TRAIT_REFUSED_VAMP_CONVERT, REF(sire))
		return

	if(sire.stat == DEAD) // If you accept the prompt as a corpse, you get turned into a corpse vampire, which RR's you pretty much
		return FALSE

	if(HAS_TRAIT(src, TRAIT_UNLYCKERABLE)) // Cannot turn Gnolls to Sires
		return FALSE

	revive(full_heal = TRUE)
	visible_message(span_danger("Some dark energy begins to flow from [sire] into [src]..."))
	visible_message(span_red("[src] rises as a new spawn!"))
	original_mind?.transfer_to(src, TRUE)
	var/datum/antagonist/vampire/new_antag = new /datum/antagonist/vampire(incoming_clan = sire.clan, forced_clan = TRUE, generation = sire.get_vampire_generation() - 1)
	mind?.add_antag_datum(new_antag)
	adjust_bloodpool(500)
	remove_sleep_depravation(TRUE)
