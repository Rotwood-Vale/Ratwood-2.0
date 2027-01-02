//intent datums :3

/datum/intent/dagger
	clickcd = 8

/datum/intent/dagger/cut
	name = "cut"
	icon_state = "incut"
	attack_verb = list("cuts", "slashes")
	animname = "cut"
	blade_class = BCLASS_CUT
	hitsound = list('sound/combat/hits/bladed/smallslash (1).ogg', 'sound/combat/hits/bladed/smallslash (2).ogg', 'sound/combat/hits/bladed/smallslash (3).ogg')
	penfactor = PEN_NONE
	chargetime = 0
	swingdelay = 0
	clickcd = CLICK_CD_QUICK
	item_d_type = "slash"

/// For unusually heavy daggers with a strong cutting edge.
/datum/intent/dagger/cut/heavy
	name = "heavy cut"
	damfactor = 1.2
	penfactor = PEN_LIGHT
	clickcd = 11

/datum/intent/dagger/cut/light
	name = "light cut"
	damfactor = 0.8
	clickcd = 5

/datum/intent/dagger/thrust
	name = "thrust"
	icon_state = "instab"
	attack_verb = list("thrusts")
	animname = "stab"
	blade_class = BCLASS_STAB
	hitsound = list('sound/combat/hits/bladed/genstab (1).ogg', 'sound/combat/hits/bladed/genstab (2).ogg', 'sound/combat/hits/bladed/genstab (3).ogg')
	penfactor = PEN_MEDIUM
	chargetime = 0
	clickcd = CLICK_CD_QUICK
	item_d_type = "stab"

// A slightly weaker thrust for daggers with a curved blade, or which otherwise aren't very good at stabbing.
/datum/intent/dagger/thrust/weak
	name = "lopsided thrust"
	damfactor = 0.8
	swingdelay = 0.5 SECONDS
	penfactor = PEN_MEDIUM // Slightly more pen, to compensate in penetration for the lower damage.
	clickcd = CLICK_CD_QUICK

/datum/intent/dagger/thrust/pick
	name = "icepick stab"
	icon_state = "inpick"
	attack_verb = list("stabs", "impales")
	hitsound = list('sound/combat/hits/bladed/genstab (1).ogg', 'sound/combat/hits/bladed/genstab (2).ogg', 'sound/combat/hits/bladed/genstab (3).ogg')
	penfactor = PEN_BSTEEL
	clickcd = 1.4 SECONDS
	swingdelay = 1.2 SECONDS
	damfactor = 1.1
	blade_class = BCLASS_PICK

/datum/intent/dagger/sucker_punch
	name = "unevadable punch"
	icon_state = "inpunch"
	attack_verb = list("punches", "jabs", "clocks", "swings past")
	animname = "strike"
	blade_class = BCLASS_BLUNT
	hitsound = list('sound/combat/hits/blunt/bluntsmall (1).ogg', 'sound/combat/hits/blunt/bluntsmall (2).ogg', 'sound/combat/hits/kick/kick.ogg')
	damfactor = 0.6 // Less damage than a normal attack I don't want this to be better than stabbing
	penfactor = PEN_NONE
	clickcd = 14
	recovery = 10
	item_d_type = "blunt"
	intent_intdamage_factor = BLUNT_DEFAULT_INT_DAMAGEFACTOR
	parriable_intent = FALSE
	dodgeable_intent = FALSE

/datum/intent/dagger/chop
	name = "chop"
	icon_state = "inchop"
	attack_verb = list("chops")
	animname = "chop"
	blade_class = BCLASS_CHOP
	hitsound = list('sound/combat/hits/bladed/smallslash (1).ogg', 'sound/combat/hits/bladed/smallslash (2).ogg', 'sound/combat/hits/bladed/smallslash (3).ogg')
	penfactor = PEN_LIGHT
	damfactor = 1.5
	swingdelay = 5
	clickcd = 10
	item_d_type = "slash"

/datum/intent/dagger/chop/cleaver
	hitsound = list('sound/combat/hits/bladed/genchop (1).ogg', 'sound/combat/hits/bladed/genchop (2).ogg', 'sound/combat/hits/bladed/genchop (3).ogg')
	penfactor = PEN_MEDIUM

//knife and dagger objs ฅ^•ﻌ•^ฅ
 
/obj/item/rogueweapon/huntingknife
	force = 12
	possible_item_intents = list(/datum/intent/dagger/cut, /datum/intent/dagger/thrust, /datum/intent/dagger/chop)
	slot_flags = ITEM_SLOT_HIP|ITEM_SLOT_MOUTH
	name = "hunting knife"
	desc = "A hunter's prized possession. Keep it sharp, and it might last you through the wild."
	icon_state = "huntingknife"
	sheathe_icon = "huntingknife"
	icon = 'icons/roguetown/weapons/daggers32.dmi'
	item_state = "bone_dagger"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	gripsprite = FALSE
	dropshrink = 0.8
	wlength = WLENGTH_SHORT
	w_class = WEIGHT_CLASS_SMALL
	parrysound = list('sound/combat/parry/bladed/bladedsmall (1).ogg','sound/combat/parry/bladed/bladedsmall (2).ogg','sound/combat/parry/bladed/bladedsmall (3).ogg')
	max_blade_int = 200
	max_integrity = 175
	swingsound = list('sound/combat/wooshes/bladed/wooshsmall (1).ogg','sound/combat/wooshes/bladed/wooshsmall (2).ogg','sound/combat/wooshes/bladed/wooshsmall (3).ogg')
	associated_skill = /datum/skill/combat/knives
	pickup_sound = 'sound/foley/equip/swordsmall2.ogg'
	throwforce = 12
	wdefense = 3
	wbalance = WBALANCE_SWIFT
	thrown_bclass = BCLASS_CUT
	anvilrepair = /datum/skill/craft/weaponsmithing
	smeltresult = /obj/item/ingot/iron
	picklvl = 1

	grid_height = 64
	grid_width = 32
	equip_delay_self = 1 SECONDS
	unequip_delay_self = 1 SECONDS
	inv_storage_delay = 1 SECONDS
	edelay_type = 1
	is_tool = TRUE

	//flipping knives has a cooldown on to_chat to reduce chatspam
	COOLDOWN_DECLARE(flip_cooldown)

/obj/item/rogueweapon/huntingknife/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.4,"sx" = -10,"sy" = 0,"nx" = 11,"ny" = 0,"wx" = -4,"wy" = 0,"ex" = 2,"ey" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/rogueweapon/huntingknife/rmb_self(mob/user)
	. = ..()
	if(.)
		return

	SpinAnimation(4, 2) // The spin happens regardless of the cooldown

	if(!COOLDOWN_FINISHED(src, flip_cooldown))
		return

	COOLDOWN_START(src, flip_cooldown, 3 SECONDS)
	if((user.get_skill_level(/datum/skill/combat/knives) < 3) && prob(40))
		user.visible_message(
			span_danger("While trying to flip [src] [user] drops it instead!"),
			span_userdanger("While trying to flip [src] you drop it instead!"),
		)
		var/mob/living/carbon/human/unfortunate_idiot = user
		var/dropped_knife_target = pick(
			BODY_ZONE_PRECISE_L_FOOT,
			BODY_ZONE_PRECISE_R_FOOT,
			)
		unfortunate_idiot.apply_damage(src.force, BRUTE, dropped_knife_target)
		user.dropItemToGround(src, TRUE)
	else
		user.visible_message(
			span_notice("[user] spins [src] around [user.p_their()] finger"),
			span_notice("You spin [src] around your finger"),
		)
		playsound(src, 'sound/foley/equip/swordsmall1.ogg', 20, FALSE)

	return



/obj/item/rogueweapon/huntingknife/copper
	name = "copper knife"
	desc = "A knife made of copper. Lacking in durability."
	icon_state = "cdagger"
	max_integrity = 75
	smeltresult = null // TODO: We don't have partial melt so coping time
	picklvl = 0.5

/obj/item/rogueweapon/huntingknife/bronze
	name = "bronze knife"
	desc = "A wide blade of bronze, fitted to a wooden handle. Ancient laborers and priests coveted this tool above all else: both as a means to handle the dae's labors, and to indulge in the rituos of sacrifice."
	icon_state = "bronzeknife"
	sheathe_icon = "genknife"
	possible_item_intents = list(/datum/intent/dagger/cut, /datum/intent/dagger/chop/bronze, /datum/intent/dagger/sucker_punch, /datum/intent/dagger/thrust/bronze)
	force = 18
	throwforce = 18
	max_blade_int = 200
	max_integrity = 175
	smeltresult = /obj/item/ingot/bronze

/datum/intent/dagger/thrust/bronze
	name = "piercing thrust"
	icon_state = "inpick"
	attack_verb = list("stabs", "impales")
	hitsound = list('sound/combat/hits/bladed/genstab (1).ogg', 'sound/combat/hits/bladed/genstab (2).ogg', 'sound/combat/hits/bladed/genstab (3).ogg')
	penfactor = PEN_MEDIUM
	clickcd = 12
	swingdelay = 6 //Halfway point between a 'stab' and 'pick'.
	damfactor = 1.05
	blade_class = BCLASS_PICK

/datum/intent/dagger/chop/bronze
	name = "wedged chop"
	icon_state = "inchop"
	attack_verb = list("chops")
	animname = "chop"
	blade_class = BCLASS_CHOP
	hitsound = list('sound/combat/hits/bladed/smallslash (1).ogg', 'sound/combat/hits/bladed/smallslash (2).ogg', 'sound/combat/hits/bladed/smallslash (3).ogg')
	penfactor = PEN_LIGHT
	damfactor = 1.3
	swingdelay = 5
	clickcd = 10
	item_d_type = "slash"

/obj/item/rogueweapon/huntingknife/cleaver
	force = 15
	name = "cleaver"
	desc = "Chop, chop, chop!"
	possible_item_intents = list(/datum/intent/dagger/cut, /datum/intent/dagger/chop/cleaver)
	icon_state = "cleaver"
	icon = 'icons/roguetown/weapons/daggers32.dmi'
	parrysound = list('sound/combat/parry/bladed/bladedmedium (1).ogg','sound/combat/parry/bladed/bladedmedium (2).ogg','sound/combat/parry/bladed/bladedmedium (3).ogg')
	swingsound = list('sound/combat/wooshes/bladed/wooshmed (1).ogg','sound/combat/wooshes/bladed/wooshmed (2).ogg','sound/combat/wooshes/bladed/wooshmed (3).ogg')
	throwforce = 15
	slot_flags = ITEM_SLOT_HIP
	thrown_bclass = BCLASS_CHOP
	w_class = WEIGHT_CLASS_NORMAL
	smeltresult = /obj/item/ingot/steel
	picklvl = 0.8
	is_tool = TRUE

/obj/item/rogueweapon/huntingknife/cleaver/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.5,
"sx" = -10,
"sy" = 0,
"nx" = 13,
"ny" = 2,
"wx" = -8,
"wy" = 2,
"ex" = 5,
"ey" = 2,
"northabove" = 0,
"southabove" = 1,
"eastabove" = 1,
"westabove" = 0,
"nturn" = 21,
"sturn" = -18,
"wturn" = -18,
"eturn" = 21,
"nflip" = 0,
"sflip" = 8,
"wflip" = 8,
"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/rogueweapon/huntingknife/chefknife
	force = 15
	name = "chef's knife"
	desc = "Keep it in the kitchen!"
	possible_item_intents = list(/datum/intent/dagger/cut, /datum/intent/dagger/chop/cleaver, /datum/intent/dagger/thrust)
	icon_state = "chefsknife"
	icon = 'icons/roguetown/weapons/daggers32.dmi'
	parrysound = list('sound/combat/parry/bladed/bladedmedium (1).ogg','sound/combat/parry/bladed/bladedmedium (2).ogg','sound/combat/parry/bladed/bladedmedium (3).ogg')
	swingsound = list('sound/combat/wooshes/bladed/wooshmed (1).ogg','sound/combat/wooshes/bladed/wooshmed (2).ogg','sound/combat/wooshes/bladed/wooshmed (3).ogg')
	throwforce = 15
	slot_flags = ITEM_SLOT_HIP
	thrown_bclass = BCLASS_CUT
	w_class = WEIGHT_CLASS_SMALL
	smeltresult = /obj/item/ingot/steel
	picklvl = 0.9
	is_tool = TRUE

/obj/item/rogueweapon/huntingknife/combat //>Combat knife //>Literally never seen it used in combat
	force = 22 //Hunting knife's bigger, meaner older brother. No pick intent, so it deserves a slight damage bump.
	name = "seax"
	desc = "An intimidatingly large dagger, fit for both hand-to-hand combat and dae-to-dae laboring. The ancenstry of this centuries-old design runs red with Gronnic and Grenzelhoftian blood, alike."
	possible_item_intents = list(/datum/intent/dagger/chop/cleaver, /datum/intent/dagger/cut/heavy, /datum/intent/dagger/sucker_punch, /datum/intent/dagger/thrust/combat)
	icon_state = "combatknife"
	sheathe_icon = "combatknife"
	icon = 'icons/roguetown/weapons/daggers32.dmi'
	parrysound = list('sound/combat/parry/bladed/bladedmedium (1).ogg','sound/combat/parry/bladed/bladedmedium (2).ogg','sound/combat/parry/bladed/bladedmedium (3).ogg')
	swingsound = list('sound/combat/wooshes/bladed/wooshmed (1).ogg','sound/combat/wooshes/bladed/wooshmed (2).ogg','sound/combat/wooshes/bladed/wooshmed (3).ogg')
	throwforce = 16
	minstr = 9
	wdefense = 4
	slot_flags = ITEM_SLOT_HIP|ITEM_SLOT_MOUTH
	thrown_bclass = BCLASS_CHOP
	w_class = WEIGHT_CLASS_SMALL
	smeltresult = /obj/item/ingot/steel
	picklvl = 1.1
	is_tool = FALSE

/obj/item/rogueweapon/huntingknife/combat/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.5,"sx" = -10,"sy" = -8,"nx" = 13,"ny" = -8,"wx" = -8,"wy" = -7,"ex" = 7,"ey" = -8,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 90,"sturn" = -90,"wturn" = -80,"eturn" = 81,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/rogueweapon/huntingknife/combat/bronze
	name = "sydearmme"
	desc = "Wedged bronze and whittled rockwood, handfitted into the dagger's most ancient-of-ancestors. It bears marks of flintknapping along its middlewidth; a customary tradition that's purported to atune its edge to the forces of nature."
	icon_state = "bronzedagger"
	sheathe_icon = "bronzedagger"
	possible_item_intents = list(/datum/intent/dagger/cut, /datum/intent/dagger/chop/bronze, /datum/intent/dagger/sucker_punch, /datum/intent/dagger/thrust/bronze)
	force = 20 //Sidegrade of the combat knife. Less damage and lower multipliers, but more blade integrity and a reduced pick variable.
	wdefense = 3
	throwforce = 20
	max_blade_int = 250
	max_integrity = 130 //Less integrity as well.
	smeltresult = /obj/item/ingot/bronze

/obj/item/rogueweapon/huntingknife/combat/bronze/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.5,"sx" = -10,"sy" = -8,"nx" = 13,"ny" = -8,"wx" = -8,"wy" = -7,"ex" = 7,"ey" = -8,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 90,"sturn" = -90,"wturn" = -80,"eturn" = 81,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/datum/intent/dagger/thrust/combat
	name = "wedged thrust"
	icon_state = "instab"
	attack_verb = list("gouges")
	animname = "stab"
	blade_class = BCLASS_STAB
	hitsound = list('sound/combat/hits/bladed/genstab (1).ogg', 'sound/combat/hits/bladed/genstab (2).ogg', 'sound/combat/hits/bladed/genstab (3).ogg')
	penfactor = PEN_LIGHT
	damfactor = 0.9
	chargetime = 0
	clickcd = 8
	item_d_type = "stab"

/datum/intent/dagger/cut/rend
	name = "wicked slice"
	icon_state = "inrend"
	attack_verb = list("slices", "dices")
	animname = "cut"
	blade_class = BCLASS_CHOP
	reach = 1
	swingdelay = 10
	penfactor = PEN_NONE
	damfactor = 2
	clickcd = CLICK_CD_CHARGED
	no_early_release = TRUE
	hitsound = list('sound/combat/hits/bladed/genslash (1).ogg', 'sound/combat/hits/bladed/genslash (2).ogg', 'sound/combat/hits/bladed/genslash (3).ogg')
	item_d_type = "slash"
	misscost = 5 
	intent_intdamage_factor = 0.05

/obj/item/rogueweapon/huntingknife/combat/messer //Just as Grenzelhoft intended
	name = "kampfmesser"
	desc = "An undersized steel messer that barely fits into a conventional dagger sheath, the saving grace of any hunter. It lacks a tip for stabbing - yet the edge alone is sharp enough to hack most issues right away. \
	While it was brought over by Grenzelhoftian migrants, it is considered an Ferentian staple these daes - the right tool for the right job."
	possible_item_intents = list(/datum/intent/dagger/cut/rend, /datum/intent/dagger/chop/cleaver, /datum/intent/dagger/cut/heavy, /datum/intent/dagger/sucker_punch)
	icon_state = "minimesser"
	sheathe_icon = "minimesser"
	max_blade_int = 200
	max_integrity = 150
	special = /datum/special_intent/shin_swipe

/obj/item/rogueweapon/huntingknife/idagger/steel/rondel
	name = "rondel dagger"
	desc = "This is the traditional sidearm of a knight: a lightweight dagger of solid steel, well-balanced for delivering rapid thrusts that can shuck grapplers like oysters."
	icon_state = "rondel"
	sheathe_icon = "dagger_trainer"
	possible_item_intents = list(/datum/intent/dagger/thrust/quick, /datum/intent/dagger/thrust/rondel, /datum/intent/dagger/thrust/pick/rondel, /datum/intent/dagger/sucker_punch)
	wdefense = 4 //Slightly more defense than a regular dagger. Intended to function as a tool for countering grapplers or finishing off armored opponents with broken pieces.
	smeltresult = /obj/item/ingot/steel

/datum/intent/dagger/thrust/quick
	name = "quick thrust"
	desc = "Shank the fleshy interior of your opponent with reckless abandon; Strikes exceptionally quick, but the lack of technique will leave you dealing little damage to armour."
	attack_verb = list("thrusts", "shanks")
	penfactor = PEN_LIGHT
	intent_intdamage_factor = 0.1
	clickcd = 4 //Less penetration, doubled attack speed. This is either going to be extremely funny, or extremely evil.
	misscost = 10

/datum/intent/dagger/thrust/rondel
	name = "maillebreaker"
	desc = "Wedge the dagger between interlinked zones of armour and force it apart; Works especially well when wedged between maille links and plate armour."
	icon_state = "incarve"
	attack_verb = list("forcibly thrusts")
	animname = "stab"
	clickcd = CLICK_CD_FAST
	misscost = 10
	blade_class = BCLASS_STAB
	hitsound = list('sound/combat/hits/bladed/genstab (1).ogg', 'sound/combat/hits/bladed/genstab (2).ogg', 'sound/combat/hits/bladed/genstab (3).ogg')
	penfactor = PEN_NONE
	intent_intdamage_factor = BLUNT_DEFAULT_INT_DAMAGEFACTOR
	chargetime = 0
	item_d_type = "stab"

/datum/intent/dagger/thrust/pick/rondel
	name = "narrow pick"
	desc = "Manipulate your dagger's narrow length to wedge a strike through armor with exceptional dexterity; The follow-through leaves you briefly exposed, however."
	icon_state = "inpick"
	attack_verb = list("swiftly penetrates", "tactfully impales")
	hitsound = list('sound/combat/hits/bladed/genstab (1).ogg', 'sound/combat/hits/bladed/genstab (2).ogg', 'sound/combat/hits/bladed/genstab (3).ogg')
	penfactor = PEN_BSTEEL
	clickcd = CLICK_CD_MELEE
	swingdelay = 0.6 SECONDS
	damfactor = 1
	blade_class = BCLASS_PICK
	swingdelay_type = SWINGDELAY_PENALTY

/obj/item/rogueweapon/huntingknife/idagger/steel/kris
	name = "kris dagger"
	desc = "A large steel dagger with a unique, flame-shaped blade. It is coveted as a ceremonial tool by Astratan \
	priests and clerics, especially during rites of sacrifice; symbolically, of course."
	icon_state = "kris"
	sheathe_icon = "dagger_trainer"
	possible_item_intents = list(/datum/intent/dagger/cut/light, /datum/intent/dagger/thrust, /datum/intent/dagger/thrust/pick, /datum/intent/dagger/sucker_punch)
	wdefense = 4
	smeltresult = /obj/item/ingot/steel

/obj/item/rogueweapon/huntingknife/idagger/steel/kukri
	name = "kukri dagger"
	desc = "An evolution of the traditional steel dagger, from the courtesy of Zybantian smiths. The curvature is specifically designed to fit around a victim's throat."
	icon_state = "kukri"
	sheathe_icon = "dagger_trainer"
	possible_item_intents = list(/datum/intent/dagger/cut/rend, /datum/intent/dagger/chop/cleaver, /datum/intent/dagger/cut/heavy, /datum/intent/dagger/sucker_punch)
	wdefense = 5
	smeltresult = /obj/item/ingot/steel

/obj/item/rogueweapon/huntingknife/idagger
	possible_item_intents = list(/datum/intent/dagger/thrust,/datum/intent/dagger/cut, /datum/intent/dagger/thrust/pick, /datum/intent/dagger/sucker_punch)
	force = 15
	max_integrity = 100
	name = "iron dagger"
	desc = "This is a common dagger of iron."
	icon_state = "idagger"
	sheathe_icon = "idagger"
	smeltresult = /obj/item/ingot/iron
	picklvl = 1.0
	is_tool = FALSE
	special = /datum/special_intent/dagger_dash

/obj/item/rogueweapon/huntingknife/idagger/virtue
	possible_item_intents = list(/datum/intent/dagger/thrust,/datum/intent/dagger/cut, /datum/intent/dagger/thrust/pick, /datum/intent/dagger/sucker_punch)
	force = 12
	throwforce = 12
	max_integrity = 100
	name = "parrying dagger"
	desc = "A dagger with an enlongated crossguard, curved upwards on both ends to catch oncoming strikes."
	icon_state = "ddagger"
	sheathe_icon = "idagger"
	smeltresult = /obj/item/ingot/iron
	wdefense = 7
	picklvl = 1.0

// Heretical Knives

/obj/item/rogueweapon/huntingknife/idagger/steel/kris/zizo
	name = "avantyne dagger"
	desc = "It is tyme that you finally met your Lord. </br> The very moment of sacrifice; that imperceptable difference between a dagger's edge and a heart's chamber, crystallized into \
	a scalpel of bleeding darksteel. In the hands of Her trusted disciples, it serves as an unholy countermandate against order and sanity."
	icon_state = "zizodagger"
	sheathe_icon = "zizodagger"
	force = 25
	max_integrity = 250
	max_blade_int = 300
	embedding = list("embed_chance" = 20, "embedded_pain_multiplier" = 1.2, "embedded_fall_chance" = 0, "embedded_ignore_throwspeed_threshold" = TRUE)

/obj/item/rogueweapon/huntingknife/idagger/steel/kris/zizo/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/cursed_item, TRAIT_CABAL, "DAGGER")

/obj/item/rogueweapon/huntingknife/combat/messer/graggar
	name = "vicious seax"
	desc = "Strike true, for the blade is thy God."
	icon_state = "graggarseax"
	sheathe_icon = "graggarseax"
	force = 25
	max_integrity = 250
	max_blade_int = 300
	embedding = list("embed_chance" = 20, "embedded_pain_multiplier" = 1.2, "embedded_fall_chance" = 0, "embedded_ignore_throwspeed_threshold" = TRUE)

/obj/item/rogueweapon/huntingknife/combat/messer/graggar/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/cursed_item, TRAIT_HORDE, "DAGGER")

/obj/item/rogueweapon/huntingknife/idagger/steel/matthios //Master-of-none weapon. Heavier cut, higher WDEF, and a serviceable throwforce. 
	name = "gilded knife"
	desc = "Well, well, well; hello there, old sport!"
	possible_item_intents = list(/datum/intent/dagger/thrust,/datum/intent/dagger/cut/heavy, /datum/intent/dagger/thrust/pick, /datum/intent/dagger/sucker_punch)
	icon_state = "matthiosknife"
	sheathe_icon = "matthiosknife"
	force = 25
	wdefense = 8
	max_integrity = 250
	max_blade_int = 300
	sellprice = 100
	throwforce = 30 //Aim for something exposed. You don't get AP.
	embedding = list("embed_chance" = 99, "embedded_pain_multiplier" = 5, "embedded_fall_chance" = 0, "embedded_ignore_throwspeed_threshold" = TRUE)
	smeltresult = null

/obj/item/rogueweapon/huntingknife/idagger/steel/matthios/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/cursed_item, TRAIT_COMMIE, "DAGGER")

/obj/item/rogueweapon/huntingknife/idagger/steel/rondel/baotha
	name = "saccharine misericorde"
	desc = "Does thou not wish to live deliciously?"
	icon_state = "baothamisericorde"
	sheathe_icon = "baothamisericorde"
	force = 25
	max_integrity = 250
	max_blade_int = 300
	embedding = list("embed_chance" = 20, "embedded_pain_multiplier" = 1.2, "embedded_fall_chance" = 0, "embedded_ignore_throwspeed_threshold" = TRUE)

/obj/item/rogueweapon/huntingknife/idagger/steel/rondel/baotha/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/cursed_item, TRAIT_DEPRAVED, "DAGGER")

//

/* Wooden Daggers.
*  Intents, followed by the weapon itself.
*
*/
/datum/intent/dagger/thrust/wood
	penfactor = PEN_NONE
	blade_class = BCLASS_BLUNT
	hitsound = list('sound/combat/hits/blunt/metalblunt (1).ogg', 'sound/combat/hits/blunt/metalblunt (2).ogg', 'sound/combat/hits/blunt/metalblunt (3).ogg')

/datum/intent/dagger/thrust/pick/wood
	penfactor = PEN_NONE
	blade_class = BCLASS_BLUNT
	hitsound = list('sound/combat/hits/blunt/metalblunt (1).ogg', 'sound/combat/hits/blunt/metalblunt (2).ogg', 'sound/combat/hits/blunt/metalblunt (3).ogg')

/obj/item/rogueweapon/huntingknife/idagger/wood
	name = "wooden dagger"
	desc = "A wooden dagger. Good for training."
	icon_state = "wdagger"
	possible_item_intents = list(/datum/intent/dagger/thrust/wood, /datum/intent/dagger/sucker_punch, /datum/intent/dagger/thrust/pick/wood)
	force = 4 //half of a wielded wood sword's.
	thrown_bclass = BCLASS_BLUNT
	max_integrity = 90
	smeltresult = /obj/item/ash //It's a wooden dagger. What did you expect to happen?
	associated_skill = /datum/skill/combat/knives
	anvilrepair = /datum/skill/craft/carpentry //Wood swords get this, too.
	resistance_flags = FLAMMABLE //...It's made of wood.
	picklvl = 0.7

/obj/item/rogueweapon/huntingknife/idagger/steel
	name = "steel dagger"
	desc = "This is a dagger made of solid steel, more durable."
	icon_state = "sdagger"
	sheathe_icon = "sdagger"
	force = 20
	max_integrity = 150
	smeltresult = /obj/item/ingot/steel
	picklvl = 1.1

/obj/item/rogueweapon/huntingknife/idagger/steel/ancient
	name = "ancient dagger"
	desc = "A short blade, forged from polished gilbranze. It is violence that shepherds ambition, and it is ambition that will free this world from mortality's chains. Zizo, Zizo, Zizo - I call upon thee; bring forth the undying, so that your works may yet be done!"
	icon_state = "adagger"
	sheathe_icon = "adagger"
	smeltresult = /obj/item/ingot/aaslag
	picklvl = 0.7

/obj/item/rogueweapon/huntingknife/idagger/steel/ancient/decrepit
	name = "decrepit dagger"
	desc = "A short blade, wrought from frayed bronze and tanged within a rotwooden grip. Pieces of a former legionnaire's scabbard cling to the glimmerless alloy."
	force = 12
	max_integrity = 75
	blade_dulling = DULLING_SHAFT_CONJURED
	color = "#bb9696"
	anvilrepair = null
	randomize_blade_int_on_init = TRUE

/obj/item/rogueweapon/huntingknife/idagger/steel/corroded
	name = "corroded dagger"
	desc = "A wicked deliverer of poison, serrated and notched. Curved steel cradles the knuckles, ensuring that the wielder doesn't inflict the fatal dose on themselves. </br>I can coat this dagger in most poisons, ensuring that my next strike leaves a festering surprise."
	icon_state = "pdagger"
	sheathe_icon = "combatknife"

/obj/item/rogueweapon/huntingknife/idagger/warden_machete
	possible_item_intents = list(/datum/intent/dagger/thrust/weak, /datum/intent/dagger/cut/heavy, /datum/intent/dagger/chop/cleaver, /datum/intent/dagger/sucker_punch) // Stronger cut and chop, but no pick.
	force = 22 // Slightly more damage than a steel dagger.
	max_integrity = 130 // Slightly less integrity than a steel dagger.
	name = "Wardens' seax"
	desc = "A well-worn seax utilised by the Fraternity of Wardens both as a tool and weapon. Nearly as effective for hacking \
	down men as it is foiliage, but not quite as durable as more modern steel tools. More suitable for cutting than for thrusting."
	icon_state = "warden_machete"
	sheathe_icon = "warden_machete"

/obj/item/rogueweapon/huntingknife/idagger/steel/corroded/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/tipped_item)	//Lets you tip your weapon in poison

/obj/item/rogueweapon/huntingknife/idagger/steel/dirk
	name = "fanged dagger"
	desc = "A vicious dagger of drow make with a cruel, curved, fanglike blade."
	icon_state = "spiderdagger"
	sheathe_icon = "spiderdagger"
	force = 22 // Same as elvish dagger
	smeltresult = null

/obj/item/rogueweapon/huntingknife/idagger/steel/holysee
	name = "eclipsum dagger"
	desc = "A sliver of heaven, shaped into an elegant dagger. The alloy radiates with magnificence: a reminder that no matter how dark the nites grow, there will always be a dawn to follow. Such a dagger is reserved for the Holy See's bishops and priests - both as a symbol of their divine authority, and as a means of ritualistic bloodletting. </br>'..come forth, child o' myne, and be anointed in the Pantheon's light once more..'"
	force = 30 //The only instance of this dagger existing, outside of special admin-ran events, is when the Priest joins. They spawn with this on their person. Should be safe from Judgement-tier thefts.
	throwforce = 33
	throw_speed = 3
	armor_penetration = 50 //Only accounted for when thrown. Plays into the idea of 'divine intervention' - a literal 'hail mary' when facing down a terrible beast.
	embedding = list("embed_chance" = 99, "embedded_pain_multiplier" = 1, "embedded_fall_chance" = 0, "embedded_ignore_throwspeed_threshold" = TRUE) //The 'last resort' for a Bishop. Ensures penetration and embedding, at the cost of the dagger itself.
	max_integrity = 222
	max_blade_int = 333
	icon_state = "gsdagger"
	sheathe_icon = "gsdagger"
	smeltresult = /obj/item/ingot/silver
	is_silver = TRUE
	picklvl = 1.1

/obj/item/rogueweapon/huntingknife/idagger/steel/holysee/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_TENNITE,\
		added_force = 0,\
		added_blade_int = 50,\
		added_int = 50,\
		added_def = 2,\
	)

/obj/item/rogueweapon/huntingknife/idagger/steel/pestrasickle
	name ="plaguebringer sickle"
	desc = "A wicked edge brings feculent delights."
	icon_state = "pestrasickle"
	force = 22 // 10% - This is a 8 clickCD weapon
	max_integrity = 200

/obj/item/rogueweapon/huntingknife/idagger/steel/pestrasickle/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/tipped_item)	//Lets you tip your weapon in poison

/obj/item/rogueweapon/huntingknife/combat/messer/lesserpestrasickle
	name ="plaguebringer sickle"
	desc = "A wicked edge brings feculent delights. This one cannot be dipped in poison."
	icon_state = "pestrasickle"
	force = 22 // 10% - This is a 8 clickCD weapon
	max_integrity = 200

/obj/item/rogueweapon/huntingknife/idagger/dtace
	name = "'De Tace'"
	desc = "The right hand of the right hand, this narrow length of steel serves as a quick solution to petty greviences."
	possible_item_intents = list(/datum/intent/dagger/thrust/quick, /datum/intent/dagger/cut, /datum/intent/dagger/thrust/pick/rondel, /datum/intent/dagger/sucker_punch)
	icon_state = "stiletto"
	sheathe_icon = "stiletto"
	force = 25
	max_integrity = 200
	smeltresult = /obj/item/ingot/steel
	picklvl = 1.3

/obj/item/rogueweapon/huntingknife/idagger/dtace/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/tipped_item)	//Lets you tip your weapon in poison

/obj/item/rogueweapon/huntingknife/idagger/blacksteel
	name = "blacksteel dagger"
	desc = "A magnificent dagger of blacksteel. The epitome of elegance, without the woes that such weapons traditionally inherit."
	icon_state = "bs_dagger"
	sheathe_icon = "bs_dagger"
	force = 22
	wdefense = 7
	max_integrity = 180
	max_blade_int = 250
	smeltresult = /obj/item/ingot/blacksteel

/obj/item/rogueweapon/huntingknife/idagger/blacksteel/heavy
	name = "blacksteel misericorde"
	desc = "A magnificent armor-piercing dagger of blacksteel. The curved handle is said to naturally improve one's aim, while locked in a \
	lyfe-or-death struggle with plate-armored opponents."
	possible_item_intents = list(/datum/intent/dagger/thrust/quick, /datum/intent/dagger/thrust/rondel, /datum/intent/dagger/thrust/pick/rondel, /datum/intent/dagger/sucker_punch)
	icon_state = "bs_misericorde"
	sheathe_icon = "bs_misericorde"
	force = 25
	wdefense = 5
	max_integrity = 180
	max_blade_int = 300
	picklvl = 1.3

/obj/item/rogueweapon/huntingknife/idagger/steel/parrying
	name = "steel parrying dagger"
	force = 12
	throwforce = 12
	desc = "This is a parrying dagger made of solid steel, used to catch opponent's weapons in the handguard. It's a bit more dull, however."
	sheathe_icon = "spdagger"
	max_integrity = 175
	wdefense = 8		//This way with expert dagger skill you'd have ~12 defense. 1 higher than a kiteshield, but no arrow protection.
	picklvl = 1.1

/obj/item/rogueweapon/huntingknife/idagger/steel/parrying/vaquero
	name = "sail dagger"
	force = 15
	throwforce = 15
	desc = "An exceptionally protective parrying dagger popular in the Etruscan Isles, this dagger features a plain metal guard in the shape of a ship's sail."
	max_integrity = 200
	wdefense = 9		//This way with expert dagger skill you'd have ~13 defense. 2 higher than a kiteshield, but no arrow protection.
	icon_state = "sail_dagger"
	picklvl = 1.1

/obj/item/rogueweapon/huntingknife/idagger/steel/special
	icon_state = "sdaggeralt"
	sheathe_icon = "sdaggeralt"

/obj/item/rogueweapon/huntingknife/idagger/steel/kazengun
	name = "steel tanto"
	desc = "A steel dagger imported from the Kazengunese archipelago. A sturdy blade bears a subtle curve, set into a decorated circular crossguard. A waxed \
	wrapping of twisted cordage provides a secure grip."
	icon_state = "eastdagger"
	sheathe_icon = "tanto"
	picklvl = 1.2

/obj/item/rogueweapon/huntingknife/idagger/silver/kazengun
	name = "silver tanto"
	desc = "A silver dagger imported from the Kazengunese archipelago. A sturdy blade bears a subtle curve, set into a decorated circular crossguard. A waxed \
	wrapping of twisted cordage provides a secure grip."
	icon_state = "silvereastdagger"
	sheathe_icon = "silver_tanto"
	picklvl = 1.2

/obj/item/rogueweapon/huntingknife/idagger/steel/elvish
	name = "elvish dirk"
	desc = "A wave-bladed dagger of Elven design, whose elegant steel craftsmanship is only rivaled by its deceptive lethality."
	icon_state = "elfsdagger"
	sheathe_icon = "elfdagger"

/obj/item/rogueweapon/huntingknife/idagger/silver
	name = "silver dagger"
	desc = "A dagger of pure silver; the bane of vampyres, verevolves, deadites, and all other unsaintly nitecreechers. Errant light transforms into a blinding glare, when cast along the blade's edge."
	icon_state = "sildagger"
	sheathe_icon = "sildagger"
	force = 20
	wdefense = 6
	smeltresult = /obj/item/ingot/silver
	last_used = 0
	is_silver = TRUE
	picklvl = 1.1

/obj/item/rogueweapon/huntingknife/idagger/silver/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_TENNITE,\
		added_force = 0,\
		added_blade_int = 50,\
		added_int = 50,\
		added_def = 2,\
	)

/obj/item/rogueweapon/huntingknife/idagger/stake
	name = "sharpened stake"
	desc = "A branch that has been broken off of a vespermill tree, sharpened to a fine point. It can lay some unholy creechers to rest, but only by piercing their hearts."
	icon_state = "heavystake"
	possible_item_intents = list(/datum/intent/dagger/thrust/pick, /datum/intent/dagger/thrust/quick, /datum/intent/dagger/cut, /datum/intent/dagger/sucker_punch)
	force = 12
	throwforce = 12
	wdefense = 0
	max_integrity = 25
	sellprice = 5
	slot_flags = ITEM_SLOT_HIP
	smeltresult = /obj/item/rogueore/coal
	last_used = 0
	equip_delay_self = 0 //No delay when stowing away, without a scabbard.
	unequip_delay_self = 0 //No delay when drawing.
	inv_storage_delay = 0 //No delay when retrieving from a storage slot.
	anvilrepair = /datum/skill/craft/crafting

/obj/item/rogueweapon/huntingknife/idagger/silver/stake
	name = "silver-tipped stake"
	desc = "A branch that has been broken off of a holy tree, sharpened to a fine point and tipped with blessed silver. It can lay most unholy creechers to rest, but only by piercing their hearts."
	icon_state = "stake_silver"
	force = 20
	throwforce = 20
	wdefense = 0
	max_integrity = 50
	slot_flags = ITEM_SLOT_HIP
	smeltresult = /obj/item/rogueore/coal
	last_used = 0
	is_silver = TRUE
	equip_delay_self = 0 //No delay when stowing away, without a scabbard.
	unequip_delay_self = 0 //No delay when drawing.
	inv_storage_delay = 0 //No delay when retrieving from a storage slot.

/obj/item/rogueweapon/huntingknife/idagger/silver/stake/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/heart_stake)

/obj/item/rogueweapon/huntingknife/idagger/silver/stake/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_TENNITE,\
		added_force = 0,\
		added_blade_int = 100,\
		added_int = 0,\
		added_def = 0,\
	)

/obj/item/rogueweapon/huntingknife/idagger/silver/stake/preblessed/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_TENNITE,\
		silver_type = SILVER_TENNITE,\
		added_force = 0,\
		added_blade_int = 100,\
		added_int = 0,\
		added_def = 0,\
	)

/obj/item/rogueweapon/huntingknife/idagger/silver/stake/psy
	name = "arbalist stake"
	desc = "A branch that has been broken off of a boswellia tree, sharpened to a fine point and tipped with blessed inqusitorial silver. Created to specyfication of the acient order, it may be infused with Arbalist lux."
	icon_state = "stake_silver"
	force = 20
	throwforce = 25
	wdefense = 0  // last resort weapon
	max_integrity = 50
	slot_flags = ITEM_SLOT_HIP
	is_silver = TRUE
	var/luxinfused = FALSE

/obj/item/rogueweapon/huntingknife/idagger/silver/stake/psy/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_PSYDONIAN,\
		added_force = 4,\
		added_blade_int = 100,\
		added_int = 40,\
		added_def = 0,\
	)

/obj/item/rogueweapon/huntingknife/idagger/silver/stake/psy/examine(mob/user)
	. = ..()
	if(luxinfused)
		. += span_info("The stake is infused with lux, ready to burst into blessed fire.")
	
/obj/item/rogueweapon/huntingknife/idagger/silver/stake/psy/attack(mob/living/target, mob/living/user)
	. = ..()
	if(!luxinfused || obj_broken)
		return
	var/const/structure_damage = 1000
	var/const/radius = 1
	//Handle the mob impact, firstly.
	var/turf/fallzone = get_turf(target)
	if(!fallzone) // falback in case we hit somone without a turf (Harpy flying?)
		if(ismob(target))
			var/mob/living/carbon/human/M = target
			if(M.mob_biotypes & MOB_UNDEAD)
				M.reagents.add_reagent(/datum/reagent/water/blessed, 15)
			if(HAS_TRAIT(M, TRAIT_SILVER_WEAK))
				M.adjust_fire_stacks(12, /datum/status_effect/fire_handler/fire_stacks/sunder/blessed)
				M.ignite_mob()
				visible_message(span_warning("[target] erupts in divine flames upon being struck by [src]!"))
				M.apply_damage(50, BRUTE, spread_damage = TRUE)
				M.apply_damage(50, BURN, spread_damage = TRUE)
			else
				M.adjust_fire_stacks(12)
				M.ignite_mob()
				visible_message(span_warning("[target] is engulfed in flames upon being struck by [src]!"))
				M.apply_damage(75, BRUTE, spread_damage = TRUE)
				M.apply_damage(25, BURN, spread_damage = TRUE)
		return

	for(var/mob/living/carbon/human/M in range(radius, fallzone))
		if(M.mob_biotypes & MOB_UNDEAD)
			M.reagents.add_reagent(/datum/reagent/water/blessed, 15)
		if(HAS_TRAIT(M, TRAIT_SILVER_WEAK)) // I plaed psydonate miraclist VL. The silveweakness has to override all else
			M.adjust_fire_stacks(12, /datum/status_effect/fire_handler/fire_stacks/sunder/blessed)
			M.ignite_mob()
			visible_message(span_warning("[M] erupts in divine flames originating from [src]!"))
			M.apply_damage(50, BRUTE, spread_damage = TRUE)
			M.apply_damage(50, BURN, spread_damage = TRUE)
		else
			if(HAS_TRAIT(M, TRAIT_PSYDONITE)) // only for practicing psydonites, all of inqusition qualifies. I dont want arbalist linched
				M.adjust_fire_stacks(3)
				M.ignite_mob()
				visible_message(span_warning("[M] is singed by the flames originating from [src], yet the flames seem to avoid them!"))
				M.apply_damage(20, BRUTE, spread_damage = TRUE)
				M.apply_damage(5, BURN, spread_damage = TRUE)
			else
				M.adjust_fire_stacks(12)
				M.ignite_mob()
				visible_message(span_warning("[M] is engulfed in flames originating from [src]!"))
				M.apply_damage(75, BRUTE, spread_damage = TRUE)
				M.apply_damage(25, BURN, spread_damage = TRUE)
		
	for(var/turf/open/visual in range(radius, fallzone))
		var/obj/effect/temp_visual/luxturf/luxspread = new /obj/effect/temp_visual/luxturf(visual)
		var/datum/effect_system/smoke_spread/S = new /datum/effect_system/smoke_spread/fast // SMOKE EFFECT
		animate(luxspread, alpha = 255, time = 8)
		S.set_up(radius, fallzone)
		S.start()
	// Everything from this point has to do with what is damaged, additional structures can be added to the list to have different damage/effects!
	for(var/obj/structure/damaged in range(radius, fallzone))
		damaged.take_damage(structure_damage, BRUTE, "blunt", 1)
	for(var/turf/closed/wall/damagedwalls in range(radius, fallzone))
		damagedwalls.take_damage(structure_damage, BRUTE, "blunt", 1)
	for(var/turf/closed/mineral/aoemining in range(radius, fallzone))
		aoemining.take_damage(structure_damage, BRUTE,"blunt",1)
	
	luxinfused = FALSE
	src.obj_integrity = 1	//Keeps it from being fully destroyed
	src.obj_break()
	visible_message(span_warning("The [src] has exploded into holy fire, breaking in the process."))

#define BLOODRUNE_FIRE "<span style=color:#FF8C00;>Fire Rune</span>"
#define BLOODRUNE_WIND "<span style=color:#87CEFA;>Wind Rune</span>"
#define BLOODRUNE_EARTH "<span style=color:#8B4513;>Earth Rune</span>"
#define BLOODRUNE_WATER "<span style=color:#0000CD;>Water Rune</span>"
#define BLOODRUNE_NATURE "<span style=color:#32CD32;>Nature Rune</span>"
#define BLOODRUNE_FORCE "<span style=color:#FFFF00;>Force Rune</span>"

/obj/item/rogueweapon/huntingknife/idagger/silver/stake/blood
	name = "bloody stake"
	desc = "Weirdly looking wooden stake covered somebody's blood."
	icon_state = "blood_stake"
	force = 20 // 25 if we count blesing
	throwforce = 25
	wdefense = 0  // last resort weapon
	max_integrity = 50
	slot_flags = ITEM_SLOT_HIP
	is_silver = TRUE // arbalest blood is silver infused
	integrity_failure = 0 // Meant to be used to its destruction
	anvilrepair = null // as above ^
	always_destroy = TRUE // needed to be destoyed
	var/rune = null // aka why its here
	sellprice = 0

	
/obj/item/rogueweapon/huntingknife/idagger/silver/stake/blood/ComponentInitialize() // Lets say arbelest blood and lux alredy being... quite somthing, counts as blesing. Actualy here to work against undead
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = SILVER_PSYDONIAN,\
		silver_type = SILVER_PSYDONIAN,\
		added_force = 5,\
		added_blade_int = 0,\
		added_int = 0,\
		added_def = 0,\
	)

/obj/item/rogueweapon/huntingknife/idagger/silver/stake/blood/examine(mob/user)
	. = ..()
	if(user.mind)
		if(user.mind.has_spell(/obj/effect/proc_holder/spell/self/arbalist_blood_runes)) // only people with ability to use them recognise them
			. += span_info("Stake transformed with holy blood, suitable for housing the power of runes. Such power comes at a cost, and nothing can reverse this stake deterioration.")
			if(rune)
				. += span_info(" A [rune] is etched into the bloody wood.")
		else
			if(rune)
				. += span_info("There is a bloody sign etched into the wood.")

/obj/item/rogueweapon/huntingknife/idagger/silver/stake/blood/attack(mob/living/target, mob/living/user)
	if(!rune)
		return ..()
	var/used_rune = FALSE
	switch(rune)
		if(BLOODRUNE_FIRE)
			if(HAS_TRAIT(target, TRAIT_SILVER_WEAK))
				target.adjust_fire_stacks(5, /datum/status_effect/fire_handler/fire_stacks/sunder/blessed)
			else
				target.adjust_fire_stacks(5)
			target.ignite_mob()
			user.visible_message(span_warning("[src] erupts in flames, setting [target] on fire!"))
			used_rune = TRUE
		if(BLOODRUNE_WIND)
			user.apply_status_effect(/datum/status_effect/buff/lesser_haste, 15 SECONDS)
			target.apply_status_effect(/datum/status_effect/debuff/slow, 15 SECONDS)
			user.visible_message(span_warning("[src] emist a gust of wind, slowing [target] and hastening [user]!"))
			used_rune = TRUE
		if(BLOODRUNE_EARTH)
			if(target.has_status_effect(/datum/status_effect/buff/bloodrune_resistance))
				return ..()
			target.apply_status_effect(/datum/status_effect/debuff/clickcd, 6 SECONDS)
			target.apply_status_effect(/datum/status_effect/buff/bloodrune_resistance, 15 SECONDS)
			user.visible_message(span_warning("[src] creates earthy restrains on [target]!"))
			used_rune = TRUE
		if(BLOODRUNE_WATER)
			if(target.has_status_effect(/datum/status_effect/buff/bloodrune_resistance))
				return ..()
			ADD_TRAIT(target, TRAIT_MUTE, "BLOOD_RUNES")
			addtimer(CALLBACK(src, PROC_REF(remove_silence), target), wait = 10 SECONDS)
			user.visible_message(span_warning("[src] secretes dark liquid, covering [target] eyes and mouth!"))
			target.blind_eyes(6)			
			target.apply_status_effect(/datum/status_effect/buff/bloodrune_resistance, 15 SECONDS)
			used_rune = TRUE
		if(BLOODRUNE_NATURE)
			if(target.has_status_effect(/datum/status_effect/buff/bloodrune_resistance))
				return ..()
			target.apply_status_effect(/datum/status_effect/buff/bloodrune_resistance, 15 SECONDS)
			target.Immobilize(6 SECONDS)
			new /obj/effect/temp_visual/geas/long(get_turf(target))
			user.visible_message(span_warning("[src] errupts into roots, immobilising [target]!"))
			used_rune = TRUE
		if(BLOODRUNE_FORCE)
			if(target.has_status_effect(/datum/status_effect/debuff/yeetcd))
				return ..()
			var/scaling = 5
			target.apply_status_effect(/datum/status_effect/debuff/yeetcd)
			target.Slowdown(scaling)
			var/knockback_tiles = scaling
			if(target.resting)
				knockback_tiles = max(1, knockback_tiles / 2)
			var/turf/edge_target_turf = get_edge_target_turf(target, get_dir(user, target))
			if(istype(edge_target_turf))
				target.safe_throw_at(edge_target_turf, \
				knockback_tiles, \
				scaling, \
				user, \
				spin = FALSE, \
				force = target.move_force)
			used_rune = TRUE
			user.visible_message(span_warning("[src] errupts with a wave of force, trowing the [target]!"))

	..()

	if(used_rune)
		rune = null // Pay the blood tax
		src.take_damage(10) // Your weapon is disposable

/obj/item/rogueweapon/huntingknife/idagger/silver/stake/blood/proc/remove_silence(mob/living/carbon/target)
	REMOVE_TRAIT(target, TRAIT_MUTE, "BLOOD_RUNES")
	to_chat(target, span_warning("Black liquid leaves my mouth and eyes!"))


/obj/item/rogueweapon/huntingknife/idagger/silver/psydagger
	name = "psydonic dagger"
	desc = "An ornate dagger, plated in a ceremonial veneer of silver. The bane of vampyres and verevolves, in the hands of a faithful hunter."
	icon_state = "psydagger"
	sheathe_icon = "psydagger"
	smeltresult = /obj/item/ingot/silverblessed
	picklvl = 1.1
	is_tool = TRUE//let disciples use this for utility, TRAIT_WEAPONLESS prevents combat use of "tools" regardless.

/obj/item/rogueweapon/huntingknife/idagger/silver/psydagger/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_PSYDONIAN,\
		silver_type = SILVER_PSYDONIAN,\
		added_force = 0,\
		added_blade_int = 0,\
		added_int = 100,\
		added_def = 2,\
	)
	sellprice += 200

/obj/item/rogueweapon/huntingknife/stoneknife
	possible_item_intents = list(/datum/intent/dagger/cut,/datum/intent/dagger/chop)
	name = "stone knife"
	desc = "A crudely crafted knife made of stone."
	icon_state = "stone_knife"
	smeltresult = null
	max_integrity = 50
	max_blade_int = 100
	wdefense = 1
	resistance_flags = FLAMMABLE
	picklvl = 0.3

/obj/item/rogueweapon/huntingknife/stoneknife/kukri
	name = "jade kukri"
	desc = "A kukri made out of jade. Its more of a ceremonial piece than it is an implement of war, its somewhat fragile. Be gentle with it."
	icon = 'icons/roguetown/gems/gem_jade.dmi'
	icon_state = "kukri_jade"
	max_integrity = 75
	max_blade_int = 50
	wdefense = 3
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/rogueweapon/huntingknife/stoneknife/opalknife
	name = "opal knife"
	desc = "A beautiful knife carved out of opal. Its not intended for combat. It's presence is vital in some Crimson Elven ceremonies."
	icon = 'icons/roguetown/gems/gem_opal.dmi'
	icon_state = "knife_opal"
	max_integrity = 75
	max_blade_int = 50
	wdefense = 3
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/rogueweapon/huntingknife/idagger/silver/elvish
	name = "elvish dagger"
	desc = "This beautiful dagger is of intricate, elvish design. Sharper, too."
	force = 22
	icon_state = "elfdagger"
	sheathe_icon = "elfdagger"
	item_state = "elfdag"
	last_used = 0
	is_silver = FALSE
	picklvl = 1.2

/obj/item/rogueweapon/huntingknife/idagger/silver/elvish/drow
	name = "dark elvish dagger"
	desc = "A vicious wave-bladed dagger from the Underdark."
	force = 18
	last_used = 0
	is_silver = TRUE
	picklvl = 1.2

/obj/item/rogueweapon/huntingknife/idagger/navaja
	possible_item_intents = list(/datum/intent/dagger/thrust,/datum/intent/dagger/cut,  /datum/intent/dagger/thrust/pick)
	name = "navaja"
	desc = "A folding Etruscan knife valued by merchants, mercenaries and peasants for its convenience. It possesses a long hilt, allowing for a sizeable blade with good reach."
	force = 5
	icon_state = "navaja_c"
	item_state = "elfdag"
	var/extended = 0
	wdefense = 2
	sellprice = 30 //shiny :o
	picklvl = 1.0

/obj/item/rogueweapon/huntingknife/idagger/navaja/attack_self(mob/user)
	extended = !extended
	playsound(src.loc, 'sound/blank.ogg', 50, TRUE)
	if(extended)
		force = 20
		force_dynamic = 20
		wdefense = 6
		update_force_dynamic()
		update_wdefense_dynamic()
		w_class = WEIGHT_CLASS_NORMAL
		throwforce = 23
		icon_state = "navaja_o"
		attack_verb = list("slashed", "stabbed", "sliced", "torn", "ripped", "diced", "cut")
		sharpness = IS_SHARP
		playsound(user, 'sound/items/knife_open.ogg', 100, TRUE)
		equip_delay_self = initial(equip_delay_self)
		unequip_delay_self = initial(unequip_delay_self)
		inv_storage_delay = initial(inv_storage_delay)
	else
		force = 5
		force_dynamic = 5
		w_class = WEIGHT_CLASS_SMALL
		throwforce = 5
		icon_state = "navaja_c"
		attack_verb = list("stubbed", "poked")
		sharpness = IS_BLUNT
		wdefense = 2
		update_wdefense_dynamic()
		equip_delay_self = 0 SECONDS
		unequip_delay_self = 0 SECONDS
		inv_storage_delay = 0 SECONDS

/obj/item/rogueweapon/huntingknife/idagger/navaja/freifechter
	possible_item_intents = list(/datum/intent/dagger/thrust,/datum/intent/dagger/cut, /datum/intent/dagger/chop, /datum/intent/dagger/thrust/pick)
	name = "mountaineer's navaja"
	icon = 'icons/roguetown/weapons/special/freifechter32.dmi'
	desc = "A folding Etruscan knife valued by merchants, mercenaries and peasants for its convenience. This specific kind of ornate navaja is endemic to Szöréndnížina."
	force = 5
	icon_state = "mtnavaja_c"
	item_state = "elfdag"
	wdefense = 2
	sellprice = 50

/obj/item/rogueweapon/huntingknife/idagger/navaja/freifechter/attack_self(mob/user)
	extended = !extended
	playsound(src.loc, 'sound/blank.ogg', 50, TRUE)
	if(extended)
		force = 20
		update_force_dynamic()
		wdefense = 7
		wdefense_dynamic = 7
		w_class = WEIGHT_CLASS_NORMAL
		throwforce = 23
		icon_state = "mtnavaja_o"
		attack_verb = list("slashed", "stabbed", "sliced", "torn", "ripped", "diced", "cut")
		sharpness = IS_SHARP
		playsound(user, 'sound/items/knife_open.ogg', 100, TRUE)
		equip_delay_self = initial(equip_delay_self)
		unequip_delay_self = initial(unequip_delay_self)
		inv_storage_delay = initial(inv_storage_delay)
	else
		force = 5
		update_force_dynamic()
		w_class = WEIGHT_CLASS_SMALL
		throwforce = 5
		icon_state = "mtnavaja_c"
		attack_verb = list("stubbed", "poked")
		sharpness = IS_BLUNT
		wdefense = 2
		update_wdefense_dynamic()
		equip_delay_self = 0 SECONDS
		unequip_delay_self = 0 SECONDS
		inv_storage_delay = 0 SECONDS


/obj/item/rogueweapon/huntingknife/throwingknife
	name = "iron tossblade"
	desc = "Paradoxical; why is it called a blade when it is meant for tossing? Or is it the act of cutting post-toss that makes it a blade? ...Are arrows tossblades, too? </br>This dagger can be stowed away inside a pair of boots, permitting it to be quickly drawn when needed."
	item_state = "bone_dagger"
	force = 10
	throwforce = 22
	throw_speed = 4
	max_integrity = 50
	armor_penetration = 30
	wdefense = 1
	icon_state = "throw_knifei"
	embedding = list("embed_chance" = 25, "embedded_pain_multiplier" = 4, "embedded_fall_chance" = 10, "embedded_ignore_throwspeed_threshold" = TRUE)
	possible_item_intents = list(/datum/intent/dagger/thrust, /datum/intent/dagger/chop)
	smeltresult = null
	thrown_damage_flag = "piercing"		//Checks piercing type like an arrow.
	picklvl = 0.8
	is_tool = FALSE

/obj/item/rogueweapon/huntingknife/throwingknife/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.5,"sx" = -10,"sy" = -3,"nx" = 11,"ny" = -3,"wx" = -4,"wy" = -3,"ex" = 5,"ey" = -3,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/rogueweapon/huntingknife/throwingknife/kazengun
	name = "eastern tossblade"
	desc = "A four pointed throwing knife ground and sharpened from a single piece of metal. The design is intended to solve one of weaknesses of basic tossblades; \
	more points means these are more likely to land point-first. </br>This dagger can be stowed away inside a pair of boots, permitting it to be quickly drawn when needed."
	icon_state = "easttossblade"
	picklvl = 0.8

/obj/item/rogueweapon/huntingknife/throwingknife/steel
	name = "steel tossblade"
	desc = "There are rumors of some sea-marauders loading these into metal tubes with explosive powder to launch then fast and far. Probably won't catch on. </br>This dagger can be stowed away inside a pair of boots, permitting it to be quickly drawn when needed."
	item_state = "bone_dagger"
	throwforce = 28
	max_integrity = 100
	armor_penetration = 40
	icon_state = "throw_knifes"
	embedding = list("embed_chance" = 30, "embedded_pain_multiplier" = 4, "embedded_fall_chance" = 5, "embedded_ignore_throwspeed_threshold" = TRUE)
	picklvl = 0.9

/obj/item/rogueweapon/huntingknife/throwingknife/steel/ancient
	name = "ancient tossblade"
	desc = "A sliver of polished gilbranze, delicately carved into a throwing dagger. A favorite amongst Zizo's undying cabal, and especially amongst Her assassins; what better-a-tool to slip through another's neck? </br>This dagger can be stowed away inside a pair of boots, permitting it to be quickly drawn when needed."
	icon_state = "throw_knifea"
	picklvl = 0.6

/obj/item/rogueweapon/huntingknife/throwingknife/steel/ancient/decrepit
	name = "decrepit tossblade"
	desc = "Chunks of frayed bronze, crudely sharpened into throwing daggers. You might be better off chucking the silverware at them, at this rate. </br>This dagger can be stowed away inside a pair of boots, permitting it to be quickly drawn when needed."
	color = "#bb9696"
	force = 7
	throwforce = 16
	randomize_blade_int_on_init = TRUE
	picklvl = 0.6

/obj/item/rogueweapon/huntingknife/throwingknife/silver
	name = "silver tossblade"
	desc = "A relative to the silver dagger; thinner, flimsier, but capable of being thrown with exceptional accuracy. Seasoned pursuers of unholy creechers oft-keep one hidden on themselves, just in case. </br>This dagger can be stowed away inside a pair of boots, permitting it to be quickly drawn when needed."
	item_state = "bone_dagger"
	force = 10
	throwforce = 20
	armor_penetration = 50
	max_integrity = 150
	wdefense = 3
	icon_state = "throw_knifesil"
	embedding = list("embed_chance" = 50, "embedded_pain_multiplier" = 4, "embedded_fall_chance" = 0, "embedded_ignore_throwspeed_threshold" = TRUE)
	is_silver = TRUE
	picklvl = 0.9

/obj/item/rogueweapon/huntingknife/throwingknife/silver/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_TENNITE,\
		added_force = 0,\
		added_blade_int = 0,\
		added_int = 100,\
		added_def = 3,\
	)

/obj/item/rogueweapon/huntingknife/throwingknife/psydon
	name = "psydonic tossblade"
	desc = "An unconventional method of delivering silver to a heretic; but one PSYDON smiles at, all the same. Doubles as an actual knife in a pinch, though obviously not as well. </br>This dagger can be stowed away inside a pair of boots, permitting it to be quickly drawn when needed."
	item_state = "bone_dagger"
	force = 10
	throwforce = 20
	armor_penetration = 50
	max_integrity = 150
	wdefense = 3
	icon_state = "throw_knifep"
	embedding = list("embed_chance" = 50, "embedded_pain_multiplier" = 4, "embedded_fall_chance" = 0, "embedded_ignore_throwspeed_threshold" = TRUE)
	is_silver = TRUE
	picklvl = 0.9

/obj/item/rogueweapon/huntingknife/throwingknife/psydon/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_PSYDONIAN,\
		added_force = 0,\
		added_blade_int = 0,\
		added_int = 100,\
		added_def = 3,\
	)

/obj/item/rogueweapon/huntingknife/throwingknife/blacksteel
	name = "blacksteel tossblade"
	desc = "A magnificent tossblade of blacksteel. Unorthodox, but nevertheless beloved by assassins who can afford the price - and can't leave anything to chance. </br>This dagger can be stowed away inside a pair of boots, permitting it to be quickly drawn when needed."
	item_state = "throw_knifebs"
	max_integrity = 50
	max_blade_int = 200
	force = 16
	throwforce = 28
	armor_penetration = 50
	icon_state = "throw_knifebs"
	embedding = list("embed_chance" = 60, "embedded_pain_multiplier" = 5, "embedded_fall_chance" = 0, "embedded_ignore_throwspeed_threshold" = TRUE)
	smeltresult = null

/obj/item/rogueweapon/huntingknife/throwingknife/bauernwehr
	name = "bauernwehr"
	desc = "The pilgrim's fondest friend — a short but sharp blade fitted to a wooden handle. Known to Grenzelhoft as the 'bauernwehr', these knives ensure that no labors are without an answer. This knife can be stowed in a boot."
	icon_state = "throw_knifei"
	wdefense = 1
	max_blade_int = 250
	max_integrity = 250
	force = 10
	throwforce = 10
	throw_speed = 2
	armor_penetration = 20
	embedding = list("embed_chance" = 75, "embedded_pain_multiplier" = 5, "embedded_fall_chance" = 10, "embedded_ignore_throwspeed_threshold" = TRUE)
	possible_item_intents = list(/datum/intent/dagger/cut, /datum/intent/dagger/chop/cleaver, /datum/intent/snip, /datum/intent/dagger/thrust/quick)
	picklvl = 0.8
	is_tool = TRUE//has snip for whatever reason so lets let them use it.

/obj/item/rogueweapon/huntingknife/scissors
	possible_item_intents = list(/datum/intent/snip, /datum/intent/dagger/thrust, /datum/intent/dagger/cut)
	max_integrity = 100
	name = "iron scissors"
	desc = "Scissors made of iron that may be used to salvage usable materials from clothing."
	icon = 'icons/roguetown/weapons/misc32.dmi'
	icon_state = "iscissors"
	inv_storage_delay = null
	is_tool = TRUE

/obj/item/rogueweapon/huntingknife/scissors/steel
	force = 14
	max_integrity = 150
	name = "steel scissors"
	desc = "Scissors made of solid steel that may be used to salvage usable materials from clothing, more durable and a tad more deadly than their iron counterpart."
	icon_state = "sscissors"
	smeltresult = /obj/item/ingot/steel

/obj/item/rogueweapon/huntingknife/pre_attack(atom/target, mob/living/user, params)
	if(user.used_intent?.type == /datum/intent/snip && isitem(target))
		var/obj/item/item = target
		var/skill = user.get_skill_level(/datum/skill/craft/sewing)
		if(item.try_salvage(user, skill, skill))
			return TRUE
	return ..()

/datum/intent/snip // The salvaging intent!
	name = "snip"
	icon_state = "insnip"
	chargetime = 0
	noaa = TRUE
	dodgeable_intent = FALSE
	parriable_intent = FALSE
	misscost = 0
	no_attack = TRUE
	releasedrain = 0
	blade_class = BCLASS_PUNCH

/obj/item/rogueweapon/huntingknife/scissors/attack(mob/living/M, mob/living/user)
	// Check if using snip intent and targeting a human's head or skull
	if(user.used_intent.type == /datum/intent/snip && ishuman(M))
		var/mob/living/carbon/human/H = M
		// Check if targeting the head or skull zone
		if(user.zone_selected == BODY_ZONE_HEAD || user.zone_selected == BODY_ZONE_PRECISE_SKULL)
			var/list/options = list("hairstyle", "facial hairstyle", "maintain haircut")
			var/chosen = input(user, "What would you like to style?", "Hair Styling") as null|anything in options
			if(!chosen)
				return

			switch(chosen)
				if("hairstyle")
					var/datum/customizer_choice/bodypart_feature/hair/head/humanoid/hair_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/head/humanoid)
					var/list/valid_hairstyles = list()
					for(var/hair_type in hair_choice.sprite_accessories)
						var/datum/sprite_accessory/hair/head/hair = new hair_type()
						valid_hairstyles[hair.name] = hair_type

					var/new_style = input(user, "Choose their hairstyle", "Hair Styling") as null|anything in valid_hairstyles
					if(new_style)
						user.visible_message(span_notice("[user] begins styling [H]'s hair..."), span_notice("You begin styling [H == user ? "your" : "[H]'s"] hair..."))
						if(!do_after(user, 30 SECONDS, target = H))
							to_chat(user, span_warning("The styling was interrupted!"))
							return

						var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
						if(head && head.bodypart_features)
							var/datum/bodypart_feature/hair/head/current_hair = null
							for(var/datum/bodypart_feature/hair/head/hair_feature in head.bodypart_features)
								current_hair = hair_feature
								break

							if(current_hair)
								var/datum/customizer_entry/hair/hair_entry = new()
								hair_entry.hair_color = current_hair.hair_color

								// Preserve gradients and their colors
								if(istype(current_hair, /datum/bodypart_feature/hair/head))
									hair_entry.natural_gradient = current_hair.natural_gradient
									hair_entry.natural_color = current_hair.natural_color
									if(hasvar(current_hair, "hair_dye_gradient"))
										hair_entry.dye_gradient = current_hair.hair_dye_gradient
									if(hasvar(current_hair, "hair_dye_color"))
										hair_entry.dye_color = current_hair.hair_dye_color

								var/datum/bodypart_feature/hair/head/new_hair = new()
								new_hair.set_accessory_type(valid_hairstyles[new_style], hair_entry.hair_color, H)
								hair_choice.customize_feature(new_hair, H, null, hair_entry)

								head.remove_bodypart_feature(current_hair)
								head.add_bodypart_feature(new_hair)
								playsound(src, 'sound/items/flint.ogg', 50, TRUE)
								user.visible_message(span_notice("[user] finishes styling [H]'s hair."), span_notice("You finish styling [H == user ? "your" : "[H]'s"] hair."))
								H.add_stress(/datum/stressevent/fresh_haircut)

				if("facial hairstyle")
					var/datum/customizer_choice/bodypart_feature/hair/facial/humanoid/facial_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/facial/humanoid)
					var/list/valid_facial_hairstyles = list()
					for(var/facial_type in facial_choice.sprite_accessories)
						var/datum/sprite_accessory/hair/facial/facial = new facial_type()
						valid_facial_hairstyles[facial.name] = facial_type

					var/new_style = input(user, "Choose their facial hairstyle", "Hair Styling") as null|anything in valid_facial_hairstyles
					if(new_style)
						user.visible_message(span_notice("[user] begins styling [H]'s facial hair..."), span_notice("You begin styling [H == user ? "your" : "[H]'s"] facial hair..."))
						if(!do_after(user, 60 SECONDS, target = H))
							to_chat(user, span_warning("The styling was interrupted!"))
							return

						var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
						if(head && head.bodypart_features)
							var/datum/bodypart_feature/hair/facial/current_facial = null
							for(var/datum/bodypart_feature/hair/facial/facial_feature in head.bodypart_features)
								current_facial = facial_feature
								break

							if(current_facial)
								var/datum/customizer_entry/hair/facial/facial_entry = new()
								facial_entry.hair_color = current_facial.hair_color
								facial_entry.accessory_type = current_facial.accessory_type

								var/datum/bodypart_feature/hair/facial/new_facial = new()
								new_facial.set_accessory_type(valid_facial_hairstyles[new_style], facial_entry.hair_color, H)
								facial_choice.customize_feature(new_facial, H, null, facial_entry)

								head.remove_bodypart_feature(current_facial)
								head.add_bodypart_feature(new_facial)
								playsound(src, 'sound/items/flint.ogg', 50, TRUE)
								user.visible_message(span_notice("[user] finishes styling [H]'s facial hair."), span_notice("You finish styling [H == user ? "your" : "[H]'s"] facial hair."))
								H.add_stress(/datum/stressevent/fresh_haircut)

				if("maintain haircut")
					user.visible_message(span_notice("[user] begins tidying up [H]'s hair..."), span_notice("You begin tidying up [H == user ? "your" : "[H]'s"] hair..."))
					if(!do_after(user, 15 SECONDS, target = H))
						to_chat(user, span_warning("The tidying was interrupted!"))
						return
					playsound(src, 'sound/items/flint.ogg', 50, TRUE)
					user.visible_message(span_notice("[user] finishes tidying up [H]'s hair."), span_notice("You finish tidying up [H == user ? "your" : "[H]'s"] hair."))
					H.add_stress(/datum/stressevent/fresh_haircut)
			return TRUE
	// If not using snip intent on head/skull or not a human, proceed with normal attack
	if(user.used_intent.type == /datum/intent/snip)
		if(ishuman(M))
			var/mob/living/carbon/human/H = M
			var/list/options = list("hairstyle", "facial hairstyle", "maintain haircut")
			var/chosen = input(user, "What would you like to style?", "Hair Styling") as null|anything in options
			if(!chosen)
				return

			switch(chosen)
				if("hairstyle")
					var/datum/customizer_choice/bodypart_feature/hair/head/humanoid/hair_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/head/humanoid)
					var/list/valid_hairstyles = list()
					for(var/hair_type in hair_choice.sprite_accessories)
						var/datum/sprite_accessory/hair/head/hair = new hair_type()
						valid_hairstyles[hair.name] = hair_type

					var/new_style = input(user, "Choose their hairstyle", "Hair Styling") as null|anything in valid_hairstyles
					if(new_style)
						user.visible_message(span_notice("[user] begins styling [H]'s hair..."), span_notice("You begin styling [H == user ? "your" : "[H]'s"] hair..."))
						if(!do_after(user, 60 SECONDS, target = H))
							to_chat(user, span_warning("The styling was interrupted!"))
							return

						var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
						if(head && head.bodypart_features)
							var/datum/bodypart_feature/hair/head/current_hair = null
							for(var/datum/bodypart_feature/hair/head/hair_feature in head.bodypart_features)
								current_hair = hair_feature
								break

							if(current_hair)
								var/datum/customizer_entry/hair/hair_entry = new()
								hair_entry.hair_color = current_hair.hair_color

								// Preserve gradients and their colors
								if(istype(current_hair, /datum/bodypart_feature/hair/head))
									hair_entry.natural_gradient = current_hair.natural_gradient
									hair_entry.natural_color = current_hair.natural_color
									if(hasvar(current_hair, "hair_dye_gradient"))
										hair_entry.dye_gradient = current_hair.hair_dye_gradient
									if(hasvar(current_hair, "hair_dye_color"))
										hair_entry.dye_color = current_hair.hair_dye_color

								var/datum/bodypart_feature/hair/head/new_hair = new()
								new_hair.set_accessory_type(valid_hairstyles[new_style], hair_entry.hair_color, H)
								hair_choice.customize_feature(new_hair, H, null, hair_entry)

								head.remove_bodypart_feature(current_hair)
								head.add_bodypart_feature(new_hair)
								playsound(src, 'sound/items/flint.ogg', 50, TRUE)
								user.visible_message(span_notice("[user] finishes styling [H]'s hair."), span_notice("You finish styling [H == user ? "your" : "[H]'s"] hair."))
								H.add_stress(/datum/stressevent/fresh_haircut)

				if("facial hairstyle")
					var/datum/customizer_choice/bodypart_feature/hair/facial/humanoid/facial_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/facial/humanoid)
					var/list/valid_facial_hairstyles = list()
					for(var/facial_type in facial_choice.sprite_accessories)
						var/datum/sprite_accessory/hair/facial/facial = new facial_type()
						valid_facial_hairstyles[facial.name] = facial_type

					var/new_style = input(user, "Choose their facial hairstyle", "Hair Styling") as null|anything in valid_facial_hairstyles
					if(new_style)
						user.visible_message(span_notice("[user] begins styling [H]'s facial hair..."), span_notice("You begin styling [H == user ? "your" : "[H]'s"] facial hair..."))
						if(!do_after(user, 60 SECONDS, target = H))
							to_chat(user, span_warning("The styling was interrupted!"))
							return

						var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
						if(head && head.bodypart_features)
							var/datum/bodypart_feature/hair/facial/current_facial = null
							for(var/datum/bodypart_feature/hair/facial/facial_feature in head.bodypart_features)
								current_facial = facial_feature
								break

							if(current_facial)
								var/datum/customizer_entry/hair/facial/facial_entry = new()
								facial_entry.hair_color = current_facial.hair_color
								facial_entry.accessory_type = current_facial.accessory_type

								var/datum/bodypart_feature/hair/facial/new_facial = new()
								new_facial.set_accessory_type(valid_facial_hairstyles[new_style], facial_entry.hair_color, H)
								facial_choice.customize_feature(new_facial, H, null, facial_entry)

								head.remove_bodypart_feature(current_facial)
								head.add_bodypart_feature(new_facial)
								playsound(src, 'sound/items/flint.ogg', 50, TRUE)
								user.visible_message(span_notice("[user] finishes styling [H]'s facial hair."), span_notice("You finish styling [H == user ? "your" : "[H]'s"] facial hair."))
								H.add_stress(/datum/stressevent/fresh_haircut)

				if("maintain haircut")
					user.visible_message(span_notice("[user] begins tidying up [H]'s hair..."), span_notice("You begin tidying up [H == user ? "your" : "[H]'s"] hair..."))
					if(!do_after(user, 15 SECONDS, target = H))
						to_chat(user, span_warning("The tidying was interrupted!"))
						return
					playsound(src, 'sound/items/flint.ogg', 50, TRUE)
					user.visible_message(span_notice("[user] finishes tidying up [H]'s hair."), span_notice("You finish tidying up [H == user ? "your" : "[H]'s"] hair."))
					H.add_stress(/datum/stressevent/fresh_haircut)
			return
	return ..()

/obj/item/rogueweapon/huntingknife/attack_obj(obj/O, mob/living/user)
	if(user.used_intent.type == /datum/intent/snip && isitem(O))
		var/obj/item/item = O
		var/skill = user.get_skill_level(/datum/skill/craft/sewing)
		if(item.try_salvage(user, skill, skill))
			return
	return ..()

/// TEMPLAR KNIVES

/obj/item/rogueweapon/huntingknife/idagger/steel/astrata
	name = "dawnbringer"
	desc = "A blade forged in the name of the Sun Tyrant. Radiant, sharp, and imbued with a glimmering sheen. \
	For when Her order demands it."
	icon = 'icons/roguetown/weapons/templar_daggers32.dmi'
	icon_state = "astrata_dagger"

/obj/item/rogueweapon/huntingknife/idagger/steel/kris/ravox
	name = "echo of triumph"
	desc = "It is said that when Ravox killed Graggar, thousands of swords were broken into pieces,\
	and the Warrior-God himself reforged them into smaller blades to be wielded by his most honorable followers.\
	This dagger is reforged in the same manner - reforged from the blade of a broken greatsword, and then tempered with holy steel\n\n\
	Broken, Reforged, Tempered."
	icon = 'icons/roguetown/weapons/templar_daggers32.dmi'
	icon_state = "ravox_dagger"

/obj/item/rogueweapon/huntingknife/idagger/steel/kris/malum
	name = "embertongue"
	desc = "A wavy dagger forged with an unnatural curve. Such curve is hard to maintain and keep right on a dagger -\
	a true sign of the mastery of the smith. Surely, Malum looks favorably upon such a blade."
	icon = 'icons/roguetown/weapons/templar_daggers32.dmi'
	icon_state = "malum_dagger"

/obj/item/rogueweapon/huntingknife/idagger/steel/dendor
	name = "briarfang"
	desc = "A dagger formed out of a piece of heartwood extracted from a sylph, coupled with the remnants of a mad elemental.\
	Neither of these materials should make a sharp or proper blade, yet the handle is as strong as ebony, its edge sharp as obsidian\
	and its blade sturdy as steel. There might be a method to madness, after all."
	possible_item_intents = list(/datum/intent/dagger/cut/rend, /datum/intent/dagger/chop/cleaver, /datum/intent/dagger/cut/heavy, /datum/intent/dagger/sucker_punch)
	icon = 'icons/roguetown/weapons/templar_daggers32.dmi'
	icon_state = "dendor_dagger"

/obj/item/rogueweapon/huntingknife/idagger/steel/abyssor
	name = "riptide fang"
	desc = "A fierce, curved dagger quenched in the blood of an abyssal creechur, with its handles forged out of steel wrapped\
	around its bone. Sharp, and curved, able to butcher and flense with ease. A practical tool, and deadly weapon at once."
	icon = 'icons/roguetown/weapons/templar_daggers32.dmi'
	icon_state = "abyssor_dagger"

/obj/item/rogueweapon/huntingknife/idagger/steel/necra_osteotome
	name = "osteotome"
	desc = "A macabre cleaver. The hilt is made from a human spine reinforced with a steel tang.\
	A reminder of mortality."
	possible_item_intents = list(/datum/intent/dagger/cut/rend, /datum/intent/dagger/chop/cleaver, /datum/intent/dagger/cut/heavy, /datum/intent/dagger/sucker_punch)
	icon = 'icons/roguetown/weapons/templar_daggers32.dmi'
	icon_state = "necra_dagger"

/obj/item/rogueweapon/huntingknife/idagger/steel/noc_twilight
	name = "twilight fang"
	desc = "A large blade with the profile of a rondel dagger. A rondel is not oft thrown, but this blade is unnaturally light when hurled, yet heavy and stiff when wielded.\
	Noc's faithful find it suits them well."
	possible_item_intents = list(/datum/intent/dagger/thrust/quick, /datum/intent/dagger/cut, /datum/intent/dagger/thrust/pick/rondel, /datum/intent/dagger/sucker_punch)
	icon = 'icons/roguetown/weapons/templar_daggers32.dmi'
	icon_state = "noc_dagger"

/obj/item/rogueweapon/huntingknife/idagger/steel/rondel/eora_misericorde
	name = "misericorde"
	desc = "A parrying dagger created to be used in the free hand and deliver mercy to the foes you've bested.\
	Eora's love protects; her grace absolves."
	icon = 'icons/roguetown/weapons/templar_daggers32.dmi'
	icon_state = "eora_dagger"

/obj/item/rogueweapon/huntingknife/idagger/steel/devilsknife
	name = "devilsknife"
	desc = "More a sickle than a knife. It is said that Xylix once won these in a game of chance against an archdevil.\
	These are simple reproductions, with jingling bells attached to the blades."
	possible_item_intents = list(/datum/intent/dagger/cut/rend, /datum/intent/dagger/chop/cleaver, /datum/intent/dagger/cut/heavy, /datum/intent/dagger/sucker_punch)
	icon = 'icons/roguetown/weapons/templar_daggers32.dmi'
	icon_state = "devilsknife"

