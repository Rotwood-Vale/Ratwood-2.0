/obj/item/repair_kit
	name = "sewing kit"
	icon_state = "sewingkit"
	desc = "A well-made repair kit that includes high-quality reinforced fabric lines and leather patches for field repairs. It can patch up gashes in leather-and-cloth without the need for a tailor's needle."
	icon = 'icons/roguetown/items/misc.dmi'
	lefthand_file = 'icons/mob/inhands/misc/food_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/food_righthand.dmi'
	w_class = WEIGHT_CLASS_TINY
	force = 0
	throwforce = 0
	resistance_flags = FLAMMABLE
	slot_flags = ITEM_SLOT_HIP
	max_integrity = 700
	experimental_inhand = FALSE
	var/can_repair = TRUE
	var/table_need = FALSE
	var/repair_type = 0 //0 - cloth; 1 - metal
	dropshrink = 0.7
	grid_width = 64
	grid_height = 32

/obj/item/repair_kit/examine()
	. = ..()
	if(src.obj_integrity > 0)
		. += span_bold("It has [src.obj_integrity] left.")
	else
		. += span_bold("It has no uses left.")

/obj/item/repair_kit/proc/self_del()
	if(repair_type == 0)
		if(prob(50))
			new /obj/item/natural/cloth(get_turf(src))
		if(prob(40))
			new /obj/item/natural/fibers(get_turf(src))
		if(prob(20))
			new /obj/item/natural/fibers(get_turf(src))
	if(repair_type == 1)
		if(prob(20))
			new /obj/item/scrap(get_turf(src))
	qdel(src)

/obj/item/repair_kit/attack_obj(obj/O, mob/living/user)
	if(!isitem(O))
		return
	var/obj/item/I = O
	if(src.obj_integrity <= 0)
		if(I.sewrepair)
			playsound(loc, 'sound/foley/cloth_rip.ogg', 100, TRUE, -2)
		if(I.anvilrepair)
			playsound(loc,'sound/items/bsmithfail.ogg', 100, TRUE, -2)
		self_del()
		return
	if(!can_repair)
		return ..()
	if(I.sewrepair && repair_type == 1 || I.anvilrepair && repair_type == 0 || !I.max_integrity)
		return
	if(I.obj_integrity == I.max_integrity)
		to_chat(user, span_warning("This is not broken."))
		return
	if(!I.ontable() && table_need)
		to_chat(user, span_warning("I should put this on a table first."))
		return
	var/was_broken = I.obj_broken
	if(repair_item_step(I, user) && !(was_broken && I.obj_integrity >= I.max_integrity) && do_after(user, CLICK_CD_MELEE, target = I))
		attack_obj(I, user)

// One ordinary repair tick. A household worker can work on worn gear beside
// a table; its callback also checks that the gear and supplies have not moved.
/obj/item/repair_kit/proc/repair_item_step(obj/item/I, mob/living/user, datum/callback/household_check = null)
	if(QDELETED(I) || QDELETED(user) || !can_repair || obj_integrity <= 0 || !I.max_integrity || I.obj_integrity >= I.max_integrity)
		return FALSE
	if(I.sewrepair && repair_type == 1 || I.anvilrepair && repair_type == 0)
		return FALSE
	if(household_check ? !household_check.Invoke() : (table_need && !I.ontable()))
		return FALSE
	if(I.sewrepair)
		playsound(loc, 'sound/foley/sewflesh.ogg', 100, TRUE, -2)
	if(I.anvilrepair)
		playsound(loc, 'sound/items/bsmith3.ogg', 100, TRUE, -2)
	if(!do_after(user, 2 SECONDS, target = I))
		return FALSE
	if(QDELETED(src) || QDELETED(I) || QDELETED(user) || obj_integrity <= 0 || I.obj_integrity >= I.max_integrity)
		return FALSE
	if(household_check ? !household_check.Invoke() : (table_need && !I.ontable()))
		return FALSE
	if(I.sewrepair)
		playsound(loc, 'sound/foley/sewflesh.ogg', 50, TRUE, -2)
	if(I.anvilrepair)
		playsound(loc, 'sound/items/bsmith3.ogg', 100, TRUE, -2)
	user.visible_message(span_info("[user] repairs [I]!"))
	if(I.body_parts_covered != I.body_parts_covered_dynamic)
		user.visible_message(span_info("[user] repairs [I]'s coverage!"))
		I.repair_coverage()
	if(user.mind)
		if(I.anvilrepair)
			user.mind.add_sleep_experience(I.anvilrepair, user.STAINT * 0.7)
		else
			user.mind.add_sleep_experience(/datum/skill/craft/sewing, user.STAINT * 0.7)
	I.obj_integrity = min(I.obj_integrity + (max_integrity / 10), I.max_integrity)
	obj_integrity = max(0, obj_integrity - 10)
	if(I.obj_broken && I.obj_integrity >= I.max_integrity)
		I.obj_fix()
	return TRUE

/obj/item/repair_kit/bad
	name = "fabric patch"
	icon_state = "custarsewingkit"
	desc = "A meager set of pieces of cloth, a bundle of threads and a loose rope. It can be used for field repairs."
	max_integrity = 300
	grid_width = 32
	grid_height = 32

/obj/item/repair_kit/metal
	name = "armor plates"
	icon_state = "armorkit"
	desc = "A wonderful set of metal patches, individual armor plates and straps for fastening them. It can be used to properly damaged weapons and armor, without the need for a blacksmith's hammer."
	repair_type = 1
	max_integrity = 600
	table_need = TRUE

/obj/item/repair_kit/metal/bad
	name = "metal scrap kit"
	icon_state = "custararmorkit"
	desc = "A meager set of metal patches, repurposed iron shingles and straps for fastening them. It can be used to repair damaged weapons and armor in a pinch, without the need for a blacksmith's hammer. It can also be used in smithing to create banded iron pieces."
	max_integrity = 300

/obj/item/armorkit_empty
	name = "empty metal kit"
	desc = "An empty metal box that is suitable for storing various pieces of hardware and other scrap. </br>Stuff this with three pieces of iron scrap, obtainable by destroying iron equipment, to create a metal repair kit."
	icon_state = "armorkit_empty"
	icon = 'icons/roguetown/items/misc.dmi'
	grid_width = 64
	grid_height = 32
	var/need_scrap = 3
	var/current_scrap = 0
	dropshrink = 0.7

/obj/item/armorkit_empty/attackby(obj/O, mob/living/user, params)
	if(!isitem(O))
		return
	var/obj/item/I = O
	if(I.anvilrepair || I.type == /obj/item/scrap)
		if(I.smeltresult == /obj/item/ingot/iron || I.type == /obj/item/scrap) //all iron stuff and iron scrap
			if(!do_after(user, 2 SECONDS, target = I))
				return
			user.visible_message(span_notice("[user] salvages [I] into usable materials."))
			qdel(I)
			current_scrap++
			if(current_scrap < need_scrap)
				var/visible_scrap = need_scrap - current_scrap
				to_chat(user, span_info("To fill [name], you need [visible_scrap] more..."))
			if(current_scrap >= need_scrap)
				new /obj/item/repair_kit/metal/bad(get_turf(src))
				qdel(src)
			return
		return
	return

/obj/item/scrap
	name = "iron scrap"
	desc = "Shingles and scrap, born from violence upon iron. There may yet still be a use for these pieces.. </br>Iron scrap can be crafted into metal repair kits, which - when stuffed with iron scrap - can repair damaged equipment without the need for a blacksmith's hammer."
	icon_state = "scrap"
	icon = 'icons/roguetown/items/misc.dmi'
	grid_width = 32
	grid_height = 32
	dropshrink = 0.7
	anvilrepair = /datum/skill/craft/blacksmithing //for empty kit code
