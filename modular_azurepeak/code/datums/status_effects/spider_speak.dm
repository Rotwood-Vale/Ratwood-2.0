/atom/movable/screen/alert/status_effect/buff/spider_speak
	name = "Spider language"
	desc = "I'm able to click my tongue how spiders speak."
	icon_state = "buff"

/datum/status_effect/buff/spider_speak
	id = "spider_speak"
	alert_type = /atom/movable/screen/alert/status_effect/buff/spider_speak
	duration = 2700 SECONDS
	examine_text = "SUBJECTPRONOUN occasionally clicks their tongue quietly"
	var/spider_faction = FALSE

/datum/status_effect/buff/spider_speak/on_apply()
	if(!("spiders" in owner.faction))
		owner.faction += "spiders"
		spider_faction = TRUE
	return TRUE

/datum/status_effect/buff/spider_speak/on_remove()
	if(spider_faction)
		owner.faction -= "spiders"
	return TRUE
