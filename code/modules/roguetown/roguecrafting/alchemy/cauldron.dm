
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
	var/obj/item/stabilizer = null
	/// Weak string REF of the ingredient whose rune color is currently suppressed.
	var/suppressed_ingredient_ref = null
	var/suppressed_rune_color = null

/datum/alch_brewer/New(obj/machinery/owner, max_ingredients = 2, allow_rainbow = FALSE, allow_high_tier = FALSE, xp_multiplier = 2, is_lab = FALSE)
	src.owner = owner
	src.max_ingredients = max_ingredients
	src.allow_rainbow = allow_rainbow
	src.allow_high_tier = allow_high_tier
	src.xp_multiplier = xp_multiplier
	src.is_lab = is_lab

/datum/alch_brewer/Destroy()
	QDEL_LIST(ingredients)
	QDEL_NULL(stabilizer)
	suppressed_ingredient_ref = null
	suppressed_rune_color = null
	owner = null
	lastuser = null
	return ..()

/// Returns the reagent path of the primary liquid present in the owner, or null.
/datum/alch_brewer/proc/get_current_base_type()
	var/datum/reagents/reagent_holder = owner?.reagents
	if(!reagent_holder || !length(reagent_holder.reagent_list))
		return null
	var/datum/reagent/master = reagent_holder.get_master_reagent()
	if(!master || master.volume < 1)
		return null
	return master.type

/// Converts a liquid base reagent path into its UI key string
/datum/alch_brewer/proc/get_base_key(base_path)
	if(!base_path)
		return "none"
	switch(base_path)
		if(/datum/reagent/water)
			return "water"
		if(/datum/reagent/consumable/ethanol/wine)
			return "wine"
		if(/datum/reagent/consumable/milk)
			return "milk"
	return "[base_path]"

/// Returns display metadata for a reagent path used as a brewing base.
/datum/alch_brewer/proc/get_reagent_ui_info(reagent_path)
	if(!reagent_path)
		return list("name" = "Empty", "color" = "#575249", "icon" = "flask")
	switch(reagent_path)
		if(/datum/reagent/water)
			return list("name" = "Water", "color" = "#527494", "icon" = "tint")
		if(/datum/reagent/consumable/ethanol/wine)
			return list("name" = "Wine", "color" = "#6b2222", "icon" = "wine-glass-alt")
		if(/datum/reagent/consumable/milk)
			return list("name" = "Milk", "color" = "#a8a499", "icon" = "mug-hot")
	var/datum/reagent/reagent_type = reagent_path
	var/datum/reagent/proto = GLOB.chemical_reagents_list ? GLOB.chemical_reagents_list[reagent_path] : null
	return list(
		"name" = proto ? proto.name : initial(reagent_type.name),
		"color" = (proto ? proto.color : initial(reagent_type.color)) || "#527494",
		"icon" = "flask"
	)

/// Calculates the effective rune totals and max rainbow tier across slotted ingredients, accounting for stabilizer suppression.
/datum/alch_brewer/proc/get_effective_runes()
	var/list/runes = list(
		ALCH_RUNE_RED     = 0,
		ALCH_RUNE_GREEN   = 0,
		ALCH_RUNE_BLUE    = 0,
		ALCH_RUNE_RAINBOW = 0
	)
	for(var/obj/item/ingredient in ingredients)
		var/is_suppressed_item = (stabilizer && REF(ingredient) == suppressed_ingredient_ref)
		for(var/rune_type in ingredient.runes)
			if(rune_type == ALCH_RUNE_RAINBOW)
				runes[ALCH_RUNE_RAINBOW] = max(runes[ALCH_RUNE_RAINBOW], ingredient.runes[rune_type])
			else if(rune_type in runes)
				if(is_suppressed_item && rune_type == suppressed_rune_color)
					continue
				runes[rune_type] += ingredient.runes[rune_type]
	return runes

/// Converts a rune constant to its TGUI key.
/datum/alch_brewer/proc/get_rune_ui_key(rune_const)
	switch(rune_const)
		if(ALCH_RUNE_RED)
			return "red"
		if(ALCH_RUNE_GREEN)
			return "green"
		if(ALCH_RUNE_BLUE)
			return "blue"
	return null

/// Converts a TGUI rune color key to its DM rune constant.
/datum/alch_brewer/proc/get_rune_const(ui_key)
	switch(ui_key)
		if("red")
			return ALCH_RUNE_RED
		if("green")
			return ALCH_RUNE_GREEN
		if("blue")
			return ALCH_RUNE_BLUE
	return null

/// Inserts an alchemical stabilizer item into stabilizer slot.
/datum/alch_brewer/proc/try_insert_stabilizer(obj/item/item, mob/user)
	if(!is_alchemical_stabilizer(item))
		return FALSE
	if(brewing > 0)
		to_chat(user, span_warning("Cannot modify the stabilizer while brewing!"))
		return TRUE
	if(stabilizer)
		to_chat(user, span_warning("There is already a stabilizer installed!"))
		return TRUE
	if(!user.transferItemToLoc(item, owner))
		to_chat(user, span_warning("[item] is stuck to your hand!"))
		return TRUE

	stabilizer = item
	suppressed_ingredient_ref = null
	suppressed_rune_color = null
	to_chat(user, span_info("You place [item] into the stabilizer slot."))
	owner.update_icon()
	SStgui.update_uis(owner)
	return TRUE

/datum/alch_brewer/proc/try_insert(obj/item/item, mob/user)
	if(is_alchemical_stabilizer(item))
		return try_insert_stabilizer(item, user)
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

/// Searches GLOB.alch_cauldron_recipes for a recipe matching the provided runes, rainbow tier, and optional liquid.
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

/// Advances active distillation ticks and completes or spoils the potion once brewing reaches stage 3.
/datum/alch_brewer/proc/process_brewing(is_lit)
	if(!is_lit || !length(ingredients))
		return

	var/datum/reagents/reagents = owner.reagents
	var/cur_base = get_current_base_type()
	var/base_amt = cur_base ? reagents.get_reagent_amount(cur_base) : 0

	var/list/cauldron_runes = get_effective_runes()
	var/rainbow_tier = cauldron_runes[ALCH_RUNE_RAINBOW]
	var/datum/alch_cauldron_recipe/found_recipe = cur_base ? find_recipe(cauldron_runes, rainbow_tier, cur_base, TRUE) : null
	var/needed_amt = found_recipe ? found_recipe.required_base_amount : 60

	if(brewing > 0 && brewing < 3)
		if(base_amt >= needed_amt)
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

	if(rainbow_tier > 0 && !allow_rainbow)
		brewing = 0
		owner.visible_message(span_warning("A normal cauldron cannot contain prismatic essences! Use the Great Alchemical Laboratory."))
		playsound(owner, 'sound/misc/smelter_fin.ogg', 30, FALSE)
		owner.update_icon()
		SStgui.update_uis(owner)
		return

	var/amt2raise = lastuser.STAINT * xp_multiplier

	if(!found_recipe)
		brewing = 0
		owner.visible_message(span_info("The ingredients fail to meld together, the essences clash..."))
		playsound(owner, 'sound/misc/smelter_fin.ogg', 30, FALSE)
		owner.update_icon()
		SStgui.update_uis(owner)
		return

	if(base_amt < needed_amt)
		brewing = 0
		owner.visible_message(span_warning("There is not enough liquid base in [owner] to complete the distillation!"))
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
		QDEL_NULL(stabilizer)
		suppressed_ingredient_ref = null
		suppressed_rune_color = null
		lastuser.adjust_experience(/datum/skill/craft/alchemy, amt2raise, FALSE)
		owner.update_icon()
		SStgui.update_uis(owner)
		return

	QDEL_LIST(ingredients)
	QDEL_NULL(stabilizer)
	suppressed_ingredient_ref = null
	suppressed_rune_color = null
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
	var/list/cur_base_info = get_reagent_ui_info(cur_base_type)
	data["base_type"] = get_base_key(cur_base_type)
	data["base_name"] = cur_base_info["name"]
	data["base_color"] = cur_base_info["color"]
	data["base_icon"] = cur_base_info["icon"]
	data["base_amount"] = base_amount ? round(base_amount, 0.1) : 0

	var/list/ing_data = list()
	var/list/ui_check_runes = get_effective_runes()
	var/list/sum_runes = list(
		"red"     = ui_check_runes[ALCH_RUNE_RED],
		"green"   = ui_check_runes[ALCH_RUNE_GREEN],
		"blue"    = ui_check_runes[ALCH_RUNE_BLUE],
		"rainbow" = ui_check_runes[ALCH_RUNE_RAINBOW]
	)

	for(var/obj/item/ingredient in ingredients)
		var/list/item_runes = list(
			"red"     = ingredient.runes[ALCH_RUNE_RED] || 0,
			"green"   = ingredient.runes[ALCH_RUNE_GREEN] || 0,
			"blue"    = ingredient.runes[ALCH_RUNE_BLUE] || 0,
			"rainbow" = ingredient.runes[ALCH_RUNE_RAINBOW] || 0
		)
		ing_data += list(list(
			"name" = ingredient.name,
			"ref" = REF(ingredient),
			"runes" = item_runes,
			"icon" = "[ingredient.icon]",
			"icon_state" = ingredient.icon_state
		))

	data["ingredients"] = ing_data
	data["total_runes"] = sum_runes
	data["stabilizer"] = stabilizer ? list(
		"name" = stabilizer.name,
		"icon" = "[stabilizer.icon]",
		"icon_state" = stabilizer.icon_state
	) : null
	data["suppressed_ref"] = stabilizer ? suppressed_ingredient_ref : null
	data["suppressed_color"] = stabilizer ? get_rune_ui_key(suppressed_rune_color) : null

	var/datum/alch_cauldron_recipe/matched = null
	if(cur_base_type)
		matched = find_recipe(ui_check_runes, sum_runes["rainbow"], cur_base_type, TRUE)
	if(!matched)
		matched = find_recipe(ui_check_runes, sum_runes["rainbow"], cur_base_type, FALSE)

	var/list/matched_base_info = matched ? get_reagent_ui_info(matched.required_base) : null
	data["matched_recipe"] = matched ? matched.name : null
	data["matched_base"] = matched ? get_base_key(matched.required_base) : null
	data["matched_base_name"] = matched_base_info ? matched_base_info["name"] : null
	data["base_need"] = matched ? matched.required_base_amount : 60

	var/alch_skill = user.get_skill_level(/datum/skill/craft/alchemy)
	var/list/book_recipes = list()
	for(var/datum/alch_cauldron_recipe/recipe in GLOB.alch_cauldron_recipes)
		if(!recipe.name)
			continue
		var/list/req = recipe.required_runes
		var/is_high_tier = (req[ALCH_RUNE_RED] > 3 || req[ALCH_RUNE_GREEN] > 3 || req[ALCH_RUNE_BLUE] > 3 || recipe.requires_rainbow)
		if((!allow_high_tier && is_high_tier) || (!allow_rainbow && recipe.requires_rainbow))
			continue

		var/list/rec_base_info = get_reagent_ui_info(recipe.required_base)
		book_recipes += list(list(
			"name" = recipe.name,
			"skill" = SSskills.level_names_plain[recipe.skill_required],
			"skill_met" = (alch_skill >= recipe.skill_required),
			"base" = get_base_key(recipe.required_base),
			"base_name" = rec_base_info["name"],
			"base_color" = rec_base_info["color"],
			"base_icon" = rec_base_info["icon"],
			"base_need" = recipe.required_base_amount,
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
	data["user_has_stabilizer_in_hand"] = is_alchemical_stabilizer(held)

	return data

/// Handles shared TGUI actions and returns TRUE if handled.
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
			if(brewing > 0)
				return TRUE
			var/target_ref = params["ref"]
			var/obj/item/found = null
			for(var/obj/item/ingredient in ingredients)
				if(REF(ingredient) == target_ref)
					found = ingredient
					break
			if(found)
				ingredients -= found
				if(suppressed_ingredient_ref == target_ref)
					suppressed_ingredient_ref = null
					suppressed_rune_color = null
				if(!user.put_in_hands(found))
					found.forceMove(get_turf(user))
					to_chat(user, span_notice("Your hands are full, [found.name] falls to the floor."))
				else
					to_chat(user, span_notice("You take [found.name] out of [owner]."))
				brewing = 0
				owner.update_icon()
			return TRUE

		if("insert_stabilizer")
			var/obj/item/held_item = user.get_active_held_item()
			if(!is_alchemical_stabilizer(held_item))
				to_chat(user, span_warning("You don't have an alchemical stabilizer in your active hand!"))
				return TRUE
			try_insert_stabilizer(held_item, user)
			return TRUE

		if("remove_stabilizer")
			if(brewing > 0 || !stabilizer)
				return TRUE
			if(!user.put_in_hands(stabilizer))
				stabilizer.forceMove(get_turf(user))
				to_chat(user, span_notice("Your hands are full, [stabilizer.name] falls to the floor."))
			else
				to_chat(user, span_notice("You remove [stabilizer.name] from [owner]."))
			stabilizer = null
			suppressed_ingredient_ref = null
			suppressed_rune_color = null
			owner.update_icon()
			return TRUE

		if("toggle_suppress_rune")
			if(brewing > 0 || !stabilizer)
				return TRUE
			var/target_ref = params["ref"]
			var/rune_const = get_rune_const(params["color"])
			if(!target_ref || !rune_const)
				return TRUE

			var/obj/item/target_item = null
			for(var/obj/item/ingredient in ingredients)
				if(REF(ingredient) == target_ref)
					target_item = ingredient
					break

			if(!target_item || !target_item.runes[rune_const])
				return TRUE

			if(suppressed_ingredient_ref == target_ref && suppressed_rune_color == rune_const)
				suppressed_ingredient_ref = null
				suppressed_rune_color = null
			else
				suppressed_ingredient_ref = target_ref
				suppressed_rune_color = rune_const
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
			var/list/eff_runes = get_effective_runes()
			var/datum/alch_cauldron_recipe/matched = cur_base ? find_recipe(eff_runes, eff_runes[ALCH_RUNE_RAINBOW], cur_base, TRUE) : null
			var/needed_amt = matched ? matched.required_base_amount : 60
			if(!cur_base || owner.reagents.get_reagent_amount(cur_base) < needed_amt)
				var/list/base_info = get_reagent_ui_info(matched ? matched.required_base : cur_base)
				var/base_label = matched ? base_info["name"] : "a liquid base"
				to_chat(user, span_warning("You need at least [needed_amt] oz of [base_label]!"))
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
	/// Maximum number of ingredient slots supported by this cauldron.
	var/maxingredients = 2
	/// Target volume of liquid base displayed for legacy compatibility.
	var/waterneed = 90
	/// Shared brewing controller handling recipes and distillation state.
	var/datum/alch_brewer/brewer
	var/datum/weakref/lastuser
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
	if(brewer)
		if(length(brewer.ingredients))
			for(var/obj/item/in_cauldron in brewer.ingredients)
				brewer.ingredients -= in_cauldron
				in_cauldron.forceMove(get_turf(user))
		if(brewer.stabilizer)
			brewer.stabilizer.forceMove(get_turf(user))
			brewer.stabilizer = null
		brewer.suppressed_ingredient_ref = null
		brewer.suppressed_rune_color = null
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

/// Returns TRUE if the item has alchemical runes and can be used as a brewing ingredient.
/proc/is_alchemical_ingredient(obj/item/item)
	if(!istype(item))
		return FALSE
	if(length(item.runes))
		return TRUE
	if(istype(item, /obj/item/reagent_containers/food/snacks))
		var/obj/item/reagent_containers/food/snacks/snack = item
		return length(snack.runes) > 0
	return FALSE
