/datum/round_event_control/antagonist/migrant_wave/gnolls
	name = "Gnolls Migration"
	typepath = /datum/round_event/migrant_wave/gnolls
	wave_type = /datum/migrant_wave/gnolls
	max_occurrences = 0
	weight = 0
	earliest_start = 150 MINUTES
	tags = list(
		TAG_COMBAT,
		TAG_VILLIAN,
	)

/datum/round_event/migrant_wave/gnolls/start()
	// Slots never exceed the garrison-scaled budget from the gamemode preset.
	if(SSgamemode.open_soft_antag_slots("Gnoll", 2))
		SSrole_class_handler.assassins_in_round = TRUE
		for(var/mob/dead/new_player/player as anything in GLOB.new_player_list)
			if(!player.client)
				continue

			to_chat(player, span_danger("Graggar demands blood, gnolls flock to [SSmapping.map_adjustment.realm_name]."))
