/client/proc/view_rogue_manifest()
	var/dat
	dat += "<h3>Round ID: [GLOB.rogue_round_id]</h1>"
	for(var/X in GLOB.character_list)
		dat += "[GLOB.character_list[X]]"

	var/datum/browser/popup = new(src, "actors", "<center>Inhabitants of the Realm</center>", 387, 420)
	popup.set_content(dat)
	popup.open(FALSE)

/client/proc/view_roleplay_ads()
	var/dat
	for(var/X in GLOB.roleplay_ads)
		dat += "[GLOB.roleplay_ads[X]]"

	var/datum/browser/popup = new(src, "actors", "<center>Roleplay Ads</center>", 500, 600)
	popup.set_content(dat)
	popup.open(FALSE)

/// The window listing who is in the round, by department. Shared by every player
GLOBAL_DATUM_INIT(actors_window, /datum/actors_window, new)

/// Lists GLOB.actors_list. It shows who was there when it was opened, and opening it again refreshes it
/datum/actors_window

/datum/actors_window/ui_state(mob/user)
	return GLOB.always_state

/datum/actors_window/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Actors", "This Story's Actors")
		ui.set_autoupdate(FALSE)
		ui.open()

/datum/actors_window/ui_data(mob/user)
	var/list/departments = list()
	for(var/department in JCOLOR_BY_DEPARTMENT)
		var/list/actors = list()
		for(var/mobid in GLOB.actors_list[department])
			actors += GLOB.actors_list[department][mobid]
		if(length(actors))
			departments += list(list("name" = department, "color" = get_department_color(department), "actors" = actors))
	return list("departments" = departments)
