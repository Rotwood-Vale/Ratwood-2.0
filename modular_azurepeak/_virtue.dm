GLOBAL_LIST_INIT(virtues, init_subtypes_assoc(/datum/virtue))

/datum/virtue
	parent_type = /datum/customization_trait
	var/configurable = FALSE

/datum/virtue/proc/configure(mob/user)
	return

/datum/virtue/proc/config_summary()
	return

/datum/virtue/proc/save_config()
	return list()

/datum/virtue/proc/load_config(list/data)
	return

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
