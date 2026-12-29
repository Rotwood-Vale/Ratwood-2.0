/obj/item/reagent_containers/food/snacks/rogue/crimsoncake
	name = "crimson pine cake base"
	desc = "With this sweet thing, you shall make them sing. Lacking chocolate bits."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "cake_filled"
	dropshrink = 0.8
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = /datum/status_effect/debuff/uncookedfood
	rotprocess = SHELFLIFE_DECENT
	faretype = FARE_IMPOVERISHED
	foodtype = GRAIN | DAIRY | FRUIT | RAW
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_MEALS)

/obj/item/reagent_containers/food/snacks/rogue/crimsoncake_ready
	name = "unbaked crimson pine cake"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "crimsonpinecakeraw"
	slices_num = 0
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = /datum/status_effect/debuff/uncookedfood
	rotprocess = SHELFLIFE_DECENT
	faretype = FARE_IMPOVERISHED
	foodtype = GRAIN | DAIRY | FRUIT | RAW | SUGAR
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_AND_HALF_MEALS)
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/crimsoncake_cooked

/obj/item/reagent_containers/food/snacks/rogue/crimsoncake_cooked
	name = "crimson pine cake"
	desc = "A fusion of Crimson Elf and Grenzelhoftian cuisines, the cake originates from the Valorian Republics. Rumor has it that one of the many casus belli in the Republics was based upon a disagreement on the cake's exact recipe."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "crimsonpinecake"
	slices_num = 6
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/crimsoncake_slice
	list_reagents = list(/datum/reagent/consumable/ethanol/plum_wine = 10, /datum/reagent/consumable/nutriment = NUTRITION_TWO_AND_HALF_MEALS)
	tastes = list("cake"=1, "chocolate" = 1, "plum"=1)
	slice_batch = TRUE
	slice_sound = TRUE
	rotprocess = SHELFLIFE_EXTREME
	eat_effect = /datum/status_effect/buff/snackbuff
	faretype = FARE_LAVISH
	foodtype = GRAIN | DAIRY | FRUIT | SUGAR | JUNKFOOD

/obj/item/reagent_containers/food/snacks/rogue/crimsoncake_slice
	name = "crimson pine cake slice"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "crimsonpinecakeslice"
	dropshrink = 0.8
	slices_num = 0
	bitesize = 2
	tastes = list("cake"=1, "chocolate" = 1, "plum"=1)
	w_class = WEIGHT_CLASS_NORMAL
	rotprocess = SHELFLIFE_DECENT
	eat_effect = /datum/status_effect/buff/snackbuff
	faretype = FARE_LAVISH
	foodtype = GRAIN | DAIRY | FRUIT | SUGAR | JUNKFOOD
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_THREE_QUARTER_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/tamtocake
	name = "tomato silk cake base"
	desc = "With this sweet thing, you shall make them sing. Lacking fresh cheese glazing."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "cake_filled"
	dropshrink = 0.8
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = /datum/status_effect/debuff/uncookedfood
	rotprocess = SHELFLIFE_DECENT
	faretype = FARE_IMPOVERISHED
	foodtype = GRAIN | DAIRY | FRUIT | RAW
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_MEALS)

/obj/item/reagent_containers/food/snacks/rogue/tamtocake_ready
	name = "unbaked tomato silk cake"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "tomatosilk_raw"
	dropshrink = 0.9
	slices_num = 0
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = /datum/status_effect/debuff/uncookedfood
	rotprocess = SHELFLIFE_DECENT
	faretype = FARE_IMPOVERISHED
	foodtype = GRAIN | DAIRY | FRUIT | RAW
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_AND_HALF_MEALS)
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/tamtocake_cooked

/obj/item/reagent_containers/food/snacks/rogue/tamtocake_cooked
	name = "tomato silk cake"
	desc = "A silky smooth cake with delectably sweet tomato filling, originating from the bogs of the Vale."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "tomatosilk"
	dropshrink = 0.9
	slices_num = 6
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/tamtocake_slice
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("cake"=1, "sweet tomato" = 1, "creamy cheese"=1)
	slice_batch = TRUE
	slice_sound = TRUE
	rotprocess = SHELFLIFE_LONG
	eat_effect = /datum/status_effect/buff/snackbuff
	faretype = FARE_LAVISH
	foodtype = GRAIN | DAIRY | FRUIT | JUNKFOOD
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_AND_HALF_MEALS)

/obj/item/reagent_containers/food/snacks/rogue/tamtocake_slice
	name = "tomato silk cake slice"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "tomatosilk_slice"
	dropshrink = 0.8
	slices_num = 0
	bitesize = 2
	tastes = list("cake"=1, "sweet tomato" = 1, "creamy cheese"=1)
	w_class = WEIGHT_CLASS_NORMAL
	rotprocess = SHELFLIFE_DECENT
	eat_effect = /datum/status_effect/buff/snackbuff
	faretype = FARE_FINE
	foodtype = GRAIN | DAIRY | FRUIT | JUNKFOOD
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_THREE_QUARTER_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/jellycake_base
	name = "plain gelatine cake"
	desc = "A mildly unappetizing dessert, fittingly considered a delicacy by orcs. Though it is traditionally made plain, chefs often mercifully flavor it with fruit."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "basegelatinecake"
	dropshrink = 0.8
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/jellyslice_base
	slices_num = 4
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("unflavored gelatine" = 1)
	foodtype = MEAT | SUGAR | GROSS
	slice_batch = TRUE
	slice_sound = TRUE
	eat_effect = /datum/status_effect/debuff/uncookedfood
	rotprocess = null
	bitesize = 4
	faretype = FARE_POOR
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)

/obj/item/reagent_containers/food/snacks/rogue/jellyslice_base
	name = "plain gelatine slice"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "basegelatinslice"
	dropshrink = 0.8
	slices_num = 0
	bitesize = 2
	tastes = list("unflavored gelatine" = 1)
	eat_effect = /datum/status_effect/debuff/uncookedfood
	w_class = WEIGHT_CLASS_NORMAL
	foodtype = MEAT | SUGAR | GROSS
	rotprocess = null
	faretype = FARE_POOR
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/jellycake_apple
	name = "apple gelatine cake"
	desc = "A mildly unappetizing dessert, fittingly considered a delicacy by orcs. This one is colored blood(apple)-red."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "applegelatinecake"
	dropshrink = 0.8
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/jellyslice_apple
	slices_num = 4
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("sweet gelatine" = 1, "sweet apple"  = 1)
	foodtype = MEAT | SUGAR | FRUIT
	slice_batch = TRUE
	slice_sound = TRUE
	eat_effect = /datum/status_effect/buff/snackbuff
	rotprocess = null
	bitesize = 4
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_MEALS)

/obj/item/reagent_containers/food/snacks/rogue/jellyslice_apple
	name = "apple gelatine slice"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "applegelatineslice"
	dropshrink = 0.8
	slices_num = 0
	bitesize = 2
	tastes = list("sweet gelatine" = 1, "sweet apple" = 1)
	w_class = WEIGHT_CLASS_NORMAL
	foodtype = MEAT | SUGAR | FRUIT
	rotprocess = null
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)
	eat_effect = /datum/status_effect/buff/snackbuff

/obj/item/reagent_containers/food/snacks/rogue/jellycake_lime
	name = "lime gelatine cake"
	desc = "A mildly unappetizing dessert, fittingly considered a delicacy by orcs. This one is green, naturally."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "limegelatinecake"
	dropshrink = 0.8
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/jellyslice_lime
	slices_num = 4
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("sweet gelatine" = 1, "sweet lime" = 1)
	foodtype = MEAT | SUGAR | FRUIT
	slice_batch = TRUE
	slice_sound = TRUE
	eat_effect = /datum/status_effect/buff/snackbuff
	rotprocess = null
	bitesize = 4
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_MEALS)

/obj/item/reagent_containers/food/snacks/rogue/jellyslice_lime
	name = "lime gelatine slice"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "limegelatineslice"
	dropshrink = 0.8
	slices_num = 0
	bitesize = 2
	tastes = list("sweet gelatine" = 1, "sweet lime")
	w_class = WEIGHT_CLASS_NORMAL
	foodtype = MEAT | SUGAR | FRUIT
	rotprocess = null
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)
	eat_effect = /datum/status_effect/buff/snackbuff

/obj/item/reagent_containers/food/snacks/rogue/jellycake_pear
	name = "pear gelatine cake"
	desc = "A mildly unappetizing dessert, fittingly considered a delicacy by orcs. This flavor is a strange fusion of Zalad and Orcish cuisines."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "peargelatinecake"
	dropshrink = 0.8
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/jellyslice_pear
	slices_num = 4
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("sweet gelatine" = 1, "sweet pear" = 1)
	foodtype = MEAT | SUGAR | FRUIT
	slice_batch = TRUE
	slice_sound = TRUE
	eat_effect = /datum/status_effect/buff/snackbuff
	rotprocess = null
	bitesize = 4
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_MEALS)

/obj/item/reagent_containers/food/snacks/rogue/jellyslice_pear
	name = "pear gelatine slice"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "peargelatineslice"
	dropshrink = 0.8
	slices_num = 0
	bitesize = 2
	tastes = list("sweet gelatine" = 1, "sweet pear")
	w_class = WEIGHT_CLASS_NORMAL
	foodtype = MEAT | SUGAR | FRUIT
	rotprocess = null
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)
	eat_effect = /datum/status_effect/buff/snackbuff

/obj/item/reagent_containers/food/snacks/rogue/jellycake_plum
	name = "plum gelatine cake"
	desc = "A mildly unappetizing dessert, fittingly considered a delicacy by orcs. Like the plum this treat is made from, orcs persevere against all."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "plumgelatinecake"
	dropshrink = 0.8
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/jellyslice_plum
	slices_num = 4
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("sweet gelatine" = 1, "sweet plum" = 1)
	foodtype = MEAT | SUGAR | FRUIT
	slice_batch = TRUE
	slice_sound = TRUE
	eat_effect = /datum/status_effect/buff/snackbuff
	rotprocess = null
	bitesize = 4
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_MEALS)

/obj/item/reagent_containers/food/snacks/rogue/jellyslice_plum
	name = "plum gelatine slice"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "plumgelatineslice"
	dropshrink = 0.8
	slices_num = 0
	bitesize = 2
	tastes = list("sweet gelatine" = 1, "sweet plum")
	w_class = WEIGHT_CLASS_NORMAL
	foodtype = MEAT | SUGAR | FRUIT
	rotprocess = null
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)
	eat_effect = /datum/status_effect/buff/snackbuff

/obj/item/reagent_containers/food/snacks/rogue/jellycake_tangerine
	name = "tangerine gelatine cake"
	desc = "A mildly unappetizing dessert, fittingly considered a delicacy by orcs. This one is bittersweet, like the triumph of battle."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "tangerinegelatinecake"
	dropshrink = 0.8
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/jellyslice_tangerine
	slices_num = 4
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("sweet gelatine" = 1, "sweet tangerine" = 1)
	foodtype = MEAT | SUGAR | FRUIT
	slice_batch = TRUE
	slice_sound = TRUE
	eat_effect = /datum/status_effect/buff/snackbuff
	rotprocess = null
	bitesize = 4
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_MEALS)

/obj/item/reagent_containers/food/snacks/rogue/jellyslice_tangerine
	name = "tangerine gelatine slice"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "tangerinegelatineslice"
	dropshrink = 0.8
	slices_num = 0
	bitesize = 2
	tastes = list("sweet gelatine" = 1, "sweet tangerine")
	w_class = WEIGHT_CLASS_NORMAL
	foodtype = MEAT | SUGAR | FRUIT
	rotprocess = null
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)
	eat_effect = /datum/status_effect/buff/snackbuff
