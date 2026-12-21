///this is basically a datum that stores all antags in them it also lets us interact easily with antags through events
/datum/antag_retainer
	//Major antag types
	var/list/vampires = list()
	var/list/death_knights = list()
	var/list/werewolves = list()
	var/list/liches = list()
	var/list/bandits = list()
	var/list/dreamwalkers = list()

	//Minor antag types
	var/list/wretches = list()
	var/list/aspirants = list()
	var/list/assassins = list()
	var/list/cultists = list()

	var/head_rebel_decree = FALSE

	///zizo cult !
	var/cult_ascended = FALSE

	///vampire stuff
	var/mob/living/carbon/human/vampire_lord
	var/king_submitted = FALSE
	var/ascended = FALSE

	///delf stuff
	var/delf_contribute = 0
	var/delf_goal = 1

	///bandit stuff
	/// Mammons' worth offered to Matthios's idol by the whole band this round
	var/bandit_contribute = 0
	/// TRUE once the hoard's round-end payout is queued. Queued once, so it pays once.
	var/bandit_hoard_payout_queued = FALSE

/proc/vampire_werewolf()
	var/vampyr = 0
	var/wwoelf = 0
	for(var/mob/living/carbon/human/player in GLOB.human_list)
		if(player.mind)
			if(player.stat != DEAD)
				if(isbrain(player)) //also technically dead
					continue
				if(is_in_roguetown(player))
					var/datum/antagonist/D = player.mind.has_antag_datum(/datum/antagonist/werewolf)
					if(D && D.increase_votepwr)
						wwoelf++
						continue
					D = player.mind.has_antag_datum(/datum/antagonist/vampire)
					if(D && D.increase_votepwr)
						vampyr++
						continue
	if(vampyr)
		if(!wwoelf)
			return "vampire"
	if(wwoelf)
		if(!vampyr)
			return "werewolf"

GLOBAL_LIST_EMPTY(found_lords)

/proc/reset_found_lords()
	GLOB.found_lords.Cut()

/proc/cleanup_found_lords()
	// Only clean up if we have a functional living lord (meaning the crisis is over)
	var/has_functional_lord = FALSE
	for(var/mob/living/carbon/human/H in GLOB.human_list)
		if(H.mind && (H.mind.assigned_role == "Grand Duke" || H.mind.assigned_role == "Grand Duchess"))
			if(H.stat != DEAD && !isbrain(H) && H.get_bodypart(BODY_ZONE_HEAD))
				has_functional_lord = TRUE
				break
	
	if(has_functional_lord)
		var/list/valid_ckeys = list()
		for(var/mob/living/carbon/human/H in GLOB.human_list)
			if(H.ckey)
				valid_ckeys += H.ckey
		
		for(var/ckey in GLOB.found_lords)
			if(ckey && !(ckey in valid_ckeys))
				GLOB.found_lords -= ckey

/proc/check_for_lord(forced = FALSE)
	// Forced checks (round end) always run. Otherwise wait out the cooldown, once one has started. This HOPEFULLY also fixes the duke death bad omen not triggering
	if(!forced && COOLDOWN_STARTED(SSticker, next_lord_check) && !COOLDOWN_FINISHED(SSticker, next_lord_check))
		return
	COOLDOWN_START(SSticker, next_lord_check, 1 MINUTES)
	
	var/living_lord_found = FALSE
	
	// Check for living lords and track all lords
	for(var/mob/living/carbon/human/H in GLOB.human_list)
		if(H.mind && (H.mind.assigned_role == "Grand Duke" || H.mind.assigned_role == "Grand Duchess"))
			if(H.ckey)
				GLOB.found_lords[H.ckey] = TRUE
			
			// Check if the lord is actually functional
			if(H.stat != DEAD && !isbrain(H) && H.get_bodypart(BODY_ZONE_HEAD))
				living_lord_found = TRUE
				if(hasomen(OMEN_NOLORD))
					removeomen(OMEN_NOLORD)
				break
	
	// Check for dead/missing lords if no living ones found and omen doesn't exist
	if(!living_lord_found && GLOB.found_lords.len > 0 && !hasomen(OMEN_NOLORD))
		for(var/ckey in GLOB.found_lords)
			var/mob/living/carbon/human/dead_lord = locate(ckey) in GLOB.human_list
			if(!dead_lord || dead_lord.stat == DEAD || dead_lord.stat == 3 || !dead_lord.get_bodypart(BODY_ZONE_HEAD))
				// Found a dead/missing lord, handle missing lord logic
				// The omen waits 10 minutes after the lord is first found missing.
				if(!COOLDOWN_STARTED(SSticker, missing_lord_time))
					COOLDOWN_START(SSticker, missing_lord_time, 10 MINUTES)

				// A forced check only reports. It shouldn't raise the omen at round end.
				if(!forced && COOLDOWN_FINISHED(SSticker, missing_lord_time))
					COOLDOWN_START(SSticker, missing_lord_time, 10 MINUTES)
					addomen(OMEN_NOLORD)
					// Announce the omen to players
					var/datum/round_event_control/R = new()
					R.badomen(OMEN_NOLORD)
				break
	
	cleanup_found_lords()
	return living_lord_found

/proc/age_check(client/C)
	if(get_remaining_days(C) == 0)
		return 1	//Available in 0 days = available right now = player is old enough to play.
	return 0

/proc/get_remaining_days(client/C)
	if(!C)
		return 0
	if(!CONFIG_GET(flag/use_age_restriction_for_jobs))
		return 0
	if(!isnum(C.player_age))
		return 0 //This is only a number if the db connection is established, otherwise it is text: "Requires database", meaning these restrictions cannot be enforced
	if(!isnum(0))
		return 0

	return max(0, 0 - C.player_age)
