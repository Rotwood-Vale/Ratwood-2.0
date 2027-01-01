/obj/item/reagent_containers/food/snacks/grown/fruit/avocado
	name = "avocado"
	desc = "A verdant tropical fruit known for its smooth and creamy flesh."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "avocado"
	seed = /obj/item/seeds/avocado
	bitesize = 2
	dropshrink = 0.9
	slices_num = 2
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/fruit/avocado_half
	chopping_sound = TRUE
	tastes = list("avocado" = 1)
	rotprocess = SHELFLIFE_DECENT

/obj/item/reagent_containers/food/snacks/grown/fruit/dragonfruit
	name = "piyata"
	desc = "A spiky fruit with a pink skin and white flesh. Its taste is mild yet refreshing."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "dragonfruit"
	seed = /obj/item/seeds/dragonfruit
	bitesize = 2
	dropshrink = 0.7
	slices_num = 2
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/fruit/dragonfruit_half
	chopping_sound = TRUE
	tastes = list("piyata" = 1)
	rotprocess = SHELFLIFE_DECENT

/obj/item/reagent_containers/food/snacks/grown/fruit/mango
	name = "mangga"
	desc = "A golden tropical fruit bursting with sweet, juicy flesh."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "mango"
	seed = /obj/item/seeds/mango
	bitesize = 2
	dropshrink = 0.8
	slices_num = 2
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/fruit/mango_half
	chopping_sound = TRUE
	tastes = list("mangga" = 1)
	rotprocess = SHELFLIFE_SHORT

/obj/item/reagent_containers/food/snacks/grown/fruit/mangosteen
	name = "mangosteen"
	desc = "A tropical fruit with a thick purple rind and white segments within."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "mangosteen"
	seed = /obj/item/seeds/mangosteen
	bitesize = 2
	dropshrink = 0.8
	slices_num = 1
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/fruit/mangosteen_opened
	chopping_sound = TRUE
	tastes = list("mangosteen" = 1)
	rotprocess = SHELFLIFE_SHORT

/obj/item/reagent_containers/food/snacks/grown/fruit/ollie
	name = "ollie"
	desc = "A small green fruit best made into oil."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "ollie"
	seed = /obj/item/seeds/ollie
	bitesize = 2
	dropshrink = 0.6
	tastes = list("bitterness" = 1)
	rotprocess = SHELFLIFE_DECENT

/obj/item/reagent_containers/food/snacks/grown/fruit/pineapple
	name = "ananas"
	desc = "A spiky fruit with golden skin. Its taste is tangy yet sweet and refreshing."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "pineapple"
	seed = /obj/item/seeds/pineapple
	bitesize = 2
	dropshrink = 0.9
	foodtype = FRUIT | PINEAPPLE
	slices_num = 4
	slice_path = /obj/item/reagent_containers/food/snacks/rogue/fruit/pineapple_slice
	chopping_sound = TRUE
	tastes = list("ananas" = 1)
	rotprocess = SHELFLIFE_DECENT

/obj/item/reagent_containers/food/snacks/grown/mushroom
	name = "mushroom"
	foodtype = VEGETABLES
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)

/obj/item/reagent_containers/food/snacks/grown/mushroom/borowiki
	name = "borowiki"
	desc = "Also known as Cépes to the Drow, this fungus was cultivated over generations into this hearty crop by the Dwarves of the mountain passes. It is not known which of them were the first to discover it, though their use by the surface dwelling species of Grimoria has grown significantly in the last few centuries."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "borowiki"
	seed = /obj/item/seeds/spore/borowiki
	throwforce = 0
	tastes = list("earthy" = 1,"nutty" = 1)
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 1
	throw_range = 3
	dropshrink = 0.8
	rotprocess = SHELFLIFE_DECENT

/obj/item/reagent_containers/food/snacks/grown/mushroom/capillus
	name = "capillus mort"
	desc = "Also called Corpse Caps or Necra's Nightcaps, this toxic fungus was first discovered by Necran gravetenders, growing amongst tombs. It has long since been harvested and dried to make use of its fibrous gills in the weaving of winding sheets."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "capillus"
	seed = /obj/item/seeds/spore/capillus
	throwforce = 0
	tastes = list("bitter" = 1,"fibrous" = 1)
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 1
	throw_range = 3
	list_reagents = list(/datum/reagent/berrypoison = 5)
	dropshrink = 0.8
	rotprocess = SHELFLIFE_EXTREME
	eat_effect = /datum/status_effect/debuff/badmeal

/obj/item/reagent_containers/food/snacks/grown/mushroom/caveweep
	name = "caveweep"
	desc = "Once thought to be the wept tears of Grimoria itself, this fungus can be found growing deep within the damp caves along the coasts of Ferentia. It is known only to those brave enough to delve their depths and discover its unique, briney flavors."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "caveweep"
	seed = /obj/item/seeds/spore/caveweep
	throwforce = 0
	tastes = list("sweet" = 1,"briny" = 1)
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 1
	throw_range = 3
	dropshrink = 0.8
	rotprocess = SHELFLIFE_DECENT

/obj/item/reagent_containers/food/snacks/grown/mushroom/drowsbane
	name = "drowsbane"
	desc = "Creates a burning sensation in the mouth of anyone who eats it, this lichen is particularly adept at warding off its consumption by any Subterra denizens. However, in a cruel twist of fate, Tieflings find it particularly delectable."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "drowsbane"
	seed = /obj/item/seeds/spore/drowsbane
	throwforce = 0
	tastes = list("burning" = 1)
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 1
	throw_range = 3
	dropshrink = 0.8
	rotprocess = SHELFLIFE_DECENT
	list_reagents = list(/datum/reagent/poison/drowsbane = 5)
	grind_results = list(/datum/reagent/poison/drowsbane = 5)

/obj/item/reagent_containers/food/snacks/grown/mushroom/merkel
	name = "merkel"
	desc = "A rare fungus popularized by the ruling class of Grenzelhoft. It has been said that these mushrooms smell SO divine when prepared correctly, it could raise a man from the dead."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "merkel"
	seed = /obj/item/seeds/spore/merkel
	throwforce = 0
	tastes = list("sweet" = 1,"nutty" = 1,"rich" = 1)
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 1
	throw_range = 3
	dropshrink = 0.8
	rotprocess = SHELFLIFE_DECENT

/obj/item/reagent_containers/food/snacks/grown/mushroom/waddle
	name = "waddle"
	desc = "A staple to all those that wander the forests of Ferentia. Its bright color and unique shape have lent it its name. Some even say it tastes like roast bird."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "waddle"
	seed = /obj/item/seeds/spore/waddle
	throwforce = 0
	tastes = list("meaty" = 1)
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 1
	throw_range = 3
	dropshrink = 0.8
	rotprocess = SHELFLIFE_DECENT

/obj/item/reagent_containers/food/snacks/rogue/fruit/avocado_half
	name = "avocado"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "avocado_half"
	dropshrink = 0.9
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)
	tastes = list("avocado" = 1)
	faretype = FARE_POOR

/obj/item/reagent_containers/food/snacks/rogue/fruit/dragonfruit_half
	name = "piyata"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "dragonfruit_half"
	dropshrink = 0.7
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)
	tastes = list("piyata" = 1)
	faretype = FARE_POOR

/obj/item/reagent_containers/food/snacks/rogue/fruit/mango_half
	name = "mangga"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "mango_half"
	dropshrink = 0.8
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)
	tastes = list("mangga" = 1)
	faretype = FARE_POOR

/obj/item/reagent_containers/food/snacks/rogue/fruit/mangosteen_opened
	name = "mangosteen"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "mangosteen_open"
	trash = /obj/item/trash/mangosteenshell
	bitesize = 5
	dropshrink = 0.8
	tastes = list("mangosteen" = 1)
	faretype = FARE_POOR
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/fruit/pineapple_slice
	name = "ananas slice"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "pineapple_slice"
	bitesize = 1
	dropshrink = 0.7
	foodtype = FRUIT | PINEAPPLE
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)
	tastes = list("ananas" = 1)
	faretype = FARE_POOR

/obj/item/reagent_containers/food/snacks/rogue/veg/cocaudo_half
	name = "cocaudo half"
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "cocaudo_split"
	tastes = list("savory goo" = 1)
	trash = /obj/item/reagent_containers/glass/cup/cocaudo_husk

/obj/item/reagent_containers/food/snacks/rogue/waddle_dried
	name = "dried waddle"
	desc = "A waddle mushroom that has been dried for use in tea. Not pleasant to eat in this state."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "driedwaddle"
	dropshrink = 1
	bitesize = 3
	w_class = WEIGHT_CLASS_TINY
	tastes = list("woody" = 1,"bitter" = 1)
	foodtype = VEGETABLES
	faretype = FARE_POOR
	eat_effect = /datum/status_effect/debuff/uncookedfood
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)

/obj/item/reagent_containers/food/snacks/rogue/fruit/cured_ollie
	name = "cured ollie"
	desc = "A small green fruit that's been cured, making it infinitely more palatable."
	icon = 'modular/Neu_Food/icons/expansion/expansion_food.dmi'
	icon_state = "ollie_black"
	bitesize = 1
	dropshrink = 0.6
	foodtype = FRUIT
	tastes = list("sour, savory brine" = 1)
	rotprocess = SHELFLIFE_EXTREME
	list_reagents = list(/datum/reagent/consumable/nutriment = NUTRITION_QUARTER_MEAL)
