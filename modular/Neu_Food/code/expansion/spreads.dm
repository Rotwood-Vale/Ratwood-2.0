/obj/item/reagent_containers/food/snacks/rogue/cocaumole
	name = "cocaumole"
	desc = "The delicious gooey inside of a cocaudo. Makes for great topping."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "cocaumole"
	bitesize = 3
	slices_num = 3
	slice_batch = TRUE
	slice_sound = TRUE
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/cocaumole/slice
	foodtype = VEGETABLES
	tastes = list("savory goo" = 1)
	rotprocess = SHELFLIFE_DECENT
	faretype = FARE_NEUTRAL
	portable = FALSE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/cocaumole/slice
	name = "cocaumole slice"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "cocaumole_slice"
	bitesize = 1
	slices_num = null
	slice_batch = FALSE
	slice_path = null
	list_reagents = list(/datum/reagent/consumable/nutriment = 1)

/obj/item/reagent_containers/food/snacks/rogue/drowsbanejam
	name = "drowsbane jam"
	desc = "A tantalizingly spicy jam. Incredibly toxic to dark-elves."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "salsa"
	bitesize = 3
	slices_num = 3
	slice_batch = TRUE
	slice_sound = TRUE
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/drowsbanejam/slice
	foodtype = VEGETABLES
	tastes = list("infernal spice" = 1)
	rotprocess = SHELFLIFE_DECENT
	faretype = FARE_NEUTRAL
	portable = FALSE
	list_reagents = list(/datum/reagent/poison/drowsbane = 10, /datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/drowsbanejam/slice
	name = "drowsbane jam slice"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "salsa_slice"
	bitesize = 1
	slices_num = 0
	slice_batch = FALSE
	list_reagents = list(/datum/reagent/consumable/nutriment = 1)
	slice_path = null
