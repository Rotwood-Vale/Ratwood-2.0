/obj/item
	// Null uses normal housing rules; FALSE forbids saving. TRUE opts in only
	// when the hard safety rules and seal requirements allow it.
	var/experimental_property_persistence_override = null
	var/housing_sealed = FALSE
	// Requests are round-local and apply to the exact live item.
	var/tmp/housing_seal_request_id
	var/tmp/housing_seal_denied = FALSE

/obj/item/proc/experimental_housing_hard_excluded()
	if(retainer_gear_owner)
		return TRUE
	if(is_type_in_typecache(src, GLOB.experimental_housing_hard_blacklist) || is_type_in_typecache(src, GLOB.experimental_safe_blacklist) || length(contents))
		return TRUE
	if(item_flags & (ABSTRACT|DROPDEL) || HAS_TRAIT(src, TRAIT_NODROP) || HAS_TRAIT(src, TRAIT_NO_SELF_UNEQUIP))
		return TRUE
	if(GetComponent(/datum/component/conjured_item) || GetComponent(/datum/component/magic_item) || GetComponent(/datum/component/enchanted_weapon) || GetComponent(/datum/component/skill_blessed) || GetComponent(/datum/component/cursed_item))
		return TRUE
	return FALSE

GLOBAL_LIST_INIT(experimental_housing_hard_blacklist, typecacheof(list(
	/obj/item/roguecoin,
	/obj/item/rogueore,
	/obj/item/ingot,
	/obj/item/stack,
	/obj/item/ammo_casing,
	/obj/item/quiver,
	/obj/item/storage,
	/obj/item/reagent_containers,
	/obj/item/roguekey,
	/obj/item/paper/housing_document,
	/obj/item/paper/housing_blueprint,
	/obj/item/paper/landwarden_credentials,
	/obj/item/royal_permanence_seal
)))

/obj/item/proc/experimental_housing_requires_seal()
	if(istype(src, /obj/item/rogueweapon))
		return TRUE
	var/obj/item/clothing/C = src
	return istype(C) && (C.armor_class != ARMOR_CLASS_NONE || C.has_armor_value())

/obj/item/proc/experimental_housing_can_seal()
	if(housing_sealed || (!isnull(experimental_property_persistence_override) && !experimental_property_persistence_override) || experimental_housing_hard_excluded() || craft_blocked || anchored || obj_destroyed)
		return FALSE
	var/datum/component/silverbless/blessing = GetComponent(/datum/component/silverbless)
	if(blessing?.is_blessed)
		return FALSE
	return experimental_housing_requires_seal()

/obj/item/proc/experimental_housing_can_request_seal()
	return !housing_seal_request_id && !housing_seal_denied && experimental_housing_can_seal()

/obj/item/proc/experimental_can_persist_in_property()
	if(experimental_housing_hard_excluded())
		return FALSE
	if(!isnull(experimental_property_persistence_override) && !experimental_property_persistence_override)
		return FALSE
	if(experimental_housing_requires_seal())
		return housing_sealed == TRUE
	return TRUE

/obj/item/experimental_get_save_vars()
	. = ..()
	if(housing_sealed)
		. |= experimental_safe_get_save_vars()
		. |= list("housing_sealed", "obj_broken")

// A physical, auditable authorization rather than a blanket override of all
// restrictions. It can only be used by the current Landwarden.
/obj/item/royal_permanence_seal
	name = "Royal Seal of Permanence"
	desc = "Used by the Landwarden to request staff approval for the permanence of eligible arms and armour."
	icon = 'icons/roguetown/items/stamps.dmi'
	icon_state = "stamp"
	item_state = "stamp"
	w_class = WEIGHT_CLASS_TINY
	experimental_property_persistence_override = FALSE
	experimental_safe_persistence_override = FALSE

/obj/item/royal_permanence_seal/proc/can_request(obj/item/I, mob/living/user)
	return !QDELETED(src) && !QDELETED(I) && !QDELETED(user) && SShousing?.permanence_requests_open() && experimental_housing_is_landwarden(user) && user.is_holding(src) && user.canUseTopic(I, BE_CLOSE) && I.experimental_housing_can_request_seal()

/obj/item/royal_permanence_seal/pre_attack(atom/A, mob/living/user, params)
	if(!isitem(A))
		return TRUE
	var/obj/item/I = A
	if(!can_request(I, user))
		to_chat(user, span_warning("Only the Landwarden may request seals on eligible arms and armour. Pending or denied items cannot be requested again this round."))
		return TRUE
	if(alert(user, "Request staff approval for [I] to persist? It will not be sealed until approved. Once restored, it cannot be resold.", "Royal Seal of Permanence", "Request", "Cancel") != "Request")
		return TRUE
	if(!can_request(I, user))
		return TRUE
	SShousing.request_permanence_seal(I, user, src)
	return TRUE

/datum/controller/subsystem/housing
	var/list/permanence_requests = list()
	var/next_permanence_request = 0

/datum/controller/subsystem/housing/proc/permanence_requests_open()
	return SSticker.current_state == GAME_STATE_PLAYING && !retainer_wages_closed

/datum/controller/subsystem/housing/proc/permanence_request_item(id)
	var/list/request = permanence_requests[id]
	var/datum/weakref/item_ref = request?["item"]
	var/obj/item/I = item_ref?.resolve()
	if(QDELETED(I) || I.housing_seal_request_id != id)
		return null
	return I

/datum/controller/subsystem/housing/proc/prune_permanence_requests()
	for(var/id in permanence_requests.Copy())
		if(!permanence_request_item(id))
			permanence_requests -= id

/datum/controller/subsystem/housing/proc/request_permanence_seal(obj/item/I, mob/living/user, obj/item/royal_permanence_seal/seal)
	if(QDELETED(seal) || !seal.can_request(I, user))
		return FALSE
	prune_permanence_requests()
	if(length(permanence_requests) >= 20)
		to_chat(user, span_warning("There are too many pending seal requests. Wait for staff to review them."))
		return FALSE
	var/id = "[++next_permanence_request]"
	I.housing_seal_request_id = id
	permanence_requests[id] = list("item" = WEAKREF(I), "requester" = user.client.ckey)
	to_chat(user, span_notice("Permanence request #[id] for [I] submitted. It is not sealed yet."))
	var/turf/item_turf = get_turf(I)
	message_admins("[key_name_admin(user)] requests permanence seal #[id] for [html_encode(I.name)] ([I.type]) at [AREACOORD(item_turf)]. [ADMIN_VV(I)] <a href='?_src_=holder;[HrefToken(TRUE)];housing_seal_request=[id]'>Review</a>")
	log_admin("HOUSING: [key_name(user)] requested permanence seal #[id] for [I] ([I.type]) at [AREACOORD(item_turf)].")
	return TRUE

/datum/controller/subsystem/housing/proc/review_permanence_seal(client/admin, id)
	if(!check_rights_for(admin, R_ADMIN))
		return
	var/obj/item/I = permanence_request_item(id)
	if(!permanence_requests_open() || !I)
		to_chat(admin, span_warning("This seal request is no longer available."))
		prune_permanence_requests()
		return
	var/list/request = permanence_requests[id]
	var/requester = request["requester"]
	var/turf/item_turf = get_turf(I)
	var/decision = tgui_alert(admin.mob, "Request #[id] by [requester]: [I.name] ([I.type]), currently at [AREACOORD(item_turf)]. Approve permanence for this individual item?", "Permanence Seal Review", list("Approve", "Deny", "Cancel"))
	// The modal yields; another admin may have decided or the item may be gone.
	if(!check_rights_for(admin, R_ADMIN) || !permanence_requests_open() || permanence_request_item(id) != I || QDELETED(I) || !(decision in list("Approve", "Deny")))
		return
	if(decision == "Approve" && !I.experimental_housing_can_seal())
		to_chat(admin, span_warning("This item is no longer eligible for sealing. The request remains pending; you can deny it."))
		return
	I.housing_seal_request_id = null
	permanence_requests -= id
	if(decision == "Approve")
		I.housing_sealed = TRUE
		I.desc = "[I.desc] It bears the Royal Seal of Permanence."
	else
		I.housing_seal_denied = TRUE
	var/client/recipient = GLOB.directory[requester]
	if(recipient)
		to_chat(recipient, span_notice("Permanence request #[id] for [I] was [decision == "Approve" ? "approved" : "denied"] by staff."))
	message_admins("[key_name_admin(admin)] resolved permanence seal #[id] for [html_encode(I.name)] ([I.type]): [decision].")
	item_turf = get_turf(I)
	log_admin("HOUSING: [key_name(admin)] resolved permanence seal #[id] requested by [requester] for [I] ([I.type]) at [AREACOORD(item_turf)]: [decision].")

/client/proc/housing_permanence_requests()
	set category = "Admin"
	set name = "Permanence Seal Requests"
	set desc = "Review pending Landwarden permanence seal requests."
	if(!check_rights(R_ADMIN) || !SShousing?.permanence_requests_open())
		return
	SShousing.prune_permanence_requests()
	var/list/choices = list()
	for(var/id in SShousing.permanence_requests)
		var/list/request = SShousing.permanence_requests[id]
		var/obj/item/I = SShousing.permanence_request_item(id)
		if(I)
			choices["#[id] - [I.name] ([I.type]) - [request["requester"]]"] = id
	if(!length(choices))
		to_chat(src, span_notice("There are no pending permanence seal requests."))
		return
	var/choice = tgui_input_list(mob, "Choose an item to review.", "Permanence Seal Requests", choices)
	if(choice)
		SShousing.review_permanence_seal(src, choices[choice])
