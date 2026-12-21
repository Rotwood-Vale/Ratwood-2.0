/datum/round_modifier
	var/name
	var/desc
	var/cost = 1
	var/weight = 10
	/// Never announced to players
	var/hidden = FALSE
	var/list/incompatible
	var/list/trigger_events
	var/list/weather_weights

/*
/datum/round_modifier/lightsout
	name = "Lights Out"
	desc = "Hope you have flint!"
	weight = 2
	trigger_events = list(/datum/round_event_control/lightsout/forced)
*/
