/obj/structure/roguemachine/experimental_housing
	parent_type = /obj/structure/roguemachine/experimental_terminal
	name = "HOUSING REGISTRY"
	desc = "An Experimental municipal property terminal. Whoever invented this clearly is very wealthy - or very lucky."
	icon = 'icons/roguetown/misc/machines.dmi'
	icon_state = "streetvendor1"
	density = TRUE
	layer = BELOW_OBJ_LAYER
	blade_dulling = DULLING_BASH
	terminal_login_enabled = TRUE
	terminal_title = "PROPERTY REGISTRY TERMINAL"
	terminal_identity = "HOUSING / MUNICIPAL RECORDS"
	terminal_prompt = "C:\\HOUSING>"


/obj/structure/roguemachine/experimental_housing/attack_hand(mob/living/user)
	. = ..()

	if(.)
		return

	user.changeNext_move(CLICK_CD_INTENTCAP)
	var/datum/browser/experimental_terminal/popup = get_terminal(user)
	if(popup)
		popup.open()


/obj/structure/roguemachine/experimental_housing/authenticate_terminal(mob/user, user_id, password)
	return SShousing.authenticate_registry(user, user_id, password)

/obj/structure/roguemachine/experimental_housing/logout_terminal(mob/user)
	return SShousing.clear_registry_login(user)

/obj/structure/roguemachine/experimental_housing/execute_terminal_command(datum/browser/experimental_terminal/popup, command, list/arguments)
	if(..())
		return TRUE
	if(execute_registry_extension_command(popup, command, arguments))
		return TRUE
	if(execute_document_command(popup, command, arguments))
		return TRUE
	switch(command)
		if("HELP", "LIST", "OFFERS")
			if(length(arguments))
				popup.invalid_syntax(command)
				return TRUE
		if("VIEW", "KEY", "RENT", "TAX", "MORTGAGE", "PURCHASE", "RETAINERS")
			if(length(arguments) != 1)
				popup.invalid_syntax("[command] <property_id>")
				return TRUE
		if("DISMISS")
			if(length(arguments) != 2)
				popup.invalid_syntax("DISMISS <property_id> <contract_id>")
				return TRUE
		else
			return FALSE

	switch(command)
		if("HELP")
			popup.add_history("AVAILABLE COMMANDS:\n\nHELP\nLIST\nVIEW <property_id>\nKEY <property_id>\nRENT <property_id>\nTAX <property_id>\nMORTGAGE <property_id>\nPURCHASE <property_id>\nRETAINERS <property_id>\nOFFERS\nDISMISS <property_id> <contract_id>\nEVICT <order_id>\nFORMS\nPRINT <form>\nREQUESTS \[page\]\nPREPARELEAVE <request_id>\nARCHIVE \[page\]\nFILES <property_id> \[page\]\nRECORD <document_id>\nCOPY <document_id>\nNOTES\nWRITENOTE (optional property_id)\nREADNOTE <document_id>\nARCHIVENOTE <document_id>\nBLUEPRINTS\nBLUEPRINTORDER <property_id> <plan_id>\nBLUEPRINTORDERS <property_id>\nBLUEPRINT <order_id>\nLOGIN\nLOGOUT\nCLS\nSHUTDOWN")
		if("OFFERS")
			var/list/offers = SShousing.get_retainer_offers()
			var/list/rows = list("AVAILABLE HOUSEHOLD RETAINERS:")
			for(var/offer_id in offers)
				var/list/offer = offers[offer_id]
				rows += "[offer_id][offer["higher_tier"] ? " - WILL SERVE ONE TIER BELOW" : ""]"
			if(!length(offers))
				rows += "NO RETAINERS SEEKING EMPLOYMENT."
			rows += "THE LANDWARDEN MAY PRINT RETAINER EMPLOYMENT AGREEMENTS. AGREE AND COLLECT THE HIRING FEE BEFORE SIGNING."
			popup.add_history(rows.Join("\n"))
		if("RETAINERS")
			var/datum/experimental_property_record/property = SShousing.get_property_record(arguments[1])
			if(!property || (property.holder_id != popup.user.ckey && !experimental_housing_document_official(popup.user)))
				popup.add_history("ACCESS DENIED.")
				return TRUE
			var/list/rows = list("RETAINERS OF [property.property_id]: [length(property.retainer_contracts)] / [property.retainer_capacity()]")
			for(var/contract_id in property.retainer_contracts)
				var/list/contract = property.retainer_contracts[contract_id]
				var/mob/living/carbon/human/species/human/northern/household_guard/G = SShousing.live_retainers[contract_id]
				rows += "[contract_id] - [contract["name"]] - [experimental_retainer_profile_label(contract["profile"])] ([G && !QDELETED(G) ? "ON DUTY" : "AWAITING DEPLOYMENT"])\n  [SShousing.retainer_wage_summary(contract_id, contract)]"
			popup.add_history(rows.Join("\n"))
		if("DISMISS")
			var/datum/experimental_property_record/property = SShousing.get_property_record(arguments[1])
			var/contract_id = uppertext(arguments[2])
			if(!experimental_housing_document_official(popup.user) || !property || !property.retainer_contracts[contract_id])
				popup.add_history("NOT PERMITTED OR AGREEMENT NOT FOUND.")
				return TRUE
			var/mob/living/user = popup.user
			if(alert(user, "End employment [contract_id] permanently?", "Dismiss retainer", "Dismiss", "Cancel") != "Dismiss")
				return TRUE
			if(QDELETED(src) || QDELETED(popup) || QDELETED(user) || !popup.is_active() || !user.canUseTopic(src, BE_CLOSE) || !experimental_housing_document_official(user) || SSticker.current_state != GAME_STATE_PLAYING)
				return TRUE
			if(SShousing.end_retainer_contract(property.property_id, contract_id, "dismissed"))
				popup.add_history("EMPLOYMENT ENDED.")
			else
				popup.add_history("DISMISSAL FAILED.")
		if("LIST")
			var/list/properties = SShousing.get_property_management_data(popup.user)
			if(!length(properties))
				popup.add_history("NO REGISTERED PROPERTIES.")
				return TRUE
			var/list/output = list()
			var/index = 0
			for(var/list/property as anything in properties)
				index++
				var/number = add_zero("[index]", 2)
				var/status = property["is_vacant"] ? "VACANT" : uppertext(property["tenure_type"])
				var/holder = property["is_vacant"] || !property["holder_name"] ? "NONE" : property["holder_name"]
				var/payment_term = property["payment_kind"] == "PURCHASE" ? "TOTAL" : " / [property["rent_interval_rounds"]] ROUND(S)"
				output += "\[[number]\] [property["property_id"]]\n     TYPE ........ [uppertext(property["property_type"])]\n     STATUS ...... [status]\n     HOLDER ...... [holder]\n     [property["payment_kind"]] ........ [property["rent_amount"]]m [payment_term]\n     DELINQUENCY . [property["delinquent_rounds"]]\n"
			popup.add_history(output.Join("\n"))
		if("VIEW")
			var/datum/experimental_property_record/record = SShousing.get_property_record(arguments[1])
			if(!record)
				popup.add_history("PROPERTY NOT FOUND.")
			else
				var/holder = record.tenure_type == EXP_PROPERTY_TENURE_VACANT || !record.holder_name ? "NONE" : record.holder_name
				var/list/rent = SShousing.get_property_payment_status(record)
				var/delinquency = rent ? rent["delinquent_rounds"] : record.delinquent_rounds
				var/payment_term = record.has_mortgage_account() && !record.mortgage_principal ? "TOTAL" : " / [record.rent_interval_rounds] ROUND(S)"
				var/output = "PROPERTY RECORD\n\nID .............. [record.property_id]\nTYPE ............ [record.property_type]\nSTATUS .......... [record.tenure_type]\nHOLDER .......... [holder]\nPAYMENT ......... [record.get_recurring_payment_amount()]m [payment_term]\nDELINQUENCY ..... [delinquency] / [record.get_delinquency_limit()]"
				if(rent && SShousing.can_pay_property_rent(record, popup.user))
					output += "\nPAYMENT DUE ..... [rent["due"]]m\nPREPAID ......... [rent["credit"]]m"
					var/notice = SShousing.get_eviction_notice_text(record)
					if(notice)
						output += "\n[notice]"
				if(experimental_housing_document_official(popup.user))
					if(record.active_lease_id)
						output += "\nACTIVE LEASE .... [record.active_lease_id]"
					if(record.active_mortgage_id)
						output += "\nPURCHASE REF .... [record.active_mortgage_id]"
					if(record.has_land_tax_account())
						output += "\nTAX ACCOUNT ..... [record.get_land_tax_account_id()]"
					if(record.completed_mortgage_id)
						output += "\nCONVEYED BY ..... [record.completed_mortgage_id]"
					var/list/leave = SShousing.get_active_property_leave(record.property_id)
					if(SShousing.is_property_on_pending_leave(record.property_id))
						output += "\nPENDING LEAVE ... TEMPORARY EVICTION PROTECTION"
					if(leave)
						output += "\nLEAVE ........... [leave["id"]] UNTIL [time2text(leave["expires_at"], "YYYY-MM-DD hh:mm")]"
				popup.add_history(output)
		if("RENT", "TAX")
			var/datum/experimental_property_record/property = SShousing.get_property_record(arguments[1])
			if(!property || !(property.has_rent_account() || property.has_land_tax_account()) || !SShousing.can_pay_property_rent(property, popup.user))
				popup.add_history("RECURRING PAYMENT RECORD NOT AVAILABLE.")
				return TRUE
			var/list/rent = SShousing.get_property_rent_status(property)
			if(!rent)
				popup.add_history("THE PAYMENT LEDGER IS UNAVAILABLE.")
				return TRUE
			var/output = "[uppertext(property.get_payment_kind())] RECORD [property.property_id] ([property.get_payment_account_id()])\n\nPAYMENT ......... [property.get_recurring_payment_amount()]m PER [property.rent_interval_rounds] ROUND(S)\nPAID TOTAL ...... [rent["paid"]]m\nARREARS ......... [rent["due"]]m\nPREPAID ......... [rent["credit"]]m\nNEXT PAYMENT .... [rent["next_in"]] ROUND(S)\nPREPAYMENT ...... [EXP_HOUSING_MAX_PREPAID_ROUNDS] ROUNDS MAX\nCAN PAY NOW ..... [rent["payable"]]m"
			if(SShousing.is_property_on_leave(property.property_id))
				output += "\nPAYMENT CLOCK PAUSED: APPROVED LEAVE."
			output += "\n\nUSE COINS ON THIS REGISTRY TO PAY DUES."
			popup.add_history(output)
		if("MORTGAGE", "PURCHASE")
			var/datum/experimental_property_record/property = SShousing.get_property_record(arguments[1])
			if(!property?.holder_id || (property.holder_id != popup.user.ckey && !experimental_housing_document_official(popup.user)))
				popup.add_history("MORTGAGE RECORD NOT AVAILABLE.")
				return TRUE
			if(property.completed_mortgage_id && property.tenure_type == EXP_PROPERTY_TENURE_OWNED)
				popup.add_history("PURCHASE [property.completed_mortgage_id] PAID IN FULL. PROPERTY CONVEYED.")
				return TRUE
			var/list/status = SShousing.get_property_mortgage_status(property)
			if(!status)
				popup.add_history("NO AVAILABLE MORTGAGE LEDGER.")
				return TRUE
			var/output = "[uppertext(property.get_payment_kind())] [property.active_mortgage_id] - [property.property_id]\n\nTOTAL PRICE ..... [status["total"]]m\nPAID TOTAL ...... [status["paid"]]m\nDEPOSIT DUE ..... [status["deposit_due"]]m\nDUE NOW ......... [status["due"]]m\nBALANCE ......... [status["remaining"]]m"
			if(property.mortgage_principal)
				output += "\nINSTALLMENT ..... [property.mortgage_installment]m EVERY THREE ROUNDS\nNEXT PAYMENT .... [status["next_in"]] ROUND(S)"
			if(SShousing.is_property_on_leave(property.property_id))
				output += "\nPAYMENT CLOCK PAUSED: APPROVED LEAVE."
			var/notice = SShousing.get_eviction_notice_text(property)
			if(notice)
				output += "\n[notice]"
			popup.add_history(output)
			if(!status["remaining"])
				SShousing.complete_property_mortgage(property)
		if("KEY")
			if(SShousing.issue_property_key(arguments[1], popup.user))
				popup.add_history("KEY ISSUED.")
			else
				popup.add_history("KEY REQUEST DENIED.")
	return TRUE


/obj/structure/roguemachine/experimental_housing/attackby(obj/item/I, mob/living/user, params)
	if(istype(I, /obj/item/roguecoin))
		if(length(SShousing.blueprint_payment_options(user, FALSE)))
			var/choice = alert(user, "Where should these mammons go?", name, "Housing dues", "Blueprint installments", "Cancel")
			if(QDELETED(src) || QDELETED(user) || QDELETED(I) || !user.canUseTopic(src, BE_CLOSE) || !user.is_holding(I))
				return
			if(choice == "Blueprint installments")
				SShousing.accept_blueprint_coins(src, I, user, FALSE)
				return
			if(choice != "Housing dues")
				return
		SShousing.accept_rent_coins(src, I, user)
		return
	if(!istype(I, /obj/item/paper/housing_document))
		return ..()
	var/obj/item/paper/housing_document/document = I
	if(!experimental_housing_document_official(user) || !user.canUseTopic(src, BE_CLOSE))
		to_chat(user, span_warning("I must log into the land registry before filing documents."))
		return
	if(document.archive_id)
		to_chat(user, span_warning("This document is already in the archive."))
		return
	if(document.mailer || document.trapped || (document.resistance_flags & ON_FIRE))
		to_chat(user, span_warning("This document cannot be filed in its current state."))
		return
	var/document_id = SShousing.file_housing_document(document, user)
	if(!document_id)
		to_chat(user, span_warning("The registry could not accept this document."))
		return
	user.visible_message(span_notice("[user] files a document into [src]."), span_notice("Document [document_id] filed."))

/obj/structure/roguemachine/experimental_housing/proc/print_housing_document(mob/living/user, form_id, list/record)
	if(experimental_housing_system_form(form_id) && (!record || form_id == "blueprint_order"))
		return FALSE
	var/obj/item/paper/housing_document/document = new(get_turf(src))
	if(!document.set_form(form_id, record))
		qdel(document)
		return FALSE
	user.put_in_hands(document)
	return TRUE

/obj/structure/roguemachine/experimental_housing/proc/execute_document_command(datum/browser/experimental_terminal/popup, command, list/arguments)
	if(!(command in list("FORMS", "PRINT", "ARCHIVE", "FILES", "RECORD", "COPY", "REQUESTS", "PREPARELEAVE", "EVICT")))
		return FALSE
	if(!experimental_housing_document_official(popup.user))
		popup.add_history("ACCESS DENIED. LOGIN REQUIRED.")
		return TRUE
	var/list/forms = experimental_housing_document_forms()
	switch(command)
		if("EVICT")
			if(length(arguments) != 1)
				popup.invalid_syntax("EVICT <order_id>")
				return TRUE
			var/list/notice = SShousing.get_housing_document(arguments[1])
			if(!notice || notice["form"] != "eviction")
				popup.add_history("EVICTION NOTICE NOT FOUND.")
				return TRUE
			var/list/fields = notice["fields"]
			var/property_id = fields["property_id"]
			var/datum/experimental_property_record/property = SShousing.get_property_record(property_id)
			if(!SShousing.can_execute_property_eviction(notice, property))
				popup.add_history("EVICTION NOT PERMITTED. CHECK THE AGREEMENT, ARREARS, LEAVE AND GRACE PERIOD.")
				return TRUE
			var/mob/living/user = popup.user
			if(alert(user, "Repossess [property_id]? Keys will be invalidated. Belongings remain on the property.", "Eviction", "Repossess", "Cancel") != "Repossess")
				return TRUE
			if(QDELETED(src) || QDELETED(popup) || QDELETED(user) || !popup.is_active() || !user.canUseTopic(src, BE_CLOSE) || !experimental_housing_document_official(user) || SSticker.current_state != GAME_STATE_PLAYING)
				return TRUE
			if(SShousing.clear_property_holder(property_id, user, notice["id"]))
				popup.add_history("PROPERTY REPOSSESSED. KEYS REVOKED; PROPERTY VACANT.")
				log_game("EXPERIMENTAL HOUSING: [key_name(user)] executed eviction order '[notice["id"]]' for '[property_id]'.")
			else
				popup.add_history("EVICTION FAILED. NO CHANGE MADE.")
		if("REQUESTS")
			if(length(arguments) > 1)
				popup.invalid_syntax("REQUESTS \[page\]")
				return TRUE
			var/page = length(arguments) ? text2num(arguments[1]) : 1
			if(!isnum(page) || page < 1 || page != round(page))
				popup.add_history("INVALID PAGE.")
				return TRUE
			show_public_requests(popup, page)
		if("PREPARELEAVE")
			if(length(arguments) != 1)
				popup.invalid_syntax("PREPARELEAVE <request_id>")
				return TRUE
			var/list/request = SShousing.get_housing_document(arguments[1])
			if(!SShousing.is_reviewable_leave_request(request))
				popup.add_history("REQUEST NO LONGER AWAITING APPROVAL.")
				return TRUE
			var/obj/item/paper/housing_document/document = new(get_turf(src))
			if(!document.set_form("leave"))
				qdel(document)
				return TRUE
			var/list/fields = request["fields"]
			var/list/signatures = request["signatures"]
			document.form_values = fields.Copy()
			document.form_signatures = signatures.Copy()
			document.source_leave_request_id = request["id"]
			document.refresh_document()
			popup.user.put_in_hands(document)
			popup.add_history("AGREEMENT PRINTED WITH TENANT SIGNATURE. COLLECT OR CONFIRM THE AGREED FEE, SIGN AND FILE TO GRANT LEAVE.")
		if("FORMS")
			if(length(arguments))
				popup.invalid_syntax("FORMS")
				return TRUE
			var/list/output = list("AVAILABLE FORMS:")
			for(var/form_id in forms)
				if(experimental_housing_system_form(form_id))
					continue
				var/list/form = forms[form_id]
				output += "[uppertext(form_id)] - [form["title"]]"
			popup.add_history(output.Join("\n"))
		if("PRINT")
			if(length(arguments) != 1)
				popup.invalid_syntax("PRINT <form>")
				return TRUE
			var/form_id = lowertext(arguments[1])
			if(!forms[form_id] || experimental_housing_system_form(form_id))
				popup.add_history("FORM NOT FOUND. TYPE FORMS.")
				return TRUE
			if(print_housing_document(popup.user, form_id))
				popup.add_history("FORM PRINTED. FILL AND SIGN THE PARCHMENT, THEN USE IT ON THE REGISTRY TO FILE.")
		if("ARCHIVE", "FILES")
			var/property_id
			var/page = 1
			if(command == "FILES")
				if(length(arguments) < 1 || length(arguments) > 2)
					popup.invalid_syntax("FILES <property_id> \[page\]")
					return TRUE
				property_id = arguments[1]
				if(length(arguments) == 2)
					page = text2num(arguments[2])
			else
				if(length(arguments) > 1)
					popup.invalid_syntax("ARCHIVE \[page\]")
					return TRUE
				if(length(arguments))
					page = text2num(arguments[1])
			if(!isnum(page) || page < 1 || page != round(page))
				popup.add_history("INVALID PAGE.")
				return TRUE
			show_housing_archive(popup, property_id, page)
		if("RECORD", "COPY")
			if(length(arguments) != 1)
				popup.invalid_syntax("[command] <document_id>")
				return TRUE
			var/list/record = SShousing.get_housing_document(arguments[1])
			if(!record)
				popup.add_history("DOCUMENT NOT FOUND.")
				return TRUE
			if(command == "COPY")
				if(record["form"] == "blueprint_order")
					popup.add_history("USE BLUEPRINT TO PRINT A PAID CONSTRUCTION PLAN.")
					return TRUE
				if(print_housing_document(popup.user, record["form"], record))
					popup.add_history("CERTIFIED COPY PRINTED.")
			else
				var/list/form = forms[record["form"]]
				var/list/labels = form["fields"]
				var/list/values = record["fields"]
				var/list/signature_labels = form["signatures"]
				var/list/signatures = record["signatures"]
				var/list/filer = record["filed_by"]
				var/list/output = list("[record["id"]] - [form["title"]]", "FILED BY [filer["name"]] ON [time2text(record["filed_at"], "YYYY-MM-DD")]")
				if(record["form"] == "lease")
					var/datum/experimental_property_record/property = SShousing.get_property_record(values["property_id"])
					var/active = property && property.active_lease_id == record["id"] && property.tenure_type == EXP_PROPERTY_TENURE_RENTED
					output += "LEASE STATUS: [active ? "ACTIVE" : "NOT ACTIVE"]"
				if(record["form"] in list("mortgage", "deed"))
					var/datum/experimental_property_record/property = SShousing.get_property_record(values["property_id"])
					var/title_status = "NOT ACTIVE"
					if(property?.active_mortgage_id == record["id"])
						title_status = "ACTIVE"
					else if(property?.completed_mortgage_id == record["id"] && property.tenure_type == EXP_PROPERTY_TENURE_OWNED)
						title_status = "CONVEYED"
					output += "PURCHASE STATUS: [title_status]"
				if(record["form"] == "eviction")
					var/datum/experimental_property_record/property = SShousing.get_property_record(values["property_id"])
					var/list/status = SShousing.get_property_payment_status(property)
					if(SShousing.is_current_eviction_notice(record, property, status))
						output += (SShousing.can_execute_property_eviction(record, property) ? "NOTICE STATUS: EXECUTABLE" : "NOTICE STATUS: AWAITING GRACE OR PROTECTION")
						output += "CURE AMOUNT: [max(0, record["cure_total"] - status["paid"])]m"
					else
						output += "NOTICE STATUS: NOT ACTIVE"
				if(record["form"] == "leave")
					output += "LEAVE EXPIRES (REAL DATE): [time2text(record["expires_at"], "YYYY-MM-DD hh:mm")]"
				for(var/field in labels)
					output += "[labels[field]]: [values[field]]"
				for(var/slot in signature_labels)
					var/list/signature = signatures[slot]
					output += "[signature_labels[slot]] (signed): [signature["name"]]"
				popup.add_history(output.Join("\n"))
	return TRUE

/obj/structure/roguemachine/experimental_housing/proc/show_housing_archive(datum/browser/experimental_terminal/popup, property_id, page)
	var/list/forms = experimental_housing_document_forms()
	var/list/matches = list()
	for(var/document_id in SShousing.housing_documents)
		var/list/record = SShousing.housing_documents[document_id]
		var/list/values = record["fields"]
		if(property_id && values["property_id"] != property_id)
			continue
		matches += document_id
	if(!length(matches))
		popup.add_history("NO FILED DOCUMENTS.")
		return
	var/page_size = 12
	var/pages = max(1, CEILING(length(matches) / page_size, 1))
	if(page > pages)
		popup.add_history("PAGE NOT FOUND. [pages] PAGE(S) AVAILABLE.")
		return
	var/list/output = list("ARCHIVE - PAGE [page] OF [pages]")
	var/start = length(matches) - (page - 1) * page_size
	for(var/i = start; i > max(0, start - page_size); i--)
		var/list/record = SShousing.housing_documents[matches[i]]
		var/list/form = forms[record["form"]]
		var/list/values = record["fields"]
		var/property = values["property_id"] || "-"
		output += "[record["id"]] - [form["title"]] - [property]"
	popup.add_history(output.Join("\n"))

/obj/structure/roguemachine/experimental_housing/proc/show_public_requests(datum/browser/experimental_terminal/popup, page)
	var/list/matches = list()
	for(var/document_id in SShousing.housing_documents)
		var/list/record = SShousing.housing_documents[document_id]
		var/list/fields = record["fields"]
		var/datum/experimental_property_record/property = SShousing.get_property_record(fields["property_id"])
		if(record["form"] == "application" && property?.tenure_type == EXP_PROPERTY_TENURE_VACANT)
			matches += document_id
		else if(record["form"] == "leave_request" && SShousing.is_reviewable_leave_request(record))
			matches += document_id
	if(!length(matches))
		popup.add_history("NO REQUESTS AWAITING REVIEW.")
		return
	var/page_size = 12
	var/pages = max(1, CEILING(length(matches) / page_size, 1))
	if(page > pages)
		popup.add_history("PAGE NOT FOUND. [pages] PAGE(S) AVAILABLE.")
		return
	var/list/output = list("REQUESTS - PAGE [page] OF [pages]")
	var/start = length(matches) - (page - 1) * page_size
	for(var/i = start; i > max(0, start - page_size); i--)
		var/list/record = SShousing.housing_documents[matches[i]]
		var/list/fields = record["fields"]
		var/list/signatures = record["signatures"]
		var/list/signer = signatures[record["form"] == "application" ? "applicant" : "tenant"]
		output += "[record["id"]] - [fields["property_id"]] - [signer["name"]] ([record["form"]])"
		if(record["form"] == "leave_request")
			output += "    [fields["duration"]], [fields["fee"]]m offered. [SShousing.is_property_on_pending_leave(fields["property_id"]) ? "Protected" : "Grace expired"]."
	popup.add_history(output.Join("\n"))


/obj/structure/roguemachine/experimental_housing/proc/registry_extension_active(datum/browser/experimental_terminal/popup, mob/living/user)
	return !QDELETED(src) && !QDELETED(popup) && !QDELETED(user) && popup.is_active() && user.canUseTopic(src, BE_CLOSE) && experimental_housing_document_official(user) && SSticker.current_state == GAME_STATE_PLAYING

/obj/structure/roguemachine/experimental_housing/proc/execute_registry_extension_command(datum/browser/experimental_terminal/popup, command, list/arguments)
	if(!(command in list("NOTES", "WRITENOTE", "READNOTE", "ARCHIVENOTE", "BLUEPRINTS", "BLUEPRINTORDER", "BLUEPRINTORDERS", "BLUEPRINT")))
		return FALSE
	var/mob/living/user = popup.user
	if(!registry_extension_active(popup, user))
		popup.add_history("ACCESS DENIED. LOGIN REQUIRED.")
		return TRUE
	var/list/catalogue = experimental_housing_blueprint_catalogue()
	switch(command)
		if("NOTES")
			if(length(arguments) > 2)
				popup.invalid_syntax("NOTES (property_id or GENERAL) (page)")
				return TRUE
			var/property_id = length(arguments) ? arguments[1] : null
			if(uppertext(property_id) == "GENERAL")
				property_id = "-"
			var/page = length(arguments) == 2 ? text2num(arguments[2]) : 1
			if(!isnum(page) || page < 1 || page != round(page))
				popup.add_history("INVALID PAGE.")
				return TRUE
			var/list/matches = list()
			for(var/id in SShousing.housing_documents)
				var/list/note = SShousing.housing_documents[id]
				if(note["form"] != "registry_note")
					continue
				var/list/fields = note["fields"]
				if(property_id && fields["property_id"] != property_id)
					continue
				matches += id
			var/pages = max(1, CEILING(length(matches) / 12, 1))
			if(page > pages)
				popup.add_history("PAGE NOT FOUND. [pages] PAGE(S) AVAILABLE.")
				return TRUE
			var/list/rows = list("LANDWARDEN MEMORANDA - PAGE [page] OF [pages]")
			var/start = length(matches) - (page - 1) * 12
			for(var/i = start; i > max(0, start - 12); i--)
				var/list/note = SShousing.housing_documents[matches[i]]
				var/list/fields = note["fields"]
				rows += "[note["id"]] - [fields["property_id"]] - [fields["subject"]][SShousing.registry_note_closed(note["id"]) ? " (ARCHIVED)" : ""]"
			if(!length(matches))
				rows += "NO MEMORANDA FOUND."
			popup.add_history(rows.Join("\n"))
		if("WRITENOTE")
			if(length(arguments) > 1)
				popup.invalid_syntax("WRITENOTE (property_id)")
				return TRUE
			var/property_id = length(arguments) ? arguments[1] : "-"
			if(property_id != "-" && !SShousing.get_property_record(property_id))
				popup.add_history("PROPERTY NOT FOUND.")
				return TRUE
			var/subject = input(user, "Subject of the memorandum", "Land Registry") as text|null
			if(!subject || !registry_extension_active(popup, user))
				return TRUE
			subject = trim(subject)
			if(!length(subject) || length(subject) > 120)
				popup.add_history("SUBJECT MUST BE BETWEEN 1 AND 120 CHARACTERS.")
				return TRUE
			var/body = input(user, "Leave a note for future Landwardens.", "Land Registry") as message|null
			if(!body || !registry_extension_active(popup, user))
				return TRUE
			body = trim(body)
			if(!length(body) || length(body) > 4000)
				popup.add_history("NOTE MUST BE BETWEEN 1 AND 4000 CHARACTERS.")
				return TRUE
			var/id = SShousing.write_registry_entry("registry_note", list("property_id" = property_id, "subject" = subject, "note" = body, "date" = get_ic_date_short_as_string()), user)
			popup.add_history(id ? "MEMORANDUM [id] FILED." : "THE MEMORANDUM COULD NOT BE FILED.")
		if("READNOTE", "ARCHIVENOTE")
			if(length(arguments) != 1)
				popup.invalid_syntax("[command] <document_id>")
				return TRUE
			var/list/note = SShousing.get_housing_document(arguments[1])
			if(!note || note["form"] != "registry_note")
				popup.add_history("MEMORANDUM NOT FOUND.")
				return TRUE
			var/list/fields = note["fields"]
			var/list/filer = note["filed_by"]
			var/closed = SShousing.registry_note_closed(note["id"])
			if(command == "READNOTE")
				popup.add_history("[note["id"]] - [fields["subject"]][closed ? " (ARCHIVED)" : ""]\nPROPERTY: [fields["property_id"]]\nBY [filer["name"]] - [fields["date"]]\n\n[fields["note"]]")
			else
				if(closed || alert(user, "Archive this memorandum? It will remain readable.", "Land Registry", "Archive", "Cancel") != "Archive")
					return TRUE
				if(!registry_extension_active(popup, user) || SShousing.registry_note_closed(note["id"]))
					return TRUE
				var/id = SShousing.write_registry_entry("registry_note_archive", list("property_id" = fields["property_id"], "reference" = note["id"]), user)
				popup.add_history(id ? "MEMORANDUM ARCHIVED." : "ARCHIVAL FAILED.")
		if("BLUEPRINTS")
			if(length(arguments))
				popup.invalid_syntax("BLUEPRINTS")
				return TRUE
			var/list/rows = list("ESTATE CONSTRUCTION PLANS")
			for(var/plan_id in catalogue)
				var/list/plan = catalogue[plan_id]
				rows += "[plan_id] - [plan["name"]] - [plan["price"]]m"
			popup.add_history(rows.Join("\n"))
		if("BLUEPRINTORDER")
			if(length(arguments) != 2)
				popup.invalid_syntax("BLUEPRINTORDER <property_id> <plan_id>")
				return TRUE
			var/id = SShousing.create_blueprint_order(arguments[1], lowertext(arguments[2]), user)
			popup.add_history(id ? "ORDER [id] FILED. INSTALLMENTS MAY BE PAID AT THE RENTCLERK." : "ORDER FAILED. CHECK THE PROPERTY, PLAN, DEPOSIT AND EXISTING ORDERS.")
		if("BLUEPRINTORDERS")
			if(length(arguments) != 1)
				popup.invalid_syntax("BLUEPRINTORDERS <property_id>")
				return TRUE
			var/list/rows = list("BLUEPRINT ORDERS")
			for(var/id in SShousing.housing_documents)
				var/list/order = SShousing.housing_documents[id]
				if(order["form"] != "blueprint_order")
					continue
				var/list/fields = order["fields"]
				if(fields["property_id"] == arguments[1])
					rows += SShousing.blueprint_order_summary(order)
			if(length(rows) == 1)
				rows += "NO ORDERS FOUND."
			popup.add_history(rows.Join("\n"))
		if("BLUEPRINT")
			if(length(arguments) != 1)
				popup.invalid_syntax("BLUEPRINT <order_id>")
				return TRUE
			var/list/order = SShousing.get_housing_document(arguments[1])
			if(!registry_extension_active(popup, user) || !SShousing.blueprint_order_current(order) || SShousing.blueprint_balance(order))
				popup.add_history("ORDER NOT CURRENT OR NOT PAID IN FULL.")
				return TRUE
			if(SShousing.blueprint_redeemed(order["id"]))
				popup.add_history("THIS ORDER HAS ALREADY BEEN REDEEMED.")
				return TRUE
			var/obj/item/paper/housing_blueprint/paper = new(get_turf(src))
			if(!paper.set_blueprint(order))
				qdel(paper)
				popup.add_history("PRINT FAILED.")
				return TRUE
			user.put_in_hands(paper)
			popup.add_history("BLUEPRINT PRINTED. ALL REPRINTS SHARE THIS ORDER SERIAL.")
	return TRUE
