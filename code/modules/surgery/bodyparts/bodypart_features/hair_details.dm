/*
 * Hair details are single pixels painted on a hairstyle or cut out of it.
 *
 * They are a list of texts by direction ("[SOUTH]" and so on), without the directions that have none. Each text has one character per pixel,
 * from left to right and from the top row down. A painted pixel is stored as a shade of the hair, not a color, so it follows when the hair is dyed.
 * The pixels are those of the hairstyle's own icon, so they move and hide together with the hair.
 */

/datum/bodypart_feature/hair
	/// Pixels painted on or cut out of the hairstyle, see hair_details.dm. Replace the list to change it, as what is drawn from it is kept
	var/list/details
	/// The hairstyle the details were made for. They do not show on any other
	var/details_style
	/// The painted pixels, drawn when first needed
	var/icon/painted_icon
	/// The hair colors the painted pixels were drawn for
	var/painted_colors
	/// White wherever the hairstyle is not cut, drawn when first needed
	var/icon/uncut_icon

/// Returns the details that show on the current hairstyle, or null
/datum/bodypart_feature/hair/proc/get_details()
	return details_style == accessory_type ? details : null

/datum/bodypart_feature/hair/bodypart_icon(mutable_appearance/standing)
	if(!length(get_details()))
		return
	standing.icon = cut_hair_details(standing.icon, standing.icon_state)
	standing.icon_state = ""

/// Returns an icon state the size of a hairstyle without the cut pixels
/datum/bodypart_feature/hair/proc/cut_hair_details(source, state = "")
	if(!length(get_details()))
		return source
	if(!uncut_icon)
		uncut_icon = save_runtime_icon(draw_hair_details(details, list(HAIR_DETAIL_CUT = null), "#FFFFFF"))
	var/datum/universal_icon/target = uni_icon(source, state)
	target.blend_icon(uni_icon(uncut_icon, ""), ICON_MULTIPLY)
	return target.to_file()

/// Returns the painted pixels, which go on top of the hairstyle and its gradients
/datum/bodypart_feature/hair/proc/get_painted_icon()
	var/colors = "[hair_color] [natural_color] [hair_dye_color]"
	if(painted_colors != colors)
		painted_icon = save_runtime_icon(draw_hair_details(details, hair_detail_shades(hair_color, natural_color, hair_dye_color)))
		painted_colors = colors
	return painted_icon

/// Returns the colors of the shades details are painted in: the hair color, the natural gradient and the dye gradient, each also darker and lighter
/proc/hair_detail_shades(hair_color, natural_color, dye_color)
	. = list()
	for(var/color in list(hair_color, natural_color, dye_color))
		color = sanitize_hexcolor(color, 6, TRUE, "#FFFFFF")
		.["[length(.) + 1]"] = color
		.["[length(.) + 1]"] = BlendRGB(color, "#000000", 0.25)
		.["[length(.) + 1]"] = BlendRGB(color, "#FFFFFF", 0.25)

/// Returns an icon with the kinds of pixels in the list colors drawn in their color, or cleared if that is null. The rest is left as the background
/proc/draw_hair_details(list/details, list/colors, background)
	var/icon/result = icon('icons/blanks/32x32.dmi', "nothing")
	for(var/dir in GLOB.cardinals)
		var/icon/view = icon('icons/blanks/32x32.dmi', "nothing")
		if(background)
			view.DrawBox(background, 1, 1, world.icon_size, world.icon_size)
		var/pixels = details["[dir]"]
		for(var/row in 1 to (pixels ? HAIR_DETAIL_SIZE : 0))
			var/icon_y = HAIR_DETAIL_BOTTOM + HAIR_DETAIL_SIZE - row
			var/row_start = (row - 1) * HAIR_DETAIL_SIZE
			var/column = 1
			while(column <= HAIR_DETAIL_SIZE)
				var/pixel = pixels[row_start + column]
				var/first = column
				while(++column <= HAIR_DETAIL_SIZE && pixels[row_start + column] == pixel)
					continue
				if(pixel in colors)
					view.DrawBox(colors[pixel], HAIR_DETAIL_LEFT + first - 1, icon_y, HAIR_DETAIL_LEFT + column - 2, icon_y)
		result.Insert(view, "", dir)
	return result

/// Returns a copy of hair details without anything invalid or empty, or null if that leaves nothing. For details from a client or a savefile
/proc/clean_hair_details(list/details)
	if(!islist(details))
		return null
	var/static/regex/valid_pixels = regex("^\[0-9[HAIR_DETAIL_CUT]\]{[HAIR_DETAIL_SIZE * HAIR_DETAIL_SIZE]}$")
	var/static/no_pixels = repeat_string(HAIR_DETAIL_SIZE * HAIR_DETAIL_SIZE, "0")
	var/list/cleaned = list()
	for(var/dir in GLOB.cardinals)
		var/pixels = details["[dir]"]
		if(istext(pixels) && pixels != no_pixels && valid_pixels.Find(pixels))
			cleaned["[dir]"] = pixels
	return length(cleaned) ? cleaned : null
