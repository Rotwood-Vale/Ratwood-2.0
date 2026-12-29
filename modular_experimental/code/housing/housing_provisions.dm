// A drawer stores immutable food records, not live food atoms. This pauses all
// spoilage, reactions and cooking while stored and prevents other storage/food
// interfaces from modifying an item behind the persistence transaction.
#define EXP_PROVISION_CAPACITY 70 // Two ordinary 5 x 7 backpacks.
#define EXP_PROVISION_PLAN "provision_drawer"

/datum/controller/subsystem/housing
	var/list/estate_provision_orders = list()
	var/list/live_estate_provisions = list()

/datum/controller/subsystem/housing/proc/provision_slot_path(serial, slot)
	if(!experimental_construction_serial_valid(serial) || !isnum(slot) || slot != round(slot) || slot < 1 || slot > EXP_PROVISION_CAPACITY)
		return null
	return experimental_housing_scoped_path(EXP_ESTATE_CONSTRUCTION_DIR, "provision-[serial]-[slot].json")

/proc/experimental_provision_cells(width, height)
	if(!isnum(width) || !isnum(height) || width <= 0 || height <= 0)
		return 0
	var/w = CEILING(width / world.icon_size, 1)
	var/h = CEILING(height / world.icon_size, 1)
	if(!((w <= 10 && h <= 7) || (w <= 7 && h <= 10)))
		return 0
	return w * h

// Only plain associative reagent metadata (e.g. nutriment tastes) is safe to
// serialize. Never strip unknown or datum-valued data from an accepted food.
/proc/experimental_provision_plain_data(value)
	if(isnull(value))
		return TRUE
	if(!islist(value) || length(value) > 64)
		return FALSE
	var/list/values = value
	for(var/key in values)
		if(!istext(key) || length(key) > 160)
			return FALSE
		var/v = values[key]
		if(!isnum(v) && (!istext(v) || length(v) > 512))
			return FALSE
	return TRUE

/proc/experimental_provision_numeric_fields()
	var/static/list/fields = list("bitecount", "bitesize", "warming", "rotprocess", "cooking", "cooktime", "burning", "burntime", "dry", "slices_num", "fat_yield", "faretype", "foodtype", "portable", "junkiness", "ingredient_size", "slice_batch", "dunkable", "dunk_amount", "in_container", "short_cooktime", "long_cooktime", "obj_integrity", "max_integrity", "looted", "unmintable", "from_stockpile", "renamedByPlayer")
	return fields

/proc/experimental_provision_text_fields()
	var/static/list/fields = list("name", "desc", "icon_state", "color", "eatverb", "slice_name", "original_name")
	return fields

/proc/experimental_provision_path_fields()
	var/static/list/fields = list("eat_effect" = /datum/status_effect, "extra_eat_effect" = /datum/status_effect, "slice_path" = /obj/item, "trash" = /obj/item, "dried_type" = /obj/item, "cooked_type" = /obj/item, "fried_type" = /obj/item, "deep_fried_type" = /obj/item, "become_rot_type" = /obj/item)
	return fields

/proc/experimental_provision_valid_reagents(list/entries, max_volume, with_data = TRUE)
	if(!islist(entries) || length(entries) > 64)
		return FALSE
	var/total = 0
	var/list/seen = list()
	for(var/entry in entries)
		if(!islist(entry))
			return FALSE
		var/list/R = entry
		if(!istext(R["type"]))
			return FALSE
		var/path = text2path(R["type"])
		if(!ispath(path, /datum/reagent) || !GLOB.chemical_reagents_list[path] || seen[path] || !isnum(R["amount"]) || R["amount"] < 0 || (with_data && R["amount"] == 0))
			return FALSE
		if(with_data && !experimental_provision_plain_data(R["data"]))
			return FALSE
		seen[path] = TRUE
		total += R["amount"]
	return total <= max_volume + 0.0001

/proc/experimental_provision_valid_food(list/data)
	if(!islist(data) || data["version"] != 1 || !istext(data["type"]) || !ispath(text2path(data["type"]), /obj/item/reagent_containers/food/snacks))
		return FALSE
	if(!experimental_provision_cells(data["width"], data["height"]) || !isnum(data["volume"]) || data["volume"] <= 0 || data["volume"] > 500 || !isnum(data["temperature"]) || data["temperature"] <= 0 || data["temperature"] > 10000)
		return FALSE
	var/list/state = data["state"]
	if(!islist(state) || !isnum(state["bitecount"]) || !isnum(state["bitesize"]) || state["bitecount"] < 0 || state["bitesize"] <= state["bitecount"] || state["bitecount"] != round(state["bitecount"]) || state["bitesize"] > 100 || state["bitesize"] != round(state["bitesize"]))
		return FALSE
	for(var/field in experimental_provision_numeric_fields())
		if(!isnull(state[field]) && (!isnum(state[field]) || abs(state[field]) > 100000000))
			return FALSE
	for(var/field in experimental_provision_text_fields())
		if(!isnull(state[field]) && (!istext(state[field]) || length(state[field]) > 4000))
			return FALSE
	if(!istext(state["name"]) || !length(state["name"]))
		return FALSE
	var/list/path_fields = experimental_provision_path_fields()
	for(var/field in path_fields)
		if(!isnull(state[field]) && (!istext(state[field]) || !ispath(text2path(state[field]), path_fields[field])))
			return FALSE
	if(!experimental_provision_plain_data(data["tastes"]) || !length(data["reagents"]) || !experimental_provision_valid_reagents(data["reagents"], data["volume"]) || !experimental_provision_valid_reagents(data["initial_reagents"], 500, FALSE))
		return FALSE
	return TRUE

/proc/experimental_provision_serialize(obj/item/reagent_containers/food/snacks/F)
	if(!istype(F) || QDELETED(F) || F.obj_destroyed || F.anchored || length(F.contents) || !F.reagents?.total_volume || (F.item_flags & (ABSTRACT|DROPDEL)) || (F.flags_1 & HOLOGRAM_1) || HAS_TRAIT(F, TRAIT_NODROP) || F.GetComponent(/datum/component/conjured_item))
		return null
	// Storing something already spoiled cannot make it fresh again.
	if(F.eat_effect == /datum/status_effect/debuff/rotfood || (F.rotprocess && F.warming < -F.rotprocess))
		return null
	var/obj/item/reagent_containers/food/snacks/rogue/meal = F
	if(istype(meal) && (meal.active_recipe || meal.current_step != 1 || meal.process_step != initial(meal.process_step)))
		return null
	if(F.icon != initial(F.icon) || !experimental_provision_plain_data(F.tastes) || F.GetComponent(/datum/component/magic_item) || F.GetComponent(/datum/component/enchanted_weapon) || F.GetComponent(/datum/component/skill_blessed) || F.GetComponent(/datum/component/cursed_item))
		return null
	var/list/state = list()
	for(var/field in experimental_provision_numeric_fields())
		state[field] = F.vars[field]
	for(var/field in experimental_provision_text_fields())
		state[field] = F.vars[field]
	for(var/field in experimental_provision_path_fields())
		var/value = F.vars[field]
		if(!isnull(value) && !ispath(value))
			return null
		state[field] = isnull(value) ? null : "[value]"
	var/list/reagents = list()
	for(var/datum/reagent/R in F.reagents.reagent_list)
		if(!experimental_provision_plain_data(R.data))
			return null
		reagents += list(list("type" = "[R.type]", "amount" = R.volume, "data" = R.data?.Copy()))
	var/list/initial_reagents = list()
	for(var/path in F.list_reagents)
		if(!ispath(path, /datum/reagent))
			return null
		initial_reagents += list(list("type" = "[path]", "amount" = F.list_reagents[path]))
	var/list/data = list(
		"version" = 1,
		"type" = "[F.type]",
		"width" = F.grid_width,
		"height" = F.grid_height,
		"volume" = F.reagents.maximum_volume,
		"temperature" = F.reagents.chem_temp,
		"state" = state,
		"reagents" = reagents,
		"initial_reagents" = initial_reagents,
		"tastes" = F.tastes?.Copy()
	)
	return experimental_provision_valid_food(data) ? data : null

/proc/experimental_provision_restore(list/data, atom/location)
	if(!experimental_provision_valid_food(data))
		return null
	var/path = text2path(data["type"])
	var/obj/item/reagent_containers/food/snacks/F = new path(location)
	if(QDELETED(F) || !F.reagents || length(F.contents))
		if(!QDELETED(F))
			qdel(F)
		return null
	// Never retain the constructor's fresh/full reagents.
	F.reagents.clear_reagents()
	F.reagents.maximum_volume = data["volume"]
	F.volume = data["volume"]
	for(var/list/entry as anything in data["reagents"])
		var/reagent = text2path(entry["type"])
		var/list/reagent_data = entry["data"]
		if(!F.reagents.add_reagent(reagent, entry["amount"], reagent_data?.Copy(), data["temperature"], no_react = TRUE) || abs(F.reagents.get_reagent_amount(reagent) - entry["amount"]) > 0.0001)
			qdel(F)
			return null
	F.reagents.chem_temp = data["temperature"]
	F.list_reagents = list()
	for(var/list/entry as anything in data["initial_reagents"])
		F.list_reagents[text2path(entry["type"])] = entry["amount"]
	var/list/state = data["state"]
	for(var/field in experimental_provision_numeric_fields())
		F.vars[field] = state[field]
	for(var/field in experimental_provision_text_fields())
		F.vars[field] = state[field]
	for(var/field in experimental_provision_path_fields())
		F.vars[field] = isnull(state[field]) ? null : text2path(state[field])
	var/list/tastes = data["tastes"]
	F.tastes = tastes?.Copy()
	F.grid_width = data["width"]
	F.grid_height = data["height"]
	F.atc_sealed = TRUE
	F.sellprice = 0
	return F

/proc/experimental_provision_retainer_food(list/data)
	var/list/state = data["state"]
	if(state["eat_effect"] in list("[/datum/status_effect/debuff/rotfood]", "[/datum/status_effect/debuff/burnedfood]", "[/datum/status_effect/debuff/uncookedfood]"))
		return FALSE
	for(var/list/entry as anything in data["reagents"])
		var/datum/reagent/consumable/R = GLOB.chemical_reagents_list[text2path(entry["type"])]
		if(istype(R) && R.nutriment_factor > 0)
			return TRUE
	return FALSE

/obj/structure/estate_provision_drawer
	name = "Provisioner's Drawer"
	desc = "An enchanted pantry that keeps stored food fresh. Its hidden water supply serves only household retainers."
	icon = 'icons/roguetown/misc/structure.dmi'
	icon_state = "drawer2"
	anchored = TRUE
	density = TRUE
	resistance_flags = INDESTRUCTIBLE
	var/provision_property_id
	var/provision_order_id
	var/list/provision_records = list()
	var/list/provision_record_hashes = list()
	var/provision_unavailable = FALSE
	var/provision_busy = FALSE

/obj/structure/estate_provision_drawer/proc/provision_ready(ignore_busy = FALSE)
	return !QDELETED(src) && !provision_unavailable && (ignore_busy || !provision_busy) && provision_order_id && SShousing?.live_estate_provisions[provision_property_id] == src && !SShousing.blocked_property_saves[provision_property_id] && SShousing.is_retainer_turf(provision_property_id, get_turf(src))

/obj/structure/estate_provision_drawer/proc/provision_used_cells()
	var/used = 0
	for(var/list/data as anything in provision_records)
		if(data)
			used += experimental_provision_cells(data["width"], data["height"])
	return used

/obj/structure/estate_provision_drawer/proc/provision_load()
	provision_records.len = EXP_PROVISION_CAPACITY
	provision_record_hashes.len = EXP_PROVISION_CAPACITY
	for(var/slot in 1 to EXP_PROVISION_CAPACITY)
		var/path = SShousing.provision_slot_path(provision_order_id, slot)
		if(!fexists(path))
			continue
		var/raw = file2text(path)
		var/list/data = safe_json_decode(raw)
		if(!experimental_provision_valid_food(data) || data["serial"] != provision_order_id || data["slot"] != slot)
			provision_unavailable = TRUE
			log_world("EXPERIMENTAL HOUSING: Invalid provision record '[path]'; drawer disabled, data retained.")
			return
		provision_records[slot] = data
		provision_record_hashes[slot] = md5(raw)
	if(provision_used_cells() > EXP_PROVISION_CAPACITY)
		provision_unavailable = TRUE
		log_world("EXPERIMENTAL HOUSING: Over-capacity provision drawer '[provision_order_id]'; data retained.")

/obj/structure/estate_provision_drawer/proc/provision_store(obj/item/reagent_containers/food/snacks/F)
	if(!provision_ready() || !istype(F) || !isturf(F.loc) || (get_turf(F) != get_turf(src) && !Adjacent(F)))
		return FALSE
	var/list/data = experimental_provision_serialize(F)
	if(!data || provision_used_cells() + experimental_provision_cells(data["width"], data["height"]) > EXP_PROVISION_CAPACITY)
		return FALSE
	for(var/slot in 1 to EXP_PROVISION_CAPACITY)
		var/path = SShousing.provision_slot_path(provision_order_id, slot)
		if(provision_records[slot] || fexists(path))
			continue
		data["serial"] = provision_order_id
		data["slot"] = slot
		// Commit before consuming the world item. There are no sleeping calls here.
		if(!SShousing.write_construction_marker(path, data))
			return FALSE
		provision_records[slot] = data
		provision_record_hashes[slot] = md5(file2text(path))
		qdel(F)
		return TRUE
	return FALSE

/obj/structure/estate_provision_drawer/proc/provision_take(slot, list/expected, mob/living/user)
	if(!provision_ready() || !isnum(slot) || slot < 1 || slot > EXP_PROVISION_CAPACITY || slot != round(slot) || !expected || provision_records[slot] != expected)
		return null
	if(!provision_can_withdraw(user))
		return null
	var/path = SShousing.provision_slot_path(provision_order_id, slot)
	if(!fexists(path) || md5(file2text(path)) != provision_record_hashes[slot])
		provision_unavailable = TRUE
		log_world("EXPERIMENTAL HOUSING: Provision slot '[path]' changed unexpectedly; drawer disabled.")
		return null
	// Create privately, then remove the durable record before exposing the item.
	provision_busy = TRUE
	var/obj/item/reagent_containers/food/snacks/F = experimental_provision_restore(expected, src)
	if(!F)
		provision_busy = FALSE
		return null
	if(!provision_ready(TRUE) || !provision_can_withdraw(user, TRUE) || provision_records[slot] != expected || md5(file2text(path)) != provision_record_hashes[slot])
		qdel(F)
		provision_busy = FALSE
		return null
	if(!fdel(path) || fexists(path))
		qdel(F)
		provision_busy = FALSE
		return null
	provision_records[slot] = null
	provision_record_hashes[slot] = null
	F.forceMove(get_turf(src))
	provision_busy = FALSE
	if(QDELETED(F))
		return null
	if(F.rotprocess && !initial(F.rotprocess))
		F.begin_rotting()
	return F

/obj/structure/estate_provision_drawer/examine(mob/user)
	. = ..()
	. += span_notice("Food storage: [provision_used_cells()]/[EXP_PROVISION_CAPACITY] backpack cells. Use food on the drawer to store it, or open it with an empty hand to take food.")
	if(provision_unavailable)
		. += span_warning("The drawer's records require staff attention.")

/obj/structure/estate_provision_drawer/attackby(obj/item/I, mob/living/user, params)
	if(!istype(I, /obj/item/reagent_containers/food/snacks))
		to_chat(user, span_warning("Only food can be stored here."))
		return TRUE
	if(!provision_ready() || !user?.client || !user.canUseTopic(src, BE_CLOSE) || !user.is_holding(I))
		return TRUE
	var/list/data = experimental_provision_serialize(I)
	if(!data || provision_used_cells() + experimental_provision_cells(data["width"], data["height"]) > EXP_PROVISION_CAPACITY)
		to_chat(user, span_warning("This food cannot be preserved, or the drawer is full."))
		return TRUE
	if(!user.dropItemToGround(I))
		return TRUE
	var/food_name = I.name
	if(!provision_store(I))
		to_chat(user, span_warning("The food could not be recorded; it remains on the ground."))
		return TRUE
	user.visible_message(span_notice("[user] stores [food_name] in [src]."))
	playsound(src, 'sound/misc/chestclose.ogg', 50, FALSE)
	return TRUE

/obj/structure/estate_provision_drawer/attack_hand(mob/living/user)
	if(..() || !provision_ready() || !user?.client || !user.canUseTopic(src, BE_CLOSE))
		return
	var/list/options = list()
	var/list/records = list()
	for(var/slot in 1 to EXP_PROVISION_CAPACITY)
		var/list/data = provision_records[slot]
		if(!data)
			continue
		var/list/state = data["state"]
		var/label = "[slot]. [state["name"]] ([state["bitesize"] - state["bitecount"]] bites)"
		options[label] = slot
		records[label] = data
	if(!length(options))
		to_chat(user, span_notice("The drawer is empty."))
		return
	playsound(src, 'sound/misc/chestopen.ogg', 50, FALSE)
	var/selection = input(user, "Take which food?", "Provisioner's Drawer") as null|anything in options
	if(!selection || QDELETED(src) || QDELETED(user) || !user.client || !user.canUseTopic(src, BE_CLOSE))
		return
	var/obj/item/reagent_containers/food/snacks/F = provision_take(options[selection], records[selection], user)
	if(!F)
		to_chat(user, span_warning("That food is no longer available."))
		return
	user.put_in_hands(F)
	user.visible_message(span_notice("[user] takes [F] from [src]."))

/obj/structure/estate_provision_drawer/proc/provision_retainer_allowed(mob/living/carbon/human/species/human/northern/household_guard/G, require_reach = FALSE, ignore_busy = FALSE)
	if(!provision_ready(ignore_busy) || !istype(G) || QDELETED(G) || G.client || G.mode != NPC_AI_IDLE || !G.retainer_ready || !G.retainer_holder || G.retainer_property_id != provision_property_id || G.IsDeadOrIncap() || !G.retainer_contains(get_turf(G)))
		return FALSE
	var/datum/experimental_property_record/property = SShousing.get_property_record(provision_property_id)
	if(property?.holder_id != G.retainer_holder || !SShousing.property_entry_paid(property))
		return FALSE
	return !require_reach || ((Adjacent(G) || get_turf(G) == get_turf(src)) && G.retainer_contains(get_turf(src)))

/obj/structure/estate_provision_drawer/proc/provision_can_withdraw(mob/living/user, ignore_busy = FALSE)
	if(QDELETED(user))
		return FALSE
	if(user.client)
		return user.canUseTopic(src, BE_CLOSE)
	return provision_retainer_allowed(user, TRUE, ignore_busy)

/obj/structure/estate_provision_drawer/proc/provision_food_slot()
	for(var/slot in 1 to EXP_PROVISION_CAPACITY)
		var/list/data = provision_records[slot]
		if(data && experimental_provision_retainer_food(data))
			return slot
	return null

/obj/structure/estate_provision_drawer/proc/provision_retainer_use(mob/living/carbon/human/species/human/northern/household_guard/G)
	if(!provision_retainer_allowed(G, TRUE))
		return FALSE
	if(G.hydration <= HYDRATION_LEVEL_SMALLTHIRST)
		// No reagent holder or extractable object exists; only this NPC gains hydration.
		G.set_hydration(HYDRATION_LEVEL_HYDRATED)
		G.visible_message(span_notice("[G] takes a drink from [src]."))
		playsound(src, 'sound/items/drink_gen (1).ogg', 40, FALSE)
		return TRUE
	if(G.nutrition > NUTRITION_LEVEL_HUNGRY + 100)
		return FALSE
	var/slot = provision_food_slot()
	if(!slot)
		return FALSE
	var/obj/item/reagent_containers/food/snacks/F = provision_take(slot, provision_records[slot], G)
	if(!F)
		return FALSE
	// Normal food mechanics expect the eater to be holding the meal. Several
	// meals replace themselves with a smaller portion in the active hand.
	var/list/previously_held = G.held_items.Copy()
	G.put_in_hands(F)
	if(F.loc != G || !G.get_held_index_of_item(F) || !F.canconsume(G, G, TRUE))
		if(F.loc == G)
			G.dropItemToGround(F)
		if(!QDELETED(F) && isturf(F.loc))
			provision_store(F)
		return FALSE
	G.a_intent = INTENT_HELP
	G.cmode = FALSE
	F.attack(G, G)
	// Preserve the remaining portion rather than spending a whole meal per bite.
	// Also collect a replacement portion produced by On_Consume (e.g. bread).
	var/list/leftovers = list()
	if(!QDELETED(F))
		leftovers |= F
	for(var/obj/item/reagent_containers/food/snacks/remaining in G.held_items)
		if(!(remaining in previously_held))
			leftovers |= remaining
	for(var/obj/item/reagent_containers/food/snacks/remaining as anything in leftovers)
		if(QDELETED(remaining))
			continue
		if(remaining.loc == G)
			G.dropItemToGround(remaining)
		if(isturf(remaining.loc) && remaining.reagents?.total_volume)
			provision_store(remaining)
	return TRUE

/obj/structure/estate_provision_drawer/deconstruct(disassembled = TRUE)
	// The receipt and food must survive a failed/forced deconstruction.
	if(provision_order_id)
		if(provision_unavailable || provision_busy || provision_used_cells() || SShousing.live_estate_provisions[provision_property_id] != src)
			obj_destroyed = FALSE
			obj_integrity = max(1, obj_integrity)
			return
		if(!SShousing.write_construction_marker(SShousing.construction_demolition_path(provision_order_id), list("version" = 1, "serial" = provision_order_id, "property_id" = provision_property_id)))
			obj_destroyed = FALSE
			obj_integrity = max(1, obj_integrity)
			return
		SShousing.estate_provision_orders -= provision_property_id
	return ..()

/obj/structure/estate_provision_drawer/Destroy()
	if(SShousing && provision_property_id && SShousing.live_estate_provisions[provision_property_id] == src)
		SShousing.live_estate_provisions -= provision_property_id
	return ..()

/datum/controller/subsystem/housing/proc/spawn_estate_provision_drawer(list/data, turf/T)
	var/obj/structure/estate_provision_drawer/D = new(T)
	D.provision_property_id = data["property_id"]
	D.provision_order_id = data["serial"]
	live_estate_provisions[D.provision_property_id] = D
	D.provision_load()
	return D

/datum/controller/subsystem/housing/proc/load_estate_provision_drawer(list/data)
	var/property_id = data["property_id"]
	if(estate_provision_orders[property_id])
		log_world("EXPERIMENTAL HOUSING: Duplicate provision drawer receipt for '[property_id]'.")
		return
	estate_provision_orders[property_id] = data["serial"]
	var/turf/T = locate(data["x"], data["y"], data["z"])
	if(blocked_property_saves[property_id] || !is_retainer_turf(property_id, T) || !nexus_tile_clear(T))
		log_world("EXPERIMENTAL HOUSING: Provision drawer '[data["serial"]]' cannot restore at its saved position; receipt and food retained.")
		return
	spawn_estate_provision_drawer(data, T)

/proc/experimental_provision_materials(turf/T)
	var/list/requirements = list(/obj/item/natural/wood/plank = 3, /obj/item/ingot/iron = 1)
	var/list/materials = list()
	for(var/obj/item/I in T)
		if(QDELETED(I) || (I.flags_1 & HOLOGRAM_1) || !I.can_craft_with())
			continue
		if(requirements[I.type] > 0)
			requirements[I.type]--
			materials += I
	for(var/path in requirements)
		if(requirements[path] > 0)
			return null
	return materials

/datum/controller/subsystem/housing/proc/can_build_provision_drawer(obj/item/paper/housing_blueprint/paper, turf/T, mob/living/user, property_id)
	if(QDELETED(paper) || QDELETED(user) || !ishuman(user) || !user.client || user.stat != CONSCIOUS || !user.mind || !user.is_holding(paper) || paper.folded || paper.mailer || paper.trapped || (paper.resistance_flags & ON_FIRE))
		return FALSE
	if(SSticker.current_state != GAME_STATE_PLAYING || HAS_TRAIT(user, TRAIT_CURSE_MALUM) || user.get_skill_level(/datum/skill/craft/carpentry) < SKILL_LEVEL_APPRENTICE)
		return FALSE
	if(!T || !user.canUseTopic(T, BE_CLOSE) || !is_retainer_turf(property_id, T) || get_property_id_at_turf(get_turf(user)) != property_id || blocked_property_saves[property_id])
		return FALSE
	if(!experimental_housing_can_build(user, T) || estate_provision_orders[property_id] || !nexus_tile_clear(T) || !get_usable_blueprint(paper, property_id, EXP_PROVISION_PLAN))
		return FALSE
	for(var/obj/structure/fluff/traveltile/TT in range(7, user))
		if(TT.craftblock)
			return FALSE
	return TRUE

/obj/item/paper/housing_blueprint/proc/build_provision_drawer(turf/T, mob/living/user, property_id)
	if(user.doing)
		return TRUE
	if(!SShousing.can_build_provision_drawer(src, T, user, property_id))
		to_chat(user, span_warning("I need apprentice carpentry, a valid Provisioner's Drawer plan and a clear main-estate tile. Only one drawer may stand per estate."))
		return TRUE
	var/list/materials = experimental_provision_materials(T)
	if(!materials)
		to_chat(user, span_warning("I need three loose planks and one iron ingot on the construction tile."))
		return TRUE
	user.visible_message(span_notice("[user] begins assembling a Provisioner's Drawer."))
	if(!do_after(user, 8 SECONDS, target = T) || !SShousing.can_build_provision_drawer(src, T, user, property_id))
		return TRUE
	materials = experimental_provision_materials(T)
	if(!materials)
		return TRUE
	var/serial = blueprint_order_id
	var/list/data = list("version" = 1, "serial" = serial, "property_id" = property_id, "plan" = EXP_PROVISION_PLAN, "x" = T.x, "y" = T.y, "z" = T.z)
	if(!SShousing.write_construction_marker(SShousing.construction_receipt_path(serial), data))
		to_chat(user, span_warning("The estate records could not be updated. Nothing has been spent."))
		return TRUE
	SShousing.estate_provision_orders[property_id] = serial
	for(var/obj/item/I as anything in materials)
		qdel(I)
	var/obj/structure/estate_provision_drawer/D = SShousing.spawn_estate_provision_drawer(data, T)
	D.add_fingerprint(user)
	log_game("EXPERIMENTAL HOUSING: [key_name(user)] built provision drawer '[serial]' at '[property_id]'.")
	user.visible_message(span_notice("[user] finishes building [D]."))
	qdel(src)
	return TRUE

#undef EXP_PROVISION_PLAN
#undef EXP_PROVISION_CAPACITY
