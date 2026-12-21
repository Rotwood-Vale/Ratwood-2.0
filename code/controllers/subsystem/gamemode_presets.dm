// Pre-round gamemode vote and garrison-scaled antagonist slots. See /datum/gamemode_preset.

/// How much each combat job adds to the lesser villain budget. Jobs not listed add nothing.
GLOBAL_LIST_INIT(gamemode_fighter_weights, list(
	// Heavy hitters/Leadership/Limited Slots
	"Knight" = 2,
	"Knight Captain" = 2,
	"Martyr" = 2,
	"Inquisitor" = 2,
	"Master Warden" = 2,
	"Marshal" = 2,
	// Regular fighters
	"Rookie" = 1,
	"Squire" = 1,
	"Sergeant" = 1,
	"Retainer" = 1,
	"Man at Arms" = 1,
	"Watch Captain" = 1,
	"City Guard" = 1,
	"Vanguard" = 1,
	"Warden" = 1,
	"Templar" = 1,
	"Orthodoxist" = 1,
	// Adventurers
	"Mercenary" = 0.5,
	"Enslaved Adventurer" = 0.5,
	"Adventurer" = 0.5,
))

/datum/controller/subsystem/gamemode
	/// Weighted total of living combat jobs, from gamemode_fighter_weights.
	var/fighter_power = 0
	/// Preset type -> instance. Built lazily since votes happen before this subsystem fires.
	var/list/gamemode_presets
	/// Preset chosen by the vote or an admin. Can change until roundstart.
	var/selected_preset_type = /datum/gamemode_preset/standard
	/// Preset locked in at roundstart. Null during the lobby.
	var/datum/gamemode_preset/gamemode_preset
	/// Hard antagonist event picked for the selected preset, if any.
	var/datum/round_event_control/preset_hard_event
	/// Adventurer slots currently added by the selected preset, so switching presets does not stack them.
	var/preset_adventurer_bonus_applied = 0
	/// Current combined soft antag budget.
	var/soft_antag_budget = 0
	/// Job title -> slots that job currently gets from the budget.
	var/list/soft_antag_allocation = list()
	/// Counts down to the next recalculation of soft antag slots.
	COOLDOWN_DECLARE(soft_antag_update_cooldown)
	/// Anything the preset rolled when it locked in, for the staff roundstart report.
	var/gamemode_lock_report

/// Returns every preset, keyed by type.
/datum/controller/subsystem/gamemode/proc/get_gamemode_presets()
	if(!gamemode_presets)
		gamemode_presets = list()
		for(var/preset_type in subtypesof(/datum/gamemode_preset))
			var/datum/gamemode_preset/preset = new preset_type()
			if(!preset.name)
				qdel(preset)
				continue
			gamemode_presets[preset_type] = preset
	return gamemode_presets

/// Returns the preset with this name, or null.
/datum/controller/subsystem/gamemode/proc/get_gamemode_preset_by_name(preset_name)
	var/list/presets = get_gamemode_presets()
	for(var/preset_type in presets)
		var/datum/gamemode_preset/preset = presets[preset_type]
		if(preset.name == preset_name)
			return preset

/// The preset that applies right now: the locked one in round, the selected one in the lobby.
/datum/controller/subsystem/gamemode/proc/active_gamemode_preset()
	if(gamemode_preset)
		return gamemode_preset
	return get_gamemode_presets()[selected_preset_type]

// ------------------------------------------------------------------------------------------
// Vote
// ------------------------------------------------------------------------------------------

/// Names of the presets that ran in recent rounds, oldest first. Shown even after restarts.
/datum/controller/subsystem/gamemode/proc/load_gamemode_history()
	if(!fexists(GAMEMODE_HISTORY_FILE))
		return list()
	var/list/history = safe_json_decode(file2text(GAMEMODE_HISTORY_FILE))
	return islist(history) ? history : list()

/// Appends this round's preset to the history, keeping the last GAMEMODE_HISTORY_LENGTH rounds.
/datum/controller/subsystem/gamemode/proc/record_gamemode_history(preset_name)
	var/list/history = load_gamemode_history()
	history += preset_name
	if(length(history) > GAMEMODE_HISTORY_LENGTH)
		history.Cut(1, length(history) - GAMEMODE_HISTORY_LENGTH + 1)
	if(fexists(GAMEMODE_HISTORY_FILE))
		fdel(GAMEMODE_HISTORY_FILE)
	text2file(json_encode(history), GAMEMODE_HISTORY_FILE)

/// How many of the recent rounds ran this preset. More of the same game mode being selected weakens its chance to be voted next round
/datum/controller/subsystem/gamemode/proc/gamemode_recent_wins(preset_name)
	. = 0
	for(var/entry in load_gamemode_history())
		if(entry == preset_name)
			.++

/// Multiplier on a preset's votes. Recent wins lower it.
/datum/controller/subsystem/gamemode/proc/gamemode_vote_weight(preset_name)
	var/wins = gamemode_recent_wins(preset_name)
	return max(GAMEMODE_WEARINESS_FLOOR, 1 - (wins * GAMEMODE_WEARINESS_PER_WIN))

/// The repeat group that won both of the last two rounds, or null.
/datum/controller/subsystem/gamemode/proc/resting_repeat_group()
	var/list/history = load_gamemode_history()
	var/count = length(history)
	if(count < 2)
		return null
	var/datum/gamemode_preset/last = get_gamemode_preset_by_name(history[count])
	var/datum/gamemode_preset/before_last = get_gamemode_preset_by_name(history[count - 1])
	if(!last?.repeat_group || last.repeat_group != before_last?.repeat_group)
		return null
	return last.repeat_group

/// Votable preset names, minus any repeat group that won the last two rounds.
/datum/controller/subsystem/gamemode/proc/gamemode_vote_choices()
	var/list/presets = get_gamemode_presets()
	var/resting_group = resting_repeat_group()
	var/list/choices = list()
	for(var/preset_type in presets)
		var/datum/gamemode_preset/preset = presets[preset_type]
		if(!preset.votable)
			continue
		if(resting_group && preset.repeat_group == resting_group)
			continue
		choices += preset.name
	return choices

/// Names of the presets sitting out this vote, for the announcement.
/datum/controller/subsystem/gamemode/proc/resting_preset_names()
	var/list/names = list()
	var/resting_group = resting_repeat_group()
	if(!resting_group)
		return names
	var/list/presets = get_gamemode_presets()
	for(var/preset_type in presets)
		var/datum/gamemode_preset/preset = presets[preset_type]
		if(preset.votable && preset.repeat_group == resting_group)
			names += preset.name
	return names

/// Applies the vote winner. Falls back to Standard when nobody voted.
/datum/controller/subsystem/gamemode/proc/gamemode_vote_result(winner_name)
	var/datum/gamemode_preset/preset = get_gamemode_preset_by_name(winner_name)
	if(!preset)
		preset = get_gamemode_presets()[/datum/gamemode_preset/standard]
	select_gamemode_preset(preset.type)
	log_storyteller("Gamemode chosen by player vote: [preset.name].")

/// Sets the preset for the coming round. Does nothing once the round has started. (Duh.)
/datum/controller/subsystem/gamemode/proc/select_gamemode_preset(preset_type, announce = TRUE)
	if(gamemode_preset)
		return FALSE
	var/datum/gamemode_preset/preset = get_gamemode_presets()[preset_type]
	if(!preset)
		return FALSE
	selected_preset_type = preset_type

	if(preset_hard_event)
		rolled_villain_events -= preset_hard_event
		preset_hard_event = null
	if(preset.guaranteed_hard && length(preset.hard_events))
		var/list/candidates = list()
		for(var/event_type in preset.hard_events)
			var/datum/round_event_control/event = locate(event_type) in control
			if(event)
				candidates[event] = preset.hard_events[event_type]
		preset_hard_event = pickweight(candidates)
		if(preset_hard_event)
			rolled_villain_events |= preset_hard_event

	apply_preset_lobby_slots()
	if(announce)
		to_chat(world, span_notice("<b>Gamemode is [preset.name]!</b>"))
		to_chat(world, span_notice("[preset.vote_desc]"))
	message_admins("Gamemode set to [preset.name]. Greater villain: [preset_hard_event ? preset_hard_event.name : "none"]. (Hidden from players.)")
	return TRUE

/// Opens soft antag and adventurer slots to the preset's maximums for the lobby.
/datum/controller/subsystem/gamemode/proc/apply_preset_lobby_slots()
	var/datum/gamemode_preset/preset = active_gamemode_preset()
	if(!preset)
		return
	for(var/title in GAMEMODE_SOFT_ANTAG_JOBS)
		var/datum/job/soft_job = SSjob.GetJob(title)
		if(!soft_job)
			continue
		var/cap = preset.soft_caps[title] || 0
		soft_job.total_positions = cap
		soft_job.spawn_positions = cap
	var/datum/job/adventurer = SSjob.GetJob("Adventurer")
	if(adventurer)
		var/diff = preset.adventurer_bonus - preset_adventurer_bonus_applied
		adventurer.total_positions = max(0, adventurer.total_positions + diff)
		adventurer.spawn_positions = max(0, adventurer.spawn_positions + diff)
		preset_adventurer_bonus_applied = preset.adventurer_bonus

/// Called from pre_setup, before jobs are divided. Closes the vote and locks the preset in.
/datum/controller/subsystem/gamemode/proc/lock_gamemode_preset()
	if(istype(SSvote.current_vote, /datum/vote/gamemode))
		SSvote.end_vote()
	if(gamemode_preset)
		return
	var/list/presets = get_gamemode_presets()
	if(!presets[selected_preset_type])
		selected_preset_type = /datum/gamemode_preset/standard
	var/datum/gamemode_preset/selected = presets[selected_preset_type]
	if(selected.guaranteed_hard && !preset_hard_event)
		select_gamemode_preset(selected_preset_type, FALSE)
	gamemode_preset = selected
	gamemode_lock_report = gamemode_preset.on_lock()
	apply_preset_lobby_slots()
	record_gamemode_history(gamemode_preset.name)
	log_storyteller("Roundstart gamemode locked in: [gamemode_preset.name].")

/// Called from PostSetup once the [players]:tm: have spawned, before queued villains are spawned.
/datum/controller/subsystem/gamemode/proc/apply_gamemode_roundstart()
	if(!gamemode_preset)
		lock_gamemode_preset()
	update_crew_infos()
	if(preset_hard_event && active_players < GAMEMODE_HARD_ANTAG_MIN_POP)
		rolled_villain_events -= preset_hard_event
		message_admins("Gamemode: [preset_hard_event.name] skipped, [active_players] active players is below [GAMEMODE_HARD_ANTAG_MIN_POP].")
		log_storyteller("Skipped guaranteed hard antag [preset_hard_event.name]: active pop [active_players] < [GAMEMODE_HARD_ANTAG_MIN_POP].")
		preset_hard_event = null
	var/list/bonus_rolled = list()
	if(preset_hard_event && prob(gamemode_preset.extra_hard_chance))
		var/list/candidates = list()
		for(var/event_type in gamemode_preset.hard_events)
			var/datum/round_event_control/event = locate(event_type) in control
			if(event && event != preset_hard_event)
				candidates[event] = gamemode_preset.hard_events[event_type]
		var/datum/round_event_control/second = pickweight(candidates)
		if(second)
			rolled_villain_events |= second
			bonus_rolled += "[second.name] (second greater villain)"
	for(var/event_type in gamemode_preset.bonus_events)
		if(!prob(gamemode_preset.bonus_events[event_type]))
			continue
		var/datum/round_event_control/event = locate(event_type) in control
		if(event)
			rolled_villain_events |= event
			bonus_rolled += event.name
	for(var/event_type in gamemode_preset.greater_bonus_events)
		if(!prob(gamemode_preset.greater_bonus_events[event_type]))
			continue
		var/datum/round_event_control/event = locate(event_type) in control
		if(!event)
			continue
		if(active_players < GAMEMODE_HARD_ANTAG_MIN_POP)
			bonus_rolled += "[event.name] (rolled, skipped for low pop)"
			continue
		rolled_villain_events |= event
		bonus_rolled += event.name
	update_soft_antag_slots(TRUE)

	// Full breakdown for staff only. Players only ever see the intensity name.
	var/list/soft_text = list()
	for(var/title in soft_antag_allocation)
		if(soft_antag_allocation[title])
			soft_text += "[title] [soft_antag_allocation[title]]"
	message_admins("Gamemode roundstart ([gamemode_preset.name]): \
		greater villain [preset_hard_event ? preset_hard_event.name : "none"]; \
		bonus [length(bonus_rolled) ? english_list(bonus_rolled) : "none"]; \
		lesser villain budget [soft_antag_budget] from [fighter_power] fighter power ([length(soft_text) ? soft_text.Join(", ") : "none"]).\
		[gamemode_lock_report ? " [gamemode_lock_report]" : ""]")

// ------------------------------------------------------------------------------------------
// Garrison-scaled soft antag budget
// ------------------------------------------------------------------------------------------

/// Sums the weight of every living, non-AFK human in a listed combat job.
/datum/controller/subsystem/gamemode/proc/calculate_fighter_power()
	. = 0
	for(var/mob/player_mob as anything in GLOB.player_list)
		if(!player_mob?.client || player_mob.stat || player_mob.client.is_afk() || !ishuman(player_mob))
			continue
		var/role = player_mob.mind?.assigned_role
		if(role)
			. += GLOB.gamemode_fighter_weights[role] || 0

/// Returns the soft antag budget for this preset from current fighter power.
/datum/controller/subsystem/gamemode/proc/calculate_soft_antag_budget(datum/gamemode_preset/preset)
	fighter_power = calculate_fighter_power()
	if(!preset || preset.soft_total_cap <= 0)
		return 0
	// Fighters are spread over four factions that rarely cooperate, so each counts for less (see define).
	var/combatants = fighter_power * GAMEMODE_FIGHTER_EFFECTIVENESS
	var/budget = FLOOR(preset.soft_base + (combatants * preset.soft_per_combatant) + 0.0001, 1)
	var/guaranteed_slots = 0
	for(var/title in preset.soft_minimums)
		guaranteed_slots += preset.soft_minimums[title]
	return max(clamp(budget, 0, preset.soft_total_cap), guaranteed_slots)

/// Splits the budget between soft antag jobs. Guaranteed slots are filled first, then each slot goes to the job furthest below its share of its cap.
/datum/controller/subsystem/gamemode/proc/allocate_soft_antag_budget(datum/gamemode_preset/preset, budget)
	var/list/allocation = list()
	for(var/title in GAMEMODE_SOFT_ANTAG_JOBS)
		var/minimum = preset.soft_minimums[title] || 0
		allocation[title] = minimum
		budget -= minimum
	while(budget > 0)
		var/best_title
		var/best_fill = INFINITY
		for(var/title in GAMEMODE_SOFT_ANTAG_JOBS)
			var/cap = preset.soft_caps[title] || 0
			if(allocation[title] >= cap)
				continue
			var/fill = allocation[title] / cap
			if(fill < best_fill)
				best_fill = fill
				best_title = title
		if(!best_title)
			break
		allocation[best_title]++
		budget--
	return allocation

/// Recalculates the budget from the living garrison and applies it to the soft antag jobs.
/datum/controller/subsystem/gamemode/proc/update_soft_antag_slots(roundstart = FALSE)
	var/datum/gamemode_preset/preset = active_gamemode_preset()
	if(!preset)
		return
	update_crew_infos()
	soft_antag_budget = calculate_soft_antag_budget(preset)
	soft_antag_allocation = allocate_soft_antag_budget(preset, soft_antag_budget)
	COOLDOWN_START(src, soft_antag_update_cooldown, GAMEMODE_SOFT_ANTAG_UPDATE_INTERVAL)

	for(var/title in GAMEMODE_SOFT_ANTAG_JOBS)
		var/datum/job/soft_job = SSjob.GetJob(title)
		if(!soft_job)
			continue
		var/allowed = soft_antag_allocation[title]
		if(roundstart)
			trim_villain_queue(title, max(0, allowed - soft_job.current_positions))
		var/slots = max(soft_job.current_positions + count_queued_villains(title), allowed)
		soft_job.total_positions = slots
		soft_job.spawn_positions = slots

	if(roundstart)
		log_storyteller("Soft antag budget [soft_antag_budget] from [fighter_power] fighter power: [json_encode(soft_antag_allocation)].")

/// Keeps this many queued villains for a job and sends the rest back to the lobby.
/datum/controller/subsystem/gamemode/proc/trim_villain_queue(job_title, keep)
	var/list/queued = list()
	for(var/ckey in queued_villains)
		if(queued_villains[ckey] == job_title)
			queued += ckey
	if(length(queued) <= keep)
		return
	shuffle_inplace(queued)
	for(var/queue_index in (keep + 1) to length(queued))
		var/ckey = queued[queue_index]
		queued_villains -= ckey
		for(var/mob/dead/new_player/player as anything in GLOB.new_player_list)
			if(player.ckey == ckey)
				to_chat(player, span_warning("The garrison is too thin to draw another [job_title] this dae. Choose another role from the lobby."))
				break

/// How many more of this low antag job the garrison budget allows right now.
/datum/controller/subsystem/gamemode/proc/soft_antag_room(job_title)
	var/datum/job/soft_job = SSjob.GetJob(job_title)
	if(!soft_job)
		return 0
	return max(0, (soft_antag_allocation[job_title] || 0) - soft_job.current_positions)

/// Raises a low antag job's slots by up to `amount`, never beyond the garrison budget.
/// Returns how many slots were opened.
/datum/controller/subsystem/gamemode/proc/open_soft_antag_slots(job_title, amount)
	var/datum/job/soft_job = SSjob.GetJob(job_title)
	if(!soft_job)
		return 0
	var/limit = max(soft_job.current_positions, soft_antag_allocation[job_title] || 0)
	var/new_total = min(soft_job.total_positions + amount, limit)
	var/opened = max(0, new_total - soft_job.total_positions)
	soft_job.total_positions += opened
	soft_job.spawn_positions = max(soft_job.spawn_positions, soft_job.total_positions)
	return opened

// Migration waves bring low antags too, so they only fire while the garrison budget has room.
/datum/round_event_control/antagonist/migrant_wave/gnolls/canSpawnEvent(players_amt, gamemode, fake_check)
	. = ..()
	if(. && !SSgamemode.soft_antag_room("Gnoll"))
		return FALSE

/datum/round_event_control/antagonist/migrant_wave/bandits/canSpawnEvent(players_amt, gamemode, fake_check)
	. = ..()
	if(. && !SSgamemode.soft_antag_room("Bandit"))
		return FALSE
