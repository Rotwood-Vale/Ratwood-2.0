
// i basically copied everything from vanderlin with my modifications put in.


// The map config's base map is the estate's jurisdiction, even for detached cellars.
/proc/experimental_housing_map_scope(datum/map_config/config)
	if(!config || !istext(config.map_path) || !length(config.map_path) || !config.map_file)
		CRASH("Housing persistence needs a loaded map config.")
	switch("[config.map_folder]/[config.map_path]")
		if("_maps/map_files/rockhill")
			if(config.map_file == "rockhill.dmm")
				return "rockhill"
		if("_maps/map_files/dun_world")
			if(config.map_file == "dun_world.dmm")
				return "dun_world"
		if("_maps/map_files/roguetest")
			if(config.map_file == "roguetest.dmm")
				return "roguetest"
	// Custom maps and other base maps get their own collision-resistant namespace.
	return "map-[md5(json_encode(list(config.map_folder, config.map_path, config.map_file)))]"

/proc/experimental_housing_scope()
	// Map votes only write the next config. Pin the loaded map for this process.
	var/static/scope
	if(!scope)
		scope = experimental_housing_map_scope(SSmapping.current_map)
	return scope

/proc/experimental_housing_scoped_path(directory, filename)
	return "[directory]/[experimental_housing_scope()]--[filename]"


SUBSYSTEM_DEF(housing)
	name = "Experimental Housing"
	ss_flags = SS_NO_FIRE
	dependencies = list(/datum/controller/subsystem/atoms, /datum/controller/subsystem/treasury)

	var/list/property_turfs = list()
	var/list/property_by_turf = list()
	// Turf references can change during map loading or construction. Plot membership is positional.
	var/list/property_by_position = list()
	var/list/property_positions = list()
	var/list/property_regions = list()
	// Store coordinates, not turf references: persistence may replace the actual turf.
	var/list/property_spawn_positions = list()
	var/list/legacy_origins = list()
	var/list/property_generations = list()
	var/list/blocked_property_saves = list()
	var/list/property_file_ids = list()
	var/list/persistent_properties = list()
	var/list/property_definitions = list()
	var/list/property_records = list()
	var/list/pending_property_doors = list()
	var/list/registered_property_doors = list()

/datum/controller/subsystem/housing/Initialize()
	log_world("EXPERIMENTAL HOUSING: Map namespace [experimental_housing_scope()]. [length(property_turfs)] property region\s registered.")

	for(var/property_id in property_turfs)
		var/list/turfs = property_turfs[property_id]
		log_world("EXPERIMENTAL HOUSING: '[property_id]' contains [length(turfs)] turf\s.")
		log_property_bounds(property_id)

	load_property_records()
	load_housing_documents()
	load_persistent_properties()
	validate_estate_spawn_positions()
	if(SStreasury?.housing_fund)
		for(var/property_id in property_records)
			var/datum/experimental_property_record/property = property_records[property_id]
			if(!blocked_property_saves[property_id] && property.has_mortgage_account())
				complete_property_mortgage(property)
	load_estate_nexuses()

	for(var/obj/structure/mineral_door/door as anything in pending_property_doors)
		if(!door.bind_property_lock())
			log_mapping("Experimental property door '[door.property_id]' at [AREACOORD(door)] could not bind its lock.")

	pending_property_doors.Cut()
	load_housing_retainers()
	load_estate_barkuses()

	return SS_INIT_SUCCESS



/datum/controller/subsystem/housing/Shutdown()
	save_estate_barkus_deaths()
	save_housing_retainers()
	save_persistent_properties()
	save_property_records()

/datum/controller/subsystem/housing/proc/register_property_turf(property_id, turf/T, region_id = "main")
	if(!istext(property_id) || !length(property_id))
		return FALSE

	if(!T)
		return FALSE


	if(!property_turfs[property_id])
		check_property_file_id(property_id)
	var/position_key = "[T.x],[T.y],[T.z]"
	if(!istext(region_id) || !length(trim(region_id)))
		blocked_property_saves[property_id] = TRUE
		return FALSE
	var/existing_property_id = property_by_position[position_key]
	if(!existing_property_id)
		existing_property_id = property_by_turf[T]

	if(existing_property_id && existing_property_id != property_id)
		blocked_property_saves[existing_property_id] = TRUE
		blocked_property_saves[property_id] = TRUE
		log_mapping(
			"Experimental housing turf at [AREACOORD(T)] belongs to both '[existing_property_id]' and '[property_id]'."
		)

		return FALSE

	var/list/turfs = property_turfs[property_id]

	if(!turfs)
		turfs = list()
		property_turfs[property_id] = turfs

	if(property_regions[position_key] && property_regions[position_key] != region_id)
		blocked_property_saves[property_id] = TRUE
		return FALSE
	property_regions[position_key] = region_id
	turfs[T] = TRUE
	property_by_turf[T] = property_id
	property_by_position[position_key] = property_id
	var/list/positions = property_positions[property_id]
	if(!positions)
		positions = list()
		property_positions[property_id] = positions
	positions[position_key] = list(T.x, T.y, T.z)

	return TRUE


/datum/controller/subsystem/housing/proc/get_property_turfs(property_id)
	if(!istext(property_id) || !length(property_id))
		return null

	var/list/positions = property_positions[property_id]
	if(!positions)
		return property_turfs[property_id]

	// Return the current turfs even if the original mapped ones have been replaced.
	var/list/live_turfs = list()
	for(var/position_key in positions)
		var/list/coords = positions[position_key]
		var/turf/T = locate(coords[1], coords[2], coords[3])
		if(T)
			live_turfs[T] = TRUE
	property_turfs[property_id] = live_turfs
	return live_turfs


/datum/controller/subsystem/housing/proc/is_property_turf(property_id, turf/T)
	if(!T || !istext(property_id) || !length(property_id))
		return FALSE

	return get_property_id_at_turf(T) == property_id


/datum/controller/subsystem/housing/proc/get_property_bounds(property_id)
	var/list/turfs = get_property_turfs(property_id)

	if(!length(turfs))
		return null

	var/min_x = world.maxx
	var/min_y = world.maxy
	var/min_z = world.maxz

	var/max_x = 1
	var/max_y = 1
	var/max_z = 1

	for(var/turf/T as anything in turfs)
		CHECK_TICK

		min_x = min(min_x, T.x)
		min_y = min(min_y, T.y)
		min_z = min(min_z, T.z)

		max_x = max(max_x, T.x)
		max_y = max(max_y, T.y)
		max_z = max(max_z, T.z)

	return list(
		"min_x" = min_x,
		"min_y" = min_y,
		"min_z" = min_z,
		"max_x" = max_x,
		"max_y" = max_y,
		"max_z" = max_z
	)


/datum/controller/subsystem/housing/proc/log_property_bounds(property_id)
	var/list/bounds = get_property_bounds(property_id)

	if(!bounds)
		log_world("EXPERIMENTAL HOUSING: '[property_id]' has no registered bounds.")
		return FALSE

	var/min_x = bounds["min_x"]
	var/min_y = bounds["min_y"]
	var/min_z = bounds["min_z"]
	var/max_x = bounds["max_x"]
	var/max_y = bounds["max_y"]
	var/max_z = bounds["max_z"]

	log_world("EXPERIMENTAL HOUSING: '[property_id]' bounds are ([min_x], [min_y], [min_z]) through ([max_x], [max_y], [max_z]).")

	return TRUE


/datum/controller/subsystem/housing/proc/is_retainer_turf(property_id, turf/T)
	return is_property_turf(property_id, T) && property_regions["[T.x],[T.y],[T.z]"] == "main"

// A floor is stored relative to its own recorded origin. New markers never
// change the origin used to restore a previous generation.
/datum/controller/subsystem/housing/proc/property_floor_maps(property_id)
	var/list/floors = list()
	for(var/turf/T as anything in get_property_turfs(property_id))
		var/region = property_regions["[T.x],[T.y],[T.z]"]
		if(!region)
			return null
		var/key = "[T.z]:[region]"
		var/list/part = floors[key]
		if(!part)
			part = list("region" = region, "x" = T.x, "y" = T.y, "z" = T.z, "right" = T.x, "top" = T.y, "tiles" = list())
			floors[key] = part
		part["x"] = min(part["x"], T.x)
		part["y"] = min(part["y"], T.y)
		part["right"] = max(part["right"], T.x)
		part["top"] = max(part["top"], T.y)
		var/list/tiles = part["tiles"]
		tiles[T] = TRUE

	var/list/maps = list()
	for(var/key in floors)
		var/list/part = floors[key]
		var/map_text = experimental_property_write_map(part["x"], part["y"], part["z"], part["right"], part["top"], part["z"], EXP_PROPERTY_SAVE_DEFAULT, part["tiles"])
		if(!length(map_text))
			return null
		maps += list(list("region" = part["region"], "x" = part["x"], "y" = part["y"], "z" = part["z"], "map" = map_text))
	return maps

/datum/controller/subsystem/housing/proc/property_snapshot_path(property_id, slot)
	return experimental_housing_scoped_path(EXP_HOUSING_PROPERTY_DIRECTORY, "[sanitize_filename(property_id)].[md5(property_id)].[slot].json")

// Each slot contains a complete estate. Never overwrite the active slot.
// Validate the exact payload before accepting its generation number.
/datum/controller/subsystem/housing/proc/read_property_snapshot(property_id, slot)
	var/path = property_snapshot_path(property_id, slot)
	if(!fexists(path))
		return null
	var/list/envelope = safe_json_decode(file2text(path))
	if(!islist(envelope) || !istext(envelope["payload"]) || md5(envelope["payload"]) != envelope["checksum"])
		return null
	var/list/snapshot = safe_json_decode(envelope["payload"])
	if(!islist(snapshot) || snapshot["version"] != 1 || snapshot["property"] != property_id || !islist(snapshot["maps"]) || !length(snapshot["maps"]))
		return null
	var/generation = snapshot["generation"]
	if(!isnum(generation) || generation < 1 || round(generation) != generation || generation % 2 != slot)
		return null
	return snapshot

/datum/controller/subsystem/housing/proc/save_property(property_id)
	if(blocked_property_saves[property_id] || !length(property_positions[property_id]))
		return FALSE
	var/list/maps = property_floor_maps(property_id)
	if(!length(maps) || !prepare_property_maps(property_id, maps))
		log_world("EXPERIMENTAL HOUSING: Refusing invalid save for '[property_id]'.")
		return FALSE
	var/current_generation = property_generations[property_id]
	var/generation = isnum(current_generation) ? current_generation + 1 : 1
	var/slot = generation % 2
	var/path = property_snapshot_path(property_id, slot)
	var/payload = json_encode(list("version" = 1, "property" = property_id, "generation" = generation, "maps" = maps))
	var/encoded = json_encode(list("payload" = payload, "checksum" = md5(payload)))
	if(fexists(path) && !fdel(path))
		return FALSE
	if(!text2file(encoded, path) || trim(file2text(path)) != encoded)
		log_world("EXPERIMENTAL HOUSING: Failed to write '[property_id]' generation [generation].")
		return FALSE
	for(var/turf/T as anything in get_property_turfs(property_id))
		CHECK_TICK
		for(var/obj/item/I in T)
			if(QDELETED(I) || !I.experimental_can_persist_in_property())
				continue
			I.atc_sealed = TRUE
			I.sellprice = 0
			if(I.housing_sealed)
				I.update_force_dynamic()
				I.update_damaged_state()
				I.update_icon()
	property_generations[property_id] = generation
	persistent_properties[property_id] = TRUE
	return TRUE

// The TGM reader starts every column at the height of the first column.
// Check that exact layout and every non-placeholder destination before cleanup.
/datum/controller/subsystem/housing/proc/prepare_property_maps(property_id, list/maps, legacy = FALSE)
	var/list/plan = list()
	var/list/seen = list()
	for(var/list/part as anything in maps)
		if(!islist(part) || !istext(part["region"]) || !istext(part["map"]) || findtext(part["map"], EXP_PROPERTY_DMM_HEADER) != 1)
			return null
		var/x0 = part["x"]
		var/y0 = part["y"]
		var/z0 = part["z"]
		for(var/value in list(x0, y0, z0))
			if(!isnum(value) || value < 1 || round(value) != value)
				return null
		var/datum/parsed_map/parsed = new(part["map"])
		if(!parsed.bounds || parsed.map_format != "tgm" || !length(parsed.gridSets))
			return null
		var/list/bad_paths = list()
		var/list/cache = parsed.build_cache(FALSE, bad_paths)
		if(length(bad_paths))
			return null
		var/list/empty_keys = list()
		for(var/key in parsed.grid_models)
			var/list/model = cache[key]
			if(!islist(model))
				return null
			var/list/members = model[1]
			var/list/attributes = model[2]
			var/n = length(members)
			if(n < 2 || n != length(attributes) || !ispath(members[n], /area) || !ispath(members[n-1], /turf))
				return null
			if(members[n-1] == /turf/template_noop || members[n] == /area/template_noop)
				if(n != 2 || members[1] != /turf/template_noop || members[2] != /area/template_noop)
					return null
				empty_keys[key] = TRUE
			for(var/i = n - 2, i >= 1, i--)
				if(!ispath(members[i], /obj) || ispath(members[i], /obj/effect))
					return null
				// Old saves lack portal links. Keep the mapper's live endpoint.
				if(ispath(members[i], /obj/structure/fluff/traveltile))
					members.Cut(i, i + 1)
					attributes.Cut(i, i + 1)
		var/width = parsed.bounds[MAP_MAXX]
		var/height = parsed.bounds[MAP_MAXY]
		var/depth = parsed.bounds[MAP_MAXZ]
		if(width < 1 || height < 1 || depth < 1 || (!legacy && depth != 1) || length(parsed.gridSets) != width * depth)
			return null
		if(x0 + width > world.maxx || y0 + height > world.maxy || z0 + depth - 1 > world.maxz)
			return null
		var/list/tiles = list()
		var/column = 0
		for(var/datum/grid_set/grid as anything in parsed.gridSets)
			if(grid.xcrd != (column % width) + 1 || grid.zcrd != round(column / width) + 1 || grid.ycrd != height || length(grid.gridLines) != height)
				return null
			column++
			var/row_y = y0 + height
			for(var/key in grid.gridLines)
				row_y--
				if(!cache[key])
					return null
				if(empty_keys[key])
					continue
				var/turf/T = locate(x0 + grid.xcrd - 1, row_y, z0 + grid.zcrd - 1)
				if(!T || !is_property_turf(property_id, T) || seen[T] || property_regions["[T.x],[T.y],[T.z]"] != part["region"])
					return null
				seen[T] = TRUE
				tiles += T
		if(!length(tiles))
			return null
		var/datum/map_template/template = new()
		template.cached_map = parsed
		template.width = width
		template.height = height
		template.name = "Estate [property_id]"
		plan += list(list("template" = template, "tiles" = tiles, "start" = locate(x0, y0, z0)))
	return length(plan) ? plan : null

/datum/controller/subsystem/housing/proc/load_property(property_id)
	if(blocked_property_saves[property_id] || !isnull(property_generations[property_id]))
		return FALSE
	var/path = experimental_property_get_save_path(property_id)
	var/list/first = read_property_snapshot(property_id, 0)
	var/list/second = read_property_snapshot(property_id, 1)
	var/list/snapshot = first
	if((!first && fexists(property_snapshot_path(property_id, 0))) || (!second && fexists(property_snapshot_path(property_id, 1))))
		log_world("EXPERIMENTAL HOUSING: Invalid snapshot slot for '[property_id]'. Checking remaining generation.")
	if(second && (!first || second["generation"] > first["generation"]))
		snapshot = second
	var/list/maps
	var/generation = 0
	if(snapshot)
		maps = snapshot["maps"]
		generation = snapshot["generation"]
	else if(fexists(property_snapshot_path(property_id, 0)) || fexists(property_snapshot_path(property_id, 1)))
		return FALSE
	else if(fexists(path))
		var/list/origin = legacy_origins[property_id]
		if(!origin)
			log_world("EXPERIMENTAL HOUSING: Set legacy_x, legacy_y and legacy_z on the definition for '[property_id]' to its original minimum coordinates.")
			return FALSE
		maps = list(list("region" = "main", "x" = origin[1], "y" = origin[2], "z" = origin[3], "map" = file2text(path)))
	else
		return FALSE
	var/list/plan = prepare_property_maps(property_id, maps, !generation)
	if(!plan)
		return FALSE
	var/list/untouched_items = list()
	for(var/list/entry as anything in plan)
		for(var/turf/T as anything in entry["tiles"])
			CHECK_TICK
			for(var/obj/thing in T)
				if(isitem(thing))
					var/obj/item/I = thing
					if(!I.experimental_can_persist_in_property())
						untouched_items[I] = TRUE
						continue
				if(thing.estate_basement_fixture() || istype(thing, /obj/effect) || istype(thing, /obj/structure/experimental_property_test) || istype(thing, /obj/structure/fluff/traveltile))
					continue
				qdel(thing)
		var/datum/map_template/template = entry["template"]
		if(!template.load(entry["start"]))
			return FALSE
	property_generations[property_id] = generation
	persistent_properties[property_id] = TRUE
	log_world("EXPERIMENTAL HOUSING: Loaded '[property_id]' generation [generation].")
	return TRUE

/datum/controller/subsystem/housing/proc/load_persistent_properties()
	for(var/property_id in property_turfs)
		CHECK_TICK
		if(blocked_property_saves[property_id])
			continue
		var/path = experimental_property_get_save_path(property_id)
		if(!fexists(path) && !fexists(property_snapshot_path(property_id, 0)) && !fexists(property_snapshot_path(property_id, 1)))
			if(!blocked_property_saves[property_id])
				persistent_properties[property_id] = TRUE
			continue
		// A failed or partial load must never replace a good snapshot at shutdown.
		var/success = FALSE
		try
			success = load_property(property_id)
		catch(var/exception/error)
			log_world("EXPERIMENTAL HOUSING: Error restoring '[property_id]': [error]")
		if(!success)
			blocked_property_saves[property_id] = TRUE
			log_world("EXPERIMENTAL HOUSING: Restore failed for '[property_id]'. Saving disabled for this estate.")


/datum/controller/subsystem/housing/proc/save_persistent_properties()
	var/saved = 0

	for(var/property_id in persistent_properties)
		CHECK_TICK

		try
			// Maintenance occurs only at the completed-round save, not during
			// an emergency restart or an ordinary mid-round snapshot.
			if(rent_round_closed)
				var/repaired = repair_estate_structures(property_id)
				if(repaired)
					log_world("EXPERIMENTAL HOUSING: Repaired [repaired] surviving security structure\s at '[property_id]'.")
			if(save_property(property_id))
				saved++
			else
				log_world("EXPERIMENTAL HOUSING: Could not save '[property_id]'.")
		catch(var/exception/error)
			log_world("EXPERIMENTAL HOUSING: Error saving '[property_id]': [error]")

	log_world("EXPERIMENTAL HOUSING: Automatically saved [saved] persistent propert[saved == 1 ? "y" : "ies"].")


/datum/controller/subsystem/housing/proc/get_property_id_at_turf(turf/T)
	if(!T)
		return null

	var/property_id = property_by_position["[T.x],[T.y],[T.z]"]
	if(property_id)
		return property_id
	return property_by_turf[T]

/datum/controller/subsystem/housing/proc/register_property_definition(
	property_id,
	property_type,
	rent_amount = 0,
	max_delinquent_rounds = 2
)
	if(!istext(property_id) || !length(property_id))
		return FALSE

	if(!(property_type in list(
		EXP_PROPERTY_TYPE_APARTMENT,
		EXP_PROPERTY_TYPE_HOME,
		EXP_PROPERTY_TYPE_MANSION
	)))
		return FALSE

	if(property_definitions[property_id])
		log_mapping("Duplicate Experimental housing definition for '[property_id]'.")
		return FALSE

	check_property_file_id(property_id)
	property_definitions[property_id] = list(
		"property_type" = property_type,
		"rent_amount" = max(0, round(rent_amount)),
		"max_delinquent_rounds" = max(1, round(max_delinquent_rounds))
	)

	return TRUE


/datum/controller/subsystem/housing/proc/get_property_lockhash(property_id)
	if(!istext(property_id) || !length(property_id))
		return null

	var/datum/experimental_property_record/record = get_property_record(property_id)

	if(!record || !istext(record.lock_id) || !length(record.lock_id))
		return null

	var/property_lockhash = GLOB.lockids[record.lock_id]

	if(property_lockhash)
		return property_lockhash

	property_lockhash = rand(1000, 9999)

	while(property_lockhash in GLOB.lockhashes)
		property_lockhash = rand(1000, 9999)

	GLOB.lockhashes += property_lockhash
	GLOB.lockids[record.lock_id] = property_lockhash

	return property_lockhash


/datum/controller/subsystem/housing/proc/create_property_key(property_id, atom/key_location)
	if(!key_location)
		return null

	var/property_lockhash = get_property_lockhash(property_id)

	if(!property_lockhash)
		return null

	var/datum/experimental_property_record/record = get_property_record(property_id)
	var/obj/item/roguekey/experimental_property/key = new(key_location)

	key.lockid = record.lock_id
	key.lockhash = property_lockhash

	return key

/datum/controller/subsystem/housing/proc/issue_property_key(property_id, mob/living/recipient)
	if(!istext(property_id) || !length(property_id))
		return FALSE

	if(!istype(recipient) || !recipient.client)
		return FALSE

	var/datum/experimental_property_record/record = get_property_record(property_id)

	if(!record || !record.holder_id || record.tenure_type == EXP_PROPERTY_TENURE_VACANT)
		return FALSE

	if(!is_household_member(property_id, recipient.client.ckey))
		return FALSE
	if(!property_entry_paid(record))
		to_chat(recipient, span_warning("The [record.mortgage_principal ? "mortgage deposit" : "full purchase price"] must be paid before a key can be issued."))
		return FALSE
	if(record.has_mortgage_account())
		complete_property_mortgage(record)

	var/obj/item/roguekey/experimental_property/key = create_property_key(property_id, recipient)

	if(!key)
		return FALSE

	return recipient.put_in_hands(key, del_on_fail = TRUE)

/datum/controller/subsystem/housing/proc/get_property_management_data(mob/user)
	var/list/properties = list()

	for(var/property_id in property_records)
		var/datum/experimental_property_record/record = property_records[property_id]

		if(!record || blocked_property_saves[property_id])
			continue

		var/is_vacant = record.tenure_type == EXP_PROPERTY_TENURE_VACANT
		var/can_request_key = FALSE

		if(isliving(user) && user.client && !is_vacant)
			can_request_key = is_household_member(record.property_id, user.client.ckey) && property_entry_paid(record)

		var/list/rent = get_property_payment_status(record)
		properties += list(list(
			"property_id" = record.property_id,
			"property_type" = record.property_type,
			"holder_name" = record.holder_name,
			"tenure_type" = record.tenure_type,
			"rent_amount" = record.get_recurring_payment_amount(),
			"payment_kind" = uppertext(record.get_payment_kind()),
			"rent_interval_rounds" = record.rent_interval_rounds,
			"delinquent_rounds" = rent ? rent["delinquent_rounds"] : record.delinquent_rounds,
			"is_vacant" = is_vacant,
			"can_request_key" = can_request_key
		))

	return properties

/datum/controller/subsystem/housing/proc/check_property_file_id(property_id)
	var/file_id = lowertext(sanitize_filename(property_id))
	if(!length(file_id))
		blocked_property_saves[property_id] = TRUE
		log_mapping("Experimental housing: '[property_id]' has no usable file identity.")
		return
	var/other = property_file_ids[file_id]
	if(other && other != property_id)
		blocked_property_saves[other] = TRUE
		blocked_property_saves[property_id] = TRUE
		log_mapping("Experimental housing: '[other]' and '[property_id]' share file identity '[file_id]'. Both estates are disabled.")
	else
		property_file_ids[file_id] = property_id

/// Validate after every region landmark has initialized and persistent maps have loaded.
/datum/controller/subsystem/housing/proc/validate_estate_spawn_positions()
	for(var/position_key in property_spawn_positions.Copy())
		var/list/coords = property_spawn_positions[position_key]
		var/turf/T = locate(coords[1], coords[2], coords[3])
		if(!T || property_regions[position_key] != "main" || !get_property_id_at_turf(T))
			log_mapping("Estate spawn at [position_key] is not inside a main property region.")
			property_spawn_positions -= position_key

/// Returns a safe, currently paid holder-only spawn on this map, or null.
/datum/controller/subsystem/housing/proc/get_estate_spawn_turf(holder_id)
	var/normalized_id = normalize_property_holder_id(holder_id)
	if(!normalized_id)
		return null
	for(var/position_key in property_spawn_positions)
		if(property_regions[position_key] != "main")
			continue
		var/list/coords = property_spawn_positions[position_key]
		var/turf/T = locate(coords[1], coords[2], coords[3])
		if(!istype(T, /turf/open/floor) || T.density || T.is_blocked_turf(FALSE) || (locate(/mob/living) in T))
			continue
		var/property_id = get_property_id_at_turf(T)
		var/datum/experimental_property_record/record = get_property_record(property_id)
		if(!record || record.holder_id != normalized_id || !property_entry_paid(record))
			continue
		return T
	return null
