/obj/item/reagent_containers/powder/cornmeal
	name = "cornmeal"
	desc = "Coarsely ground maize, golden and sweet-smelling."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "corn_flour"

/obj/item/reagent_containers/food/snacks/rogue/corncake_uncooked
	name = "uncooked corn cake"
	desc = "Sweet corn batter, ready for the oven."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "uncookedcorncake"
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/corncake
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/reagent_containers/food/snacks/rogue/corncake_uncooked_lemon
	name = "uncooked lemon corn cake"
	desc = "Corn batter brightened with lemon, ready for the oven."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "uncookedlemoncake"
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/corncake_lemon
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/reagent_containers/food/snacks/rogue/corncake_uncooked_lime
	name = "uncooked lime corn cake"
	desc = "Corn batter brightened with lime, ready for the oven."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "uncookedlimecake"
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/corncake_lime
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/reagent_containers/food/snacks/rogue/corncake
	name = "corn cake"
	desc = "A golden cake of sweetened cornmeal."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "cookedcorncake"
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_FULL_MEAL)
	rotprocess = SHELFLIFE_DECENT
	slices_num = 2
	slice_batch = TRUE
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/corncake_slice
	slice_sound = TRUE
	eat_effect = /datum/status_effect/buff/snackbuff
	tastes = list("corn cake" = 1)

/obj/item/reagent_containers/food/snacks/rogue/corncake_slice
	name = "corn cake slice"
	desc = "A slice of golden corn cake."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "ccorncakeslice"
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)
	rotprocess = SHELFLIFE_DECENT
	tastes = list("corn cake" = 1)

/obj/item/reagent_containers/food/snacks/rogue/corncake_lemon
	name = "lemon corn cake"
	desc = "A corn cake zested with lemon, tart and sweet at once."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "cookedlemoncake"
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_FULL_MEAL)
	rotprocess = SHELFLIFE_DECENT
	slices_num = 2
	slice_batch = TRUE
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/corncake_lemon_slice
	slice_sound = TRUE
	eat_effect = /datum/status_effect/buff/snackbuff
	tastes = list("corn cake" = 1, "lemon" = 1)

/obj/item/reagent_containers/food/snacks/rogue/corncake_lemon_slice
	name = "lemon corn cake slice"
	desc = "A tart, sweet slice of lemon corn cake."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "lemoncakeslice"
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)
	rotprocess = SHELFLIFE_DECENT
	tastes = list("corn cake" = 1, "lemon" = 1)

/obj/item/reagent_containers/food/snacks/rogue/corncake_lime
	name = "lime corn cake"
	desc = "A corn cake zested with lime, tart and sweet at once."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "cookedlimecake"
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_FULL_MEAL)
	rotprocess = SHELFLIFE_DECENT
	slices_num = 2
	slice_batch = TRUE
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/corncake_lime_slice
	slice_sound = TRUE
	eat_effect = /datum/status_effect/buff/snackbuff
	tastes = list("corn cake" = 1, "lime" = 1)

/obj/item/reagent_containers/food/snacks/rogue/corncake_lime_slice
	name = "lime corn cake slice"
	desc = "A tart, sweet slice of lime corn cake."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "limecakeslice"
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)
	rotprocess = SHELFLIFE_DECENT
	tastes = list("corn cake" = 1, "lime" = 1)

/obj/item/reagent_containers/food/snacks/rogue/cornbread
	name = "cornbread"
	desc = "A dense, golden loaf baked from cornmeal. With a crumbly texture and slightly savory flavor. A staple of the poor."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "cornbread"
	faretype = FARE_POOR
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_QUARTER)
	rotprocess = SHELFLIFE_DECENT
	slices_num = 5
	slice_batch = TRUE
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/cornbread_slice
	slice_sound = TRUE
	tastes = list("cornbread" = 1)

/obj/item/reagent_containers/food/snacks/rogue/cornbread_slice
	name = "cornbread slice"
	desc = "A crumbly slice of cornbread."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "cornbreadslice"
	faretype = FARE_POOR
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)
	rotprocess = SHELFLIFE_DECENT
	tastes = list("cornbread" = 1)

/obj/item/reagent_containers/food/snacks/rogue/cornbread_honey
	name = "honey cornbread"
	desc = "Cornbread baked with honey, much sweeter than the plain version."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "cornbread_honey"
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	rotprocess = SHELFLIFE_DECENT
	slices_num = 3
	slice_batch = TRUE
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/cornbread_honey_slice
	slice_sound = TRUE
	eat_effect = /datum/status_effect/buff/snackbuff
	tastes = list("cornbread" = 1, "honey" = 1)

/obj/item/reagent_containers/food/snacks/rogue/cornbread_honey_slice
	name = "honey cornbread slice"
	desc = "A sweet, sticky slice of honey cornbread."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "cornbreadhoneyslice"
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)
	rotprocess = SHELFLIFE_DECENT
	tastes = list("cornbread" = 1, "honey" = 1)

/obj/item/reagent_containers/food/snacks/rogue/cornfrybread
	name = "corn frybread"
	desc = "Corn flatbread fried golden and crisp. Great on its own, or topped with salsa or pesto."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "frybread"
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_FULL_MEAL)
	rotprocess = SHELFLIFE_DECENT
	slices_num = 2
	slice_batch = TRUE
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/cornfrybread_slice
	slice_sound = TRUE
	tastes = list("frybread" = 1)

/obj/item/reagent_containers/food/snacks/rogue/cornfrybread_slice
	name = "corn frybread slice"
	desc = "A crisp slice of fried corn flatbread."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "frybread_slice"
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)
	rotprocess = SHELFLIFE_DECENT
	tastes = list("frybread" = 1)

/obj/item/reagent_containers/food/snacks/rogue/cornfrybread_salsa
	name = "salsa corn frybread"
	desc = "Frybread heaped with fresh-cut tomatoes. Bright and tangy."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "frybread_salsa"
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	rotprocess = SHELFLIFE_SHORT
	slices_num = 2
	slice_batch = TRUE
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/cornfrybread_salsa_slice
	slice_sound = TRUE
	eat_effect = /datum/status_effect/buff/snackbuff
	tastes = list("frybread" = 1, "tomato" = 1)

/obj/item/reagent_containers/food/snacks/rogue/cornfrybread_salsa_slice
	name = "salsa corn frybread slice"
	desc = "A tangy, tomato-topped slice of corn frybread."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "frybread_salsa_slice"
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_THREE_QUARTER_MEAL)
	rotprocess = SHELFLIFE_SHORT
	tastes = list("frybread" = 1, "tomato" = 1)

/obj/item/reagent_containers/food/snacks/rogue/cornfrybread_guac
	name = "pesto corn frybread"
	desc = "Frybread slathered with a green, herby paste. Not quite authentic, but rich and fine."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "frybread_guac"
	faretype = FARE_LAVISH
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	rotprocess = SHELFLIFE_SHORT
	slices_num = 2
	slice_batch = TRUE
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/cornfrybread_guac_slice
	slice_sound = TRUE
	eat_effect = /datum/status_effect/buff/mealbuff
	tastes = list("frybread" = 1, "herbs" = 1)

/obj/item/reagent_containers/food/snacks/rogue/cornfrybread_guac_slice
	name = "pesto corn frybread slice"
	desc = "A rich, herb-slathered slice of corn frybread."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "frybread_guac_slice"
	faretype = FARE_LAVISH
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_THREE_QUARTER_MEAL)
	rotprocess = SHELFLIFE_SHORT
	tastes = list("frybread" = 1, "herbs" = 1)

/obj/item/reagent_containers/food/snacks/rogue/corn_ball_cooked
	name = "corn fritter"
	desc = "A golden fritter of fried corn dough, crisp outside and fluffy inside."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "corn_ball_cooked"
	faretype = FARE_POOR
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)
	rotprocess = SHELFLIFE_DECENT
	tastes = list("fried corn" = 1)

/obj/item/reagent_containers/food/snacks/rogue/grilledcorn
	name = "grilled corn"
	desc = "A whole cob of maize, grilled to perfection."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "grilledcorn"
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)
	rotprocess = SHELFLIFE_DECENT
	tastes = list("corn" = 1)

/obj/item/reagent_containers/food/snacks/rogue/corndough_base
	name = "unfinished corn dough"
	desc = "A rough ball of moistened cornmeal. A little bit more cornmeal will bind it into a corndough."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "corndough_1"
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/reagent_containers/food/snacks/rogue/corndough
	name = "corn dough"
	desc = "Golden corn dough."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "corndough_2"
	w_class = WEIGHT_CLASS_NORMAL
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/cornbread

/obj/item/reagent_containers/food/snacks/rogue/corndough_honey
	name = "honeyed corn dough"
	desc = "Corn dough infused with honey, ready for the oven."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "corndoughhoney"
	w_class = WEIGHT_CLASS_NORMAL
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/cornbread_honey

/obj/item/reagent_containers/food/snacks/rogue/corn_flatdough
	name = "corn flatbread"
	desc = "Corn dough pressed flat, ready to fry into frybread."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "corn_flat"
	w_class = WEIGHT_CLASS_NORMAL
	fried_type = /obj/item/reagent_containers/food/snacks/rogue/cornfrybread
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/tostada

/obj/item/reagent_containers/food/snacks/rogue/corn_ball
	name = "corn dough ball"
	desc = "A pinched ball of corn dough, ready for the pan."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "corn_ball"
	w_class = WEIGHT_CLASS_NORMAL
	fried_type = /obj/item/reagent_containers/food/snacks/rogue/corn_ball_cooked
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/estrella
