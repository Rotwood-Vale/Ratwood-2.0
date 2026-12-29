// Hand-made steps: foods made by working one thing into another by hand, such as an egg into butterdough to make a cake base.
//
// The game codes these as item interactions (attackby() and attack_hand() procs in Neu_Food), not as recipe datums,
// so the Encyclopedia cannot read them. This table declares them for the Culinary Codex only; gameplay never reads it.
// When you add, change or remove such an interaction, update its step here. The culinary_codex_contents unit test fails
// when a food a Codex recipe needs is made by nothing in the Codex, which is how a missing step usually shows.

/// One food made by hand, as the game's item interactions make it.
/datum/hand_made_step
	var/key
	var/name
	/// What the work starts from: an item, or a liquid in a container.
	var/source
	/// How many of the source item, or drams of a liquid source.
	var/source_amount = 1
	/// What is worked into it and used up: paths, any one of which will do.
	var/list/added
	/// How many of the added item, or drams of an added liquid.
	var/added_amount = 1
	/// Anything added after it, in order and used up: path -> count.
	var/list/then_added
	/// A tool used on it and kept.
	var/tool
	/// What it makes: path -> count.
	var/list/results
	/// Where the work is done, or null for anywhere.
	var/station = /obj/structure/table
	/// Sentences on how it is done, beyond what the sections say.
	var/list/notes

/// Returns what is worked in first, or the tool when nothing is: what tells this step apart from others on the same source.
/datum/hand_made_step/proc/worked_with()
	return length(added) ? added[1] : tool

/// Every hand-made step, keyed by its Encyclopedia key.
GLOBAL_LIST_INIT(hand_made_steps, init_hand_made_steps())

/proc/init_hand_made_steps()
	var/list/steps = list()
	var/snacks = /obj/item/reagent_containers/food/snacks
	var/rogue = /obj/item/reagent_containers/food/snacks/rogue
	var/water = /datum/reagent/water
	var/rollingpin = /obj/item/kitchen/rollingpin
	var/spoon = /obj/item/kitchen/spoon
	var/cloth = /obj/item/natural/cloth
	var/knife = /obj/item/rogueweapon/huntingknife
	var/any_sharp = "Any sharp blade will do."

	// ---- Wetting and kneading: NeuFood.dm, expansion/interactions.dm, bakers_trough.dm ----
	add_hand_made_step(steps, /obj/item/reagent_containers/powder/flour, "[rogue]/dough_base", added = water, added_amount = 10, notes = "Pour in the water, then knead it by hand.")
	add_hand_made_step(steps, "[snacks]/grown/rice", "[rogue]/ricewet", added = water, added_amount = 10, notes = "Pour in the water, then wash it by hand.")
	add_hand_made_step(steps, /obj/item/reagent_containers/powder/cornmeal, "[rogue]/corndough_base", added = water, added_amount = 10, notes = "Pour in the water, then knead it by hand.")
	add_hand_made_step(steps, "[rogue]/bulgur_raw", "[rogue]/bulgur_wet", added = water, added_amount = 10, notes = "Pour in the water, then wash it by hand.")
	add_hand_made_step(steps, /obj/item/reagent_containers/powder/mineral, /obj/item/reagent_containers/powder/coarse_salt, added = water, added_amount = 10, tool = cloth, notes = "Pour in the water, then sift it through the cloth.")
	var/obj/structure/bakers_trough/trough = /obj/structure/bakers_trough
	add_hand_made_step(steps, /obj/item/reagent_containers/powder/flour, "[rogue]/dough", source_amount = initial(trough.flour_per_dough), added = water, added_amount = initial(trough.water_per_dough), station = trough, notes = "Fill the trough with flour and water, knead it by hand, then empty it.")

	// ---- Dough: raw_dough.dm ----
	add_hand_made_step(steps, "[rogue]/dough_base", "[rogue]/dough", added = /obj/item/reagent_containers/powder/flour)
	add_hand_made_step(steps, "[rogue]/dough", "[rogue]/butterdough", added = "[snacks]/butterslice")
	add_hand_made_step(steps, "[rogue]/dough", "[rogue]/rbread_half", added = "[rogue]/raisins")
	add_hand_made_step(steps, "[rogue]/dough", "[rogue]/abread_half", added = "[rogue]/fruit/apple_sliced")
	add_hand_made_step(steps, "[rogue]/dough", "[rogue]/strudeldough", added = "[rogue]/butterdough")
	add_hand_made_step(steps, "[rogue]/dough", "[rogue]/flatdough", tool = rollingpin)
	add_hand_made_step(steps, "[rogue]/flatdough", list("[rogue]/foodbase/hardtack_raw" = 2), tool = knife, notes = any_sharp)
	add_hand_made_step(steps, "[rogue]/flatdough", "[rogue]/foodbase/tomatoplate_raw", added = list("[snacks]/grown/fruit/tomato", "[snacks]/grown/fruit/tomato_sliced"))
	add_hand_made_step(steps, "[rogue]/foodbase/tomatoplate_raw", "[rogue]/foodbase/tomatoplate_raw_cheese", added = "[rogue]/cheese")
	add_hand_made_step(steps, "[rogue]/foodbase/tomatoplate_raw_cheese", "[rogue]/foodbase/tomatoplate_raw_sausage", added = "[rogue]/meat/sausage")
	add_hand_made_step(steps, "[rogue]/foodbase/tomatoplate_raw_cheese", "[rogue]/foodbase/tomatoplate_raw_fish", added = "[rogue]/meat/fish")
	add_hand_made_step(steps, "[rogue]/foodbase/tomatoplate_raw_cheese", "[rogue]/foodbase/tomatoplate_raw_truffles", added = "[rogue]/truffles")
	add_hand_made_step(steps, "[rogue]/foodbase/tomatoplate_raw_cheese", "[rogue]/foodbase/tomatoplate_raw_poisontruffles", added = "[rogue]/toxicshrooms")
	add_hand_made_step(steps, "[rogue]/foodbase/tomatoplate_raw_cheese", "[rogue]/foodbase/tomatoplate_raw_onion", added = list("[snacks]/grown/onion/rogue", "[rogue]/veg/onion_sliced"))
	add_hand_made_step(steps, "[rogue]/foodbase/tomatoplate_raw_cheese", "[rogue]/foodbase/tomatoplate_raw_pear", added = "[snacks]/grown/fruit/pear")
	add_hand_made_step(steps, "[rogue]/doughslice", "[rogue]/foodbase/cheesebun_raw", added = "[rogue]/cheese")
	add_hand_made_step(steps, "[rogue]/doughslice", "[rogue]/dough", added = "[rogue]/doughslice")
	add_hand_made_step(steps, "[rogue]/doughslice", "[rogue]/strudeldough", added = "[rogue]/dough")
	add_hand_made_step(steps, "[rogue]/doughslice", "[rogue]/foodbase/crossbun_raw", tool = /obj/item/clothing/neck/roguetown/psicross/astrata, notes = "Press Astrata's cross into it.")
	add_hand_made_step(steps, "[rogue]/doughslice", "[rogue]/foodbase/psycrossbun_raw", tool = /obj/item/clothing/neck/roguetown/psicross, notes = "Press any psycross but Astrata's into it.")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/cake_base", added = "[snacks]/egg")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/muffindough", tool = spoon)
	var/list/pumpkin = list("[rogue]/fruit/pumpkin_sliced", "[rogue]/preserved/pumpkin_mashed", "[snacks]/pumpkinspice")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/foodbase/pumpkinloaf_raw", added = pumpkin)
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/pearbread_uncooked", added = "[snacks]/grown/fruit/pear")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/plumbread_uncooked", added = "[snacks]/grown/fruit/plum")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/lemonbread_uncooked", added = "[snacks]/grown/fruit/lemon")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/tangerinebread_uncooked", added = "[snacks]/grown/fruit/tangerine")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/blackberrybread_uncooked", added = "[snacks]/grown/fruit/blackberry")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/raspberrybread_uncooked", added = "[snacks]/grown/fruit/raspberry")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/jackberrybread_uncooked", added = "[snacks]/grown/berries/rogue", notes = "Poison jackberries make poisonberry bread instead.")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/poisonberrybread_uncooked", added = "[snacks]/grown/berries/rogue/poison")
	add_hand_made_step(steps, "[rogue]/butterdough", "[rogue]/chocolatebread_uncooked", added = "[snacks]/chocolate")
	add_hand_made_step(steps, "[rogue]/butterdoughslice", "[rogue]/piedough", tool = rollingpin)
	var/handpie = "[rogue]/foodbase/handpieraw"
	add_hand_made_step(steps, "[rogue]/piedough", "[handpie]/mushroom", added = "[rogue]/truffles", station = null)
	add_hand_made_step(steps, "[rogue]/piedough", "[handpie]/fish", added = "[rogue]/meat/mince/fish", station = null)
	add_hand_made_step(steps, "[rogue]/piedough", "[handpie]/meat", added = "[rogue]/meat/mince", station = null, notes = "Fish mince makes a fish handpie instead.")
	add_hand_made_step(steps, "[rogue]/piedough", "[handpie]/crab", added = "[rogue]/meat/crab", station = null)
	add_hand_made_step(steps, "[rogue]/piedough", "[handpie]/berry", added = "[snacks]/grown/berries/rogue", station = null, notes = "Poison jackberries make a poisoned handpie instead.")
	add_hand_made_step(steps, "[rogue]/piedough", "[handpie]/poison", added = "[snacks]/grown/berries/rogue/poison", station = null)
	add_hand_made_step(steps, "[rogue]/piedough", "[handpie]/apple", added = "[snacks]/grown/apple", station = null)
	add_hand_made_step(steps, "[rogue]/piedough", "[handpie]/potato", added = "[rogue]/veg/potato_sliced", station = null)
	add_hand_made_step(steps, "[rogue]/piedough", "[handpie]/cabbage", added = "[snacks]/grown/cabbage/rogue", station = null)
	add_hand_made_step(steps, "[rogue]/butterdoughslice", "[rogue]/tartdough", tool = spoon)
	add_hand_made_step(steps, "[rogue]/butterdoughslice", "[rogue]/foodbase/pumpkinball_raw", added = pumpkin)
	add_hand_made_step(steps, "[rogue]/butterdoughslice", list("[rogue]/foodbase/biscuit_raw" = 2), added = "[rogue]/raisins")
	add_hand_made_step(steps, "[rogue]/butterdoughslice", "[rogue]/foodbase/prezzel_raw", tool = knife, notes = list(any_sharp, "Only dwarves, and cooks who know dwarven pastries, can make this."))
	add_hand_made_step(steps, "[rogue]/tartdough", "[rogue]/foodbase/tartdough_tangerine", added = "[snacks]/grown/fruit/tangerine")
	add_hand_made_step(steps, "[rogue]/tartdough", "[rogue]/foodbase/tartdough_plum", added = "[snacks]/grown/fruit/plum")
	add_hand_made_step(steps, "[rogue]/tartdough", "[rogue]/foodbase/tartdough_blackberry", added = "[snacks]/grown/fruit/blackberry")
	add_hand_made_step(steps, "[rogue]/tartdough", "[rogue]/foodbase/tartdough_raspberry", added = "[snacks]/grown/fruit/raspberry")
	add_hand_made_step(steps, "[rogue]/tartdough", "[rogue]/foodbase/tartdough_strawberry", added = "[snacks]/grown/fruit/strawberry")
	add_hand_made_step(steps, "[rogue]/tartdough", "[rogue]/foodbase/tartdough_pear", added = "[snacks]/grown/fruit/pear")
	add_hand_made_step(steps, "[rogue]/tartdough", "[rogue]/foodbase/tartdough_apple", added = "[rogue]/fruit/apple_sliced", notes = "Golden apple slices make a golden apple tart instead.")
	add_hand_made_step(steps, "[rogue]/tartdough", "[rogue]/foodbase/tartdough_goldapple", added = "[rogue]/fruit/apple_sliced/gold")

	// ---- Meat: raw_meat.dm, raw_shellfish.dm, fat.dm, cooked_meat.dm ----
	add_hand_made_step(steps, "[rogue]/meat", "[rogue]/foodbase/nitzel", tool = rollingpin)
	add_hand_made_step(steps, "[rogue]/meat/spider", "[rogue]/foodbase/schnitzel", tool = rollingpin)
	add_hand_made_step(steps, "[rogue]/meat/poultry/cutlet", "[rogue]/foodbase/chickentender", tool = rollingpin)
	add_hand_made_step(steps, "[rogue]/meat/sausage", "[rogue]/foodbase/wienernitzel", tool = rollingpin)
	add_hand_made_step(steps, "[rogue]/meat/crab", "[rogue]/foodbase/crabcakeraw", added = "[rogue]/butterdoughslice")
	add_hand_made_step(steps, "[rogue]/meat/mince", "[rogue]/meat/sausage", added = "[rogue]/meat/mince")
	add_hand_made_step(steps, "[rogue]/meat/mince", "[rogue]/meat/sausage", added = "[snacks]/fat")
	add_hand_made_step(steps, "[snacks]/fat", "[rogue]/meat/sausage", added = "[rogue]/meat/mince")
	add_hand_made_step(steps, "[rogue]/meat/mince", "[rogue]/tartar", added = "[snacks]/egg")
	var/underdark_note = "Only dark elves, and cooks who know underdark delicacies, can make this."
	add_hand_made_step(steps, "[rogue]/meat/mince/spider", "[rogue]/meat/spider/meatball", added = "[rogue]/meat/mince/spider", notes = underdark_note)
	add_hand_made_step(steps, "[rogue]/meat/mince/spider", "[rogue]/meat/spider/surprise", added = /obj/item/reagent_containers/powder/flour, notes = underdark_note)
	add_hand_made_step(steps, "[rogue]/meat/steak/wolf/fried", "[rogue]/meat/steak/wolf/fried/garlick", added = "[rogue]/veg/garlick_clove")

	// ---- Eggs: Neu_Farming eggs.dm ----
	add_hand_made_step(steps, "[snacks]/egg", "[rogue]/stuffedegg", added = "[rogue]/cheddarwedge")
	add_hand_made_step(steps, "[snacks]/egg", "[rogue]/omelette_raw", added = "[snacks]/egg", notes = "Crack them together.")

	// ---- Pies, filled in place: raw_pies.dm. Each pie bottom takes three servings of filling, then a pie dough lid. ----
	var/piebottom = "[rogue]/foodbase/piebottom"
	var/pie = "[rogue]/pie/cooked"
	var/list/lid = list("[rogue]/piedough" = 1)
	var/pie_note = "Fill the pie bottom one serving at a time, cover it with the pie dough, then bake it in an oven."
	add_hand_made_step(steps, piebottom, "[pie]/meat/fish", added = "[rogue]/meat/mince/fish", added_amount = 3, then_added = lid, station = null, notes = pie_note)
	add_hand_made_step(steps, piebottom, "[pie]/meat", added = "[rogue]/meat/mince/beef", added_amount = 3, then_added = lid, station = null, notes = pie_note)
	add_hand_made_step(steps, piebottom, "[pie]/meat/spider", added = "[rogue]/meat/mince/spider", added_amount = 3, then_added = lid, station = null, notes = list(pie_note, underdark_note))
	add_hand_made_step(steps, piebottom, "[pie]/pot", added = list("[rogue]/cheese", "[rogue]/cheddarwedge", "[rogue]/veg/potato_sliced", "[snacks]/egg", "[rogue]/meat/bacon", "[rogue]/meat/mince/poultry", "[snacks]/fat"), added_amount = 3, then_added = lid, station = null, notes = list(pie_note, "Any mix of three of these will do."))
	add_hand_made_step(steps, piebottom, "[pie]/apple", added = "[snacks]/grown/apple", added_amount = 3, then_added = lid, station = null, notes = pie_note)
	add_hand_made_step(steps, piebottom, "[pie]/berry", added = "[snacks]/grown/berries/rogue", added_amount = 3, then_added = lid, station = null, notes = list(pie_note, "A single poison jackberry makes it a poisoned berry pie."))
	add_hand_made_step(steps, piebottom, "[pie]/poison", added = "[snacks]/grown/berries/rogue/poison", then_added = list("[snacks]/grown/berries/rogue" = 2, "[rogue]/piedough" = 1), station = null, notes = list(pie_note, "Any of the three servings can be the poison jackberry."))
	add_hand_made_step(steps, piebottom, "[pie]/crab", added = "[rogue]/meat/crab", added_amount = 3, then_added = lid, station = null, notes = pie_note)
	add_hand_made_step(steps, piebottom, "[pie]/crab", added = "[rogue]/meat/crab", then_added = list("[rogue]/veg/cabbage_sliced" = 1, "[rogue]/meat/crab" = 1, "[rogue]/piedough" = 1), station = null, notes = list(pie_note, "The shredded cabbage can be the second or the third serving, but only one of them."), name = "Crab pie (with cabbage)")
	add_hand_made_step(steps, piebottom, "[pie]/pumpkin", added = list("[rogue]/fruit/pumpkin_sliced", "[rogue]/preserved/pumpkin_mashed"), then_added = list("[rogue]/cheese" = 1, "[snacks]/egg" = 1, "[snacks]/sugar" = 1), station = null, notes = "Add each in turn, then bake it in an oven. It needs no lid.")

	// ---- Filled in place, then cooked: raw_dough.dm, raw_deep_fried.dm ----
	add_hand_made_step(steps, "[rogue]/strudeldough", "[rogue]/strudel", added = "[snacks]/grown/apple", then_added = list("[snacks]/grown/nut" = 1), station = null, notes = "Fill it with the apple, then the rocknut, then bake it in an oven.")
	add_hand_made_step(steps, "[rogue]/foodbase/squires_delight", "[snacks]/squiresdelight", added = "[rogue]/toastcrumbs", station = null, notes = "Coat it in the toast crumbs, then deep fry it in hot tallow.")
	var/list/crumbs = list("[rogue]/toastcrumbs" = 1)
	var/breaded_note = "Dip it in the egg, coat it in the toast crumbs, then deep fry it in hot tallow."
	add_hand_made_step(steps, "[rogue]/foodbase/nitzel", "[rogue]/meat/nitzel", added = "[snacks]/egg", then_added = crumbs, station = null, notes = breaded_note)
	add_hand_made_step(steps, "[rogue]/foodbase/schnitzel", "[rogue]/meat/nitzel/schnitzel", added = "[snacks]/egg", then_added = crumbs, station = null, notes = breaded_note)
	add_hand_made_step(steps, "[rogue]/foodbase/chickentender", "[rogue]/meat/chickentender", added = "[snacks]/egg", then_added = crumbs, station = null, notes = breaded_note)
	add_hand_made_step(steps, "[rogue]/foodbase/wienernitzel", "[rogue]/meat/nitzel/wiener", added = "[snacks]/egg", then_added = crumbs, station = null, notes = breaded_note)

	// ---- Sweetglass: others/dried_fruits.dm. Each kind of raisin makes its own sweetglass. ----
	for(var/fruit in list("", "/raspberry", "/strawberry", "/blackberry", "/plum", "/pear", "/tangerine", "/lemon", "/lime"))
		add_hand_made_step(steps, "[rogue]/raisins[fruit]", "[rogue]/raisins/sweetglass[fruit]", added = "[rogue]/honey", station = null, notes = "Coat it in the honey, then deep fry it in hot tallow.")

	// ---- Juice and lemonade, in a pot: cookware/pot.dm ----
	var/pot = /obj/item/reagent_containers/glass/bucket/pot
	var/list/juices = list(
		"[snacks]/grown/apple" = list(/datum/reagent/consumable/juice/apple = POT_JUICE_VOLUME),
		"[snacks]/grown/fruit/pear" = list(/datum/reagent/consumable/juice/pear = POT_JUICE_VOLUME),
		"[snacks]/grown/fruit/lemon" = list(/datum/reagent/consumable/juice/lemon = POT_JUICE_VOLUME),
		"[snacks]/grown/fruit/lime" = list(/datum/reagent/consumable/juice/lime = POT_JUICE_VOLUME),
		"[snacks]/grown/fruit/tangerine" = list(/datum/reagent/consumable/juice/orange = POT_JUICE_VOLUME),
		"[snacks]/grown/fruit/plum" = list(/datum/reagent/consumable/juice/plum = POT_JUICE_VOLUME),
		"[snacks]/grown/fruit/strawberry" = list(/datum/reagent/consumable/juice/strawberry = POT_JUICE_VOLUME),
		"[snacks]/grown/fruit/blackberry" = list(/datum/reagent/consumable/juice/blackberry = POT_JUICE_VOLUME),
		"[snacks]/grown/fruit/raspberry" = list(/datum/reagent/consumable/juice/raspberry = POT_JUICE_VOLUME),
		"[snacks]/grown/fruit/tomato" = list(/datum/reagent/consumable/juice/tomato = POT_JUICE_VOLUME),
		"[snacks]/grown/berries/rogue" = list(/datum/reagent/consumable/juice/jackberry = POT_JUICE_VOLUME),
	)
	var/juice_note = "Crush the fruit into the water in the pot."
	for(var/fruit in juices)
		add_hand_made_step(steps, water, juices[fruit], added = fruit, source_amount = POT_JUICE_VOLUME, station = pot, notes = juice_note)
	// Poison jackberries pass for jackberries by name, so this step is named for what it really is.
	add_hand_made_step(steps, water, list(/datum/reagent/consumable/juice/jackberry = 25, /datum/reagent/berrypoison = 5), added = "[snacks]/grown/berries/rogue/poison", source_amount = POT_JUICE_VOLUME, station = pot, notes = list(juice_note, "Poison jackberries look like jackberries, but their juice is poisoned."), name = "Jackberry juice (poisoned)")
	add_hand_made_step(steps, /datum/reagent/consumable/juice/lemon, list(/datum/reagent/consumable/virgin_drink/lemonade = POT_JUICE_VOLUME * 2), added = water, added_amount = POT_JUICE_VOLUME, source_amount = POT_JUICE_VOLUME, then_added = list("[snacks]/sugar" = 1), station = pot, notes = "With the lemon juice and the water in the pot, stir in the sugar.")

	// ---- Pumpkins: farming/shellplant.dm ----
	var/obj/item/natural/shellplant/pumpkin_plant = /obj/item/natural/shellplant/pumpkin
	add_hand_made_step(steps, pumpkin_plant, list("[rogue]/fruit/pumpkin_sliced" = initial(pumpkin_plant.foodamt)), tool = /obj/item/rogueweapon/huntingknife/cleaver, station = null, notes = list("Chop it with a blade on the CHOP intent.", "Or cut it open, then scoop the slices out with a spoon to keep its shell."))

	// ---- Dairy: dairy.dm ----
	add_hand_made_step(steps, /datum/reagent/consumable/milk, list(/datum/reagent/consumable/milk/salted = 15), source_amount = 15, added = /obj/item/reagent_containers/powder/salt, station = null, notes = "Add the salt to the milk in any container.")
	add_hand_made_step(steps, /datum/reagent/consumable/milk/salted, "[snacks]/butter", source_amount = 15, tool = spoon, station = /obj/item/reagent_containers/glass/bucket, notes = "Churn it in a bucket or a pot.")
	add_hand_made_step(steps, /datum/reagent/consumable/milk/salted, "[rogue]/cheese", source_amount = 5, tool = cloth, station = /obj/item/reagent_containers/glass/bucket, notes = "Strain it through the cloth in a bucket or a pot.")
	add_hand_made_step(steps, "[snacks]/butter", "[rogue]/foodbase/squires_delight", added = "[snacks]/egg", station = null)
	add_hand_made_step(steps, "[snacks]/butterslice", "[rogue]/frosting", added = "[snacks]/sugar")
	add_hand_made_step(steps, cloth, "[rogue]/foodbase/cheesewheel", added = "[rogue]/cheese")
	add_hand_made_step(steps, "[rogue]/foodbase/cheesewheel", "[rogue]/cheddar", added = "[rogue]/cheese", added_amount = 3, notes = list("Add the cheese one serving at a time, then leave the wheel to mature for 5 minutes.", "The cloth comes back once it has matured."))
	add_hand_made_step(steps, "[rogue]/cheddar", "[rogue]/cheddar/aged", station = null, notes = "Leave it to age. Where other food would rot, it turns into aged cheddar.")

	// ---- Cocaudo: expansion/interactions.dm ----
	add_hand_made_step(steps, /obj/item/natural/cocaudo, list("[rogue]/veg/cocaudo_half" = 2), station = null, notes = "Break it open with a few solid blows.")
	add_hand_made_step(steps, "[rogue]/veg/cocaudo_half", list("[rogue]/cocaumole" = 1, /obj/item/reagent_containers/glass/cup/cocaudo_husk = 1, /obj/item/seeds/cocaudo = 2), tool = spoon, station = null, notes = "Scoop it out.")

	name_hand_made_steps(steps)
	return steps

/// Declares one hand-made step. Paths may be given as text, to keep the table short; results may be one path or path -> count.
/// A step whose name is given keeps it; the rest are named after their first result.
/proc/add_hand_made_step(list/steps, source, results, added, added_amount = 1, tool, source_amount = 1, station = /obj/structure/table, notes, list/then_added, name)
	var/datum/hand_made_step/step = new
	step.name = name
	step.source = hand_made_path(source)
	step.source_amount = source_amount
	step.added = list()
	for(var/option in (islist(added) ? added : list(added)))
		if(option)
			step.added += hand_made_path(option)
	step.added_amount = added_amount
	step.then_added = list()
	for(var/path in then_added)
		step.then_added[hand_made_path(path)] = then_added[path]
	step.tool = hand_made_path(tool)
	step.station = station
	step.notes = islist(notes) ? notes : (notes ? list(notes) : list())
	step.results = list()
	if(islist(results))
		for(var/result in results)
			step.results[hand_made_path(result)] = results[result]
	else
		step.results[hand_made_path(results)] = 1
	step.key = "hand|[step.source]|[step.worked_with()]|[jointext(step.then_added, ",")]|[step.results[1]]"
	if(steps[step.key])
		CRASH("Two hand-made steps share the key [step.key].")
	steps[step.key] = step

/// Returns a path given as a path or as text, failing loudly on a typo.
/proc/hand_made_path(path)
	if(!path || ispath(path))
		return path
	var/real_path = text2path(path)
	if(!real_path)
		CRASH("Hand-made step names a type that does not exist: [path]")
	return real_path

/// Names each unnamed step after its first result, adding what it is made from where two would otherwise share a name.
/proc/name_hand_made_steps(list/steps)
	var/list/unnamed = list()
	var/list/name_counts = list()
	for(var/key in steps)
		var/datum/hand_made_step/step = steps[key]
		if(!step.name)
			unnamed += step
			step.name = capitalize(path_display_name(step.results[1]))
		name_counts[step.name]++
	for(var/datum/hand_made_step/step as anything in unnamed)
		if(name_counts[step.name] < 2)
			continue
		var/made_from = path_display_name(step.source)
		if(length(step.added))
			made_from += " and [path_display_name(step.added[1])]"
		step.name = "[step.name] (from [made_from])"

/datum/encyclopedia_kind/hand_made
	label = "Hand-made"
	structured = TRUE
	generated = TRUE

/datum/encyclopedia_kind/hand_made/generated_entries()
	return GLOB.hand_made_steps

/datum/encyclopedia_kind/hand_made/generated_name(datum/hand_made_step/step)
	return step.name

/datum/encyclopedia_kind/hand_made/generated_categories(datum/hand_made_step/step)
	return list(FOOD_CAT_HAND_MADE)

/datum/encyclopedia_kind/hand_made/read_io(datum/hand_made_step/step)
	var/datum/encyclopedia_io/io = new
	// The interactions check with istype(), so any subtype will do; liquids are matched exactly.
	io.add_inputs(list(step.source), !ispath(step.source, /datum/reagent))
	for(var/option in step.added)
		io.add_inputs(list(option), !ispath(option, /datum/reagent))
	for(var/path in step.then_added)
		io.add_inputs(list(path), !ispath(path, /datum/reagent))
	io.add_inputs(list(step.tool), TRUE)
	io.add_outputs(step.results)
	return io

/datum/encyclopedia_kind/hand_made/build_page(datum/hand_made_step/step, datum/encyclopedia_page_builder/page)
	var/list/sections = list()
	sections += page.section("Take", page.row(list(hand_made_item(page, step.source, step.source_amount))))
	if(length(step.added))
		var/list/add_rows = list()
		var/list/options = list()
		for(var/option in step.added)
			options += list(hand_made_item(page, option, step.added_amount))
		add_rows += page.row(options)
		for(var/path in step.then_added)
			add_rows += page.row(list(hand_made_item(page, path, step.then_added[path])))
		sections += page.section(length(add_rows) > 1 ? "Add, in order" : "Add", add_rows, length(add_rows) > 1)
	if(step.tool)
		sections += page.section("Tools", page.row(list(page.item(step.tool, null, TRUE)), null, "not used up"))
	if(step.station)
		sections += page.section("Work at", page.row(list(page.item(step.station, link = FALSE))))

	var/list/results = list()
	for(var/result in step.results)
		results += list(page.result(result, step.results[result]))

	return list(
		"sections" = sections,
		"notes" = step.notes.Copy(),
		"results" = results,
		"food_info" = food_info_lines(step.results[1]),
		"used_in" = page.used_in(step.results),
	)

/// Returns an item or liquid with its amount, linking to whatever makes any subtype of an item.
/datum/encyclopedia_kind/hand_made/proc/hand_made_item(datum/encyclopedia_page_builder/page, path, amount)
	return page.item(path, page.amount(path, amount), !ispath(path, /datum/reagent))
