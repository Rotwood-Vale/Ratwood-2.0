/obj/item/reagent_containers/food/snacks/rogue/foodbase/saigaita
	name = "raw saigaita"
	desc = "Food-wrap for long travels, perfectly portable."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "lilsaiga_uncooked"
	w_class = WEIGHT_CLASS_NORMAL
	faretype = FARE_POOR
	dropshrink = 0.8
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)
	fried_type = /obj/item/reagent_containers/food/snacks/rogue/saigaita_cooked

/obj/item/reagent_containers/food/snacks/rogue/saigaita_cooked
	name = "grilled saigaita"
	desc = "This saigaita has been heated to perfection."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "lilsaiga"
	bitesize = 4
	tastes = list("semi-sweet bread" = 1)
	dropshrink = 0.8
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_FULL_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/foodbase/huskbunbase
	name = "maize husk"
	desc = "Maize dough nested in its former husk, all that's left is to add filling."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "huskbun_husk"
	eat_effect = /datum/status_effect/debuff/uncookedfood
	w_class = WEIGHT_CLASS_NORMAL
	faretype = FARE_IMPOVERISHED
	dropshrink = 0.8
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/foodbase/huskbunraw
	name = "raw huskbun"
	desc = "The husk helps cook it, and adds to the taste."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "huskbun_raw"
	eat_effect = /datum/status_effect/debuff/uncookedfood
	w_class = WEIGHT_CLASS_NORMAL
	faretype = FARE_IMPOVERISHED
	dropshrink = 0.8
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/huskbun

/obj/item/reagent_containers/food/snacks/rogue/huskbun
	name = "huskbun"
	desc = "Maize cooked in its own skin, a deliciously ironic fate."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "huskbun"
	bitesize = 4
	tastes = list("crumbly maize dough" = 1)
	dropshrink = 0.8
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_FULL_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/estrella
	name = "estrella"
	desc = "A maize pastry moulded into a star shape, delightful to children everywhere."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "estrella"
	dropshrink = 0.8
	faretype = FARE_POOR
	rotprocess = SHELFLIFE_LONG
	foodtype = GRAIN
	tastes = list("semi-sweet bread" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/tostada
	name = "maize plato"
	desc = "Fried maize which makes a delicious plate."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "tostada"
	bitesize = 5
	tastes = list("crunchy maize dough" = 1)
	dropshrink = 0.8
	faretype = FARE_POOR
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/tostada_meat
	name = "steak plato"
	desc = "Succulent frysteak on an edible plate."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "tostada_steak"
	bitesize = 5
	tastes = list("crunchy maize dough" = 1, "warm steak" = 1)
	dropshrink = 0.8
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)

/obj/item/reagent_containers/food/snacks/rogue/tostada_meat/chicken
	name = "frybird plato"
	desc = "Fried bird on an edible plate."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "tostada_steak"
	tastes = list("crunchy maize dough" = 1, "frybird" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)

/obj/item/reagent_containers/food/snacks/rogue/tostada_meat/egg
	name = "egg plato"
	desc = "Sunny-side egg on an edible plate."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "tostada_egg"
	tastes = list("crunchy maize dough" = 1, "fried egg" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)

/obj/item/reagent_containers/food/snacks/rogue/tostada_meat/fish
	name = "fish plato"
	desc = "Crispy fish on an edible plate."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "tostada_fish"
	tastes = list("crunchy maize dough" = 1, "crispy fish" = 1)
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_HALF)

/obj/item/reagent_containers/food/snacks/rogue/chip
	name = "sun-crackers"
	desc = "A single sun-cracker. Great for dipping."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "chip"
	bitesize = 1
	tastes = list("crunchy maize dough" = 1)
	dropshrink = 0.8
	faretype = FARE_POOR
	list_reagents = list(/datum/reagent/consumable/nutriment = 1)

/obj/item/reagent_containers/food/snacks/rogue/chip_cocaumole
	name = "cocaumole dipped sun-cracker"
	desc = "A single sun-cracker. Dipped in savory cocaumole."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "chip_cocaumole"
	bitesize = 1
	tastes = list("crunchy maize dough" = 1, "savory goo" = 1)
	dropshrink = 0.8
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/chip_drowsbane
	name = "drowsbane dipped sun-cracker"
	desc = "A single sun-cracker. Dipped in spicy drowsbane."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "chip_salsa"
	bitesize = 1
	tastes = list("crunchy maize dough" = 1, "infernal spice" = 1)
	dropshrink = 0.8
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/poison/drowsbane = 2, /datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/chippile
	name = "sun-crackers"
	desc = "A pile of crunchy sun-crackers."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "chippile"
	bitesize = 4
	tastes = list("crunchy maize dough" = 1)
	dropshrink = 0.8
	faretype = FARE_POOR
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/chippile/cocaumole
	name = "cocaumole smothered sun-crackers"
	desc = "A pile of crunchy sun-crackers, smothered in savory cocaumole."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "chippile_cocaumole"
	tastes = list("crunchy maize dough" = 1, "savory goo" = 1)
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_QUARTER)

/obj/item/reagent_containers/food/snacks/rogue/chippile/drowsbane
	name = "drowsbane smothered sun-crackers"
	desc = "A pile of crunchy sun-crackers, smothered in spicy drowsbane."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "chippile_salsa"
	tastes = list("crunchy maize dough" = 1, "infernal spice" = 1)
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/poison/drowsbane = 10, /datum/reagent/consumable/nutriment = NUTRITION_MEAL_AND_QUARTER)

/obj/item/reagent_containers/food/snacks/rogue/saltseeds
	name = "salted roasted seeds"
	desc = "Too salty for rats, delectable for humens."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "roastseeds"
	tastes = list("salted roasted seeds" = 1)
	dropshrink = 0.8
	color = "#e5b175"
	foodtype = VEGETABLES
	rotprocess = null
	eat_effect = /datum/status_effect/buff/snackbuff
	faretype = FARE_NEUTRAL
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/saltfish
	name = "saltfish"
	desc = "Dried fish."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "clownfishdried"
	eat_effect = null
	bitesize = 4
	slice_path = null
	tastes = list("salted meat" = 1)
	rotprocess = null
	dropshrink = 0.6
	faretype = FARE_POOR
	foodtype = MEAT
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_HALF_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/pestranstick
	name = "pestran stick"
	desc = "An unappetizing snack adored by devout Pestrans, somehow doesn't taste half bad."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "pestranstick"
	tastes = list("raw unsalted butter on a stick" = 1)
	trash = /obj/item/grown/log/tree/stick
	foodtype = DAIRY
	bitesize = 3
	faretype = FARE_POOR
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)
