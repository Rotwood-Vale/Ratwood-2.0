// Shared base for /datum/virtue and /datum/quirk.
/datum/customization_trait
	/// What it's called.
	var/name
	/// A brief, in-character description of what it does.
	var/desc
	/// A list containing any traits we need to add to the mob.
	var/list/added_traits = list()
	/// An associative list containing any skills we want to adjust. You can also pass list objects into this in the following format: list(SKILL_TYPE, SKILL_INCREASE, SKILL_MAXIMUM) as needed.
	var/list/added_skills = list()
	/// An associative list containing any items we want to add to our stash.
	var/list/added_stashed_items = list()
	/// A list containing any extra languages we need to add to the mob.
	var/list/added_languages = list()
	/// An associative list containing any extra stats we need to add to the mob. NOTE: GENERALLY should not add stats unless it imposes serious downsides.
	var/list/added_stats = list()
	/// The cost of application in TRIUMPH points, if any.
	var/triumph_cost = 0
	/// A custom addendum explaining what it does outside of the trait / skill adjustments.
	var/custom_text
	/// Mutually exclusive virtues. Virtue packs are automatically considered.
	var/list/incompatible_virtues = list()
	/// Mutually exclusive quirks.
	var/list/incompatible_quirks = list()
	/// Mutually exclusive vices.
	var/list/incompatible_vices = list()
	/// If someone already has traits deemed incompatible, don't apply the quirk at all.
	var/list/incompatible_traits = list()
	/// Prosthetic limb types that replace the recipient's own limbs when this is applied.
	var/list/fitted_prosthetics = list()

/datum/customization_trait/New()
	. = ..()
	if(triumph_cost)
		desc += " <b>Costs [triumph_cost] TRIUMPHS.</b>"

/datum/customization_trait/proc/apply_to_human(mob/living/carbon/human/recipient)
	return

/// Returns this pick's own choices as settings for the preferences window, made with feature_control(). Only "choiced" and "text" settings are supported, and only what is listed here can be changed
/datum/customization_trait/proc/get_controls(datum/preferences/prefs)
	return list()

/// Stores a choice that was checked against get_controls(), by default in the variable of the same name
/datum/customization_trait/proc/set_control(key, value)
	vars[key] = value

/// Returns this pick's own choices as they are saved, or nothing if it has none
/datum/customization_trait/proc/save_config()
	return

/// Restores what save_config() returned. data is null if nothing was saved. save_data is the save it came from, for choices once stored elsewhere
/datum/customization_trait/proc/load_config(list/data, list/save_data)
	return

/// Returns this type and those it brings along, for the lists of incompatible virtues
/datum/customization_trait/proc/get_granted_types()
	return list(type)

/// Returns whether our lists rule out having the other pick as well. The other pick has lists of its own to check
/datum/customization_trait/proc/conflicts_with(datum/customization_trait/other)
	return length(incompatible_virtues & other.get_granted_types()) || (other.type in incompatible_quirks)

/// Returns everything players should know before picking this, for the preferences window
/datum/customization_trait/proc/get_description_html()
	var/list/lines = list("<b>[name]</b>", desc)
	if(custom_text)
		lines += "<br>[replacetext(custom_text, "\n", "<br>")]"
	if(length(added_traits))
		lines += "<br><b>Traits</b>"
		for(var/trait in added_traits)
			lines += "[trait]: [GLOB.roguetraits[trait]]"
	if(length(added_skills))
		lines += "<br><b>Skills</b>"
		for(var/skill in added_skills)
			var/list/skill_block = skill
			var/datum/skill/skill_type = islist(skill) ? skill_block[1] : skill
			lines += "[initial(skill_type.name)] +[islist(skill) ? "[skill_block[2]], up to [SSskills.level_names_plain[skill_block[3]]]" : added_skills[skill]]"
	if(length(added_stashed_items))
		lines += "<br><b>Stashed items</b><br>[added_stashed_items.Join(", ")]"
	return lines.Join("<br>")

/datum/customization_trait/proc/blocked_by_incompatible_traits(mob/living/carbon/human/recipient)
	for(var/trait in incompatible_traits)
		if(HAS_TRAIT(recipient, trait))
			return trait
	return FALSE

/// Whether this can be picked with the body set in these preferences. Ones that can't are hidden from the pickers and dropped from saved picks.
/datum/customization_trait/proc/fits_preferences(datum/preferences/prefs)
	return prosthetics_fit_preferences(prefs)

/// Whether the body set in these preferences can take our fitted prosthetics.
/datum/customization_trait/proc/prosthetics_fit_preferences(datum/preferences/prefs)
	for(var/limb_type in fitted_prosthetics)
		if(!prefs.can_fit_prosthetics(is_leg_bodypart(limb_type)))
			return FALSE
	return TRUE

/// Whether this can be applied to the recipient's body, telling them if it can't. Check this before charging for it.
/datum/customization_trait/proc/fits_or_warn(mob/living/carbon/human/recipient)
	return prosthetics_fit_or_warn(recipient)

/// Whether the recipient's body can take our fitted prosthetics, telling them if it can't.
/datum/customization_trait/proc/prosthetics_fit_or_warn(mob/living/carbon/human/recipient)
	if(!LAZYLEN(fitted_prosthetics))
		return TRUE
	var/datum/job/job = SSjob.GetJob(recipient.job)
	var/fits = !job?.no_virtue
	for(var/limb_type in fitted_prosthetics)
		if(!recipient.can_fit_prosthetics(is_leg_bodypart(limb_type)))
			fits = FALSE
	if(!fits)
		to_chat(recipient, span_warning("[name] cannot be fitted to my body. It will not be applied."))
	return fits

/datum/customization_trait/proc/fit_prosthetics(mob/living/carbon/human/recipient)
	for(var/limb_type in fitted_prosthetics)
		var/obj/item/bodypart/new_limb = new limb_type()
		var/obj/item/bodypart/old_limb = recipient.get_bodypart(new_limb.body_zone)
		new_limb.replace_limb(recipient, TRUE)
		qdel(old_limb)

// Shared proc for applying crap.
/datum/customization_trait/proc/apply_generic_effects(mob/living/carbon/human/recipient)
	if(blocked_by_incompatible_traits(recipient))
		return FALSE
	apply_to_human(recipient)
	fit_prosthetics(recipient)
	handle_traits(recipient)
	handle_skills(recipient)
	handle_stashed_items(recipient)
	handle_added_languages(recipient)
	handle_stats(recipient)
	return TRUE

/datum/customization_trait/proc/handle_traits(mob/living/carbon/human/recipient)
	if(!LAZYLEN(added_traits))
		return
	for(var/trait in added_traits)
		ADD_TRAIT(recipient, trait, TRAIT_VIRTUE)

/datum/customization_trait/proc/handle_skills(mob/living/carbon/human/recipient)
	if(!recipient.mind || !LAZYLEN(added_skills))
		return
	for(var/skill in added_skills)
		if(!islist(skill))
			recipient.adjust_skillrank(skill, added_skills[skill], TRUE)
		else
			var/list/skill_block = skill
			var/datum/skill/the_skill = skill_block[1]
			var/increase_by = skill_block[2]
			var/maximum_skill = skill_block[3]
			var/our_skill = recipient.get_skill_level(the_skill, ignore_squire_bonus = TRUE)
			if(our_skill < maximum_skill)
				if((our_skill + increase_by) > maximum_skill) // we'll be pushing it higher than our max with 1 addition, so lower increase_by
					increase_by = (maximum_skill - our_skill)
				recipient.adjust_skillrank(the_skill.type, increase_by, TRUE)
			else
				to_chat(recipient, span_notice("This cannot influence my skill with [LOWER_TEXT(the_skill.name)] any further."))

/datum/customization_trait/proc/handle_stashed_items(mob/living/carbon/human/recipient)
	if(!recipient.mind || !LAZYLEN(added_stashed_items))
		return
	for(var/stashed_item in added_stashed_items)
		recipient.mind?.special_items[stashed_item] = added_stashed_items[stashed_item]

/datum/customization_trait/proc/handle_added_languages(mob/living/carbon/human/recipient)
	if(!LAZYLEN(added_languages))
		return
	for(var/language in added_languages)
		recipient.grant_language(language)

/datum/customization_trait/proc/handle_stats(mob/living/carbon/human/recipient)
	if(!LAZYLEN(added_stats))
		return
	for(var/stat in added_stats)
		var/value = added_stats[stat]
		recipient.change_stat(stat, value)

/datum/customization_trait/proc/pick_stashed_instrument(mob/living/carbon/human/recipient)
	var/list/instruments = list()
	for(var/instrument_type in subtypesof(/obj/item/rogue/instrument))
		if(instrument_type == /obj/item/rogue/instrument/harp/handcarved)
			continue //Skip the donator personal item harp.
		else if(instrument_type == /obj/item/rogue/instrument/ztratocaster)
			continue // there can only be one.
		var/obj/item/rogue/instrument/instr = new instrument_type()
		instruments[instr.name] = instrument_type
		qdel(instr)  // Clean up the temporary instance

	var/chosen_name = input(recipient, "What instrument did I stash?", "STASH") as null|anything in instruments
	if(chosen_name)
		var/instrument_type = instruments[chosen_name]
		recipient.mind?.special_items[chosen_name] = instrument_type

/datum/customization_trait/proc/check_triumphs(mob/living/carbon/human/recipient)
	if(!triumph_cost)
		return TRUE

	if(!recipient.mind)
		return FALSE

	var/current_triumphs = recipient.get_triumphs()
	if(current_triumphs < triumph_cost)
		return FALSE

	recipient.spend_spawn_triumphs(triumph_cost)
	return TRUE
