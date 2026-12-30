/// Loadout categories in the order the loadout window lists them, each with the item types it holds. An item goes to the first that fits
GLOBAL_LIST_INIT(loadout_categories, list(
	"Head" = list(/obj/item/clothing/head, /obj/item/flowercrown),
	"Masks" = list(/obj/item/clothing/mask),
	"Neck" = list(/obj/item/clothing/neck, /obj/item/clothing/ring),
	"Cloaks" = list(/obj/item/clothing/cloak),
	"Shirts" = list(/obj/item/clothing/suit/roguetown/shirt),
	"Armor" = list(/obj/item/clothing/suit, /obj/item/clothing/armor),
	"Pants" = list(/obj/item/clothing/under),
	"Gloves" = list(/obj/item/clothing/gloves, /obj/item/clothing/wrists),
	"Shoes" = list(/obj/item/clothing/shoes),
	"Belts & Bags" = list(/obj/item/storage/belt, /obj/item/storage/backpack, /obj/item/storage/roguebag),
	"Tools & Weapons" = list(/obj/item/rogueweapon),
	"Intimate" = list(/obj/item/chastity, /obj/item/dildo),
))

/// Returns the save key of the item in a loadout slot
/proc/loadout_key(slot)
	return slot == 1 ? "loadout" : "loadout[slot]"

/// Returns the category of the loadout window an item belongs to
/proc/get_loadout_category(item_path)
	for(var/category in GLOB.loadout_categories)
		for(var/held_type in GLOB.loadout_categories[category])
			if(ispath(item_path, held_type))
				return category
	return "Misc"

/// Returns the pictures that make up an item, bottom first: its own and those of its details, each with its color and the key of a loadout entry that changes it
/proc/get_item_layers(obj/item/item_path)
	var/icon_file = initial(item_path.icon)
	var/icon_state = "[initial(item_path.icon_state)]"
	var/list/layers = list(list("icon" = icon_file, "icon_state" = icon_state, "color" = initial(item_path.color), "dye_key" = "color"))
	var/list/details = list(
		list(initial(item_path.detail_tag), initial(item_path.detail_color), "detail_color"),
		list(initial(item_path.altdetail_tag), initial(item_path.altdetail_color), "altdetail_color"),
	)
	for(var/list/detail as anything in details)
		var/detail_state = "[icon_state][detail[1]]"
		if(detail[1] && icon_exists(icon_file, detail_state))
			layers += list(list("icon" = icon_file, "icon_state" = detail_state, "color" = detail[2], "dye_key" = detail[3]))
	return layers

/// Returns the loadout items for the loadout window
/proc/compile_loadout_options()
	var/datum/asset/spritesheet_batched/loadout_items/sheet = get_asset_datum(/datum/asset/spritesheet_batched/loadout_items)
	var/list/options = list()
	for(var/item_type in GLOB.loadout_items)
		var/datum/loadout_item/item = GLOB.loadout_items[item_type]
		var/obj/item/sample = item.path
		if(!sample)
			continue
		var/list/layers = list()
		for(var/list/layer as anything in get_item_layers(sample))
			layers += list(list("sprite" = sheet.icon_class_name(sheet.get_sprite_name(layer)), "color" = layer["color"], "dye_key" = layer["dye_key"]))
		options += list(list(
			"value" = item_type,
			"name" = item.name,
			"group" = get_loadout_category(sample),
			"desc" = "<b>[item.name]</b><br>[initial(sample.desc)]",
			"layers" = layers,
			"note" = item.triumph_cost ? "-[item.triumph_cost]" : null,
			"cost" = item.triumph_cost || 0,
			"needs_nobility" = item.requires_nobility,
			"donator_only" = !!item.donoritem,
		))
	return sortTim(options, GLOBAL_PROC_REF(cmp_picker_options))

/// Returns the loadout entry that brings this item, or null: list("item" = its /datum/loadout_item type, "name", "desc", "color", "detail_color", "altdetail_color", "wear" = whether to start with it on)
/datum/preferences/proc/find_loadout_entry(item_path)
	for(var/list/entry as anything in loadout)
		var/datum/loadout_item/item = GLOB.loadout_items[entry["item"]]
		if(item.path == item_path)
			return entry

/// Returns what the Loadout category shows. The items on offer are in the trait_options asset
/datum/preferences/proc/compile_loadout()
	var/list/items = list()
	var/list/clashes = get_loadout_clashes()
	var/list/unpaid = get_unpaid_loadout()
	for(var/list/entry as anything in loadout)
		items += list(list("value" = entry["item"], "controls" = get_loadout_controls(entry), "clash" = clashes[entry["item"]], "unpaid" = (entry in unpaid)))
	var/list/donator_items = list()
	for(var/item_type in GLOB.loadout_items)
		var/datum/loadout_item/item = GLOB.loadout_items[item_type]
		if(item.donoritem && item.donator_ckey_check(parent?.key))
			donator_items += item_type
	return list(
		"items" = items,
		"max_items" = LOADOUT_SLOTS,
		"points" = get_remaining_points(),
		"total_points" = get_total_points(),
		"noble" = counts_as_noble(),
		"donator_items" = donator_items,
	)

/// Returns the loadout entries the player lacks points for, as after removing a vice. Points are spent in the order of the loadout
/datum/preferences/proc/get_unpaid_loadout()
	var/list/unpaid = list()
	var/points = get_total_points()
	for(var/list/entry as anything in loadout)
		var/datum/loadout_item/item = GLOB.loadout_items[entry["item"]]
		if(item.triumph_cost > max(points, 0))
			unpaid += list(entry)
		else
			points -= item.triumph_cost
	return unpaid

/// Returns the loadout items that can't be worn at spawn because earlier ones take their slots, by /datum/loadout_item type, each with the names of those. Slots are given out in the order of the loadout, like at spawn
/datum/preferences/proc/get_loadout_clashes()
	var/list/clashes = list()
	var/list/taken = list()
	for(var/list/entry as anything in loadout - get_unpaid_loadout())
		if(!entry["wear"])
			continue
		var/datum/loadout_item/item = GLOB.loadout_items[entry["item"]]
		var/list/blockers = list()
		for(var/slot in get_loadout_wear_slots(item.path))
			if(!taken["[slot]"])
				taken["[slot]"] = html_decode(entry["name"] || item.name)
				blockers.Cut()
				break
			blockers |= taken["[slot]"]
		if(length(blockers))
			clashes[entry["item"]] = blockers
	return clashes

/// Returns the settings of a loadout item for the preferences window. The colors on offer are in the trait_options asset
/datum/preferences/proc/get_loadout_controls(list/entry)
	var/list/controls = list(
		feature_control("name", "Name", "text", html_decode(entry["name"] || ""), list("max_length" = MAX_NAME_LEN, "desc" = "Leave empty for the item's own name.")),
		feature_control("desc", "Description", "text", html_decode(entry["desc"] || ""), list("max_length" = 500, "desc" = "Leave empty for the item's own description.")),
	)
	var/datum/loadout_item/item = GLOB.loadout_items[entry["item"]]
	var/static/list/color_names = list("color" = "Color", "detail_color" = "Detail Color", "altdetail_color" = "Second Detail Color")
	for(var/list/layer as anything in get_item_layers(item.path))
		var/dye_key = layer["dye_key"]
		controls += list(feature_control(dye_key, color_names[dye_key], "choiced", entry[dye_key]))
	if(length(get_loadout_wear_slots(item.path)))
		controls += list(feature_control("wear", "Wear at Spawn", "toggle", !!entry["wear"], list("desc" = "You start with it on. What your role wears there moves into your bags or hands. If there is no room for that, the item waits in your stash.")))
	return controls

/// Empties the loadout. Returns whether there was anything in it
/datum/preferences/proc/clear_loadout()
	if(!length(loadout))
		return FALSE
	loadout = list()
	on_character_changed(FALSE)
	return TRUE

/// Adds an item to the loadout from the loadout window. Returns whether it did
/datum/preferences/proc/add_loadout_item(item_name)
	var/item_type = text2path("[item_name]")
	var/datum/loadout_item/item = GLOB.loadout_items[item_type]
	if(!item?.path || length(loadout) >= LOADOUT_SLOTS || find_loadout_entry(item.path))
		return FALSE
	if(item.donoritem && !item.donator_ckey_check(parent?.key))
		return FALSE
	if((item.requires_nobility && !counts_as_noble()) || item.triumph_cost > max(get_remaining_points(), 0))
		return FALSE
	loadout += list(list("item" = item_type))
	on_character_changed(FALSE)
	return TRUE

/// Changes the name, description, colors or place at spawn of a loadout item from the preferences window, or removes it with the key "remove". Returns whether anything changed
/datum/preferences/proc/change_loadout_item(item_name, key, value)
	for(var/list/entry as anything in loadout)
		if("[entry["item"]]" != item_name)
			continue
		if(key == "remove")
			loadout -= list(entry)
			on_character_changed(FALSE)
			return TRUE
		for(var/list/control as anything in get_loadout_controls(entry))
			if(control["key"] != key)
				continue
			if(key == "wear")
				entry["wear"] = !!value
				on_character_changed(FALSE)
				return TRUE
			if(control["kind"] == "choiced")
				var/known = value == ""
				for(var/color_name in GLOB.colorlist)
					known ||= GLOB.colorlist[color_name] == value
				if(!known)
					return FALSE
				entry[key] = value || null
				on_character_changed(FALSE)
				return TRUE
			var/list/checked = check_control_value(control, value)
			if(!checked)
				return FALSE
			entry[key] = checked["value"] || null
			on_character_changed(FALSE)
			return TRUE
	return FALSE

/// Returns whether this character may take items for nobles: it has the Nobility quirk, or a noble, courtier or yeoman class set to high
/datum/preferences/proc/counts_as_noble()
	if(has_quirk(/datum/quirk/noble))
		return TRUE
	for(var/job_title in GLOB.noble_positions + GLOB.courtier_positions + GLOB.yeoman_positions)
		if(job_preferences[job_title] == JP_HIGH)
			return TRUE
	return FALSE

/// Returns trait_presets or replaced_trait_presets for the preferences window, null for an empty one. The names are in the trait_options asset
/datum/preferences/proc/compile_trait_presets(list/presets)
	. = list()
	for(var/list/preset as anything in presets)
		. += list(preset && compile_trait_preset(preset))

/// Returns the current traits and loadout in the same form as a preset, for the Identity category
/datum/preferences/proc/compile_loadout_summary()
	var/list/current = list()
	save_traits(current)
	return compile_trait_preset(current)

/// Returns what a preset holds, by type
/datum/preferences/proc/compile_trait_preset(list/preset)
	var/list/vice_types = list()
	for(var/i in 1 to VICE_SLOTS)
		vice_types += preset["vice[i]"]
	listclearnulls(vice_types)
	var/list/items = list()
	for(var/i in 1 to LOADOUT_SLOTS)
		var/item_type = preset[loadout_key(i)]
		if(!item_type)
			continue
		items += list(list("value" = item_type, "controls" = list(
			list("key" = "color", "value" = preset["loadout_[i]_hex"]),
			list("key" = "detail_color", "value" = preset["loadout_[i]_detail_hex"]),
			list("key" = "altdetail_color", "value" = preset["loadout_[i]_altdetail_hex"]),
		)))
	return list(
		"name" = preset["preset_name"] && html_decode(preset["preset_name"]),
		"statpack" = preset["statpack"],
		"virtues" = list(preset["virtue"], preset["virtuetwo"]),
		"quirks" = SANITIZE_LIST(preset["quirks"]),
		"vices" = vice_types,
		"items" = items,
	)

/// Saves, loads, renames, clears or restores a preset: the traits, loadout and extra language, kept in the character's slot. Only loading one waits for Save, as it changes the character. Returns whether it did
/datum/preferences/proc/change_trait_preset(task, slot, name)
	if(!isnum(slot) || !(slot in 1 to PRESET_SLOTS))
		return FALSE
	switch(task)
		if("save")
			var/list/preset = list("extra_language" = read_preference(/datum/preference/choiced/by_species/language))
			save_traits(preset)
			var/list/overwritten = trait_presets[slot]
			preset["preset_name"] = overwritten?["preset_name"]
			var/stored = json_encode(preset)
			if(overwritten && json_encode(overwritten) != stored)
				replaced_trait_presets[slot] = overwritten
			trait_presets[slot] = json_decode(stored)
			save_trait_presets_now()
			return TRUE
		if("load")
			var/list/preset = trait_presets[slot]
			if(!preset)
				return FALSE
			load_traits(preset)
			write_preference(/datum/preference/choiced/by_species/language, preset["extra_language"] || "None")
			on_traits_changed(TRUE)
			return TRUE
		if("rename")
			var/list/preset = trait_presets[slot]
			if(!preset || !istext(name))
				return FALSE
			preset["preset_name"] = html_encode(trim(name, PREVENT_CHARACTER_TRIM_LOSS(MAX_PRESET_NAME_LEN)))
			save_trait_presets_now()
			return TRUE
		if("clear")
			if(!trait_presets[slot])
				return FALSE
			replaced_trait_presets[slot] = trait_presets[slot]
			trait_presets[slot] = null
			save_trait_presets_now()
			return TRUE
		if("restore")
			var/list/restored = replaced_trait_presets[slot]
			if(!restored)
				return FALSE
			replaced_trait_presets[slot] = trait_presets[slot]
			trait_presets[slot] = restored
			save_trait_presets_now()
			return TRUE
	return FALSE

/// Opens the window for choosing loadout items
/datum/preferences/proc/open_loadout_window(mob/user)
	if(!loadout_window)
		loadout_window = new(src)
	loadout_window.ui_interact(user)

/// The window for choosing loadout items. One per /datum/preferences. Changes take effect at once, and are saved with the character
/datum/loadout_window
	/// Whose loadout this window edits
	var/datum/preferences/prefs

/datum/loadout_window/New(datum/preferences/prefs)
	. = ..()
	src.prefs = prefs

/datum/loadout_window/Destroy(force)
	if(prefs?.loadout_window == src)
		prefs.loadout_window = null
	prefs = null
	return ..()

/datum/loadout_window/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "LoadoutMenu", "Loadout")
		ui.set_state(GLOB.always_state)
		ui.set_autoupdate(FALSE)
		ui.open()

/datum/loadout_window/ui_assets(mob/user)
	return list(
		get_asset_datum(/datum/asset/json/trait_options),
		get_asset_datum(/datum/asset/spritesheet_batched/loadout_items),
	)

/datum/loadout_window/ui_data(mob/user)
	return prefs.compile_loadout()

/datum/loadout_window/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(. || !prefs)
		return
	prefs.restore_randomized_slot()
	switch(action)
		if("add_loadout_item")
			prefs.add_loadout_item(params["item"])
		if("change_loadout_item")
			prefs.change_loadout_item(params["item"], params["key"], params["value"])
		if("clear_loadout")
			prefs.clear_loadout()
	return FALSE

/// Turns a freshly made item into the one described by a loadout entry: weakened, dyed and renamed
/proc/customize_loadout_item(obj/item/I, list/entry, mob/user)
	var/datum/loadout_item/loadout_datum = GLOB.loadout_items[entry["item"]]
	// Apply modifications for loadout items (unless keep_loadout_stats is TRUE)
	if(!loadout_datum.keep_loadout_stats)
		// Mark as loadout item to prevent crafting usage
		I.loadout_item = TRUE

		// Add subtle examination text to indicate this is a loadout reproduction
		if(I.desc)
			I.desc += " The overall look and feel of the item suggests this may be a mere reproduction."
		else
			I.desc = "The overall look and feel of the item suggests this may be a mere reproduction."

		// Make quality suck
		I.item_quality = ITEM_QUALITY_CRUDE
		I.sellprice = round(I.get_real_price() * ITEM_QUALITY_MULT(I.item_quality), 1)

		// Make items smelt to ash instead of original materials
		I.smeltresult = /obj/item/ash

		// Only apply armor modifications to items that actually have armor values
		// Check if this is clothing with any armor protection
		if(istype(I, /obj/item/clothing))
			var/obj/item/clothing/C = I
			var/has_armor = FALSE

			// Check if the item has any non-zero armor values by checking the datum properties directly
			if(C.armor && istype(C.armor, /datum/armor))
				if(C.armor.blunt > 0 || C.armor.slash > 0 || C.armor.stab > 0 || C.armor.piercing > 0 || C.armor.fire > 0 || C.armor.acid > 0)
					has_armor = TRUE

			// Only modify items that actually have armor protection
			if(has_armor)
				// Set armor class to LIGHT for all loadout armor
				if(C.armor_class != ARMOR_CLASS_NONE)
					C.armor_class = ARMOR_CLASS_LIGHT
				C.armor = C.armor.setRating(C.armor.blunt > 0 ? max(1, C.armor.blunt - 2) : 0, C.armor.slash > 0 ? max(1, C.armor.slash - 2) : 0, C.armor.stab > 0 ? max(1, C.armor.stab - 2) : 0, C.armor.piercing > 0 ? max(1, C.armor.piercing - 2) : 0)
				var/_base_int = ARMOR_INT_CHEST_LIGHT_BASE
				var/_variance = round(_base_int * 0.1)
				C.max_integrity = _base_int + rand(-_variance, _variance)
				C.obj_integrity = C.max_integrity

		// Reduce weapon damage by 30% (rounded down)
		if(I.force > 0)
			I.force = round(I.force * 0.7)
		// Ensure non-clothing loadout items start at full integrity as well
		I.obj_integrity = I.max_integrity

		// Halve weapon defense (wdefense) values
		if(I.wdefense > 0)
			I.wdefense = round(I.wdefense * 0.5)

	// Apply custom color if set (for clothing and weapons) - BEFORE putting in hands
	var/dye = entry["color"]
	if (dye)
		I.add_atom_colour(dye, FIXED_COLOUR_PRIORITY)
	if(entry["detail_color"])
		I.detail_color = entry["detail_color"]
		I.ducal_detail = FALSE
		I.barony_detail = FALSE
	if(entry["altdetail_color"])
		I.altdetail_color = entry["altdetail_color"]
		I.ducal_altdetail = FALSE
		I.barony_altdetail = FALSE
	if(dye || entry["detail_color"] || entry["altdetail_color"])
		I.update_icon()

	// Apply custom name if set
	var/custom_name = entry["name"]
	if (custom_name)
		I.original_name = I.name // Store original name before renaming
		I.name = sanitize(html_decode(custom_name))
		// Log to game log
		log_game("[key_name(user)] retrieved loadout item with custom name: '[custom_name]' (original: '[I.original_name]')")
	// Apply custom description if set
	var/custom_desc = entry["desc"]
	if (custom_desc)
		I.desc = html_encode(html_decode(custom_desc))

/// The slots a loadout item can be worn in at spawn, in the order they are tried
GLOBAL_LIST_INIT(loadout_wear_slots, list(
	SLOT_HEAD, SLOT_WEAR_MASK, SLOT_MOUTH, SLOT_NECK, SLOT_CLOAK, SLOT_ARMOR, SLOT_SHIRT, SLOT_WRISTS, SLOT_GLOVES,
	SLOT_RING, SLOT_PANTS, SLOT_SHOES, SLOT_BELT, SLOT_BACK_R, SLOT_BACK_L, SLOT_BELT_R, SLOT_BELT_L,
))

/// Returns the slots an item can be worn in at spawn. Weapons have none, so nobody starts armed beyond their role
/proc/get_loadout_wear_slots(obj/item/item_path)
	var/list/slots = list()
	if(ispath(item_path, /obj/item/rogueweapon))
		return slots
	for(var/slot in GLOB.loadout_wear_slots)
		if(initial(item_path.slot_flags) & slotdefine2slotbit(slot))
			slots += slot
	return slots

/// Hands a character its loadout at spawn: worn if the player chose that and it fits, otherwise in the stash. Items without the points for them are left out
/datum/preferences/proc/apply_loadout(mob/living/carbon/human/character)
	var/list/worn_items = list()
	var/list/unpaid = get_unpaid_loadout()
	for(var/list/entry as anything in loadout)
		var/datum/loadout_item/item = GLOB.loadout_items[entry["item"]]
		if(entry in unpaid)
			to_chat(character, span_warning("I lack the loadout points for [entry["name"] || item.name], so I go without it."))
			continue
		var/obj/item/worn = entry["wear"] && wear_loadout_item(character, entry, worn_items)
		if(worn)
			worn_items += worn
		else
			character.mind.special_items[entry["name"] || item.name] = item.path

/// Puts a loadout item on a character, preferably in a free slot, without replacing any of worn_items. Returns the item if it is worn
/datum/preferences/proc/wear_loadout_item(mob/living/carbon/human/character, list/entry, list/worn_items)
	var/datum/loadout_item/item = GLOB.loadout_items[entry["item"]]
	var/list/slots = get_loadout_wear_slots(item.path)
	if(!length(slots))
		return
	var/obj/item/worn = new item.path(character.drop_location())
	customize_loadout_item(worn, entry, character)
	for(var/slot in slots)
		if(character.equip_to_slot_if_possible(worn, slot, disable_warning = TRUE, bypass_equip_delay_self = TRUE, initial = TRUE))
			return worn
	for(var/slot in slots)
		if(!(character.get_item_by_slot(slot) in worn_items) && replace_worn_item(character, worn, slot))
			return worn
	qdel(worn)

/// Swaps the clothing or bag in a slot for another item and packs it into a bag or the hands. What it holds moves to the new item, so anything filled is only swapped for storage. Undone if there is no room, so nothing the role gave is lost. Returns whether it was swapped
/proc/replace_worn_item(mob/living/carbon/human/character, obj/item/worn, slot)
	var/obj/item/displaced = character.get_item_by_slot(slot)
	if(!istype(displaced, /obj/item/clothing) && !istype(displaced, /obj/item/storage))
		return FALSE
	if(length(displaced.contents) && !worn.GetComponent(/datum/component/storage))
		return FALSE
	if(!character.temporarilyRemoveItemFromInventory(displaced, idrop = FALSE))
		return FALSE
	if(character.equip_to_slot_if_possible(worn, slot, disable_warning = TRUE, bypass_equip_delay_self = TRUE, initial = TRUE))
		if(put_in_bags(character, displaced) || character.put_in_hands(displaced))
			move_stored_items(character, displaced, worn)
			return TRUE
		character.temporarilyRemoveItemFromInventory(worn, TRUE, FALSE)
	character.equip_to_slot(displaced, slot, TRUE, TRUE)
	return FALSE

/// Puts an item in the first bag or belt on a character that has room, unless storing it takes time. Returns whether it did
/proc/put_in_bags(mob/living/carbon/human/character, obj/item/stowed)
	if(stowed.inv_storage_delay)
		return FALSE
	for(var/obj/item/bag in list(character.backr, character.backl, character.belt, character.beltr, character.beltl))
		if(SEND_SIGNAL(bag, COMSIG_TRY_STORAGE_INSERT, stowed, character, TRUE))
			return TRUE
	return FALSE

/// Moves everything that fits from one container on a character to another. The rest stays where it is
/proc/move_stored_items(mob/living/carbon/human/character, obj/item/from, obj/item/target)
	for(var/obj/item/stored in from)
		if(!stored.inv_storage_delay && SEND_SIGNAL(target, COMSIG_TRY_STORAGE_CAN_INSERT, stored, character, TRUE))
			SEND_SIGNAL(from, COMSIG_TRY_STORAGE_TAKE, stored, character.drop_location(), TRUE)
			SEND_SIGNAL(target, COMSIG_TRY_STORAGE_INSERT, stored, character, TRUE)
