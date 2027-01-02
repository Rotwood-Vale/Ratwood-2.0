// The window with the stats, traits, skills and subclasses of a class. The class itself is what it belongs to, so several can be open side by side to compare them

/datum/job/ui_state(mob/user)
	return GLOB.always_state

/datum/job/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ClassDetails", display_title || title)
		ui.set_autoupdate(FALSE)
		ui.open()

/datum/job/ui_static_data(mob/user)
	var/list/subclasses = list()
	for(var/subclass_type in get_all_subclass_types())
		var/datum/advclass/subclass = SSrole_class_handler.classes_by_type[subclass_type]
		if(subclass)
			subclasses += list(subclass.compile_details())
	return list(
		"title" = display_title || title,
		"shared" = compile_class_perks(job_stats, stat_ceilings, job_traits),
		"subclasses" = subclasses,
	)

/// Returns what the window shows about a subclass. Skills below journeyman are left out, except for combat
/datum/advclass/proc/compile_details()
	var/list/notable_skills = list()
	for(var/skill in subclass_skills)
		if(subclass_skills[skill] >= SKILL_LEVEL_JOURNEYMAN || ispath(skill, /datum/skill/combat))
			notable_skills[skill] = subclass_skills[skill]
	sortTim(notable_skills, GLOBAL_PROC_REF(cmp_numeric_dsc), TRUE)
	var/list/skills = list()
	for(var/datum/skill/skill as anything in notable_skills)
		skills += list(list("name" = initial(skill.name), "level" = SSskills.level_names_plain[notable_skills[skill]]))
	var/list/languages = list()
	for(var/datum/language/language as anything in subclass_languages)
		languages += initial(language.name)
	return list(
		"name" = name,
		"desc" = tutorial,
		"context" = extra_context,
		"perks" = compile_class_perks(subclass_stats, adv_stat_ceiling, traits_applied),
		"skills" = skills,
		"languages" = languages,
		"stashed_items" = assoc_to_keys(subclass_stashed_items),
	)

/// Returns the parts that classes and subclasses share: stat bonuses, the highest stats they can spawn with, and traits
/proc/compile_class_perks(list/stats, list/stat_limits, list/traits)
	var/list/trait_data = list()
	for(var/trait in traits)
		trait_data += list(list("name" = trait, "desc" = GLOB.roguetraits[trait]))
	return list(
		"stats" = compile_class_stats(stats),
		"stat_limits" = compile_class_stats(stat_limits),
		"traits" = trait_data,
	)

/// Returns a list of numbers by stat as a list the window can draw
/proc/compile_class_stats(list/stats)
	. = list()
	for(var/stat in stats)
		. += list(list("name" = capitalize(stat), "value" = stats[stat]))
