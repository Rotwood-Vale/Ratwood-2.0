/obj/item/clothing/neck/roguetown
	name = "necklace"
	desc = ""
	icon = 'icons/roguetown/clothing/neck.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/onmob/neck.dmi'
	bloody_icon_state = "bodyblood"
	experimental_inhand = FALSE
	alternate_worn_layer = NECK_LAYER
	sewrepair = FALSE //most neck items are necklaces or armor
	var/overarmor

/obj/item/clothing/neck/roguetown/examine(mob/user)
	. = ..()
	if(bell)
		. += span_info("It has a <a href='?src=[REF(src)];removebell=1'>bell</a> attached.")
	if(is_snoutable())
		. += span_notice("Alt+RMB makes room for a snout.")

/obj/item/clothing/neck/roguetown/Topic(href, href_list)
	..()

	if(!usr)
		return

	if(href_list["removebell"])
		remove_bell(usr)

/obj/item/clothing/neck/roguetown/proc/remove_bell(mob/user)
	if(!bell)
		return
	if(!Adjacent(user))
		to_chat(user, span_warning("As much as I'd love to snatch that bell, I'm not close enough."))
		return
	for(var/obj/item/catbell/bell in src)
		user.put_in_hands(bell)
		break
	bell = FALSE
	bellsound = FALSE
	qdel(src.GetComponent(/datum/component/squeak))
	to_chat(user, span_info("I remove the bell from [src]."))

/obj/item/clothing/neck/roguetown/attackby(obj/item/I, mob/user)
	if(istype(I, /obj/item/catbell))
		var/obj/item/catbell/bell = I
		if(src.bellsound || src.bell) //Already has a bell, can't attach another one.
			to_chat(user, span_info("[src] already has a bell attached!"))
			return
		to_chat(user, span_info("I attach \the [bell] to [src]."))
		src.bell = TRUE
		src.bellsound = TRUE
		src.AddComponent(/datum/component/squeak, bell.jingle_sounds, 50, 100, 1)
		I.forceMove(src)
	..()

/obj/item/clothing/neck/roguetown/MiddleClick(mob/user, params)
	. = ..()
	overarmor = !overarmor
	to_chat(user, span_info("I [overarmor ? "wear \the [src] over my armor" : "wear \the [src] under my armor"]."))
	if(overarmor)
		alternate_worn_layer = NECK_LAYER
	else
		alternate_worn_layer = UNDER_ARMOR_LAYER
	user.update_inv_neck()
	user.update_inv_cloak()
	user.update_inv_armor()
	user.update_inv_shirt()

//unlike the masks, these cuts open up, so the wearer's snout shows through
/obj/item/clothing/neck/roguetown/on_snout_toggled()
	if(snouting)
		flags_inv &= ~HIDESNOUT
	else
		flags_inv |= (initial(flags_inv) & HIDESNOUT)
	persist_inv_flags(HIDESNOUT)

/obj/item/clothing/neck/roguetown/AltRightClick(mob/user)
	if(!istype(loc, /mob/living/carbon))
		return
	if(!toggle_snout())
		return
	to_chat(user, span_info("I [snouting ? "make space for my snout in \the [src]" : "wear \the [src] tighter"]."))
	user.update_inv_neck()
	user.update_inv_cloak()
	user.update_inv_armor()
	user.update_inv_shirt()

/obj/item/clothing/neck/roguetown/coif
	name = "coif"
	desc = "Cheap and easy to make. It's better than leaving your neck exposed."
	icon_state = "coif"
	item_state = "coif"
	color = CLOTHING_BROWN
	flags_inv = HIDEHAIR
	slot_flags = ITEM_SLOT_NECK|ITEM_SLOT_HEAD
	blocksound = SOFTHIT
	body_parts_covered = NECK|HAIR|EARS|HEAD
	armor = ARMOR_PADDED
	max_integrity = ARMOR_INT_CHEST_LIGHT_BASE
	toggle_icon_state = TRUE
	sewrepair = TRUE
	cold_protection = HEAD
	min_cold_protection_temperature = BODYTEMP_COLD_LEVEL_ONE_MAX
	adjust_states = /datum/clothing_adjust_state/pulled_down	//Soundless coif

/obj/item/clothing/neck/roguetown/coif/padded
	name = "padded coif"
	desc = "A cheap and simple gambeson coif meant to be worn on its own or under a helmet. It's better than nothing."
	icon_state = "ccoif"
	item_state = "ccoif"
	color = "#ad977d"
	body_parts_covered = NECK|HAIR|EARS|HEAD
	armor = ARMOR_PADDED //gambeson for head
	max_integrity = ARMOR_INT_CHEST_LIGHT_MEDIUM
	resistance_flags = FIRE_PROOF

/obj/item/clothing/neck/roguetown/coif/padded/ComponentInitialize()
	AddComponent(/datum/component/armour_filtering/positive, TRAIT_FENCERDEXTERITY)
	AddComponent(/datum/component/armour_filtering/positive, TRAIT_MAGEDEXTERITY)

/obj/item/clothing/neck/roguetown/coif/heavypadding
	name = "heavy padded coif"
	desc = "A heavier padded coif meant to be worn on its own or under a helmet. Layered properly, it can last through even the busiest of daes."
	icon_state = "fullpadded"
	item_state = "fullpadded"
	color = "#976E6B"
	flags_inv = HIDEEARS|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR|HIDESNOUT
	slot_flags = ITEM_SLOT_NECK|ITEM_SLOT_HEAD
	body_parts_covered = NECK|HAIR|EARS|HEAD|MOUTH
	armor = ARMOR_PADDED //full padded gambeson basically
	max_integrity = ARMOR_INT_CHEST_LIGHT_MASTER
	resistance_flags = FIRE_PROOF
	adjust_states = list(
		/datum/clothing_adjust_state/padded_coif_lowered,
		/datum/clothing_adjust_state/padded_coif_neck,
	)

/obj/item/clothing/neck/roguetown/coif/heavypadding/ComponentInitialize()
	return

/datum/clothing_adjust_state/padded_coif_lowered
	coverage = NECK|HAIR|EARS|HEAD
	flags_inv = HIDEHAIR
	icon_state = "fullpadded_down"

/datum/clothing_adjust_state/padded_coif_neck
	coverage = NECK
	icon_state = "fullpadded_neck"

/obj/item/clothing/neck/roguetown/coif/ComponentInitialize()
	AddComponent(/datum/component/armour_filtering/positive, TRAIT_FENCERDEXTERITY)
	AddComponent(/datum/component/armour_filtering/positive, TRAIT_MAGEDEXTERITY)

/obj/item/clothing/neck/roguetown/leather
	name = "hardened leather gorget"
	desc = "Sturdy. Durable. Will protect your neck from some good lumbering."
	icon_state = "lgorget"
	slot_flags = ITEM_SLOT_NECK
	blocksound = SOFTHIT
	body_parts_covered = NECK
	body_parts_inherent = NECK
	armor = ARMOR_LEATHER
	sewrepair = TRUE
	sellprice = 10
	max_integrity = ARMOR_INT_SIDE_HARDLEATHER
	salvage_result = /obj/item/natural/hide/cured
	salvage_amount = 1
	resistance_flags = FIRE_PROOF

/obj/item/clothing/neck/roguetown/chaincoif
	name = "chain coif"
	desc = "Offers superior coverage to a simple gorget, though it sacrifices some protection in return."
	icon_state = "chaincoif"
	item_state = "chaincoif"
	drop_sound = 'sound/foley/dropsound/chain_drop.ogg'
	pickup_sound = 'sound/foley/equip/equip_armor_chain.ogg'
	equip_sound = 'sound/foley/equip/equip_armor_chain.ogg'
	flags_inv = HIDEHAIR
	armor = ARMOR_MAILLE
	max_integrity = ARMOR_INT_SIDE_STEEL
	resistance_flags = FIRE_PROOF
	slot_flags = ITEM_SLOT_NECK|ITEM_SLOT_HEAD
	body_parts_covered = NECK|HAIR|EARS|HEAD
	toggle_icon_state = TRUE
	blocksound = CHAINHIT
	anvilrepair = /datum/skill/craft/armorsmithing
	smeltresult = /obj/item/ingot/steel
	adjust_states = /datum/clothing_adjust_state/pulled_down	//Chain coif.
	adjust_sound = 'sound/foley/equip/chain_equip.ogg'

/obj/item/clothing/neck/roguetown/chaincoif/ComponentInitialize()
	AddComponent(/datum/component/armour_filtering/negative, TRAIT_FENCERDEXTERITY)
	AddComponent(/datum/component/armour_filtering/negative, TRAIT_MAGEDEXTERITY)

/obj/item/clothing/neck/roguetown/chaincoif/ancient
	name = "ancient coif"
	desc = "Polished gilbranze rings, linked together to form a billowing hood. Let it not be a crown of thorns that saves this dying world, but a crown of ambition; of fettered metal and stained bone, rejuvenated by Zizo's will to herald Her greatest works yet."
	icon_state = "achaincoif"
	smeltresult = /obj/item/ingot/aaslag
	chunkcolor = "#532e25"
	material_category = ARMOR_MAT_CHAINMAIL

/obj/item/clothing/neck/roguetown/chaincoif/ancient/decrepit
	name = "decrepit coif"
	desc = "Frayed bronze rings, linked together to form a billowing hood. Shrapnel peppers the linkage; arrowheads and speartips, brought along from a battlefield who's history - and legionnaires - have been lost to tyme."
	max_integrity = ARMOR_INT_SIDE_DECREPIT
	color = "#bb9696"
	anvilrepair = null

/obj/item/clothing/neck/roguetown/chaincoif/chainmantle
	name = "chain mantle"
	desc = "A thicker and more durable piece of neck protection that also covers the mouth when pulled up."
	icon_state = "chainmantle"
	armor = ARMOR_MAILLE
	body_parts_covered = NECK|MOUTH
	slot_flags = ITEM_SLOT_NECK
	flags_inv = HIDEFACE|HIDEFACIALHAIR|HIDESNOUT
	dropshrink = 0.8
	adjust_states = /datum/clothing_adjust_state/pulled_down	//Chain coif.
	adjust_sound = 'sound/foley/equip/equip_armor_chain.ogg'

/obj/item/clothing/neck/roguetown/chaincoif/chainmantle/ComponentInitialize()
	AddComponent(/datum/component/armour_filtering/negative, TRAIT_FENCERDEXTERITY)
	AddComponent(/datum/component/armour_filtering/negative, TRAIT_MAGEDEXTERITY)

/obj/item/clothing/neck/roguetown/chaincoif/iron
	name = "iron chain coif"
	desc = "A coif of meticulously crafted iron rings. It isn't steel, but metal is metal, and it might just save your life."
	icon_state = "ichaincoif"
	smeltresult = /obj/item/ingot/iron
	max_integrity = ARMOR_INT_SIDE_IRON
	adjust_states = /datum/clothing_adjust_state/pulled_down
	adjust_sound = 'sound/foley/equip/chain_equip.ogg'

/obj/item/clothing/neck/roguetown/chaincoif/iron/full
	name = "full iron chain coif"
	icon_state = "ifullchaincoif"
	flags_inv = HIDEEARS|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR|HIDESNOUT
	resistance_flags = FIRE_PROOF
	body_parts_covered = NECK|MOUTH|NOSE|HAIR|EARS|HEAD
	smeltresult = /obj/item/ingot/iron
	adjust_states = list(
		/datum/clothing_adjust_state/iron_full_coif_lowered,
		/datum/clothing_adjust_state/iron_full_coif_neck,
	)
	adjust_sound = 'sound/foley/equip/chain_equip.ogg'

/obj/item/clothing/neck/roguetown/chaincoif/iron/ComponentInitialize()
	AddComponent(/datum/component/armour_filtering/negative, TRAIT_FENCERDEXTERITY)

/obj/item/clothing/neck/roguetown/chaincoif/iron/full/ComponentInitialize()
	AddComponent(/datum/component/armour_filtering/negative, TRAIT_FENCERDEXTERITY)

/datum/clothing_adjust_state/iron_full_coif_lowered
	coverage = NECK|HAIR|EARS|HEAD
	flags_inv = HIDEEARS|HIDEHAIR
	icon_state = "ichaincoif"

/datum/clothing_adjust_state/iron_full_coif_neck
	coverage = NECK
	icon_state = "ichaincoif_t"

/obj/item/clothing/neck/roguetown/gorget/aventail/iron
	name = "iron aventail"
	desc = "A thick garment of iron maille and padding, traditionally attached to bascinets. It's burdensome on the shoulders of those who aren't properly \
	trained to wear knightly garments."
	icon_state = "iaventailbase"
	body_parts_covered = NECK|MOUTH
	slot_flags = ITEM_SLOT_NECK
	max_integrity = ARMOR_INT_SIDE_IRON + ARMOR_INT_SIDE_COVERAGE_BONUS
	flags_inv = HIDEFACE|HIDEFACIALHAIR|HIDESNOUT
	armor_class = ARMOR_CLASS_MEDIUM

/obj/item/clothing/neck/roguetown/gorget/aventail/iron/ComponentInitialize()
	AddComponent(/datum/component/armour_filtering/negative, TRAIT_FENCERDEXTERITY)
	AddComponent(/datum/component/armour_filtering/negative, TRAIT_MAGEDEXTERITY)

/obj/item/clothing/neck/roguetown/chaincoif/bronze
	name = "bronze chain coif"
	desc = "A maille-hood, fashioned from interlinked bronze rings. As preached by the Pantheon, these maille-hoods were originally made in mimicry of what was worn by the earliest priests."
	icon_state = "bchaincoif"
	anvilrepair = /datum/skill/craft/armorsmithing
	smeltresult = /obj/item/ingot/bronze
	max_integrity = ARMOR_INT_SIDE_BRONZE
	armor = ARMOR_BRONZE

/obj/item/clothing/neck/roguetown/chaincoif/full
	name = "full chain coif"
	icon_state = "fchaincoif"
	flags_inv = HIDEEARS|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR|HIDESNOUT
	resistance_flags = FIRE_PROOF
	body_parts_covered = NECK|MOUTH|NOSE|HAIR|EARS|HEAD
	adjust_states = list(
		/datum/clothing_adjust_state/full_coif_lowered,
		/datum/clothing_adjust_state/full_coif_neck,
	)
	adjust_sound = 'sound/foley/equip/chain_equip.ogg'

/obj/item/clothing/neck/roguetown/chaincoif/full/ComponentInitialize()
	return

/datum/clothing_adjust_state/full_coif_lowered
	coverage = NECK|HAIR|EARS|HEAD
	flags_inv = HIDEHAIR
	icon_state = "chaincoif"

/datum/clothing_adjust_state/full_coif_neck
	coverage = NECK
	icon_state = "chaincoif_t"

/obj/item/clothing/neck/roguetown/chaincoif/full/black
	color = "#323232"

/obj/item/clothing/neck/roguetown/bevor
	name = "bevor"
	desc = "A series of steel plates designed to protect the neck."
	icon_state = "bevor"
	armor = ARMOR_PLATE
	anvilrepair = /datum/skill/craft/armorsmithing
	smeltresult = /obj/item/ingot/steel
	equip_sound = 'sound/foley/equip/equip_armor.ogg'
	drop_sound = 'sound/foley/dropsound/armor_drop.ogg'
	max_integrity = ARMOR_INT_SIDE_STEEL
	resistance_flags = FIRE_PROOF
	slot_flags = ITEM_SLOT_NECK
	body_parts_covered = NECK|MOUTH|NOSE
	toggle_icon_state = TRUE
	blocksound = PLATEHIT
	adjust_states = /datum/clothing_adjust_state/pulled_down	// adjustable falling buffe for the bevor
	adjust_sound = 'sound/items/visor.ogg'

/obj/item/clothing/neck/roguetown/bevor/ComponentInitialize()
	AddComponent(/datum/component/armour_filtering/positive, TRAIT_FENCERDEXTERITY)
	AddComponent(/datum/component/armour_filtering/negative, TRAIT_MAGEDEXTERITY)

/obj/item/clothing/neck/roguetown/bevor/zizo
	name = "avantyne bevor"
	desc = "<font color='A50021'>Near them, on the sand, half sunk, a shattered visage lies.</font>"
	icon_state = "zizobevor"
	item_state = "zizobevor"
	max_integrity = ARMOR_INT_SIDE_ANTAG
	armor = ARMOR_PLATE_BSTEEL
	chunkcolor = "#363030"
	material_category = ARMOR_MAT_PLATE

/obj/item/clothing/neck/roguetown/bevor/zizo/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/cursed_item, TRAIT_CABAL, "ARMOR")

/obj/item/clothing/neck/roguetown/chaincoif/chainmantle/matthios
	name = "gilded chain mantle"
	desc = "The world is yours, as they say - yet, why doth the Gods still led us astray?"
	icon_state = "matthioschainmantle"
	item_state = "matthioschainmantle"
	max_integrity = ARMOR_INT_SIDE_ANTAG
	armor = ARMOR_PLATE_BSTEEL
	chunkcolor = "#fff385"
	material_category = ARMOR_MAT_PLATE

/obj/item/clothing/neck/roguetown/chaincoif/chainmantle/matthios/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/cursed_item, TRAIT_COMMIE, "ARMOR")
/obj/item/clothing/neck/roguetown/gorget/steel/graggar
	name = "vicious gorget"
	desc = "Curled plate, cradling the neck. Once, they were chains - now, they've allowed you to break free."
	icon_state = "graggargorget"
	item_state = "graggargorget"
	max_integrity = ARMOR_INT_SIDE_ANTAG
	armor = ARMOR_PLATE_BSTEEL	

/obj/item/clothing/neck/roguetown/gorget/steel/graggar/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/cursed_item, TRAIT_HORDE, "ARMOR")

/obj/item/clothing/neck/roguetown/bevor/iron
	name = "iron bevor"
	desc = "A series of iron plates designed to protect the neck."
	icon_state = "ibevor"
	smeltresult = /obj/item/ingot/iron
	max_integrity = ARMOR_INT_SIDE_IRON

/obj/item/clothing/neck/roguetown/bevor/bronze
	name = "bronze gorgette"
	desc = "A jutting slab of bronze, traditionally mounted atop a panoplic assembly to veil the neck from precise strikes. </br>To tip the chin up while grounded is an ancient gesture; one which willingly beckons for the 'gift of mercy'."
	icon_state = "bbevor"
	armor = ARMOR_PLATE
	max_integrity = ARMOR_INT_SIDE_BRONZE + 25//275, -25 compared to bronze neckguard
	smeltresult = /obj/item/ingot/bronze
	anvilrepair = /datum/skill/craft/armorsmithing

/obj/item/clothing/neck/roguetown/gorget
	name = "gorget"
	desc = "A series of iron plates designed to protect the neck."
	icon_state = "gorget"
	armor = ARMOR_PLATE
	smeltresult = /obj/item/ingot/iron
	anvilrepair = /datum/skill/craft/armorsmithing
	equip_sound = 'sound/foley/equip/equip_armor.ogg'
	drop_sound = 'sound/foley/dropsound/armor_drop.ogg'
	max_integrity = ARMOR_INT_SIDE_IRON + 50
	resistance_flags = FIRE_PROOF
	body_parts_inherent = NECK
	slot_flags = ITEM_SLOT_NECK
	body_parts_covered = NECK
	blocksound = PLATEHIT

/obj/item/clothing/neck/roguetown/gorget/ComponentInitialize()
	AddComponent(/datum/component/armour_filtering/negative, TRAIT_FENCERDEXTERITY)
	AddComponent(/datum/component/armour_filtering/positive, TRAIT_MAGEDEXTERITY)

/obj/item/clothing/neck/roguetown/gorget/steel
	name = "steel gorget"
	smeltresult = /obj/item/ingot/steel
	max_integrity = ARMOR_INT_SIDE_STEEL + 100
	icon_state = "sgorget"

/obj/item/clothing/neck/roguetown/gorget/aventail
	name = "aventail"
	desc = "A thick garment of steel maille and padding, traditionally attached to bascinets. It's burdensome on the shoulders of those who aren't properly \
	trained to wear knightly garments."
	icon_state = "aventailbase"
	body_parts_covered = NECK|MOUTH
	slot_flags = ITEM_SLOT_NECK
	max_integrity = ARMOR_INT_SIDE_STEEL + 50 //In essence, a chainmail gorget.
	armor_class = ARMOR_CLASS_MEDIUM
	armor = ARMOR_MAILLE
	blocksound = CHAINHIT
	smeltresult = /obj/item/ingot/steel

/obj/item/clothing/neck/roguetown/gorget/steel/ancient
	name = "ancient gorget"
	desc = "Polished gilbranze plates, layered atop one-another to guard the neck. The spine; a sacred leyline between spirit and sinew. It must remain unsevered, lest Her blessings be lost."
	icon_state = "ancientgorget"
	smeltresult = /obj/item/ingot/aaslag
	chunkcolor = "#532e25"
	material_category = ARMOR_MAT_CHAINMAIL

/obj/item/clothing/neck/roguetown/gorget/steel/ancient/decrepit
	name = "decrepit gorget"
	desc = "Frayed bronze plates, shingled together to shroud the neck. Primitive scrapes line the flanks, yet the center seems to've been cored out by a spear's thrust."
	max_integrity = ARMOR_INT_SIDE_DECREPIT
	color = "#bb9696"
	anvilrepair = null

/obj/item/clothing/neck/roguetown/gorget/gold
	is_gold = TRUE
	name = "golden gorget"
	desc = "A series of resplendant golden plates designed to protect the neck, traditionally worn atop a jacket or cuirass. The holy sigil between its buckled halves promises to carry the flame of its wearer, no matter what strike's poised its way."
	icon_state = "goldgorget"
	armor_class = ARMOR_CLASS_HEAVY //Ceremonial. Heavy is the head that bears the burden.
	armor = ARMOR_INDESTRUCTIBLE //Renders its wearer completely invulnerable to damage. The caveat is, however..
	max_integrity = ARMOR_INT_SIDE_GOLD // ..is that it's extraordinarily fragile. To note, this is lower than even Decrepit-tier armor.
	anvilrepair = null
	smeltresult = /obj/item/ingot/gold
	smelt_bar_num = 1
	grid_height = 96
	grid_width = 96
	unenchantable = TRUE

/obj/item/clothing/neck/roguetown/gorget/gold/king
	name = "royal golden gorget"
	max_integrity = ARMOR_INT_SIDE_GOLDPLUS // Doubled integrity.
	sellprice = 300
	unenchantable = TRUE

/obj/item/clothing/neck/roguetown/gorget/bronze
	name = "bronze neckguard"
	desc = "An interlinked veil of bronze plates, shielding the throat from terrible wounds since the dawn of tyme. Piercing blows may sunder the plate, but - as long as the alloy persists - so shall you."
	icon_state = "bronzegorget"
	armor = ARMOR_BRONZE
	smeltresult = /obj/item/ingot/bronze
	max_integrity = ARMOR_INT_SIDE_BRONZE

/obj/item/clothing/neck/roguetown/gorget/copper
	name = "neck protector"
	icon_state = "copperneck"
	desc = "An antique and simple protection for the neck, used more as an accessory by the common folk. But poor protection is still better than nothing."
	armor = ARMOR_BRONZE
	smeltresult = /obj/item/ingot/copper

/obj/item/clothing/neck/roguetown/fencerguard
	name = "fencing guard"
	icon_state = "fencercollar"
	armor = ARMOR_PLATE
	smeltresult = /obj/item/ingot/steel
	anvilrepair = /datum/skill/craft/armorsmithing
	max_integrity = ARMOR_INT_SIDE_STEEL
	body_parts_inherent = NECK
	resistance_flags = FIRE_PROOF
	slot_flags = ITEM_SLOT_NECK
	body_parts_covered = NECK
	blocksound = PLATEHIT
	allowed_race = NON_DWARVEN_RACE_TYPES
	detail_tag = "_detail"
	color = "#5058c1"
	detail_color = "#e98738"
	var/picked = FALSE

/obj/item/clothing/neck/roguetown/fencerguard/attack_right(mob/user)
	..()
	if(!picked)
		var/choice = input(user, "Choose a color.", "Otavan colors") as anything in GLOB.colorlist
		var/playerchoice = GLOB.colorlist[choice]
		picked = TRUE
		detail_color = playerchoice
		detail_tag = "_detail"
		update_icon()
		if(is_worn_or_stored_by(user) && ishuman(user))
			var/mob/living/carbon/H = user
			H.update_inv_shirt()
			H.update_icon()

/obj/item/clothing/neck/roguetown/fencerguard/update_icon()
	cut_overlays()
	if(get_detail_tag())
		var/mutable_appearance/pic = mutable_appearance(icon, "[icon_state][detail_tag]")
		pic.appearance_flags = RESET_COLOR
		if(get_detail_color())
			pic.color = get_detail_color()
		add_overlay(pic)

/obj/item/clothing/neck/roguetown/fencerguard/Initialize(mapload)
	. = ..()
	update_icon()

/obj/item/clothing/neck/roguetown/fencerguard/generic
	color = "#FFFFFF"
	detail_color = "#5E4440"

/obj/item/clothing/neck/roguetown/gorget/forlorncollar
	name = "vreccale"
	desc = "Nature knows not of mercy."
	icon_state = "iwolfcollaralt"

/obj/item/clothing/neck/roguetown/gorget/steel/kazengun
	name = "kazengunite gorget"
	desc = "A series of interlocking rings of metal set around the throat. Used by the kouken of Kazengun for precisely the same reason as the knights of Psydonia."
	icon_state = "kazengunneckguard"

/obj/item/clothing/neck/roguetown/gorget/cursed_collar // minor flavor swap so people know it's a scam shitty knockoff.
	name = "lesser cursed collar"
	desc = "A metal collar that seems to radiate an ominous aura. A pale imitation of its artificed counterpart. \nLooks like you'd need someone else's help to take it off."
	icon_state = "cursed_collar"
	item_state = "cursed_collar"
	armor = ARMOR_CLOTHING
	smeltresult = /obj/item/ingot/iron
	anvilrepair = /datum/skill/craft/armorsmithing
	max_integrity = ARMOR_INT_SIDE_DECREPIT
	resistance_flags = FIRE_PROOF
	slot_flags = ITEM_SLOT_NECK
	body_parts_covered = NECK
	blocksound = PLATEHIT
	leashable = TRUE

/obj/item/clothing/neck/roguetown/gorget/cursed_collar/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NO_SELF_UNEQUIP, CURSED_ITEM_TRAIT)

/obj/item/clothing/neck/roguetown/psicross
	obj_flags = CAN_BE_HIT | UNIQUE_RENAME
	name = "psycross"
	desc = "'With every broken bone, I swore I lived!'"
	icon_state = "psycross"
	resistance_flags = FIRE_PROOF
	slot_flags = ITEM_SLOT_NECK|ITEM_SLOT_HIP|ITEM_SLOT_WRISTS
	possible_item_intents = list(/datum/intent/use, /datum/intent/special/magicarc)
	sellprice = 10
	experimental_onhip = FALSE
	anvilrepair = /datum/skill/craft/armorsmithing
	grid_width = 32
	grid_height = 32
	nudist_approved = TRUE
	dropshrink = 0.6
	/// Used to see whether or not we display the wrist icon or the neck icon regardless.
	var/wrist_display = FALSE

/obj/item/clothing/neck/roguetown/psicross/mob_can_equip(mob/living/M, mob/living/equipper, slot, disable_warning = FALSE, bypass_equip_delay_self = FALSE)
	..()

	if(slot == SLOT_WRISTS || (wrist_display && slot != SLOT_NECK))
		mob_overlay_icon = 'icons/roguetown/clothing/onmob/wrists.dmi'
		sleeved = 'icons/roguetown/clothing/onmob/wrists.dmi'
	else
		mob_overlay_icon = initial(mob_overlay_icon)
		sleeved = initial(sleeved)

	return TRUE

/obj/item/clothing/neck/roguetown/psicross/attack_right(mob/user)
	if(!ismob(loc))
		return ..()

	wrist_display = !wrist_display
	to_chat(user, span_info("You adjust \the [src] to [wrist_display ? "display on your wrists" : "display around your neck"]."))
	if(wrist_display)
		mob_overlay_icon = 'icons/roguetown/clothing/onmob/wrists.dmi'
		sleeved = 'icons/roguetown/clothing/onmob/wrists.dmi'
	else
		mob_overlay_icon = initial(mob_overlay_icon)
		sleeved = initial(sleeved)

	if(isliving(loc))
		var/mob/living/L = loc
		L.regenerate_clothes()
	return ..()

/obj/item/clothing/neck/roguetown/psicross/inhumen
	name = "inverted psycross"
	desc = "A symbol of ambition from an era that had reason to believe in it."
	icon_state = "zcross_iron"
	slot_flags = ITEM_SLOT_NECK|ITEM_SLOT_HIP|ITEM_SLOT_WRISTS|ITEM_SLOT_RING

/obj/item/clothing/neck/roguetown/psicross/inhumen/ancient
	name = "ancient zcross"
	desc = "'Ambition. Destiny. Ascension. A mandate, commanded by God, to be fulfilled by Man. She called us forth from the edge of reality - and with Her dying breath, rasped out the final truth; the fire is gone, and the world will soon follow.'"
	icon_state = "zcross_a"
	color = "#bb9696"
	chunkcolor = "#532e25"
	material_category = ARMOR_MAT_PLATE

/obj/item/clothing/neck/roguetown/psicross/inhumen/bronze
	name = "bronze inverted psycross"
	desc = "'Look upon mine works, thee-mighty, and despair!'"
	icon_state = "zcross_b"
	resistance_flags = FIRE_PROOF

/obj/item/clothing/neck/roguetown/psicross/undivided
	name = "see amulet"
	desc = "An amulet, typically worn by the Holy See's own influential figures. Stalwart for centuries against the darkness. \
	Both a mark of station and grace."
	icon_state = "undivided"

/obj/item/clothing/neck/roguetown/psicross/astrata
	name = "amulet of Astrata"
	desc = "As sure as the sun rises, tomorrow will come."
	icon_state = "astrata"

/obj/item/clothing/neck/roguetown/psicross/silver/astrata
	name = "imbued amulet of Astrata"
	desc = "Similar to a normal amulet of Astrata. This one is blessed and made of silver. A queen does not bargain; she does not relent. Neither shall her followers - least of all the members of her clergy - for with PSYDON gone, Astrata bears the burden of His lineage. All of creation is within her scope, and so too is all of the realm within yours. Stay the course, lest she turn her gaze and everything falls to the scourge of heresy."
	icon_state = "astrata"

/obj/item/clothing/neck/roguetown/psicross/noc
	name = "amulet of Noc"
	desc = "There is always more to know, more to learn, more to be."
	icon_state = "noc"

/obj/item/clothing/neck/roguetown/psicross/noc/bronze
	name = "bronze amulet of Noc"
	desc = "Knowledge predates lyfe and death itself. Who art thou, to assume the quill's works are no holier than a sword or masterwork?"
	icon_state = "noc_b"

/obj/item/clothing/neck/roguetown/psicross/abyssor
	name = "amulet of Abyssor"
	desc = "To fear the unknown is to turn away from the greatest mysteries of all."
	icon_state = "abyssor"
	salvage_result = /obj/item/pearl/blue
	salvage_amount = 1

/obj/item/clothing/neck/roguetown/psicross/abyssor/g
	name = "golden amulet of Abyssor"
	desc = "Fortune favors the bold."
	icon_state = "abyssor_g"
	item_state = "abyssor_g"
	resistance_flags = FIRE_PROOF

/obj/item/clothing/neck/roguetown/psicross/dendor
	name = "amulet of Dendor"
	desc = "If you need something to worship, then worship life. Every last crawling bit of it."
	icon_state = "dendor"

/obj/item/clothing/neck/roguetown/psicross/necra
	name = "amulet of Necra"
	desc = "The certainty of death is a reminder to enjoy the time you have."
	icon_state = "necra"

/obj/item/clothing/neck/roguetown/psicross/pestra
	name = "amulet of Pestra"
	desc = "The healthy wear a crown only the sick can see."
	icon_state = "pestra"

/obj/item/clothing/neck/roguetown/psicross/ravox
	name = "amulet of Ravox"
	desc = "What are you fighting for?"
	icon_state = "ravox"

/obj/item/clothing/neck/roguetown/psicross/malum
	name = "amulet of Malum"
	desc = "From the ashes, creation."
	icon_state = "malum"

/obj/item/clothing/neck/roguetown/psicross/eora
	name = "amulet of Eora"
	desc = "In a world full of horror and hardship, all we have is each other."
	icon_state = "eora"

/obj/item/clothing/neck/roguetown/psicross/xylix
	name = "amulet of Xylix"
	desc = "In lyfe a smile is sharper than any blade."
	icon_state = "xylix"

/obj/item/clothing/neck/roguetown/psicross/wood
	name = "wooden psycross"
	desc = "'A man with nothing can still have faith!'"
	icon_state = "psycross_w"
	item_state = "psycross_w"
	sellprice = 0
	salvage_result = /obj/item/grown/log/tree/stick
	salvage_amount = 1

/obj/item/clothing/neck/roguetown/psicross/decrepit
	name = "decrepit psicross"
	desc = "'A comet capable of rending all the enemies of humanity apart; oh, how graceful His power was! And His sacrifice, ever so noble! Yet now He slumbers, unaware of the fruits His efforts came to give. And He sighs. And He weeps.'"
	icon_state = "psycross_a"
	color = "#bb9696"
	chunkcolor = "#532e25"
	material_category = ARMOR_MAT_PLATE

/obj/item/clothing/neck/roguetown/psicross/ravox/bronze
	name = "bronze amulet of Ravox"
	desc = "'YOU FIGHT WELL, RAVOX OF UR-SYON. YOUR CLEMENCY HATH BEEN EARNED. SURRENDER NOW, AND GRAGGAR SHALL-'</br>‎	</br>'No.' </br>‎	</br>'-WHAT? YOU'RE GOING TO THROW AWAY YOUR LYFE FOR A GOD THAT HAS NO LOVE FOR YOU?' </br>‎	</br>'One of us will.'"
	icon_state = "ravox_b"

/obj/item/clothing/neck/roguetown/psicross/astrata/bronze
	name = "bronze amulet of Astrata"
	desc = "'We are Her soldiers, the Legion of light.' </br>'We are the center, the depth of the Sun.' </br>'Fire and flame - we are one.'"
	icon_state = "astrata_b"
	item_state = "astrata_b"

/obj/item/clothing/neck/roguetown/psicross/malum/bronze
	name = "bronze amulet of Malum"
	desc = "Stone to steel, bone to bronze, mulched to masterworked."
	icon_state = "malum_b"
	item_state = "malum_b"

/obj/item/clothing/neck/roguetown/psicross/inhumen/graggar/bronze
	name = "bronze amulet of Graggar"
	desc = "'EVERYTHING - AND EVERYONE YOU LOVE - WILL BE GONE! WHAT WILL YOU HAVE, AFTER THE LAST FIRE'S BEEN SMOTHERED OUT?!' </br>‎	</br>'..You. I'd still have you.'"
	icon_state = "graggar_b"
	item_state = "graggar_b"

/obj/item/clothing/neck/roguetown/psicross/silver
	name = "silver psycross"
	desc = "'The horrors persist, but so do I!'"
	icon_state = "psycross_s"
	item_state = "psycross_s"
	sellprice = 50
	is_silver = TRUE

/obj/item/clothing/neck/roguetown/psicross/silver/equipped(mob/user, slot)
	. = ..()
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	if(src in H.held_items)
		return
	if(H.l_store == src || H.r_store == src)
		return
	ADD_TRAIT(H, TRAIT_WORN_SILVER_PSICROSS, REF(src))

/obj/item/clothing/neck/roguetown/psicross/silver/dropped(mob/user)
	. = ..()
	if(isliving(user))
		REMOVE_TRAIT(user, TRAIT_WORN_SILVER_PSICROSS, REF(src))

/obj/item/clothing/neck/roguetown/psicross/silver/sojourner
	name = "gilded silver psycross"
	desc = "A silver psycross beneath a fine layer of gold, honoring Naledian tradition without forsaking the Inquisition's silver. 'Purity afloat, for paradise awaits!'"
	icon_state = "psycross_g"
	item_state = "psycross_g"
	is_gold = TRUE
	sellprice = 100

/obj/item/clothing/neck/roguetown/psicross/g
	is_gold = TRUE
	name = "golden psycross"
	desc = "'Purity afloat, for paradise awaits!'"
	icon_state = "psycross_g"
	item_state = "psycross_g"
	sellprice = 100

/obj/item/clothing/neck/roguetown/psicross/reform
	name = "reformist psycross"
	desc = "'It occured to me that our God had left us, but not our ability to endure hardship. We shall make something out of this world, I said, before we pass onto the next.'"
	sellprice = 0
	icon_state = "psycross_reform"

/obj/item/clothing/neck/roguetown/psicross/bronze
	name = "bronze psycross"
	desc = "'Until my heart ceases beating, and until my vigil ends - I will bring you down with me!'"
	icon_state = "psycross_b"
	item_state = "psycross_b"

/obj/item/clothing/neck/roguetown/psicross/pearl //put it as a psycross so it can be used for miracles
	name = "pearl amulet"
	icon_state = "pearlcross"
	desc = "An amulet made of white pearls, usually worn by fishers or sailors."
	sellprice = 80
	salvage_result = /obj/item/pearl
	salvage_amount = 3 // Pearls are easy to cut off from an amulet

/obj/item/clothing/neck/roguetown/psicross/bpearl
	name = "blue pearl amulet"
	icon_state = "bpearlcross"
	desc = "An amulet made of rare blue pearls, usually worn by priests and worshippers of Abyssor, or as lucky charms for captains of ships."
	sellprice = 220
	salvage_result = /obj/item/pearl/blue
	salvage_amount = 3 // Pearls are easy to cut off from an amulet

/obj/item/clothing/neck/roguetown/psicross/shell
	name = "oyster shell necklace"
	icon_state = "oyster_necklace"
	desc = "A necklace of strung-up sea shells, the calming noise they make when they clack together is reminiscent of a shellfish's claws. They remind you that while men no longer live in water, Abyssor will always remember our origins."
	sellprice = 25
	salvage_result = /obj/item/oystershell
	salvage_amount = 5

/obj/item/clothing/neck/roguetown/psicross/shell/bracelet
	name = "shell bracelet"
	icon_state = "oyster_bracelet"
	desc = "A beaded bracelet made from sea shells, their rough exterior and glossy interior reminding you that Abyssor's children hide the best gifts at the deepest spots beneath the waves."
	sellprice = 15
	slot_flags = ITEM_SLOT_WRISTS
	salvage_result = /obj/item/oystershell
	salvage_amount = 3

/obj/item/clothing/neck/roguetown/talkstone
	name = "talkstone"
	desc = "In moments of quiet it whispers softly, as though deciphering the silence itself."
	icon_state = "talkstone"
	item_state = "talkstone"
	dropshrink = 0.75
	resistance_flags = FIRE_PROOF
	allowed_race = CLOTHED_RACES_TYPES
	sellprice = 70
	anvilrepair = /datum/skill/craft/armorsmithing

/obj/item/clothing/neck/roguetown/horus
	name = "amulet of appraisal"
	desc = "An amulet with a pristine eye embedded into it. Blind to everything, but to that which shines in gold."
	icon_state = "horus"
	dropshrink = 0.75
	resistance_flags = FIRE_PROOF
	sellprice = 80
	anvilrepair = /datum/skill/craft/armorsmithing

/obj/item/clothing/neck/roguetown/horus/examine(mob/user)
	. = ..()
	. += span_info("Click on a turf or an item to see how much it is worth. Avoid tables.")

/obj/item/clothing/neck/roguetown/horus/afterattack(atom/A, mob/user, params)
	. = ..()
	var/total_sellprice = 0
	if(isturf(A))
		for(var/obj/item/I in A.contents)
			total_sellprice += I.sellprice
		to_chat(user, span_notice("Everything on the ground is worth [total_sellprice] mammons."))
	else if(istype(A, /obj/item))
		var/obj/item/I = A
		total_sellprice += I.sellprice
		for(var/obj/item/item in I.contents)
			total_sellprice += item.sellprice
		to_chat(user, span_notice("The item and its contents is worth [total_sellprice] mammons."))

/obj/item/clothing/neck/roguetown/shalal
	name = "desert rider medal"
	desc = "Made out of the silver from the Zybantine mercenaries' first pay. A tradition is kept between these hired blades: to give this one away to someone is to symbolize a debt in their favor - to be redeemed by any other mercenary in times of need."
	icon_state = "shalal"
	slot_flags = ITEM_SLOT_NECK|ITEM_SLOT_HIP|ITEM_SLOT_WRISTS|ITEM_SLOT_RING		//Hey I guess you could pretend it is wrapped around your hand? Just keep it on, don't be a hoe.
	dropshrink = 0.75
	resistance_flags = FIRE_PROOF
	sellprice = 30		// what if the economy crashes...........
	anvilrepair = /datum/skill/craft/armorsmithing

/obj/item/clothing/neck/roguetown/ornateamulet
	no_loot_taint = TRUE
	name = "ornate amulet"
	desc = "A beautiful amulet made of solid gold."
	icon_state = "ornateamulet"
	dropshrink = 0.75
	resistance_flags = FIRE_PROOF
	sellprice = 100
	anvilrepair = /datum/skill/craft/armorsmithing

/obj/item/clothing/neck/roguetown/ornateamulet/noble
	var/choicename = FALSE
	name = "heirloom amulet"
	desc = "An ornate amulet representing a prestigious noble house."
	slot_flags = ITEM_SLOT_NECK|ITEM_SLOT_WRISTS|ITEM_SLOT_HIP
	sellprice = 10

/obj/item/clothing/neck/roguetown/ornateamulet/noble/attack_right(mob/user)
	if(choicename)
		return
	var/current_time = world.time
	var/namechoice = input(user, "Input a new name", "Rename Object")
	if(namechoice)
		name = namechoice
		choicename = TRUE
	else
		return
	if(world.time > (current_time + 30 SECONDS))
		return

/obj/item/clothing/neck/roguetown/skullamulet
	name = "skull amulet"
	desc = "Gold shaped into the form of a skull and strung into an amulet."
	icon_state = "skullamulet"
	dropshrink = 0.75
	resistance_flags = FIRE_PROOF
	sellprice = 100
	anvilrepair = /datum/skill/craft/armorsmithing
	nudist_approved = TRUE

/obj/item/clothing/neck/roguetown/psicross/naledi
	name = "naledian psy-bracelet"
	desc = "A peculiar icon of worship from a foreign land. Forming the three-progned Psydonite cross in a circular ring, this bracelet embodies the Naledian belief of Psydon's eternity."
	icon_state = "psybracelet"
	item_state = null

/obj/item/clothing/neck/roguetown/collar
	name = "collar"
	icon = 'modular/icons/obj/leashes_collars.dmi'
	mob_overlay_icon = 'modular/icons/mob/collars_leashes.dmi'
	desc = "This is a debug parent item. If you are seeing it meow at the coders."
	icon_state = "collar_rope"
	item_state = "collar_rope"
	resistance_flags = FIRE_PROOF
	dropshrink = 0.6
	leashable = TRUE
	bellsound = FALSE
	bell = FALSE
	salvage_result = null
	nudist_approved = TRUE

/obj/item/clothing/neck/roguetown/collar/leather
	name = "leather collar"
	desc = "A sturdy leather collar."
	icon = 'modular/icons/obj/leashes_collars.dmi'
	mob_overlay_icon = 'modular/icons/mob/collars_leashes.dmi'
	icon_state = "leathercollar"
	item_state = "leathercollar"
	leashable = TRUE
	resistance_flags = FIRE_PROOF
	bellsound = FALSE
	bell = FALSE

/obj/item/clothing/neck/roguetown/collar/cowbell
	name = "cowbell collar"
	desc = "A leather collar with a jingly cowbell attached."
	icon = 'modular/icons/obj/leashes_collars.dmi'
	mob_overlay_icon = 'modular/icons/mob/collars_leashes.dmi'
	icon_state = "cowbellcollar"
	item_state = "cowbellcollar"
	leashable = TRUE
	resistance_flags = FIRE_PROOF
	bellsound = TRUE

/obj/item/clothing/neck/roguetown/collar/cowbell/Initialize(mapload)
		. = ..()
		AddComponent(/datum/component/squeak, SFX_CBJINGLE, 50, 100, 1) //We want squeak so wearer jingles if touched while wearing collar

/obj/item/clothing/neck/roguetown/collar/catbell
	name = "catbell collar"
	desc = "A leather collar with a jingling catbell attached."
	icon = 'modular/icons/obj/leashes_collars.dmi'
	mob_overlay_icon = 'modular/icons/mob/collars_leashes.dmi'
	icon_state = "catbellcollar"
	item_state = "catbellcollar"
	leashable = TRUE
	resistance_flags = FIRE_PROOF
	bellsound = TRUE

/obj/item/clothing/neck/roguetown/collar/catbell/Initialize(mapload)
		. = ..()
		AddComponent(/datum/component/squeak, SFX_COLLARJINGLE, 50, 100, 1) //We want squeak so wearer jingles if touched while wearing collar

/obj/item/clothing/neck/roguetown/collar/feldcollar
	name = "feldcollar"
	icon = 'icons/roguetown/clothing/neck.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/onmob/neck.dmi'
	desc = "A sturdy collar made of leather, commonly worn by field workers."
	icon_state = "feldcollar"
	item_state = "feldcollar"
	resistance_flags = FIRE_PROOF
	slot_flags = ITEM_SLOT_NECK|ITEM_SLOT_MASK
	body_parts_covered = NECK|FACE
	nudist_approved = TRUE

/obj/item/clothing/neck/roguetown/collar/surgcollar
	name = "surgcollar"
	icon = 'icons/roguetown/clothing/neck.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/onmob/neck.dmi'
	desc = "A specialized collar designed for medical practitioners, with reinforced padding."
	icon_state = "surgcollar"
	item_state = "surgcollar"
	resistance_flags = FIRE_PROOF
	slot_flags = ITEM_SLOT_NECK|ITEM_SLOT_MASK
	body_parts_covered = NECK|FACE
	nudist_approved = TRUE

/obj/item/clothing/neck/roguetown/luckcharm
	name = "luck charm"
	desc = "A cabbit's foot necklace. Some say it brings good luck. It only feels more lucky when it's worn around the neck."
	icon_state = "luckcharm"
	sellprice = 15
	possible_item_intents = list(/datum/intent/use, /datum/intent/special/magicarc)
	slot_flags = ITEM_SLOT_NECK|ITEM_SLOT_HIP|ITEM_SLOT_WRISTS
	grid_width = 32
	grid_height = 32
	var/goodluckactivated = FALSE
	salvage_result = /obj/item/natural/fibers
	salvage_amount = 1
	nudist_approved = TRUE

/obj/item/clothing/neck/roguetown/luckcharm/equipped(mob/living/carbon/human/user, slot)
	. = ..()
	if(slot == SLOT_NECK)
		user.change_stat(STATKEY_LCK, 1) //how much luck stat it gives when equipped
		goodluckactivated = TRUE
	return

/obj/item/clothing/neck/roguetown/luckcharm/dropped(mob/living/carbon/human/user)
	. = ..()
	if(goodluckactivated == TRUE)
		user.change_stat(STATKEY_LCK, -1) //how much luck stat taken away when unequipped
		goodluckactivated = FALSE
	return

/obj/item/clothing/neck/roguetown/skullamulet/gemerald
	name = "gemerald skull amulet"
	desc = "A massive gemerald, meticulously chiseled into a skull and affixed to a chain. </br>It's mocking me, isn't it?"
	slot_flags = ITEM_SLOT_NECK
	icon_state = "skullamulet"
	color = "#00FF00"
	resistance_flags = FIRE_PROOF
	sellprice = 222
	smeltresult = /obj/item/roguegem/green

//

/obj/item/clothing/neck/roguetown/psicross/malum/secret
	name = "beriddled amulet"
	desc = "A familiar necklace, blisteringly hot to the touch. Yet, as warm as it gets, the metal does not sear my flesh. </br>It whispers with divine inspiration; should I dare don it?"
	icon_state = "malum"
	sellprice = 333
	edelay_type = 1
	equip_delay_self = 33
	smeltresult = /obj/item/riddleofsteel
	var/active_item

/obj/item/clothing/neck/roguetown/psicross/malum/secret/Initialize(mapload)
	. = ..()
	filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(1,2),rand(127,128),rand(254,255)))

/obj/item/clothing/neck/roguetown/psicross/malum/secret/equipped(mob/living/user, slot)
	. = ..()
	if(slot == SLOT_NECK)
		active_item = TRUE
		to_chat(user, span_hypnophrase("..the warmth flows through my veins, yet I do not burn; in fact, my mind feels clearer than ever before.. </br>..glowing runes race past my eyes, gradually deciphering into the forge's greatest secrets.. </br>'BLACKSTEEL AND GOLD, SAFFIRA AND BLORTZ - BOUND WITH A PSICROSS O' SILVER, TO FOSTER THE DRAGON'S FURY.' </br>'FOUR ENCHANTED RINGS, BOUND IN SILVER. A GEMERALD, ONYX, AMYTHORTZ, RONTZ - OMNIPOTENT, TOGETHER. </br>'FIVE SLABS OF SILVER, THE REMAINS OF A DRACONIC RING AND WEEPING PSICROSS, A GREAT LOG, AND WHAT LIES WITHIN THIS AMULET; TO SLAY VHESLYN'S DAEMONS.'"))
		user.change_stat(STATKEY_INT, 3)
		user.change_stat(STATKEY_LCK, 3)
		user.change_stat(STATKEY_STR, -3)
		ADD_TRAIT(user, TRAIT_SMITHING_EXPERT, TRAIT_GENERIC)
		ADD_TRAIT(user, TRAIT_FORGEBLESSED, TRAIT_GENERIC)
	return

/obj/item/clothing/neck/roguetown/psicross/malum/secret/dropped(mob/living/user)
	..()
	if(active_item)
		to_chat(user, span_monkeyhive("..the runes morph into indiscernable smudges, before fading into the world once more. For just a moment, you forget that the heat's blistering within your palm.. </br>..perhaps, this would better fit in the smoldering heat of a forge.."))
		user.change_stat(STATKEY_INT, -3)
		user.change_stat(STATKEY_LCK, -3)
		user.change_stat(STATKEY_STR, 3)
		REMOVE_TRAIT(user, TRAIT_SMITHING_EXPERT, TRAIT_GENERIC)
		REMOVE_TRAIT(user, TRAIT_FORGEBLESSED, TRAIT_GENERIC)
		active_item = FALSE
	return

//

/obj/item/clothing/neck/roguetown/psicross/weeping
	name = "weeping psicross"
	desc = "'Let His name be naught but forgot'n.' </br>The alloy is familiar, but unmentionable. Blood oozes from cracks within the psicross; ensnared in a perpetual state of half-coagulation. A deathly chill tugs your neck, and your cheeks feel wet - are those tears?"
	slot_flags = ITEM_SLOT_NECK|ITEM_SLOT_WRISTS
	icon_state = "psicrossblood"
	max_integrity = 666
	edelay_type = 1
	equip_delay_self = 66
	smeltresult = /obj/item/ingot/weeping
	sellprice = 666
	var/active_item

/obj/item/clothing/neck/roguetown/psicross/weeping/Initialize(mapload)
	. = ..()
	filter(type="drop_shadow", x=0, y=0, size=1, offset=2, color=rgb(rand(254,255),rand(1,2),rand(1,2)))

/obj/item/clothing/neck/roguetown/psicross/weeping/equipped(mob/living/user, slot)
	. = ..()
	if(slot == SLOT_NECK)
		active_item = TRUE
		to_chat(user, span_red("As you don the psicross, the chains tighten like a vice around your neck! You're overcome with a sense of terrible anguish - all of humenity's suffering, thrust upon your very spirit! Your chest grows cold, yet your blood boils hotter than magma! Psydonia's villains may be brutal and merciless, but you will be WORSE! </br>You've gone BERSERK!"))
		user.change_stat(STATKEY_STR, 3)
		user.change_stat(STATKEY_CON, -3)
		user.change_stat(STATKEY_WIL, 3)
		ADD_TRAIT(user, TRAIT_PSYCHOSIS, TRAIT_GENERIC) //Imitates the fact that you are, in fact, going bonkers.
		ADD_TRAIT(user, TRAIT_NOCSHADES, TRAIT_GENERIC) //Roughly ~30% reduced vision with a sharp red overlay. Provides night vision in the visible tiles.
		ADD_TRAIT(user, TRAIT_DNR, TRAIT_GENERIC) //If you die while the necklace's on, that's it. Technically saveable if someone knows to remove the necklace, before attempting resurrection.
		ADD_TRAIT(user, TRAIT_STRONGKICK, TRAIT_GENERIC)
		ADD_TRAIT(user, TRAIT_STRENGTH_UNCAPPED, TRAIT_GENERIC)
	return

/obj/item/clothing/neck/roguetown/psicross/weeping/dropped(mob/living/user)
	..()
	if(active_item)
		to_chat(user, span_monkeyhive("..and at once, the mania subsides. A familiar warmth creeps back into your chest. Though your mind is clear, the thought lingers; was it truly just a malaise, or something more? </br>..perhaps, this would better fit in the smoldering heat of a forge.."))
		user.change_stat(STATKEY_STR, -3)
		user.change_stat(STATKEY_CON, 3)
		user.change_stat(STATKEY_WIL, -3)
		REMOVE_TRAIT(user, TRAIT_PSYCHOSIS, TRAIT_GENERIC)
		REMOVE_TRAIT(user, TRAIT_NOCSHADES, TRAIT_GENERIC)
		REMOVE_TRAIT(user, TRAIT_DNR, TRAIT_GENERIC)
		REMOVE_TRAIT(user, TRAIT_STRONGKICK, TRAIT_GENERIC)
		REMOVE_TRAIT(user, TRAIT_STRENGTH_UNCAPPED, TRAIT_GENERIC)
		active_item = FALSE
	return

/obj/item/clothing/neck/roguetown/collar/prisoner
	name = "castifico collar"
	icon_state = "castifico_collar"
	item_state = "castifico_collar"
	desc = "A metal collar that seals around the neck, making it impossible to remove. It seems to be enchanted with some kind of vile magic..."
	var/active_item
	var/bounty_amount
	resistance_flags = FIRE_PROOF
	slot_flags = ITEM_SLOT_NECK
	body_parts_covered = NONE //it's not armor
	leashable = TRUE

/obj/item/clothing/neck/roguetown/collar/prisoner/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, CURSED_ITEM_TRAIT)

/obj/item/clothing/neck/roguetown/collar/prisoner/dropped(mob/living/carbon/human/user)
	. = ..()
	REMOVE_TRAIT(user, TRAIT_PACIFISM, "castificocollar")
	REMOVE_TRAIT(user, TRAIT_SPELLCOCKBLOCK, "castificocollar")
	if(QDELETED(src))
		return
	qdel(src)

/obj/item/clothing/neck/roguetown/collar/prisoner/proc/timerup(mob/living/carbon/human/user)
	REMOVE_TRAIT(user, TRAIT_PACIFISM, "castificocollar")
	REMOVE_TRAIT(user, TRAIT_SPELLCOCKBLOCK, "castificocollar")
	visible_message(span_warning("The castifico collar opens with a click, falling off of [user]'s neck and clambering apart on the ground, their penance complete."))
	say("YOUR PENANCE IS COMPLETE.")
	for(var/name in GLOB.outlawed_players)
		if(user.real_name == name)
			GLOB.outlawed_players -= user.real_name
			priority_announce("[user.real_name] has completed their penance. Justice has been served in the eyes of Ravox.", "PENANCE", 'sound/misc/bell.ogg')
	playsound(src.loc, pick('sound/items/pickgood1.ogg','sound/items/pickgood2.ogg'), 5, TRUE)
	if(QDELETED(src))
		return
	qdel(src)

/obj/item/clothing/neck/roguetown/collar/prisoner/equipped(mob/living/user, slot)
	. = ..()
	if(active_item)
		return
	else if(slot == SLOT_NECK)
		active_item = TRUE
		to_chat(user, span_warning("This accursed collar pacifies me!"))
		ADD_TRAIT(user, TRAIT_PACIFISM, "castificocollar")
		ADD_TRAIT(user, TRAIT_SPELLCOCKBLOCK, "castificocollar")
		if(HAS_TRAIT(user, TRAIT_RITUALIST))
			user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
		var/timer = 5 MINUTES //Base timer is 5 minutes, additional time added per bounty amount

		if(bounty_amount >= 10)
			var/additional_time = bounty_amount * 0.1 // 10 mammon = 1 minute
			additional_time = round(additional_time)
			timer += additional_time MINUTES

		var/timer_minutes = timer / 600

		addtimer(CALLBACK(src, PROC_REF(timerup), user), timer)
		say("YOUR PENANCE WILL BE COMPLETE IN [timer_minutes] MINUTES.")
	return

/obj/item/clothing/neck/roguetown/collar/woolen
	name = "woolen collar"
	desc = "A comfortable and thick collar made of wools and cloth, not protective but it sure keeps your neck warm."
	icon_state = "woolencollar"
	item_state = "woolencollar"
	icon = 'icons/roguetown/clothing/neck.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/onmob/neck.dmi'
	slot_flags = ITEM_SLOT_NECK|ITEM_SLOT_MOUTH
	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1
	fiber_salvage = FALSE
	color = CLOTHING_BLACK
	muteinmouth = FALSE
	spitoutmouth = FALSE
	sewrepair = TRUE

//This is a super good neck slot item, granting +2LCK/Darkvision/HardDismember/NoDamageSlowdown.
//Horrible compared to +2 in all stats and the 10k durability it used to have. But you can't have it all.
//You can get these so easily that it's just dumb for them to be so absurd. Especially now with explosive bandits and the like.
//Now it self repairs as a funny kind of protection. Provides negatives to those who can't wear it, too.
/obj/item/clothing/neck/roguetown/dragon_scale
	name = "dragonscale necklace"
	desc = "A blacksteel chain, laced through a dozen of the Hoardmaster's golden teeth. \
	Perhaps given as a gift to the wearer, or taken in a fit of mania. It matters not. \
	Those who don this necklace are given a boon from the Hoardmaster, should they be deemed worthy. <br>\
	If not, well..."
	icon_state = "bktrinket"
	max_integrity = 666
	armor = ARMOR_PLATE_BSTEEL
	//Provides the full array, since this isn't a +2 to literally everything stat wise now. Although armour does this anyways, I suppose.
	blocksound = PLATEHIT
	icon = 'icons/roguetown/clothing/special/blkknight.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/special/onmob/blkknight.dmi'
	dropshrink = 0.75
	resistance_flags = FIRE_PROOF
	sellprice = 666
	static_price = TRUE
	smeltresult = /obj/item/riddleofsteel
	anvilrepair = /datum/skill/craft/armorsmithing
	var/active_item = FALSE
	var/repair_amount = 40
	var/repair_time = 2 MINUTES
	var/last_repair

/obj/item/clothing/neck/roguetown/dragon_scale/equipped(mob/living/user, slot)
	. = ..()
	if(active_item)
		return
	if(slot == SLOT_NECK)
		active_item = TRUE
		if(user.mind.special_role == "Bandit")
			to_chat(user, span_suppradio("The Hoardmaster's wishes begin to mingle with my own. A sense of immense <b>greed</b> fills my mind."))
			user.change_stat(STATKEY_LCK, 2)
			user.add_stress(/datum/stressevent/dragon_scale)
			ADD_TRAIT(user, TRAIT_DARKVISION, CULT_TRAIT)//Close enough to a cult. No duplicates beyond dreamer.
			ADD_TRAIT(user, TRAIT_HARDDISMEMBER, CULT_TRAIT)//Too angry to lose a limb, or something.
			ADD_TRAIT(user, TRAIT_IGNOREDAMAGESLOWDOWN, CULT_TRAIT)//Can't tag 'em to slow 'em.
			armor = getArmor(arglist(ARMOR_PLATE_BSTEEL))
		else
			to_chat(user, span_suicide("The necklace... I can hear a voice mocking me!"))
			ADD_TRAIT(user, TRAIT_PSYCHOSIS, CULT_TRAIT)
			user.hallucination = INFINITY
			armor = getArmor(arglist(ARMOR_CLOTHING))

/obj/item/clothing/neck/roguetown/dragon_scale/dropped(mob/living/user)
	..()
	if(!active_item)
		return
	active_item = FALSE
	if(user.mind.special_role == "Bandit")
		to_chat(user, span_monkeyhive("The Hoardmaster's grip upon my mind lessens. Was I not enough? I can feel the disappointment."))
		user.change_stat(STATKEY_LCK, -2)
		user.remove_stress(/datum/stressevent/dragon_scale)
		REMOVE_TRAIT(user, TRAIT_DARKVISION, CULT_TRAIT)
		REMOVE_TRAIT(user, TRAIT_HARDDISMEMBER, CULT_TRAIT)
		REMOVE_TRAIT(user, TRAIT_IGNOREDAMAGESLOWDOWN, CULT_TRAIT)
	else
		to_chat(user, span_suicide("<b>GET IT AWAY FROM ME!!</b>"))
		REMOVE_TRAIT(user, TRAIT_PSYCHOSIS, CULT_TRAIT)
		user.hallucination = 0
		armor = getArmor("blunt" = 100, "slash" = 100, "stab" = 100, "piercing" = 100, "fire" = 50, "acid" = 0)

/obj/item/clothing/neck/roguetown/dragon_scale/take_damage(damage_amount, damage_type, damage_flag, sound_effect, attack_dir, armor_penetration)
	. = ..()
	if(obj_integrity < max_integrity)
		START_PROCESSING(SSobj, src)
		return

/obj/item/clothing/neck/roguetown/dragon_scale/process()
	if(obj_integrity >= max_integrity)
		STOP_PROCESSING(SSobj, src)
		src.visible_message(span_notice("[src] warps and bends, as it mends under the Hoardmaster's influence."), vision_distance = 1)
		return
	else if(world.time > src.last_repair + src.repair_time)
		src.last_repair = world.time
		obj_integrity = min(obj_integrity + src.repair_amount, src.max_integrity)
	..()

/obj/item/clothing/neck/roguetown/carved
	no_loot_taint = TRUE
	name = "carved amulet"
	desc = "You shouldn't be seeing this."
	icon_state = "psycross_w"
	item_state = "psycross_w"
	slot_flags = ITEM_SLOT_NECK
	sellprice = 0
	salvage_result = null
	smeltresult = null
	nudist_approved = TRUE
	dropshrink = 0.75

/obj/item/clothing/neck/roguetown/carved/jadeamulet
	name = "jade amulet"
	desc = "An amulet carved from jade."
	icon_state = "amulet_jade"
	slot_flags = ITEM_SLOT_NECK
	sellprice = 60

/obj/item/clothing/neck/roguetown/carved/turqamulet
	name = "cerulite amulet"
	desc = "An amulet carved from cerulite."
	icon_state = "amulet_turq"
	slot_flags = ITEM_SLOT_NECK
	sellprice = 85

/obj/item/clothing/neck/roguetown/carved/onyxaamulet
	name = "onyxa amulet"
	desc = "An amulet carved from onyxa."
	icon_state = "amulet_onyxa"
	slot_flags = ITEM_SLOT_NECK
	sellprice = 40

/obj/item/clothing/neck/roguetown/carved/coralamulet
	name = "heartstone amulet"
	desc = "An amulet carved from heartstone."
	icon_state = "amulet_coral"
	slot_flags = ITEM_SLOT_NECK
	sellprice = 70

/obj/item/clothing/neck/roguetown/carved/amberamulet
	name = "amber amulet"
	desc = "An amulet carved from amber."
	icon_state = "amulet_amber"
	slot_flags = ITEM_SLOT_NECK
	sellprice = 60

/obj/item/clothing/neck/roguetown/carved/opalamulet
	name = "opal amulet"
	desc = "An amulet carved from opal."
	icon_state = "amulet_opal"
	slot_flags = ITEM_SLOT_NECK
	sellprice = 90

/obj/item/clothing/neck/roguetown/carved/roseamulet
	name = "rosestone amulet"
	desc = "An amulet carved from rosestone."
	icon_state = "amulet_rose"
	slot_flags = ITEM_SLOT_NECK
	sellprice = 25

/obj/item/clothing/neck/roguetown/carved/shellamulet
	name = "shell amulet"
	desc = "An amulet carved from shells."
	icon_state = "amulet_shell"
	slot_flags = ITEM_SLOT_NECK
	sellprice = 25

/obj/item/clothing/neck/roguetown/carved/porcelainamulet
	name = "porcelain amulet"
	desc = "A dainty amulet made out of fine porcelain."
	icon_state = "amulet_porcelain"
	obj_flags = CAN_BE_HIT|UNIQUE_RENAME
	pottery_fragile = TRUE
	worn_sprite_sex = MALE
	sellprice = 40

/obj/item/clothing/neck/roguetown/carved/porcelainamulet/throw_impact(atom/hit_atom, datum/thrownthing/thrownthing)
	if(pottery_throw_shatter(hit_atom, thrownthing))
		return
	return ..()

/obj/item/clothing/neck/roguetown/carved/porcelainamulet/attackby(obj/item/I, mob/living/carbon/human/user)
	if(porcelain_glaze(I, user))
		return
	return ..()

/obj/item/clothing/neck/roguetown/carved/chitinamulet
	name = "chitin amulet"
	desc = "An amulet carved from beetle chitin."
	icon_state = "amulet_shell"
	color = "#7B8C5E"
	slot_flags = ITEM_SLOT_NECK
	sellprice = 20

// AP port.

/obj/item/clothing/neck/roguetown/psicross/inhumen/g
	is_gold = TRUE
	name = "golden inverted psycross"
	desc = "'Doth thee wish to live deliciously? Mortality is but a shackle; and if you wish to break free from its steely grasp, all you need to do.. is put thine faith in me.'"
	icon_state = "zcross_g"
	resistance_flags = FIRE_PROOF
	sellprice = 100

/obj/item/clothing/neck/roguetown/psicross/inhumen/matthios
	name = "amulet of Matthios"
	desc = "He was but one flame in the dark. Together, his flock shall outblaze the tyrant sun."
	icon_state = "matthios"
	resistance_flags = FIRE_PROOF
	slot_flags = ITEM_SLOT_NECK|ITEM_SLOT_HIP|ITEM_SLOT_WRISTS|ITEM_SLOT_RING
	smeltresult = null

/obj/item/clothing/neck/roguetown/psicross/inhumen/graggar
	name = "amulet of Graggar"
	desc = "Blood leads only to glory, and violence begets divinity. Nothing less. Conquest is simply another name for victory."
	icon_state = "graggar"
	resistance_flags = FIRE_PROOF
	slot_flags = ITEM_SLOT_NECK|ITEM_SLOT_HIP|ITEM_SLOT_WRISTS|ITEM_SLOT_RING
	smeltresult = null

/obj/item/clothing/neck/roguetown/psicross/inhumen/graggar/bronze
	name = "bronze amulet of Graggar"
	desc = "'EVERYTHING - AND EVERYONE YOU LOVE - WILL BE GONE! WHAT WILL YOU HAVE, AFTER THE LAST FIRE'S BEEN SMOTHERED OUT?!' </br>‎  </br>'..You. I'd still have you.'"
	icon_state = "graggar_b"
	item_state = "graggar_b"
	sellprice = 25

/obj/item/clothing/neck/roguetown/psicross/inhumen/baotha
	name = "amulet of Baotha"
	desc = "A hollow promise rendered in gold. It weighs heavy with the memory of sweet wine turned to poison, and the comfort of a sorrow that refuses to fade."
	icon_state = "baotha"
	resistance_flags = FIRE_PROOF
	slot_flags = ITEM_SLOT_NECK|ITEM_SLOT_HIP|ITEM_SLOT_WRISTS|ITEM_SLOT_RING
	smeltresult = null

/obj/item/clothing/neck/roguetown/psicross/ten
	name = "amulet of the Ten"
	desc = "The Ten eternal, strength in unity. Stalwart for centuries against the darkness."
	icon_state = "undivided"
	slot_flags = ITEM_SLOT_NECK|ITEM_SLOT_HIP|ITEM_SLOT_WRISTS|ITEM_SLOT_RING

/obj/item/clothing/neck/roguetown/psicross/silver/undivided
	name = "silver amulet of the Ten"
	desc = "Ward of silver, sigil of eternity; by the Ten, I command thee back to Hell!"
	icon_state = "undivided_s"
	sellprice = 50

/obj/item/clothing/neck/roguetown/collar/fur
	name = "fur collar"
	desc = "A thick ruff of trapped fur, worn about the shoulders."
	icon_state = "furscarf"
	item_state = "furscarf"
	salvage_result = /obj/item/natural/fur
	salvage_amount = 1
	sewrepair = TRUE
	icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/neck.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/onmob/neck.dmi'

/obj/item/clothing/neck/roguetown/cravat
	name = "cravat"
	desc = "An otavan fashion, a strip of tied cloth that can be donned on the neck to make oneself look more sophisticated."
	icon_state = "cravat"
	icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/neck.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/onmob/neck.dmi'

/obj/item/clothing/neck/roguetown/ruffle
	name = "ruffled collar"
	desc = "A ridiculous lace collar typically worn by jesters."
	icon_state = "ruffle"
	icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/neck.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/onmob/neck.dmi'

/obj/item/clothing/neck/roguetown/metalamulet
	worn_sprite_sex = MALE
	name = "metal amulet"
	slot_flags = ITEM_SLOT_NECK
	dropshrink = 0.75
	anvilrepair = /datum/skill/craft/armorsmithing
	resistance_flags = FIRE_PROOF
	nudist_approved = TRUE
	grid_width = 32
	grid_height = 32

/obj/item/clothing/neck/roguetown/metalamulet/gold
	name = "gold amulet"
	desc = "A simple gold amulet."
	icon_state = "amuletg"
	item_state = "amuletg"
	sellprice = 60
	is_gold = TRUE

/obj/item/clothing/neck/roguetown/metalamulet/gold/gem
	name = "gold gem amulet"
	sellprice = 120
	smeltresult = /obj/item/ingot/gold

/obj/item/clothing/neck/roguetown/metalamulet/gold/gem/amber
	name = "gold amber amulet"
	desc = "A luxurious golden amulet encrusted with a polished piece of amber."
	icon_state = "gold_amber"
	sellprice = 120 + SELLPRICE_AMBER

/obj/item/clothing/neck/roguetown/metalamulet/gold/gem/onyxa
	name = "gold onyxa amulet"
	desc = "A luxurious golden amulet encrusted with a polished piece of onyxa."
	icon_state = "gold_onyxa"
	sellprice = 120 + SELLPRICE_ONYXA

/obj/item/clothing/neck/roguetown/metalamulet/gold/gem/jade
	name = "gold jade amulet"
	desc = "A luxurious golden amulet encrusted with a polished piece of jade."
	icon_state = "gold_jade"
	sellprice = 120 + SELLPRICE_JADE

/obj/item/clothing/neck/roguetown/metalamulet/gold/gem/rose
	name = "gold rosestone amulet"
	desc = "A luxurious golden amulet encrusted with a polished piece of rosestone."
	icon_state = "gold_rose"
	sellprice = 120 + SELLPRICE_ROSESTONE

/obj/item/clothing/neck/roguetown/metalamulet/gold/gem/shell
	name = "gold shell amulet"
	desc = "A luxurious golden amulet encrusted with a polished piece of shell."
	icon_state = "gold_shell"
	sellprice = 120 + SELLPRICE_CLAMSHELL

/obj/item/clothing/neck/roguetown/metalamulet/gold/gem/coral
	name = "gold heartstone amulet"
	desc = "A luxurious golden amulet encrusted with a polished piece of heartstone."
	icon_state = "gold_coral"
	sellprice = 120 + SELLPRICE_HEARTSTONE

/obj/item/clothing/neck/roguetown/metalamulet/gold/gem/opal
	name = "gold opal amulet"
	desc = "A luxurious golden amulet encrusted with a polished piece of opal."
	icon_state = "gold_opal"
	sellprice = 120 + SELLPRICE_OPAL

/obj/item/clothing/neck/roguetown/metalamulet/gold/gem/turq
	name = "gold cerulite amulet"
	desc = "A luxurious golden amulet encrusted with a polished piece of cerulite."
	icon_state = "gold_turq"
	sellprice = 120 + SELLPRICE_CERULITE

/obj/item/clothing/neck/roguetown/metalamulet/gold/tears
	name = "tears of love amulet"
	desc = "A piece of jewelry faceted with black diamonds. It symbolizes the pain and sadness that lie beneath the surface of happiness and tranquility."
	icon_state = "loveamulet"
	sellprice = 120 + SELLPRICE_DORPEL
	smeltresult = /obj/item/ingot/gold

/obj/item/clothing/neck/roguetown/metalamulet/silver
	name = "silver amulet"
	desc = "A simple silver amulet."
	icon_state = "amulets"
	item_state = "amulets"
	sellprice = 45
	is_silver = TRUE

/obj/item/clothing/neck/roguetown/metalamulet/silver/gem
	name = "silver gem amulet"
	sellprice = 90
	smeltresult = /obj/item/ingot/silver

/obj/item/clothing/neck/roguetown/metalamulet/silver/gem/amber
	name = "silver amber amulet"
	desc = "A luxurious silver amulet encrusted with a polished piece of amber."
	icon_state = "silver_amber"
	sellprice = 90 + SELLPRICE_AMBER

/obj/item/clothing/neck/roguetown/metalamulet/silver/gem/onyxa
	name = "silver onyxa amulet"
	desc = "A luxurious silver amulet encrusted with a polished piece of onyxa."
	icon_state = "silver_onyxa"
	sellprice = 90 + SELLPRICE_ONYXA

/obj/item/clothing/neck/roguetown/metalamulet/silver/gem/jade
	name = "silver jade amulet"
	desc = "A luxurious silver amulet encrusted with a polished piece of jade."
	icon_state = "silver_jade"
	sellprice = 90 + SELLPRICE_JADE

/obj/item/clothing/neck/roguetown/metalamulet/silver/gem/rose
	name = "silver rosestone amulet"
	desc = "A luxurious silver amulet encrusted with a polished piece of rosestone."
	icon_state = "silver_rose"
	sellprice = 90 + SELLPRICE_ROSESTONE

/obj/item/clothing/neck/roguetown/metalamulet/silver/gem/shell
	name = "silver shell amulet"
	desc = "A luxurious silver amulet encrusted with a polished piece of shell."
	icon_state = "silver_shell"
	sellprice = 90 + SELLPRICE_CLAMSHELL

/obj/item/clothing/neck/roguetown/metalamulet/silver/gem/coral
	name = "silver heartstone amulet"
	desc = "A luxurious silver amulet encrusted with a polished piece of heartstone."
	icon_state = "silver_coral"
	sellprice = 90 + SELLPRICE_HEARTSTONE

/obj/item/clothing/neck/roguetown/metalamulet/silver/gem/opal
	name = "silver opal amulet"
	desc = "A luxurious silver amulet encrusted with a polished piece of opal."
	icon_state = "silver_opal"
	sellprice = 90 + SELLPRICE_OPAL

/obj/item/clothing/neck/roguetown/metalamulet/silver/gem/turq
	name = "silver cerulite amulet"
	desc = "A luxurious silver amulet encrusted with a polished piece of cerulite."
	icon_state = "silver_turq"
	sellprice = 90 + SELLPRICE_CERULITE
