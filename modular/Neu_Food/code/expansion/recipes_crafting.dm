/datum/crafting_recipe/roguetown/cooking/blend
	abstract_type = /datum/crafting_recipe/roguetown/cooking/blend
	display_category = ITEM_CAT_FOODSTUFF_PRESERVED
	verbage_simple = "blend"
	verbage = "blends"
	req_table = TRUE
	structurecraft = /obj/structure/table

/datum/crafting_recipe/roguetown/cooking/blend/raneshenbitters
	name = "Raneshen bitters blend"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/rogue/tealeaves_ground = 1,
		/obj/item/alch/artemisia = 1)
	result = /obj/item/reagent_containers/food/snacks/grown/rogue/blend/raneshenbitters
	craftdiff = 3

/datum/crafting_recipe/roguetown/cooking/blend/eoragrace
	name = "Eora's grace blend"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/berries/rogue = 1,
		/obj/item/alch/calendula = 1)
	result = /obj/item/reagent_containers/food/snacks/grown/rogue/blend/eoragrace
	craftdiff = 2

/datum/crafting_recipe/roguetown/cooking/blend/eoralovefake
	name = "Eora's love blend (fake)"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/rogue/blend/eoragrace = 1,
		/obj/item/reagent_containers/food/snacks/sugar = 1)
	result = /obj/item/reagent_containers/food/snacks/grown/rogue/blend/eoralovefake
	craftdiff = 3

/datum/crafting_recipe/roguetown/cooking/blend/eoralove
	name = "Eora's love blend"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/rogue/blend/eoragrace = 1,
		/obj/item/reagent_containers/food/snacks/rogue/honey/spider = 1)
	result = /obj/item/reagent_containers/food/snacks/grown/rogue/blend/eoralove
	craftdiff = 4

/datum/crafting_recipe/roguetown/cooking/blend/ravoxcalm
	name = "Ravox's calm blend"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/coffeebeansroasted = 1,
		/obj/item/alch/taraxacum = 1)
	result = /obj/item/reagent_containers/food/snacks/grown/rogue/blend/ravoxcalm
	craftdiff = 3

/datum/crafting_recipe/roguetown/cooking/blend/mocha
	name = "veranda coffee blend"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/coffeebeansroasted = 1,
		/obj/item/reagent_containers/food/snacks/chocolate/slice = 1)
	result = /obj/item/reagent_containers/food/snacks/grown/rogue/blend/mocha
	craftdiff = 3

/datum/crafting_recipe/roguetown/cooking/blend/gerevine
	name = "gerevine blend"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/rogue/raisins = 1,
		/obj/item/alch/benedictus = 1)
	result = /obj/item/reagent_containers/food/snacks/grown/rogue/blend/gerevine
	craftdiff = 2

/datum/crafting_recipe/roguetown/cooking/blend/schorle
	name = "apfelschorle preparation"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/rogue/fruit/apple_sliced = 1,
		/obj/item/reagent_containers/food/snacks/grown/manabloom = 1)
	result = /obj/item/reagent_containers/food/snacks/grown/rogue/blend/schorle
	craftdiff = 3

/datum/crafting_recipe/roguetown/cooking/blend/baothablend
	name = "void blend"
	reqs = list(
		/obj/item/reagent_containers/lux_impure = 1,
		/obj/item/alch/atropa = 1)
	result = /obj/item/reagent_containers/food/snacks/grown/rogue/blend/baothablend
	craftdiff = 4

/datum/crafting_recipe/roguetown/cooking/blend/forgottenlove
	name = "Sister's tea blend"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/rogue/blend/baothablend = 1,
		/obj/item/reagent_containers/food/snacks/grown/rogue/blend/eoralove = 1)
	result = /obj/item/reagent_containers/food/snacks/grown/rogue/blend/forgottenlove
	craftdiff = 6

/datum/crafting_recipe/roguetown/cooking/blend/chai
	name = "chai blend"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/rogue/tealeaves_ground = 1,
		/obj/item/reagent_containers/powder/rocknut = 1)
	result = /obj/item/reagent_containers/food/snacks/grown/rogue/blend/chai
	craftdiff = 3

/datum/crafting_recipe/roguetown/cooking/blend/volfmilk
	name = "vargmjölk syrup"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/rogue/raisins = 1,
		/obj/item/reagent_containers/food/snacks/rogue/raisins/raspberry = 1)
	result = /obj/item/reagent_containers/food/snacks/grown/rogue/blend/volfmilk
	craftdiff = 3

/datum/crafting_recipe/roguetown/cooking/blend/frukkte
	name = "fruktte preparation"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/rogue/raisins = 1,
		/obj/item/reagent_containers/food/snacks/rogue/raisins/blackberry = 1)
	result = /obj/item/reagent_containers/food/snacks/grown/rogue/blend/frukkte
	craftdiff = 3

/datum/crafting_recipe/roguetown/cooking/blend/barleytea
	name = "barley tea preparation"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/wheat = 1,
		/obj/item/alch/artemisia = 1)
	result = /obj/item/reagent_containers/food/snacks/grown/rogue/blend/barleytea
	craftdiff = 3

/datum/crafting_recipe/roguetown/cooking/blend/kvass
	name = "kvass preparation"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/rogue/toastcrumbs = 1,
		/obj/item/reagent_containers/food/snacks/rogue/raisins = 1)
	result = /obj/item/reagent_containers/food/snacks/grown/rogue/blend/kvass
	craftdiff = 3

/datum/crafting_recipe/roguetown/cooking/blend/avantare
	name = "avantare preparation"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/fruit/lemon = 1,
		/obj/item/alch/mentha = 1)
	result = /obj/item/reagent_containers/food/snacks/grown/rogue/blend/avantare
	craftdiff = 3

/datum/crafting_recipe/roguetown/cooking/blend/fyrebloom
	name = "fyrebloom preparation"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/rogue/fyritius = 1,
		/obj/item/alch/manabloompowder = 1)
	result = /obj/item/reagent_containers/food/snacks/grown/rogue/blend/fyrebloom
	craftdiff = 3

/datum/crafting_recipe/roguetown/cooking/mix_taraxamint
	name = "taraxacum-mentha tea mix"
	display_category = ITEM_CAT_FOODSTUFF_PRESERVED
	reqs = list(
		/obj/item/alch/taraxacum = 1,
		/obj/item/alch/mentha = 1)
	result = /obj/item/reagent_containers/food/snacks/mix_taraxamint
	craftdiff = 1
	structurecraft = /obj/structure/table
	req_table = TRUE

/datum/crafting_recipe/roguetown/cooking/mix_utricasalvia
	name = "urtica-salvia tea mix"
	display_category = ITEM_CAT_FOODSTUFF_PRESERVED
	reqs = list(
		/obj/item/alch/urtica = 1,
		/obj/item/alch/salvia = 1)
	result = /obj/item/reagent_containers/food/snacks/mix_utricasalvia
	craftdiff = 1
	structurecraft = /obj/structure/table
	req_table = TRUE

/datum/crafting_recipe/roguetown/cooking/mix_sbiten
	name = "sbiten brick"
	display_category = ITEM_CAT_FOODSTUFF_PRESERVED
	reqs = list(
		/obj/item/reagent_containers/food/snacks/rogue/honey = 1,
		/obj/item/reagent_containers/food/snacks/pumpkinspice = 1)
	result = /obj/item/reagent_containers/food/snacks/mix_sbiten
	craftdiff = 2
	structurecraft = /obj/structure/table
	req_table = TRUE

/datum/crafting_recipe/roguetown/cooking/tar_brick
	name = "westleach tar brick"
	display_category = ITEM_CAT_FOODSTUFF_PRESERVED
	reqs = list(
		/datum/reagent/consumable/tea/badidea = 120,
		/obj/item/alch/salvia = 1)
	result = /obj/item/reagent_containers/food/snacks/grown/tar_brick
	craftdiff = 3
	structurecraft = /obj/structure/table
	req_table = TRUE

/datum/crafting_recipe/roguetown/cooking/waddle_dried
	name = "dried waddle"
	display_category = ITEM_CAT_FOODSTUFF_PRESERVED
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/mushroom/waddle = 1)
	result = /obj/item/reagent_containers/food/snacks/rogue/waddle_dried
	craftdiff = 1
	structurecraft = /obj/machinery/tanningrack

/datum/crafting_recipe/roguetown/cooking/saltfish
	name = "saltfish"
	display_category = ITEM_CAT_FOODSTUFF_PRESERVED
	reqs = list(
		/obj/item/reagent_containers/food/snacks/fish = 1,
		/obj/item/reagent_containers/powder/salt = 1)
	result = /obj/item/reagent_containers/food/snacks/rogue/saltfish
	craftdiff = 1
	structurecraft = /obj/machinery/tanningrack

/datum/crafting_recipe/roguetown/cooking/cured_ollie
	name = "cured ollies"
	display_category = ITEM_CAT_FOODSTUFF_PRESERVED
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/fruit/ollie = 3,
		/obj/item/reagent_containers/powder/salt = 1)
	result = list(/obj/item/reagent_containers/food/snacks/rogue/fruit/cured_ollie, /obj/item/reagent_containers/food/snacks/rogue/fruit/cured_ollie, /obj/item/reagent_containers/food/snacks/rogue/fruit/cured_ollie)
	craftdiff = 1
	structurecraft = /obj/structure/table

/datum/crafting_recipe/roguetown/cooking/saltseeds
	name = "salted roasted seeds"
	display_category = ITEM_CAT_FOODSTUFF_PRESERVED
	reqs = list(
		/obj/item/reagent_containers/food/snacks/roastseeds = 3,
		/obj/item/reagent_containers/powder/salt = 1)
	result = list(/obj/item/reagent_containers/food/snacks/rogue/saltseeds, /obj/item/reagent_containers/food/snacks/rogue/saltseeds, /obj/item/reagent_containers/food/snacks/rogue/saltseeds)
	craftdiff = 1
	structurecraft = /obj/structure/table

/datum/crafting_recipe/roguetown/cooking/jellycake_base
	name = "plain gelatine cake"
	display_category = ITEM_CAT_FOODSTUFF_PRESERVED
	reqs = list(
		/obj/item/reagent_containers/food/snacks/fat = 1,
		/obj/item/reagent_containers/food/snacks/sugar = 2)
	result = /obj/item/reagent_containers/food/snacks/rogue/jellycake_base
	craftdiff = 2
	structurecraft = /obj/structure/table

/datum/crafting_recipe/roguetown/cooking/pestranstick
	name = "pestran stick"
	display_category = ITEM_CAT_FOODSTUFF_PRESERVED
	reqs = list(
		/obj/item/reagent_containers/food/snacks/butterslice = 1,
		/obj/item/grown/log/tree/stick = 1)
	result = /obj/item/reagent_containers/food/snacks/rogue/pestranstick
	craftdiff = 1
	structurecraft = /obj/structure/table

/datum/crafting_recipe/roguetown/cooking/herbs_and_spices
	name = "herbs and spices"
	display_category = ITEM_CAT_FOODSTUFF_PRESERVED
	reqs = list(
		/obj/item/alch/mentha = 1,
		/obj/item/alch/salvia = 1,
		/obj/item/alch/urtica = 1)
	result = list(/obj/item/reagent_containers/powder/herbs, /obj/item/reagent_containers/powder/herbs, /obj/item/reagent_containers/powder/herbs)
	craftdiff = 1
	structurecraft = /obj/structure/table

/datum/crafting_recipe/roguetown/cooking/capillus_fibers
	name = "dried capillus mort fibers"
	display_category = ITEM_CAT_FOODSTUFF_PRESERVED
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/mushroom/capillus = 1)
	result = /obj/item/natural/fibers
	craftdiff = 1
	structurecraft = /obj/machinery/tanningrack
