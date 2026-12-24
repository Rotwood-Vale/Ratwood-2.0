/obj/item/reagent_containers/food/snacks/rogue/foodbase/decabun_raw
	name = "raw holy see bun"
	desc = "A piece of raw dough with the shape of a see amulet pressed onto it."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "decabun_raw"
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/decabun

/obj/item/reagent_containers/food/snacks/rogue/foodbase/zbun_raw
	name = "raw zun"
	desc = "A piece of raw dough with Zizo's mark pressed onto it."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "zbun_raw"
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/zbun

/obj/item/reagent_containers/food/snacks/rogue/decabun
	name = "holy see bun"
	desc = "A bun bearing the symbol of the Ten, undivided and ever whole. The only thing to possibly separate them would be a \
		helping of jam or marmalade."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "decabun"
	list_reagents = list(/datum/reagent/consumable/nutriment = SMALLDOUGH_NUTRITION)
	faretype = FARE_NEUTRAL
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("bread" = 1)
	bitesize = 3
	rotprocess = SHELFLIFE_EXTREME

/obj/item/reagent_containers/food/snacks/rogue/decabun_jamtallowed
	name = "jamtallowed holy see bun"
	desc = "A holy see bun, cruelly parted to be slathered with a spread of jamtallow. Separate, but joined in sweet unity."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "decabun_jamtallow"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_THREE_QUARTER_MEAL)
	faretype = FARE_LAVISH
	w_class = WEIGHT_CLASS_NORMAL
	bitesize = 4
	rotprocess = SHELFLIFE_EXTREME
	tastes = list("sweet-tarty jamminess" = 1, "decadent sweetness" = 1)
	eat_effect = /datum/status_effect/buff/greatsnackbuff

/obj/item/reagent_containers/food/snacks/rogue/decabun_marmaladed
	name = "marmaladed holy see bun"
	desc = "A holy see bun decorated in a tangy coating of marmalade. The tart flavor tends to give pause, \
		but the overall texture goes down smoothly."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "decabun_marmalade"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_THREE_QUARTER_MEAL)
	faretype = FARE_LAVISH
	w_class = WEIGHT_CLASS_NORMAL
	bitesize = 4
	rotprocess = SHELFLIFE_EXTREME
	tastes = list("sweetly-sour jamminess" = 1, "decadent tartness" = 1)
	eat_effect = /datum/status_effect/buff/greatsnackbuff

/obj/item/reagent_containers/food/snacks/rogue/zbun
	name = "zun"
	desc = "A bun bearing the terryble symbol of our Dame De L'oubli. It could be progressed with jam, marmalade, or a piece of dried westleach."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "zbun"
	list_reagents = list(/datum/reagent/consumable/nutriment = SMALLDOUGH_NUTRITION)
	faretype = FARE_NEUTRAL
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("bread" = 1)
	bitesize = 3
	rotprocess = SHELFLIFE_EXTREME

/obj/item/reagent_containers/food/snacks/rogue/zbun_jamtallow
	name = "jamtallowed zun"
	desc = "A zun, cruelly parted to be slathered with a spread of jamtallow. For its sacrifice of being cut open and its \
		internals stuffed with jam, it has become far, far more delicious."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "zbun_jamtallow"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_THREE_QUARTER_MEAL)
	faretype = FARE_LAVISH
	w_class = WEIGHT_CLASS_NORMAL
	bitesize = 4
	rotprocess = SHELFLIFE_EXTREME
	tastes = list("sweet-tarty jamminess" = 1, "decadent sweetness" = 1)
	eat_effect = /datum/status_effect/buff/greatsnackbuff

/obj/item/reagent_containers/food/snacks/rogue/zbun_marmalade
	name = "marmaladed zun"
	desc = "A zun, cruelly parted to be slathered with a spread of marmalade. For its sacrifice of being cut open and its \
		internals stuffed with marm, it has become far, far more delicious."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "zbun_marmalade"
	list_reagents = list(/datum/reagent/consumable/nutriment = SMALLDOUGH_NUTRITION)
	faretype = FARE_NEUTRAL
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("bread" = 1)
	bitesize = 3
	rotprocess = SHELFLIFE_EXTREME

/obj/item/reagent_containers/food/snacks/rogue/zbun_zyn
	name = "zyn"
	desc = "A peculiar creation invented by Ecclescials who ran out of parchments. A zun has been cleaved in half, and a westleach-leaf \
		stuffed within. It looks terrible, but surely tastes fine...?"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "zbun_zyn"
	list_reagents = list(/datum/reagent/consumable/nutriment = SMALLDOUGH_NUTRITION,
		/datum/reagent/drug/nicotine = 5)
	faretype = FARE_NEUTRAL
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("bread" = 1, "pipeweed" = 1)
	bitesize = 3
	rotprocess = SHELFLIFE_EXTREME

/obj/item/reagent_containers/food/snacks/rogue/challah
	name = "challah loaf"
	desc = "A Nshkormh loaf of bread, made from leavened dough and egg, the communities of Psydonites in the region continued its usage even during the Sun Dominion's banning of its creation for its 'rejection of Astratan butterness'."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "challah4"
	slices_num = 4
	bitesize = 5
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/challah_slice
	list_reagents = list(/datum/reagent/consumable/nutriment = DOUGH_NUTRITION)
	faretype = FARE_NEUTRAL
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("soft, pillowy eggdough" = 1)
	slice_batch = FALSE
	slice_sound = TRUE
	rotprocess = SHELFLIFE_LONG
	eat_effect = /datum/status_effect/buff/snackbuff

/obj/item/reagent_containers/food/snacks/rogue/challah_slice
	name = "sliced challah"
	desc = "Some would dip the slice into salt to complete the bread at this point, but it is what it is."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "challah_slice"
	faretype = FARE_NEUTRAL
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("soft, pillowy eggdough" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = SMALLDOUGH_NUTRITION)
	bitesize = 3
	rotprocess = SHELFLIFE_LONG
	dropshrink = 0.8
	eat_effect = /datum/status_effect/buff/snackbuff

/obj/item/reagent_containers/food/snacks/rogue/bulgur
	name = "bulgur"
	desc = "For thousands of yils, this humble pottage of chopped wheat kernels has fuelled Naledi. Might taste even more wholesome with a baked carrot or onions."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "bulgur_2"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)
	faretype = FARE_NEUTRAL
	tastes = list("humble, nutty starch kernels" = 1)
	rotprocess = SHELFLIFE_LONG
	eat_effect = /datum/status_effect/buff/snackbuff

/obj/item/reagent_containers/food/snacks/rogue/bulgur/onion
	name = "onion'd bulgur"
	desc = "With the addition of onions, the Bulgur has a certain savoury sweetness, which makes it go down all the easier. This is called 'Bulgur Ralindi' in Naledi, for their soldiers dine on it as standard fare, bulgur and onions keep well for a long time."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "bulgur_onion"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_THREE_QUARTER_MEAL)
	tastes = list("Mild, nutty kernels with caramelized savouriness" = 1)

/obj/item/reagent_containers/food/snacks/rogue/bulgur/carrot
	name = "carrot'd bulgur"
	desc = "Cubed and mixed together after baking and boiling, the carrot'd bulgur is a typical peasant meal in the desert, especially near the Bilomari, where the roots grow very well. It's called 'River Bulgur' for this reason."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "bulgur_carrot"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_THREE_QUARTER_MEAL)
	tastes = list("Mild, nutty kernels with soft, vegetal sweetness" = 1)

/obj/item/reagent_containers/food/snacks/rogue/bulgur/meal
	name = "bulgur meal"
	desc = "Bordering on decadence, this bulgur not only adds savoury, caramelized onions, but gently baked and cubed carrots. Truly, the pinnacle of desert agriculture, aside from the meals of the Malikat herself!"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "bulgur_meal"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_FULL_MEAL)
	tastes = list("Silky rich vegetal sweetness and wholesome, filling nuttiness" = 1)
	eat_effect = /datum/status_effect/buff/mealbuff
	faretype = FARE_FINE

/obj/item/reagent_containers/food/snacks/rogue/griddle_uncooked
	name = "griddle dough"
	desc = "A flat eggy mess of batter dough, desperate to be thrown onto a pan."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "griddle_uncooked"
	fried_type = /obj/item/reagent_containers/food/snacks/rogue/griddle
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/reagent_containers/food/snacks/rogue/griddle
	name = "griddles"
	desc = "Fluffy griddlecakes fried to perfection, plain yet delicious. They take well to a topping of sliced butter, honey, or a slice of chocolate left to melt atop them."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "griddle"
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	w_class = WEIGHT_CLASS_NORMAL
	bitesize = 4
	eat_effect = /datum/status_effect/buff/snackbuff
	tastes = list("fluffy and soft dough" = 1)
	rotprocess = SHELFLIFE_LONG

/obj/item/reagent_containers/food/snacks/rogue/griddle/fruit/apple
	name = "applegriddles"
	desc = "Fluffy griddlecakes fried to perfection, with a blanket of crunchy apple slices tucking the griddles in."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "griddleapple"
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	tastes = list("soft and fluffy dough" = 1, "caramelized apple slices" = 1)

/obj/item/reagent_containers/food/snacks/rogue/griddle/fruit/berry
	name = "berrygriddles"
	desc = "Fluffy griddlecakes fried to perfection, the area around each berry stained as if many beady eyes were staring back. Splendid!"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "griddleberry"
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	tastes = list("soft and fluffy dough" = 1, "sweet berry mash" = 1)

/obj/item/reagent_containers/food/snacks/rogue/griddle/fruit/lemon
	name = "lemongriddles"
	desc = "Fluffy griddlecakes fried to perfection and enough to make a bishop feel sour!"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "griddlelemon"
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	tastes = list("soft and fluffy dough" = 1, "sour lemon pulp" = 1)

/obj/item/reagent_containers/food/snacks/rogue/griddle/fruit/poisonberry
	name = "berrygriddles"
	desc = "Fluffy griddlecakes fried to perfection, the area around each berry stained as if many beady eyes were staring back. Splendid!"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "griddleberry"
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF, /datum/reagent/berrypoison = 5)
	tastes = list("soft and fluffy dough" = 1, "bitter berry mash" = 1)

/obj/item/reagent_containers/food/snacks/rogue/sandwich/ham_smoked
	name = "roast ham bread"
	desc = "A piece of bread with a fat slice of smoked ham atop. Said to move mountains with the delicious mixture of flavors alone."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "bread_ham"
	tastes = list("smoky ham" = 1,"bread" = 1)
	rotprocess = null
