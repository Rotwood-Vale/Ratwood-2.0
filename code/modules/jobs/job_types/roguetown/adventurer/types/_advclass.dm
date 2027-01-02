/datum/advclass
	var/name
	var/examine_name			// Optional. Different name shown when examining (defaults to name if not set)
	var/list/classes
	var/outfit
	var/tutorial = "Choose me!"
	var/list/allowed_sexes
	var/list/allowed_races = RACES_ALL_KINDS
	var/list/disallowed_races = null
	var/list/allowed_patrons
	var/list/allowed_ages
	var/pickprob = 100
	var/maximum_possible_slots = -1
	var/total_slots_occupied = 0
	var/min_pq = -100
	var/class_select_category

	var/horse = FALSE
	var/vampcompat = TRUE
	var/list/traits_applied
	var/cmode_music

	var/noble_income = FALSE //Passive income every day from noble estate

	var/pure_heart = FALSE

	/// This class is immune to species-based swapped gender locks
	var/immune_to_genderswap = FALSE

	//What categories we are going to sort it in
	var/list/category_tags = list(CTAG_DISABLED)

	/// Whether this class will apply the adaptive name to the job it belongs to.
	var/adaptive_name = FALSE

	/// Stat ceilings for the specific subclass.
	var/list/adv_stat_ceiling

	/// Subclass stat bonuses.
	var/list/subclass_stats

	/// Subclass skills. Everything here is leveled UP TO using adjust_skillrank_up_to EX. list(/datum/skill = SKILL_LEVEL_JOURNEYMAN)
	var/list/subclass_skills

	/// Subclass languages.
	var/list/subclass_languages

	/// Subclass virtues.
	var/list/subclass_virtues

	/// Spellpoints. If More than 0, Gives Prestidigitation & the Learning Spell.

	/// Subclass social rank, used to overwrite the job social rank
	var/subclass_social_rank

	/// List of items to put in an item stash
	var/list/subclass_stashed_items = list()

	/// Extra fluff added to the role explanation in class selection.
	var/extra_context

	/// Virtues this subclass cannot take.
	var/list/virtue_restrictions
	/// Vices this subclass cannot take.
	var/list/vice_restrictions

	/// Set to FALSE to skip apply_character_post_equipment() which applies virtue, flaw, loadout
	var/applies_post_equipment = TRUE
	/// Mage aspect system config. If set, opens the Grimoire on learnspell.
	/// Keys: "mastery" (bool), "major" (int), "minor" (int), "utilities" (int)
	var/list/subclass_mage_aspects

	var/datum/class_age_mod/age_mod = null

	var/tempo_capable = TRUE

/datum/advclass/New()
	if(ispath(age_mod) && !istype(age_mod))
		var/datum/class_age_mod/newmod = new age_mod()
		age_mod = newmod
	. = ..()

/datum/advclass/proc/equipme(mob/living/carbon/human/H, dummy = FALSE)
	// input sleeps....
	set waitfor = FALSE
	if(!H)
		return FALSE

	if(outfit)
		var/datum/outfit/O = new outfit
		O.skip_pre_equip = dummy
		H.equipOutfit(O, dummy)

		if(dummy)	//This means we're doing a Char Sheet preview. We don't need to equip the dummy with anything else, the outfits are likely to runtime on their own.
			return

	post_equip(H)

	H.advjob = name

	var/turf/TU = get_turf(H)
	if(TU)
		if(horse)
			new horse(TU)

	for(var/trait in traits_applied)
		if(trait in H.dna.species.banned_traits)
			continue
		ADD_TRAIT(H, trait, ADVENTURER_TRAIT)
	if(H.client && (HAS_TRAIT(H, TRAIT_MEDIUMARMOR) || HAS_TRAIT(H, TRAIT_HEAVYARMOR)))
		H.def_intent_change(INTENT_PARRY)

	if(noble_income)
		var/already_has_income = (H in SStreasury.noble_incomes)
		SStreasury.noble_incomes[H] = noble_income
		SStreasury.grant_estate_income(H, noble_income, !already_has_income)

	if(adaptive_name)
		H.adaptive_name = TRUE

	if(length(subclass_languages))
		for(var/lang in subclass_languages)
			H.grant_language(lang)

	if(length(subclass_stats))
		for(var/stat in subclass_stats)
			H.change_stat(stat, subclass_stats[stat])

	if(length(subclass_skills))
		for(var/skill in subclass_skills)
			H.adjust_skillrank_up_to(skill, subclass_skills[skill], TRUE)

	if(length(subclass_stashed_items))
		if(!H.mind)
			return
		for(var/stashed_item in subclass_stashed_items)
			H.mind?.special_items[stashed_item] = subclass_stashed_items[stashed_item]
	// Set up spell systems before virtues so Arcyne Potential can detect and add to them
	if(LAZYLEN(subclass_mage_aspects))
		H.mind?.setup_mage_aspects(subclass_mage_aspects.Copy())

	if(subclass_social_rank)
		H.social_rank = subclass_social_rank
		// Nobility can write beyond the Vale.
		if(subclass_social_rank >= SOCIAL_RANK_NOBLE)
			H.mind?.AddSpell(new /obj/effect/proc_holder/spell/self/call_messenger_bird)

	if(pure_heart)
		H.purity = TRUE

	// After the end of adv class equipping, apply a SPECIAL trait if able

	if(length(subclass_virtues))
		for(var/virtue in subclass_virtues)
			apply_virtue(H, new virtue)

	if(age_mod)
		if(istype(age_mod))
			age_mod.apply_age_mod(H)

	if(applies_post_equipment)
		if(H.dna?.species?.id == "gnoll")
			// Gnolls should be built only from gnoll-specific prefs, not base-slot virtue/flaw/race bonus state.
			H.apply_gnoll_preferences(FALSE)
		else
			apply_character_post_equipment(H)
	// equipme can sleep on class choices; start at its actual end, not in its caller.
	H.mind?.start_spawn_triumph_refund()

/datum/advclass/proc/post_equip(mob/living/carbon/human/H)
	SScrediticons.queue_capture(H)
	if(cmode_music)
		H.cmode_music = cmode_music

	//OV edit
	if(isooze(H))
		H.mind.AddSpell(new /obj/effect/proc_holder/spell/targeted/shapeshift/ooze)
	//OV edit end

/*
	Whoa! we are checking requirements here!
	On the datum! Wow!
*/
/datum/advclass/proc/check_requirements(mob/living/carbon/human/H)

	var/datum/species/pref_species = H.dna.species
	var/list/local_allowed_sexes = list()
	if(length(allowed_sexes))
		local_allowed_sexes |= allowed_sexes
	if(!immune_to_genderswap && pref_species?.gender_swapping)
		if(MALE in allowed_sexes)
			local_allowed_sexes -= MALE
			local_allowed_sexes += FEMALE
		if(FEMALE in allowed_sexes)
			local_allowed_sexes -= FEMALE
			local_allowed_sexes += MALE
	if(length(local_allowed_sexes) && !(H.gender in local_allowed_sexes))
		return FALSE

	if(length(allowed_races) && !(H.dna.species.type in allowed_races))
		return FALSE

	if(length(disallowed_races) && (H.dna.species.type in disallowed_races))
		return FALSE

	if(length(allowed_ages) && !(H.age in allowed_ages))
		return FALSE

	if(length(allowed_patrons) && !(H.patron.type in allowed_patrons))
		return FALSE

	if(maximum_possible_slots > -1)
		if(total_slots_occupied >= maximum_possible_slots)
			return FALSE

	if(length(virtue_restrictions) && H.client)
		for(var/virtuetype in virtue_restrictions)
			if(istype(H.client.prefs?.virtue, virtuetype) || istype(H.client.prefs?.virtuetwo, virtuetype))
				return FALSE

	#ifdef USES_PQ
	if(min_pq != -100) // If someone sets this we actually do the check.
		if(!(get_playerquality(H.client.ckey) >= min_pq))
			return FALSE
	#endif

	if(prob(pickprob))
		return TRUE

// Basically the handler has a chance to plus up a class, heres a generic proc you can override to handle behavior related to it.
// For now you just get an extra stat in everything depending on how many plusses you managed to get.
/datum/advclass/proc/boost_by_plus_power(plus_factor, mob/living/carbon/human/H)
	for(var/S in MOBSTATS)
		H.change_stat(S, plus_factor)


//Final proc in the set for really silly shit
///datum/advclass/proc/extra_slop_proc_ending(mob/living/carbon/human/H)

