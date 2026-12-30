// Exercise the real map writer and parser without applying a template to live turfs.
/datum/unit_test/housing_regions
	var/estate_id = "__housing_region_test"
	var/list/registered = list()

/datum/unit_test/housing_regions/Run()
	var/turf/west = run_loc_floor_bottom_left
	var/turf/house = locate(west.x + 1, west.y + 1, west.z)
	var/turf/east = locate(west.x + 3, west.y + 1, west.z)
	var/turf/cellar = locate(west.x + 5, west.y + 1, west.z)
	TEST_ASSERT(!SShousing.property_positions[estate_id], "Test property ID in use")
	for(var/turf/T as anything in list(house, east, cellar, west))
		TEST_ASSERT(T && !SShousing.get_property_id_at_turf(T), "Need unregistered test turfs")
	for(var/turf/T as anything in list(house, east, cellar))
		TEST_ASSERT(SShousing.register_property_turf(estate_id, T, T == cellar ? "basement" : "main"), "Registration failed")
		registered += T
	var/list/maps = SShousing.property_floor_maps(estate_id)
	TEST_ASSERT_EQUAL(length(maps), 2, "Disconnected rooms need independent origins")
	TEST_ASSERT(!SShousing.is_retainer_turf(estate_id, cellar), "Retainers should stay upstairs")
	TEST_ASSERT(SShousing.register_property_turf(estate_id, west), "Expansion failed")
	registered += west
	var/list/plan = SShousing.prepare_property_maps(estate_id, maps)
	TEST_ASSERT_EQUAL(length(plan), 2, "Old save should still fit")
	var/list/restored = list()
	for(var/list/entry as anything in plan)
		restored += entry["tiles"]
	TEST_ASSERT_EQUAL(length(restored), 3, "Do not clear holes or new tiles")
	TEST_ASSERT((house in restored) && (east in restored) && (cellar in restored), "Expansion moved the old tiles")
	var/list/duplicate = maps.Copy()
	duplicate += list(maps[1])
	TEST_ASSERT(!SShousing.prepare_property_maps(estate_id, duplicate), "Duplicate destinations accepted")
	var/list/part = maps[1]
	part["region"] = "wrong_region"
	TEST_ASSERT(!SShousing.prepare_property_maps(estate_id, maps), "Mismatched region accepted")

/datum/unit_test/housing_regions/Destroy()
	for(var/turf/T as anything in registered)
		var/position_key = "[T.x],[T.y],[T.z]"
		SShousing.property_by_position -= position_key
		SShousing.property_by_turf -= T
		SShousing.property_regions -= position_key
	if(length(registered))
		SShousing.property_positions -= estate_id
		SShousing.property_turfs -= estate_id
		SShousing.property_file_ids -= LOWER_TEXT(sanitize_filename(estate_id))
	return ..()

// Map identity is independent of the vote name, and detached rooms use the base map.
/datum/unit_test/housing_map_namespace/Run()
	var/datum/map_config/config = new
	config.map_path = "map_files/rockhill"
	config.map_file = "rockhill.dmm"
	TEST_ASSERT_EQUAL(experimental_housing_map_scope(config), "rockhill", "Rockhill scope")
	config.map_name = "A renamed map"
	TEST_ASSERT_EQUAL(experimental_housing_map_scope(config), "rockhill", "Display name changed identity")
	config.map_path = "map_files/dun_world"
	config.map_file = "dun_world.dmm"
	TEST_ASSERT_EQUAL(experimental_housing_map_scope(config), "dun_world", "Dun World scope")
	config.map_path = "map_files/roguetest"
	config.map_file = "roguetest.dmm"
	TEST_ASSERT_EQUAL(experimental_housing_map_scope(config), "roguetest", "Development scope")
	config.map_path = "custom"
	config.map_file = "one.dmm"
	var/custom_scope = experimental_housing_map_scope(config)
	config.map_file = "two.dmm"
	TEST_ASSERT(custom_scope != experimental_housing_map_scope(config), "Custom maps share estate saves")
	qdel(config)

	var/scope = experimental_housing_scope()
	var/estate_id = "namespacetest"
	TEST_ASSERT_EQUAL(experimental_property_get_record_path(estate_id), "modular_experimental/data/housing/records/[scope]--[estate_id].json", "Record scope")
	TEST_ASSERT_EQUAL(experimental_property_get_save_path(estate_id), "modular_experimental/data/housing/properties/[scope]--[estate_id].dmm", "Legacy map scope")
	TEST_ASSERT_EQUAL(SShousing.property_snapshot_path(estate_id, 0), "modular_experimental/data/housing/properties/[scope]--[estate_id].[md5(estate_id)].0.json", "Snapshot scope")
	TEST_ASSERT_EQUAL(experimental_safe_get_slot_path(estate_id, 1), "modular_experimental/data/housing/safes/[scope]--[estate_id]_slot_1.json", "Safe scope")
	TEST_ASSERT_EQUAL(experimental_property_make_lock_id(estate_id), "housing_[scope]_[estate_id]", "Lock scope")

/datum/unit_test/housing_access_and_prices/Run()
	TEST_ASSERT_EQUAL(experimental_housing_minimum_purchase_price(EXP_PROPERTY_TYPE_APARTMENT), 2500, "Apartment minimum")
	TEST_ASSERT_EQUAL(experimental_housing_minimum_purchase_price(EXP_PROPERTY_TYPE_HOME), 7500, "Home minimum")
	TEST_ASSERT_EQUAL(experimental_housing_minimum_purchase_price(EXP_PROPERTY_TYPE_MANSION), 12500, "Mansion minimum")
	TEST_ASSERT_EQUAL(experimental_housing_minimum_rent(EXP_PROPERTY_TYPE_APARTMENT), 125, "Apartment rent")
	TEST_ASSERT_EQUAL(experimental_housing_minimum_rent(EXP_PROPERTY_TYPE_HOME), 375, "Home rent")
	TEST_ASSERT_EQUAL(experimental_housing_minimum_rent(EXP_PROPERTY_TYPE_MANSION), 625, "Mansion rent")
	var/datum/experimental_property_record/record = new("__housing_access_test", EXP_PROPERTY_TYPE_HOME)
	record.holder_id = "testowner"
	record.holder_name = "Test Owner"
	record.tenure_type = EXP_PROPERTY_TENURE_OWNED
	record.owned_purchase_price = 15000
	record.household_members["testmember"] = "Test Member"
	TEST_ASSERT_EQUAL(record.get_land_tax_amount(), 300, "2% land tax uses actual purchase price")
	var/list/data = record.to_list()
	var/list/members = data["household_members"]
	TEST_ASSERT_EQUAL(members["testmember"], "Test Member", "Membership serialized")
	var/list/catalogue = experimental_housing_blueprint_catalogue()
	var/list/nexus = catalogue["nexus1"]
	TEST_ASSERT_EQUAL(nexus["price"], 5000, "Nexus price remains unchanged")
	var/list/bell = catalogue["alarm_bell"]
	TEST_ASSERT_EQUAL(bell["price"], 2500, "Alarm bell price")
	qdel(record)

/datum/unit_test/housing_quarantine/Run()
	var/estate_id = "__housing_quarantine_test"
	var/datum/experimental_property_record/record = new(estate_id, EXP_PROPERTY_TYPE_HOME)
	record.holder_id = "testowner"
	record.holder_name = "Test Owner"
	record.tenure_type = EXP_PROPERTY_TENURE_OWNED
	SShousing.property_records[estate_id] = record
	TEST_ASSERT(SShousing.property_entry_paid(record), "Lawful entry should be allowed")
	SShousing.blocked_property_saves[estate_id] = TRUE
	var/blocked_entry = !SShousing.property_entry_paid(record)
	var/blocked_record = !SShousing.get_property_record(estate_id)
	var/blocked_write = !SShousing.write_property_record(record)
	SShousing.blocked_property_saves -= estate_id
	SShousing.property_records -= estate_id
	qdel(record)
	TEST_ASSERT(blocked_entry && blocked_record && blocked_write, "Quarantined estates must not accept entry, transactions or writes")

/datum/unit_test/housing_item_persistence/Run()
	var/obj/item/roguekey/key = allocate(/obj/item/roguekey/landwarden)
	var/obj/item/quiver/quiver = allocate(/obj/item/quiver)
	var/obj/item/royal_permanence_seal/seal = allocate(/obj/item/royal_permanence_seal)
	for(var/obj/item/I as anything in list(key, quiver, seal))
		TEST_ASSERT(!I.experimental_can_persist_in_property(), "Restricted item entered estate snapshot")
		TEST_ASSERT(!I.experimental_can_persist_in_safe(), "Restricted item entered persistent safe")
		TEST_ASSERT(!I.experimental_housing_can_seal(), "Restricted item eligible for royal seal")
		I.housing_sealed = TRUE
		TEST_ASSERT(!I.experimental_can_persist_in_property(), "Seal bypassed a hard restriction")

/datum/unit_test/housing_provisions_roundtrip/Run()
	var/obj/item/reagent_containers/food/snacks/F = allocate(/obj/item/reagent_containers/food/snacks/rogue/bread)
	F.bitesize = 5
	F.bitecount = 2
	F.warming = -123
	F.reagents.clear_reagents()
	F.reagents.add_reagent(/datum/reagent/consumable/nutriment, 3, list("bread" = 1), no_react = TRUE)
	F.reagents.add_reagent(/datum/reagent/water, 2, no_react = TRUE)
	var/list/data = experimental_provision_serialize(F)
	TEST_ASSERT(islist(data), "Ordinary bread should be storable")
	var/list/decoded = safe_json_decode(json_encode(data))
	TEST_ASSERT(experimental_provision_valid_food(decoded), "JSON round trip rejected")
	var/obj/item/reagent_containers/food/snacks/restored = experimental_provision_restore(decoded, run_loc_floor_bottom_left)
	TEST_ASSERT(restored, "Stored portion could not be restored")
	var/valid = restored.type == F.type && restored.bitesize == 5 && restored.bitecount == 2 && restored.warming == -123 && restored.reagents.total_volume == 5 && restored.reagents.get_reagent_amount(/datum/reagent/consumable/nutriment) == 3 && restored.reagents.get_reagent_amount(/datum/reagent/water) == 2 && restored.atc_sealed && !restored.sellprice
	qdel(restored)
	TEST_ASSERT(valid, "Restoration must not refill food or reset remaining spoilage time")
	var/list/state = decoded["state"]
	state["bitecount"] = state["bitesize"]
	TEST_ASSERT(!experimental_provision_valid_food(decoded), "Finished portion restored")
	F.eat_effect = /datum/status_effect/debuff/rotfood
	TEST_ASSERT(!experimental_provision_serialize(F), "Spoiled food was accepted")

/datum/unit_test/housing_provisions_capacity/Run()
	TEST_ASSERT_EQUAL(experimental_provision_cells(world.icon_size, world.icon_size), 1, "One inventory cell")
	TEST_ASSERT_EQUAL(experimental_provision_cells(world.icon_size * 2, world.icon_size * 3), 6, "Multi-cell food")
	TEST_ASSERT_EQUAL(experimental_provision_cells(world.icon_size * 20, world.icon_size), 0, "Oversized food")
	var/list/catalogue = experimental_housing_blueprint_catalogue()
	var/list/plan = catalogue["provision_drawer"]
	TEST_ASSERT_EQUAL(plan["price"], 250, "Affordable drawer")
	TEST_ASSERT(!SShousing.provision_slot_path("bad", 1), "Invalid receipt identity accepted")
	TEST_ASSERT(!SShousing.provision_slot_path("D1", 71), "Out of range slot accepted")
	TEST_ASSERT(!experimental_provision_plain_data(list("unsafe" = list("nested" = 1))), "Unsupported reagent data accepted")

/datum/unit_test/housing_provisions_durable_slot/Run()
	var/obj/item/reagent_containers/food/snacks/F = allocate(/obj/item/reagent_containers/food/snacks/rogue/crackerscooked)
	var/list/data = experimental_provision_serialize(F)
	TEST_ASSERT(islist(data), "Nonperishable food must also be accepted")
	var/serial_number = 999999
	var/serial = "D[serial_number]"
	var/path = SShousing.provision_slot_path(serial, 1)
	while(fexists(path) || fexists(SShousing.construction_receipt_path(serial)))
		serial_number++
		serial = "D[serial_number]"
		path = SShousing.provision_slot_path(serial, 1)
	data["serial"] = serial
	data["slot"] = 1
	var/written = SShousing.write_construction_marker(path, data)
	var/duplicate = SShousing.write_construction_marker(path, data)
	var/obj/structure/estate_provision_drawer/D = allocate(/obj/structure/estate_provision_drawer)
	D.provision_order_id = serial
	D.provision_load()
	var/list/loaded = D.provision_records[1]
	var/reloaded = !D.provision_unavailable && islist(loaded) && D.provision_used_cells() == experimental_provision_cells(F.grid_width, F.grid_height)
	var/removed = fdel(path)
	TEST_ASSERT(written && !duplicate && reloaded && removed, "Persistent slot must survive reload, reject duplicate writes, and be removable")

/datum/unit_test/housing_estate_spawn
	var/estate_id = "__estate_spawn_test"
	var/turf/spawn_turf
	var/datum/experimental_property_record/record

/datum/unit_test/housing_estate_spawn/Run()
	spawn_turf = run_loc_floor_bottom_left
	TEST_ASSERT(!SShousing.get_property_id_at_turf(spawn_turf), "Need an unregistered test turf")
	TEST_ASSERT(SShousing.register_property_turf(estate_id, spawn_turf, "main"), "Could not register estate")
	var/position_key = "[spawn_turf.x],[spawn_turf.y],[spawn_turf.z]"
	SShousing.property_spawn_positions[position_key] = list(spawn_turf.x, spawn_turf.y, spawn_turf.z)
	record = new(estate_id, EXP_PROPERTY_TYPE_HOME)
	SShousing.property_records[estate_id] = record
	TEST_ASSERT(!SShousing.get_estate_spawn_turf("estatespawntestowner"), "Vacant estate accepted")
	record.holder_id = "estatespawntestowner"
	record.tenure_type = EXP_PROPERTY_TENURE_OWNED
	TEST_ASSERT_EQUAL(SShousing.get_estate_spawn_turf(record.holder_id), spawn_turf, "Lawful holder should receive the marker")
	TEST_ASSERT(!SShousing.get_estate_spawn_turf("estatespawnteststranger"), "Non-holder accepted")
	SShousing.blocked_property_saves[estate_id] = TRUE
	TEST_ASSERT(!SShousing.get_estate_spawn_turf(record.holder_id), "Quarantined estate accepted")
	SShousing.blocked_property_saves -= estate_id
	SShousing.property_regions[position_key] = "basement"
	TEST_ASSERT(!SShousing.get_estate_spawn_turf(record.holder_id), "Basement spawn accepted")
	SShousing.property_regions[position_key] = "main"
	SShousing.property_spawn_positions -= position_key
	TEST_ASSERT(!SShousing.get_estate_spawn_turf(record.holder_id), "Missing marker accepted")

/datum/unit_test/housing_estate_spawn/Destroy()
	if(spawn_turf && SShousing.get_property_id_at_turf(spawn_turf) == estate_id)
		var/position_key = "[spawn_turf.x],[spawn_turf.y],[spawn_turf.z]"
		SShousing.property_spawn_positions -= position_key
		SShousing.property_by_position -= position_key
		SShousing.property_by_turf -= spawn_turf
		SShousing.property_regions -= position_key
		SShousing.property_positions -= estate_id
		SShousing.property_turfs -= estate_id
		SShousing.property_file_ids -= LOWER_TEXT(sanitize_filename(estate_id))
	SShousing.blocked_property_saves -= estate_id
	SShousing.property_records -= estate_id
	QDEL_NULL(record)
	return ..()

// Exercise actual bound items rather than just the persistence whitelist.
/datum/unit_test/housing_retainer_bound_gear/Run()
	var/mob/living/carbon/human/species/human/northern/household_guard/G = allocate(/mob/living/carbon/human/species/human/northern/household_guard)
	G.retainer_outfit_ready = TRUE // Do not deploy a test contract or delayed outfit.
	var/mob/living/carbon/human/H = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/clothing/head/roguetown/helmet/leather/helmet = allocate(/obj/item/clothing/head/roguetown/helmet/leather)
	G.retainer_bind_gear(helmet)
	TEST_ASSERT(helmet.retainer_gear_accessible_to(G), "Retainer cannot access own gear")
	TEST_ASSERT(!helmet.retainer_gear_accessible_to(H), "Another mob can access gear")
	TEST_ASSERT(!helmet.canStrip(H, G) && !helmet.doStrip(H, G), "Bound gear can be stripped")
	TEST_ASSERT(!helmet.can_craft_with() && !helmet.experimental_can_persist_in_property() && !helmet.experimental_can_persist_in_safe() && !helmet.experimental_housing_can_seal(), "Bound gear can be extracted through crafting or persistence")
	TEST_ASSERT(helmet.atc_sealed && !helmet.sellprice, "Bound gear retains sale value")
	TEST_ASSERT(!H.put_in_hand(helmet, 1, TRUE), "Forced pickup bypassed binding")
	TEST_ASSERT(G.put_in_hand(helmet, 1, TRUE), "Owner cannot recover equipment")
	TEST_ASSERT(G.dropItemToGround(helmet, TRUE) && !QDELETED(helmet) && isturf(helmet.loc), "Disarm destroyed equipment or failed")
	TEST_ASSERT(!H.put_in_hands(helmet), "Disarmed gear can be looted")
	var/obj/item/quiver/Q = allocate(/obj/item/quiver/household)
	G.retainer_bind_gear(Q)
	var/obj/item/ammo_casing/caseless/rogue/A = allocate(/obj/item/ammo_casing/caseless/rogue/arrow)
	A.forceMove(Q)
	TEST_ASSERT(A.retainer_gear_owner && A.retainer_gear_accessible_to(G) && !A.retainer_gear_accessible_to(H), "Ammunition added to bound gear is not bound")
	var/obj/item/clothing/head/roguetown/helmet/leather/forced = allocate(/obj/item/clothing/head/roguetown/helmet/leather)
	G.retainer_bind_gear(forced)
	forced.forceMove(H)
	TEST_ASSERT(QDELETED(forced), "Forced transfer released bound gear")
	G.retainer_destroy_bound_gear()
	TEST_ASSERT(QDELETED(helmet) && QDELETED(Q) && QDELETED(A), "Cleanup missed dropped gear or nested ammunition")
	TEST_ASSERT(!length(G.retainer_bound_items), "Bound gear tracked after cleanup")

/datum/unit_test/housing_permanence_seals/Run()
	var/obj/item/rogueweapon/sword/iron/sword = allocate(/obj/item/rogueweapon/sword/iron)
	var/obj/item/clothing/head/roguetown/helmet/leather/helmet = allocate(/obj/item/clothing/head/roguetown/helmet/leather)
	for(var/obj/item/I as anything in list(sword, helmet))
		TEST_ASSERT(I.experimental_housing_can_request_seal(), "Eligible combat gear cannot request approval")
		TEST_ASSERT(!I.experimental_can_persist_in_property() && !I.experimental_can_persist_in_safe(), "Unapproved combat gear can persist")
		I.experimental_property_persistence_override = TRUE
		I.experimental_safe_persistence_override = TRUE
		TEST_ASSERT(!I.experimental_can_persist_in_property() && !I.experimental_can_persist_in_safe(), "Positive override bypasses seal approval")
		I.housing_seal_request_id = "test"
		TEST_ASSERT(!I.experimental_housing_can_request_seal() && !I.experimental_can_persist_in_property() && !I.experimental_can_persist_in_safe(), "Pending request allows duplication or persistence")
		I.housing_seal_request_id = null
		I.housing_seal_denied = TRUE
		TEST_ASSERT(!I.experimental_housing_can_request_seal() && !I.experimental_can_persist_in_safe(), "Denied request allows resubmission or persistence")
		I.housing_seal_denied = FALSE
		I.housing_sealed = TRUE
		TEST_ASSERT(!I.experimental_housing_can_request_seal() && I.experimental_can_persist_in_property() && I.experimental_can_persist_in_safe(), "Approved gear cannot persist or can request again")
		I.experimental_property_persistence_override = FALSE
		TEST_ASSERT(!I.experimental_can_persist_in_property() && !I.experimental_can_persist_in_safe(), "Seal bypasses explicit exclusion")
		I.experimental_property_persistence_override = null
		I.experimental_safe_persistence_override = null
	// Verify the safe restores the approved flag before checking policy.
	var/safe_id = "__seal_test_[world.realtime]"
	if(SShousing.safe_slot_exists(safe_id, 1))
		TEST_FAIL("Test slot already occupied")
		return
	var/written = SShousing.write_safe_slot(safe_id, 1, sword)
	var/obj/item/restored = SShousing.instantiate_safe_slot(safe_id, 1, run_loc_floor_bottom_left)
	var/valid = restored?.housing_sealed && restored.experimental_can_persist_in_safe() && restored.atc_sealed && !restored.sellprice
	var/removed = SShousing.delete_safe_slot(safe_id, 1)
	qdel(restored)
	TEST_ASSERT(written && valid && removed, "Approved safe gear could not be saved and restored")
	// Simulate a previously accepted unsealed safe record without granting approval.
	var/list/legacy_record = experimental_safe_serialize_item(safe_id, 1, sword)
	TEST_ASSERT(islist(legacy_record), "Could not construct a legacy test record")
	var/list/legacy_vars = legacy_record["vars"]
	legacy_vars["housing_sealed"] = experimental_safe_encode_value(FALSE)
	var/path = experimental_safe_get_slot_path(safe_id, 1)
	var/legacy_written = text2file(json_encode(legacy_record), path)
	var/obj/item/unapproved = SShousing.instantiate_safe_slot(safe_id, 1, run_loc_floor_bottom_left)
	var/legacy_preserved = fexists(path)
	var/legacy_removed = SShousing.delete_safe_slot(safe_id, 1)
	var/refused = !unapproved
	qdel(unapproved)
	TEST_ASSERT(legacy_written && refused && legacy_preserved && legacy_removed, "Legacy unapproved gear was restored or its record destroyed")


/datum/unit_test/housing_payment_limits/Run()
	var/datum/experimental_property_record/record = allocate(/datum/experimental_property_record, "__housing_payment_limits", EXP_PROPERTY_TYPE_APARTMENT, 125)
	record.holder_id = "paymenttest"
	record.tenure_type = EXP_PROPERTY_TENURE_RENTED
	record.active_lease_id = "TEST"
	var/list/status = record.calculate_recurring_payment_status(0)
	TEST_ASSERT_EQUAL(status["payable"], 625, "Fifteen-round lease prepayment cap")
	status = record.calculate_recurring_payment_status(625)
	TEST_ASSERT_EQUAL(status["payable"], 0, "Cap must reject further payments")
	status = record.calculate_recurring_payment_status(1000)
	TEST_ASSERT_EQUAL(status["credit"], 1000, "Existing overpayment is preserved")
	TEST_ASSERT_EQUAL(status["payable"], 0, "Existing overpayment must not permit more payment")
	record.rent_rounds_elapsed = 4
	status = record.calculate_recurring_payment_status(0)
	TEST_ASSERT_EQUAL(status["due"], 125, "Arrears remain payable in addition to prepayment")
	TEST_ASSERT_EQUAL(status["payable"], 750, "Cap includes arrears")
	TEST_ASSERT_EQUAL(status["delinquent_rounds"], 2, "Delinquency begins at billing boundary")
	record.update_automatic_eviction(status)
	TEST_ASSERT(record.automatic_eviction_pending(status), "Delinquency threshold did not create an automatic notice")
	TEST_ASSERT_EQUAL(record.automatic_eviction["execute_after"], 7, "Three additional payment rounds of grace")
	record.rent_rounds_elapsed = 6
	status = record.calculate_recurring_payment_status(0)
	record.update_automatic_eviction(status)
	TEST_ASSERT_EQUAL(record.automatic_eviction["execute_after"], 7, "Further debt must not extend grace")
	TEST_ASSERT(!SShousing.can_execute_automatic_eviction(record, status), "Repossession before deadline")
	record.rent_rounds_elapsed = 7
	status = record.calculate_recurring_payment_status(0)
	TEST_ASSERT(SShousing.can_execute_automatic_eviction(record, status), "Overdue automatic notice cannot execute")
	// At round 6, paying the original overdue bill cures the notice.
	record.rent_rounds_elapsed = 6
	status = record.calculate_recurring_payment_status(125)
	record.update_automatic_eviction(status)
	TEST_ASSERT(!record.automatic_eviction, "Curing notice must prevent eviction")
	// 1-round grandfathered leases still cap at 15 rounds.
	record.rent_interval_rounds = 1
	record.rent_rounds_elapsed = 0
	status = record.calculate_recurring_payment_status(0)
	TEST_ASSERT_EQUAL(status["payable"], 1875, "Weekly legacy lease uses fifteen periods")
	// Ownership migration preserves historical 1% assessments and applies 2% going forward.
	record.tenure_type = EXP_PROPERTY_TENURE_OWNED
	record.active_lease_id = null
	record.owned_purchase_price = 2500
	record.rent_interval_rounds = 3
	record.rent_rounds_elapsed = 9
	record.land_tax_legacy_periods = 3
	status = record.calculate_recurring_payment_status(75)
	TEST_ASSERT_EQUAL(status["assessed"], 75, "Old assessments are not doubled")
	TEST_ASSERT_EQUAL(status["payable"], 250, "Five future land tax payments at new rate")
	record.rent_rounds_elapsed = 12
	status = record.calculate_recurring_payment_status(75)
	TEST_ASSERT_EQUAL(status["due"], 50, "New tax period charged at 2%")
	TEST_ASSERT_EQUAL(status["delinquent_rounds"], 1, "Delinquency uses the mixed-rate assessment history")
	status = record.calculate_recurring_payment_status(125)
	TEST_ASSERT_EQUAL(status["due"], 0, "Full payment clears arrears")

/datum/unit_test/housing_single_estate
	var/estate_id = "__housing_single_estate_test"
	var/datum/experimental_property_record/record

/datum/unit_test/housing_single_estate/Run()
	TEST_ASSERT(!SShousing.property_records[estate_id], "Test property ID was in use")
	record = new(estate_id, EXP_PROPERTY_TYPE_HOME)
	SShousing.property_records[estate_id] = record
	record.household_members["householdtestmember"] = "Household Member"
	TEST_ASSERT(SShousing.can_acquire_property("householdtestmember"), "Household membership must not count towards ownership")
	record.holder_id = "ownershiptestholder"
	for(var/tenure in list(EXP_PROPERTY_TENURE_RENTED, EXP_PROPERTY_TENURE_OWNED, EXP_PROPERTY_TENURE_MORTGAGED))
		record.tenure_type = tenure
		TEST_ASSERT(!SShousing.can_acquire_property("OwnershipTestHolder"), "A second estate can be acquired on the same account")
	SShousing.blocked_property_saves[estate_id] = TRUE
	TEST_ASSERT(!SShousing.can_acquire_property(record.holder_id), "Quarantined existing estates must still count")
	record.holder_id = null
	record.tenure_type = EXP_PROPERTY_TENURE_VACANT
	TEST_ASSERT(SShousing.can_acquire_property("ownershiptestholder"), "A released estate continues to block ownership")

/datum/unit_test/housing_single_estate/Destroy()
	if(record && SShousing.property_records[estate_id] == record)
		SShousing.property_records -= estate_id
		SShousing.blocked_property_saves -= estate_id
	QDEL_NULL(record)
	return ..()

/datum/unit_test/housing_roundend_security_repairs
	var/estate_id = "__estate_repair_test"
	var/turf/estate_turf
	var/datum/experimental_property_record/record

/datum/unit_test/housing_roundend_security_repairs/Run()
	var/turf/T = run_loc_floor_bottom_left
	var/turf/outside = locate(T.x + 1, T.y, T.z)
	TEST_ASSERT(T && outside && !SShousing.get_property_id_at_turf(T) && !SShousing.get_property_id_at_turf(outside), "Need two unregistered test turfs")
	TEST_ASSERT(!SShousing.property_records[estate_id], "Test property ID in use")
	TEST_ASSERT(SShousing.register_property_turf(estate_id, T), "Cannot register test estate")
	estate_turf = T
	record = new(estate_id, EXP_PROPERTY_TYPE_HOME)
	SShousing.property_records[estate_id] = record

	var/obj/structure/mineral_door/bars/tough/gate = allocate(/obj/structure/mineral_door/bars/tough, T)
	gate.obj_integrity = 50
	gate.brokenstate = TRUE
	gate.obj_broken = TRUE
	gate.repair_state = 1
	gate.lockbroken = TRUE
	gate.density = FALSE
	var/old_lock = gate.lockhash
	var/old_lock_id = gate.lockid
	var/old_locked = gate.locked
	var/obj/structure/mineral_door/wood/open_door = allocate(/obj/structure/mineral_door/wood, T)
	open_door.force_open()
	open_door.obj_integrity = 100
	var/obj/structure/roguewindow/openclose/reinforced/window = allocate(/obj/structure/roguewindow/openclose/reinforced, T)
	window.set_climbable(TRUE)
	window.set_opacity(FALSE)
	window.brokenstate = TRUE
	window.obj_broken = TRUE
	window.repair_started = TRUE
	window.obj_integrity = 50
	var/obj/structure/roguewindow/stained/destroyed_window = allocate(/obj/structure/roguewindow/stained, T)
	destroyed_window.obj_destroyed = TRUE
	destroyed_window.obj_integrity = 0
	var/obj/structure/mineral_door/wood/donjon/stone/broken/ruin = allocate(/obj/structure/mineral_door/wood/donjon/stone/broken, T)
	var/old_ruin_integrity = ruin.obj_integrity
	var/obj/structure/mineral_door/wood/loose = allocate(/obj/structure/mineral_door/wood, T)
	loose.setAnchored(FALSE)
	loose.obj_integrity = 100
	var/obj/structure/mineral_door/wood/foreign = allocate(/obj/structure/mineral_door/wood, outside)
	foreign.obj_integrity = 100
	var/obj/structure/table/furniture = allocate(/obj/structure/table, T)
	furniture.obj_integrity = 10

	SShousing.blocked_property_saves[estate_id] = TRUE
	TEST_ASSERT_EQUAL(SShousing.repair_estate_structures(estate_id), 0, "Quarantined estate modified")
	SShousing.blocked_property_saves -= estate_id
	TEST_ASSERT_EQUAL(SShousing.repair_estate_structures(estate_id), 3, "Repair pass did not target exactly the surviving eligible security structures")
	TEST_ASSERT(gate.obj_integrity == gate.max_integrity && !gate.brokenstate && !gate.obj_broken && !gate.lockbroken && !gate.repair_state && gate.density && !gate.opacity, "Barred gate did not regain a sound transparent frame")
	TEST_ASSERT(gate.lockhash == old_lock && gate.lockid == old_lock_id && gate.locked == old_locked, "Gate rekeyed or changed lock setting")
	TEST_ASSERT(open_door.door_opened && !open_door.density && open_door.obj_integrity == open_door.max_integrity, "Intact open door changed position or was not repaired")
	TEST_ASSERT(window.obj_integrity == window.max_integrity && !window.brokenstate && !window.obj_broken && !window.climbable && !window.repair_started && window.density && window.opacity, "Broken reinforced window not fully restored")
	TEST_ASSERT(destroyed_window.obj_destroyed && !destroyed_window.obj_integrity, "Destroyed window repaired")
	TEST_ASSERT(ruin.brokenstate && ruin.obj_integrity == old_ruin_integrity, "Non-repairable ruin repaired")
	TEST_ASSERT(loose.obj_integrity == 100 && foreign.obj_integrity == 100 && furniture.obj_integrity == 10, "Unanchored, out-of-estate or unrelated structure repaired")
	TEST_ASSERT_EQUAL(SShousing.repair_estate_structures(estate_id), 0, "Repair pass is not idempotent")
	var/list/maps = SShousing.property_floor_maps(estate_id)
	TEST_ASSERT(length(maps), "Repaired estate could not be serialized")
	var/list/floor = maps[1]
	TEST_ASSERT(!findtext(floor["map"], "/obj/structure/roguewindow/stained"), "Destroyed window persisted")

/datum/unit_test/housing_roundend_security_repairs/Destroy()
	if(estate_turf && SShousing.get_property_id_at_turf(estate_turf) == estate_id)
		var/position_key = "[estate_turf.x],[estate_turf.y],[estate_turf.z]"
		SShousing.property_by_position -= position_key
		SShousing.property_by_turf -= estate_turf
		SShousing.property_regions -= position_key
		SShousing.property_positions -= estate_id
		SShousing.property_turfs -= estate_id
		SShousing.property_file_ids -= LOWER_TEXT(sanitize_filename(estate_id))
	SShousing.blocked_property_saves -= estate_id
	if(SShousing.property_records[estate_id] == record)
		SShousing.property_records -= estate_id
	QDEL_NULL(record)
	return ..()

/datum/unit_test/housing_retainer_donation_limits/Run()
	var/mob/living/carbon/human/species/human/northern/household_guard/G = allocate(/mob/living/carbon/human/species/human/northern/household_guard)
	G.retainer_outfit_ready = TRUE
	var/obj/item/plate = allocate(/obj/item/clothing/suit/roguetown/armor/plate/blacksteel_full_plate)
	var/obj/item/helmet = allocate(/obj/item/clothing/head/roguetown/helmet/blacksteel/bucket)
	var/obj/item/sword = allocate(/obj/item/rogueweapon/sword/long/blacksteel)
	var/obj/item/shield = allocate(/obj/item/rogueweapon/shield/tower/metal/blacksteel)
	var/obj/item/steel = allocate(/obj/item/rogueweapon/mace/steel)
	TEST_ASSERT(experimental_retainer_unstamped_donation(plate), "Unstamped armour rejected")
	TEST_ASSERT(G.retainer_blacksteel_allowed(plate), "First blacksteel armour rejected")
	G.retainer_bind_gear(plate)
	G.retainer_donated_equipment["armor"] = plate
	TEST_ASSERT(!experimental_retainer_unstamped_donation(plate), "Bound town-stamped gear treated as a fresh donation")
	TEST_ASSERT(!G.retainer_blacksteel_allowed(helmet), "Second blacksteel armour allowed while first is on the ground")
	TEST_ASSERT(G.retainer_blacksteel_allowed(helmet, "armor", plate), "Retiring the existing armour did not release its allowance")
	TEST_ASSERT(G.retainer_blacksteel_allowed(sword), "Armour allowance incorrectly counted as weapon")
	G.retainer_bind_gear(sword)
	G.retainer_donated_equipment["r_hand"] = sword
	TEST_ASSERT(!G.retainer_blacksteel_allowed(shield), "Second blacksteel weapon allowed")
	TEST_ASSERT(G.retainer_blacksteel_allowed(steel), "Ordinary steel weapon rejected")
	TEST_ASSERT(G.retainer_blacksteel_allowed(shield, "r_hand", sword), "Retiring a weapon did not release its allowance")
	TEST_ASSERT(G.retainer_blacksteel_allowed(plate), "Existing bound equipment counted twice")
	steel.atc_sealed = TRUE
	TEST_ASSERT(!experimental_retainer_unstamped_donation(steel), "Town-stamped donation accepted")
	steel.forceMove(helmet)
	TEST_ASSERT(!experimental_retainer_unstamped_donation(helmet), "Nested town-stamped equipment accepted")
	G.retainer_destroy_bound_gear()
	TEST_ASSERT(G.retainer_blacksteel_allowed(helmet), "Destroyed equipment still occupies allowance")

/datum/unit_test/housing_retainer_spent_projectiles/Run()
	var/mob/living/carbon/human/species/human/northern/household_guard/G = allocate(/mob/living/carbon/human/species/human/northern/household_guard)
	G.retainer_outfit_ready = TRUE
	var/mob/living/carbon/human/H = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/bodypart/limb = H.get_bodypart(BODY_ZONE_CHEST)
	TEST_ASSERT(limb, "Test victim lacks a chest")
	for(var/ammo_path in list(/obj/item/ammo_casing/caseless/rogue/arrow/iron, /obj/item/ammo_casing/caseless/rogue/heavy_bolt))
		var/obj/item/ammo_casing/casing = allocate(ammo_path)
		G.retainer_bind_gear(casing)
		casing.ready_proj(H, G, FALSE, BODY_ZONE_CHEST)
		var/obj/projectile/bullet/reusable/P = casing.BB
		TEST_ASSERT(P && P.retainer_spent_projectile && P.ammo_type == ammo_path, "Firing retainer ammunition removed its native embedding type")
		casing.BB = null
		P.forceMove(get_turf(H))
		P.on_hit(H, 0)
		var/obj/item/I = P.dropped
		TEST_ASSERT(I && I.type == ammo_path && I.retainer_spent_ammo, "Retainer shot did not prepare a spent item")
		TEST_ASSERT(!I.experimental_can_persist_in_property() && !I.experimental_can_persist_in_safe(), "Spent ammunition can persist")
		TEST_ASSERT(!I.retainer_gear_accessible_to(H) && !I.retainer_gear_accessible_to(G) && I.craft_blocked && !I.sellprice && I.atc_sealed, "Spent ammo is accessible or valuable")
		P.embedchance = 100
		P.damage = 30
		P.struck_armor_tier = 0
		TEST_ASSERT(H.check_projectile_embed(P, BODY_ZONE_CHEST, 0), "Retainer ammunition cannot embed using the native hit path")
		TEST_ASSERT(!QDELETED(I) && I.loc == limb && limb.is_object_embedded(I), "Spent ammunition was deleted while embedding")
		I.forceMove(limb)
		TEST_ASSERT(!QDELETED(I) && limb.is_object_embedded(I), "Same-location movement destroyed a lodged arrow")
		qdel(P)
		TEST_ASSERT(!P.dropped, "Deleted projectile retains its recovered ammunition")
		TEST_ASSERT(!QDELETED(I) && limb.is_object_embedded(I), "Projectile cleanup deleted a lodged arrow")
		if(ammo_path == /obj/item/ammo_casing/caseless/rogue/arrow/iron)
			TEST_ASSERT(limb.remove_embedded_object(I), "Native extraction failed")
		else
			I.forceMove(get_turf(H))
		TEST_ASSERT(QDELETED(I) && !limb.is_object_embedded(I), "Extracted or forcibly moved ammunition survived or left a stale wound")

	var/obj/projectile/bullet/reusable/arrow/miss = allocate(/obj/projectile/bullet/reusable/arrow)
	miss.retainer_spent_projectile = TRUE
	TEST_ASSERT(!miss.handle_drop() && !miss.dropped, "Missed or deflected retainer shot produced loot")

	var/obj/projectile/bullet/reusable/arrow/glance = allocate(/obj/projectile/bullet/reusable/arrow)
	glance.retainer_spent_projectile = TRUE
	glance.on_hit(H, 0)
	var/obj/item/unembedded = glance.dropped
	TEST_ASSERT(unembedded && !QDELETED(unembedded), "Glancing hit did not prepare ammunition")
	TEST_ASSERT(!glance.handle_drop() && QDELETED(unembedded), "Unembedded ammunition survived impact")
	TEST_ASSERT(!glance.handle_drop(), "Repeat impact produced loot")

	var/obj/projectile/bullet/reusable/arrow/ordinary = allocate(/obj/projectile/bullet/reusable/arrow)
	ordinary.on_hit(H, 0)
	var/obj/item/ammo_casing/regular = ordinary.dropped
	TEST_ASSERT(regular && !regular.retainer_spent_ammo, "Ordinary arrows were incorrectly marked as retainer ammo")
	TEST_ASSERT(limb.add_embedded_object(regular, silent = TRUE), "Ordinary arrow could not embed")
	TEST_ASSERT(limb.remove_embedded_object(regular) && !QDELETED(regular) && isturf(regular.loc), "Ordinary arrows can no longer be recovered")
	qdel(ordinary)
	TEST_ASSERT(!ordinary.dropped && !QDELETED(regular), "Projectile cleanup retained or deleted recoverable ammo")
	var/obj/projectile/loaded = regular.BB
	TEST_ASSERT(loaded && !QDELETED(loaded), "Recovered player arrow cannot be fired again")
	qdel(regular)
	TEST_ASSERT(!regular.BB && QDELETED(loaded), "Destroyed casing retained its deleted projectile")
