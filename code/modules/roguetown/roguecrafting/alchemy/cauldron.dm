
/datum/alch_brewer
	/// the person doing the boiling
	var/obj/machinery/owner
	var/list/ingredients = list()
	/// Maximum number of ingredient items allowed at once 2 for cauldron
	var/max_ingredients = 2
	/// Current brewing progress step (0 = idle, 1..3 = brewing ticks)
	var/brewing = 0
	/// The last human mob who interacted with or started brewing.
	var/mob/living/carbon/human/lastuser
	///High-tier and rainbow runes are basically the same thing—later on, we can split them so high-tier refers to level 2+ potions
	var/allow_rainbow = FALSE
	var/allow_high_tier = FALSE 
	///Multiplier experience gain.
	var/xp_multiplier = 2
	/// Whether this brewer belongs to the Great Alchemical Laboratory.
	var/is_lab = FALSE

/datum/alch_brewer/New(obj/machinery/owner, max_ingredients = 2, allow_rainbow = FALSE, allow_high_tier = FALSE, xp_multiplier = 2, is_lab = FALSE)
	src.owner = owner
	src.max_ingredients = max_ingredients
	src.allow_rainbow = allow_rainbow
	src.allow_high_tier = allow_high_tier
	src.xp_multiplier = xp_multiplier
	src.is_lab = is_lab

/datum/alch_brewer/Destroy()
	QDEL_LIST(ingredients)
	owner = null
	lastuser = null
	return ..()

/datum/alch_brewer/proc/get_current_base_type()
	var/datum/reagents/reagent_holder = owner?.reagents
	if(!reagent_holder)
		return null
	if(reagent_holder.has_reagent(/datum/reagent/water, 1))
		return /datum/reagent/water
	if(reagent_holder.has_reagent(/datum/reagent/consumable/ethanol/wine, 1))
		return /datum/reagent/consumable/ethanol/wine
	if(reagent_holder.has_reagent(/datum/reagent/consumable/milk, 1))
		return /datum/reagent/consumable/milk
	return null

/datum/alch_brewer/proc/get_base_key(base_path)
	switch(base_path)
		if(/datum/reagent/water)
			return "water"
		if(/datum/reagent/consumable/ethanol/wine)
			return "wine"
		if(/datum/reagent/consumable/milk)
			return "milk"
	return "none"

/datum/alch_brewer/proc/try_insert(obj/item/item, mob/user)
	if(!is_alchemical_ingredient(item))
		return FALSE
	if(length(ingredients) >= max_ingredients)
		var/full_msg = is_lab ? "All reaction slots on the laboratory are full!" : "Nothing else can fit."
		to_chat(user, span_warning(full_msg))
		return TRUE
	if(!isnull(locate(item.type) in ingredients))
		to_chat(user, span_warning("There is already a [item.name] in [owner]! That would ruin the mixture!"))
		return TRUE
	if(!user.transferItemToLoc(item, owner))
		to_chat(user, span_warning("[item] is stuck to your hand!"))
		return TRUE

	var/add_msg = is_lab ? "You place [item] into the laboratory reaction chamber." : "I add [item] to [owner]."
	to_chat(user, span_info(add_msg))
	ingredients += item
	brewing = 0
	lastuser = user
	playsound(owner, "bubbles", 100, TRUE)
	owner.update_icon()
	SStgui.update_uis(owner)
	return TRUE

/datum/alch_brewer/proc/find_recipe(list/cauldron_runes, rainbow_tier, cur_base, check_base = TRUE)
	var/want_rainbow = (rainbow_tier > 0)
	if(want_rainbow && !allow_rainbow)
		return null

	for(var/datum/alch_cauldron_recipe/recipe in GLOB.alch_cauldron_recipes)
		if(!recipe.name)
			continue
		var/rec_rainbow = recipe.requires_rainbow ? TRUE : FALSE
		if(rec_rainbow != want_rainbow)
			continue
		if(check_base && recipe.required_base != cur_base)
			continue

		var/list/req = recipe.required_runes
		var/req_red = req[ALCH_RUNE_RED] || 0
		var/req_green = req[ALCH_RUNE_GREEN] || 0
		var/req_blue = req[ALCH_RUNE_BLUE] || 0

		if(!allow_high_tier && (req_red > 3 || req_green > 3 || req_blue > 3))
			continue

		if(cauldron_runes[ALCH_RUNE_RED] == req_red && \
		   cauldron_runes[ALCH_RUNE_GREEN] == req_green && \
		   cauldron_runes[ALCH_RUNE_BLUE] == req_blue)
			return recipe

	return null

/datum/alch_brewer/proc/process_brewing(is_lit)
	if(!is_lit || !length(ingredients))
		return

	var/datum/reagents/reagents = owner.reagents
	var/cur_base = get_current_base_type()
	var/base_amt = cur_base ? reagents.get_reagent_amount(cur_base) : 0

	if(brewing > 0 && brewing < 3)
		if(base_amt >= 60)
			brewing++
			if(prob(30))
				playsound(owner, "bubbles", 100, FALSE)
			owner.update_icon()
			SStgui.update_uis(owner)
		else
			brewing = 0
			owner.update_icon()
			SStgui.update_uis(owner)
		return

	if(brewing < 3)
		return

	if(!lastuser)
		brewing = 0
		owner.update_icon()
		SStgui.update_uis(owner)
		return

	var/list/cauldron_runes = list(
		ALCH_RUNE_RED   = 0,
		ALCH_RUNE_GREEN = 0,
		ALCH_RUNE_BLUE  = 0
	)
	var/rainbow_tier = 0

	for(var/obj/item/ingredient in ingredients)
		for(var/rune_type in ingredient.runes)
			if(rune_type == ALCH_RUNE_RAINBOW)
				rainbow_tier = max(rainbow_tier, ingredient.runes[rune_type])
			else if(rune_type in cauldron_runes)
				cauldron_runes[rune_type] += ingredient.runes[rune_type]

	if(rainbow_tier > 0 && !allow_rainbow)
		brewing = 0
		owner.visible_message(span_warning("A normal cauldron cannot contain prismatic essences! Use the Great Alchemical Laboratory."))
		playsound(owner, 'sound/misc/smelter_fin.ogg', 30, FALSE)
		owner.update_icon()
		SStgui.update_uis(owner)
		return

	var/amt2raise = lastuser.STAINT * xp_multiplier
	var/datum/alch_cauldron_recipe/found_recipe = find_recipe(cauldron_runes, rainbow_tier, cur_base, TRUE)

	if(!found_recipe)
		brewing = 0
		owner.visible_message(span_info("The ingredients fail to meld together, the essences clash..."))
		playsound(owner, 'sound/misc/smelter_fin.ogg', 30, FALSE)
		owner.update_icon()
		SStgui.update_uis(owner)
		return

	var/list/req = found_recipe.required_runes
	var/is_high_tier = (req[ALCH_RUNE_RED] > 3 || req[ALCH_RUNE_GREEN] > 3 || req[ALCH_RUNE_BLUE] > 3 || found_recipe.requires_rainbow)
	if(is_high_tier && !allow_high_tier)
		brewing = 0
		owner.visible_message(span_warning("This recipe is too complex for [owner]! Use the Great Alchemical Laboratory."))
		playsound(owner, 'sound/misc/smelter_fin.ogg', 30, FALSE)
		owner.update_icon()
		SStgui.update_uis(owner)
		return

	if(found_recipe.skill_required > lastuser.get_skill_level(/datum/skill/craft/alchemy))
		brewing = 0
		owner.visible_message(span_warning("The ingredients curdle into a disgusting mess! A more skilled alchemist is needed."))
		reagents.clear_reagents()
		reagents.add_reagent(/datum/reagent/yuck, 60)
		QDEL_LIST(ingredients)
		lastuser.adjust_experience(/datum/skill/craft/alchemy, amt2raise, FALSE)
		owner.update_icon()
		SStgui.update_uis(owner)
		return

	QDEL_LIST(ingredients)
	reagents.clear_reagents()

	if(length(found_recipe.output_reagents))
		reagents.add_reagent_list(found_recipe.output_reagents)

	if(rainbow_tier > 0)
		for(var/reag_path in found_recipe.output_reagents)
			var/datum/reagent/medicine/mythic/mythic_reagent = reagents.get_reagent(reag_path)
			if(istype(mythic_reagent))
				mythic_reagent.potency_tier = rainbow_tier
				if(!islist(mythic_reagent.data))
					mythic_reagent.data = list()
				mythic_reagent.data["potency_tier"] = rainbow_tier
		owner.visible_message(span_userdanger("The laboratory is illuminated by a prismatic glow! Created [found_recipe.name] (Rank [rainbow_tier])!"))
	else
		owner.visible_message(span_info("[owner] finishes brewing with a glorious aroma!"))
		playsound(owner, "bubbles", 100, TRUE)
		playsound(owner, 'sound/misc/smelter_fin.ogg', 35, FALSE)

	if(length(found_recipe.output_items))
		for(var/itempath in found_recipe.output_items)
			new itempath(get_turf(owner))

	lastuser.adjust_experience(/datum/skill/craft/alchemy, amt2raise, FALSE)
	brewing = 0
	owner.update_icon()
	SStgui.update_uis(owner)

/datum/alch_brewer/proc/build_ui_data(mob/user, is_lit)
	var/list/data = list()
	var/datum/reagents/reagents = owner.reagents

	data["on"] = is_lit ? TRUE : FALSE
	data["brewing"] = brewing

	var/cur_base_type = get_current_base_type()
	var/base_amount = cur_base_type ? reagents.get_reagent_amount(cur_base_type) : 0
	data["base_type"] = get_base_key(cur_base_type)
	data["base_amount"] = base_amount ? round(base_amount, 0.1) : 0
	data["base_need"] = 60

	var/list/ing_data = list()
	var/list/sum_runes = list("red" = 0, "green" = 0, "blue" = 0, "rainbow" = 0)
	var/list/ui_check_runes = list(ALCH_RUNE_RED = 0, ALCH_RUNE_GREEN = 0, ALCH_RUNE_BLUE = 0)

	for(var/obj/item/ingredient in ingredients)
		var/list/item_runes = list(
			"red"     = ingredient.runes[ALCH_RUNE_RED] || 0,
			"green"   = ingredient.runes[ALCH_RUNE_GREEN] || 0,
			"blue"    = ingredient.runes[ALCH_RUNE_BLUE] || 0,
			"rainbow" = ingredient.runes[ALCH_RUNE_RAINBOW] || 0
		)
		sum_runes["red"] += item_runes["red"]
		sum_runes["green"] += item_runes["green"]
		sum_runes["blue"] += item_runes["blue"]
		sum_runes["rainbow"] += item_runes["rainbow"]

		ui_check_runes[ALCH_RUNE_RED] += item_runes["red"]
		ui_check_runes[ALCH_RUNE_GREEN] += item_runes["green"]
		ui_check_runes[ALCH_RUNE_BLUE] += item_runes["blue"]

		ing_data += list(list(
			"name" = ingredient.name,
			"ref" = REF(ingredient),
			"runes" = item_runes,
			"icon" = "[ingredient.icon]",
			"icon_state" = ingredient.icon_state
		))

	data["ingredients"] = ing_data
	data["total_runes"] = sum_runes

	var/datum/alch_cauldron_recipe/matched = null
	if(cur_base_type)
		matched = find_recipe(ui_check_runes, sum_runes["rainbow"], cur_base_type, TRUE)
	if(!matched)
		matched = find_recipe(ui_check_runes, sum_runes["rainbow"], cur_base_type, FALSE)

	data["matched_recipe"] = matched ? matched.name : null
	data["matched_base"] = matched ? get_base_key(matched.required_base) : null

	var/alch_skill = user.get_skill_level(/datum/skill/craft/alchemy)
	var/list/book_recipes = list()
	for(var/datum/alch_cauldron_recipe/recipe in GLOB.alch_cauldron_recipes)
		if(!recipe.name)
			continue
		var/list/req = recipe.required_runes
		var/is_high_tier = (req[ALCH_RUNE_RED] > 3 || req[ALCH_RUNE_GREEN] > 3 || req[ALCH_RUNE_BLUE] > 3 || recipe.requires_rainbow)
		if((!allow_high_tier && is_high_tier) || (!allow_rainbow && recipe.requires_rainbow))
			continue

		book_recipes += list(list(
			"name" = recipe.name,
			"skill" = SSskills.level_names_plain[recipe.skill_required],
			"skill_met" = (alch_skill >= recipe.skill_required),
			"base" = get_base_key(recipe.required_base),
			"high_tier" = is_high_tier,
			"requires_rainbow" = recipe.requires_rainbow ? TRUE : FALSE,
			"runes" = list(
				"red"   = req[ALCH_RUNE_RED] || 0,
				"green" = req[ALCH_RUNE_GREEN] || 0,
				"blue"  = req[ALCH_RUNE_BLUE] || 0
			)
		))

	data["recipes"] = book_recipes

	var/obj/item/held = user.get_active_held_item()
	data["user_has_ingredient_in_hand"] = (held && length(held.runes) > 0)

	return data

/datum/alch_brewer/proc/handle_ui_act(action, list/params, mob/user, is_lit)
	switch(action)
		if("insert_item")
			var/obj/item/held_item = user.get_active_held_item()
			if(!is_alchemical_ingredient(held_item))
				to_chat(user, span_warning("You don't have an alchemical ingredient in your active hand!"))
				return TRUE
			try_insert(held_item, user)
			return TRUE

		if("remove_item")
			var/target_ref = params["ref"]
			var/obj/item/found = null
			for(var/obj/item/ingredient in ingredients)
				if(REF(ingredient) == target_ref)
					found = ingredient
					break
			if(found)
				ingredients -= found
				if(!user.put_in_hands(found))
					found.forceMove(get_turf(user))
					to_chat(user, span_notice("Your hands are full, [found.name] falls to the floor."))
				else
					to_chat(user, span_notice("You take [found.name] out of [owner]."))
				brewing = 0
				owner.update_icon()
			return TRUE

		if("brew")
			if(brewing > 0)
				return TRUE
			if(!length(ingredients))
				to_chat(user, span_warning("You need at least 1 ingredient to start brewing!"))
				return TRUE
			if(!is_lit)
				var/off_msg = is_lab ? "Laboratory heaters are turned off." : "The fire is extinguished!"
				to_chat(user, span_warning(off_msg))
				return TRUE

			var/cur_base = get_current_base_type()
			if(!cur_base || owner.reagents.get_reagent_amount(cur_base) < 60)
				to_chat(user, span_warning("You need at least 60 oz of a liquid base (Water, Wine, or Milk)!"))
				return TRUE

			lastuser = user
			brewing = 1
			playsound(owner, "bubbles", 100, TRUE)
			to_chat(user, span_info("You begin the distillation process..."))
			owner.update_icon()
			SStgui.update_uis(owner)
			return TRUE

	return FALSE

/obj/machinery/light/rogue/cauldron
	name = "cauldron"
	desc = "Bubble, Bubble, toil and trouble. A great iron cauldron for brewing potions."
	icon = 'icons/roguetown/misc/alchemy.dmi'
	icon_state = "cauldron1"
	base_state = "cauldron"
	density = TRUE
	opacity = FALSE
	anchored = TRUE
	max_integrity = 300
	/// Maximum number of ingredient slots supported by this cauldron 2.
	var/maxingredients = 2
	/// volume of liquid needed for brewing
	var/waterneed = 90
	/// Shared brewing controller handling recipes and distillation state.
	var/datum/alch_brewer/brewer
	fueluse = 20 MINUTES
	crossfire = FALSE

/obj/machinery/light/rogue/cauldron/Initialize(mapload)
	create_reagents(500, DRAINABLE | AMOUNT_VISIBLE | REFILLABLE)
	brewer = new(src, maxingredients, FALSE, FALSE, 2, FALSE)
	. = ..()

/obj/machinery/light/rogue/cauldron/Destroy()
	QDEL_NULL(brewer)
	chem_splash(loc, 2, list(reagents))
	return ..()

/obj/machinery/light/rogue/cauldron/on_reagent_change(changetype)
	. = ..()
	update_icon()

/obj/machinery/light/rogue/cauldron/update_icon()
	..()
	cut_overlays()
	if(reagents.total_volume > 0)
		var/state = (brewer && brewer.brewing > 0) ? "cauldron_boiling" : "cauldron_full"
		var/mutable_appearance/filling = mutable_appearance(icon, state)
		filling.color = mix_color_from_reagents(reagents.reagent_list)
		filling.alpha = mix_alpha_from_reagents(reagents.reagent_list)
		add_overlay(filling)

/obj/machinery/light/rogue/cauldron/ui_assets(mob/user)
	return list(
		get_asset_datum(/datum/asset/simple/alchemy_ui)
	)

/obj/machinery/light/rogue/cauldron/burn_out()
	if(brewer)
		brewer.brewing = 0
	..()
	update_icon()

/obj/machinery/light/rogue/cauldron/process()
	..()
	brewer?.process_brewing(on)

/obj/machinery/light/rogue/cauldron/attackby(obj/item/item, mob/user, params)
	if(istype(item) && brewer?.try_insert(item, user))
		return TRUE
	return ..()

/obj/machinery/light/rogue/cauldron/attack_hand(mob/user, params)
	ui_interact(user)

/obj/machinery/light/rogue/cauldron/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AlchemyCauldron", "Alchemical laboratory")
		ui.open()

/obj/machinery/light/rogue/cauldron/ui_data(mob/user)
	return brewer.build_ui_data(user, on)

/obj/machinery/light/rogue/cauldron/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return TRUE

	if(brewer.handle_ui_act(action, params, usr, on))
		return TRUE

	if(action == "toggle_fire")
		if(on)
			burn_out()
			to_chat(usr, span_notice("You extinguish the fire under the cauldron.."))
		else
			on = TRUE
			update_icon()
			to_chat(usr, span_notice("You are stoking the flames under the cauldron."))
		return TRUE

/obj/machinery/light/rogue/cauldron/onkick(mob/user)
	if(length(brewer?.ingredients))
		for(var/obj/item/in_cauldron in brewer.ingredients)
			brewer.ingredients -= in_cauldron
			in_cauldron.forceMove(get_turf(user))
		brewer.brewing = 0
	if(reagents)
		chem_splash(loc, 2, list(reagents))
		if(HAS_TRAIT(user, TRAIT_LAMIAN_TAIL))
			user.visible_message("<span class='info'>[user] tailslams [src] over, spilling it's contents!</span>")
		else
			user.visible_message("<span class='info'>[user] kicks [src], spilling it's contents!</span>")
	playsound(src, 'sound/items/beartrap2.ogg', 100, FALSE)
	update_icon()
	return ..()

/obj/machinery/light/rogue/cauldron/folding
	name = "folding cauldron"
	desc = "Bubble, Bubble, toil and trouble. A great protable bronze cauldron for brewing potions."
	icon = 'icons/roguetown/misc/gadgets.dmi'
	icon_state = "FoldingCauldronDeployed1"
	base_state = "FoldingCauldronDeployed"
	maxingredients = 3
	waterneed = 60
	fueluse = 2 MINUTES

/obj/machinery/light/rogue/cauldron/folding/examine()
	. = ..()
	. += span_blue("Right-Click to fold the cauldron. Empty it first.")

/obj/machinery/light/rogue/cauldron/folding/attack_right(mob/user)
	if(do_after(user, 5 SECONDS, target = src))
		user.visible_message(span_notice("[user] folds [src]."), span_notice("You fold [src]."))
		new /obj/item/folding_table_stored/alchcauldron(drop_location())
		qdel(src)
		return ..()
	return

/obj/machinery/light/rogue/cauldron/folding/Initialize(mapload)
	. = ..()
	burn_out()
	create_reagents(60, DRAINABLE | AMOUNT_VISIBLE | REFILLABLE)
	update_icon()

/proc/is_alchemical_ingredient(obj/item/item)
	if(!istype(item))
		return FALSE
	if(length(item.runes))
		return TRUE
	if(istype(item, /obj/item/reagent_containers/food/snacks))
		var/obj/item/reagent_containers/food/snacks/snack = item
		return length(snack.runes) > 0
	return FALSE
