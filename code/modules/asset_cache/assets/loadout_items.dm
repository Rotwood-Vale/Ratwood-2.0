/// The pictures of all loadout items in one file, as players rarely have the hundred files that the items are drawn from. They have no color, which the windows add.
///
/// Always cached, as the order of the sprites is random and players would otherwise download the file again every round.
/datum/asset/spritesheet_batched/loadout_items
	name = "loadout_items"
	force_cache = TRUE

/datum/asset/spritesheet_batched/loadout_items/create_spritesheets()
	for(var/item_type in GLOB.loadout_items)
		var/datum/loadout_item/item = GLOB.loadout_items[item_type]
		if(!item.path)
			continue
		for(var/list/layer as anything in get_item_layers(item.path))
			insert_icon(get_sprite_name(layer), uni_icon(ensure_icon_on_disk(layer["icon"]), layer["icon_state"], SOUTH))

/// Returns the name of the sprite that shows a layer from get_item_layers()
/datum/asset/spritesheet_batched/loadout_items/proc/get_sprite_name(list/layer)
	return "item[md5("[layer["icon"]] [layer["icon_state"]]")]"

/// Writes an icon file to its own path if it is not there, and returns it. rust-g reads icons from the disk, but deployed servers only have most of them in the rsc
/proc/ensure_icon_on_disk(icon_file)
	if(!fexists("[icon_file]"))
		fcopy(icon_file, "[icon_file]")
	return icon_file
