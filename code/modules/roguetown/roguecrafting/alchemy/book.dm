/// Round-cached list of solved concrete potion recipes for the Alchemist's Compendium.
GLOBAL_LIST_EMPTY(alch_book_recipes)
/// Round-cached list of all alchemical ingredients and their generated rune profiles.
GLOBAL_LIST_EMPTY(alch_book_ingredients)

/// Alchemical compendium that dynamically computes and displays concrete ingredient combinations and ingredient rune profiles for the current round.
/obj/item/book/rogue/alchemy
	name = "Alchemist's Compendium"
	desc = "A leather-bound tome whose ink shifts each dawn to reveal the hidden alchemical affinities of herbs, meats, and dusts."
	icon_state = "book5_0"
	base_icon_state = "book5"
	title = "Alchemist's Compendium"
	category = "Reference"

/obj/item/book/rogue/alchemy/attack_self(mob/user)
	if(!open)
		attack_right(user)
		return
	read(user)
	user.update_inv_hands()

/obj/item/book/rogue/alchemy/attack_right(mob/user)
	. = ..()
	if(!open)
		SStgui.close_uis(src)

/obj/item/book/rogue/alchemy/read(mob/user)
	if(!open)
		to_chat(user, span_info("Open me first."))
		return FALSE
	if(is_blind(user))
		to_chat(user, span_warning("I am too blind to read this."))
		return FALSE
	if(!in_range(user, src) && !isobserver(user))
		return FALSE
	ui_interact(user)
	return TRUE

/obj/item/book/rogue/alchemy/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AlchemyBook", name)
		ui.open()

/obj/item/book/rogue/alchemy/ui_assets(mob/user)
	return list(
		get_asset_datum(/datum/asset/simple/alchemy_ui)
	)

/obj/item/book/rogue/alchemy/ui_data(mob/user)
	var/list/data = list()
	var/list/cached_book = get_alch_book_recipes()
	var/alch_skill = user.get_skill_level(/datum/skill/craft/alchemy)
	var/list/formatted_recipes = list()

	for(var/list/entry in cached_book)
		var/list/copy_entry = entry.Copy()
		copy_entry["skill_met"] = (alch_skill >= entry["skill_level"])
		formatted_recipes += list(copy_entry)

	data["recipes"] = formatted_recipes
	data["ingredients_wiki"] = get_alch_book_ingredients()
	return data

/// Returns the round-cached encyclopedia list of all alchemical ingredients and their generated runes.
/proc/get_alch_book_ingredients()
	if(length(GLOB.alch_book_ingredients))
		return GLOB.alch_book_ingredients

	var/list/round_runes = GLOB.alch_round_runes
	if(!length(round_runes))
		return list()

	var/list/tier_entries = list(
		"easy" = GLOB.alch_tier_easy,
		"medium" = GLOB.alch_tier_medium,
		"complex" = GLOB.alch_tier_complex
	)
	var/list/seen_items = list()
	var/list/compiled_wiki = list()

	for(var/tier_key in tier_entries)
		var/list/pool = tier_entries[tier_key]
		for(var/item_type in pool)
			if(seen_items[item_type])
				continue
			var/list/item_runes = round_runes[item_type]
			if(!length(item_runes))
				continue

			seen_items[item_type] = TRUE
			var/obj/item/item_proto = item_type
			compiled_wiki += list(list(
				"name" = initial(item_proto.name),
				"icon" = "[initial(item_proto.icon)]",
				"icon_state" = initial(item_proto.icon_state),
				"tier" = tier_key,
				"runes" = list(
					"red" = item_runes[ALCH_RUNE_RED] || 0,
					"green" = item_runes[ALCH_RUNE_GREEN] || 0,
					"blue" = item_runes[ALCH_RUNE_BLUE] || 0
				)
			))

	GLOB.alch_book_ingredients = compiled_wiki
	return GLOB.alch_book_ingredients

/// Returns the round-cached list of solved recipe combinations, building it on first access.
/proc/get_alch_book_recipes()
	if(length(GLOB.alch_book_recipes))
		return GLOB.alch_book_recipes

	var/list/round_runes = GLOB.alch_round_runes
	if(!length(round_runes))
		return list()

	var/list/ordered_items = list()
	var/list/seen_items = list()
	var/list/tier_pools = list(
		shuffle(GLOB.alch_tier_easy.Copy()),
		shuffle(GLOB.alch_tier_medium.Copy()),
		shuffle(GLOB.alch_tier_complex.Copy())
	)

	for(var/list/pool in tier_pools)
		for(var/item_type in pool)
			if(seen_items[item_type] || !round_runes[item_type])
				continue
			seen_items[item_type] = TRUE
			ordered_items += item_type

	var/list/compiled_recipes = list()
	for(var/datum/alch_cauldron_recipe/recipe in GLOB.alch_cauldron_recipes)
		if(!recipe.name)
			continue

		var/list/req_runes = recipe.required_runes
		var/req_red = req_runes[ALCH_RUNE_RED] || 0
		var/req_green = req_runes[ALCH_RUNE_GREEN] || 0
		var/req_blue = req_runes[ALCH_RUNE_BLUE] || 0
		var/is_high_tier = (req_red > 3 || req_green > 3 || req_blue > 3 || recipe.requires_rainbow)

		var/list/matched_paths = find_alch_book_combination(recipe, round_runes, ordered_items)
		var/list/ingredients_payload = list()

		if(length(matched_paths))
			for(var/item_path in matched_paths)
				var/obj/item/item_proto = item_path
				var/list/item_runes = round_runes[item_path]
				ingredients_payload += list(list(
					"name" = initial(item_proto.name),
					"icon" = "[initial(item_proto.icon)]",
					"icon_state" = initial(item_proto.icon_state),
					"runes" = list(
						"red" = item_runes[ALCH_RUNE_RED] || 0,
						"green" = item_runes[ALCH_RUNE_GREEN] || 0,
						"blue" = item_runes[ALCH_RUNE_BLUE] || 0
					)
				))

		var/base_key = "[recipe.required_base]"
		var/base_name = "Water"
		var/base_color = "#527494"
		var/base_icon = "tint"

		switch(recipe.required_base)
			if(/datum/reagent/water)
				base_key = "water"
				base_name = "Water"
				base_color = "#527494"
				base_icon = "tint"
			if(/datum/reagent/consumable/ethanol/wine)
				base_key = "wine"
				base_name = "Wine"
				base_color = "#6b2222"
				base_icon = "wine-glass-alt"
			if(/datum/reagent/consumable/milk)
				base_key = "milk"
				base_name = "Milk"
				base_color = "#a8a499"
				base_icon = "mug-hot"
			else
				if(recipe.required_base)
					var/datum/reagent/base_type = recipe.required_base
					var/datum/reagent/base_proto = GLOB.chemical_reagents_list ? GLOB.chemical_reagents_list[recipe.required_base] : null
					base_name = base_proto ? base_proto.name : initial(base_type.name)
					base_color = (base_proto ? base_proto.color : initial(base_type.color)) || "#527494"
					base_icon = "flask"
				else
					base_key = "none"
					base_name = "None"
					base_color = "#575249"
					base_icon = "flask"

		var/potion_color = "#527494"
		if(length(recipe.output_reagents))
			var/first_reagent_path = recipe.output_reagents[1]
			var/datum/reagent/reagent_type = first_reagent_path
			var/datum/reagent/reagent_proto = GLOB.chemical_reagents_list ? GLOB.chemical_reagents_list[first_reagent_path] : null
			potion_color = (reagent_proto ? reagent_proto.color : initial(reagent_type.color)) || "#527494"

		compiled_recipes += list(list(
			"name" = recipe.name,
			"skill" = SSskills.level_names_plain[recipe.skill_required],
			"skill_level" = recipe.skill_required,
			"base" = base_key,
			"base_name" = base_name,
			"base_color" = base_color,
			"base_icon" = base_icon,
			"base_amount" = recipe.required_base_amount,
			"high_tier" = is_high_tier ? TRUE : FALSE,
			"requires_rainbow" = recipe.requires_rainbow ? TRUE : FALSE,
			"potion_color" = potion_color,
			"req_runes" = list(
				"red" = req_red,
				"green" = req_green,
				"blue" = req_blue
			),
			"ingredients" = ingredients_payload
		))

	GLOB.alch_book_recipes = compiled_recipes
	return GLOB.alch_book_recipes

/// Finds a valid combination of 1 to 3 distinct ingredients matching the recipe's exact rune requirements.
/proc/find_alch_book_combination(datum/alch_cauldron_recipe/recipe, list/round_runes, list/ordered_items)
	var/list/req_runes = recipe.required_runes
	var/req_red = req_runes[ALCH_RUNE_RED] || 0
	var/req_green = req_runes[ALCH_RUNE_GREEN] || 0
	var/req_blue = req_runes[ALCH_RUNE_BLUE] || 0
	var/max_normal_slots = recipe.requires_rainbow ? 2 : 3

	if(!req_red && !req_green && !req_blue)
		return list()

	var/list/candidates = list()
	var/list/sig_buckets = list()

	for(var/item_type in ordered_items)
		var/list/item_runes = round_runes[item_type]
		if(!length(item_runes))
			continue

		var/item_red = item_runes[ALCH_RUNE_RED] || 0
		var/item_green = item_runes[ALCH_RUNE_GREEN] || 0
		var/item_blue = item_runes[ALCH_RUNE_BLUE] || 0

		if(item_red > req_red || item_green > req_green || item_blue > req_blue)
			continue
		if(!item_red && !item_green && !item_blue)
			continue

		if(item_red == req_red && item_green == req_green && item_blue == req_blue)
			return list(item_type)

		var/signature = "[item_red]|[item_green]|[item_blue]"
		if(!sig_buckets[signature])
			sig_buckets[signature] = list()
		if(length(sig_buckets[signature]) >= 3)
			continue

		sig_buckets[signature] += item_type
		candidates += item_type

	var/cand_count = length(candidates)
	if(cand_count < 2 || max_normal_slots < 2)
		return null

	for(var/first_idx in 1 to (cand_count - 1))
		var/first_type = candidates[first_idx]
		var/list/first_runes = round_runes[first_type]
		var/need_red = req_red - (first_runes[ALCH_RUNE_RED] || 0)
		var/need_green = req_green - (first_runes[ALCH_RUNE_GREEN] || 0)
		var/need_blue = req_blue - (first_runes[ALCH_RUNE_BLUE] || 0)

		var/need_sig = "[need_red]|[need_green]|[need_blue]"
		var/list/bucket = sig_buckets[need_sig]
		if(!length(bucket))
			continue

		for(var/second_type in bucket)
			if(second_type != first_type)
				return list(first_type, second_type)

	if(cand_count < 3 || max_normal_slots < 3)
		return null

	for(var/first_idx in 1 to (cand_count - 1))
		var/first_type = candidates[first_idx]
		var/list/first_runes = round_runes[first_type]
		var/first_red = first_runes[ALCH_RUNE_RED] || 0
		var/first_green = first_runes[ALCH_RUNE_GREEN] || 0
		var/first_blue = first_runes[ALCH_RUNE_BLUE] || 0

		for(var/second_idx in (first_idx + 1) to cand_count)
			var/second_type = candidates[second_idx]
			var/list/second_runes = round_runes[second_type]
			var/need_red = req_red - first_red - (second_runes[ALCH_RUNE_RED] || 0)
			var/need_green = req_green - first_green - (second_runes[ALCH_RUNE_GREEN] || 0)
			var/need_blue = req_blue - first_blue - (second_runes[ALCH_RUNE_BLUE] || 0)

			if(need_red < 0 || need_green < 0 || need_blue < 0)
				continue

			var/need_sig = "[need_red]|[need_green]|[need_blue]"
			var/list/bucket = sig_buckets[need_sig]
			if(!length(bucket))
				continue

			for(var/third_type in bucket)
				if(third_type != first_type && third_type != second_type)
					return list(first_type, second_type, third_type)

	return null
