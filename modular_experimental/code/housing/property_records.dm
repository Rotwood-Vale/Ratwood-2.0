/datum/experimental_property_record
	var/property_id
	var/property_type = EXP_PROPERTY_TYPE_APARTMENT

	var/holder_id = null
	var/holder_name = null
	var/tenure_type = EXP_PROPERTY_TENURE_VACANT
	var/active_lease_id
	var/active_mortgage_id
	var/completed_mortgage_id
	var/mortgage_down = 0
	var/mortgage_principal = 0
	var/mortgage_installment = 0
	var/owned_purchase_price = 0
	// Periods already assessed at the old 1% land tax rate.
	var/land_tax_legacy_periods = 0
	var/list/automatic_eviction

	var/rent_amount = 0
	var/rent_interval_rounds = EXP_HOUSING_RENT_INTERVAL_ROUNDS
	var/rent_rounds_elapsed = 0
	var/lease_started_this_round = FALSE
	var/delinquent_rounds = 0
	var/max_delinquent_rounds = 2

	var/lock_id
	var/lock_revision = 0
	// Access changes are not changes of tenure; financial accounts keep lock_revision.
	var/access_revision = 0
	var/list/household_members = list()


/datum/experimental_property_record/New(
	new_property_id,
	new_property_type = EXP_PROPERTY_TYPE_APARTMENT,
	new_rent_amount = 0,
	new_max_delinquent_rounds = 2
)
	property_id = new_property_id
	property_type = new_property_type
	rent_amount = max(0, round(new_rent_amount))
	max_delinquent_rounds = max(1, round(new_max_delinquent_rounds))
	lock_id = experimental_property_make_lock_id(property_id)


/proc/experimental_property_make_lock_id(property_id)
	if(!istext(property_id) || !length(property_id))
		return null

	var/clean_id = sanitize_filename(property_id)

	if(!length(clean_id))
		return null

	return "housing_[experimental_housing_scope()]_[clean_id]"


/proc/experimental_property_get_record_path(property_id)
	if(!istext(property_id) || !length(property_id))
		return null

	var/clean_id = sanitize_filename(property_id)

	if(!length(clean_id))
		return null

	return experimental_housing_scoped_path(EXP_HOUSING_PROPERTY_RECORD_DIRECTORY, "[clean_id].json")


/datum/experimental_property_record/proc/to_list()
	return list(
		"version" = EXP_HOUSING_PROPERTY_RECORD_VERSION,
		"property_id" = property_id,
		"property_type" = property_type,
		"holder_id" = holder_id,
		"holder_name" = holder_name,
		"tenure_type" = tenure_type,
		"active_lease_id" = active_lease_id,
		"active_mortgage_id" = active_mortgage_id,
		"completed_mortgage_id" = completed_mortgage_id,
		"mortgage_down" = mortgage_down,
		"mortgage_principal" = mortgage_principal,
		"mortgage_installment" = mortgage_installment,
		"owned_purchase_price" = owned_purchase_price,
		"land_tax_legacy_periods" = land_tax_legacy_periods,
		"automatic_eviction" = automatic_eviction,
		"rent_amount" = rent_amount,
		"rent_interval_rounds" = rent_interval_rounds,
		"rent_rounds_elapsed" = rent_rounds_elapsed,
		"delinquent_rounds" = delinquent_rounds,
		"max_delinquent_rounds" = max_delinquent_rounds,
		"lock_revision" = lock_revision,
		"access_revision" = access_revision,
		"household_members" = household_members,
		"lock_id" = lock_id,
		"retainer_contracts" = retainer_contracts
	)

/datum/controller/subsystem/housing/proc/get_property_record(property_id)
	if(!istext(property_id) || !length(property_id))
		return null
	return blocked_property_saves[property_id] ? null : property_records[property_id]



/datum/controller/subsystem/housing/proc/normalize_property_holder_id(holder_id)
	if(!istext(holder_id) || !length(holder_id))
		return null

	var/normalized_id = ckey(holder_id)

	if(!length(normalized_id))
		return null

	return normalized_id


/datum/controller/subsystem/housing/proc/assign_property_holder(
	property_id,
	holder_id,
	holder_name,
	tenure_type = EXP_PROPERTY_TENURE_RENTED,
	mob/actor = null,
	lease_id = null,
	lease_rent = null,
	mortgage_id = null,
	mortgage_down = 0,
	mortgage_principal = 0,
	mortgage_installment = 0
)
	var/datum/experimental_property_record/record = get_property_record(property_id)

	if(!record)
		return FALSE

	if(record.tenure_type != EXP_PROPERTY_TENURE_VACANT || record.holder_id)
		return FALSE

	if(!(tenure_type in list(EXP_PROPERTY_TENURE_RENTED, EXP_PROPERTY_TENURE_OWNED, EXP_PROPERTY_TENURE_MORTGAGED)))
		return FALSE

	var/normalized_holder_id = normalize_property_holder_id(holder_id)

	if(!can_acquire_property(normalized_holder_id))
		return FALSE

	if(!istext(holder_name) || !length(holder_name))
		return FALSE

	if(lease_id && (tenure_type != EXP_PROPERTY_TENURE_RENTED || !istext(lease_id) || !isnum(lease_rent) || lease_rent <= 0 || lease_rent != round(lease_rent)))
		return FALSE


	if(tenure_type == EXP_PROPERTY_TENURE_MORTGAGED)
		if(!istext(mortgage_id) || !length(mortgage_id) || lease_id || !experimental_valid_purchase_terms(mortgage_down, mortgage_principal, mortgage_installment))
			return FALSE
	else if(mortgage_id)
		return FALSE

	var/old_holder_id = record.holder_id
	var/old_holder_name = record.holder_name
	var/old_tenure_type = record.tenure_type
	var/old_delinquent_rounds = record.delinquent_rounds
	var/old_lease_id = record.active_lease_id
	var/old_mortgage_id = record.active_mortgage_id
	var/old_completed_mortgage_id = record.completed_mortgage_id
	var/old_mortgage_down = record.mortgage_down
	var/old_mortgage_principal = record.mortgage_principal
	var/old_mortgage_installment = record.mortgage_installment
	var/old_purchase_price = record.owned_purchase_price
	var/old_legacy_periods = record.land_tax_legacy_periods
	var/list/old_automatic_eviction = record.automatic_eviction
	var/old_rent = record.rent_amount
	var/old_rent_interval = record.rent_interval_rounds
	var/old_rent_rounds = record.rent_rounds_elapsed
	var/old_lease_started = record.lease_started_this_round

	record.holder_id = normalized_holder_id
	record.holder_name = holder_name
	record.tenure_type = tenure_type
	record.delinquent_rounds = 0
	record.active_lease_id = lease_id
	record.active_mortgage_id = mortgage_id
	record.completed_mortgage_id = null
	record.mortgage_down = mortgage_down
	record.mortgage_principal = mortgage_principal
	record.mortgage_installment = mortgage_installment
	record.land_tax_legacy_periods = 0
	record.automatic_eviction = null
	record.owned_purchase_price = tenure_type == EXP_PROPERTY_TENURE_OWNED ? experimental_housing_minimum_purchase_price(record.property_type) : 0
	record.rent_interval_rounds = EXP_HOUSING_RENT_INTERVAL_ROUNDS
	record.rent_rounds_elapsed = 0
	record.lease_started_this_round = !!(lease_id || mortgage_id || tenure_type == EXP_PROPERTY_TENURE_OWNED)
	if(lease_id)
		record.rent_amount = lease_rent

	if(!write_property_record(record))
		record.holder_id = old_holder_id
		record.holder_name = old_holder_name
		record.tenure_type = old_tenure_type
		record.delinquent_rounds = old_delinquent_rounds
		record.active_lease_id = old_lease_id
		record.active_mortgage_id = old_mortgage_id
		record.completed_mortgage_id = old_completed_mortgage_id
		record.mortgage_down = old_mortgage_down
		record.mortgage_principal = old_mortgage_principal
		record.mortgage_installment = old_mortgage_installment
		record.owned_purchase_price = old_purchase_price
		record.land_tax_legacy_periods = old_legacy_periods
		record.automatic_eviction = old_automatic_eviction
		record.rent_amount = old_rent
		record.rent_interval_rounds = old_rent_interval
		record.rent_rounds_elapsed = old_rent_rounds
		record.lease_started_this_round = old_lease_started

		return FALSE

	var/actor_name = actor ? key_name(actor) : "SYSTEM"

	log_game(
		"EXPERIMENTAL HOUSING: [actor_name] assigned property '[property_id]' to [holder_name] ([normalized_holder_id]) as '[tenure_type]'."
	)

	return TRUE


/datum/controller/subsystem/housing/proc/assign_property_holder_from_mob(
	property_id,
	mob/living/holder,
	tenure_type = EXP_PROPERTY_TENURE_RENTED,
	mob/actor = null
)
	if(!holder?.client)
		return FALSE

	return assign_property_holder(
		property_id,
		holder.client.ckey,
		holder.real_name,
		tenure_type,
		actor
	)


/datum/controller/subsystem/housing/proc/clear_property_holder(
	property_id,
	mob/actor = null,
	eviction_notice_id = null,
	voluntary_surrender = FALSE
)
	var/datum/experimental_property_record/record = get_property_record(property_id)

	if(!record)
		return FALSE

	if(record.tenure_type == EXP_PROPERTY_TENURE_VACANT && !record.holder_id)
		return !eviction_notice_id

	// Staff clears remain possible. IC repossession requires a current, executable notice.
	if(voluntary_surrender)
		if(!actor?.client || record.holder_id != actor.client.ckey || SSticker.current_state != GAME_STATE_PLAYING || rent_round_closed)
			return FALSE
	else if(experimental_housing_is_landwarden(actor) || experimental_housing_document_official(actor))
		if(!can_execute_property_eviction(get_housing_document(eviction_notice_id), record))
			to_chat(actor, span_warning("A valid eviction notice and expired grace period are required."))
			return FALSE

	var/old_holder_id = record.holder_id
	var/old_holder_name = record.holder_name
	var/old_tenure_type = record.tenure_type
	var/old_delinquent_rounds = record.delinquent_rounds
	var/old_lease_id = record.active_lease_id
	var/old_mortgage_id = record.active_mortgage_id
	var/old_completed_mortgage_id = record.completed_mortgage_id
	var/old_mortgage_down = record.mortgage_down
	var/old_mortgage_principal = record.mortgage_principal
	var/old_mortgage_installment = record.mortgage_installment
	var/old_purchase_price = record.owned_purchase_price
	var/old_legacy_periods = record.land_tax_legacy_periods
	var/list/old_automatic_eviction = record.automatic_eviction
	var/old_rent = record.rent_amount
	var/old_rent_interval = record.rent_interval_rounds
	var/old_rent_rounds = record.rent_rounds_elapsed
	var/old_lease_started = record.lease_started_this_round

	var/old_lock_id = record.lock_id
	var/old_lock_revision = record.lock_revision
	var/list/old_retainers = record.retainer_contracts
	var/list/old_members = record.household_members
	var/old_access_revision = record.access_revision

	record.retainer_contracts = list()
	record.household_members = list()
	record.access_revision = 0
	record.holder_id = null
	record.holder_name = null
	record.tenure_type = EXP_PROPERTY_TENURE_VACANT
	record.delinquent_rounds = 0
	record.active_lease_id = null
	record.active_mortgage_id = null
	record.completed_mortgage_id = null
	record.mortgage_down = 0
	record.mortgage_principal = 0
	record.mortgage_installment = 0
	record.owned_purchase_price = 0
	record.land_tax_legacy_periods = 0
	record.automatic_eviction = null
	record.lock_revision++
	record.lock_id = "[experimental_property_make_lock_id(property_id)]_r[record.lock_revision]"
	record.rent_interval_rounds = EXP_HOUSING_RENT_INTERVAL_ROUNDS
	record.rent_rounds_elapsed = 0
	record.lease_started_this_round = FALSE
	if(old_lease_id || old_mortgage_id || old_tenure_type == EXP_PROPERTY_TENURE_OWNED)
		var/list/definition = property_definitions[property_id]
		if(definition)
			record.rent_amount = definition["rent_amount"]

	if(!write_property_record(record))
		record.holder_id = old_holder_id
		record.holder_name = old_holder_name
		record.tenure_type = old_tenure_type
		record.delinquent_rounds = old_delinquent_rounds
		record.active_lease_id = old_lease_id
		record.active_mortgage_id = old_mortgage_id
		record.completed_mortgage_id = old_completed_mortgage_id
		record.mortgage_down = old_mortgage_down
		record.mortgage_principal = old_mortgage_principal
		record.mortgage_installment = old_mortgage_installment
		record.owned_purchase_price = old_purchase_price
		record.land_tax_legacy_periods = old_legacy_periods
		record.automatic_eviction = old_automatic_eviction
		record.rent_amount = old_rent
		record.rent_interval_rounds = old_rent_interval
		record.rent_rounds_elapsed = old_rent_rounds
		record.lease_started_this_round = old_lease_started
		record.lock_revision = old_lock_revision
		record.lock_id = old_lock_id
		record.retainer_contracts = old_retainers
		record.household_members = old_members
		record.access_revision = old_access_revision

		return FALSE

	for(var/contract_id in old_retainers)
		retire_live_retainer(contract_id)
	refresh_property_locks(property_id)
	var/actor_name = actor ? key_name(actor) : "SYSTEM"

	log_game(
		"EXPERIMENTAL HOUSING: [actor_name] [voluntary_surrender ? "accepted voluntary surrender of" : "cleared"] holder [old_holder_name] ([old_holder_id]) from property '[property_id]'."
	)

	return TRUE


/datum/controller/subsystem/housing/proc/is_property_holder(
	property_id,
	holder_id
)
	var/datum/experimental_property_record/record = get_property_record(property_id)

	if(!record?.holder_id)
		return FALSE

	var/normalized_holder_id = normalize_property_holder_id(holder_id)

	if(!normalized_holder_id)
		return FALSE

	return record.holder_id == normalized_holder_id


/datum/controller/subsystem/housing/proc/get_properties_for_holder(holder_id)
	var/normalized_holder_id = normalize_property_holder_id(holder_id)

	if(!normalized_holder_id)
		return list()

	var/list/results = list()

	for(var/property_id in property_records)
		var/datum/experimental_property_record/record = property_records[property_id]

		if(!record)
			continue

		if(record.holder_id != normalized_holder_id)
			continue

		results[property_id] = record

	return results

// This registry is already scoped to a single map. Membership does not count
// as ownership, but all reserved purchases, leases and quarantined records do.
/datum/controller/subsystem/housing/proc/can_acquire_property(holder_id)
	var/account = normalize_property_holder_id(holder_id)
	return account && !length(get_properties_for_holder(account))

/datum/controller/subsystem/housing/proc/create_property_record(property_id)
	if(blocked_property_saves[property_id])
		return null
	if(property_records[property_id])
		return property_records[property_id]

	var/list/definition = property_definitions[property_id]

	if(!definition)
		log_mapping("Experimental housing property '[property_id]' has no property definition.")
		return null

	var/datum/experimental_property_record/record = new(
		property_id,
		definition["property_type"],
		definition["rent_amount"],
		definition["max_delinquent_rounds"]
	)

	property_records[property_id] = record

	return record


/datum/controller/subsystem/housing/proc/write_property_record(datum/experimental_property_record/record)
	if(!record?.property_id || blocked_property_saves[record.property_id])
		return FALSE

	var/save_path = experimental_property_get_record_path(record.property_id)

	if(!save_path)
		return FALSE

	var/json_text = json_encode(record.to_list())

	if(!length(json_text))
		return FALSE

	var/temp_path = "[save_path].tmp"

	if(fexists(temp_path))
		fdel(temp_path)

	if(!text2file(json_text, temp_path))
		return FALSE

	var/verify_text = file2text(temp_path)

	if(!length(verify_text) || !islist(safe_json_decode(verify_text)))
		fdel(temp_path)
		return FALSE

	// Keep the previous record until the replacement has been copied successfully.
	var/backup_path = "[save_path].backup.tmp"
	if(fexists(save_path))
		if(fexists(backup_path) && !fdel(backup_path))
			fdel(temp_path)
			return FALSE
		if(!fcopy(save_path, backup_path))
			fdel(temp_path)
			return FALSE
		if(!fdel(save_path))
			fdel(temp_path)
			return FALSE

	if(!fcopy(temp_path, save_path) || file2text(save_path) != verify_text)
		if(fexists(save_path))
			fdel(save_path)
		if(fexists(backup_path) && !fcopy(backup_path, save_path))
			log_world("EXPERIMENTAL HOUSING: Could not restore '[record.property_id]' from backup.")
		fdel(temp_path)
		return FALSE

	fdel(temp_path)
	if(fexists(backup_path))
		fdel(backup_path)
	return TRUE


/datum/controller/subsystem/housing/proc/load_property_record(property_id, save_path = null)
	if(!save_path)
		save_path = experimental_property_get_record_path(property_id)

	if(!save_path || !fexists(save_path))
		return null

	var/raw_text = file2text(save_path)

	if(!length(raw_text))
		return null

	var/list/data = safe_json_decode(raw_text)

	if(!islist(data))
		return null

	if(data["version"] != EXP_HOUSING_PROPERTY_RECORD_VERSION)
		log_world("EXPERIMENTAL HOUSING: Property record '[property_id]' has an unsupported version.")
		return null

	if(data["property_id"] != property_id)
		log_world("EXPERIMENTAL HOUSING: Property record '[property_id]' has a mismatched property_id.")
		return null

	var/property_type = data["property_type"]

	if(!(property_type in list(
		EXP_PROPERTY_TYPE_APARTMENT,
		EXP_PROPERTY_TYPE_HOME,
		EXP_PROPERTY_TYPE_MANSION
	)))
		return null

	var/tenure_type = data["tenure_type"]

	if(!(tenure_type in list(
		EXP_PROPERTY_TENURE_VACANT,
		EXP_PROPERTY_TENURE_RENTED,
		EXP_PROPERTY_TENURE_OWNED,
		EXP_PROPERTY_TENURE_MORTGAGED
	)))
		return null

	var/datum/experimental_property_record/record = new(
		property_id,
		property_type,
		data["rent_amount"],
		data["max_delinquent_rounds"]
	)

	record.holder_id = data["holder_id"]
	record.holder_name = data["holder_name"]
	record.tenure_type = tenure_type
	record.delinquent_rounds = max(0, round(data["delinquent_rounds"]))
	if(tenure_type == EXP_PROPERTY_TENURE_RENTED && istext(data["active_lease_id"]))
		record.active_lease_id = data["active_lease_id"]
		// Existing signed weekly leases retain their original terms.
		record.rent_interval_rounds = 1
	if(tenure_type == EXP_PROPERTY_TENURE_MORTGAGED)
		if(!istext(data["active_mortgage_id"]) || !length(data["active_mortgage_id"]) || !experimental_valid_purchase_terms(data["mortgage_down"], data["mortgage_principal"], data["mortgage_installment"]))
			qdel(record)
			return null
		record.active_mortgage_id = data["active_mortgage_id"]
		record.mortgage_down = data["mortgage_down"]
		record.mortgage_principal = data["mortgage_principal"]
		record.mortgage_installment = data["mortgage_installment"]
	if(tenure_type == EXP_PROPERTY_TENURE_OWNED && istext(data["completed_mortgage_id"]))
		record.completed_mortgage_id = data["completed_mortgage_id"]
	if(tenure_type == EXP_PROPERTY_TENURE_OWNED && isnum(data["owned_purchase_price"]))
		record.owned_purchase_price = max(0, round(data["owned_purchase_price"]))
	if(tenure_type == EXP_PROPERTY_TENURE_RENTED && (data["rent_interval_rounds"] in list(1, EXP_HOUSING_RENT_INTERVAL_ROUNDS)))
		record.rent_interval_rounds = data["rent_interval_rounds"]
	if((record.active_lease_id || record.active_mortgage_id || tenure_type == EXP_PROPERTY_TENURE_OWNED) && isnum(data["rent_rounds_elapsed"]))
		record.rent_rounds_elapsed = max(0, floor(data["rent_rounds_elapsed"]))

	if(tenure_type == EXP_PROPERTY_TENURE_OWNED)
		var/elapsed_periods = floor(record.rent_rounds_elapsed / record.rent_interval_rounds)
		// Old saves have no rate boundary: only future assessments use 2%.
		record.land_tax_legacy_periods = isnum(data["land_tax_legacy_periods"]) ? clamp(floor(data["land_tax_legacy_periods"]), 0, elapsed_periods) : elapsed_periods
	var/list/eviction = data["automatic_eviction"]
	if(record.holder_id && islist(eviction) && isnum(eviction["execute_after"]) && eviction["execute_after"] >= EXP_HOUSING_EVICTION_GRACE_ROUNDS && isnum(eviction["cure_total"]) && eviction["cure_total"] > 0)
		record.automatic_eviction = list("execute_after" = eviction["execute_after"], "cure_total" = eviction["cure_total"])

	if(isnum(data["lock_revision"]))
		record.lock_revision = max(0, floor(data["lock_revision"]))
	// Derive the lock from this map, even for an imported legacy record.
	if(record.lock_revision)
		record.lock_id = "[record.lock_id]_r[record.lock_revision]"

	if(isnum(data["access_revision"]))
		record.access_revision = max(0, floor(data["access_revision"]))
	if(record.access_revision)
		record.lock_id = "[record.lock_id]_a[record.access_revision]"
	var/list/members = data["household_members"]
	if(record.holder_id && tenure_type != EXP_PROPERTY_TENURE_VACANT && islist(members))
		for(var/member_id in members)
			if(istext(member_id) && member_id == ckey(member_id) && member_id != record.holder_id && istext(members[member_id]) && length(members[member_id]))
				record.household_members[member_id] = members[member_id]
	if(!read_retainer_contracts(record, data["retainer_contracts"]))
		qdel(record)
		return null
	property_records[property_id] = record

	return record


/datum/controller/subsystem/housing/proc/load_property_records()
	var/loaded = 0
	var/created = 0

	for(var/property_id in property_turfs)
		CHECK_TICK

		if(blocked_property_saves[property_id])
			continue
		var/save_path = experimental_property_get_record_path(property_id)
		if(!save_path)
			blocked_property_saves[property_id] = TRUE
			continue
		var/backup_path = "[save_path].backup.tmp"
		if(fexists(save_path))
			if(load_property_record(property_id))
				loaded++
				if(fexists(backup_path))
					fdel(backup_path)
			else
				// Never overwrite a record that may contain recoverable newer data.
				blocked_property_saves[property_id] = TRUE
				log_world("EXPERIMENTAL HOUSING: Invalid property record '[property_id]'. Estate disabled; original and backup preserved.")
			continue

		// Recover an interrupted replacement only if the primary is absent.
		if(fexists(backup_path))
			if(load_property_record(property_id, backup_path) && fcopy(backup_path, save_path) && file2text(save_path) == file2text(backup_path))
				fdel(backup_path)
				loaded++
				log_world("EXPERIMENTAL HOUSING: Restored property record '[property_id]' from backup.")
			else
				blocked_property_saves[property_id] = TRUE
				log_world("EXPERIMENTAL HOUSING: Failed to recover property record '[property_id]'. Estate disabled.")
			continue

		var/datum/experimental_property_record/record = create_property_record(property_id)
		if(record && write_property_record(record))
			created++
		else
			blocked_property_saves[property_id] = TRUE

	log_world("EXPERIMENTAL HOUSING: Loaded [loaded] property record\s and created [created] new record\s.")


/datum/controller/subsystem/housing/proc/save_property_records()
	var/saved = 0

	for(var/property_id in property_records)
		CHECK_TICK

		var/datum/experimental_property_record/record = property_records[property_id]

		if(write_property_record(record))
			saved++

	log_world("EXPERIMENTAL HOUSING: Saved [saved] property record\s.")

/proc/experimental_housing_minimum_purchase_price(property_type)
	switch(property_type)
		if(EXP_PROPERTY_TYPE_HOME)
			return 7500
		if(EXP_PROPERTY_TYPE_MANSION)
			return 12500
	return 2500

/proc/experimental_housing_minimum_rent(property_type)
	return round(experimental_housing_minimum_purchase_price(property_type) * 0.05)

/datum/experimental_property_record/proc/get_owned_purchase_price()
	if(owned_purchase_price > 0)
		return owned_purchase_price
	// Existing owners may predate land taxation. Recover the actual price from their agreement.
	if(completed_mortgage_id)
		var/list/agreement = SShousing.get_housing_document(completed_mortgage_id)
		if(islist(agreement))
			var/list/fields = agreement["fields"]
			if(agreement["form"] == "mortgage" && fields["property_id"] == property_id)
				var/price = text2num(fields["down_payment"]) + text2num(fields["principal"])
				if(price > 0)
					return price
	return experimental_housing_minimum_purchase_price(property_type)

/datum/experimental_property_record/proc/get_land_tax_amount()
	return max(1, round(get_owned_purchase_price() * EXP_HOUSING_LAND_TAX_RATE))

/datum/experimental_property_record/proc/get_recurring_payment_amount()
	if(tenure_type == EXP_PROPERTY_TENURE_OWNED)
		return get_land_tax_amount()
	if(tenure_type == EXP_PROPERTY_TENURE_VACANT)
		return max(rent_amount, experimental_housing_minimum_rent(property_type))
	if(has_mortgage_account())
		return mortgage_principal ? mortgage_installment : mortgage_down
	return rent_amount

/datum/experimental_property_record/proc/get_payment_kind()
	if(tenure_type == EXP_PROPERTY_TENURE_OWNED)
		return "Land tax"
	if(has_mortgage_account())
		return mortgage_principal ? "Mortgage" : "Purchase"
	return "Rent"

/datum/experimental_property_record/proc/get_delinquency_limit()
	return tenure_type == EXP_PROPERTY_TENURE_OWNED ? max(6, max_delinquent_rounds) : max_delinquent_rounds

/datum/controller/subsystem/housing/proc/is_household_member(property_id, account)
	var/datum/experimental_property_record/record = get_property_record(property_id)
	if(!record?.holder_id || record.tenure_type == EXP_PROPERTY_TENURE_VACANT || !account)
		return FALSE
	var/normalized = normalize_property_holder_id(account)
	return normalized && (normalized == record.holder_id || !!record.household_members[normalized])

/datum/controller/subsystem/housing/proc/get_accessible_properties(account)
	var/list/results = list()
	for(var/property_id in property_records)
		if(is_household_member(property_id, account))
			results[property_id] = property_records[property_id]
	return results

/datum/controller/subsystem/housing/proc/change_household_member(property_id, account, member_name, mob/living/actor, expected_revision)
	var/datum/experimental_property_record/record = get_property_record(property_id)
	var/member_id = normalize_property_holder_id(account)
	if(!record || !actor?.client || !is_property_holder(property_id, actor.client.ckey) || record.lock_revision != expected_revision || !property_entry_paid(record) || !member_id || member_id == record.holder_id)
		return FALSE
	var/list/old_members = record.household_members.Copy()
	var/old_access_revision = record.access_revision
	var/old_lock_id = record.lock_id
	if(member_name)
		if(!istext(member_name) || record.household_members[member_id])
			return FALSE
		record.household_members[member_id] = member_name
	else
		if(!record.household_members[member_id])
			return FALSE
		record.household_members -= member_id
		record.access_revision++
		// Invalidate all old physical keys without altering contractual identifiers.
		record.lock_id = experimental_property_make_lock_id(property_id)
		if(record.lock_revision)
			record.lock_id = "[record.lock_id]_r[record.lock_revision]"
		record.lock_id = "[record.lock_id]_a[record.access_revision]"
	if(!write_property_record(record))
		record.household_members = old_members
		record.access_revision = old_access_revision
		record.lock_id = old_lock_id
		return FALSE
	if(!member_name)
		refresh_property_locks(property_id)
	log_game("EXPERIMENTAL HOUSING: [key_name(actor)] [member_name ? "added" : "removed"] household member '[member_id]' at '[property_id]'.")
	return TRUE

// Only actual estate construction is restricted. Unregistered land, portable item
// manufacture, ordinary movement and attacks remain governed by their usual rules.
/proc/experimental_housing_can_build(mob/user, turf/T)
	if(!SShousing || !T)
		return TRUE
	var/property_id = SShousing.get_property_id_at_turf(T)
	if(!property_id)
		return TRUE
	if(user?.client && SShousing.is_household_member(property_id, user.client.ckey) && SShousing.property_entry_paid(SShousing.get_property_record(property_id)))
		return TRUE
	to_chat(user, span_warning("Only the registered household may build on this estate."))
	return FALSE
