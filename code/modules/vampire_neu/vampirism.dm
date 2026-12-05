/// Handles all the vampirism functionality like sun weakness, blood digestion, food vomiting, bloodrinking
/datum/component/vampirism
	/// Additional vitae cap when you gain this component
	var/vitae_cap_adjust = VAMPIRISM_VITAE_CAP_BONUS
	/// At or below this much vitae the thirst starts to show
	var/vitae_fed = VITAE_LEVEL_FED
	var/vitae_hungry = VITAE_LEVEL_HUNGRY
	var/vitae_starving = VITAE_LEVEL_STARVING
	/// Vitae lost every life tick
	var/vitae_drain = 0
	/// Vitae per metabolism tick of drinking blood out of a container
	var/vitae_per_blood_tick = 0
	/// Whether starving can throw them into a frenzy
	var/can_frenzy = TRUE
	/// Does bleeding drain vitae
	var/endless_blood = TRUE
	/// Their generation, read it off the mob with get_vampire_generation()
	var/generation
	/// Caps their Bloodheal if set
	var/bloodheal_max_level
	/// Color of the vitae bar
	var/vitae_bar_color = "#510000"
	/// Traits applied when you gain this
	var/list/traits
	/// Is the prompt for siring open right now?
	var/siring_prompt_open = FALSE

/datum/component/vampirism/Initialize(generation, list/traits = VAMPIRISM_TRAITS)
	if(!ishuman(parent))
		return COMPONENT_INCOMPATIBLE
	src.generation = generation || GENERATION_NEONATE
	src.traits = traits

/datum/component/vampirism/RegisterWithParent()
	var/mob/living/carbon/human/vampire = parent
	RegisterSignal(vampire, COMSIG_HUMAN_LIFE, PROC_REF(on_life))
	RegisterSignal(vampire, COMSIG_LIVING_PRE_DRINK_LIMB_BLOOD, PROC_REF(on_pre_drink))
	RegisterSignal(vampire, COMSIG_LIVING_DRINKED_LIMB_BLOOD, PROC_REF(on_drank))
	RegisterSignal(vampire, COMSIG_LIVING_ATE_FOOD, PROC_REF(on_ate_food))
	RegisterSignal(vampire, COMSIG_LIVING_DIGEST_BLOOD, PROC_REF(on_digest_blood))
	RegisterSignal(vampire, COMSIG_LIVING_GET_VAMPIRE_GENERATION, PROC_REF(on_get_generation))
	RegisterSignal(vampire, COMSIG_MOB_ORGAN_REMOVED, PROC_REF(on_organ_loss))
	RegisterSignal(vampire, COMSIG_LIVING_FULLY_HEALED, PROC_REF(on_fully_healed))

	vampire.implant_vampire_eyes()
	vampire.AddComponent(/datum/component/vampire_torpor)
	for(var/trait in traits)
		ADD_TRAIT(vampire, trait, VAMPIRISM_TRAIT)
	vampire.mob_biotypes = MOB_UNDEAD
	vampire.adjust_maxbloodpool(vitae_cap_adjust)
	add_verb(vampire, /mob/living/carbon/human/proc/disguise_verb)
	grant_bloodheal()

/datum/component/vampirism/UnregisterFromParent()
	var/mob/living/carbon/human/vampire = parent
	UnregisterSignal(vampire, list(
		COMSIG_HUMAN_LIFE,
		COMSIG_LIVING_PRE_DRINK_LIMB_BLOOD,
		COMSIG_LIVING_DRINKED_LIMB_BLOOD,
		COMSIG_LIVING_ATE_FOOD,
		COMSIG_LIVING_DIGEST_BLOOD,
		COMSIG_LIVING_GET_VAMPIRE_GENERATION,
		COMSIG_MOB_ORGAN_REMOVED,
		COMSIG_LIVING_FULLY_HEALED,
	))
	if(QDELETED(vampire))
		return

	// after the organ hook is gone, it re-implants the vampire eyes the moment they are pulled out
	vampire.restore_mortal_eyes()
	for(var/trait in traits)
		REMOVE_TRAIT(vampire, trait, VAMPIRISM_TRAIT)
	if(vampire.dna?.species)
		vampire.mob_biotypes = vampire.dna.species.inherent_biotypes

	qdel(vampire.GetComponent(/datum/component/vampire_torpor))
	remove_verb(vampire, /mob/living/carbon/human/proc/disguise_verb)

	vampire.remove_coven(/datum/coven/bloodheal)
	// not just our own share of it, so whatever a lord's rank or the bloodpool piled on top goes as well
	vampire.reset_maxbloodpool()
	vampire.set_bloodpool(vampire.get_bloodpool())
	clear_thirst(vampire)
	vampire.hud_used?.shutdown_bloodpool()

///
/datum/component/vampirism/proc/on_get_generation(mob/living/carbon/human/vampire, list/generation_holder)
	SIGNAL_HANDLER
	generation_holder += generation

/datum/component/vampirism/proc/on_fully_healed(mob/living/carbon/human/healed, admin_revive)
	SIGNAL_HANDLER
	if(!istype(healed.getorganslot(ORGAN_SLOT_EYES), /obj/item/organ/eyes/night_vision/vampire))
		healed.implant_vampire_eyes()

/// Prevents tongue and eye loss by the vampyre
/datum/component/vampirism/proc/on_organ_loss(mob/living/carbon/human/lost_organ, obj/item/organ/removed, special, drop_if_replaced)
	SIGNAL_HANDLER
	if(!removed || special)
		return
	if(removed.slot == ORGAN_SLOT_EYES)
		lost_organ.implant_vampire_eyes()
	else if(removed.slot == ORGAN_SLOT_TONGUE)
		removed.Insert(lost_organ)

/// Every vampire can mend their own flesh with vitae
/datum/component/vampirism/proc/grant_bloodheal()
	var/mob/living/carbon/human/vampire = parent
	var/datum/coven/bloodheal/bloodheal = new(1)
	if(bloodheal_max_level)
		bloodheal.max_level = bloodheal_max_level
	vampire.give_coven(bloodheal)

/datum/component/vampirism/proc/on_life(mob/living/carbon/human/vampire)
	SIGNAL_HANDLER
	ensure_vitae_bar(vampire)
	if(vitae_drain && vampire.stat != DEAD && !HAS_TRAIT(vampire, TRAIT_TORPOR))
		vampire.adjust_bloodpool(-vitae_drain)
	handle_thirst(vampire)
	if(endless_blood)
		vampire.set_blood_volume(BLOOD_VOLUME_NORMAL)

/// The HUD may not exist yet when the condition takes hold, so the bar is put up whenever it's found missing
/datum/component/vampirism/proc/ensure_vitae_bar(mob/living/carbon/human/vampire)
	var/datum/hud/hud = vampire.hud_used
	if(!hud || hud.bloodpool)
		return
	hud.initialize_bloodpool()
	hud.bloodpool.set_fill_color(vitae_bar_color)
	vampire.adjust_bloodpool(0)

/datum/component/vampirism/proc/handle_thirst(mob/living/carbon/human/vampire)
	var/vitae = vampire.get_bloodpool()
	if(vitae > vitae_fed)
		clear_thirst(vampire)
	else if(vitae >= vitae_hungry)
		vampire.apply_status_effect(/datum/status_effect/debuff/thirstyt1)
		vampire.remove_status_effect(/datum/status_effect/debuff/thirstyt2)
		vampire.remove_status_effect(/datum/status_effect/debuff/thirstyt3)
	else if(vitae >= vitae_starving)
		vampire.apply_status_effect(/datum/status_effect/debuff/thirstyt2)
		vampire.remove_status_effect(/datum/status_effect/debuff/thirstyt1)
		vampire.remove_status_effect(/datum/status_effect/debuff/thirstyt3)
	else
		vampire.apply_status_effect(/datum/status_effect/debuff/thirstyt3)
		vampire.remove_status_effect(/datum/status_effect/debuff/thirstyt1)
		vampire.remove_status_effect(/datum/status_effect/debuff/thirstyt2)
		if(prob(3))
			playsound(get_turf(vampire), pick('sound/vo/hungry1.ogg','sound/vo/hungry2.ogg','sound/vo/hungry3.ogg'), 100, TRUE, -1)

	if(can_frenzy && vitae < vitae_starving && prob(9))
		if(vampire.last_frenzy_check + 5 MINUTES < world.time)
			INVOKE_ASYNC(vampire, TYPE_PROC_REF(/mob/living/carbon, rollfrenzy))

/datum/component/vampirism/proc/clear_thirst(mob/living/carbon/human/vampire)
	vampire.remove_status_effect(/datum/status_effect/debuff/thirstyt1)
	vampire.remove_status_effect(/datum/status_effect/debuff/thirstyt2)
	vampire.remove_status_effect(/datum/status_effect/debuff/thirstyt3)

/datum/component/vampirism/proc/on_pre_drink(mob/living/carbon/human/vampire, mob/living/carbon/victim)
	SIGNAL_HANDLER
	if(HAS_TRAIT(victim, TRAIT_WORN_SILVER_PSICROSS))
		to_chat(vampire, span_silver("SILVER! HISSS!!!"))
		return COMPONENT_CANCEL_BLOOD_DRINK
	if(HAS_TRAIT(victim, TRAIT_SILVER_BLESSED))
		to_chat(vampire, span_silver("SILVER IN THE BLOOD! HISSS!!!"))
		return COMPONENT_CANCEL_BLOOD_DRINK

/datum/component/vampirism/proc/on_drank(mob/living/carbon/human/vampire, mob/living/carbon/victim)
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(feed), vampire, victim)
	return COMPONENT_BLOOD_DRINK_HANDLED

/// Mortal fare comes straight back up, and takes vitae with it
/datum/component/vampirism/proc/on_ate_food(mob/living/carbon/human/vampire, atom/food)
	SIGNAL_HANDLER
	to_chat(vampire, span_bloody("My dead stomach refuses mortal fare!"))
	vampire.adjust_bloodpool(-VAMPIRISM_FOOD_VITAE_LOSS)
	INVOKE_ASYNC(vampire, TYPE_PROC_REF(/mob/living/carbon, vomit), 0, TRUE, TRUE, 1, TRUE, FALSE, FALSE, TRUE)
	return COMPONENT_FOOD_REJECTED

/datum/component/vampirism/proc/on_digest_blood(mob/living/carbon/human/vampire, datum/reagent/blood/blood)
	SIGNAL_HANDLER
	if(!vitae_per_blood_tick)
		return
	if(istype(blood, /datum/reagent/blood/shitty))
		vampire.adjust_bloodpool(vitae_per_blood_tick * 0.25)
		if(prob(5))
			to_chat(vampire, span_red("This will hardly do... I must procure a better source of lyfeblood..."))
	else
		vampire.adjust_bloodpool(vitae_per_blood_tick)
	return COMPONENT_BLOOD_DIGESTED

/// Blood of the other curses won't stay down. Returns TRUE if the victim's did not
/datum/component/vampirism/proc/gags_on(mob/living/carbon/human/vampire, mob/living/carbon/victim)
	if(!victim.mind?.has_antag_datum(/datum/antagonist/werewolf) && !(victim.stat != DEAD && victim.mind?.has_antag_datum(/datum/antagonist/zombie)))
		return FALSE
	vampire.retch_blood()
	return TRUE

/// What a mouthful of the victim's blood does for the vampire
/datum/component/vampirism/proc/feed(mob/living/carbon/human/vampire, mob/living/carbon/victim)
	var/datum/antagonist/vampire/VDrinker = vampire.mind?.has_antag_datum(/datum/antagonist/vampire)
	var/datum/antagonist/vampire/VVictim = victim.mind?.has_antag_datum(/datum/antagonist/vampire)
	if(!VDrinker)
		return

	if(gags_on(vampire, victim))
		return

	if(VVictim)
		to_chat(vampire, span_userdanger("<b>YOU TRY TO COMMIT DIABLERIE ON [victim].</b>"))

	var/blood_handle
	if(victim.stat == DEAD)
		blood_handle |= BLOOD_PREFERENCE_DEAD
	else
		blood_handle |= BLOOD_PREFERENCE_LIVING

	if(victim.job in list("Priest", "Priestess", "Cleric", "Acolyte", "Templar", "Churchling", "Crusader", "Inquisitor"))
		blood_handle |= BLOOD_PREFERENCE_HOLY
	if(VVictim)
		blood_handle |= BLOOD_PREFERENCE_KIN
		blood_handle  &= ~BLOOD_PREFERENCE_LIVING

	vampire.clan?.handle_bloodsuck(vampire, blood_handle)

	if(victim.get_bloodpool() > 0)
		var/used_vitae = 150
		victim.set_blood_volume(max(victim.get_blood_volume() - 45, 0))
		if(victim.get_bloodpool() < used_vitae)  // We assume they're left with 250 vitae or less, so we take it all
			used_vitae = victim.get_bloodpool()
			to_chat(vampire, span_warning("...But alas, only leftovers..."))
		victim.adjust_bloodpool(-used_vitae)
		victim.adjust_hydration(- used_vitae * 0.1)
		if(victim.mind && !victim.clan)
			used_vitae = used_vitae * CLIENT_VITAE_MULTIPLIER
		vampire.adjust_bloodpool(used_vitae)
		vampire.adjust_hydration(used_vitae * 0.1)
	else // Successful diablerie, yes, you can become a vampire lord by sucking him dry. Intentional!
		if(VVictim)
			vampire.AdjustMasquerade(-1)
			message_admins("[ADMIN_LOOKUPFLW(vampire)] successfully Diablerized [ADMIN_LOOKUPFLW(victim)]")
			log_attack("[key_name(vampire)] successfully Diablerized [key_name(victim)].")
			to_chat(vampire, span_danger("I have... Consumed my kindred!"))
			var/victim_generation = victim.get_vampire_generation()
			if(victim_generation > generation)
				generation = victim_generation
			VDrinker.research_points += VVictim.research_points + VVictim.research_spent
			var/datum/component/vampire_torpor/victim_torpor = victim.GetComponent(/datum/component/vampire_torpor)
			if(victim_torpor)
				victim_torpor.die_for_good(ash = FALSE)
			else
				victim.death()
			victim.adjustBruteLoss(-50, TRUE)
			victim.adjustFireLoss(-50, TRUE)
			return
		else if(victim.get_blood_volume() < BLOOD_VOLUME_SURVIVE && victim.stat != DEAD)
			to_chat(vampire, span_warning("This sad sacrifice for your own pleasure affects something deep in your mind."))
			vampire.AdjustMasquerade(-1)
			victim.death()
			return

	if(siring_prompt_open)
		return
	if(!victim.clan && victim.mind && ishuman(victim) && !HAS_TRAIT(victim, TRAIT_UNLYCKERABLE) && generation > GENERATION_FLEDGLING && victim.get_blood_volume() <= BLOOD_VOLUME_BAD)
		siring_prompt_open = TRUE
		var/answer = alert(vampire, "Would you like to sire a new spawn?", "THE CURSE OF KAIN", "MAKE IT SO", "I RESCIND")
		siring_prompt_open = FALSE
		if(QDELETED(vampire) || QDELETED(victim))
			return
		if(answer != "MAKE IT SO")
			to_chat(vampire, span_warning("I decide [victim] is unworthy."))
		else
			INVOKE_ASYNC(victim, TYPE_PROC_REF(/mob/living/carbon/human, vampire_conversion_prompt), vampire)

/// Sets vampire eyes into them, remembering the colour of the ones they had for disguise purposes
/mob/living/carbon/human/proc/implant_vampire_eyes()
	var/list/eyecache = cache_eye_color()
	var/obj/item/organ/eyes/eyes = getorganslot(ORGAN_SLOT_EYES)
	if(eyes)
		eyes.Remove(src, TRUE)
		QDEL_NULL(eyes)
	eyes = new /obj/item/organ/eyes/night_vision/vampire
	eyes.Insert(src)
	set_eye_color(
		eyecache["eye_color"],
		eyecache["second_color"],
		TRUE,
	)

/// Reverts their eyes once they are un-vamped
/mob/living/carbon/human/proc/restore_mortal_eyes()
	var/obj/item/organ/eyes/eyes = getorganslot(ORGAN_SLOT_EYES)
	if(!istype(eyes, /obj/item/organ/eyes/night_vision/vampire))
		return

	var/eye_type = /obj/item/organ/eyes
	var/list/species_organs = dna?.species?.organs
	if(species_organs && species_organs[ORGAN_SLOT_EYES])
		eye_type = species_organs[ORGAN_SLOT_EYES]

	var/list/eyecache = cache_eye_color()
	eyes.Remove(src, TRUE)
	QDEL_NULL(eyes)
	eyes = new eye_type
	eyes.Insert(src)
	set_eye_color(
		eyecache["eye_color"],
		eyecache["second_color"],
		TRUE,
	)

/// The pale skin, dark hair and red eyes of the Curse
/mob/living/carbon/human/proc/take_vampire_look()
	skin_tone = "c9d3de"
	set_hair_color("#181a1d", null, null, null, null, FALSE)
	set_facial_hair_color("#181a1d", null, null, null, null, FALSE)
	set_eye_color("#FF0000", "#FF0000", TRUE)
	var/obj/item/organ/ears/ears = getorganslot(ORGAN_SLOT_EARS)
	ears?.accessory_colors = "#c9d3de"
	var/obj/item/organ/breasts/breasts = getorganslot(ORGAN_SLOT_BREASTS)
	breasts?.accessory_colors = "#c9d3de"
	update_body()
	update_body_parts(redraw = TRUE)

/// Rids them of the sun's scorn and the mortal guise, leaving them looking as they did before either
/mob/living/carbon/human/proc/remove_vampire_weaknesses()
	qdel(GetComponent(/datum/component/sunlight_vulnerability))
	var/datum/component/vampire_disguise/disguise = GetComponent(/datum/component/vampire_disguise)
	if(!disguise)
		return
	disguise.restore_original_appearance(src)
	qdel(disguise)
	update_body()
	update_body_parts(redraw = TRUE)
