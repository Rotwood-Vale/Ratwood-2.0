/datum/frost_challenger_ai
	var/commit_until = 0
	var/last_offensive_attempt = 0
	var/last_confirmed_attack = 0
	var/offensive_attempts = 0
	var/confirmed_attacks = 0
	var/pressure_started = 0
	var/pressure_sample = 0
	var/dead_zone_time = 0
	var/nonproductive_steps = 0
	var/conversion_until = 0
	var/defense_conversions = 0
	var/facing_changes = 0
	var/unlocked_decisions = 0
	var/escape_started = 0
	var/escape_distance = 0
	var/sustain_backoff = 0
	var/abandoned_sustain = 0
	var/list/action_failures = list()
	var/list/action_backoff = list()

/datum/frost_challenger_ai/proc/pressure_event(kind)
	if(kind == "successful attack")
		last_confirmed_attack = world.time
		confirmed_attacks++
		nonproductive_steps = 0
		if(world.time < conversion_until)
			defense_conversions++
			conversion_until = 0
	if(kind in list("perfect defend", "parry", "feint success", "bait success", "kick knockdown", "opponent exhaustion", "opponent guard break"))
		conversion_until = world.time + 3 SECONDS
		commit_until = max(commit_until, conversion_until)
	if(kind == "received damage" && world.time - last_offensive_attempt > 2 SECONDS)
		commit_until = max(commit_until, world.time + profile.offensive_commitment)

/datum/frost_challenger_ai/proc/update_pressure()
	if(!pressure_started)
		pressure_started = world.time
	var/delta = pressure_sample ? min(10, world.time - pressure_sample) : 0
	pressure_sample = world.time
	if(observation.distance > observation.own_reach && observation.distance <= observation.opponent_reach)
		dead_zone_time += delta
	if(world.time - max(last_offensive_attempt, pressure_started) >= profile.offensive_starvation || recovery_window() || world.time < conversion_until)
		if(observation.fatigue < 0.8 && capabilities["offense"])
			commit_until = max(commit_until, world.time + profile.offensive_commitment)
	if(world.time < commit_until)
		observation.preferred_distance = min(observation.own_reach, 1)
	if(escape_started && (world.time - escape_started >= profile.sustain_escape_limit || nonproductive_steps >= 4))
		if(observation.distance <= escape_distance)
			abandoned_sustain++
			sustain_backoff = world.time + 4 SECONDS
			commit_until = world.time + profile.offensive_commitment
		escape_started = 0

/datum/frost_challenger_ai/proc/pressure_scores(can_attack)
	if(world.time < sustain_backoff)
		for(var/action in list("disengage", "recover"))
			scores[action] = 0
	if(world.time >= commit_until || observation.fatigue >= 0.9 || !capabilities["offense"])
		return
	for(var/action in list("taunt", "fidget", "grip", "repair"))
		scores[action] = 0
	if(observation.fatigue < 0.75)
		scores["recover"] = 0
	if(observation.distance > observation.own_reach)
		scores["approach"] = max(scores["approach"], 120 + min(20, nonproductive_steps * 3))
	else if(can_attack && !observation.guarding)
		scores["offense"] = max(scores["offense"], 105)
		scores["reposition"] = 0
	if(observation.guarding && observation.distance > 1)
		scores["approach"] = max(scores["approach"], 125)

/datum/frost_challenger_ai/proc/action_result(action, success)
	if(!success && world.time < next_step_at && (action in list("recover", "disengage", "spacing", "reposition", "approach")))
		return
	if(success)
		action_failures[action] = 0
		return
	action_failures[action]++
	if(action_failures[action] >= 2)
		action_backoff[action] = world.time + 1 SECONDS
	if(action in list("recover", "disengage", "spacing", "reposition", "approach"))
		nonproductive_steps++
