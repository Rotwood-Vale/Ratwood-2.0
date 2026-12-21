/// Helpers shared by Recipe Book pages: the Encyclopedia's, and the crafting and anvil recipe windows.

/// Returns the display name of a recipe type, building an instance only when the name is not set at compile time.
/proc/recipe_path_name(atom/path)
	var/static_name = initial(path.name)
	if(static_name)
		return static_name
	if(!ispath(path, /datum))
		return null
	var/datum/temp = new path()
	var/derived = temp:name
	qdel(temp)
	return derived

/// Returns an amount of a liquid as page text, e.g. "10 drams of".
/proc/drams_text(amount)
	amount = FLOOR(amount, 1)
	return "[amount] [UNIT_FORM_STRING(amount)] of"

/// Returns the display name of an item or reagent type.
/proc/path_display_name(path)
	if(ispath(path, /atom))
		var/atom/thing = path
		return initial(thing.name)
	if(ispath(path, /datum/reagent))
		var/datum/reagent/reagent = path
		return initial(reagent.name)
	return "[path]"

/// Returns the combat or armour properties of a crafted or forged item type, as HTML.
/// Vars are read off the type path itself; only the alternate grip names need a real item.
/proc/book_item_stats_html(obj/item_path)
	var/html = ""
	var/obj/item/clothing/suit/roguetown/armor/bookarmor = item_path
	var/obj/item/rogueweapon/bookweapon = item_path

	if(!(bookarmor?.armor == "") && !isnull(bookarmor?.armor))
		var/obj/item/clothing/clothing = item_path
		if(clothing.body_parts_covered)
			html += "\n<b>COVERAGE: </b>"
			html += " | "
			for(var/zone in body_parts_covered2organ_names(clothing.body_parts_covered))
				html += "<b>[capitalize(zone)]</b> | "
			html += "<br>"
		html += "INTEGRITY: [bookarmor.max_integrity]<br>"
		if(bookarmor.armor_class == ARMOR_CLASS_HEAVY)
			html += "<b>AC: </b>HEAVY<br>"
		if(bookarmor.armor_class == ARMOR_CLASS_MEDIUM)
			html += "<b>AC: </b>MEDIUM<br>"
		if(bookarmor.armor_class == ARMOR_CLASS_LIGHT)
			html += "<b>AC: </b> LIGHT<br>"
	else if(!isnull(bookweapon) && bookweapon.force > 1)
		html += "Combat Properties<br>"
		if(bookweapon.minstr)
			html += "\n<b>MIN.STR:</b> [bookweapon.minstr]<br>"
		if(bookweapon.force)
			html += "\n<b>FORCE:</b> [bookweapon.force]<br>"
		if(bookweapon.gripped_intents && !bookweapon.wielded)
			if(bookweapon.force_wielded)
				html += "\n<b>WIELDED FORCE:</b> [bookweapon.force_wielded]<br>"
		if(bookweapon.wbalance)
			html += "\n<b>BALANCE: </b>"
			if(bookweapon.wbalance == WBALANCE_HEAVY)
				html += "Heavy<br>"
			if(bookweapon.wbalance == WBALANCE_SWIFT)
				html += "Swift<br>"
		if(bookweapon.wlength != WLENGTH_NORMAL)
			html += "\n<b>LENGTH:</b> "
			switch(bookweapon.wlength)
				if(WLENGTH_SHORT)
					html += "Short<br>"
				if(WLENGTH_LONG)
					html += "Long<br>"
				if(WLENGTH_GREAT)
					html += "Great<br>"
		if(length(initial(bookweapon.alt_grips)))
			html += "\n<b>GRIP: ALT-GRIP (Inhand RMB / Hotkey)"
			var/obj/item/preview_item = new item_path()
			var/grip_names = preview_item.get_altgrip_names()
			qdel(preview_item)
			if(grip_names)
				html += ": [grip_names]"
			html += "</b><br>"
		if(bookweapon.gripped_intents)
			html += "\n<b>TWO-HANDED: Yes</b><br>"
		var/shafttext = get_blade_dulling_text(bookweapon, verbose = TRUE)
		if(shafttext)
			html += "\n<b>SHAFT:</b> [shafttext] <br>"
		if(bookweapon.twohands_required)
			html += "\n<b>BULKY</b><br>"
		if(bookweapon.can_parry)
			html += "\n<b>DEFENSE:</b> [bookweapon.wdefense]<br>"
		if(bookweapon.associated_skill && bookweapon.associated_skill.name)
			html += "\n<b>SKILL:</b> [bookweapon.associated_skill.name]<br>"
		if(bookweapon.intdamage_factor != 1 && bookweapon.force >= 5)
			html += "\n<b>INTEGRITY DAMAGE:</b> [bookweapon.intdamage_factor * 100]%<br>"
	return html
