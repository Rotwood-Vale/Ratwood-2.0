#define COLOR_LUMINOUS_ABYSSAL_INK	"#006600"

#define INK_MAX_HEAL_STACKS			6
#define INK_STACK_LIFETIME			5 SECONDS
// 2.25 at one stack - 6 at max stacks
// 2.25/3/3.75/4.5/5.25/6
#define INK_HEAL_BASE				1.5
#define INK_HEAL_PER_STACK			0.75
#define INK_SPIKE_MINDLESS_DAMAGE 60
#define INK_SPIKE_CONSCIOUS_DAMAGE 30
#define INK_SPIKE_AFFINITY_DAMAGE 6

/obj/effect/ink_trail
	name = "paint trail"
	desc = "A strange, shimmering paint staining the ground."
	icon = 'icons/mob/actions/abyssormiracles.dmi'
	icon_state = "paint_color"
	alpha = 255
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	layer = ABOVE_MOB_LAYER

	var/datum/weakref/caster_ref
	var/duration = 14 SECONDS
	var/expiration_timer_id

	/// What buff is given if those attuned to trails walk over this one.
	var/buff_payload = /datum/status_effect/buff/ink_surge
	/// What debuff is given if those NOT attuned to trails walk over this one.
	var/debuff_payload = /datum/status_effect/debuff/ink_clog
	/// Whether trails are consumed when a positive effect is applied.
	var/consume_buff = FALSE
	/// Whether trails are consumed when someone unattuned walks over them.
	var/deny_buff = FALSE
	/// Whether the trail effects also apply to any living mob being pulled by the user stepping on it.
	var/apply_to_pulled = FALSE

/obj/effect/ink_trail/ex_act()
	return

/obj/effect/ink_trail/Initialize(mapload, mob/living/caster)
	. = ..()
	if(caster)
		caster_ref = WEAKREF(caster)

	src.pixel_x = rand(-4, 4)
	src.pixel_y = rand(-4, 4)
	src.transform = turn(src.transform, pick(0, 90, 180, 270))
	src.alpha = 255

	// We use a filter to make it cheaper for del() to clean these up!
	start_filter_fade()

/obj/effect/ink_trail/proc/start_filter_fade(new_duration = duration)
	if(src.filters && src.filters.len)
		src.remove_filter("ink_trail_fade")

	var/list/filter_params = list(
		"type" = "color",
		"color" = list(
			1, 0, 0, 0,
			0, 1, 0, 0,
			0, 0, 1, 0,
			0, 0, 0, 1
		)
	)

	src.add_filter("ink_trail_fade", 1, filter_params)
	if(!src.filters || !src.filters.len)
		return
	var/raw_filter = src.filters[src.filters.len]

	animate(raw_filter, color = list(1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,1), time = new_duration - 3 SECONDS, flags = ANIMATION_RELATIVE)
	animate(color = list(1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,0.1), time = 3 SECONDS, easing = LINEAR_EASING)
	expiration_timer_id = addtimer(CALLBACK(src, PROC_REF(timed_out)), new_duration, TIMER_STOPPABLE)

/obj/effect/ink_trail/proc/timed_out()
	expiration_timer_id = null
	qdel(src)

/obj/effect/ink_trail/proc/refresh_lifetime(new_duration = duration)
	if(expiration_timer_id)
		deltimer(expiration_timer_id)
	start_filter_fade(new_duration)

/obj/effect/ink_trail/proc/consume()
	if(expiration_timer_id)
		deltimer(expiration_timer_id)
	expiration_timer_id = null
	qdel(src)

/obj/effect/ink_trail/Crossed(atom/movable/crosser)
	. = ..()
	if(crosser.throwing || !isliving(crosser))
		return
	var/mob/living/living_crosser = crosser
	// If configured, attempt to hit the pulled mob first
	if(apply_to_pulled && isliving(living_crosser.pulling))
		var/mob/living/pulled_mob = living_crosser.pulling
		if(pulled_mob.stat != DEAD)
			trigger_ink_effect(pulled_mob)
			return
	// Otherwise, apply to the person stepping on it
	trigger_ink_effect(living_crosser)

/obj/effect/ink_trail/proc/psydonite_blocks(mob/living/target, payload)
	if(payload != /datum/status_effect/buff/umbral_recovery || !HAS_TRAIT(target, TRAIT_PSYDONITE))
		return FALSE
	target.visible_message(span_info("[target] stirs for a moment, the ink dissipates."), span_notice("A dull warmth swells in your heart, only to fade as quickly as it arrived."))
	playsound(target, 'sound/magic/PSY.ogg', 100, FALSE, -1)
	var/mob/living/caster = caster_ref?.resolve()
	caster?.playsound_local(caster, 'sound/magic/PSY.ogg', 100, FALSE, -1)
	return TRUE

/obj/effect/ink_trail/proc/trigger_ink_effect(mob/living/target)
	if(!target || target.stat == DEAD)
		return

	// For efficiency sake, let's only check this if it's actually needed.
	var/mob/living/caster = null
	if(!HAS_TRAIT(target, TRAIT_INK_AFFINITY))
		caster = caster_ref?.resolve()

	if(HAS_TRAIT(target, TRAIT_INK_AFFINITY) || (caster && target == caster))
		if(buff_payload && !psydonite_blocks(target, buff_payload))
			target.apply_status_effect(buff_payload)
			if(consume_buff)
				consume()
	else
		if(debuff_payload && !psydonite_blocks(target, debuff_payload))
			target.apply_status_effect(debuff_payload)
		if(deny_buff)
			consume()

/obj/effect/ink_trail/proc/apply_custom_effect(
	new_buff = buff_payload,
	new_debuff = debuff_payload,
	new_icon_state = icon_state,
	new_color = color,
	consume = consume_buff,
	deny = deny_buff,
	new_duration = duration,
	to_pulled = apply_to_pulled
)
	buff_payload = new_buff
	debuff_payload = new_debuff
	if(new_icon_state)
		icon_state = new_icon_state
	if(new_color)
		color = new_color
	consume_buff = consume
	deny_buff = deny
	apply_to_pulled = to_pulled
	refresh_lifetime(new_duration)

// ==========================================
// STATUS EFFECT DEFINITIONS
// ==========================================

/datum/status_effect/buff/ink_presence
	id = "ink_presence"
	duration = 7 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/buff/ink_presence

/atom/movable/screen/alert/status_effect/buff/ink_presence
	name = "Ink Presence"
	desc = "I'm leaking ink!"
	icon_state = "buff"

/datum/status_effect/buff/ink_presence/on_apply()
	. = ..()
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(generate_ink_trail))

/datum/status_effect/buff/ink_presence/on_remove()
	UnregisterSignal(owner, COMSIG_MOVABLE_MOVED)
	return ..()

/datum/status_effect/buff/ink_presence/proc/generate_ink_trail(turf/old_turf, dir)
	SIGNAL_HANDLER
	if(!owner || owner.stat != CONSCIOUS)
		return

	var/turf/current_turf = get_turf(owner)
	if(!current_turf || !isopenturf(current_turf))
		return

	var/obj/effect/ink_trail/existing_trail = locate(/obj/effect/ink_trail) in current_turf

	if(existing_trail)
		existing_trail.refresh_lifetime()
	else
		new /obj/effect/ink_trail(current_turf, owner)
		owner.apply_status_effect(/datum/status_effect/buff/ink_surge)

/datum/status_effect/buff/ink_surge
	id = "ink_surge"
	duration = 1.5 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/buff/ink_surge

/datum/status_effect/buff/ink_surge/on_apply()
	owner.add_movespeed_modifier("INK_SURGE", multiplicative_slowdown = -0.3)
	// Makes it ever so slightly easier to sprint around the map with this.
	owner.adjust_nutrition(1)
	owner.energy_add(1)
	return ..()

/datum/status_effect/buff/ink_surge/on_remove()
	owner.remove_movespeed_modifier("INK_SURGE")
	return ..()

/datum/status_effect/buff/ink_surge/refresh()
	owner.adjust_nutrition(1)
	owner.energy_add(1)
	return ..()

/datum/status_effect/debuff/ink_clog
	id = "ink_clog"
	duration = 2.5 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/debuff/ink_clog

/datum/status_effect/debuff/ink_clog/on_apply()
	owner.add_movespeed_modifier("INK_CLOG", multiplicative_slowdown = 0.6)
	owner.blur_eyes(2)
	if(iscarbon(owner))
		var/mob/living/carbon/carbon_owner = owner
		// Slight loss of stamina to make chasing down a corridor harder
		carbon_owner.stamina_add(2)
	return ..()

/datum/status_effect/debuff/ink_clog/on_remove()
	owner.remove_movespeed_modifier("INK_CLOG")
	return ..()

/atom/movable/screen/alert/status_effect/buff/ink_surge
	name = "Abyssal Sprint"
	desc = "The depths speed my step!"
	icon_state = "buff"

/atom/movable/screen/alert/status_effect/debuff/ink_clog
	name = "Paint Fatigue"
	desc = "Abyssal paints cling to my legs."
	icon_state = "debuff"

/datum/status_effect/debuff/ink_leak
	id = "ink_leak"
	duration = 8 SECONDS
	var/datum/weakref/caster_ref
	alert_type = /atom/movable/screen/alert/status_effect/debuff/ink_leak

/atom/movable/screen/alert/status_effect/debuff/ink_leak
	name = "Ink Leaking"
	desc = "My skin is bleeding paint."
	icon_state = "debuff"

/datum/status_effect/debuff/ink_leak/on_creation(mob/living/new_owner, mob/living/caster)
	// We always want the caster on the offchance someone is given miracles like this one, but doesn't have paint affinity.
	// We'll see how expensive this is. In the future, maybe it's better to just give them paint affinity when they don't have it, and use a miracle that needs it.
	if(caster)
		caster_ref = WEAKREF(caster)
	. = ..()

/datum/status_effect/debuff/ink_leak/on_apply()
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(spill_trail))
	owner.visible_message(span_danger("Paint oozes from [owner]'s flesh!"))
	return ..()

/datum/status_effect/debuff/ink_leak/proc/spill_trail(mob/living/victim, turf/old_turf, dir)
	SIGNAL_HANDLER
	if(!old_turf || !isopenturf(old_turf))
		return

	var/mob/living/caster = caster_ref?.resolve()

	var/obj/effect/ink_trail/existing_trail = locate(/obj/effect/ink_trail) in old_turf
	if(existing_trail)
		existing_trail.refresh_lifetime()
	else
		// Note, we do not apply the debuff here to make it less punishing. Otherwise people would lose stamina for every move.
		new /obj/effect/ink_trail(old_turf, caster)

/datum/status_effect/debuff/ink_leak/on_remove()
	UnregisterSignal(owner, COMSIG_MOVABLE_MOVED)
	caster_ref = null
	return ..()

/datum/status_effect/buff/umbral_recovery
	id = "umbral_recovery"
	duration = -1
	tick_interval = 1 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/buff/umbral_recovery

	var/stacks = 1
	var/next_decay_time = 0
	var/image/ink_overlay_mesh

/datum/status_effect/buff/umbral_recovery/on_apply()
	if(HAS_TRAIT(owner, TRAIT_PSYDONITE))
		owner.visible_message(span_info("[owner] stirs for a moment, the ink dissipates."), span_notice("A dull warmth swells in your heart, only to fade as quickly as it arrived."))
		playsound(owner, 'sound/magic/PSY.ogg', 100, FALSE, -1)
		return FALSE
	. = ..()
	if(ishuman(owner))
		update_ink_visuals()

	RegisterSignal(owner, COMSIG_MOB_APPLY_DAMGE, PROC_REF(on_wearer_damaged))
	next_decay_time = world.time + INK_STACK_LIFETIME
	notify_stack_gain(0)

/datum/status_effect/buff/umbral_recovery/refresh()
	. = ..()
	var/old_stacks = stacks
	if(stacks < INK_MAX_HEAL_STACKS)
		stacks++
		update_ink_visuals()
	next_decay_time = world.time + INK_STACK_LIFETIME
	notify_stack_gain(old_stacks)

/datum/status_effect/buff/umbral_recovery/proc/on_wearer_damaged(datum/source, damage, damagetype, def_zone)
	SIGNAL_HANDLER
	if(damage <= 0 || stacks <= 0)
		return

	if(prob(30))
		to_chat(owner, span_danger("The impact disrupts your unholy recovery, breaking a layer of ink away!"))
	next_decay_time = 0
	check_decay()

/datum/status_effect/buff/umbral_recovery/tick()
	if(check_decay())
		return

	if(!ishuman(owner) || stacks <= 0)
		return

	var/mob/living/carbon/human/human_owner = owner
	var/healing_amount = INK_HEAL_BASE + (stacks * INK_HEAL_PER_STACK)
	var/obj/effect/temp_visual/heal_rogue/heal_visual = new /obj/effect/temp_visual/heal_rogue(get_turf(human_owner))
	heal_visual.color = COLOR_LUMINOUS_ABYSSAL_INK
	human_owner.adjustBruteLoss(-healing_amount, 0)
	human_owner.adjustFireLoss(-healing_amount, 0)
	human_owner.adjustOxyLoss(-healing_amount, 0)
	human_owner.adjustToxLoss(-healing_amount, 0)
	human_owner.adjustOrganLoss(ORGAN_SLOT_BRAIN, -healing_amount)
	human_owner.adjustCloneLoss(-healing_amount, 0)
	var/blood_volume = human_owner.get_blood_volume()
	if(blood_volume < BLOOD_VOLUME_NORMAL)
		human_owner.set_blood_volume(min(blood_volume + healing_amount, BLOOD_VOLUME_NORMAL))
	var/list/wCount = human_owner.get_wounds()
	if(wCount.len > 0)
		human_owner.heal_wounds(healing_amount, list(/datum/wound/slash, /datum/wound/puncture, /datum/wound/bite, /datum/wound/bruise, /datum/wound/dynamic))
		human_owner.update_damage_overlays()

/datum/status_effect/buff/umbral_recovery/proc/check_decay()
	if(world.time < next_decay_time)
		return FALSE

	stacks--
	if(stacks <= 0)
		qdel(src)
		return TRUE

	update_ink_visuals()
	next_decay_time = world.time + INK_STACK_LIFETIME
	return FALSE

/datum/status_effect/buff/umbral_recovery/proc/update_ink_visuals()
	var/mob/living/carbon/human/human_owner = owner
	if(!istype(human_owner))
		return

	human_owner.cut_overlay(ink_overlay_mesh)
	if(stacks > 0)
		ink_overlay_mesh = image('icons/mob/moboverlays/paintoverlay.dmi', "paint[stacks]")
		//ink_overlay_mesh.appearance_flags = RESET_COLOR
		human_owner.add_overlay(ink_overlay_mesh)

/datum/status_effect/buff/umbral_recovery/proc/notify_stack_gain(old_stacks)
	if(stacks <= old_stacks || !owner)
		return

	if(stacks >= INK_MAX_HEAL_STACKS)
		owner.balloon_alert(owner, "<font color='#9e3fd9'>maxed healing ink!</font>")
		if(prob(25))
			to_chat(owner, span_nicegreen("Your body can't fit more healing paint!"))
	else
		owner.balloon_alert(owner, "[stacks]/[INK_MAX_HEAL_STACKS] ink stacks")

/datum/status_effect/buff/umbral_recovery/on_remove()
	if(ishuman(owner))
		var/mob/living/carbon/human/human_owner = owner
		human_owner.cut_overlay(ink_overlay_mesh)
	UnregisterSignal(owner, COMSIG_MOB_APPLY_DAMGE)
	return ..()

/atom/movable/screen/alert/status_effect/buff/umbral_recovery
	name = "Umbral Knitting"
	desc = "Pure abyssal ink is surging through my wounds. Taking damage will break down the concentration faster."
	icon_state = "buff"

/datum/status_effect/debuff/ink_spike
	id = "ink_spike"
	// As long as you have the status, you can't be hit by the puddles again.
	duration = 10 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/debuff/ink_spike
	var/ink_damage = INK_SPIKE_CONSCIOUS_DAMAGE

/datum/status_effect/debuff/ink_spike/weak
	ink_damage = INK_SPIKE_AFFINITY_DAMAGE

/atom/movable/screen/alert/status_effect/debuff/ink_spike
	name = "Umbral Spikes"
	desc = "Sharp ink needles pierce through my flesh."
	icon_state = "debuff"

/datum/status_effect/debuff/ink_spike/refresh()
	// Deliberately do not refresh
	return FALSE

/datum/status_effect/debuff/ink_spike/on_apply()
	. = ..()
	if(!isliving(owner))
		return

	var/mob/living/target = owner

	if(isanimal(target))
		target.visible_message(span_purple("Erupting paint spikes tear violently through the [target]!"))
		target.adjustBruteLoss(INK_SPIKE_MINDLESS_DAMAGE)
		return

	var/damage_to_deal = ink_damage
	if(ishuman(target))
		var/mob/living/carbon/human/human_owner = target
		var/chosen_zone = pick(BODY_ZONE_CHEST, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
		chosen_zone = check_zone(chosen_zone)
		var/obj/item/bodypart/hit_part = human_owner.get_bodypart(chosen_zone)
		if(!target.mind || !target.ckey)
			damage_to_deal = INK_SPIKE_MINDLESS_DAMAGE

		if(!hit_part)
			hit_part = human_owner.get_bodypart(BODY_ZONE_CHEST)

		if(hit_part)
			human_owner.visible_message(
				span_purple("Sharp tendrils of paint burst upward and stab into [human_owner]'s [hit_part.name]!"),
				span_danger("Sharp tendrils of paint burst upward and stab into your [hit_part.name]!")
			)

			// We kind of just check if there's any armor or not.
			// I do not know why, but only BCLASS_PICK works, instead of BCLASS_STAB.
			var/armor_tier = human_owner.getarmor(chosen_zone, BCLASS_PICK)
			var/bclass_to_use = (armor_tier > 0) ? BCLASS_BLUNT : BCLASS_PICK

			// If armored, simply deal a blunt hit to the armor piece that blocked us.
			if(armor_tier > 0)
				var/obj/item/clothing/armor_piece = human_owner.get_best_worn_armor(chosen_zone, BCLASS_PICK)
				if(armor_piece)
					armor_piece.take_damage(damage_to_deal, BRUTE, bclass_to_use, 0)

			// If unarmored, stab whoever walked on us.
			if(!armor_tier)
				hit_part.receive_damage(brute = damage_to_deal)
				hit_part.bodypart_attacked_by(
					bclass = bclass_to_use,
					dam = damage_to_deal,
					user = null,
					zone_precise = chosen_zone,
					silent = FALSE,
					crit_message = TRUE
				)
		else
			human_owner.take_bodypart_damage(brute = damage_to_deal)
	else
		target.adjustBruteLoss(damage_to_deal)

#undef INK_SPIKE_MINDLESS_DAMAGE
#undef INK_SPIKE_CONSCIOUS_DAMAGE
#undef INK_SPIKE_AFFINITY_DAMAGE

#undef COLOR_LUMINOUS_ABYSSAL_INK

#undef INK_MAX_HEAL_STACKS
#undef INK_STACK_LIFETIME
#undef INK_HEAL_BASE
#undef INK_HEAL_PER_STACK
