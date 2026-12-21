/// Every entry in every Chapter of the Encyclopedia builds its page, and every page is presented the same way
/datum/unit_test/encyclopedia_pages

/datum/unit_test/encyclopedia_pages/Run()
	var/datum/encyclopedia/encyclopedia = new /datum/encyclopedia()
	// Some guides describe live game state for their reader.
	var/mob/living/carbon/human/consistent/reader = allocate(/mob/living/carbon/human/consistent)
	TEST_ASSERT(length(encyclopedia.chapters), "The Encyclopedia must have Chapters.")

	// Only written guides are prose; every kind of recipe gets a structured page.
	for(var/datum/encyclopedia_kind/kind as anything in encyclopedia.kinds + encyclopedia.generated_kinds)
		if(!kind.structured && kind.root_type != /datum/book_entry)
			TEST_FAIL("[kind.type] must build structured pages: only written guides may be prose.")

	var/list/checked = list()
	for(var/datum/encyclopedia_chapter/chapter as anything in encyclopedia.chapters)
		for(var/list/entry as anything in chapter.entries)
			var/key = entry["key"]
			if(checked[key])
				continue
			checked[key] = TRUE
			var/where = "[key] in [chapter.name]"
			if(!entry["name"] || entry["name"] != capitalize(entry["name"]))
				TEST_FAIL("[where] must have a capitalised name, not \"[entry["name"]]\".")
			var/list/page = encyclopedia.get_page(key, reader)
			if(!islist(page))
				TEST_FAIL("[where] built no page.")
				continue
			if(page["name"] != entry["name"])
				TEST_FAIL("[where] has the page title \"[page["name"]]\" but the sidebar name \"[entry["name"]]\".")
			if(!page["kind"])
				TEST_FAIL("[where] has no kind label.")
			var/datum/encyclopedia_kind/kind = encyclopedia.kind_of_key(key)
			if(kind.structured)
				check_structured_page(encyclopedia, key, where, page)
			else if(!length(page["body_html"]))
				TEST_FAIL("[where] is a guide with no text.")

/// Checks a structured page against the shape EncyclopediaEntry.tsx draws.
/datum/unit_test/encyclopedia_pages/proc/check_structured_page(datum/encyclopedia/encyclopedia, key, where, list/page)
	if(!length(page["sections"]))
		TEST_FAIL("[where] lists nothing it needs.")
	var/datum/encyclopedia_io/io = encyclopedia.entry_io(key)
	if(length(io.outputs) && !length(page["results"]))
		TEST_FAIL("[where] makes [length(io.outputs)] things but its page lists no result.")
	check_plain_text(where, "name", page["name"])
	check_plain_text(where, "description", page["description"])
	for(var/list/section as anything in page["sections"])
		check_plain_text(where, "section title", section["title"])
		if(!length(section["rows"]))
			TEST_FAIL("[where] has an empty section \"[section["title"]]\".")
		for(var/list/row as anything in section["rows"])
			check_plain_text(where, "row label", row["label"])
			check_plain_text(where, "row note", row["note"])
			if(!length(row["items"]))
				TEST_FAIL("[where] has a row with no items in \"[section["title"]]\".")
			for(var/list/item as anything in row["items"])
				check_item(where, item)
	for(var/list/item as anything in page["results"])
		check_item(where, item)
	for(var/note in page["notes"])
		check_plain_text(where, "note", note)
		if(!is_sentence(note))
			TEST_FAIL("[where] has a note that is not a sentence: \"[note]\".")
	for(var/line in page["food_info"])
		check_plain_text(where, "food info", line)

/datum/unit_test/encyclopedia_pages/proc/check_item(where, list/item)
	if(!length(item["name"]))
		TEST_FAIL("[where] has an item with no name.")
	check_plain_text(where, "item name", item["name"])
	check_plain_text(where, "item amount", item["amount"])
	if(("icon" in item) && !length(item["icon"]))
		TEST_FAIL("[where] has an object with no icon: [item["name"]].")

/// Structured text is drawn as text, so markup in it would show as tags.
/datum/unit_test/encyclopedia_pages/proc/check_plain_text(where, field, text)
	if(istext(text) && findtext(text, "<"))
		TEST_FAIL("[where] has HTML in its [field]: \"[text]\".")

/datum/unit_test/encyclopedia_pages/proc/is_sentence(text)
	if(!istext(text) || !length(text))
		return FALSE
	var/first = copytext(text, 1, 2)
	return first == uppertext(first) && (copytext(text, -1) in list(".", "!", "?"))

/// The Culinary Codex lists every kind of food recipe, and its pages link ingredients to what makes them
/datum/unit_test/culinary_codex_contents

/datum/unit_test/culinary_codex_contents/Run()
	var/datum/encyclopedia/encyclopedia = new /datum/encyclopedia()
	var/datum/encyclopedia_chapter/codex = encyclopedia.chapters_by_key["[/obj/item/recipe_book/cooking]"]
	TEST_ASSERT_NOTNULL(codex, "The Culinary Codex must be a Chapter.")
	TEST_ASSERT(length(codex.entries), "The Culinary Codex must list recipes.")

	var/list/kinds_found = list()
	for(var/list/entry as anything in codex.entries)
		var/datum/encyclopedia_kind/kind = encyclopedia.kind_of_key(entry["key"])
		if(kind)
			kinds_found[kind.type] = TRUE
	for(var/kind_type in list(
		/datum/encyclopedia_kind/step_recipe,
		/datum/encyclopedia_kind/stew,
		/datum/encyclopedia_kind/brewing,
		/datum/encyclopedia_kind/crafting/cooking,
		/datum/encyclopedia_kind/preparation,
		/datum/encyclopedia_kind/hand_made,
	))
		if(!kinds_found[kind_type])
			TEST_FAIL("The Culinary Codex lists no [kind_type] entries. It lists [length(codex.entries)] entries.")

	TEST_ASSERT(length(encyclopedia.linked_producers), "Codex ingredients must link to the recipes that make them.")
	TEST_ASSERT(length(encyclopedia.linked_users), "Codex results must list what they are used in.")

	// A Step Recipe only starts from exactly its base item, so the base item must not count its subtypes.
	for(var/list/entry as anything in codex.entries)
		var/path = text2path(entry["key"])
		if(!ispath(path, /datum/food_recipe))
			continue
		var/datum/food_recipe/recipe = new path()
		var/base = islist(recipe.base_item) ? recipe.base_item[1] : recipe.base_item
		qdel(recipe)
		if(!base)
			continue
		var/datum/encyclopedia_io/io = encyclopedia.entry_io(entry["key"])
		TEST_ASSERT(base in io.exact_inputs, "[path] must need exactly its base item [base].")
		break

	// A fried egg is made by frying an egg, so the Pan category has it and a page linking to it can find it.
	var/datum/cooking_preparation/fried_egg
	for(var/key in GLOB.cooking_preparations)
		var/datum/cooking_preparation/preparation = GLOB.cooking_preparations[key]
		if(preparation.result == /obj/item/reagent_containers/food/snacks/rogue/friedegg/fried)
			fried_egg = preparation
			break
	TEST_ASSERT_NOTNULL(fried_egg, "Frying an egg must be a Preparation.")
	TEST_ASSERT(FOOD_CAT_PAN in fried_egg.method.categories, "Frying an egg must be listed under Pan.")

	// A cake base is made by hand, so the cake that bakes from it links back to that step.
	TEST_ASSERT(encyclopedia.producer_of(/obj/item/reagent_containers/food/snacks/rogue/cake_base), "A cake base must link to the hand-made step that makes it.")

	check_every_food_is_made(encyclopedia, codex)

/// Foods no Codex entry needs to make: gathered, caught, butchered or bought, plus a few that are never made at all.
/datum/unit_test/culinary_codex_contents/var/list/raw_food_types = list(
	// Gathered or grown.
	/obj/item/reagent_containers/food/snacks/grown,
	/obj/item/reagent_containers/food/snacks/egg,
	/obj/item/reagent_containers/food/snacks/rogue/honey, // From apiaries and honey spiders.
	/obj/item/reagent_containers/food/snacks/rogue/truffles, // Rooted out by truffle pigs.
	/obj/item/reagent_containers/food/snacks/rogue/toxicshrooms,
	/obj/item/reagent_containers/food/snacks/zizo_bane,
	// Caught or butchered whole.
	/obj/item/reagent_containers/food/snacks/fish,
	/obj/item/reagent_containers/food/snacks/rogue/ribs_raw,
	/obj/item/reagent_containers/food/snacks/smallrat,
	/obj/item/reagent_containers/food/snacks/crow,
	// Bought from merchants.
	/obj/item/reagent_containers/food/snacks/chocolate,
	// What failed cooking leaves behind.
	/obj/item/reagent_containers/food/snacks/badrecipe,
)

/// Raw cuts as butchering gives them. Only these exact types: their cooked subtypes are made by Codex entries.
/datum/unit_test/culinary_codex_contents/var/list/raw_cut_types = list(
	/obj/item/reagent_containers/food/snacks/rogue/meat,
	/obj/item/reagent_containers/food/snacks/rogue/meat/steak,
	/obj/item/reagent_containers/food/snacks/rogue/meat/steak/bear,
	/obj/item/reagent_containers/food/snacks/rogue/meat/steak/beetle,
	/obj/item/reagent_containers/food/snacks/rogue/meat/steak/gnoll,
	/obj/item/reagent_containers/food/snacks/rogue/meat/steak/rat,
	/obj/item/reagent_containers/food/snacks/rogue/meat/steak/troll,
	/obj/item/reagent_containers/food/snacks/rogue/meat/steak/wolf,
	/obj/item/reagent_containers/food/snacks/rogue/meat/steak/vilespawn,
	/obj/item/reagent_containers/food/snacks/rogue/meat/bacon,
	/obj/item/reagent_containers/food/snacks/rogue/meat/crab,
	/obj/item/reagent_containers/food/snacks/rogue/meat/fatty,
	/obj/item/reagent_containers/food/snacks/rogue/meat/ham,
	/obj/item/reagent_containers/food/snacks/rogue/meat/ham/boar,
	/obj/item/reagent_containers/food/snacks/rogue/meat/pork_belly,
	/obj/item/reagent_containers/food/snacks/rogue/meat/poultry,
	/obj/item/reagent_containers/food/snacks/rogue/meat/rabbit,
	/obj/item/reagent_containers/food/snacks/rogue/meat/shellfish,
	/obj/item/reagent_containers/food/snacks/rogue/meat/spider,
	/obj/item/reagent_containers/food/snacks/rogue/meat/saiga,
	/obj/item/reagent_containers/food/snacks/rogue/meat/saiga_w,
	/obj/item/reagent_containers/food/snacks/rogue/meat/saiga_z,
	/obj/item/reagent_containers/food/snacks/rogue/meat/saiga_loins,
	/obj/item/reagent_containers/food/snacks/rogue/meat/saiga_loins_w,
	/obj/item/reagent_containers/food/snacks/rogue/meat/saiga_loins_z,
	/obj/item/reagent_containers/food/snacks/rogue/meat/saiga_prime,
	/obj/item/reagent_containers/food/snacks/rogue/meat/saiga_prime_w,
	/obj/item/reagent_containers/food/snacks/rogue/meat/saiga_prime_z,
	/obj/item/reagent_containers/food/snacks/rogue/meat/saiga_ribs,
	/obj/item/reagent_containers/food/snacks/rogue/meat/saiga_ribs_w,
	/obj/item/reagent_containers/food/snacks/rogue/meat/saiga_ribs_z,
)

/// Base types that are never made themselves, only their subtypes, though Preparations list them.
/datum/unit_test/culinary_codex_contents/var/list/never_made_types = list(
	/obj/item/reagent_containers/food/snacks/rogue/foodbase/handpieraw,
	/obj/item/reagent_containers/food/snacks/rogue/pie/cooked,
)

/// Every food a Codex entry needs is made by some Codex entry, unless it is raw. A food made only by a hand-coded
/// interaction, with no step in encyclopedia_hand_made.dm, fails here.
/datum/unit_test/culinary_codex_contents/proc/check_every_food_is_made(datum/encyclopedia/encyclopedia, datum/encyclopedia_chapter/codex)
	var/list/unmade = list()
	for(var/list/entry as anything in codex.entries)
		var/datum/encyclopedia_io/io = encyclopedia.entry_io(entry["key"])
		if(!io)
			continue
		for(var/input in io.inputs())
			if(!ispath(input, /obj/item/reagent_containers/food/snacks) || unmade[input] || is_raw_food(input) || (input in never_made_types))
				continue
			if(!encyclopedia.producer_of(input, input in io.subtype_inputs))
				unmade[input] = entry["key"]
	for(var/input in unmade)
		TEST_FAIL("[input], needed by [unmade[input]], is made by nothing in the Culinary Codex. If a hand-coded interaction makes it, declare the step in encyclopedia_hand_made.dm.")

/datum/unit_test/culinary_codex_contents/proc/is_raw_food(path)
	if(path in raw_cut_types)
		return TRUE
	for(var/raw_type in raw_food_types)
		if(ispath(path, raw_type))
			return TRUE
	return FALSE
