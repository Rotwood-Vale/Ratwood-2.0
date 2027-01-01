/obj/item/clothing/gloves/roguetown/elven_gloves
	name = "woad elven gloves"
	desc = "The insides are lined with soft, living leaves and soil. They wick away moisture easily."
	icon = 'icons/roguetown/clothing/special/race_armor.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/special/onmob/race_armor.dmi'
	icon_state = "welfhand"
	item_state = "welfhand"
	armor = ARMOR_LEATHER
	resistance_flags = FIRE_PROOF
	blocksound = SOFTHIT
	max_integrity = ARMOR_INT_SIDE_HARDLEATHER
	smeltresult = /obj/item/rogueore/coal
	anvilrepair = null
	sewrepair = TRUE
	heat_protection = HAND_LEFT | HAND_RIGHT
	max_heat_protection_temperature = BODYTEMP_HEAT_LEVEL_ONE_MAX

/// Dendor ritual variant of the woad elven gloves — grown from the Treefather's sanctified root.
/obj/item/clothing/gloves/roguetown/elven_gloves/druidic
	name = "blessed druid gloves"
	desc = "Gauntlets woven from roots nurtured by the Treefather's blessing. The living wood absorbs impacts and softens cuts that would otherwise tear through."
	armor = list("blunt" = 100, "slash" = 65, "stab" = 130, "piercing" = 20, "fire" = 0, "acid" = 0)

/obj/item/clothing/gloves/roguetown/elven_gloves/druidic/Initialize(mapload)
	. = ..()
	set_light(1, 1, 2, l_color = "#58C86A")
	add_filter("druid_blessed_glow", 2, list("type" = "outline", "color" = "#58C86A", "alpha" = 95, "size" = 1))

/obj/item/clothing/gloves/roguetown/elven_gloves/druidic/pickup(mob/user)
	. = ..()
	if(!istype(user, /mob/living/carbon/human))
		return
	var/mob/living/carbon/human/H = user
	if(H.patron?.type == /datum/patron/divine/dendor)
		return
	H.electrocute_act(30, src)
	H.mob_timers["kneestinger"] = world.time
	to_chat(H, span_warning("[name] rejects my grasp — only the Treefather's faithful may bear such a gift!"))

/obj/item/clothing/gloves/roguetown/bandages
	name = "bandages"
	desc = "Thickly-woven bandages that've been wrapped around the hands. It soaks up the sweat from your palm, strengthens your fists, and protects your knuckles from dislodged teeth."
	sleeved = 'icons/roguetown/clothing/onmob/gloves.dmi'
	icon = 'icons/roguetown/clothing/gloves.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/onmob/gloves.dmi'
	icon_state = "clothwraps"
	item_state = "clothwraps"
	armor = ARMOR_PADDED_BAD //Light padding — worse than leather gloves, but offers some cushioning.
	max_integrity = 200
	resistance_flags = FIRE_PROOF
	blocksound = SOFTHIT
	break_sound = 'sound/foley/cloth_rip.ogg'
	drop_sound = 'sound/foley/dropsound/cloth_drop.ogg'
	anvilrepair = null
	sewrepair = TRUE
	nudist_approved = TRUE
	salvage_result = /obj/item/natural/cloth
	unarmed_bonus = 3 //Light armor with good durability and a flat unarmed damage bonus. Loadout-selectable.
	cold_protection = HAND_LEFT | HAND_RIGHT
	min_cold_protection_temperature = BODYTEMP_COLD_LEVEL_ONE_MAX
	heat_protection = HAND_LEFT | HAND_RIGHT
	max_heat_protection_temperature = BODYTEMP_HEAT_LEVEL_ONE_MAX

/obj/item/clothing/gloves/roguetown/bandages/weighted
	name = "weighted bandages"
	desc = "Thickly-woven bandages that've been wrapped around the hands, fitted with padded knuckleweights. It soaks up the sweat from your palm, strengthens your fists, and protects your knuckles from dislodged teeth."
	unarmed_bonus = 5 //Craftable. Given to non-specialized Monks and other certain subclasses.

/obj/item/clothing/gloves/roguetown/bandages/pugilist
	name = "pugilistic bandages"
	desc = "Thickly-woven bandages that've been wrapped around the hands, fitted with alloyed knuckleweights. It soaks up the sweat from your palm, strengthens your fists, and protects your knuckles from dislodged teeth."
	unarmed_bonus = 7 //Non-craftable. Restricted to Monks who've specialized in unarmed combat, and nothing else.

/obj/item/clothing/gloves/roguetown/bandages/abboteer
	name = "abboteer's wraps"
	desc = "NODD 6:20... We must love everyone, regardless if they love us or not; guide them to brevity with a opened palm, nary-a-clenched fist."
	unarmed_bonus = 7
	unarmed_weapon_effects = TRUE
	is_silver = TRUE

/obj/item/clothing/gloves/roguetown/bandages/abboteer/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_PSYDONIAN,\
		silver_type = SILVER_PSYDONIAN,\
		added_force = 0,\
		added_blade_int = 0,\
		added_int = 50,\
		added_def = 0,\
	)

/obj/item/clothing/gloves/roguetown/bandages/weighted/caestus
	name = "caestus"
	desc = "An antique fighting glove fashioned from hard leather straps wrapped tightly around the hand. This pair was customized with gruesome-looking bronze spikes along the knuckles. Modifications like this are common among thespian performers; after all, a bloodless fight makes for lacking spectacle."
	icon_state = "caestus"
	item_state = "caestus"
	unarmed_bonus = 7
	armor = ARMOR_BRONZE
	max_integrity = ARMOR_INT_SIDE_BRONZE
	salvage_result = /obj/item/natural/hide/cured

/obj/item/clothing/gloves/roguetown/bandages/weighted/iconoclast
	name = "rontz-set caestus"
	desc = "We don't cotton to nobles around these parts, OH YEAH TASTE THE PAIN!"
	icon_state = "icono_caestus"
	item_state = "caestus"
	unarmed_bonus = 7
	armor = ARMOR_BRIGANDINE
	max_integrity = ARMOR_INT_SIDE_ANTAG
	salvage_result = /obj/item/roguegem/ruby

/obj/item/clothing/gloves/roguetown/bandages/weighted/iconoclast/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/cursed_item, TRAIT_COMMIE, "GLOVES")

// Knuckledusters — high damage, low durability gloves. +12 bonus but only 100 integrity vs bandages' 200.
/obj/item/clothing/gloves/roguetown/knuckles
	name = "steel knuckles"
	desc = "A mean looking pair of steel knuckles."
	icon = 'icons/roguetown/weapons/unarmed32.dmi'
	icon_state = "steelknuckle"
	mob_overlay_icon = 'icons/roguetown/clothing/onmob/gloves.dmi'
	w_class = WEIGHT_CLASS_SMALL
	armor = ARMOR_PADDED_BAD
	max_integrity = 100 //Small metal pieces — fragile under sustained parrying.
	anvilrepair = /datum/skill/craft/weaponsmithing
	smeltresult = /obj/item/ingot/steel
	unarmed_bonus = 12
	nudist_approved = TRUE
	resistance_flags = FIRE_PROOF

/obj/item/clothing/gloves/roguetown/knuckles/get_mechanics_examine(mob/user)
	. = ..()
	. += span_notice("Allows unarmed parrying, similar to bracers. Takes integrity damage when parrying.")

/obj/item/clothing/gloves/roguetown/knuckles/bronze
	name = "bronze knuckles"
	desc = "A mean looking pair of bronze knuckles. Mildly heavier than its steel counterpart, making it a solid defensive option, if less wieldy."
	icon_state = "bronzeknuckle"
	smeltresult = /obj/item/ingot/bronze

/obj/item/clothing/gloves/roguetown/knuckles/iron
	name = "iron knuckles"
	desc = "A mean looking pair of iron knuckles, not that good in quality but they do the job."
	icon = 'icons/roguetown/weapons/unarmed32.dmi'
	icon_state = "ironknuckle"
	mob_overlay_icon = 'icons/roguetown/clothing/onmob/gloves.dmi'
	w_class = WEIGHT_CLASS_SMALL
	armor = ARMOR_PADDED_BAD
	max_integrity = ARMOR_INT_SIDE_LEATHER -50 // 150 — small iron pieces, leather-tier durability
	anvilrepair = /datum/skill/craft/weaponsmithing
	smeltresult = /obj/item/ingot/iron
	unarmed_bonus = 7

/obj/item/clothing/gloves/roguetown/knuckles/psydon
	name = "psydonic knuckles"
	desc = "A simple piece of harm molded in a holy mixture of steel and silver, finished with three stumps - Psydon's crown - to crush the heretics' garments and armor into smithereens."
	icon_state = "psyknuckle"
	is_silver = TRUE
	smeltresult = /obj/item/ingot/silverblessed

/obj/item/clothing/gloves/roguetown/knuckles/silver
	name = "silver knuckles"
	desc = "A simple piece of harm that has been molded from pure silver, and further studded to stop errant strikes dead in their tracks. Though ostensibly holy, these heftsome knuckleweights are \
	more strongly associated with underground pugilistic tournaments; a solid right hook could drive more-than-enough force to blow a yeoman's jaw clean off."
	icon_state = "silverknuckle"
	is_silver = TRUE
	smeltresult = /obj/item/ingot/silver

/obj/item/clothing/gloves/roguetown/knuckles/silver/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_TENNITE\
	)

/obj/item/clothing/gloves/roguetown/knuckles/psydon/old
	name = "enduring knuckles"
	desc = "A simple piece of harm molded in a holy mixture of steel and silver, its holy blessing long since faded. You are HIS weapon, you needn't fear Aeon."
	icon_state = "opsyknuckle"
	is_silver = FALSE
	smeltresult = /obj/item/ingot/steel
	color = COLOR_FLOORTILE_GRAY

/obj/item/clothing/gloves/roguetown/knuckles/psydon/old/ComponentInitialize()
	return

/obj/item/clothing/gloves/roguetown/knuckles/decrepit
	name = "decrepit knuckles"
	desc = "A set of knuckles made of ancient metals, Aeon's grasp withers their form."
	icon_state = "aknuckle"
	max_integrity = 50 //Extra fragile — ancient and degraded.
	smeltresult = /obj/item/ingot/aaslag
	unarmed_bonus = 4

/obj/item/clothing/gloves/roguetown/knuckles/ancient
	name = "ancient knuckles"
	desc = "A set of knuckles made of ancient metals, Aeon's grasp has been lifted from their form."
	icon_state = "aknuckle"
	smeltresult = /obj/item/ingot/aaslag
	unarmed_bonus = 6

/obj/item/clothing/gloves/roguetown/knuckles/eora
	name = "close caress"
	desc = "Some times call for a more intimate approach."
	icon_state = "eoraknuckle"
	max_integrity = 150

/obj/item/clothing/gloves/roguetown/knuckles/ravox
	name = "\"Judge\" and \"Jury\""
	desc = "A pair of sanctified fighting gloves, bound in justiciar's red. An ancient design for the most primal form of censure.<br>The crime was terrible, the evidence is clear. Your peers consider all, for His court demands it. The sentence is read. Justice requires retribution. Justice requires you.<br>Break this demon, shatter this saint. Strike with sorrow, tearful condemner, and mourn the tragedy of the fool before you. This is the duty of the honourable, the deed of a killer. Justice stands immortal."
	icon_state = "ravoxknuckle"
	max_integrity = 150
	unarmed_bonus = 10

/obj/item/clothing/gloves/roguetown/knuckles/blacksteel
	name = "blacksteel knuckles"
	desc = "Take that, taste the pain!"
	icon_state = "bsknuckledusters"
	max_integrity = 200
	unarmed_bonus = 12
	smeltresult = /obj/item/ingot/blacksteel
