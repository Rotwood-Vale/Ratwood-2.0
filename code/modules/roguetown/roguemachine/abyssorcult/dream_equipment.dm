/obj/item/clothing/suit/roguetown/shirt/robe/abyssor_painter //thanks to ket for other abyssor clothing sprites
	slot_flags = ITEM_SLOT_ARMOR|ITEM_SLOT_SHIRT|ITEM_SLOT_CLOAK
	name = "rainfall robe"
	desc = "A long robe formed of many layers of thin, light fabric; designed not to become over-heavy \
	while waterlogged. \
	This robe is commonly worn by abyssorites that follow the path of the dream painter. \
	Said to have been dyed with paints from his dream in a pattern that resembles rainfall."
	body_parts_covered = CHEST|GROIN|ARMS|LEGS|VITALS
	icon_state = "rain"
	icon = 'icons/roguetown/clothing/special/abyssor.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/special/onmob/abyssor.dmi'
	boobed = TRUE
	color = null
	r_sleeve_status = SLEEVE_NORMAL
	l_sleeve_status = SLEEVE_NORMAL

/obj/item/clothing/suit/roguetown/shirt/robe/abyssor_painter/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/storage/concrete/roguetown/cloak)

/obj/item/clothing/suit/roguetown/shirt/robe/abyssor_painter_sea
	slot_flags = ITEM_SLOT_ARMOR|ITEM_SLOT_SHIRT|ITEM_SLOT_CLOAK
	name = "sea robe"
	desc = "A long robe formed of many layers of thin, light fabric; designed not to become over-heavy \
	while waterlogged. \
	This robe is commonly worn by abyssorites that follow the path of the dream painter. \
	Said to have been dyed with paints from his dream in a pattern that resembles the waves of the great blue."
	body_parts_covered = CHEST|GROIN|ARMS|LEGS|VITALS
	icon_state = "sea"
	icon = 'icons/roguetown/clothing/special/abyssor.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/special/onmob/abyssor.dmi'
	boobed = TRUE
	color = null
	r_sleeve_status = SLEEVE_NORMAL
	l_sleeve_status = SLEEVE_NORMAL

/obj/item/clothing/suit/roguetown/shirt/robe/abyssor_painter_sea/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/storage/concrete/roguetown/cloak)

/obj/item/clothing/suit/roguetown/shirt/robe/abyssor_leader
	slot_flags = ITEM_SLOT_ARMOR|ITEM_SLOT_SHIRT|ITEM_SLOT_CLOAK
	name = "sylveric robe"
	desc = "A long robe formed of many layers of thin, light fabric; designed not to become over-heavy \
	while waterlogged. \
	This robe is commonly worn by exalted abyssorites that follow the path of the dream painter. \
	Said to have been dyed with paints from his dream in a pattern that resembles the woes of His dream."
	body_parts_covered = CHEST|GROIN|ARMS|LEGS|VITALS
	icon_state = "leaderrobe"
	icon = 'icons/roguetown/clothing/special/abyssor.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/special/onmob/abyssor.dmi'
	boobed = TRUE
	color = null
	r_sleeve_status = SLEEVE_NORMAL
	l_sleeve_status = SLEEVE_NORMAL

/obj/item/clothing/suit/roguetown/shirt/robe/abyssor_leader/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/storage/concrete/roguetown/cloak)

/obj/item/clothing/head/roguetown/roguehood/abyssor_painter
	name = "quicksilver hood"
	desc = "A hood worn by the followers of Abyssor, with a unique spiral wrapping. How do they even see out of this? \
	It's said out of the many pigments of the dream, the most potent resembles quicksilver. \
	Hoods like these are designed to capture the fumes that are given off by the silvery paint... after completing certain rites."
	color = null
	icon_state = "silverhood"
	item_state = "silverhood"
	icon = 'icons/roguetown/clothing/special/abyssor.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/special/onmob/abyssor.dmi'
	blocksound = SOFTHIT
	body_parts_covered = NECK|HAIR|EARS|HEAD
	armor = ARMOR_PADDED //gambeson for head
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK
	dynamic_hair_suffix = ""
	edelay_type = 1
	adjustable = CAN_CADJUST
	toggle_icon_state = TRUE
	max_integrity = 180
	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1

/obj/item/clothing/head/roguetown/helmet/heavy/abyssor_painter
	name = "sylveric helmet"
	desc = "Much like the accompanying robes, this sylveric-based creation serves to obscure the wearer. \
	Whether to hide the wearer's horrifically mutated visage as per the rumors surrounding the enigmatic voice of Abyssor. \
	Or to hide a less than imposing, dashing dark elf that would undermine the painter's authority. \
	It doesn't seem to be as sturdy as a dreamwalker's creations. \
	Somehow it allows the wearer to view through it clearly, though the thin, flaky metal hardly seems protective as a result."
	icon = 'icons/roguetown/clothing/special/abyssor.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/special/onmob/abyssor.dmi'
	icon_state = "leaderhelm"
	flags_inv = HIDEEARS|HIDEFACE|HIDEHAIR|HIDESNOUT
	body_parts_covered = FULL_HEAD
	adjustable = CANT_CADJUST
	smeltresult = null
	// Given it's dream-metal, allows dreamwalkers to repair this... should they pilfer it.
	item_flags = DREAM_ITEM
	armor_class = ARMOR_CLASS_LIGHT
	max_integrity = ARMOR_INT_HELMET_HARDLEATHER
	armor = ARMOR_PADDED
	block2add = null
	var/sleek = FALSE

/obj/item/clothing/head/roguetown/helmet/heavy/abyssor_painter/attack_self(mob/user)
	..()
	sleek = !sleek
	to_chat(user, span_notice("You adjust [src] [sleek ? "into a sleek" : "back to its standard"] configuration."))
	update_icon()
	if(loc == user && ishuman(user))
		var/mob/living/carbon/human/human_user = user
		human_user.update_inv_head()

/obj/item/clothing/head/roguetown/helmet/heavy/abyssor_painter/build_worn_icon(default_layer, default_icon_file, isinhands, femaleuniform, override_state, female, customi, sleeveindex, boobed_overlay, icon/clip_mask)
	if(sleek)
		female = TRUE // the 'sleek' sprite is a _f sprite, but mob/living/carbon/human/update_inv_head always passes FALSE to 'female' and therefore never uses it!
	return ..()

/obj/item/rogueweapon/huntingknife/paint
	name = "painted knife"
	desc = "A simple functional knife made out of paints hardened into a pointy edge. It seems to be able to be used to attune itself with magical paints."
	icon_state = "paint_dagger"
	icon = 'icons/roguetown/weapons/dream_weapons.dmi'
	item_state = "paint_dagger"
	COOLDOWN_DECLARE(enchant_cooldown)

/obj/item/rogueweapon/huntingknife/paint/attack_self(mob/user)
	. = ..()
	if(.)
		return TRUE

	if(!COOLDOWN_FINISHED(src, enchant_cooldown))
		var/time_left = COOLDOWN_TIMELEFT(src, enchant_cooldown) / (1 MINUTES)
		var/minutes_left = round(time_left, 0.1)
		to_chat(user, span_warning("[src] feels inert. It will take about [minutes_left] more minute\s before it can be empowered again."))
		return TRUE

	if(AddComponent(/datum/component/umbral_enchant, user))
		visible_message(span_purple("[src]'s aura turns purple, oozing thick droplets of paint."), span_purple("The [src] in my hand starts oozing abyssal paint."))
		COOLDOWN_START(src, enchant_cooldown, 2 MINUTES)
		return TRUE
	else
		to_chat(user, span_warning("[src] fails to take the abyssal enchantment!"))
		return FALSE

/obj/item/rogueweapon/huntingknife/paint/examine(mob/user)
	. = ..()
	if(!COOLDOWN_FINISHED(src, enchant_cooldown))
		var/time_left = COOLDOWN_TIMELEFT(src, enchant_cooldown) / (1 MINUTES)
		var/minutes_left = round(time_left, 0.1)
		. += span_notice("It feels inert. About [minutes_left] more minute\s required before it can ooze paint again.")
	else
		. += span_notice("Focusing on it feels like it could empower the blade with abyssal energy.")

/obj/item/rogueweapon/woodstaff/quarterstaff/steel/paint
	name = "sacred paintbrush"
	desc = "A divine paintbrush of a comical size. The blunt end is quite serviceable as an offensive implement, whilst the brush end lets Abyssorite painted harness their miracles."
	icon_state = "brush"
	icon = 'icons/roguetown/weapons/dream_weapons64.dmi'
	item_state = "brush"
	gripped_intents = list(/datum/intent/spear/bash/ranged/quarterstaff, /datum/intent/spear/thrust/quarterstaff, /datum/intent/spear/cut, /datum/intent/spear/cut/glaive/sweep)
	alt_grips = list(/datum/alt_grip/painting)
	// Meant to be slightly better than a normal steel Qstaff, worse than silver/bsteel however.
	max_integrity = 225
	special = /datum/special_intent/ground_smash/paint_line

/obj/item/rogueweapon/woodstaff/quarterstaff/steel/paint_heal
	name = "sacred paintbrush"
	desc = "A divine paintbrush of a comical size. The blunt end is quite serviceable as an offensive implement, whilst the brush end lets Abyssorite painted harness their miracles."
	icon_state = "brush_heal"
	icon = 'icons/roguetown/weapons/dream_weapons64.dmi'
	item_state = "brush_heal"
	gripped_intents = list(/datum/intent/spear/bash/ranged/quarterstaff, /datum/intent/spear/thrust/quarterstaff, /datum/intent/spear/cut, /datum/intent/spear/cut/glaive/sweep)
	alt_grips = list(/datum/alt_grip/painting)
	// More defense oriented than the other one.
	force_wielded = 22
	max_integrity = 275
	special = /datum/special_intent/ground_smash/paint_line/healing

/obj/item/rogueweapon/woodstaff/quarterstaff/steel/paint/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	var/datum/intent/spear/cast/paint/paint_intent = user.used_intent
	if(!istype(paint_intent))
		return ..()
	paint_intent.start_painting(user, target, proximity_flag)

/obj/item/rogueweapon/woodstaff/quarterstaff/steel/paint_heal/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	var/datum/intent/spear/cast/paint/paint_intent = user.used_intent
	if(!istype(paint_intent))
		return ..()
	paint_intent.start_painting(user, target, proximity_flag)

/obj/effect/spawner/lootdrop/roguetown/random_paint_staff
	icon_state = "cot"
	loot = list(
		/obj/item/rogueweapon/woodstaff/quarterstaff/steel/paint = 1,
		/obj/item/rogueweapon/woodstaff/quarterstaff/steel/paint_heal = 1
	)
	lootcount = 1

/datum/special_intent/ground_smash/paint_line
	name = "Paint Wave"
	desc = "Swings downward, sending a 6-tile line of abyssal paint cascading forward. Struck targets are off-balanced and slowed. Leaves a trail of spiked ink that pierces those who tread upon it."
	// 6 tiles straight ahead with 0.1s staggering
	tile_coordinates = list(
		list(0, 0, 0 SECONDS),
		list(0, 1, 0.1 SECONDS),
		list(0, 2, 0.2 SECONDS),
		list(0, 3, 0.3 SECONDS),
		list(0, 4, 0.4 SECONDS),
		list(0, 5, 0.5 SECONDS)
	)
	var/trail_type = /obj/effect/ink_trail/evil

/datum/special_intent/ground_smash/paint_line/healing
	desc = "Swings downward, sending a 6-tile line of abyssal paint cascading forward. Struck targets are off-balanced and slowed. Leaves a trail of healing ink that mends even those without paint affinity."
	trail_type = /obj/effect/ink_trail/healing

/datum/special_intent/ground_smash/paint_line/apply_hit(turf/target_turf)
	. = ..()

	if(!isopenturf(target_turf))
		return

	var/obj/effect/ink_trail/old_trail = locate(/obj/effect/ink_trail) in target_turf
	if(old_trail)
		qdel(old_trail)

	var/obj/effect/ink_trail/trail = new trail_type(target_turf, howner)
	if(howner)
		trail.caster_ref = WEAKREF(howner)
		trail.duration = HAS_TRAIT(howner, TRAIT_INK_AFFINITY) ? 15 SECONDS : 8 SECONDS

/datum/alt_grip/painting
	name = "painting grip"
	two_handed = TRUE
	grip_intents = list(
		/datum/intent/spear/cast/paint/paint_harm,
		/datum/intent/spear/cast/paint/paint_heal,
		/datum/intent/spear/cast/paint/paint_restore
	)

/datum/intent/spear/cast/paint
	var/trail_type = /obj/effect/ink_trail/evil
	var/paint_delay = 2 SECONDS
	var/paint_cost = 25
	var/painting = FALSE

/datum/intent/spear/cast/paint/proc/start_painting(mob/living/user, atom/target, proximity_flag)
	if(painting || !proximity_flag)
		return
	var/turf/T = get_turf(target)
	if(!isopenturf(T))
		return
	painting = TRUE
	user.visible_message(span_notice("[user] begins painting the ground with [masteritem]."), span_notice("I begin painting the ground, holding still..."))
	var/completed = do_after(user, paint_delay)
	painting = FALSE
	if(!completed || !isopenturf(T))
		return
	user.stamina_add(paint_cost)
	var/obj/effect/ink_trail/old_trail = locate(/obj/effect/ink_trail) in T
	if(old_trail)
		qdel(old_trail)
	var/obj/effect/ink_trail/trail = new trail_type(T, user)
	trail.caster_ref = WEAKREF(user)
	trail.duration = HAS_TRAIT(user, TRAIT_INK_AFFINITY) ? 15 SECONDS : 8 SECONDS

/datum/intent/spear/cast/paint/paint_harm
	name = "spiking stroke"
	icon_state = "inimpale"
	desc = "Stand still to paint a puddle of spiked ink on the targeted tile. Tiring, and interrupted by moving."
	trail_type = /obj/effect/ink_trail/evil

/datum/intent/spear/cast/paint/paint_heal
	name = "healing stroke"
	icon_state = "inbless"
	desc = "Stand still to paint a puddle of healing ink on the targeted tile. Tiring, and interrupted by moving."
	trail_type = /obj/effect/ink_trail/healing

/datum/intent/spear/cast/paint/paint_restore
	name = "restorative stroke"
	icon_state = "insplash"
	desc = "Stand still to paint a puddle of invigorating ink on the targeted tile. Tiring, and interrupted by moving."
	trail_type = /obj/effect/ink_trail/invigorating

/obj/item/dream_material/parchment_abyssal
	name = "abyssal parchment"
	desc = "A piece of paper engraved with words that swirl rather than flow."
	icon_state = "scroll"

/obj/item/dream_material/parchment_abyssal/attack_self(mob/user)
	. = ..()
	if(.)
		return TRUE

	if(!ishuman(user))
		return

	var/mob/living/carbon/human/human_user = user
	if(human_user.can_speak_in_language(/datum/language/abyssal))
		to_chat(human_user, span_warning("You already understand the abyssal text written upon [src]."))
		return TRUE

	to_chat(human_user, span_purple("You begin to study the scroll, it's almost as if the words engrave themselves onto your mind's eye."))
	if(!do_after(human_user, 8 SECONDS))
		to_chat(human_user, span_warning("You lose focus on the scroll."))
		return TRUE

	human_user.grant_language(/datum/language/abyssal)
	to_chat(human_user, span_purple("As you study the abyssal script, the guttural tones of the Abyssal language suddenly make sense to you."))
	visible_message(span_notice("[human_user] studies [src], their eyes glowing briefly as they absorb the knowledge of the scroll."))
	qdel(src)
	return TRUE

/obj/item/dream_material/parchment_abyssal/examine(mob/user)
	. = ..()
	. += span_purple("Using this item will decipher its ancient text, granting you knowledge of the Abyssal tongue.")

/obj/item/natural/worms/dream
	name = "painted bait"
	desc = "A dreamlike bait that glimmers with Abyssor's sacred paint."
	baitpenalty = 5
	isbait = TRUE
	fishingMods = list(
		"commonFishingMod" = 0.8,
		"rareFishingMod" = 1.2,
		"treasureFishingMod" = 1.1,
		"trashFishingMod" = 0.5,
		"dangerFishingMod" = 1.2,
		"ceruleanFishingMod" = 0
	)
