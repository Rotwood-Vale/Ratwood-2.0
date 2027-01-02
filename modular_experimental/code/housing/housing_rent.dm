/datum/controller/subsystem/housing
	var/rent_round_closed = FALSE

/datum/experimental_property_record/proc/has_rent_account()
	return tenure_type == EXP_PROPERTY_TENURE_RENTED && holder_id && active_lease_id && rent_amount > 0 && rent_interval_rounds > 0

/datum/experimental_property_record/proc/has_land_tax_account()
	return tenure_type == EXP_PROPERTY_TENURE_OWNED && holder_id

/datum/experimental_property_record/proc/get_land_tax_account_id()
	// Separate credit per ownership tenure; repossession increments the lock revision.
	return "TAX-[uppertext(md5(property_id))]-[lock_revision]"

/datum/controller/subsystem/housing/proc/get_property_rent_status(datum/experimental_property_record/record)
	if(!record || blocked_property_saves[record.property_id] || !(record.has_rent_account() || record.has_land_tax_account()) || !SStreasury?.housing_fund)
		return null
	return record.calculate_recurring_payment_status(SStreasury.get_housing_rent_paid(record.get_payment_account_id()))

/datum/experimental_property_record/proc/calculate_recurring_payment_status(paid)
	var/amount = get_recurring_payment_amount()
	if(amount <= 0 || rent_interval_rounds <= 0)
		return null
	var/periods = floor(rent_rounds_elapsed / rent_interval_rounds)
	var/legacy_periods = has_land_tax_account() ? min(periods, land_tax_legacy_periods) : 0
	var/legacy_amount = legacy_periods ? max(1, round(get_owned_purchase_price() * 0.01)) : amount
	var/legacy_assessed = legacy_periods * legacy_amount
	var/assessed = legacy_assessed + (periods - legacy_periods) * amount
	var/due = max(0, assessed - paid)
	var/paid_periods = paid < legacy_assessed ? floor(paid / legacy_amount) : legacy_periods + floor((paid - legacy_assessed) / amount)
	var/delinquency = due ? max(1, rent_rounds_elapsed - ((paid_periods + 1) * rent_interval_rounds) + 1) : 0
	// Existing excess credit stays in the ledger. Only further prepayments are capped.
	var/future_periods = floor((rent_rounds_elapsed + EXP_HOUSING_MAX_PREPAID_ROUNDS) / rent_interval_rounds) - periods
	return list(
		"paid" = paid,
		"assessed" = assessed,
		"due" = due,
		"credit" = max(0, paid - assessed),
		"next_in" = rent_interval_rounds - (rent_rounds_elapsed % rent_interval_rounds),
		"payable" = max(0, assessed + future_periods * amount - paid),
		"delinquent_rounds" = delinquency
	)

/datum/controller/subsystem/housing/proc/can_pay_property_rent(datum/experimental_property_record/record, mob/living/user)
	if(!record?.get_payment_account_id() || blocked_property_saves[record.property_id] || !ishuman(user) || !user.client)
		return FALSE
	return experimental_housing_document_official(user) || record.holder_id == user.ckey

/datum/controller/subsystem/housing/proc/get_payable_rent_properties(mob/living/user, holder_only = FALSE)
	var/list/results = list()
	for(var/property_id in property_records)
		var/datum/experimental_property_record/record = property_records[property_id]
		if(can_pay_property_rent(record, user) && (!holder_only || record.holder_id == user.ckey))
			results += property_id
	return results

// Pay a lease at the registry or Jawbank. A general deposit never counts towards rent.
/datum/controller/subsystem/housing/proc/accept_rent_coins(obj/structure/roguemachine/machine, obj/item/roguecoin/coin, mob/living/user, holder_only = FALSE)
	if(!ishuman(user) || !user.client || QDELETED(machine) || QDELETED(coin) || !user.canUseTopic(machine, BE_CLOSE) || !user.is_holding(coin))
		return FALSE
	if(SSticker.current_state != GAME_STATE_PLAYING || rent_round_closed)
		return FALSE
	if(!istype(coin) || istype(coin, /obj/item/roguecoin/gilbranze) || istype(coin, /obj/item/roguecoin/inqcoin))
		to_chat(user, span_warning("The registry does not accept that coinage."))
		return FALSE
	var/amount = coin.get_real_price()
	if(!isnum(amount) || amount <= 0 || amount != round(amount))
		return FALSE
	var/obj/structure/roguemachine/vaultbank/housing/bank = SStreasury.find_jawbank_for_fund_id("housing")
	if(!bank || !bank.get_linked_fund())
		to_chat(user, span_warning("The registry's Jawbank is unavailable."))
		return FALSE
	var/list/properties = get_payable_rent_properties(user, holder_only)
	if(!length(properties))
		to_chat(user, span_warning("I have no property account to pay for."))
		return FALSE
	var/list/lease_ids = list()
	for(var/eligible_id in properties)
		var/datum/experimental_property_record/eligible = get_property_record(eligible_id)
		lease_ids[eligible_id] = eligible.get_payment_account_id()
	var/property_id = input(user, "Apply [amount] mammons to which property account?", "Housing payment") as null|anything in properties
	if(!property_id || QDELETED(machine) || QDELETED(coin) || QDELETED(user) || !user.client || !user.canUseTopic(machine, BE_CLOSE) || !user.is_holding(coin) || coin.get_real_price() != amount || SSticker.current_state != GAME_STATE_PLAYING || rent_round_closed)
		return FALSE
	var/datum/experimental_property_record/record = get_property_record(property_id)
	if(!can_pay_property_rent(record, user) || (holder_only && record.holder_id != user.ckey) || record.get_payment_account_id() != lease_ids[property_id])
		return FALSE
	var/list/status = get_property_payment_status(record)
	bank = SStreasury.find_jawbank_for_fund_id("housing")
	if(!status || !bank || !bank.get_linked_fund())
		to_chat(user, span_warning("The registry's Jawbank is unavailable."))
		return FALSE
	if(amount > status["payable"])
		to_chat(user, span_warning("Only [status["payable"]]m can be paid towards this tenancy presently. Split the coins if necessary."))
		return FALSE
	var/is_mortgage = record.has_mortgage_account()
	var/payment_kind = record.get_payment_kind()
	if(!SStreasury.credit_housing_rent(record.get_payment_account_id(), property_id, amount, user, payment_kind))
		to_chat(user, span_warning("The payment could not be recorded. My coins have not been taken."))
		return FALSE
	qdel(coin)
	bank.update_icon()
	playsound(machine, 'sound/misc/coininsert.ogg', 100, FALSE, -1)
	status = get_property_payment_status(record)
	record.delinquent_rounds = status["delinquent_rounds"]
	if(is_mortgage)
		user.visible_message(span_notice("[user] makes a [lowertext(payment_kind)] payment at [machine]."), span_notice("Paid [amount]m towards [property_id]. Remaining purchase balance: [status["remaining"]]m. Deposit outstanding: [status["deposit_due"]]m."))
		if(status["remaining"] <= 0)
			if(complete_property_mortgage(record))
				to_chat(user, span_notice("The property is now owned outright."))
			else
				to_chat(user, span_warning("Payment is recorded in full; title conveyance will retry."))
	else
		user.visible_message(span_notice("[user] pays [lowertext(payment_kind)] at [machine]."), span_notice("Paid [amount]m towards [property_id]. Arrears: [status["due"]]m. Prepaid: [status["credit"]]m."))
	return TRUE

// A notice is bound to the current tenure and the arrears present when it
// was issued. Paying that amount cures it, even if a later bill is outstanding.
/datum/experimental_property_record/proc/automatic_eviction_pending(list/status)
	return islist(automatic_eviction) && islist(status) && status["due"] > 0 && status["delinquent_rounds"] >= get_delinquency_limit() && status["paid"] < automatic_eviction["cure_total"]

/datum/experimental_property_record/proc/update_automatic_eviction(list/status)
	if(!status)
		return
	if(automatic_eviction_pending(status))
		return
	automatic_eviction = null
	if(status["due"] > 0 && status["delinquent_rounds"] >= get_delinquency_limit())
		automatic_eviction = list("execute_after" = rent_rounds_elapsed + EXP_HOUSING_EVICTION_GRACE_ROUNDS, "cure_total" = status["assessed"])

/datum/controller/subsystem/housing/proc/can_execute_automatic_eviction(datum/experimental_property_record/record, list/status)
	if(!record?.automatic_eviction_pending(status) || record.rent_rounds_elapsed < record.automatic_eviction["execute_after"] || is_property_eviction_protected(record.property_id))
		return FALSE
	// An existing official notice may promise a longer grace period; honour it.
	var/list/manual = get_active_eviction_notice(record)
	return !manual || record.rent_rounds_elapsed >= manual["execute_after"]

// Only completed game rounds count. Let the tenant have the full term after signing.
/datum/controller/subsystem/housing/proc/close_rent_round()
	if(rent_round_closed)
		return
	rent_round_closed = TRUE
	close_retainer_wages()
	if(!SStreasury?.housing_fund || !SStreasury.find_jawbank_for_fund_id("housing"))
		log_world("EXPERIMENTAL HOUSING: Rent clock paused; no housing Jawbank available.")
		return
	var/advanced = 0
	for(var/property_id in property_records)
		CHECK_TICK
		var/datum/experimental_property_record/record = property_records[property_id]
		if(!record?.get_payment_account_id() || blocked_property_saves[property_id])
			continue
		if(record.has_mortgage_account())
			var/list/mortgage = get_property_mortgage_status(record)
			if(mortgage && mortgage["remaining"] <= 0)
				complete_property_mortgage(record)
				continue
		if(record.lease_started_this_round || is_property_on_leave(property_id))
			continue
		var/old_rounds = record.rent_rounds_elapsed
		var/old_delinquency = record.delinquent_rounds
		var/list/old_automatic_eviction = record.automatic_eviction
		record.rent_rounds_elapsed++
		var/list/status = get_property_payment_status(record)
		if(!status)
			record.rent_rounds_elapsed = old_rounds
			continue
		record.delinquent_rounds = status["delinquent_rounds"]
		record.update_automatic_eviction(status)
		if(!write_property_record(record))
			record.rent_rounds_elapsed = old_rounds
			record.delinquent_rounds = old_delinquency
			record.automatic_eviction = old_automatic_eviction
			log_world("EXPERIMENTAL HOUSING: Could not advance the rent clock for '[property_id]'.")
			continue
		advanced++
		var/client/holder = GLOB.directory[record.holder_id]
		if(record.automatic_eviction && record.automatic_eviction != old_automatic_eviction)
			log_game("EXPERIMENTAL HOUSING: Automatic eviction notice for '[property_id]' ([record.holder_id]); grace expires at payment round [record.automatic_eviction["execute_after"]].")
			if(holder)
				to_chat(holder, span_warning("The registry has issued an eviction notice for [property_id]. Pay the arrears within [EXP_HOUSING_EVICTION_GRACE_ROUNDS] payment rounds."))
		if(can_execute_automatic_eviction(record, status))
			var/holder_id = record.holder_id
			if(clear_property_holder(property_id))
				log_game("EXPERIMENTAL HOUSING: Automatically repossessed '[property_id]' from [holder_id] after delinquency and grace.")
				if(holder)
					to_chat(holder, span_warning("The registry has repossessed [property_id] for unpaid dues. Your keys and household access have been revoked."))
			else
				log_world("EXPERIMENTAL HOUSING: Could not automatically repossess '[property_id]'; will retry next completed payment round.")
	log_world("EXPERIMENTAL HOUSING: Advanced the payment clock for [advanced] properties.")
