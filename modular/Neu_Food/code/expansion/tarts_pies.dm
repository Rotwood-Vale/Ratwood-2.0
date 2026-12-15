/obj/item/reagent_containers/food/snacks/rogue/foodbase/tartcrust
	name = "tart crust"
	desc = "The delicate foundation of a tart."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "tartcrust"
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = /datum/status_effect/debuff/uncookedfood
	dropshrink = 0.9
	foodtype = GRAIN | DAIRY | FRUIT | RAW
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)

/obj/item/reagent_containers/food/snacks/rogue/raw_tart
	name = "uncooked tart"
	desc = "A tart ready for the oven."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "tartuncooked"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_AND_HALF_MEALS)

/obj/item/reagent_containers/food/snacks/rogue/tart
	name = "tart"
	desc = "A sweet and delicate pastry."
	faretype = FARE_NEUTRAL

/obj/item/reagent_containers/food/snacks/rogue/tart/cooked
	faretype = FARE_LAVISH
	portable = FALSE
	slices_num = 4
	slice_batch = TRUE
	eat_effect = /datum/status_effect/buff/snackbuff
	foodtype = GRAIN | DAIRY | FRUIT
	chopping_sound = TRUE
	dropshrink = 0.9
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_AND_HALF_MEALS)

/obj/item/reagent_containers/food/snacks/rogue/tartslice
	name = "tart slice"
	desc = "A small slice of tart."
	dropshrink = 0.9
	foodtype = GRAIN | DAIRY | FRUIT
	rotprocess = SHELFLIFE_LONG
	faretype = FARE_FINE
	portable = FALSE
	eat_effect = /datum/status_effect/buff/snackbuff
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_THREE_QUARTER_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/raw_tart/avocado
	name = "uncooked avocado tart"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "tartuncooked"
	overlay_state = "fill_tart"
	glaze_color = "#7dbb7d"
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/tart/cooked/avocado

/obj/item/reagent_containers/food/snacks/rogue/tart/cooked/avocado
	name = "avocado tart"
	desc = "A smooth and creamy tart filled with mashed avocado."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "avocadotart"
	tastes = list("avocado and butterdough" = 1)
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/tartslice/avocado

/obj/item/reagent_containers/food/snacks/rogue/tartslice/avocado
	name = "avocado tart slice"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "avocadotart_slice"
	tastes = list("avocado and butterdough" = 1)

/obj/item/reagent_containers/food/snacks/rogue/raw_tart/chocolate
	name = "uncooked chocolate tart"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "tartuncooked"
	overlay_state = "fill_tart"
	glaze_color = "#612D08"
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/tart/cooked/chocolate

/obj/item/reagent_containers/food/snacks/rogue/tart/cooked/chocolate
	name = "chocolate tart"
	desc = "A tart filled with rich, sweet chocolate."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "choctart"
	tastes = list("chocolate and butterdough" = 1)
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/tartslice/chocolate

/obj/item/reagent_containers/food/snacks/rogue/tartslice/chocolate
	name = "chocolate tart slice"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "choctart_slice"
	tastes = list("chocolate and butterdough" = 1)

/obj/item/reagent_containers/food/snacks/rogue/raw_tart/dragonfruit
	name = "uncooked piyata tart"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "tartuncooked"
	overlay_state = "fill_tart"
	glaze_color = "#f0a1c2"
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/tart/cooked/dragonfruit

/obj/item/reagent_containers/food/snacks/rogue/tart/cooked/dragonfruit
	name = "piyata tart"
	desc = "A tart topped with mild, refreshing piyata."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "dragonfruittart"
	tastes = list("piyata and butterdough" = 1)
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/tartslice/dragonfruit

/obj/item/reagent_containers/food/snacks/rogue/tartslice/dragonfruit
	name = "piyata tart slice"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "dragonfruittart_slice"
	tastes = list("piyata and butterdough" = 1)

/obj/item/reagent_containers/food/snacks/rogue/raw_tart/mango
	name = "uncooked mangga tart"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "tartuncooked"
	overlay_state = "fill_tart"
	glaze_color = "#f9c23c"
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/tart/cooked/mango

/obj/item/reagent_containers/food/snacks/rogue/tart/cooked/mango
	name = "mangga tart"
	desc = "A tart filled with the tropical mangga flesh."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "mangotart"
	tastes = list("mango and butterdough" = 1)
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/tartslice/mango

/obj/item/reagent_containers/food/snacks/rogue/tartslice/mango
	name = "mangga tart slice"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "mangotart_slice"
	tastes = list("mango and butterdough" = 1)

/obj/item/reagent_containers/food/snacks/rogue/raw_tart/mangosteen
	name = "uncooked mangosteen tart"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "tartuncooked"
	overlay_state = "fill_tart"
	glaze_color = "#b566c7"
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/tart/cooked/mangosteen

/obj/item/reagent_containers/food/snacks/rogue/tart/cooked/mangosteen
	name = "mangosteen tart"
	desc = "A tart with the sweet tang of mangosteen."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "mangosteentart"
	tastes = list("mangosteen and butterdough" = 1)
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/tartslice/mangosteen

/obj/item/reagent_containers/food/snacks/rogue/tartslice/mangosteen
	name = "mangosteen tart slice"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "mangosteentart_slice"
	tastes = list("mangosteen and butterdough" = 1)

/obj/item/reagent_containers/food/snacks/rogue/raw_tart/pineapple
	name = "uncooked ananas tart"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "tartuncooked"
	overlay_state = "fill_tart"
	glaze_color = "#f8dc4b"
	foodtype = GRAIN | DAIRY | FRUIT | PINEAPPLE | RAW
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/tart/cooked/pineapple

/obj/item/reagent_containers/food/snacks/rogue/tart/cooked/pineapple
	name = "ananas tart"
	desc = "A tart bursting with bright, tangy ananas."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "pineappletart"
	foodtype = GRAIN | DAIRY | FRUIT | PINEAPPLE
	tastes = list("ananas and butterdough" = 1)
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/tartslice/pineapple

/obj/item/reagent_containers/food/snacks/rogue/tartslice/pineapple
	name = "ananas tart slice"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "pineappletart_slice"
	tastes = list("ananas and butterdough" = 1)
	foodtype = GRAIN | DAIRY | FRUIT | PINEAPPLE

/obj/item/reagent_containers/food/snacks/rogue/pie/cooked/borowiki
	name = "borowiki pie"
	desc = "A savory pie filled with hearty borowiki mushrooms."
	tastes = list("borowiki and butterdough" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_AND_HALF_MEALS)

/obj/item/reagent_containers/food/snacks/rogue/raw_pie/borowiki
	name = "uncooked borowiki pie"
	filling_color = "#7c6b75"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_AND_HALF_MEALS)
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/pie/cooked/borowiki
