// Round modifiers are now weather-only. Antagonists come from the gamemode vote (gamemode_presets.dm).
/datum/controller/subsystem/gamemode
	var/list/active_modifiers = list()
	var/modifiers_rolled = FALSE

/datum/controller/subsystem/gamemode/proc/roll_round_modifiers()
	if(modifiers_rolled)
		return
	modifiers_rolled = TRUE

	var/budget = rand(0, 2)
	var/list/pool = list()
	for(var/T in subtypesof(/datum/round_modifier))
		var/datum/round_modifier/M = new T
		pool[M] = M.weight

	while(budget > 0 && length(pool))
		var/datum/round_modifier/M = pickweight(pool)
		pool -= M
		if(M.cost > budget)
			continue
		var/blocked = FALSE
		for(var/datum/round_modifier/other in active_modifiers)
			if((other.type in M.incompatible) || (M.type in other.incompatible))
				blocked = TRUE
				break
		if(blocked)
			continue
		budget -= M.cost
		active_modifiers += M

	var/datum/forecast/forecast = SSParticleWeather?.selected_forecast
	for(var/datum/round_modifier/M in active_modifiers)
		if(forecast && length(M.weather_weights))
			for(var/list/weather_list in list(forecast.day_weather, forecast.dawn_weather, forecast.dusk_weather, forecast.night_weather))
				for(var/weather_type in M.weather_weights)
					if(weather_type in weather_list)
						weather_list[weather_type] = round(weather_list[weather_type] * M.weather_weights[weather_type])

	for(var/datum/round_modifier/M in active_modifiers)
		if(!M.hidden)
			to_chat(world, span_notice("<b>[M.name]</b> - [M.desc]"))
