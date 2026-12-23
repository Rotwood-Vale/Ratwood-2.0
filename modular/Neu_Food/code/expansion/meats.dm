/obj/item/reagent_containers/food/snacks/rogue/mett
	name = "grenzel mett"
	desc = "A popular topping for bread in Grenzelhoft, while simply bizarre to people from the Vale."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "mett_minced"
	bitesize = 3
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/mett/slice
	slices_num = 3
	slice_batch = TRUE
	slice_sound = TRUE
	eat_effect = null
	rotprocess = SHELFLIFE_TINY
	faretype = FARE_POOR
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_THREE_QUARTER_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/mett/slice
	name = "grenzel mett"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "mett_slice"
	bitesize = 1
	slices_num = null
	slice_path = null
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/ribs_raw
	name = "raw ribs"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "raw_ribs"
	slices_num = 1
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/meat/mince/beef
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/ribrack
	fried_type = /obj/item/reagent_containers/food/snacks/rogue/ribrack

/obj/item/reagent_containers/food/snacks/rogue/ribrack
	name = "cooked rib rack"
	desc = "Meat that's still attached to the bone, so you can both feel like a beast AND keep your fingers clean."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "ribs"
	dropshrink = 1
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/rib
	drop_sound = 'sound/foley/dropsound/food_drop.ogg'
	w_class = WEIGHT_CLASS_NORMAL
	slice_batch = FALSE
	slice_sound = TRUE
	faretype = FARE_NEUTRAL
	rotprocess = SHELFLIFE_DECENT
	foodtype = MEAT
	tastes = list("supple cooked meat" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_FULL_MEAL)
	slices_num = 4

/obj/item/reagent_containers/food/snacks/rogue/ribrack/honey
	name = "glazed rib rack"
	desc = "Sometimes even Graggarites want some luxury."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "honey_ribs"
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/rib/honey
	faretype = FARE_FINE
	foodtype = MEAT | SUGAR
	tastes = list("supple cooked meat" = 1, "honey glaze" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
	eat_effect = /datum/status_effect/buff/snackbuff
	slices_num = 4

/obj/item/reagent_containers/food/snacks/rogue/rib
	name = "rib"
	desc = "A single rib, the meat easily falls off the bone."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "ribs_slice"
	eat_effect = null
	dropshrink = 0.8
	tastes = list("supple cooked meat" = 1)
	slices_num = 0
	foodtype = MEAT
	rotprocess = SHELFLIFE_DECENT
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/rib/honey
	name = "glazed rib"
	desc = "A single glazed rib, the meat easily falls off the bone."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "honey_ribs_slice"
	tastes = list("supple cooked meat" = 1)
	foodtype = MEAT | SUGAR
	rotprocess = SHELFLIFE_DECENT
	faretype = FARE_FINE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)
	eat_effect = /datum/status_effect/buff/snackbuff

/obj/item/reagent_containers/food/snacks/rogue/frysteak_drowsbane
	name = "frysteak and drowsbane"
	desc = "A slab of beastflesh, fried to a perfect medium-rare. It has been seasoned with highly-spicy drowsbane."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "steak_salsa"
	eat_effect = null
	tastes = list("warm steak" = 1, "infernal spice" = 1)
	slices_num = 0
	foodtype = MEAT | VEGETABLES
	rotprocess = SHELFLIFE_DECENT
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/poison/drowsbane = 10, /datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)

/obj/item/reagent_containers/food/snacks/rogue/herbsteak
	name = "herbsteak"
	desc = "A slab of beastflesh, fried to a perfect medium-rare. It has been seasoned with herbs."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "frysteak"
	eat_effect = /datum/status_effect/buff/snackbuff
	tastes = list("warm steak" = 1, "herbs" = 1)
	slices_num = 0
	rotprocess = SHELFLIFE_DECENT
	faretype = FARE_NEUTRAL
	foodtype = MEAT | VEGETABLES
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)

/obj/item/reagent_containers/food/snacks/rogue/herbbird
	name = "herbird"
	desc = "Poultry scorched to a perfect delicious crisp. It has been seasoned with herbs."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "frybird"
	eat_effect = /datum/status_effect/buff/snackbuff
	tastes = list("frybird" = 1, "herbs" = 1)
	foodtype = MEAT|VEGETABLES
	slices_num = 0
	rotprocess = SHELFLIFE_DECENT
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)

/obj/item/reagent_containers/food/snacks/rogue/sausage_cocaumole
	name = "wiener with cocaumole"
	desc = "Stout and savory."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "wiener_cocaumole"
	tastes = list("savory sausage" = 1, "savory goo" = 1)
	foodtype = VEGETABLES | MEAT
	faretype = FARE_NEUTRAL
	rotprocess = SHELFLIFE_DECENT
	bitesize = 5
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_MEALS)

/obj/item/reagent_containers/food/snacks/rogue/bun_grenz_cocaumole
	name = "grenzelbun with cocaumole"
	desc = "A staple of Grenzelhoft cuisine, altered by wanderers from warmer lands."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "grenzbun_cocaumole"
	bitesize = 5
	w_class = WEIGHT_CLASS_NORMAL
	rotprocess = SHELFLIFE_EXTREME
	foodtype = GRAIN | MEAT | VEGETABLES
	faretype = FARE_FINE
	tastes = list("savory sausage" = 1, "bread" = 1, "savory goo" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_MEALS)
	eat_effect = /datum/status_effect/buff/snackbuff

/obj/item/reagent_containers/food/snacks/rogue/royal_truffle
	name = "royal truffles"
	desc = "The height of decadence, a precious truffle pig, turned into an amusing meal, served on a bed of its beloved golden truffles."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "royaltruffles"
	tastes = list("salted ham" = 1, "divine truffles" = 1)
	filling_color = "#8a0000"
	faretype = FARE_FINE
	rotprocess = SHELFLIFE_DECENT
	bitesize = 5
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_TWO_MEALS)
	eat_effect = /datum/status_effect/buff/snackbuff

/obj/item/reagent_containers/food/snacks/rogue/chocolate_carp
	name = "le carp au chocolat"
	desc = "Plundered Grenzelhoftian chocolate drizzled over fish, this abomination is a delicacy to dark elves. In this case the eyeless cave fish has been substituted for a carp."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "chocolatecarp"
	bitesize = 4
	tastes = list("a horrible clash of salty fish and sweet chocolate" = 1)
	faretype = FARE_IMPOVERISHED
	rotprocess = null
	eat_effect = /datum/status_effect/buff/snackbuff
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)
