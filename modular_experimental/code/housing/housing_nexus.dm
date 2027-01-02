// A construction receipt is both the persistent building and the spent blueprint.
// Never save the Nexus itself into a property DMM: that would give it two sources of truth.

/proc/experimental_nexus_tier(plan_id)
	switch(plan_id)
		if("nexus1")
			return 1
		if("nexus2")
			return 2
		if("nexus3")
			return 3
		if("nexus4")
			return 4
	return 0

/proc/experimental_construction_serial_valid(serial)
	if(!istext(serial) || copytext(serial, 1, 2) != "D")
		return FALSE
	var/number = text2num(copytext(serial, 2))
	return isnum(number) && number > 0 && number == round(number) && serial == "D[number]"

/datum/controller/subsystem/housing
	// Reserved even when a mapped tile has become unusable. Never silently replace a paid building.
	var/list/estate_nexus_orders = list()
	var/list/live_estate_nexuses = list()
	var/list/estate_alarm_bell_orders = list()
	var/list/live_estate_alarm_bells = list()

/datum/controller/subsystem/housing/proc/construction_receipt_path(serial)
	if(!experimental_construction_serial_valid(serial))
		return null
	return experimental_housing_scoped_path(EXP_ESTATE_CONSTRUCTION_DIR, "construction-[serial].json")

/datum/controller/subsystem/housing/proc/construction_demolition_path(serial)
	if(!experimental_construction_serial_valid(serial))
		return null
	return experimental_housing_scoped_path(EXP_ESTATE_CONSTRUCTION_DIR, "demolished-[serial].json")

/datum/controller/subsystem/housing/proc/blueprint_redeemed(serial)
	var/path = construction_receipt_path(serial)
	// Even an unreadable receipt must not make a serial spendable again.
	return path && fexists(path)

/datum/controller/subsystem/housing/proc/write_construction_marker(path, list/data)
	if(!path || fexists(path))
		return FALSE
	var/temp_path = "[path].tmp"
	var/encoded = json_encode(data)
	if(fexists(temp_path) && !fdel(temp_path))
		return FALSE
	if(!text2file(encoded, temp_path) || trim(file2text(temp_path)) != encoded)
		fdel(temp_path)
		return FALSE
	if(!fcopy(temp_path, path) || trim(file2text(path)) != encoded)
		fdel(temp_path)
		if(fexists(path) && !fdel(path))
			log_world("EXPERIMENTAL HOUSING: Could not remove incomplete construction marker '[path]'.")
		return FALSE
	fdel(temp_path)
	return TRUE

/datum/controller/subsystem/housing/proc/read_nexus_receipt(serial)
	var/path = construction_receipt_path(serial)
	if(!path || !fexists(path))
		return null
	var/list/data = safe_json_decode(file2text(path))
	if(!islist(data) || data["version"] != 1 || data["serial"] != serial || !istext(data["property_id"]) || !length(data["property_id"]) || (!experimental_nexus_tier(data["plan"]) && !experimental_estate_pylon_color(data["plan"]) && data["plan"] != "alarm_bell" && data["plan"] != "provision_drawer"))
		return null
	for(var/value in list(data["x"], data["y"], data["z"]))
		if(!isnum(value) || value < 1 || value != round(value))
			return null
	return data

/datum/controller/subsystem/housing/proc/nexus_tile_clear(turf/T)
	if(!isopenturf(T) || istype(T, /turf/open/transparent/openspace) || T.density)
		return FALSE
	for(var/atom/movable/A in T)
		if(QDELETED(A))
			continue
		if(A.density || istype(A, /obj/structure/estate_nexus) || istype(A, /obj/structure/estate_pylon) || istype(A, /obj/structure/estate_alarm_bell) || istype(A, /obj/structure/estate_provision_drawer) || istype(A, /obj/structure/fluff/traveltile))
			return FALSE
	return TRUE

/datum/controller/subsystem/housing/proc/load_estate_nexuses()
	var/prefix = "[experimental_housing_scope()]--construction-"
	for(var/filename in flist("[EXP_ESTATE_CONSTRUCTION_DIR]/"))
		CHECK_TICK
		if(copytext(filename, 1, length(prefix) + 1) != prefix || copytext(filename, -5) != ".json")
			continue
		var/serial = copytext(filename, length(prefix) + 1, -5)
		if(!experimental_construction_serial_valid(serial))
			continue
		if(fexists(construction_demolition_path(serial)))
			continue
		var/list/data = read_nexus_receipt(serial)
		if(!data)
			// Reserve the holding from the original order when the receipt is damaged.
			var/list/order = get_housing_document(serial)
			if(order && order["form"] == "blueprint_order")
				var/list/fields = order["fields"]
				if(experimental_nexus_tier(fields["plan"]) && !estate_nexus_orders[fields["property_id"]])
					estate_nexus_orders[fields["property_id"]] = serial
				else if(experimental_estate_pylon_color(fields["plan"]))
					reserve_estate_pylon(fields["property_id"], fields["plan"], serial)
				else if(fields["plan"] == "alarm_bell" && !estate_alarm_bell_orders[fields["property_id"]])
					estate_alarm_bell_orders[fields["property_id"]] = serial
				else if(fields["plan"] == "provision_drawer" && !estate_provision_orders[fields["property_id"]])
					estate_provision_orders[fields["property_id"]] = serial
			log_world("EXPERIMENTAL HOUSING: Invalid construction receipt '[serial]'.")
			continue
		var/property_id = data["property_id"]
		if(data["plan"] == "provision_drawer")
			load_estate_provision_drawer(data)
			continue
		if(data["plan"] == "alarm_bell")
			load_estate_alarm_bell(data)
			continue
		if(experimental_estate_pylon_color(data["plan"]))
			load_estate_pylon(data)
			continue
		if(estate_nexus_orders[property_id])
			log_world("EXPERIMENTAL HOUSING: Multiple active Nexus receipts for '[property_id]'. Skipping '[serial]'.")
			continue
		estate_nexus_orders[property_id] = serial
		var/turf/T = locate(data["x"], data["y"], data["z"])
		if(!T || get_property_id_at_turf(T) != property_id || !nexus_tile_clear(T))
			log_world("EXPERIMENTAL HOUSING: Nexus '[serial]' cannot be restored at its saved position. Receipt retained.")
			continue
		spawn_estate_nexus(data, T)

/datum/controller/subsystem/housing/proc/spawn_estate_nexus(list/data, turf/T)
	var/property_id = data["property_id"]
	var/obj/structure/estate_nexus/N = new(T)
	N.nexus_order_id = data["serial"]
	N.nexus_property_id = property_id
	N.nexus_tier = experimental_nexus_tier(data["plan"])
	N.refresh_nexus_name()
	live_estate_nexuses[property_id] = N
	N.load_nexus_fuel()
	return N

/datum/controller/subsystem/housing/proc/demolish_estate_nexus(obj/structure/estate_nexus/N)
	var/serial = N.nexus_order_id
	if(!serial)
		// Unregistered admin-spawned test objects have nothing to retire.
		return TRUE
	var/property_id = N.nexus_property_id
	if(estate_nexus_orders[property_id] != serial || live_estate_nexuses[property_id] != N)
		return FALSE
	var/path = construction_demolition_path(serial)
	if(!write_construction_marker(path, list("version" = 1, "serial" = serial, "property_id" = property_id)))
		log_world("EXPERIMENTAL HOUSING: Could not persist demolition of Nexus '[serial]'.")
		return FALSE
	estate_nexus_orders -= property_id
	live_estate_nexuses -= property_id
	log_game("EXPERIMENTAL HOUSING: Nexus '[serial]' at '[property_id]' destroyed. Its blueprint remains redeemed.")
	return TRUE

/obj/structure/estate_nexus
	name = "power nexus"
	desc = "Obsidian and carved stone encase an arcyne confluence. Its runes await the touch of a linked pylon."
	icon = 'icons/mob/summonable/32x32.dmi'
	icon_state = "obelisk-combined"
	anchored = TRUE
	density = TRUE
	max_integrity = 600
	resistance_flags = FIRE_PROOF
	var/nexus_order_id
	var/nexus_property_id
	var/nexus_tier = 1

/obj/structure/estate_nexus/Initialize(mapload)
	. = ..()
	icon_state = initial(icon_state)
	refresh_nexus_name()

/obj/structure/estate_nexus/proc/refresh_nexus_name()
	var/list/tiers = list("I", "II", "III", "IV")
	name = "power nexus [tiers[CLAMP(nexus_tier, 1, 4)]]"

/obj/structure/estate_nexus/examine(mob/user)
	. = ..()
	. += span_notice("Its grade is [nexus_tier].")
	if(nexus_property_id)
		. += span_notice("It is bound to the estate of [nexus_property_id].")
	var/list/pylons = nexus_linked_pylons()
	. += span_notice("Working linked pylons: [length(pylons)].")
	. += span_notice(nexus_fuel_description())
	. += span_info("The householder may feed arcyne melds or elemental, infernal and fae resources into it. Only contracted retainers can receive the power.")

/obj/structure/estate_nexus/deconstruct(disassembled = TRUE)
	if(nexus_order_id && !SShousing.demolish_estate_nexus(src))
		// Keep the building intact if the authoritative demolition record cannot be written.
		obj_destroyed = FALSE
		obj_integrity = max(1, obj_integrity)
		return
	return ..()

/obj/structure/estate_nexus/Destroy()
	// Direct admin deletion is not a demolition. The receipt is restored next round.
	if(SShousing && nexus_property_id && SShousing.live_estate_nexuses[nexus_property_id] == src)
		SShousing.live_estate_nexuses -= nexus_property_id
	return ..()

/proc/experimental_nexus_materials(turf/T)
	var/list/requirements = list(
		/obj/item/natural/stone = 10,
		/obj/item/magic/obsidian = 4,
		/obj/item/magic/melded/t4 = 1,
		/obj/item/magic/elemental/relic = 1
	)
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

/datum/controller/subsystem/housing/proc/can_build_estate_nexus(obj/item/paper/housing_blueprint/paper, turf/T, mob/living/user, property_id, plan_id)
	if(QDELETED(paper) || QDELETED(user) || !ishuman(user) || !user.client || user.stat != CONSCIOUS || !user.mind || !user.is_holding(paper) || paper.folded || paper.mailer || paper.trapped || (paper.resistance_flags & ON_FIRE))
		return FALSE
	if(SSticker.current_state != GAME_STATE_PLAYING || HAS_TRAIT(user, TRAIT_CURSE_MALUM) || user.get_skill_level(/datum/skill/craft/masonry) < SKILL_LEVEL_MASTER)
		return FALSE
	if(!T || !user.canUseTopic(T, BE_CLOSE) || get_property_id_at_turf(T) != property_id || get_property_id_at_turf(get_turf(user)) != property_id || blocked_property_saves[property_id])
		return FALSE
	if(!experimental_housing_can_build(user, T))
		return FALSE
	if(!experimental_nexus_tier(plan_id) || estate_nexus_orders[property_id] || !nexus_tile_clear(T))
		return FALSE
	if(!get_usable_blueprint(paper, property_id, plan_id))
		return FALSE
	for(var/obj/structure/fluff/traveltile/TT in range(7, user))
		if(TT.craftblock)
			return FALSE
	return TRUE

/obj/item/paper/housing_blueprint/pre_attack(atom/A, mob/living/user, params)
	if(..())
		return TRUE
	// Floors without integrity do not receive attack_turf. Intercept the normal item
	// interaction instead, and allow clicking a loose ingredient on the target tile.
	var/turf/T
	if(isturf(A))
		T = A
	else if(isturf(A.loc) && (istype(A, /obj/item/natural/stone) || istype(A, /obj/item/magic/obsidian) || istype(A, /obj/item/magic/melded/t4) || istype(A, /obj/item/magic/elemental/relic) || istype(A, /obj/item/natural/wood/plank) || istype(A, /obj/item/ingot/iron)))
		T = A.loc
	if(!T || !SShousing || !blueprint_order_id)
		return FALSE
	var/list/order = SShousing.get_housing_document(blueprint_order_id)
	if(!order || order["form"] != "blueprint_order")
		return FALSE
	var/list/fields = order["fields"]
	var/plan_id = fields["plan"]
	if(plan_id == "provision_drawer")
		return build_provision_drawer(T, user, fields["property_id"])
	if(plan_id == "alarm_bell")
		return build_estate_alarm_bell(T, user, fields["property_id"])
	if(experimental_estate_pylon_color(plan_id))
		return build_estate_pylon(T, user, fields["property_id"], plan_id)
	if(!experimental_nexus_tier(plan_id))
		return FALSE
	var/property_id = fields["property_id"]
	if(!ishuman(user) || user.doing)
		return TRUE
	if(user.get_skill_level(/datum/skill/craft/masonry) < SKILL_LEVEL_MASTER)
		to_chat(user, span_warning("Only a master mason can construct a power nexus."))
		return TRUE
	if(!SShousing.can_build_estate_nexus(src, T, user, property_id, plan_id))
		to_chat(user, span_warning("The site or blueprint is not suitable. A valid, unspent plan and a clear tile on its designated estate are required. Only one Nexus may stand on an estate."))
		return TRUE
	var/list/materials = experimental_nexus_materials(T)
	if(!materials)
		to_chat(user, span_warning("I need ten loose stones, four obsidian fragments, a magical confluence and an elemental relic on the construction tile."))
		return TRUE
	user.visible_message(span_notice("[user] begins laying the foundations of a power nexus."))
	if(!do_after(user, 12 SECONDS, target = T))
		return TRUE
	if(!SShousing.can_build_estate_nexus(src, T, user, property_id, plan_id))
		to_chat(user, span_warning("Construction can no longer proceed."))
		return TRUE
	// Recheck the materials after the timed action. No item or blueprint is spent until the receipt is committed.
	materials = experimental_nexus_materials(T)
	if(!materials)
		to_chat(user, span_warning("The required materials are no longer here."))
		return TRUE
	var/serial = blueprint_order_id
	var/list/data = list("version" = 1, "serial" = serial, "property_id" = property_id, "plan" = plan_id, "x" = T.x, "y" = T.y, "z" = T.z)
	if(!SShousing.write_construction_marker(SShousing.construction_receipt_path(serial), data))
		to_chat(user, span_warning("The estate records could not be updated. Nothing has been spent."))
		return TRUE
	// No sleeping operations between the last check, receipt and item consumption.
	SShousing.estate_nexus_orders[property_id] = serial
	for(var/obj/item/I as anything in materials)
		qdel(I)
	var/obj/structure/estate_nexus/N = SShousing.spawn_estate_nexus(data, T)
	N.add_fingerprint(user)
	log_game("EXPERIMENTAL HOUSING: [key_name(user)] built Nexus '[serial]' at '[property_id]'.")
	user.visible_message(span_notice("[user] finishes building [N]."))
	qdel(src)
	return TRUE


// The bell uses the same authoritative receipt and retirement markers as the other
// paid estate fixtures, not the general estate DMM snapshots.
/datum/controller/subsystem/housing/proc/load_estate_alarm_bell(list/data)
	var/property_id = data["property_id"]
	var/serial = data["serial"]
	if(estate_alarm_bell_orders[property_id])
		log_world("EXPERIMENTAL HOUSING: Multiple active bell receipts for '[property_id]'. Skipping '[serial]'.")
		return
	estate_alarm_bell_orders[property_id] = serial
	var/turf/T = locate(data["x"], data["y"], data["z"])
	if(!T || !is_retainer_turf(property_id, T) || !nexus_tile_clear(T))
		log_world("EXPERIMENTAL HOUSING: Bell '[serial]' cannot be restored. Receipt retained.")
		return
	spawn_estate_alarm_bell(data, T)

/datum/controller/subsystem/housing/proc/spawn_estate_alarm_bell(list/data, turf/T)
	var/obj/structure/estate_alarm_bell/B = new(T)
	B.bell_property_id = data["property_id"]
	B.bell_order_id = data["serial"]
	live_estate_alarm_bells[B.bell_property_id] = B
	return B

/datum/controller/subsystem/housing/proc/demolish_estate_alarm_bell(obj/structure/estate_alarm_bell/B)
	if(!B.bell_order_id)
		return TRUE
	var/property_id = B.bell_property_id
	var/serial = B.bell_order_id
	if(estate_alarm_bell_orders[property_id] != serial || live_estate_alarm_bells[property_id] != B)
		return FALSE
	if(!write_construction_marker(construction_demolition_path(serial), list("version" = 1, "serial" = serial, "property_id" = property_id)))
		return FALSE
	estate_alarm_bell_orders -= property_id
	live_estate_alarm_bells -= property_id
	log_game("EXPERIMENTAL HOUSING: Alarm bell '[serial]' at '[property_id]' destroyed.")
	return TRUE

/obj/structure/estate_alarm_bell
	name = "estate alarm bell"
	desc = "An arcyne-linked iron alarm bell. The household may ring it by hand, and retainers can sound it when danger arises."
	icon = 'icons/roguetown/misc/structure.dmi'
	icon_state = "bell"
	anchored = TRUE
	density = FALSE
	max_integrity = 300
	var/bell_property_id
	var/bell_order_id
	var/next_bell_ring = 0

/obj/structure/estate_alarm_bell/proc/ring_estate_alarm()
	if(QDELETED(src) || obj_destroyed || !bell_property_id || SShousing.live_estate_alarm_bells[bell_property_id] != src || !SShousing.is_retainer_turf(bell_property_id, get_turf(src)) || world.time < next_bell_ring)
		return FALSE
	next_bell_ring = world.time + 1 MINUTES
	visible_message(span_warning("[src] rings out a loud warning!"))
	loud_message("The [src] rings, sounding a call to arms", hearing_distance = 120)
	var/turf/origin_turf = get_turf(src)
	var/ring_frequency = get_rand_frequency()
	for(var/mob/player in GLOB.player_list)
		if(!isobserver(player))
			if(player.stat == DEAD || isbrain(player))
				continue
		if(get_dist(player, origin_turf) <= 120)
			player.playsound_local(origin_turf, 'modular_experimental/sounds/spells/calltoarms.ogg', 100, TRUE, ring_frequency, max_distance = 120, pressure_affected = FALSE)
	return TRUE

/obj/structure/estate_alarm_bell/attack_hand(mob/living/user)
	. = ..()
	if(. || !user?.client || !user.canUseTopic(src, BE_CLOSE))
		return
	if(!SShousing.is_household_member(bell_property_id, user.client.ckey))
		to_chat(user, span_warning("Only members of this household may ring its alarm."))
		return
	if(!ring_estate_alarm())
		to_chat(user, span_notice("The bell cannot be rung again yet."))

/obj/structure/estate_alarm_bell/deconstruct(disassembled = TRUE)
	if(bell_order_id && !SShousing.demolish_estate_alarm_bell(src))
		obj_destroyed = FALSE
		obj_integrity = max(1, obj_integrity)
		return
	return ..()

/obj/structure/estate_alarm_bell/Destroy()
	if(SShousing && bell_property_id && SShousing.live_estate_alarm_bells[bell_property_id] == src)
		SShousing.live_estate_alarm_bells -= bell_property_id
	return ..()

/proc/experimental_alarm_bell_materials(turf/T)
	var/list/requirements = list(/obj/item/natural/wood/plank = 3, /obj/item/ingot/iron = 3)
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

/datum/controller/subsystem/housing/proc/can_build_estate_alarm_bell(obj/item/paper/housing_blueprint/paper, turf/T, mob/living/user, property_id)
	if(QDELETED(paper) || QDELETED(user) || !ishuman(user) || !user.client || user.stat != CONSCIOUS || !user.mind || !user.is_holding(paper) || paper.folded || paper.mailer || paper.trapped || (paper.resistance_flags & ON_FIRE))
		return FALSE
	if(SSticker.current_state != GAME_STATE_PLAYING || HAS_TRAIT(user, TRAIT_CURSE_MALUM))
		return FALSE
	if(!T || !user.canUseTopic(T, BE_CLOSE) || !is_retainer_turf(property_id, T) || get_property_id_at_turf(get_turf(user)) != property_id || blocked_property_saves[property_id])
		return FALSE
	if(!experimental_housing_can_build(user, T) || estate_alarm_bell_orders[property_id] || !nexus_tile_clear(T) || !get_usable_blueprint(paper, property_id, "alarm_bell"))
		return FALSE
	for(var/obj/structure/fluff/traveltile/TT in range(7, user))
		if(TT.craftblock)
			return FALSE
	return TRUE

/obj/item/paper/housing_blueprint/proc/build_estate_alarm_bell(turf/T, mob/living/user, property_id)
	if(user.doing)
		return TRUE
	if(!SShousing.can_build_estate_alarm_bell(src, T, user, property_id))
		to_chat(user, span_warning("I need a valid alarm bell blueprint and a clear main-estate tile. Only one bell may stand per estate."))
		return TRUE
	var/list/materials = experimental_alarm_bell_materials(T)
	if(!materials)
		to_chat(user, span_warning("I need three loose planks and three iron ingots on the construction tile."))
		return TRUE
	user.visible_message(span_notice("[user] begins assembling an estate alarm bell."))
	if(!do_after(user, 10 SECONDS, target = T))
		return TRUE
	if(!SShousing.can_build_estate_alarm_bell(src, T, user, property_id))
		return TRUE
	materials = experimental_alarm_bell_materials(T)
	if(!materials)
		return TRUE
	var/serial = blueprint_order_id
	var/list/data = list("version" = 1, "serial" = serial, "property_id" = property_id, "plan" = "alarm_bell", "x" = T.x, "y" = T.y, "z" = T.z)
	if(!SShousing.write_construction_marker(SShousing.construction_receipt_path(serial), data))
		to_chat(user, span_warning("The estate records could not be updated. Nothing has been spent."))
		return TRUE
	SShousing.estate_alarm_bell_orders[property_id] = serial
	for(var/obj/item/I as anything in materials)
		qdel(I)
	var/obj/structure/estate_alarm_bell/B = SShousing.spawn_estate_alarm_bell(data, T)
	B.add_fingerprint(user)
	log_game("EXPERIMENTAL HOUSING: [key_name(user)] built alarm bell '[serial]' at '[property_id]'.")
	user.visible_message(span_notice("[user] finishes building [B]."))
	qdel(src)
	return TRUE
