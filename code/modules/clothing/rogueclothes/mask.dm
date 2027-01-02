/obj/item/clothing/mask/rogue/MiddleClick(mob/user)
	overarmor = !overarmor
	to_chat(user, span_info("I [overarmor ? "wear \the [src] under my hair" : "wear \the [src] over my hair"]."))
	if(overarmor)
		alternate_worn_layer = HOOD_LAYER //Below Hair Layer
	else
		alternate_worn_layer = BACK_LAYER //Above Hair Layer
	user.update_inv_wear_mask()

/obj/item/clothing/mask/rogue
	name = ""
	icon = 'icons/roguetown/clothing/masks.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/onmob/masks.dmi'
	body_parts_covered = FACE
	slot_flags = ITEM_SLOT_MASK
	experimental_inhand = FALSE
	experimental_onhip = FALSE
	var/overarmor = TRUE

/obj/item/clothing/mask/rogue/AltRightClick(mob/user)
	if(!istype(loc, /mob/living/carbon))
		return
	var/mob/living/carbon/H = user
	if(toggle_snout())
		to_chat(user, span_info("I [snouting ? "make space for my snout in \the [src]" : "wear \the [src] tighter"]."))
		H.update_inv_wear_mask()

/obj/item/clothing/mask/rogue/equipped(mob/user, slot)
	. = ..()
	restore_snout()

/obj/item/clothing/mask/rogue/examine(mob/user)
	. = ..()
	if(is_snoutable())
		. += span_notice("Alt+RMB makes room for a snout.")

/// Swaps the side of the face the item is worn on. Needs mirrored "_rev" sprites
/obj/item/clothing/mask/rogue/proc/swap_side()
	icon_state = icon_state == initial(icon_state) ? "[icon_state]_rev" : initial(icon_state)
	update_icon()
	update_slot_icon()

/obj/item/clothing/mask/rogue/spectacles
	name = "spectacles"
	icon_state = "glasses"
	break_sound = 'sound/combat/hits/onglass/glasses_break.ogg'
	attacked_sound = 'sound/combat/hits/onglass/glasshit.ogg'
	max_integrity = 20
	integrity_failure = 0.5
	resistance_flags = FIRE_PROOF
	body_parts_covered = EYES
	nudist_approved = TRUE
	slot_flags = ITEM_SLOT_MASK|ITEM_SLOT_HEAD
	anvilrepair = /datum/skill/craft/armorsmithing
	sewrepair = FALSE
//	block2add = FOV_BEHIND

/obj/item/clothing/mask/rogue/spectacles/inq
	name = "otavan nocshade lens-pair"
	icon_state = "bglasses"
	desc = "Made to both ENDURE and incite debate within those few Noc-Sainted within Otava. Noc-lit walks, yae or nae? The lenses look like they can be brushed aside with a carefully guided right-pointer finger led motion."
	max_integrity = 300
	integrity_failure = 0.5
	resistance_flags = FIRE_PROOF
	body_parts_covered = EYES
	slot_flags = ITEM_SLOT_MASK|ITEM_SLOT_HEAD
	anvilrepair = /datum/skill/craft/armorsmithing
	var/lensmoved = FALSE

/obj/item/clothing/mask/rogue/spectacles/inq/spawnpair
	lensmoved = TRUE

/obj/item/clothing/mask/rogue/spectacles/inq/equipped(mob/user, slot)
	..()

	if(slot == SLOT_WEAR_MASK || slot == SLOT_HEAD)
		if(!lensmoved)
			ADD_TRAIT(user, TRAIT_NOCSHADES, "redlens")
			return

/obj/item/clothing/mask/rogue/spectacles/inq/update_icon(mob/user, slot)
	cut_overlays()
	..()
	if(slot == SLOT_WEAR_MASK || slot == SLOT_HEAD)
		var/mutable_appearance/redlenses = mutable_appearance(mob_overlay_icon, "bglasses_glow")
		redlenses.layer = 19
		redlenses.plane = 20
		user.add_overlay(redlenses)

/obj/item/clothing/mask/rogue/spectacles/inq/attack_right(mob/user, slot)
	..()

	if(!lensmoved)
		to_chat(user, span_info("You discreetly slide the inner lenses out of the way."))
		REMOVE_TRAIT(user, TRAIT_NOCSHADES, "redlens")
		lensmoved = TRUE
		return
	to_chat(user, span_info("You discreetly slide the inner lenses back into place."))
	ADD_TRAIT(user, TRAIT_NOCSHADES, "redlens")
	lensmoved = FALSE

/obj/item/clothing/mask/rogue/spectacles/inq/dropped(mob/user, slot)
	..()
	if(slot != SLOT_WEAR_MASK || slot == SLOT_HEAD)
		if(!lensmoved)
			REMOVE_TRAIT(user, TRAIT_NOCSHADES, "redlens")
			return
		lensmoved = FALSE

/obj/item/clothing/mask/rogue/spectacles/golden
	is_gold = TRUE
	name = "golden spectacles"
	icon_state = "goggles"
	max_integrity = 35
	integrity_failure = 0.5
	resistance_flags = FIRE_PROOF
	body_parts_covered = EYES
	anvilrepair = /datum/skill/craft/armorsmithing
	var/active_item = FALSE
	adjust_states = /datum/clothing_adjust_state/pulled_down	//Standard mask
	adjust_sound = 'sound/foley/equip/rummaging-03.ogg'

/obj/item/clothing/mask/rogue/spectacles/golden/equipped(mob/user, slot)
	..()
	if(active_item)
		return
	else if(slot == SLOT_WEAR_MASK || slot == SLOT_HEAD)
		ADD_TRAIT(user, TRAIT_SANDSTORM_GOGGLES, "[type]")
		if (user.get_skill_level(/datum/skill/craft/engineering) >= 2)
			ADD_TRAIT(user, TRAIT_ENGINEERING_GOGGLES, "[type]")
			user.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/engineeranalyze)
			to_chat(user, span_notice("Time to build"))
			active_item = TRUE
			return
		else
			to_chat(user, span_notice("I can't understand these words and numbers before my eyes"))
			return
	else
		return

/obj/item/clothing/mask/rogue/spectacles/golden/dropped(mob/user, slot)
	..()
	if(HAS_TRAIT(src, TRAIT_SANDSTORM_GOGGLES))
		REMOVE_TRAIT(user, TRAIT_SANDSTORM_GOGGLES, "[type]")
	if(active_item)
		active_item = FALSE
		REMOVE_TRAIT(user, TRAIT_ENGINEERING_GOGGLES, "[type]")
		user.mind.RemoveSpell(new /obj/effect/proc_holder/spell/invoked/engineeranalyze)
		to_chat(user, span_notice("Time to stop working"))

/obj/item/clothing/mask/rogue/spectacles/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/spill, null, 'sound/blank.ogg')

/obj/item/clothing/mask/rogue/spectacles/Crossed(mob/crosser)
	if(isliving(crosser) && !obj_broken)
		take_damage(11, BRUTE, "blunt", 1)
	..()

/obj/item/clothing/mask/rogue/spectacles/goggles
	name = "sand goggles"
	icon_state = "goggles_sandstorm"
	desc = "A set of goggles of an older design, made to protect the wearer from sandstorms."
	max_integrity = 35
	integrity_failure = 0.5
	resistance_flags = FIRE_PROOF
	body_parts_covered = EYES
	anvilrepair = /datum/skill/craft/armorsmithing

/obj/item/clothing/mask/rogue/spectacles/goggles/equipped(mob/user, slot)
	..()
	if(slot == SLOT_WEAR_MASK || slot == SLOT_HEAD)
		ADD_TRAIT(user, TRAIT_SANDSTORM_GOGGLES, "generic")
	user.update_fov_angles()

/obj/item/clothing/mask/rogue/spectacles/goggles/dropped(mob/user)
	..()
	if(HAS_TRAIT(user, TRAIT_SANDSTORM_GOGGLES))
		REMOVE_TRAIT(user, TRAIT_SANDSTORM_GOGGLES, "generic")
	user.update_fov_angles()

/obj/item/clothing/mask/rogue/eyepatch
	name = "eyepatch"
	desc = "An eyepatch, fitted for the right eye."
	icon_state = "eyepatch"
	max_integrity = 20
	integrity_failure = 0.5
	block2add = FOV_RIGHT
	body_parts_covered = EYES
	sewrepair = TRUE
	nudist_approved = TRUE

/obj/item/clothing/mask/rogue/eyepatch/left
	desc = "An eyepatch, fitted for the left eye."
	icon_state = "eyepatch_l"
	block2add = FOV_LEFT

/obj/item/clothing/mask/rogue/lordmask
	is_gold = TRUE
	name = "golden halfmask"
	desc = "Half of your face turned gold."
	icon_state = "lmask"
	sellprice = 50
	anvilrepair = /datum/skill/craft/armorsmithing
	sewrepair = FALSE
	resistance_flags = FIRE_PROOF

/obj/item/clothing/mask/rogue/lordmask/ComponentInitialize()
	AddComponent(/datum/component/armour_filtering/positive, TRAIT_MAGEDEXTERITY)

/obj/item/clothing/mask/rogue/lordmask/l
	icon_state = "lmask_l"

/obj/item/clothing/mask/rogue/lordmask/tarnished
	name = "tarnished golden halfmask"
	desc = "Runes and wards, meant for daemons; the gold has somehow rusted in unnatural, impossible agony. The gold is now worthless, but that is not why the Naledi wear them."
	sellprice = 20

/obj/item/clothing/mask/rogue/sack
	name = "sack mask"
	desc = "A brown sack with eyeholes cut into it."
	icon_state = "sackmask"
	blocksound = SOFTHIT
	break_sound = 'sound/foley/cloth_rip.ogg'
	drop_sound = 'sound/foley/dropsound/cloth_drop.ogg'
	max_integrity = ARMOR_INT_MASK_CLOTH
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK
	flags_inv = HIDEFACE|HIDESNOUT|HIDEHAIR|HIDEEARS
	body_parts_covered = FACE|HEAD
	block2add = FOV_BEHIND
	slot_flags = ITEM_SLOT_MASK|ITEM_SLOT_HIP
	armor = ARMOR_PADDED
	sewrepair = TRUE
	cold_protection = HEAD
	min_cold_protection_temperature = BODYTEMP_COLD_LEVEL_ONE_MAX

/obj/item/clothing/mask/rogue/sack/psy
	name = "psydonic sack mask"
	desc = "An ordinary brown sack. This one has eyeholes cut into it, bearing a crude chalk drawing of Psydon's cross upon its visage. Unsettling for most."
	icon_state = "sackmask_psy"

/obj/item/clothing/mask/rogue/facemask/steel/confessor
	name = "strange mask"
	desc = "It is said that the original version of this mask was used for obscure rituals prior to the fall of the Empire of the Holy Celestia, and now it has been repurposed as a veil for the cunning hand of the Otavan Orthodoxy.<br> <br>Others say it is a piece of heresy, a necessary evil, capable of keeping its user safe from left-handed magicks. You can taste copper whenever you draw breath."
	icon_state = "confessormask"
	max_integrity = ARMOR_INT_MASK_STEEL
	equip_sound = 'sound/items/confessormaskon.ogg'
	smeltresult = /obj/item/ingot/steel
	var/worn = FALSE
	slot_flags = ITEM_SLOT_MASK

/obj/item/clothing/mask/rogue/facemask/steel/confessor/equipped(mob/living/carbon/human/user, slot)
	. = ..()
	if(user.wear_mask == src)
		worn = TRUE

/obj/item/clothing/mask/rogue/facemask/steel/confessor/dropped(mob/user)
	. = ..()
	if(worn)
		playsound(user, 'sound/items/confessormaskoff.ogg', 80)
		worn = FALSE

/obj/item/clothing/mask/rogue/facemask/steel/confessor/attackby(obj/item/I, mob/user, params)
	. = ..()
	if(istype(I, /obj/item/clothing/mask/rogue/spectacles/inq))
		user.visible_message(span_warning("[user] starts to insert [I]'s lenses into [src]."))
		if(do_after(user, 4 SECONDS))
			var/obj/item/clothing/mask/rogue/facemask/steel/confessor/lensed/P = new /obj/item/clothing/mask/rogue/facemask/steel/confessor/lensed(get_turf(src.loc))
			if(user.is_holding(src))
				user.dropItemToGround(src)
				user.put_in_hands(P)
			P.obj_integrity = src.obj_integrity
			qdel(src)
			qdel(I)
		else
			user.visible_message(span_warning("[user] stops inserting the lenses into [src]."))
		return

/obj/item/clothing/mask/rogue/facemask/steel/confessor/lensed
	name = "stranger mask"
	desc = "It is said that the original version of this mask was used for obscure rituals prior to the fall of the Empire of the Holy Celestia, and now it has been repurposed as a veil for the cunning hand of the Otavan Orthodoxy.<br> <br>Others say it is a piece of heresy, a necessary evil, capable of keeping its user safe from left-handed magicks. You can taste copper whenever you draw breath."
	icon_state = "confessormask_lens"
	var/lensmoved = TRUE

/obj/item/clothing/mask/rogue/facemask/steel/confessor/lensed/equipped(mob/user, slot)
	..()
	if(slot == SLOT_WEAR_MASK || slot == SLOT_HEAD)
		if(!lensmoved)
			ADD_TRAIT(user, TRAIT_NOCSHADES, "redlens")
			return

/obj/item/clothing/mask/rogue/facemask/steel/confessor/lensed/attack_right(mob/user, slot)
	..()
	if(!lensmoved)
		to_chat(user, span_info("You discreetly slide the inner lenses out of the way."))
		REMOVE_TRAIT(user, TRAIT_NOCSHADES, "redlens")
		lensmoved = TRUE
		return
	to_chat(user, span_info("You discreetly slide the inner lenses back into place."))
	ADD_TRAIT(user, TRAIT_NOCSHADES, "redlens")
	lensmoved = FALSE

/obj/item/clothing/mask/rogue/facemask/steel/confessor/lensed/dropped(mob/user, slot)
	..()
	if(slot != SLOT_WEAR_MASK || slot == SLOT_HEAD)
		if(!lensmoved)
			REMOVE_TRAIT(user, TRAIT_NOCSHADES, "redlens")
			return

/obj/item/clothing/mask/rogue/wildguard
	name = "wild guard"
	desc = "A mask shaped after the snarling beasts of Dendor."
	icon_state = "wildguard"
	blocksound = PLATEHIT
	break_sound = 'sound/foley/breaksound.ogg'
	drop_sound = 'sound/foley/dropsound/armor_drop.ogg'
	max_integrity = ARMOR_INT_MASK_IRON
	resistance_flags = FIRE_PROOF
	armor = ARMOR_PLATE
	flags_inv = HIDEFACE|HIDESNOUT
	body_parts_covered = FACE
	block2add = FOV_BEHIND
	slot_flags = ITEM_SLOT_MASK|ITEM_SLOT_HIP
	anvilrepair = /datum/skill/craft/armorsmithing
	smeltresult = /obj/item/ingot/iron
	sewrepair = FALSE

/obj/item/clothing/mask/rogue/facemask
	name = "iron mask"
	icon_state = "imask"
	max_integrity = ARMOR_INT_MASK_IRON
	blocksound = PLATEHIT
	break_sound = 'sound/foley/breaksound.ogg'
	drop_sound = 'sound/foley/dropsound/armor_drop.ogg'
	resistance_flags = FIRE_PROOF
	armor = ARMOR_PLATE
	flags_inv = HIDEFACE|HIDESNOUT
	body_parts_covered = FACE
	block2add = FOV_BEHIND
	slot_flags = ITEM_SLOT_MASK|ITEM_SLOT_HIP
	experimental_onhip = TRUE
	anvilrepair = /datum/skill/craft/armorsmithing
	smeltresult = /obj/item/ingot/iron
	sewrepair = FALSE

/obj/item/clothing/mask/rogue/facemask/ComponentInitialize()
	AddComponent(/datum/component/armour_filtering/positive, TRAIT_FENCERDEXTERITY)
	AddComponent(/datum/component/armour_filtering/positive, TRAIT_MAGEDEXTERITY)

/obj/item/clothing/mask/rogue/facemask/equipped(mob/user, slot)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		H.update_fov_angles()

/obj/item/clothing/mask/rogue/facemask/dropped(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		H.update_fov_angles()

/obj/item/clothing/mask/rogue/facemask/shadowfacemask
	name = "spider rider's mask"
	desc = "A metal mask adorned with arachnid iconography. A grim visage crafted by a grim race."
	icon_state = "shadowfacemask"

/obj/item/clothing/mask/rogue/facemask/ancient
	name = "ancient mask"
	desc = "Polished gilbranze, molded into an intimidating visage. Touch the cheek; it is warm, like flesh. But it is not flesh. Not yet."
	max_integrity = 200
	icon_state = "ancientmask"
	smeltresult = /obj/item/ingot/aaslag
	chunkcolor = "#532e25"
	material_category = ARMOR_MAT_PLATE

/obj/item/clothing/mask/rogue/facemask/ancient/decrepit
	name = "decrepit mask"
	desc = "Frayed bronze, molded into an unblinking visage. Only the statues, buried within the innards of Mount Decapitation, share its wrinkled lip and sneer of cold command."
	max_integrity = 75
	color = "#bb9696"
	anvilrepair = null

/obj/item/clothing/mask/rogue/facemask/copper
	name = "copper mask"
	icon_state = "cmask"
	desc = "A heavy copper mask that conceals and protects the face, though not very effectively."
	armor = ARMOR_BRONZE
	smeltresult = /obj/item/ingot/copper

/obj/item/clothing/mask/rogue/facemask/bronze
	name = "bronze mask"
	desc = "Glimmering bronze, curved to veil its wearer's face from both judgement and harm."
	armor = ARMOR_PLATE
	armor_class = ARMOR_CLASS_LIGHT
	icon_state = "bronzemask"
	item_state = "bronzemask"
	max_integrity = ARMOR_INT_MASK_BRONZE
	smeltresult = /obj/item/ingot/bronze

/obj/item/clothing/mask/rogue/facemask/bronze/classic
	name = "bronze death mask"
	icon_state = "bronzemask_legacy"
	item_state = "bronzemask_legacy"
	desc = "Glimmering bronze, meticuliusly shaped to mimic the guise of another. One of civilization's oldest superstitions is the belief that donning such masks would impart a sliver of the mimicked facebearer's power unto its wearer."

/obj/item/clothing/mask/rogue/facemask/bronze/anthro
	name = "bronze mask"
	icon_state = "bronzemask_snout"
	item_state = "bronzemask_snout"

/obj/item/clothing/mask/rogue/facemask/bronze/classic/anthro
	name = "bronze death mask"
	icon_state = "bronzemask_legacy_snout"
	item_state = "bronzemask_legacy_snout"

/obj/item/clothing/mask/rogue/facemask/hound
	name = "hound mask"
	icon_state = "imask_snout"
	max_integrity = 100
	blocksound = PLATEHIT
	break_sound = 'sound/foley/breaksound.ogg'
	drop_sound = 'sound/foley/dropsound/armor_drop.ogg'

	flags_inv = HIDEFACE|HIDESNOUT
	body_parts_covered = FACE
	block2add = FOV_BEHIND
	slot_flags = ITEM_SLOT_MASK|ITEM_SLOT_HIP
	experimental_onhip = TRUE
	smeltresult = /obj/item/ingot/iron

/obj/item/clothing/mask/rogue/facemask/psydonmask
	name = "psydonic mask"
	desc = "A silver mask, forever locked in a rigor of uncontestable joy. The Order of Saint Xylix can't decide on whether it's meant to represent Psydon's 'mirthfulness,' 'theatricality,' or the unpredictable melding of both."
	icon_state = "psydonmask"
	item_state = "psydonmask"

/obj/item/clothing/mask/rogue/facemask/steel/graggar
	name = "vicious jawmask"
	desc = "Shattered jaws, chipped teeth, sunken metal - fit for a skull of the same. It snarls in mimicry of the Sinistar's visage."
	icon_state = "graggarplatemask"
	body_parts_covered = MOUTH|NOSE
	flags_inv = HIDEFACE|HIDESNOUT

/obj/item/clothing/mask/rogue/facemask/steel/graggar/ComponentInitialize()
	AddComponent(/datum/component/cursed_item, TRAIT_HORDE, "ARMOR", "RENDERED ASUNDER")

/*
/obj/item/clothing/mask/rogue/facemask/prisoner
	name = "cursed mask"
	icon_state = "cursemask"
	desc = "An iron mask that seals around the head, making it impossible to remove. It seems to be enchanted with some kind of vile magic..."
	body_parts_covered = NONE //So that surgery can be done through the mask.
	var/active_item
	var/bounty_amount

/obj/item/clothing/mask/rogue/facemask/prisoner/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, CURSED_ITEM_TRAIT)

/obj/item/clothing/mask/rogue/facemask/prisoner/dropped(mob/living/carbon/human/user)
	. = ..()
	REMOVE_TRAIT(user, TRAIT_PACIFISM, "cursedmask")
	REMOVE_TRAIT(user, TRAIT_SPELLCOCKBLOCK, "cursedmask")
	if(QDELETED(src))
		return
	qdel(src)

/obj/item/clothing/mask/rogue/facemask/prisoner/proc/timerup(mob/living/carbon/human/user)
	REMOVE_TRAIT(user, TRAIT_PACIFISM, "cursedmask")
	REMOVE_TRAIT(user, TRAIT_SPELLCOCKBLOCK, "cursedmask")
	visible_message(span_warning("The cursed mask opens with a click, falling off of [user]'s face and clambering apart on the ground, their penance complete."))
	say("YOUR PENANCE IS COMPLETE.")
	for(var/name in GLOB.outlawed_players)
		if(user.real_name == name)
			GLOB.outlawed_players -= user.real_name
			priority_announce("[user.real_name] has completed their penance. Justice has been served in the eyes of Ravox.", "PENANCE", 'sound/misc/bell.ogg')
	playsound(src.loc, pick('sound/items/pickgood1.ogg','sound/items/pickgood2.ogg'), 5, TRUE)
	if(QDELETED(src))
		return
	qdel(src)


/obj/item/clothing/mask/rogue/facemask/prisoner/equipped(mob/living/user, slot)
	. = ..()
	if(active_item)
		return
	else if(slot == SLOT_WEAR_MASK)
		active_item = TRUE
		to_chat(user, span_warning("This accursed mask pacifies me!"))
		ADD_TRAIT(user, TRAIT_PACIFISM, "cursedmask")
		ADD_TRAIT(user, TRAIT_SPELLCOCKBLOCK, "cursedmask")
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
*/

/obj/item/clothing/mask/rogue/facemask/steel
	name = "steel mask"
	icon_state = "smask"
	max_integrity = ARMOR_INT_MASK_STEEL
	smeltresult = /obj/item/ingot/steel

/obj/item/clothing/mask/rogue/facemask/steel/hound
	name = "steel hound mask"
	desc = "A steel mask, made for those who have snouts, protecting the eyes, nose and muzzle while obscuring the face."
	icon_state = "smask_snout"

/obj/item/clothing/mask/rogue/facemask/steel/steppesman
	name = "steppesman war mask"
	desc = "A steel mask shaped like the face of a rather charismatic fellow! Pronounced cheeks, a nose, and a large mustache. Well, people outside of Aavnr don't think you'd look charismatic at all wearing this."
	max_integrity = ARMOR_INT_MASK_STEEL + 50
	icon_state = "steppemask"
	layer = HEAD_LAYER

/obj/item/clothing/mask/rogue/facemask/steel/steppesman/anthro
	name = "steppesman beast mask"
	desc = "A steel mask shaped like the face of a rather charismatic beastman! Pronounced cheeks, a nose, and small spikes for whiskers. Well, people outside of Aavnr don't think you'd look charismatic at all wearing this."
	icon_state = "steppemask_snout"

/obj/item/clothing/mask/rogue/facemask/goldmask
	is_gold = TRUE
	name = "Gold Mask"
	icon_state = "goldmask"
	max_integrity = ARMOR_INT_MASK_GOLD
	sellprice = 100
	smeltresult = /obj/item/ingot/gold

/obj/item/clothing/mask/rogue/facemask/silver
	name = "silver mask"
	desc = "A stern silver face, crowned with three prongs that fold away. Penitents wear such masks to hide their shame, and hunters to ward off things that dread the metal."
	icon_state = "silvermask"
	toggle_icon_state = FALSE
	max_integrity = ARMOR_INT_MASK_STEEL
	sellprice = 90
	smeltresult = /obj/item/ingot/silver
	is_silver = TRUE

/obj/item/clothing/mask/rogue/facemask/silver/examine(mob/user)
	. = ..()
	. += span_notice("Right-click to fold the prongs in or out.")

/// Folds the prongs in or out. Looks only, protection stays the same
/obj/item/clothing/mask/rogue/facemask/silver/attack_right(mob/user)
	..()
	var/folding = icon_state == initial(icon_state)
	icon_state = folding ? "silvermask_rimless" : initial(icon_state)
	playsound(src, folding ? 'sound/items/indexer_shut.ogg' : 'sound/items/indexer_open.ogg', 65, TRUE)
	update_icon()
	update_slot_icon()

/obj/item/clothing/mask/rogue/facemask/silver/decorative
	name = "tin mask"
	desc = "A stern face of thin tin, polished to pass for silver and crowned with three prongs that fold away. It hides its wearer well enough, but won't stop a blade or trouble a vampyre."
	armor = list("blunt" = 0, "slash" = 0, "stab" = 0, "piercing" = 0, "fire" = 0, "acid" = 0)
	block2add = null
	sellprice = 3
	smeltresult = null
	is_silver = FALSE

/obj/item/clothing/mask/rogue/facemask/yoruku_oni
	name = "oni mask"
	desc = "A wood mask carved in the visage of demons said to stalk the mountains of Kazengun."
	icon_state = "oni"

/obj/item/clothing/mask/rogue/facemask/yoruku_kitsune
	name = "kitsune mask"
	desc = "A wood mask carved in the visage of the fox spirits said to ply their tricks in the forests of Kazengun."
	icon_state = "kitsune"

/obj/item/clothing/mask/rogue/facemask/steel/kazengun
	name = "soldier's half-mask"
	desc = "\"The first lesson of war is that it would be better to live in peace.\""
	block2add = null
	body_parts_covered = MOUTH|NOSE
	max_integrity = ARMOR_INT_MASK_STEEL
	icon_state = "kazengunmouthguard"
	item_state = "kazengunmouthguard"

/obj/item/clothing/mask/rogue/facemask/steel/kazengun/full
	name = "ogre mask"
	desc = "\"The second lesson: Rich men have dreams. Poor men die to make them come true.\""
	block2add = FOV_BEHIND
	body_parts_covered = FACE
	max_integrity = ARMOR_INT_MASK_STEEL
	icon_state = "kazengunfaceguard"
	item_state = "kazengunfaceguard"

/obj/item/clothing/mask/rogue/shepherd
	name = "halfmask"
	icon_state = "shepherd"
	flags_inv = HIDEFACE|HIDEFACIALHAIR|HIDESNOUT
	block2add = null
	slot_flags = ITEM_SLOT_MASK|ITEM_SLOT_HIP
	toggle_icon_state = TRUE
	experimental_onhip = TRUE
	sewrepair = TRUE
	nudist_approved = TRUE
	adjust_states = /datum/clothing_adjust_state/pulled_down	//Standard mask
	adjust_sound = 'sound/foley/equip/rummaging-03.ogg'

/obj/item/clothing/mask/rogue/shepherd/shadowmask
	name = "purple halfmask"
	icon_state = "shadowmask"
	desc = "For when one wants to conceal their face while performing dastardly deeds in the name of the crown."

/obj/item/clothing/mask/rogue/shepherd/shadowmask/delf
	desc = "Tiny drops of white dye mark its front, not unlike teeth. A smile that leers from shadow."

/obj/item/clothing/mask/rogue/physician
	name = "plague mask"
	desc = "What better laboratory than the blood-soaked battlefield?"
	icon_state = "physmask"
	flags_inv = HIDEFACE|HIDEFACIALHAIR|HIDESNOUT
	body_parts_covered = FACE|EYES|MOUTH
	slot_flags = ITEM_SLOT_MASK|ITEM_SLOT_HIP
	sewrepair = TRUE
	salvage_result = /obj/item/natural/hide/cured
	salvage_amount = 1
	nudist_approved = TRUE
	colorable_color_slots = list("Primary" = "color")

/obj/item/clothing/mask/rogue/physician/head
	name = "head physician's mask"
	desc = "An important person, warrants the largest beak of them all."
	icon_state = "head_phys" // shoutout the_hotline for allowing me to use this sprites. I love you.


/obj/item/clothing/mask/rogue/physician/equipped(mob/living/carbon/user, slot)
	. = ..()
	if(slot == SLOT_WEAR_MASK)
		ADD_TRAIT(user, TRAIT_NOSTINK, "[type]")

/obj/item/clothing/mask/rogue/physician/dropped(mob/living/carbon/user)
	. = ..()
	REMOVE_TRAIT(user, TRAIT_NOSTINK, "[type]")

/obj/item/clothing/mask/rogue/skullmask
	name = "skull mask"
	desc = "A mask in the shape of a skull, designed to terrify."
	icon_state = "skullmask"
	max_integrity = ARMOR_INT_MASK_BONE
	blocksound = PLATEHIT
	break_sound = 'sound/foley/breaksound.ogg'
	drop_sound = 'sound/foley/dropsound/gen_drop.ogg'
	resistance_flags = FIRE_PROOF
	armor = ARMOR_PADDED_BAD
	flags_inv = HIDEFACE|HIDESNOUT
	body_parts_covered = FACE
	block2add = FOV_BEHIND
	slot_flags = ITEM_SLOT_MASK|ITEM_SLOT_HIP
	experimental_onhip = TRUE
	smeltresult = /obj/item/natural/bone
	salvage_result = /obj/item/natural/bone
	salvage_amount = 1
	nudist_approved = TRUE
	sewrepair = FALSE

/obj/item/clothing/mask/rogue/ragmask
	name = "rag mask"
	icon_state = "ragmask"
	flags_inv = HIDEFACE|HIDEFACIALHAIR|HIDESNOUT
	slot_flags = ITEM_SLOT_MASK|ITEM_SLOT_HIP
	toggle_icon_state = TRUE
	experimental_onhip = TRUE
	sewrepair = TRUE
	nudist_approved = TRUE
	colorable_color_slots = list("Primary" = "color")
	adjust_states = /datum/clothing_adjust_state/pulled_down
	adjust_sound = 'sound/foley/equip/rummaging-03.ogg'

/obj/item/clothing/mask/rogue/ragmask/red //predyed mask for NPCs
	color = CLOTHING_RED

/obj/item/clothing/mask/rogue/ragmask/azure  //predyed mask for gang
	color = CLOTHING_AZURE

/obj/item/clothing/mask/rogue/ragmask/black
	color = CLOTHING_BLACK

/obj/item/clothing/mask/rogue/lordmask/naledi
	name = "war scholar's mask"
	item_state = "naledimask"
	icon_state = "naledimask"
	desc = "Runes and wards, meant for daemons; the gold has somehow rusted in unnatural, impossible agony. The most prominent of these etchings is in the shape of the Naledian psycross. Armored to protect the wearer's face."
	max_integrity = ARMOR_INT_MASK_IRON
	armor = ARMOR_PLATE
	flags_inv = HIDEFACE|HIDESNOUT
	slot_flags = ITEM_SLOT_MASK|ITEM_SLOT_HIP
	sellprice = 0
/obj/item/clothing/mask/rogue/lordmask/naledi/ComponentInitialize()
	AddComponent(/datum/component/armour_filtering/positive, TRAIT_NALEDI, "naledi_mask")
	AddComponent(/datum/component/armour_filtering/positive, TRAIT_MAGEDEXTERITY)

/obj/item/clothing/mask/rogue/lordmask/naledi/build_worn_icon(default_layer = 0, default_icon_file = null, isinhands = FALSE, femaleuniform = NO_FEMALE_UNIFORM, override_state = null, female = FALSE, customi = null, sleeveindex, boobed_overlay = FALSE, icon/clip_mask = null)
	if(default_layer == BELT_LAYER)
		return
	return ..()

/obj/item/clothing/mask/rogue/lordmask/naledi/equipped(mob/living/user, slot)
	..()
	if(slot == SLOT_WEAR_MASK || slot == SLOT_HEAD)
		ADD_TRAIT(user, TRAIT_SANDSTORM_GOGGLES, CLOTHING_TRAIT)
		flags_inv = initial(flags_inv)
	else
		flags_inv = NONE
	user.rebuild_obscured_flags()
	user.update_fov_angles()

/obj/item/clothing/mask/rogue/lordmask/naledi/dropped(mob/living/user)
	..()
	REMOVE_TRAIT(user, TRAIT_SANDSTORM_GOGGLES, CLOTHING_TRAIT)
	flags_inv = initial(flags_inv)
	user.update_fov_angles()


/obj/item/clothing/mask/rogue/lordmask/naledi/sojourner
	name = "sojourner's mask"
	item_state = "naledimask"
	icon_state = "naledimask"
	desc = "A golden mask, gnarled by the sustained agonies of djinnic corruption; yet as long as its Naledian hexes endure, so too will its wearer. Hand-fitted shingles flank the sides to repel incoming strikes. </br>'..Clad with the stereotype of abruptly disappearing without any forewarning, the typical Sojourner is in constant pursuit of diversifying their erudition. One might arrive to learn the local witch's recipe of sanctifying atropa extract and spend yils in the community trying to master it, while another might work alongside the region's Orthodoxic chapter to slay a lycker lord in exchange for his archive, only to vanish the very next day..'"
	max_integrity = ARMOR_INT_MASK_IRON + 50
	armor = ARMOR_PLATE
	flags_inv = HIDEFACE|HIDESNOUT
	sellprice = 0

/obj/item/clothing/mask/rogue/lordmask/zizite
	name = "fateful visage"
	item_state = "zizomask"
	icon_state = "zizomask"
	desc = "To advance, at any cost."
	alternate_worn_layer = HOOD_LAYER
	max_integrity = ARMOR_INT_MASK_IRON + 50
	armor = ARMOR_PLATE
	flags_inv = HIDEFACE|HIDESNOUT
	sellprice = 0

/obj/item/clothing/mask/rogue/exoticsilkmask
	name = "exotic silk mask"
	icon_state = "exoticsilkmask"
	flags_inv = HIDEFACE|HIDEFACIALHAIR
	slot_flags = ITEM_SLOT_MASK|ITEM_SLOT_HIP
	sewrepair = TRUE
	toggle_icon_state = FALSE
	nudist_approved = TRUE
	salvage_result = /obj/item/natural/silk
	salvage_amount = 2
	adjust_states = /datum/clothing_adjust_state/pulled_down	//Standard mask
	adjust_sound = 'sound/foley/equip/rummaging-03.ogg'

/obj/item/clothing/mask/rogue/blindfold
	name = "blindfold"
	desc = "A strip of cloth tied around the eyes to block vision."
	icon_state = "blindfold"
	item_state = "blindfold"
	body_parts_covered = EYES
	sewrepair = TRUE
	tint = 3
	nudist_approved = TRUE
	mob_overlay_icon = 'icons/mob/clothing/eyes.dmi'
	icon = 'icons/obj/clothing/glasses.dmi'

/obj/item/clothing/mask/rogue/blindfold/fake
	desc = "A strip of cloth tied around the eyes. It's too transparent to block vision."
	tint = 0

/obj/item/clothing/mask/rogue/duelmask
	name = "duelist's mask"
	desc = "A black cloth mask for those masked duelists, doesn't grant any protection, but covers your eyes, and your identity... somehow."
	icon_state = "duelmask"
	flags_inv = HIDEFACE
	body_parts_covered = EYES
	slot_flags = ITEM_SLOT_MASK
	color = COLOR_ALMOST_BLACK
	detail_tag = "_detail"
	detail_color = COLOR_SILVER
	sewrepair = TRUE
	nudist_approved = TRUE

/obj/item/clothing/mask/rogue/horsey
	name = "head blinders"
	desc = "Keeps the wearer focused ahead. Made of reinforced leather."
	icon_state = "hblinders"
	item_state = "hblinders"
	body_parts_covered = HEAD
	sewrepair = TRUE

//gemcarved masks from Vanderlin

/obj/item/clothing/mask/rogue/facemask/carved
	name = "carved mask"
	icon_state = "ancientmask"
	desc = "You shouldn't be seeing this."
	max_integrity = ARMOR_INT_MASK_STONE
	blocksound = PLATEHIT
	break_sound = 'sound/foley/breaksound.ogg'
	drop_sound = 'sound/foley/dropsound/armor_drop.ogg'
	armor = ARMOR_PLATE
	flags_inv = HIDEFACE
	body_parts_covered = FACE
	block2add = FOV_BEHIND
	slot_flags = ITEM_SLOT_MASK|ITEM_SLOT_HIP
	anvilrepair = /datum/skill/craft/armorsmithing //Maybe these shouldn't be repairable, someone else can do that if they want.
	clothing_flags = CANT_SLEEP_IN
	sellprice = 70
	smeltresult = null
	salvage_result = null

/obj/item/clothing/mask/rogue/facemask/carved/jademask
	name = "jade mask"
	icon_state = "mask_jade"
	desc = "A jade mask that both conceals and protects the face."
	sellprice = 70

/obj/item/clothing/mask/rogue/facemask/carved/turqmask
	name = "cerulite mask"
	icon_state = "mask_turq"
	desc = "A cerulite mask that both conceals and protects the face."
	sellprice = 95

/obj/item/clothing/mask/rogue/facemask/carved/rosemask
	name = "rosestone mask"
	icon_state = "mask_rose"
	desc = "A rosestone mask that both conceals and protects the face."
	sellprice = 35

/obj/item/clothing/mask/rogue/facemask/carved/shellmask
	name = "shell mask"
	icon_state = "mask_shell"
	desc = "A shell mask that both conceals and protects the face."
	sellprice = 30

/obj/item/clothing/mask/rogue/facemask/carved/coralmask
	name = "heartstone mask"
	icon_state = "mask_coral"
	desc = "An heartstone mask that both conceals and protects the face."
	sellprice = 80

/obj/item/clothing/mask/rogue/facemask/carved/ambermask
	name = "amber mask"
	icon_state = "mask_amber"
	desc = "A amber mask that both conceals and protects the face."
	sellprice = 70

/obj/item/clothing/mask/rogue/facemask/carved/onyxamask
	name = "onyxa mask"
	icon_state = "mask_onyxa"
	desc = "An onyxa mask that both conceals and protects the face."
	sellprice = 50

/obj/item/clothing/mask/rogue/facemask/carved/opalmask
	name = "opal mask"
	icon_state = "mask_opal"
	desc = "An opal mask that both conceals and protects the face."
	sellprice = 100

/obj/item/clothing/mask/rogue/xylixmask
	name = "jester mask"
	item_state = "xylixmask"
	icon_state = "xylixmask"
	desc = "A ceramic mask, forever stuck with the joyful smile its patron god favors. Alt+RMB changes style, Shift+RMB toggles snout form, and Shift+MMB toggles identity concealment."
	max_integrity = ARMOR_INT_MASK_STONE
	armor = null
	resistance_flags = FIRE_PROOF
	flags_inv = HIDEFACE|HIDESNOUT
	body_parts_covered = FACE
	block2add = null
	slot_flags = ITEM_SLOT_MASK|ITEM_SLOT_HIP
	smeltresult = null
	anvilrepair = /datum/skill/craft/ceramics
	sewrepair = FALSE
	sellprice = 0
	var/hide_identity = TRUE
	var/next_honk = 0
	var/static/list/xylixmask_base_states = list("xylixmask", "xylixmask2", "xylixmask3", "xylixmask4", "xylixmask5", "xylixmask6")
	var/static/list/xylixmask_snout_states = list("xylixmask_snout", "xylixmask_snout2", "xylixmask_snout3", "xylixmask_snout4", "xylixmask_snout5", "xylixmask_snout6")
	var/static/list/xylixmask_special_states = list("xylixmask3", "xylixmask4", "xylixmask_snout3", "xylixmask_snout4")
	colorable_color_slots = list("Primary" = "color")

/obj/item/clothing/mask/rogue/xylixmask/proc/is_special_state()
	return (icon_state in xylixmask_special_states)

/obj/item/clothing/mask/rogue/xylixmask/proc/update_identity_flags(mob/user)
	flags_inv = hide_identity ? (HIDEFACE|HIDESNOUT) : NONE
	block2add = hide_identity ? FOV_BEHIND : null
	if(ishuman(loc))
		var/mob/living/carbon/human/H = loc
		H.update_inv_wear_mask()
		H.update_fov_angles()
		H.update_vision_cone()

/obj/item/clothing/mask/rogue/xylixmask/proc/toggle_identity(mob/user)
	hide_identity = !hide_identity
	update_identity_flags(user)
	to_chat(user, span_notice("I [hide_identity ? "conceal" : "reveal"] my identity with \the [src]."))
	return TRUE

/obj/item/clothing/mask/rogue/xylixmask/proc/apply_mask_style(style, mob/user)
	if(!style)
		return
	icon_state = style
	item_state = style
	update_icon()
	update_identity_flags(user)


/obj/item/clothing/mask/rogue/xylixmask/proc/open_style_menu(mob/user)
	var/list/states = xylixmask_base_states
	var/list/radial_choices = list()
	for(var/state in states)
		radial_choices[state] = icon(icon = 'icons/roguetown/clothing/masks.dmi', icon_state = state)

	var/choice = show_radial_menu(user, src, radial_choices, require_near = TRUE, tooltips = TRUE)
	if(!choice)
		return
	apply_mask_style(choice, user)

//pairs each style with its own snouted state via ShiftRMB, so the generic swap must not touch it
/obj/item/clothing/mask/rogue/xylixmask/is_snoutable()
	return FALSE

/obj/item/clothing/mask/rogue/xylixmask/AltRightClick(mob/user)
	if(!istype(user) || !user.canUseTopic(src, BE_CLOSE))
		return
	open_style_menu(user)

/obj/item/clothing/mask/rogue/xylixmask/ShiftRightClick(mob/user)
	if(!istype(user) || !user.canUseTopic(src, BE_CLOSE))
		return
	if(findtext(icon_state, "_snout"))
		var/snout_index = xylixmask_snout_states.Find(icon_state)
		if(!snout_index)
			return ..()
		var/base_state = xylixmask_base_states[snout_index]
		apply_mask_style(base_state, user)
		return
	var/base_index = xylixmask_base_states.Find(icon_state)
	if(!base_index)
		return ..()
	var/snout_state = xylixmask_snout_states[base_index]
	apply_mask_style(snout_state, user)
	return

/obj/item/clothing/mask/rogue/xylixmask/attack_right(mob/user)
	if(!is_special_state())
		return ..()
	if(world.time < next_honk)
		return
	next_honk = world.time + 1 SECONDS
	playsound(src, 'sound/misc/honkmask.ogg', 70, TRUE)
	to_chat(user, span_notice("The mask's nose is squeezed! It emits a squeaky honk."))
/obj/item/clothing/mask/rogue/xylixmask/dropped(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		hide_identity = initial(hide_identity)
		block2add = initial(block2add)
		H.update_fov_angles()
		H.update_vision_cone()
/obj/item/clothing/mask/rogue/xylixmask/MiddleClick(mob/user, params)
	if(!istype(user) || !user.canUseTopic(src, BE_CLOSE))
		return
	var/list/modifiers = params2list(params)
	if(modifiers["shift"])
		if(toggle_identity(user))
			return
	return ..()

/obj/item/clothing/mask/rogue/xylixmask/examine(mob/user)
	. = ..()
	. += span_notice("Alt+RMB opens the style radial menu.")
	. += span_notice("Shift+RMB toggles the snout version of the selected style.")
	. += span_notice("Shift+MMB toggles identity concealment.")
	. += span_notice("When using the harlequin styles: Right-click to honk.")

// Duelist Goggles = New invention that protects your eyes against critical hits +  doesn't hide your identity

/obj/item/clothing/mask/rogue/spectacles/duelist
	name = "iron duelist goggles"
	desc = "A rigid pair of protective goggles made for fencing bouts, shielding the eyes without concealing the face."
	icon_state = "iduelist"
	break_sound = "garrote_snap"
	blocksound = PLATEHIT
	max_integrity = ARMOR_INT_MASK_IRON_MAILLE
	body_parts_inherent = EYES//no peeling these
	armor = ARMOR_PLATE
	toggle_icon_state = TRUE
	anvilrepair = /datum/skill/craft/armorsmithing
	smeltresult = /obj/item/ash
	adjust_states = /datum/clothing_adjust_state/pulled_down	//Standard mask
	adjust_sound = 'sound/foley/equip/rummaging-03.ogg'

/obj/item/clothing/mask/rogue/spectacles/duelist/steel
	name = "steel duelist goggles"
	desc = "Steel duelist goggles forged for the most punishing exchanges. They guard the eyes while leaving pride and identity uncovered."
	icon_state = "sduelist"
	max_integrity = ARMOR_INT_MASK_STEEL_MAILLE

/obj/item/clothing/mask/rogue/spectacles/duelist/bronze
	name = "bronze duelist goggles"
	desc = "Bronze duelist goggles offering modest protection without obscuring one's features. Every victory deserves a witness."
	icon_state = "bduelist"
	armor = ARMOR_BRONZE
	max_integrity = ARMOR_INT_MASK_BRONZE + 50//worse protection than iron goggles so it gets a slight buff

// PADDED MASKS, pretty much like the sack mask except is looking PRETTIER + has a state that's rolled down to show your identity.

/obj/item/clothing/mask/rogue/facemask/padded
	name = "padded mask"
	desc = "A padded cloth mask with a visor, it will prevent bad smells more than damage."
	icon_state = "gambesonmask"
	blocksound = SOFTHIT
	break_sound = 'sound/foley/cloth_rip.ogg'
	drop_sound = 'sound/foley/dropsound/cloth_drop.ogg'
	max_integrity = ARMOR_INT_MASK_CLOTH
	armor = ARMOR_PADDED
	sewrepair = TRUE
	salvage_result = /obj/item/natural/fibers
	salvage_amount = 1
	smeltresult = /obj/item/ash
	colorable_color_slots = list("Primary" = "color")
	adjust_states = /datum/clothing_adjust_state/pulled_down
	adjust_sound = 'sound/foley/equip/rummaging-03.ogg'

/obj/item/clothing/mask/rogue/facemask/padded/ComponentInitialize()
	return

/obj/item/clothing/mask/rogue/facemask/leather
	name = "padded leather mask"
	desc = "A padded leather mask with a visor, it will prevent bad smells and some damage."
	icon_state = "leathermask"
	blocksound = SOFTHIT
	break_sound = 'sound/foley/cloth_rip.ogg'
	drop_sound = 'sound/foley/dropsound/chain_drop.ogg'
	max_integrity = ARMOR_INT_MASK_LEATHER //slightly more durable than the padded mask
	armor = ARMOR_LEATHER
	sewrepair = TRUE
	salvage_result = /obj/item/natural/hide/cured
	salvage_amount = 1
	smeltresult = /obj/item/ash
	colorable_color_slots = list("Primary" = "color")
	adjust_states = /datum/clothing_adjust_state/pulled_down
	adjust_sound = 'sound/foley/equip/rummaging-03.ogg'

/obj/item/clothing/mask/rogue/facemask/leather/ComponentInitialize()
	return

//chainmaille masks = pretty much like a normal mask except is made to protect against cutting damage instead of blunt damage.

/obj/item/clothing/mask/rogue/facemask/maille
	name = "iron chainmaille mask"
	desc = "A padded chainmaille mask that will protect against some damage and can be rolled down to show your identity."
	icon_state = "imaillemask"
	blocksound = CHAINHIT
	drop_sound = 'sound/foley/dropsound/chain_drop.ogg'
	pickup_sound = 'sound/foley/equip/equip_armor_chain.ogg'
	equip_sound = 'sound/foley/equip/equip_armor_chain.ogg'
	max_integrity = ARMOR_INT_MASK_IRON_MAILLE
	armor = ARMOR_MAILLE
	toggle_icon_state = TRUE
	adjust_states = /datum/clothing_adjust_state/pulled_down	//Standard mask
	adjust_sound = 'sound/foley/equip/chain_equip.ogg'

/obj/item/clothing/mask/rogue/facemask/maille/ComponentInitialize()
	return

/obj/item/clothing/mask/rogue/facemask/steel/maille
	name = "steel chainmaille mask"
	desc = "A padded chainmaille mask that will protect against some damage and can be rolled down to show your identity."
	icon_state = "smaillemask"
	blocksound = CHAINHIT
	drop_sound = 'sound/foley/dropsound/chain_drop.ogg'
	pickup_sound = 'sound/foley/equip/equip_armor_chain.ogg'
	equip_sound = 'sound/foley/equip/equip_armor_chain.ogg'
	max_integrity = ARMOR_INT_MASK_STEEL_MAILLE //maille's get less defense but more durability than fullplate masks
	armor = ARMOR_MAILLE
	toggle_icon_state = TRUE
	adjust_states = /datum/clothing_adjust_state/pulled_down	//Standard mask
	adjust_sound = 'sound/foley/equip/chain_equip.ogg'

/obj/item/clothing/mask/rogue/facemask/steel/maille/ComponentInitialize()
	return

/obj/item/clothing/mask/rogue/facemask/steel/maille/fluted
	name = "steel fluted chainmaille mask"
	desc = "A padded chainmaille mask that will protect against some damage and can be rolled down to show your identity. The fluted design is meant to deflect blows and increase durability."
	icon_state = "sflutedmask"
	adjust_states = /datum/clothing_adjust_state/pulled_down	//Standard mask
	adjust_sound = 'sound/foley/equip/chain_equip.ogg'

/obj/item/clothing/mask/rogue/facemask/maille/fluted
	name = "iron fluted chainmaille mask"
	desc = "A padded chainmaille mask that will protect against some damage and can be rolled down to show your identity. The fluted design is meant to deflect blows and increase durability."
	icon_state = "iflutedmask"
	adjust_states = /datum/clothing_adjust_state/pulled_down	//Standard mask
	adjust_sound = 'sound/foley/equip/chain_equip.ogg'

/obj/item/clothing/mask/rogue/spectacles/fancy/dark
	name = "fancy tinted spectacles"
	desc = "Delicate, thin-lensed spectacles of foreign make, their craft finer than most local wares. This variant has a darker tint to its lenses."
	icon_state = "glasses_dark"

/obj/item/clothing/mask/rogue/spectacles/monocle
	name = "silver monocle"
	desc = "A single lens in a silver rim, on a fine chain. Favoured by appraisers, and by those who wish to look like one."
	icon_state = "monocle"
	icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/masks.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/onmob/masks.dmi'
	max_integrity = 35
	sellprice = 3
	is_silver = TRUE
	toggle_icon_state = FALSE

/obj/item/clothing/mask/rogue/spectacles/monocle/examine(mob/user)
	. = ..()
	. += span_notice("Right-click to wear it on the other eye.")

/obj/item/clothing/mask/rogue/spectacles/monocle/attack_right(mob/user)
	..()
	swap_side()

/obj/item/clothing/mask/rogue/lordmask/naledi/lesser
	name = "naledian runed mask"
	desc = "Runes and wards, meant for daemons; the gold has somehow rusted in unnatural, impossible agony. The most prominent of these etchings is in the shape of the Naledian psycross. Lightly armored to protect the wearer's face."

/obj/item/clothing/mask/rogue/blindfold/psydon
	name = "blessed blindfold"
	desc = "You will not conquer. You will endure. In pain, you affirm the Architect's design."
	icon = 'modular_twilight_axis/icons/roguetown/clothing/masks.dmi'
	mob_overlay_icon = 'modular_twilight_axis/icons/roguetown/clothing/onmob/masks.dmi'
	icon_state = "psyblindfold"
	item_state = "psyblindfold"
	tint = 1

/obj/item/clothing/mask/rogue/eyepatch/fake
	desc = "An eyepatch, fitted for the right eye. It has an almost imperceptible gap so that you can see something."
	block2add = null
	icon = 'modular_twilight_axis/icons/roguetown/clothing/masks.dmi'
	mob_overlay_icon = 'modular_twilight_axis/icons/roguetown/clothing/onmob/masks.dmi'

/obj/item/clothing/mask/rogue/eyepatch/left/fake
	desc = "An eyepatch, fitted for the left eye. It has an almost imperceptible gap so that you can see something."
	block2add = null
	icon = 'modular_twilight_axis/icons/roguetown/clothing/masks.dmi'
	mob_overlay_icon = 'modular_twilight_axis/icons/roguetown/clothing/onmob/masks.dmi'

/obj/item/clothing/mask/rogue/facemask/xylixmask
	name = "xylixian mask"
	desc = "A ceramic mask, forever stuck with the joyful smile its patron god favors. While it will shatter easily from blows, its smug countenance shall taunt its foes."
	max_integrity = 50
	armor = null
	drop_sound = 'sound/foley/brickdrop.ogg'
	pickup_sound = 'sound/foley/brickdrop.ogg'
	icon = 'modular_twilight_axis/icons/roguetown/clothing/masks.dmi'
	mob_overlay_icon = 'modular_twilight_axis/icons/roguetown/clothing/onmob/masks.dmi'
	icon_state = "xylixmask"
	item_state = "xylixmask"
	detail_tag = "_l"
	altdetail_tag = "_r"
	colorable_color_slots = list("Primary" = "color", "Detail" = "detail_color", "AltDetail" = "altdetail_color")
	color = "#FFFFFF"
	detail_color = "#4756d8"
	altdetail_color = "#b8252c"
	anvilrepair = /datum/skill/craft/ceramics
	smeltresult = null

/obj/item/clothing/mask/rogue/facemask/xylixmask/Initialize(mapload)
	. = ..()
	update_icon()

/obj/item/clothing/mask/rogue/facemask/xylixmask/update_icon()
	cut_overlays()
	if(get_detail_tag())
		var/mutable_appearance/pic = mutable_appearance(icon, "[icon_state][detail_tag]")
		pic.appearance_flags = RESET_COLOR
		if(get_detail_color())
			pic.color = get_detail_color()
		add_overlay(pic)

	if(get_altdetail_tag())
		var/mutable_appearance/pic2 = mutable_appearance(icon, "[icon_state][altdetail_tag]")
		pic2.appearance_flags = RESET_COLOR
		if(get_altdetail_color())
			pic2.color = get_altdetail_color()
		add_overlay(pic2)

/obj/item/clothing/mask/rogue/faceveil
	name = "simple veil"
	desc = "A remarkably plain veil meant to conceal ones face... if you wore this, a gust of wind would be all it takes to reveal your identity."
	icon_state = "faceveil"
	flags_inv = HIDEFACE|HIDESNOUT
	toggle_icon_state = TRUE
	grid_width = 32
	grid_height = 32
	colorable_color_slots = list("Primary" = "color")
	icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/masks.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/onmob/masks.dmi'
	adjust_states = /datum/clothing_adjust_state/pulled_down
	adjust_sound = 'sound/foley/equip/rummaging-03.ogg'

/obj/item/clothing/mask/rogue/physician/feld
	name = "feldsher's mask"
	desc = "Tragedy, neutrality, and comedy; the guise of a master, tempered against the most sorrowful and sudden consequences of bad medicine."
	icon_state = "pestramask"
	item_state = "pestramask"
	icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/masks.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/onmob/masks.dmi'

/obj/item/clothing/mask/rogue/physician/phys
	name = "physicker's mask"
	desc = "A beaked guise, stuffed with herbs to keep one's humors unmarred during more grizzlesome labors."
	icon_state = "feldmask"
	item_state = "feldmask"
	icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/masks.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/onmob/masks.dmi'

/obj/item/clothing/mask/rogue/shepherd/shadowmask/spymaster
	name = "hand's halfmask"
	icon_state = "handmask"
	desc = "A sleek, contoured halfmask of silk."
	icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/masks.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/onmob/masks.dmi'

/obj/item/clothing/mask/rogue/spectacles/sglasses
	name = "smokey onyxa spectacles"
	desc = "Death has come to your little town, Sheriff. Now, you can either ignore it, or you can help me to stop it."
	icon_state = "sglasses"
	icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/masks.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/onmob/masks.dmi'

/obj/item/clothing/mask/rogue/spectacles/thin
	name = "thin-lensed spectacles"
	icon_state = "glassesa"
	icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/masks.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/onmob/masks.dmi'

/obj/item/clothing/mask/rogue/xylixmask/ceramic
	name = "ceramic mask"
	item_state = "ceramicmask"
	icon_state = "ceramicmask"
	desc = "An ivory ceramic mask, plain and vacant. What is a joke with a smile missing? Ever so drought of what used to be painted with colors and joy."
	icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/masks.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/onmob/masks.dmi'
	colorable_color_slots = list("Primary" = "color")

/obj/item/clothing/mask/rogue/xylixmask/weathered
	name = "weathered mask"
	item_state = "xylix_weathered"
	icon_state = "xylix_weathered"
	desc = "An ancient ceramic face. It looks weathered, the sort molded by Xylixian worshippers of many yils past. Even when cast aside, it feels like the hardened clay has never left your hands. As if it always finds a way back into your palms."

	max_integrity = 200
	icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/masks.dmi'
	mob_overlay_icon = 'modular_azurepeak/icons/clothing_port/roguetown/clothing/onmob/masks.dmi'

/obj/item/clothing/mask/rogue/nosechain
	name = "nosechain"
	desc = "A fashionable nose chain with two rings."
	toggle_icon_state = FALSE
	anvilrepair = /datum/skill/craft/armorsmithing
	sewrepair = FALSE
	resistance_flags = FIRE_PROOF
	nudist_approved = TRUE
	grid_width = 32
	grid_height = 32

/obj/item/clothing/mask/rogue/nosechain/examine(mob/user)
	. = ..()
	. += span_notice("Right-click to wear it on the other side.")

/obj/item/clothing/mask/rogue/nosechain/attack_right(mob/user)
	..()
	swap_side()

/obj/item/clothing/mask/rogue/nosechain/gold
	name = "gold nosechain"
	icon_state = "nosechain_g"
	item_state = "nosechain_g"
	sellprice = 60
	is_gold = TRUE

/obj/item/clothing/mask/rogue/nosechain/silver
	name = "silver nosechain"
	icon_state = "nosechain_s"
	item_state = "nosechain_s"
	sellprice = 45
	is_silver = TRUE

/obj/item/clothing/mask/rogue/chainveil
	name = "chain face veil"
	flags_inv = HIDEFACE
	anvilrepair = /datum/skill/craft/armorsmithing
	sewrepair = FALSE
	resistance_flags = FIRE_PROOF
	grid_width = 32
	grid_height = 32

/obj/item/clothing/mask/rogue/chainveil/gold
	name = "gold face veil"
	desc = "A veil made out of gold chains."
	icon_state = "veil_g"
	item_state = "veil_g"
	sellprice = 120
	smeltresult = /obj/item/ingot/gold
	is_gold = TRUE

/obj/item/clothing/mask/rogue/chainveil/silver
	name = "silver face veil"
	desc = "A veil made out of silver chains."
	icon_state = "veil_s"
	item_state = "veil_s"
	sellprice = 90
	smeltresult = /obj/item/ingot/silver
	is_silver = TRUE
