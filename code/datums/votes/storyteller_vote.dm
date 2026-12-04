// Pre-round gamemode vote. Votes are summed per pool first, then the top option inside the winning pool wins
// so two similar preesets do not split each other's votes. The pool that won last round is left out.
// Presets that won often in recent rounds are worn down: their votes count for less (see gamemode_vote_weight).
/datum/vote/gamemode
	name = GAMEMODE_VOTE
	override_question = "Gamemode"
	default_message = "Vote for how villainous this round will be."
	// Placeholder so the vote subsystem registers this vote; real choices are built in create_vote().
	default_choices = list("Standard Intensity")
	count_method = VOTE_COUNT_METHOD_SINGLE
	winner_method = VOTE_WINNER_METHOD_SIMPLE

/datum/vote/gamemode/can_be_initiated(forced)
	. = ..()
	if(. != VOTE_AVAILABLE)
		return .
	if(forced)
		return .
	return "Only admins can create custom votes."

/datum/vote/gamemode/create_vote(mob/vote_creator)
	. = ..()
	choices.Cut()
	for(var/preset_name in SSgamemode.gamemode_vote_choices())
		choices[preset_name] = 0
	// Show the default preset's villain slots in the lobby until the vote picks one.
	SSgamemode.apply_preset_lobby_slots()
	return length(choices) > 0

/datum/vote/gamemode/initiate_vote(initiator, duration)
	. = ..()
	for(var/preset_name in choices)
		var/datum/gamemode_preset/preset = SSgamemode.get_gamemode_preset_by_name(preset_name)
		if(!preset)
			continue
		var/weariness = ""
		var/weight = SSgamemode.gamemode_vote_weight(preset_name)
		if(weight < 1)
			weariness = " <i>(Wearied: won [SSgamemode.gamemode_recent_wins(preset_name)] of the last [GAMEMODE_HISTORY_LENGTH] rounds, votes count [round(weight * 100)]%.)</i>"
		to_chat(world, span_notice("<b>[preset.name]</b>: [preset.vote_desc] [preset.get_summary()][weariness]"))

// Votes for an option after weariness is applied.
/datum/vote/gamemode/proc/weighted_votes(option)
	return choices[option] * SSgamemode.gamemode_vote_weight(option)

/datum/vote/gamemode/proc/weighted_pool_totals()
	var/list/pool_totals = list()
	for(var/option in choices)
		var/datum/gamemode_preset/preset = SSgamemode.get_gamemode_preset_by_name(option)
		if(!preset)
			continue
		pool_totals[preset.pool] += weighted_votes(option)
	return pool_totals

/datum/vote/gamemode/get_vote_result(list/non_voters)
	. = ..()
	var/list/pool_totals = weighted_pool_totals()
	var/best_pool_votes = 0
	for(var/pool in pool_totals)
		best_pool_votes = max(best_pool_votes, pool_totals[pool])
	if(!best_pool_votes)
		return list()
	var/list/winning_pools = list()
	for(var/pool in pool_totals)
		if(pool_totals[pool] == best_pool_votes)
			winning_pools += pool
	var/winning_pool = pick(winning_pools)

	var/best_option_votes = 0
	var/list/winners = list()
	for(var/option in choices)
		var/datum/gamemode_preset/preset = SSgamemode.get_gamemode_preset_by_name(option)
		if(!preset || preset.pool != winning_pool)
			continue
		var/votes = weighted_votes(option)
		if(votes > best_option_votes)
			best_option_votes = votes
			winners = list(option)
		else if(votes == best_option_votes && votes > 0)
			winners += option
	return winners

/datum/vote/gamemode/get_winner_text(list/all_winners, real_winner, list/non_voters)
	var/returned_text = "\n[span_bold("After weariness:")]"
	for(var/option in choices)
		var/weight = SSgamemode.gamemode_vote_weight(option)
		returned_text += "\n\t[option]: [round(weighted_votes(option), 0.01)][weight < 1 ? " ([choices[option]] x [round(weight * 100)]%)" : ""]"
	return returned_text + ..()

/datum/vote/gamemode/finalize_vote(winning_option)
	SSgamemode.gamemode_vote_result(winning_option)
