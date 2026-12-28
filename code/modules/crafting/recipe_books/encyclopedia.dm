GLOBAL_DATUM(encyclopedia, /datum/encyclopedia)

/// Returns the Encyclopedia, building it on first use.
/proc/get_encyclopedia()
	if(!GLOB.encyclopedia)
		GLOB.encyclopedia = new /datum/encyclopedia()
	return GLOB.encyclopedia

/// One Recipe Book's part of the Encyclopedia.
/datum/encyclopedia_chapter
	var/name
	/// The Recipe Book type this Chapter comes from. Its text is the Chapter's key.
	var/book_type
	/// One of the LIBRARY_SECTION_* defines.
	var/library_section
	/// If TRUE, this Chapter's pages link each ingredient to what makes it, and list what each result is used in.
	var/cross_links = FALSE
	/// Sidebar entries, sorted by name: list("name", "key", "category", "terms").
	var/list/entries = list()
	/// Sidebar categories in display order.
	var/list/categories = list()

/datum/encyclopedia_chapter/proc/chapter_key()
	return "[book_type]"

/// What one player is looking at in the Encyclopedia.
/datum/encyclopedia_view
	/// The open Chapter, or null for the contents page.
	var/datum/encyclopedia_chapter/chapter
	/// The sidebar category shown, or null for every category.
	var/category
	/// Key of the open entry, or null.
	var/entry_key

/// Opens a Chapter, or the contents page when chapter is null.
/datum/encyclopedia_view/proc/open(datum/encyclopedia_chapter/chapter, category, entry_key)
	src.chapter = chapter
	src.category = (chapter && (category in chapter.categories)) ? category : null
	src.entry_key = chapter ? entry_key : null

/// The Encyclopedia Grimoria: one out-of-character library holding every Recipe Book's Chapter, open to any player.
/// Ported from Azure Peak's recipe Encyclopedia. How each kind of entry is listed and drawn is in encyclopedia_kinds.dm.
/datum/encyclopedia
	/// Every Chapter, in contents-page order.
	var/list/chapters = list()
	/// Chapters keyed by their key.
	var/list/chapters_by_key = list()
	/// Every kind with a root type, most specific first.
	var/list/kinds = list()
	/// Every kind of generated entry.
	var/list/generated_kinds = list()
	/// Display name of every listed entry, keyed by entry key. Also the set of keys a client may ask for.
	var/list/entry_names = list()
	/// Structured pages, keyed by entry key. Prose pages are never cached: some guides describe live game state.
	var/list/cached_pages = list()
	/// What each structured entry uses and makes, keyed by entry key.
	var/list/cached_io = list()
	// Cross-links cover only the entries of Chapters with cross_links: today, the Culinary Codex.
	/// Keys of the entries in Chapters with cross_links. Only their pages carry cross-links.
	var/list/linked_keys = list()
	/// Item or reagent path text -> key of the linked entry that makes exactly it.
	var/list/linked_producers = list()
	/// Item or reagent path text -> key of the linked entry making its closest subtype, for ingredients where any subtype will do.
	var/list/linked_subtype_producers = list()
	/// Item or reagent path text -> keys of the linked entries that need exactly it.
	var/list/linked_users = list()
	/// Item or reagent path text -> keys of the linked entries that take it or any subtype of it.
	var/list/linked_subtype_users = list()
	/// What each player is looking at, keyed by ckey.
	var/list/views = list()

/datum/encyclopedia/New()
	. = ..()
	for(var/kind_type in subtypesof(/datum/encyclopedia_kind))
		var/datum/encyclopedia_kind/kind = new kind_type()
		if(kind.generated)
			generated_kinds += kind
		else
			kinds += kind
	// A subtype's path text always extends its parent's, so longer paths are more specific.
	kinds = sortTim(kinds, GLOBAL_PROC_REF(cmp_encyclopedia_kinds))

	var/static/list/section_order = list(LIBRARY_SECTION_GUIDES, LIBRARY_SECTION_CRAFTING)
	for(var/obj/item/recipe_book/book_type as anything in subtypesof(/obj/item/recipe_book))
		var/obj/item/recipe_book/book = new book_type()
		if(length(book.types) && (book.can_spawn || book.encyclopedia_only))
			var/datum/encyclopedia_chapter/chapter = build_chapter(book)
			chapters += chapter
			chapters_by_key[chapter.chapter_key()] = chapter
			if(chapter.cross_links)
				for(var/list/entry as anything in chapter.entries)
					linked_keys[entry["key"]] = TRUE
		qdel(book)
	chapters = sortTim(chapters, GLOBAL_PROC_REF(cmp_encyclopedia_chapters))
	var/list/ordered_chapters = list()
	for(var/section in section_order)
		for(var/datum/encyclopedia_chapter/chapter as anything in chapters)
			if(chapter.library_section == section)
				ordered_chapters += chapter
	chapters = ordered_chapters
	build_link_index()

/proc/cmp_encyclopedia_kinds(datum/encyclopedia_kind/a, datum/encyclopedia_kind/b)
	return length("[b.root_type]") - length("[a.root_type]")

/proc/cmp_encyclopedia_chapters(datum/encyclopedia_chapter/a, datum/encyclopedia_chapter/b)
	return sorttext(b.name, a.name)

/proc/cmp_encyclopedia_entries(list/a, list/b)
	return sorttext(b["name"], a["name"])

/// Returns the kind of an entry type, or null if no kind covers it.
/datum/encyclopedia/proc/kind_of_path(path)
	for(var/datum/encyclopedia_kind/kind as anything in kinds)
		if(ispath(path, kind.root_type))
			return kind
	return null

/// Returns the kind of a listed entry.
/datum/encyclopedia/proc/kind_of_key(key)
	for(var/datum/encyclopedia_kind/kind as anything in generated_kinds)
		if(kind.generated_entries()[key])
			return kind
	return kind_of_path(text2path(key))

/// Returns the concrete types a book's type list stands for: abstract types become their concrete subtypes.
/proc/expand_book_types(list/types)
	var/list/expanded = list()
	for(var/path in types)
		if(!is_abstract(path))
			expanded |= path
			continue
		for(var/sub_path in subtypesof(path))
			if(!is_abstract(sub_path))
				expanded |= sub_path
	return expanded

/// Builds a Recipe Book's Chapter: its sorted sidebar entries and categories.
/datum/encyclopedia/proc/build_chapter(obj/item/recipe_book/book)
	var/datum/encyclopedia_chapter/chapter = new
	chapter.name = book.chapter_name || book.name
	chapter.book_type = book.type
	chapter.library_section = book.library_section
	chapter.cross_links = book.cross_links
	var/list/entries = list()
	for(var/path in expand_book_types(book.types))
		var/datum/encyclopedia_kind/kind = kind_of_path(path)
		if(!kind || kind.hidden(path))
			continue
		var/name = recipe_path_name(path)
		if(!name)
			continue
		name = capitalize(name)
		var/key = "[path]"
		entry_names[key] = name
		entries += list(list(
			"name" = name,
			"key" = key,
			"category" = kind.category(path) || ENCYCLOPEDIA_CAT_OTHER,
			"terms" = entry_search_terms(key),
		))
	// Generated entries come with Step Recipes.
	if(/datum/food_recipe in book.types)
		for(var/datum/encyclopedia_kind/kind as anything in generated_kinds)
			var/list/generated = kind.generated_entries()
			for(var/key in generated)
				var/datum/entry = generated[key]
				var/name = kind.generated_name(entry)
				entry_names[key] = name
				for(var/category in kind.generated_categories(entry))
					entries += list(list(
						"name" = name,
						"key" = key,
						"category" = category,
						"terms" = entry_search_terms(key),
					))
	chapter.entries = sortTim(entries, GLOBAL_PROC_REF(cmp_encyclopedia_entries))
	var/list/categories = list()
	for(var/list/entry as anything in chapter.entries)
		categories |= entry["category"]
	categories = sort_list(categories)
	if(ENCYCLOPEDIA_CAT_INSTRUCTIONS in categories)
		categories -= ENCYCLOPEDIA_CAT_INSTRUCTIONS
		categories.Insert(1, ENCYCLOPEDIA_CAT_INSTRUCTIONS)
	chapter.categories = categories
	return chapter

/// Returns what a structured entry uses and makes, as an /datum/encyclopedia_io, or null for a prose page.
/datum/encyclopedia/proc/entry_io(key)
	if(cached_io[key])
		return cached_io[key]
	var/datum/encyclopedia_kind/kind = kind_of_key(key)
	if(!kind?.structured)
		return null
	cached_io[key] = kind.io(key)
	return cached_io[key]

/// Returns the lowercase names of everything an entry uses, so a search for an ingredient finds it. Null for prose pages.
/datum/encyclopedia/proc/entry_search_terms(key)
	var/datum/encyclopedia_io/io = entry_io(key)
	if(!io)
		return null
	var/list/names = list()
	for(var/path in io.inputs())
		names |= LOWER_TEXT(path_display_name(path))
	return names.Join("|")

/// Indexes which linked entries make and use each item and reagent, for cross-links and "Used in".
/// Kinds with links_last are indexed last, so an item made by a recipe links to the recipe rather than to a Preparation.
/datum/encyclopedia/proc/build_link_index()
	var/list/ordered_keys = list()
	var/list/last_keys = list()
	for(var/key in linked_keys)
		var/datum/encyclopedia_kind/kind = kind_of_key(key)
		if(kind?.links_last)
			last_keys += key
		else
			ordered_keys += key
	ordered_keys += last_keys
	var/list/subtype_distances = list()
	for(var/key in ordered_keys)
		var/datum/encyclopedia_io/io = entry_io(key)
		if(!io)
			continue
		for(var/output in io.outputs)
			if(!linked_producers["[output]"])
				linked_producers["[output]"] = key
			var/distance = 1
			for(var/ancestor = type2parent(output); ancestor; ancestor = type2parent(ancestor))
				var/ancestor_text = "[ancestor]"
				if(!subtype_distances[ancestor_text] || distance < subtype_distances[ancestor_text])
					subtype_distances[ancestor_text] = distance
					linked_subtype_producers[ancestor_text] = key
				distance++
		index_users(linked_users, io.exact_inputs, key)
		index_users(linked_subtype_users, io.subtype_inputs, key)

/proc/index_users(list/index, list/inputs, key)
	for(var/input in inputs)
		var/list/users = index["[input]"]
		if(!users)
			users = list()
			index["[input]"] = users
		users |= key

/// Returns the key of the linked entry an ingredient links to: the one that makes it, or, where any subtype will do, the one making its closest subtype.
/datum/encyclopedia/proc/producer_of(path, any_subtype)
	var/producer = linked_producers["[path]"]
	if(!producer && any_subtype)
		producer = linked_subtype_producers["[path]"]
	return producer

/// Returns a linked page's "Used in" list: every linked entry that takes one of the given results,
/// counting entries that take a parent type of a result where any subtype will do.
/datum/encyclopedia/proc/used_in(list/outputs, current_key)
	var/list/used_in = list()
	if(!linked_keys[current_key])
		return used_in
	var/list/seen = list()
	seen[current_key] = TRUE
	for(var/output in outputs)
		if(!output)
			continue
		var/list/users = (linked_users["[output]"] || list()) | (linked_subtype_users["[output]"] || list())
		for(var/ancestor = type2parent(output); ancestor; ancestor = type2parent(ancestor))
			var/list/ancestor_users = linked_subtype_users["[ancestor]"]
			if(ancestor_users)
				users |= ancestor_users
		for(var/key in users)
			if(seen[key])
				continue
			seen[key] = TRUE
			used_in += list(list("name" = entry_names[key] || key, "key" = key))
	return sortTim(used_in, GLOBAL_PROC_REF(cmp_encyclopedia_entries))

/// Returns a listed entry's page, or null if no kind covers it.
/datum/encyclopedia/proc/get_page(key, mob/user)
	var/datum/encyclopedia_kind/kind = kind_of_key(key)
	if(!kind)
		return null
	if(!kind.structured)
		return kind.page(key, src, user)
	if(!cached_pages[key])
		cached_pages[key] = kind.page(key, src)
	return cached_pages[key]

/// Returns what a user is looking at, creating it if needed.
/datum/encyclopedia/proc/view_of(mob/user)
	var/ckey = user.client.ckey
	if(!views[ckey])
		views[ckey] = new /datum/encyclopedia_view()
	return views[ckey]

/// Opens a Recipe Book's Chapter, optionally at a category and an entry type.
/datum/encyclopedia/proc/open_chapter(mob/user, book_type, category, entry_type)
	if(!user?.client)
		return
	var/datum/encyclopedia_chapter/chapter = chapters_by_key["[book_type]"]
	if(!chapter)
		return
	var/entry_key = entry_type ? "[entry_type]" : null
	var/datum/encyclopedia_view/view = view_of(user)
	view.open(chapter, category, entry_names[entry_key] ? entry_key : null)
	ui_interact(user)

/// Opens the contents page.
/datum/encyclopedia/proc/open_library(mob/user)
	if(!user?.client)
		return
	var/datum/encyclopedia_view/view = view_of(user)
	view.open(null)
	ui_interact(user)

/datum/encyclopedia/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Encyclopedia", "Encyclopedia Grimoria")
		ui.open()
		ui.set_autoupdate(FALSE)

/datum/encyclopedia/ui_state(mob/user)
	return GLOB.always_state

/datum/encyclopedia/ui_static_data(mob/user)
	var/list/sections = list()
	var/list/section_indexes = list()
	var/list/chapter_data = list()
	for(var/datum/encyclopedia_chapter/chapter as anything in chapters)
		if(!section_indexes[chapter.library_section])
			sections += list(list("name" = chapter.library_section, "chapters" = list()))
			section_indexes[chapter.library_section] = length(sections)
		var/list/section = sections[section_indexes[chapter.library_section]]
		section["chapters"] += list(list("name" = chapter.name, "key" = chapter.chapter_key()))
		chapter_data[chapter.chapter_key()] = list(
			"entries" = chapter.entries,
			"categories" = chapter.categories,
		)
	return list(
		"library_sections" = sections,
		"chapters" = chapter_data,
	)

/datum/encyclopedia/ui_data(mob/user)
	var/datum/encyclopedia_view/view = user.client ? view_of(user) : null
	var/datum/encyclopedia_chapter/chapter = view?.chapter
	var/list/data = list(
		"chapter" = chapter?.chapter_key(),
		"chapter_name" = chapter?.name,
		"category" = view?.category,
		"entry" = view?.entry_key,
		"page" = view?.entry_key ? get_page(view.entry_key, user) : null,
	)
	return data

/datum/encyclopedia/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/user = usr
	if(!user?.client)
		return
	// Each player has their own view of one shared datum, so update only the acting player's window.
	// Returning TRUE would make tgui rebuild and resend the page for everyone who has it open.
	if(apply_view_action(view_of(user), action, params))
		ui.send_update()

/// Applies a UI action to one player's view. Returns TRUE if the view changed.
/datum/encyclopedia/proc/apply_view_action(datum/encyclopedia_view/view, action, list/params)
	switch(action)
		if("open_chapter")
			var/datum/encyclopedia_chapter/chapter = chapters_by_key[params["chapter"]]
			if(!chapter)
				return
			view.open(chapter)
			return TRUE
		if("open_library")
			view.open(null)
			return TRUE
		if("set_category")
			if(!view.chapter)
				return
			view.category = (params["category"] in view.chapter.categories) ? params["category"] : null
			return TRUE
		if("view_entry")
			var/key = params["key"]
			if(!istext(key) || !entry_names[key])
				return
			view.entry_key = key
			return TRUE
		if("clear_entry")
			view.entry_key = null
			return TRUE

/client/verb/open_encyclopedia()
	set name = "Encyclopedia"
	set category = "OOC"
	set desc = "Browse the Encyclopedia Grimoria: every Recipe Book and guide."

	var/datum/encyclopedia/encyclopedia = get_encyclopedia()
	encyclopedia.open_library(mob)
