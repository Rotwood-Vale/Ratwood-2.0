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

/datum/food_recipe/proc/generate_html(mob/user)
	var/html = "<h2>[name]</h2>"

	if(base_item)
		var/list/base_labels = list()
		for(var/atom/base as anything in (islist(base_item) ? base_item : list(base_item)))
			base_labels += "[icon2html(new base, user)] [initial(base.name)]"
		html += "<p><b>Start with:</b> [base_labels.Join(" or ")]</p>"

	if(length(ingredients))
		html += "<h3>Then add, in order:</h3><ul>"
		for(var/step in 1 to length(ingredients))
			var/requirement = ingredients[step]
			if(ispath(requirement, /datum/reagent))
				html += "<li>[step_label(step)]</li>"
				continue
			var/atom/shown_item = islist(requirement) ? requirement[1] : requirement
			html += "<li>[icon2html(new shown_item, user)] [step_label(step)][step_is_tool(step) ? " (not used up)" : ""]</li>"
		html += "</ul>"

	var/atom/result = result_type
	if(result)
		html += "<p><b>Produces:</b> [icon2html(new result, user)] [result_amount > 1 ? "[result_amount] x " : ""][initial(result.name)]</p>"
		var/result_details = describe_food_result(result)
		if(result_details)
			html += result_details

	if(needs_cooking)
		html += "<p>After assembly, this still needs to be cooked - place over a hearth in a pan, or bake in an oven.</p>"

	html += "<p>Each step takes about [time_per_step / 10] seconds before cooking skill modifiers.</p>"

	if(SScooking?.recipe_index && result_type)
		var/list/follow_ups = SScooking.recipe_index[result_type]
		if(length(follow_ups))
			html += "<h3>Can be further prepared into:</h3><ul>"
			for(var/datum/food_recipe/follow_up in follow_ups)
				html += "<li>[follow_up.name]</li>"
			html += "</ul>"

	return html

/proc/describe_food_result(atom/result_path)
	if(!ispath(result_path, /obj/item/reagent_containers/food/snacks))
		return ""
	var/obj/item/reagent_containers/food/snacks/proto = new result_path()
	var/list/lines = list()

	switch(proto.faretype)
		if(FARE_IMPOVERISHED)
			lines += "Quality: Impoverished (fit for the desperate)."
		if(FARE_POOR)
			lines += "Quality: Poor (fit for the poor)."
		if(FARE_NEUTRAL)
			lines += "Quality: Neutral (decent food)."
		if(FARE_FINE)
			lines += "Quality: Fine."
		if(FARE_LAVISH)
			lines += "Quality: Lavish."

	var/nutriment_total = 0
	var/list/declared_reagents = proto.list_reagents
	if(islist(declared_reagents))
		nutriment_total += declared_reagents[/datum/reagent/consumable/nutriment] || 0
	var/list/declared_bonus = proto.bonus_reagents
	if(islist(declared_bonus))
		nutriment_total += declared_bonus[/datum/reagent/consumable/nutriment] || 0
	if(nutriment_total > 0)
		lines += "Nutrition: [nutrition_unit_label(nutriment_total)] ([nutriment_total] units)."

	var/list/other_reagents = list()
	if(islist(declared_reagents))
		for(var/r_path in declared_reagents)
			if(r_path == /datum/reagent/consumable/nutriment)
				continue
			var/datum/reagent/R = r_path
			other_reagents += "[initial(R.name)] ([declared_reagents[r_path]]u)"
	if(length(other_reagents))
		lines += "Also contains: [other_reagents.Join(", ")]."

	var/buff_desc = describe_food_effect(proto.eat_effect)
	if(buff_desc)
		lines += "Effect on eating: [buff_desc]."
	var/extra_desc = describe_food_effect(proto.extra_eat_effect)
	if(extra_desc)
		lines += "Bonus effect: [extra_desc]."

	var/atom/slice_target = proto.slice_path
	if(slice_target)
		var/count = proto.slices_num || 1
		lines += "Can be cut into [count] x [initial(slice_target.name)]."

	qdel(proto)

	if(!length(lines))
		return ""
	return "<p>[lines.Join("<br>")]</p>"

/proc/describe_food_effect(effect_path)
	if(!ispath(effect_path, /datum/status_effect))
		return null
	var/datum/status_effect/S = effect_path
	var/label
	var/alert_path = initial(S.alert_type)
	if(ispath(alert_path, /atom))
		var/atom/A = alert_path
		label = initial(A.name)
	if(!label)
		label = initial(S.id) || "[effect_path]"

	var/list/parts = list("<b>[label]</b>")
	var/duration = initial(S.duration)
	if(duration && duration > 0)
		parts += "for [duration_label(duration)]"
	return parts.Join(" ")

/proc/duration_label(deciseconds)
	var/seconds = deciseconds / 10
	if(seconds >= 60)
		var/minutes = round(seconds / 60)
		return "[minutes] minute[minutes == 1 ? "" : "s"]"
	return "[seconds] seconds"

/proc/nutrition_unit_label(amount)
	if(amount >= NUTRITION_FIVE_MEALS)
		return "five meals or more"
	if(amount >= NUTRITION_THREE_AND_HALF_MEALS)
		return "three-and-a-half meals"
	if(amount >= NUTRITION_TWO_AND_HALF_MEALS)
		return "two-and-a-half meals"
	if(amount >= NUTRITION_TWO_MEALS)
		return "two meals"
	if(amount >= NUTRITION_MEAL_AND_HALF)
		return "a meal and a half"
	if(amount >= NUTRITION_MEAL_AND_QUARTER)
		return "a meal and a quarter"
	if(amount >= NUTRITION_FULL_MEAL)
		return "a full meal"
	if(amount >= NUTRITION_THREE_QUARTER_MEAL)
		return "three-quarters of a meal"
	if(amount >= NUTRITION_HALF_MEAL)
		return "half a meal"
	if(amount >= NUTRITION_QUARTER_MEAL)
		return "a quarter of a meal"
	return "a small bite"

