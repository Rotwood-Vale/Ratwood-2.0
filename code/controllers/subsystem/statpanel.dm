/// Listed-turf lag guard: hard-cap total entries shown.
#define STATBROWSER_TURF_HARD_CAP 250
#define STATBROWSER_TURF_ICON_CAP 40

SUBSYSTEM_DEF(statpanels)
	name = "Stat Panels"
	wait = 4
	priority = FIRE_PRIORITY_STATPANEL
	runlevels = RUNLEVELS_DEFAULT | RUNLEVEL_LOBBY
	ss_flags = SS_NO_INIT
	init_stage = INITSTAGE_EARLY
	var/list/currentrun = list()
	var/list/global_data
	var/list/mc_data

	///how many subsystem fires between most tab updates
	var/default_wait = 10
	///how many subsystem fires between updates of the status tab
	var/status_wait = 2
	///how many subsystem fires between updates of the MC tab
	var/mc_wait = 5
	///how many full runs this subsystem has completed. used for variable rate refreshes.
	var/num_fires = 0

/datum/controller/subsystem/statpanels/fire(resumed = FALSE)
	if (!resumed)
		num_fires++
		var/datum/map_config/cached = SSmap_vote.next_map_config

		global_data = list()
		if(Master.init_stage_completed < INITSTAGE_MAX)
			var/datum/controller/subsystem/initializing = Master.current_initializing_subsystem
			global_data += "Server starting: [initializing ? "initializing [initializing.name]" : "loading"] (stage [Master.init_stage_completed + 1]/[INITSTAGE_MAX])"
		global_data += "MAP: [SSmapping.current_map?.map_name || "Loading..."]"

		if(cached)
			global_data += "Next Map: [cached.map_name]"

		global_data += list(
			"ROUND ID: [GLOB.rogue_round_id ? GLOB.rogue_round_id : "NULL"]",
			"ROUND TIME: [time2text(STATION_TIME_PASSED(), "hh:mm:ss", 0)] [world.time - SSticker.round_start_time]",
		)

		if(SSgamemode.roundvoteend)
			global_data += "ROUND END: [DisplayTimeText(SSgamemode.round_ends_at - world.time)]"

		global_data += list(
			list("god", LOWER_TEXT(SSgamemode.storyteller_name), "STORYTELLER: ", SSgamemode.storyteller_name),
			list("tod", tod_class(), "TIMEOFDAY: [weekday_name()] ᛉ [uppertext(GLOB.tod)] ᛉ [station_time_timestamp("hh:mm")]", uppertext(GLOB.tod)),
			list("IC Date: ", "[get_current_ic_date_as_string()] (click for calendar)", "statbrowser_calendar=1"),
			"IC Time: [station_time_timestamp()] [station_time()]",
			list("load", load_class(world.map_cpu), "TIME DILATION: [round(SStime_track.time_dilation_current,1)]% AVG:([round(SStime_track.time_dilation_avg_fast,1)]%, [round(SStime_track.time_dilation_avg,1)]%, [round(SStime_track.time_dilation_avg_slow,1)]%) | Map Tick: ", "[round(world.map_cpu, 1)]%"),
		)

		if(!CONFIG_GET(flag/disable_memory_stats))
			global_data += "Memory: [SSmemory_stats.last_rss_mb ? "[SSmemory_stats.last_rss_mb] MB/3900 MB" : "sampling..."]"

		src.currentrun = GLOB.clients.Copy()
		mc_data = null

	var/list/currentrun = src.currentrun
	while(length(currentrun))
		var/client/target = currentrun[length(currentrun)]
		currentrun.len--

		if(!target.stat_panel?.is_ready())
			continue

		if(target.stat_tab == "Round Info" && num_fires % status_wait == 0)
			set_status_tab(target)

		if(isliving(target.mob))
			if(!target.statbrowser_stats_shown)
				target.stat_panel.send_message("add_stats_tab")
				target.statbrowser_stats_shown = TRUE
			if(target.stat_tab == "Stats" && num_fires % status_wait == 0)
				set_stats_tab(target)
		else if(target.statbrowser_stats_shown)
			target.stat_panel.send_message("remove_stats_tab")
			target.statbrowser_stats_shown = FALSE

		if((target.mob?.listed_turf || target.listedturf_sig) && (target.listedturf_dirty || (num_fires % status_wait == 0)))
			target.listedturf_dirty = FALSE
			target.update_listed_turf()

		if(!target.holder)
			if(target.statbrowser_admin_tabs_shown)
				target.stat_panel.send_message("remove_admin_tabs")
				target.statbrowser_admin_tabs_shown = FALSE
		else
			target.statbrowser_admin_tabs_shown = TRUE
			var/split_tabs = !!target.prefs?.read_preference(/datum/preference/toggle/admin/split_tabs)
			if(split_tabs != target.statbrowser_split_tabs)
				target.statbrowser_split_tabs = split_tabs
				target.stat_panel.send_message("update_split_admin_tabs", split_tabs)
			var/can_mc = !!check_rights_for(target, R_DEBUG)
			var/can_tickets = !!check_rights_for(target, R_AHELP)
			if(("MC" in target.panel_tabs) != can_mc || ("Tickets" in target.panel_tabs) != can_tickets)
				target.stat_panel.send_message("add_admin_tabs", list("href_token" = target.holder.href_token, "mc" = can_mc, "tickets" = can_tickets))

			var/unhandled_tickets = GLOB.ahelp_tickets.count_unhandled()
			if(can_tickets && target.statbrowser_unhandled_tickets != unhandled_tickets)
				target.statbrowser_unhandled_tickets = unhandled_tickets
				target.stat_panel.send_message("update_unhandled_tickets", unhandled_tickets)

			if(can_mc && target.stat_tab == "MC" && Master.init_stage_completed >= INITSTAGE_MAX && (num_fires % mc_wait == 0 || target.prefs?.read_preference(/datum/preference/toggle/admin/fast_mc_refresh)))
				set_MC_tab(target)

			if(can_tickets && target.stat_tab == "Tickets" && num_fires % default_wait == 0)
				set_tickets_tab(target)

			if((!can_mc || !length(GLOB.sdql2_queries)) && ("SDQL2" in target.panel_tabs))
				target.stat_panel.send_message("remove_sdql2")

			else if(can_mc && length(GLOB.sdql2_queries) && (target.stat_tab == "SDQL2" || !("SDQL2" in target.panel_tabs)) && num_fires % default_wait == 0)
				set_SDQL2_tab(target)

		if(MC_TICK_CHECK)
			return

/datum/controller/subsystem/statpanels/proc/tod_class()
	switch(GLOB.tod)
		if("day")
			return "dae"
		if("night")
			return "nite"
	return GLOB.tod || ""

/datum/controller/subsystem/statpanels/proc/weekday_name()
	switch(GLOB.dayspassed)
		if(1)
			return "MOON'S DAE"
		if(2)
			return "TIW'S DAE"
		if(3)
			return "WEDDING'S DAE"
		if(4)
			return "THULE'S DAE"
		if(5)
			return "FREYJA'S DAE"
		if(6)
			return "SATURN'S DAE"
		if(7)
			return "SUN'S DAE"
	return "TWILIGHT"

/*
 * send_message for the stat panel can be sent 1 of 4 things:
 * 1- A string entry, to show up as plain text.
 * 2- An empty string (""), which will translate to a new line, to for a break between lines.
 * 3- a list, in which the first entry is plain text, the second entry is highlighted text, and the third entry is a link
 * that clicking the second entry will take you to.
 * 4- a list with "same_line" as the first entry, which will automatically put it on the line above it,
 * with the second/third entry matching #3 (text & url), allowing you to have 2 clickable links on one line.
 */
/datum/controller/subsystem/statpanels/proc/set_status_tab(client/target)
	if(!global_data)//statbrowser hasnt fired yet and we were called from immediate_send_stat_data()
		return
	target.stat_panel.send_message("update_stat", list(
		"global_data" = global_data,
		"other_str" = target.mob?.get_status_tab_items(),
	))

/datum/controller/subsystem/statpanels/proc/set_stats_tab(client/target)
	var/mob/M = target.mob
	if(!M)
		return
	target.stat_panel.send_message("update_stats", M.get_stats_tab_items())

/datum/controller/subsystem/statpanels/proc/load_class(percent)
	if(percent >= 80)
		return "high"
	if(percent >= 50)
		return "mid"
	return "low"

/datum/controller/subsystem/statpanels/proc/set_MC_tab(client/target)
	var/turf/eye_turf = get_turf(target.eye)
	var/coord_entry = COORD(eye_turf)
	if(!mc_data)
		generate_mc_data()
	target.stat_panel.send_message("update_mc", list("mc_data" = mc_data, "coord_entry" = coord_entry))

/datum/controller/subsystem/statpanels/proc/set_tickets_tab(client/target)
	var/list/ahelp_tickets = GLOB.ahelp_tickets.stat_entry()
	target.stat_panel.send_message("update_tickets", ahelp_tickets)

/datum/controller/subsystem/statpanels/proc/set_SDQL2_tab(client/target)
	var/list/sdql2A = list()
	sdql2A[++sdql2A.len] = list("", "Access Global SDQL2 List", REF(GLOB.sdql2_vv_statobj))
	var/list/sdql2B = list()
	for(var/datum/SDQL2_query/query as anything in GLOB.sdql2_queries)
		sdql2B = query.generate_stat()

	sdql2A += sdql2B
	target.stat_panel.send_message("update_sdql2", sdql2A)

/datum/controller/subsystem/statpanels/proc/generate_mc_data()
	mc_data = list(
		list("", "CPU:", "[world.cpu] ([world.map_cpu] map + [world.cpu - world.map_cpu] process)"),
		list("", "Maptick Percent:", "[world.cpu ? round((world.map_cpu/world.cpu) * 100) : 0]%"),
		list("", "Controller Overview:", "Click to view", "", "Controller-Overview"),
	)
	if(!CONFIG_GET(flag/disable_memory_stats))
		mc_data[++mc_data.len] = list("", "Memory:", SSmemory_stats.last_rss_mb ? "[SSmemory_stats.last_rss_mb] MB/3900 MB" : "sampling...")
	mc_data += list(
		list("", "Instances:", "[num2text(world.contents.len, 10)]"),
		list("", "World Time:", "[world.time]"),
		list("", "Globals:", GLOB.stat_entry(), text_ref(GLOB)),
		list("", "[config]:", config.stat_entry(), text_ref(config)),
		list("", "Byond:", "(FPS:[world.fps]) (TickCount:[world.time/world.tick_lag]) (TickDrift:[round(Master.tickdrift,1)]([round((Master.tickdrift/(world.time/world.tick_lag))*100,0.1)]%))\n  (Internal Tick Usage: [round(MAPTICK_LAST_INTERNAL_TICK_USAGE,0.1)]%)"),
		list("", "Master Controller:", Master.stat_entry(), text_ref(Master)),
		list("", "Failsafe Controller:", Failsafe.stat_entry(), text_ref(Failsafe)),
		list("", "", "")
	)
	for(var/datum/controller/subsystem/sub_system as anything in Master.subsystems)
		mc_data[++mc_data.len] = list("\[[sub_system.state_letter()]]", sub_system.name, sub_system.stat_entry(), text_ref(sub_system))

///immediately update the active statpanel tab of the target client
/datum/controller/subsystem/statpanels/proc/immediate_send_stat_data(client/target)
	if(!target.stat_panel?.is_ready())
		return FALSE

	if(target.stat_tab == "Round Info")
		set_status_tab(target)
		return TRUE

	if(target.stat_tab == "Stats")
		set_stats_tab(target)
		return TRUE

	if(target.mob?.listed_turf && target.stat_tab == "[target.mob.listed_turf]")
		target.send_listed_turf()
		return TRUE

	if(!target.holder)
		return FALSE

	var/can_mc = check_rights_for(target, R_DEBUG)

	if(can_mc && target.stat_tab == "MC" && Master.init_stage_completed >= INITSTAGE_MAX)
		set_MC_tab(target)
		return TRUE

	if(check_rights_for(target, R_AHELP) && target.stat_tab == "Tickets")
		set_tickets_tab(target)
		return TRUE

	if((!can_mc || !length(GLOB.sdql2_queries)) && ("SDQL2" in target.panel_tabs))
		target.stat_panel.send_message("remove_sdql2")

	else if(can_mc && length(GLOB.sdql2_queries) && target.stat_tab == "SDQL2")
		set_SDQL2_tab(target)

/client/proc/open_listed_turf(turf/T)
	if(!mob || !T || !mob.TurfAdjacent(T))
		return
	if(mob.listed_turf)
		LAZYREMOVE(mob.listed_turf.panel_listeners, src)
	mob.listed_turf = T
	LAZYADD(T.panel_listeners, src)
	listedturf_sig = null
	stat_panel.send_message("create_listedturf", "[T]")
	send_listed_turf()

/client/proc/listedturf_signature(turf/T)
	return "[REF(T)]|[length(T.contents)]|[mob?.see_invisible]"

/client/proc/update_listed_turf()
	var/turf/T = mob?.listed_turf
	if(!T || !mob.TurfAdjacent(T))
		if(listedturf_sig != null)
			if(T)
				LAZYREMOVE(T.panel_listeners, src)
			mob?.listed_turf = null
			listedturf_sig = null
			listedturf_looks = null
			clear_listedturf_appearances()
			stat_panel.send_message("remove_listedturf")
		return
	if(stat_tab == "[T]" && listedturf_changed(T))
		send_listed_turf()

/client/proc/listedturf_things(turf/T)
	var/list/overrides = list()
	for(var/image/override_image in images)
		if(override_image.override && override_image.loc?.loc == T)
			overrides += override_image.loc
	. = list()
	for(var/atom/thing in T)
		if(thing == mob)
			continue
		if(!thing.mouse_opacity && !ismob(thing))
			continue
		if(thing.invisibility > mob.see_invisible)
			continue
		if(length(overrides) && !ismob(thing) && (thing in overrides))
			continue
		. += thing

/client/proc/listedturf_changed(turf/T)
	if(listedturf_sig != listedturf_signature(T))
		return TRUE
	var/list/looks = listedturf_looks
	var/list/things = listedturf_things(T)
	if(length(looks) != min(length(things), STATBROWSER_TURF_HARD_CAP) + 2)
		return TRUE
	if(looks[1] != mob.appearance || looks[2] != T.appearance)
		return TRUE
	for(var/i in 1 to length(looks) - 2)
		var/atom/thing = things[i]
		if(thing.appearance != looks[i + 2])
			return TRUE
	return FALSE

/client/proc/send_listed_turf()
	var/turf/T = mob?.listed_turf
	if(!T)
		return
	listedturf_sig = listedturf_signature(T)
	var/list/old_appearances = listedturf_appearances
	listedturf_appearances = null
	listedturf_looks = list(mob.appearance, T.appearance)
	var/list/data = list(
		list("You", REF(mob), listedturf_icon(mob, old_appearances), TRUE),
		list(statpanel_strip_article("[T]"), REF(T), listedturf_icon(T, old_appearances)),
	)
	var/shown = 0
	var/item_icons = 0
	for(var/atom/thing as anything in listedturf_things(T))
		if(shown >= STATBROWSER_TURF_HARD_CAP)
			data += list(list("...more contents not shown", null, null, FALSE, "item"))
			break
		var/section = thing.statpanel_section
		var/thing_icon
		if(section != "item" || item_icons++ < STATBROWSER_TURF_ICON_CAP)
			thing_icon = listedturf_icon(thing, old_appearances)
		data += list(list(statpanel_strip_article("[thing]"), REF(thing), thing_icon, FALSE, section))
		listedturf_looks += thing.appearance
		shown++
	var/datum/hud/our_hud = mob?.hud_used
	if(our_hud?.vis_holder)
		for(var/old_appearance in old_appearances)
			if(!LAZYACCESS(listedturf_appearances, old_appearance))
				our_hud.vis_holder.vis_contents -= old_appearances[old_appearance]
	stat_panel.send_message("update_listedturf", data)

/client/proc/statpanel_can_drag(atom/thing)
	if(!mob || QDELETED(thing))
		return FALSE
	if(thing == mob)
		return TRUE
	var/turf/T = mob.listed_turf
	return T && (thing == T || thing.loc == T)

/client/proc/listedturf_icon(atom/thing, list/old_appearances)
	if(!thing.icon)
		return null
	if(ismob(thing) || length(thing.overlays) > 2 || !isfile(thing.icon))
		var/appearance_key = thing.appearance
		var/atom/movable/screen/container = LAZYACCESS(listedturf_appearances, appearance_key) || LAZYACCESS(old_appearances, appearance_key)
		if(!container)
			var/static/icon_serial = 0
			container = mob?.send_appearance(copy_appearance_filter_overlays(appearance_key), 0)
			container?.name = "[++icon_serial]"
		if(container)
			LAZYSET(listedturf_appearances, appearance_key, container)
			return "\ref[container]?v=[container.name]"
	return "\ref[thing.icon]?state=[thing.icon_state]&dir=[thing.dir]"

/client/proc/clear_listedturf_appearances()
	if(!LAZYLEN(listedturf_appearances))
		return
	var/datum/hud/our_hud = mob?.hud_used
	if(our_hud?.vis_holder)
		for(var/appearance_key in listedturf_appearances)
			our_hud.vis_holder.vis_contents -= listedturf_appearances[appearance_key]
	listedturf_appearances = null

/atom
	var/statpanel_section = "item"
	
/mob
	statpanel_section = "mob"

/obj/structure
	statpanel_section = "furniture"

/obj/machinery
	statpanel_section = "furniture"

/proc/statpanel_strip_article(name)
	if(findtext(name, "the ") == 1)
		return copytext(name, 5)
	return name

#undef STATBROWSER_TURF_HARD_CAP
#undef STATBROWSER_TURF_ICON_CAP
