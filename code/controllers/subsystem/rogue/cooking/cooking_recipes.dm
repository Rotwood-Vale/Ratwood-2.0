/datum/food_recipe
	abstract_type = /datum/food_recipe
	var/name = "Generic Recipe"
	/// What item is used to start a recipe, e.g a piece of raw steak. Can be a list if several items work
	var/base_item = null
	/// Ingredients in order of completion. A nested list means any one of its items works. Give reagents an amount, and tools COOKSTEP_TOOL
	var/list/ingredients = list()
	/// Resulting item
	var/result_type = null
	/// How many of the resulting item are made. Only used when needs_cooking is FALSE
	var/result_amount = 1
	/// Whether or not this needs to be cooked
	var/needs_cooking = FALSE
	/// How long it takes to add items
	var/time_per_step = 2 SECONDS
	/// Experience per step per int
	var/experience_per_step = 0.5
	/// Economy bucket used by the pricing engine.
	var/display_category = ITEM_CAT_FOODSTUFF_FRESH
	/// Encyclopedia sidebar bucket. One of the FOOD_CAT_* defines.
	var/book_category = FOOD_CAT_COMBINATION

/// Returns how closely an item fits the given step, or 0 if it does not fit. Higher means a closer type.
/datum/food_recipe/proc/step_match(step, obj/item/ingredient)
	if(step > length(ingredients))
		return 0
	var/requirement = ingredients[step]
	if(ispath(requirement, /datum/reagent))
		return ingredient.reagents?.has_reagent(requirement, ingredients[requirement]) ? 1 : 0
	var/best_score = 0
	for(var/option in (islist(requirement) ? requirement : list(requirement)))
		if(istype(ingredient, option))
			best_score = max(best_score, length("[option]"))
	return best_score

/// Returns TRUE if the given step uses a tool, which is not used up.
/datum/food_recipe/proc/step_is_tool(step)
	var/requirement = ingredients[step]
	return ispath(requirement, /obj/item) && ingredients[requirement] == COOKSTEP_TOOL

/// Returns a readable name for what the given step needs.
/datum/food_recipe/proc/step_label(step)
	var/requirement = ingredients[step]
	if(ispath(requirement, /datum/reagent))
		var/datum/reagent/needed_reagent = requirement
		var/amount = ingredients[requirement]
		return "[amount] [UNIT_FORM_STRING(amount)] of [initial(needed_reagent.name)]"
	var/list/option_names = list()
	for(var/atom/option as anything in (islist(requirement) ? requirement : list(requirement)))
		option_names |= initial(option.name)
	return english_list(option_names, and_text = " or ")
