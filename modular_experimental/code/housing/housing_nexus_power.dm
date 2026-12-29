// Nexus fuel is prepaid per round, not consumed separately by every guard.
// A powered round counts towards the three-round capacity. No staff and no
// working pylon means no charge is drawn from the bank.
#define EXP_NEXUS_FUEL_DIRECTORY "modular_experimental/data/housing/documents"

/proc/experimental_nexus_fuel_value(obj/item/I)
	if(!I)
		return 0
	// A meld is made of three materials. Keep those ingredients valuable on their own,
	// but reward making the meld instead of simply feeding its components.
	var/static/list/values = list(
		/obj/item/magic/infernal/ash = 3,
		/obj/item/magic/fae/dust = 3,
		/obj/item/magic/elemental/mote = 3,
		/obj/item/magic/infernal/fang = 13,
		/obj/item/magic/fae/scale = 13,
		/obj/item/magic/elemental/shard = 13,
		/obj/item/magic/infernal/core = 50,
		/obj/item/magic/fae/core = 50,
		/obj/item/magic/elemental/fragment = 50,
		/obj/item/magic/infernal/flame = 250,
		/obj/item/magic/fae/essence = 250,
		/obj/item/magic/elemental/relic = 250,
		/obj/item/magic/melded/t1 = 10,
		/obj/item/magic/melded/t2 = 40,
		/obj/item/magic/melded/t3 = 150,
		/obj/item/magic/melded/t4 = 750,
		/obj/item/magic/melded/t5 = 2000
	)
	return values[I.type] || 0

/obj/structure/estate_nexus
	var/nexus_fuel = 0
	var/nexus_fuel_generation = 0
	var/nexus_fuel_loaded = FALSE
	var/nexus_powered_this_round = FALSE
	var/next_nexus_power_attempt = 0

/obj/structure/estate_nexus/proc/nexus_round_cost()
	return 250 * CLAMP(nexus_tier, 1, 4)

/obj/structure/estate_nexus/proc/nexus_fuel_capacity()
	return nexus_round_cost() * (nexus_powered_this_round ? 2 : 3)

/obj/structure/estate_nexus/proc/nexus_fuel_path(slot)
	if(!experimental_construction_serial_valid(nexus_order_id))
		return null
	return experimental_housing_scoped_path(EXP_NEXUS_FUEL_DIRECTORY, "fuel-[nexus_order_id]-[slot].json")

/obj/structure/estate_nexus/proc/read_nexus_fuel(slot)
	var/path = nexus_fuel_path(slot)
	if(!path || !fexists(path))
		return null
	var/list/wrapper = safe_json_decode(file2text(path))
	if(!islist(wrapper) || !istext(wrapper["payload"]) || md5(wrapper["payload"]) != wrapper["checksum"])
		return null
	var/list/data = safe_json_decode(wrapper["payload"])
	if(!islist(data) || data["version"] != 1 || data["serial"] != nexus_order_id)
		return null
	var/generation = data["generation"]
	var/fuel = data["fuel"]
	if(!isnum(generation) || generation < 1 || round(generation) != generation || generation % 2 != slot)
		return null
	if(!isnum(fuel) || fuel < 0 || round(fuel) != fuel || fuel > nexus_round_cost() * 3)
		return null
	return data

/obj/structure/estate_nexus/proc/load_nexus_fuel()
	nexus_fuel_loaded = FALSE
	if(!experimental_construction_serial_valid(nexus_order_id))
		return FALSE
	var/list/latest
	for(var/slot in 0 to 1)
		var/path = nexus_fuel_path(slot)
		if(!fexists(path))
			continue
		var/list/data = read_nexus_fuel(slot)
		if(!data)
			// Don't trust an older balance if the latest expenditure may be damaged.
			// This is safer than silently recreating consumed fuel.
			log_world("EXPERIMENTAL HOUSING: Fuel record '[nexus_order_id]' slot [slot] is invalid. Nexus disabled pending review.")
			return FALSE
		if(!latest || data["generation"] > latest["generation"])
			latest = data
	nexus_fuel_generation = latest ? latest["generation"] : 0
	nexus_fuel = latest ? latest["fuel"] : 0
	nexus_fuel_loaded = TRUE
	return TRUE

/obj/structure/estate_nexus/proc/save_nexus_fuel(new_fuel)
	if(!nexus_fuel_loaded || !isnum(new_fuel) || new_fuel < 0 || round(new_fuel) != new_fuel || new_fuel > nexus_round_cost() * 3)
		return FALSE
	var/generation = nexus_fuel_generation + 1
	var/slot = generation % 2
	var/path = nexus_fuel_path(slot)
	if(!path)
		return FALSE
	var/temp_path = "[path].tmp"
	var/payload = json_encode(list("version" = 1, "serial" = nexus_order_id, "generation" = generation, "fuel" = new_fuel))
	var/encoded = json_encode(list("payload" = payload, "checksum" = md5(payload)))
	if(fexists(temp_path) && !fdel(temp_path))
		return FALSE
	if(!text2file(encoded, temp_path) || trim(file2text(temp_path)) != encoded)
		fdel(temp_path)
		return FALSE
	// Only replace the inactive slot. The previous good balance remains intact.
	if(fexists(path) && !fdel(path))
		fdel(temp_path)
		return FALSE
	if(!fcopy(temp_path, path) || trim(file2text(path)) != encoded)
		fdel(temp_path)
		if(fexists(path) && !fdel(path))
			nexus_fuel_loaded = FALSE
		log_world("EXPERIMENTAL HOUSING: Failed to save fuel for '[nexus_order_id]'.")
		return FALSE
	fdel(temp_path)
	nexus_fuel_generation = generation
	nexus_fuel = new_fuel
	return TRUE

/obj/structure/estate_nexus/proc/nexus_is_registered()
	return nexus_order_id && nexus_property_id && SShousing && SShousing.live_estate_nexuses[nexus_property_id] == src && SShousing.estate_nexus_orders[nexus_property_id] == nexus_order_id && !obj_destroyed && SShousing.is_property_turf(nexus_property_id, get_turf(src))

/obj/structure/estate_nexus/proc/nexus_linked_pylons()
	var/list/kinds = list()
	if(!nexus_is_registered())
		return kinds
	var/list/orders = SShousing.estate_pylon_orders[nexus_property_id]
	if(!length(orders))
		return kinds
	for(var/plan_id in orders)
		var/obj/structure/estate_pylon/P = SShousing.live_estate_pylons[orders[plan_id]]
		if(QDELETED(P) || P.obj_destroyed || P.pylon_property_id != nexus_property_id || P.pylon_plan_id != plan_id || !SShousing.is_property_turf(nexus_property_id, get_turf(P)))
			continue
		kinds += plan_id
	return kinds

/obj/structure/estate_nexus/proc/nexus_power_on()
	if(!nexus_is_registered() || !nexus_fuel_loaded || SSticker.current_state != GAME_STATE_PLAYING || SShousing.retainer_wages_closed)
		return FALSE
	if(nexus_powered_this_round)
		return TRUE
	var/cost = nexus_round_cost()
	if(nexus_fuel < cost || world.time < next_nexus_power_attempt)
		return FALSE
	if(!save_nexus_fuel(nexus_fuel - cost))
		next_nexus_power_attempt = world.time + 10 SECONDS
		return FALSE
	nexus_powered_this_round = TRUE
	log_game("EXPERIMENTAL HOUSING: Nexus '[nexus_order_id]' of '[nexus_property_id]' drew [cost] fuel for the round.")
	return TRUE

/obj/structure/estate_nexus/attackby(obj/item/I, mob/living/user, params)
	if(!istype(I, /obj/item/magic))
		return ..()
	var/value = experimental_nexus_fuel_value(I)
	if(!value)
		to_chat(user, span_warning("The Nexus cannot draw power from that material."))
		return TRUE
	if(!nexus_is_registered() || !nexus_fuel_loaded || !ishuman(user) || !user.client || user.stat != CONSCIOUS || !user.canUseTopic(src, BE_CLOSE) || !user.is_holding(I) || QDELETED(I) || (I.flags_1 & HOLOGRAM_1) || !I.can_craft_with() || SSticker.current_state != GAME_STATE_PLAYING || SShousing.retainer_wages_closed)
		return TRUE
	var/datum/experimental_property_record/property = SShousing.get_property_record(nexus_property_id)
	if(!property?.holder_id || property.holder_id != user.ckey)
		to_chat(user, span_warning("Only the householder may fuel this Nexus."))
		return TRUE
	var/space = max(0, nexus_fuel_capacity() - nexus_fuel)
	if(value > space)
		to_chat(user, span_warning("The Nexus has room for only [space] more fuel. A smaller arcyne material is needed."))
		return TRUE
	if(!save_nexus_fuel(nexus_fuel + value))
		to_chat(user, span_warning("The Nexus fails to accept the material. Nothing has been spent."))
		return TRUE
	log_game("EXPERIMENTAL HOUSING: [key_name(user)] fed [I.type] ([value] fuel) to Nexus '[nexus_order_id]'.")
	qdel(I)
	user.visible_message(span_notice("[user] feeds an arcyne material into [src]."), span_notice("The Nexus accepts [value] fuel. Banked: [nexus_fuel]/[nexus_fuel_capacity()]."))
	return TRUE

/obj/structure/estate_nexus/proc/nexus_fuel_description()
	if(!nexus_fuel_loaded)
		return "The Nexus cannot access its fuel records."
	var/status = nexus_powered_this_round ? "Powered for this round" : "Awaiting a charge"
	var/list/kinds = nexus_linked_pylons()
	if(!length(kinds))
		status = "Dormant; no working pylons"
	return "[status]. Banked fuel: [nexus_fuel]/[nexus_fuel_capacity()] ([round(nexus_fuel / nexus_round_cost(), 0.1)] rounds). One round costs [nexus_round_cost()] fuel."

/mob/living/carbon/human/species/human/northern/household_guard
	var/next_retainer_nexus_check = 0

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_nexus_source()
	if(client || !retainer_ready || !retainer_contract_id || !retainer_property_id || !retainer_holder || stat == DEAD || !isturf(loc) || !SShousing || SShousing.retainer_wages_closed || SSticker.current_state != GAME_STATE_PLAYING)
		return null
	if(SShousing.live_retainers[retainer_contract_id] != src || !retainer_contains(get_turf(src)))
		return null
	var/datum/experimental_property_record/property = SShousing.get_property_record(retainer_property_id)
	if(!property || property.holder_id != retainer_holder || !property.retainer_contracts[retainer_contract_id])
		return null
	var/obj/structure/estate_nexus/N = SShousing.live_estate_nexuses[retainer_property_id]
	if(QDELETED(N) || !N.nexus_is_registered() || !N.nexus_fuel_loaded)
		return null
	return N

/mob/living/carbon/human/species/human/northern/household_guard/Moved(atom/OldLoc, Dir, Forced = FALSE)
	. = ..()
	if(!QDELETED(src) && has_status_effect(/datum/status_effect/buff/estate_nexus) && (!isturf(loc) || !retainer_contains(get_turf(src))))
		retainer_clear_nexus()

/mob/living/carbon/human/species/human/northern/household_guard/Login()
	retainer_clear_nexus()
	return ..()

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_clear_nexus()
	remove_status_effect(/datum/status_effect/buff/estate_nexus)

/mob/living/carbon/human/species/human/northern/household_guard/proc/retainer_sync_nexus(force = FALSE)
	if(!force && world.time < next_retainer_nexus_check)
		return
	next_retainer_nexus_check = world.time + 2 SECONDS
	var/datum/status_effect/buff/estate_nexus/current = has_status_effect(/datum/status_effect/buff/estate_nexus)
	var/obj/structure/estate_nexus/N = retainer_nexus_source()
	if(!N)
		if(current)
			retainer_clear_nexus()
		return
	var/list/kinds = N.nexus_linked_pylons()
	if(!length(kinds) || !N.nexus_power_on())
		if(current)
			retainer_clear_nexus()
		return
	var/signature = "[N.nexus_order_id]:[N.nexus_tier]:[kinds.Join(",")]"
	if(current?.nexus_signature == signature)
		return
	if(current)
		retainer_clear_nexus()
	apply_status_effect(/datum/status_effect/buff/estate_nexus, signature, N.nexus_tier, kinds)

// A single status effect per guard: no area scans, no individual pylon processing.
// Stats use the native status system so gear and other effects are not overwritten.
/datum/status_effect/buff/estate_nexus
	id = "estate_nexus"
	duration = -1
	tick_interval = 2 SECONDS
	status_type = STATUS_EFFECT_UNIQUE
	on_remove_on_mob_delete = TRUE
	alert_type = /atom/movable/screen/alert/status_effect/buff/estate_nexus
	examine_text = "SUBJECTPRONOUN bears the quiet glow of the estate's arcyne pylons."
	var/nexus_signature
	var/nexus_grade
	var/list/pylon_kinds
	var/next_nexus_healing = 0
	var/next_nexus_stamina = 0
	var/datum/physiology/bastion_physiology
	var/bastion_modifier = 1

/datum/status_effect/buff/estate_nexus/on_creation(mob/living/new_owner, signature, grade, list/kinds)
	var/mob/living/carbon/human/species/human/northern/household_guard/G = new_owner
	// This effect must never be applied to a player or an ordinary NPC.
	if(!istype(G) || G.client || !G.retainer_nexus_source() || !islist(kinds) || !length(kinds))
		qdel(src)
		return FALSE
	nexus_signature = signature
	nexus_grade = CLAMP(grade, 1, 4)
	pylon_kinds = kinds.Copy()
	examine_text = "SUBJECTPRONOUN bears the quiet glow of the estate's pylons: [pylon_kinds.Join(", ")]."
	// Grades I and II grant +1; III and IV grant +2 and +3.
	var/bonus = max(1, nexus_grade - 1)
	effectedstats = list()
	if("vitality" in kinds)
		effectedstats[STATKEY_CON] = bonus
	if("might" in kinds)
		effectedstats[STATKEY_STR] = bonus
	if("swiftness" in kinds)
		effectedstats[STATKEY_SPD] = bonus
	if("precision" in kinds)
		effectedstats[STATKEY_PER] = bonus
	if("resolve" in kinds)
		effectedstats[STATKEY_WIL] = bonus
	if("wisdom" in kinds)
		effectedstats[STATKEY_INT] = bonus
	next_nexus_healing = world.time + 10 SECONDS
	next_nexus_stamina = world.time + 5 SECONDS
	return ..()

/datum/status_effect/buff/estate_nexus/on_apply()
	. = ..()
	if(!.)
		return
	var/mob/living/carbon/human/H = owner
	if(("bastion" in pylon_kinds) && H.physiology)
		bastion_physiology = H.physiology
		bastion_modifier = 1 - nexus_grade * 0.03
		bastion_physiology.brute_mod *= bastion_modifier
		bastion_physiology.burn_mod *= bastion_modifier

/datum/status_effect/buff/estate_nexus/on_remove()
	if(bastion_physiology && !QDELETED(bastion_physiology))
		bastion_physiology.brute_mod /= bastion_modifier
		bastion_physiology.burn_mod /= bastion_modifier
		bastion_physiology = null
	return ..()

/datum/status_effect/buff/estate_nexus/tick(wait, delta_time)
	var/mob/living/carbon/human/species/human/northern/household_guard/G = owner
	if(!istype(G) || G.client)
		qdel(src)
		return
	G.retainer_sync_nexus(TRUE)
	if(QDELETED(src) || QDELETED(G) || G.stat == DEAD)
		return
	if(("restoration" in pylon_kinds) && world.time >= next_nexus_healing)
		next_nexus_healing = world.time + 10 SECONDS
		if(G.getBruteLoss() > 0 || G.getFireLoss() > 0)
			var/healing = max(1, nexus_grade - 1)
			G.adjustBruteLoss(-healing, 0)
			G.adjustFireLoss(-healing, 0)
			G.updatehealth()
			G.update_damage_overlays()
	if(("wellspring" in pylon_kinds) && world.time >= next_nexus_stamina)
		next_nexus_stamina = world.time + 5 SECONDS
		if(G.stamina > 0)
			var/static/list/stamina_recovery = list(2, 3, 4, 6)
			G.stamina_add(-stamina_recovery[nexus_grade])

/atom/movable/screen/alert/status_effect/buff/estate_nexus
	name = "Estate Nexus"
	desc = "The linked estate pylons sustain this retainer while within its holding."
	icon_state = "buff"

#undef EXP_NEXUS_FUEL_DIRECTORY
