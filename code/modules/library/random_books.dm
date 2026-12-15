/obj/item/book/manual/random
	icon_state = "random_book"

/obj/item/book/manual/random/Initialize(mapload)
	..()
	return INITIALIZE_HINT_QDEL

/obj/item/book/random
	icon_state = "random_book"
	var/amount = 1
	var/category = null

/obj/item/book/random/Initialize(mapload)
	..()
	SSlibrarian.pending_random_books += CALLBACK(src, PROC_REF(stock_books))
	return INITIALIZE_HINT_LATELOAD

/obj/item/book/random/LateInitialize()
	SSlibrarian.stock_random_books()

/obj/item/book/random/proc/stock_books()
	if(!QDELETED(src))
		create_random_books_rogue(amount, loc, category)
	qdel(src)

/obj/item/book/random/triple
	amount = 3

/obj/structure/bookcase/random
	var/category = null
	var/book_count = 10
	icon_state = "bookcase"
	anchored = TRUE
	state = 2

/obj/structure/bookcase/random/Initialize(mapload)
	. = ..()
	if(category)
		name = "[name] ([category])"
	if(book_count && isnum(book_count))
		book_count += pick(-5,-5,-5,-5,-5,-4,-4,-4,-4,-3,-3,-3,-2,-2,-1,-1,0,)
		SSlibrarian.pending_random_books += CALLBACK(src, PROC_REF(stock_books))
		. = INITIALIZE_HINT_LATELOAD

/obj/structure/bookcase/random/LateInitialize()
	SSlibrarian.stock_random_books()

/obj/structure/bookcase/random/proc/stock_books()
	if(QDELETED(src))
		return
	create_random_books_rogue(min(book_count, max_books - length(contents)), src, category)
	update_icon()

/obj/structure/bookcase/random/archive
	book_count = 10

/obj/structure/bookcase/random/archive/Initialize(mapload)
	. = ..()
	if(book_count && isnum(book_count))
		book_count += pick(0,1,2,3,4,5,6,7,8,9,10)

/// Spawns random books, limited to the given category if one is set — premade books by their category var, archived player books by their archived category. Archived player books are only placed in a category, each at most once per round.
/proc/create_random_books_rogue(amount = 2, location, category)
	// Player books come from the archive, and secret books and the Verses and Acts of the Ten are never shelved at random.
	var/static/list/possible_books = subtypesof(/obj/item/book/rogue) - typesof(/obj/item/book/rogue/playerbook, /obj/item/book/rogue/secret, /obj/item/book/rogue/bibble)
	var/list/eligible_books = possible_books
	if(category)
		eligible_books = list()
		for(var/obj/item/book/rogue/book_type as anything in possible_books)
			if(initial(book_type.category) == category)
				eligible_books += book_type
	// Uncategorised shelves hold premade books only, so no player book, Adult ones included, turns up unsorted.
	var/list/unused_player_titles = category ? SSlibrarian.pull_player_book_titles(category) : list()
	var/player_book_chance = clamp(length(unused_player_titles), 10, 90)
	for(var/b in 1 to amount)
		if(prob(0.1))
			new /obj/item/book_crafting_kit(location)
			continue
		// Categories with no premade books (like Adult) are stocked from the archive alone.
		if(length(unused_player_titles) && (!length(eligible_books) || prob(player_book_chance)))
			var/file_name = pick_n_take(unused_player_titles)
			new /obj/item/book/rogue/playerbook(location, FALSE, null, null, file_name)
			SSlibrarian.archive.placed[file_name] = TRUE
			continue
		if(!length(eligible_books))
			continue
		var/book_type = pick(eligible_books)
		new book_type(location)


/obj/structure/bookcase/random/fiction
	category = "Fiction"
/obj/structure/bookcase/random/nonfiction
	category = "Non-fiction"
/obj/structure/bookcase/random/religion
	category = "Religion"
/obj/structure/bookcase/random/adult
	category = "Adult"

/// No premade books are filed under Misc, so this is stocked from the archive alone.
/obj/structure/bookcase/random/misc
	category = PLAYER_BOOK_DEFAULT_CATEGORY

/obj/structure/bookcase/random/reference
	category = "Reference"
	var/ref_book_prob = 20

/obj/structure/bookcase/random/fancy
	name = "fancy bookcase"
	icon = 'icons/roguetown/misc/fancybookshelf.dmi'
	icon_state = "fancybookcase"
	empty_icon_state = "fancybookcase"

/obj/structure/bookcase/random/fancy/fiction
	category = "Fiction"
/obj/structure/bookcase/random/fancy/nonfiction
	category = "Non-fiction"
/obj/structure/bookcase/random/fancy/religion
	category = "Religion"
/obj/structure/bookcase/random/fancy/adult
	category = "Adult"

/obj/structure/bookcase/random/fancy/misc
	category = PLAYER_BOOK_DEFAULT_CATEGORY

/obj/structure/bookcase/random/fancy/reference
	category = "Reference"

/// Bookcase filled only with a random selection of archived player books. These do not count as placed, so the same books can still turn up in other bookcases.
/obj/structure/bookcase/player_archive
	name = "bookcase (Archive)"
	icon_state = "bookcase"
	anchored = TRUE
	state = 2
	var/book_count = 15

/obj/structure/bookcase/player_archive/Initialize(mapload)
	. = ..()
	var/list/player_titles = SSlibrarian.pull_player_book_titles(include_placed = TRUE)
	for(var/i in 1 to min(book_count, max_books - length(contents), length(player_titles)))
		new /obj/item/book/rogue/playerbook(src, FALSE, null, null, pick_n_take(player_titles))
	update_icon()

/obj/structure/bookcase/player_archive/fancy
	name = "fancy bookcase (Archive)"
	icon = 'icons/roguetown/misc/fancybookshelf.dmi'
	icon_state = "fancybookcase"
	empty_icon_state = "fancybookcase"

/obj/structure/bookcase/random_recipes
	name = "bookcase (Recipes)"

/obj/structure/bookcase/random_recipes/Initialize(mapload)
	. = ..()
	var/list/books = subtypesof(/obj/item/recipe_book)
	for(var/obj/item/recipe_book/listed_book as anything in books)
		if(initial(listed_book.can_spawn))
			continue
		books -= listed_book

	for(var/i = 1 to min(books.len, max_books - length(contents))) // Spawn one copy of every book
		var/obj/item/recipe_book/book = pick_n_take(books)
		new book(src)
	update_icon()

/obj/structure/bookcase/random_recipes/fancy
	name = "fancy bookcase (Recipes)"
	icon = 'icons/roguetown/misc/fancybookshelf.dmi'
	icon_state = "fancybookcase"
	empty_icon_state = "fancybookcase"
