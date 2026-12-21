/datum/alch_grind_recipe
	var/name = "generic grind recipe"
	var/category = "Grinding"
	var/picky = TRUE // if TRUE: the item path MUST MATCH, and cannot be a subtype.
	var/obj/item/valid_input = null //the typepath that, when ground, makes an output
	var/list/valid_outputs = list() //List of [Itempath = amnt?1] to be created always
	var/list/bonus_chance_outputs = list() //List of [Itempath = chance/100] to create sometimes.
	abstract_type = /datum/alch_grind_recipe

/datum/alch_grind_recipe/proc/get_bonus_output_chance(output_path, mob/living/carbon/human/user, base_chance)
	return base_chance
