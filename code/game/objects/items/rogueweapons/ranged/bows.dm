//intent datums ฅ^•ﻌ•^ฅ

/// Seconds at full draw before holding starts to drain stamina.
#define BOW_HOLD_GRACE (1 SECONDS)
/// Fraction of the hold drain removed per bow skill level.
#define BOW_HOLD_DRAIN_SKILL_REDUCTION 0.1

/// Shared hold drain for bow intents: free for a moment after reaching full draw, then reduced by bow skill.
/proc/bow_hold_drain(datum/intent/bow_intent, held_for)
	if(held_for < BOW_HOLD_GRACE)
		return 0
	var/skill = bow_intent.mastermob ? bow_intent.mastermob.get_skill_level(/datum/skill/combat/bows) : 0
	return max(0, bow_intent.chargedrain * (1 - (BOW_HOLD_DRAIN_SKILL_REDUCTION * skill)))

/datum/intent/shoot/bow
	chargetime = 1 //used for edge cases only, /datum/intent/shoot/bow/get_chargetime handles the actual number
	chargedrain = 2
	charging_slowdown = 3
	ease_off_on_exhaust = TRUE

/datum/intent/shoot/bow/get_chargedrain(held_for = 0)
	return bow_hold_drain(src, held_for)

/datum/intent/shoot/bow/can_charge(atom/clicked_object)
	if(mastermob?.get_num_arms(FALSE) < 2 || mastermob.get_inactive_held_item())
		to_chat(mastermob, span_warning("I need a free hand to draw [masteritem]!"))
		return FALSE
	if(istype(clicked_object, /obj/item/quiver) && istype(mastermob?.get_active_held_item(), /obj/item/gun/ballistic))
		return FALSE

	return TRUE

/datum/intent/shoot/bow/prewarning()
	if(mastermob)
		mastermob.visible_message(span_warning("[mastermob] draws [masteritem]!"))
		playsound(mastermob, pick('sound/combat/Ranged/bow-draw-01.ogg'), 100, FALSE)

/datum/intent/shoot/bow/get_chargetime() //this handles how long it takes for us to fully aim our bow. damage is handled below in /obj/item/gun/ballistic/revolver/grenadelauncher/bow/process_fire
	if(mastermob && chargetime)
		var/newtime = 0
		newtime = ((newtime + 10) - (mastermob.get_skill_level(/datum/skill/combat/bows) * (2)))
		if(strength_check == TRUE)
			newtime = ((newtime + 10) - (mastermob.STASTR / 2))
		else
			newtime = newtime
		newtime = ((newtime + 20) - (mastermob.STAPER))
		if(newtime > 1)
			return newtime //this value is how fast we can accurately shoot a bow. most builds will turn up with about 6 - 12 on non heavy bows.
		else
			return 1 //our floor for how quickly you can fire an accurate shot if you somehow break the calcs above. you need about 18 PER and master bows to reach this
	else
		return chargetime //if a bow somehow gets drawn by something that doesn't fulfill the above we can use the intent value

/datum/intent/shoot/bow/heavy
	strength_check = TRUE

/datum/intent/arc/bow
	chargetime = 1
	chargedrain = 2
	charging_slowdown = 3
	ease_off_on_exhaust = TRUE

/datum/intent/arc/bow/get_chargedrain(held_for = 0)
	return bow_hold_drain(src, held_for)

/datum/intent/arc/bow/can_charge(atom/clicked_object)
	if(mastermob?.get_num_arms(FALSE) < 2 || mastermob.get_inactive_held_item())
		to_chat(mastermob, span_warning("I need a free hand to draw [masteritem]!"))
		return FALSE
	if(istype(clicked_object, /obj/item/quiver) && istype(mastermob?.get_active_held_item(), /obj/item/gun/ballistic))
		return FALSE
	return TRUE

/datum/intent/arc/bow/prewarning()
	if(mastermob)
		mastermob.visible_message(span_warning("[mastermob] draws [masteritem] in an arc!"))
		playsound(mastermob, pick('sound/combat/Ranged/bow-draw-01.ogg'), 100, FALSE)

/datum/intent/arc/bow/get_chargetime() //same calc as above, but with a higher absolute floor for how fast you can shoot
	if(mastermob && chargetime)
		var/newtime = 0
		newtime = ((newtime + 10) - (mastermob.get_skill_level(/datum/skill/combat/bows) * (2)))
		if(strength_check == TRUE)
			newtime = ((newtime + 10) - (mastermob.STASTR / 2))
		else
			newtime = newtime
		newtime = ((newtime + 20) - (mastermob.STAPER))
		if(newtime > 3)
			return newtime
		else
			return 3
	else
		return chargetime

/datum/intent/arc/bow/heavy
	strength_check = TRUE

//bow objs ฅ^•ﻌ•^ฅ

/obj/item/gun/ballistic/revolver/grenadelauncher/bow
	has_item_quality = TRUE
	name = "shortbow"
	desc = "This simply hewn shortbow is functional enough. What it lacks in poundage or accuracy, \
	it makes up for with a decently swift draw."
	icon = 'icons/roguetown/weapons/32.dmi'
	icon_state = "bow"
	item_state = "bow"
	experimental_onhip = TRUE
	experimental_onback = TRUE
	mag_type = /obj/item/ammo_box/magazine/internal/shot/bow
	fire_sound = 'sound/combat/Ranged/flatbow-shot-01.ogg'
	slot_flags = ITEM_SLOT_BACK|ITEM_SLOT_HIP
	w_class = WEIGHT_CLASS_BULKY
	can_parry = TRUE
	verbage = "nock"
	cartridge_wording = "arrow"
	load_sound = 'sound/foley/nockarrow.ogg'
	obj_flags = UNIQUE_RENAME
	var/heavy_bow = FALSE //used for adding a STR check to the charge time of a bow
	metalizer_result = /obj/item/restraints/legcuffs/beartrap/armed
	possible_item_intents = list(
		/datum/intent/shoot/bow/short,
		/datum/intent/arc/bow/short,
		INTENT_GENERIC,
		)
	randomspread = 1
	spread = 1
	force = 9
	damfactor = 0.9//combat stats at the end - these are tuned for a Shortbow - high spread, low damage

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/Initialize(mapload)
	. = ..()
	if(heavy_bow == TRUE)
		src.possible_item_intents = list(
									/datum/intent/shoot/bow/heavy,
									/datum/intent/arc/bow/heavy,
									INTENT_GENERIC,
									)
		desc += " <b>Has a heavy draw.</b>"
	else
		return

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list(
					"shrink" = 0.7,
					"sx" = -3,
					"sy" = 0,
					"nx" = 6,
					"ny" = 1,
					"wx" = -1,
					"wy" = 1,
					"ex" = -2,
					"ey" = 1,
					"northabove" = 0,
					"southabove" = 1,
					"eastabove" = 1,
					"westabove" = 0,
					"nturn" = 9,
					"sturn" = -100,
					"wturn" = -102,
					"eturn" = 10,
					"nflip" = 1,
					"sflip" = 8,
					"wflip" = 8,
					"eflip" = 1,
					)
			if("onbelt")
				return list(
					"shrink" = 0.6,
					"sx" = 0,
					"sy" = -3,
					"nx" = 4,
					"ny" = -5,
					"wx" = -3,
					"wy" = -5,
					"ex" = 2,
					"ey" = -5,
					"nturn" = 0,
					"sturn" = 0,
					"wturn" = 0,
					"eturn" = 0,
					"nflip" = 0,
					"sflip" = 8,
					"wflip" = 0,
					"eflip" = 8,
					"northabove" = 1,
					"southabove" = 0,
					"eastabove" = 0,
					"westabove" = 0,
					)
			if("onback")
				return list(
					"shrink" = 0.6,
					"sx" = 0,
					"sy" = 0,
					"nx" = 4,
					"ny" = 0,
					"wx" = 0,
					"wy" = 0,
					"ex" = 0,
					"ey" = 0,
					"nturn" = 0,
					"sturn" = 0,
					"wturn" = 0,
					"eturn" = 0,
					"nflip" = 0,
					"sflip" = 0,
					"wflip" = 0,
					"eflip" = 8,
					"northabove" = 1,
					"southabove" = 0,
					"eastabove" = 0,
					"westabove" = 0,
					)


/obj/item/gun/ballistic/revolver/grenadelauncher/bow/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Bow damage scales with <b>PERCEPTION</b>, with diminishing returns past [RANGED_STAT_SOFTCAP]. \
	Bow skill shortens the draw and lets me hold a full draw for longer.")
	. += span_info("Holding a full draw drains stamina. If I run out, I ease the string off instead of loosing.")
	if(penfactor > 0)
		. += span_info("This bow <b>increases</b> arrow penetration by <b>[penfactor]</b> tier(s) on a full draw.")

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/shoot_with_empty_chamber()
	return

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/dropped()
	. = ..()
	if(chambered)
		chambered = null
		var/num_unloaded = 0
		for(var/obj/item/ammo_casing/CB in get_ammo_list(FALSE, TRUE))
			CB.forceMove(drop_location())
//			CB.bounce_away(FALSE, NONE)
			num_unloaded++
		if (num_unloaded)
			update_icon()

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/process_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0)
	if(user.get_inactive_held_item() || user.get_num_arms(FALSE) < 2)
		to_chat(user, span_warning("I need a free hand to fire \the [src]!"))
		return FALSE
	// Clientless shooters count as fully drawn.
	var/draw_progress = user.client ? user.client.chargedprog : 100
	var/full_draw = draw_progress >= 100
	if(full_draw)
		spread = 0
	else
		spread = 150 - (150 * (draw_progress / 100))
	for(var/obj/item/ammo_casing/CB in get_ammo_list(FALSE, TRUE))
		var/obj/projectile/BB = CB.BB
		BB.accuracy += accfactor * (user.STAPER - 9) * 4 // 9+ PER gives +4 per level. Exponential.
		BB.bonus_accuracy += (user.STAPER - 8) * 3 // 8+ PER gives +3 per level. Does not decrease over range.
		BB.bonus_accuracy += (user.get_skill_level(/datum/skill/combat/bows) * 5) // +5 per Bow level.

		if(full_draw)
			BB.armor_penetration = clamp(BB.armor_penetration + penfactor, PEN_NONE, PEN_BSTEEL)
		else
			BB.damage *= (draw_progress / 100) // A partial draw hits for that share of full damage.
			BB.embedchance /= 2
			BB.accuracy -= 15
		var/per_scaling = 1 + (min(user.STAPER, RANGED_STAT_SOFTCAP) * RANGED_STAT_MULT) + (max(0, user.STAPER - RANGED_STAT_SOFTCAP) * RANGED_STAT_CAPPEDMULT)
		BB.damage *= damfactor * per_scaling
	return ..()

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/update_icon()
	..()

	var/matrix/mat = matrix()
	mat.Translate(20,20)

	cut_overlays()
	if(chambered)
		var/mutable_appearance/ammo = mutable_appearance('icons/roguetown/weapons/ammo.dmi', chambered.icon_state)
		ammo.transform = mat
		add_overlay(ammo)

	if(!ismob(loc))
		return
	var/mob/M = loc
	M.update_inv_hands()

/obj/item/ammo_box/magazine/internal/shot/bow
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow
	caliber = "arrow"
	max_ammo = 1
	start_empty = TRUE

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/short
	name = "short bow"
	icon_state = "bow"
	item_state = "bow"
	possible_item_intents = list(
		/datum/intent/shoot/bow,
		/datum/intent/arc/bow,
		INTENT_GENERIC
	)
	randomspread = 1
	spread = 1
	force = 9
	damfactor = 0.9

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/short/paint
	name = "painted bow"
	desc = "A strange painted bow, volatile enough to dissolve into liquid paint."
	icon_state = "paintbow"
	item_state = "paintbow"
	color = "#b04cff"
	item_flags = DROPDEL
	var/dust_timer_id
	mag_type = /obj/item/ammo_box/magazine/internal/shot/bow/paint

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/short/paint/coat
	mag_type = /obj/item/ammo_box/magazine/internal/shot/bow/paint/coat

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/short/paint/grasp
	mag_type = /obj/item/ammo_box/magazine/internal/shot/bow/paint/grasp

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/short/paint/Initialize(mapload)
	. = ..()
	start_dust_timer(30 SECONDS)
	if(magazine)
		chamber_round()
	update_icon()

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/short/paint/Destroy()
	if(dust_timer_id)
		deltimer(dust_timer_id)
	return ..()

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/short/paint/proc/start_dust_timer(duration)
	if(dust_timer_id)
		deltimer(dust_timer_id)
	dust_timer_id = addtimer(CALLBACK(src, PROC_REF(check_and_dust)), duration, TIMER_STOPPABLE)

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/short/paint/proc/check_and_dust()
	dust_timer_id = null
	if(ismob(loc))
		var/mob/living/L = loc
		if(L.get_active_held_item() == src)
			start_dust_timer(5 SECONDS)
			return
	visible_message(span_warning("\The [src] dissolves into shimmering paint dust and vanishes!"))
	qdel(src)

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/short/paint/process_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0)
	var/obj/item/ammo_casing/C = chambered
	if(istype(C, /obj/item/ammo_casing/caseless/rogue/arrow/iron/paint) && C.BB)
		var/obj/projectile/bullet/reusable/arrow/iron/paint/paint_arrow = C.BB
		paint_arrow.primed = TRUE
	. = ..()
	if(.)
		var/turf/T = get_turf(src)
		if(T)
			T.visible_message(span_danger("\The [src] turns to paint dust from the shot's force!"))
		qdel(src)

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/short/paint/attack_hand(mob/user)
	if(loc == user && user.is_holding(src))
		to_chat(user, span_warning("\The [src]'s arrow is tightly bound to the string by magical paint!"))
		return FALSE
	return ..()

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/short/paint/attack_self(mob/living/user)
	to_chat(user, span_warning("\The [src]'s arrow is permanently fused to the frame!"))
	return FALSE

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/short/paint/attackby(obj/item/A, mob/user, params)
	if(istype(A, /obj/item/ammo_box/magazine) || istype(A, /obj/item/ammo_casing) || istype(A, /obj/item/ammo_box))
		to_chat(user, span_warning("\The [src] cannot be loaded with any other ammunition!"))
		return FALSE
	return ..()

/obj/item/ammo_box/magazine/internal/shot/bow/paint
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow/iron/paint
	start_empty = FALSE
	max_ammo = 1

/obj/item/ammo_box/magazine/internal/shot/bow/paint/coat
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow/iron/paint/coat

/obj/item/ammo_box/magazine/internal/shot/bow/paint/grasp
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow/iron/paint/grasp

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/recurve
	name = "recurve bow"
	desc = "A medium length composite bow of glued horn, wood, and sinew with a good balance of strength, speed and accuracy."
	icon = 'icons/roguetown/weapons/64.dmi'
	icon_state = "recurve_bow"
	force = 9
	pixel_y = -16
	pixel_x = -16
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	bigboy = TRUE
	dropshrink = 0.8
	possible_item_intents = list(
		/datum/intent/shoot/bow,
		/datum/intent/arc/bow,
		INTENT_GENERIC,
		)
	randomspread = 0
	spread = 0
	force = 10
	damfactor = 1

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/recurve/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list(
					"shrink" = 0.6,
					"sx" = -3,
					"sy" = 0,
					"nx" = 6,
					"ny" = 1,
					"wx" = -1,
					"wy" = 1,
					"ex" = -2,
					"ey" = 1,
					"northabove" = 0,
					"southabove" = 1,
					"eastabove" = 1,
					"westabove" = 0,
					"nturn" = 9,
					"sturn" = -100,
					"wturn" = -102,
					"eturn" = 10,
					"nflip" = 1,
					"sflip" = 8,
					"wflip" = 8,
					"eflip" = 1,
					)
			if("onbelt")
				return list(
					"shrink" = 0.6,
					"sx" = 0,
					"sy" = -3,
					"nx" = 3,
					"ny" = -5,
					"wx" = -7,
					"wy" = -5,
					"ex" = 2,
					"ey" = -5,
					"nturn" = 0,
					"sturn" = 0,
					"wturn" = 0,
					"eturn" = 0,
					"nflip" = 0,
					"sflip" = 8,
					"wflip" = 0,
					"eflip" = 8,
					"northabove" = 1,
					"southabove" = 0,
					"eastabove" = 0,
					"westabove" = 0)
			if("onback")
				return list(
					"shrink" = 0.6,
					"sx" = -1,
					"sy" = 0,
					"nx" = 0,
					"ny" = 1,
					"wx" = -2,
					"wy" = 0,
					"ex" = 0,
					"ey" = 0,
					"nturn" = 0,
					"sturn" = 0,
					"wturn" = 0,
					"eturn" = 0,
					"nflip" = 0,
					"sflip" = 0,
					"wflip" = 0,
					"eflip" = 8,
					"northabove" = 1,
					"southabove" = 0,
					"eastabove" = 0,
					"westabove" = 0,)

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/longbow
	name = "yew longbow"
	desc = "A sturdy warbow made of a tillered yew stave. It's difficult to handle, but the \
	power is worth the effort."
	icon = 'icons/roguetown/weapons/64.dmi'
	icon_state = "longbow"
	slot_flags = ITEM_SLOT_BACK
	pixel_y = -16
	pixel_x = -16
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	bigboy = TRUE
	dropshrink = 0.8
	heavy_bow = TRUE
	possible_item_intents = list(
		/datum/intent/shoot/bow,
		/datum/intent/arc/bow,
		INTENT_GENERIC,
		)
	randomspread = 0
	spread = 0
	force = 12
	damfactor = 1.3
	accfactor = 0.9
	penfactor = 1

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/longbow/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list(
					"shrink" = 0.6,
					"sx" = -3,
					"sy" = 0,
					"nx" = 6,
					"ny" = 1,
					"wx" = -1,
					"wy" = 0,
					"ex" = -2,
					"ey" = 0,
					"northabove" = 0,
					"southabove" = 1,
					"eastabove" = 1,
					"westabove" = 0,
					"nturn" = 9,
					"sturn" = -100,
					"wturn" = -102,
					"eturn" = 10,
					"nflip" = 1,
					"sflip" = 8,
					"wflip" = 8,
					"eflip" = 1,
					)
			if("onback")
				return list(
					"shrink" = 0.6,
					"sx" = 0,
					"sy" = 1,
					"nx" = 0,
					"ny" = 0,
					"wx" = -1,
					"wy" = 1,
					"ex" = 0,
					"ey" = 0,
					"nturn" = 0,
					"sturn" = 0,
					"wturn" = 0,
					"eturn" = 0,
					"nflip" = 0,
					"sflip" = 0,
					"wflip" = 0,
					"eflip" = 8,
					"northabove" = 1,
					"southabove" = 0,
					"eastabove" = 0,
					"westabove" = 0,
					)

// thespain errant special snowflake bow. I think it's supposed to be a Scythian Bow?
/obj/item/gun/ballistic/revolver/grenadelauncher/bow/classic
	name = "bow"
	desc = "The bow is your life; to hold it high and pull the string is to know the path of destiny."
	var/hasloadedsprite = TRUE
	accfactor = 1.15 //A fairly mild alternative to the Crude Selfbow, themed to be more like a proper ranged weapon. Same general stats, but with an increased bonus to accuracy.
	icon = 'icons/roguetown/weapons/64.dmi'
	icon_state = "classicbow0"
	item_state = "classicbow"
	bigboy = TRUE
	pixel_y = -16
	pixel_x = -16
	inhand_x_dimension = 64
	inhand_y_dimension = 64

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/classic/update_icon()
	. = ..()
	cut_overlays()
	icon_state = "[item_state][0]"

	if(chambered && hasloadedsprite)
		icon_state = "[item_state][1]"

	if(!ismob(loc))
		return
	var/mob/M = loc
	M.update_inv_hands()

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/classic/getonmobprop(tag)
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.7,"sx" = -3,"sy" = -2,"nx" = 5,"ny" = -1,"wx" = -3,"wy" = 0,"ex" = 0,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 9,"sturn" = -100,"wturn" = -102,"eturn" = 10,"nflip" = 1,"sflip" = 8,"wflip" = 8,"eflip" = 1)
			if("onbelt")
				return list("shrink" = 0.6,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)
			if("onback")
				return list("shrink" = 0.6,"sx" = 1,"sy" = -1,"nx" = 1,"ny" = -1,"wx" = 3,"wy" = -1,"ex" = 0,"ey" = -1,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 8,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 1,"southabove" = 0,"eastabove" = 0,"westabove" = 0)

//Unique Bows

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/recurve/warden
	name = "blackhorn bow"
	desc = "When a northern black-horned saiga is old enough, it will shed its two-metre long antlers. As time passes, they harden progressively more but keep a degree of flexibility that can outdo even yew.\
		Wardens often collect such antlers in the rare occasion they are found and send them to be filed, strung and treated by a master bowyer. Such tradition carries merit even todae, \
		and thus one can see the realm's wardens carrying their endemic blackhorn bows with pride."
	icon_state = "recurve_warden"

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/longbow/warden
	name = "blackhorn longbow"
	desc = "When a northern black-horned saiga is old enough, it will shed its two-metre long antlers. As time passes, they harden progressively more but keep a degree of flexibility that can outdo even yew.\
		Wardens often collect such antlers in the rare occasion they are found and send them to be filed, strung and treated by a master bowyer. The end result is a war bow such as this one."
	icon_state = "longbow_warden"

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/recurve/steppesman
	name = "aavnic riding bow"
	desc = "A short recurve warbow made for the express purpose of shooting on saigaback, a skill every archer in Aavnr takes much more seriously than their Northern counterparts. Every seasoned Druzhina is themselves a good bowyer and usually makes their own bow, this one is made with the purpure-ish crimson wood of a Vörötslevé tree."
	icon_state = "recurve_riding"

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/recurve/blackoak
	name = "woad recurve bow"
	desc = "A medium length composite bow of glued horn, wood, and sinew with fine shooting characteristics. Hewn from a living Black Oak branch, it carries the quiet strength of untouched groves; unyielding, unbroken, and fiercely guarded from the hands of Man."
	icon_state = "blackoakrecurve_bow"

/datum/intent/shoot/bow/short
	chargetime = 0.75
	chargedrain = 1.5
	charging_slowdown = 2.5

/datum/intent/arc/bow/short
	chargetime = 0.75
	chargedrain = 1.5
	charging_slowdown = 2.5



/obj/item/gun/ballistic/revolver/grenadelauncher/bow/longbow/eora
	name = "eoran harp-bow"
	desc = "Strings to pluck."
	icon = 'icons/roguetown/weapons/special/boweoran64.dmi'
	icon_state = "harpbow"
	dropshrink = 0
	// randomspread = 1
	// spread = 1
	force = 15
	damfactor = 1.25

/obj/item/gun/ballistic/revolver/grenadelauncher/bow/recurve/eora//subtype of recurve bow for the sprite sizes, but stats of a shortbow
	name = "eoran harp-bow"
	desc = "Strings to pluck."
	icon = 'icons/roguetown/weapons/special/boweoran64.dmi'
	icon_state = "harpbowb"
	dropshrink = 0
	randomspread = 1
	spread = 1
	force = 9
	damfactor = 0.95
	possible_item_intents = list(
		/datum/intent/shoot/bow/short,
		/datum/intent/arc/bow/short,
		INTENT_GENERIC,
		)

#undef BOW_HOLD_GRACE
#undef BOW_HOLD_DRAIN_SKILL_REDUCTION
