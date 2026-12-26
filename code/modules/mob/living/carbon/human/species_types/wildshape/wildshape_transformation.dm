/mob/living/carbon/human/species/wildshape/death(gibbed, nocutscene = FALSE)
	if(untransform_on_death)
		wildshape_untransform(TRUE, gibbed)
	else
		. = ..()

/// Replaces the wounds on another body with our own, limb for limb, and clears them from this one.
/mob/living/carbon/human/proc/transfer_wounds_to(mob/living/carbon/human/new_body)
	for(var/datum/wound/old_wound in new_body.get_wounds())
		old_wound.bodypart_owner?.remove_wound(old_wound.type)

	for(var/datum/wound/wound in get_wounds())
		var/obj/item/bodypart/old_limb = wound.bodypart_owner
		if(!old_limb)
			continue
		var/obj/item/bodypart/new_limb = new_body.get_bodypart(old_limb.body_zone)
		if(!new_limb && old_limb.body_zone == BODY_ZONE_TAUR) // Beasts have ordinary legs instead of a taur body
			new_limb = new_body.get_bodypart(BODY_ZONE_R_LEG)
		new_limb?.add_wound(wound.type) // The new body may be missing this limb entirely
		old_limb.remove_wound(wound.type)

/mob/living/carbon/human/proc/wildshape_transformation(shapepath)
	if(!mind)
		log_runtime("NO MIND ON [src.name] WHEN TRANSFORMING")
	Paralyze(1, ignore_canstun = TRUE)

	//before we shed our items, save our neck and ring, if we have any, so we can quickly rewear them
	var/obj/item/stored_neck = wear_neck
	var/obj/item/stored_ring = wear_ring

	regenerate_icons()
	icon = null
	var/oldinv = invisibility
	invisibility = INVISIBILITY_MAXIMUM
	cmode = FALSE
	if(client)
		SSdroning.play_area_sound(get_area(src), client)

	var/mob/living/carbon/human/species/wildshape/beast_form = new shapepath(loc) //We crate a new mob for the wildshaping player to inhabit

	beast_form.set_patron(src.patron)
	beast_form.set_gender(gender)
	beast_form.regenerate_icons()
	beast_form.stored_mob = src
	beast_form.cmode_music = 'sound/music/cmode/garrison/combat_warden.ogg'
	if (beast_form.dna.species?.gibs_on_shapeshift)
		playsound(beast_form.loc, pick('sound/combat/gib (1).ogg','sound/combat/gib (2).ogg'), 200, FALSE, 3)
		beast_form.spawn_gibs(FALSE)

	playsound(beast_form.loc, 'sound/body/shapeshift-start.ogg', 100, FALSE, 3)
	src.forceMove(beast_form)

	if (stored_neck)
		src.transferItemToLoc(stored_neck, beast_form, force = TRUE)

	// re-equip our stored neck and ring items, if we have them
	if (stored_ring)
		beast_form.equip_to_slot_if_possible(stored_ring, SLOT_RING) // have to do this because we can wear psycrosses as rings even though we shouldn't be able to

	if (stored_neck)
		beast_form.equip_to_slot_if_possible(stored_neck, SLOT_NECK)

	beast_form.after_creation()
	beast_form.stored_language = new
	beast_form.stored_language.copy_known_languages_from(src)
	beast_form.stored_skills = ensure_skills().known_skills.Copy()
	beast_form.stored_experience = ensure_skills().skill_experience.Copy()
	beast_form.stored_spells = mind.spell_list.Copy()
	beast_form.voice_color = voice_color
	beast_form.cmode_music_override = cmode_music_override
	beast_form.cmode_music_override_name = cmode_music_override_name

	transfer_wounds_to(beast_form)

	beast_form.adjustBruteLoss(getBruteLoss())
	beast_form.adjustFireLoss(getFireLoss())
	beast_form.adjustOxyLoss(getOxyLoss())
	beast_form.set_nutrition(nutrition)
	beast_form.set_hydration(hydration)

	src.adjustBruteLoss(-src.getBruteLoss())
	src.adjustFireLoss(-src.getFireLoss())
	src.adjustOxyLoss(-src.getOxyLoss())

	beast_form.set_blood_volume(blood_volume)
	beast_form.bleed_rate = bleed_rate
	beast_form.bleedsuppress = bleedsuppress

	bleed_rate = 0
	bleedsuppress = TRUE

	mind.transfer_to(beast_form)
	var/datum/skill_holder/beast_skills = beast_form.ensure_skills()
	beast_skills.known_skills = list()
	beast_skills.skill_experience = list()
	beast_form.grant_language(/datum/language/beast)
	beast_form.base_intents = list(INTENT_HELP, INTENT_DISARM, INTENT_GRAB)
	beast_form.update_a_intents()

	ADD_TRAIT(src, TRAIT_NOSLEEP, TRAIT_GENERIC) //If we don't do this, the original body will fall asleep and snore on us

	invisibility = oldinv

	beast_form.gain_inherent_skills()

	// Share devotion bar: beast form inherits the human's current devotion amount.
	if(devotion && beast_form.devotion)
		beast_form.devotion.max_devotion = devotion.max_devotion
		beast_form.devotion.devotion = devotion.devotion
		beast_form.devotion.update_devotion(0)

/mob/living/carbon/human/proc/wildshape_untransform(dead,gibbed)
	if(!stored_mob)
		return
	if(!mind)
		log_runtime("NO MIND ON [src.name] WHEN UNTRANSFORMING")
	Paralyze(1, ignore_canstun = TRUE)

	// as before, save our worn stuff and prepare to move it back to the mob
	var/obj/item/stored_neck = wear_neck
	var/obj/item/stored_ring = wear_ring
	for(var/obj/item/worn_item in src)
		dropItemToGround(worn_item)
	icon = null
	invisibility = INVISIBILITY_MAXIMUM

	var/mob/living/carbon/human/human_form = stored_mob
	stored_mob = null

	REMOVE_TRAIT(human_form, TRAIT_NOSLEEP, TRAIT_GENERIC)

	// re-equip our stored neck and ring items, if we have them
	if (stored_ring)
		human_form.equip_to_slot_if_possible(stored_ring, SLOT_RING) // have to do this because we can wear psycrosses as rings even though we shouldn't be able to

	if (stored_neck)
		human_form.equip_to_slot_if_possible(stored_neck, SLOT_NECK)

	if(dead)
		human_form.death()

	transfer_wounds_to(human_form)

	human_form.adjustBruteLoss(getBruteLoss())
	human_form.adjustFireLoss(getFireLoss())
	if(!HAS_TRAIT(human_form, TRAIT_NOBREATH))
		human_form.adjustOxyLoss(getOxyLoss())
	human_form.set_nutrition(nutrition)
	human_form.set_hydration(hydration)

	src.adjustBruteLoss(-src.getBruteLoss())
	src.adjustFireLoss(-src.getFireLoss())
	src.adjustOxyLoss(-src.getOxyLoss())

	if(!HAS_TRAIT(human_form, TRAIT_BLOODLOSS_IMMUNE))
		human_form.set_blood_volume(blood_volume)
		human_form.bleed_rate = bleed_rate
	human_form.bleedsuppress = bleedsuppress

	human_form.forceMove(get_turf(src))
	mind.transfer_to(human_form)

	var/mob/living/carbon/human/species/wildshape/WA = src
	human_form.copy_known_languages_from(WA.stored_language)
	var/datum/skill_holder/restored_skills = human_form.ensure_skills()
	if(WA.stored_skills)
		restored_skills.known_skills = WA.stored_skills.Copy()
	if(WA.stored_experience)
		restored_skills.skill_experience = WA.stored_experience.Copy()
	playsound(human_form.loc, 'sound/body/shapeshift-end.ogg', 100, FALSE, 3)

	//Compares the list of spells we had before transformation with those we do now. If there are any that don't match, we remove them
	for(var/obj/effect/proc_holder/spell/self/originspell in WA.stored_spells)
		for(var/obj/effect/proc_holder/spell/self/wildspell in human_form.mind.spell_list)
			if(wildspell != originspell)
				human_form.RemoveSpell(wildspell)

	human_form.regenerate_icons()
	to_chat(human_form, span_userdanger("I return to my old form."))

	// Share devotion bar: return beast form's current devotion amount to human form.
	if(devotion && human_form.devotion)
		human_form.devotion.devotion = clamp(devotion.devotion, 0, human_form.devotion.max_devotion)
		human_form.devotion.update_devotion(0)

	qdel(src)
