/obj/item/servant_bell
	name = "servant bell"
	desc = "An enchanted bell whose chime resonates in the minds of those bound to it."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "servantbell"
	slot_flags = ITEM_SLOT_HIP | ITEM_SLOT_MOUTH
	w_class = WEIGHT_CLASS_SMALL
	detail_tag = "_detail"
	detail_color = "#4756d8"
	sellprice = 33
	dropshrink = 0.7
	grid_height = 32
	grid_width = 32
	experimental_onhip = TRUE
	/// Names of the bound servants, each associated with a weakref to their brain
	var/list/bound_servants = list()
	/// How many servants the bell can hold at once
	var/max_servants = 6
	/// Job types bound automatically, both those already present and those who arrive later
	var/list/job_targets
	/// Job types that can use and configure the bell without noble blood
	var/list/noble_exemptions = list(/datum/job/roguetown/butler, /datum/job/roguetown/headslave, /datum/job/roguetown/slaver)
	/// Time between summons when a commoner rings the bell
	var/summon_cooldown = 3 MINUTES
	/// Time between summons when a noble or an exempt job rings the bell
	var/noble_summon_cooldown = 1 MINUTES
	/// Time between chimes, whether or not they summon anyone
	var/chime_cooldown = 5 SECONDS
	/// How far away, in tiles, a servant can be and still hear the summons
	var/hear_distance = 40
	/// Tracks the time since servants were last summoned
	COOLDOWN_DECLARE(summon_timer)
	/// Tracks the time since the bell last made any sound
	COOLDOWN_DECLARE(chime_timer)

/obj/item/servant_bell/Initialize(mapload)
	. = ..()
	update_icon()
	RegisterSignal(SSdcs, COMSIG_GLOB_HUMAN_FAR_TRAVEL, PROC_REF(on_far_travel))
	if(!length(job_targets))
		return
	RegisterSignal(SSdcs, COMSIG_GLOB_JOB_AFTER_SPAWN, PROC_REF(on_job_spawn))
	// The Seneschal picks a class after spawning, so the household is usually here before the bell is
	for(var/mob/living/carbon/human/resident in GLOB.human_list)
		if(resident.mind && is_type_in_list(SSjob.GetJob(resident.job), job_targets))
			add_servant(resident)

/obj/item/servant_bell/Destroy()
	UnregisterSignal(SSdcs, list(COMSIG_GLOB_JOB_AFTER_SPAWN, COMSIG_GLOB_HUMAN_FAR_TRAVEL))
	GLOB.lordcolor -= src
	GLOB.baronycolor -= src
	bound_servants = null
	return ..()

/obj/item/servant_bell/update_icon()
	cut_overlays()
	if(!get_detail_tag())
		return
	var/mutable_appearance/ribbon = mutable_appearance(icon, "[icon_state][get_detail_tag()]")
	ribbon.appearance_flags = RESET_COLOR
	ribbon.color = get_detail_color()
	add_overlay(ribbon)

/obj/item/servant_bell/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.4,"sx" = -1,"sy" = 0,"nx" = 11,"ny" = 1,"wx" = 0,"wy" = 1,"ex" = 4,"ey" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 15,"sturn" = 0,"wturn" = 0,"eturn" = 39,"nflip" = 8,"sflip" = 0,"wflip" = 0,"eflip" = 8)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/servant_bell/examine(mob/user)
	. = ..()
	if(!isobserver(user) && !(is_bell_proficient(user) && get_dist(src, user) <= 1))
		return
	var/servant_count = length(bound_servants)
	. += span_info("It has [servant_count] servant[servant_count == 1 ? "" : "s"] bound to it.")
	. += span_notice("Use it on a commoner to bind their mind to the bell.")
	. += span_notice("Right-click it with an open hand to relinquish servants.")

/obj/item/servant_bell/attack(mob/living/target, mob/living/user)
	if(!ishuman(target) || !is_bell_proficient(user))
		return ..()
	. = TRUE
	if(!COOLDOWN_FINISHED(src, chime_timer))
		return
	var/mob/living/carbon/human/candidate = target
	if(!candidate.mind)
		to_chat(user, span_warning("There is no mind there to bind."))
		return
	if(length(bound_servants) >= max_servants)
		to_chat(user, span_warning("It can hold no more minds without relinquishing another."))
		return
	COOLDOWN_START(src, chime_timer, chime_cooldown)
	playsound(src, 'sound/items/servant_bell.ogg', 80, TRUE)
	user.visible_message(span_smallnotice("[user] rings [src] in front of [user == candidate ? user.p_themselves() : candidate] like a pendulum..."))
	if(!do_after(user, 6 SECONDS, target = candidate))
		return
	if((candidate.real_name in bound_servants) && candidate.name == candidate.real_name)
		to_chat(user, span_warning("[candidate] is already bound to [src]."))
	else if(candidate.stat == DEAD)
		to_chat(user, span_warning("What good is a dead servant?"))
	else if(candidate.mind?.has_antag_datum(/datum/antagonist/zombie))
		to_chat(user, span_warning("The deadite curse resists the bell's charm."))
	else if(HAS_TRAIT(candidate, TRAIT_NOBLE) || candidate.anti_magic_check(chargecost = 0) || !add_servant(candidate))
		to_chat(user, span_warning("The enchantment seems to fail."))
	else
		to_chat(user, span_smallnotice("I bind [candidate] to [src]."))

/obj/item/servant_bell/attack_right(mob/user)
	. = ..()
	if(. || user.get_active_held_item())
		return
	. = TRUE
	if(!is_bell_proficient(user))
		to_chat(user, span_warning("I lack the noble blood to modify [src]."))
		return
	if(!length(bound_servants))
		to_chat(user, span_warning("There are no servants bound to [src]."))
		return
	var/list/choices = list()
	if(length(bound_servants) > 1)
		choices += "Relinquish all"
	for(var/servant_name in bound_servants)
		choices += servant_name
	var/chosen_name = tgui_input_list(user, "Who will be relinquished of service?", "Servant Bell", choices)
	if(!chosen_name || QDELETED(src) || !user.canUseTopic(src, BE_CLOSE))
		return
	if(chosen_name != "Relinquish all")
		bound_servants -= chosen_name
		to_chat(user, span_smallnotice("[chosen_name] has been relinquished."))
		return
	if(tgui_alert(user, "Are you sure you want to relinquish every servant?", "Servant Bell", list("Yes", "No")) != "Yes")
		return
	if(QDELETED(src) || !user.canUseTopic(src, BE_CLOSE))
		return
	bound_servants.Cut()
	to_chat(user, span_smallnotice("All servants have been relinquished."))

/obj/item/servant_bell/attack_self(mob/living/user)
	. = ..()
	if(!isliving(user) || !COOLDOWN_FINISHED(src, chime_timer))
		return
	COOLDOWN_START(src, chime_timer, chime_cooldown)
	user.visible_message(span_notice("[user] rings [src]."), span_notice("I ring [src]."))
	playsound(src, 'sound/items/servant_bell.ogg', 100, TRUE)
	// Nobles can summon again earlier, while part of the full cooldown is still left
	var/allowed_time_left = is_bell_proficient(user) ? summon_cooldown - noble_summon_cooldown : 0
	if(COOLDOWN_TIMELEFT(src, summon_timer) > allowed_time_left)
		return
	COOLDOWN_START(src, summon_timer, summon_cooldown)
	summon_servants()

/// Alerts every bound servant within hearing distance and points them toward the bell
/obj/item/servant_bell/proc/summon_servants()
	var/turf/origin_turf = get_turf(src)
	if(!origin_turf)
		return
	for(var/servant_name in bound_servants)
		var/datum/weakref/brain_ref = bound_servants[servant_name]
		var/obj/item/organ/brain/servant_brain = brain_ref?.resolve()
		var/mob/living/carbon/servant = servant_brain?.owner
		if(!servant?.client || servant.stat == DEAD)
			continue
		if(HAS_TRAIT(servant, TRAIT_DEAF) || servant.anti_magic_check(chargecost = 0))
			continue
		var/turf/servant_turf = get_turf(servant)
		if(!servant_turf || !is_in_zweb(servant_turf.z, origin_turf.z))
			continue
		// Measured by hand because get_dist() is not meaningful between floors
		var/distance = max(abs(servant_turf.x - origin_turf.x), abs(servant_turf.y - origin_turf.y))
		if(distance > hear_distance)
			continue
		servant.apply_status_effect(/datum/status_effect/servant_bell, origin_turf)
		var/floor_text = ""
		var/floor_difference = origin_turf.z - servant_turf.z
		if(floor_difference)
			switch(abs(floor_difference))
				if(1)
					floor_text = " one story"
				if(2)
					floor_text = " two stories"
				else
					floor_text = " far"
			floor_text += floor_difference > 0 ? " above me" : " below me"
		to_chat(servant, span_warning("I hear a servant bell being rung[floor_text]."))
		// Anyone this close already heard the bell itself
		if(distance <= 7 && !floor_difference)
			continue
		servant.playsound_local(servant_turf, 'sound/items/servant_bell.ogg', 35, FALSE, pressure_affected = FALSE)

/// Binds someone to the bell. Returns TRUE if they were bound
/obj/item/servant_bell/proc/add_servant(mob/living/carbon/human/new_servant)
	if(length(bound_servants) >= max_servants && !(new_servant.real_name in bound_servants))
		return FALSE
	var/obj/item/organ/brain/servant_brain = new_servant.getorganslot(ORGAN_SLOT_BRAIN)
	if(!istype(servant_brain))
		return FALSE
	bound_servants[new_servant.real_name] = WEAKREF(servant_brain)
	return TRUE

/// Binds newly arrived characters whose job the bell looks for
/obj/item/servant_bell/proc/on_job_spawn(datum/source, datum/job/job, mob/living/spawned, client/player_client)
	SIGNAL_HANDLER
	if(ishuman(spawned) && is_type_in_list(job, job_targets))
		add_servant(spawned)

/// Frees the place of a servant who has left the round
/obj/item/servant_bell/proc/on_far_travel(datum/source, mob/living/carbon/human/departing)
	SIGNAL_HANDLER
	bound_servants -= departing.real_name

/// Whether someone has the standing to bind servants and to summon them more often
/obj/item/servant_bell/proc/is_bell_proficient(mob/user)
	return HAS_TRAIT(user, TRAIT_NOBLE) || is_type_in_list(SSjob.GetJob(user.job), noble_exemptions)

/// The keep's own bell. Starts bound to the household and wears the ducal colors
/obj/item/servant_bell/lord
	// Six servants and the Seneschal
	max_servants = 7
	// Palace staff only. The Slaver keeps their own slaves in town, so those are not bound to the keep
	job_targets = list(
		/datum/job/roguetown/servant,
		/datum/job/roguetown/butler,
		/datum/job/roguetown/slave,
		/datum/job/roguetown/headslave
	)
	ducal_detail = TRUE

/obj/item/servant_bell/lord/Initialize(mapload)
	. = ..()
	if(GLOB.lordprimary)
		lordcolor(GLOB.lordprimary, GLOB.lordsecondary)
	GLOB.lordcolor += src

/datum/status_effect/servant_bell
	id = "servant_bell"
	duration = 25 SECONDS
	tick_interval = 2
	status_type = STATUS_EFFECT_REFRESH
	on_remove_on_mob_delete = TRUE
	alert_type = /atom/movable/screen/alert/status_effect/servant_bell
	/// Arrow around the servant that points toward where the bell was rung
	var/atom/movable/screen/servant_bell_indicator/indicator
	/// Where the bell was rung
	var/turf/bell_turf

/datum/status_effect/servant_bell/on_creation(mob/living/new_owner, turf/rung_turf)
	bell_turf = rung_turf
	return ..()

/datum/status_effect/servant_bell/on_apply()
	. = ..()
	indicator = new
	tick()

/datum/status_effect/servant_bell/refresh(mob/living/new_owner, turf/rung_turf)
	. = ..()
	bell_turf = rung_turf
	tick()

/datum/status_effect/servant_bell/tick(wait, delta_time)
	if(!owner.client)
		return
	owner.client.screen |= indicator
	var/matrix/rotation = matrix()
	rotation.Turn(Get_Angle(get_turf(owner), bell_turf))
	indicator.transform = rotation

/datum/status_effect/servant_bell/on_remove()
	. = ..()
	owner.client?.screen -= indicator
	QDEL_NULL(indicator)
	bell_turf = null

/atom/movable/screen/servant_bell_indicator
	icon = 'icons/effects/indicators.dmi'
	icon_state = "signal_horn_indicator"
	screen_loc = "CENTER:-16,CENTER:-16"
	alpha = 100
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/atom/movable/screen/alert/status_effect/servant_bell
	name = "Servant Bell"
	desc = "I've been summoned by the bell."
	icon_state = "servant_bell"
