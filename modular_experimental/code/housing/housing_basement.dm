// Basement fixtures are mapped, not serialized with the player's buildings.
// All consumable benefits belong to the holding, never to the fixture or owner.

/datum/controller/subsystem/housing
	var/list/basement_states = list()
	var/list/barkus_pending_init = list()
	var/list/barkus_live_estates = list()
	var/list/barkus_pending_deaths = list()
	var/barkus_registry_ready = FALSE

/datum/controller/subsystem/housing/proc/basement_state(property_id)
	var/datum/estate_basement_state/state = basement_states[property_id]
	if(!state)
		state = new
		basement_states[property_id] = state
	return state

/datum/estate_basement_state
	var/chaos_fed = FALSE
	var/chaos_potential = FALSE
	var/archives_used = FALSE
	var/vein_hits = 0
	var/vein_next = 0
	var/medium_next = 0

/obj/proc/estate_basement_fixture()
	return istype(src, /obj/structure/estate_basement/frost) || istype(src, /obj/structure/estate_basement) || istype(src, /obj/structure/hotspring/estate_basement)

/obj/proc/estate_basement_property(mob/living/user)
	if(!SShousing || !ishuman(user) || !user.client || user.stat != CONSCIOUS || !user.canUseTopic(src, BE_CLOSE) || SSticker.current_state != GAME_STATE_PLAYING || SShousing.retainer_wages_closed)
		return null
	var/property_id = SShousing.get_property_id_at_turf(get_turf(src))
	var/datum/experimental_property_record/record = SShousing.property_records[property_id]
	if(!record?.holder_id || SShousing.blocked_property_saves[property_id])
		return null
	return property_id

/obj/structure/fluff/traveltile/estate_basement
	name = "cellar ladder"
	desc = "A ladder leading into the holding's cellar."
	icon = 'icons/roguetown/misc/structure.dmi'
	icon_state = "ladder11"
	watchable = FALSE
	craftblock = FALSE
	travel_message = "I begin to climb the cellar ladder..."
	travel_deny_message = "The cellar is sealed until the holding has been claimed and its entry payment made."
	var/quirk_id = "normal"

// The map's saved region identifies which end of the ladder is underground,
// even when the cellar and surface are on the same Z-level. Exits must remain
// usable after repossession or a failed property restore.
/obj/structure/fluff/traveltile/estate_basement/proc/estate_ladder_open()
	var/turf/T = get_turf(src)
	if(!SShousing || !T)
		return FALSE
	if(SShousing.property_regions["[T.x],[T.y],[T.z]"] == "basement")
		return TRUE
	var/property_id = SShousing.get_property_id_at_turf(T)
	var/datum/experimental_property_record/record = SShousing.get_property_record(property_id)
	return record?.holder_id && record.tenure_type != EXP_PROPERTY_TENURE_VACANT && !SShousing.blocked_property_saves[property_id] && SShousing.property_entry_paid(record)

// Both hand interaction and walking over the ladder use the native
// can_go/has_access path, including the attempt to peer through it.
/obj/structure/fluff/traveltile/estate_basement/has_access(atom/movable/AM)
	return estate_ladder_open() && ..()

// The native climb sleeps before performing travel: a holding may have
// changed hands during that delay. Recheck before moving anyone or anything.
/obj/structure/fluff/traveltile/estate_basement/perform_travel(obj/structure/fluff/traveltile/T, mob/living/L)
	if(!estate_ladder_open())
		to_chat(L, span_warning(travel_deny_message))
		return
	return ..()

/obj/structure/fluff/traveltile/estate_basement/examine(mob/user)
	. = ..()
	switch(quirk_id)
		if("hotspring")
			. += span_info("Steam rises from the hole. It feels soothing against my skin.")
		if("chaos")
			. += span_info("I hear whispers of chaos, and feel an unpredictable presence.")
		if("frost")
			. += span_info("A deathly cold rises from below.")
		if("barkus")
			. += span_info("I can hear soft barks and woofs...")
		if("flesh")
			. += span_info("Living flesh and vile Baothan corruption have overrun the cellar.")
		if("vein")
			. += span_info("I sense a force that would make a dwarf cry out, 'Weur Rich!'")
		if("archives")
			. += span_info("I sense a powerful arcyne force within...")
		if("medium")
			. += span_info("I hear the whispers of the dead.")
		else
			. += span_info("Nothing unusual seems to lie below.")

/obj/structure/fluff/traveltile/estate_basement/hotspring
	quirk_id = "hotspring"
/obj/structure/fluff/traveltile/estate_basement/chaos
	quirk_id = "chaos"
/obj/structure/fluff/traveltile/estate_basement/frost
	quirk_id = "frost"
/obj/structure/fluff/traveltile/estate_basement/barkus
	quirk_id = "barkus"
/obj/structure/fluff/traveltile/estate_basement/flesh
	quirk_id = "flesh"
/obj/structure/fluff/traveltile/estate_basement/vein
	quirk_id = "vein"
/obj/structure/fluff/traveltile/estate_basement/archives
	quirk_id = "archives"
/obj/structure/fluff/traveltile/estate_basement/medium
	quirk_id = "medium"

/mob/living/carbon/human
	// Shared across estate springs for this character; ordinary bathing is unaffected.
	var/next_estate_spring_heal = 0

/obj/structure/hotspring/estate_basement
	name = "healing hot spring"
	desc = "The warm water eases aches and closes minor injuries, though its restorative magic takes five minutes to renew."
	nomouseover = FALSE

/obj/structure/hotspring/estate_basement/attack_right(mob/user)
	var/mob/living/carbon/human/H = user
	if(!ishuman(H) || !estate_basement_property(H) || get_turf(H) != get_turf(src) || H.get_active_held_item())
		return ..()
	if(world.time < H.next_estate_spring_heal)
		to_chat(H, span_notice("The spring's restorative magic has not yet renewed, but I can still bathe."))
		return ..()
	to_chat(H, span_notice("I settle into the soothing water."))
	if(!do_after(H, 5 SECONDS, target = src) || !estate_basement_property(H) || get_turf(H) != get_turf(src) || H.get_active_held_item())
		return
	// Recheck after the delay so simultaneous interactions cannot grant extra healing.
	if(world.time >= H.next_estate_spring_heal)
		H.next_estate_spring_heal = world.time + 5 MINUTES
		H.adjustBruteLoss(-8, FALSE)
		H.adjustFireLoss(-8, FALSE)
		H.updatehealth()
		H.update_damage_overlays()
	H.relaxing_bath(2)

/obj/structure/estate_basement
	abstract_type = /obj/structure/estate_basement
	anchored = TRUE
	density = TRUE
	max_integrity = 0
	icon = 'icons/roguetown/misc/structure.dmi'

/obj/structure/estate_basement/proc/holding_state(mob/living/user)
	var/property_id = estate_basement_property(user)
	if(!property_id)
		to_chat(user, span_warning("The holding must be occupied before this can be used."))
		return null
	return SShousing.basement_state(property_id)

/obj/structure/estate_basement/proc/valid_offering(obj/item/I, mob/living/user)
	return !QDELETED(I) && user.is_holding(I) && !(I.flags_1 & HOLOGRAM_1) && I.can_craft_with() && !length(I.contents)

/obj/structure/estate_basement/chaos
	name = "Well of Chaos"
	desc = "An offering of powerful arcyne substance may awaken it. The well reshapes weapons and armour without regard for their worth."
	icon_state = "well"

/obj/structure/estate_basement/chaos/attack_hand(mob/living/user)
	var/datum/estate_basement_state/state = holding_state(user)
	if(!state)
		return
	if(state.chaos_potential)
		to_chat(user, span_notice("The well swirls with a single chaos potential."))
	else if(state.chaos_fed)
		to_chat(user, span_notice("The well is silent for this week."))
	else
		to_chat(user, span_notice("The well hungers for a powerful arcyne offering."))

/obj/structure/estate_basement/chaos/attackby(obj/item/I, mob/living/user, params)
	var/datum/estate_basement_state/state = holding_state(user)
	if(!state || !valid_offering(I, user))
		return
	if(istype(I, /obj/item/magic))
		if(state.chaos_fed || experimental_nexus_fuel_value(I) < 150)
			to_chat(user, span_warning("The well refuses the offering."))
			return
		state.chaos_fed = TRUE
		state.chaos_potential = TRUE
		qdel(I)
		to_chat(user, span_notice("The offering dissolves. A chaos potential awakens."))
		return
	if(!state.chaos_potential)
		to_chat(user, span_warning("The well needs a chaos potential."))
		return
	var/list/pool = experimental_chaos_pool(I)
	if(!length(pool))
		to_chat(user, span_warning("The well cannot reshape this kind of equipment."))
		return
	var/outcome = pick(pool)
	// Use a 200-point roll to halve the original percentage, including sub-1% odds.
	if(rand(1, 200) <= I.experimental_chaos_exceptional_chance)
		outcome = pick(/obj/item/rogueweapon/sword/long/judgement, /obj/item/clothing/suit/roguetown/armor/plate/cuirass/fluted/gold/heroic, /obj/item/rogueweapon/sword/long/heirloom)
	state.chaos_potential = FALSE
	qdel(I)
	var/obj/item/reward = new outcome(get_turf(src))
	reward.experimental_property_persistence_override = FALSE
	to_chat(user, span_notice("The well spits out [reward]."))

/obj/item
	var/experimental_chaos_category = null
	var/experimental_chaos_exceptional_chance = 1

/obj/item/clothing/suit/roguetown/armor
	experimental_chaos_category = /obj/item/clothing/suit/roguetown/armor

/obj/item/clothing/head/roguetown/helmet
	experimental_chaos_category = /obj/item/clothing/head/roguetown/helmet

/obj/item/rogueweapon/sword
	experimental_chaos_category = /obj/item/rogueweapon/sword

/obj/item/rogueweapon/sword/long
	experimental_chaos_category = /obj/item/rogueweapon/sword/long

/obj/item/clothing/under/roguetown
	experimental_chaos_category = /obj/item/clothing/under/roguetown

/obj/item/clothing/shoes/roguetown
	experimental_chaos_category = /obj/item/clothing/shoes/roguetown

/obj/item/clothing/gloves/roguetown
	experimental_chaos_category = /obj/item/clothing/gloves/roguetown

/obj/item/clothing/wrists/roguetown
	experimental_chaos_category = /obj/item/clothing/wrists/roguetown

/obj/item/clothing/neck/roguetown
	experimental_chaos_category = /obj/item/clothing/neck/roguetown

/obj/item/clothing/ring
	experimental_chaos_category = /obj/item/clothing/ring

/obj/item/rogueweapon/shield
	experimental_chaos_category = /obj/item/rogueweapon/shield

/obj/item/rogueweapon/huntingknife
	experimental_chaos_category = /obj/item/rogueweapon/huntingknife

/obj/item/rogueweapon/greatsword
	experimental_chaos_category = /obj/item/rogueweapon/greatsword

/obj/item/rogueweapon/mace
	experimental_chaos_category = /obj/item/rogueweapon/mace

/obj/item/rogueweapon/stoneaxe
	experimental_chaos_category = /obj/item/rogueweapon/stoneaxe

/obj/item/rogueweapon/greataxe
	experimental_chaos_category = /obj/item/rogueweapon/greataxe

/obj/item/rogueweapon/spear
	experimental_chaos_category = /obj/item/rogueweapon/spear

/obj/item/rogueweapon/halberd
	experimental_chaos_category = /obj/item/rogueweapon/halberd

/obj/item/rogueweapon/sword/psy
	experimental_chaos_exceptional_chance = 4

/obj/item/rogueweapon/sword/long/church
	experimental_chaos_exceptional_chance = 4

/obj/item/rogueweapon/sword/long/holysee_lesser
	experimental_chaos_exceptional_chance = 4

/obj/item/rogueweapon/sword/long/zizo
	experimental_chaos_exceptional_chance = 4

/obj/item/rogueweapon/sword/long/matthios
	experimental_chaos_exceptional_chance = 4

/obj/item/clothing/suit/roguetown/armor/plate/full/graggar
	experimental_chaos_exceptional_chance = 4

/obj/item/clothing/suit/roguetown/armor/plate/full/zizo
	experimental_chaos_exceptional_chance = 4

/obj/item/clothing/suit/roguetown/armor/plate/full/matthios
	experimental_chaos_exceptional_chance = 4

// Only explicitly curated equipment may be produced by the well.
/proc/experimental_chaos_pool(obj/item/I)
	if(!I || !I.experimental_chaos_category)
		return null
	if(istype(I, /obj/item/clothing) && !istype(I, /obj/item/clothing/ring))
		var/obj/item/clothing/C = I
		if(C.armor_class == ARMOR_CLASS_NONE)
			return null

	var/static/list/pools = list(
		/obj/item/clothing/suit/roguetown/armor = list(
			/obj/item/clothing/suit/roguetown/armor/leather,
			/obj/item/clothing/suit/roguetown/armor/leather/studded,
			/obj/item/clothing/suit/roguetown/armor/leather/heavy/coat,
			/obj/item/clothing/suit/roguetown/armor/plate/iron,
			/obj/item/clothing/suit/roguetown/armor/plate/full/iron,
			/obj/item/clothing/suit/roguetown/armor/plate/full/fluted,
			/obj/item/clothing/suit/roguetown/armor/plate/blacksteel_full_plate
		),
		/obj/item/clothing/head/roguetown/helmet = list(
			/obj/item/clothing/head/roguetown/helmet/leather,
			/obj/item/clothing/head/roguetown/helmet/heavy/barbute,
			/obj/item/clothing/head/roguetown/helmet/heavy/guard,
			/obj/item/clothing/head/roguetown/helmet/heavy/knight
		),
		/obj/item/rogueweapon/sword/long = list(
			/obj/item/rogueweapon/sword/long,
			/obj/item/rogueweapon/sword/long/broadsword,
			/obj/item/rogueweapon/sword/long/broadsword/steel,
			/obj/item/rogueweapon/sword/long/blacksteel
		),
		/obj/item/rogueweapon/sword = list(
			/obj/item/rogueweapon/sword/iron,
			/obj/item/rogueweapon/sword/bronze,
			/obj/item/rogueweapon/sword,
			/obj/item/rogueweapon/sword/decorated
		),
		/obj/item/clothing/under/roguetown = list(
			/obj/item/clothing/under/roguetown/trou/leather,
			/obj/item/clothing/under/roguetown/trou/leathertights/kneelpads,
			/obj/item/clothing/under/roguetown/platelegs/iron,
			/obj/item/clothing/under/roguetown/platelegs
		),
		/obj/item/clothing/shoes/roguetown = list(
			/obj/item/clothing/shoes/roguetown/boots/leather,
			/obj/item/clothing/shoes/roguetown/boots/leather/reinforced,
			/obj/item/clothing/shoes/roguetown/boots/armor/iron,
			/obj/item/clothing/shoes/roguetown/boots/armor,
			/obj/item/clothing/shoes/roguetown/boots/blacksteel/plateboots
		),
		/obj/item/clothing/gloves/roguetown = list(
			/obj/item/clothing/gloves/roguetown/fingerless_leather,
			/obj/item/clothing/gloves/roguetown/leather,
			/obj/item/clothing/gloves/roguetown/plate/iron,
			/obj/item/clothing/gloves/roguetown/plate
		),
		/obj/item/clothing/wrists/roguetown = list(
			/obj/item/clothing/wrists/roguetown/bracers/leather,
			/obj/item/clothing/wrists/roguetown/bracers/leather/heavy,
			/obj/item/clothing/wrists/roguetown/bracers/iron,
			/obj/item/clothing/wrists/roguetown/bracers
		),
		/obj/item/clothing/neck/roguetown = list(
			/obj/item/clothing/neck/roguetown/coif/padded,
			/obj/item/clothing/neck/roguetown/chaincoif/iron,
			/obj/item/clothing/neck/roguetown/gorget/steel,
			/obj/item/clothing/neck/roguetown/bevor
		),
		/obj/item/clothing/ring = list(
			/obj/item/clothing/ring/silver,
			/obj/item/clothing/ring/gold,
			/obj/item/clothing/ring/emerald,
			/obj/item/clothing/ring/ruby,
			/obj/item/clothing/ring/sapphire,
			/obj/item/clothing/ring/diamond
		),
		/obj/item/rogueweapon/shield = list(
			/obj/item/rogueweapon/shield/wood,
			/obj/item/rogueweapon/shield/iron,
			/obj/item/rogueweapon/shield/heater,
			/obj/item/rogueweapon/shield/tower/metal,
			/obj/item/rogueweapon/shield/tower/metal/blacksteel
		),
		/obj/item/rogueweapon/huntingknife = list(
			/obj/item/rogueweapon/huntingknife/idagger,
			/obj/item/rogueweapon/huntingknife/idagger/steel,
			/obj/item/rogueweapon/huntingknife/idagger/steel/rondel,
			/obj/item/rogueweapon/huntingknife/idagger/blacksteel
		),
		/obj/item/rogueweapon/greatsword = list(
			/obj/item/rogueweapon/greatsword/iron,
			/obj/item/rogueweapon/greatsword,
			/obj/item/rogueweapon/greatsword/grenz/flamberge,
			/obj/item/rogueweapon/greatsword/grenz/flamberge/blacksteel
		),
		/obj/item/rogueweapon/mace = list(
			/obj/item/rogueweapon/mace/bronze,
			/obj/item/rogueweapon/mace,
			/obj/item/rogueweapon/mace/steel,
			/obj/item/rogueweapon/mace/blacksteel
		),
		/obj/item/rogueweapon/stoneaxe = list(
			/obj/item/rogueweapon/stoneaxe,
			/obj/item/rogueweapon/stoneaxe/woodcut/bronze,
			/obj/item/rogueweapon/stoneaxe/battle,
			/obj/item/rogueweapon/stoneaxe/battle/blacksteel
		),
		/obj/item/rogueweapon/greataxe = list(
			/obj/item/rogueweapon/greataxe/bronze,
			/obj/item/rogueweapon/greataxe/steel,
			/obj/item/rogueweapon/greataxe/blacksteel
		),
		/obj/item/rogueweapon/spear = list(
			/obj/item/rogueweapon/spear/stone,
			/obj/item/rogueweapon/spear/bronze,
			/obj/item/rogueweapon/spear,
			/obj/item/rogueweapon/spear/silver
		),
		/obj/item/rogueweapon/halberd = list(
			/obj/item/rogueweapon/halberd,
			/obj/item/rogueweapon/halberd/bardiche,
			/obj/item/rogueweapon/halberd/glaive,
			/obj/item/rogueweapon/halberd/blacksteel
		)
	)

	var/list/pool = pools[I.experimental_chaos_category]
	if(!length(pool))
		return null
	return pool - list(I.type)

/obj/structure/estate_basement/vein
	name = "arcyne vein"
	desc = "Strange veins of metal form within the stone. Ten strokes of a pickaxe should break loose a fresh deposit."
	icon = 'icons/roguetown/items/ore.dmi'
	icon_state = "oregold1"

/obj/structure/estate_basement/vein/attackby(obj/item/I, mob/living/user, params)
	if(!istype(I, /obj/item/rogueweapon/pick))
		to_chat(user, span_warning("I need a pickaxe."))
		return
	var/datum/estate_basement_state/state = holding_state(user)
	if(!state || !valid_offering(I, user))
		return
	if(world.time < state.vein_next)
		to_chat(user, span_warning("The vein is depleted and needs time to replenish."))
		return
	if(!do_after(user, 2 SECONDS, target = src))
		return
	if(holding_state(user) != state || !valid_offering(I, user) || world.time < state.vein_next)
		return
	state.vein_hits++
	if(state.vein_hits < 10)
		to_chat(user, span_notice("The vein cracks. ([state.vein_hits]/10)"))
		return
	state.vein_hits = 0
	state.vein_next = world.time + 1 HOURS
	var/mob/living/carbon/human/H = user
	var/luck = clamp(H.STALUC, 0, 20)
	var/list/ores = list(
		/obj/item/rogueore/coal = 10,
		/obj/item/rogueore/copper = 14,
		/obj/item/rogueore/silver = 4 + luck,
		/obj/item/rogueore/gold = 2 + luck,
		/obj/item/roguegem/onyxa = 1 + round(luck / 3),
		/obj/item/roguegem/amber = 1 + round(luck / 3),
		/obj/item/roguegem/ruby = 1 + round(luck / 6),
		/obj/item/roguegem/diamond = 1 + round(luck / 8))
	if(luck < 20)
		ores[/obj/item/rogueore/iron] = 30 - luck
		ores[/obj/item/rogueore/tin] = 20 - luck
		ores[/obj/item/rogueore/cinnabar] = 20 - luck
	for(var/i in 1 to 5)
		var/ore_type = pickweight(ores)
		var/obj/item/reward = new ore_type(get_turf(src))
		reward.experimental_property_persistence_override = FALSE
	to_chat(user, span_notice("Five pieces of ore and stone tumble from the vein."))

/obj/structure/estate_basement/archives
	name = "Forgotten Archives"
	desc = "Ancient scripts crawl across the stone. Once a week, a powerful arcyne offering may reveal a scroll."
	icon = 'icons/roguetown/misc/bookshelf.dmi'
	icon_state = "bookcase"

/obj/structure/estate_basement/archives/attack_hand(mob/living/user)
	var/datum/estate_basement_state/state = holding_state(user)
	if(!state)
		return
	if(state.archives_used)
		to_chat(user, span_warning("The archives have yielded their secrets this week."))
	else
		to_chat(user, span_notice("The archives await a powerful arcyne offering."))

/obj/structure/estate_basement/archives/attackby(obj/item/I, mob/living/user, params)
	var/datum/estate_basement_state/state = holding_state(user)
	if(!state || !valid_offering(I, user))
		return
	if(state.archives_used)
		to_chat(user, span_warning("The archives have yielded their secrets this week."))
		return
	if(experimental_nexus_fuel_value(I) < 150)
		to_chat(user, span_warning("The archives refuse the offering. A more powerful arcyne material is needed."))
		return
	// Roll rarity first: adding another scroll to a tier must not change its odds.
	var/static/list/rarity_weights = list("basic" = 60, "superior" = 30, "greater" = 9, "mythic" = 1)
	var/static/list/scrolls = list(
		"basic" = list(
			/obj/item/enchantmentscroll/basic/woodcut, /obj/item/enchantmentscroll/basic/mining,
			/obj/item/enchantmentscroll/basic/xylix, /obj/item/enchantmentscroll/basic/light,
			/obj/item/enchantmentscroll/basic/holding, /obj/item/enchantmentscroll/basic/revealing),
		"superior" = list(
			/obj/item/enchantmentscroll/superior/nightvision, /obj/item/enchantmentscroll/superior/unbreaking,
			/obj/item/enchantmentscroll/superior/featherstep, /obj/item/enchantmentscroll/superior/fireresist,
			/obj/item/enchantmentscroll/superior/climbing, /obj/item/enchantmentscroll/superior/thievery,
			/obj/item/enchantmentscroll/superior/trekk, /obj/item/enchantmentscroll/superior/smithing),
		"greater" = list(
			/obj/item/enchantmentscroll/greater/lifesteal, /obj/item/enchantmentscroll/greater/lightning,
			/obj/item/enchantmentscroll/greater/voidtouched, /obj/item/enchantmentscroll/greater/frostveil,
			/obj/item/enchantmentscroll/greater/phoenixguard, /obj/item/enchantmentscroll/greater/woundclosing,
			/obj/item/enchantmentscroll/greater/returningweapon, /obj/item/enchantmentscroll/greater/sharpshooter),
		"mythic" = list(
			/obj/item/enchantmentscroll/mythic/infernalflame, /obj/item/enchantmentscroll/mythic/freeze,
			/obj/item/enchantmentscroll/mythic/rewind, /obj/item/enchantmentscroll/mythic/briars,
			/obj/item/enchantmentscroll/mythic/chaos_storm))
	var/list/pool = scrolls[pickweight(rarity_weights)]
	var/scroll_type = pick(pool)
	state.archives_used = TRUE
	qdel(I)
	var/obj/item/reward = new scroll_type(get_turf(src))
	reward.experimental_property_persistence_override = FALSE
	to_chat(user, span_notice("The offering dissolves, and a scroll emerges from between the ancient pages."))

/obj/structure/estate_basement/medium
	name = "Necra's Medium"
	desc = "A clouded orb. The dead may answer a question once an hour."
	icon = 'icons/roguetown/topadd/death/vamp-lord.dmi'
	icon_state = "scrying"

/obj/structure/estate_basement/medium/attack_hand(mob/living/user)
	var/datum/estate_basement_state/state = holding_state(user)
	if(!state || world.time < state.medium_next)
		to_chat(user, span_warning("The dead are silent."))
		return
	var/question = input(user, "Ask a question which may be answered yes or no.", "Necra's Medium") as null|text
	if(!question || QDELETED(src) || QDELETED(user) || holding_state(user) != state || world.time < state.medium_next)
		return
	question = trim(copytext(question, 1, 201))
	if(!length(question))
		return
	var/list/voters = list()
	for(var/mob/dead/observer/O in GLOB.player_list)
		if(O.client && O.ckey)
			voters[O.ckey] = O
	if(!length(voters))
		to_chat(user, span_notice("No spirits answer the summons."))
		return
	state.medium_next = world.time + 1 HOURS
	var/datum/estate_medium_poll/poll = new
	for(var/key in voters)
		var/mob/dead/observer/O = voters[key]
		INVOKE_ASYNC(poll, TYPE_PROC_REF(/datum/estate_medium_poll, ask), O, key, question)
	to_chat(user, span_notice("The medium calls to the dead."))
	sleep(31 SECONDS)
	if(!QDELETED(user))
		var/answer = "The dead cannot agree."
		if(poll.yes > poll.no)
			answer = "The dead answer: YES."
		else if(poll.no > poll.yes)
			answer = "The dead answer: NO."
		else if(!poll.yes && !poll.no)
			answer = "No spirit answers."
		to_chat(user, span_notice(answer))
	qdel(poll)

/datum/estate_medium_poll
	var/list/voted = list()
	var/yes = 0
	var/no = 0

/datum/estate_medium_poll/proc/ask(mob/dead/observer/O, voter_key, question)
	if(!O?.client || O.ckey != voter_key)
		return
	var/vote = tgui_alert(O, question, "Necra's Medium", list("Yes", "No", "Abstain"), 30 SECONDS)
	if(QDELETED(src) || !O?.client || O.ckey != voter_key || voted[voter_key])
		return
	voted[voter_key] = TRUE
	if(vote == "Yes")
		yes++
	else if(vote == "No")
		no++

/obj/structure/estate_basement/frost
	parent_type = /obj/structure/mannequin/male/decorative
	name = "Remnants of Frost"
	desc = "A frozen display of the Challenger's equipment. The relics may be taken only once."
	anchored = TRUE
	max_integrity = 0
	var/static/list/relic_gear = list(
		"head" = /obj/item/clothing/head/roguetown/helmet/heavy/everfrost,
		"armor" = /obj/item/clothing/suit/roguetown/armor/plate/full/everfrost,
		"pants" = /obj/item/clothing/under/roguetown/platelegs/everfrost,
		"gloves" = /obj/item/clothing/gloves/roguetown/plate/everfrost,
		"feet" = /obj/item/clothing/shoes/roguetown/boots/armor/everfrost,
		"neck" = /obj/item/clothing/neck/roguetown/bevor/everfrost,
		"wrists" = /obj/item/clothing/wrists/roguetown/bracers/everfrost)
	var/static/list/relic_weapons = list(
		/obj/item/rogueweapon/sword/long/everfrost,
		/obj/item/rogueweapon/sword/everfrost,
		/obj/item/rogueweapon/greatsword/everfrost,
		/obj/item/rogueweapon/sword/rapier/everfrost,
		/obj/item/rogueweapon/sword/long/kriegmesser/everfrost,
		/obj/item/rogueweapon/huntingknife/idagger/everfrost,
		/obj/item/rogueweapon/spear/billhook/everfrost)

/obj/structure/estate_basement/frost/Initialize(mapload)
	. = ..()
	return INITIALIZE_HINT_LATELOAD

/obj/structure/estate_basement/frost/LateInitialize()
	. = ..()
	var/property_id = SShousing?.get_property_id_at_turf(get_turf(src))
	if(!property_id || fexists(relic_marker(property_id)))
		return
	for(var/slot in relic_gear)
		var/item_type = relic_gear[slot]
		var/obj/item/I = new item_type(src)
		I.experimental_property_persistence_override = FALSE
		MannequinEquip(I, slot)

/obj/structure/estate_basement/frost/proc/relic_marker(property_id)
	return experimental_housing_scoped_path("modular_experimental/data/housing/documents", "frost-[md5(property_id)].json")

/obj/structure/estate_basement/frost/Topic(href, href_list)
	return

/obj/structure/estate_basement/frost/attackby(obj/item/I, mob/user)
	return

/obj/structure/estate_basement/frost/Destroy()
	for(var/slot in clothing)
		var/obj/item/I = clothing[slot]
		if(istype(I))
			clothing[slot] = null
			qdel(I)
	return ..()

/obj/structure/estate_basement/frost/attack_hand(mob/living/user)
	var/property_id = estate_basement_property(user)
	if(!property_id)
		return
	var/path = relic_marker(property_id)
	if(fexists(path))
		to_chat(user, span_notice("The relics have already been claimed."))
		return
	if(!SShousing.write_construction_marker(path, list("property_id" = property_id, "claimed" = TRUE)))
		to_chat(user, span_warning("The ice refuses to yield."))
		return
	for(var/slot in relic_gear)
		var/obj/item/I = clothing[slot]
		if(istype(I))
			clothing[slot] = null
			I.forceMove(get_turf(src))
		else
			var/item_type = relic_gear[slot]
			I = new item_type(get_turf(src))
		I.experimental_property_persistence_override = FALSE
	var/weapon_type = pick(relic_weapons)
	var/obj/item/reward = new weapon_type(get_turf(src))
	reward.experimental_property_persistence_override = FALSE
	update_icon()
	to_chat(user, span_notice("The ice cracks, and the relics are released."))

/mob/living/simple_animal/pet/dog/corgi/estate_barkus
	name = "Barkus"
	icon = 'modular_experimental/sprites/barkus.dmi'
	icon_state = "barkus"
	icon_living = "barkus"
	icon_dead = "barkus_dead"
	real_name = "Barkus"
	gender = MALE
	desc = "An exceptionally round, exceptionally useless little dog."
	unique_pet = TRUE
	speak_chance = 0
	wander = FALSE
	can_be_held = TRUE

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/show_inv(mob/user)
	return

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/Topic(href, href_list)
	if(href_list["add_inv"] || href_list["remove_inv"])
		return
	return ..()

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/MouseDrop(mob/over)
	if(over != usr || !ishuman(over))
		return ..()
	if(!barkus_lifecycle_ready || barkus_phasing || incorporeal_move)
		return
	var/mob/living/carbon/human/user = over
	if(QDELETED(src) || !isturf(loc) || buckled || user.incapacitated() || !user.Adjacent(src))
		return
	if(barkus_persistent && !barkus_adopted && !barkus_try_adoption(user))
		return
	if(user.get_active_held_item())
		to_chat(user, span_warning("My hands are full!"))
		return
	var/obj/item/clothing/head/mob_holder/holder = new(get_turf(src), src, null, null, null, null, FALSE)
	if(!user.put_in_active_hand(holder))
		qdel(holder)
		return
	user.visible_message(span_notice("[user] scoops up [src]."), span_notice("I scoop up [src]."))

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/can_be_pulled(user, grab_state, force)
	if(!barkus_lifecycle_ready || (barkus_persistent && !barkus_adopted))
		return FALSE
	if(barkus_phasing || incorporeal_move)
		return FALSE
	return ..()

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/attackby(obj/item/O, mob/user, params)
	if(barkus_phasing)
		return FALSE
	if(O.force_dynamic > 0)
		barkus_danger_until = world.time + 12 SECONDS
	. = ..()
	if(!QDELETED(src) && stat == CONSCIOUS && user && isturf(loc) && !istype(O, /obj/item/clothing/neck/petcollar))
		step_away(src, user)

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/attack_hand(mob/living/carbon/human/M)
	if(barkus_phasing || incorporeal_move)
		to_chat(M, span_notice("My hand passes straight through [src]."))
		return FALSE
	if(M.used_intent.type == INTENT_HELP && barkus_persistent && !barkus_adopted)
		barkus_try_adoption(M)
	if(M.used_intent.type == INTENT_HARM)
		barkus_danger_until = world.time + 12 SECONDS
	. = ..()
	if(QDELETED(src) || stat != CONSCIOUS || !M || !isturf(loc))
		return
	if(M.used_intent.type == INTENT_HARM)
		step_away(src, M)
	else if(M.used_intent.type == INTENT_HELP && prob(25))
		emote("me", 1, "paws uselessly at [M].")

/mob/living/simple_animal/pet/dog/corgi/estate_barkus
	var/barkus_home_id
	var/barkus_lifecycle_ready = FALSE
	var/barkus_persistent = FALSE
	var/barkus_adopted = FALSE
	var/barkus_arrival_pending = FALSE
	var/turf/barkus_return_goal
	var/barkus_next_return = 0
	var/barkus_return_failures = 0
	var/barkus_next_move = 0
	var/barkus_next_scan = 0
	var/barkus_next_bite = 0
	var/barkus_next_meal = 0
	var/barkus_next_drink = 0
	var/barkus_next_banter = 0
	var/barkus_next_wander = 0
	var/barkus_busy = FALSE
	var/barkus_heartbeat_timer
	var/barkus_debug_state = "initializing"
	var/datum/weakref/barkus_following
	var/barkus_follow_until = 0
	var/datum/weakref/barkus_fleeing
	var/obj/item/barkus_supply
	var/list/barkus_unreachable = list()
	var/barkus_supply_deadline = 0
	var/barkus_supply_progress_at = 0
	var/turf/barkus_supply_last_turf
	var/datum/weakref/barkus_chewing_food
	var/turf/barkus_wander_goal
	var/atom/barkus_path_target
	var/turf/barkus_path_goal
	var/barkus_path_home
	var/list/barkus_path
	var/barkus_next_path = 0
	var/barkus_path_failures = 0
	// Shared cooldown prevents independent magic timers firing back-to-back.
	var/barkus_next_magic = 0
	var/barkus_next_fortune = 0
	var/barkus_next_mirror = 0
	var/barkus_next_skeleton = 0
	var/barkus_next_dance = 0
	var/barkus_danger_until = 0
	var/barkus_next_phase_scan = 0
	var/barkus_phasing = FALSE
	var/barkus_phase_returning = FALSE
	var/barkus_phase_until = 0
	var/turf/barkus_phase_origin
	var/datum/weakref/barkus_phase_food
	var/barkus_phase_old_alpha
	var/barkus_phase_old_density
	var/barkus_phase_old_incorporeal

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/uses_native_food_seeking()
	return FALSE

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_can_act()
	return barkus_lifecycle_ready && !QDELETED(src) && can_have_ai && stat == CONSCIOUS && !resting && !buckled && !client && !pulledby && !binded && !doing && isturf(loc) && (mobility_flags & MOBILITY_MOVE)

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/handle_automated_speech(override)
	set waitfor = FALSE
	if(!barkus_can_act() || world.time < barkus_next_banter)
		return
	barkus_next_banter = world.time + rand(12 SECONDS, 30 SECONDS)
	if(prob(5))
		say(pick("meow", "nya"), forced = "poly")
	else
		say(pick("awouf", "boof", "burg?", "bork", "awa"), forced = "poly")

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/Hear(message, atom/movable/speaker, datum/language/message_language, raw_message, radio_freq, list/spans, message_mode, original_message)
	. = ..()
	var/mob/living/carbon/human/H = speaker
	if(!istype(H) || !H.client || H.stat != CONSCIOUS || radio_freq || !can_hear() || !barkus_can_act() || H.z != z || get_dist(src, H) > 6)
		return
	if(message_mode == MODE_WHISPER && get_dist(src, H) > 1)
		return
	if(barkus_phasing || experimental_retainer_normalize(raw_message) != "barkus walkies")
		return
	if((barkus_persistent && !barkus_adopted) || !barkus_authorized(H))
		return
	barkus_following = WEAKREF(H)
	barkus_follow_until = world.time + rand(25 SECONDS, 90 SECONDS)
	barkus_return_failures = 0
	barkus_return_goal = null
	barkus_supply = null
	barkus_wander_goal = null
	barkus_fleeing = null
	barkus_clear_path()

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_clear_path()
	barkus_path = null
	barkus_path_target = null
	barkus_path_goal = null
	barkus_path_home = null
	barkus_next_path = 0
	barkus_path_failures = 0

// Ordinary estate errands stay within the estate. Walkies deliberately use no property leash.
/turf/proc/barkus_reachable(caller, turf/T, home_id)
	if(home_id && !SShousing?.is_property_turf(home_id, T))
		return FALSE
	var/mob/living/simple_animal/pet/dog/corgi/estate_barkus/B = caller
	if(home_id && istype(B) && !B.barkus_home_turf(T))
		return FALSE
	return reachableTurftest3d(caller, T, null)

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_reached(atom/destination, distance)
	var/turf/T = get_turf(destination)
	if(!T)
		return FALSE
	return get_turf(src) == T || (distance && z == T.z && Adjacent(destination))

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_travel(atom/destination, distance, home_id)
	var/turf/goal = get_turf(destination)
	if(!goal || !barkus_can_act())
		return FALSE
	if(barkus_reached(destination, distance))
		barkus_clear_path()
		return TRUE
	if(barkus_path_target != destination || barkus_path_home != home_id)
		barkus_clear_path()
		barkus_path_target = destination
		barkus_path_home = home_id
	if(barkus_path_goal && (barkus_path_goal.z != goal.z || get_dist(barkus_path_goal, goal) > 2))
		barkus_path = null
	if(!length(barkus_path) && goal.z == z && get_dist(src, goal) <= 7)
		// Close, unobstructed targets need no expensive route request. If a direct
		// step fails, the usual A* path below handles walls and obstacles.
		var/turf/here = get_turf(src)
		var/direct_dir = get_dir(here, goal)
		var/turf/direct = get_step(here, direct_dir)
		if(direct_dir && direct && here.barkus_reachable(src, direct, home_id) && step(src, direct_dir))
			barkus_path_failures = 0
			return TRUE
	if(!length(barkus_path))
		if(world.time < barkus_next_path)
			return TRUE
		barkus_next_path = world.time + 2 SECONDS
		barkus_path_goal = goal
		// Use a bounded search rather than waiting in the shared pathfinder queue.
		var/max_route = istype(destination, /mob/living) ? 45 : 18
		var/list/new_path = AStar(src, goal, TYPE_PROC_REF(/turf, Heuristic_cardinal_3d), max_route, max_route, distance, adjacent = TYPE_PROC_REF(/turf, barkus_reachable), id = home_id)
		// If the closest tile is separated by a window, try reaching the actual item tile.
		if(distance && length(new_path) <= 1 && barkus_can_act() && barkus_path_target == destination && !barkus_reached(destination, distance))
			new_path = AStar(src, goal, TYPE_PROC_REF(/turf, Heuristic_cardinal_3d), max_route, max_route, 0, adjacent = TYPE_PROC_REF(/turf, barkus_reachable), id = home_id)
		// Pathfinding can yield; a new walkies order or pickup may have interrupted it.
		if(!barkus_can_act() || barkus_path_target != destination || barkus_path_home != home_id)
			return FALSE
		barkus_path = islist(new_path) ? new_path : null
		while(length(barkus_path) && barkus_path[1] == get_turf(src))
			barkus_path.Cut(1, 2)
		if(!length(barkus_path))
			barkus_path_failures++
			return barkus_path_failures < 3
	var/turf/current = get_turf(src)
	var/turf/next = barkus_path[1]
	var/direction = get_dir(current, next)
	if(next.z != current.z)
		var/obj/structure/stairs/stairs = locate() in current
		if(stairs)
			direction = next.z > current.z ? stairs.dir : GLOB.reverse_dir[stairs.dir]
		else
			direction = 0
	if(!direction || !current.barkus_reachable(src, next, home_id))
		barkus_path = null
		barkus_path_failures++
		return barkus_path_failures < 3
	step(src, direction)
	if(get_turf(src) == next)
		barkus_path.Cut(1, 2)
		barkus_path_failures = 0
	else
		barkus_path = null
		barkus_path_failures++
	return barkus_path_failures < 3

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_supply_valid(obj/item/I, home_id)
	if(QDELETED(I) || !isturf(I.loc) || (home_id && (!SShousing?.is_property_turf(home_id, get_turf(I)) || !barkus_home_turf(get_turf(I)))))
		return FALSE
	if(!istype(I, /obj/item/reagent_containers/food/snacks) && !istype(I, /obj/item/reagent_containers/glass))
		return FALSE
	if(barkus_food_off_limits(get_turf(I)) || barkus_supply_blocked(I))
		return FALSE
	if(istype(I, /obj/item/reagent_containers/food/snacks))
		return world.time >= barkus_next_meal
	if(istype(I, /obj/item/reagent_containers/glass))
		var/obj/item/reagent_containers/glass/G = I
		return world.time >= barkus_next_drink && G.reagents?.total_volume && G.is_drainable() && G.reagents.get_reagent_amount(/datum/reagent/water) == G.reagents.total_volume
	return FALSE

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_is_provision(turf/T)
	if(!T || !SShousing)
		return FALSE
	if(T in SShousing.retainer_provisions || (locate(/obj/structure/estate_provision_drawer) in T))
		return TRUE
	var/property_id = SShousing.get_property_id_at_turf(T)
	if(!property_id)
		return FALSE
	var/datum/experimental_property_record/record = SShousing.property_records[property_id]
	if(!record)
		return FALSE
	var/has_landmark = FALSE
	for(var/turf/P as anything in SShousing.retainer_provisions)
		if(SShousing.is_retainer_turf(property_id, P))
			has_landmark = TRUE
			break
	for(var/contract_id in record.retainer_contracts)
		var/list/contract = record.retainer_contracts[contract_id]
		if(islist(contract["provisions"]))
			if(experimental_retainer_turf(contract["provisions"]) == T)
				return TRUE
		else if(!has_landmark && experimental_retainer_turf(contract["post"]) == T)
			// A guard's post is the fallback provision tile when no spot is assigned.
			return TRUE
	return FALSE

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_supply_blocked(obj/item/I)
	var/id = REF(I)
	var/list/entry = barkus_unreachable[id]
	if(!entry)
		return FALSE
	if(world.time >= entry["until"] || get_turf(I) != entry["turf"])
		barkus_unreachable -= id
		return FALSE
	return TRUE

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_abandon_supply()
	if(!QDELETED(barkus_supply))
		barkus_unreachable[REF(barkus_supply)] = list("until" = world.time + 30 SECONDS, "turf" = get_turf(barkus_supply))
	barkus_supply = null
	barkus_supply_deadline = 0
	barkus_supply_last_turf = null
	barkus_next_scan = world.time
	barkus_clear_path()

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_set_supply(obj/item/I)
	if(barkus_supply == I)
		return
	barkus_supply = I
	barkus_supply_deadline = world.time + 10 SECONDS
	barkus_supply_progress_at = world.time
	barkus_supply_last_turf = get_turf(src)
	barkus_clear_path()

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_find_supply(home_id)
	for(var/id in barkus_unreachable.Copy())
		var/list/entry = barkus_unreachable[id]
		if(world.time >= entry["until"])
			barkus_unreachable -= id
	var/obj/item/closest
	var/nearest = 8
	// Floor and table items live directly on a turf. Never take from
	// containers, inventories, or any of the retainers' provision spots.
	for(var/obj/item/I in view(7, src))
		if(barkus_supply_valid(I, home_id) && get_dist(src, I) < nearest)
			closest = I
			nearest = get_dist(src, I)
	// Barkus can smell loose food through fences and walls, even when he
	// cannot see it. Water still uses line of sight and normal movement.
	if(home_id)
		for(var/obj/item/reagent_containers/food/snacks/F in range(7, src))
			if(F.z == z && barkus_supply_valid(F, home_id) && get_dist(src, F) < nearest)
				closest = F
				nearest = get_dist(src, F)
	return closest

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_eat_or_drink()
	var/obj/item/I = barkus_supply
	if(world.time < barkus_next_bite)
		return
	barkus_next_bite = world.time + 0.8 SECONDS
	face_atom(I)
	if(istype(I, /obj/item/reagent_containers/food/snacks))
		// Use Barkus's own five-bite meal rather than the generic dog attack/taste routine.
		if(barkus_chew(I))
			barkus_next_meal = world.time + 2 SECONDS
			barkus_supply = null
	else
		var/obj/item/reagent_containers/glass/G = I
		G.reagents.remove_reagent(/datum/reagent/water, 5)
		visible_message(span_notice("[src] laps water from [G]."))
		barkus_next_drink = world.time + 45 SECONDS
		barkus_supply = null

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_find_intruder(home_id)
	var/datum/experimental_property_record/record = SShousing?.property_records[home_id]
	if(!record?.holder_id)
		return null
	for(var/mob/living/carbon/human/H in view(5, src))
		if(!H.client?.ckey || H.stat != CONSCIOUS || !H.alpha || SShousing.get_property_id_at_turf(get_turf(H)) != home_id)
			continue
		if(!barkus_authorized(H))
			return H
	return null

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_flee(mob/living/H, home_id)
	var/turf/current = get_turf(src)
	var/turf/best
	var/best_distance = get_dist(src, H)
	for(var/direction in shuffle(GLOB.cardinals.Copy()))
		var/turf/T = get_step(src, direction)
		if(!T || !current.barkus_reachable(src, T, home_id))
			continue
		var/distance = get_dist(T, H)
		if(distance > best_distance)
			best = T
			best_distance = distance
	if(best)
		return step(src, get_dir(src, best))
	return FALSE

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_choose_wander(home_id)
	var/list/choices = list()
	for(var/turf/T in range(7, src))
		if(T == get_turf(src) || T.z != z || T.density || !T.can_traverse_safely(src))
			continue
		if(home_id && (!SShousing.is_property_turf(home_id, T) || !barkus_home_turf(T)))
			continue
		choices += T
	if(length(choices))
		return pick(choices)
	return null

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/handle_automated_movement()
	set waitfor = FALSE
	if(barkus_busy)
		return FALSE
	if(!barkus_can_act())
		barkus_debug_state = "unable to act"
		if(barkus_phasing)
			barkus_end_phase(TRUE)
		return FALSE
	if(world.time < barkus_next_move)
		return FALSE
	barkus_next_move = world.time + 0.5 SECONDS
	barkus_busy = TRUE
	try
		barkus_tick()
	catch(var/exception/E)
		barkus_busy = FALSE
		barkus_debug_state = "AI runtime: [E]"
		log_world("BARKUS AI: [E]")
		barkus_supply = null
		barkus_wander_goal = null
		barkus_clear_path()
		if(barkus_phasing)
			barkus_end_phase(TRUE)
		barkus_next_move = world.time + 2 SECONDS
	barkus_busy = FALSE
	return TRUE

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_tick()
	if(barkus_persistent && !barkus_adopted)
		for(var/mob/living/carbon/human/H in view(4, src))
			if(barkus_try_adoption(H))
				break
	if(barkus_persistent && barkus_arrival_pending)
		if(barkus_home_turf(get_turf(src)) && !barkus_in_cellar(get_turf(src)))
			barkus_arrival_pending = FALSE
		else if(!barkus_phasing && !barkus_household_in_cellar())
			if(barkus_move_upstairs())
				return
	var/property_here = SShousing?.get_property_id_at_turf(get_turf(src))
	if(!barkus_home_id && property_here)
		barkus_home_id = property_here
	var/home_id = property_here == barkus_home_id ? barkus_home_id : null
	if(barkus_phasing)
		barkus_debug_state = barkus_phase_returning ? "phasing home" : "phasing to food"
		barkus_phase_tick()
		return
	if(!barkus_persistent || barkus_adopted)
		barkus_magic_tick()
	var/mob/living/carbon/human/leader = barkus_following?.resolve()
	if(leader && world.time < barkus_follow_until && leader.stat == CONSCIOUS && get_turf(leader) && barkus_authorized(leader))
		// No estate check: Barkus may accompany a player into the town or outdoors.
		barkus_debug_state = "following [leader]"
		barkus_travel(leader, 1, null)
		return
	if(barkus_following)
		barkus_following = null
		barkus_clear_path()
		barkus_next_wander = world.time
		barkus_next_scan = world.time
	if(barkus_persistent && barkus_adopted && !barkus_arrival_pending)
		if(barkus_in_cellar(get_turf(src)))
			barkus_arrival_pending = TRUE
		else if(!barkus_home_turf(get_turf(src)))
			if(barkus_return_home())
				return
		else
			barkus_return_failures = 0
			if(barkus_return_goal)
				barkus_return_goal = null
				barkus_clear_path()
	if(world.time >= barkus_next_scan)
		barkus_next_scan = world.time + 2 SECONDS
		var/mob/living/intruder = home_id ? barkus_find_intruder(home_id) : null
		barkus_fleeing = intruder ? WEAKREF(intruder) : null
		if(!barkus_supply_valid(barkus_supply, home_id))
			barkus_set_supply(barkus_find_supply(home_id))
		else if(!barkus_reached(barkus_supply, 1))
			var/obj/item/closer = barkus_find_supply(home_id)
			if(closer && closer != barkus_supply && get_dist(src, closer) < get_dist(src, barkus_supply))
				barkus_set_supply(closer)
	var/mob/living/threat = barkus_fleeing?.resolve()
	if(threat && home_id && threat.z == z && get_dist(src, threat) <= 5)
		barkus_debug_state = "avoiding intruder [threat]"
		if(barkus_flee(threat, home_id))
			barkus_clear_path()
			return
		// A cornered dog must not permanently freeze: if no escape exists,
		// he can still eat nearby food and resume wandering.
	if(home_id && (!barkus_persistent || barkus_adopted) && !barkus_arrival_pending && world.time >= barkus_next_phase_scan)
		barkus_next_phase_scan = world.time + 2 SECONDS
		var/obj/item/reagent_containers/food/snacks/external_food = barkus_find_external_food(home_id)
		if(external_food)
			barkus_begin_phase(external_food)
			return
	if(barkus_supply_valid(barkus_supply, home_id))
		barkus_wander_goal = null
		if(barkus_reached(barkus_supply, 1))
			barkus_debug_state = "consuming [barkus_supply]"
			barkus_clear_path()
			barkus_eat_or_drink()
		else
			var/obj/item/supply = barkus_supply
			barkus_debug_state = "moving to [supply]"
			if(get_turf(src) != barkus_supply_last_turf)
				barkus_supply_progress_at = world.time
				barkus_supply_last_turf = get_turf(src)
			if(world.time >= barkus_supply_deadline || world.time >= barkus_supply_progress_at + 3 SECONDS)
				if(barkus_try_phase_supply(supply, home_id))
					return
				barkus_debug_state = "abandoned unreachable [supply]"
				barkus_abandon_supply()
				return
			if(!barkus_travel(supply, 1, home_id) && barkus_supply == supply)
				if(barkus_try_phase_supply(supply, home_id))
					return
				barkus_debug_state = "abandoned unreachable [supply]"
				barkus_abandon_supply()
		return
	barkus_supply = null
	barkus_debug_state = "wandering"
	if((!barkus_persistent || barkus_adopted) && world.time >= barkus_next_dance && !barkus_in_danger())
		barkus_next_dance = world.time + rand(90 SECONDS, 3 MINUTES)
		barkus_dance()
		return
	if(!barkus_wander_goal && world.time >= barkus_next_wander)
		barkus_wander_goal = barkus_choose_wander(home_id)
		barkus_next_wander = world.time + rand(1 SECONDS, 4 SECONDS)
	if(barkus_wander_goal)
		if(barkus_reached(barkus_wander_goal, 0) || !barkus_travel(barkus_wander_goal, 0, home_id))
			barkus_wander_goal = null
			barkus_next_wander = world.time + rand(1 SECONDS, 4 SECONDS)
			barkus_clear_path()

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/Initialize(mapload)
	. = ..()
	barkus_next_fortune = world.time + rand(15 MINUTES, 25 MINUTES)
	barkus_next_mirror = world.time + rand(10 MINUTES, 20 MINUTES)
	barkus_next_skeleton = world.time + rand(20 MINUTES, 35 MINUTES)
	barkus_next_dance = world.time + rand(90 SECONDS, 3 MINUTES)
	barkus_heartbeat_timer = addtimer(CALLBACK(src, PROC_REF(barkus_heartbeat)), 0.5 SECONDS, TIMER_LOOP | TIMER_STOPPABLE)
	if(SShousing && !SShousing.barkus_registry_ready)
		SShousing.barkus_pending_init |= src

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/Destroy()
	if(SShousing)
		SShousing.barkus_pending_init -= src
		if(barkus_persistent && SShousing.barkus_live_estates[barkus_home_id] == src)
			SShousing.barkus_live_estates -= barkus_home_id
	if(barkus_heartbeat_timer)
		deltimer(barkus_heartbeat_timer)
		barkus_heartbeat_timer = null
	return ..()

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/consider_wakeup()
	// Estate pets must stay active even if an administrator is testing as a ghost.
	if(can_have_ai && !client && stat != DEAD)
		toggle_ai(AI_ON)
		return TRUE
	return ..()

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_heartbeat()
	if(QDELETED(src) || stat == DEAD || client || !can_have_ai)
		return
	if(!barkus_lifecycle_ready)
		if(!SShousing?.barkus_registry_ready || !barkus_initialize_estate())
			return
	handle_automated_movement()
	handle_automated_speech()

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/examine(mob/user)
	. = ..()
	if(user.client?.holder)
		. += span_notice("Barkus AI: [barkus_debug_state]; estate: [barkus_home_id ? barkus_home_id : "none"]; lifecycle: [barkus_persistent ? (barkus_adopted ? "adopted" : "undiscovered") : "unbound"]; AIStatus: [AIStatus]; busy: [barkus_busy]; can act: [barkus_can_act()].")
		. += span_notice("Mobility: [mobility_flags]; stat: [stat]; resting: [resting]; pulled: [!!pulledby]; buckled: [!!buckled]; doing: [!!doing]; on floor: [isturf(loc)].")

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/adjustHealth(amount, updating_health = TRUE, forced = FALSE)
	if(amount > 0)
		barkus_danger_until = world.time + 12 SECONDS
	return ..()

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/death(gibbed)
	if(!barkus_lifecycle_ready && SShousing?.barkus_registry_ready)
		if(!barkus_initialize_estate())
			return
	if(barkus_phasing)
		barkus_end_phase(TRUE)
	if(barkus_persistent && barkus_home_id && SShousing)
		SShousing.barkus_record_death(barkus_home_id)
	return ..()

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/revive(full_heal = FALSE, admin_revive = FALSE, bypass_foreign_brain_check = FALSE)
	if(barkus_persistent && ((SShousing && SShousing.barkus_pending_deaths[barkus_home_id]) || fexists(experimental_barkus_marker(barkus_home_id, "dead"))))
		return FALSE
	return ..()

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_employer()
	var/datum/experimental_property_record/record = SShousing?.property_records[barkus_home_id]
	if(!record?.holder_id || !SShousing.property_entry_paid(record))
		return null
	for(var/mob/living/carbon/human/H in view(6, src))
		if(H.stat == CONSCIOUS && H.client?.ckey == record.holder_id && barkus_authorized(H))
			return H
	return null

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_magic_tick()
	if(world.time < barkus_next_magic)
		return
	if(world.time >= barkus_next_fortune)
		var/mob/living/carbon/human/H = barkus_employer()
		if(H)
			barkus_next_fortune = world.time + rand(15 MINUTES, 25 MINUTES)
			barkus_next_magic = world.time + 5 MINUTES
			barkus_cast_fortune(H)
			return
		else
			barkus_next_fortune = world.time + 5 SECONDS
	if(world.time >= barkus_next_mirror)
		barkus_next_mirror = world.time + rand(10 MINUTES, 20 MINUTES)
		var/mob/living/simple_animal/barkus_apparition/mirror/M = new(barkus_summon_turf())
		M.appearance = appearance
		M.name = name
		M.real_name = real_name
		playsound(src, 'modular_experimental/sounds/spells/mirrorimage.ogg', 75, FALSE)
		barkus_next_magic = world.time + 5 MINUTES
		return
	if(world.time >= barkus_next_skeleton)
		barkus_next_skeleton = world.time + rand(20 MINUTES, 35 MINUTES)
		barkus_next_magic = world.time + 5 MINUTES
		new /mob/living/simple_animal/barkus_apparition/skeleton(barkus_summon_turf())
		playsound(src, 'modular_experimental/sounds/spells/raiseskelet.ogg', 75, FALSE)

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_cast_fortune(mob/living/carbon/human/H)
	set waitfor = FALSE
	if(QDELETED(H) || H.stat != CONSCIOUS || H.z != z || get_dist(src, H) > 6 || barkus_employer() != H)
		return
	visible_message(span_emote("<b>[src]</b> [pick("tries his fortune...", "takes a chance...", "prepares to gamble...")]"), log_seen = SEEN_LOG_EMOTE)
	sleep(2.5 SECONDS)
	if(QDELETED(src) || stat != CONSCIOUS)
		return
	// Perform exactly one roll: the displayed result is the spell's actual outcome.
	var/success = stat_roll(STATKEY_LCK)
	var/chance = clamp(STALUC * 5, 0, 100)
	var/result = success ? span_green("SUCCEEDS and [pick("could make an arrow turn around and climb back into the bow!", "has a rabbit's paw in his pocket!", "persists through pure luck!")]") : span_danger("FAILS and [pick("realizes the game was rigged from the start...", "gets dealt a bad hand...", "has the odds stacked against him...")] [chance]%")
	visible_message("<b>[src]</b> [result]", log_seen = SEEN_LOG_EMOTE)
	if(QDELETED(H) || H.stat != CONSCIOUS || H.z != z || get_dist(src, H) > 6 || barkus_employer() != H)
		return
	if(success)
		switch(pick("bloodlust", "heal", "dispel", "stat"))
			if("bloodlust")
				playsound(H, 'modular_experimental/sounds/spells/bloodlust.ogg', 75, FALSE)
				H.apply_status_effect(/datum/status_effect/buff/retainer_bloodlust)
			if("heal")
				playsound(H, 'modular_experimental/sounds/spells/basicheal.ogg', 65, FALSE)
				experimental_retainer_heal(H, 12)
			if("dispel")
				playsound(H, 'modular_experimental/sounds/spells/dispel.ogg', 75, FALSE)
				if(length(H.status_effects))
					for(var/datum/status_effect/E as anything in H.status_effects.Copy())
						if(experimental_retainer_dispellable(E, TRUE))
							qdel(E)
			if("stat")
				playsound(H, 'modular_experimental/sounds/spells/basicheal.ogg', 65, FALSE)
				H.apply_status_effect(/datum/status_effect/buff/barkus_fortune)
	else
		switch(pick("curse", "manadrain", "polymorph", "sleep", "slow"))
			if("curse")
				playsound(H, 'modular_experimental/sounds/spells/curse.ogg', 70, FALSE)
				H.apply_status_effect(/datum/status_effect/debuff/retainer_curse)
			if("manadrain")
				// Arcyne casting in this codebase spends stamina, like the retainer drain.
				H.stamina_add(min(20, max(0, H.max_stamina - H.stamina)))
				playsound(H, 'modular_experimental/sounds/spells/manadrain.ogg', 75, FALSE)
			if("polymorph")
				if(!experimental_retainer_controlled(H))
					H.apply_status_effect(/datum/status_effect/debuff/retainer_polymorph)
			if("sleep")
				if(!experimental_retainer_controlled(H))
					H.apply_status_effect(/datum/status_effect/debuff/retainer_sleep)
			if("slow")
				H.apply_status_effect(/datum/status_effect/debuff/retainer_slow)
				playsound(H, 'modular_experimental/sounds/spells/slow.ogg', 75, FALSE)

/datum/status_effect/buff/barkus_fortune
	id = "barkus_fortune"
	duration = 60 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/buff/barkus_fortune
	examine_text = "SUBJECTPRONOUN has been blessed by a very round dog."

/datum/status_effect/buff/barkus_fortune/on_creation(mob/living/new_owner)
	var/list/choices = list()
	for(var/key in list(STATKEY_STR, STATKEY_PER, STATKEY_INT, STATKEY_CON, STATKEY_WIL, STATKEY_SPD, STATKEY_LCK))
		if(new_owner && new_owner.get_stat(key) < 20)
			choices += key
	effectedstats = list()
	if(length(choices))
		effectedstats[pick(choices)] = 1
	return ..()

/atom/movable/screen/alert/status_effect/buff/barkus_fortune
	name = "Barkus' Blessing"
	desc = "Fortune smiles upon me, temporarily increasing a random attribute."
	icon_state = "buff"

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_summon_turf()
	var/turf/origin = get_turf(src)
	for(var/direction in shuffle(GLOB.cardinals.Copy()))
		var/turf/T = get_step(src, direction)
		if(T && origin.reachableTurftest3d(src, T, null))
			return T
	return origin

// Disposable visual doubles have no hostile AI, loot, butcher results, or pet abilities.
/mob/living/simple_animal/barkus_apparition
	name = "apparition"
	gender = MALE
	maxHealth = 1
	health = 1
	wander = FALSE
	move_resist = INFINITY
	density = FALSE
	melee_damage_lower = 0
	melee_damage_upper = 0
	harm_intent_damage = 0
	faction = list("neutral")
	speak_chance = 0
	can_be_held = FALSE
	var/next_look = 0

/mob/living/simple_animal/barkus_apparition/mirror
	name = "Barkus"
	desc = "An exceptionally round, exceptionally useless little dog."
	icon = 'modular_experimental/sprites/barkus.dmi'
	icon_state = "barkus"
	icon_living = "barkus"
	icon_dead = "barkus_dead"
	mob_size = MOB_SIZE_SMALL

/mob/living/simple_animal/barkus_apparition/skeleton
	name = "Skeleton"
	desc = "A remarkably useless skeleton."
	icon = 'modular_hearthstone/icons/mob/skeletons.dmi'
	icon_state = "skeleton"
	icon_living = "skeleton"
	icon_dead = "skeleton_dead"
	mob_biotypes = MOB_UNDEAD|MOB_HUMANOID

/mob/living/simple_animal/barkus_apparition/Initialize(mapload)
	. = ..()
	addtimer(CALLBACK(src, PROC_REF(barkus_poof)), 10 SECONDS)

/mob/living/simple_animal/barkus_apparition/proc/barkus_poof()
	if(QDELETED(src))
		return
	playsound(get_turf(src), 'modular_experimental/sounds/spells/mirrorimagepoof.ogg', 70, FALSE)
	visible_message(span_notice("[src] disappears in a puff of magic!"))
	qdel(src)

/mob/living/simple_animal/barkus_apparition/adjustHealth(amount, updating_health = TRUE, forced = FALSE)
	if(amount > 0)
		barkus_poof()
		return amount
	return ..()

/mob/living/simple_animal/barkus_apparition/attacked_by(obj/item/I, mob/living/user)
	barkus_poof()
	return TRUE

/mob/living/simple_animal/barkus_apparition/can_be_pulled(user, grab_state, force)
	return FALSE

/mob/living/simple_animal/barkus_apparition/attack_hand(mob/living/carbon/human/M)
	if(M.used_intent.type == INTENT_HARM && !HAS_TRAIT(M, TRAIT_PACIFISM))
		barkus_poof()
		return TRUE
	if(M.used_intent.type == INTENT_GRAB)
		return FALSE
	return ..()

/mob/living/simple_animal/barkus_apparition/death(gibbed)
	barkus_poof()
	return TRUE

/mob/living/simple_animal/barkus_apparition/handle_automated_movement()
	if(world.time < next_look || !isturf(loc))
		return FALSE
	next_look = world.time + 0.8 SECONDS
	var/list/people = list()
	for(var/mob/living/carbon/human/H in view(6, src))
		people += H
	if(length(people))
		face_atom(pick(people))
	else
		setDir(pick(GLOB.cardinals))
	return TRUE

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_find_external_food(home_id)
	var/obj/item/reagent_containers/food/snacks/closest
	var/nearest = 8
	// Range deliberately includes food through walls, but never inside inventories or across z levels.
	for(var/obj/item/reagent_containers/food/snacks/F in range(7, src))
		if(QDELETED(F) || !isturf(F.loc) || F.z != z || barkus_food_off_limits(get_turf(F)) || SShousing.is_property_turf(home_id, get_turf(F)))
			continue
		var/distance = get_dist(src, F)
		if(distance < nearest)
			closest = F
			nearest = distance
	return closest

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_try_phase_supply(obj/item/I, home_id)
	// Failed ordinary navigation is a reason to cast, not to give up on food.
	// Only phase from a known home turf so we can return safely afterward.
	if(!home_id || !SShousing?.is_property_turf(home_id, get_turf(src)) || !barkus_can_act() || barkus_phasing || (barkus_persistent && (!barkus_adopted || barkus_arrival_pending)))
		return FALSE
	if(QDELETED(I) || !istype(I, /obj/item/reagent_containers/food/snacks) || !isturf(I.loc) || I.z != z || get_dist(src, I) > 7 || barkus_food_off_limits(get_turf(I)))
		return FALSE
	barkus_debug_state = "phasing to inaccessible [I]"
	barkus_begin_phase(I)
	return TRUE

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_begin_phase(obj/item/reagent_containers/food/snacks/F)
	barkus_phase_origin = get_turf(src)
	barkus_phase_food = WEAKREF(F)
	barkus_phase_returning = FALSE
	barkus_phasing = TRUE
	barkus_phase_old_alpha = alpha
	barkus_phase_old_density = density
	barkus_phase_old_incorporeal = incorporeal_move
	incorporeal_move = INCORPOREAL_MOVE_BASIC
	alpha = min(alpha, 140)
	density = FALSE
	barkus_phase_until = world.time + 25 SECONDS
	addtimer(CALLBACK(src, PROC_REF(barkus_phase_timeout), barkus_phase_until), 25 SECONDS)
	barkus_supply = null
	barkus_wander_goal = null
	barkus_clear_path()
	playsound(src, 'modular_experimental/sounds/spells/invis.ogg', 70, FALSE)

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_phase_timeout(expected)
	if(barkus_phasing && barkus_phase_until == expected)
		barkus_end_phase(TRUE)

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_phase_step(turf/T)
	if(!T || T.z != z)
		return FALSE
	if(T == get_turf(src))
		return TRUE
	var/direction = get_dir(src, T)
	var/turf/next = get_step(src, direction)
	if(!next)
		return FALSE
	// The native incorporeal flag is consumed by client movement; NPCs need the equivalent forceMove.
	setDir(direction)
	forceMove(next)
	return get_turf(src) == T

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_phase_tick()
	if(world.time >= barkus_phase_until)
		barkus_end_phase(TRUE)
		return
	if(!barkus_phase_returning)
		var/obj/item/reagent_containers/food/snacks/F = barkus_phase_food?.resolve()
		if(QDELETED(F) || !isturf(F.loc) || F.z != z || barkus_food_off_limits(get_turf(F)) || get_dist(src, F) > 10)
			barkus_phase_returning = TRUE
		else if(barkus_phase_step(get_turf(F)))
			// A regular dog needs five bites; take all five in about a second.
			for(var/i in 1 to 5)
				if(QDELETED(src) || !barkus_phasing || QDELETED(F) || !isturf(F.loc) || get_turf(F) != get_turf(src))
					break
				if(barkus_chew(F))
					barkus_next_meal = world.time + 2 SECONDS
					break
				sleep(0.2 SECONDS)
			barkus_phase_returning = TRUE
		return
	if(barkus_phase_step(barkus_phase_origin))
		barkus_end_phase(FALSE)

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_end_phase(force_return)
	if(!barkus_phasing)
		return
	var/turf/safe_turf = barkus_phase_origin
	if(QDELETED(safe_turf) || safe_turf.density || !safe_turf.can_traverse_safely(src) || !SShousing?.is_property_turf(barkus_home_id, safe_turf) || !barkus_home_turf(safe_turf))
		safe_turf = null
		var/list/home_turfs = SShousing?.get_property_turfs(barkus_home_id)
		for(var/turf/T as anything in home_turfs)
			if(!T.density && T.can_traverse_safely(src) && barkus_home_turf(T))
				safe_turf = T
				break
	if(safe_turf && (force_return || get_turf(src) != safe_turf))
		forceMove(safe_turf)
	incorporeal_move = barkus_phase_old_incorporeal
	alpha = barkus_phase_old_alpha
	density = barkus_phase_old_density
	barkus_phasing = FALSE
	barkus_phase_returning = FALSE
	barkus_phase_food = null
	barkus_phase_origin = null
	barkus_phase_until = 0
	barkus_next_phase_scan = world.time + 0.5 SECONDS
	barkus_next_scan = world.time
	barkus_clear_path()
	playsound(src, 'modular_experimental/sounds/spells/invis.ogg', 70, FALSE)

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_in_danger()
	if(world.time < barkus_danger_until || on_fire || barkus_phasing || barkus_fleeing?.resolve())
		return TRUE
	var/home_id = SShousing?.get_property_id_at_turf(get_turf(src))
	if(home_id == barkus_home_id && home_id && barkus_find_intruder(home_id))
		return TRUE
	for(var/mob/living/simple_animal/hostile/H in view(5, src))
		if(H.stat == CONSCIOUS && H.target)
			return TRUE
	return FALSE

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_dance()
	var/old_dir = dir
	emote("me", 1, "dances!")
	for(var/i in 1 to 10)
		if(!barkus_can_act() || barkus_following || barkus_in_danger())
			break
		setDir(pick(GLOB.cardinals - dir))
		sleep(0.1 SECONDS)
	if(!QDELETED(src))
		setDir(old_dir)

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_food_message(message)
	var/turf/T = get_turf(src)
	if(!T)
		return
	var/msg = span_notice(message)
	T.audible_message(msg, msg, hearing_distance = 7)
	// Food raids can happen on the far side of the estate wall. Let people
	// back at the departure tile hear the antics too, without duplicate lines.
	if(barkus_phasing && barkus_phase_origin && barkus_phase_origin != T)
		barkus_phase_origin.audible_message(msg, msg, hearing_distance = 7, ignored_mobs = hearers(7, T))

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_chew(obj/item/reagent_containers/food/snacks/F)
	if(QDELETED(F) || !isturf(F.loc) || barkus_food_off_limits(get_turf(F)) || !barkus_reached(F, 1))
		return FALSE
	if(barkus_chewing_food?.resolve() != F)
		barkus_chewing_food = WEAKREF(F)
		barkus_food_message("[src] starts munching on [F]!")
	F.bitecount++
	playsound(get_turf(src), 'sound/misc/eat.ogg', 65, TRUE, ignore_walls = barkus_phasing)
	if(F.bitecount >= 5)
		barkus_food_message("[src] gobbles up the last of [F]!")
		barkus_chewing_food = null
		qdel(F)
		return TRUE
	return FALSE


// Barkus is a unique, map-scoped basement discovery, not a saved mob or a
// retainer contract. Use monotonic markers so a change of tenure or a housing
// snapshot rollback cannot create another pet. A dead marker takes precedence.
/proc/experimental_barkus_marker(property_id, state)
	return experimental_housing_scoped_path("modular_experimental/data/housing/documents", "barkus-[state]-[md5(property_id)].json")

/datum/controller/subsystem/housing/proc/load_estate_barkuses()
	barkus_registry_ready = TRUE
	for(var/mob/living/simple_animal/pet/dog/corgi/estate_barkus/B as anything in barkus_pending_init.Copy())
		if(!QDELETED(B))
			B.barkus_initialize_estate()
	barkus_pending_init.Cut()

/datum/controller/subsystem/housing/proc/barkus_record_death(property_id)
	if(!property_id)
		return FALSE
	var/path = experimental_barkus_marker(property_id, "dead")
	if(fexists(path) || write_construction_marker(path, list("property_id" = property_id, "dead" = TRUE)))
		barkus_pending_deaths -= property_id
		return TRUE
	if(!barkus_pending_deaths[property_id])
		barkus_pending_deaths[property_id] = TRUE
		log_world("EXPERIMENTAL HOUSING: Could not persist Barkus death for '[property_id]'; retrying.")
		addtimer(CALLBACK(src, PROC_REF(barkus_retry_death), property_id), 30 SECONDS)
	return FALSE

/datum/controller/subsystem/housing/proc/barkus_retry_death(property_id)
	if(!barkus_pending_deaths[property_id])
		return
	if(!barkus_record_death(property_id))
		addtimer(CALLBACK(src, PROC_REF(barkus_retry_death), property_id), 30 SECONDS)

/datum/controller/subsystem/housing/proc/save_estate_barkus_deaths()
	for(var/property_id in barkus_pending_deaths.Copy())
		if(!barkus_record_death(property_id))
			log_world("EXPERIMENTAL HOUSING: Barkus death for '[property_id]' could not be saved at shutdown.")

// The original mob is mapped in a basement. An admin-spawned test dog
// outside a cellar keeps its ordinary AI without consuming a unique discovery.
/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_initialize_estate()
	if(barkus_lifecycle_ready)
		return TRUE
	if(!SShousing?.barkus_registry_ready)
		return FALSE
	var/turf/T = get_turf(src)
	barkus_home_id = SShousing.get_property_id_at_turf(T)
	if(barkus_home_id && barkus_in_cellar(T))
		barkus_persistent = TRUE
		if(SShousing.barkus_pending_deaths[barkus_home_id] || fexists(experimental_barkus_marker(barkus_home_id, "dead")))
			qdel(src)
			return FALSE
		var/mob/living/simple_animal/pet/dog/corgi/estate_barkus/other = SShousing.barkus_live_estates[barkus_home_id]
		if(other && other != src && !QDELETED(other))
			log_mapping("Duplicate Barkus for estate '[barkus_home_id]' at [AREACOORD(src)].")
			qdel(src)
			return FALSE
		SShousing.barkus_live_estates[barkus_home_id] = src
		barkus_adopted = fexists(experimental_barkus_marker(barkus_home_id, "adopted"))
		barkus_arrival_pending = barkus_adopted
	barkus_lifecycle_ready = TRUE
	if(barkus_persistent && stat == DEAD)
		SShousing.barkus_record_death(barkus_home_id)
		return TRUE
	if(barkus_arrival_pending)
		barkus_move_upstairs()
	return !QDELETED(src)

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_in_cellar(turf/T)
	return T && barkus_home_id && SShousing?.is_property_turf(barkus_home_id, T) && SShousing.property_regions["[T.x],[T.y],[T.z]"] == "basement"

// Ordinary errands never cross a region boundary. A discovered pet can
// stay with the discovering household downstairs until they return upstairs.
/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_home_turf(turf/T)
	if(!barkus_persistent)
		return TRUE
	if(!T || !SShousing?.is_property_turf(barkus_home_id, T))
		return FALSE
	if(!barkus_adopted)
		return barkus_in_cellar(T)
	if(barkus_arrival_pending && barkus_in_cellar(T))
		return TRUE
	return SShousing.is_retainer_turf(barkus_home_id, T)

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/Move(NewLoc, direct, glide_size_override)
	if(barkus_persistent && !barkus_adopted && !barkus_in_cellar(get_turf(NewLoc)))
		return FALSE
	return ..()

// Use the authoritative household and per-retainer guest records rather
// than the current holder alone, including during walks away from the estate.
/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_authorized(mob/living/carbon/human/H)
	if(!istype(H) || !H.client?.ckey)
		return FALSE
	var/datum/experimental_property_record/record = SShousing?.get_property_record(barkus_home_id)
	if(!record?.holder_id)
		return !barkus_persistent // unbound admin/test dogs retain their old controls
	if(record.tenure_type == EXP_PROPERTY_TENURE_VACANT || !SShousing.property_entry_paid(record))
		return FALSE
	if(SShousing.is_household_member(barkus_home_id, H.client.ckey))
		return TRUE
	for(var/contract_id in record.retainer_contracts)
		var/list/contract = record.retainer_contracts[contract_id]
		var/list/guests = contract["guests"]
		if(islist(guests) && guests[H.client.ckey] && cmptext(guests[H.client.ckey], H.real_name))
			return TRUE
	return FALSE

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_try_adoption(mob/living/carbon/human/H)
	if(!barkus_lifecycle_ready || !barkus_persistent || barkus_adopted || !istype(H) || !H.client?.ckey || H.stat != CONSCIOUS || stat != CONSCIOUS || !isturf(loc) || !H.alpha || H.z != z || !(H in view(4, src)) || !barkus_in_cellar(get_turf(H)) || !barkus_in_cellar(get_turf(src)))
		return FALSE
	var/datum/experimental_property_record/record = SShousing.get_property_record(barkus_home_id)
	if(!record?.holder_id || SShousing.blocked_property_saves[barkus_home_id] || !SShousing.is_household_member(barkus_home_id, H.client.ckey) || !SShousing.property_entry_paid(record) || SSticker.current_state != GAME_STATE_PLAYING)
		return FALSE
	var/path = experimental_barkus_marker(barkus_home_id, "adopted")
	if(!fexists(path) && !SShousing.write_construction_marker(path, list("property_id" = barkus_home_id, "adopted" = TRUE)))
		return FALSE
	barkus_adopted = TRUE
	barkus_arrival_pending = TRUE
	barkus_next_return = 0
	barkus_clear_path()
	barkus_supply = null
	barkus_wander_goal = null
	visible_message(span_notice("[src] waddles over excitedly. He seems to have found his new family!"))
	log_game("EXPERIMENTAL HOUSING: Barkus adopted by [key_name(H)] at estate '[barkus_home_id]'.")
	return TRUE

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_household_in_cellar()
	for(var/mob/living/carbon/human/H in GLOB.player_list)
		if(H.client?.ckey && H.stat == CONSCIOUS && barkus_in_cellar(get_turf(H)) && SShousing.is_household_member(barkus_home_id, H.client.ckey))
			return TRUE
	return FALSE

// Prefer free floor near the surface ladder, never spawn inside dense
// fixtures or on someone else's plot. Avoid provisions and travel tiles.
/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_find_main_turf(near_ladder = FALSE)
	var/turf/anchor = get_turf(src)
	if(near_ladder)
		for(var/obj/structure/fluff/traveltile/estate_basement/L as anything in GLOB.traveltiles)
			if(!istype(L) || QDELETED(L))
				continue
			var/turf/ladder = get_turf(L)
			if(SShousing.is_retainer_turf(barkus_home_id, ladder))
				anchor = ladder
				break
	var/turf/best
	var/best_score = INFINITY
	for(var/turf/T as anything in SShousing.get_property_turfs(barkus_home_id))
		if(!SShousing.retainer_spawnable(T, barkus_home_id) || !T.can_traverse_safely(src) || barkus_is_provision(T) || (locate(/obj/structure/fluff/traveltile) in T))
			continue
		var/score = get_dist(anchor, T) + (T.z != anchor.z ? 1000 : 0)
		if(score < best_score)
			best = T
			best_score = score
	return best

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_move_upstairs()
	if(!barkus_persistent || !barkus_adopted || !isturf(loc) || stat != CONSCIOUS || pulledby || buckled || SShousing.blocked_property_saves[barkus_home_id] || world.time < barkus_next_return)
		return FALSE
	barkus_next_return = world.time + 5 SECONDS
	var/turf/destination = barkus_find_main_turf(TRUE)
	if(!destination)
		return FALSE
	// Physical ladder links require a player's interaction. Use the same
	// relocation on restore and when the discovering family leaves the cellar.
	forceMove(destination)
	barkus_arrival_pending = FALSE
	barkus_return_goal = null
	barkus_return_failures = 0
	barkus_following = null
	barkus_supply = null
	barkus_wander_goal = null
	barkus_clear_path()
	return TRUE

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_return_home()
	if(world.time < barkus_next_return && !barkus_return_goal)
		return FALSE
	if(!barkus_return_goal)
		barkus_return_goal = barkus_find_main_turf()
		if(!barkus_return_goal)
			barkus_next_return = world.time + 10 SECONDS
			return FALSE
	// A long walk (or another Z-level) is unnecessary for a magical dog.
	// Three failed nearby routes also cover locked gates and inaccessible plots.
	if(barkus_return_goal.z != z || get_dist(src, barkus_return_goal) >= 25 || barkus_return_failures >= 3)
		if(barkus_teleport_home())
			return TRUE
		barkus_return_goal = null
		barkus_next_return = world.time + 10 SECONDS
		barkus_clear_path()
		return FALSE
	barkus_debug_state = "returning home"
	if(barkus_travel(barkus_return_goal, 0, null))
		if(barkus_home_turf(get_turf(src)))
			barkus_return_goal = null
			barkus_return_failures = 0
			barkus_clear_path()
		return TRUE
	barkus_return_failures++
	barkus_return_goal = null
	barkus_next_return = world.time + 10 SECONDS
	barkus_clear_path()
	return FALSE

// This is an autonomous return spell, never a passenger teleport or an
// interruption of walkies. Resolve a fresh, safe home landing before casting.
/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_teleport_home()
	if(!barkus_persistent || !barkus_adopted || barkus_arrival_pending || barkus_following || barkus_phasing || !barkus_can_act() || pulling || !SShousing || SShousing.blocked_property_saves[barkus_home_id] || barkus_home_turf(get_turf(src)))
		return FALSE
	var/turf/destination = barkus_find_main_turf()
	if(!destination)
		return FALSE
	var/turf/origin = get_turf(src)
	barkus_debug_state = "teleporting home"
	playsound(origin, 'modular_experimental/sounds/spells/teleport.ogg', 75, FALSE)
	forceMove(destination)
	if(get_turf(src) != destination)
		return FALSE
	playsound(destination, 'modular_experimental/sounds/spells/teleport.ogg', 65, FALSE)
	barkus_return_goal = null
	barkus_return_failures = 0
	barkus_next_return = 0
	barkus_supply = null
	barkus_wander_goal = null
	barkus_fleeing = null
	barkus_clear_path()
	return TRUE

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_food_off_limits(turf/T)
	if(!T || barkus_is_provision(T))
		return TRUE
	var/property_id = SShousing?.get_property_id_at_turf(T)
	return property_id && property_id != barkus_home_id
