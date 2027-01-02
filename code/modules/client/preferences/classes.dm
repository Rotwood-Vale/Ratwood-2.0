/// Descriptions of every class for the Classes category, in the order they are listed. What depends on the player or the round is in compile_class_page(). It is made only once, so the window must not ask for it before SSjob has the classes
/datum/asset/json/class_options
	name = "class_options"

/datum/asset/json/class_options/generate()
	var/list/options = list()
	for(var/datum/job/job as anything in sortList(SSjob.occupations, GLOBAL_PROC_REF(cmp_job_display_asc)))
		var/department = (job.title in GLOB.villain_positions) ? "Villains" : SSjob.bitflag_to_department(job.department_flag)
		options += list(list(
			"title" = job.title,
			"desc" = job.tutorial,
			"department" = department,
			"color" = get_department_color(department),
			"has_details" = job.class_setup_examine,
		))
	return options

/// Returns the color a department of classes is listed in, or the one of villains
/proc/get_department_color(department)
	return JCOLOR_BY_DEPARTMENT[department] || "#c0504d"

/datum/preferences
	/// What the character view wears, a key of get_preview_outfits(). Null for the character's own look
	var/preview_outfit
	/// The last result of compile_class_page(), as checking every class is too slow for each refresh of the window. Null once something may have changed it
	var/list/class_page

/// Returns whether the Classes category offers a class. Maps set the classes they don't use to 0 slots, but villains only get theirs once the round is rolled
/datum/preferences/proc/is_class_offered(datum/job/job)
	return job.spawn_positions || (job.title in GLOB.villain_positions)

/// Returns the name of a class as this character is called in it
/datum/preferences/proc/get_class_name(datum/job/job)
	if(job.f_title && (read_preference(/datum/preference/choiced/listed/pronouns) in list(SHE_HER, THEY_THEM_F)))
		return job.f_title
	return job.display_title || job.title

/// Returns whether the player's quality only allows this class at low
/datum/preferences/proc/is_class_low_only(datum/job/job)
	#ifdef USES_PQ
	return job.required && !isnull(job.min_pq) && get_playerquality(parent?.ckey) < job.min_pq
	#else
	return FALSE
	#endif

/// Returns everything this player or character lacks to pick a class, each as a line of text. Empty when they can pick it. Joining during the round also needs a free slot, and the quality that otherwise only limits the level
/datum/preferences/proc/get_unmet_requirements(datum/job/job, latejoin = FALSE)
	. = list()
	if(!parent)
		return
	if(is_banned_from(parent.ckey, job.title) || (!job.bypass_jobban && parent.blacklisted()))
		. += "You are banned from this class."
	if(CONFIG_GET(flag/usewhitelist) && job.whitelist_req && !parent.whitelisted())
		. += "Only for whitelisted players."
	if(job.plevel_req > parent.patreonlevel())
		. += "Only for donators of level [job.plevel_req] and up. Yours is [parent.patreonlevel()]."
	var/playtime_left = job.required_playtime_remaining(parent)
	if(playtime_left)
		. += "Playtime: [get_exp_format(playtime_left)] more as [job.get_exp_req_type()]."
	if(!job.player_old_enough(parent))
		. += "Account age: [job.available_in_days(parent)] more days."
	#ifdef USES_PQ
	if(!job.required || latejoin)
		var/quality = get_playerquality(parent.ckey)
		if(!isnull(job.min_pq) && quality < job.min_pq)
			. += "PQ: at least [job.min_pq]. Yours is [quality]."
		if(!isnull(job.max_pq) && quality > job.max_pq)
			. += "PQ: at most [job.max_pq]. Yours is [quality]."
	#endif
	. += get_character_mismatches(job)
	if(lastclass == job.title && !job.bypass_lastclass)
		. += "You played this class last time."
	if(job.same_job_respawn_delay && world.time < GLOB.job_respawn_delays[parent.ckey])
		. += "You can join as this again in [DisplayTimeText(GLOB.job_respawn_delays[parent.ckey] - world.time)]."
	if(latejoin && !job.special_check_latejoin(parent))
		. += "Can't be joined during the round."
	if(latejoin && job.total_positions != -1 && job.current_positions >= job.total_positions)
		. += "Every slot is taken."
	var/mob/dead/new_player/new_player = parent.mob
	if(length(.) || !istype(new_player))
		return
	var/result = new_player.IsJobUnavailable(job.title, latejoin)
	if(result != JOB_AVAILABLE && result != JOB_UNAVAILABLE_SLOTFULL)
		. += get_job_unavailable_error_message(result, get_class_name(job), parent.ckey)

/// Returns what about this character keeps it from a class, each as a line of text saying what the class allows
/datum/preferences/proc/get_character_mismatches(datum/job/job)
	. = list()
	if((length(job.allowed_races) && !(pref_species.type in job.allowed_races)) || (pref_species.type in job.disallowed_races))
		. += "Species: [describe_allowed_species(job)]. Yours is [pref_species.name]."
	var/list/body_types = job.get_allowed_body_types(pref_species)
	if(length(body_types) && !(read_preference(/datum/preference/choiced/body_type) in body_types))
		. += "Body type: [(MALE in body_types) ? "Masculine" : "Feminine"]."
	var/age = read_preference(/datum/preference/choiced/by_species/age)
	if(length(job.allowed_ages) && !(age in job.allowed_ages))
		. += "Age: [english_list(job.allowed_ages, and_text = " or ")]. Yours is [age]."
	var/patron_type = read_preference(/datum/preference/patron)
	if(length(job.allowed_patrons) && !(patron_type in job.allowed_patrons))
		var/datum/patron/patron = GLOB.patronlist[patron_type]
		. += "Patron: [describe_allowed_patrons(job)]. Yours is [patron?.name || "none"]."
	for(var/datum/virtue/held as anything in list(virtue, virtuetwo))
		if(held?.type in job.virtue_restrictions)
			. += "Not with the virtue [held.name]."
	for(var/datum/charflaw/vice as anything in vices)
		if(vice.type in job.vice_restrictions)
			. += "Not with the vice [vice.name]."

/// Returns the species a class allows as text, or those it refuses if they are fewer
/proc/describe_allowed_species(datum/job/job)
	var/list/allowed = list()
	var/list/refused = list()
	for(var/species_name in get_selectable_species())
		var/species_type = GLOB.species_list[species_name]
		if((length(job.allowed_races) && !(species_type in job.allowed_races)) || (species_type in job.disallowed_races))
			refused += species_name
		else
			allowed += species_name
	if(length(refused) < length(allowed))
		return "any but [english_list(refused, and_text = " or ")]"
	return english_list(allowed, "none you can choose", " or ")

/// Returns the patrons a class allows as text, with the name of the faith where it allows all of them
/proc/describe_allowed_patrons(datum/job/job)
	var/list/allowed = list()
	for(var/faith_type in GLOB.preference_faiths)
		var/datum/faith/faith = GLOB.preference_faiths[faith_type]
		var/list/names = list()
		var/whole_faith = TRUE
		for(var/patron_type in GLOB.patrons_by_faith[faith_type])
			var/datum/patron/patron = GLOB.patronlist[patron_type]
			if(!patron.name || patron.disabled_patron)
				continue
			if(patron_type in job.allowed_patrons)
				names += patron.name
			else
				whole_faith = FALSE
		allowed += whole_faith && length(names) > 1 ? "any of the [faith.name]" : names
	return english_list(allowed, "none you can choose", " or ")

/// Returns what the Classes category shows
/datum/preferences/proc/compile_class_page()
	if(class_page)
		return class_page
	var/list/classes = list()
	for(var/datum/job/job as anything in SSjob.occupations)
		if(!is_class_offered(job))
			continue
		var/title = job.title
		classes[title] = list(
			"name" = get_class_name(job),
			"level" = job_preferences[title] || 0,
			"slots" = SSgamemode.modifiers_rolled && (title in GLOB.villain_positions) ? job.total_positions : job.spawn_positions,
			"contribution" = job.round_contrib_points,
			"needs" = get_unmet_requirements(job),
			"banned" = is_banned_from(parent?.ckey, title),
			"low_only" = is_class_low_only(job),
		)
	class_page = list(
		"classes" = classes,
		"roles" = compile_villain_roles(),
		"greater_villains" = parent?.holder && SSgamemode.modifiers_rolled ? SSgamemode.get_greater_villains() : null,
		"random_class" = joblessrole == BERANDOMJOB,
		"last_class" = lastclass,
	)
	return class_page

/// Returns the names of the outfits the character view can wear, by their id
/datum/preferences/proc/compile_preview_outfits()
	var/list/outfits = list()
	var/list/sources = get_preview_outfits()
	for(var/outfit in sources)
		var/datum/job/job = sources[outfit]
		var/datum/advclass/subclass = sources[outfit]
		outfits += list(list("value" = outfit, "name" = istype(job) ? get_class_name(job) : subclass.name))
	return outfits

/// Returns the special roles for the Classes category
/datum/preferences/proc/compile_villain_roles()
	var/list/roles = list()
	var/banned_from_all = is_banned_from(parent?.ckey, ROLE_SYNDICATE)
	for(var/role in GLOB.special_roles_rogue)
		var/block = get_villain_role_block(role)
		roles += list(list(
			"role" = role,
			"name" = capitalize(role),
			"enabled" = (role in be_special),
			"banned" = banned_from_all || is_banned_from(parent?.ckey, role),
			"needs" = block ? list(block) : list(),
		))
	return roles

/// Returns why this player can't enable a special role, or null if they can
/datum/preferences/proc/get_villain_role_block(role)
	if(!parent)
		return null
	if(is_banned_from(parent.ckey, list(role, ROLE_SYNDICATE)))
		return "You are banned from this role."
	if(CONFIG_GET(flag/use_age_restriction_for_jobs))
		var/days_left = get_remaining_days(parent)
		if(days_left)
			return "Account age: [days_left] more days."
	return null

/// Sets how much the player wants a class, from the preferences window. 0 is never. Returns whether it changed
/datum/preferences/proc/choose_class_level(title, level)
	var/datum/job/job = SSjob.GetJob(title)
	if(!job || !is_class_offered(job) || !(level in list(0, JP_LOW, JP_MEDIUM, JP_HIGH)))
		return FALSE
	if(SSticker.job_change_locked)
		to_chat(parent, span_warning("The round is starting, so classes can't be changed."))
		return FALSE
	if(level && length(get_unmet_requirements(job)))
		return FALSE
	if(level > JP_LOW && is_class_low_only(job))
		return FALSE
	SetJobPreferenceLevel(job, level)
	if(!(preview_outfit in get_preview_outfits()))
		preview_outfit = null
	on_character_changed()
	return TRUE

/// Turns a special role on or off, from the preferences window. Returns whether it changed
/datum/preferences/proc/toggle_villain_role(role)
	if(!(role in GLOB.special_roles_rogue))
		return FALSE
	if(role in be_special)
		be_special -= role
	else if(get_villain_role_block(role))
		return FALSE
	else
		be_special += role
	on_character_changed(FALSE)
	return TRUE

/// Returns the class set to the highest level that this map has, or null without one
/datum/preferences/proc/get_top_class()
	var/datum/job/top_job
	for(var/title in job_preferences)
		var/datum/job/job = SSjob.GetJob(title)
		if(job && is_class_offered(job) && (!top_job || job_preferences[title] > job_preferences[top_job.title]))
			top_job = job
	return top_job

/// Returns the outfits the character view can wear, the ones of the top class and its subclasses, by an id for the window. Leaves out those that show nothing. The Jester keeps his secret
/datum/preferences/proc/get_preview_outfits()
	var/datum/job/job = get_top_class()
	if(!job || istype(job, /datum/job/roguetown/jester))
		return list()
	var/list/outfits = list()
	if(outfit_has_clothes(job.outfit) || outfit_has_clothes(job.outfit_female) || outfit_has_clothes(job.visuals_only_outfit))
		outfits["[job.type]"] = job
	for(var/subclass_type in job.job_subclasses)
		var/datum/advclass/subclass = SSrole_class_handler.classes_by_type[subclass_type]
		if(outfit_has_clothes(subclass?.outfit))
			outfits["[subclass_type]"] = subclass
	return outfits

/// Returns whether an outfit names any clothes itself. Many only put them on in pre_equip(), which previews skip as it may ask the player to choose, so there is nothing to show
/proc/outfit_has_clothes(datum/outfit/outfit)
	return outfit && (initial(outfit.uniform) || initial(outfit.suit) || initial(outfit.cloak) || initial(outfit.head) || initial(outfit.shoes) || initial(outfit.neck) || initial(outfit.gloves) || initial(outfit.wrists) || initial(outfit.mask) || initial(outfit.belt) || initial(outfit.shirt) || initial(outfit.armor) || initial(outfit.pants))

/// Changes what the character view wears. Null is the character's own look. Returns whether it changed
/datum/preferences/proc/choose_preview_outfit(outfit)
	if(outfit && !(outfit in get_preview_outfits()))
		return FALSE
	preview_outfit = outfit || null
	queue_window_preview()
	return TRUE

/// Sets a class to a level, moving any other class off high for a new high one. 0 removes it
/datum/preferences/proc/SetJobPreferenceLevel(datum/job/job, level)
	if(!level)
		job_preferences -= job.title
		return
	if(level == JP_HIGH)
		for(var/other in job_preferences)
			if(job_preferences[other] == JP_HIGH)
				job_preferences[other] = JP_MEDIUM
	job_preferences[job.title] = level

/// Sets every class to never
/datum/preferences/proc/ResetJobs()
	job_preferences = list()
	class_page = null

/// Offers to pay for playing the class of the last round again
/datum/preferences/proc/ResetLastClass(mob/user)
	if(!lastclass)
		return
	if(tgui_alert(user, "Use 2 Triumphs to play as [lastclass] again?", "Play Again", list("Do It", "Cancel")) != "Do It" || !lastclass || !user?.client)
		return
	if(user.get_triumphs() < 2)
		to_chat(user, span_warning("I haven't TRIUMPHED enough."))
		return
	user.adjust_triumphs(-2)
	lastclass = null
	class_page = null
	save_preferences()
	update_preference_windows()

/// Tells the player in chat why they are banned from a class or role
/datum/preferences/proc/show_ban_details(mob/user, role)
	var/list/ban_details = is_banned_from_with_details(user.ckey, user.client.address, user.client.computer_id, role)
	var/admin = FALSE
	if(GLOB.admin_datums[user.ckey] || GLOB.deadmins[user.ckey])
		admin = TRUE
	for(var/i in ban_details)
		if(admin && !text2num(i["applies_to_admins"]))
			continue
		ban_details = i
		break //we only want to get the most recent ban's details
	if(ban_details && ban_details.len)
		var/expires = "This is a permanent ban."
		if(ban_details["expiration_time"])
			expires = " The ban is for [DisplayTimeText(text2num(ban_details["duration"]) MINUTES)] and expires on [ban_details["expiration_time"]] (server time)."
		to_chat(user, span_danger("You, or another user of this computer or connection ([ban_details["key"]]) is banned from playing [role].<br>The ban reason is: [ban_details["reason"]]<br>This ban (BanID #[ban_details["id"]]) was applied by [ban_details["admin_key"]] on [ban_details["bantime"]] during round ID [ban_details["round_id"]].<br>[expires]"))
