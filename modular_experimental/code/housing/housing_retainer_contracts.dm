// The paper is the archived agreement; the property record keeps active employment.
// Mobs themselves are never map-saved.

/datum/experimental_property_record
	var/list/retainer_contracts = list()

/datum/controller/subsystem/housing
	var/list/retainer_offers
	var/list/live_retainers = list()
	var/list/retainer_spawn_posts = list()

/obj/effect/landmark/retainer_post
	name = "retainer post"
	icon = 'modular_experimental/sprites/landmarks.dmi'
	icon_state = "property"

/obj/effect/landmark/retainer_post/Initialize(mapload)
	. = ..()
	var/turf/T = get_turf(src)
	if(T)
		SShousing.retainer_spawn_posts += list(list(T.x, T.y, T.z))
	return INITIALIZE_HINT_QDEL

/proc/experimental_retainer_profiles()
	var/static/list/profiles = list(
		"watchman" = list("tier" = 1, "label" = "Tier I Watchman", "mob_type" = /mob/living/carbon/human/species/human/northern/household_guard/tier_one),
		"veteran" = list("tier" = 2, "label" = "Tier II Veteran", "mob_type" = /mob/living/carbon/human/species/human/northern/household_guard/tier_two/veteran),
		"huntsman" = list("tier" = 2, "label" = "Tier II Huntsman", "mob_type" = /mob/living/carbon/human/species/human/northern/household_guard/tier_two/huntsman),
		"knight" = list("tier" = 3, "label" = "Tier III Knight", "mob_type" = /mob/living/carbon/human/species/human/northern/household_guard/tier_three/knight),
		"battlemage" = list("tier" = 3, "label" = "Tier III Battlemage", "mob_type" = /mob/living/carbon/human/species/human/northern/household_guard/tier_three/battlemage)
	)
	return profiles

/proc/experimental_retainer_profile_label(profile_id)
	var/list/profiles = experimental_retainer_profiles()
	var/list/profile = profiles[profile_id]
	return profile ? profile["label"] : "Unknown retainer"

/proc/experimental_retainer_kit(profile_id = "watchman")
	var/static/list/kit = list(
		"shirt" = /obj/item/clothing/suit/roguetown/armor/gambeson/light,
		"pants" = /obj/item/clothing/under/roguetown/trou/leather,
		"head" = /obj/item/clothing/head/roguetown/helmet/kettle/iron,
		"neck" = /obj/item/clothing/neck/roguetown/coif,
		"gloves" = /obj/item/clothing/gloves/roguetown/fingerless_leather,
		"wrists" = /obj/item/clothing/wrists/roguetown/bracers/leather,
		"shoes" = /obj/item/clothing/shoes/roguetown/boots/leather,
		"r_hand" = /obj/item/rogueweapon/sword/short/iron,
		"l_hand" = /obj/item/rogueweapon/shield/wood
	)
	if(profile_id == "veteran")
		var/static/list/veteran_kit
		if(!veteran_kit)
			veteran_kit = kit.Copy()
			veteran_kit["shirt"] = /obj/item/clothing/suit/roguetown/armor/chainmail/hauberk/iron
			veteran_kit["r_hand"] = /obj/item/rogueweapon/sword/short
			veteran_kit["l_hand"] = /obj/item/rogueweapon/shield/iron
		return veteran_kit
	if(profile_id == "huntsman")
		var/static/list/huntsman_kit
		if(!huntsman_kit)
			huntsman_kit = kit.Copy()
			huntsman_kit -= "l_hand"
			huntsman_kit["r_hand"] = /obj/item/rogueweapon/huntingknife
			huntsman_kit["backr"] = /obj/item/gun/ballistic/revolver/grenadelauncher/bow/recurve
			huntsman_kit["belt"] = /obj/item/storage/belt/rogue/leather
			huntsman_kit["beltl"] = /obj/item/quiver/household
		return huntsman_kit
	if(profile_id == "knight")
		var/static/list/knight_kit
		if(!knight_kit)
			knight_kit = kit.Copy()
			knight_kit -= "l_hand"
			knight_kit["shirt"] = /obj/item/clothing/suit/roguetown/armor/chainmail
			knight_kit["armor"] = /obj/item/clothing/suit/roguetown/armor/plate/half
			knight_kit["pants"] = /obj/item/clothing/under/roguetown/chainlegs
			knight_kit["head"] = /obj/item/clothing/head/roguetown/helmet/heavy/knight
			knight_kit["r_hand"] = /obj/item/rogueweapon/greatsword
		return knight_kit
	if(profile_id == "battlemage")
		var/static/list/mage_kit
		if(!mage_kit)
			mage_kit = kit.Copy()
			mage_kit -= "l_hand"
			mage_kit["shirt"] = /obj/item/clothing/suit/roguetown/armor/gambeson
			mage_kit["armor"] = /obj/item/clothing/suit/roguetown/shirt/robe/mage
			mage_kit["head"] = /obj/item/clothing/head/roguetown/roguehood/mage
			mage_kit["r_hand"] = /obj/item/rogueweapon/woodstaff/implement/greater
		return mage_kit
	return kit

/proc/experimental_retainer_appearance_fields()
	var/static/list/fields = list("gender", "hairstyle", "hair_color", "facial_hairstyle", "facial_hair_color", "eye_color", "skin_tone", "age")
	return fields

/proc/experimental_retainer_valid_coords(list/coords)
	if(!islist(coords) || length(coords) != 3)
		return FALSE
	for(var/i in 1 to 3)
		if(!isnum(coords[i]) || coords[i] < 1 || coords[i] != round(coords[i]))
			return FALSE
	return TRUE

/proc/experimental_retainer_turf(list/coords)
	if(!experimental_retainer_valid_coords(coords))
		return null
	if(coords[1] > world.maxx || coords[2] > world.maxy || coords[3] > world.maxz)
		return null
	return locate(coords[1], coords[2], coords[3])

/datum/experimental_property_record/proc/retainer_capacity()
	switch(property_type)
		if(EXP_PROPERTY_TYPE_APARTMENT)
			return 1
		if(EXP_PROPERTY_TYPE_HOME)
			return 2
		if(EXP_PROPERTY_TYPE_MANSION)
			return 4
	return 0

/datum/experimental_property_record/proc/retainer_recruitment_tier()
	switch(property_type)
		if(EXP_PROPERTY_TYPE_APARTMENT)
			return 1
		if(EXP_PROPERTY_TYPE_HOME)
			return 2
		if(EXP_PROPERTY_TYPE_MANSION)
			return 3
	return 0

/datum/controller/subsystem/housing/proc/retainer_offer_eligible(datum/experimental_property_record/property, list/offer)
	if(!property || !islist(offer))
		return FALSE
	var/list/profiles = experimental_retainer_profiles()
	var/list/profile = profiles[offer["profile"]]
	if(!islist(profile))
		return FALSE
	var/tier = property.retainer_recruitment_tier()
	return profile["tier"] <= tier || (offer["higher_tier"] && profile["tier"] == tier + 1)

/datum/controller/subsystem/housing/proc/get_retainer_offers()
	if(isnull(retainer_offers))
		retainer_offers = list()
		var/list/names = list("Gonzalo Marr", "Willy Raub", "Aldwin Stag", "Oswin Holt", "Hermann Rook", "Garrick Moss", "Konrad Voss", "Rufus Ward", "Marius Galt", "Silas Dorn", "Baldric Wren", "Wilhelm Beck", "Elias Crow", "Anton Bauer", "Lothar Falk", "Edric Vahl", "Bruno Stein", "Tobias Fenn", "Roderick Sable", "Hugo Brand", "Alaric Wulf", "Jost Weller", "Roland Fen", "Bernard Ash", "Aurelio Venn", "Isidore Kest")
		var/stamp = time2text(world.realtime, "YYYYMMDDhhmmss")
		// Each higher tier has a chance to offer one candidate to the tier below.
		var/exceptional = prob(25) ? rand(15, 22) : 0
		var/exceptional_master = prob(25) ? rand(23, 26) : 0
		for(var/i in 1 to 26)
			var/candidate = pick_n_take(names)
			var/profile_id = i <= 14 ? "watchman" : (i <= 18 ? "veteran" : (i <= 22 ? "huntsman" : (i <= 24 ? "knight" : "battlemage")))
			var/prefix = i <= 14 ? "W" : (i <= 18 ? "V" : (i <= 22 ? "H" : (i <= 24 ? "K" : "M")))
			var/offer_id = "[prefix][stamp]-[i] - [candidate] ([experimental_retainer_profile_label(profile_id)])"
			retainer_offers[offer_id] = list("name" = candidate, "profile" = profile_id, "higher_tier" = (i == exceptional || i == exceptional_master))
	return retainer_offers

/datum/controller/subsystem/housing/proc/valid_retainer_amount(value)
	if(!istext(value))
		return FALSE
	var/amount = text2num(value)
	return isnum(amount) && amount >= 0 && amount <= EXP_HOUSING_MORTGAGE_MAX_AMOUNT && amount == round(amount)

/datum/controller/subsystem/housing/proc/valid_retainer_contract(datum/experimental_property_record/property, contract_id, list/contract)
	if(!property?.holder_id || !istext(contract_id) || !length(contract_id) || !islist(contract))
		return FALSE
	var/list/profiles = experimental_retainer_profiles()
	if(contract["holder_id"] != property.holder_id || !istext(contract["profile"]) || !islist(profiles[contract["profile"]]))
		return FALSE
	if(!istext(contract["name"]) || !length(contract["name"]) || length(contract["name"]) > 80 || !experimental_retainer_valid_coords(contract["post"]))
		return FALSE
	for(var/point in list("provisions", "bed"))
		if(!isnull(contract[point]) && !experimental_retainer_valid_coords(contract[point]))
			return FALSE
	var/list/patrol = contract["patrol"]
	if(!isnull(patrol))
		if(!islist(patrol) || length(patrol) > 8)
			return FALSE
		for(var/point as anything in patrol)
			if(!experimental_retainer_valid_coords(point))
				return FALSE
	if(!isnull(contract["patrolling"]) && !(contract["patrolling"] in list(TRUE, FALSE)))
		return FALSE
	if(contract["patrolling"] && !length(patrol))
		return FALSE
	if(!(contract["watch"] in list(TRUE, FALSE)))
		return FALSE
	var/list/guests = contract["guests"]
	if(!islist(guests))
		return FALSE
	for(var/guest_key in guests)
		if(!istext(guest_key) || !length(guest_key) || ckey(guest_key) != guest_key || !istext(guests[guest_key]) || !length(guests[guest_key]))
			return FALSE
	var/list/kit = contract["kit"]
	if(!islist(kit))
		return FALSE
	for(var/slot in kit)
		if(!(slot in experimental_retainer_kit(contract["profile"])))
			return FALSE
	var/list/equipment = contract["equipment"]
	if(!isnull(equipment))
		if(!islist(equipment))
			return FALSE
		for(var/slot in equipment)
			if((slot in kit) || !experimental_retainer_valid_equipment(slot, equipment[slot]) || (slot == "backr" && contract["profile"] != "huntsman") || (slot == "l_hand" && (contract["profile"] in list("knight", "battlemage"))))
				return FALSE
			if(contract["profile"] == "battlemage" && slot == "r_hand")
				var/list/staff_data = equipment[slot]
				if(!ispath(text2path(staff_data["type"]), /obj/item/rogueweapon/woodstaff/implement))
					return FALSE
	if(contract["profile"] == "huntsman")
		var/quiver_type = contract["quiver_type"]
		// Older contracts have no quiver type: retain their arrow count in the new household quiver.
		if(!isnull(quiver_type) && (!istext(quiver_type) || !experimental_retainer_quiver_type(text2path(quiver_type)) || !("beltl" in kit)))
			return FALSE
		var/capacity = quiver_type == "/obj/item/quiver" ? 20 : 40
		if(!experimental_retainer_valid_arrows(contract["arrows"], capacity) || (!("beltl" in kit) && length(contract["arrows"])))
			return FALSE
	else if(!isnull(contract["arrows"]) || !isnull(contract["quiver_type"]))
		return FALSE
	var/list/appearance = contract["appearance"]
	if(!isnull(appearance))
		if(!islist(appearance))
			return FALSE
		for(var/field in appearance)
			if(!(field in experimental_retainer_appearance_fields()) || !istext(appearance[field]) || length(appearance[field]) > 120)
				return FALSE
	return TRUE

/datum/controller/subsystem/housing/proc/read_retainer_contracts(datum/experimental_property_record/property, list/contracts)
	if(isnull(contracts))
		return
	if(!islist(contracts))
		log_world("EXPERIMENTAL HOUSING: Invalid retainer list for '[property.property_id]'.")
		return
	for(var/contract_id in contracts)
		if(!valid_retainer_contract(property, contract_id, contracts[contract_id]))
			log_world("EXPERIMENTAL HOUSING: Invalid retainer contract '[contract_id]' for '[property.property_id]'.")
			continue
		property.retainer_contracts[contract_id] = contracts[contract_id]

/datum/controller/subsystem/housing/proc/retainer_contract_property_eligible(datum/experimental_property_record/property)
	return property?.holder_id && property.tenure_type != EXP_PROPERTY_TENURE_VACANT && property_entry_paid(property) && length(property.retainer_contracts) < property.retainer_capacity()

/datum/controller/subsystem/housing/proc/retainer_floor(turf/T)
	if(!istype(T, /turf/open/floor) || T.density)
		return FALSE
	for(var/obj/O in T)
		if(O.density)
			return FALSE
	return TRUE

/datum/controller/subsystem/housing/proc/retainer_spawnable(turf/T, property_id)
	if(!is_retainer_turf(property_id, T) || !retainer_floor(T))
		return FALSE
	for(var/mob/living/L in T)
		if(L.stat != DEAD)
			return FALSE
	return TRUE

/datum/controller/subsystem/housing/proc/retainer_spawn_turf(property_id, list/preferred)
	var/turf/T = experimental_retainer_turf(preferred)
	if(retainer_spawnable(T, property_id))
		return T
	for(var/list/coords as anything in retainer_spawn_posts)
		T = experimental_retainer_turf(coords)
		if(retainer_spawnable(T, property_id))
			return T
	for(var/turf/floor_turf as anything in get_property_turfs(property_id))
		if(retainer_spawnable(floor_turf, property_id))
			return floor_turf
	return null

/datum/controller/subsystem/housing/proc/retainer_contract_error(property_id, list/values, list/signatures)
	var/datum/experimental_property_record/property = get_property_record(property_id)
	if(!islist(values) || !islist(signatures))
		return "The agreement data is invalid."
	if(!property)
		return "That property is not registered."
	if(!retainer_contract_property_eligible(property))
		return "The property is not occupied and paid up, or has reached its retainer capacity."
	var/list/holder = signatures["employer"]
	if(!islist(holder) || holder["ckey"] != property.holder_id)
		return "The employer is not the current registered householder."
	var/list/offers = get_retainer_offers()
	var/list/offer = offers[values["offer"]]
	if(!islist(offer))
		return "That recruitment offer is no longer available."
	if(!retainer_offer_eligible(property, offer))
		return "That retainer will not serve a household of this tier."
	if(!valid_retainer_amount(values["fee"]) || !valid_retainer_amount(values["wage"]))
		return "The hiring fee or wage is invalid."
	for(var/contract_id in property.retainer_contracts)
		var/list/contract = property.retainer_contracts[contract_id]
		if(contract["name"] == offer["name"])
			return "That retainer is already employed at this property."
	if(!retainer_spawn_turf(property_id))
		return "There is no clear floor inside the property for the retainer."
	return null

/datum/controller/subsystem/housing/proc/can_activate_retainer_contract(property_id, list/values, list/signatures)
	return !retainer_contract_error(property_id, values, signatures)

/datum/controller/subsystem/housing/proc/can_file_retainer_contract(obj/item/paper/housing_document/document, mob/living/user)
	if(!experimental_housing_document_official(user))
		return FALSE
	var/error = retainer_contract_error(document.form_values["property_id"], document.form_values, document.form_signatures)
	if(error)
		to_chat(user, span_warning(error))
		return FALSE
	return TRUE

/datum/controller/subsystem/housing/proc/activate_retainer_contract(document_id, list/document, mob/living/user)
	var/list/values = document["fields"]
	var/list/signatures = document["signatures"]
	var/property_id = values["property_id"]
	if(!can_activate_retainer_contract(property_id, values, signatures))
		return FALSE
	var/datum/experimental_property_record/property = get_property_record(property_id)
	var/list/offers = get_retainer_offers()
	var/list/offer = offers[values["offer"]]
	var/turf/T = retainer_spawn_turf(property_id)
	if(!T)
		return FALSE
	var/list/kit = list()
	for(var/slot in experimental_retainer_kit(offer["profile"]))
		kit += slot
	var/list/contract = list(
		"holder_id" = property.holder_id,
		"name" = offer["name"],
		"profile" = offer["profile"],
		"post" = list(T.x, T.y, T.z),
		"provisions" = null,
		"bed" = null,
		"watch" = TRUE,
		"patrol" = list(),
		"patrolling" = FALSE,
		"guests" = list(),
		"kit" = kit,
		"equipment" = list(),
		"appearance" = null
	)
	if(offer["profile"] == "huntsman")
		contract["arrows"] = experimental_retainer_starting_arrows()
		contract["quiver_type"] = "/obj/item/quiver/household"
	property.retainer_contracts[document_id] = contract
	if(!write_property_record(property))
		property.retainer_contracts -= document_id
		return FALSE
	retainer_offers -= values["offer"]
	if(!spawn_retainer_contract(property, document_id))
		to_chat(user, span_warning("The contract is saved, but the retainer could not deploy. Deployment will be attempted when housing is loaded next round."))
		log_world("EXPERIMENTAL HOUSING: Retainer [document_id] saved but deployment failed at [property_id].")
	log_game("EXPERIMENTAL HOUSING: [key_name(user)] hired [contract["name"]] for '[property_id]' ([document_id]).")
	return TRUE

/datum/controller/subsystem/housing/proc/spawn_retainer_contract(datum/experimental_property_record/property, contract_id)
	var/list/contract = property.retainer_contracts[contract_id]
	if(!valid_retainer_contract(property, contract_id, contract))
		return FALSE
	var/mob/living/carbon/human/species/human/northern/household_guard/existing = live_retainers[contract_id]
	if(existing && !QDELETED(existing))
		return FALSE
	var/turf/T = retainer_spawn_turf(property.property_id, contract["post"])
	if(!T)
		log_world("EXPERIMENTAL HOUSING: No clear floor for retainer '[contract_id]' at '[property.property_id]'.")
		return FALSE
	var/list/profiles = experimental_retainer_profiles()
	var/list/profile = profiles[contract["profile"]]
	var/guard_type = profile["mob_type"]
	var/mob/living/carbon/human/species/human/northern/household_guard/G = new guard_type(T)
	G.retainer_contract_id = contract_id
	G.retainer_property_id = property.property_id
	G.retainer_holder = property.holder_id
	G.retainer_name = contract["name"]
	var/turf/post = experimental_retainer_turf(contract["post"])
	if(!is_retainer_turf(property.property_id, post) || !retainer_floor(post))
		post = T
	G.retainer_post = post
	G.retainer_post_coords = list(post.x, post.y, post.z)
	var/list/provisions = contract["provisions"]
	var/list/bed = contract["bed"]
	G.retainer_provision_coords = islist(provisions) ? provisions.Copy() : null
	G.retainer_bed_coords = islist(bed) ? bed.Copy() : null
	G.retainer_watch_entry = contract["watch"]
	var/list/patrol = contract["patrol"]
	if(islist(patrol))
		for(var/list/coords as anything in patrol)
			var/turf/waypoint = experimental_retainer_turf(coords)
			if(is_retainer_turf(property.property_id, waypoint) && waypoint.z == post.z && retainer_floor(waypoint))
				G.retainer_patrol_route += list(coords.Copy())
	G.retainer_patrolling = contract["patrolling"] && length(G.retainer_patrol_route)
	var/list/guests = contract["guests"]
	G.retainer_guests = guests.Copy()
	var/list/kit = contract["kit"]
	G.retainer_kit = kit.Copy()
	var/list/equipment = contract["equipment"]
	G.retainer_saved_equipment = islist(equipment) ? equipment.Copy() : null
	if(contract["profile"] == "huntsman")
		G.retainer_saved_arrows = contract["arrows"]
		if(istext(contract["quiver_type"]))
			G.retainer_saved_quiver_type = text2path(contract["quiver_type"])
	var/list/appearance = contract["appearance"]
	G.retainer_appearance = islist(appearance) ? appearance.Copy() : null
	live_retainers[contract_id] = G
	return TRUE

/datum/controller/subsystem/housing/proc/load_housing_retainers()
	var/loaded = 0
	for(var/property_id in property_records)
		CHECK_TICK
		var/datum/experimental_property_record/property = property_records[property_id]
		if(blocked_property_saves[property_id] || !property?.holder_id || property.tenure_type == EXP_PROPERTY_TENURE_VACANT)
			continue
		var/count = 0
		for(var/contract_id in property.retainer_contracts)
			if(count >= property.retainer_capacity())
				break
			var/list/document = get_housing_document(contract_id)
			var/list/values = islist(document) ? document["fields"] : null
			var/list/signatures = islist(document) ? document["signatures"] : null
			var/list/holder = islist(signatures) ? signatures["employer"] : null
			if(!islist(document) || document["form"] != "retainer" || !islist(values) || values["property_id"] != property_id || !islist(holder) || holder["ckey"] != property.holder_id)
				log_world("EXPERIMENTAL HOUSING: Retainer '[contract_id]' lacks its matching employment paper.")
				continue
			if(spawn_retainer_contract(property, contract_id))
				count++
				loaded++
	log_world("EXPERIMENTAL HOUSING: Deployed [loaded] contracted retainer\s.")

/datum/controller/subsystem/housing/proc/update_retainer_contract(mob/living/carbon/human/species/human/northern/household_guard/G, list/changes)
	if(!G.retainer_contract_id)
		return TRUE // Uncontracted test guards still accept orders.
	var/datum/experimental_property_record/property = get_property_record(G.retainer_property_id)
	if(!property || property.holder_id != G.retainer_holder)
		return FALSE
	var/contract_id = G.retainer_contract_id
	if(live_retainers[contract_id] != G)
		return FALSE
	var/list/old = property.retainer_contracts[contract_id]
	if(!islist(old))
		return FALSE
	var/list/updated = old.Copy()
	for(var/key in changes)
		if(!(key in list("post", "bed", "provisions", "watch", "guests", "kit", "equipment", "appearance", "arrows", "quiver_type", "patrol", "patrolling")))
			return FALSE
		updated[key] = changes[key]
	if(!valid_retainer_contract(property, contract_id, updated))
		return FALSE
	property.retainer_contracts[contract_id] = updated
	if(!write_property_record(property))
		property.retainer_contracts[contract_id] = old
		return FALSE
	return TRUE

/datum/controller/subsystem/housing/proc/retire_live_retainer(contract_id)
	var/mob/living/carbon/human/species/human/northern/household_guard/G = live_retainers[contract_id]
	live_retainers -= contract_id
	if(!G || QDELETED(G))
		return
	G.retainer_contract_id = null
	G.retainer_drop_donated_equipment()
	qdel(G)

/datum/controller/subsystem/housing/proc/end_retainer_contract(property_id, contract_id, reason, remove_mob = TRUE)
	var/datum/experimental_property_record/property = get_property_record(property_id)
	var/list/contract = property ? property.retainer_contracts[contract_id] : null
	if(!islist(contract))
		return FALSE
	property.retainer_contracts -= contract_id
	if(!write_property_record(property))
		if(reason != "died")
			property.retainer_contracts[contract_id] = contract
			return FALSE
		// Death is final even if disk I/O failed. Shutdown will retry the updated property record.
		log_world("EXPERIMENTAL HOUSING: Could not immediately record death of '[contract_id]'; will retry at shutdown.")
	if(remove_mob)
		retire_live_retainer(contract_id)
	else
		live_retainers -= contract_id
	log_game("EXPERIMENTAL HOUSING: Retainer [contract["name"]] ([contract_id]) [reason] at '[property_id]'.")
	return TRUE

/datum/controller/subsystem/housing/proc/snapshot_roundend_retainers()
	for(var/contract_id in live_retainers)
		var/mob/living/carbon/human/species/human/northern/household_guard/G = live_retainers[contract_id]
		if(G && !QDELETED(G) && G.stat != DEAD && G.retainer_ready && G.retainer_outfit_ready)
			G.retainer_snapshot_roundend()

/datum/controller/subsystem/housing/proc/save_housing_retainers()
	for(var/contract_id in live_retainers.Copy())
		var/mob/living/carbon/human/species/human/northern/household_guard/G = live_retainers[contract_id]
		if(!G || QDELETED(G))
			continue
		if(G.stat == DEAD)
			end_retainer_contract(G.retainer_property_id, contract_id, "died", FALSE)
			continue
		if(!G.retainer_ready || !G.retainer_outfit_ready)
			continue
		var/datum/experimental_property_record/property = get_property_record(G.retainer_property_id)
		var/list/contract = property ? property.retainer_contracts[contract_id] : null
		if(!valid_retainer_contract(property, contract_id, contract))
			continue
		if(is_property_turf(property.property_id, experimental_retainer_turf(G.retainer_post_coords)))
			contract["post"] = G.retainer_post_coords.Copy()
		contract["kit"] = G.retainer_current_kit()
		contract["equipment"] = G.retainer_current_donated_equipment()
		contract["appearance"] = G.retainer_current_appearance()
		if(G.retainer_profile == "huntsman")
			contract["arrows"] = G.retainer_current_arrows()
			contract["quiver_type"] = G.retainer_current_quiver_type()
