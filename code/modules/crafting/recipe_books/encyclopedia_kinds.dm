// The kinds of entry the Encyclopedia lists, and how each is drawn.
//
// A kind covers one recipe or book entry type and its subtypes, or a set of generated entries: Preparations, generated from
// snack vars, and hand-made steps, declared in encyclopedia_hand_made.dm. Generated entries are Culinary Codex entries.
// It says which sidebar category an entry goes in and whether it is hidden, then builds the entry's page in one of two ways:
//  - structured, for every recipe: read_io() says what the entry uses and makes, for cross-links, "Used in" and ingredient search,
//    and build_page() returns the sections, results and notes EncyclopediaEntry.tsx draws;
//  - prose, for written guides only: render_html() returns the guide's text as HTML.
// The base kind makes the entry's instance, hands it to those procs and deletes it again, then adds the entry's name and
// the kind's label, so every page has the same heading as its sidebar entry. The encyclopedia_pages unit test holds
// structured pages to one shape.
//
// The cooking kinds read Ratwood's cooking code as it is. If a data-driven food system is ever ported,
// its own data procs should replace their read_io() and build_page().

#define AS_LIST(thing) (islist(thing) ? thing : list(thing))

/datum/encyclopedia_kind
	/// The recipe or book entry type this kind covers, with its subtypes. Null for a generated kind.
	var/root_type
	/// If TRUE, this kind's entries are datums listed by generated_entries(), not types.
	var/generated = FALSE
	/// If TRUE, an item this kind makes links here only when no other kind makes it.
	var/links_last = FALSE
	/// The kind's name, shown on its pages.
	var/label
	/// If TRUE, this kind has read_io() and build_page(); otherwise render_html().
	var/structured = FALSE

/// Returns the sidebar category of an entry type of this kind. io is what the entry uses and makes, or null for a prose page.
/datum/encyclopedia_kind/proc/category(path, datum/encyclopedia_io/io)
	return null

/// Returns TRUE if an entry type of this kind must not be listed.
/datum/encyclopedia_kind/proc/hidden(path)
	return FALSE

/// Returns a generated kind's entries, keyed by entry key.
/datum/encyclopedia_kind/proc/generated_entries()
	return list()

/// Returns a generated entry's display name.
/datum/encyclopedia_kind/proc/generated_name(datum/entry)
	return null

/// Returns the sidebar categories a generated entry is listed under.
/datum/encyclopedia_kind/proc/generated_categories(datum/entry)
	return list()

/// Returns the entry a key stands for, ready to read. Generated entries are shared, not made per page.
/datum/encyclopedia_kind/proc/new_entry(key)
	if(generated)
		return generated_entries()[key]
	var/path = text2path(key)
	return new path()

/// Disposes of an entry from new_entry().
/datum/encyclopedia_kind/proc/dispose_entry(datum/entry)
	if(!generated)
		qdel(entry)

/// Returns what a structured entry uses and makes, as an /datum/encyclopedia_io.
/datum/encyclopedia_kind/proc/io(key)
	var/datum/entry = new_entry(key)
	. = read_io(entry)
	dispose_entry(entry)

/// Returns an entry's page: a structured page, or a prose page holding its HTML as "body_html". Either way it carries the entry's name and the kind's label.
/datum/encyclopedia_kind/proc/page(key, datum/encyclopedia/encyclopedia, mob/user)
	var/datum/entry = new_entry(key)
	var/list/data
	if(structured)
		var/datum/encyclopedia_page_builder/builder = new(encyclopedia, key)
		data = build_page(entry, builder)
		qdel(builder)
	else
		data = list("body_html" = render_html(entry, user))
	dispose_entry(entry)
	data["name"] = encyclopedia.entry_names[key]
	data["kind"] = label
	return data

/datum/encyclopedia_kind/proc/read_io(datum/entry)
	return null

/datum/encyclopedia_kind/proc/build_page(datum/entry, datum/encyclopedia_page_builder/page)
	return null

/datum/encyclopedia_kind/proc/render_html(datum/entry, mob/user)
	return null

/// What a structured entry uses and makes.
/datum/encyclopedia_io
	/// Inputs that must be exactly these types.
	var/list/exact_inputs = list()
	/// Inputs where any subtype will do.
	var/list/subtype_inputs = list()
	var/list/outputs = list()

/datum/encyclopedia_io/proc/add_inputs(list/paths, any_subtype)
	for(var/path in paths)
		if(!path)
			continue
		if(any_subtype)
			subtype_inputs |= path
		else
			exact_inputs |= path

/datum/encyclopedia_io/proc/add_outputs(list/paths)
	for(var/path in paths)
		if(path)
			outputs |= path

/// Returns every input, exact or not.
/datum/encyclopedia_io/proc/inputs()
	return exact_inputs | subtype_inputs

/// Builds one structured page: knows which entry it is for and the Encyclopedia it links into.
/datum/encyclopedia_page_builder
	var/datum/encyclopedia/encyclopedia
	var/key

/datum/encyclopedia_page_builder/New(datum/encyclopedia/encyclopedia, key)
	. = ..()
	src.encyclopedia = encyclopedia
	src.key = key

/datum/encyclopedia_page_builder/Destroy(force)
	encyclopedia = null
	return ..()

/// Returns one item or reagent: name, icon, amount text and, on a cross-linked page, a link to whatever makes it.
/datum/encyclopedia_page_builder/proc/item(path, amount_text, any_subtype = FALSE, link = TRUE)
	var/list/item = list("name" = path_display_name(path))
	if(amount_text)
		item["amount"] = amount_text
	if(ispath(path, /atom))
		var/atom/thing = path
		item["icon"] = "[initial(thing.icon)]"
		item["icon_state"] = initial(thing.icon_state)
	if(link && encyclopedia.linked_keys[key])
		var/producer = encyclopedia.producer_of(path, any_subtype)
		if(producer && producer != key)
			item["link"] = producer
	return item

/// Returns how much of something a page lists: drams of a liquid, or a count of an item. A single item has no
/// amount unless always_count is set.
/datum/encyclopedia_page_builder/proc/amount(path, count, always_count = FALSE)
	if(ispath(path, /datum/reagent))
		return drams_text(count)
	if(count > 1 || always_count)
		return "[count] x"
	return null

/// Returns a result: an item or liquid the page makes, with its amount and no link.
/datum/encyclopedia_page_builder/proc/result(path, count = 1)
	return item(path, amount(path, count), link = FALSE)

/// Returns a row: an optional verb, one or more items (more than one means any one of them) and an optional note.
/datum/encyclopedia_page_builder/proc/row(list/items, label, note)
	return list(list("label" = label, "items" = items, "note" = note))

/// Returns a titled section of rows, or nothing when there are no rows.
/datum/encyclopedia_page_builder/proc/section(title, list/rows, ordered = FALSE)
	if(!length(rows))
		return list()
	return list(list("title" = title, "rows" = rows, "ordered" = ordered))

/// Returns the "Used in" list of the given results, on a cross-linked page.
/datum/encyclopedia_page_builder/proc/used_in(list/outputs)
	return encyclopedia.used_in(outputs, key)

/// Returns a description as plain text. Item descriptions may break lines with <br>, which pages show as line breaks,
/// and may use other markup such as italics, which pages leave out.
/datum/encyclopedia_page_builder/proc/description(text)
	if(!text)
		return null
	var/static/regex/line_break = regex(@"<\/?br\s*\/?>", "gi")
	text = line_break.Replace(text, "\n")
	return STRIP_HTML_SIMPLE(text, length(text) + 1)

/// Returns author-written text as a note: a sentence that starts with a capital and ends with a full stop.
/datum/encyclopedia_page_builder/proc/sentence(text)
	text = capitalize(trim(text))
	if(!(copytext(text, -1) in list(".", "!", "?")))
		text += "."
	return text

/// Returns the note saying what skill a recipe needs, or that anyone can make it.
/datum/encyclopedia_page_builder/proc/skill_note(datum/skill/skill, level)
	if(level > 0 && skill)
		return "Needs [SSskills.level_names_plain[min(level, SKILL_LEVEL_LEGENDARY)]] skill in [initial(skill.name)]."
	return "Anyone can make this."

/// Returns the note saying what a result sells for.
/datum/encyclopedia_page_builder/proc/sell_note(price)
	return "Sells for [price] mammons at normal quality."

/// Returns one row per distinct path in a list that may repeat paths, each with its count.
/datum/encyclopedia_page_builder/proc/counted_rows(list/paths, label, any_subtype = FALSE)
	var/list/counts = list()
	for(var/path in paths)
		if(path)
			counts[path]++
	var/list/rows = list()
	for(var/path in counts)
		rows += row(list(item(path, amount(path, counts[path], TRUE), any_subtype)), label)
	return rows

// ---- Step Recipes ----

/datum/encyclopedia_kind/step_recipe
	root_type = /datum/food_recipe
	label = "Step Recipe"
	structured = TRUE

/datum/encyclopedia_kind/step_recipe/category(path)
	var/datum/food_recipe/recipe = path
	return initial(recipe.book_category)

/datum/encyclopedia_kind/step_recipe/read_io(datum/food_recipe/recipe)
	var/datum/encyclopedia_io/io = new
	// The base item must be exactly its type; each later step takes any subtype of an item.
	io.add_inputs(AS_LIST(recipe.base_item), FALSE)
	for(var/requirement in recipe.ingredients)
		io.add_inputs(AS_LIST(requirement), !ispath(requirement, /datum/reagent))
	io.add_outputs(list(recipe.result_type))
	return io

/datum/encyclopedia_kind/step_recipe/build_page(datum/food_recipe/recipe, datum/encyclopedia_page_builder/page)
	var/list/sections = list()
	var/list/bases = list()
	for(var/base in AS_LIST(recipe.base_item))
		if(base)
			bases += list(page.item(base))
	if(length(bases))
		sections += page.section("Start with", page.row(bases))

	var/list/steps = list()
	for(var/step in 1 to length(recipe.ingredients))
		var/requirement = recipe.ingredients[step]
		if(ispath(requirement, /datum/reagent))
			steps += page.row(list(page.item(requirement, drams_text(recipe.ingredients[requirement]))), "Add")
			continue
		var/is_tool = recipe.step_is_tool(step)
		var/list/options = list()
		for(var/option in AS_LIST(requirement))
			options += list(page.item(option, null, TRUE))
		steps += page.row(options, is_tool ? "Use" : "Add", is_tool ? "not used up" : null)
	sections += page.section("Then, in order", steps, TRUE)

	var/list/notes = list("Assemble it on a table.")
	if(recipe.needs_cooking)
		notes += "Once assembled, bake it in an oven or fry it in a pan over a fire to finish it."
	notes += "Each step takes about [DisplayTimeText(recipe.time_per_step)] before cooking skill modifiers."

	var/list/results = list()
	if(recipe.result_type)
		results += list(page.result(recipe.result_type, recipe.result_amount))

	return list(
		"sections" = sections,
		"notes" = notes,
		"results" = results,
		"food_info" = food_info_lines(recipe.result_type),
		"used_in" = page.used_in(list(recipe.result_type)),
	)

// ---- Stews ----

/datum/encyclopedia_kind/stew
	root_type = /datum/stew_recipe
	label = "Stew"
	structured = TRUE

/datum/encyclopedia_kind/stew/category(path)
	return FOOD_CAT_STEW

/datum/encyclopedia_kind/stew/read_io(datum/stew_recipe/recipe)
	var/datum/encyclopedia_io/io = new
	io.add_inputs(recipe.inputs, TRUE)
	io.add_outputs(list(recipe.output))
	return io

/datum/encyclopedia_kind/stew/build_page(datum/stew_recipe/recipe, datum/encyclopedia_page_builder/page)
	var/list/rows = list()
	for(var/input in recipe.inputs)
		rows += page.row(list(page.item(input, null, TRUE)))
	var/datum/reagent/output = recipe.output
	return list(
		"description" = output ? page.description(initial(output.description)) : null,
		"sections" = page.section("Boil a pot of water, then add any one of", rows),
		"notes" = list("Each ingredient simmers for about [DisplayTimeText(recipe.cooktime)] and uses [VOLUME_PER_STEW_COOK + VOLUME_PER_STEW_COOK_AFTER] drams of water."),
		"results" = output ? list(page.item(output, link = FALSE)) : list(),
		"food_info" = stew_info_lines(output),
		"used_in" = page.used_in(list(output)),
	)

/// Returns plain-text lines describing a stew: how far a full bowl of it feeds.
/proc/stew_info_lines(datum/reagent/output)
	var/list/lines = list()
	if(!ispath(output, /datum/reagent/consumable))
		return lines
	var/datum/reagent/consumable/food = output
	var/obj/item/reagent_containers/glass/bowl/bowl = /obj/item/reagent_containers/glass/bowl
	var/bowl_volume = initial(bowl.volume)
	// Every dram of a consumable gives its nutriment_factor in nutrition; nutrition_unit_label() counts in drams of nutriment.
	var/nutriment_units = bowl_volume * initial(food.nutriment_factor) / BASE_NUTRIMENT_NUTRITION
	if(nutriment_units > 0)
		lines += "Nutrition: a full bowl ([bowl_volume] drams) is [nutrition_unit_label(nutriment_units)]."
	return lines

// ---- Brewing ----

/datum/encyclopedia_kind/brewing
	root_type = /datum/brewing_recipe
	label = "Brew"
	structured = TRUE

/datum/encyclopedia_kind/brewing/category(path)
	return CODEX_CAT_BREWING

/datum/encyclopedia_kind/brewing/read_io(datum/brewing_recipe/recipe)
	var/datum/encyclopedia_io/io = new
	// Kegs and distillers take exact item types.
	io.add_inputs(recipe.needed_crops, FALSE)
	io.add_inputs(recipe.needed_items, FALSE)
	io.add_inputs(recipe.needed_reagents, FALSE)
	io.add_inputs(list(recipe.pre_reqs), FALSE)
	io.add_outputs(list(recipe.reagent_to_brew, recipe.brewed_item))
	io.add_outputs(recipe.age_times)
	return io

/datum/encyclopedia_kind/brewing/build_page(datum/brewing_recipe/recipe, datum/encyclopedia_page_builder/page)
	var/station = recipe.heat_required ? "distiller" : "keg"
	var/list/sections = list()
	if(recipe.pre_reqs)
		sections += page.section("Start from", page.row(list(page.item(recipe.pre_reqs)), null, "just made in the same [station]"))
	var/list/crop_rows = list()
	for(var/input in recipe.needed_crops)
		crop_rows += page.row(list(page.item(input, "[recipe.needed_crops[input]] parts")))
	sections += page.section("Crops", crop_rows)
	var/list/item_rows = list()
	for(var/input in recipe.needed_items)
		item_rows += page.row(list(page.item(input, page.amount(input, recipe.needed_items[input], TRUE))))
	sections += page.section("Items", item_rows)
	var/list/liquid_rows = list()
	for(var/input in recipe.needed_reagents)
		liquid_rows += page.row(list(page.item(input, drams_text(recipe.needed_reagents[input]))))
	sections += page.section("Liquids", liquid_rows)

	var/list/notes = list()
	if(recipe.heat_required)
		notes += "Brew it in a distiller kept at [recipe.heat_required - T0C]C or hotter."
	else
		notes += "Brew it in a keg."
	notes += "Brewing takes [DisplayTimeText(recipe.brew_time)]."
	if(recipe.req_species)
		var/datum/species/species = recipe.req_species
		notes += "Only a [initial(species.name)] knows how to brew this."
	if(recipe.helpful_hints)
		notes += page.sentence(recipe.helpful_hints)
	for(var/datum/reagent/aged as anything in recipe.age_times)
		notes += "After ageing for [DisplayTimeText(recipe.age_times[aged])], it becomes [initial(aged.name)]."
	if(recipe.sell_value)
		notes += "A barrel sells for [recipe.sell_value] mammons."

	var/list/results = list()
	if(recipe.brewed_amount && recipe.reagent_to_brew)
		var/bottles_text = "[recipe.brewed_amount] bottle[recipe.brewed_amount == 1 ? "" : "s"], each [drams_text(recipe.per_brew_amount)]"
		results += list(page.item(recipe.reagent_to_brew, bottles_text, link = FALSE))
	if(recipe.brewed_item)
		results += list(page.item(recipe.brewed_item, page.amount(recipe.brewed_item, recipe.brewed_item_count, TRUE), link = FALSE))

	return list(
		"sections" = sections,
		"notes" = notes,
		"results" = results,
		"used_in" = page.used_in(list(recipe.reagent_to_brew, recipe.brewed_item) + recipe.age_times),
	)

// ---- Crafting-menu recipes, in every Recipe Book ----

/datum/encyclopedia_kind/crafting
	root_type = /datum/crafting_recipe
	label = "Crafting"
	structured = TRUE

/// A recipe that sets no category of its own is listed under what its first result is.
/datum/encyclopedia_kind/crafting/category(path, datum/encyclopedia_io/io)
	var/datum/crafting_recipe/recipe = path
	var/category = initial(recipe.category)
	if(category != "Misc" || !length(io?.outputs))
		return category
	return result_category(io.outputs[1]) || category

/// Sidebar categories for crafting recipes with none of their own, keyed by result type. A result takes its closest listed type.
/datum/encyclopedia_kind/crafting/var/static/list/result_categories = list(
	// Clothing
	/obj/item/clothing/suit/roguetown/armor = "Armor",
	/obj/item/clothing/armor = "Armor",
	/obj/item/clothing/suit = "Shirts & Dresses",
	/obj/item/clothing/head = "Headwear",
	/obj/item/clothing/cloak = "Cloaks & Tabards",
	/obj/item/clothing/under = "Legwear & Underwear",
	/obj/item/legwears = "Legwear & Underwear",
	/obj/item/undies = "Legwear & Underwear",
	/obj/item/clothing/shoes = "Footwear",
	/obj/item/clothing/gloves = "Gloves & Bracers",
	/obj/item/clothing/wrists = "Gloves & Bracers",
	/obj/item/clothing/mask = "Masks & Neckwear",
	/obj/item/clothing/neck = "Masks & Neckwear",
	/obj/item/clothing/mask/cigarette = "Smokeables",
	/obj/item/clothing/ring = "Jewelry",
	/obj/item/clothing/barding = "Barding",
	/obj/item/caparison = "Barding",
	/obj/item/flowercrown = "Headwear",
	/obj/item/catbell = "Masks & Neckwear",
	/obj/item/storage = "Belts & Bags",
	/obj/item/quiver = "Belts & Bags",
	/obj/item/twstrap = "Belts & Bags",
	/obj/item/hurlstrap = "Belts & Bags",
	/obj/item/bmbstrap = "Belts & Bags",
	/obj/item/pillow = "Bedding",
	/obj/item/cushion = "Bedding",
	/obj/item/bedsheet = "Bedding",
	/obj/item/bedroll = "Bedding",
	/obj/item/burial_shroud = "Bedding",
	// Other items
	/obj/item/ammo_casing = "Ranged",
	/obj/item/gun = "Ranged",
	/obj/item/powderflask = "Ranged",
	/obj/item/cannon_fuse = "Ranged",
	/obj/item/bait = "Hunting",
	/obj/item/tent_kit = "Construction",
	/obj/item/millstone = "Workstations",
	/obj/item/bouquet = "Decoration",
	/obj/item/rogueweapon = "Weapons",
	/obj/item/dice = "Games",
	/obj/item/toy = "Games",
	/obj/item/bodypart = "Prosthetics",
	/obj/item/natural = "Materials",
	/obj/item/grown = "Materials",
	/obj/item/rogueore = "Materials",
	/obj/item/alch = "Materials",
	/obj/item/reagent_containers/food = "Materials",
	/obj/item/reagent_containers = "Houseware",
	/obj/item/handmirror = "Houseware",
	/obj/item/kitchen = "Houseware",
	/obj/item/cooking = "Houseware",
	/obj/item/roguebin = "Furniture",
	/obj/item/chair = "Furniture",
	/obj/item/carvedgem/shell = "Shell Carvings",
	/obj/item/carvedgem/jade = "Jade Carvings",
	/obj/item/carvedgem/onyxa = "Onyxa Carvings",
	/obj/item/carvedgem/turq = "Cerulite Carvings",
	/obj/item/carvedgem/coral = "Heartstone Carvings",
	/obj/item/carvedgem/amber = "Amber Carvings",
	/obj/item/carvedgem/opal = "Opal Carvings",
	/obj/item/carvedgem/chitin = "Chitin Carvings",
	/obj/item/carvedgem/rose = "Rose Carvings",
	/obj/item = "Tools",
	// Building
	/turf/open = "Floors",
	/turf/closed = "Walls",
	/obj/structure/mineral_door = "Doors & Windows",
	/obj/structure/roguewindow = "Doors & Windows",
	/obj/structure/floordoor = "Doors & Windows",
	/obj/structure/bars = "Doors & Windows",
	/obj/structure/stairs = "Construction",
	/obj/structure/wallladder = "Construction",
	/obj/structure/pillar = "Construction",
	/obj/structure/fluff/railing = "Construction",
	/obj/structure/barricade = "Construction",
	/obj/structure/spike_pit = "Construction",
	/obj/structure/roguetent = "Construction",
	/obj/machinery/light = "Lighting",
	/obj/structure/curtain = "Curtains & Canopies",
	/obj/structure/drape = "Curtains & Canopies",
	/obj/structure/fluff/canopy = "Curtains & Canopies",
	/obj/structure/fluff/statue = "Statues",
	/obj/structure/wonder = "Shrines",
	/obj/structure/ascendant_altar = "Shrines",
	/obj/structure/fluff/psycross = "Shrines",
	/obj/structure/bondage = "Restraints & Torture",
	/obj/structure/pillory = "Restraints & Torture",
	/obj/structure/noose = "Restraints & Torture",
	/obj/structure/wooden_horse = "Restraints & Torture",
	/obj/structure/meathook = "Restraints & Torture",
	/obj/structure/fluff/headstake = "Restraints & Torture",
	/obj/machinery = "Workstations",
	/obj/structure/fluff/alch = "Workstations",
	/obj/structure/fluff/ceramicswheel = "Workstations",
	/obj/structure/fluff/grindwheel = "Workstations",
	/obj/structure/bakers_trough = "Workstations",
	/obj/structure/smoker = "Workstations",
	/obj/structure/fermentation_keg = "Workstations",
	/obj/structure/composter = "Workstations",
	/obj/structure/apiary = "Workstations",
	/obj/structure/handcart = "Workstations",
	/obj/structure/plough = "Workstations",
	/obj/structure/roguemachine = "Machinery",
	/obj/structure/autosmither = "Machinery",
	/obj/structure/windmill = "Machinery",
	/obj/structure/infernalengine = "Machinery",
	/obj/structure/lever = "Machinery",
	/obj/structure/englauncher = "Ranged",
	/obj/structure/pressure_plate = "Traps",
	/obj/structure/quicksand = "Traps",
	/obj/structure/table = "Furniture",
	/obj/structure/chair = "Furniture",
	/obj/structure/bed = "Furniture",
	/obj/structure/closet = "Furniture",
	/obj/structure/rack = "Furniture",
	/obj/structure/mannequin = "Furniture",
	/obj/structure/mirror = "Furniture",
	/obj/structure = "Decoration",
)

/// Returns the sidebar category of a crafting result, from its closest type in result_categories.
/datum/encyclopedia_kind/crafting/proc/result_category(result)
	for(var/path = result; path; path = type2parent(path))
		if(result_categories[path])
			return result_categories[path]
	return null

/datum/encyclopedia_kind/crafting/hidden(path)
	var/datum/crafting_recipe/recipe = path
	return initial(recipe.hides_from_books)

/datum/encyclopedia_kind/crafting/read_io(datum/crafting_recipe/recipe)
	var/datum/encyclopedia_io/io = new
	io.add_inputs(recipe.reqs, recipe.subtype_reqs)
	io.add_inputs(recipe.tools, recipe.subtype_reqs)
	io.add_inputs(recipe.chem_catalysts, recipe.subtype_reqs)
	io.add_outputs(AS_LIST(recipe.result))
	return io

/datum/encyclopedia_kind/crafting/build_page(datum/crafting_recipe/recipe, datum/encyclopedia_page_builder/page)
	var/any_subtype = recipe.subtype_reqs
	var/any_text = any_subtype ? " any" : ""
	var/list/sections = list()
	var/list/requirement_rows = list()
	for(var/input in recipe.reqs)
		var/count = recipe.reqs[input]
		if(ispath(input, /datum/reagent))
			requirement_rows += page.row(list(page.item(input, drams_text(count), any_subtype)))
		else if(ispath(input, /obj))
			requirement_rows += page.row(list(page.item(input, "[count] x[any_text]", any_subtype)))
	sections += page.section("Requirements", requirement_rows)
	var/list/tool_rows = list()
	for(var/input in recipe.tools)
		tool_rows += page.row(list(page.item(input, any_subtype ? "any" : null, any_subtype)), null, "not used up")
	sections += page.section("Tools", tool_rows)
	var/list/liquid_rows = list()
	for(var/input in recipe.chem_catalysts)
		liquid_rows += page.row(list(page.item(input, drams_text(recipe.chem_catalysts[input]), any_subtype)), null, "not used up")
	sections += page.section("Liquids", liquid_rows)
	if(recipe.structurecraft)
		sections += page.section("Work next to", page.row(list(page.item(recipe.structurecraft, link = FALSE))))

	var/list/notes = list()
	if(recipe.req_table)
		notes += "Work next to a table."
	if(recipe.wallcraft)
		notes += "Work next to a wall."
	notes += page.skill_note(recipe.skillcraft, recipe.craftdiff)
	if(recipe.time)
		notes += "Takes about [DisplayTimeText(recipe.time)]."

	var/list/result_counts = list()
	for(var/output in AS_LIST(recipe.result))
		if(output)
			result_counts[output]++
	var/list/results = list()
	var/atom/first_result
	for(var/output in result_counts)
		if(!first_result)
			first_result = output
		var/list/result_item = page.result(output, result_counts[output])
		// Some results, such as wall decorations, have no name of their own.
		if(!result_item["name"])
			result_item["name"] = recipe.name
		results += list(result_item)

	var/sell_price = recipe.sellprice
	if(!sell_price && ispath(first_result, /atom/movable))
		var/atom/movable/movable = first_result
		sell_price = initial(movable.sellprice)
	if(sell_price)
		notes += page.sell_note(sell_price)

	var/list/data = list(
		"description" = ispath(first_result, /atom) ? page.description(initial(first_result.desc)) : null,
		"sections" = sections,
		"notes" = notes,
		"results" = results,
		"food_info" = food_info_lines(first_result),
		"used_in" = page.used_in(result_counts),
	)
	// The old crafting window showed a weapon's or armour's properties; keep them until items get stat cards.
	if(ispath(first_result, /obj))
		data["extra_html"] = book_item_stats_html(first_result)
	return data

/// Crafting-menu cooking: in the Culinary Codex, under the drying rack or the crafting menu.
/datum/encyclopedia_kind/crafting/cooking
	root_type = /datum/crafting_recipe/roguetown/cooking

/datum/encyclopedia_kind/crafting/cooking/category(path)
	var/datum/crafting_recipe/recipe = path
	return ispath(initial(recipe.structurecraft), /obj/machinery/tanningrack) ? FOOD_CAT_DRYING : CODEX_CAT_CRAFTING

// ---- Smithing ----

/datum/encyclopedia_kind/anvil
	root_type = /datum/anvil_recipe
	label = "Smithing"
	structured = TRUE

/// Listed by market category, such as "Armor (Helmets)". A recipe without one falls back to its anvil menu group.
/datum/encyclopedia_kind/anvil/category(path)
	var/datum/anvil_recipe/recipe = path
	if(initial(recipe.display_category))
		return initial(recipe.display_category)
	var/i_type = initial(recipe.i_type)
	if(!i_type)
		return null
	// These groups have market categories of their own, so their leftovers sit beside them.
	var/static/list/grouped_types = list("Armor", "Weapons", "Tools", "Valuables")
	return (i_type in grouped_types) ? "[i_type] (Other)" : i_type

/datum/encyclopedia_kind/anvil/hidden(path)
	var/datum/anvil_recipe/recipe = path
	return initial(recipe.hides_from_books)

/datum/encyclopedia_kind/anvil/read_io(datum/anvil_recipe/recipe)
	var/datum/encyclopedia_io/io = new
	// The anvil takes any subtype of the bar or blade, and the work any subtype of each added item.
	io.add_inputs(list(recipe.req_bar, recipe.req_blade), TRUE)
	io.add_inputs(recipe.additional_items, TRUE)
	io.add_outputs(list(recipe.created_item))
	return io

/datum/encyclopedia_kind/anvil/build_page(datum/anvil_recipe/recipe, datum/encyclopedia_page_builder/page)
	var/list/sections = list()
	var/list/starts = list()
	for(var/start in list(recipe.req_bar, recipe.req_blade))
		if(start)
			starts += list(page.item(start, null, TRUE))
	sections += page.section("Start with", page.row(starts))
	var/list/additions = page.counted_rows(recipe.additional_items, null, TRUE)
	sections += page.section("Then add", additions)
	sections += page.section("Work at", page.row(list(page.item(/obj/machinery/anvil, link = FALSE))))

	var/list/notes = list()
	if(length(additions))
		notes += "Hammer it on the anvil, adding each item when the work calls for it."
	else
		notes += "Hammer it on the anvil until it is done."
	if(recipe.req_blade)
		for(var/addition in recipe.additional_items)
			if(ispath(addition, /obj/item/ingot))
				notes += "Starting from a blade saves one of the added ingots."
				break
	notes += page.skill_note(recipe.appro_skill, recipe.craftdiff)
	if(recipe.req_trait)
		notes += "Only a smith with [recipe.req_trait] can make this."

	var/atom/movable/created = recipe.created_item
	if(initial(created.sellprice))
		notes += page.sell_note(initial(created.sellprice))

	var/list/data = list(
		"description" = page.description(initial(created.desc)),
		"sections" = sections,
		"notes" = notes,
		"results" = list(page.result(created, recipe.createditem_num)),
		"used_in" = page.used_in(list(created)),
	)
	// The old anvil window showed a weapon's or armour's properties; keep them until items get stat cards.
	data["extra_html"] = book_item_stats_html(created)
	return data

// ---- Alchemy ----

/datum/encyclopedia_kind/alch_grind
	root_type = /datum/alch_grind_recipe
	label = "Grinding"
	structured = TRUE

/datum/encyclopedia_kind/alch_grind/category(path)
	var/datum/alch_grind_recipe/recipe = path
	return initial(recipe.category)

/datum/encyclopedia_kind/alch_grind/read_io(datum/alch_grind_recipe/recipe)
	var/datum/encyclopedia_io/io = new
	// A picky recipe takes exactly its input type; any other takes subtypes too.
	io.add_inputs(list(recipe.valid_input), !recipe.picky)
	io.add_outputs(recipe.valid_outputs)
	io.add_outputs(recipe.bonus_chance_outputs)
	return io

/datum/encyclopedia_kind/alch_grind/build_page(datum/alch_grind_recipe/recipe, datum/encyclopedia_page_builder/page)
	var/any_subtype = !recipe.picky
	var/list/sections = list()
	sections += page.section("Grind", page.row(list(page.item(recipe.valid_input, any_subtype ? "any" : null, any_subtype))))
	var/list/tool_rows = list()
	tool_rows += page.row(list(page.item(/obj/item/reagent_containers/glass/mortar, link = FALSE)), null, "not used up")
	tool_rows += page.row(list(page.item(/obj/item/pestle, link = FALSE)), null, "not used up")
	sections += page.section("Tools", tool_rows)

	var/list/results = list()
	for(var/output in recipe.valid_outputs)
		var/count = recipe.valid_outputs[output]
		results += list(page.result(output, count))
	for(var/output in recipe.bonus_chance_outputs)
		results += list(page.item(output, "[recipe.bonus_chance_outputs[output]]% chance of another", link = FALSE))

	return list(
		"sections" = sections,
		"notes" = list(
			"Put it in an alchemical mortar and grind it with a pestle.",
			page.skill_note(null, 0),
		),
		"results" = results,
		"used_in" = page.used_in(recipe.valid_outputs | recipe.bonus_chance_outputs),
	)

/datum/encyclopedia_kind/alch_cauldron
	root_type = /datum/alch_cauldron_recipe
	label = "Potion"
	structured = TRUE

/datum/encyclopedia_kind/alch_cauldron/category(path)
	var/datum/alch_cauldron_recipe/recipe = path
	return initial(recipe.category)

/datum/encyclopedia_kind/alch_cauldron/read_io(datum/alch_cauldron_recipe/recipe)
	var/datum/encyclopedia_io/io = new
	io.add_inputs(list(/datum/reagent/water), FALSE)
	io.add_outputs(recipe.output_reagents)
	io.add_outputs(recipe.output_items)
	return io

/datum/encyclopedia_kind/alch_cauldron/build_page(datum/alch_cauldron_recipe/recipe, datum/encyclopedia_page_builder/page)
	var/obj/machinery/light/rogue/cauldron/cauldron = /obj/machinery/light/rogue/cauldron
	var/obj/machinery/light/rogue/cauldron/folding = /obj/machinery/light/rogue/cauldron/folding
	var/list/sections = list()
	sections += page.section("Fill with", page.row(list(page.item(/datum/reagent/water, drams_text(initial(cauldron.waterneed)))), null, "[initial(folding.waterneed)] in a folding cauldron"))
	sections += page.section("Work at", page.row(list(page.item(cauldron, link = FALSE))))

	var/list/results = list()
	for(var/output in recipe.output_reagents)
		results += list(page.item(output, drams_text(recipe.output_reagents[output]), link = FALSE))
	for(var/output in recipe.output_items)
		results += list(page.item(output, link = FALSE))

	// Which ingredients make which potion is found by smell in game, so the page names only the smell.
	return list(
		"sections" = sections,
		"notes" = list(
			"Light the cauldron, then add alchemical ingredients that smell of [recipe.smells_like], at least two of them.",
			"It brews once the ingredients have boiled for a while.",
			page.skill_note(/datum/skill/craft/alchemy, recipe.skill_required),
			"Too little skill ruins the brew and wastes its ingredients.",
		),
		"results" = results,
		"used_in" = page.used_in(recipe.output_reagents | recipe.output_items),
	)

// ---- Rune rituals ----

/datum/encyclopedia_kind/runeritual
	root_type = /datum/runeritual
	label = "Ritual"
	structured = TRUE

/datum/encyclopedia_kind/runeritual/category(path)
	var/datum/runeritual/ritual = path
	return initial(ritual.category)

/datum/encyclopedia_kind/runeritual/read_io(datum/runeritual/ritual)
	var/datum/encyclopedia_io/io = new
	// A rune takes any subtype of each requirement, and any one type of a listed set.
	for(var/requirement in ritual.required_atoms)
		io.add_inputs(AS_LIST(requirement), TRUE)
	io.add_outputs(ritual.result_atoms)
	io.add_outputs(list(ritual.mob_to_summon))
	return io

/datum/encyclopedia_kind/runeritual/build_page(datum/runeritual/ritual, datum/encyclopedia_page_builder/page)
	var/list/requirement_rows = list()
	var/needs_liquid = FALSE
	for(var/requirement in ritual.required_atoms)
		var/count = ritual.required_atoms[requirement]
		var/list/options = list()
		for(var/option in AS_LIST(requirement))
			if(ispath(option, /datum/reagent))
				needs_liquid = TRUE
				options += list(page.item(option, drams_text(count), TRUE))
			else
				options += list(ritual_item(page, option, count))
		requirement_rows += page.row(options)
	var/list/sections = list()
	sections += page.section("Requirements", requirement_rows)
	var/tool = ritual.tier >= 2 ? /obj/item/rogueweapon/huntingknife/idagger/silver/arcyne : /obj/item/chalk
	sections += page.section("Draw the rune with", page.row(list(page.item(tool, link = FALSE)), null, "not used up"))

	var/list/notes = list("Draw the ritual's rune, gather the requirements on and around it, then invoke it.")
	if(needs_liquid)
		notes += "Each liquid must be in an open container holding at least 15 drams."
	if(ritual.tier)
		notes += "Complexity tier: [ritual.tier]."

	var/list/results = list()
	for(var/output in ritual.result_atoms)
		results += list(page.item(output, link = FALSE))
	if(ritual.mob_to_summon)
		results += list(page.item(ritual.mob_to_summon, link = FALSE))

	return list(
		"description" = page.description(ritual.desc),
		"sections" = sections,
		"notes" = notes,
		"results" = results,
		"used_in" = page.used_in(ritual.result_atoms),
	)

/// Returns a ritual requirement as a page item. A rune takes any body or carcass for a creature, so those have no icon.
/datum/encyclopedia_kind/runeritual/proc/ritual_item(datum/encyclopedia_page_builder/page, path, count)
	var/list/item = page.item(path, page.amount(path, count, TRUE), TRUE)
	if(ispath(path, /mob/living/carbon/human))
		item["name"] = count > 1 ? "bodies" : "body"
	else if(ispath(path, /mob/living))
		item["name"] = count > 1 ? "carcasses of any kind" : "carcass of any kind"
	else
		return item
	item -= "icon"
	item -= "icon_state"
	return item

// ---- Written guides ----

/datum/encyclopedia_kind/book_entry
	root_type = /datum/book_entry
	label = "Guide"

/datum/encyclopedia_kind/book_entry/category(path)
	var/datum/book_entry/entry = path
	return initial(entry.category)

/datum/encyclopedia_kind/book_entry/render_html(datum/book_entry/entry, mob/user)
	return entry.inner_book_html(user)

// ---- Preparations ----

/// A way to turn one food into another with a single action at one station.
/datum/preparation_method
	/// Short name used in Preparation keys.
	var/id
	/// Sidebar categories its Preparations are listed under.
	var/list/categories
	/// Starts a food info line, e.g. "Bakes into".
	var/food_info_verb

/// Returns TRUE if items of this type can go through this method. Most methods are for food only.
/datum/preparation_method/proc/applies_to(path)
	return ispath(path, /obj/item/reagent_containers/food/snacks)

/// Returns what an item type turns into by this method, or null.
/datum/preparation_method/proc/result_of(obj/item/reagent_containers/food/snacks/item_type)
	return null

/// Returns how many results one source makes.
/datum/preparation_method/proc/amount_of(obj/item/reagent_containers/food/snacks/item_type)
	return 1

/// Returns how the method is done, as one sentence.
/datum/preparation_method/proc/how_text(obj/item/reagent_containers/food/snacks/item_type)
	return null

/// Returns the food info line saying what an item type turns into by this method.
/datum/preparation_method/proc/food_info_line(obj/item/reagent_containers/food/snacks/item_type, atom/result)
	return "[food_info_verb] [initial(result.name)]."

/datum/preparation_method/bake
	id = "bake"
	categories = list(FOOD_CAT_OVEN)
	food_info_verb = "Bakes into"

/datum/preparation_method/bake/applies_to(path)
	return ..() || ispath(path, /obj/item/seeds)

/datum/preparation_method/bake/result_of(obj/item/reagent_containers/food/snacks/item_type)
	return initial(item_type.cooked_type)

/datum/preparation_method/bake/how_text(item_type)
	return "Bake it in an oven."

/datum/preparation_method/fry
	id = "fry"
	categories = list(FOOD_CAT_PAN)
	food_info_verb = "Fries into"

/datum/preparation_method/fry/applies_to(path)
	return ..() || ispath(path, /obj/item/seeds)

/datum/preparation_method/fry/result_of(obj/item/reagent_containers/food/snacks/item_type)
	// Seeds roast into their cooked_type over a fire as in an oven.
	if(ispath(item_type, /obj/item/seeds))
		var/obj/item/seeds/seed_type = item_type
		return initial(seed_type.cooked_type)
	return initial(item_type.fried_type)

/datum/preparation_method/fry/how_text(item_type)
	return "Fry it in a pan over a hearth, firebowl or campfire."

/// A food whose baked and fried results match: one Preparation, listed under both the Oven and the Pan.
/datum/preparation_method/bake_or_fry
	id = "bakeorfry"
	categories = list(FOOD_CAT_OVEN, FOOD_CAT_PAN)

/datum/preparation_method/bake_or_fry/how_text(item_type)
	return "Bake it in an oven, or fry it in a pan over a hearth, firebowl or campfire."

/datum/preparation_method/deep_fry
	id = "deepfry"
	categories = list(FOOD_CAT_DEEP_FRIED)
	food_info_verb = "Deep fries into"

/datum/preparation_method/deep_fry/result_of(obj/item/reagent_containers/food/snacks/item_type)
	return initial(item_type.deep_fried_type)

/datum/preparation_method/deep_fry/how_text(item_type)
	return "Deep fry it in a pot of hot tallow over a fire. Each one uses [TALLOW_PER_DEEP_FRY] drams of tallow."

/datum/preparation_method/boil
	id = "boil"
	categories = list(FOOD_CAT_BOILED)
	food_info_verb = "Boils into"

/datum/preparation_method/boil/result_of(obj/item/reagent_containers/food/snacks/item_type)
	return initial(item_type.boiled_type)

/datum/preparation_method/boil/how_text(item_type)
	return "Boil it in a pot of boiling water. Each one uses [VOLUME_PER_BOIL] drams of water."

/datum/preparation_method/smoke
	id = "smoke"
	categories = list(FOOD_CAT_SMOKER)
	food_info_verb = "Smokes into"

/datum/preparation_method/smoke/result_of(obj/item/reagent_containers/food/snacks/item_type)
	return initial(item_type.smoked_type)

/datum/preparation_method/smoke/how_text(item_type)
	return "Hang it in a smoker."

/datum/preparation_method/slice
	id = "slice"
	categories = list(FOOD_CAT_SLICING)

/datum/preparation_method/slice/result_of(obj/item/reagent_containers/food/snacks/item_type)
	return initial(item_type.slices_num) > 0 ? initial(item_type.slice_path) : null

/datum/preparation_method/slice/amount_of(obj/item/reagent_containers/food/snacks/item_type)
	return initial(item_type.slices_num)

/datum/preparation_method/slice/how_text(obj/item/reagent_containers/food/snacks/item_type)
	var/intent = initial(item_type.slice_bclass) == BCLASS_CHOP ? "CHOP" : "CUT"
	return "Put it on a table and cut it with a short blade on the [intent] intent."

/datum/preparation_method/slice/food_info_line(obj/item/reagent_containers/food/snacks/item_type, atom/result)
	return "Can be cut into [amount_of(item_type)] x [initial(result.name)]."

/// Milling works on any item with a mill_result, such as grain, sugarcane and peppercorns.
/datum/preparation_method/mill
	id = "mill"
	categories = list(FOOD_CAT_MILLING)
	food_info_verb = "Mills into"

/datum/preparation_method/mill/applies_to(path)
	return ispath(path, /obj/item)

/datum/preparation_method/mill/result_of(obj/item/item_type)
	return initial(item_type.mill_result)

/datum/preparation_method/mill/how_text(item_type)
	return "Grind it on a millstone, or feed it to an autogrinder."

/// Every Preparation method, in food info order.
GLOBAL_LIST_INIT(preparation_methods, init_preparation_methods())

/proc/init_preparation_methods()
	return list(
		new /datum/preparation_method/bake,
		new /datum/preparation_method/fry,
		new /datum/preparation_method/bake_or_fry,
		new /datum/preparation_method/deep_fry,
		new /datum/preparation_method/boil,
		new /datum/preparation_method/smoke,
		new /datum/preparation_method/slice,
		new /datum/preparation_method/mill,
	)

/// Every Preparation, keyed by its Encyclopedia key.
GLOBAL_LIST_EMPTY(cooking_preparations)

/// Turning one food into another with a single action at one station. Generated from item vars such as cooked_type, never defined by hand.
/datum/cooking_preparation
	var/key
	var/name
	var/datum/preparation_method/method
	var/source
	var/result
	var/amount = 1

/// Returns what an item type turns into by each Preparation method, as method -> result type. Leaves out methods it has no result for.
/proc/item_preparation_results(obj/item/item_type)
	var/list/results = list()
	for(var/datum/preparation_method/method as anything in GLOB.preparation_methods)
		if(!method.applies_to(item_type))
			continue
		var/result = method.result_of(item_type)
		if(ispath(result, /obj/item) && result != item_type)
			results[method] = result
	return results

/// Returns every Preparation, generating them on first use.
/proc/get_cooking_preparations()
	if(length(GLOB.cooking_preparations))
		return GLOB.cooking_preparations
	var/datum/preparation_method/bake = locate(/datum/preparation_method/bake) in GLOB.preparation_methods
	var/datum/preparation_method/fry = locate(/datum/preparation_method/fry) in GLOB.preparation_methods
	var/datum/preparation_method/bake_or_fry = locate(/datum/preparation_method/bake_or_fry) in GLOB.preparation_methods
	var/list/preparations = list()
	// Every item, not just food: milling works on anything with a mill_result.
	for(var/obj/item/item_type as anything in subtypesof(/obj/item))
		if(is_abstract(item_type) || !initial(item_type.name))
			continue
		var/list/results = item_preparation_results(item_type)
		if(!length(results))
			continue
		// A subtype that looks and cooks exactly like its listed parent would only repeat the parent's pages.
		var/obj/item/parent_type = type2parent(item_type)
		if(ispath(parent_type, /obj/item) && !is_abstract(parent_type) && initial(parent_type.name) == initial(item_type.name))
			var/list/parent_results = item_preparation_results(parent_type)
			for(var/method in parent_results)
				if(results[method] == parent_results[method])
					results -= method
		if(results[bake] && results[bake] == results[fry])
			results[bake_or_fry] = results[bake]
			results -= bake
			results -= fry
		for(var/datum/preparation_method/method as anything in results)
			add_cooking_preparation(preparations, method, item_type, results[method])
	name_cooking_preparations(preparations)
	GLOB.cooking_preparations = preparations
	return preparations

/proc/add_cooking_preparation(list/preparations, datum/preparation_method/method, source, result)
	var/datum/cooking_preparation/preparation = new
	preparation.key = "prep|[method.id]|[source]"
	preparation.method = method
	preparation.source = source
	preparation.result = result
	preparation.amount = method.amount_of(source)
	preparations[preparation.key] = preparation

/// Names each Preparation after its result, adding the source where two in one category would otherwise share a name.
/proc/name_cooking_preparations(list/preparations)
	var/list/name_counts = list()
	for(var/key in preparations)
		var/datum/cooking_preparation/preparation = preparations[key]
		var/atom/result = preparation.result
		preparation.name = capitalize(initial(result.name))
		for(var/category in preparation.method.categories)
			name_counts["[category]|[preparation.name]"]++
	for(var/key in preparations)
		var/datum/cooking_preparation/preparation = preparations[key]
		for(var/category in preparation.method.categories)
			if(name_counts["[category]|[preparation.name]"] > 1)
				var/atom/source = preparation.source
				preparation.name = "[preparation.name] (from [initial(source.name)])"
				break

/datum/encyclopedia_kind/preparation
	label = "Preparation"
	structured = TRUE
	generated = TRUE
	// An item a recipe makes links to the recipe rather than to a Preparation.
	links_last = TRUE

/datum/encyclopedia_kind/preparation/generated_entries()
	return get_cooking_preparations()

/datum/encyclopedia_kind/preparation/generated_name(datum/cooking_preparation/preparation)
	return preparation.name

/datum/encyclopedia_kind/preparation/generated_categories(datum/cooking_preparation/preparation)
	return preparation.method.categories

/datum/encyclopedia_kind/preparation/read_io(datum/cooking_preparation/preparation)
	var/datum/encyclopedia_io/io = new
	io.add_inputs(list(preparation.source), FALSE)
	io.add_outputs(list(preparation.result))
	return io

/datum/encyclopedia_kind/preparation/build_page(datum/cooking_preparation/preparation, datum/encyclopedia_page_builder/page)
	return list(
		"sections" = page.section("Take", page.row(list(page.item(preparation.source)))),
		"notes" = list(preparation.method.how_text(preparation.source)),
		"results" = list(page.result(preparation.result, preparation.amount)),
		"food_info" = food_info_lines(preparation.result),
		"used_in" = page.used_in(list(preparation.result)),
	)

// ---- Food info ----

/// Returns plain-text lines describing a food: fare quality, nutrition, what it contains, eat effects and the Preparations it can go through.
/proc/food_info_lines(atom/result_path)
	if(!ispath(result_path, /obj/item/reagent_containers/food/snacks))
		return list()
	var/obj/item/reagent_containers/food/snacks/proto = new result_path()
	var/list/lines = list()

	switch(proto.faretype)
		if(FARE_IMPOVERISHED)
			lines += "Quality: Impoverished (fit for the desperate)."
		if(FARE_POOR)
			lines += "Quality: Poor (fit for the poor)."
		if(FARE_NEUTRAL)
			lines += "Quality: Neutral (decent food)."
		if(FARE_FINE)
			lines += "Quality: Fine."
		if(FARE_LAVISH)
			lines += "Quality: Lavish."

	var/nutriment_total = 0
	var/list/declared_reagents = proto.list_reagents
	if(islist(declared_reagents))
		nutriment_total += declared_reagents[/datum/reagent/consumable/nutriment] || 0
	var/list/declared_bonus = proto.bonus_reagents
	if(islist(declared_bonus))
		nutriment_total += declared_bonus[/datum/reagent/consumable/nutriment] || 0
	if(nutriment_total > 0)
		lines += "Nutrition: [nutrition_unit_label(nutriment_total)] ([nutriment_total] units)."

	var/list/other_reagents = list()
	if(islist(declared_reagents))
		for(var/datum/reagent/reagent as anything in declared_reagents)
			if(reagent == /datum/reagent/consumable/nutriment)
				continue
			other_reagents += "[initial(reagent.name)] ([declared_reagents[reagent]]u)"
	if(length(other_reagents))
		lines += "Also contains: [other_reagents.Join(", ")]."

	var/buff_desc = describe_food_effect(proto.eat_effect)
	if(buff_desc)
		lines += "Effect on eating: [buff_desc]."
	var/extra_desc = describe_food_effect(proto.extra_eat_effect)
	if(extra_desc)
		lines += "Bonus effect: [extra_desc]."
	qdel(proto)

	var/list/results = item_preparation_results(result_path)
	for(var/datum/preparation_method/method as anything in results)
		lines += method.food_info_line(result_path, results[method])
	return lines

/proc/describe_food_effect(effect_path)
	if(!ispath(effect_path, /datum/status_effect))
		return null
	var/datum/status_effect/effect = effect_path
	var/label
	var/alert_path = initial(effect.alert_type)
	if(ispath(alert_path, /atom))
		var/atom/alert = alert_path
		label = initial(alert.name)
	if(!label)
		label = initial(effect.id) || "[effect_path]"
	var/duration = initial(effect.duration)
	if(duration > 0)
		return "[label] for [DisplayTimeText(duration)]"
	return "[label]"

/proc/nutrition_unit_label(amount)
	if(amount >= NUTRITION_FIVE_MEALS)
		return "five meals or more"
	if(amount >= NUTRITION_THREE_AND_HALF_MEALS)
		return "three-and-a-half meals"
	if(amount >= NUTRITION_TWO_AND_HALF_MEALS)
		return "two-and-a-half meals"
	if(amount >= NUTRITION_TWO_MEALS)
		return "two meals"
	if(amount >= NUTRITION_MEAL_AND_HALF)
		return "a meal and a half"
	if(amount >= NUTRITION_MEAL_AND_QUARTER)
		return "a meal and a quarter"
	if(amount >= NUTRITION_FULL_MEAL)
		return "a full meal"
	if(amount >= NUTRITION_THREE_QUARTER_MEAL)
		return "three-quarters of a meal"
	if(amount >= NUTRITION_HALF_MEAL)
		return "half a meal"
	if(amount >= NUTRITION_QUARTER_MEAL)
		return "a quarter of a meal"
	return "a small bite"

#undef AS_LIST
