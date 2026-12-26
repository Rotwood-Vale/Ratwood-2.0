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
