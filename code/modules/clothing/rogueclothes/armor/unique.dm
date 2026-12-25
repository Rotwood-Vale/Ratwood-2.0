/obj/item/clothing/suit/roguetown/shirt/robe/spellcasterrobe
	slot_flags = ITEM_SLOT_ARMOR
	name = "spellsinger robes"
	desc = "A set of reinforced, leather-padded robes worn by spellblades."
	body_parts_covered = COVERAGE_ALL_BUT_HANDFEET
	armor = ARMOR_LEATHER
	armor_class = ARMOR_CLASS_LIGHT
	icon_state = "spellcasterrobe"
	icon = 'icons/roguetown/clothing/armor.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/onmob/armor.dmi'
	sleeved = null
	color = null
	r_sleeve_status = SLEEVE_NORMAL
	l_sleeve_status = SLEEVE_NORMAL
	cold_protection = CHEST | GROIN | ARM_LEFT | ARM_RIGHT
	min_cold_protection_temperature = BODYTEMP_COLD_LEVEL_ONE_MAX
	heat_protection = CHEST | GROIN | ARM_LEFT | ARM_RIGHT
	max_heat_protection_temperature = BODYTEMP_HEAT_LEVEL_ONE_MAX

/obj/item/clothing/suit/roguetown/armor/basiceast
	name = "simple dopo robe"
	desc = "A dirty dopo robe with white lapels. Can be upgraded through the use of a tailor to increase its integrity and protection."
	icon_state = "eastsuit3"
	item_state = "eastsuit3"
	sleeved = 'icons/roguetown/clothing/onmob/helpers/sleeves_armor.dmi'
	break_sound = 'sound/foley/cloth_rip.ogg'
	drop_sound = 'sound/foley/dropsound/cloth_drop.ogg'
	body_parts_covered = COVERAGE_ALL_BUT_HANDFEET
	armor = ARMOR_LEATHER
	blocksound = SOFTHIT
	sewrepair = TRUE
	nodismemsleeves = TRUE
	sellprice = 20
	armor_class = ARMOR_CLASS_LIGHT
	allowed_race = NON_DWARVEN_RACE_TYPES
	flags_inv = HIDEBOOB|HIDECROTCH

//less integrity than a leather cuirass, incredibly weak to blunt damage - great against slash - standard leather value against stab
//the intent for these armors is to create specific weaknesses/strengths for people to play with

/obj/item/clothing/suit/roguetown/armor/basiceast/crafteast
	name = "decorated dopo robe"
	desc = "A dopo robe with a red tassel. Leather inlays are sewn in. It looks sturdier than a simple robe."
	icon_state = "eastsuit2"
	item_state = "eastsuit2"
	armor = ARMOR_LEATHER // Makes it the equivalence of studded with less integrity and better armor 
	max_integrity = ARMOR_INT_CHEST_LIGHT_MEDIUM

//craftable variation of eastsuit, essentially requiring the presence of a tailor with relevant materials
//still weak against blunt

/obj/item/clothing/suit/roguetown/armor/basiceast/mentorsuit
	name = "old dopo robe"
	desc = "The scars on your body were once stories of strength and bravado."
	icon_state = "eastsuit1"
	item_state = "eastsuit1"
	sleeved = 'icons/roguetown/clothing/onmob/helpers/sleeves_armor.dmi'
	armor = ARMOR_LEATHER 
	max_integrity = ARMOR_INT_CHEST_LIGHT_MEDIUM

/obj/item/clothing/suit/roguetown/armor/basiceast/mentorsuit/decorative
	name = "decorative mentor robe"
	desc = "An old dopo robe worn purely for its eastern style."
	armor = list("blunt" = 0, "slash" = 0, "stab" = 0, "piercing" = 0, "fire" = 0, "acid" = 0)


/obj/item/clothing/suit/roguetown/armor/basiceast/captainrobe
	name = "foreign robes"
	desc = "Flower-styled robes, said to have been infused with magical protection. The Merchant Guild says that this is from the southern Kazengite region."
	icon_state = "eastsuit4"
	item_state = "eastsuit4"
	armor = ARMOR_LEATHER
	max_integrity = ARMOR_INT_CHEST_LIGHT_MASTER + 25 // Head Honcho gets a buff
	sellprice = 25

/obj/item/clothing/suit/roguetown/armor/basiceast/captainrobe/decorative
	name = "decorative flowery robe"
	desc = "Flower-styled robes worn purely for their eastern style."
	armor = list("blunt" = 0, "slash" = 0, "stab" = 0, "piercing" = 0, "fire" = 0, "acid" = 0)

// this robe spawns on a role that offers no leg protection nor further upgrades to the loadout, in exchange for better roundstart gear

/obj/item/clothing/suit/roguetown/armor/plate/elven_plate
	name = "woad elven plate"
	desc = "An assembly of thickly woven trunk, bound together by ancient song and tool of the oldest elven druids. It still creaks and weeps with forlorn reminiscence of a bygone era. It looks like only Elves can fit in it."
	allowed_race = list(/datum/species/elf/wood, /datum/species/human/halfelf, /datum/species/elf/dark, /datum/species/elf)
	armor = ARMOR_BLACKOAK
	body_parts_covered = COVERAGE_ALL_BUT_HANDFEET
	icon = 'icons/roguetown/clothing/special/race_armor.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/special/onmob/race_armor.dmi'
	icon_state = "welfchest"
	item_state = "welfchest"
	anvilrepair = /datum/skill/craft/carpentry
	smeltresult = /obj/item/rogueore/coal
	smelt_bar_num = 4
	blocksound = SOFTHIT
	armor_class = ARMOR_CLASS_MEDIUM

/obj/item/clothing/suit/roguetown/armor/plate/elven_plate/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/item_equipped_movement_rustle, SFX_WOOD_ARMOR)


/obj/item/clothing/suit/roguetown/armor/plate/elven_plate/light
	name = "woad elven maille"
	desc = "An assembly of woven trunk, bound together by ancient song and tool of the oldest elven druids. It still creaks and weeps with forlorn reminiscence of a bygone era. It looks like only Elves can fit in it."
	icon_state = "welfchestalt"
	item_state = "welfchestalt"
	armor_class = ARMOR_CLASS_LIGHT
	max_integrity = ARMOR_INT_CHEST_LIGHT_MEDIUM //-27 % durability hit
	body_parts_covered = CHEST | VITALS | LEGS

/obj/item/clothing/suit/roguetown/armor/leather/studded/bikini/horsey
	name = "harness corset"
	desc = "A tight-fitting leather bodice reinforced for protection."
	icon_state = "hcorset"
	item_state = "hcorset"
	slot_flags = ITEM_SLOT_ARMOR|ITEM_SLOT_SHIRT
	boobed = TRUE
	flags_inv = 0

//Gronn
/obj/item/clothing/suit/roguetown/armor/kurche
	slot_flags = ITEM_SLOT_ARMOR
	name = "Kurche"
	desc = "Pieces of Iron Plates and Leathers that protect the vitals."
	body_parts_covered = COVERAGE_ALL_BUT_HANDLEGS
	icon_state = "kurche"
	armor = ARMOR_PLATE	//Essentially really good stab/slash prot, some prot against projectiles too
	blocksound = CHAINHIT
	drop_sound = 'sound/foley/dropsound/chain_drop.ogg'
	max_integrity = 325	//Oh Lord 25 More Integrity Egads !
	anvilrepair = /datum/skill/craft/armorsmithing
	smeltresult = /obj/item/ingot/iron
	armor_class = ARMOR_CLASS_MEDIUM	//a bit heavier therefore!

/obj/item/clothing/suit/roguetown/armor/leather/Huus_quyaq
	name = "Huus quyaq"
	desc = "Armor made of leather plates."
	icon_state = "huus"
	item_state = "huus"
	armor = ARMOR_LEATHER
	blocksound = SOFTHIT
	slot_flags = ITEM_SLOT_ARMOR
	body_parts_covered = CHEST|GROIN|LEGS|VITALS
	break_sound = 'sound/foley/cloth_rip.ogg'
	drop_sound = 'sound/foley/dropsound/cloth_drop.ogg'
	sewrepair = TRUE
	armor_class = ARMOR_CLASS_LIGHT

/obj/item/clothing/armor/bellyriding_harness
	name = "bellyriding harness"
	desc = "A reinforced strap harness built to secure a restrained partner against your torso."
	icon = 'icons/clothing/armor/armor.dmi'
	mob_overlay_icon = 'icons/clothing/armor/onmob/armor.dmi'
	icon_state = "bellyriding_harness"
	item_state = "bellyriding_harness"
	slot_flags = ITEM_SLOT_ARMOR
	body_parts_covered = CHEST|VITALS
	strip_delay = 7 SECONDS

/obj/item/clothing/armor/bellyriding_harness/equipped(mob/user, slot, initial)
	. = ..()
	if(ishuman(loc) && (slot & ITEM_SLOT_ARMOR))
		var/mob/living/carbon/human/wearer = loc
		wearer.AddComponent(/datum/component/bellyriding, src)
	else if(ishuman(loc))
		var/mob/living/carbon/human/wearer = loc
		var/datum/component/bellyriding/comp = wearer.GetComponent(/datum/component/bellyriding)
		if(comp)
			qdel(comp)

/obj/item/clothing/armor/bellyriding_harness/dropped(mob/user)
	. = ..()
	if(ishuman(user))
		var/mob/living/carbon/human/wearer = user
		var/datum/component/bellyriding/comp = wearer.GetComponent(/datum/component/bellyriding)
		if(comp)
			qdel(comp)
