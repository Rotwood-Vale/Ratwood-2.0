/proc/get_soil_on_turf(turf/target_turf)
	for(var/atom/movable/movable as anything in target_turf.contents)
		// Soil does not have subtypes
		if(movable.type == /obj/structure/soil)
			return movable
	return null

/proc/get_farming_effort_divisor(mob/user)
	return (1 / get_farming_effort_multiplier(user))

/proc/get_farming_effort_multiplier(mob/user, factor = 2)
	return (10 + (user.get_skill_level(/datum/skill/labor/farming) * factor)) * 0.1

/proc/get_farming_do_time(mob/user, time)
	return time / get_farming_effort_multiplier(user, 3)

/// Gets the amount of time to till soil, defaults to `3 SECONDS` and scales off farming skill over jman
/proc/get_hoe_tilling_time(mob/user)
	. = 3 SECONDS
	if(!user)
		return
	var/farming_skill = user.get_skill_level(/datum/skill/labor/farming)
	if(farming_skill < SKILL_LEVEL_JOURNEYMAN)
		return
	return 2 SECONDS - ((farming_skill - SKILL_LEVEL_JOURNEYMAN) * 0.5 SECONDS)

/proc/get_cooking_effort_multiplier(mob/user, factor = 2)
	return (10 + (user.get_skill_level(/datum/skill/craft/cooking) * factor)) * 0.1

/proc/get_cooking_do_time(mob/user, time)
	return time / get_cooking_effort_multiplier(user, 3)

/proc/get_hunting_effort_multiplier(mob/user, factor = 2)
	return (10 + (user.get_skill_level(/datum/skill/misc/hunting) * factor)) * 0.1

/proc/get_hunting_do_time(mob/user, time)
	return time / get_hunting_effort_multiplier(user, 3)

/proc/apply_farming_fatigue(mob/user, fatigue_amount)
	var/multiplier = get_farming_effort_multiplier(user)
	user.stamina_add(fatigue_amount / multiplier)

/proc/adjust_experience(mob/user, skill_type, exp_amount)
	user.adjust_experience(skill_type, exp_amount)

/proc/add_sleep_experience(mob/user, skill_type, exp_amount)
	user.mind.add_sleep_experience(skill_type, exp_amount)
