// Contains:
// Gavel Hammer
// Gavel Block

/obj/item/gavelhammer
	name = "gavel hammer"
	desc = "A polished wood gavel that produces a disproportionately thunderous <i>CRACK</i> if strongly slammed against a gavel block. Behave yourself in court, or you might get a taste of it."
	icon = 'icons/obj/items_and_weapons.dmi'
	icon_state = "gavelhammer"
	force = 5
	throwforce = 6
	w_class = WEIGHT_CLASS_SMALL
	attack_verb = list("bashed", "battered", "judged", "whacked")
	resistance_flags = FLAMMABLE

/obj/item/gavelhammer/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Left click the gavel block to bang once.")
	. += span_info("Right click the gavel block to bang twice.")
	. += span_info("<b>SWIFT:</b> Left click the gavel block to bang rapidly.")
	. += span_info("<b>STRONG:</b> Left click the gavel block to loudly slam.")

/obj/item/gavelhammer/suicide_act(mob/user)
	user.visible_message(span_suicide("[user] has sentenced [user.p_them()]self to death with [src]! It looks like [user.p_theyre()] trying to commit suicide!"))
	playsound(loc, 'sound/blank.ogg', 50, TRUE, -1)
	return (BRUTELOSS)

/obj/item/gavelblock
	name = "gavel block"
	desc = "A heavy, polished hardwood block designed to amplify the sharp crack of a gavel."
	icon = 'icons/obj/items_and_weapons.dmi'
	icon_state = "gavelblock"
	force = 2
	throwforce = 2
	w_class = WEIGHT_CLASS_TINY
	resistance_flags = FLAMMABLE

/obj/item/gavelblock/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/gavelhammer))
		var/sound/strike_sound = 'sound/items/gavelhammer1.ogg'
		var/strike_notice = "[user] bangs the gavel once!"
		if(istype(user.rmb_intent, /datum/rmb_intent/swift))
			strike_sound = 'sound/items/gavelhammerswift.ogg'
			strike_notice = "<font color='#ff9100'>[user] resoundingly bangs the gavel in quick bursts!</font>"
		else if(istype(user.rmb_intent, /datum/rmb_intent/strong))
			strike_sound = 'sound/items/gavelhammerstrong.ogg'
			strike_notice = "<font color='#ff0000'>[user] loudly slams the gavel onto the block!</font>"
		else if(params2list(params)["right"])
			strike_sound = 'sound/items/gavelhammer2.ogg'
			strike_notice = "[user] bangs the gavel twice!"
		playsound(loc, strike_sound, 100, TRUE)
		to_chat(user, span_reallybigboldnotice(strike_notice))
		user.changeNext_move(CLICK_CD_MELEE)
	else
		return ..()

/obj/item/gavelblock/attack_right(mob/user, params)
	var/obj/item/gavelhammer/hammer = user.get_active_held_item()
	if(istype(hammer))
		attackby(hammer, user, params)
		return TRUE
	return ..()
