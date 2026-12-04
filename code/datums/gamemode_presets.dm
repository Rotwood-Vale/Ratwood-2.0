// Pre-round gamemode presets. Players vote between these in the lobby (see /datum/vote/gamemode). A preset only decides antagonists. Events are still driven by the god storytellers.
// Low antagonists (wretch, gnoll, bandit) share one budget that scales with the town's fighters:
//   budget = soft_base + (garrison + holy warriors) * soft_per_combatant, clamped to soft_total_cap.
// The budget is split between the jobs in soft_caps proportionally to each job's cap, and is
// recalculated from the living garrison every GAMEMODE_SOFT_ANTAG_UPDATE_INTERVAL during the round.
/datum/gamemode_preset
	/// Name shown in the vote. Must be unique.
	var/name
	// One line shown to players when voting and when the preset wins.
	var/vote_desc
	// Which vote pool this preset belongs to (GAMEMODE_POOL_*).
	var/pool
	// Whether players can vote for this preset.
	var/votable = TRUE

	// Flat soft antag slots before counting fighters.
	var/soft_base = 0
	// Soft antag slots granted per garrison or holy warrior in the round.
	var/soft_per_combatant = 0
	// Hard ceiling on the combined soft antag budget.
	var/soft_total_cap = 0
	// Job title -> most slots that job may get from the budget. Jobs not listed get 0.
	var/list/soft_caps = list()

	// Whether one hard antagonist is guaranteed at roundstart (needs GAMEMODE_HARD_ANTAG_MIN_POP).
	var/guaranteed_hard = FALSE
	// Hard antagonist event type -> weight, one is picked when guaranteed_hard is set.
	var/list/hard_events = list()
	// Event type -> percent chance to also run at roundstart.
	var/list/bonus_events = list()
	// Greater villain event type -> percent chance to run at roundstart. Needs GAMEMODE_HARD_ANTAG_MIN_POP.
	// For presets without a guaranteed greater villain that should still sometimes get one.
	var/list/greater_bonus_events = list()

	// Percent chance of a second, different greater villain from hard_events. Needs GAMEMODE_HARD_ANTAG_MIN_POP.
	var/extra_hard_chance = 0

	// Extra adventurer slots opened by this preset.
	var/adventurer_bonus = 0
	// Stops the storyteller from injecting antagonists mid-round.
	var/block_midround_antags = FALSE

// Called once when the preset is locked in at roundstart, before villain slots are applied.
// Returns text describing anything rolled, for the staff report, or null.
/datum/gamemode_preset/proc/on_lock()
	return null

// Short text listing what the preset can spawn, used in the vote announcement.
/datum/gamemode_preset/proc/get_summary()
	var/list/parts = list()
	if(guaranteed_hard)
		parts += "one guaranteed greater villain"
	else if(length(greater_bonus_events))
		parts += "a chance of a greater villain"
	for(var/title in soft_caps)
		if(soft_caps[title] > 0)
			parts += "[title] up to [soft_caps[title]]"
	// Bonus events are not named here so players only learn the intensity, not the specific antagonists.
	if(length(bonus_events))
		parts += "a chance of other villains"
	if(adventurer_bonus)
		parts += "+[adventurer_bonus] adventurer slots"
	if(!length(parts))
		return "No villains."
	var/text = english_list(parts)
	if(soft_total_cap > 0)
		text += ". Lesser villains scale with the garrison, at most [soft_total_cap] in total"
	return "[text]."

// Extended round option: The resident ERP round option /j
/datum/gamemode_preset/peaceful
	name = "Peaceful"
	vote_desc = "No villains. Wanderers flock to these lands instead."
	pool = GAMEMODE_POOL_PEACE
	adventurer_bonus = 20
	block_midround_antags = TRUE

// Low Intensity: no greater villains, lesser villains scale with the garrison
/datum/gamemode_preset/low
	name = "Low Intensity"
	vote_desc = "No greater villains. The lands take a breath in peace...for now."
	pool = GAMEMODE_POOL_UNREST
	soft_base = 1
	soft_per_combatant = 0.5
	soft_total_cap = 5
	soft_caps = list("Wretch" = 4, "Gnoll" = 2)

/// The default "normal" intensity
/datum/gamemode_preset/standard
	name = "Standard Intensity"
	vote_desc = "Lesser villains scale with the garrison. A greater villain may lurk beyond the walls."
	pool = GAMEMODE_POOL_UNREST
	soft_base = 2
	soft_per_combatant = 1.2
	soft_total_cap = 14
	soft_caps = list("Wretch" = 8, "Gnoll" = 3, "Bandit" = 3)
	bonus_events = list(/datum/round_event_control/antagonist/solo/assassins = 25)
	// We lack good antag spread so I am throwing VL in as allowed. These numbers need to be tweaked likely.
	greater_bonus_events = list(/datum/round_event_control/antagonist/solo/vampires = 20)


// Nedium Intensity: This is when antags like Cult can start spawning
/datum/gamemode_preset/medium
	name = "Medium Intensity"
	vote_desc = "A greater villain is guaranteed. More gnolls and bandits than Standard."
	pool = GAMEMODE_POOL_STRIFE
	soft_base = 2
	soft_per_combatant = 1.6
	soft_total_cap = 18
	soft_caps = list("Wretch" = 8, "Gnoll" = 5, "Bandit" = 5)
	guaranteed_hard = TRUE
	hard_events = list(
	// Aka what major antags can spawn
		/datum/round_event_control/antagonist/solo/masquerade = 10,
		/datum/round_event_control/antagonist/solo/vampires = 4,
		/datum/round_event_control/antagonist/solo/zizo_cult = 6,
	)

/datum/gamemode_preset/high
	name = "High Intensity"
	vote_desc = "A greater villain is guaranteed. Plenty of lesser villains too."
	pool = GAMEMODE_POOL_STRIFE
	soft_base = 3
	soft_per_combatant = 1.9
	soft_total_cap = 22
	soft_caps = list("Wretch" = 8, "Gnoll" = 7, "Bandit" = 7)
	guaranteed_hard = TRUE.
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
	vote_desc = "Anything goes. Pray the garrison is ready."
	pool = GAMEMODE_POOL_CHAOS
	soft_base = 2
	soft_per_combatant = 1
	soft_total_cap = 24
	soft_caps = list("Wretch" = 12, "Gnoll" = 8, "Bandit" = 8)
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

/datum/gamemode_preset/pure_random/get_summary()
	return "One or two greater villains and a random mix of lesser villains. Fuck around and find out. Lesser villains still scale with the garrison."

/datum/gamemode_preset/pure_random/on_lock()
	soft_base = rand(1, 4)
	soft_per_combatant = pick(0.75, 1, 1.5, 2, 2.5)
	soft_total_cap = rand(12, 24)
	soft_caps = list(
		"Wretch" = rand(0, 12),
		"Gnoll" = rand(0, 8),
		"Bandit" = rand(0, 8),
	)
	if(!soft_caps["Wretch"] && !soft_caps["Gnoll"] && !soft_caps["Bandit"])
		soft_caps[pick("Wretch", "Gnoll", "Bandit")] = 4
	return "Pure Random rolled [soft_base] + [soft_per_combatant] per fighter, total cap [soft_total_cap], caps Wretch [soft_caps["Wretch"]], Gnoll [soft_caps["Gnoll"]], Bandit [soft_caps["Bandit"]]."
