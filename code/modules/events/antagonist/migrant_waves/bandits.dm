/datum/round_event_control/antagonist/migrant_wave/bandits
	name = "Bandit Migration"
	typepath = /datum/round_event/migrant_wave/bandits
	wave_type = /datum/migrant_wave/bandit
	max_occurrences = 2

	weight = 18

	earliest_start = 0 SECONDS

	tags = list(
		TAG_COMBAT,
		TAG_VILLIAN,
	)

/datum/round_event/migrant_wave/bandits/start()
	// Slots never exceed the garrison-scaled budget from the gamemode preset.
	var/opened = SSgamemode.open_soft_antag_slots("Bandit", 5)
	if(opened)
		SSmapping.retainer.bandit_goal += opened * rand(200, 400)
		SSrole_class_handler.bandits_in_round = TRUE
		for(var/mob/dead/new_player/player as anything in GLOB.new_player_list)
			if(!player.client)
				continue

			to_chat(player, span_danger("Matthios, is this true? Bandits flock to [SSmapping.map_adjustment.realm_name]. [opened] bandit slot\s [opened == 1 ? "has" : "have"] been opened."))
