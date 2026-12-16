/datum/mind
	/// Actual triumphs deducted by this character's automatic spawn purchases.
	var/spawn_triumphs_paid = 0
	/// Account that paid; another player taking over the character cannot claim the refund.
	var/spawn_triumph_payer
	/// Wipe season in which payment was made; old payments cannot be refunded into a new season.
	var/spawn_triumph_season
	/// Prevents setup/reconnect paths from restarting the five-minute window.
	var/spawn_refund_started = FALSE
	/// Permanently set by retrieving a stash item, dying, or claiming the refund.
	var/spawn_refund_forfeited = FALSE
	/// Recorded spending sources to reverse when a spawn purchase is refunded.
	var/list/spawn_triumph_sinks
	/// Five-minute correction window, started only when character setup is complete.
	COOLDOWN_DECLARE(spawn_refund_window)

/// Charge normally and record only the amount actually removed, including capped balances.
/mob/living/carbon/human/proc/spend_spawn_triumphs(amount, client/payer, sink)
	var/payer_ckey = payer?.ckey || ckey
	if(amount <= 0 || !payer_ckey)
		return 0
	var/before = payer ? SStriumphs.get_triumphs(payer_ckey) : get_triumphs()
	if(payer)
		payer.adjust_triumphs(-amount, FALSE)
	else
		adjust_triumphs(-amount, FALSE)
	var/after = payer ? SStriumphs.get_triumphs(payer_ckey) : get_triumphs()
	var/spent = max(0, before - after)
	if(sink)
		SStriumphs.record_triumph_sink(sink, spent)
	mind?.record_spawn_triumph_payment(spent, payer_ckey, sink)
	return spent

/// Called only by automatic spawn charges, before setup has closed the payment record.
/datum/mind/proc/record_spawn_triumph_payment(amount, payer_ckey, sink)
	if(amount <= 0 || spawn_refund_started || spawn_refund_forfeited || !payer_ckey || payer_ckey != ckey(key))
		return
	if(spawn_triumph_payer && (spawn_triumph_payer != payer_ckey || spawn_triumph_season != GLOB.triumph_wipe_season))
		forfeit_spawn_triumph_refund()
		return
	spawn_triumph_payer = payer_ckey
	spawn_triumph_season = GLOB.triumph_wipe_season
	spawn_triumphs_paid += amount
	if(sink)
		LAZYINITLIST(spawn_triumph_sinks)
		spawn_triumph_sinks[sink] += amount

/// Close the spawn payment record once, even for a build with no triumph cost.
/datum/mind/proc/start_spawn_triumph_refund()
	if(spawn_refund_started)
		return
	spawn_refund_started = TRUE
	if(spawn_refund_forfeited || !spawn_triumphs_paid)
		return
	COOLDOWN_START(src, spawn_refund_window, 5 MINUTES)
	update_spawn_refund_indicator()
	to_chat(current, span_notice("If you depart by far travel within the next five minutes without retrieving any stash items, your [spawn_triumphs_paid] character-creation triumphs will be refunded."))

/// Return the refund currently available to this character, not the value of their saved preferences.
/datum/mind/proc/get_spawn_triumph_refund(mob/living/carbon/human/character)
	if(!spawn_refund_started || spawn_refund_forfeited || !spawn_triumphs_paid || !COOLDOWN_TIMELEFT(src, spawn_refund_window))
		return 0
	if(QDELETED(character) || current != character || character.stat == DEAD || character.ckey != spawn_triumph_payer || ckey(key) != spawn_triumph_payer)
		return 0
	if(spawn_triumph_season != GLOB.triumph_wipe_season)
		return 0
	return spawn_triumphs_paid

/// Permanently consume eligibility. A cancelled stash menu never reaches this hook.
/datum/mind/proc/forfeit_spawn_triumph_refund(notify = FALSE)
	if(spawn_refund_forfeited)
		return
	if(notify && get_spawn_triumph_refund(current))
		to_chat(current, span_notice("You retrieve an item from your stash. Your character-creation triumph cost is now final."))
	spawn_refund_forfeited = TRUE
	update_spawn_refund_indicator()

/// Called only after voluntary self-departure succeeds, before the player is moved to the lobby.
/datum/mind/proc/refund_spawn_triumphs(mob/living/carbon/human/character)
	var/amount = get_spawn_triumph_refund(character)
	if(!amount)
		return 0
	// Consume the record before crediting; another departure callback cannot claim it again.
	spawn_refund_forfeited = TRUE
	spawn_triumphs_paid = 0
	update_spawn_refund_indicator()
	adjust_triumphs(amount, FALSE)
	for(var/source in spawn_triumph_sinks)
		SStriumphs.refund_triumph_sink(source, spawn_triumph_sinks[source])
	spawn_triumph_sinks = null
	to_chat(character, span_notice("Your [amount] character-creation triumphs have been refunded."))
	log_game("[key_name(character)] received an early far-travel refund of [amount] triumphs.")
	return amount

/// Refresh the HUD from the existing ledger; never start or extend financial eligibility here.
/datum/mind/proc/update_spawn_refund_indicator(mob/living/old_character)
	if(isliving(old_character) && old_character != current)
		old_character.remove_status_effect(/datum/status_effect/spawn_triumph_refund)
	if(!isliving(current) || QDELETED(current))
		return
	if(ishuman(current) && get_spawn_triumph_refund(current))
		current.apply_status_effect(/datum/status_effect/spawn_triumph_refund)
	else
		current.remove_status_effect(/datum/status_effect/spawn_triumph_refund)

/// Display-only effect using the same countdown and top-right grouping as food buffs.
/datum/status_effect/spawn_triumph_refund
	id = "spawn_triumph_refund"
	alert_type = /atom/movable/screen/alert/status_effect/buff/spawn_triumph_refund

/datum/status_effect/spawn_triumph_refund/on_creation(mob/living/new_owner)
	duration = new_owner?.mind ? COOLDOWN_TIMELEFT(new_owner.mind, spawn_refund_window) : 0
	. = ..()
	if(linked_alert)
		var/amount = owner.mind.get_spawn_triumph_refund(owner)
		linked_alert.desc = "You can recover [amount] triumphs by completing voluntary far travel before this timer expires. Retrieving any stash item makes your character's triumph cost final."
		linked_alert.update_countdown(COOLDOWN_TIMELEFT(owner.mind, spawn_refund_window))

/datum/status_effect/spawn_triumph_refund/on_apply()
	if(!ishuman(owner) || !owner.mind?.get_spawn_triumph_refund(owner))
		return FALSE
	return ..()

/datum/status_effect/spawn_triumph_refund/tick(wait, delta_time)
	if(!owner.mind?.get_spawn_triumph_refund(owner))
		qdel(src)

/atom/movable/screen/alert/status_effect/buff/spawn_triumph_refund
	name = "Triumph Refund"
	desc = "Your character-creation triumphs can still be refunded by departing through far travel before this timer expires. Retrieving any stash item forfeits the refund."
	icon = 'icons/roguetown/items/valuable.dmi'
	icon_state = "a15"
