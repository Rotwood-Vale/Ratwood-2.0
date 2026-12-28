GLOBAL_LIST_INIT(statpacks, init_statpacks())

/datum/statpack
	/// Name of the statpack
	var/name 
	/// Flavor description of the statpack (don't include stat totals in this, we'll render them automatically)
	var/desc
	/// An associative list of only the stats we're altering. The value can also be a list to signify a range of values - maximum length of 2 for these.
	var/stat_array = list()

/datum/statpack/proc/apply_to_human(mob/living/carbon/human/recipient)
	if (recipient && recipient.mind)
		for (var/stat in stat_array)
			if (!islist(stat_array[stat]))
				var/value = stat_array[stat]
				recipient.change_stat(stat, value)
			else
				var/list/stat_range = stat_array[stat]
				recipient.change_stat(stat, rand(stat_range[1], stat_range[2]))
		record_featured_object_stat(FEATURED_STATS_STATPACKS, name)
		return TRUE
	return FALSE

/// Returns the stats this changes for the preferences window, each with the lowest and highest change it can give
/datum/statpack/proc/compile_stats()
	var/list/stats = list()
	for(var/stat in stat_array)
		var/change = stat_array[stat]
		var/list/range = islist(change) ? change : list(change, change)
		stats += list(list("name" = stat, "low" = range[1], "high" = range[2]))
	return stats
