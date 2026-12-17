/datum/frost_challenger_ai
	var/fatigue_peak = 0
	var/fatigue_emotes = 0
	var/stamina_resets = 0
	var/regen_checks = 0
	var/regen_events = 0
	var/last_regen = 0
	var/last_regen_interval = 0
	var/energy_spent = 0
	var/energy_recovered = 0
	var/defense_fatigue_relief = 0

/mob/living/carbon/human/species/human/northern/frost_challenger/update_stamina()
	var/before = stamina
	. = ..()
	if(challenger_ai)
		challenger_ai.regen_checks++
		if(stamina < before)
			challenger_ai.regen_events++
			if(challenger_ai.last_regen)
				challenger_ai.last_regen_interval = world.time - challenger_ai.last_regen
			challenger_ai.last_regen = world.time

/mob/living/carbon/human/species/human/northern/frost_challenger/stamina_reset()
	. = ..()
	if(challenger_ai)
		challenger_ai.stamina_resets++

/mob/living/carbon/human/species/human/northern/frost_challenger/energy_add(added)
	var/before = energy
	. = ..()
	if(challenger_ai)
		challenger_ai.energy_spent += max(0, before - energy)
		challenger_ai.energy_recovered += max(0, energy - before)
