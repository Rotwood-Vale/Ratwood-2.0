// Public machine. It has no balance of its own; rent is credited directly to the registry Jawbank.
/obj/structure/roguemachine/experimental_housing_counter
	name = "RENTCLERK"
	desc = "A clerk of brass and parchment. Insert mammons to pay rent, mortgages, retainers or blueprint installments, or touch its face to enquire at the Land Registry."
	icon = 'icons/roguetown/misc/machines.dmi'
	icon_state = "copperface"
	density = TRUE
	layer = BELOW_OBJ_LAYER
	blade_dulling = DULLING_BASH

/obj/structure/roguemachine/experimental_housing_counter/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Use mammons on the Rentclerk to pay rent, land tax, purchase payments, mortgage installments, agreed retainer wages or blueprint installments. Touch it to inspect your tenancy, request a key, surrender your tenancy or print a form. Submit signed applications and leave requests by using the form on it.")

/obj/structure/roguemachine/experimental_housing_counter/proc/can_use_counter(mob/living/user)
	return !QDELETED(src) && ishuman(user) && user.client && user.canUseTopic(src, BE_CLOSE) && SSticker.current_state == GAME_STATE_PLAYING

/obj/structure/roguemachine/experimental_housing_counter/attack_hand(mob/living/user)
	. = ..()
	if(. || !can_use_counter(user))
		return
	user.changeNext_move(CLICK_CD_INTENTCAP)
	var/choice = input(user, "LAND REGISTRY\nInsert mammons directly to pay housing dues.", name) as null|anything in list("My properties", "Vacant properties", "Replacement key", "Manage household", "Surrender property", "Blueprint orders", "Print housing application", "Print leave request")
	if(!choice || !can_use_counter(user))
		return
	switch(choice)
		if("My properties")
			show_tenancies(user)
		if("Blueprint orders")
			show_blueprint_orders(user)
		if("Vacant properties")
			show_vacancies(user)
		if("Manage household")
			manage_household(user)
		if("Surrender property")
			surrender_property(user)
		if("Replacement key")
			var/list/properties = SShousing.get_accessible_properties(user.ckey)
			if(!length(properties))
				to_chat(user, span_notice("No property is registered to me."))
				return
			var/list/options = list()
			for(var/owned_id in properties)
				options += owned_id
			var/property_id = input(user, "Which property requires a key?", name) as null|anything in options
			if(!property_id || !can_use_counter(user))
				return
			if(!SShousing.issue_property_key(property_id, user))
				to_chat(user, span_warning("The clerk could not issue a key."))
		if("Print housing application")
			print_request(user, "application")
		if("Print leave request")
			print_request(user, "leave_request")

/obj/structure/roguemachine/experimental_housing_counter/attackby(obj/item/I, mob/living/user, params)
	if(istype(I, /obj/item/roguecoin))
		if(can_use_counter(user))
			var/list/options = SShousing.retainer_payment_options(user)
			var/list/destinations = list("Housing dues")
			if(length(options))
				destinations += "Retainer wages"
			if(length(SShousing.blueprint_payment_options(user)))
				destinations += "Blueprint installments"
			var/choice = "Housing dues"
			if(length(destinations) > 1)
				choice = input(user, "Where should these mammons go?", name) as null|anything in destinations
			if(!can_use_counter(user) || QDELETED(I) || !user.is_holding(I))
				return
			if(choice == "Housing dues")
				SShousing.accept_rent_coins(src, I, user, TRUE)
			else if(choice == "Blueprint installments")
				SShousing.accept_blueprint_coins(src, I, user)
			else if(choice == "Retainer wages")
				var/selection = input(user, "Pay which retainer?", name) as null|anything in options
				if(!selection || !can_use_counter(user) || QDELETED(I) || !user.is_holding(I))
					return
				var/list/account = options[selection]
				if(islist(account))
					SShousing.pay_retainer_wages(account["property"], account["contract"], I, user)
		return
	if(!istype(I, /obj/item/paper/housing_document))
		return ..()
	var/obj/item/paper/housing_document/document = I
	if(!can_use_counter(user) || !user.is_holding(document))
		return
	if(!(document.form_id in list("application", "leave_request")))
		to_chat(user, span_warning("Only applications and requests for leave may be submitted here."))
		return
	if(document.archive_id || document.mailer || document.trapped || (document.resistance_flags & ON_FIRE))
		to_chat(user, span_warning("This document cannot be submitted."))
		return
	var/document_id = SShousing.file_housing_document(document, user)
	if(!document_id)
		to_chat(user, span_warning("The clerk could not accept this document."))
		return
	to_chat(user, span_notice("Request [document_id] filed for the Landwarden. It has not been approved."))

/obj/structure/roguemachine/experimental_housing_counter/proc/print_request(mob/living/user, form_id)
	if(!(form_id in list("application", "leave_request")) || !can_use_counter(user))
		return
	var/obj/item/paper/housing_document/document = new(get_turf(src))
	if(!document.set_form(form_id))
		qdel(document)
		return
	user.put_in_hands(document)
	to_chat(user, span_notice("Fill and sign the form, then submit it to the clerk."))

/obj/structure/roguemachine/experimental_housing_counter/proc/show_vacancies(mob/living/user)
	var/list/rows = list()
	for(var/property_id in SShousing.property_records)
		var/datum/experimental_property_record/property = SShousing.get_property_record(property_id)
		if(property?.tenure_type != EXP_PROPERTY_TENURE_VACANT || property.holder_id)
			continue
		rows += "[property_id] - [property.property_type] ([property.get_recurring_payment_amount()]m rent per three rounds; [experimental_housing_minimum_purchase_price(property.property_type)]m minimum purchase)"
	if(!length(rows))
		to_chat(user, span_notice("No vacant properties are listed."))
		return
	to_chat(user, span_notice("VACANT PROPERTIES"))
	for(var/row in rows)
		to_chat(user, span_notice(row))

/obj/structure/roguemachine/experimental_housing_counter/proc/show_tenancies(mob/living/user)
	var/list/properties = SShousing.get_properties_for_holder(user.ckey)
	if(!length(properties))
		to_chat(user, span_notice("No property is registered to me."))
		return
	for(var/property_id in properties)
		var/datum/experimental_property_record/property = properties[property_id]
		to_chat(user, span_notice("[property_id] - [property.tenure_type]"))
		var/list/rent = SShousing.get_property_rent_status(property)
		if(rent)
			to_chat(user, span_notice("[property.get_payment_kind()]: [property.get_recurring_payment_amount()]m per [property.rent_interval_rounds] rounds. Arrears: [rent["due"]]m. Prepaid: [rent["credit"]]m. Next payment in [rent["next_in"]] rounds. Prepayment: [EXP_HOUSING_MAX_PREPAID_ROUNDS] rounds maximum. Can pay now: [rent["payable"]]m."))
		var/list/mortgage = SShousing.get_property_mortgage_status(property)
		if(mortgage)
			to_chat(user, span_notice("[property.get_payment_kind()]: [mortgage["paid"]]m paid of [mortgage["total"]]m. Deposit outstanding: [mortgage["deposit_due"]]m. Due now: [mortgage["due"]]m. Remaining: [mortgage["remaining"]]m."))
			if(property.mortgage_principal)
				to_chat(user, span_notice("Installment: [property.mortgage_installment]m every three rounds."))
			if(mortgage["deposit_due"] > 0)
				to_chat(user, span_notice("Keys may be requested after the [property.mortgage_principal ? "full deposit" : "full purchase price"] is paid."))
			if(!mortgage["remaining"])
				SShousing.complete_property_mortgage(property)
		for(var/contract_id in property.retainer_contracts)
			var/list/contract = property.retainer_contracts[contract_id]
			to_chat(user, span_notice("[contract["name"]]: [SShousing.retainer_wage_summary(contract_id, contract)]"))
		var/notice = SShousing.get_eviction_notice_text(property)
		if(notice)
			to_chat(user, span_warning(notice))
		var/list/leave = SShousing.get_active_property_leave(property_id)
		if(leave)
			to_chat(user, span_notice("Leave approved until [time2text(leave["expires_at"], "YYYY-MM-DD hh:mm")] (real date)."))
		else
			var/list/request = SShousing.get_latest_leave_request(property)
			if(SShousing.is_reviewable_leave_request(request))
				to_chat(user, span_notice("Leave request [request["id"]] awaiting approval. [SShousing.is_property_on_pending_leave(property_id) ? "Temporary protection in effect." : "Temporary protection has expired."]"))

/obj/structure/roguemachine/experimental_housing_counter/proc/surrender_property(mob/living/user)
	var/list/properties = SShousing.get_properties_for_holder(user.ckey)
	var/list/options = list()
	for(var/property_id in properties)
		var/datum/experimental_property_record/property = SShousing.get_property_record(property_id)
		if(property?.holder_id == user.ckey)
			options[property_id] = property.lock_revision
	if(!length(options))
		to_chat(user, span_notice("No property is registered to me."))
		return
	var/account = user.ckey
	var/property_id = input(user, "Which property do you wish to surrender?", name) as null|anything in options
	if(!property_id || !can_use_counter(user) || user.ckey != account)
		return
	if(alert(user, "Permanently surrender [property_id]? All payments are forfeited; belongings stay on the estate, keys and household access are revoked, and retainers are dismissed. Remove your belongings first. This cannot be undone.", "Surrender property", "Surrender", "Cancel") != "Surrender")
		return
	if(!can_use_counter(user) || user.ckey != account)
		return
	var/datum/experimental_property_record/property = SShousing.get_property_record(property_id)
	if(!property || property.holder_id != account || property.lock_revision != options[property_id])
		to_chat(user, span_warning("That agreement is no longer active."))
		return
	if(SShousing.clear_property_holder(property_id, user, voluntary_surrender = TRUE))
		to_chat(user, span_notice("The tenancy has been surrendered. [property_id] is vacant."))
	else
		to_chat(user, span_warning("The clerk could not record the surrender. Your tenancy is unchanged."))

// Public filing may never execute a lease or any other official instrument.
/datum/controller/subsystem/housing/proc/can_file_public_housing_request(obj/item/paper/housing_document/document, mob/living/user)
	var/list/values = document.form_values
	var/datum/experimental_property_record/property = get_property_record(values["property_id"])
	if(!property)
		return FALSE
	var/slot = document.form_id == "application" ? "applicant" : "tenant"
	var/list/signer = document.form_signatures[slot]
	if(!islist(signer) || (signer["ckey"] != user.ckey && !experimental_housing_document_official(user)))
		return FALSE
	if(document.form_id == "application")
		if(!can_acquire_property(signer["ckey"]))
			to_chat(user, span_warning("The applicant already holds an estate in this registry."))
			return FALSE
		if(property.holder_id || property.tenure_type != EXP_PROPERTY_TENURE_VACANT || signer["name"] != values["applicant"])
			to_chat(user, span_warning("The property must be vacant and the applicant must sign in their own name."))
			return FALSE
		for(var/document_id in housing_documents)
			var/list/record = housing_documents[document_id]
			if(record["form"] != "application" || record["filed_at"] + MIDNIGHT_ROLLOVER <= world.realtime)
				continue
			var/list/old_values = record["fields"]
			var/list/signatures = record["signatures"]
			var/list/applicant = signatures["applicant"]
			if(old_values["property_id"] == property.property_id && applicant["ckey"] == signer["ckey"])
				to_chat(user, span_warning("An application for this property has already been submitted today."))
				return FALSE
		return TRUE
	if(document.form_id != "leave_request" || !property.get_payment_account_id() || property.holder_id != signer["ckey"] || property.get_payment_account_id() != values["reference"] || !property_entry_paid(property) || is_property_on_leave(property.property_id))
		to_chat(user, span_warning("Only the current property holder may request leave under their active payment account."))
		return FALSE
	var/list/latest = get_latest_leave_request(property)
	if(latest && latest["filed_at"] + 7 * MIDNIGHT_ROLLOVER > world.realtime)
		to_chat(user, span_warning("A request for this lease was already filed within the past seven real days."))
		return FALSE
	return TRUE

/datum/controller/subsystem/housing/proc/get_latest_leave_request(datum/experimental_property_record/property)
	if(!property?.get_payment_account_id())
		return null
	var/list/latest
	for(var/document_id in housing_documents)
		var/list/record = housing_documents[document_id]
		if(record["form"] != "leave_request")
			continue
		var/list/values = record["fields"]
		var/list/signatures = record["signatures"]
		var/list/tenant = signatures["tenant"]
		if(values["property_id"] != property.property_id || values["reference"] != property.get_payment_account_id() || tenant["ckey"] != property.holder_id)
			continue
		if(!latest || record["filed_at"] >= latest["filed_at"])
			latest = record
	return latest

/datum/controller/subsystem/housing/proc/is_reviewable_leave_request(list/request)
	if(!islist(request) || request["form"] != "leave_request")
		return FALSE
	var/list/values = request["fields"]
	var/datum/experimental_property_record/property = get_property_record(values["property_id"])
	if(!property?.get_payment_account_id() || get_latest_leave_request(property) != request || is_property_on_leave(property.property_id))
		return FALSE
	for(var/document_id in housing_documents)
		var/list/record = housing_documents[document_id]
		if(record["form"] != "leave")
			continue
		if(record["request_id"] == request["id"])
			return FALSE
		var/list/leave_values = record["fields"]
		if(leave_values["reference"] == property.get_payment_account_id() && record["filed_at"] >= request["filed_at"])
			return FALSE
	return TRUE

// A pending request stays on file but only protects the tenant for the first real day.
/datum/controller/subsystem/housing/proc/is_property_on_pending_leave(property_id)
	var/list/request = get_latest_leave_request(get_property_record(property_id))
	return is_reviewable_leave_request(request) && world.realtime < request["filed_at"] + MIDNIGHT_ROLLOVER

/datum/controller/subsystem/housing/proc/is_property_eviction_protected(property_id)
	return is_property_on_leave(property_id) || is_property_on_pending_leave(property_id)


/obj/structure/roguemachine/experimental_housing_counter/proc/show_blueprint_orders(mob/living/user)
	var/list/rows = list()
	for(var/id in SShousing.housing_documents)
		var/list/order = SShousing.housing_documents[id]
		if(order["form"] != "blueprint_order")
			continue
		var/list/fields = order["fields"]
		if(fields["holder_id"] != user.ckey)
			continue
		rows += SShousing.blueprint_order_summary(order)
	if(!length(rows))
		to_chat(user, span_notice("No blueprint orders are registered to me."))
		return
	for(var/row in rows)
		to_chat(user, span_notice(row))

/obj/structure/roguemachine/experimental_housing_counter/proc/manage_household(mob/living/user)
	var/list/properties = SShousing.get_properties_for_holder(user.ckey)
	if(!length(properties))
		to_chat(user, span_warning("Only the registered holder may manage a household."))
		return
	var/property_id = input(user, "Which household?", name) as null|anything in properties
	if(!property_id || !can_use_counter(user) || !SShousing.is_property_holder(property_id, user.ckey))
		return
	var/datum/experimental_property_record/record = SShousing.get_property_record(property_id)
	if(!SShousing.property_entry_paid(record))
		to_chat(user, span_warning("The estate's entry payment is outstanding."))
		return
	var/revision = record.lock_revision
	var/choice = input(user, "Household members may request keys, build and command household guards. They do not own the property.", name) as null|anything in list("Invite nearby person", "Remove member", "List members")
	if(!choice || !can_use_counter(user) || !SShousing.is_property_holder(property_id, user.ckey) || record.lock_revision != revision)
		return
	switch(choice)
		if("List members")
			var/list/names = list()
			for(var/account in record.household_members)
				names += record.household_members[account]
			to_chat(user, span_notice(length(names) ? "Household members: [jointext(names, ", ")]." : "No additional household members."))
		if("Invite nearby person")
			var/list/candidates = list()
			for(var/mob/living/carbon/human/H in view(2, src))
				if(H.client && H != user && H.stat == CONSCIOUS && !SShousing.is_household_member(property_id, H.client.ckey))
					candidates += H
			if(!length(candidates))
				to_chat(user, span_notice("Bring the prospective member to the Rentclerk."))
				return
			var/mob/living/carbon/human/invitee = input(user, "Whom shall I invite?", name) as null|anything in candidates
			if(!invitee?.client || !can_use_counter(user) || !can_use_counter(invitee))
				return
			var/account = invitee.client.ckey
			var/accepted = alert(invitee, "[user.real_name] invites you to the household of [property_id]. Membership persists between rounds and is tied to your account.", "Household invitation", "Accept", "Decline")
			if(accepted != "Accept" || !can_use_counter(user) || !can_use_counter(invitee) || invitee.client.ckey != account)
				return
			if(SShousing.change_household_member(property_id, account, invitee.real_name, user, revision))
				to_chat(user, span_notice("[invitee.real_name] has joined the household."))
				to_chat(invitee, span_notice("You have joined the household. Request your key from the Rentclerk."))
			else
				to_chat(user, span_warning("The registry could not record the membership."))
		if("Remove member")
			var/list/options = list()
			var/index = 0
			for(var/account in record.household_members)
				index++
				options["[index]. [record.household_members[account]]"] = account
			if(!length(options))
				return
			var/selection = input(user, "Remove which member? All existing estate keys will be invalidated.", name) as null|anything in options
			if(!selection || !can_use_counter(user))
				return
			if(alert(user, "Remove this member and rekey the estate? Remaining household members must request fresh keys.", name, "Remove", "Cancel") != "Remove" || !can_use_counter(user))
				return
			if(SShousing.change_household_member(property_id, options[selection], null, user, revision))
				to_chat(user, span_notice("Membership revoked. Request fresh keys for the household."))
			else
				to_chat(user, span_warning("The registry could not revoke the membership."))
