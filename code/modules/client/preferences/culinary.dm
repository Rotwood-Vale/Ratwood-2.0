/// The food and drink your character loves and hates: each CULINARY_ slot, mapped to a food or drink typepath. A slot may be null
/datum/preference/culinary
	savefile_key = "culinary_preferences"
	savefile_identifier = PREFERENCE_CHARACTER

/datum/preference/culinary/create_default_value(datum/preferences/prefs)
	return list(
		CULINARY_FAVOURITE_FOOD = /obj/item/reagent_containers/food/snacks/rogue/bread,
		CULINARY_FAVOURITE_DRINK = /datum/reagent/consumable/ethanol/beer,
		CULINARY_HATED_FOOD = /obj/item/reagent_containers/food/snacks/badrecipe,
		CULINARY_HATED_DRINK = null,
	)

/// Fills slots that are empty or hold something else with their defaults
/datum/preference/culinary/deserialize(input)
	if(!islist(input))
		return input
	var/list/stored = input
	var/list/value = create_default_value()
	for(var/slot in value)
		if(ispath(stored[slot], get_slot_type(slot)))
			value[slot] = stored[slot]
	return value

/datum/preference/culinary/is_valid(value)
	return islist(value)

/// Returns the type everything in this slot descends from
/datum/preference/culinary/proc/get_slot_type(slot)
	if(slot == CULINARY_FAVOURITE_FOOD || slot == CULINARY_HATED_FOOD)
		return /obj/item/reagent_containers/food/snacks
	return /datum/reagent/consumable

/// The foods and drinks players may pick. The same for everyone and too long to send whenever the preferences window opens, so clients keep it as a file
/datum/asset/json/culinary_options
	name = "culinary_options"

/datum/asset/json/culinary_options/generate()
	return list("foods" = compile_food_options(), "drinks" = compile_drink_options())

/// Returns the foods players may pick, grouped by quality, for the preferences window
/proc/compile_food_options()
	var/list/options = list()
	var/list/fare_names = list("Impoverished", "Poor", "Common", "Fine", "Lavish")
	for(var/list/food_data as anything in GLOB.food_with_faretypes)
		var/obj/item/reagent_containers/food/snacks/food = food_data["type"]
		options += list(compile_culinary_option(food, food_data["name"], initial(food.desc), "[fare_names[clamp(food_data["faretype"], 1, 5)]] Fare", initial(food.icon), initial(food.icon_state)))
	return options

/// Returns the drinks players may pick, grouped by quality, for the preferences window
/proc/compile_drink_options()
	var/list/options = list()
	var/list/quality_names = list("Plain", "Nice", "Good", "Very Good", "Fantastic")
	var/list/cups = list(
		/obj/item/reagent_containers/glass/cup/wooden,
		/obj/item/reagent_containers/glass/cup,
		/obj/item/reagent_containers/glass/bottle,
		/obj/item/reagent_containers/glass/cup/silver,
		/obj/item/reagent_containers/glass/cup/golden,
	)
	for(var/list/drink_data as anything in GLOB.drink_with_qualities)
		var/datum/reagent/consumable/drink = drink_data["type"]
		var/rank = clamp(drink_data["quality"], 0, 4) + 1
		var/obj/item/reagent_containers/glass/cup = cups[rank]
		options += list(compile_culinary_option(drink, drink_data["name"], initial(drink.description), quality_names[rank], initial(cup.icon), initial(cup.icon_state)))
	return options

/// Returns one food or drink for the picker of the preferences window
/proc/compile_culinary_option(option_type, name, desc, quality, icon, icon_state)
	name = capitalize(name)
	return list(
		"value" = "[option_type]",
		"name" = name,
		"group" = quality,
		"desc" = "<b>[name]</b><br>[desc]",
		"details" = null,
		"image" = list("icon" = "[icon]", "icon_state" = icon_state),
	)

/// Changes one food or drink slot from the preferences window. Returns whether it changed
/datum/preferences/proc/choose_culinary(slot, option_name)
	var/list/current = read_preference(/datum/preference/culinary)
	var/option_type = text2path(option_name)
	if(!option_type || !(slot in current) || option_type == current[slot])
		return FALSE
	var/is_food = slot == CULINARY_FAVOURITE_FOOD || slot == CULINARY_HATED_FOOD
	var/list/offered = is_food ? GLOB.food_with_faretypes : GLOB.drink_with_qualities
	var/found = FALSE
	for(var/list/option as anything in offered)
		if(option["type"] == option_type)
			found = TRUE
			break
	if(!found)
		return FALSE
	for(var/other_slot in current)
		if(current[other_slot] == option_type)
			to_chat(parent, span_warning("You can't both love and hate the same thing!"))
			return FALSE
	var/list/changed = current.Copy()
	changed[slot] = option_type
	return write_preference(/datum/preference/culinary, changed)
