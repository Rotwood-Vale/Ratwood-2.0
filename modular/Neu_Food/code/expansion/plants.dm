/datum/plant_def/beans
	name = "bean bush"
	icon = 'modular/Neu_Food/icons/expansion/expansion_crops.dmi'
	icon_state = "beans"
	produce_type = /obj/item/reagent_containers/food/snacks/grown/beans
	produce_amount_min = 2
	produce_amount_max = 4
	uproot_loot = list(/obj/item/natural/fibers = 2)
	maturation_time = 5 MINUTES

/obj/item/seeds/beans
	seed_identity = "bean seeds"
	plant_def_type = /datum/plant_def/beans

/datum/plant_def/lentils
	name = "lentil bush"
	icon = 'modular/Neu_Food/icons/expansion/expansion_crops.dmi'
	icon_state = "lentils"
	produce_type = /obj/item/reagent_containers/food/snacks/grown/lentils
	produce_amount_min = 1
	produce_amount_max = 5
	uproot_loot = list(/obj/item/natural/fibers = 2)
	maturation_time = 5 MINUTES
	produce_time = 3.5 MINUTES

/obj/item/seeds/lentils
	seed_identity = "lentil seeds"
	plant_def_type = /datum/plant_def/lentils

/datum/plant_def/maize
	name = "maize stalks"
	icon = 'modular/Neu_Food/icons/expansion/expansion_crops.dmi'
	icon_state = "maize"
	produce_type = /obj/item/reagent_containers/food/snacks/grown/maize
	produce_amount_min = 4
	produce_amount_max = 6
	uproot_loot = list(/obj/item/natural/fibers = 2)

/obj/item/seeds/maize
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "corn_seed"
	seed_identity = "maize seeds"
	plant_def_type = /datum/plant_def/maize

/datum/plant_def/avocado
	name = "avocado tree"
	icon = 'modular/Neu_Food/icons/expansion/expansion_crops.dmi'
	icon_state = "avocadotree"
	produce_type = /obj/item/reagent_containers/food/snacks/grown/fruit/avocado
	produce_amount_min = 2
	produce_amount_max = 4
	uproot_loot = list(/obj/item/grown/log/tree/small)
	perennial = TRUE
	produce_time = 4 MINUTES
	maturation_nutrition = 60

/obj/item/seeds/avocado
	seed_identity = "avocado seeds"
	plant_def_type = /datum/plant_def/avocado

/datum/plant_def/mango
	name = "mangga tree"
	icon = 'modular/Neu_Food/icons/expansion/expansion_crops.dmi'
	icon_state = "mangotree"
	produce_type = /obj/item/reagent_containers/food/snacks/grown/fruit/mango
	produce_amount_min = 2
	produce_amount_max = 4
	uproot_loot = list(/obj/item/grown/log/tree/small)
	perennial = TRUE
	produce_time = 4 MINUTES
	maturation_nutrition = 60

/obj/item/seeds/mango
	seed_identity = "mangga seeds"
	plant_def_type = /datum/plant_def/mango

/datum/plant_def/mangosteen
	name = "mangosteen tree"
	icon = 'modular/Neu_Food/icons/expansion/expansion_crops.dmi'
	icon_state = "mangosteentree"
	produce_type = /obj/item/reagent_containers/food/snacks/grown/fruit/mangosteen
	produce_amount_min = 2
	produce_amount_max = 3
	uproot_loot = list(/obj/item/grown/log/tree/small)
	perennial = TRUE
	produce_time = 4 MINUTES
	maturation_nutrition = 60

/obj/item/seeds/mangosteen
	seed_identity = "mangosteen seeds"
	plant_def_type = /datum/plant_def/mangosteen

/datum/plant_def/ollie
	name = "ollie tree"
	icon = 'modular/Neu_Food/icons/expansion/expansion_crops.dmi'
	icon_state = "ollietree"
	produce_type = /obj/item/reagent_containers/food/snacks/grown/fruit/ollie
	produce_amount_min = 2
	produce_amount_max = 3
	uproot_loot = list(/obj/item/grown/log/tree/small)
	perennial = TRUE
	produce_time = 4 MINUTES
	maturation_nutrition = 60

/obj/item/seeds/ollie
	seed_identity = "ollie seeds"
	plant_def_type = /datum/plant_def/ollie

/datum/plant_def/dragonfruit
	name = "piyata cactus"
	icon = 'modular/Neu_Food/icons/expansion/expansion_crops.dmi'
	icon_state = "dragonfruit"
	produce_type = /obj/item/reagent_containers/food/snacks/grown/fruit/dragonfruit
	produce_amount_min = 2
	produce_amount_max = 3
	uproot_loot = list(/obj/item/grown/log/tree/stick)
	perennial = TRUE
	produce_time = 4 MINUTES
	water_drain_rate = 1 / (1 MINUTES)
	can_grow_underground = TRUE

/obj/item/seeds/dragonfruit
	seed_identity = "piyata seeds"
	plant_def_type = /datum/plant_def/dragonfruit

/datum/plant_def/pineapple
	name = "ananas plant"
	icon = 'modular/Neu_Food/icons/expansion/expansion_crops.dmi'
	icon_state = "pineapple"
	produce_type = /obj/item/reagent_containers/food/snacks/grown/fruit/pineapple
	produce_amount_min = 1
	produce_amount_max = 2
	uproot_loot = list(/obj/item/grown/log/tree/stick)
	produce_time = 4 MINUTES

/obj/item/seeds/pineapple
	seed_identity = "ananas seeds"
	plant_def_type = /datum/plant_def/pineapple

/datum/plant_def/cocaudo
	name = "cocaudo patch"
	icon = 'modular/Neu_Food/icons/expansion/expansion_crops.dmi'
	icon_state = "cocaudo"
	produce_type = /obj/item/natural/cocaudo
	produce_amount_min = 3
	produce_amount_max = 5
	maturation_time = 5 MINUTES
	water_drain_rate = 1 / (1 MINUTES)

/obj/item/seeds/cocaudo
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "cocaudo_seeds"
	seed_identity = "cocaudo seeds"
	plant_def_type = /datum/plant_def/cocaudo

/datum/plant_def/mushroom
	abstract_type = /datum/plant_def/mushroom
	can_grow_underground = TRUE
	maturation_nutrition = 15
	water_drain_rate = 1 / (1 MINUTES)

/obj/item/seeds/spore
	name = "spores"
	desc = "A pinch of mushroom spores. These will grow even without sunlight."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "spores"
	cooked_type = null
	juice_results = null

/datum/plant_def/mushroom/borowiki
	name = "borowiki cluster"
	icon = 'modular/Neu_Food/icons/expansion/expansion_crops.dmi'
	icon_state = "borowiki"
	produce_type = /obj/item/reagent_containers/food/snacks/grown/mushroom/borowiki
	produce_amount_min = 2
	produce_amount_max = 5

/obj/item/seeds/spore/borowiki
	seed_identity = "borowiki spores"
	plant_def_type = /datum/plant_def/mushroom/borowiki

/datum/plant_def/mushroom/capillus
	name = "capillus mort cluster"
	icon = 'modular/Neu_Food/icons/expansion/expansion_crops.dmi'
	icon_state = "capillus"
	produce_type = /obj/item/reagent_containers/food/snacks/grown/mushroom/capillus
	produce_amount_min = 2
	produce_amount_max = 5

/obj/item/seeds/spore/capillus
	seed_identity = "capillus mort spores"
	plant_def_type = /datum/plant_def/mushroom/capillus

/datum/plant_def/mushroom/caveweep
	name = "caveweep cluster"
	icon = 'modular/Neu_Food/icons/expansion/expansion_crops.dmi'
	icon_state = "caveweep"
	produce_type = /obj/item/reagent_containers/food/snacks/grown/mushroom/caveweep
	produce_amount_min = 1
	produce_amount_max = 4

/obj/item/seeds/spore/caveweep
	seed_identity = "caveweep spores"
	plant_def_type = /datum/plant_def/mushroom/caveweep

/datum/plant_def/mushroom/drowsbane
	name = "drowsbane cluster"
	icon = 'modular/Neu_Food/icons/expansion/expansion_crops.dmi'
	icon_state = "drowsbane"
	produce_type = /obj/item/reagent_containers/food/snacks/grown/mushroom/drowsbane
	produce_amount_min = 3
	produce_amount_max = 5

/obj/item/seeds/spore/drowsbane
	seed_identity = "drowsbane spores"
	plant_def_type = /datum/plant_def/mushroom/drowsbane

/datum/plant_def/mushroom/merkel
	name = "merkel cluster"
	icon = 'modular/Neu_Food/icons/expansion/expansion_crops.dmi'
	icon_state = "merkel"
	produce_type = /obj/item/reagent_containers/food/snacks/grown/mushroom/merkel
	produce_amount_min = 1
	produce_amount_max = 4

/obj/item/seeds/spore/merkel
	seed_identity = "merkel spores"
	plant_def_type = /datum/plant_def/mushroom/merkel

/datum/plant_def/mushroom/waddle
	name = "waddle cluster"
	icon = 'modular/Neu_Food/icons/expansion/expansion_crops.dmi'
	icon_state = "waddle"
	produce_type = /obj/item/reagent_containers/food/snacks/grown/mushroom/waddle
	produce_amount_min = 2
	produce_amount_max = 5

/obj/item/seeds/spore/waddle
	seed_identity = "waddle spores"
	plant_def_type = /datum/plant_def/mushroom/waddle
