GLOBAL_LIST_INIT(virtues, init_subtypes_assoc(/datum/virtue))

/datum/virtue
	parent_type = /datum/customization_trait

/proc/apply_virtue(mob/living/carbon/human/recipient, datum/virtue/virtue_type)
	if(!virtue_type.fits_or_warn(recipient))
		return
	if (!virtue_type.check_triumphs(recipient))
		return
	virtue_type.apply_generic_effects(recipient)
	record_featured_object_stat(FEATURED_STATS_VIRTUES, virtue_type.name)

/datum/virtue/none
	name = "None"
	desc = "Without virtue."
