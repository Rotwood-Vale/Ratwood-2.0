/obj/item/reagent_containers/food/snacks/grown/beans
	name = "beans"
	desc = "A staple in distant lands. Said to induce gassiness within some individuals."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "beans"
	seed = /obj/item/seeds/beans
	filling_color = "#471b1b"
	bitesize_mod = 2
	list_reagents = list(/datum/reagent/consumable/nutriment = 4)
	tastes = list("beans" = 1)

/obj/item/reagent_containers/food/snacks/grown/lentils
	name = "lentils"
	desc = "Multicolored seeds that taste ever so slightly different, despite originating from the same plant. A delight from faraway lands."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "lentils"
	seed = /obj/item/seeds/lentils
	filling_color = "#803f3f"
	bitesize_mod = 2
	list_reagents = list(/datum/reagent/consumable/nutriment = 4)
	tastes = list("lentils" = 1)

/obj/item/reagent_containers/food/snacks/grown/fruit/tomato_sauce
	name = "tomato sauce"
	desc = "A smooth, ready-made sauce of crushed tomato. Its juicy, sweet-tart flavor pairs perfectly with noodles, second only to pesto."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "tomato_sauce"
	seed = null
	tastes = list("to" = 1, "ma" = 1)

/obj/item/reagent_containers/food/snacks/grown/maize
	name = "maize"
	desc = "A cob of maize. Mill it into cornmeal, or roast it whole."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "maize"
	seed = /obj/item/seeds/maize
	filling_color = "#F0E68C"
	bitesize_mod = 2
	list_reagents = list(/datum/reagent/consumable/nutriment = 4)
	tastes = list("corn" = 1)
	grind_results = list(/datum/reagent/floure = 10)
	mill_result = /obj/item/reagent_containers/powder/cornmeal
	fried_type = /obj/item/reagent_containers/food/snacks/rogue/grilledcorn

/obj/item/reagent_containers/food/snacks/rogue/bulgur_raw
	name = "raw bulgur"
	desc = "Chopped and ground kernels of foreign cuisine, waiting to bloom in heat and steam... Add water first."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "bulgur"
	gender = PLURAL
	filling_color = "#a79d48"
	tastes = list("chalk" = 1)

/obj/item/reagent_containers/food/snacks/rogue/bulgur_wet
	name = "washed bulgur"
	desc = "Ready to be steamed!"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "bulgur_wet"
	gender = PLURAL
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/bulgur
