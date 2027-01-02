/// How often an open window checks for changes, as checking every class is slow
#define LATE_JOIN_REFRESH_TIME (5 SECONDS)

/// The window for picking a class to join a round in progress as
/datum/late_join
	/// The player it belongs to
	var/mob/dead/new_player/player
	/// Whether it lists the villain classes instead of the others
	var/villains = FALSE
	/// The last result of compile_groups()
	var/list/groups
	/// What has_changed() last saw, encoded. Null after the window was opened
	var/last_seen
	/// Runs until has_changed() looks again
	COOLDOWN_DECLARE(refresh_cooldown)

/datum/late_join/New(mob/dead/new_player/player)
	src.player = player

/datum/late_join/Destroy()
	SStgui.close_uis(src)
	player = null
	return ..()

/datum/late_join/ui_state(mob/user)
	return GLOB.always_state

/datum/late_join/ui_status(mob/user, datum/ui_state/state)
	return user == player && !player.spawning && SSticker.IsRoundInProgress() ? UI_INTERACTIVE : UI_CLOSE

/// Updates pass the open window as ui. They are only sent when something changed, or when groups was cleared to ask for it
/datum/late_join/ui_interact(mob/user, datum/tgui/ui)
	if(ui?.initialized && groups && ui_status(user) == UI_INTERACTIVE && !has_changed(user))
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "LateJoin", "Choose Class")
		ui.open()

/datum/late_join/ui_assets(mob/user)
	return list(get_asset_datum(/datum/asset/json/class_options))

/datum/late_join/ui_data(mob/user)
	if(!groups)
		groups = compile_groups()
	return list(
		"villains" = villains,
		"duration" = world.time - SSticker.round_start_time,
		"groups" = groups,
		"greater_villains" = compile_greater_villains(user),
	)

/// Makes the classes again every LATE_JOIN_REFRESH_TIME. Returns whether that or the greater villains changed. The window counts the round duration by itself
/datum/late_join/proc/has_changed(mob/user)
	if(!COOLDOWN_FINISHED(src, refresh_cooldown))
		return FALSE
	COOLDOWN_START(src, refresh_cooldown, LATE_JOIN_REFRESH_TIME)
	groups = compile_groups()
	var/seen = json_encode(list(groups, compile_greater_villains(user)))
	if(seen == last_seen)
		return FALSE
	last_seen = seen
	return TRUE

/// Returns the greater villains for an admin looking at the villain classes, otherwise null
/datum/late_join/proc/compile_greater_villains(mob/user)
	return villains && user.client?.holder && SSgamemode.modifiers_rolled ? SSgamemode.get_greater_villains() : null

/datum/late_join/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/title = params["title"]
	if(!is_offered(title))
		return FALSE
	switch(action)
		if("join")
			groups = null
			INVOKE_ASYNC(player, TYPE_PROC_REF(/mob/dead/new_player, try_join_as), title)
			return TRUE
		if("show_details")
			var/datum/job/job = SSjob.GetJob(title)
			if(job?.class_setup_examine)
				job.ui_interact(player)
	return FALSE

/// Shows the window with the villain classes or with the others
/datum/late_join/proc/open(villains)
	src.villains = villains
	groups = null
	last_seen = null
	COOLDOWN_START(src, refresh_cooldown, LATE_JOIN_REFRESH_TIME)
	ui_interact(player)

/// Returns whether the window lists a class
/datum/late_join/proc/is_offered(title)
	for(var/list/group as anything in groups)
		for(var/list/class as anything in group["classes"])
			if(class["title"] == title)
				return TRUE
	return FALSE

/// Returns the classes to list by department. During a siege there is only its own class
/datum/late_join/proc/compile_groups()
	if(has_world_trait(/datum/world_trait/skeleton_siege))
		return list(compile_siege_group("Skeleton", "BECOME AN EVIL SKELETON"))
	if(has_world_trait(/datum/world_trait/goblin_siege))
		return list(compile_siege_group("Goblin", "BECOME A GOBLIN"))
	if(villains)
		var/list/group = SSgamemode.modifiers_rolled ? compile_group("Villains", GLOB.villain_positions) : null
		return group ? list(group) : list()
	var/list/titles_by_department = list(
		"Noblemen" = GLOB.noble_positions,
		"Courtiers" = GLOB.courtier_positions,
		"Garrison" = GLOB.garrison_positions,
		"Church" = GLOB.church_positions,
		"Dreamers" = GLOB.dreamer_positions,
		"Inquisition" = GLOB.inquisition_positions,
		"Yeomen" = GLOB.yeoman_positions,
		"Peasants" = GLOB.peasant_positions,
		"Wanderers" = GLOB.wanderer_positions,
		"Sidefolk" = GLOB.youngfolk_positions,
		"Tribe" = GLOB.tribal_positions,
	)
	. = list()
	for(var/department in titles_by_department)
		var/list/group = compile_group(department, titles_by_department[department])
		if(group)
			. += list(group)

/// Returns a department with the classes the player can join as, or null without any. Villains and classes that always show stay listed with what they need
/datum/late_join/proc/compile_group(department, list/titles)
	var/datum/preferences/prefs = player.client?.prefs
	if(!prefs)
		return null
	var/list/classes = list()
	for(var/title in titles)
		var/datum/job/job = SSjob.GetJob(title)
		if(!job || (villains && !job.total_positions))
			continue
		var/available = player.IsJobUnavailable(title, TRUE) == JOB_AVAILABLE
		if(!available && !villains && !job.always_show_on_latechoices)
			continue
		var/list/clashes = list()
		var/list/blocked_subclasses = job.get_blocked_subclasses(player.client)
		for(var/subclass in blocked_subclasses)
			clashes += "[subclass]: [english_list(blocked_subclasses[subclass])]"
		classes += list(list(
			"title" = title,
			"name" = prefs.get_class_name(job),
			"current" = job.current_positions,
			"total" = job.total_positions,
			"needs" = available ? list() : prefs.get_unmet_requirements(job, TRUE),
			"limited_subclasses" = job.get_limited_subclasses(),
			"clashes" = clashes,
		))
	if(!length(classes))
		return null
	return list("name" = department, "color" = get_department_color(department), "classes" = classes)

/// Returns the only group during a siege
/datum/late_join/proc/compile_siege_group(title, name)
	return list(
		"name" = "Siege",
		"color" = get_department_color("Villains"),
		"classes" = list(list("title" = title, "name" = name, "current" = 0, "total" = -1, "needs" = list(), "limited_subclasses" = list(), "clashes" = list())),
	)

#undef LATE_JOIN_REFRESH_TIME
