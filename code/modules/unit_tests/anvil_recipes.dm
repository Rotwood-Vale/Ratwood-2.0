/// Every craftable anvil recipe needs a name, a product, a bar and a positive yield
/datum/unit_test/anvil_recipe_validity

/datum/unit_test/anvil_recipe_validity/Run()
	for(var/datum/anvil_recipe/recipe_path as anything in subtypesof(/datum/anvil_recipe))
		if(IS_ABSTRACT(recipe_path))
			continue
		var/datum/anvil_recipe/recipe = allocate(recipe_path)
		if(!length(recipe.name))
			TEST_FAIL("[recipe_path] has no name. If it is a parent type, set abstract_type = [recipe_path]")
		if(!recipe.created_item)
			TEST_FAIL("[recipe_path] has no created_item")
		if(!ispath(recipe.req_bar))
			TEST_FAIL("[recipe_path] has no valid req_bar")
		if(recipe.createditem_num < 1)
			TEST_FAIL("[recipe_path] has createditem_num [recipe.createditem_num]")

/// No anvil recipe may give products that smelt back into more bars than it used
/datum/unit_test/anvil_recipe_free_metal

/datum/unit_test/anvil_recipe_free_metal/Run()
	for(var/datum/anvil_recipe/recipe_path as anything in subtypesof(/datum/anvil_recipe))
		if(IS_ABSTRACT(recipe_path))
			continue
		var/datum/anvil_recipe/recipe = allocate(recipe_path)
		var/obj/item/product = recipe.created_item
		if(!ispath(product, /obj/item) || !ispath(initial(product.smeltresult), /obj/item/ingot))
			continue
		var/bars_used = 1
		for(var/obj/item/extra as anything in recipe.additional_items)
			if(ispath(extra, /obj/item/ingot) || ispath(initial(extra.smeltresult), /obj/item/ingot))
				bars_used++
		if(recipe.createditem_num > bars_used)
			TEST_FAIL("[recipe_path] uses [bars_used] bar(s) but its products smelt into [recipe.createditem_num]")
