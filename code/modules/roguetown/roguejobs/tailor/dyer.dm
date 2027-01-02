GLOBAL_LIST_INIT(colorlist, list(
	"Swan White"="#ffffff",
	"Chalk White" = "#f4ecde",
	"Cream" = "#fffdd0",
	"Light Grey" = "#999999",
	"Dunked in Water" = "#bbbbbb",
	"Mage Grey" = "#6c6c6c",
	"Sow's skin"="#CE929F",
	"Salmon Pink"="#FF91A4",
	"Cherry Blossom"="#FF6699",
	"Knight's Red"="#933030",
	"Royal Red"="#8b2323",
	"Red Ochre" = "#913831",
	"Maroon" = "#550000",
	"Scarlet" = "#bb0a1e",
	"Royal Orange" = "#df8405",
	"Madroot Red"="#AD4545",
	"Marigold Orange"="#E2A844",
	"Chestnut" = "#613613",
	"Dirt" = "#7c6d5c",
	"Peasant Brown" = "#685542",
	"Russet" = "#7f461b",
	"Yellow Weld" = "#f4c430",
	"Yarrow" = "#f0cb76",
	"Yellow Ochre" = "#cb9d06",
	"Mage Yellow" = "#c1b144",
	"Astrata's Yellow"="#ffe333",
	"Pale Gold"="#FFFD8D",
	"Olive" = "#98bf64",
	"Royal Green" = "#264d26",
	"Forest Green" = "#428138",
	"Mage Green" = "#759259",
	"Bog Green"="#375B48",
	"Seafoam Green"="#49938B",
	"Royal Teal" = "#249589",
	"Watchman Blue" = "#557d8f",
	"Cornflower Blue"="#749EE8",
	"Royal Blue" = "#173266",
	"Woad Blue"="#395480",
	"Mage Blue" = "#4756d8",
	"Periwinkle Blue" = "#8f99fb",
	"Lavender"="#865c9c",
	"Royal Purple"="#5E4687",
	"Midnight Violet"="#402c56",
	"Orchil" = "#66023C",
	"Wine Rouge"="#752B55",
	"Royal Magenta" = "#962e5c",
	"Blacksteel Grey"="#404040",
	"Dark Grey" = "#505050",
	"Darkest Night" = "#414143",
))

GLOBAL_LIST_INIT(pridelist, list(
	"RAINBOW" = "#fcfcfc"
))

// DYE BIN

/obj/machinery/gear_painter
	name = "Dye Station"
	desc = "A station to give your apparel a fresh new color! Recommended to use with white items for best results."
	icon = 'icons/roguetown/misc/structure.dmi'
	icon_state = "dyestation"
	density = TRUE
	anchored = TRUE
	var/atom/movable/inserted
	var/activecolor = "#FFFFFF"
	var/activecolor_detail = "#FFFFFF"
	var/activecolor_altdetail = "#FFFFFF"
	var/ducal_scheme = FALSE // Whether primary color is using Ducal Scheme
	var/ducal_scheme_detail = FALSE // Whether detail color is using Ducal Scheme
	var/ducal_scheme_altdetail = FALSE // Whether altdetail color is using Ducal Scheme
	var/barony_scheme = FALSE // Whether primary color is using Barony Scheme
	var/barony_scheme_detail = FALSE // Whether detail color is using Barony Scheme
	var/barony_scheme_altdetail = FALSE // Whether altdetail color is using Barony Scheme
	var/list/allowed_types = list(
			/obj/item/clothing,
			/obj/item/storage,
			/obj/item/bedroll,
			/obj/item/flowercrown,
			/obj/item/legwears,
			/obj/item/undies,
			/obj/item/caparison,
			/obj/item/servant_bell,
			/obj/item/reagent_containers/glass/bottle/clayvase,
			/obj/item/reagent_containers/glass/bottle/clayfancyvase,
			/obj/item/reagent_containers/glass/cup/claycup,
			/obj/item/reagent_containers/glass/bottle/claybottle,
			/obj/item/roguestatue/clay,
			/obj/item/roguestatue/glass,
			/obj/item/reagent_containers/glass/bottle/blown,
			/obj/item/reagent_containers/glass/bottle/alchemical/blown
			)
	var/list/used_colors

/obj/machinery/gear_painter/Initialize(mapload)
	. = ..()
	used_colors = GLOB.colorlist

/obj/machinery/gear_painter/Destroy()
	if(inserted)
		inserted.forceMove(drop_location())
	return ..()

/obj/machinery/gear_painter/attackby(obj/item/I, mob/living/user)
	if(istype(I, /obj/item/book/rogue/swatchbook))
		var/obj/item/book/rogue/swatchbook/S = I
		if(!S.open)
			to_chat(user, span_info("The swatchbook expressly forbids the use of its cover color!"))
			return ..()
		if(S.swatchbookcolor == "#000000")
			to_chat(user, span_info("You haven't picked out a color!"))
			return ..()
		else
			to_chat(user, span_info("You mix the swatch's color in the dye bin."))
			activecolor = "[S.swatchbookcolor]"
			activecolor_detail = "[S.swatchbookcolor]"
			activecolor_altdetail = "[S.swatchbookcolor]"
			ui_interact(user)
			return ..()
	if(inserted)
		to_chat(user, span_warning("Something is already inside!"))
		return ..()
	if(!is_type_in_list(I, allowed_types))
		to_chat(user, span_warning("[I] cannot be dyed!"))
		return ..()
	if(!user.transferItemToLoc(I, src))
		to_chat(user, span_warning("[I] is stuck to your hand!"))
		return ..()

	user.visible_message(span_notice("[user] inserts [I] into [src]'s receptable."))

	inserted = I
	interact(user)

/obj/machinery/gear_painter/AllowDrop()
	return FALSE

/obj/machinery/gear_painter/attack_hand(mob/living/user)
	interact(user)

/obj/machinery/gear_painter/interact(mob/user)
	if(!is_operational())
		return ..()
	user.set_machine(src)
	var/datum/browser/menu = new(user, "colormate","Dye Station", 500, 600, src)
	var/list/dat = list("<TITLE>Dye Bin</TITLE><BR>")
	if(!inserted)
		dat += "No item inserted."
		menu.set_content("<html>[dat.Join("")]</html>")
		menu.open()
		return

	var/obj/item/inserted_item = inserted

	//Preview system
	dat += "<div style='text-align:center;'>"

	//Create preview icon - extracts only SOUTH direction.
	var/obj/item/preview_item = inserted_item
	var/icon/preview_icon = new /icon()
	preview_icon.Insert(new /icon(preview_item.icon, preview_item.icon_state), "", SOUTH, 0)
	preview_icon.Blend(activecolor, ICON_MULTIPLY)

	//Apply detail overlay if it exists.
	if(preview_item.detail_tag && preview_item.detail_color)
		var/icon/detail_overlay = new /icon()
		detail_overlay.Insert(new /icon(preview_item.icon, "[preview_item.icon_state][preview_item.detail_tag]"), "", SOUTH, 0)
		detail_overlay.Blend(activecolor_detail, ICON_MULTIPLY)
		preview_icon.Blend(detail_overlay, ICON_OVERLAY)

	//Apply altdetail overlay if it exists.
	if(preview_item.altdetail_tag && preview_item.altdetail_color)
		var/icon/altdetail_overlay = new /icon()
		altdetail_overlay.Insert(new /icon(preview_item.icon, "[preview_item.icon_state][preview_item.altdetail_tag]"), "", SOUTH, 0)
		altdetail_overlay.Blend(activecolor_altdetail, ICON_MULTIPLY)
		preview_icon.Blend(altdetail_overlay, ICON_OVERLAY)

	//Show offmob item icon.
	dat += "<img src='data:image/png;base64,[icon2base64(preview_icon)]' style='vertical-align:middle; width:64px; height:64px; image-rendering: pixelated; image-rendering: crisp-edges;'>"

	//Show onmob icon.
	if(istype(preview_item, /obj/item/clothing))
		var/obj/item/clothing/clothing_item = preview_item
		var/mob_icon_to_use = clothing_item.mob_overlay_icon

		if(mob_icon_to_use)
			var/worn_state = clothing_item.icon_state
			var/icon/worn_preview = new /icon()
			worn_preview.Insert(new /icon(mob_icon_to_use, worn_state), "", SOUTH, 0)
			worn_preview.Blend(activecolor, ICON_MULTIPLY)

			//Apply detail overlay if it exists.
			if(preview_item.detail_tag && preview_item.detail_color)
				var/icon/detail_overlay = new /icon()
				detail_overlay.Insert(new /icon(mob_icon_to_use, "[worn_state][preview_item.detail_tag]"), "", SOUTH, 0)
				detail_overlay.Blend(activecolor_detail, ICON_MULTIPLY)
				worn_preview.Blend(detail_overlay, ICON_OVERLAY)

			//Apply altdetail overlay if it exists.
			if(preview_item.altdetail_tag && preview_item.altdetail_color)
				var/icon/altdetail_overlay = new /icon()
				altdetail_overlay.Insert(new /icon(mob_icon_to_use, "[worn_state][preview_item.altdetail_tag]"), "", SOUTH, 0)
				altdetail_overlay.Blend(activecolor_altdetail, ICON_MULTIPLY)
				worn_preview.Blend(altdetail_overlay, ICON_OVERLAY)

			//Add sleeved parts if they exist (for cloaks).
			if(clothing_item.sleeved && ("[worn_state]" in icon_states(clothing_item.sleeved)))
				// check if r_ and l_ prefixed states exist before trying to use them
				if("r_[worn_state]" in icon_states(clothing_item.sleeved))
					var/icon/r_sleeve = new /icon()
					r_sleeve.Insert(new /icon(clothing_item.sleeved, "r_[worn_state]"), "", SOUTH, 0)
					r_sleeve.Blend(activecolor, ICON_MULTIPLY)
					worn_preview.Blend(r_sleeve, ICON_OVERLAY)

				if("l_[worn_state]" in icon_states(clothing_item.sleeved))
					var/icon/l_sleeve = new /icon()
					l_sleeve.Insert(new /icon(clothing_item.sleeved, "l_[worn_state]"), "", SOUTH, 0)
					l_sleeve.Blend(activecolor, ICON_MULTIPLY)
					worn_preview.Blend(l_sleeve, ICON_OVERLAY)

				//Add sleeved detail if it exists.
				if(preview_item.detail_tag && preview_item.detail_color && clothing_item.sleeved_detail)
					if("r_[worn_state][preview_item.detail_tag]" in icon_states(clothing_item.sleeved))
						var/icon/r_detail = new /icon()
						r_detail.Insert(new /icon(clothing_item.sleeved, "r_[worn_state][preview_item.detail_tag]"), "", SOUTH, 0)
						r_detail.Blend(activecolor_detail, ICON_MULTIPLY)
						worn_preview.Blend(r_detail, ICON_OVERLAY)

					if("l_[worn_state][preview_item.detail_tag]" in icon_states(clothing_item.sleeved))
						var/icon/l_detail = new /icon()
						l_detail.Insert(new /icon(clothing_item.sleeved, "l_[worn_state][preview_item.detail_tag]"), "", SOUTH, 0)
						l_detail.Blend(activecolor_detail, ICON_MULTIPLY)
						worn_preview.Blend(l_detail, ICON_OVERLAY)

			dat += " <img src='data:image/png;base64,[icon2base64(worn_preview)]' style='vertical-align:middle; width:64px; height:64px; image-rendering: pixelated; image-rendering: crisp-edges;'>"

	dat += "</div><BR>"

	dat += "Item inserted: [inserted]<BR><BR>"

	dat += "Color: <font color='[activecolor]'>&#10070;</font> "
	dat += "<A href='?src=\ref[src];select=1'>Select new color.</A><BR>"
	dat += "<A href='?src=\ref[src];paint_primary=1'>Apply new color</A> | "
	dat += "<A href='?src=\ref[src];clear_primary=1'>Remove paintjob</A><BR><BR>"

	if(inserted_item.detail_color)
		dat += "Detail Color: <font color='[activecolor_detail]'>&#10070;</font> "
		dat += "<A href='?src=\ref[src];select_detail=1'>Select new detail color.</A><BR>"
		dat += "<A href='?src=\ref[src];paint_detail=1'>Apply new color</A> | "
		dat += "<A href='?src=\ref[src];clear_detail=1'>Remove paintjob</A><BR><BR>"

	if(inserted_item.altdetail_color)
		dat += "Alt. Detail Color: <font color='[activecolor_altdetail]'>&#10070;</font> "
		dat += "<A href='?src=\ref[src];select_altdetail=1'>Select new tertiary color.</A><BR>"
		dat += "<A href='?src=\ref[src];paint_altdetail=1'>Apply new color</A> | "
		dat += "<A href='?src=\ref[src];clear_altdetail=1'>Remove paintjob</A><BR><BR>"

	// Taur tasset dyyyyyyeeeing - only for heavy armor when user is a taur
	if(istype(inserted_item, /obj/item/clothing))
		var/obj/item/clothing/clothing_check = inserted_item
		if(clothing_check.armor_class == ARMOR_CLASS_HEAVY && ishuman(user))
			var/mob/living/carbon/human/H = user
			var/obj/item/bodypart/taur/taur = H.get_taur_tail()
			if(taur?.taur_clothing_category && taur.has_barding_tassets)
				dat += "<b>Taur Barding Tassets</b><BR>"

				var/icon/tasset1_preview = new /icon()
				tasset1_preview.Insert(new /icon('icons/roguetown/clothing/special/onmob/taur_clothing.dmi', "plate-tasset1_[taur.taur_clothing_category]"), "", SOUTH, 0)
				if(taur.tasset1_color)
					tasset1_preview.Blend(taur.tasset1_color, ICON_MULTIPLY)
				dat += "<div style='text-align:center;'>"
				dat += "<img src='data:image/png;base64,[icon2base64(tasset1_preview)]' style='vertical-align:middle; width:64px; height:64px; image-rendering: pixelated; image-rendering: crisp-edges;'>"
				dat += "</div>"
				dat += "Tasset 1 Color: <font color='[taur.tasset1_color || "#FFFFFF"]'>&#10070;</font> "
				dat += "<A href='?src=\ref[src];select_tasset1=1'>Select color.</A><BR>"
				dat += "<A href='?src=\ref[src];paint_tasset1=1'>Apply color</A> | "
				dat += "<A href='?src=\ref[src];clear_tasset1=1'>Remove color</A><BR><BR>"

				var/icon/tasset2_preview = new /icon()
				tasset2_preview.Insert(new /icon('icons/roguetown/clothing/special/onmob/taur_clothing.dmi', "plate-tasset2_[taur.taur_clothing_category]"), "", SOUTH, 0)
				if(taur.tasset2_color)
					tasset2_preview.Blend(taur.tasset2_color, ICON_MULTIPLY)
				dat += "<div style='text-align:center;'>"
				dat += "<img src='data:image/png;base64,[icon2base64(tasset2_preview)]' style='vertical-align:middle; width:64px; height:64px; image-rendering: pixelated; image-rendering: crisp-edges;'>"
				dat += "</div>"
				dat += "Tasset 2 Color: <font color='[taur.tasset2_color || "#FFFFFF"]'>&#10070;</font> "
				dat += "<A href='?src=\ref[src];select_tasset2=1'>Select color.</A><BR>"
				dat += "<A href='?src=\ref[src];paint_tasset2=1'>Apply color</A> | "
				dat += "<A href='?src=\ref[src];clear_tasset2=1'>Remove color</A><BR><BR>"

	dat += "<A href='?src=\ref[src];eject=1'>Eject item.</A><BR><BR>"
	menu.set_content("<html>[dat.Join("")]</html>")
	menu.open()

/obj/machinery/gear_painter/Topic(href, href_list)
	. = ..()
	if(.)
		return

	add_fingerprint(usr)

	if(href_list["close"])
		usr << browse(null, "window=colormate")
		return

	if(href_list["select"])
		ducal_scheme = FALSE
		barony_scheme = FALSE
		if(HAS_TRAIT(usr, TRAIT_DYES))
			var/choice
			var/input_type = alert(usr, "Input Choice", "Primary Dye", "Color Wheel", "Color Preset", "Scheme")
			if(input_type == "Scheme")
				var/scheme_type = alert(usr, "Choose Scheme", "Scheme", "Ducal", "Barony")
				if(scheme_type == "Barony")
					barony_scheme = TRUE
					activecolor = GLOB.baronprimary ? GLOB.baronprimary : "#685542"
				else
					ducal_scheme = TRUE
					activecolor = GLOB.lordprimary ? GLOB.lordprimary : "#264d26"
			else if(input_type != "Color Wheel")
				choice = input(usr, "Choose your dye:", "Dyes", null) as null|anything in used_colors
				if(!choice)
					return
				activecolor = used_colors[choice]
			else
				activecolor = sanitize_hexcolor(color_pick_sanitized(usr, "Choose your dye:", "Dyes", choice ? choice : activecolor, 0.2, 1), 6, TRUE)
				if(activecolor == "#000000")
					activecolor = "#FFFFFF"
			interact(usr)
		else
			var/choice_list = GLOB.colorlist.Copy()
			choice_list["Ducal Scheme"] = "#DUCAL"
			choice_list["Barony Scheme"] = "#BARONY"
			var/choice = input(usr,"Choose your dye:","Dyes",null) as null|anything in choice_list
			if(!choice)
				return
			if(choice == "Ducal Scheme")
				ducal_scheme = TRUE
				activecolor = GLOB.lordprimary ? GLOB.lordprimary : "#264d26"
			else if(choice == "Barony Scheme")
				barony_scheme = TRUE
				activecolor = GLOB.baronprimary ? GLOB.baronprimary : "#685542"
			else
				activecolor = GLOB.colorlist[choice]
			interact(usr)

	if(href_list["select_detail"])
		ducal_scheme_detail = FALSE
		barony_scheme_detail = FALSE
		if(HAS_TRAIT(usr, TRAIT_DYES))
			var/choice
			var/input_type = alert(usr, "Input Choice", "Detail Dye", "Color Wheel", "Color Preset", "Scheme")
			if(input_type == "Scheme")
				var/scheme_type = alert(usr, "Choose Scheme", "Scheme", "Ducal", "Barony")
				if(scheme_type == "Barony")
					barony_scheme_detail = TRUE
					activecolor_detail = GLOB.baronsecondary ? GLOB.baronsecondary : "#505050"
				else
					ducal_scheme_detail = TRUE
					activecolor_detail = GLOB.lordsecondary ? GLOB.lordsecondary : "#2b292e"
			else if(input_type != "Color Wheel")
				choice = input(usr, "Choose your dye:", "Dyes", null) as null|anything in used_colors
				if(!choice)
					return
				activecolor_detail = used_colors[choice]
			else
				activecolor_detail = sanitize_hexcolor(color_pick_sanitized(usr, "Choose your dye:", "Dyes", choice ? choice : activecolor_detail, 0.2, 1), 6, TRUE)
				if(activecolor_detail == "#000000")
					activecolor_detail = "#FFFFFF"
			interact(usr)
		else
			var/choice_list = GLOB.colorlist.Copy()
			choice_list["Ducal Scheme"] = "#DUCAL"
			choice_list["Barony Scheme"] = "#BARONY"
			var/choice = input(usr,"Choose your dye:","Dyes",null) as null|anything in choice_list
			if(!choice)
				return
			if(choice == "Ducal Scheme")
				ducal_scheme_detail = TRUE
				activecolor_detail = GLOB.lordsecondary ? GLOB.lordsecondary : "#2b292e"
			else if(choice == "Barony Scheme")
				barony_scheme_detail = TRUE
				activecolor_detail = GLOB.baronsecondary ? GLOB.baronsecondary : "#505050"
			else
				activecolor_detail = GLOB.colorlist[choice]
			interact(usr)

	if(href_list["select_altdetail"])
		ducal_scheme_altdetail = FALSE
		barony_scheme_altdetail = FALSE
		if(HAS_TRAIT(usr, TRAIT_DYES))
			var/choice
			var/input_type = alert(usr, "Input Choice", "Tertiary Dye", "Color Wheel", "Color Preset", "Scheme")
			if(input_type == "Scheme")
				var/scheme_type = alert(usr, "Choose Scheme", "Scheme", "Ducal", "Barony")
				if(scheme_type == "Barony")
					barony_scheme_altdetail = TRUE
					activecolor_altdetail = GLOB.baronsecondary ? GLOB.baronsecondary : "#505050"
				else
					ducal_scheme_altdetail = TRUE
					activecolor_altdetail = GLOB.lordsecondary ? GLOB.lordsecondary : "#2b292e"
			else if(input_type != "Color Wheel")
				choice = input(usr, "Choose your dye:", "Dyes", null) as null|anything in used_colors
				if(!choice)
					return
				activecolor_altdetail = used_colors[choice]
			else
				activecolor_altdetail = sanitize_hexcolor(color_pick_sanitized(usr, "Choose your dye:", "Dyes", choice ? choice : activecolor_altdetail, 0.2, 1), 6, TRUE)
				if(activecolor_altdetail == "#000000")
					activecolor_altdetail = "#FFFFFF"
			interact(usr)
		else
			var/choice_list = GLOB.colorlist.Copy()
			choice_list["Ducal Scheme"] = "#DUCAL"
			choice_list["Barony Scheme"] = "#BARONY"
			var/choice = input(usr,"Choose your dye:","Dyes",null) as null|anything in choice_list
			if(!choice)
				return
			if(choice == "Ducal Scheme")
				ducal_scheme_altdetail = TRUE
				activecolor_altdetail = GLOB.lordsecondary ? GLOB.lordsecondary : "#2b292e"
			else if(choice == "Barony Scheme")
				barony_scheme_altdetail = TRUE
				activecolor_altdetail = GLOB.baronsecondary ? GLOB.baronsecondary : "#505050"
			else
				activecolor_altdetail = GLOB.colorlist[choice]
			interact(usr)

	if(href_list["paint_primary"])
		if(!inserted)
			return
		var/obj/item/inserted_item = inserted

		// Apply primary color only
		if(ducal_scheme)
			inserted_item.ducal_primary = TRUE
			inserted_item.barony_primary = FALSE
			inserted.add_atom_colour(activecolor, FIXED_COLOUR_PRIORITY)
			if(!(inserted in GLOB.lordcolor))
				GLOB.lordcolor += inserted
			if(!inserted_item.barony_detail && !inserted_item.barony_altdetail && (inserted in GLOB.baronycolor))
				GLOB.baronycolor -= inserted
		else if(barony_scheme)
			inserted_item.barony_primary = TRUE
			inserted_item.ducal_primary = FALSE
			inserted.add_atom_colour(activecolor, FIXED_COLOUR_PRIORITY)
			if(!(inserted in GLOB.baronycolor))
				GLOB.baronycolor += inserted
			if(!inserted_item.ducal_detail && !inserted_item.ducal_altdetail && (inserted in GLOB.lordcolor))
				GLOB.lordcolor -= inserted
		else
			inserted_item.ducal_primary = FALSE
			inserted_item.barony_primary = FALSE
			inserted.add_atom_colour(activecolor, FIXED_COLOUR_PRIORITY)
			if(!inserted_item.ducal_detail && !inserted_item.ducal_altdetail && (inserted in GLOB.lordcolor))
				GLOB.lordcolor -= inserted
			if(!inserted_item.barony_detail && !inserted_item.barony_altdetail && (inserted in GLOB.baronycolor))
				GLOB.baronycolor -= inserted
		
		inserted_item.update_icon()
		playsound(src, "bubbles", 50, 1)

		// If there's only a single dye slot, eject the item automatically
		if(!inserted_item.detail_color && !inserted_item.altdetail_color)
			inserted.forceMove(drop_location())
			inserted = null

		interact(usr)

	if(href_list["paint_detail"])
		if(!inserted)
			return
		var/obj/item/inserted_item = inserted

		// Apply detail color only
		if(inserted_item.detail_color)
			inserted_item.detail_color = activecolor_detail
			if(ducal_scheme_detail)
				inserted_item.ducal_detail = TRUE
				inserted_item.barony_detail = FALSE
				if(!(inserted_item in GLOB.lordcolor))
					GLOB.lordcolor += inserted_item
				if(!inserted_item.barony_primary && !inserted_item.barony_altdetail && (inserted_item in GLOB.baronycolor))
					GLOB.baronycolor -= inserted_item
			else if(barony_scheme_detail)
				inserted_item.barony_detail = TRUE
				inserted_item.ducal_detail = FALSE
				if(!(inserted_item in GLOB.baronycolor))
					GLOB.baronycolor += inserted_item
				if(!inserted_item.ducal_primary && !inserted_item.ducal_altdetail && (inserted_item in GLOB.lordcolor))
					GLOB.lordcolor -= inserted_item
			else
				inserted_item.ducal_detail = FALSE
				inserted_item.barony_detail = FALSE
				if(!inserted_item.ducal_primary && !inserted_item.ducal_altdetail && (inserted_item in GLOB.lordcolor))
					GLOB.lordcolor -= inserted_item
				if(!inserted_item.barony_primary && !inserted_item.barony_altdetail && (inserted_item in GLOB.baronycolor))
					GLOB.baronycolor -= inserted_item
		
		inserted_item.update_icon()
		playsound(src, "bubbles", 50, 1)
		interact(usr)

	if(href_list["paint_altdetail"])
		if(!inserted)
			return
		var/obj/item/inserted_item = inserted

		// Apply altdetail color only
		if(inserted_item.altdetail_color)
			inserted_item.altdetail_color = activecolor_altdetail
			if(ducal_scheme_altdetail)
				inserted_item.ducal_altdetail = TRUE
				inserted_item.barony_altdetail = FALSE
				if(!(inserted_item in GLOB.lordcolor))
					GLOB.lordcolor += inserted_item
				if(!inserted_item.barony_primary && !inserted_item.barony_detail && (inserted_item in GLOB.baronycolor))
					GLOB.baronycolor -= inserted_item
			else if(barony_scheme_altdetail)
				inserted_item.barony_altdetail = TRUE
				inserted_item.ducal_altdetail = FALSE
				if(!(inserted_item in GLOB.baronycolor))
					GLOB.baronycolor += inserted_item
				if(!inserted_item.ducal_primary && !inserted_item.ducal_detail && (inserted_item in GLOB.lordcolor))
					GLOB.lordcolor -= inserted_item
			else
				inserted_item.ducal_altdetail = FALSE
				inserted_item.barony_altdetail = FALSE
				if(!inserted_item.ducal_primary && !inserted_item.ducal_detail && (inserted_item in GLOB.lordcolor))
					GLOB.lordcolor -= inserted_item
				if(!inserted_item.barony_primary && !inserted_item.barony_detail && (inserted_item in GLOB.baronycolor))
					GLOB.baronycolor -= inserted_item
		
		inserted_item.update_icon()
		playsound(src, "bubbles", 50, 1)
		interact(usr)

	if(href_list["clear_primary"])
		if(!inserted)
			return
		var/obj/item/inserted_item = inserted
		// Remove primary color
		inserted.remove_atom_colour(FIXED_COLOUR_PRIORITY)
		inserted_item.ducal_primary = FALSE
		inserted_item.barony_primary = FALSE
		if(!inserted_item.ducal_detail && !inserted_item.ducal_altdetail && (inserted in GLOB.lordcolor))
			GLOB.lordcolor -= inserted
		if(!inserted_item.barony_detail && !inserted_item.barony_altdetail && (inserted in GLOB.baronycolor))
			GLOB.baronycolor -= inserted
		inserted_item.update_icon()
		playsound(src, "bubbles", 50, 1)
		interact(usr)

	if(href_list["clear_detail"])
		if(!inserted)
			return
		var/obj/item/inserted_item = inserted
		// Clear detail color
		if(inserted_item.detail_color)
			inserted_item.detail_color = "#FFFFFF"
			inserted_item.ducal_detail = FALSE
			inserted_item.barony_detail = FALSE
			if(!inserted_item.ducal_primary && !inserted_item.ducal_altdetail && (inserted_item in GLOB.lordcolor))
				GLOB.lordcolor -= inserted_item
			if(!inserted_item.barony_primary && !inserted_item.barony_altdetail && (inserted_item in GLOB.baronycolor))
				GLOB.baronycolor -= inserted_item
		inserted_item.update_icon()
		playsound(src, "bubbles", 50, 1)
		interact(usr)

	if(href_list["clear_altdetail"])
		if(!inserted)
			return
		var/obj/item/inserted_item = inserted
		// Clear altdetail color
		if(inserted_item.altdetail_color)
			inserted_item.altdetail_color = "#FFFFFF"
			inserted_item.ducal_altdetail = FALSE
			inserted_item.barony_altdetail = FALSE
			if(!inserted_item.ducal_primary && !inserted_item.ducal_detail && (inserted_item in GLOB.lordcolor))
				GLOB.lordcolor -= inserted_item
			if(!inserted_item.barony_primary && !inserted_item.barony_detail && (inserted_item in GLOB.baronycolor))
				GLOB.baronycolor -= inserted_item
		inserted_item.update_icon()
		playsound(src, "bubbles", 50, 1)
		interact(usr)

	if(href_list["clear"])
		if(!inserted)
			return
		var/obj/item/inserted_item = inserted
		// Remove primary color
		inserted.remove_atom_colour(FIXED_COLOUR_PRIORITY)
		// Clear detail color if available
		if(inserted_item.detail_color)
			inserted_item.detail_color = "#FFFFFF"
		// Clear altdetail color if available
		if(inserted_item.altdetail_color)
			inserted_item.altdetail_color = "#FFFFFF"
		inserted_item.update_icon()
		playsound(src, "bubbles", 50, 1)
		// Always eject after clearing
		inserted.forceMove(drop_location())
		inserted = null
		interact(usr)

	if(href_list["eject"])
		if(!inserted)
			return
		inserted.forceMove(drop_location())
		inserted = null
		interact(usr)

	if(href_list["select_tasset1"] || href_list["select_tasset2"])
		if(!inserted || !ishuman(usr))
			return
		var/obj/item/clothing/armor_item = inserted
		if(!istype(armor_item) || armor_item.armor_class != ARMOR_CLASS_HEAVY)
			return
		var/which = href_list["select_tasset1"] ? "tasset1" : "tasset2"
		if(HAS_TRAIT(usr, TRAIT_DYES))
			var/choice
			var/input_type = alert(usr, "Input Choice", "[which == "tasset1" ? "Tasset 1" : "Tasset 2"] Dye", "Color Wheel", "Color Preset")
			if(input_type != "Color Wheel")
				choice = input(usr, "Choose your dye:", "Dyes", null) as null|anything in used_colors
				if(!choice)
					return
				if(which == "tasset1")
					activecolor_detail = used_colors[choice]
				else
					activecolor_altdetail = used_colors[choice]
			else
				var/picked = sanitize_hexcolor(color_pick_sanitized(usr, "Choose your dye:", "Dyes", "#FFFFFF", 0.2, 1), 6, TRUE)
				if(picked == "#000000")
					picked = "#FFFFFF"
				if(which == "tasset1")
					activecolor_detail = picked
				else
					activecolor_altdetail = picked
		else
			var/choice = input(usr,"Choose your dye:","Dyes",null) as null|anything in GLOB.colorlist
			if(!choice)
				return
			if(which == "tasset1")
				activecolor_detail = GLOB.colorlist[choice]
			else
				activecolor_altdetail = GLOB.colorlist[choice]
		interact(usr)

	if(href_list["paint_tasset1"] || href_list["paint_tasset2"])
		if(!inserted || !ishuman(usr))
			return
		var/obj/item/clothing/armor_item = inserted
		if(!istype(armor_item) || armor_item.armor_class != ARMOR_CLASS_HEAVY)
			return
		var/mob/living/carbon/human/H = usr
		var/obj/item/bodypart/taur/taur = H.get_taur_tail()
		if(!taur?.taur_clothing_category || !taur.has_barding_tassets)
			return
		if(href_list["paint_tasset1"])
			taur.tasset1_color = activecolor_detail
		else
			taur.tasset2_color = activecolor_altdetail
		playsound(src, "bubbles", 50, 1)
		H.update_inv_armor()
		H.update_inv_shirt()
		interact(usr)

	if(href_list["clear_tasset1"] || href_list["clear_tasset2"])
		if(!inserted || !ishuman(usr))
			return
		var/obj/item/clothing/armor_item = inserted
		if(!istype(armor_item) || armor_item.armor_class != ARMOR_CLASS_HEAVY)
			return
		var/mob/living/carbon/human/H = usr
		var/obj/item/bodypart/taur/taur = H.get_taur_tail()
		if(!taur?.taur_clothing_category || !taur.has_barding_tassets)
			return
		if(href_list["clear_tasset1"])
			taur.tasset1_color = null
		else
			taur.tasset2_color = null
		playsound(src, "bubbles", 50, 1)
		H.update_inv_armor()
		H.update_inv_shirt()
		interact(usr)


// PAINTBRUSH

/obj/item/dye_brush
	icon = 'icons/roguetown/items/misc.dmi'
	name = "dye brush"
	desc = "A sizeable brush made of the finest mane-hairs. Thick dye adheres to it well."
	icon_state = "dbrush"
	w_class = WEIGHT_CLASS_SMALL
	dropshrink = 0.7
	grid_width = 32
	grid_height = 32

	var/dye = null

/obj/item/dye_brush/update_icon()
	if(dye)
		var/mutable_appearance/M = mutable_appearance('icons/roguetown/items/misc.dmi', "dbrush_colour")
		M.color = dye
		M.alpha = 150
		add_overlay(M)
	else
		cut_overlays()

/obj/item/dye_brush/examine(mob/user)
	. = ..()

	if(dye)
		. += span_notice("It is currently lathering <font color=[dye]>paint</font>.")
	else
		. += span_notice("Use in active hand to pick a paint.")

/obj/item/dye_brush/attack_self(mob/user)
	..()

	var/hexdye
	if(dye)
		to_chat(user, span_warning("[src] is already carrying <font color=[dye]>dye</font>. I need to wash it."))
		return

	hexdye = sanitize_hexcolor(color_pick_sanitized(usr, "Choose your dye:", "Dyes", null), 6, TRUE)
	if (hexdye == "#000000")
		return
	dye = hexdye
	update_icon()

/obj/item/dye_brush/attack_turf(turf/T, mob/living/user)
	if(!iswallturf(T))
		return
	if(!dye)
		to_chat(user, span_warning("[src] has no dye!"))
		return
	if(T.color)
		to_chat(user, span_warning("[T] is already painted by a <font color=[T.color]>dye</font>!"))
		return

	if(!do_after(user, 6 SECONDS, TRUE, T))
		return
	user.visible_message(span_notice("[user] finishes <font color=[dye]>painting</font> [T]."), \
		span_notice("I finish <font color=[dye]>painting</font> [T].")
	)
	playsound(loc,"sound/foley/scrubbing[pick(1,2)].ogg", 60, TRUE)
	T.color = dye

	..()

/obj/item/dye_brush/attack_obj(obj/O, mob/living/user)
	if(!isstructure(O))
		return
	if(!dye)
		to_chat(user, span_warning("[src] has no dye!"))
		return
	if(O.color)
		to_chat(user, span_warning("[O] is already painted by a <font color=[O.color]>dye</font>!"))
		return

	if(!do_after(user, 3 SECONDS, TRUE, O))
		return
	user.visible_message(span_notice("[user] finishes <font color=[dye]>painting</font> [O]."), \
		span_notice("I finish <font color=[dye]>painting</font> [O].")
	)
	playsound(loc,"sound/foley/scrubbing[pick(1,2)].ogg", 60, TRUE)
	O.color = dye

	..()

/obj/item/dye_brush/afterattack(atom/target, mob/living/user, proximity_flag, click_parameters)
	. = ..()
	if(!proximity_flag || !dye || !target.reagents)
		return
	if(!(target.reagents.flags & OPENCONTAINER))
		return

	var/has_water = FALSE
	for(var/datum/reagent/reagent in target.reagents.reagent_list)
		if(istype(reagent, /datum/reagent/water))
			has_water = TRUE
			break
	if(!has_water)
		return

	to_chat(user, span_notice("I start washing [src] in [target]."))
	if(!do_after(user, 1 SECONDS, TRUE, target))
		return
	dye = null
	update_icon()
	playsound(loc, pick('sound/foley/waterwash (1).ogg','sound/foley/waterwash (2).ogg'), 50, TRUE)
	user.visible_message(span_notice("[user] washes [src] in [target]."), span_notice("I wash [src] in [target]."))

/obj/item/dye_brush/wash_act(clean)
	if(!dye)
		return
	dye = null
	update_icon()

