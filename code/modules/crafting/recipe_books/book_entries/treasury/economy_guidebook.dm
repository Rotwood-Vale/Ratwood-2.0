/// Opens the Encyclopedia's Economy Chapter, at one page when entry_type is a concrete Treasury entry,
/// otherwise at the given category (e.g. "Merchant").
/proc/open_economy_guidebook(mob/user, category, entry_type)
	var/datum/encyclopedia/encyclopedia = get_encyclopedia()
	encyclopedia.open_chapter(user, /obj/item/recipe_book/economy, category, (entry_type && !is_abstract(entry_type)) ? entry_type : null)
