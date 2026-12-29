/obj/item/reagent_containers/food/snacks/rogue/lasagna
	name = "lasagna"
	desc = "Stacked pasta sheets layered with fresh marinara, made with limited ingredients. One might call this Navarno, but even there the Montecarinan style is the norm."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "lasagna"
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_QUARTER)
	tastes = list("richly smooth and salty tomatoes" = 1, "soft noodle sheets" = 1)
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = /datum/status_effect/buff/mealbuff
	rotprocess = SHELFLIFE_LONG
	cooked_smell = /datum/pollutant/food/bread

/obj/item/reagent_containers/food/snacks/rogue/lasagna_white
	name = "white lasagna"
	desc = "Stacked pasta sheets layered with béchamel sauce and melted cheese. Lasagna was brought to Valoria by a Montecarinan royal chef, but the price of tomatoes made locals forgo it for a very Otavan white sauce."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "lasagna_white"
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_QUARTER)
	tastes = list("smooth béchamel sauce" = 1, "cheesy noodle sheets" = 1)
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = /datum/status_effect/buff/mealbuff
	rotprocess = SHELFLIFE_LONG
	cooked_smell = /datum/pollutant/food/bread

/obj/item/reagent_containers/food/snacks/rogue/lasagna_redwhite
	name = "cheesy lasagna"
	desc = "Pasta sheets decadently stacked with marinara and cheese, something so simple has no right to be so rich. The condottieri and captains of Montecarina's royal navy hate leaving port, not knowing when next they can gorge on this soldiery pasta loaf of cheese and sauce."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "lasagna_redwhite"
	faretype = FARE_LAVISH
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_MEALS)
	tastes = list("richly smooth and salty tomatoes" = 1, "garlicky rocknut pesto between noodle sheets" = 1)
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = /datum/status_effect/buff/greatmealbuff
	rotprocess = SHELFLIFE_LONG
	cooked_smell = /datum/pollutant/food/bread

/obj/item/reagent_containers/food/snacks/rogue/lasagna_pesto
	name = "pesto lasagna"
	desc = "Pasta sheets elegantly stacked with pesto neatly spread between. Its taste can only be described as 'zig-like', the rocknut in the pesto seeming to boil from the heat. This version is even more loved by Valen nobles, though visiting Montecarinan signoria-bloods are known occasionally to be offended at the taste."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "lasagna_pesto"
	faretype = FARE_LAVISH
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_QUARTER, /datum/reagent/consumable/acorn_powder = 4, /datum/reagent/drug/nicotine = 4)
	tastes = list("richly smooth and salty tomatoes" = 1, "melted cheese between noodle sheets" = 1)
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = /datum/status_effect/buff/greatmealbuff
	rotprocess = SHELFLIFE_LONG
	cooked_smell = /datum/pollutant/food/bread

/obj/item/reagent_containers/food/snacks/rogue/markook
	name = "markook"
	desc = "Grilled in a pan, this has become a thin loaf of chewy, crisped bread. Made to be stacked en masse, these delightful starch disks are a staple of any Naledi extended family dinner. It's a sign of bad times when there aren't any leftovers."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "markook"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_THREE_QUARTER_MEAL)
	faretype = FARE_NEUTRAL
	tastes = list("bread, crispiness" = 1)
	rotprocess = SHELFLIFE_LONG
	eat_effect = /datum/status_effect/buff/snackbuff

/obj/item/reagent_containers/food/snacks/rogue/durum_bulgur
	name = "bulgur-stuffed dürüm"
	desc = "A humble representative of a staple food in Naledi kitchens, the dürüm roll stuffed with cabbage and bulgur. Vegetarian Yogis swear upon it being the epitome of Psydon's love still in the world, as it is undeniably filling and pleasant to the tongue..."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "durum_bulgur"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_FULL_MEAL)
	faretype = FARE_NEUTRAL
	tastes = list("nutty, savoury bread, with a pleasant chew" = 1)
	rotprocess = SHELFLIFE_LONG
	eat_effect = /datum/status_effect/buff/snackbuff

/obj/item/reagent_containers/food/snacks/rogue/durum_poultry_bulgur
	name = "poultry-stuffed dürüm"
	desc = "A dürüm commonly prepared for celebrations, ranging from a Djinn's banishment, a wedding among the peasantry or an observance day of Psydon. A Malikat of old demanded that every peasant should have one of those a week, and faithful Caliphs ensure this reality to this dae."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "durum_poultry_bulgur"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	faretype = FARE_FINE
	tastes = list("tender, juicy birdmeat, wrapped in crispy chewiness and nutty sweetness" = 1)
	rotprocess = SHELFLIFE_EXTREME
	eat_effect = /datum/status_effect/buff/mealbuff

/obj/item/reagent_containers/food/snacks/rogue/durum_mince_cabbage
	name = "meat-stuffed dürüm"
	desc = "The Shah of dürüms, the roll to end all rolls. Shaved, spiced meat rolled with shredded cabbage and grilled to tender perfection, this culinary delight is the reward of good work, a djinn kill among nobility or simply enjoying lyfe to its fullest."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "durum_mince_cabbage"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	faretype = FARE_FINE
	tastes = list("delectably spiced, fat-dripping meat in a crispy bread and tender vegetal sweetness" = 1)
	rotprocess = SHELFLIFE_EXTREME
	eat_effect = /datum/status_effect/buff/mealbuff

/obj/item/reagent_containers/food/snacks/rogue/durum_beans_mince
	name = "meat-stuffed dürüm"
	desc = "The Caliph of dürüms, the roll to be second of all rolls. Shaved, spiced meat rolled with a helping of cooked beans as filler and grilled to tender perfection, this culinary delight is made to bulk soldiers with muscle and give fuel to hard labourers and artisans. This is a meal to put some beef to your frame."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "durum_mince_beans"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	faretype = FARE_FINE
	tastes = list("delectably spiced, fat-dripping meat, loaded with chewy and filling bite" = 1)
	rotprocess = SHELFLIFE_EXTREME
	eat_effect = /datum/status_effect/buff/mealbuff

/obj/item/reagent_containers/food/snacks/rogue/durum_cheese_beans
	name = "cheese-and-beans dürüm"
	desc = "An immigrant to the House of dürüm rolls, this delight has been cooked with gooey, rich cheese slices, which have melted with the beans to a delightful mass filling the bread roll. After the Otavan crusades, when relations reached a detente, this alteration was created for Inquisitorial envoys to Naledi. Their enthusiasm for eating them has spread to both nations, making cheese one of the primary imports into Veralun."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "durum_cheese_beans"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	faretype = FARE_LAVISH
	tastes = list("cheesy, chewy richness wrapped in crispy bread" = 1)
	rotprocess = null
	eat_effect = /datum/status_effect/buff/greatmealbuff

/obj/item/reagent_containers/food/snacks/rogue/noodles
	name = "noodles"
	desc = "Tasteless wet noodles, while the truly desperate could eat this as is, some sauce might be in order."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "noodle"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)
	faretype = FARE_NEUTRAL
	w_class = WEIGHT_CLASS_TINY
	tastes = list("bland noodles" = 1)
	bitesize = 2
	rotprocess = SHELFLIFE_EXTREME
	cooked_smell = /datum/pollutant/food/bread

/obj/item/reagent_containers/food/snacks/rogue/sheetnoodles
	name = "sheet noodles"
	desc = "Tasteless wet sheet noodles. Oh. You can't stack cheese or sauce on this... It's ruined."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "sheetnoodle"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)
	faretype = FARE_NEUTRAL
	w_class = WEIGHT_CLASS_TINY
	tastes = list("bland disappointment" = 1)
	bitesize = 2
	rotprocess = SHELFLIFE_EXTREME
	cooked_smell = /datum/pollutant/food/bread

/obj/item/reagent_containers/food/snacks/rogue/spaghetti
	name = "spaghetti"
	desc = "Noodles mixed with fresh marinara, beloved by the Etruscan isles. It's said that Navarno cuisine is as rich as it is poor, and its scarce ingredients were a necessity before its unification with Montecarina."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "spaghetti"
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_FULL_MEAL)
	tastes = list("richly smooth and salty tomatoes" = 1, "al dente noodles" = 1)
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = /datum/status_effect/buff/snackbuff
	rotprocess = SHELFLIFE_DECENT
	cooked_smell = /datum/pollutant/food/bread

/obj/item/reagent_containers/food/snacks/rogue/spaghetti_pesto
	name = "pesto spaghetti"
	desc = "Noodles mixed with a spiced refined sauce made from smoky rocknut and garlick. A cultural blend of Valen improvisation and Navarno ingenuity."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "spaghetti_pesto"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_FULL_MEAL, /datum/reagent/consumable/acorn_powder = 4, /datum/reagent/drug/nicotine = 1)
	faretype = FARE_LAVISH
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("nutty, herby, and garlicky sauce"=1, "al dente noodles" = 1)
	eat_effect = /datum/status_effect/buff/greatsnackbuff
	rotprocess = SHELFLIFE_DECENT
	cooked_smell = /datum/pollutant/food/bread

/obj/item/reagent_containers/food/snacks/rogue/eggdough
	name = "eggdough"
	desc = "Without tradition, legacy is left solivagant."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "eggdough"
	color = "#feffc1"
	slices_num = 2
	slice_batch = TRUE
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/eggdoughslice
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/challah
	cooked_smell = /datum/pollutant/food/bread
	w_class = WEIGHT_CLASS_NORMAL
	slice_sound = TRUE

/obj/item/reagent_containers/food/snacks/rogue/eggdoughslice
	name = "eggdough piece"
	desc = "A slice of childhood, to remember one's roots."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "eggdoughslice"
	color = "#feffc1"
	slices_num = 0
	cooked_smell = /datum/pollutant/food/bread
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/reagent_containers/food/snacks/rogue/eggdoughnoodles
	name = "uncooked noodles"
	desc = "A bundle of soft and wobbly uncooked noodles, ready to make dreams come true."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "eggdoughnoodle"
	color = "#feffc1"
	cooked_smell = /datum/pollutant/food/bread
	w_class = WEIGHT_CLASS_NORMAL
	boiled_type = /obj/item/reagent_containers/food/snacks/rogue/noodles

/obj/item/reagent_containers/food/snacks/rogue/eggdoughsheetnoodles
	name = "uncooked sheet noodles"
	desc = "Flat sheets of sheet noodles, ready to be mixed with sauce and/or cheese."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "eggdoughsheetnoodle"
	color = "#feffc1"
	slices_num = 0
	cooked_smell = /datum/pollutant/food/bread
	w_class = WEIGHT_CLASS_NORMAL
	boiled_type = /obj/item/reagent_containers/food/snacks/rogue/sheetnoodles

/obj/item/reagent_containers/food/snacks/rogue/eggdoughsheetnoodles_red
	name = "uncooked red lasagna"
	desc = "Flat sheets of sheet noodles smothered in tomato sauce, ready to be cooked in the oven or have cheese added."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "eggdoughsheetnoodle_red"
	color = "#feffc1"
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/lasagna
	cooked_smell = /datum/pollutant/food/bread
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/reagent_containers/food/snacks/rogue/eggdoughsheetnoodles_white
	name = "uncooked white lasagna"
	desc = "Flat sheets of sheet noodles smothered in cheese, Valorian style, ready to be cooked in the oven or have sauce added."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "eggdoughsheetnoodle_white"
	color = "#feffc1"
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/lasagna_white
	cooked_smell = /datum/pollutant/food/bread
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/reagent_containers/food/snacks/rogue/eggdoughsheetnoodles_redwhite
	name = "uncooked red and white lasagna"
	desc = "Flat sheets of sheet noodles smothered in cheese and sauce, Montecarinan style, ready to be cooked in the oven."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "eggdoughsheetnoodle_redwhite"
	color = "#feffc1"
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/lasagna_redwhite
	cooked_smell = /datum/pollutant/food/bread
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/reagent_containers/food/snacks/rogue/eggdoughsheetnoodles_pesto
	name = "uncooked pesto lasagna"
	desc = "Flat sheets of sheet noodles spread with pesto, the Valen style, ready to be cooked in the oven."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "eggdoughsheetnoodle_pesto"
	color = "#feffc1"
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/lasagna_pesto
	cooked_smell = /datum/pollutant/food/bread
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/reagent_containers/food/snacks/rogue/durumdough
	name = "dürümdough"
	desc = "Flattened enough to be almost as thin as a glass-pane, this dough needs a delicate hand to be handled, it will cook quickly."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "durum"
	slices_num = null
	slice_batch = FALSE
	slice_path = null
	w_class = WEIGHT_CLASS_NORMAL
	slice_sound = TRUE
	tastes = list("raw, unleavened dough" = 1)
	fried_type = /obj/item/reagent_containers/food/snacks/rogue/markook

/obj/item/reagent_containers/food/snacks/rogue/foodbase/durum_bulgur
	name = "bulgur-stuffed dürümdough"
	desc = "The peasant's dürüm, yet unfinished. The epitome of hardy survival, or a vegetarian lifestyle of some more stringent Yogis."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "durum_bulgur_2"
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = null
	cooked_smell = /datum/pollutant/food/bread
	fried_type = /obj/item/reagent_containers/food/snacks/rogue/durum_bulgur

/obj/item/reagent_containers/food/snacks/rogue/foodbase/durum_poultry
	name = "poultry-stuffed dürümdough"
	desc = "A dürüm stuffed with delectable tender frybird. What shall we celebrate today, friend? It lacks some filling... Bulgur would lend itself well."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "durum_poultry"
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = null
	cooked_smell = /datum/pollutant/food/fried_meat

/obj/item/reagent_containers/food/snacks/rogue/foodbase/durum_poultry_bulgur
	name = "poultry bulgur-stuffed dürümdough"
	desc = "A dürüm stuffed with delectable tender frybird. What shall we celebrate today, friend?"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "durum_poultry_bulgur_2"
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = null
	cooked_smell = /datum/pollutant/food/fried_meat
	fried_type = /obj/item/reagent_containers/food/snacks/rogue/durum_poultry_bulgur

/obj/item/reagent_containers/food/snacks/rogue/foodbase/durum_mince
	name = "mince-stuffed dürümdough"
	desc = "Shaped and shaved flesh gristle and spices, surrounded by a starchy blanket. An ascension cannot be postponed indefinitely. This culinary alchemy requires still some filler... Cabbage or beans will suffice."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "durum_mince"
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = null
	cooked_smell = /datum/pollutant/food/fried_meat

/obj/item/reagent_containers/food/snacks/rogue/foodbase/durum_cabbage
	name = "cabbage-stuffed dürümdough"
	desc = "Leafy greenness, surrounded by a starchy blanket. An ascension cannot be postponed indefinitely. This culinary alchemy requires still some filler... Minced meat will suffice."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "durum_cabbage"
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = null
	cooked_smell = /datum/pollutant/food/fried_meat

/obj/item/reagent_containers/food/snacks/rogue/foodbase/durum_mince_cabbage
	name = "mince cabbage-stuffed dürümdough"
	desc = "Shaped and shaved flesh gristle and spices, surrounded by a starchy blanket. An ascension cannot be postponed indefinitely."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "durum_mince_cabbage_2"
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = null
	cooked_smell = /datum/pollutant/food/fried_meat
	fried_type = /obj/item/reagent_containers/food/snacks/rogue/durum_mince_cabbage

/obj/item/reagent_containers/food/snacks/rogue/foodbase/durum_beans
	name = "bean-stuffed dürümdough"
	desc = "A humble set of red beans, surrounded by a starchy blanket. An ascension cannot be postponed indefinitely. This culinary alchemy requires still some filler... Cheese or mince will suffice."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "durum_beans"
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = null
	cooked_smell = /datum/pollutant/food/bread

/obj/item/reagent_containers/food/snacks/rogue/foodbase/durum_beans_mince
	name = "bean mince-stuffed dürümdough"
	desc = "Shaped and shaved flesh gristle and spices, surrounded by a starchy blanket. An ascension cannot be postponed indefinitely."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "durum_mince_beans_2"
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = null
	cooked_smell = /datum/pollutant/food/fried_meat
	fried_type = /obj/item/reagent_containers/food/snacks/rogue/durum_beans_mince

/obj/item/reagent_containers/food/snacks/rogue/foodbase/durum_cheese
	name = "cheese-stuffed dürümdough"
	desc = "A miracle of controlled rot, combined with the alchemy of starch. Now heat as a catalyst and it is complete. Or... Well, it still needs a filler. Beans?"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "durum_cheese"
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = null
	cooked_smell = /datum/pollutant/food/pastry

/obj/item/reagent_containers/food/snacks/rogue/foodbase/durum_cheese_beans
	name = "cheese bean-stuffed dürümdough"
	desc = "A miracle of controlled rot, combined with the alchemy of starch. Now heat as a catalyst and it is complete."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "durum_cheese_beans_2"
	w_class = WEIGHT_CLASS_NORMAL
	eat_effect = null
	cooked_smell = /datum/pollutant/food/pastry
	fried_type = /obj/item/reagent_containers/food/snacks/rogue/durum_cheese_beans
