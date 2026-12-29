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
		SShousing.property_file_ids -= lowertext(sanitize_filename(estate_id))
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
	TEST_ASSERT_EQUAL(record.get_land_tax_amount(), 150, "Existing purchase price preserved")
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
