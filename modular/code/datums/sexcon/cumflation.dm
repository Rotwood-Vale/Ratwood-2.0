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
	var/last_cumflation_leak = 0
	var/last_cumflation_intense_message = 0

/datum/status_effect/debuff/cumflated/tick()
	var/mob/living/carbon/human/human_owner = owner
	var/turf/leak_turf = get_turf(human_owner)
	// Overfilled characters cannot remain standing, even if another system stood them up.
	if(stage >= 6 && (human_owner.mobility_flags & MOBILITY_STAND))
		force_overfilled_rest()
	if(stage >= 5 && world.time >= last_cumflation_intense_message + 10 SECONDS)
		announce_intense_message()
		last_cumflation_intense_message = world.time
	// Throat-only intake contributes to fullness but is not an outward leak source.
	if(!human_owner?.cumflation_volume || !human_owner.cumflation_can_leak || !leak_turf || !isturf(leak_turf))
		return
	if(world.time >= last_cumflation_leak + 12 SECONDS)
		add_cum_floor(leak_turf)
		human_owner.remove_cumflation(1)
		last_cumflation_leak = world.time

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
	// Suppress the generic resting message; the fall flavor text above is the only message needed.
	owner.set_resting(TRUE, TRUE)

/datum/status_effect/debuff/cumflated/proc/announce_intense_message()
	var/message
	switch(rand(1, 4))
		if(1)
			message = "I feel like I'm going to burst!"
		if(2)
			message = "My body hurts!"
		if(3)
			message = "I'm so full!"
		if(4)
			message = "I can barely move!"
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

/datum/status_effect/debuff/cumflated/proc/announce_excessive_spurt(mob/living/carbon/human/source, announce_body_message = TRUE)
	var/list/phonetics = list("Spurt...", "Splurt...", "Squelch...", "Splosh...", "Glop...", "Squirk...")
	var/mob/living/carbon/human/human_owner = owner
	if(!human_owner || !source || stage < 4)
		return
	if(announce_body_message)
		human_owner.visible_message(
				span_love("[owner.p_their()] stuffed belly shifts as a fresh spurt settles inside [owner.p_them()]."),
			span_love("My stuffed belly shifts as a fresh spurt settles inside me.")
		)
	to_chat(human_owner, span_love("<i>[pick(phonetics)]</i>"))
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
	var/turf/current_turf
	if(paramslist["shift"] && paramslist["left"])
		return ..()
	var/mob/living/carbon/human/human_owner = mob_viewer
	if(!istype(human_owner))
		return
	current_turf = get_turf(human_owner)
	if(!istype(current_turf, /turf/open/water))
		to_chat(human_owner, span_warning("I need to be standing in water to wash myself."))
		return
	current_turf.attack_right(human_owner)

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

/mob/living/carbon/human/proc/add_cumflation(amount, mob/living/carbon/human/source = null, announce_load_message = TRUE, announce_spurt_body = TRUE, can_leak = TRUE)
	var/datum/status_effect/debuff/cumflated/effect
	if(amount <= 0 || !cumflation_enabled() || (source && !source.cumflation_enabled()))
		return
	cumflation_volume = min(cumflation_volume + amount, CUMFLATION_MAX_VOLUME)
	if(can_leak)
		cumflation_can_leak = TRUE
	update_cumflation_status()
	effect = has_status_effect(/datum/status_effect/debuff/cumflated)
	if(announce_load_message)
		effect?.announce_load(amount)

/mob/living/carbon/human/proc/update_cumflation_status()
	if(!cumflation_enabled())
		cumflation_volume = 0
		cumflation_can_leak = FALSE
		remove_status_effect(/datum/status_effect/debuff/cumflated)
		return
	if(!cumflation_volume)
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
	if(!cumflation_volume)
		cumflation_can_leak = FALSE
	update_cumflation_status()
	if(!cumflation_volume && previous_stage >= 5)
		to_chat(src, span_love("The pressure in my belly has finally subsided."))

/mob/living/carbon/human/proc/wash_cumflation_stage()
	var/stage
	var/wash_amount
	if(!cumflation_volume)
		return FALSE
	// Normal water washing removes one stage band at a time.
	stage = get_cumflation_stage()
	wash_amount = stage == 1 ? cumflation_volume : cumflation_volume - ((stage - 1) * CUMFLATION_STAGE_VOLUME)
	remove_cumflation(wash_amount)
	return TRUE

/mob/living/carbon/human/proc/cumflation_movement_message()
	var/stage
	var/list/observer_messages
	var/list/self_messages
	var/message_limit
	var/message_index
	var/message
	var/self_message
	var/list/stuffed_liquid_sounds = list("Slish", "Slosh")
	var/turf/leak_turf
	if(cumflation_volume && cumflation_can_leak && prob(15))
		leak_turf = get_turf(src)
		if(leak_turf)
			add_cum_floor(leak_turf)
		remove_cumflation(1)
	stage = get_cumflation_stage()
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
