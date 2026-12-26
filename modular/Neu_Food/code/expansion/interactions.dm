// Foods this file makes by hand are listed for the Encyclopedia in code/modules/crafting/recipe_books/encyclopedia_hand_made.dm: keep that table in step.
// Foods in this folder that need more than a recipe datum to work.

/*	..................   Shared toppings   ................... */
/// Finishes a dish with a topping. Moves over its reagents and tastes, improves the fare, and uses the topping up. Returns TRUE on success.
/obj/item/reagent_containers/food/snacks/rogue/proc/apply_topping(obj/item/reagent_containers/food/snacks/topping, mob/living/user)
	if(!isturf(loc) || !(locate(/obj/structure/table) in loc))
		to_chat(user, span_warning("You need to put [src] on a table to top it."))
		return FALSE
	update_cooktime(user)
	playsound(src, 'sound/foley/dropsound/food_drop.ogg', 40, TRUE, -1)
	if(!do_after(user, short_cooktime, target = src) || QDELETED(topping))
		return FALSE
	add_sleep_experience(user, /datum/skill/craft/cooking, user.STAINT * 0.5)
	topping.reagents?.trans_to(src, topping.reagents.total_volume)
	if(length(topping.tastes))
		tastes = (tastes || list()) | topping.tastes
	foodtype |= topping.foodtype
	faretype = min(faretype + 1, FARE_LAVISH)
	qdel(topping)
	return TRUE

/*	..................   Cornmeal   ................... */
/obj/item/reagent_containers/powder/cornmeal
	gender = PLURAL
	list_reagents = list(/datum/reagent/floure = 1)
	volume = 1
	sellprice = 0
	/// Whether water was worked in, making it ready to knead.
	var/water_added = FALSE

/obj/item/reagent_containers/powder/cornmeal/throw_impact(atom/hit_atom, datum/thrownthing/thrownthing)
	new /obj/effect/decal/cleanable/food/flour(get_turf(src))
	..()
	qdel(src)

/obj/item/reagent_containers/powder/cornmeal/attackby(obj/item/attacking_item, mob/living/user, params)
	if(istype(attacking_item, /obj/item/reagent_containers) && wet_for_kneading(attacking_item, user))
		name = "wet cornmeal"
		desc = "Golden, damp, and ready to be kneaded by hand."
		color = "#d9d0cb"
		water_added = TRUE
		return TRUE
	return ..()

/obj/item/reagent_containers/powder/cornmeal/attack_hand(mob/living/user)
	if(!water_added)
		return ..()
	playsound(src, 'modular/Neu_Food/sound/kneading_alt.ogg', 90, TRUE, -1)
	if(do_after(user, short_cooktime, target = src))
		add_sleep_experience(user, /datum/skill/craft/cooking, user.STAINT)
		var/was_held = user.is_holding(src)
		var/obj/item/new_dough = new /obj/item/reagent_containers/food/snacks/rogue/corndough_base(drop_location())
		qdel(src)
		if(was_held)
			user.put_in_hands(new_dough)

/// Works 10 units of water from a container into this item. Returns TRUE once the water is in.
/obj/item/reagent_containers/proc/wet_for_kneading(obj/item/reagent_containers/water_source, mob/living/user)
	if(!water_source.reagents?.has_reagent(/datum/reagent/water, 10))
		return FALSE
	if(!isturf(loc) || !(locate(/obj/structure/table) in loc))
		to_chat(user, span_notice("Need a table..."))
		return FALSE
	update_cooktime(user)
	to_chat(user, span_notice("Adding water, now it's time to work it by hand..."))
	playsound(src, 'modular/Neu_Food/sound/splishy.ogg', 100, TRUE, -1)
	if(!do_after(user, short_cooktime, target = src) || !water_source.reagents.has_reagent(/datum/reagent/water, 10))
		return FALSE
	water_source.reagents.remove_reagent(/datum/reagent/water, 10)
	add_sleep_experience(user, /datum/skill/craft/cooking, user.STAINT * 0.8)
	return TRUE

/*	..................   Bulgur   ................... */
/obj/item/reagent_containers/food/snacks/rogue/bulgur_raw
	/// Whether water was added, making it ready to wash by hand.
	var/water_added = FALSE

/obj/item/reagent_containers/food/snacks/rogue/bulgur_raw/attackby(obj/item/attacking_item, mob/living/user, params)
	if(!water_added && istype(attacking_item, /obj/item/reagent_containers) && wet_for_kneading(attacking_item, user))
		name = "wet bulgur"
		color = "#d9d0cb"
		water_added = TRUE
		return TRUE
	return ..()

/obj/item/reagent_containers/food/snacks/rogue/bulgur_raw/attack_hand(mob/living/user)
	if(!water_added)
		return ..()
	playsound(src, 'modular/Neu_Food/sound/kneading_alt.ogg', 90, TRUE, -1)
	if(do_after(user, short_cooktime, target = src))
		add_sleep_experience(user, /datum/skill/craft/cooking, user.STAINT * 0.8)
		new /obj/item/reagent_containers/food/snacks/rogue/bulgur_wet(loc)
		qdel(src)

/*	..................   Grilled corn   ................... */
/obj/item/reagent_containers/food/snacks/rogue/grilledcorn
	/// Whether butter was spread on it.
	var/buttered = FALSE

/obj/item/reagent_containers/food/snacks/rogue/grilledcorn/attackby(obj/item/attacking_item, mob/living/user, params)
	if(buttered || !istype(attacking_item, /obj/item/reagent_containers/food/snacks/butterslice))
		return ..()
	if(apply_topping(attacking_item, user))
		buttered = TRUE
		name = "buttered grilled corn"
		desc += " Slathered with melting butter."
		add_overlay("butterforcorn")
	return TRUE

/*	..................   Griddles   ................... */
/obj/item/reagent_containers/food/snacks/rogue/griddle
	/// Icon state of the syrup poured on top, if any. Only one kind fits.
	var/syrup_state
	/// Whether butter was melted on top.
	var/buttered = FALSE

/obj/item/reagent_containers/food/snacks/rogue/griddle/attackby(obj/item/attacking_item, mob/living/user, params)
	var/topping_state
	if(istype(attacking_item, /obj/item/reagent_containers/food/snacks/chocolate/slice))
		topping_state = "griddle_chocolatesyrup"
	else if(istype(attacking_item, /obj/item/reagent_containers/food/snacks/rogue/honey))
		topping_state = "griddle_honeysyrup"
	else if(istype(attacking_item, /obj/item/reagent_containers/food/snacks/butterslice))
		topping_state = "griddle_butter"
	if(!topping_state)
		return ..()
	var/is_butter = (topping_state == "griddle_butter")
	if(is_butter ? buttered : syrup_state)
		to_chat(user, span_warning("Even the finest things in life can have too much."))
		return TRUE
	if(!apply_topping(attacking_item, user))
		return TRUE
	if(is_butter)
		buttered = TRUE
	else
		syrup_state = topping_state
	// Butter always sits on top of the syrup
	cut_overlays()
	if(syrup_state)
		add_overlay(syrup_state)
	if(buttered)
		add_overlay("griddle_butter")
	return TRUE

/obj/item/reagent_containers/food/snacks/rogue/griddle/On_Consume(mob/living/eater)
	. = ..()
	if(syrup_state)
		eater.apply_status_effect(/datum/status_effect/buff/sweet)

/*	..................   Griddlewiener   ................... */
/obj/item/reagent_containers/food/snacks/rogue/foodbase/griddlewiener_raw
	name = "raw griddlewiener"
	desc = "A wiener on a stick, wrapped in griddle dough. It needs to be deep-fried."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "griddlewiener_step2"
	deep_fried_type = /obj/item/reagent_containers/food/snacks/rogue/griddlewiener

/*	..................   Challah   ................... */
/obj/item/reagent_containers/food/snacks/rogue/challah/update_icon()
	. = ..()
	icon_state = slices_num >= 2 ? "challah[min(slices_num, 4)]" : "challah_slice"

/*	..................   Westleach tar   ................... */
/obj/item/reagent_containers/food/snacks/grown/tar_brick/update_icon()
	. = ..()
	icon_state = slices_num >= 2 ? "tar_brick[min(slices_num, 4)]" : "tar_slice"

/*	..................   Huskbuns and saigaitas   ................... */
/// Smothers a dish in cocaumole or drowsbane jam, switching to the matching sprite. Returns TRUE if the item was a fitting spread.
/obj/item/reagent_containers/food/snacks/rogue/proc/smother(obj/item/spread, mob/living/user, state_suffix)
	var/spread_name
	var/new_state
	if(istype(spread, /obj/item/reagent_containers/food/snacks/rogue/cocaumole))
		spread_name = "cocaumole"
		new_state = "cocaudo_[state_suffix]"
	else if(istype(spread, /obj/item/reagent_containers/food/snacks/rogue/drowsbanejam))
		spread_name = "drowsbane"
		new_state = "drowsbane_[state_suffix]"
	if(!spread_name)
		return FALSE
	if(icon_state != initial(icon_state))
		to_chat(user, span_warning("[src] is already smothered."))
		return TRUE
	if(apply_topping(spread, user))
		name = "[spread_name] smothered [name]"
		icon_state = new_state
	return TRUE

/obj/item/reagent_containers/food/snacks/rogue/huskbun/attackby(obj/item/attacking_item, mob/living/user, params)
	if(smother(attacking_item, user, "huskbun"))
		return TRUE
	return ..()

/obj/item/reagent_containers/food/snacks/rogue/saigaita_cooked/attackby(obj/item/attacking_item, mob/living/user, params)
	if(smother(attacking_item, user, "lilsaiga"))
		return TRUE
	return ..()

/*	..................   Sun-crackers   ................... */
/obj/item/reagent_containers/food/snacks/rogue/chippile
	slices_num = 5
	slice_batch = TRUE
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/chip

/obj/item/reagent_containers/food/snacks/rogue/chippile/cocaumole
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/chip_cocaumole

/obj/item/reagent_containers/food/snacks/rogue/chippile/drowsbane
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/chip_drowsbane

/*	..................   Salad   ................... */
/obj/item/reagent_containers/food/snacks/rogue/salad
	name = "salad"
	desc = "Cut fresh vegetables, loved by peasants and health-conscious nobles alike."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "bowl"
	bitesize = 5
	dropshrink = 0.8
	foodtype = VEGETABLES
	faretype = FARE_NEUTRAL
	portable = FALSE
	rotprocess = SHELFLIFE_LONG
	trash = /obj/item/reagent_containers/glass/bowl
	tastes = list("fresh cabbage" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)
	/// Whether something was already scattered over the greens.
	var/topped = FALSE

/obj/item/reagent_containers/food/snacks/rogue/salad/Initialize(mapload)
	. = ..()
	add_overlay("salad_base")

/obj/item/reagent_containers/food/snacks/rogue/salad/attackby(obj/item/attacking_item, mob/living/user, params)
	/// Toppings and the overlay each one adds.
	var/static/list/salad_toppings = list(
		/obj/item/reagent_containers/food/snacks/rogue/preserved/onion_fried = "onion_salad",
		/obj/item/reagent_containers/food/snacks/rogue/preserved/potato_fried = "potato_salad",
		/obj/item/reagent_containers/food/snacks/rogue/meat/steak/fried = "meat_salad",
		/obj/item/reagent_containers/food/snacks/grown/maize = "corn_salad",
		/obj/item/reagent_containers/food/snacks/rogue/grilledcorn = "corn_salad",
		/obj/item/reagent_containers/food/snacks/rogue/fruit/apple_sliced = "fruit_salad",
		/obj/item/reagent_containers/food/snacks/grown/fruit/tomato_sliced = "fruit_salad",
	)
	for(var/topping_type in salad_toppings)
		if(!istype(attacking_item, topping_type))
			continue
		if(topped)
			to_chat(user, span_warning("[src] is already topped."))
			return TRUE
		var/topping_name = attacking_item.name
		if(apply_topping(attacking_item, user))
			topped = TRUE
			name = "[name] with [topping_name]"
			add_overlay(salad_toppings[topping_type])
		return TRUE
	return ..()

/*	..................   Tarts and pies   ................... */
/obj/item/reagent_containers/food/snacks/rogue/raw_tart
	/// Icon state prefix of the filling overlay.
	var/overlay_state = "fill_tart"
	/// Colour of the glaze.
	var/glaze_color = "#ffffff"

/obj/item/reagent_containers/food/snacks/rogue/raw_tart/Initialize(mapload)
	. = ..()
	add_overlay("[overlay_state]3")
	var/mutable_appearance/glaze = mutable_appearance(icon, "tartuncooked_glaze")
	glaze.color = glaze_color
	add_overlay(glaze)

/obj/item/reagent_containers/food/snacks/rogue/foodbase/borowiki_pie_open
	name = "open borowiki pie"
	desc = "A pie bottom filled to the brim with borowiki. It still lacks a pie roof."
	icon = 'modular/Neu_Food/icons/raw/raw_pies.dmi'
	icon_state = "piebottom"
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/reagent_containers/food/snacks/rogue/foodbase/borowiki_pie_open/Initialize(mapload)
	. = ..()
	add_overlay("fill_pot3")

/obj/item/reagent_containers/food/snacks/rogue/raw_pie/borowiki
	icon = 'modular/Neu_Food/icons/raw/raw_pies.dmi'
	icon_state = "pieuncooked"
	w_class = WEIGHT_CLASS_NORMAL
	cooked_smell = /datum/pollutant/food/pot_pie

/*	..................   Solyanka   ................... */
/obj/item/reagent_containers/food/snacks/rogue/solyanka_fixings
	name = "solyanka fixings"
	desc = "Chopped dried meat, tomato, lemon, and cured ollies. Toss it in a pot of boiling water."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "mett_minced"
	color = "#e0a080"
	tastes = list("salty, sour meat" = 1)
	faretype = FARE_POOR
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)

/*	..................   Cocaudo   ................... */
/obj/item/natural/cocaudo
	name = "cocaudo"
	desc = "A strange and foreign vegetable that's near impossible to break into. A few solid blows ought to do it."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "cocaudo"
	dropshrink = 0
	throwforce = 15
	throw_range = 2
	force = 10
	resistance_flags = FIRE_PROOF
	obj_flags = CAN_BE_HIT
	w_class = WEIGHT_CLASS_NORMAL
	blade_dulling = DULLING_BASH
	max_integrity = 50
	destroy_sound = 'sound/foley/smash_rock.ogg'
	attacked_sound = 'sound/foley/hit_rock.ogg'

/obj/item/natural/cocaudo/deconstruct(disassembled)
	if(!disassembled)
		var/turf/drop_turf = get_turf(src)
		for(var/half in 1 to 2)
			new /obj/item/reagent_containers/food/snacks/rogue/veg/cocaudo_half(drop_turf)
	return ..()

/obj/item/reagent_containers/food/snacks/rogue/veg/cocaudo_half/attackby(obj/item/attacking_item, mob/living/user, params)
	if(!istype(attacking_item, /obj/item/kitchen/spoon))
		return ..()
	update_cooktime(user)
	playsound(src, 'sound/items/wood_sharpen.ogg', 100, TRUE, -1)
	to_chat(user, span_notice("Scooping out [src]..."))
	if(do_after(user, short_cooktime, target = src))
		var/turf/drop_turf = get_turf(src)
		new /obj/item/reagent_containers/glass/cup/cocaudo_husk(drop_turf)
		new /obj/item/seeds/cocaudo(drop_turf)
		new /obj/item/seeds/cocaudo(drop_turf)
		new /obj/item/reagent_containers/food/snacks/rogue/cocaumole(drop_turf)
		add_sleep_experience(user, /datum/skill/craft/cooking, user.STAINT * 0.5)
		qdel(src)
	return TRUE

/obj/item/reagent_containers/glass/cup/cocaudo_husk
	name = "cocaudo husk"
	desc = "A hollowed out half of a cocaudo. It holds liquid."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "cocaudo_empty"
	dropshrink = 1

/obj/item/trash/mangosteenshell
	name = "mangosteen shell"
	desc = "The thick, empty rind of a mangosteen."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "mangosteen_shell"

/*	..................   Herbs and spices   ................... */
/obj/item/reagent_containers/powder/herbs
	name = "herbs and spices"
	desc = "A bunch of crushed herbs and spices, mixed together to season meat."
	icon_state = "flour"
	gender = PLURAL
	volume = 1
	list_reagents = list(/datum/reagent/ash = 1)
	sellprice = 5
	color = "#afbfa3"

/*	..................   Drowsbane   ................... */
/datum/reagent/poison/drowsbane
	name = "drowsbane"
	description = "The searing essence of a small red mushroom. Dark elves should keep well away from it."
	reagent_state = LIQUID
	color = "#810e0e"
	taste_description = "each tastebud individually burning to a crisp"
	metabolization_rate = 0.1

/datum/reagent/poison/drowsbane/on_mob_life(mob/living/carbon/drinker)
	if(isdarkelf(drinker))
		drinker.adjustToxLoss(1)
		drinker.adjustOxyLoss(4)
	else if(volume > 5)
		drinker.adjustOxyLoss(1.5)
	if(prob(10))
		to_chat(drinker, span_warning("My tongue feels like it's on fire!"))
		if(volume > 5)
			drinker.blur_eyes(2)
			drinker.emote("cough")
	return ..()
