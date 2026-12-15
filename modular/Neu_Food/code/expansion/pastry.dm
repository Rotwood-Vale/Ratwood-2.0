/obj/item/reagent_containers/food/snacks/rogue/foodbase/scone_raw
	name = "unbaked scone"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "uncookedsconebase"
	eat_effect = /datum/status_effect/debuff/uncookedfood
	rotprocess = SHELFLIFE_DECENT
	faretype = FARE_IMPOVERISHED
	foodtype = GRAIN | DAIRY | RAW | SUGAR
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_QUARTER)
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/scone

/obj/item/reagent_containers/food/snacks/rogue/scone
	name = "plain scone"
	desc = "A delightfully fancy treat adored by the nobility of Ferentia."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "cookedscone"
	tastes = list("crumbly butterdough" = 1, "sweet" = 1)
	rotprocess = SHELFLIFE_LONG
	faretype = FARE_NEUTRAL
	foodtype = GRAIN | DAIRY | SUGAR
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)

/obj/item/reagent_containers/food/snacks/rogue/foodbase/scone_raw_plum
	name = "unbaked plum scone"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "uncookedplumscone"
	eat_effect = /datum/status_effect/debuff/uncookedfood
	rotprocess = SHELFLIFE_DECENT
	faretype = FARE_IMPOVERISHED
	foodtype = GRAIN | DAIRY | RAW | SUGAR | FRUIT
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/scone_plum

/obj/item/reagent_containers/food/snacks/rogue/scone_plum
	name = "plum scone"
	desc = "A delightfully fancy treat adored by the nobility of Ferentia, complete with plum filling."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "cookedplumscone"
	tastes = list("crumbly butterdough" = 1, "sweet" = 1, "plum" = 1)
	eat_effect = /datum/status_effect/buff/snackbuff
	faretype = FARE_FINE
	foodtype = GRAIN | DAIRY | SUGAR | FRUIT
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_AND_HALF_MEALS)

/obj/item/reagent_containers/food/snacks/rogue/foodbase/scone_raw_tangerine
	name = "unbaked tangerine scone"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "uncookedtangerinescone"
	eat_effect = /datum/status_effect/debuff/uncookedfood
	rotprocess = SHELFLIFE_DECENT
	faretype = FARE_IMPOVERISHED
	foodtype = GRAIN | DAIRY | RAW | SUGAR | FRUIT
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/scone_tangerine

/obj/item/reagent_containers/food/snacks/rogue/scone_tangerine
	name = "tangerine scone"
	desc = "A delightfully fancy treat adored by the nobility of Ferentia, complete with tangerine frosting."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "cookedtangerinescone"
	tastes = list("crumbly butterdough" = 1, "sweet" = 1, "tangerine" = 1)
	eat_effect = /datum/status_effect/buff/snackbuff
	faretype = FARE_FINE
	foodtype = GRAIN | DAIRY | SUGAR | FRUIT
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_AND_HALF_MEALS)

/obj/item/reagent_containers/food/snacks/rogue/foodbase/scone_raw_choco
	name = "unbaked chocolate scone"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "uncookedchocscone"
	eat_effect = /datum/status_effect/debuff/uncookedfood
	rotprocess = SHELFLIFE_DECENT
	faretype = FARE_IMPOVERISHED
	foodtype = GRAIN | DAIRY | RAW | SUGAR
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/scone_choco

/obj/item/reagent_containers/food/snacks/rogue/scone_choco
	name = "chocolate scone"
	desc = "A luxurious treat made with exotic chocolate."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "cookedsconechoc"
	tastes = list("crumbly butterdough" = 1, "sweet" = 1, "rich chocolate" = 1)
	eat_effect = /datum/status_effect/buff/snackbuff
	faretype = FARE_FINE
	foodtype = GRAIN | DAIRY | SUGAR
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_AND_HALF_MEALS)

/obj/item/reagent_containers/food/snacks/rogue/choco_butterdough_slice
	name = "unbaked chocolate pastry"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "butterdoughslicechoc"
	slices_num = 0
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = /datum/status_effect/debuff/uncookedfood
	faretype = FARE_IMPOVERISHED
	rotprocess = SHELFLIFE_DECENT
	foodtype = GRAIN | RAW | DAIRY
	tastes = list("buttery dough" = 1, "rich chocolate" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_QUARTER)
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/choco_pastry

/obj/item/reagent_containers/food/snacks/rogue/choco_pastry
	name = "chocolate pastry"
	desc = "A flaky pastry filled with rich chocolate."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "pastrychoc"
	faretype = FARE_LAVISH
	foodtype = GRAIN | DAIRY | SUGAR
	tastes = list("buttery pastry" = 1, "rich chocolate" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_QUARTER)
	eat_effect = /datum/status_effect/buff/snackbuff

/obj/item/reagent_containers/food/snacks/rogue/choco_bun_raw
	name = "unbaked chocolate bun"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "butterdoughslicechoc"
	slices_num = 0
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = /datum/status_effect/debuff/uncookedfood
	faretype = FARE_IMPOVERISHED
	rotprocess = SHELFLIFE_DECENT
	foodtype = GRAIN | RAW | DAIRY
	tastes = list("buttery dough" = 1, "rich chocolate" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_QUARTER)
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/choco_bun

/obj/item/reagent_containers/food/snacks/rogue/choco_bun
	name = "chocolate bun"
	desc = "A rich chocolate bun, buttery and sweet."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "bunchoc"
	faretype = FARE_LAVISH
	foodtype = GRAIN | DAIRY | SUGAR
	tastes = list("chewy butterdough" = 1, "rich chocolate" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_QUARTER)
	eat_effect = /datum/status_effect/buff/snackbuff

/obj/item/reagent_containers/food/snacks/rogue/foodbase/fritter_raw
	name = "uncooked apple fritter"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "applefritterraw"
	dropshrink = 0.8
	foodtype = GRAIN | DAIRY | RAW | FRUIT
	faretype = FARE_IMPOVERISHED
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_QUARTER)
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/fritter

/obj/item/reagent_containers/food/snacks/rogue/fritter
	name = "apple fritter"
	desc = "Having deep origins in the culture of the Vale, the humble fritter is perhaps the most patriotic pastry out there, long may it reign!"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "applefritter"
	dropshrink = 0.8
	tastes = list("crispy butterdough" = 1, "sweet apple bits" = 1)
	faretype = FARE_FINE
	foodtype = GRAIN | DAIRY | FRUIT | JUNKFOOD
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_MEALS)
	eat_effect = /datum/status_effect/buff/snackbuff

/obj/item/reagent_containers/food/snacks/rogue/foodbase/xylixbun_raw
	name = "mysterious dough"
	desc = "This dough seems entirely inconspicuous, sure to bake into a regular bun."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "xylixdough"
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = /datum/status_effect/debuff/uncookedfood
	rotprocess = SHELFLIFE_DECENT
	foodtype = GRAIN | DAIRY | RAW
	faretype = FARE_IMPOVERISHED
	list_reagents = list(/datum/reagent/poison/drowsbane = 5, /datum/reagent/consumable/nutriment = NUTRITION_THREE_QUARTER_MEAL)
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/xylixbun

/obj/item/reagent_containers/food/snacks/rogue/xylixbun
	name = "xylixbun"
	desc = "A very smug looking bun throwing up a holy gesture. Surely nothing bad could come of eating this?"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "xylixbun"
	tastes = list("horribly spicy bread" = 1)
	w_class = WEIGHT_CLASS_NORMAL
	rotprocess = SHELFLIFE_DECENT
	foodtype = GRAIN | DAIRY
	faretype = FARE_POOR
	list_reagents = list(/datum/reagent/poison/drowsbane = 20, /datum/reagent/consumable/nutriment = NUTRITION_FULL_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/foodbase/tartdough_lemon
	name = "uncooked dot tart with lemons"
	desc = "A hollow bowl of butterdough, filled with zesty lemons. It merely needs a stint in the oven, now, to achieve its fullest potential."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "lemon_dottart_base"
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = null
	cooked_smell = /datum/pollutant/food/fruity_dottart
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/dot_tart/lemon
	foodtype = GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/rogue/dot_tart/lemon
	name = "lemon dot tart"
	desc = "A small pastry filled with jammed lemons, for when a whole pie would be inappropriate for canapes."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "lemon_dottart"
	tastes = list("crispy dough" = 1, "lemon jam with a hint of sunny tartness" = 1)

/obj/item/reagent_containers/food/snacks/rogue/foodbase/tartdough_lime
	name = "uncooked dot tart with limes"
	desc = "A hollow bowl of butterdough, filled with zesty limes. It merely needs a stint in the oven, now, to achieve its fullest potential."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "lime_dottart_base"
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = null
	cooked_smell = /datum/pollutant/food/fruity_dottart
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/dot_tart/lime
	foodtype = GRAIN | FRUIT

/obj/item/reagent_containers/food/snacks/rogue/dot_tart/lime
	name = "lime dot tart"
	desc = "A small pastry filled with jammed limes, for when a whole pie would be inappropriate for canapes."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "lime_dottart"
	tastes = list("crispy dough" = 1, "lime jam with a hint of sharp sweetness" = 1)
