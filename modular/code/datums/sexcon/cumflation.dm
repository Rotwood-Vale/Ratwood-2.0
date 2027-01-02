/// Cumflation can hold more fluid after reaching Overfilled, but does not gain another stage.
#define CUMFLATION_MAX_VOLUME 160
/// Stages 1-5 use 20-dram bands; Overfilled begins at 120 drams.
#define CUMFLATION_STAGE_VOLUME 20
#define CUMFLATION_OVERFILLED_VOLUME 120
#define MOVESPEED_ID_CUMFLATION "cumflation"

/datum/status_effect/debuff/cumflated
	id = "cumflated"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/cumflated
	tick_interval = 10 SECONDS
	var/stage = 0
	var/cumflation_can_leak = FALSE
	var/last_cumflation_intense_message = 0

/datum/status_effect/debuff/cumflated/tick()
	var/mob/living/carbon/human/human_owner = owner
	// Overfilled characters cannot remain standing, even if another system stood them up.
	if(stage >= 6 && (human_owner.mobility_flags & MOBILITY_STAND))
		force_overfilled_rest()
	if(stage >= 5 && world.time >= last_cumflation_intense_message + 10 SECONDS)
		announce_intense_message()
		last_cumflation_intense_message = world.time

/datum/status_effect/creampie_leak/cumflation
	id = "cumflation_leak"
	tick_interval = 12 SECONDS
	duration = -1
	var/digestive = FALSE
	suppress_leak_message = TRUE

/datum/status_effect/creampie_leak/cumflation/tick()
	var/mob/living/carbon/human/human_owner = owner
	var/datum/status_effect/debuff/cumflated/cumflation = human_owner?.has_status_effect(/datum/status_effect/debuff/cumflated)
	var/turf/leak_turf = get_turf(human_owner)
	var/cumflation_exposed = human_owner?.sexcon?.bottom_exposed || get_location_accessible(human_owner, BODY_ZONE_PRECISE_GROIN, skipundies = TRUE)
	if(!human_owner?.cumflation_enabled() || !cumflation || !human_owner?.cumflation_volume)
		human_owner?.remove_status_effect(src)
		return
	if(digestive)
		human_owner.remove_cumflation(1)
		tick_interval = world.time + 12 SECONDS
		return
	if(!cumflation_exposed)
		tick_interval = world.time + (cumflation.stage >= 4 ? 10 SECONDS : 12 SECONDS)
		return
	if(leak_turf)
		add_cum_floor(leak_turf)
		playsound_erp(human_owner, pick('sound/misc/bleed (1).ogg', 'sound/misc/bleed (2).ogg', 'sound/misc/bleed (3).ogg'), 20, TRUE, -2)
	human_owner.remove_cumflation(cumflation.stage >= 4 ? 3 : 1)
	tick_interval = world.time + (cumflation.stage >= 4 ? 10 SECONDS : 12 SECONDS)
/mob/living/carbon/human/proc/get_cumflation_stage()
	// Keep the sixth stage at the requested 120-dram threshold; 121-160 remains Overfilled.
	if(cumflation_volume >= CUMFLATION_OVERFILLED_VOLUME)
		return 6
	return min(ceil(cumflation_volume / CUMFLATION_STAGE_VOLUME), 5)

/datum/status_effect/debuff/cumflated/proc/update_stage(new_stage)
	var/list/stage_names = list("Moistened", "Creampied", "Loaded", "Stuffed", "Bulging", "Overfilled")
	var/old_stage = stage
	var/next_stage = clamp(new_stage, 1, 6)
	// Replace the alert on stage changes so the HUD gets the same card lifecycle as a new effect.
	if(linked_alert && old_stage && old_stage != next_stage)
		owner.clear_alert(id)
		linked_alert = owner.throw_alert(id, alert_type)
		linked_alert?.attached_effect = src
	stage = next_stage
	effectedstats = list("Speed" = stage > 2 ? -(stage - 2) : 0)
	owner.remove_movespeed_modifier(MOVESPEED_ID_CUMFLATION)
	if(stage > 2)
		owner.add_movespeed_modifier(MOVESPEED_ID_CUMFLATION, update = TRUE, multiplicative_slowdown = stage - 2)
	if(linked_alert)
		linked_alert.name = stage_names[stage]
		var/list/stage_descriptions = list(
			"I am slick with cum... I should wash myself...",
			"I am smeared and dripping with cum... I should wash myself...",
			"I am loaded with cum... I should wash myself...",
			"I am stuffed with cum... I should wash myself...",
			"I am overflowing with cum! I should wash myself...",
			"I AM SO FULL!!! I should wash myself..."
		)
		linked_alert.desc = stage_descriptions[stage]
		owner.hud_used?.reorganize_alerts()
	if(stage >= 6 && (owner.mobility_flags & MOBILITY_STAND))
		force_overfilled_rest()

/datum/status_effect/debuff/cumflated/proc/force_overfilled_rest()
	var/mob/living/carbon/human/human_owner = owner
	// Buckling physically holds the character upright; ordinary restraints still allow a fall.
	if(human_owner.buckled)
		return
	human_owner.cumflation_smallred_message(
		"[owner] falls to the floor under the weight of [owner.p_their()] distended middle!",
		"I fall to the floor under the weight of my distended middle!"
	)
	playsound(owner.loc, 'sound/foley/zfall.ogg', 100, FALSE)
	owner.Knockdown(20)

/datum/status_effect/debuff/cumflated/proc/announce_intense_message()
	var/message
	switch(rand(1, 5))
		if(1)
			message = "I feel like I'm going to burst!"
		if(2)
			message = "My body hurts!"
		if(3)
			message = "I'm so full!"
		if(4)
			message = "I can barely move!"
		if(5)
			message = "I'm overflowing!"
	to_chat(owner, span_smallred(message))

/datum/status_effect/debuff/cumflated/proc/announce_load(amount)
	var/observer_message
	var/self_message
	var/mob/living/carbon/human/human_owner = owner
	if(!human_owner || amount <= 0)
		return
	switch(stage)
		if(1)
			return
		if(2)
			return
		if(3)
			self_message = "My body fills with warm liquid."
		if(4)
			observer_message = "[owner]'s lower abdomen bloats visibly."
			self_message = "My body swells with warm liquid."
		if(5)
			observer_message = "[owner]'s lower abdomen protrudes with a rounded swell."
			self_message = "Warm sloshing liquids bloat my body from within!"
		if(6)
			observer_message = "[owner]'s lower abdomen is stretched to a trembling fullness as [owner.p_their()] body struggles to contain it!"
			self_message = "My body is overflowing with thick liquid - I can barely move!"
	if(observer_message)
		human_owner.cumflation_message(observer_message, self_message)
	else
		to_chat(human_owner, span_love(self_message))
	return

/datum/status_effect/debuff/cumflated/on_apply()
	. = ..()
	if(.)
		update_stage(1)

/datum/status_effect/debuff/cumflated/on_remove()
	owner.remove_movespeed_modifier(MOVESPEED_ID_CUMFLATION)
	. = ..()

/atom/movable/screen/alert/status_effect/debuff/cumflated
	name = "Moistened"
	desc = "I feel a faint fullness in my belly..."
	icon_state = "nymphomaniac"
	alert_group = ALERT_BUFF

/atom/movable/screen/alert/status_effect/debuff/cumflated/handle_click(location, control, params)
	var/list/paramslist = params2list(params)
	if(paramslist["shift"] && paramslist["left"])
		return ..()
	var/mob/living/carbon/human/human_owner = mob_viewer
	if(!istype(human_owner))
		return
	human_owner.cumflation_message(
		"[human_owner] begins squeezing the fullness from [human_owner.p_their()] body.",
		"I begin squeezing the fullness from my body."
	)
	if(!do_after(human_owner, 30, target = human_owner, needhand = TRUE))
		return
	if(human_owner.squeeze_cumflation_stage())
		var/turf/squeeze_turf = get_turf(human_owner)
		for(var/drip_number in 1 to rand(4, 5))
			if(squeeze_turf)
				add_cum_floor(squeeze_turf)
		playsound_erp(human_owner, 'sound/misc/mat/saliva (2).ogg', 50, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
		human_owner.cumflation_message(
			"[human_owner] squeezes some of the fullness from [human_owner.p_their()] body.",
			"I squeeze some of the fullness from my body."
		)

/mob/living/carbon/human
	var/cumflation_volume = 0
	var/cumflation_can_leak = FALSE
	var/last_cumflation_movement_message = 0
	var/last_cumflation_movement_stage = 0
	var/cumflation_movement_message_index = 0
	var/last_cumflation_liquid_sound = 0

/mob/living/carbon/human/proc/cumflation_enabled()
	// NPCs have no preference panel; only player-controlled receivers are gated.
	if(!client)
		return TRUE
	return client.prefs?.excessive_cum_cumflation

/mob/living/carbon/human/proc/cumflation_message(observer_message, self_message = null)
	for(var/mob/viewer in viewers(src))
		if(viewer != src && !viewer.client?.prefs?.excessive_cum_cumflation)
			continue
		var/message = viewer == src ? (self_message || observer_message) : observer_message
		if(message)
			to_chat(viewer, span_love(message))

/mob/living/carbon/human/proc/cumflation_smallred_message(observer_message, self_message = null)
	for(var/mob/viewer in viewers(src))
		if(viewer != src && !viewer.client?.prefs?.excessive_cum_cumflation)
			continue
		var/message = viewer == src ? (self_message || observer_message) : observer_message
		if(message)
			to_chat(viewer, span_smallred(message))

/mob/living/carbon/human/proc/add_cumflation(amount, mob/living/carbon/human/source = null, announce_load_message = TRUE, can_leak = TRUE, leak_orifice = SEX_PART_NULL, digestive = FALSE)
	var/datum/status_effect/debuff/cumflated/effect
	if(amount <= 0 || !cumflation_enabled() || (source && !source.cumflation_enabled()))
		return
	cumflation_volume = min(cumflation_volume + amount, CUMFLATION_MAX_VOLUME)
	if(can_leak)
		cumflation_can_leak = TRUE
	update_cumflation_status()
	effect = has_status_effect(/datum/status_effect/debuff/cumflated)
	if(can_leak || digestive)
		var/datum/status_effect/creampie_leak/cumflation/leak = apply_status_effect(/datum/status_effect/creampie_leak/cumflation, leak_orifice)
		leak.digestive = digestive
	if(announce_load_message)
		effect?.announce_load(amount)

/mob/living/carbon/human/proc/update_cumflation_status()
	if(!cumflation_enabled())
		cumflation_volume = 0
		cumflation_can_leak = FALSE
		remove_status_effect(/datum/status_effect/creampie_leak/cumflation)
		remove_status_effect(/datum/status_effect/debuff/cumflated)
		return
	if(!cumflation_volume)
		cumflation_can_leak = FALSE
		remove_status_effect(/datum/status_effect/creampie_leak/cumflation)
		remove_status_effect(/datum/status_effect/debuff/cumflated)
		return
	var/stage = get_cumflation_stage()
	var/datum/status_effect/debuff/cumflated/effect = has_status_effect(/datum/status_effect/debuff/cumflated)
	if(!effect)
		effect = apply_status_effect(/datum/status_effect/debuff/cumflated)
	effect?.update_stage(stage)

/mob/living/carbon/human/proc/remove_cumflation(amount)
	var/previous_stage
	if(amount <= 0)
		return
	previous_stage = get_cumflation_stage()
	cumflation_volume = max(cumflation_volume - amount, 0)
	update_cumflation_status()
	if(!cumflation_volume && previous_stage >= 5)
		to_chat(src, span_love("The pressure in my belly has finally subsided."))

/mob/living/carbon/human/proc/squeeze_cumflation_stage()
	var/stage
	var/wash_amount
	if(!cumflation_volume)
		return FALSE
	// Manual squeezing removes one stage band at a time.
	stage = get_cumflation_stage()
	wash_amount = stage == 1 ? cumflation_volume : cumflation_volume - ((stage - 1) * CUMFLATION_STAGE_VOLUME)
	remove_cumflation(wash_amount)
	return TRUE

/mob/living/carbon/human/proc/cumflation_movement_message()
	var/stage = get_cumflation_stage()
	var/list/observer_messages
	var/list/self_messages
	var/message_limit
	var/message_index
	var/message
	var/self_message
	var/list/stuffed_liquid_sounds = list("Slish", "Slosh")
	// Lying characters have a 30% chance to leak extra fluid when moving.
	// Otherwise, Stuffed and Bulging use 10%, while Overfilled uses 20%.
	var/extra_leak_chance = lying ? 30 : (stage == 6 ? 20 : 10)
	var/extra_leak_amount = stage == 6 ? 4 : 3
	if(stage >= 4 && cumflation_can_leak && prob(extra_leak_chance))
		var/turf/leak_turf = get_turf(src)
		if(leak_turf)
			add_cum_floor(leak_turf)
			playsound_erp(src, pick('sound/misc/bleed (1).ogg', 'sound/misc/bleed (2).ogg', 'sound/misc/bleed (3).ogg'), 20, TRUE, -2)
			remove_cumflation(extra_leak_amount)
	if(stage >= 4 && world.time >= last_cumflation_liquid_sound + 10 SECONDS && prob(30))
		cumflation_message("<i>*[pick(stuffed_liquid_sounds)]*</i>")
		last_cumflation_liquid_sound = world.time
	if(stage < 2 || stat || lying || world.time < last_cumflation_movement_message + 15 SECONDS || !prob(10))
		return
	// Overfilled characters cannot stand, so they have no gait or walking messages.
	if(stage == 6)
		return
	last_cumflation_movement_message = world.time
	switch(stage)
		if(2)
			return
		if(3)
			observer_messages = list("[src] shifts uncomfortably while walking.")
			self_messages = list("I shift uncomfortably as I walk.")
		if(4)
			observer_messages = list("[src]'s gait becomes noticeably staggered and deliberate.")
			self_messages = list("My gait is noticeably staggered and deliberate.")
		if(5)
			observer_messages = list(
				"[src] shifts uncomfortably while walking.",
				"[src]'s gait becomes noticeably staggered and deliberate.",
				"[src] stops briefly to steady [src.p_them()]self."
			)
			self_messages = list(
				"I shift uncomfortably as I walk.",
				"My gait is noticeably staggered and deliberate.",
				"I stop briefly to steady my bloated body."
			)
	message_limit = length(observer_messages)
	// Cycle through each stage's movement messages instead of randomly skipping entries.
	if(stage != last_cumflation_movement_stage)
		cumflation_movement_message_index = 0
	last_cumflation_movement_stage = stage
	cumflation_movement_message_index = (cumflation_movement_message_index % message_limit) + 1
	message_index = cumflation_movement_message_index
	message = observer_messages[message_index]
	self_message = self_messages[message_index]
	// Bulging's steadying message briefly interrupts movement for two seconds.
	if(stage == 5 && message_index == length(observer_messages))
		Stun(20)
	cumflation_smallred_message(message, self_message)
