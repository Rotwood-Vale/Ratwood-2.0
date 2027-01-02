/obj/effect/proc_holder/spell/invoked/vigorousexchange
	name = "Vigorous Exchange"
	desc = "Restores the targets Energy, Twice as effective on someone else."
	overlay_icon = 'icons/mob/actions/malummiracles.dmi'
	action_icon = 'icons/mob/actions/malummiracles.dmi'
	overlay_state = "vigorous_exchange"
	releasedrain = 0
	chargedrain = 0
	chargetime = 0
	warnie = "sydwarning"
	movement_interrupt = FALSE
	no_early_release = TRUE
	req_items = list(/obj/item/clothing/neck/roguetown/psicross)
	sound = 'sound/items/bsmithfail.ogg'
	invocations = list("Through flame and ash, let vigor rise, by Malum's hand, let strength reprise!")
	invocations = list("Through flame and ash, let vigor rise, by Malum's hand, let strength reprise!")
	invocation_type = "shout"
	associated_skill = /datum/skill/magic/holy
	antimagic_allowed = FALSE
	recharge_time = 3 MINUTES
	chargetime = 2 SECONDS
	miracle = TRUE
	charging_slowdown = 3
	chargedloop = /datum/looping_sound/invokegen
	devotion_cost = 30
	
/obj/effect/proc_holder/spell/invoked/heatmetal
	name = "Heat Metal"
	desc= "Damages Armor, Forces target to drop a metallic weapon, heats up an ingot in tongs or smelts a single item."
	overlay_icon = 'icons/mob/actions/malummiracles.dmi'
	action_icon = 'icons/mob/actions/malummiracles.dmi'
	overlay_state = "heat_metal"
	releasedrain = 30
	chargedrain = 0
	chargetime = 0
	range = 15
	warnie = "sydwarning"
	movement_interrupt = FALSE
	no_early_release = TRUE
	req_items = list(/obj/item/clothing/neck/roguetown/psicross)
	sound = 'sound/items/bsmithfail.ogg'
	invocations = list("With heat I wield, with flame I claim, Let metal serve in Malum's name!")
	invocation_type = "shout"
	associated_skill = /datum/skill/magic/holy
	antimagic_allowed = FALSE
	recharge_time = 2 MINUTES
	chargetime = 2 SECONDS
	miracle = TRUE
	charging_slowdown = 3
	chargedloop = /datum/looping_sound/invokegen
	devotion_cost = 40

/obj/effect/proc_holder/spell/invoked/hammerfall
	name = "Hammerfall"
	desc = "Damages structures in an area while possibly knocking down mobs in the area."
	overlay_icon = 'icons/mob/actions/malummiracles.dmi'
	action_icon = 'icons/mob/actions/malummiracles.dmi'
	overlay_state = "hammerfall"
	releasedrain = 30
	chargedrain = 0
	chargetime = 0
	range = 15
	warnie = "sydwarning"
	movement_interrupt = FALSE
	no_early_release = TRUE
	req_items = list(/obj/item/clothing/neck/roguetown/psicross)
	sound = 'sound/items/bsmithfail.ogg'
	invocations = list("By molten might and hammer's weight, in Malum's flame, the earth shall quake!")
	invocations = list("By molten might and hammer's weight, in Malum's flame, the earth shall quake!")
	invocation_type = "shout"
	associated_skill = /datum/skill/magic/holy
	antimagic_allowed = TRUE
	recharge_time = 5 MINUTES
	chargetime = 2 SECONDS
	miracle = TRUE
	charging_slowdown = 3
	chargedloop = /datum/looping_sound/invokegen
	devotion_cost = 80
	/// Structural damage the spell does
	var/const/structure_damage = 1000
	/// Radius of the spell
	var/const/radius = 1
	/// Radius of the quake
	var/const/shakeradius = 7
	/// Delay between the ground marking appearing and the effect playing
	var/const/delay = 2 SECONDS

/obj/effect/proc_holder/spell/invoked/hammerfall/cast(list/targets, mob/user = usr)
	var/turf/fallzone = null
	fallzone = get_turf(targets[1])
	if(!fallzone)
		return
	show_visible_message(usr, "[usr] raises their arm, conjuring a hammer wreathed in molten fire. As they hurl it toward the ground, the earth trembles under its impact, shaking its very foundations!", "You raise your arm, conjuring a hammer wreathed in molten fire. As you hurl it toward the ground, the earth trembles under its impact, shaking its very foundations!")
	for(var/turf/open/visual in view(radius, fallzone))
		var/obj/effect/temp_visual/lavastaff/Lava = new /obj/effect/temp_visual/lavastaff(visual)
		animate(Lava, alpha = 255, time = 5)
	sleep(delay)
	for(var/mob/living/carbon/screenshaken in view(shakeradius, fallzone))
		shake_camera(screenshaken, 5, 5)
	for(var/mob/living/carbon/shaken in view(radius, fallzone))
		shaken.apply_effect(1 SECONDS, EFFECT_KNOCKDOWN, 0)
		show_visible_message(shaken, null, "The ground quakes, making me fall over.")
	for(var/obj/structure/damaged in view(radius, fallzone))
		if(istype(damaged, /obj/structure/flora/newbranch))
			continue
		damaged.take_damage_from(user, structure_damage, BRUTE, "blunt", 1, cause = "with [name]")
	for(var/turf/closed/wall/damagedwalls in view(radius, fallzone))
		damagedwalls.take_damage(structure_damage, BRUTE,"blunt",1)
	for(var/turf/closed/mineral/aoemining in view(radius, fallzone))
		aoemining.lastminer = WEAKREF(usr)
		aoemining.take_damage(structure_damage, BRUTE,"blunt",1)

/obj/effect/proc_holder/spell/invoked/heatmetal/cast(list/targets, mob/user = usr)
	. = ..()
	var/list/nosmeltore = list(/obj/item/rogueore/coal)
	var/datum/effect_system/spark_spread/sparks = new()
	var/target
	for(var/i in targets)
		target = i
	if(!target)
		return
	if(target in nosmeltore)
		return
	if(istype(target, /obj/item))
		handle_item_smelting(target, user, sparks, nosmeltore)
	else if(iscarbon(target))
		handle_living_entity(target, user, nosmeltore)

/proc/show_visible_message(mob/user, text, selftext)
	var/text_to_send = addtext("<font color='yellow'>", text, "</font>")
	var/selftext_to_send = addtext("<font color='yellow'>", selftext, "</font>")
	user.visible_message(text_to_send, selftext_to_send)

/proc/handle_item_smelting(obj/item/target, mob/user, datum/effect_system/spark_spread/sparks, list/nosmeltore)
	if(!target.smeltresult) return
	var/obj/item/itemtospawn = target.smeltresult
	show_visible_message(user, "After [user]'s incantation, [target] glows brightly and melts into an ingot.", null)
	new itemtospawn(target.loc)
	sparks.set_up(1, 1, target.loc)
	sparks.start()
	qdel(target)

/proc/handle_living_entity(mob/target, mob/user, list/nosmeltore)
	var/obj/item/targeteditem = get_targeted_item(user, target)
	if(!targeteditem || targeteditem.smeltresult == /obj/item/ash || target.anti_magic_check(TRUE,TRUE)) 
		show_visible_message(user, "After their incantation, [user] points at [target] but it seems to have no effect.", "After your incantation, you point at [target] but it seems to have no effect.")
		return
	if(istype(targeteditem, /obj/item/rogueweapon/tongs))
		handle_tongs(targeteditem, user)
	else if(should_heat_in_hand(user, target, targeteditem, nosmeltore))
		handle_heating_in_hand(target, targeteditem, user)
	else
		handle_heating_equipped(target, targeteditem, user)

/proc/get_targeted_item(mob/user, mob/target)
	var/target_item
	switch(user.zone_selected)
		if(BODY_ZONE_PRECISE_R_HAND)
			target_item = target.held_items[2]
		if(BODY_ZONE_PRECISE_L_HAND)
			target_item = target.held_items[1]
		if(BODY_ZONE_HEAD)
			target_item = target.get_item_by_slot(SLOT_HEAD)
		if(BODY_ZONE_PRECISE_EARS)
			target_item = target.get_item_by_slot(SLOT_HEAD)
		if(BODY_ZONE_CHEST)
			if(target.get_item_by_slot(SLOT_ARMOR))
				target_item = target.get_item_by_slot(SLOT_ARMOR)
			else if(target.get_item_by_slot(SLOT_SHIRT))
				target_item = target.get_item_by_slot(SLOT_SHIRT)    
		if(BODY_ZONE_PRECISE_NECK)
			target_item = target.get_item_by_slot(SLOT_NECK)
		if(BODY_ZONE_PRECISE_R_EYE)
			target_item = target.get_item_by_slot(ITEM_SLOT_MASK)
		if( BODY_ZONE_PRECISE_L_EYE)
			target_item = target.get_item_by_slot(ITEM_SLOT_MASK)
		if(BODY_ZONE_PRECISE_NOSE)
			target_item = target.get_item_by_slot(ITEM_SLOT_MASK)
		if(BODY_ZONE_PRECISE_MOUTH)
			target_item = target.get_item_by_slot(ITEM_SLOT_MOUTH)
		if(BODY_ZONE_L_ARM)
			target_item = target.get_item_by_slot(ITEM_SLOT_WRISTS)
		if(BODY_ZONE_R_ARM)
			target_item = target.get_item_by_slot(ITEM_SLOT_WRISTS)
		if(BODY_ZONE_L_LEG)
			target_item = target.get_item_by_slot(ITEM_SLOT_PANTS)
		if(BODY_ZONE_R_LEG)
			target_item = target.get_item_by_slot(ITEM_SLOT_PANTS)
		if(BODY_ZONE_PRECISE_GROIN)
			target_item = target.get_item_by_slot(ITEM_SLOT_PANTS)
		if(BODY_ZONE_PRECISE_R_FOOT)
			target_item = target.get_item_by_slot(ITEM_SLOT_SHOES)
		if(BODY_ZONE_PRECISE_L_FOOT)
			target_item = target.get_item_by_slot(ITEM_SLOT_SHOES)
	return target_item

/proc/handle_tongs(obj/item/rogueweapon/tongs/T, mob/user) //Stole the code from smithing.
	if(!T.hingot) return
	var/tyme = world.time
	T.hott = tyme
	addtimer(CALLBACK(T, TYPE_PROC_REF(/obj/item/rogueweapon/tongs, make_unhot), tyme), 100)
	T.update_icon()
	show_visible_message(user, "After [user]'s incantation, the ingot inside [T] starts glowing.", "After your incantation, the ingot inside [T] starts glowing.")

/proc/handle_heating_in_hand(mob/living/carbon/target, obj/item/targeteditem, mob/user)
	var/datum/effect_system/spark_spread/sparks = new()
	apply_damage_to_hands(target, user)
	target.dropItemToGround(targeteditem)
	show_visible_message(target, "[target]'s [targeteditem.name] glows brightly, searing their flesh.", "Your [targeteditem.name] glows brightly, It burns!")
	target.emote("painscream")
	playsound(get_turf(target), 'sound/misc/frying.ogg', 100, FALSE, -1)
	sparks.set_up(1, 1, get_turf(target))
	sparks.start()

/proc/should_heat_in_hand(mob/user, mob/target, obj/item/targeteditem, list/nosmeltore)
	for(var/item_type in nosmeltore)
		if(istype(targeteditem, item_type))
			return FALSE
	return ((user.zone_selected == BODY_ZONE_PRECISE_L_HAND && target.held_items[1]) || (user.zone_selected == BODY_ZONE_PRECISE_R_HAND && target.held_items[2])) && targeteditem.smeltresult

/proc/apply_damage_to_hands(mob/living/carbon/target, mob/user)
	var/obj/item/bodypart/affecting
	var/const/adth_damage_to_apply = 10 //How much damage should burning your hand before dropping the item do.
	if(user.zone_selected == BODY_ZONE_PRECISE_R_HAND)
		affecting = target.get_bodypart(BODY_ZONE_R_ARM)
	else if(user.zone_selected == BODY_ZONE_PRECISE_L_HAND)
		affecting = target.get_bodypart(BODY_ZONE_L_ARM)
	affecting.receive_damage(0, adth_damage_to_apply)

/proc/handle_heating_equipped(mob/living/carbon/target, obj/item/clothing/targeteditem, mob/user)
	var/obj/item/armor = target.get_item_by_slot(SLOT_ARMOR)
	var/obj/item/shirt = target.get_item_by_slot(SLOT_SHIRT)
	var/armor_can_heat = armor && armor.smeltresult && armor.smeltresult != /obj/item/ash
	var/shirt_can_heat = shirt && shirt.smeltresult && shirt.smeltresult != /obj/item/ash // Full damage if no shirt 
	var/damage_to_apply = 20 // How much damage should your armor burning you should do.
	if(user.zone_selected == BODY_ZONE_CHEST)
		if(armor_can_heat && (!shirt_can_heat && shirt))
			damage_to_apply = damage_to_apply / 2 // Halve the damage if only armor can heat but shirt can't.
		if(targeteditem == shirt & armor_can_heat) //this looks redundant but it serves to make sure the damage is doubled if both shirt and armor are metallic.
			apply_damage_if_covered(target, list(BODY_ZONE_CHEST), armor, CHEST, damage_to_apply)
		else if(targeteditem == armor & shirt_can_heat)
			apply_damage_if_covered(target, list(BODY_ZONE_CHEST), shirt, CHEST, damage_to_apply)
	apply_damage_if_covered(target, list(BODY_ZONE_CHEST), targeteditem, CHEST, damage_to_apply)
	apply_damage_if_covered(target, list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM), targeteditem, ARMS|HANDS, damage_to_apply)
	apply_damage_if_covered(target, list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG), targeteditem, GROIN|LEGS|FEET, damage_to_apply)
	apply_damage_if_covered(target, list(BODY_ZONE_HEAD), targeteditem, HEAD|HAIR|NECK|NOSE|MOUTH|EARS|EYES, damage_to_apply)
	show_visible_message(target, "[target]'s [targeteditem.name] glows brightly, searing their flesh.", "My [targeteditem.name] glows brightly, It burns!")
	playsound(get_turf(target), 'sound/misc/frying.ogg', 100, FALSE, -1)

/proc/apply_damage_if_covered(mob/living/carbon/target, list/body_zones, obj/item/clothing/targeteditem, mask, damage)
	var/datum/effect_system/spark_spread/sparks = new()
	var/obj/item/bodypart/affecting = null
	for(var/zone in body_zones)
		if(targeteditem.body_parts_covered & mask)
			affecting = target.get_bodypart(zone)
		if(affecting)
			affecting.receive_damage(0, damage)
			sparks.set_up(1, 1, get_turf(target))
			sparks.start()

/obj/effect/proc_holder/spell/invoked/vigorousexchange/cast(list/targets, mob/living/carbon/user = usr)
	. = ..()
	var/const/starminatoregen = 500 // How much stamina should the spell give back to the caster.
	var/mob/target = targets[1]
	if(!iscarbon(target)) 
		return
	if(target == user)
		target.energy_add(starminatoregen)
		show_visible_message(usr, "As [user] intones the incantation, vibrant flames swirl around them.", "As you intones the incantation, vibrant flames swirl around you, You feel refreshed.")
	else if(user.energy > (starminatoregen * 2))
		user.energy_add(-(starminatoregen * 2))
		target.energy_add(starminatoregen * 2)
		show_visible_message(target, "As [user] intones the incantation, vibrant flames swirl around them, a dance of energy flowing towards [target].", "As [user] intones the incantation, vibrant flames swirl around them, a dance of energy flowing towards you. You feel refreshed")

/obj/effect/proc_holder/spell/invoked/craftercovenant
	name = "The Crafter's Covenant"
	desc = "Melt a pile of valuables and convert them into a single item. Sacrifice is accepted even if its not valuable enough to make anything."
	overlay_icon = 'icons/mob/actions/malummiracles.dmi'
	action_icon = 'icons/mob/actions/malummiracles.dmi'
	overlay_state = "craftercovenant"
	warnie = "sydwarning"
	releasedrain = 30
	chargedrain = 0
	chargetime = 10 SECONDS
	range = 1
	movement_interrupt = TRUE
	no_early_release = TRUE
	req_items = list(/obj/item/clothing/neck/roguetown/psicross)
	sound = 'sound/items/bsmithfail.ogg'
	invocations = list("Coins to ash, flame to form, in Malum's name, let creation be born!")
	invocation_type = "shout"
	associated_skill = /datum/skill/magic/holy
	antimagic_allowed = FALSE
	recharge_time = 25 MINUTES
	miracle = TRUE
	charging_slowdown = 3
	chargedloop = /datum/looping_sound/invokegen
	devotion_cost = 100

/obj/effect/proc_holder/spell/invoked/craftercovenant/cast(list/targets, mob/user = usr)
	. = ..()
	var/tithe = 0
	var/list/doable[][] = list()
	var/const/divine_tax = 2 // Multiplier used to adjust the price that should be paid.
	var/buyprice = 0
	var/turf/altar
	var/datum/effect_system/spark_spread/sparks = new()
	altar = get_turf(targets[1])
	if(!altar)
		revert_cast()
		return
	for(var/obj/item/sacrifice in altar.contents)
		if(istype(sacrifice, /obj/item/roguecoin))
			var/obj/item/roguecoin/coincrifice = sacrifice
			tithe += (coincrifice.quantity * coincrifice.sellprice)
		else if(istype(sacrifice, /obj/item/roguestatue) || istype(sacrifice, /obj/item/clothing/ring) || istype(sacrifice, /obj/item/roguegem))
			tithe += sacrifice.sellprice
		qdel(sacrifice)
	buyprice = tithe / divine_tax
	for(var/list/entry in GLOB.anvil_recipe_prices)
		var/obj/item/tentative_item = entry[1] // The recipe
		var/total_sellprice = entry[2] // The precompiled material price
		if(total_sellprice <= buyprice)
			var/obj/itemtorecord = tentative_item
			doable += list(list(itemtorecord.name, itemtorecord))
	if(!doable.len)
		show_visible_message(\
			user, \
			text = "A wave of heat washes over the pile as [user] speaks Malum's name. The pile of valuables crumble into dust.", \
			selftext = "A wave of heat washes over the pile as you speak Malum's name. \
			The pile of valuables crumble into dust. Malum accepted your sacrifice. \
			Yet it seems it wasn't enough.")
		return
	var/list/doablename = list()
	var/list/item_map = list()
	for(var/list/doableextract in doable)
		doablename += list(doableextract[1])
		item_map[doableextract[1]] = doableextract[2]
	var/itemchoice = tgui_input_list(user, "Choose your boon", "Available boons", doablename)
	if(itemchoice)
		var/obj/item/itemtospawn = item_map[itemchoice]
		if(itemtospawn)
			new itemtospawn.type(altar)
			sparks.set_up(1, 1, altar)
			sparks.start()
			show_visible_message(user, "A wave of heat washes over the pile as [user] speaks Malum's name. The pile of valuables crumble into dust, only for the dust to reform into an item as if reborn from the flames. Malum has accepted the offering.", "A wave of heat washes over the pile as you speak Malum's name. The pile of valuables crumble into dust, only for the dust to reform into an item as if reborn from the flames. Malum has accepted the offering.")

GLOBAL_LIST_INIT(anvil_recipe_prices, initialize_anvil_recipe_prices())

/proc/add_recipe_to_global(datum/anvil_recipe/recipe)
	var/total_sellprice = 0
	var/obj/item/ingot/bar = recipe.req_bar
	var/obj/item/itemtosend = null
	if(bar)
		total_sellprice += bar.sellprice
		itemtosend = recipe.created_item
	if(recipe.additional_items)
		for(var/obj/additional_item in recipe.additional_items)
			total_sellprice += additional_item.sellprice
	if(islist(recipe.created_item))
		var/list/itemlist = recipe.created_item
		total_sellprice = total_sellprice/itemlist.len
		itemtosend = itemlist[1]
	if(!istype(recipe.created_item, /list))
		itemtosend = recipe.created_item
	if(isnull(itemtosend))
		return list(list(recipe, 111111)) // If something is in the list with this amount, that means someone fucked up the lists
	if(total_sellprice > 0)
		return list(list(itemtosend, total_sellprice))

/proc/initialize_anvil_recipe_prices()
	. = list()
	for(var/datum/anvil_recipe/recipe as anything in subtypesof(/datum/anvil_recipe) - subtypesof(/datum/anvil_recipe/valuables))
		if(recipe == recipe::abstract_type)
			continue
		var/added_item = add_recipe_to_global(recipe)
		if(!isnull(added_item))
			. += added_item
	. += list(list(new /obj/item/rogue/instrument/flute, 10))
	. += list(list(new /obj/item/rogue/instrument/drum, 10))
	. += list(list(new /obj/item/rogue/instrument/harp, 20))
	. += list(list(new /obj/item/rogue/instrument/trumpet, 20))
	. += list(list(new /obj/item/rogue/instrument/lute, 20))
	. += list(list(new /obj/item/rogue/instrument/guitar, 30))
	. += list(list(new /obj/item/rogue/instrument/accord, 30))
	. += list(list(new /obj/item/riddleofsteel, 400))
	. += list(list(new /obj/item/dmusicbox, 500))
	// Add any other recipe types if needed

/obj/effect/proc_holder/spell/invoked/malum_flame_rogue
	name = "Malum's Fire"
	desc = "Ignites target."
	overlay_icon = 'icons/mob/actions/malummiracles.dmi'
	action_icon = 'icons/mob/actions/malummiracles.dmi'
	overlay_state = "malum_fire"
	releasedrain = 15
	chargedrain = 0
	chargetime = 0
	range = 15
	warnie = "sydwarning"
	movement_interrupt = FALSE
	chargedloop = null
	req_items = list(/obj/item/clothing/neck/roguetown/psicross)
	sound = 'sound/magic/heal.ogg'
	invocations = list("Flame.")
	invocation_type = "whisper"
	associated_skill = /datum/skill/magic/holy
	antimagic_allowed = TRUE
	recharge_time = 15 SECONDS
	miracle = TRUE
	devotion_cost = 15

/obj/effect/proc_holder/spell/invoked/malum_flame_rogue/cast(list/targets, mob/user = usr)
	. = ..()
	if(isliving(targets[1]))
		var/mob/living/L = targets[1]
		user.visible_message("<font color='yellow'>[user] points at [L]!</font>")
		if(L.anti_magic_check(TRUE, TRUE))
			return FALSE
		L.adjust_fire_stacks(1, /datum/status_effect/fire_handler/fire_stacks/divine)
		L.ignite_mob()
		return TRUE

	// Spell interaction with ignitable objects (burn wooden things, light torches up)
	else if(isobj(targets[1]))
		var/obj/O = targets[1]
		if(O.fire_act())
			user.visible_message("<font color='yellow'>[user] points at [O], igniting it with sacred flames!</font>")
			return TRUE
		else
			to_chat(user, span_warning("You point at [O], but it fails to catch fire."))
			return FALSE
	return FALSE


/obj/effect/temp_visual/lavastaff
	icon_state = "lavastaff_warn"
	duration = 50

/datum/action/cooldown/spell/malum
	background_icon = 'icons/mob/actions/malummiracles.dmi'
	button_icon = 'icons/mob/actions/malummiracles.dmi'
	spell_color = COLOR_PATRON_MALUM
	associated_stat = null
	associated_skill = /datum/skill/magic/holy
	primary_resource_type = SPELL_COST_DEVOTION
	secondary_resource_type = SPELL_COST_STAMINA
	ignore_armor_penalty = TRUE
	required_items = list(/obj/item/clothing/neck/roguetown/psicross/malum, /obj/item/clothing/neck/roguetown/psicross/undivided, /obj/item/clothing/neck/roguetown/psicross/silver/undivided)

/datum/action/cooldown/spell/malum/reconstruction
	name = "Reconstruction"
	desc = "Restore integrity to a damaged structure."
	button_icon_state = "restoration"
	sound = 'sound/magic/timestop.ogg'
	glow_intensity = GLOW_INTENSITY_LOW
	click_to_activate = TRUE
	cast_range = SPELL_RANGE_GROUND
	self_cast_possible = FALSE
	primary_resource_cost = SPELLCOST_MIRACLE_MAJOR - 10
	secondary_resource_cost = SPELLCOST_MINOR_PROJECTILE
	invocation_type = INVOCATION_NONE
	charge_required = FALSE
	cooldown_time = 20 SECONDS
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z

/datum/action/cooldown/spell/malum/reconstruction/cast(atom/cast_on)
	. = ..()
	if(!cast_on)
		return FALSE

	var/mob/living/user = owner
	if(!istype(user))
		return FALSE

	var/skill = max(1, user.get_skill_level(associated_skill))
	var/repair_points = 50 * skill
	var/repair_time = max(1, round(150 / skill))

	if(istype(cast_on, /obj/structure))
		var/obj/structure/structure = cast_on
		if(structure.max_integrity <= 0 || structure.obj_integrity >= structure.max_integrity)
			return FALSE
		if(!do_after(user, repair_time, target = structure))
			return FALSE

		if(istype(structure, /obj/structure/mineral_door))
			var/obj/structure/mineral_door/door = structure
			door.icon_state = door.base_state
			door.density = TRUE
			door.set_opacity(TRUE)
			door.brokenstate = FALSE
			door.obj_broken = FALSE
			door.repair_state = 0
		else if(istype(structure, /obj/structure/roguewindow))
			var/obj/structure/roguewindow/window = structure
			window.icon_state = window.base_state
			window.density = TRUE
			window.brokenstate = FALSE
			window.obj_broken = FALSE

		structure.obj_integrity = min(structure.obj_integrity + repair_points, structure.max_integrity)
		user.visible_message(
			span_notice("[user] restores [structure] with Malum's power."),
			span_notice("I restore [structure] with Malum's power.")
		)
		return TRUE

	if(istype(cast_on, /turf/closed/wall/mineral))
		var/turf/closed/wall/mineral/wall = cast_on
		if(wall.max_integrity <= 0 || wall.turf_integrity >= wall.max_integrity)
			return FALSE
		if(!do_after(user, repair_time, target = wall))
			return FALSE
		wall.turf_integrity = min(wall.turf_integrity + repair_points, wall.max_integrity)
		return TRUE

	return FALSE

/datum/action/cooldown/spell/mending/malum
	name = "Reforge"
	desc = "Use divine power to mend an item, prosthetic, or artificial being."
	background_icon = 'icons/mob/actions/malummiracles.dmi'
	button_icon = 'icons/mob/actions/malummiracles.dmi'
	button_icon_state = "repair"
	spell_color = COLOR_PATRON_MALUM
	invocations = list("Malum, let Thy hammer strike me and grant me shape.")
	invocation_type = INVOCATION_SHOUT
	repair_percent = 0.30
	point_cost = 0
	primary_resource_type = SPELL_COST_DEVOTION
	primary_resource_cost = SPELLCOST_MIRACLE_MINOR
	secondary_resource_type = SPELL_COST_STAMINA
	secondary_resource_cost = SPELLCOST_CANTRIP
	associated_stat = null
	associated_skill = /datum/skill/magic/holy
	required_items = list(/obj/item/clothing/neck/roguetown/psicross/malum, /obj/item/clothing/neck/roguetown/psicross/undivided, /obj/item/clothing/neck/roguetown/psicross/silver/undivided)

/datum/action/cooldown/spell/malum/fortress
	name = "Fortress"
	desc = "Erect a 5x5 ring of arrow wards. The walls block enemy projectiles from outside and last until destroyed or the cooldown expires."
	button_icon_state = "fortress"
	sound = 'sound/magic/whiteflame.ogg'
	glow_intensity = GLOW_INTENSITY_VERY_HIGH
	click_to_activate = FALSE
	self_cast_possible = TRUE
	primary_resource_cost = SPELLCOST_MIRACLE_LEGENDARY
	secondary_resource_cost = SPELLCOST_ULTIMATE
	invocations = list("Malum lead me against the dark towards the light!")
	invocation_type = INVOCATION_SHOUT
	charge_required = TRUE
	charge_time = CHARGETIME_HEAVY
	charge_slowdown = CHARGING_SLOWDOWN_HEAVY
	charge_sound = 'sound/magic/charging.ogg'
	cooldown_time = 90 SECONDS
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z

/datum/action/cooldown/spell/malum/fortress/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/H = owner
	if(!istype(H))
		return FALSE

	var/turf/center = get_turf(H)
	if(!center)
		return FALSE

	var/list/perimeter_data = list()
	for(var/turf/T in range(2, center))
		var/dx = T.x - center.x
		var/dy = T.y - center.y
		if(abs(dx) != 2 && abs(dy) != 2)
			continue
		if(T.density)
			continue

		var/outward_dir
		if(abs(dx) == 2 && abs(dy) == 2)
			outward_dir = get_dir(center, T)
		else if(abs(dx) == 2)
			outward_dir = dx > 0 ? EAST : WEST
		else
			outward_dir = dy > 0 ? NORTH : SOUTH
		perimeter_data += list(list(T, outward_dir))

	if(!length(perimeter_data))
		return FALSE

	H.visible_message(
		span_boldwarning("[H] channels a massive ward inscription as the air crackles with arcyne energy!"),
		span_notice("I erect the Fortress!")
	)
	playsound(center, 'sound/magic/whiteflame.ogg', 80, TRUE, 5)

	for(var/list/entry in perimeter_data)
		var/turf/T = entry[1]
		var/outward_dir = entry[2]
		var/obj/structure/arrow_ward/malum/wall = new(T, H, cooldown_time)
		wall.set_shield_dir(outward_dir)

	return TRUE

/obj/structure/arrow_ward/malum
	icon_state = "malum_ward"
	max_integrity = 200

/datum/component/malum_reinforcement/limited
	dupe_mode = COMPONENT_DUPE_UNIQUE
	var/list/repairing_items = list()
	var/total_repair_budget = 300
	var/total_repaired = 0
	var/lifetime = 10 MINUTES
	var/accumulated_damage = 0
	var/shard_threshold = 100
	var/shard_repair_value = 25

/datum/component/malum_reinforcement/limited/Initialize(repair_budget = 300, time_limit = 10 MINUTES)
	. = ..()
	if(!ishuman(parent))
		return COMPONENT_INCOMPATIBLE

	total_repair_budget = repair_budget
	lifetime = time_limit
	var/mob/living/carbon/human/H = parent
	to_chat(H, span_notice("Your armor hums with a temporary protective resonance."))
	for(var/obj/item/I in H.contents)
		if(I.armor)
			add_item(I)

	RegisterSignal(H, COMSIG_MOB_EQUIPPED_ITEM, PROC_REF(on_item_equipped))
	RegisterSignal(H, COMSIG_MOB_DROPITEM, PROC_REF(on_item_dropped))
	addtimer(CALLBACK(src, PROC_REF(expire)), lifetime)
	H.apply_status_effect(/datum/status_effect/buff/malum_reinforcement)

/datum/component/malum_reinforcement/limited/proc/on_item_equipped(mob/user, obj/item/source, slot)
	SIGNAL_HANDLER
	if(source.armor)
		add_item(source)

/datum/component/malum_reinforcement/limited/proc/on_item_dropped(mob/user, obj/item/source)
	SIGNAL_HANDLER
	remove_item(source)

/datum/component/malum_reinforcement/limited/proc/add_item(obj/item/I)
	if(I in repairing_items)
		return
	repairing_items += I
	RegisterSignal(I, COMSIG_OBJ_TAKE_DAMAGE, PROC_REF(on_gear_damaged))

/datum/component/malum_reinforcement/limited/proc/remove_item(obj/item/I)
	if(!(I in repairing_items))
		return
	repairing_items -= I
	UnregisterSignal(I, COMSIG_OBJ_TAKE_DAMAGE)

/datum/component/malum_reinforcement/limited/proc/on_gear_damaged(obj/item/source, damage_amount)
	SIGNAL_HANDLER
	if(damage_amount <= 0)
		return
	accumulated_damage += damage_amount
	if(accumulated_damage >= shard_threshold)
		spawn_shard()
		accumulated_damage -= shard_threshold

/datum/component/malum_reinforcement/limited/proc/spawn_shard()
	var/mob/living/L = parent
	var/turf/center = get_turf(L)
	if(!center)
		return
	new /obj/effect/temp_visual/malum_repair_shard(center, 10 SECONDS, shard_repair_value)
	playsound(L, 'sound/combat/sharpness_loss1.ogg', 75, TRUE)
	if(prob(40))
		L.visible_message(span_boldnotice("[L.name] sheds a fragile shard of armor that yearns to return to the whole."))

/datum/component/malum_reinforcement/limited/proc/repair_from_shard(amount)
	var/remaining_repair = min(amount, total_repair_budget - total_repaired)
	while(remaining_repair > 0)
		var/obj/item/most_broken
		var/lowest_ratio = 1
		for(var/obj/item/I in repairing_items)
			if(I.max_integrity <= 0 || I.obj_integrity >= I.max_integrity)
				continue
			var/integrity_ratio = I.obj_integrity / I.max_integrity
			if(integrity_ratio < lowest_ratio)
				lowest_ratio = integrity_ratio
				most_broken = I

		if(!most_broken)
			break

		var/needed = most_broken.max_integrity - most_broken.obj_integrity
		var/applied = min(remaining_repair, needed)
		most_broken.obj_integrity += applied
		remaining_repair -= applied
		total_repaired += applied
		if(most_broken.obj_broken && most_broken.obj_integrity > 0)
			most_broken.obj_fix(null, FALSE)
		most_broken.update_icon()
		if(needed > applied)
			break

	if(total_repaired >= total_repair_budget)
		qdel(src)

/datum/component/malum_reinforcement/limited/proc/expire()
	if(!QDELETED(src))
		qdel(src)

/datum/component/malum_reinforcement/limited/Destroy()
	var/mob/living/L = parent
	if(L)
		UnregisterSignal(L, COMSIG_MOB_EQUIPPED_ITEM)
		UnregisterSignal(L, COMSIG_MOB_DROPITEM)
		L.remove_status_effect(/datum/status_effect/buff/malum_reinforcement)
		to_chat(L, span_boldnotice("The protective resonance fades away!"))
	for(var/obj/item/I in repairing_items)
		UnregisterSignal(I, COMSIG_OBJ_TAKE_DAMAGE)
	repairing_items = null
	return ..()

/obj/effect/temp_visual/malum_repair_shard
	name = "Malum shard"
	desc = "A jagged shard of armor pulsing with restorative energy."
	icon = 'icons/effects/malum_shards.dmi'
	icon_state = "malum_shards"
	layer = ABOVE_OBJ_LAYER
	plane = GAME_PLANE
	anchored = TRUE
	mouse_opacity = 1
	duration = 10 SECONDS
	var/repair_value = 25

/obj/effect/temp_visual/malum_repair_shard/Initialize(mapload, set_duration, amount)
	if(set_duration)
		duration = set_duration
	if(amount)
		repair_value = amount
	return ..()

/obj/effect/temp_visual/malum_repair_shard/proc/consume_shard(mob/living/carbon/human/H)
	if(!H || QDELETED(src))
		return FALSE
	var/datum/component/malum_reinforcement/limited/reinforcement = H.GetComponent(/datum/component/malum_reinforcement/limited)
	if(!reinforcement)
		return FALSE
	reinforcement.repair_from_shard(repair_value)
	playsound(H, 'sound/magic/magic_nulled.ogg', 70, TRUE)
	qdel(src)
	return TRUE

/obj/effect/temp_visual/malum_repair_shard/Crossed(atom/movable/AM)
	if(ishuman(AM))
		var/mob/living/carbon/human/H = AM
		consume_shard(H)

/obj/effect/temp_visual/malum_repair_shard/attack_hand(mob/living/carbon/human/user, list/modifiers)
	if(consume_shard(user))
		return TRUE
	return ..()

/datum/status_effect/buff/malum_reinforcement
	id = "malum_reinforcement"
	duration = 10 MINUTES
	needs_processing = TRUE
	alert_type = /atom/movable/screen/alert/status_effect/buff/malum_reinforcement

/atom/movable/screen/alert/status_effect/buff/malum_reinforcement
	name = "Malum's Resonance"
	desc = "Shards fly from your armor when it is damaged. Collect them to restore its integrity."
	icon_state = "buff"

/datum/action/cooldown/spell/apply_malum
	name = "Invoke Malum Reinforcement"
	desc = "Call upon Malum's power to reinforce your armor."
	background_icon = 'icons/mob/actions/malummiracles.dmi'
	button_icon = 'icons/mob/actions/malummiracles.dmi'
	button_icon_state = "invoke_malum"
	cast_range = SPELL_RANGE_GROUND
	self_cast_possible = TRUE
	cooldown_time = 1 HOURS
	charge_time = 2 SECONDS
	associated_skill = /datum/skill/magic/holy
	primary_resource_type = SPELL_COST_STAMINA
	primary_resource_cost = SPELLCOST_STAT_BUFF
	spell_color = COLOR_PATRON_MALUM

/datum/action/cooldown/spell/apply_malum/cast(atom/cast_on)
	. = ..()
	var/mob/living/L = owner
	if(!L)
		return FALSE
	if(!ishuman(L))
		to_chat(L, span_warning("Malum's reinforcement can only be invoked by a human."))
		return FALSE
	if(L.GetComponent(/datum/component/malum_reinforcement/limited))
		to_chat(L, span_warning("You are already reinforced!"))
		return FALSE

	L.AddComponent(/datum/component/malum_reinforcement/limited)
	if(!L.GetComponent(/datum/component/malum_reinforcement/limited))
		to_chat(L, span_warning("Malum's reinforcement could not take hold."))
		return FALSE
	L.visible_message(span_notice("[L]'s armor begins to hum with a dark, metallic resonance."))
	addtimer(CALLBACK(src, PROC_REF(self_consume), L), 1)
	return TRUE

/datum/action/cooldown/spell/apply_malum/proc/self_consume(mob/living/L)
	if(L && L.mind)
		L.mind.RemoveSpell(src)

/datum/action/cooldown/spell/malum_blessing
	name = "Gift of Malum"
	desc = "Grant another person the ability to invoke a temporary armor reinforcement."
	background_icon = 'icons/mob/actions/malummiracles.dmi'
	button_icon = 'icons/mob/actions/malummiracles.dmi'
	button_icon_state = "malum_gift"
	sound = 'sound/magic/bless.ogg'
	spell_color = COLOR_PATRON_MALUM
	primary_resource_type = SPELL_COST_DEVOTION
	primary_resource_cost = SPELLCOST_MIRACLE_MAJOR + 20
	secondary_resource_type = SPELL_COST_STAMINA
	secondary_resource_cost = SPELLCOST_MIRACLE
	ignore_armor_penalty = TRUE
	cooldown_time = 10 MINUTES
	charge_time = 0.1 SECONDS
	invocations = list("Malum's hand will heed you from harm!")
	invocation_type = INVOCATION_SHOUT
	cast_range = SPELL_RANGE_GROUND
	associated_stat = null
	associated_skill = /datum/skill/magic/holy
	required_items = list(/obj/item/clothing/neck/roguetown/psicross/malum, /obj/item/clothing/neck/roguetown/psicross/undivided, /obj/item/clothing/neck/roguetown/psicross/silver/undivided)

/datum/action/cooldown/spell/malum_blessing/cast(atom/cast_on)
	. = ..()
	var/mob/living/user = owner
	if(!user)
		return FALSE
	if(!ishuman(user))
		to_chat(user, span_warning("Only a human can invoke this blessing."))
		return FALSE
	if(!ishuman(cast_on) || cast_on == user)
		to_chat(user, span_warning("This blessing must be cast on another human."))
		return FALSE

	var/mob/living/carbon/human/target = cast_on
	if(!target.mind)
		to_chat(user, span_warning("[target] cannot receive the blessing."))
		return FALSE
	if(target.GetComponent(/datum/component/malum_reinforcement/limited) || target.mind.has_spell(/datum/action/cooldown/spell/apply_malum))
		to_chat(user, span_warning("[target] already holds Malum's blessing."))
		return FALSE

	var/datum/action/cooldown/spell/apply_malum/reinforcement_spell = new
	target.mind.AddSpell(reinforcement_spell, target)
	target.visible_message(span_warning("A shadow settles over [target], promising protection."))
	to_chat(target, span_notice("Malum has gifted you an ability to reinforce your armor."))
	return TRUE

/datum/action/cooldown/spell/malum/hammerfall
	name = "Hammerfall"
	desc = "Heave a conjured maul overhead, then bring it crashing down on the ground before you, leaving any struck stumbling.\n\n\
	Deals 50 brute damage and applies immobilize for 2 seconds. Against structures, it deals triple damage."
	background_icon = 'icons/mob/actions/malummiracles.dmi'
	button_icon = 'icons/mob/actions/malummiracles.dmi'
	button_icon_state = "hammerfall_ap"
	spell_color = COLOR_PATRON_MALUM
	expose_caster_on_deflect = FALSE
	blade_class = BCLASS_BLUNT
	windup_time = TELEGRAPH_HIGH_IMPACT
	damage = 50
	structure_damage = 150
	sweep_step = 0
	impact_delay = 4
	detonate_sound = null
	immobilize_on_hit = 2 SECONDS
	stop_at_dense = TRUE
	var/hammer_scale = 1.9
	parent_type = /datum/action/cooldown/spell/telegraphed_strike
	sound = 'sound/magic/scrapeblade.ogg'
	glow_intensity = GLOW_INTENSITY_MEDIUM
	primary_resource_type = SPELL_COST_DEVOTION
	primary_resource_cost = SPELLCOST_MIRACLE_MAJOR + 20
	secondary_resource_type = SPELL_COST_STAMINA
	secondary_resource_cost = SPELLCOST_MIRACLE
	ignore_armor_penalty = TRUE
	invocations = list("Let my hammer fall in righteousness on the brows of heathens and miscreants!")
	invocation_type = INVOCATION_SHOUT
	cooldown_time = 45 SECONDS
	charge_slowdown = 1
	spell_impact_intensity = SPELL_IMPACT_MEDIUM
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN
	associated_stat = null
	associated_skill = /datum/skill/magic/holy
	required_items = list(/obj/item/clothing/neck/roguetown/psicross/malum, /obj/item/clothing/neck/roguetown/psicross/undivided, /obj/item/clothing/neck/roguetown/psicross/silver/undivided)
	telegraph_type = /obj/effect/temp_visual/telegraph/hammerfall

/datum/action/cooldown/spell/malum/hammerfall/get_pattern_offsets()
	return list(
		list(-1, 1), list(0, 1), list(1, 1),
		list(-1, 2), list(0, 2), list(1, 2),
		list(-1, 3), list(0, 3), list(1, 3),
	)

/datum/action/cooldown/spell/malum/hammerfall/damage_obstacles(turf/T)
	if(!T || (T in struck_obstacles))
		return
	..()
	if(istype(T, /turf/closed/wall))
		var/turf/closed/wall/wall = T
		wall.take_damage(structure_damage, BRUTE, "blunt", TRUE)
	if(istype(T, /turf/closed/mineral))
		var/turf/closed/mineral/mineral = T
		mineral.lastminer = WEAKREF(owner)
		mineral.take_damage(structure_damage, BRUTE, "blunt", TRUE)

/datum/action/cooldown/spell/malum/hammerfall/do_blade_animation(mob/living/carbon/human/H, facing)
	var/obj/effect/temp_visual/ferramancy_hammer/malum/hammer = new(null)
	hammer.vis_holder = H
	H.vis_contents += hammer
	var/rest_y = round(6.5 * hammer_scale - 4)
	var/fwd_x = 0
	var/fwd_y = 0
	switch(facing)
		if(NORTH)
			fwd_y = 32
		if(SOUTH)
			fwd_y = -32
		if(EAST)
			fwd_x = 32
		if(WEST)
			fwd_x = -32
	var/matrix/upright = matrix()
	upright.Scale(hammer_scale)
	upright.Turn(180)
	var/matrix/airborne = matrix()
	airborne.Scale(hammer_scale, hammer_scale * 1.4)
	airborne.Turn(180)
	hammer.transform = airborne
	hammer.pixel_x = fwd_x
	hammer.pixel_y = fwd_y + rest_y + 176
	hammer.alpha = 0
	animate(hammer, pixel_y = fwd_y + rest_y, transform = upright, time = impact_delay, easing = CUBIC_EASING | EASE_IN)
	animate(hammer, alpha = 255, time = 1, flags = ANIMATION_PARALLEL)
	return hammer

/datum/action/cooldown/spell/malum/hammerfall/on_impact(mob/living/carbon/human/H, facing, atom/movable/visual)
	var/turf/T = get_step(get_turf(H), facing) || get_turf(H)
	if(!T)
		return
	playsound(T, pick('sound/combat/hits/blunt/metalblunt (1).ogg', 'sound/combat/hits/blunt/metalblunt (2).ogg', 'sound/combat/hits/blunt/metalblunt (3).ogg'), 90, TRUE, 4)
	playsound(T, 'sound/magic/repulse.ogg', 55, TRUE, 3)
	for(var/mob/M in range(5, T))
		shake_camera(M, 2, 1)
	new /obj/effect/temp_visual/spell_impact(T, spell_color, SPELL_IMPACT_HIGH)
	if(QDELETED(visual))
		return
	var/rest = visual.pixel_y
	animate(visual, pixel_y = rest + 4, time = 1, easing = SINE_EASING | EASE_OUT)
	animate(pixel_y = rest, time = 1, easing = SINE_EASING | EASE_IN)
	animate(alpha = 0, time = 3)

/obj/effect/temp_visual/telegraph/hammerfall
	light_color = COLOR_PATRON_MALUM
	duration = 3 SECONDS

/obj/effect/temp_visual/ferramancy_hammer/malum
	icon = 'icons/mob/actions/malummiracles.dmi'
	icon_state = "hammer_of_malum"

/datum/action/cooldown/spell/malum/heatmetal
	name = "Heat Metal"
	desc = "Damages armor, forces targets to drop metallic weapons, heats ingots in tongs, or smelts a single item."
	button_icon_state = "heatmetal"
	sound = 'sound/items/bsmithfail.ogg'
	glow_intensity = GLOW_INTENSITY_LOW
	click_to_activate = TRUE
	cast_range = SPELL_RANGE_GROUND
	self_cast_possible = FALSE
	primary_resource_cost = SPELLCOST_MIRACLE + 10
	secondary_resource_cost = SPELLCOST_MIRACLE
	invocations = list("With heat I wield, with flame I claim, Let metal serve in Malum's name!")
	invocation_type = INVOCATION_SHOUT
	charge_required = TRUE
	charge_time = 1 SECONDS
	charge_slowdown = CHARGING_SLOWDOWN_SMALL
	charge_sound = 'sound/magic/holycharging.ogg'
	cooldown_time = 90 SECONDS
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z

/datum/action/cooldown/spell/malum/heatmetal/cast(atom/cast_on)
	. = ..()
	var/list/nosmeltore = list(/obj/item/rogueore/coal)
	var/datum/effect_system/spark_spread/sparks = new()
	if(!cast_on)
		return FALSE
	if(istype(cast_on, /obj/item/rogueore/coal))
		return FALSE
	if(istype(cast_on, /obj/item))
		handle_item_smelting(cast_on, owner, sparks, nosmeltore)
	else if(iscarbon(cast_on))
		if(spell_guard_check(cast_on, TRUE))
			var/mob/living/carbon/C = cast_on
			C.visible_message(span_warning("[C] resists the searing heat!"))
			return TRUE
		handle_living_entity(cast_on, owner, nosmeltore)
	return TRUE
