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
	for(var/modifier_type in subtypesof(/datum/round_modifier))
		var/datum/round_modifier/modifier = new modifier_type
		pool[modifier] = modifier.weight

	while(budget > 0 && length(pool))
		var/datum/round_modifier/modifier = pickweight(pool)
		pool -= modifier
		if(modifier.cost > budget)
			continue
		var/blocked = FALSE
		for(var/datum/round_modifier/other in active_modifiers)
			if((other.type in modifier.incompatible) || (modifier.type in other.incompatible))
				blocked = TRUE
				break
		if(blocked)
			continue
		budget -= modifier.cost
		active_modifiers += modifier

	var/datum/forecast/forecast = SSParticleWeather?.selected_forecast
	for(var/datum/round_modifier/modifier in active_modifiers)
		if(forecast && length(modifier.weather_weights))
			for(var/list/weather_list in list(forecast.day_weather, forecast.dawn_weather, forecast.dusk_weather, forecast.night_weather))
				for(var/weather_type in modifier.weather_weights)
					if(weather_type in weather_list)
						weather_list[weather_type] = round(weather_list[weather_type] * modifier.weather_weights[weather_type])

	for(var/datum/round_modifier/modifier in active_modifiers)
		if(!modifier.hidden)
			to_chat(world, span_notice("<b>[modifier.name]</b> - [modifier.desc]"))
