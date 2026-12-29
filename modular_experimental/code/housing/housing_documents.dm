#define EXP_HOUSING_DOCUMENT_DIRECTORY "modular_experimental/data/housing/documents"
#define EXP_HOUSING_DOCUMENT_VERSION 1
#define EXP_HOUSING_LEASE_INTERVAL "Every third week (3 rounds)"
#define EXP_HOUSING_LEASE_MAX_RENT 1000000

// Eight in-game weeks pass in one real day. The term starts when the document is filed.
/proc/experimental_housing_leave_terms()
	var/static/list/terms = list(
		"8 weeks" = 1,
		"24 weeks" = 3,
		"56 weeks" = 7,
		"112 weeks" = 14,
		"240 weeks" = 30
	)
	return terms

// Field names are part of the save format. Keep them stable when changing the wording.
/proc/experimental_housing_document_forms()
	var/static/list/forms = list(
		"application" = list(
			"title" = "Housing application",
			"fields" = list("property_id" = "Property", "applicant" = "Applicant", "occupation" = "Occupation", "terms" = "Requested tenancy and particulars"),
			"signatures" = list("applicant" = "Applicant")
		),
		"deed" = list(
			"title" = "Deed of ownership",
			"fields" = list("property_id" = "Property", "owner" = "Grantee", "price" = "Consideration (mammons)", "terms" = "Terms of conveyance"),
			"signatures" = list("owner" = "Grantee", "landwarden" = "Landwarden")
		),
		"lease" = list(
			"title" = "Lease agreement",
			"fields" = list("property_id" = "Property", "tenant" = "Tenant", "rent" = "Rent (mammons)", "interval" = "Payment interval", "terms" = "Conditions of tenancy"),
			"signatures" = list("tenant" = "Tenant", "landwarden" = "Landwarden")
		),
		"leave" = list(
			"title" = "Leave of absence",
			"fields" = list("property_id" = "Property", "reference" = "Housing account reference", "duration" = "Term of leave", "fee" = "Agreed payment (mammons)"),
			"signatures" = list("tenant" = "Property holder", "landwarden" = "Landwarden")
		),
		"leave_request" = list(
			"title" = "Request for leave of absence",
			"fields" = list("property_id" = "Property", "reference" = "Housing account reference", "duration" = "Requested term", "fee" = "Offered payment (mammons)"),
			"signatures" = list("tenant" = "Property holder")
		),
		"mortgage" = list(
			"title" = "Mortgage agreement",
			"fields" = list("property_id" = "Property", "borrower" = "Borrower", "down_payment" = "Deposit (mammons)", "principal" = "Financed price (mammons, excluding deposit)", "repayment" = "Installment (mammons)", "interval" = "Payment interval", "terms" = "Conditions of purchase"),
			"signatures" = list("borrower" = "Borrower", "landwarden" = "Landwarden")
		),
		"arrears" = list(
			"title" = "Notice of arrears",
			"fields" = list("property_id" = "Property", "debtor" = "Debtor", "amount" = "Amount owed (mammons)", "deadline" = "Due by", "reference" = "Relevant agreement"),
			"signatures" = list("landwarden" = "Landwarden")
		),
		"eviction" = list(
			"title" = "Eviction order",
			"fields" = list("property_id" = "Property", "tenant" = "Property holder", "reference" = "Active agreement", "deadline" = "Grace period", "reason" = "Grounds for eviction"),
			"signatures" = list("landwarden" = "Landwarden")
		),
		"transfer" = list(
			"title" = "Deed of transfer",
			"fields" = list("property_id" = "Property", "grantor" = "Present owner", "grantee" = "New owner", "price" = "Consideration (mammons)", "terms" = "Conditions of transfer"),
			"signatures" = list("grantor" = "Present owner", "grantee" = "New owner", "landwarden" = "Landwarden")
		),
		"retainer" = list(
			"title" = "Retainer employment agreement",
			"fields" = list("property_id" = "Property", "offer" = "Retainer", "fee" = "Hiring fee received (mammons)", "wage" = "Agreed wage per three weeks (mammons)"),
			"signatures" = list("employer" = "Householder", "landwarden" = "Landwarden")
		),
		"receipt" = list(
			"title" = "Treasury receipt",
			"fields" = list("property_id" = "Property", "payer" = "Payer", "amount" = "Amount (mammons)", "purpose" = "Purpose of payment"),
			"signatures" = list("landwarden" = "Landwarden")
		),
		"registry_note" = list(
			"title" = "Landwarden memorandum",
			"fields" = list("property_id" = "Property (or general)", "subject" = "Subject", "note" = "Note", "date" = "Date"),
			"signatures" = list("landwarden" = "Landwarden")
		),
		"registry_note_archive" = list(
			"title" = "Memorandum closure",
			"fields" = list("property_id" = "Property (or general)", "reference" = "Memorandum"),
			"signatures" = list("landwarden" = "Landwarden")
		),
		"blueprint_order" = list(
			"title" = "Estate blueprint order",
			"fields" = list("property_id" = "Property", "plan" = "Blueprint", "price" = "Price (mammons)", "buyer" = "Householder", "holder_id" = "Holder ID", "tenure_revision" = "Tenure revision"),
			"signatures" = list("landwarden" = "Landwarden")
		),
		"petition" = list(
			"title" = "Petition to the Crown",
			"fields" = list("subject" = "Subject", "request" = "Petition"),
			"signatures" = list("landwarden" = "Landwarden")
		)
	)
	return forms

/proc/experimental_housing_is_landwarden(mob/user)
	return ishuman(user) && user.client && (user.mind?.assigned_role == "Landwarden" || istype(user.mind?.assigned_role, /datum/job/roguetown/landwarden))

/proc/experimental_housing_document_official(mob/user)
	if(!ishuman(user) || !SShousing)
		return FALSE
	var/mob/living/carbon/human/H = user
	return SShousing.has_registry_login(H)

/mob/living/carbon/human
	var/housing_registry_login_until = 0
	var/client/housing_registry_login_client
	var/datum/mind/housing_registry_login_mind
	var/next_housing_registry_login = 0

/datum/controller/subsystem/housing
	var/registry_password

/datum/controller/subsystem/housing/proc/get_registry_password()
	if(!registry_password)
		registry_password = "CROWN-[rand(100000, 999999)]"
	return registry_password

/datum/controller/subsystem/housing/proc/authenticate_registry(mob/user, user_id, password)
	if(!ishuman(user) || !user.client || !user.mind || user.stat == DEAD)
		return FALSE
	var/mob/living/carbon/human/H = user
	if(world.time < H.next_housing_registry_login)
		return FALSE
	H.next_housing_registry_login = world.time + 3 SECONDS
	clear_registry_login(H)
	if(uppertext(user_id) != "LANDWARDEN" || uppertext(password) != get_registry_password())
		return FALSE
	H.housing_registry_login_client = H.client
	H.housing_registry_login_mind = H.mind
	H.housing_registry_login_until = world.time + 5 MINUTES
	RegisterSignal(H, list(COMSIG_MOB_LOGOUT, COMSIG_LIVING_PRE_DEATH), PROC_REF(on_registry_login_lost))
	log_game("EXPERIMENTAL HOUSING: [key_name(H)] authenticated at the land registry.")
	return TRUE

/datum/controller/subsystem/housing/proc/has_registry_login(mob/living/carbon/human/H)
	if(!H.housing_registry_login_until)
		return FALSE
	if(!H.client || H.stat == DEAD || H.client != H.housing_registry_login_client || H.mind != H.housing_registry_login_mind || world.time >= H.housing_registry_login_until)
		clear_registry_login(H)
		return FALSE
	H.housing_registry_login_until = world.time + 5 MINUTES
	return TRUE

/datum/controller/subsystem/housing/proc/clear_registry_login(mob/user)
	if(!ishuman(user))
		return FALSE
	var/mob/living/carbon/human/H = user
	if(!H.housing_registry_login_until)
		return FALSE
	H.housing_registry_login_until = 0
	H.housing_registry_login_client = null
	H.housing_registry_login_mind = null
	UnregisterSignal(H, list(COMSIG_MOB_LOGOUT, COMSIG_LIVING_PRE_DEATH))
	return TRUE

/datum/controller/subsystem/housing/proc/on_registry_login_lost(mob/living/carbon/human/source)
	SIGNAL_HANDLER
	clear_registry_login(source)

/obj/item/paper/landwarden_credentials
	name = "registry credentials"
	desc = "A confidential dispatch from the Crown's land office."

/obj/item/paper/landwarden_credentials/Initialize(mapload)
	info = "<b>From the Crown's Land Office</b><hr>To the appointed Landwarden,<br><br>The following credentials grant access to the land registry. Keep this parchment on thy person and out of the hands of others.<br><br><b>User ID:</b> LANDWARDEN<br><b>Password:</b> [SShousing.get_registry_password()]<br><br>At the registry, enter LOGIN and provide the above credentials. Enter LOGOUT when thy duties are concluded.<br><br>By order of Kingsfield."
	return ..()

// A form carries its own data. Never derive ownership or signatures from the paper's HTML.
/obj/item/paper/housing_document
	name = "registry form"
	desc = "A form issued by the land registry."
	var/form_id
	var/registry_scope
	var/registry_name
	var/list/form_values = list()
	var/list/form_signatures = list()
	var/document_revision = 0
	var/archive_id
	var/filed_name
	var/filed_at
	var/leave_expires_at
	var/source_leave_request_id

/obj/item/paper/housing_document/proc/get_form()
	if(!istext(form_id) || !length(form_id))
		return null
	var/list/forms = experimental_housing_document_forms()
	return forms[form_id]

/obj/item/paper/housing_document/proc/set_form(new_form_id, list/record)
	form_id = new_form_id
	registry_scope = experimental_housing_scope()
	registry_name = SSmapping.current_map.map_name
	var/list/form = get_form()
	if(!form)
		return FALSE
	if(record)
		var/list/values = record["fields"]
		var/list/signatures = record["signatures"]
		form_values = values.Copy()
		form_signatures = signatures.Copy()
		archive_id = record["id"]
		var/list/filer = record["filed_by"]
		filed_name = filer["name"]
		filed_at = record["filed_at"]
		leave_expires_at = record["expires_at"]
	else if(form_id in list("lease", "mortgage"))
		form_values["interval"] = EXP_HOUSING_LEASE_INTERVAL
	else if(form_id == "eviction")
		form_values["deadline"] = EXP_HOUSING_EVICTION_DEADLINE
	refresh_document()
	return TRUE

/obj/item/paper/housing_document/proc/refresh_document()
	info = build_read_info(FALSE)
	update_icon_state()

/obj/item/paper/housing_document/update_icon_state()
	. = ..()
	var/list/form = get_form()
	if(form && !folded && !mailer)
		name = archive_id ? "certified copy - [form["title"]]" : form["title"]

/obj/item/paper/housing_document/build_read_info(include_field_links = TRUE)
	var/list/form = get_form()
	if(!form)
		return "An invalid registry form."
	var/list/labels = form["fields"]
	var/list/signature_labels = form["signatures"]
	var/list/output = list("<center><b>LAND REGISTRY<br>[html_encode(registry_name)]<br>[form["title"]]</b></center><hr>")
	if(archive_id)
		output += "<b>Certified copy: [html_encode(archive_id)]</b><br>Filed by [html_encode(filed_name)] on [time2text(filed_at, "YYYY-MM-DD")].<hr>"
	if(archive_id && leave_expires_at)
		output += "<b>Leave expires (real date):</b> [time2text(leave_expires_at, "YYYY-MM-DD hh:mm")]<br><br>"
	for(var/field in labels)
		var/value = form_values[field]
		var/display = length(value) ? html_encode(value) : "_____"
		if(((form_id == "lease" && field == "tenant") || (form_id == "mortgage" && field == "borrower") || (form_id == "deed" && field == "owner")) && !value)
			display = "Set when the holder signs"
		if(include_field_links && !archive_id && !length(form_signatures) && !((form_id == "deed" && field == "owner") || (form_id == "lease" && (field in list("tenant", "interval"))) || (form_id == "mortgage" && (field in list("borrower", "interval"))) || (form_id == "eviction" && (field in list("tenant", "reference", "deadline")))))
			display = "<a href='?src=[REF(src)];document_field=[field]'>[display]</a>"
		output += "<b>[labels[field]]:</b> [display]<br><br>"
	output += "<hr>"
	for(var/slot in signature_labels)
		var/list/signature = form_signatures[slot]
		var/display = signature ? "<i>[html_encode(signature["name"])]</i>" : "_____"
		if(include_field_links && !archive_id && !signature)
			display = "<a href='?src=[REF(src)];document_sign=[slot]'>Sign</a>"
		output += "<b>[signature_labels[slot]]:</b> [display]<br>"
	return output.Join("")

/obj/item/paper/housing_document/proc/fields_complete(allow_unsigned_tenant = FALSE)
	var/list/form = get_form()
	if(!form)
		return FALSE
	var/list/labels = form["fields"]
	for(var/field in labels)
		if(allow_unsigned_tenant && ((form_id == "lease" && field == "tenant") || (form_id == "mortgage" && field == "borrower") || (form_id == "deed" && field == "owner")))
			continue
		var/value = form_values[field]
		if(!istext(value) || !length(trim(value)))
			return FALSE
	return TRUE

/obj/item/paper/housing_document/proc/signatures_complete()
	var/list/form = get_form()
	if(!form)
		return FALSE
	var/list/labels = form["signatures"]
	for(var/slot in labels)
		var/list/signature = form_signatures[slot]
		if(!islist(signature) || !signature["ckey"] || !signature["name"])
			return FALSE
	return TRUE

/obj/item/paper/housing_document/proc/can_edit_document(mob/living/carbon/human/user)
	return ishuman(user) && user.client && !archive_id && !QDELETED(src) && !trapped && !(resistance_flags & ON_FIRE) && (!seal_label || seal_broken) && user.canUseTopic(src, BE_CLOSE) && can_use_writer(user, get_writer_tool(user))

/obj/item/paper/housing_document/Topic(href, href_list)
	var/field = href_list["document_field"]
	var/slot = href_list["document_sign"]
	if(!field && !slot)
		// Ordinary paper writing links must not change a registry form.
		if(href_list["write"])
			return
		return ..()

	var/mob/living/carbon/human/user = usr
	if(!can_edit_document(user))
		return
	var/list/form = get_form()
	if(!form)
		return
	var/revision = document_revision
	if(field)
		var/list/labels = form["fields"]
		if(!(field in labels) || length(form_signatures) || ((form_id == "deed" && field == "owner") || (form_id == "lease" && (field in list("tenant", "interval"))) || (form_id == "mortgage" && (field in list("borrower", "interval"))) || (form_id == "eviction" && (field in list("tenant", "reference", "deadline")))))
			return
		var/value
		if(form_id == "lease" && field == "rent")
			var/rent = input(user, "Agreed rent per three weeks, in mammons.", labels[field], text2num("[form_values[field]]") || 0) as num|null
			if(isnull(rent) || rent <= 0 || rent > EXP_HOUSING_LEASE_MAX_RENT || rent != round(rent))
				return
			value = "[rent]"
		else if(form_id == "deed" && field == "price")
			var/price = input(user, "Full purchase price in mammons.", labels[field], text2num("[form_values[field]]") || 0) as num|null
			if(isnull(price) || price <= 0 || price > EXP_HOUSING_MORTGAGE_MAX_AMOUNT || price != round(price))
				return
			value = "[price]"
		else if(form_id == "mortgage" && (field in list("down_payment", "principal", "repayment")))
			var/amount = input(user, labels[field], "Mortgage agreement", text2num("[form_values[field]]") || 0) as num|null
			if(isnull(amount) || amount <= 0 || amount > EXP_HOUSING_MORTGAGE_MAX_AMOUNT || amount != round(amount))
				return
			value = "[amount]"
		else if((form_id in list("leave", "leave_request")) && field == "duration")
			var/list/terms = experimental_housing_leave_terms()
			var/list/options = list()
			for(var/term in terms)
				options += term
			value = input(user, "Choose the term of leave (8 weeks per real day).", labels[field]) as null|anything in options
		else if((form_id in list("leave", "leave_request")) && field == "reference")
			var/datum/experimental_property_record/property = SShousing.get_property_record(form_values["property_id"])
			var/account_id = property?.get_payment_account_id()
			if(!account_id)
				to_chat(user, span_warning("Select a property with an active housing payment account first."))
				return
			value = account_id
		else if((form_id in list("leave", "leave_request")) && field == "fee")
			var/fee = input(user, form_id == "leave_request" ? "Offered payment in mammons." : "Agreed payment in mammons.", labels[field], text2num("[form_values[field]]") || 0) as num|null
			if(isnull(fee) || fee < 0 || fee != round(fee))
				return
			value = "[fee]"
		else if(form_id == "retainer" && field == "offer")
			var/list/offers = SShousing.get_retainer_offers()
			var/datum/experimental_property_record/property = SShousing.get_property_record(form_values["property_id"])
			var/list/options = list()
			for(var/offer_id in offers)
				if(!property || SShousing.retainer_offer_eligible(property, offers[offer_id]))
					options += offer_id
			if(!length(options))
				to_chat(user, span_notice("There are no retainers seeking employment."))
				return
			value = input(user, "Which retainer?", labels[field]) as null|anything in options
		else if(form_id == "retainer" && (field in list("fee", "wage")))
			var/amount = input(user, labels[field], "Retainer agreement", text2num("[form_values[field]]") || 0) as num|null
			if(isnull(amount) || amount < 0 || amount > EXP_HOUSING_MORTGAGE_MAX_AMOUNT || amount != round(amount))
				return
			value = "[amount]"
		else if(field == "property_id")
			var/list/properties = list()
			for(var/property_id in SShousing.property_records)
				var/datum/experimental_property_record/property = SShousing.property_records[property_id]
				if((form_id in list("lease", "application", "mortgage", "deed")) && (property.holder_id || property.tenure_type != EXP_PROPERTY_TENURE_VACANT))
					continue
				if(form_id == "leave_request" && (!property?.get_payment_account_id() || property.holder_id != user.ckey || !SShousing.property_entry_paid(property)))
					continue
				if(form_id == "eviction" && !property?.get_payment_account_id())
					continue
				if(form_id == "retainer" && !SShousing.retainer_contract_property_eligible(property))
					continue
				properties += property_id
			if(!length(properties))
				to_chat(user, span_warning("There are no available properties in the registry."))
				return
			value = input(user, "Which property?", labels[field]) as null|anything in properties
		else
			value = input(user, "What should I write?", labels[field], form_values[field]) as text|null
			if(istext(value))
				value = trim(copytext(value, 1, 257))
		if(!value || !can_edit_document(user) || revision != document_revision || length(form_signatures))
			return
		if(field == "property_id" && value != form_values[field])
			if(form_id in list("leave", "leave_request"))
				form_values["reference"] = null
			else if(form_id == "lease")
				var/datum/experimental_property_record/property = SShousing.get_property_record(value)
				form_values["rent"] = "[property.get_recurring_payment_amount()]"
			else if(form_id == "deed")
				var/datum/experimental_property_record/property = SShousing.get_property_record(value)
				form_values["price"] = "[experimental_housing_minimum_purchase_price(property.property_type)]"
			else if(form_id == "eviction")
				var/datum/experimental_property_record/property = SShousing.get_property_record(value)
				form_values["tenant"] = property?.holder_name
				form_values["reference"] = property?.get_payment_account_id()
		form_values[field] = value
		log_paper("[key_name(user)] filled [form_id] field [field]: [value]")
	else
		var/list/labels = form["signatures"]
		if(!(slot in labels) || form_signatures[slot])
			return
		if(form_id == "lease" && slot == "landwarden" && !form_signatures["tenant"])
			to_chat(user, span_warning("The tenant must sign the lease first."))
			return
		if(form_id == "mortgage" && slot == "landwarden" && !form_signatures["borrower"])
			to_chat(user, span_warning("The borrower must sign the mortgage first."))
			return
		if(form_id == "deed" && slot == "landwarden" && !form_signatures["owner"])
			to_chat(user, span_warning("The buyer must sign the deed first."))
			return
		if(form_id == "retainer" && slot == "landwarden" && !form_signatures["employer"])
			to_chat(user, span_warning("The householder must sign the agreement first."))
			return
		if(form_id == "retainer" && slot == "employer" && !SShousing.is_property_holder(form_values["property_id"], user.ckey))
			to_chat(user, span_warning("Only the registered householder may sign as employer."))
			return
		if(!fields_complete((form_id == "lease" && slot == "tenant") || (form_id == "mortgage" && slot == "borrower") || (form_id == "deed" && slot == "owner")))
			to_chat(user, span_warning("Finish filling out the form before signing it."))
			return
		if(slot == "landwarden" && !experimental_housing_document_official(user))
			to_chat(user, span_warning("I must log into the land registry before signing here."))
			return
		var/debug_override = FALSE
		for(var/other_slot in form_signatures)
			var/list/other = form_signatures[other_slot]
			if(other["ckey"] == user.ckey)
#ifdef DEBUG
				if(form_id == "retainer" && slot == "landwarden" && user.client?.holder)
					debug_override = TRUE
					continue
#endif
				to_chat(user, span_warning("I have already signed this document."))
				return
		if(debug_override && alert(user, "DEBUG: Allow your account to sign both sides of this agreement?", "Admin signature override", "Override", "Cancel") != "Override")
			return
		if(alert(user, "Sign as [labels[slot]]? The written terms cannot be changed after signing.", "Sign document", "Sign", "Cancel") != "Sign")
			return
		if(!can_edit_document(user) || revision != document_revision || form_signatures[slot] || (slot == "landwarden" && !experimental_housing_document_official(user)))
			return
		if(form_id == "lease" && slot == "tenant")
			form_values["tenant"] = user.real_name
		if(form_id == "deed" && slot == "owner")
			form_values["owner"] = user.real_name
		if(form_id == "mortgage" && slot == "borrower")
			if(!experimental_valid_mortgage_terms(text2num(form_values["down_payment"]), text2num(form_values["principal"]), text2num(form_values["repayment"])))
				to_chat(user, span_warning("These mortgage terms are invalid."))
				return
			form_values["borrower"] = user.real_name
		if(debug_override)
			if(!user.client?.holder)
				return
			log_game("EXPERIMENTAL HOUSING: [key_name(user)] used DEBUG duplicate signature override on [form_id].")
		form_signatures[slot] = list("name" = user.real_name, "ckey" = user.ckey, "signed_at" = world.realtime)
		log_paper("[key_name(user)] signed [form_id] as [slot].")
	document_revision++
	LAZYOR(writer_ckeys, user.ckey)
	refresh_document()
	playsound(src, 'sound/items/write.ogg', 100, FALSE)
	format_browse(build_read_info(TRUE), user)

/obj/item/paper/housing_document/attackby(obj/item/P, mob/living/carbon/human/user, params)
	if(istype(P, /obj/item/natural/feather) || istype(P, /obj/item/natural/thorn))
		if(archive_id)
			to_chat(user, span_warning("This is an archived copy. It cannot be amended."))
		else if(can_edit_document(user))
			format_browse(build_read_info(TRUE), user)
		return
	return ..()

/obj/item/paper/housing_document/open_writer_panel(mob/living/carbon/human/user, obj/item/P)
	return FALSE

/obj/item/paper/housing_document/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	return FALSE

/obj/item/paper/housing_document/clearpaper()
	..()
	// A washed or otherwise cleared form is no longer an official document.
	form_id = null
	source_leave_request_id = null
	form_values.Cut()
	form_signatures.Cut()
	document_revision++
	update_icon_state()

/datum/controller/subsystem/housing
	var/list/housing_documents = list()
	var/next_housing_document_id = 1

/datum/controller/subsystem/housing/proc/get_housing_document(document_id)
	if(!istext(document_id) || !length(document_id))
		return null
	return housing_documents[uppertext(document_id)]

/datum/controller/subsystem/housing/proc/valid_housing_document(list/record)
	if(!islist(record) || record["version"] != EXP_HOUSING_DOCUMENT_VERSION)
		return FALSE
	var/list/forms = experimental_housing_document_forms()
	if(!istext(record["form"]))
		return FALSE
	var/list/form = forms[record["form"]]
	var/list/values = record["fields"]
	var/list/signatures = record["signatures"]
	var/list/filer = record["filed_by"]
	if(!islist(form) || !islist(values) || !islist(signatures) || !islist(filer))
		return FALSE
	if(!istext(record["id"]) || !isnum(record["filed_at"]) || !istext(filer["name"]) || !istext(filer["ckey"]))
		return FALSE
	// Legacy paperwork remains readable but never activates a mortgage or eviction.
	var/legacy_mortgage = record["form"] == "mortgage" && isnull(values["down_payment"])
	var/legacy_eviction = record["form"] == "eviction" && isnull(values["reference"])
	var/list/fields = form["fields"]
	for(var/field in fields)
		if((legacy_mortgage && (field in list("down_payment", "interval"))) || (legacy_eviction && field == "reference"))
			continue
		if(!istext(values[field]) || !length(trim(values[field])))
			return FALSE
	if(record["form"] == "mortgage" && !legacy_mortgage)
		if(values["interval"] != EXP_HOUSING_LEASE_INTERVAL || !experimental_valid_mortgage_terms(text2num(values["down_payment"]), text2num(values["principal"]), text2num(values["repayment"])))
			return FALSE
	if(record["form"] == "eviction" && !legacy_eviction)
		if(values["deadline"] != EXP_HOUSING_EVICTION_DEADLINE || !istext(record["holder_id"]) || !isnum(record["cure_total"]) || record["cure_total"] <= 0 || !isnum(record["execute_after"]) || record["execute_after"] < EXP_HOUSING_EVICTION_GRACE_ROUNDS)
			return FALSE
	if(record["form"] == "retainer" && (!valid_retainer_amount(values["fee"]) || !valid_retainer_amount(values["wage"])))
		return FALSE
	if(record["form"] in list("leave", "leave_request"))
		var/list/terms = experimental_housing_leave_terms()
		var/days = terms[values["duration"]]
		var/fee = text2num(values["fee"])
		if(!days || !isnum(fee) || fee < 0 || fee != round(fee))
			return FALSE
		if(record["form"] == "leave")
			if(!isnum(record["expires_at"]) || record["expires_at"] <= record["filed_at"])
				return FALSE
			if(abs(record["expires_at"] - (record["filed_at"] + days * MIDNIGHT_ROLLOVER)) > 5 MINUTES)
				return FALSE
	if(record["form"] == "blueprint_order")
		var/price = text2num(values["price"])
		var/revision = text2num(values["tenure_revision"])
		if(!isnum(price) || price <= 0 || price != round(price) || !isnum(revision) || revision < 0 || revision != round(revision))
			return FALSE
	var/list/slots = form["signatures"]
	for(var/slot in slots)
		var/list/signature = signatures[slot]
		if(!islist(signature) || !istext(signature["name"]) || !length(signature["name"]) || !istext(signature["ckey"]) || !length(signature["ckey"]))
			return FALSE
	return TRUE

/datum/controller/subsystem/housing/proc/load_housing_documents()
	var/prefix = "[experimental_housing_scope()]--"
	for(var/file_name in flist("[EXP_HOUSING_DOCUMENT_DIRECTORY]/"))
		CHECK_TICK
		if(copytext(file_name, 1, length(prefix) + 1) != prefix || copytext(file_name, -5) != ".json")
			continue
		var/document_id = copytext(file_name, length(prefix) + 1, -5)
		var/number = text2num(copytext(document_id, 2))
		if(!number || number < 1 || number != round(number) || document_id != "D[number]")
			continue
		// Even a damaged archive file must not have its number reused.
		next_housing_document_id = max(next_housing_document_id, number + 1)
		var/list/record = safe_json_decode(file2text("[EXP_HOUSING_DOCUMENT_DIRECTORY]/[file_name]"))
		if(!valid_housing_document(record) || record["id"] != document_id)
			log_world("EXPERIMENTAL HOUSING: Could not load document '[document_id]'.")
			continue
		housing_documents[document_id] = record
	log_world("EXPERIMENTAL HOUSING: Loaded [length(housing_documents)] archived document\s.")

/datum/controller/subsystem/housing/proc/file_housing_document(obj/item/paper/housing_document/document, mob/living/user)
	if(!ishuman(user) || !user.client || QDELETED(document) || document.archive_id || experimental_housing_system_form(document.form_id) || !user.is_holding(document))
		return null
	if(document.registry_scope != experimental_housing_scope())
		to_chat(user, span_warning("This form belongs to another land registry."))
		return null
	if(!(document.form_id in list("application", "leave_request")) && !experimental_housing_document_official(user))
		return null
	if(!document.fields_complete() || !document.signatures_complete())
		to_chat(user, span_warning("All fields and signatures must be completed before filing."))
		return null
	var/property_id = document.form_values["property_id"]
	if(property_id && !get_property_record(property_id))
		to_chat(user, span_warning("That property is not registered."))
		return null

	if((document.form_id in list("application", "leave_request")) && !can_file_public_housing_request(document, user))
		return null
	if(document.form_id == "deed" && !can_file_property_deed(document, user))
		return null
	if(document.form_id == "mortgage" && !can_file_property_mortgage(document, user))
		return null
	if(document.form_id == "eviction" && !can_file_property_eviction(document, user))
		return null
	if(document.form_id == "lease" && !can_file_property_lease(document, user))
		return null
	if(document.form_id == "leave" && !can_file_property_leave(document, user))
		return null
	if(document.form_id == "retainer" && !can_file_retainer_contract(document, user))
		return null

	var/document_id = "D[next_housing_document_id]"
	var/path = experimental_housing_scoped_path(EXP_HOUSING_DOCUMENT_DIRECTORY, "[document_id].json")
	while(fexists(path) || housing_documents[document_id] || SStreasury?.get_housing_rent_paid(document_id) || SStreasury?.get_housing_rent_paid("BP-[document_id]") || blueprint_redeemed(document_id))
		next_housing_document_id++
		document_id = "D[next_housing_document_id]"
		path = experimental_housing_scoped_path(EXP_HOUSING_DOCUMENT_DIRECTORY, "[document_id].json")

	var/list/record = list(
		"id" = document_id,
		"version" = EXP_HOUSING_DOCUMENT_VERSION,
		"form" = document.form_id,
		"fields" = document.form_values.Copy(),
		"signatures" = document.form_signatures.Copy(),
		"filed_by" = list("name" = user.real_name, "ckey" = user.ckey),
		"filed_at" = world.realtime
	)
	if(document.form_id == "eviction")
		var/datum/experimental_property_record/property = get_property_record(property_id)
		var/list/status = get_property_payment_status(property)
		if(!status)
			return null
		record["holder_id"] = property.holder_id
		record["cure_total"] = status["assessed"]
		record["execute_after"] = property.rent_rounds_elapsed + EXP_HOUSING_EVICTION_GRACE_ROUNDS
	if(document.form_id == "leave")
		if(document.source_leave_request_id)
			record["request_id"] = document.source_leave_request_id
		var/list/terms = experimental_housing_leave_terms()
		record["expires_at"] = record["filed_at"] + terms[document.form_values["duration"]] * MIDNIGHT_ROLLOVER
	if(!valid_housing_document(record))
		return null
	var/temp_path = "[path].tmp"
	if(fexists(temp_path))
		fdel(temp_path)
	if(!text2file(json_encode(record), temp_path))
		return null
	var/list/saved = safe_json_decode(file2text(temp_path))
	if(!valid_housing_document(saved) || saved["id"] != document_id || !fcopy(temp_path, path))
		fdel(temp_path)
		// No existing record can have this ID.
		if(fexists(path))
			fdel(path)
		return null
	fdel(temp_path)

	// Save the archive first. It is not an active lease until the property record points to it.
	if(document.form_id == "lease")
		var/list/signatures = saved["signatures"]
		var/list/tenant = signatures["tenant"]
		var/list/values = saved["fields"]
		if(!assign_property_holder(property_id, tenant["ckey"], tenant["name"], EXP_PROPERTY_TENURE_RENTED, user, document_id, text2num(values["rent"])))
			if(!fdel(path))
				// Retain the inactive archive entry rather than reuse its ID if disk removal failed.
				next_housing_document_id++
				housing_documents[document_id] = saved
				log_world("EXPERIMENTAL HOUSING: Could not remove inactive lease '[document_id]'.")
			to_chat(user, span_warning("The lease could not be activated. The property has not been let."))
			return null
		to_chat(user, span_notice("The lease is active. The tenant may now request their key at the registry."))
	else if(document.form_id == "deed")
		var/list/signatures = saved["signatures"]
		var/list/buyer = signatures["owner"]
		var/list/values = saved["fields"]
		if(!assign_property_holder(property_id, buyer["ckey"], buyer["name"], EXP_PROPERTY_TENURE_MORTGAGED, user, null, null, document_id, text2num(values["price"]), 0, 0))
			if(!fdel(path))
				next_housing_document_id++
				housing_documents[document_id] = saved
			to_chat(user, span_warning("The purchase could not be activated."))
			return null
		to_chat(user, span_notice("Purchase registered. Pay the full price at the Rentclerk or Jawbank to receive title and keys."))
	else if(document.form_id == "mortgage")
		var/list/signatures = saved["signatures"]
		var/list/borrower = signatures["borrower"]
		var/list/values = saved["fields"]
		if(!assign_property_holder(property_id, borrower["ckey"], borrower["name"], EXP_PROPERTY_TENURE_MORTGAGED, user, null, null, document_id, text2num(values["down_payment"]), text2num(values["principal"]), text2num(values["repayment"])))
			if(!fdel(path))
				next_housing_document_id++
				housing_documents[document_id] = saved
				log_world("EXPERIMENTAL HOUSING: Could not remove inactive mortgage '[document_id]'.")
			to_chat(user, span_warning("The mortgage could not be activated."))
			return null
		to_chat(user, span_notice("Mortgage active. The borrower may pay the deposit at the Rentclerk; keys are withheld until the deposit is paid."))
	else if(document.form_id == "retainer")
		if(!activate_retainer_contract(document_id, saved, user))
			if(!fdel(path))
				next_housing_document_id++
				housing_documents[document_id] = saved
			to_chat(user, span_warning("Employment could not be activated. No offer was taken."))
			return null
		to_chat(user, span_notice("Employment agreement filed. The retainer has been assigned to the holding."))
	else if(document.form_id == "eviction")
		to_chat(user, span_notice("Eviction notice filed. The property holder has three completed payment rounds to cure the notice."))

	next_housing_document_id++
	housing_documents[document_id] = saved
	log_game("EXPERIMENTAL HOUSING: [key_name(user)] filed [document.form_id] ([document_id]), property '[property_id]'.")
	qdel(document)
	return document_id

/datum/controller/subsystem/housing/proc/can_file_property_deed(obj/item/paper/housing_document/document, mob/living/user)
	if(SSticker.current_state != GAME_STATE_PLAYING || !SStreasury?.housing_fund || !SStreasury.find_jawbank_for_fund_id("housing"))
		to_chat(user, span_warning("The Land Registry Jawbank must be available to register a purchase."))
		return FALSE
	var/list/values = document.form_values
	var/datum/experimental_property_record/property = get_property_record(values["property_id"])
	if(!property || property.holder_id || property.tenure_type != EXP_PROPERTY_TENURE_VACANT)
		to_chat(user, span_warning("Only vacant property can be purchased from the registry."))
		return FALSE
	var/price = text2num(values["price"])
	var/minimum = experimental_housing_minimum_purchase_price(property.property_type)
	if(!experimental_valid_purchase_terms(price, 0, 0) || price < minimum)
		to_chat(user, span_warning("The deed must specify a valid purchase price of at least [minimum] mammons."))
		return FALSE
	var/list/buyer = document.form_signatures["owner"]
	var/list/warden = document.form_signatures["landwarden"]
	if(!islist(buyer) || !islist(warden) || buyer["name"] != values["owner"] || buyer["ckey"] == warden["ckey"])
		to_chat(user, span_warning("The buyer and Landwarden must both sign the deed."))
		return FALSE
	return TRUE

/datum/controller/subsystem/housing/proc/can_file_property_lease(obj/item/paper/housing_document/document, mob/living/user)
	var/list/values = document.form_values
	var/property_id = values["property_id"]
	var/datum/experimental_property_record/property = get_property_record(property_id)
	if(!property || property.holder_id || property.tenure_type != EXP_PROPERTY_TENURE_VACANT)
		to_chat(user, span_warning("That property is no longer vacant."))
		return FALSE
	var/rent = text2num(values["rent"])
	var/minimum_rent = experimental_housing_minimum_rent(property.property_type)
	if(!isnum(rent) || rent < minimum_rent)
		to_chat(user, span_warning("The minimum rent for this property is [minimum_rent] mammons."))
		return FALSE
	if(!isnum(rent) || rent <= 0 || rent > EXP_HOUSING_LEASE_MAX_RENT || rent != round(rent) || values["interval"] != EXP_HOUSING_LEASE_INTERVAL)
		to_chat(user, span_warning("The lease must specify a valid rent for every third week."))
		return FALSE
	var/list/tenant = document.form_signatures["tenant"]
	var/list/warden = document.form_signatures["landwarden"]
	if(!islist(tenant) || !islist(warden) || tenant["name"] != values["tenant"] || tenant["ckey"] == warden["ckey"])
		to_chat(user, span_warning("The lease requires the tenant's own signature and the Landwarden's approval."))
		return FALSE
	return TRUE

// Filed leave records are the source of truth; no second save file is needed.
/datum/controller/subsystem/housing/proc/get_active_property_leave(property_id)
	if(!istext(property_id) || !length(property_id))
		return null
	var/datum/experimental_property_record/property = get_property_record(property_id)
	if(!property?.get_payment_account_id())
		return null
	var/list/active_leave
	for(var/document_id in housing_documents)
		var/list/record = housing_documents[document_id]
		if(record["form"] != "leave" || record["expires_at"] <= world.realtime)
			continue
		var/list/values = record["fields"]
		if(values["property_id"] != property_id || (property.get_payment_account_id() && uppertext(values["reference"]) != property.get_payment_account_id()))
			continue
		var/list/signatures = record["signatures"]
		var/list/tenant = signatures["tenant"]
		if(tenant["ckey"] != property.holder_id)
			continue
		if(!active_leave || record["expires_at"] > active_leave["expires_at"])
			active_leave = record
	return active_leave

/datum/controller/subsystem/housing/proc/is_property_on_leave(property_id)
	return !!get_active_property_leave(property_id)

/datum/controller/subsystem/housing/proc/can_file_property_leave(obj/item/paper/housing_document/document, mob/living/user)
	var/list/values = document.form_values
	var/property_id = values["property_id"]
	var/datum/experimental_property_record/property = get_property_record(property_id)
	var/list/tenant = document.form_signatures["tenant"]
	if(!property?.get_payment_account_id() || tenant["ckey"] != property.holder_id || property.get_payment_account_id() != uppertext(values["reference"]) || !property_entry_paid(property))
		to_chat(user, span_warning("The current property holder must sign under their active, eligible account."))
		return FALSE
	var/list/terms = experimental_housing_leave_terms()
	if(!terms[values["duration"]])
		to_chat(user, span_warning("An approved term of leave must be selected."))
		return FALSE
	if(is_property_on_leave(property_id))
		to_chat(user, span_warning("This property is already on leave."))
		return FALSE
	if(document.source_leave_request_id)
		var/list/request = get_housing_document(document.source_leave_request_id)
		if(!is_reviewable_leave_request(request))
			to_chat(user, span_warning("That leave request is no longer available for approval."))
			return FALSE
		var/list/request_values = request["fields"]
		for(var/field in request_values)
			if(values[field] != request_values[field])
				return FALSE
	return TRUE


// These entries can only be created by an authenticated registry command.
/proc/experimental_housing_system_form(form_id)
	return form_id in list("registry_note", "registry_note_archive", "blueprint_order")

/proc/experimental_housing_blueprint_catalogue()
	var/static/list/catalogue = list(
		"nexus1" = list("name" = "Power Nexus I", "price" = 5000),
		"nexus2" = list("name" = "Power Nexus II", "price" = 7500),
		"nexus3" = list("name" = "Power Nexus III", "price" = 12500),
		"nexus4" = list("name" = "Power Nexus IV", "price" = 20000),
		"vitality" = list("name" = "Vitality Pylon", "price" = 2500),
		"might" = list("name" = "Might Pylon", "price" = 2500),
		"swiftness" = list("name" = "Swiftness Pylon", "price" = 3500),
		"precision" = list("name" = "Precision Pylon", "price" = 2500),
		"resolve" = list("name" = "Resolve Pylon", "price" = 2500),
		"wisdom" = list("name" = "Wisdom Pylon", "price" = 2500),
		"restoration" = list("name" = "Restoration Pylon", "price" = 5000),
		"bastion" = list("name" = "Bastion Pylon", "price" = 7500),
		"wellspring" = list("name" = "Wellspring Pylon", "price" = 4000),
		"alarm_bell" = list("name" = "Estate Alarm Bell", "price" = 2500),
		"provision_drawer" = list("name" = "Provisioner's Drawer", "price" = 250)
	)
	return catalogue

/datum/controller/subsystem/housing/proc/write_registry_entry(form_id, list/fields, mob/living/user)
	if(!experimental_housing_system_form(form_id) || !experimental_housing_document_official(user) || SSticker.current_state != GAME_STATE_PLAYING)
		return null
	var/document_id = "D[next_housing_document_id]"
	var/path = experimental_housing_scoped_path(EXP_HOUSING_DOCUMENT_DIRECTORY, "[document_id].json")
	while(fexists(path) || housing_documents[document_id] || SStreasury?.get_housing_rent_paid(document_id) || SStreasury?.get_housing_rent_paid("BP-[document_id]") || blueprint_redeemed(document_id))
		next_housing_document_id++
		document_id = "D[next_housing_document_id]"
		path = experimental_housing_scoped_path(EXP_HOUSING_DOCUMENT_DIRECTORY, "[document_id].json")
	var/list/record = list(
		"id" = document_id,
		"version" = EXP_HOUSING_DOCUMENT_VERSION,
		"form" = form_id,
		"fields" = fields.Copy(),
		"signatures" = list("landwarden" = list("name" = user.real_name, "ckey" = user.ckey)),
		"filed_by" = list("name" = user.real_name, "ckey" = user.ckey),
		"filed_at" = world.realtime
	)
	if(!valid_housing_document(record))
		return null
	var/temp_path = "[path].tmp"
	if(fexists(temp_path))
		fdel(temp_path)
	if(!text2file(json_encode(record), temp_path))
		return null
	var/list/saved = safe_json_decode(file2text(temp_path))
	if(!valid_housing_document(saved) || saved["id"] != document_id || !fcopy(temp_path, path))
		fdel(temp_path)
		if(fexists(path))
			fdel(path)
		return null
	fdel(temp_path)
	housing_documents[document_id] = saved
	next_housing_document_id++
	log_game("EXPERIMENTAL HOUSING: [key_name(user)] filed [form_id] ([document_id]).")
	return document_id

/datum/controller/subsystem/housing/proc/registry_note_closed(document_id)
	for(var/id in housing_documents)
		var/list/record = housing_documents[id]
		if(record["form"] != "registry_note_archive")
			continue
		var/list/fields = record["fields"]
		if(fields["reference"] == document_id)
			return TRUE
	return FALSE

/datum/controller/subsystem/housing/proc/blueprint_order_current(list/order)
	if(!islist(order) || order["form"] != "blueprint_order")
		return FALSE
	var/list/fields = order["fields"]
	var/datum/experimental_property_record/property = get_property_record(fields["property_id"])
	return property?.holder_id && property.holder_id == fields["holder_id"] && property.lock_revision == text2num(fields["tenure_revision"]) && property_entry_paid(property)

/datum/controller/subsystem/housing/proc/blueprint_balance(list/order)
	var/list/fields = order["fields"]
	return max(0, text2num(fields["price"]) - SStreasury.get_housing_rent_paid("BP-[order["id"]]"))

/datum/controller/subsystem/housing/proc/blueprint_order_summary(list/order)
	var/list/fields = order["fields"]
	var/list/catalogue = experimental_housing_blueprint_catalogue()
	var/list/plan = catalogue[fields["plan"]]
	var/plan_name = plan ? plan["name"] : fields["plan"]
	var/status = "EXPIRED"
	if(blueprint_redeemed(order["id"]))
		status = "REDEEMED"
	else if(blueprint_order_current(order))
		status = blueprint_balance(order) ? "[blueprint_balance(order)]m outstanding" : "PAID IN FULL"
	return "[order["id"]] - [fields["property_id"]] - [plan_name] - [status]"

/datum/controller/subsystem/housing/proc/blueprint_payment_options(mob/living/user, holder_only = TRUE)
	var/list/options = list()
	if(!SStreasury?.housing_fund)
		return options
	var/official = !holder_only && experimental_housing_document_official(user)
	for(var/id in housing_documents)
		var/list/order = housing_documents[id]
		if(!blueprint_order_current(order) || blueprint_redeemed(id))
			continue
		var/list/fields = order["fields"]
		if((fields["holder_id"] != user.ckey && !official) || !blueprint_balance(order))
			continue
		options[blueprint_order_summary(order)] = id
	return options

/datum/controller/subsystem/housing/proc/create_blueprint_order(property_id, plan_id, mob/living/user)
	var/list/catalogue = experimental_housing_blueprint_catalogue()
	var/list/plan = catalogue[plan_id]
	var/datum/experimental_property_record/property = get_property_record(property_id)
	if(!plan || !property?.holder_id || !property_entry_paid(property) || !experimental_housing_document_official(user))
		return null
	if((plan_id == "alarm_bell" && estate_alarm_bell_orders[property_id]) || (plan_id == "provision_drawer" && estate_provision_orders[property_id]) || (experimental_nexus_tier(plan_id) && estate_nexus_orders[property_id]) || get_estate_pylon_order(property_id, plan_id))
		return null
	for(var/id in housing_documents)
		var/list/order = housing_documents[id]
		if(!blueprint_order_current(order) || blueprint_redeemed(id))
			continue
		var/list/fields = order["fields"]
		if(fields["property_id"] == property_id && (fields["plan"] == plan_id || (experimental_nexus_tier(plan_id) && experimental_nexus_tier(fields["plan"]))))
			return null
	return write_registry_entry("blueprint_order", list(
		"property_id" = property_id,
		"plan" = plan_id,
		"price" = "[plan["price"]]",
		"buyer" = property.holder_name,
		"holder_id" = property.holder_id,
		"tenure_revision" = "[property.lock_revision]"
	), user)

/datum/controller/subsystem/housing/proc/accept_blueprint_coins(obj/structure/roguemachine/machine, obj/item/roguecoin/coin, mob/living/user, holder_only = TRUE)
	if(!ishuman(user) || !user.client || QDELETED(machine) || QDELETED(coin) || !user.canUseTopic(machine, BE_CLOSE) || !user.is_holding(coin) || SSticker.current_state != GAME_STATE_PLAYING)
		return FALSE
	if(!istype(coin) || istype(coin, /obj/item/roguecoin/gilbranze) || istype(coin, /obj/item/roguecoin/inqcoin))
		return FALSE
	var/amount = coin.get_real_price()
	if(!isnum(amount) || amount <= 0 || amount != round(amount))
		return FALSE
	var/list/options = blueprint_payment_options(user, holder_only)
	if(!length(options))
		to_chat(user, span_notice("There are no outstanding blueprint orders."))
		return FALSE
	var/selection = input(user, "Apply [amount] mammons to which blueprint?", "Blueprint installment") as null|anything in options
	if(!selection || QDELETED(machine) || QDELETED(coin) || QDELETED(user) || !user.client || !user.canUseTopic(machine, BE_CLOSE) || !user.is_holding(coin) || coin.get_real_price() != amount || SSticker.current_state != GAME_STATE_PLAYING)
		return FALSE
	var/list/order = get_housing_document(options[selection])
	if(!blueprint_order_current(order) || blueprint_redeemed(options[selection]))
		return FALSE
	var/list/fields = order["fields"]
	if(fields["holder_id"] != user.ckey && (holder_only || !experimental_housing_document_official(user)))
		return FALSE
	var/remaining = blueprint_balance(order)
	if(amount > remaining)
		to_chat(user, span_warning("Only [remaining]m remains due. Split the coins if necessary."))
		return FALSE
	var/obj/structure/roguemachine/vaultbank/housing/bank = SStreasury.find_jawbank_for_fund_id("housing")
	if(!bank || !bank.get_linked_fund() || !SStreasury.credit_housing_rent("BP-[order["id"]]", fields["property_id"], amount, user, "Blueprint"))
		to_chat(user, span_warning("The installment could not be recorded. My coins have not been taken."))
		return FALSE
	qdel(coin)
	bank.update_icon()
	playsound(machine, 'sound/misc/coininsert.ogg', 100, FALSE, -1)
	to_chat(user, span_notice("Paid [amount]m towards blueprint [order["id"]]. [blueprint_balance(order)]m remains."))
	if(!blueprint_balance(order))
		to_chat(user, span_notice("Paid in full. The Landwarden can now print the blueprint."))
	return TRUE

// Physical copies carry the same serial; later construction must redeem the archive entry,
// not trust handwritten text or consume a copy as if each copy were a separate purchase.
/obj/item/paper/housing_blueprint
	name = "estate blueprint"
	desc = "A certified construction plan issued by the Land Registry."
	experimental_property_persistence_override = FALSE
	var/blueprint_order_id
	var/blueprint_scope

/obj/item/paper/housing_blueprint/update_icon_state()
	. = ..()
	if(!folded && !mailer && blueprint_order_id && SShousing)
		var/list/order = SShousing.get_housing_document(blueprint_order_id)
		if(order)
			var/list/fields = order["fields"]
			var/list/catalogue = experimental_housing_blueprint_catalogue()
			var/list/plan = catalogue[fields["plan"]]
			if(plan)
				name = "[plan["name"]] blueprint"

/obj/item/paper/housing_blueprint/proc/set_blueprint(list/order)
	if(!SStreasury?.housing_fund || !SShousing.blueprint_order_current(order) || SShousing.blueprint_balance(order) || SShousing.blueprint_redeemed(order["id"]))
		return FALSE
	var/list/fields = order["fields"]
	var/list/catalogue = experimental_housing_blueprint_catalogue()
	var/list/plan = catalogue[fields["plan"]]
	if(!plan)
		return FALSE
	blueprint_order_id = order["id"]
	blueprint_scope = experimental_housing_scope()
	info = "<center><b>[html_encode(plan["name"])]</b></center><hr>Estate: [html_encode(fields["property_id"])]<br>Serial: [html_encode(blueprint_order_id)]<br>Paid in full.<br>Issued to [html_encode(fields["buyer"])] by the Land Registry."
	if(experimental_nexus_tier(fields["plan"]))
		info += "<hr>Master Masonry required. Place ten loose stones, four obsidian fragments, a magical confluence and an elemental relic on the intended estate tile. Use this unfolded plan on that tile to begin construction. Only one Nexus may stand on an estate."
	else if(experimental_estate_pylon_color(fields["plan"]))
		info += "<hr>Must be painted by a Painter or Inkbearer. Hold the appropriate brush in the other hand and use this unfolded plan on an empty estate tile. A completed Power Nexus is required. Only one pylon of each kind may stand on an estate."
	else if(fields["plan"] == "alarm_bell")
		info += "<hr>Place three loose planks and three iron ingots on a clear tile in the main estate. Use this unfolded plan on that tile. One bell per estate. Retainers ring it remotely when reporting genuine combat threats; the household can ring it by hand."
	else if(fields["plan"] == "provision_drawer")
		info += "<hr>Apprentice Carpentry required. Place three loose planks and one iron ingot on a clear main-estate tile and use this unfolded plan there. One drawer per estate. Stores food without spoilage and provides retainers with unlimited water."
	update_icon_state()
	name = "[plan["name"]] blueprint"
	return TRUE

/obj/item/paper/housing_blueprint/clearpaper()
	..()
	blueprint_order_id = null
	blueprint_scope = null
	update_icon_state()

/obj/item/paper/housing_blueprint/open_writer_panel(mob/living/carbon/human/user, obj/item/P)
	return FALSE

/obj/item/paper/housing_blueprint/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	return FALSE

/datum/controller/subsystem/housing/proc/get_usable_blueprint(obj/item/paper/housing_blueprint/paper, property_id, plan_id)
	if(!SStreasury?.housing_fund || QDELETED(paper) || paper.blueprint_scope != experimental_housing_scope())
		return null
	var/list/order = get_housing_document(paper.blueprint_order_id)
	if(!blueprint_order_current(order) || blueprint_balance(order) || blueprint_redeemed(paper.blueprint_order_id))
		return null
	var/list/fields = order["fields"]
	if(fields["property_id"] != property_id || fields["plan"] != plan_id)
		return null
	return order

#undef EXP_HOUSING_DOCUMENT_DIRECTORY
#undef EXP_HOUSING_DOCUMENT_VERSION
#undef EXP_HOUSING_LEASE_INTERVAL
#undef EXP_HOUSING_LEASE_MAX_RENT
