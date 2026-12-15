
// REAL hoods

/obj/item/clothing/head/roguetown/roguehood
	name = "hood"
	desc = ""
	color = CLOTHING_BROWN
	icon_state = "basichood"
	item_state = "basichood"
	icon = 'icons/roguetown/clothing/head.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/onmob/head.dmi' //Overrides slot icon behavior
	alternate_worn_layer  = 8.9 //On top of helmet
	body_parts_covered = NECK|HAIR|EARS|HEAD
	flags_inv = HIDEEARS|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK
	sleevetype = null
	sleeved = null
	dynamic_hair_suffix = ""
	edelay_type = 1
	adjustable = CAN_CADJUST
	toggle_icon_state = TRUE
	max_integrity = 100
	sewrepair = TRUE
	block2add = FOV_BEHIND
	salvage_result = /obj/item/natural/hide/cured
	salvage_amount = 1
	armor = ARMOR_CLOTHING
	nudist_approved = TRUE
	cold_protection = HEAD
	min_cold_protection_temperature = BODYTEMP_COLD_LEVEL_ONE_MAX
	heat_protection = HEAD
	max_heat_protection_temperature = BODYTEMP_HEAT_LEVEL_ONE_MAX

/obj/item/clothing/head/roguetown/roguehood/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/adjustable_clothing, list(/datum/clothing_adjust_state/pulled_down), 'sound/foley/equip/cloak (3).ogg', UPD_HEAD|UPD_MASK)	//Standard hood

/obj/item/clothing/head/roguetown/roguehood/MiddleClick(mob/user)
	..()
	if(ishuman(user))
		user.update_inv_wear_mask()

/obj/item/clothing/head/roguetown/roguehood/AltRightClick(mob/user)
	. = ..()
	if(. || loc != user)
		return
	overarmor = !overarmor
	to_chat(user, span_info("I wear \the [src] [overarmor ? "under" : "over"] my hair."))
	if(overarmor)
		alternate_worn_layer = HOOD_LAYER //Below Hair Layer
	else
		alternate_worn_layer = BACK_LAYER //Above Hair Layer
	user.update_inv_wear_mask()
	user.update_inv_head()

/obj/item/clothing/head/roguetown/roguehood/red
	color = CLOTHING_RED

/obj/item/clothing/head/roguetown/roguehood/bogman
	name = "bogman's hood"
	desc = "A head's best friend, worn and proven by aeon's grip, its once-vibrant colors long worn out after its former owner deserted their post."
	color = "#7a8138"

/obj/item/clothing/head/roguetown/roguehood/bogman/black
	color = CLOTHING_BLACK

/obj/item/clothing/head/roguetown/roguehood/bogman/brown
	color = "#997C4F"

/obj/item/clothing/head/roguetown/roguehood/black
	color = CLOTHING_BLACK

/obj/item/clothing/head/roguetown/roguehood/darkgreen
	color = "#264d26"

/obj/item/clothing/head/roguetown/roguehood/random/Initialize(mapload)
	color = pick("#544236", "#435436", "#543836", "#79763f")
	return ..()

/obj/item/clothing/head/roguetown/roguehood/mage/Initialize(mapload)
	color = pick("#4756d8", "#759259", "#bf6f39", "#c1b144", "#b8252c")
	return ..()

/obj/item/clothing/head/roguetown/roguehood/reinforced
	name = "reinforced hood"
	armor = ARMOR_LEATHER
	max_integrity = 120//+20 over base. -30 from previous value.
	blocksound = SOFTHIT
	nudist_approved = FALSE // armored
	cold_protection = HEAD
	min_cold_protection_temperature = 50
	heat_protection = null
	max_heat_protection_temperature = BODYTEMP_NORMAL_MAX

/obj/item/clothing/head/roguetown/roguehood/shalal
	name = "keffiyeh"
	desc = "A protective covering worn by those native to the desert."
	color = "#b8252c"
	icon_state = "shalal"
	item_state = "shalal"
	flags_inv = HIDEHAIR|HIDEFACIALHAIR|HIDEFACE
	icon = 'icons/roguetown/clothing/head.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/onmob/head.dmi' //Overrides slot icon behavior
	alternate_worn_layer  = 8.9 //On top of helmet
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK
	dynamic_hair_suffix = ""
	edelay_type = 1
	adjustable = CAN_CADJUST
	toggle_icon_state = TRUE
	blocksound = SOFTHIT
	mask_override = TRUE
	overarmor = FALSE
	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1
	nudist_approved = TRUE
	cold_protection = null
	min_cold_protection_temperature = BODYTEMP_NORMAL_MIN
	heat_protection = HEAD
	max_heat_protection_temperature = 600

/obj/item/clothing/head/roguetown/roguehood/shalal/black
	color = CLOTHING_BLACK

/obj/item/clothing/head/roguetown/roguehood/shalal/purple
	color = CLOTHING_PURPLE

/obj/item/clothing/head/roguetown/roguehood/shalal/hijab
	name = "hijab"
	desc = "Flowing like blood from a wound, this tithe of cloth-and-silk spills out to the shoulders. It carries the telltale mark of Naledian stitcheries."
	item_state = "hijab"
	icon_state = "deserthood"
	flags_inv = HIDEEARS|HIDEHAIR	//Does not hide face.
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK|ITEM_SLOT_NECK
	block2add = null

/obj/item/clothing/head/roguetown/roguehood/shalal/hijab/zyb
	name = "padded headscarf"
	desc = "A common sight amongst those travelling the long desert routes, it offers protection from the heat and a modicum of it against the beasts that prowl its more comfortable nites."
	max_integrity = 100
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK|ITEM_SLOT_NECK
	armor = ARMOR_LEATHER //basically the same as a warscholar hood
	item_state = "hijab"
	icon_state = "deserthood"
	naledicolor = TRUE
	nudist_approved = FALSE // armored

/obj/item/clothing/head/roguetown/roguehood/shalal/heavyhood
	name = "heavy hood"
	desc = "This thick lump of burlap completely shrouds your head, protecting it from harsh weather and nosey protagonists alike."
	color = CLOTHING_BROWN
	body_parts_covered = HEAD|HAIR|EARS|NECK
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK|ITEM_SLOT_NECK
	item_state = "heavyhood"
	icon_state = "heavyhood"
	nudist_approved = TRUE
	cold_protection = HEAD
	min_cold_protection_temperature = 50
	heat_protection = null
	max_heat_protection_temperature = BODYTEMP_NORMAL_MAX

/obj/item/clothing/head/roguetown/roguehood/shalal/heavyhood/blue
	color = CLOTHING_BLUE

/obj/item/clothing/head/roguetown/roguehood/shalal/hijab/yoruku
	name = "shadowed hood"
	desc = "It sits just so, obscuring the face just enough to spoil recognition."
	color = CLOTHING_BLACK
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK|ITEM_SLOT_NECK

/obj/item/clothing/head/roguetown/roguehood/poacher
	name = "weathered warden's hood"
	desc = "A leather hood, sewn larger than usual to accommodate a helmet. There's dried blood on its broken left antler. The price for true freedom, paid with someone else's life."
	color = null
	icon_state = "poacherhood"
	item_state = "poacherhood"
	icon = 'icons/roguetown/clothing/special/warden.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/special/onmob/warden64.dmi'
	worn_x_dimension = 64
	worn_y_dimension = 64
	bloody_icon = 'icons/effects/blood64.dmi'
	body_parts_covered = NECK
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK
	dynamic_hair_suffix = ""
	edelay_type = 1
	adjustable = CAN_CADJUST
	toggle_icon_state = TRUE
	max_integrity = 200

	name = "weathered warden's hood"
	desc = "A leather hood, sewn larger than usual to accommodate a helmet. There's some dried blood on its broken left antler. The price for true freedom, paid with someone else's life."
	icon_state = "poacherhood"
	item_state = "poacherhood"
	icon = 'icons/roguetown/clothing/special/warden.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/special/onmob/warden64.dmi'

// Holy Hoods

/obj/item/clothing/head/roguetown/roguehood/astrata
	name = "sun hood"
	desc = "A hood worn by those who favor Astrata. Praise the firstborn sun!"
	color = null
	icon_state = "astratahood"
	item_state = "astratahood"
	icon = 'icons/roguetown/clothing/head.dmi'
	body_parts_covered = NECK
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK
	dynamic_hair_suffix = ""
	edelay_type = 1
	adjustable = CAN_CADJUST
	toggle_icon_state = TRUE
	max_integrity = 100
	resistance_flags = FIRE_PROOF
	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1

/obj/item/clothing/head/roguetown/roguehood/astrata/stonekeep
	name = "sunwrought visage"
	desc = "A ceremonial hood that billows around a golden mask, stylized in tribute to Astrata's divine radiance. It \
	is traditionally worn by devoted Acolytes and Priests, though it isn't uncommon to be seen worn by others who \
	revere the sun above all else."
	color = null
	armor = ARMOR_MAILLE
	icon_state = "astratahoodmasked"
	item_state = "astratahoodmasked"
	adjustable = CAN_CADJUST
	toggle_icon_state = TRUE
	max_integrity = 180
	worn_x_dimension = 64
	worn_y_dimension = 64
	mob_overlay_icon = 'icons/roguetown/clothing/onmob/64x64/head.dmi' //Uses the new 'greatplume + orle' system. If this glitches out, I made sure to include a fully-prepared 32x32 version - with details - in head.dmi.
	bloody_icon = 'icons/effects/blood64.dmi'

/obj/item/clothing/head/roguetown/roguehood/abyssor
	name = "depths hood"
	desc = "A hood worn by the followers of Abyssor, with a unique, coral-shaped mask. How do they even see out of this?"
	color = null
	icon_state = "abyssorhood"
	item_state = "abyssorhood"
	icon = 'icons/roguetown/clothing/head.dmi'
	body_parts_covered = NECK
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK
	dynamic_hair_suffix = ""
	edelay_type = 1
	adjustable = CAN_CADJUST
	toggle_icon_state = TRUE
	max_integrity = 100
	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1

/obj/item/clothing/head/roguetown/roguehood/ravoxgorget
	name = "ravox's tabard gorget"
	color = null
	icon_state = "ravoxgorget"
	item_state = "ravoxgorget"
	body_parts_covered = NECK
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK
	flags_inv = HIDENECK
	dynamic_hair_suffix = ""
	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1
	block2add = null

//............... Feldshers Hood ............... //
/obj/item/clothing/head/roguetown/roguehood/feld
	name = "feldsher's hood"
	desc = "My cure is most effective."
	icon_state = "feldhood"
	item_state = "feldhood"
	body_parts_covered = HEAD|EARS|NOSE
	color = null
	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1

//............... Physicians Hood ............... //
/obj/item/clothing/head/roguetown/roguehood/phys
	name = "physicker's hood"
	desc = "My cure is mostly effective."
	icon_state = "surghood"
	item_state = "surghood"
	body_parts_covered = HEAD|EARS|NOSE
	color = null
	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1

//Agnostic variants for use in the loadout.

/obj/item/clothing/head/roguetown/roguehood/shroudscarlet
	name = "scarlet shroud"
	desc = "A billowing hood, carrying the aroma of granulated rosas."
	icon_state = "feldhood"
	item_state = "feldhood"
	body_parts_covered = HEAD|EARS|NOSE
	color = null
	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1

/obj/item/clothing/head/roguetown/roguehood/shroudblack
	name = "black shroud"
	desc = "A billowing hood, carrying the aroma of smoldering charcoal."
	icon_state = "surghood"
	item_state = "surghood"
	body_parts_covered = HEAD|EARS|NOSE
	color = null
	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1

/obj/item/clothing/head/roguetown/roguehood/shroudwhite
	name = "white shroud"
	desc = "A billowing hood, carrying the aroma of snow."
	icon_state = "whitehood"
	item_state = "whitehood"
	body_parts_covered = HEAD|EARS|NOSE
	color = null
	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1

//Psydonite hoods.

/obj/item/clothing/head/roguetown/roguehood/psydon
	name = "psydonian hood"
	desc = "A hood worn by Psydon's disciples, oft-worn in conjunction with its matching tabard. Made with spell-laced fabric to provide some protection."
	icon_state = "psydonhood"
	item_state = "psydonhood"
	color = null
	blocksound = SOFTHIT
	break_sound = 'sound/foley/cloth_rip.ogg'
	drop_sound = 'sound/foley/dropsound/cloth_drop.ogg'
	body_parts_covered = NECK | HEAD | HAIR
	flags_inv = HIDEEARS|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR|HIDESNOUT
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK
	armor = ARMOR_LEATHER
	dynamic_hair_suffix = ""
	edelay_type = 1
	adjustable = CAN_CADJUST
	toggle_icon_state = TRUE
	max_integrity = 200
	nudist_approved = FALSE // armored

/obj/item/clothing/head/roguetown/roguehood/psydon/confessor
	name = "confessional hood"
	desc = "A loose-fitting piece of leatherwear that can be tightened on the move. Keeps rain, blood, and the tears of the sullied away."
	icon_state = "confessorhood"
	item_state = "confessorhood"
	color = null
	body_parts_covered = NECK | HEAD | HAIR
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK
	flags_inv = HIDEEARS|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR
	armor = ARMOR_LEATHER
	dynamic_hair_suffix = ""
	edelay_type = 1
	adjustable = CAN_CADJUST
	toggle_icon_state = TRUE
	max_integrity = 200
	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1
	resistance_flags = FIRE_PROOF

/obj/item/clothing/head/roguetown/roguehood/hierophant
	name = "hierophant's pashmina"
	desc = "A thick hood that covers one's entire head, should they desire, or merely acts as a scarf otherwise. Made with spell-laced fabric to provide some protection against daemons and mortals alike."
	max_integrity = 100
	armor = ARMOR_LEATHER
	icon_state = "deserthood"
	item_state = "deserthood"
	naledicolor = TRUE
	nudist_approved = FALSE // armored
	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1

/obj/item/clothing/head/roguetown/roguehood/pontifex
	name = "pontifex's pashmina"
	desc = "A slim hood with thin, yet dense fabric. Stretchy and malleable, allowing for full flexibility and mobility. Made with spell-laced fabric to provide some protection against daemons and mortals alike."
	max_integrity = 100
	armor = ARMOR_LEATHER
	icon_state = "monkhood"
	item_state = "monkhood"
	naledicolor = TRUE
	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1
	nudist_approved = FALSE // armored

/obj/item/clothing/head/roguetown/roguehood/sojourner
	name = "sojourner's shroud"
	desc = "A traditional garment, carried by those who survived the lonesome pilgrimage through Naledi's cursed dunes. \
	Like a helmet, it will ward off killing blows; but unlike a helmet, it will keep the mistakes out of your incantations. </br>\
	'..We had our tests; we had our places of sin and vice. We were to look out for brother and sister, arm-in-arm, to ensure none of us fell. \
	And yet we all did. We all allowed that to become what is. \
	The daemons that roam our streets, that snatch our children from our bed, that eat our wives and break our husbands. \
	They are us, our own creations and perversions. They are humanity as humanity sees itself, made manifest through our own twisted arcyne magicks..'"
	icon_state = "surghood"
	item_state = "surghood"
	color = "#a88d8d"
	resistance_flags = FIRE_PROOF
	armor = ARMOR_LEATHER //Higher-tier protection for pugilist-centric classes. Fits the 'glass cannon' style, and prevents instant death through a glancing headshot on the intended archetype.
	blade_dulling = DULLING_BASHCHOP
	body_parts_covered = HEAD|HAIR|EARS
	max_integrity = ARMOR_INT_SIDE_STEEL //High leather-tier protection and critical resistances, steel-tier integrity. Integrity boost encourages hand-to-hand parrying. Weaker than the Psydonic Thorns.
	blocksound = SOFTHIT
	nudist_approved = FALSE // armored

/obj/item/clothing/head/roguetown/roguehood/bishop
	name = "bishop hood"
	desc = ""
	color = null
	icon_state = "bishop_hood"
	item_state = "bishop_hood"
	icon = 'modular_twilight_axis/icons/roguetown/clothing/head.dmi'
	mob_overlay_icon = 'modular_twilight_axis/icons/roguetown/clothing/onmob/head.dmi'
	body_parts_covered = NECK
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK
	dynamic_hair_suffix = ""
	edelay_type = 1
	adjustable = CAN_CADJUST
	toggle_icon_state = TRUE
	max_integrity = 180
	resistance_flags = FIRE_PROOF
	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1

/obj/item/clothing/head/roguetown/roguehood/bishop/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/cursed_item, TRAIT_CHOSEN, "VISAGE")

/obj/item/clothing/head/roguetown/roguehood/burgerhood
	name = "noble hood"
	desc = "A silk hood that shows its owner's high status. At the very least, it looks passable."
	color = null
	icon_state = "burgerhood"
	item_state = "burgerhood"
	icon = 'modular_twilight_axis/icons/clothing/kazengun_n_burger.dmi'
	mob_overlay_icon = 'modular_twilight_axis/icons/clothing/onmob/kazengun_n_burger.dmi'
	body_parts_covered = NECK
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK
	detail_tag = "_detail"
	dynamic_hair_suffix = ""
	edelay_type = 1
	adjustable = CAN_CADJUST
	color = "#de5013"
	detail_color = "#e3ab12"
	toggle_icon_state = TRUE
	max_integrity = 180
	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1

/obj/item/clothing/head/roguetown/roguehood/eorahood
	name = "opera hood"
	desc = "An opera mask worn by the faithful of Eora, usually during their rituals. Comes with a hood that can be pulled up for warmth."
	color = null
	icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/head.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/onmob/64x64/head.dmi'
	icon_state = "eorahood"
	bloody_icon = 'icons/effects/blood64.dmi'
	bloody_icon_state = "helmetblood"
	worn_x_dimension = 64
	worn_y_dimension = 64
	resistance_flags = FIRE_PROOF
	dynamic_hair_suffix = ""
	edelay_type = 1
	adjustable = CAN_CADJUST
	toggle_icon_state = TRUE
	max_integrity = 180
	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1

/obj/item/clothing/head/roguetown/roguehood/ravox
	name = "ravox hood"
	desc = "A hood of those devoted to upholding Justicar's will. Justice might be blind but not it's servants."
	color = null
	icon_state = "ravoxhood"
	item_state = "ravoxhood"
	icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/head.dmi'
	body_parts_covered = NECK
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK
	flags_inv = HIDEEARS|HIDEHAIR|HIDEFACIALHAIR
	block2add = null
	dynamic_hair_suffix = ""
	edelay_type = 1
	adjustable = CAN_CADJUST
	toggle_icon_state = TRUE
	max_integrity = 180
	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1
	mob_overlay_icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/onmob/head.dmi'

/obj/item/clothing/head/roguetown/roguehood/see
	name = "see hood"
	desc = "A hood of those devoted to upholding the Ten in their dae to dae duties."
	color = null
	icon_state = "undividedhood"
	item_state = "undividedhood"
	icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/head.dmi'
	body_parts_covered = NECK
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK
	flags_inv = HIDEEARS|HIDEHAIR|HIDEFACIALHAIR
	block2add = null
	dynamic_hair_suffix = ""
	edelay_type = 1
	adjustable = CAN_CADJUST
	toggle_icon_state = TRUE
	max_integrity = 180
	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1
	mob_overlay_icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/onmob/head.dmi'
