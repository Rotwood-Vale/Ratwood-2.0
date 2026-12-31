/// How many preferences windows are loaded ahead of time per run, as the whole lobby waits for them when the server has started
#define PRELOADS_PER_RUN 5

SUBSYSTEM_DEF(lobbymenu)
	name = "Lobbyrefresh"
	wait = 2 SECONDS
	priority = FIRE_PRIORITY_DEFAULT
	ss_flags = SS_NO_INIT
//	runlevels = RUNLEVEL_SETUP | RUNLEVEL_LOBBY | RUNLEVEL_GAME
	runlevels = RUNLEVEL_SETUP | RUNLEVEL_LOBBY
	var/list/currentrun = list()
	/// How many preferences windows this run may still load ahead of time
	var/preloads_left = 0
	/// The classes readied players want most, by department, for the lobby window. The same for every player, so it is made once per run
	var/list/ready_departments = list()
	/// Goes up whenever what the lobby window shows to everyone changes, see check_window_changes()
	var/window_revision = 0
	/// The ready players as last sent, to notice a change
	var/sent_ready
	/// When the round starts by the real clock, as last sent. Negative while the start is delayed
	var/sent_start = 0

/datum/controller/subsystem/lobbymenu/fire(resumed = 0)
	if(!resumed)
		currentrun = GLOB.new_player_list.Copy()
		ready_departments = compile_ready_departments()
		check_window_changes()
		preloads_left = PRELOADS_PER_RUN

	while(currentrun.len)
		var/mob/dead/new_player/player = currentrun[currentrun.len]
		currentrun.len--
		if(player?.client)
			player.update_lobby_buttons()
			if(preloads_left && player.preload_preferences_window())
				preloads_left--
			if(is_counting_down())
				update_window(player)
		if (MC_TICK_CHECK)
			return

/// Raises window_revision if the ready players or the start of the round changed. The window counts down by itself, so the time only counts as changed when it is off by over 2 seconds, by lag or an admin
/datum/controller/subsystem/lobbymenu/proc/check_window_changes()
	var/ready = "[SSticker.totalPlayersReady][json_encode(ready_departments)]"
	var/time_left = SSticker.GetTimeLeft()
	var/start = time_left < 0 ? time_left : REALTIMEOFDAY + time_left
	if(ready == sent_ready && abs(start - sent_start) <= 2 SECONDS)
		return
	sent_ready = ready
	sent_start = start
	window_revision++

/// Opens the lobby window of a player, or refreshes it if it shows something old. Opening waits for an answer from the client, which must not hold up the other players
/datum/controller/subsystem/lobbymenu/proc/update_window(mob/dead/new_player/player)
	set waitfor = FALSE
	var/datum/tgui/ui = SStgui.get_open_ui(player, src)
	var/shown = "[window_revision]-[player.ready]"
	if(ui?.initialized && player.lobby_window_shown == shown)
		return
	player.lobby_window_shown = ui?.initialized ? shown : null
	ui_interact(player, ui)

/// Returns whether the round has yet to start, so the lobby window has something to show. The time left is negative while the start is delayed
/datum/controller/subsystem/lobbymenu/proc/is_counting_down()
	return SSticker.current_state <= GAME_STATE_PREGAME && SSticker.GetTimeLeft() != 0

/// Returns the departments with readied players, each with its classes and the characters who want them
/datum/controller/subsystem/lobbymenu/proc/compile_ready_departments()
	var/list/ready_players_by_job = list()
	var/list/wanderer_jobs = list(
		"Adventurer",
		"Wretch",
		"Court Agent"
	)
	for (var/mob/dead/new_player/player in GLOB.player_list)
		if (player.ready != PLAYER_READY_TO_PLAY || !player.client?.prefs || (player.client.ckey in GLOB.hiderole))
			continue
		var/list/job_choice = player.client.prefs.job_preferences
		for (var/job_name in job_choice)
			if (job_choice[job_name] == JP_HIGH)
				if (job_name in wanderer_jobs)
					job_name = "Wanderer"
				LAZYADDASSOCLIST(ready_players_by_job, job_name, player.client.prefs.read_preference(/datum/preference/text/name/character))
				break

	var/list/classes_by_department = list()
	for(var/job_name in sortList(ready_players_by_job))
		var/datum/job/J = SSjob.GetJob(job_name)
		var/department = SSjob.bitflag_to_department(J?.department_flag, !J)
		LAZYADDASSOCLIST(classes_by_department, department, list("name" = job_name, "players" = ready_players_by_job[job_name]))

	. = list()
	for(var/department in JCOLOR_BY_DEPARTMENT)
		if(classes_by_department[department])
			. += list(list("name" = department, "color" = get_department_color(department), "classes" = classes_by_department[department]))

/datum/controller/subsystem/lobbymenu/ui_state(mob/user)
	return GLOB.always_state

/datum/controller/subsystem/lobbymenu/ui_status(mob/user, datum/ui_state/state)
	return isnewplayer(user) && is_counting_down() ? UI_INTERACTIVE : UI_CLOSE

/datum/controller/subsystem/lobbymenu/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "LobbyStatus", "Lobby")
		ui.set_autoupdate(FALSE)
		ui.open()

/datum/controller/subsystem/lobbymenu/ui_data(mob/dead/new_player/user)
	return list(
		"time_left" = round(SSticker.GetTimeLeft() / 10),
		"total_ready" = SSticker.totalPlayersReady,
		"ready" = user.ready == PLAYER_READY_TO_PLAY,
		"character" = user.client?.prefs?.read_preference(/datum/preference/text/name/character),
		"departments" = ready_departments,
	)

#undef PRELOADS_PER_RUN
