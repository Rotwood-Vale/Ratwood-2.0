// Deleted the flavorful desc from Vanderlin until I can think of a better desc.
/obj/item/recipe_book/leatherworking
	chapter_name = "Leatherworking"
	name = "The Tanned Hide Tome: Mastery of Leather and Craft"
	icon_state = "book8_0"
	base_icon_state = "book8"

	types = list(
	/datum/crafting_recipe/roguetown/tallow,
	/datum/crafting_recipe/roguetown/leather,
	/datum/crafting_recipe/roguetown/leatherunique,
	)

/obj/item/recipe_book/sewing
	chapter_name = "Sewing"
	name = "Threads of Destiny: A Tailor's Codex"
	icon_state = "book7_0"
	base_icon_state = "book7"

	types = list(
		/datum/crafting_recipe/roguetown/survival/cloth, // Screw it just in case
		/datum/crafting_recipe/roguetown/sewing,
		/datum/crafting_recipe/roguetown/weaving,
		)

/obj/item/recipe_book/blacksmithing
	chapter_name = "Blacksmithing"
	name = "The Smith's Legacy"
	icon_state = "book3_0"
	base_icon_state = "book3"

	types = list(
		/datum/anvil_recipe,
		/datum/crafting_recipe/roguetown/ironore,
		)

/obj/item/recipe_book/engineering
	chapter_name = "Engineering"
	name = "The Artificer's Handbook"
	icon_state = "book4_0"
	base_icon_state = "book4"

	types = list(/datum/crafting_recipe/roguetown/engineering)

// I gave up I will make better names later lol
// Was gonna do a carpenter + masonry handbook but
// Both are under structures so I will just make them one and add categories
// Later
/obj/item/recipe_book/builder
	chapter_name = "Building"
	name = "The Builder's Handbook - For Carpenters and Masons"
	icon_state = "book5_0"
	base_icon_state = "book5"

	types = list(
		/datum/crafting_recipe/roguetown/structure,
		/datum/crafting_recipe/roguetown/structures,
		/datum/crafting_recipe/roguetown/turfs,
		/datum/crafting_recipe/roguetown/gravemarker,
		/datum/crafting_recipe/roguetown/roguebin,
		)

/obj/item/recipe_book/ceramics
	chapter_name = "Ceramics"
	name = "The Potter's Handbook"
	icon_state = "book5_0"
	base_icon_state = "book5"

	types = list(
		/datum/crafting_recipe/roguetown/structure/ceramicswheel,
		/datum/crafting_recipe/roguetown/ceramics
		)

// This book should be widely given to everyone
/obj/item/recipe_book/survival
	chapter_name = "Survival"
	name = "The Survival Handbook"
	desc = "A book full of recipes and tips for surviving in the wild. Can be used as fuel in a pinch."
	icon_state = "book6_0"
	base_icon_state = "book6"

	types = list(
		/datum/crafting_recipe/roguetown/survival,
		/datum/crafting_recipe/roguetown/tallow,
		/datum/crafting_recipe/roguetown/hunting,
		/datum/crafting_recipe/roguetown/farming,
		/datum/crafting_recipe/roguetown/smithing,
		/datum/crafting_recipe/roguetown/blacksmith,
		/datum/crafting_recipe/roguetown/breakdowntorch,
		/datum/crafting_recipe/roguetown/quicksand,
		/datum/crafting_recipe/roguetown/wood_dildo,
		/datum/crafting_recipe/hair_dye,
		)

// TBD - Cauldron Recipes
/obj/item/recipe_book/alchemy
	chapter_name = "Alchemy"
	name = "Secrets of Alchemy"
	icon_state = "book3_0"
	base_icon_state = "book3"

	types = list(
		/datum/crafting_recipe/roguetown/structure/alch,
		/datum/crafting_recipe/roguetown/structure/cauldronalchemy,
		/datum/crafting_recipe/roguetown/survival/mortar,
		/datum/crafting_recipe/roguetown/survival/pestle,
		/datum/crafting_recipe/roguetown/alchemy,
		/datum/crafting_recipe/roguetown/alch,
		/datum/crafting_recipe/roguetown/druidic,
		/datum/alch_grind_recipe,
		/datum/alch_cauldron_recipe
		)

/obj/item/recipe_book/cooking
	chapter_name = "Cooking"
	name = "The Culinary Codex"
	desc = "A book full of recipes and tips for cooking and brewing: every dish, stew, brew and preparation known to the realm's kitchens."
	icon_state = "book2_0"
	base_icon_state = "book2"
	cross_links = TRUE

	types = list(
		/datum/food_recipe,
		/datum/stew_recipe,
		/datum/brewing_recipe,
		/datum/book_entry/brewing,
		/datum/crafting_recipe/roguetown/cooking,
	)

/obj/item/recipe_book/magic
	chapter_name = "Magic"
	name = "The Magister's Grimoire"
	icon_state = "book4_0"
	base_icon_state = "book4"

	types = list(
		/datum/book_entry/magic1,
		/datum/book_entry/magic2,
		/datum/crafting_recipe/roguetown/arcana,
		/datum/runeritual,
	)

/// Gem carving, which has no book of its own in the world.
/obj/item/recipe_book/gem_carving
	chapter_name = "Gem Carving"
	name = "The Lapidary's Notes"
	icon_state = "book6_0"
	base_icon_state = "book6"
	can_spawn = FALSE
	encyclopedia_only = TRUE

	types = list(/datum/crafting_recipe/roguetown/gemcarving)

/// The Treasury chapters, which the merchant machines' help buttons open. Never spawns as an item.
/obj/item/recipe_book/economy
	chapter_name = "Economy"
	library_section = LIBRARY_SECTION_GUIDES
	name = "The Comprehensive Guide to the Economy"
	icon_state = "book6_0"
	base_icon_state = "book6"
	can_spawn = FALSE
	encyclopedia_only = TRUE

	types = list(
		/datum/book_entry/treasury_general,
		/datum/book_entry/treasury_realm,
		/datum/book_entry/treasury_merchant,
		/datum/book_entry/treasury_underground,
		)
