/datum/frost_challenger_memory
	var/datum/weakref/opponent
	var/last_seen = 0
	var/last_decay = 0
	var/last_attack = 0
	var/attack_interval = 12
	var/last_distance = -1
	var/turf/last_opponent_turf
	var/last_guard = FALSE
	var/last_observed_intent
	var/last_windup = 0
	var/known_recovery_until = 0
	var/known_baited_until = 0
	var/list/behavior = list("attacks" = 0, "forward" = 0, "retreat" = 0, "guard" = 0, "feint" = 0, "wall" = 0, "close" = 0, "far" = 0, "wins" = 0, "losses" = 0)
	var/list/zones = list()
	var/list/zone_history = list()
	var/list/intent_history = list()
	var/list/own_zone_history = list()
	var/list/zone_success = list()
	var/list/zone_failure = list()
	var/list/countered_zones = list()
	var/list/counter_until = list()
	var/list/prediction_wins = list()
	var/list/prediction_losses = list()
	var/bait_successes = 0
	var/bait_failures = 0
	var/enemy_bait_successes = 0
	var/predicted_zone
	var/prediction_confidence = 0

/datum/frost_challenger_memory/New(mob/living/M)
	opponent = WEAKREF(M)
	last_seen = world.time
	last_decay = world.time

/datum/frost_challenger_memory/proc/decay()
	var/delta = world.time - last_decay
	if(delta <= 0)
		return

	var/factor = 0.5 ** (delta / 200)
	for(var/list/weights as anything in list(behavior, zones, zone_success, zone_failure, countered_zones, prediction_wins, prediction_losses))
		for(var/key in weights)
			weights[key] *= factor
	last_decay = world.time

/datum/frost_challenger_memory/proc/note(kind, weight = 1)
	decay()
	behavior[kind] += weight
	last_seen = world.time

/datum/frost_challenger_memory/proc/attack_seen(datum/intent/I)
	note("attacks")
	if(last_attack && world.time > last_attack)
		attack_interval = clamp(attack_interval * 0.65 + (world.time - last_attack) * 0.35, 3, 40)
	last_attack = world.time

	if(I?.swingdelay && I.swingdelay_type)
		last_observed_intent = I.type
		last_windup = I.swingdelay
		intent_history += I.type
		if(intent_history.len > 12)
			intent_history.Cut(1, 2)

		known_recovery_until = world.time + max(I.swingdelay + 3, initial(I.clickcd))

/datum/frost_challenger_memory/proc/limb_seen(zone)
	zone = check_zone(zone)
	if(!zone)
		return
	decay()
	zones[zone] += 1
	zone_history += zone
	if(zone_history.len > 12)
		zone_history.Cut(1, 2)

/datum/frost_challenger_memory/proc/own_attack(zone, success)
	zone = check_zone(zone)
	decay()
	own_zone_history += zone
	if(own_zone_history.len > 12)
		own_zone_history.Cut(1, 2)
	if(success)
		zone_success[zone] += 1
	else
		zone_failure[zone] += 1

/datum/frost_challenger_memory/proc/countered(zone, duration)
	zone = check_zone(zone)
	decay()
	countered_zones[zone] += 1
	counter_until[zone] = world.time + duration
	enemy_bait_successes++
	note("losses")

/datum/frost_challenger_memory/proc/predict_limb()
	decay()
	var/total = 0
	var/best_weight = 0
	predicted_zone = null
	for(var/zone in zones)
		total += zones[zone]
		if(zone != BODY_ZONE_CHEST && zones[zone] > best_weight)
			best_weight = zones[zone]
			predicted_zone = zone
	prediction_confidence = 0
	if(predicted_zone && total >= 1.5)
		var/reliability = (prediction_wins[predicted_zone] + 1) / (prediction_wins[predicted_zone] + prediction_losses[predicted_zone] + 1)
		prediction_confidence = min(1, best_weight / max(0.01, total) * reliability)
	return predicted_zone
