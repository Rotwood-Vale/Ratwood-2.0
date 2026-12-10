/datum/frost_challenger_setup
	var/profile_type = /datum/frost_challenger_profile
	var/combat_mode = FROST_CHALLENGER_GROUP
	var/datum/weakref/opponent
	var/datum/weakref/observer
	var/paused = FALSE
	var/require_client = TRUE
	var/complete = FALSE

/datum/frost_challenger_setup/proc/valid(turf/location)
	var/mob/living/M = opponent?.resolve()
	return complete && isopenturf(location) && !location.density && ispath(profile_type, /datum/frost_challenger_profile) && (combat_mode in list(FROST_CHALLENGER_DUEL, FROST_CHALLENGER_GROUP)) && !QDELETED(M) && M.stat != DEAD && (!require_client || M.client) && M.z == location.z && get_dist(location, M) <= 14 && (M in view(14, location))

/datum/frost_challenger_setup/proc/spawn_at(turf/location)
	if(!valid(location))
		return null
	var/mob/living/carbon/human/species/human/northern/frost_challenger/H = new(location, src)
	return QDELETED(H) ? null : H

/datum/frost_challenger_ai
	var/configuration_ready = FALSE
	var/combat_mode = FROST_CHALLENGER_GROUP
	var/datum/weakref/designated_opponent
	var/datum/weakref/tm_observer
	var/designated_available = FALSE
	var/target_requires_client = FALSE
	var/initial_target_until = 0

/datum/frost_challenger_ai/proc/apply_setup(datum/frost_challenger_setup/setup)
	if(setup)
		combat_mode = setup.combat_mode
		tm_observer = setup.observer
		target_requires_client = setup.require_client
		paused = setup.paused
		if(!assign_opponent(setup.opponent?.resolve()))
			return FALSE
	configuration_ready = TRUE
	return TRUE

/datum/frost_challenger_ai/proc/can_engage(mob/living/M)
	if(QDELETED(M) || M == owner || M.stat == DEAD)
		return FALSE
	if(target_requires_client && !M.client)
		return FALSE
	var/designated = designated_available && M == designated_opponent?.resolve()
	if(combat_mode == FROST_CHALLENGER_DUEL)
		return designated
	if(!designated && (M == tm_observer?.resolve() || M.client?.holder))
		return FALSE
	return TRUE

/datum/frost_challenger_ai/proc/assign_opponent(mob/living/M)
	if(QDELETED(M) || M == owner || M.stat == DEAD || target_requires_client && !M.client || M.z != owner.z || get_dist(owner, M) > 14 || !(M in view(14, owner)))
		return FALSE
	reset_combat(FALSE)
	designated_opponent = WEAKREF(M)
	designated_available = TRUE
	set_target(M, "designated opponent")
	initial_target_until = world.time + profile.target_commit_time
	return foe == M

/datum/frost_challenger_ai/proc/change_combat_mode(new_mode)
	if(!(new_mode in list(FROST_CHALLENGER_DUEL, FROST_CHALLENGER_GROUP)))
		return FALSE
	reset_combat(FALSE)
	combat_mode = new_mode
	var/mob/living/M = designated_opponent?.resolve()
	if(designated_available && can_engage(M) && visible_hostile(M))
		set_target(M, "combat mode changed")
		initial_target_until = world.time + profile.target_commit_time
	return TRUE

/datum/frost_challenger_ai/proc/set_paused(value)
	if(value)
		var/mob/living/M = foe
		paused = TRUE
		reset_combat(FALSE)
		if(can_engage(M) && visible_hostile(M))
			set_target(M, "paused encounter")
		combat_mode(FALSE)
		owner.remove_status_effect(/datum/status_effect/buff/clash)
		owner.mode = NPC_AI_IDLE
		SSfrostchallenger.processing -= src
		SSfrostchallenger.currentrun -= src
	else
		paused = FALSE
		if(!foe && designated_available)
			var/mob/living/M = designated_opponent?.resolve()
			if(can_engage(M) && visible_hostile(M))
				set_target(M, "resumed designated opponent")
		target_commitment = world.time + profile.target_commit_time
		initial_target_until = target_commitment
		owner.handle_ai()

/datum/controller/subsystem/frostchallenger/proc/pause_all()
	var/count = 0
	for(var/datum/frost_challenger_ai/AI as anything in controllers.Copy())
		if(!QDELETED(AI) && !QDELETED(AI.owner) && AI.owner.stat != DEAD)
			AI.set_paused(TRUE)
			count++
	return count

/datum/controller/subsystem/frostchallenger/proc/despawn_all()
	var/count = 0
	for(var/datum/frost_challenger_ai/AI as anything in controllers.Copy())
		if(!QDELETED(AI) && !QDELETED(AI.owner))
			qdel(AI.owner)
			count++
	return count
