// Revival Sickness: the penalty a revived character carries, fading to nothing over its recovery time.
// The first few minutes after a revival are a grace period. Dying after that, while still sick, leaves the body DNR for good.

/// Real time after a revival during which dying again carries no extra penalty.
#define REVIVAL_GRACE_PERIOD (5 MINUTES)
/// Recovery time during which the penalty holds at full strength before it starts to fade.
#define REVIVAL_SICKNESS_HOLD (5 MINUTES)
/// Revival Sickness never takes a stat below this. Other effects' stat changes are left out when measuring.
#define REVIVAL_SICKNESS_STAT_FLOOR 7
/// Church tier: starting penalty to every stat, and recovery time.
#define REVIVAL_CHURCH_PENALTY 3
#define REVIVAL_CHURCH_RECOVERY (20 MINUTES)
/// Lux tier: starting penalty to every stat, and recovery time.
#define REVIVAL_LUX_PENALTY 2
#define REVIVAL_LUX_RECOVERY (10 MINUTES)
/// Chair tier: starting penalty to every stat, and recovery time. No longer than the grace period, so it has no risk window.
#define REVIVAL_CHAIR_PENALTY 1
#define REVIVAL_CHAIR_RECOVERY (5 MINUTES)
/// Recovery speed bonus while buckled to a bed or chair.
#define REVIVAL_RECOVERY_RESTING 0.2
/// Recovery speed bonus while well fed.
#define REVIVAL_RECOVERY_FED 0.1
/// Recovery speed bonus while vigorized.
#define REVIVAL_RECOVERY_VIGORIZED 0.1
/// Highest recovery speed, as a multiple of real time.
#define REVIVAL_RECOVERY_MAX_RATE 1.4
/// Multiplies the charge time and cost of spells and miracles until the sickness ends or rot cure lifts its penalties.
#define REVIVAL_CASTING_MULT 1.5

/// Church tier: miracles and rituals.
/datum/status_effect/debuff/revival_sickness
	id = "revival_sickness"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/revival_sickness
	duration = -1 // Ends itself once recovery is complete.
	tick_interval = 2 SECONDS
	/// Starting penalty to every stat.
	var/max_penalty = REVIVAL_CHURCH_PENALTY
	/// Recovery needed to end the sickness, in deciseconds at normal speed.
	var/recovery_time = REVIVAL_CHURCH_RECOVERY
	/// Recovery accrued up to last_accrued_at, in deciseconds.
	var/recovery_progress = 0
	/// world.time up to which recovery_progress has been accrued.
	var/last_accrued_at = 0
	/// world.time at which the grace period ends.
	var/grace_ends_at = 0
	/// Most each stat may be lowered before it would pass the stat floor, keyed by stat.
	var/list/max_reduction_by_stat
	/// Set by rot cure: the stat and casting penalties are gone, but the risk window runs on.
	var/penalties_cleared = FALSE

/// Lux tier: lux surgery, the leech tick and Absolver.
/datum/status_effect/debuff/revival_sickness/lux
	max_penalty = REVIVAL_LUX_PENALTY
	recovery_time = REVIVAL_LUX_RECOVERY

/// Chair tier: the revive chair.
/datum/status_effect/debuff/revival_sickness/chair
	max_penalty = REVIVAL_CHAIR_PENALTY
	recovery_time = REVIVAL_CHAIR_RECOVERY

/datum/status_effect/debuff/revival_sickness/on_apply()
	. = ..()
	grace_ends_at = world.time + REVIVAL_GRACE_PERIOD
	last_accrued_at = world.time
	max_reduction_by_stat = list()
	for(var/stat in MOBSTATS)
		max_reduction_by_stat[stat] = max(0, base_stat(stat) - REVIVAL_SICKNESS_STAT_FLOOR)
	set_penalty(max_penalty)
	refresh_readied_spell()
	RegisterSignal(owner, COMSIG_LIVING_DEATH, PROC_REF(on_owner_death))
	addtimer(CALLBACK(src, PROC_REF(announce_risk_window)), REVIVAL_GRACE_PERIOD)
	to_chat(owner, span_warning("Necra has let me go... for now. For a short while, another fall would not be my last."))

/datum/status_effect/debuff/revival_sickness/on_remove()
	UnregisterSignal(owner, COMSIG_LIVING_DEATH)
	refresh_readied_spell()
	return ..()

/// A readied proc_holder spell keeps the charge time it had when it was selected. Updates it as the casting penalty starts or ends.
/datum/status_effect/debuff/revival_sickness/proc/refresh_readied_spell()
	if(owner.ranged_ability && istype(owner.mmb_intent, INTENT_SPELL))
		owner.mmb_intent.chargetime = owner.ranged_ability.get_chargetime()

/datum/status_effect/debuff/revival_sickness/tick(wait, delta_time)
	if(owner.stat == DEAD)
		return
	accrue_recovery()
	if(recovery_progress >= recovery_time)
		if(world.time >= grace_ends_at)
			to_chat(owner, span_notice("Necra's gaze turns away from me. My body has recovered from death."))
		else
			to_chat(owner, span_notice("My body has recovered from death."))
		qdel(src)
		return
	if(!penalties_cleared)
		set_penalty(penalty_for_progress(recovery_progress))

/// The owner's stat with every other status effect's stat change taken out.
/datum/status_effect/debuff/revival_sickness/proc/base_stat(stat)
	. = owner.get_stat(stat)
	for(var/datum/status_effect/effect as anything in owner.status_effects)
		if(effect != src && effect.effectedstats)
			. -= effect.effectedstats[stat] || 0

/// Recovery accrued so far, counting time since the last tick at the current speed.
/datum/status_effect/debuff/revival_sickness/proc/current_progress()
	return recovery_progress + (world.time - last_accrued_at) * get_recovery_rate()

/// Banks the recovery accrued since the last call.
/datum/status_effect/debuff/revival_sickness/proc/accrue_recovery()
	recovery_progress = current_progress()
	last_accrued_at = world.time

/// Whether dying right now means DNR: the grace period is over and the sickness hasn't worn off.
/datum/status_effect/debuff/revival_sickness/proc/in_risk_window()
	return world.time >= grace_ends_at && current_progress() < recovery_time

/// Tells the owner the risk window has begun, the moment the grace period ends. A tier that has already recovered stays silent.
/datum/status_effect/debuff/revival_sickness/proc/announce_risk_window()
	if(QDELETED(src) || QDELETED(owner) || owner.stat == DEAD || !in_risk_window())
		return
	to_chat(owner, span_danger("Necra's gaze lingers on me. Should I fall before my body recovers, she will not release me again."))
	var/atom/movable/screen/alert/status_effect/debuff/revival_sickness/alert = linked_alert
	if(istype(alert))
		alert.desc = alert.risk_desc

/// The penalty the sickness should carry at the given recovery progress.
/datum/status_effect/debuff/revival_sickness/proc/penalty_for_progress(progress)
	if(progress < REVIVAL_SICKNESS_HOLD || recovery_time <= REVIVAL_SICKNESS_HOLD)
		return max_penalty
	var/fraction_left = (recovery_time - progress) / (recovery_time - REVIVAL_SICKNESS_HOLD)
	return clamp(CEILING(max_penalty * fraction_left, 1), 0, max_penalty)

/// Applies a penalty of the given size to every stat, respecting the stat floor.
/datum/status_effect/debuff/revival_sickness/proc/set_penalty(amount)
	for(var/stat in max_reduction_by_stat)
		var/wanted = -min(amount, max_reduction_by_stat[stat])
		var/applied = effectedstats[stat] || 0
		if(wanted == applied)
			continue
		owner.change_stat(stat, wanted - applied)
		if(wanted)
			effectedstats[stat] = wanted
		else
			effectedstats -= stat

/// Rot cure: lifts the stat and casting penalties but leaves the grace period and risk window running.
/datum/status_effect/debuff/revival_sickness/proc/clear_penalties()
	if(penalties_cleared)
		return
	penalties_cleared = TRUE
	set_penalty(0)
	refresh_readied_spell()

/// How fast recovery runs right now, as a multiple of real time.
/datum/status_effect/debuff/revival_sickness/proc/get_recovery_rate()
	var/rate = 1
	if(is_resting())
		rate += REVIVAL_RECOVERY_RESTING
	if(is_well_fed())
		rate += REVIVAL_RECOVERY_FED
	if(is_vigorized())
		rate += REVIVAL_RECOVERY_VIGORIZED
	return min(rate, REVIVAL_RECOVERY_MAX_RATE)

/datum/status_effect/debuff/revival_sickness/proc/is_resting()
	return istype(owner.buckled, /obj/structure/bed) || istype(owner.buckled, /obj/structure/chair)

/datum/status_effect/debuff/revival_sickness/proc/is_hungry_or_thirsty()
	var/static/list/hunger_and_thirst = list(
		/datum/status_effect/debuff/hungryt1,
		/datum/status_effect/debuff/hungryt2,
		/datum/status_effect/debuff/hungryt3,
		/datum/status_effect/debuff/thirstyt1,
		/datum/status_effect/debuff/thirstyt2,
		/datum/status_effect/debuff/thirstyt3,
	)
	for(var/effect_type in hunger_and_thirst)
		if(owner.has_status_effect(effect_type))
			return TRUE
	return FALSE

/datum/status_effect/debuff/revival_sickness/proc/is_well_fed()
	var/static/list/meals = list(
		/datum/status_effect/buff/mealbuff,
		/datum/status_effect/buff/greatmealbuff,
		/datum/status_effect/buff/snackbuff,
		/datum/status_effect/buff/greatsnackbuff,
	)
	if(is_hungry_or_thirsty())
		return FALSE
	for(var/effect_type in meals)
		if(owner.has_status_effect(effect_type))
			return TRUE
	return FALSE

/datum/status_effect/debuff/revival_sickness/proc/is_vigorized()
	return owner.has_status_effect(/datum/status_effect/buff/vigorized)

/datum/status_effect/debuff/revival_sickness/proc/on_owner_death(datum/source, gibbed)
	SIGNAL_HANDLER
	settle_death()

/// The owner is dying. Inside the risk window that leaves the body DNR for good. Either way the sickness ends; a new revival starts a fresh one.
/// Human death calls this directly, before deadite conversion clears status effects. The death signal covers every other mob.
/datum/status_effect/debuff/revival_sickness/proc/settle_death()
	if(in_risk_window())
		ADD_TRAIT(owner, TRAIT_DNR, REVIVAL_RISK_TRAIT)
		to_chat(owner, span_deadsay("Necra's grip closes around me. She will not let me go again."))
	qdel(src)

/// Recovery time left at the current recovery speed, in deciseconds.
/datum/status_effect/debuff/revival_sickness/proc/time_until_recovered()
	return max(0, (recovery_time - current_progress()) / get_recovery_rate())

/atom/movable/screen/alert/status_effect/debuff/revival_sickness
	name = "Revival Sickness"
	desc = "Necra let me go... for now."
	icon_state = "revived"
	/// Description shown once the grace period has ended.
	var/risk_desc = "Necra's gaze lingers on me. Should I fall now, she will not release me again."

/atom/movable/screen/alert/status_effect/debuff/revival_sickness/examine_ui(mob/user)
	var/datum/status_effect/debuff/revival_sickness/sickness = attached_effect
	if(!istype(sickness) || !sickness.owner)
		return ..()
	var/list/inspec = list("----------------------")
	inspec += "<br><span class='notice'><b>[name]</b></span>"
	inspec += "<br>[desc]"
	for(var/stat in sickness.effectedstats)
		inspec += "<br><span class='danger'>[stat]</span> \Roman [-sickness.effectedstats[stat]]"
	if(!sickness.penalties_cleared)
		inspec += "<br><span class='danger'>Spells and miracles take [(REVIVAL_CASTING_MULT - 1) * 100]% longer to cast and cost [(REVIVAL_CASTING_MULT - 1) * 100]% more.</span>"
	inspec += "<br>----------------------"
	var/recovered_in = DisplayTimeText(max(1 SECONDS, sickness.time_until_recovered()), 1)
	if(sickness.in_risk_window())
		inspec += "<br><span class='danger'>Should I die in the next [recovered_in], I will never be revived.</span>"
	else
		inspec += "<br><span class='warning'>Grace from Necra: [DisplayTimeText(max(1 SECONDS, sickness.grace_ends_at - world.time), 1)] left.</span>"
		inspec += "<br>Fully recovered in [recovered_in]."
	if(sickness.is_resting())
		inspec += "<br><span class='green'>Resting: recovering faster.</span>"
	else
		inspec += "<br><span class='smallnotice'>Sitting or lying down would help me recover faster.</span>"
	if(sickness.is_well_fed())
		inspec += "<br><span class='green'>Well fed: recovering faster.</span>"
	else if(sickness.is_hungry_or_thirsty())
		inspec += "<br><span class='smallnotice'>A good meal would help me recover faster, once I've eaten and drunk my fill.</span>"
	else
		inspec += "<br><span class='smallnotice'>A good meal would help me recover faster.</span>"
	if(sickness.is_vigorized())
		inspec += "<br><span class='green'>Vigorized: recovering faster.</span>"
	else
		inspec += "<br><span class='smallnotice'>Coffee or tea would help me recover faster.</span>"
	inspec += "<br>----------------------"
	to_chat(user, "[inspec.Join()]")

/// Applies Revival Sickness of the given tier. Does nothing if the revival didn't take.
/// A death always ends the sickness, so a mob that still has one never died: an ooze reforming from its blob keeps the one it has, grace period and all.
/mob/living/proc/apply_revival_sickness(sickness_type = /datum/status_effect/debuff/revival_sickness)
	if(stat == DEAD)
		return null
	var/datum/status_effect/debuff/revival_sickness/existing = has_status_effect(/datum/status_effect/debuff/revival_sickness)
	if(existing)
		return existing
	return apply_status_effect(sickness_type)

/// Multiplier on the charge time and cost of this mob's spells and miracles from Revival Sickness. 1 means no penalty.
/mob/proc/get_revival_casting_mult()
	return 1

/mob/living/get_revival_casting_mult()
	var/datum/status_effect/debuff/revival_sickness/sickness = has_status_effect(/datum/status_effect/debuff/revival_sickness)
	return (sickness && !sickness.penalties_cleared) ? REVIVAL_CASTING_MULT : 1

#undef REVIVAL_GRACE_PERIOD
#undef REVIVAL_SICKNESS_HOLD
#undef REVIVAL_SICKNESS_STAT_FLOOR
#undef REVIVAL_CHURCH_PENALTY
#undef REVIVAL_CHURCH_RECOVERY
#undef REVIVAL_LUX_PENALTY
#undef REVIVAL_LUX_RECOVERY
#undef REVIVAL_CHAIR_PENALTY
#undef REVIVAL_CHAIR_RECOVERY
#undef REVIVAL_RECOVERY_RESTING
#undef REVIVAL_RECOVERY_FED
#undef REVIVAL_RECOVERY_VIGORIZED
#undef REVIVAL_RECOVERY_MAX_RATE
#undef REVIVAL_CASTING_MULT
