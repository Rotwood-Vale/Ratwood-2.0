// BOUQUETS & FLOWER CROWNS

/obj/item/bouquet
	name = ""
	desc = ""
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = ""
	item_state = ""

	grid_width = 32
	grid_height = 64
	dropshrink = 0.9

/obj/item/bouquet/rosa
	name = "rosa bouquet"
	desc = "Affections bundled together in string."
	item_state = "bouquet_rosa"
	icon_state = "bouquet_rosa"

/obj/item/bouquet/rosa/alt
	icon = 'icons/roguetown/misc/domotan/misc.dmi'
	icon_state = "bouquet_rosa2"

/obj/item/bouquet/rosa/blue
	name = "azurosa bouquet"
	desc = "A lavish bouquet of azurosas, a surefire sign of wealth and lustrous appeal."
	icon = 'icons/roguetown/misc/domotan/misc.dmi'
	icon_state = "bouquet_bluerosa"

/obj/item/bouquet/azurosa
	name = "azurosa bouquet"
	desc = "Blue rosas bundled together in string. A rare and costly token of devotion."
	item_state = "bouquet_azurosa"
	icon_state = "bouquet_azurosa"

/obj/item/bouquet/salvia
	name = "salvia bouquet"
	desc = ""
	item_state = "bouquet_salvia"
	icon_state = "bouquet_salvia"

/obj/item/bouquet/matricaria
	name = "matricaria bouquet"
	desc = ""
	item_state = "bouquet_matricaria"
	icon_state = "bouquet_matricaria"

/obj/item/bouquet/calendula
	name = "calendula bouquet"
	desc = ""
	item_state = "bouquet_calendula"
	icon_state = "bouquet_calendula"

/obj/item/flowercrown
	name = ""
	desc = ""
	icon = 'icons/roguetown/clothing/head.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/onmob/head_items.dmi'
	alternate_worn_layer  = 8.9 //On top of helmet
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK
	body_parts_covered = null
	icon_state = ""
	item_state = ""
	experimental_inhand = FALSE
	dropshrink = 0.9

	grid_width = 64
	grid_height = 32

/obj/item/flowercrown/rosa
	name = "crown of rosa"
	desc = ""
	item_state = "rosa_crown"
	icon_state = "rosa_crown"

/obj/item/flowercrown/matricaria
	name = "crown of matricaria"
	item_state = "matricaria_crown"
	icon_state = "matricaria_crown"

/obj/item/flowercrown/calendula
	name = "crown of calendula"
	item_state = "calendula_crown"
	icon_state = "calendula_crown"

/obj/item/flowercrown/manabloom
	name = "crown of manabloom"
	desc = "A crown formed of manabloom flowers. Often worn by those who find themselves in need of a \
	deeper attunement to the arcyne; a favourite of young apprentices and faltering old masters both."
	item_state = "manabloom_crown"
	icon_state = "manabloom_crown"

/obj/item/flowercrown/salvia
	name = "crown of salvia"
	item_state = "salvia_crown"
	icon_state = "salvia_crown"

/obj/item/flowercrown/azurosa
	name = "crown of azurosa"
	item_state = "azurosa_crown"
	icon_state = "azurosa_crown"

/obj/item/flowercrown/azalea_blue
	name = "crown of blue azalea"
	item_state = "azalea_blue_crown"
	icon_state = "azalea_blue_crown"

/obj/item/flowercrown/azalea_pink
	name = "crown of pink azalea"
	item_state = "azalea_pink_crown"
	icon_state = "azalea_pink_crown"

/obj/item/flowercrown/azalea_mixed
	name = "crown of azaleas"
	desc = "A crown woven from blue and pink azaleas."
	item_state = "azalea_mixed_crown"
	icon_state = "azalea_mixed_crown"

/obj/item/flowercrown/rosa/thorns
	name = "crown of rosas with thorns"
	desc = "Beauty is pain, Suffering is beautiful."
	item_state = "rosecirclet"
	icon_state = "rosecirclet"

/obj/item/flowercrown/rosa/thorns/pickup(mob/living/user)
	. = ..()
	to_chat(user, span_warning ("The thorns prick me, but it feels good."))
	user.adjustBruteLoss(4)

/obj/item/flowercrown/rosa/dyecrown
	name = "crown of flowers"
	desc = "A simple crown of flowers, they seem to be easily dyed."
	item_state = "flower"
	icon_state = "flower"
	color = "#FFFFFF"
	detail_color = "#ffffff"
	detail_tag = "_detail"

/obj/item/flowercrown/rosa/dyecrown/update_icon()
	cut_overlays()
	if(get_detail_tag())
		var/mutable_appearance/pic = mutable_appearance(icon, "[icon_state][detail_tag]")
		pic.appearance_flags = RESET_COLOR
		if(get_detail_color())
			pic.color = get_detail_color()
		add_overlay(pic)
