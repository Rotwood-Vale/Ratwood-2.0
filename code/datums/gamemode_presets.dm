// Pre-round gamemode presets. Players vote between these in the lobby (see /datum/vote/gamemode). A preset only decides antagonists. Events are still driven by the god storytellers.
// Low antagonists (wretch, gnoll, bandit) share one budget that scales with the town's fighters:
//   budget = soft_base + fighter power * GAMEMODE_FIGHTER_EFFECTIVENESS * soft_per_combatant, clamped to soft_total_cap.
//   Fighter power weighs each combat job (see gamemode_fighter_weights).
// Jobs in soft_minimums get those slots first, even if the budget has to grow to fit them.
// The rest of the budget is split between the jobs in soft_caps proportionally to each job's cap, and is
// recalculated from the living garrison every GAMEMODE_SOFT_ANTAG_UPDATE_INTERVAL during the round.
/datum/gamemode_preset
	/// Name shown in the vote. Must be unique.
	var/name
	/// One line shown to players when voting and when the preset wins.
	var/vote_desc
	/// Which vote pool this preset belongs to (GAMEMODE_POOL_*).
	var/pool
	/// Whether players can vote for this preset.
	var/votable = TRUE

	/// Flat soft antag slots before counting fighters.
	var/soft_base = 0
	/// Soft antag slots granted per point of effective fighter power.
	var/soft_per_combatant = 0
	/// Hard ceiling on the combined soft antag budget.
	var/soft_total_cap = 0
	/// Job title -> most slots that job may get from the budget. Jobs not listed get 0.
	var/list/soft_caps = list()
	/// Job title -> slots that job always gets, however thin the garrison is. Must not exceed its soft_caps entry.
	var/list/soft_minimums = list()

	/// Whether one hard antagonist is guaranteed at roundstart (needs GAMEMODE_HARD_ANTAG_MIN_POP).
	var/guaranteed_hard = FALSE
	/// Hard antagonist event type -> weight, one is picked when guaranteed_hard is set.
	var/list/hard_events = list()
	/// Event type -> percent chance to also run at roundstart.
	var/list/bonus_events = list()
	/// Greater villain event type -> percent chance to run at roundstart. Needs GAMEMODE_HARD_ANTAG_MIN_POP.
	/// For presets without a guaranteed greater villain that should still sometimes get one.
	var/list/greater_bonus_events = list()

	/// Percent chance of a second, different greater villain from hard_events. Needs GAMEMODE_HARD_ANTAG_MIN_POP.
	var/extra_hard_chance = 0

	/// Extra adventurer slots opened by this preset.
	var/adventurer_bonus = 0
	/// Stops the storyteller from injecting antagonists mid-round.
	var/block_midround_antags = FALSE
	/// Presets in the same repeat group are left off the next vote if that group won the last two rounds.
	var/repeat_group

/// Called once when the preset is locked in at roundstart, before villain slots are applied.
/// Returns text describing anything rolled, for the staff report, or null.
/datum/gamemode_preset/proc/on_lock()
	return null

// Extended round option: The resident ERP round option /j
/datum/gamemode_preset/peaceful
	name = "Peaceful"
	vote_desc = "No villains. Wanderers flock to these lands instead."
	pool = GAMEMODE_POOL_PEACE
	repeat_group = GAMEMODE_REPEAT_CALM
	adventurer_bonus = 20
	block_midround_antags = TRUE

// Low Intensity: no greater villains, lesser villains scale with the garrison
/datum/gamemode_preset/low
	name = "Low Intensity"
	vote_desc = "No greater villains. The lands take a breath in peace...for now."
	pool = GAMEMODE_POOL_UNREST
	repeat_group = GAMEMODE_REPEAT_CALM
	soft_base = 1
	soft_per_combatant = 0.5
	soft_total_cap = 5
	soft_caps = list("Wretch" = 4, "Gnoll" = 2)

// The default "normal" intensity
/datum/gamemode_preset/standard
	name = "Standard Intensity"
	vote_desc = "Lesser villains scale with the garrison. A greater villain may lurk beyond the walls."
	pool = GAMEMODE_POOL_UNREST
	soft_base = 2
	soft_per_combatant = 1.5
	soft_total_cap = 17
	soft_caps = list("Wretch" = 10, "Gnoll" = 3, "Bandit" = 4)
	soft_minimums = list("Bandit" = 2)
	bonus_events = list(/datum/round_event_control/antagonist/solo/assassins = 25)
	// We lack good antag spread so I am throwing VL in as allowed. These numbers need to be tweaked likely.
	greater_bonus_events = list(/datum/round_event_control/antagonist/solo/vampires = 20)


// Nedium Intensity: This is when antags like Cult can start spawning
/datum/gamemode_preset/medium
	name = "Medium Intensity"
	vote_desc = "A greater villain is guaranteed. More gnolls and bandits than Standard."
	pool = GAMEMODE_POOL_STRIFE
	repeat_group = GAMEMODE_REPEAT_INTENSE
	soft_base = 2
	soft_per_combatant = 1.7
	soft_total_cap = 19
	soft_caps = list("Wretch" = 8, "Gnoll" = 4, "Bandit" = 7)
	soft_minimums = list("Bandit" = 3)
	guaranteed_hard = TRUE
	hard_events = list(
	// Aka what major antags can spawn
		/datum/round_event_control/antagonist/solo/masquerade = 10,
		/datum/round_event_control/antagonist/solo/vampires = 4,
		/datum/round_event_control/antagonist/solo/zizo_cult = 6,
	)
	bonus_events = list(
		/datum/round_event_control/antagonist/solo/assassins = 35,
		/datum/round_event_control/antagonist/solo/dreamwalker = 35,
	)

/datum/gamemode_preset/high
	name = "High Intensity"
	vote_desc = "A greater villain is guaranteed. Plenty of lesser villains too."
	pool = GAMEMODE_POOL_STRIFE
	repeat_group = GAMEMODE_REPEAT_INTENSE
	soft_base = 3
	soft_per_combatant = 1.7
	soft_total_cap = 20
	soft_caps = list("Wretch" = 6, "Gnoll" = 5, "Bandit" = 9)
	soft_minimums = list("Bandit" = 4)
	guaranteed_hard = TRUE
	hard_events = list(
		/datum/round_event_control/antagonist/solo/masquerade = 10,
		/datum/round_event_control/antagonist/solo/vampires = 4,
		/datum/round_event_control/antagonist/solo/zizo_cult = 6,
	)
	bonus_events = list(
		/datum/round_event_control/antagonist/solo/assassins = 50,
		/datum/round_event_control/antagonist/solo/dreamwalker = 50,
	)

// FAFO Option: This is the old "Chaos" option, the lesser antags still scale with the garrison/fighter count
/datum/gamemode_preset/pure_random
	name = "Pure Random"
	vote_desc = "Fuck around and find out. Anything goes. Pray the garrison is ready."
	pool = GAMEMODE_POOL_CHAOS
	soft_base = 2
	soft_per_combatant = 1
	soft_total_cap = 22
	soft_caps = list("Wretch" = 10, "Gnoll" = 5, "Bandit" = 10)
	soft_minimums = list("Bandit" = 2)
	guaranteed_hard = TRUE
	extra_hard_chance = 35
	hard_events = list(
		/datum/round_event_control/antagonist/solo/masquerade = 10,
		/datum/round_event_control/antagonist/solo/vampires = 10,
		/datum/round_event_control/antagonist/solo/zizo_cult = 10,
	)
	bonus_events = list(
		/datum/round_event_control/antagonist/solo/assassins = 50,
		/datum/round_event_control/antagonist/solo/dreamwalker = 50,
	)

/datum/gamemode_preset/pure_random/on_lock()
	soft_base = rand(1, 4)
	soft_per_combatant = pick(1, 1.5, 2, 2.5)
	soft_total_cap = rand(12, 22)
	soft_caps = list(
		"Wretch" = rand(0, 10),
		"Gnoll" = rand(0, 5),
		"Bandit" = rand(soft_minimums["Bandit"], 10),
	)
	return "Pure Random rolled [soft_base] + [soft_per_combatant] per fighter, total cap [soft_total_cap], caps Wretch [soft_caps["Wretch"]], Gnoll [soft_caps["Gnoll"]], Bandit [soft_caps["Bandit"]]."
