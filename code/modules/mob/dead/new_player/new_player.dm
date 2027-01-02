GLOBAL_LIST_INIT(roleplay_readme, world.file2list("strings/rt/rp_prompt.txt"))

/mob/dead/new_player
	var/ready = 0
	var/spawning = 0//Referenced when you want to delete the new_player later on in the code.
	flags_1 = NONE

	invisibility = INVISIBILITY_ABSTRACT

	hud_type = /datum/hud/new_player

	density = FALSE
	stat = DEAD
	hud_possible = list()

	var/mob/living/new_character	//for instant transfer once the round is set up

	//Used to make sure someone doesn't get spammed with messages if they're ineligible for roles
	var/ineligible_for_roles = FALSE

	/// The window for joining a round in progress. Null until it is first opened
	var/datum/late_join/late_join
	/// What the lobby window of this player was last sent, see SSlobbymenu.update_window(). Null until it has loaded
	var/lobby_window_shown
	/// Whether the preferences window was loaded ahead of time for this player
	var/preferences_preloaded = FALSE

/mob/dead/new_player/Initialize(mapload)
//	if(client && SSticker.state == GAME_STATE_STARTUP)
//		var/atom/movable/screen/splash/S = new(client, TRUE, TRUE)
//		S.Fade(TRUE)

	if(length(GLOB.newplayer_start))
		forceMove(pick(GLOB.newplayer_start))
	else
		forceMove(locate(1,1,1))

	ComponentInitialize()

	. = ..()

	GLOB.new_player_list += src

/mob/dead/new_player/Destroy()
	GLOB.new_player_list -= src
	QDEL_NULL(late_join)
	return ..()


///Say verb
/mob/dead/new_player/say_verb(message as text)
	set name = "Say"
	set category = "IC"
	set hidden = 1

#ifdef MATURESERVER

	if(message)
		if(client)
			if(GLOB.ooc_allowed)
				client.ooc(message)
			else
				client.lobbyooc(message)

#endif

/mob/dead/new_player/prepare_huds()
	return

/// Updates the lobby buttons that depend on the round and on whether the player is ready
/mob/dead/new_player/proc/update_lobby_buttons()
	var/datum/hud/new_player/lobby = hud_used
	if(istype(lobby))
		lobby.update_buttons()

/// Loads the preferences window ahead of time, once the server has started. Returns whether it began to
/mob/dead/new_player/proc/preload_preferences_window()
	if(preferences_preloaded || spawning || !client?.prefs || !SSjob.initialized || SSatoms.initialized != INITIALIZATION_INNEW_REGULAR)
		return FALSE
	preferences_preloaded = TRUE
	client.prefs.preload_preferences_window(src)
	return TRUE

/// Opens the class choices for joining a round in progress, or tells the player why not. Someone let out of the queue skips it with skip_queue
/mob/dead/new_player/proc/try_late_join(skip_queue = FALSE)
	if(!SSticker?.IsRoundInProgress())
		to_chat(src, span_boldwarning("The game is starting. You cannot join yet."))
		return

	if(client.prefs.is_active_migrant())
		to_chat(src, span_boldwarning("You are in the migrant queue."))
		return

	if(skip_queue)
		LateChoices()
		return

	var/timetojoin = 5 MINUTES
#ifdef ALLOWPLAY
	timetojoin = 1 SECONDS
#endif
#ifdef TESTSERVER
	timetojoin = 0
#endif
	if(SSticker.round_start_time)
		if(world.time < SSticker.round_start_time + timetojoin)
			var/ttime = round((SSticker.round_start_time + timetojoin - world.time) / 10)
			var/list/choicez = list("Not yet.", "You cannot join yet.", "It won't work yet.", "Please be patient.", "Try again later.", "Late-joining is not yet possible.")
			to_chat(src, span_warning("[pick(choicez)] ([ttime])."))
			return

	var/relevant_cap = get_relevant_popcap()
	if(!IsPatreon(ckey))
		if(SSticker.queued_players.len || (relevant_cap && living_player_count() >= relevant_cap && !(ckey(key) in GLOB.admin_datums) && client.patreonlevel() < 1))
			to_chat(src, span_danger("[CONFIG_GET(string/hard_popcap_message)]"))

			var/queue_position = SSticker.queued_players.Find(src)
			if(queue_position == 1)
				to_chat(src, span_notice("Thou art next in line to join the game. You will be notified when a slot opens up."))
			else if(queue_position)
				to_chat(src, span_notice("Thou art [queue_position-1] players in front of you in the queue to join the game."))
			else
				SSticker.queued_players += src
				to_chat(src, span_notice("Thou have been added to the queue to join the game. Your position in queue is [SSticker.queued_players.len]."))
			return
	LateChoices()

/// Returns the lower of the two population caps that are set, or 0 without one
/mob/dead/new_player/proc/get_relevant_popcap()
	var/hpc = CONFIG_GET(number/hard_popcap)
	var/epc = CONFIG_GET(number/extreme_popcap)
	if(hpc && epc)
		return min(hpc, epc)
	return max(hpc, epc)

/// Shows a lobby button as pressed when the mouse button goes down on it
/mob/dead/new_player/proc/on_mouse_down(client/source, atom/movable/screen/lobby/button/button)
	SIGNAL_HANDLER
	if(istype(button))
		button.press_down(src)

/// Readies the player for the start of the round or takes it back. Returns whether it did, and tells the player what is missing or that it is too late
/mob/dead/new_player/proc/toggle_ready()
	if(SSticker.current_state > GAME_STATE_PREGAME)
		return FALSE
	if(ready == PLAYER_READY_TO_PLAY)
		if(SSticker.job_change_locked)
			to_chat(src, span_boldwarning("The round is starting. It is too late to take it back."))
			return FALSE
		set_ready(PLAYER_NOT_READY)
		return TRUE
	if(length(client.prefs.read_preference(/datum/preference/text/profile/long/flavor_text)) < MINIMUM_FLAVOR_TEXT)
		to_chat(src, span_boldwarning("You need a minimum of [MINIMUM_FLAVOR_TEXT] characters in your flavor text in order to play."))
		client.prefs.open_preferences_window(src, "character", "Flavor Text")
		return FALSE
	if(length(client.prefs.read_preference(/datum/preference/text/profile/long/ooc_notes)) < MINIMUM_OOC_NOTES)
		to_chat(src, span_boldwarning("You need at least a few words in your OOC notes in order to play."))
		client.prefs.open_preferences_window(src, "character", "Flavor Text")
		return FALSE
	set_ready(PLAYER_READY_TO_PLAY)
	log_game("([key || "NO KEY"]) readied as ([client.prefs.read_preference(/datum/preference/text/name/character)])")
	return TRUE

/// Readies the player or takes it back, and shows it in their lobby window at once. The other players see it when SSlobbymenu next runs
/mob/dead/new_player/proc/set_ready(new_ready)
	SSticker.totalPlayersReady += (new_ready == PLAYER_READY_TO_PLAY) - (ready == PLAYER_READY_TO_PLAY)
	ready = new_ready
	if(client && SSlobbymenu.is_counting_down())
		SSlobbymenu.update_window(src)

/// Joins the round as a class, or tells the player why they can't
/mob/dead/new_player/proc/try_join_as(title)
	if(!client || spawning)
		return
	if(!SSticker?.IsRoundInProgress())
		to_chat(src, span_danger("The round is either not ready, or has already finished..."))
		return

	if(!GLOB.enter_allowed)
		to_chat(src, span_notice("There is a lock on entering the game!"))
		return

	if(SSticker.queued_players.len && !(ckey(key) in GLOB.admin_datums))
		if((living_player_count() >= get_relevant_popcap()) || (src != SSticker.queued_players[1]))
			to_chat(src, span_warning("Server is full."))
			return

	if(client.prefs.is_active_migrant())
		to_chat(src, span_boldwarning("You are in the migrant queue."))
		return

	if(length(client.prefs.read_preference(/datum/preference/text/profile/long/flavor_text)) < MINIMUM_FLAVOR_TEXT)
		to_chat(src, span_boldwarning("You need a minimum of [MINIMUM_FLAVOR_TEXT] characters in your flavor text in order to play."))
		return

	if(length(client.prefs.read_preference(/datum/preference/text/profile/long/ooc_notes)) < MINIMUM_OOC_NOTES)
		to_chat(src, span_boldwarning("You need at least a few words in your OOC notes in order to play."))
		return

	AttemptLateSpawn(title)

/// Opens the classes, which include the villain settings, before the round, or the villain classes that can be joined during it
/mob/dead/new_player/proc/open_villains()
	if(SSticker.current_state <= GAME_STATE_PREGAME)
		client.prefs.open_preferences_window(src, "character", "Classes")
	else
		LateChoices(TRUE)

/// Makes the player an observer after asking, unless they are banned from it
/mob/dead/new_player/proc/try_observe()
	if(is_banned_from(ckey, "Observer"))
		to_chat(src, span_danger("You are banned from observing."))
		return
	make_me_an_observer()

/mob/dead/new_player/Topic(href, href_list[])
	if(src != usr)
		return 0

	if(!client)
		return 0

	if(href_list["join_server"])
		var/target_server
		switch(href_list["join_server"])
			if("primary")
				target_server = "byond://ratwood.rip:22096"
			if("secondary")
				target_server = "byond://ratwood.rip:22099"

		if(!target_server)
			return 1

		if(alert(src, "Switch to [target_server]? This will close my current connection.", "Switch Server", "Yes", "No") != "Yes")
			return 1

		src << browse({"<a id='link' href='[target_server]'>[target_server]</a><script type='text/javascript'>document.getElementById('link').click();window.location='byond://winset?command=.quit'</script>"}, "border=0;titlebar=0;size=1x1;window=server_switch")
		to_chat(src, "<a href='[target_server]' style='color:#638500;text-decoration:underline;'><b>If I was not switched automatically, click here.</b></a>")
		return 1

	if(href_list["open_changelog"])
		var/datum/changelog/changelog_ui = GLOB.changelog_tgui
		if(!changelog_ui)
			changelog_ui = new /datum/changelog
			GLOB.changelog_tgui = changelog_ui
		changelog_ui.ui_interact(src)
		return 1

//	if(href_list["rpprompt"])
//		do_rp_prompt()
//		return

	if(href_list["late_join"])
		try_late_join(href_list["late_join"] == "override")
		return

	if(href_list["showpoll"])
		handle_player_polling()
		return

	if(href_list["viewpoll"])
		var/datum/poll_question/poll = locate(href_list["viewpoll"]) in GLOB.polls
		poll_player(poll)

	if(href_list["votepollref"])
		var/datum/poll_question/poll = locate(href_list["votepollref"]) in GLOB.polls
		vote_on_poll_handler(poll, href_list)

/mob/dead/new_player/verb/do_rp_prompt()
	set name = "Lore Primer"
	set category = "IC.Memory"
	var/list/dat = list()
	dat += GLOB.roleplay_readme
	if(dat)
		var/datum/browser/popup = new(src, "Primer", "ROTWOOD VALE", 460, 550)
		popup.set_content(dat.Join())
		popup.open()

//When you cop out of the round (NB: this HAS A SLEEP FOR PLAYER INPUT IN IT)
/mob/dead/new_player/proc/make_me_an_observer()
	if(QDELETED(src) || !src.client)
		ready = PLAYER_NOT_READY
		return FALSE

	var/this_is_like_playing_right = alert(src,"Are you sure you wish to observe? Playing is a lot more fun.","SPECTATE","Yes","No")

	if(QDELETED(src) || !src.client || this_is_like_playing_right != "Yes")
		ready = PLAYER_NOT_READY
		return FALSE

	var/mob/dead/observer/observer	// Transfer safety to observer spawning proc.
	if(check_rights(R_WATCH, FALSE))
		observer = new /mob/dead/observer/admin(src)
	else
		observer = new /mob/dead/observer/rogue/nodraw(src)
	spawning = TRUE

	observer.started_as_observer = TRUE
	close_spawn_windows()
	var/obj/effect/landmark/observer_start/O = locate(/obj/effect/landmark/observer_start) in GLOB.landmarks_list
	to_chat(src, span_notice("Now teleporting."))
	if (O)
		observer.forceMove(O.loc)
	else
		to_chat(src, span_notice("Teleporting failed. Ahelp an admin please"))
		stack_trace("There's no freaking observer landmark available on this map or you're making observers before the map is initialised")
	observer.key = key
	observer.client = client
	observer.set_ghost_appearance()
	if(observer.client)
		observer.client.update_ooc_verb_visibility()
	if(observer.client && observer.client.prefs)
		observer.real_name = observer.client.prefs.read_preference(/datum/preference/text/name/character)
		observer.name = observer.real_name
	var/mob/dead/observer/admin/admin_observer = observer
	if(istype(admin_observer))
		admin_observer.apply_admin_ghost_name()
	observer.update_icon()
	observer.stop_sound_channel(CHANNEL_LOBBYMUSIC)
	QDEL_NULL(mind)
	qdel(src)
	return TRUE

/proc/get_job_unavailable_error_message(retval, jobtitle, ckey = usr?.ckey)
	switch(retval)
		if(JOB_AVAILABLE)
			return "[jobtitle] is available."
		if(JOB_UNAVAILABLE_GENERIC)
			return "[jobtitle] is unavailable."
		if(JOB_UNAVAILABLE_BANNED)
			return "You are currently banned from [jobtitle]."
		if(JOB_UNAVAILABLE_PLAYTIME)
			return "You do not have enough relevant playtime for [jobtitle]."
		if(JOB_UNAVAILABLE_ACCOUNTAGE)
			return "Your account is not old enough for [jobtitle]."
		if(JOB_UNAVAILABLE_SLOTFULL)
			return "[jobtitle] is already filled to capacity."
		if(JOB_UNAVAILABLE_RACE)
			return "[jobtitle] is not meant for your kind."
		if(JOB_UNAVAILABLE_SEX)
			return "[jobtitle] is not meant for your lesser sex."
		if(JOB_UNAVAILABLE_AGE)
			return "[jobtitle] is not meant for your age."
		if(JOB_UNAVAILABLE_PATRON)
			return "[jobtitle] requires more faith."
		if(JOB_UNAVAILABLE_LASTCLASS)
			return "You have played [jobtitle] recently."
		if(JOB_UNAVAILABLE_JOB_COOLDOWN)
			if(ckey in GLOB.job_respawn_delays)
				var/remaining_time = round((GLOB.job_respawn_delays[ckey] - world.time) / 10)
				return "You must wait [remaining_time] seconds before playing as an [jobtitle] again."
		if(JOB_UNAVAILABLE_VIRTUESVICE)
			return "[jobtitle] is restricted by your Virtues or Vices."
		if(JOB_UNAVAILABLE_PQ)
			var/datum/job/job = SSjob.GetJob(jobtitle)
			if(job && !isnull(job.min_pq))
				var/player_pq = get_playerquality(usr?.ckey)
				return "You do not meet the Player Quality requirement for [jobtitle]. (Required: [job.min_pq], Your PQ: [player_pq])"
			else if(job && !isnull(job.max_pq))
				var/player_pq = get_playerquality(usr?.ckey)
				return "You exceed the Player Quality requirement for [jobtitle]. (Maximum: [job.max_pq], Your PQ: [player_pq])"
			return "You do not meet the Player Quality requirement for [jobtitle]."
	return "Error: Unknown job availability."

//used for latejoining
/mob/dead/new_player/proc/IsJobUnavailable(rank, latejoin = FALSE)
	if(QDELETED(src))
		return JOB_UNAVAILABLE_GENERIC
	if(has_world_trait(/datum/world_trait/skeleton_siege))
		if(rank != "Skeleton")
			return JOB_UNAVAILABLE_GENERIC
		else
			return JOB_AVAILABLE
	else
		if(rank == "Skeleton")
			return JOB_UNAVAILABLE_GENERIC

	if(has_world_trait(/datum/world_trait/goblin_siege))
		if(rank != "Goblin")
			return JOB_UNAVAILABLE_GENERIC
		else
			return JOB_AVAILABLE
	else
		if(rank == "Goblin")
			return JOB_UNAVAILABLE_GENERIC

	var/datum/job/job = SSjob.GetJob(rank)
	if(!job)
		return JOB_UNAVAILABLE_GENERIC
	if(CONFIG_GET(flag/usewhitelist))
		if(job.whitelist_req && !client.whitelisted())
			return JOB_UNAVAILABLE_GENERIC
	if(!job.bypass_jobban)
		if(is_banned_from(ckey, rank))
			return JOB_UNAVAILABLE_BANNED
		if(client.blacklisted())
			return JOB_UNAVAILABLE_BANNED
	if(!job.player_old_enough(client))
		return JOB_UNAVAILABLE_ACCOUNTAGE
	if(job.required_playtime_remaining(client))
		return JOB_UNAVAILABLE_PLAYTIME
	if(job.plevel_req > client.patreonlevel())
		testing("PATREONLEVEL [client.patreonlevel()] req [job.plevel_req]")
		return JOB_UNAVAILABLE_GENERIC
	#ifdef USES_PQ
	if(!job.required || latejoin)
		if(!isnull(job.min_pq) && (get_playerquality(ckey) < job.min_pq))
			return JOB_UNAVAILABLE_PQ
		if(!isnull(job.max_pq) && (get_playerquality(ckey) > job.max_pq))
			return JOB_UNAVAILABLE_PQ
	#endif
	var/datum/species/pref_species = client.prefs.pref_species
	if(length(job.allowed_races) && !(pref_species.type in job.allowed_races))
		return JOB_UNAVAILABLE_RACE
	if(length(job.disallowed_races) && (pref_species.type in job.disallowed_races))
		return JOB_UNAVAILABLE_RACE
	var/list/allowed_sexes = job.get_allowed_body_types(pref_species)
	if(length(allowed_sexes) && !(client.prefs.read_preference(/datum/preference/choiced/body_type) in allowed_sexes))
		return JOB_UNAVAILABLE_SEX
	if(length(job.allowed_ages) && !(client.prefs.read_preference(/datum/preference/choiced/by_species/age) in job.allowed_ages))
		return JOB_UNAVAILABLE_AGE
	if(length(job.allowed_patrons) && !(client.prefs.read_preference(/datum/preference/patron) in job.allowed_patrons))
		return JOB_UNAVAILABLE_PATRON
	if((client.prefs.lastclass == job.title) && !job.bypass_lastclass)
		return JOB_UNAVAILABLE_LASTCLASS
	// Check if the player is on cooldown for the hiv+ role
	if((job.same_job_respawn_delay) && (ckey in GLOB.job_respawn_delays))
		if(world.time < GLOB.job_respawn_delays[ckey])
			return JOB_UNAVAILABLE_JOB_COOLDOWN
	if((job.current_positions >= job.total_positions) && job.total_positions != -1)
		if(job.title == "Assistant")
			if(isnum(client.player_age) && client.player_age <= 14) //Newbies can always be assistants
				return JOB_AVAILABLE
			for(var/datum/job/J in SSjob.occupations)
				if(J && J.current_positions < J.total_positions && J.title != job.title)
					return JOB_UNAVAILABLE_SLOTFULL
		else
			return JOB_UNAVAILABLE_SLOTFULL
	if(length(job.vice_restrictions) || length(job.virtue_restrictions))
		if((client.prefs.virtue?.type in job.virtue_restrictions) || (client.prefs.virtuetwo?.type in job.virtue_restrictions))
			return JOB_UNAVAILABLE_VIRTUESVICE
		if(SSjob.has_restricted_vice(client.prefs, job))
			return JOB_UNAVAILABLE_VIRTUESVICE
//	if(job.title == "Adventurer" && latejoin)
//		for(var/datum/job/J in SSjob.occupations)
//			if(J && J.total_positions && J.current_positions < 1 && J.title != job.title && (IsJobUnavailable(J.title))
//				return JOB_UNAVAILABLE_GENERIC //we can't play adventurer if there isn't 1 of every other job that we can play
	if(latejoin && !job.special_check_latejoin(client))
		return JOB_UNAVAILABLE_GENERIC
	return JOB_AVAILABLE

/mob/dead/new_player/proc/AttemptLateSpawn(rank)
	if(rank == "Enslaved Adventurer" && istype(SSmapping?.map_adjustment, /datum/map_adjustment/template/rockhill))
		to_chat(src, span_warning("Enslaved Adventurer is roundstart-only on Rockhill."))
		return FALSE

	var/error = IsJobUnavailable(rank)
	if(error != JOB_AVAILABLE)
		to_chat(src, span_warning("[get_job_unavailable_error_message(error, rank)]"))
		return FALSE

	if(SSticker.late_join_disabled)
		alert(src, "Something went bad.")
		return FALSE
/*
	var/arrivals_docked = TRUE
	if(SSshuttle.arrivals)
		close_spawn_windows()	//In case we get held up
		if(SSshuttle.arrivals.damaged && CONFIG_GET(flag/arrivals_shuttle_require_safe_latejoin))
			src << alert("WEIRD!")
			return FALSE

		if(CONFIG_GET(flag/arrivals_shuttle_require_undocked))
			SSshuttle.arrivals.RequireUndocked(src)
		arrivals_docked = SSshuttle.arrivals.mode != SHUTTLE_CALL
*/

	//Remove the player from the join queue if he was in one and reset the timer
	SSticker.queued_players -= src
	SSticker.queue_delay = 4

	testing("basedtest 1")

	SSjob.AssignRole(src, rank, 1)
	testing("basedtest 2")
	var/mob/living/character = create_character(TRUE)	//creates the human and transfers vars and mind
	testing("basedtest 3")
	character.islatejoin = TRUE
	var/equip = SSjob.EquipRank(character, rank, TRUE)
	testing("basedtest 4")

	if(isliving(equip))	//Borgs get borged in the equip, so we need to make sure we handle the new mob.
		character = equip

	var/datum/job/job = SSjob.GetJob(rank)
	testing("basedtest 5")

	if(job && !job.override_latejoin_spawn(character))
		testing("basedtest 6")
		SSjob.SendToLateJoin(character)
		testing("basedtest 7")
//		if(!arrivals_docked)
		var/atom/movable/screen/splash/Spl = new(character.client, TRUE)
		Spl.Fade(TRUE)
//			character.playsound_local(get_turf(character), 'sound/blank.ogg', 25)


	SSticker.minds += character.mind

	var/mob/living/carbon/human/humanc
	if(ishuman(character))
		humanc = character	//Let's retypecast the var to be human,
		for(var/datum/round_event_control/antagonist/solo/event as anything in SSgamemode.latejoin_antags)
			if(!humanc.client || humanc.mind.special_role || !(event.antag_flag in humanc.client.prefs.be_special) || (humanc.mind.assigned_role in event.restricted_roles) || is_banned_from(humanc.ckey, event.antag_flag))
				continue
			humanc.mind.special_role = event.antag_flag
			humanc.mind.add_antag_datum(event.antag_datum)
			SSgamemode.latejoin_antags[event]--
			if(SSgamemode.latejoin_antags[event] <= 0)
				SSgamemode.latejoin_antags -= event
			break
/*
	if(humanc)	//These procs all expect humans
		GLOB.data_core.manifest_inject(humanc)
		if(SSshuttle.arrivals)
			SSshuttle.arrivals.QueueAnnounce(humanc, rank)
		else
			AnnounceArrival(humanc, rank)
		AddEmploymentContract(humanc)
		if(GLOB.highlander)
			to_chat(humanc, span_danger("<i>THERE CAN BE ONLY ONE!!!</i>"))
			humanc.make_scottish()

		if(GLOB.summon_guns_triggered)
			give_guns(humanc)
		if(GLOB.summon_magic_triggered)
			give_magic(humanc)
		if(GLOB.curse_of_madness_triggered)
			give_madness(humanc, GLOB.curse_of_madness_triggered)
*/
	GLOB.joined_player_list += character.ckey
/*
	if(CONFIG_GET(flag/allow_latejoin_antagonists) && humanc)	//Borgs aren't allowed to be antags. Will need to be tweaked if we get true latejoin ais.
		if(SSshuttle.emergency)
			switch(SSshuttle.emergency.mode)
				if(SHUTTLE_RECALL, SHUTTLE_IDLE)
					SSticker.mode.make_antag_chance(humanc)
				if(SHUTTLE_CALL)
					if(SSshuttle.emergency.timeLeft(1) > initial(SSshuttle.emergencyCallTime)*0.5)
						SSticker.mode.make_antag_chance(humanc)

	if(humanc && CONFIG_GET(flag/roundstart_traits))
		SSquirks.AssignQuirks(humanc, humanc.client, TRUE)*/
	if(humanc)
		var/fakekey = character.ckey
		if(character.ckey in GLOB.anonymize)
			fakekey = get_fake_key(character.ckey)
		GLOB.character_list[character.mobid] = "[fakekey] was [character.real_name] ([rank])<BR>"
		GLOB.character_ckey_list[character.real_name] = character.ckey
		log_character("[character.ckey] ([fakekey]) - [character.real_name] - [rank]")
	if(GLOB.respawncounts[character.ckey])
		var/AN = GLOB.respawncounts[character.ckey]
		AN++
		GLOB.respawncounts[character.ckey] = AN
	else
		GLOB.respawncounts[character.ckey] = 1
//	add_roundplayed(character.ckey)
	if(humanc)
		SSrole_class_handler.setup_class_handler(humanc)
		try_apply_character_post_equipment(humanc)
	log_manifest(character.mind.key,character.mind,character,latejoin = TRUE)
	if(character.client)
		character.client.update_ooc_verb_visibility()

/// Opens the list of classes to join the round as, or of the villain classes
/mob/dead/new_player/proc/LateChoices(villains = FALSE)
	if(!client)
		return
	if(!late_join)
		late_join = new(src)
	late_join.open(villains)

/mob/dead/new_player/proc/create_character(transfer_after)
	spawning = 1
	close_spawn_windows()

	var/mob/living/carbon/human/H = new(loc)

	var/frn = CONFIG_GET(flag/force_random_names)
	if(!frn)
		frn = is_banned_from(ckey, "Appearance")
		if(QDELETED(src))
			return
	if(frn)
		client.prefs.random_character()

	var/is_antag
	if(mind in GLOB.pre_setup_antags)
		is_antag = TRUE
	var/is_gnoll = (mind?.assigned_role == "Gnoll")

	client.prefs.copy_to(H, antagonist = is_antag, skip_normal_prefs = is_gnoll)
	H.dna.update_dna_identity()
	if(mind)
		if(transfer_after)
			mind.late_joiner = TRUE
		mind.active = 0					//we wish to transfer the key manually
		mind.transfer_to(H)					//won't transfer key since the mind is not active

	if(is_gnoll)
		var/gnoll_name = client.prefs.read_preference(/datum/preference/text/name/gnoll)
		H.real_name = gnoll_name
		H.name = gnoll_name
		H.dna.real_name = gnoll_name
	else
		H.name = real_name

	. = H
	new_character = .

	H.after_creation()
	if(!is_gnoll)
		H.try_buy_massive_pintle(client)

	if(transfer_after)
		transfer_character()
	GLOB.chosen_names += H.real_name


/mob/proc/after_creation()
	return

/mob/living/carbon/human/after_creation()
	if(dna?.species)
		dna.species.after_creation(src)
	roll_stats()

/mob/dead/new_player/proc/transfer_character()
	. = new_character
	if(.)
		new_character.key = key		//Manually transfer the key to log them in
		new_character.stop_sound_channel(CHANNEL_LOBBYMUSIC)
		var/area/joined_area = get_area(new_character.loc)
		if(joined_area)
			joined_area.on_joining_game(new_character)
		new_character.update_fov_angles()
		new_character = null
		qdel(src)

/mob/dead/new_player/Move()
	return 0


/mob/dead/new_player/proc/close_spawn_windows()

	SStgui.close_uis(late_join)
	SStgui.close_uis(client?.prefs?.preferences_window)
	SStgui.close_uis(client?.prefs?.loadout_window)
	if(client?.prefs?.migrant)
		client.prefs.migrant.hide_ui() // Closes migrant menu

	SStriumphs.remove_triumph_buy_menu(client)

	SStgui.close_user_uis(src, SSlobbymenu)

// Used to make sure that a player has a valid job preference setup, used to knock players out of eligibility for anything if their prefs don't make sense.
// A "valid job preference setup" in this situation means at least having one job set to low, or not having "return to lobby" enabled
// Prevents "antag rolling" by setting antag prefs on, all jobs to never, and "return to lobby if preferences not availible"
// Doing so would previously allow you to roll for antag, then send you back to lobby if you didn't get an antag role
// This also does some admin notification and logging as well, as well as some extra logic to make sure things don't go wrong
/mob/dead/new_player/proc/check_preferences()
	if(!client)
		return FALSE //Not sure how this would get run without the mob having a client, but let's just be safe.
	if(client.prefs.joblessrole != RETURNTOLOBBY)
		return TRUE
	// If they have antags enabled, they're potentially doing this on purpose instead of by accident. Notify admins if so.
	var/has_antags = FALSE
	if(client.prefs.be_special.len > 0)
		has_antags = TRUE
	if(client.prefs.job_preferences.len == 0)
		if(!ineligible_for_roles)
			to_chat(src, span_danger("I need to pick a class to join as."))
		ineligible_for_roles = TRUE
		ready = PLAYER_NOT_READY
		if(has_antags)
			log_admin("[src.ckey] just got booted back to lobby with no jobs, but antags enabled.")
			message_admins("[src.ckey] just got booted back to lobby with no jobs enabled, but antag rolling enabled. Likely antag rolling abuse.")

		return FALSE //This is the only case someone should actually be completely blocked from antag rolling as well
	return TRUE
