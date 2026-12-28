// Basement fixtures are mapped, not serialized with the player's buildings.
// All consumable benefits belong to the holding, never to the fixture or owner.

/datum/controller/subsystem/housing
	var/list/basement_states = list()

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
	var/quirk_id = "normal"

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

/obj/structure/hotspring/estate_basement
	name = "healing hot spring"
	desc = "The warm water eases aches and closes minor injuries."
	nomouseover = FALSE

/obj/structure/hotspring/estate_basement/attack_right(mob/user)
	var/mob/living/carbon/human/H = user
	if(!ishuman(H) || !estate_basement_property(H) || get_turf(H) != get_turf(src) || H.get_active_held_item())
		return ..()
	to_chat(H, span_notice("I settle into the soothing water."))
	if(!do_after(H, 5 SECONDS, target = src) || !estate_basement_property(H) || get_turf(H) != get_turf(src))
		return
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
	if(prob(I.experimental_chaos_exceptional_chance))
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
	for(var/i in 1 to 10)
		var/ore_type = pickweight(ores)
		var/obj/item/reward = new ore_type(get_turf(src))
		reward.experimental_property_persistence_override = FALSE
	to_chat(user, span_notice("Ten pieces of ore and stone tumble from the vein."))

/obj/structure/estate_basement/archives
	name = "Forgotten Archives"
	desc = "Ancient scripts crawl across the stone. Once a week, a scroll takes form."
	icon = 'icons/roguetown/misc/bookshelf.dmi'
	icon_state = "bookcase"

/obj/structure/estate_basement/archives/attack_hand(mob/living/user)
	var/datum/estate_basement_state/state = holding_state(user)
	if(!state)
		return
	if(state.archives_used)
		to_chat(user, span_warning("The archives have yielded their secrets this week."))
		return
	var/static/list/scrolls = list(
		/obj/item/enchantmentscroll/basic/woodcut, /obj/item/enchantmentscroll/basic/mining,
		/obj/item/enchantmentscroll/basic/xylix, /obj/item/enchantmentscroll/basic/light,
		/obj/item/enchantmentscroll/basic/holding, /obj/item/enchantmentscroll/basic/revealing,
		/obj/item/enchantmentscroll/superior/nightvision, /obj/item/enchantmentscroll/superior/unbreaking,
		/obj/item/enchantmentscroll/superior/featherstep, /obj/item/enchantmentscroll/superior/fireresist,
		/obj/item/enchantmentscroll/superior/climbing, /obj/item/enchantmentscroll/superior/thievery,
		/obj/item/enchantmentscroll/superior/trekk, /obj/item/enchantmentscroll/superior/smithing,
		/obj/item/enchantmentscroll/greater/lifesteal, /obj/item/enchantmentscroll/greater/lightning,
		/obj/item/enchantmentscroll/greater/voidtouched, /obj/item/enchantmentscroll/greater/frostveil,
		/obj/item/enchantmentscroll/greater/phoenixguard, /obj/item/enchantmentscroll/greater/woundclosing,
		/obj/item/enchantmentscroll/greater/returningweapon, /obj/item/enchantmentscroll/greater/sharpshooter,
		/obj/item/enchantmentscroll/mythic/infernalflame, /obj/item/enchantmentscroll/mythic/freeze,
		/obj/item/enchantmentscroll/mythic/rewind, /obj/item/enchantmentscroll/mythic/briars,
		/obj/item/enchantmentscroll/mythic/chaos_storm)
	state.archives_used = TRUE
	var/scroll_type = pick(scrolls)
	var/obj/item/reward = new scroll_type(get_turf(src))
	reward.experimental_property_persistence_override = FALSE
	to_chat(user, span_notice("A scroll emerges from between the ancient pages."))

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
	var/mob/living/carbon/human/user = over
	if(QDELETED(src) || !isturf(loc) || buckled || user.incapacitated() || !user.Adjacent(src))
		return
	if(user.get_active_held_item())
		to_chat(user, span_warning("My hands are full!"))
		return
	var/obj/item/clothing/head/mob_holder/holder = new(get_turf(src), src, null, null, null, null, FALSE)
	if(!user.put_in_active_hand(holder))
		qdel(holder)
		return
	user.visible_message(span_notice("[user] scoops up [src]."), span_notice("I scoop up [src]."))

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/attackby(obj/item/O, mob/user, params)
	. = ..()
	if(!QDELETED(src) && stat == CONSCIOUS && user && isturf(loc) && !istype(O, /obj/item/clothing/neck/petcollar))
		step_away(src, user)

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/attack_hand(mob/living/carbon/human/M)
	. = ..()
	if(QDELETED(src) || stat != CONSCIOUS || !M || !isturf(loc))
		return
	if(M.used_intent.type == INTENT_HARM)
		step_away(src, M)
	else if(M.used_intent.type == INTENT_HELP && prob(25))
		emote("me", 1, "paws uselessly at [M].")

/mob/living/simple_animal/pet/dog/corgi/estate_barkus
	var/barkus_home_id
	var/barkus_next_move = 0
	var/barkus_next_scan = 0
	var/barkus_next_bite = 0
	var/barkus_next_meal = 0
	var/barkus_next_drink = 0
	var/barkus_next_banter = 0
	var/barkus_next_provision_visit = 0
	var/barkus_next_wander = 0
	var/barkus_busy = FALSE
	var/datum/weakref/barkus_following
	var/barkus_follow_until = 0
	var/datum/weakref/barkus_fleeing
	var/obj/item/barkus_supply
	var/datum/weakref/barkus_avoid
	var/barkus_avoid_until = 0
	var/turf/barkus_wander_goal
	var/atom/barkus_path_target
	var/turf/barkus_path_goal
	var/barkus_path_home
	var/list/barkus_path
	var/barkus_next_path = 0
	var/barkus_path_failures = 0

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/uses_native_food_seeking()
	return FALSE

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_can_act()
	return !QDELETED(src) && stat == CONSCIOUS && !resting && !buckled && !client && !pulledby && !binded && !doing && isturf(loc) && (mobility_flags & MOBILITY_MOVE)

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
	if(experimental_retainer_normalize(raw_message) != "barkus walkies")
		return
	barkus_following = WEAKREF(H)
	barkus_follow_until = world.time + rand(25 SECONDS, 90 SECONDS)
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
	if(!length(barkus_path))
		if(world.time < barkus_next_path)
			return TRUE
		barkus_next_path = world.time + 2 SECONDS
		barkus_path_goal = goal
		var/list/new_path = get_path_to(src, goal, TYPE_PROC_REF(/turf, Heuristic_cardinal_3d), 65, 65, distance, adjacent = TYPE_PROC_REF(/turf, barkus_reachable), id = home_id)
		// If the closest tile is separated by a window, try reaching the actual item tile.
		if(distance && length(new_path) <= 1 && barkus_can_act() && barkus_path_target == destination && !barkus_reached(destination, distance))
			new_path = get_path_to(src, goal, TYPE_PROC_REF(/turf, Heuristic_cardinal_3d), 65, 65, 0, adjacent = TYPE_PROC_REF(/turf, barkus_reachable), id = home_id)
		// Pathfinding can yield; a new walkies order or pickup may have interrupted it.
		if(!barkus_can_act() || barkus_path_target != destination || barkus_path_home != home_id)
			return FALSE
		barkus_path = new_path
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
	if(QDELETED(I) || !isturf(I.loc) || (home_id && !SShousing?.is_property_turf(home_id, get_turf(I))))
		return FALSE
	if(I == barkus_avoid?.resolve() && world.time < barkus_avoid_until)
		return FALSE
	if(istype(I, /obj/item/reagent_containers/food/snacks))
		return world.time >= barkus_next_meal && I.reagents?.total_volume
	if(istype(I, /obj/item/reagent_containers/glass))
		var/obj/item/reagent_containers/glass/G = I
		return world.time >= barkus_next_drink && G.reagents?.total_volume && G.is_drainable() && G.reagents.get_reagent_amount(/datum/reagent/water) == G.reagents.total_volume
	return FALSE

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_find_supply(home_id)
	var/obj/item/closest
	var/nearest = 66
	for(var/obj/item/I in view(7, src))
		if(barkus_supply_valid(I, home_id) && get_dist(src, I) < nearest)
			closest = I
			nearest = get_dist(src, I)
	// The provision landmarks are registered on the housing subsystem, not visible objects.
	if(home_id && SShousing)
		for(var/turf/P as anything in SShousing.retainer_provisions)
			if(!SShousing.is_property_turf(home_id, P))
				continue
			var/distance = get_dist_3d(src, P)
			if(distance >= nearest)
				continue
			for(var/obj/item/I in P)
				if(barkus_supply_valid(I, home_id))
					closest = I
					nearest = distance
					break
	return closest

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_eat_or_drink()
	var/obj/item/I = barkus_supply
	if(world.time < barkus_next_bite)
		return
	barkus_next_bite = world.time + 0.8 SECONDS
	face_atom(I)
	if(istype(I, /obj/item/reagent_containers/food/snacks))
		// The native dog feeding proc consumes a snack on its fifth bite.
		// Do not start the meal cooldown until that entire snack is gone.
		I.attack_animal(src)
		if(QDELETED(I))
			barkus_next_meal = world.time + 30 SECONDS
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
		if(!H.client?.ckey || H.stat != CONSCIOUS || !H.alpha || H.client.ckey == record.holder_id || SShousing.get_property_id_at_turf(get_turf(H)) != home_id)
			continue
		var/guest = FALSE
		for(var/mob/living/carbon/human/species/human/northern/household_guard/G in view(7, src))
			if(G.retainer_property_id == home_id && G.retainer_guest_allowed(H))
				guest = TRUE
				break
		if(!guest)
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
		step(src, get_dir(src, best))

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_choose_wander(home_id)
	if(home_id && SShousing && world.time >= barkus_next_provision_visit && (world.time >= barkus_next_meal || world.time >= barkus_next_drink))
		barkus_next_provision_visit = world.time + 45 SECONDS
		var/list/spots = list()
		for(var/turf/P as anything in SShousing.retainer_provisions)
			if(SShousing.is_property_turf(home_id, P) && P != get_turf(src) && get_dist_3d(src, P) <= 65)
				spots += P
		if(length(spots))
			return pick(spots)
	var/list/choices = list()
	for(var/turf/T in range(7, src))
		if(T == get_turf(src) || T.z != z || T.density || !T.can_traverse_safely(src))
			continue
		if(home_id && !SShousing.is_property_turf(home_id, T))
			continue
		choices += T
	if(length(choices))
		return pick(choices)
	return null

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/handle_automated_movement()
	set waitfor = FALSE
	if(barkus_busy || !barkus_can_act() || world.time < barkus_next_move)
		return FALSE
	barkus_next_move = world.time + 0.5 SECONDS
	barkus_busy = TRUE
	barkus_tick()
	barkus_busy = FALSE
	return TRUE

/mob/living/simple_animal/pet/dog/corgi/estate_barkus/proc/barkus_tick()
	var/property_here = SShousing?.get_property_id_at_turf(get_turf(src))
	if(!barkus_home_id && property_here)
		barkus_home_id = property_here
	var/home_id = property_here == barkus_home_id ? barkus_home_id : null
	var/mob/living/carbon/human/leader = barkus_following?.resolve()
	if(leader && world.time < barkus_follow_until && leader.stat == CONSCIOUS && get_turf(leader))
		// No estate check: Barkus may accompany a player into the town or outdoors.
		barkus_travel(leader, 1, null)
		return
	if(barkus_following)
		barkus_following = null
		barkus_clear_path()
		barkus_next_wander = world.time
		barkus_next_scan = world.time
	if(world.time >= barkus_next_scan)
		barkus_next_scan = world.time + 2 SECONDS
		var/mob/living/intruder = home_id ? barkus_find_intruder(home_id) : null
		barkus_fleeing = intruder ? WEAKREF(intruder) : null
		if(!barkus_fleeing && !barkus_supply_valid(barkus_supply, home_id))
			barkus_supply = barkus_find_supply(home_id)
	var/mob/living/threat = barkus_fleeing?.resolve()
	if(threat && home_id && threat.z == z && get_dist(src, threat) <= 5)
		barkus_clear_path()
		barkus_flee(threat, home_id)
		return
	if(barkus_supply_valid(barkus_supply, home_id))
		barkus_wander_goal = null
		if(barkus_reached(barkus_supply, 1))
			barkus_clear_path()
			barkus_eat_or_drink()
		else
			var/obj/item/supply = barkus_supply
			if(!barkus_travel(supply, 1, home_id) && barkus_supply == supply)
				// Don't get stuck on an inaccessible snack or closed door forever.
				barkus_avoid = WEAKREF(supply)
				barkus_avoid_until = world.time + 20 SECONDS
				barkus_supply = null
				barkus_clear_path()
		return
	barkus_supply = null
	if(!barkus_wander_goal && world.time >= barkus_next_wander)
		barkus_wander_goal = barkus_choose_wander(home_id)
		barkus_next_wander = world.time + rand(1 SECONDS, 4 SECONDS)
	if(barkus_wander_goal)
		var/distance = (SShousing && (barkus_wander_goal in SShousing.retainer_provisions)) ? 1 : 0
		if(barkus_reached(barkus_wander_goal, distance) || !barkus_travel(barkus_wander_goal, distance, home_id))
			barkus_wander_goal = null
			barkus_next_wander = world.time + rand(1 SECONDS, 4 SECONDS)
			barkus_clear_path()
