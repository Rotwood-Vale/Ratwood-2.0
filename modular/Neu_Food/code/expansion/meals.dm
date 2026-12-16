/obj/item/reagent_containers/food/snacks/rogue/etruscalad
	name = "etruscalad"
	desc = "A crunchy, bitter salad with Etruscan origins. A staple food amidst both the rich and the poor, though not nearly as hearty on its own without any meat or cheese."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "etruscalad"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)
	tastes = list("earthiness" = 1, "tomato" = 1, "cabbage" = 3)
	faretype = FARE_FINE
	rotprocess = SHELFLIFE_DECENT
	eat_effect = /datum/status_effect/buff/snackbuff

/obj/item/reagent_containers/food/snacks/rogue/dressed_etruscalad
	name = "dressed etruscalad"
	desc = "A delicious végétal salad with a wicked crunch, topped with a sour vinaigrette which has radically transformed the cabbage's taste and color. The centerpiece of any good Etruscan lunch."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "etruscalad_dressed"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)
	tastes = list("ripe cabbage" = 1, "tomato" = 1, "vinegar" = 1)
	faretype = FARE_LAVISH
	rotprocess = SHELFLIFE_DECENT
	eat_effect = /datum/status_effect/buff/greatsnackbuff

/obj/item/reagent_containers/food/snacks/rogue/royal_etruscalad
	name = "royal etruscalad"
	desc = "A pidgin végétal dish known to have served as appetizer in many a meal for the old Mad Duke; a crunchy, vinegary etruscalad is topped with flaky cubed toast slices. Excessive and delicious."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "etruscalad_royal"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_THREE_QUARTER_MEAL)
	tastes = list("ripe cabbage" = 1, "tomato" = 1, "vinegar" = 1, "croutons" = 1)
	faretype = FARE_LAVISH
	rotprocess = SHELFLIFE_DECENT
	eat_effect = /datum/status_effect/buff/greatmealbuff

/obj/item/reagent_containers/food/snacks/rogue/pesto
	name = "pesto"
	desc = "A luxurious local blend of rocknut, oil, and garlick. A blend invented by immigrants from Navarno. It's best served in a noodle dish."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "pesto"
	tastes = list("fresh nutty savoriness" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/water/blessed = 1, /datum/reagent/drug/nicotine = 1, /datum/reagent/consumable/acorn_powder = 4)

/obj/item/reagent_containers/food/snacks/rogue/mujadara
	name = "mujadara"
	desc = "Mujadara, oh Amarinde of meals! White rice, cooked with a little bite! Lentils, the nutty richness of Psydon's love! Truly, you are the second of all meals, a delight to nobility, to warscholars, to all that is good. Mujadara! Unchanged for a thousand yils! There is no reason to improve on near-perfection!"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "mujadara"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_THREE_QUARTER_MEAL)
	faretype = FARE_FINE
	tastes = list("savoury and earthy sweetness, layered with a wholesome filling mouthfeel" = 1)
	rotprocess = SHELFLIFE_LONG
	eat_effect = /datum/status_effect/buff/mealbuff

/obj/item/reagent_containers/food/snacks/rogue/mujadara_meal
	name = "mujadara meal"
	desc = "Mujadara Malikat! Queen-Empress of all meals! None can compare to you... Your lentils, unsplit and nutty, your rice, cooked with a little bite! Your onions, giving you your divine sweetness! May kings fall to their knees and weep from joy to receive a bowl of you. Truly, you are regal and blessed by HIM."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "mujadara_meal"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_FULL_MEAL)
	faretype = FARE_LAVISH
	tastes = list("savoury, earthy-warm sweetness, layered with a nutty wholesomeness" = 1)
	rotprocess = SHELFLIFE_EXTREME
	eat_effect = /datum/status_effect/buff/greatmealbuff

/obj/item/reagent_containers/food/snacks/rogue/omelette_raw
	name = "raw omelette"
	desc = "Beaten eggs, ready for the pan."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "omeletteraw"
	fried_type = /obj/item/reagent_containers/food/snacks/rogue/omelette
	rotprocess = SHELFLIFE_SHORT
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/reagent_containers/food/snacks/rogue/omelette_raw_onion
	name = "raw onion omelette"
	desc = "Beaten eggs with chopped onion, ready for the pan."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "omeletteraw_onion"
	fried_type = /obj/item/reagent_containers/food/snacks/rogue/omelette_veggie
	rotprocess = SHELFLIFE_SHORT
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/reagent_containers/food/snacks/rogue/omelette_raw_veggie
	name = "raw vegetable omelette"
	desc = "Beaten eggs loaded with onion and greens, ready for the pan."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "omeletteraw_veggie"
	fried_type = /obj/item/reagent_containers/food/snacks/rogue/omelette_veggie
	rotprocess = SHELFLIFE_SHORT
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/reagent_containers/food/snacks/rogue/omelette_raw_meat
	name = "raw meat omelette"
	desc = "Beaten eggs mixed with meat, ready for the pan."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "omeletteraw_meat"
	fried_type = /obj/item/reagent_containers/food/snacks/rogue/omelette_meat
	rotprocess = SHELFLIFE_SHORT
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/reagent_containers/food/snacks/rogue/omelette
	name = "omelette"
	desc = "A fluffy omelette."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "omelette"
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_FULL_MEAL)
	rotprocess = SHELFLIFE_DECENT
	slices_num = 4
	slice_batch = TRUE
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/omelette_slice
	slice_sound = TRUE
	eat_effect = /datum/status_effect/buff/snackbuff
	tastes = list("egg" = 1)

/obj/item/reagent_containers/food/snacks/rogue/omelette_slice
	name = "omelette slice"
	desc = "A wedge of fluffy omelette."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "omelette_slice"
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)
	rotprocess = SHELFLIFE_DECENT
	tastes = list("egg" = 1)

/obj/item/reagent_containers/food/snacks/rogue/omelette_veggie
	name = "vegetable omelette"
	desc = "An omelette packed with onion and greens."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "omelette_veggie"
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_QUARTER)
	rotprocess = SHELFLIFE_DECENT
	slices_num = 4
	slice_batch = TRUE
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/omelette_veggie_slice
	slice_sound = TRUE
	eat_effect = /datum/status_effect/buff/mealbuff
	tastes = list("egg" = 1, "vegetables" = 1)

/obj/item/reagent_containers/food/snacks/rogue/omelette_veggie_slice
	name = "vegetable omelette slice"
	desc = "A hearty wedge of vegetable omelette."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "omelette_veggie_slice"
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)
	rotprocess = SHELFLIFE_DECENT
	tastes = list("egg" = 1, "vegetables" = 1)

/obj/item/reagent_containers/food/snacks/rogue/omelette_meat
	name = "meat omelette"
	desc = "An omelette rich with meat."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "omelette_meat"
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	rotprocess = SHELFLIFE_DECENT
	slices_num = 4
	slice_batch = TRUE
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/omelette_meat_slice
	slice_sound = TRUE
	eat_effect = /datum/status_effect/buff/mealbuff
	tastes = list("egg" = 1, "minced meat" = 1)

/obj/item/reagent_containers/food/snacks/rogue/omelette_meat_slice
	name = "meat omelette slice"
	desc = "A savory wedge of minced meat omelette."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "omelette_meat_slice"
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)
	rotprocess = SHELFLIFE_DECENT
	tastes = list("egg" = 1, "minced meat" = 1)

/obj/item/reagent_containers/food/snacks/rogue/filetmeal
	list_reagents = list(/datum/reagent/consumable/nutriment = MEATSLAB_NUTRITION)
	faretype = FARE_FINE
	portable = FALSE
	warming = 5 MINUTES
	rotprocess = SHELFLIFE_DECENT
	eat_effect = /datum/status_effect/buff/mealbuff
	drop_sound = 'sound/foley/dropsound/gen_drop.ogg'

/obj/item/reagent_containers/food/snacks/rogue/filetmeal/cucumber
	name = "filet with cucumber"
	desc = "A cooked fish fillet paired with sliced raw cucumber. The cucumber has a refreshing and crisp taste. Amongst the Kazengunese and Lingyuese, this is preferably served with some herbs and vinegar to make it light and refreshing. In the Vale, local herbs like oregano and thyme are usually sprinkled on top."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "filet_cucumber"
	tastes = list("flaky fish" = 1, "cucumber" = 1)

/obj/item/reagent_containers/food/snacks/rogue/filetmeal/ducal
	name = "ducal filet"
	desc = "Fish fried and coated in pepper and garlick. The garlick gives a savory kick to the fish and neutralizes the fishy odor, and the pepper adds a bit of heat. The preferred way of royalty to eat fish since time immemorial in the Vale."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "filet_ducal"
	tastes = list("flaky fish" = 1, "pepper" = 1, "garlick" = 1)
	faretype = FARE_LAVISH
	eat_effect = /datum/status_effect/buff/greatmealbuff

/obj/item/reagent_containers/food/snacks/rogue/filetmeal/honey
	name = "honeyed filet"
	desc = "Fish filets served with sweet honey. Often used with firm fishes like sturgeons or salmon to complement its rich taste. It is a popular Gronnic and Grenzelhoftian dish."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "filet_honey"
	tastes = list("flaky fish" = 1, "honey" = 1)

/obj/item/reagent_containers/food/snacks/rogue/filetmeal/jacksberry
	name = "filet with jacksberries"
	desc = "A sweet and tangy combination of jackberries with fish fillet. Sometimes served with salmons, as appropriate for a bear, or served with lighter fishes. It is said to be a Gronnic dish, but is also popular in the Vale particularly in the south due to its symbolic association with the first Bishop of the Valen church. It is also widely believed to be a 'pious' dish as it combines the domain of Dendor and Abyssor."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "filet_jacksberry"
	tastes = list("flaky fish" = 1, "jacksberries" = 1)

/obj/item/reagent_containers/food/snacks/rogue/filetmeal/onion
	name = "filet with onion"
	desc = "A simple and delicious preparation of fish filet with fried onions, which counters the fishy smell and adds a bit of sweetness and aroma to the dish."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "filet_onion"
	tastes = list("flaky fish" = 1, "onion" = 1)

/obj/item/reagent_containers/food/snacks/rogue/filetmeal/potato
	name = "filet with potatoes"
	desc = "A staple in the north in Rosawood amongst the Rossan elves. Lean fish fillets served with a side of roasted potatoes."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "filet_potato"
	tastes = list("flaky fish" = 1, "potato" = 1)

/obj/item/reagent_containers/food/snacks/rogue/filetmeal/tomato
	name = "filet with tomato"
	desc = "Tomatoes have a savory and acidic taste to them, making them exceptionally suitable for pairing with fish that has a mild taste. It is particularly popular amongst the Etruscan as a pairing."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "filet_tomato"
	tastes = list("flaky fish" = 1, "tomato" = 1)

/obj/item/reagent_containers/food/snacks/rogue/plaicepepper
	name = "peppered plaice"
	desc = "Plaice! A fish found in abundance and yet with delicious and delicate flesh. Adding pepper makes it properly suited for noble tastes."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "plaice_pepper"
	tastes = list("warm fish" = 1, "pepper" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	faretype = FARE_LAVISH
	portable = FALSE
	warming = 5 MINUTES
	rotprocess = SHELFLIFE_DECENT
	eat_effect = /datum/status_effect/buff/mealbuff
	drop_sound = 'sound/foley/dropsound/gen_drop.ogg'

/obj/item/reagent_containers/food/snacks/rogue/plaicepepper/ducal
	name = "ducal plaice"
	desc = "Pepper alone may elevate the plaice, but the addition of garlick lends the dish some much needed complexity for the discerning gourmet."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "plaice_ducal"
	tastes = list("warm fish" = 1, "pepper" = 1, "garlick" = 1)
	faretype = FARE_LAVISH
	eat_effect = /datum/status_effect/buff/greatmealbuff

/obj/item/reagent_containers/food/snacks/rogue/sunnyonion
	name = "sunny with onion"
	desc = "The addition of fried onions adds savoriness and aroma to a troublesome, furtive, tiny fish full of bone and lacking in meat."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "sunny_onion"
	tastes = list("warm fish" = 1, "onion" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	faretype = FARE_NEUTRAL
	portable = FALSE
	warming = 5 MINUTES
	rotprocess = SHELFLIFE_DECENT
	eat_effect = /datum/status_effect/buff/mealbuff
	drop_sound = 'sound/foley/dropsound/gen_drop.ogg'

/obj/item/reagent_containers/food/snacks/rogue/sunnypepper
	name = "peppered sunny"
	desc = "Sunny, the furtive and abundant fish that seeks Astrata's light, considered a poor man's fish, is much elevated with the proper addition of pepper. It is a simple dish that is a staple in Raneshen, where pepper is cheap."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "sunny_pepper"
	tastes = list("warm fish" = 1, "pepper" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	faretype = FARE_NEUTRAL
	portable = FALSE
	warming = 5 MINUTES
	rotprocess = SHELFLIFE_DECENT
	eat_effect = /datum/status_effect/buff/mealbuff
	drop_sound = 'sound/foley/dropsound/gen_drop.ogg'

/obj/item/reagent_containers/food/snacks/rogue/sunnypepper/ducal
	name = "ducal sunny"
	desc = "How to elevate a humble fish to a dish fit for the Duke? Add garlick on top of pepper. And besides, what more fitting fish for the blessed of Astrata than a fish named sunny? It is said that nobles really prefer any other fish, but a peppered and garlicked sunny is always presented at most feasts due to its symbolic value."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "sunny_ducal"
	tastes = list("warm fish" = 1, "pepper" = 1, "garlick" = 1)
	faretype = FARE_FINE
	eat_effect = /datum/status_effect/buff/greatmealbuff

/obj/item/reagent_containers/food/snacks/rogue/sunnypotato
	name = "sunny with potatoes"
	desc = "A poor, bait fish served with potatoes, making for a proper peasant's meal. A common staple amongst coastal Valens. But even peasants would prefer to eat any other fish."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "sunny_potato"
	tastes = list("warm fish" = 1, "potato" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	faretype = FARE_NEUTRAL
	portable = FALSE
	warming = 5 MINUTES
	rotprocess = SHELFLIFE_DECENT
	eat_effect = /datum/status_effect/buff/mealbuff
	drop_sound = 'sound/foley/dropsound/gen_drop.ogg'

/obj/item/reagent_containers/food/snacks/rogue/wienerstick
	name = "wiener on a stick"
	desc = "Delicious flesh stuffed in an intestine casing, impaled onto a stick, enjoyed both at circuses and on the march by Grenzelhoft soldiers."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "griddlewiener_step1"
	faretype = FARE_NEUTRAL
	bonus_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)
	tastes = list("tender wiener" = 1)
	cooked_smell = /datum/pollutant/food/fried_sausage
	rotprocess = SHELFLIFE_EXTREME

/obj/item/reagent_containers/food/snacks/rogue/griddlewiener
	name = "griddlewiener"
	desc = "A deep-fried sausage, tucked into a griddle blanket, beloved by all, especially during the Harvest Festival."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "griddleweiner"
	faretype = FARE_LAVISH
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_MEALS)
	bitesize = 4
	tastes = list("fluffy griddlecake" = 1, "tender wiener" = 1)
	cooked_type = null
	eat_effect = /datum/status_effect/buff/greatsnackbuff
	rotprocess = SHELFLIFE_LONG
