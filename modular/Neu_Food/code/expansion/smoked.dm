/obj/item/reagent_containers/food/snacks/rogue/smoked_ham
	name = "smoked ham"
	desc = "An enormous piece of smoked ham. A crisp outer shell that demands to be cut into, to reveal the delicious pink flesh hidden beneath."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "ham_s6"
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_FULL_MEAL)
	bitesize = 7
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/smoked_ham_slice
	faretype = FARE_NEUTRAL
	slices_num = 6
	slice_batch = FALSE
	rotprocess = null
	slice_sound = TRUE
	eat_effect = null
	tastes = list("smoky hog" = 1)
	cooked_type = null
	fried_type = null
	smoked_type = null
	possible_item_intents = list(/datum/intent/food)
	force = 15
	associated_skill = /datum/skill/craft/cooking
	max_integrity = 75
	obj_integrity = 75

/obj/item/reagent_containers/food/snacks/rogue/smoked_ham_slice
	name = "sliced smoked ham"
	desc = "A slice of smoked ham. Usually, there's slightly more ham than can be eaten, owing to the majestic girth of the typical hog. They call this extra slice the Aasimar's slice."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "ham_s_slice"
	bitesize = 2
	slices_num = null
	slice_path = null
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)
	eat_effect = null
	rotprocess = null
	tastes = list("smoky hog" = 1)
	cooked_type = null
	fried_type = null
	smoked_type = null

/obj/item/reagent_containers/food/snacks/rogue/smoked_jerky
	name = "jerky bundle"
	desc = "Generic meats blessed by smoke for that rustic flavor, excellent for long travels."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "meat_smoked"
	eat_effect = null
	slices_num = 0
	bonus_reagents = list(/datum/reagent/consumable/nutriment = MEATSLAB_NUTRITION)
	faretype = FARE_NEUTRAL
	rotprocess = null
	tastes = list("smoky meat" = 1)
	fried_type = null
	cooked_type = null
	smoked_type = null

/obj/item/reagent_containers/food/snacks/rogue/smoked_bear
	name = "Smoked bear slab"
	desc = "A slab of solid, smoked bear meat. A real warrior doesn't need anything else."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "bear_smoked"
	eat_effect = null
	slices_num = 0
	bitesize = 4
	bonus_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_FULL_MEAL)
	faretype = FARE_NEUTRAL
	rotprocess = null
	fried_type = null
	cooked_type = null
	smoked_type = null

/obj/item/reagent_containers/food/snacks/rogue/smokefish
	name = "smoked fish"
	desc = "Heavens and seas met to bring you this smoked, aquatic treat."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "fish_smoked"
	trash = null
	list_reagents = list(/datum/reagent/consumable/nutriment = 10)
	tastes = list("smoky fish" = 1)
	faretype = FARE_NEUTRAL
	warming = 5 MINUTES
	dropshrink = 0.8

/obj/item/reagent_containers/food/snacks/rogue/fryfish/swordfish
	name = "cooked swordfish"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "swordfishcooked"
	faretype = FARE_FINE

/obj/item/reagent_containers/food/snacks/fish/swordfish
	name = "swordfish"
	desc = "It is said that Abyssor created the swordfish in Ravox's image, and gave it a very long sword on its nose which it uses to joust and hunt the other fishes of the sea. They are found in small numbers in the open ocean, and a shoal of swordfish is said to be a sign of ill omen and great misfortune, for Abyssor's rage is sure to arrive soon after. Their flesh is sometimes orange-ish and very firm, and they are large enough to be grilled as steaks."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "swordfish"
	dropshrink = 0.8
	faretype = FARE_FINE
	fried_type = /obj/item/reagent_containers/food/snacks/rogue/fryfish/swordfish
	cooked_type = /obj/item/reagent_containers/food/snacks/rogue/fryfish/swordfish
	smoked_type = /obj/item/reagent_containers/food/snacks/rogue/smokefish
	slices_num = 4
	sellprice = 25
