// A mortgage finances the purchase of a property. No currency is paid out to the borrower.
/proc/experimental_valid_mortgage_terms(down_payment, principal, installment)
	if(!isnum(down_payment) || !isnum(principal) || !isnum(installment))
		return FALSE
	return down_payment > 0 && principal > 0 && installment > 0 && installment <= principal && down_payment + principal <= EXP_HOUSING_MORTGAGE_MAX_AMOUNT && down_payment == round(down_payment) && principal == round(principal) && installment == round(installment)

// A deed uses the purchase ledger with the entire price due before entry, no financed balance.
/proc/experimental_valid_purchase_terms(down_payment, principal, installment)
	if(experimental_valid_mortgage_terms(down_payment, principal, installment))
		return TRUE
	return isnum(down_payment) && down_payment > 0 && down_payment <= EXP_HOUSING_MORTGAGE_MAX_AMOUNT && down_payment == round(down_payment) && isnum(principal) && principal == 0 && isnum(installment) && installment == 0

/datum/experimental_property_record/proc/has_mortgage_account()
	return tenure_type == EXP_PROPERTY_TENURE_MORTGAGED && holder_id && active_mortgage_id && experimental_valid_purchase_terms(mortgage_down, mortgage_principal, mortgage_installment)

/datum/experimental_property_record/proc/get_payment_account_id()
	if(has_rent_account())
		return active_lease_id
	if(has_mortgage_account())
		return active_mortgage_id
	if(has_land_tax_account())
		return get_land_tax_account_id()
	return null

/datum/controller/subsystem/housing/proc/get_property_payment_status(datum/experimental_property_record/record)
	if(record?.has_mortgage_account())
		return get_property_mortgage_status(record)
	return get_property_rent_status(record)

/datum/controller/subsystem/housing/proc/get_property_mortgage_status(datum/experimental_property_record/record)
	if(!record?.has_mortgage_account() || !SStreasury?.housing_fund)
		return null
	var/list/agreement = get_housing_document(record.active_mortgage_id)
	if(!islist(agreement))
		return null
	var/list/fields = agreement["fields"]
	var/list/signatures = agreement["signatures"]
	if(fields["property_id"] != record.property_id)
		return null
	if(agreement["form"] == "deed")
		var/list/buyer = signatures["owner"]
		if(!islist(buyer) || buyer["ckey"] != record.holder_id || text2num(fields["price"]) != record.mortgage_down || record.mortgage_principal || record.mortgage_installment)
			return null
	else if(agreement["form"] == "mortgage")
		var/list/borrower = signatures["borrower"]
		if(!islist(borrower) || borrower["ckey"] != record.holder_id || !experimental_valid_mortgage_terms(record.mortgage_down, record.mortgage_principal, record.mortgage_installment) || text2num(fields["down_payment"]) != record.mortgage_down || text2num(fields["principal"]) != record.mortgage_principal || text2num(fields["repayment"]) != record.mortgage_installment)
			return null
	else
		return null

	var/paid = SStreasury.get_housing_rent_paid(record.active_mortgage_id)
	var/total = record.mortgage_down + record.mortgage_principal
	var/periods = floor(record.rent_rounds_elapsed / EXP_HOUSING_RENT_INTERVAL_ROUNDS)
	var/assessed = record.mortgage_down + min(record.mortgage_principal, periods * record.mortgage_installment)
	var/due = max(0, assessed - paid)
	var/delinquency = 0
	if(due)
		// The initial deposit is required for entry, but has one payment period before default.
		var/oldest_due = EXP_HOUSING_RENT_INTERVAL_ROUNDS
		if(record.mortgage_installment > 0 && paid >= record.mortgage_down)
			oldest_due = (floor((paid - record.mortgage_down) / record.mortgage_installment) + 1) * EXP_HOUSING_RENT_INTERVAL_ROUNDS
		delinquency = max(0, record.rent_rounds_elapsed - oldest_due + 1)
	return list(
		"paid" = paid,
		"total" = total,
		"assessed" = assessed,
		"due" = due,
		"credit" = max(0, paid - assessed),
		"deposit_due" = max(0, record.mortgage_down - paid),
		"remaining" = max(0, total - paid),
		"payable" = max(0, total - paid),
		"next_in" = assessed < total ? EXP_HOUSING_RENT_INTERVAL_ROUNDS - (record.rent_rounds_elapsed % EXP_HOUSING_RENT_INTERVAL_ROUNDS) : 0,
		"delinquent_rounds" = delinquency
	)

/datum/controller/subsystem/housing/proc/can_file_property_mortgage(obj/item/paper/housing_document/document, mob/living/user)
	if(SSticker.current_state != GAME_STATE_PLAYING || !SStreasury?.housing_fund || !SStreasury.find_jawbank_for_fund_id("housing"))
		to_chat(user, span_warning("The Land Registry Jawbank must be available to issue a mortgage."))
		return FALSE
	var/list/values = document.form_values
	var/datum/experimental_property_record/property = get_property_record(values["property_id"])
	if(!property || property.holder_id || property.tenure_type != EXP_PROPERTY_TENURE_VACANT)
		to_chat(user, span_warning("Only vacant property can be sold on mortgage."))
		return FALSE
	if(!experimental_valid_mortgage_terms(text2num(values["down_payment"]), text2num(values["principal"]), text2num(values["repayment"])))
		to_chat(user, span_warning("The deposit, principal and installment must be valid positive amounts."))
		return FALSE
	var/minimum_price = experimental_housing_minimum_purchase_price(property.property_type)
	if(text2num(values["down_payment"]) + text2num(values["principal"]) < minimum_price)
		to_chat(user, span_warning("The minimum purchase price for this property is [minimum_price] mammons."))
		return FALSE
	var/list/borrower = document.form_signatures["borrower"]
	var/list/warden = document.form_signatures["landwarden"]
	if(!islist(borrower) || !islist(warden) || borrower["name"] != values["borrower"] || borrower["ckey"] == warden["ckey"])
		to_chat(user, span_warning("The buyer and Landwarden must both sign the mortgage."))
		return FALSE
	if(!can_acquire_property(borrower["ckey"]))
		to_chat(user, span_warning("The buyer already holds an estate in this registry."))
		return FALSE
	return TRUE

// The payment ledger is committed before the title changes. Retry a failed title save
// from the round-end or key-issue path; never ask for the money twice.
/datum/controller/subsystem/housing/proc/complete_property_mortgage(datum/experimental_property_record/record)
	var/list/status = get_property_mortgage_status(record)
	if(!status || status["remaining"] > 0)
		return FALSE
	var/id = record.active_mortgage_id
	var/down = record.mortgage_down
	var/principal = record.mortgage_principal
	var/installment = record.mortgage_installment
	var/old_rounds = record.rent_rounds_elapsed
	var/old_delinquency = record.delinquent_rounds
	var/old_started = record.lease_started_this_round
	var/old_price = record.owned_purchase_price
	var/list/old_automatic_eviction = record.automatic_eviction
	var/old_legacy_periods = record.land_tax_legacy_periods
	record.tenure_type = EXP_PROPERTY_TENURE_OWNED
	record.active_mortgage_id = null
	record.completed_mortgage_id = id
	record.mortgage_down = 0
	record.mortgage_principal = 0
	record.mortgage_installment = 0
	record.owned_purchase_price = down + principal
	record.land_tax_legacy_periods = 0
	record.automatic_eviction = null
	record.rent_rounds_elapsed = 0
	record.delinquent_rounds = 0
	record.lease_started_this_round = TRUE
	if(!write_property_record(record))
		record.tenure_type = EXP_PROPERTY_TENURE_MORTGAGED
		record.active_mortgage_id = id
		record.completed_mortgage_id = null
		record.mortgage_down = down
		record.mortgage_principal = principal
		record.mortgage_installment = installment
		record.owned_purchase_price = old_price
		record.automatic_eviction = old_automatic_eviction
		record.land_tax_legacy_periods = old_legacy_periods
		record.rent_rounds_elapsed = old_rounds
		record.delinquent_rounds = old_delinquency
		record.lease_started_this_round = old_started
		log_world("EXPERIMENTAL HOUSING: Mortgage '[id]' paid but conveyance could not be saved. Will retry.")
		return FALSE
	log_game("EXPERIMENTAL HOUSING: Mortgage '[id]' paid in full; '[record.property_id]' conveyed to [record.holder_id].")
	return TRUE

/datum/controller/subsystem/housing/proc/property_entry_paid(datum/experimental_property_record/record)
	if(!record?.holder_id || record.tenure_type == EXP_PROPERTY_TENURE_VACANT || blocked_property_saves[record.property_id])
		return FALSE
	if(record.tenure_type != EXP_PROPERTY_TENURE_MORTGAGED)
		return TRUE
	var/list/status = get_property_mortgage_status(record)
	return status && status["deposit_due"] <= 0

// A notice belongs to one agreement and one debt, not merely a property or character name.
// Paying the arrears specified in the notice permanently cures that notice.
/datum/controller/subsystem/housing/proc/is_current_eviction_notice(list/notice, datum/experimental_property_record/record, list/status)
	if(!islist(notice) || notice["form"] != "eviction" || !record?.get_payment_account_id() || !status)
		return FALSE
	var/list/fields = notice["fields"]
	return fields["property_id"] == record.property_id && fields["reference"] == record.get_payment_account_id() && notice["holder_id"] == record.holder_id && isnum(notice["cure_total"]) && isnum(notice["execute_after"]) && status["paid"] < notice["cure_total"] && status["due"] > 0

/datum/controller/subsystem/housing/proc/get_active_eviction_notice(datum/experimental_property_record/record)
	var/list/status = get_property_payment_status(record)
	if(!status || !status["due"])
		return null
	for(var/document_id in housing_documents)
		var/list/notice = housing_documents[document_id]
		if(is_current_eviction_notice(notice, record, status))
			return notice
	return null

/datum/controller/subsystem/housing/proc/can_file_property_eviction(obj/item/paper/housing_document/document, mob/living/user)
	if(SSticker.current_state != GAME_STATE_PLAYING)
		return FALSE
	var/list/fields = document.form_values
	var/datum/experimental_property_record/property = get_property_record(fields["property_id"])
	var/list/status = get_property_payment_status(property)
	if(!property || !status || fields["reference"] != property.get_payment_account_id() || fields["tenant"] != property.holder_name || fields["deadline"] != EXP_HOUSING_EVICTION_DEADLINE)
		to_chat(user, span_warning("That agreement is no longer active."))
		return FALSE
	if(!status["due"] || status["delinquent_rounds"] < property.get_delinquency_limit())
		to_chat(user, span_warning("This account has not reached the required delinquency."))
		return FALSE
	if(is_property_eviction_protected(property.property_id) || get_active_eviction_notice(property))
		to_chat(user, span_warning("A protected tenancy or an outstanding notice cannot receive another eviction order."))
		return FALSE
	return TRUE

/datum/controller/subsystem/housing/proc/can_execute_property_eviction(list/notice, datum/experimental_property_record/property)
	var/list/status = get_property_payment_status(property)
	return is_current_eviction_notice(notice, property, status) && property.rent_rounds_elapsed >= notice["execute_after"] && status["delinquent_rounds"] >= property.get_delinquency_limit() && !is_property_eviction_protected(property.property_id)

/datum/controller/subsystem/housing/proc/get_eviction_notice_text(datum/experimental_property_record/property)
	var/list/status = get_property_payment_status(property)
	if(!status)
		return null
	var/list/notice = get_active_eviction_notice(property)
	if(notice)
		return "Eviction notice [notice["id"]]: pay [max(0, notice["cure_total"] - status["paid"])]m to cure; [max(0, notice["execute_after"] - property.rent_rounds_elapsed)] payment rounds of grace remain. Remove belongings before repossession."
	if(property.automatic_eviction_pending(status))
		var/list/automatic = property.automatic_eviction
		return "Automatic eviction notice: pay [max(0, automatic["cure_total"] - status["paid"])]m to cure; [max(0, automatic["execute_after"] - property.rent_rounds_elapsed)] payment rounds of grace remain. Remove belongings before repossession."
	return null
