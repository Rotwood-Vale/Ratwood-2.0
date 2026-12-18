SUBSYSTEM_DEF(cooking)
	name = "Cooking Controller"
	ss_flags = SS_NO_FIRE
	var/list/recipe_index = list() // Key: base_item path | Value: list of recipe datums

/datum/controller/subsystem/cooking/Initialize()
	init_recipes()
	return SS_INIT_SUCCESS

/datum/controller/subsystem/cooking/proc/init_recipes()
	for(var/recipe_path in typesof(/datum/food_recipe) - /datum/food_recipe)
		var/datum/food_recipe/recipe = new recipe_path()
		if(!recipe.base_item || !length(recipe.ingredients))
			continue
		for(var/base_path in (islist(recipe.base_item) ? recipe.base_item : list(recipe.base_item)))
			LAZYADD(recipe_index[base_path], recipe)

/// Returns the recipe that the ingredient starts on the base. When several fit, the one asking for the closest type wins.
/datum/controller/subsystem/cooking/proc/get_recipe(obj/item/base, obj/item/ingredient)
	var/datum/food_recipe/best_recipe
	var/best_score = 0
	for(var/datum/food_recipe/recipe as anything in recipe_index[base.type])
		var/score = recipe.step_match(1, ingredient)
		if(score > best_score)
			best_recipe = recipe
			best_score = score
	return best_recipe
