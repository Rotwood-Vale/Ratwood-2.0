#define POLEAXE_STOCK_INTENTS list(/datum/intent/axe/cut, /datum/intent/axe/chop, /datum/intent/mace/strike)
#define POLEAXE_STOCK_GRIPPED_INTENTS list(/datum/intent/axe/cut/long/poleaxe, /datum/intent/axe/chop/long/poleaxe, /datum/intent/mace/strike/poleaxe, /datum/intent/spear/thrust)

//axe objs ฅ^•ﻌ•^ฅ

/obj/item/rogueweapon/stoneaxe
	slot_flags = ITEM_SLOT_HIP | ITEM_SLOT_BACK
	force = 18
	force_wielded = 20
	possible_item_intents = list(/datum/intent/axe/chop/stone)
	name = "stone axe"
	desc = "A rough stone axe. Badly balanced."
	icon_state = "stoneaxe"
	icon = 'icons/roguetown/weapons/axes32.dmi'
	item_state = "axe"
	lefthand_file = 'icons/mob/inhands/weapons/rogue_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/rogue_righthand.dmi'
	//dropshrink = 0.75
	parrysound = list('sound/combat/parry/wood/parrywood (1).ogg', 'sound/combat/parry/wood/parrywood (2).ogg', 'sound/combat/parry/wood/parrywood (3).ogg')
	swingsound = BLADEWOOSH_MED
	associated_skill = /datum/skill/combat/axes
	max_blade_int = 100
	minstr = 8
	wdefense = 1
	w_class = WEIGHT_CLASS_BULKY
	wlength = WLENGTH_SHORT
	pickup_sound = 'sound/foley/equip/rummaging-03.ogg'
	gripped_intents = list(/datum/intent/axe/chop/stone)
	resistance_flags = FLAMMABLE
	special = /datum/special_intent/axe_swing

/obj/item/rogueweapon/stoneaxe/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -11,"sy" = -8,"nx" = 12,"ny" = -8,"wx" = -5,"wy" = -8,"ex" = 6,"ey" = -8,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 90,"sturn" = -90,"wturn" = -90,"eturn" = 90,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("wielded")
				return list("shrink" = 0.7,"sx" = 5,"sy" = -4,"nx" = -5,"ny" = -4,"wx" = -5,"wy" = -3,"ex" = 7,"ey" = -4,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -45,"sturn" = 45,"wturn" = -45,"eturn" = 45,"nflip" = 8,"sflip" = 0,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.5,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

// Battle Axe
/obj/item/rogueweapon/stoneaxe/battle
	force = 25
	force_wielded = 30
	possible_item_intents = list(/datum/intent/axe/cut, /datum/intent/axe/chop, /datum/intent/axe/bash/battle)
	gripped_intents = list(/datum/intent/axe/cut, /datum/intent/axe/chop, /datum/intent/axe/chop/heavy, /datum/intent/axe/bash/battle)
	wlength = WLENGTH_LONG		//It's a big battle-axe.
	name = "battle axe"
	desc = "A steel battleaxe of war. Has a wicked edge."
	icon_state = "battleaxe"
	max_blade_int = 300
	smeltresult = /obj/item/ingot/steel
	smelt_bar_num = 2
	minstr = 9
	wdefense = 4

/obj/item/rogueweapon/stoneaxe/battle/getonmobprop(tag)
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.7,"sx" = -9,"sy" = -8,"nx" = 9,"ny" = -7,"wx" = -7,"wy" = -8,"ex" = 3,"ey" = -8,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 90,"sturn" = -90,"wturn" = -90,"eturn" = 90,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("wielded")
				return list("shrink" = 0.7,"sx" = 3,"sy" = -5,"nx" = -6,"ny" = -3,"wx" = 3,"wy" = -4,"ex" = 4,"ey" = -3,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -44,"sturn" = 45,"wturn" = 47,"eturn" = 33,"nflip" = 8,"sflip" = 0,"wflip" = 0,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)
	return ..()

/obj/item/rogueweapon/stoneaxe/battle/holyseeaxe
	name = "holy see axe"
	desc = "A blessed axe, wielded by the Holy See's crusaders to keep the forces of evil at bay, \
			it is oft rumored these axes are commonplace amongst the greater crusades of the See against \
			Heathenry and Heretic alyke, often used to tear down walls and fortifications that heretics hide within, \
			a ceremonial manifestation of Malum's destruction and Astrata's all-reaching grasp of authority."
	icon_state = "churchaxe"
	wdefense = 5
	max_blade_int = 260
	max_integrity = 150
	is_silver = TRUE

/obj/item/rogueweapon/stoneaxe/battle/blacksteel
	name = "blacksteel axe"
	desc = "A magnificent battle axe of blacksteel, fitted to counter both unarmored assailants and heavy infantry. The edge might be fluted with nobler alloys, but it is no less wicked when introduced to maille-and-bone."
	icon_state = "bs_axe"
	force = 30
	force_wielded = 35
	smeltresult = /obj/item/ingot/blacksteel
	wdefense_wbonus = 2 //Increased defense when wielded.
	max_blade_int = 500 //Sharper than sharp.
	resistance_flags = FIRE_PROOF

/obj/item/rogueweapon/stoneaxe/oath
	force = 30
	force_wielded = 40
	possible_item_intents = list(/datum/intent/axe/cut, /datum/intent/axe/chop, /datum/intent/axe/bash/battle)
	name = "oath"
	desc = "A hefty, steel-forged axe marred by the touch of countless Wardens. Despite it's weathered etchings and worn grip, the blade has been honed to a razor's edge and you can see your reflection in the finely polished metal."
	icon_state = "oath"
	max_blade_int = 500
	dropshrink = 0.75
	wlength = WLENGTH_LONG
	slot_flags = ITEM_SLOT_BACK
	pixel_y = -16
	pixel_x = -16
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	bigboy = TRUE
	gripsprite = TRUE
	smeltresult = /obj/item/ingot/steel
	gripped_intents = list(/datum/intent/axe/cut ,/datum/intent/axe/chop, /datum/intent/axe/bash)
	minstr = 12
	wdefense = 5

/obj/item/rogueweapon/stoneaxe/oath/getonmobprop(tag)
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.5,"sx" = -8,"sy" = -1,"nx" = 9,"ny" = -1,"wx" = -4,"wy" = -1,"ex" = 3,"ey" = -1,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -45,"sturn" = 45,"wturn" = 45,"eturn" = -45,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0,"wielded")
			if("wielded")
				return list("shrink" = 0.5,"sx" = 4,"sy" = -4,"nx" = -6,"ny" = -3,"wx" = -8,"wy" = -4,"ex" = 8,"ey" = -4,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 8,"sflip" = 0,"wflip" = 8,"eflip" = 0,"onback")
			if("onbelt")
				return list("shrink" = 0.5,"sx" = 1,"sy" = -1,"nx" = 1,"ny" = -1,"wx" = 4,"wy" = -1,"ex" = -1,"ey" = -1,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 8,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 1,"southabove" = 0,"eastabove" = 0,"westabove" = 0,)

/obj/item/rogueweapon/stoneaxe/woodcut
	name = "axe"
	force = 20
	force_wielded = 26
	possible_item_intents = list(/datum/intent/axe/cut,/datum/intent/axe/chop,/datum/intent/axe/bash)
	desc = "A regular iron woodcutting axe."
	icon_state = "axe"
	max_blade_int = 400
	smeltresult = /obj/item/ingot/iron
	gripped_intents = list(/datum/intent/axe/cut,/datum/intent/axe/chop,/datum/intent/axe/bash)
	wdefense = 2
	is_tool = TRUE//here instead of on stoneaxe so we dont permit battleaxes to be used as tools.

/obj/item/rogueweapon/stoneaxe/hurlbat
	name = "hurlbat"
	desc = "With the sleek, lightweight design of a tossblade and the stopping power of a battleaxe, the hurlbat's tricky design allows it to strike its targets with deadly efficiency. Although its historic origin is disputed, it is often-seen amongst Varangian Bounty-Hunters and ruthless Steppesmen."
	slot_flags = ITEM_SLOT_HIP|ITEM_SLOT_MOUTH
	wlength = WLENGTH_SHORT
	w_class = WEIGHT_CLASS_SMALL
	wbalance = WBALANCE_SWIFT
	minstr = 13 //Better hit those weights or go back to tossblades chuddy!
	anvilrepair = /datum/skill/craft/weaponsmithing
	smeltresult = /obj/item/ingot/steel
	grid_height = 64
	grid_width = 32
	force = 20
	throwforce = 32 //You ever had an axe thrown at you?
	throw_speed = 6 //Batarangs, baby.
	max_integrity = 50 //Brittle design, hits hard, breaks quickly.
	armor_penetration = PEN_HEAVY //On-par with steel tossblades.
	wdefense = 1
	icon_state = "hurlbat"
	embedding = list("embedded_pain_multiplier" = 6, "embed_chance" = 50, "embedded_fall_chance" = 30) //high chance at embed, high chance to fall out on its own.
	possible_item_intents = list(/datum/intent/axe/chop/stone)
	gripped_intents = null
	thrown_damage_flag = "piercing"		//Checks piercing type like an arrow.

/obj/item/rogueweapon/stoneaxe/hurlbat/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.5,"sx" = -10,"sy" = -6,"nx" = 11,"ny" = -3,"wx" = -4,"wy" = -3,"ex" = 5,"ey" = -6,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/rogueweapon/stoneaxe/hurlbat/blacksteel
	name = "blacksteel hurlbat"
	desc = "A magnificent throwing axe of blacksteel, weighted to penetrate most cuirasses with a single well-aimed toss."
	smeltresult = /obj/item/ingot/blacksteel
	icon_state = "bs_hurlbat"
	armor_penetration = PEN_BSTEEL //this kills the platebeast
	possible_item_intents = list(/datum/intent/axe/chop)
	force = 24
	throwforce = 40
	max_integrity = 80 //A little less fragile!
	max_blade_int = 150 //Sharp!
	resistance_flags = FIRE_PROOF

/obj/item/rogueweapon/stoneaxe/battle/abyssoraxe
	name = "Tidecleaver"
	desc = "An axe made in image and inspiration of the rumored Tidecleaver, an axe capable of parting the ocean itself. The steel hums the crash of waves."
	icon_state = "abyssoraxe"
	icon = 'icons/roguetown/weapons/axes32.dmi'
	max_integrity = 400 // higher int than usual

//Pickaxe-axe ; Technically both a tool and a weapon, but it goes here due to weapon function. Subtype of woodcutter axe, mostly a weapon.
/obj/item/rogueweapon/stoneaxe/woodcut/pick
	name = "Pulaski axe"
	desc = "An odd mix of a pickaxe front and a hatchet blade back, capable of being switched between."
	icon_state = "paxe"
	possible_item_intents = list(/datum/intent/axe/cut,/datum/intent/axe/chop, /datum/intent/mace/warhammer/pick, /datum/intent/axe/bash)
	gripped_intents = list(/datum/intent/axe/cut,/datum/intent/axe/chop, /datum/intent/mace/warhammer/pick, /datum/intent/axe/bash)
	smeltresult = /obj/item/ingot/steel
	wlength = WLENGTH_NORMAL
	toolspeed = 2
	max_integrity = 300 //+50, given it has no damage increase like the Warden's. Still not great for mining.

/obj/item/rogueweapon/stoneaxe/woodcut/wardenpick
	name = "Wardens' axe"
	desc = "A multi-use axe smithed by the Wardens since time immemorial for both it's use as a tool and a weapon."
	icon_state = "wardenpax"
	force = 22
	force_wielded = 28
	possible_item_intents = list(/datum/intent/axe/cut,/datum/intent/axe/chop, /datum/intent/mace/warhammer/pick, /datum/intent/axe/bash)
	gripped_intents = list(/datum/intent/axe/cut,/datum/intent/axe/chop, /datum/intent/mace/warhammer/pick, /datum/intent/axe/bash)
	smeltresult = /obj/item/ingot/steel
	wlength = WLENGTH_NORMAL
	toolspeed = 2


// Copper Hatchet
/obj/item/rogueweapon/stoneaxe/handaxe/copper
	force = 13
	name = "copper hatchet"
	desc = "A copper hand axe. It is not very durable."
	max_integrity = 100 // Half of the norm
	icon_state = "chatchet"
	smeltresult = /obj/item/ingot/copper

/obj/item/rogueweapon/stoneaxe/handaxe
	force = 18
	possible_item_intents = list(/datum/intent/axe/cut,/datum/intent/axe/chop)
	name = "hatchet"
	desc = "An iron hand axe."
	icon_state = "hatchet"
	minstr = 1
	max_blade_int = 400
	smeltresult = /obj/item/ingot/iron
	gripped_intents = null
	wdefense = 2
	wlength = WLENGTH_SHORT
	w_class = WEIGHT_CLASS_NORMAL
	grid_width = 32
	grid_height = 96
	throwforce = 32 //You ever had an axe thrown at you?
	throw_speed = 4 //not as lightweight as a hurlbat - reduced range.
	armor_penetration = PEN_HEAVY //Refers to throwing armor penetration. Heavier than tossblades; you get one throw.
	embedding = list("embedded_pain_multiplier" = 3, "embed_chance" = 40, "embedded_fall_chance" = 30) //high chance at embed, high chance to fall out on its own.
	is_tool = TRUE//here instead of on stoneaxe so we dont permit battleaxes to be used as tools.

/obj/item/rogueweapon/stoneaxe/woodcut/bronze
	name = "bronze axe"
	icon_state = "bronzeaxe"
	desc = "An antiquital handstaff, fitted with a bronze axhead. Such a tool once allowed humenity to carve civilization out of Psydonia's wildernesses; now, it's a rare \
	sight beyond the Deadland's nomadic barbarian-tribes."
	force = 23 //Basic balance idea. Damage's between iron and steel, but with a sharper edge than steel. Probably not historically accurate, but we're here to have fun.
	force_wielded = 27
	max_blade_int = 550
	smeltresult = /obj/item/ingot/bronze
	wdefense = 2
	armor_penetration = PEN_LIGHT
	throwforce = 32
	throw_speed = 6
	embedding = list("embedded_pain_multiplier" = 4, "embed_chance" = 33, "embedded_fall_chance" = 2)

// on azure this is just a reskin, here it's a bit 
/obj/item/rogueweapon/stoneaxe/woodcut/bronze/double
	name = "double-headed bronze axe"
	desc = "'Give them nothing.. but take from them, EVERYTHING!'"
	force = 25
	force_wielded = 28
	wdefense = 1
	icon_state = "bronzeaxedouble"
	swingsound = BLADEWOOSH_HUGE
	minstr = 11// two axeheads are heavier than one, sire
	embedding = list("embedded_pain_multiplier" = 4, "embed_chance" = 66, "embedded_fall_chance" = 2)// two heads so double embed chance i guess


/obj/item/rogueweapon/stoneaxe/woodcut/bronzebattleaxe
	name = "bronze war axe"
	icon_state = "bronzebattleaxe"
	desc = "An antiquital handstaff, fitted with a thrice-wedged bronze axhead. The unique design of its edge, similar to the khopesh, ensures that each \
	swing properly ferries all of its wielder's strength into its destination regardless of grip."
	force = 25 // Similar presentation to a battle axe, but same force both one and two handed
	possible_item_intents = list(/datum/intent/axe/cut, /datum/intent/axe/chop, /datum/intent/axe/bash)
	gripped_intents = list(/datum/intent/axe/cut, /datum/intent/axe/chop, /datum/intent/axe/bash)
	force_wielded = 25
	max_blade_int = 500
	smeltresult = /obj/item/ingot/bronze
	minstr = 8
	wdefense = 4
	armor_penetration = PEN_LIGHT
	throwforce = 32
	throw_speed = 6
	embedding = list("embedded_pain_multiplier" = 4, "embed_chance" = 33, "embedded_fall_chance" = 2)

/obj/item/rogueweapon/stoneaxe/woodcut/steel
	name = "steel axe"
	icon_state = "saxe"
	desc = "A steel woodcutting axe. Performs much better than its iron counterpart."
	force = 26
	force_wielded = 28
	max_blade_int = 500
	smeltresult = /obj/item/ingot/steel
	wdefense = 3

/obj/item/rogueweapon/stoneaxe/woodcut/steel/ancient
	name = "ancient axe"
	desc = "A hatchet of polished gilbranze. Vheslyn molested the hearts of Man with sin - of greed towards the better offerings, and of lust for His divinity. With a single blow, blood gouted from bone and seeped into the soil; the first murder."
	icon_state = "ahandaxe"
	smeltresult = /obj/item/ingot/aaslag

/obj/item/rogueweapon/stoneaxe/woodcut/steel/ancient/decrepit
	name = "decrepit axe"
	desc = "A hatchet of frayed bronze. It reigns from a tyme before the Comet Syon's impact; when Man wrought metal not to spill blood, but to better shape the world in His image."
	force = 17
	force_wielded = 20
	max_integrity = 180
	blade_dulling = DULLING_SHAFT_CONJURED
	color = "#bb9696"
	anvilrepair = null
	randomize_blade_int_on_init = TRUE

/obj/item/rogueweapon/stoneaxe/woodcut/steel/decorated
	name = "decorated axe"
	icon_state = "nsapo"
	desc = "Traditionally referred to as a 'nsapo', this beautifully decorated axe traces its roots back to the earliest daes of Psydonian \
	civilization. Such makes it a favorite amongst the nobility of both Naledi and Zybantine."
	max_integrity = 300
	smeltresult = /obj/item/ingot/gold
	wdefense = 5

/obj/item/rogueweapon/stoneaxe/woodcut/steel/woodcutter
	name = "woodcutter's axe"
	icon = 'icons/roguetown/weapons/axes64.dmi'
	icon_state = "woodcutter"
	desc = "A long-handled axe with a carved grip, made of high quality wood. Perfect for those in the lumber trade."
	max_integrity = 300		//100 higher than normal; basically it's main difference.
	possible_item_intents = list(/datum/intent/axe/cut,/datum/intent/axe/chop, /datum/intent/axe/bash)
	gripped_intents = list(/datum/intent/axe/cut/long, /datum/intent/axe/chop/long/woodcutter, /datum/intent/axe/bash)
	wlength = WLENGTH_LONG
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BACK		//Needs to go on back.
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	bigboy = TRUE
	
/obj/item/rogueweapon/stoneaxe/woodcut/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.5,"sx" = -9,"sy" = -8,"nx" = 9,"ny" = -7,"wx" = -7,"wy" = -8,"ex" = 3,"ey" = -8,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 90,"sturn" = -90,"wturn" = -90,"eturn" = 90,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("wielded")
				return list("shrink" = 0.7,"sx" = 4,"sy" = -4,"nx" = -6,"ny" = -3,"wx" = -4,"wy" = -4,"ex" = 4,"ey" = -3,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -44,"sturn" = 45,"wturn" = -33,"eturn" = 33,"nflip" = 8,"sflip" = 0,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/rogueweapon/stoneaxe/boneaxe
	slot_flags = ITEM_SLOT_HIP | ITEM_SLOT_BACK
	force = 18
	force_wielded = 22
	possible_item_intents = list(/datum/intent/axe/cut,/datum/intent/axe/chop)
	name = "bone axe"
	desc = "A rough axe made of bones"
	icon_state = "boneaxe"
	lefthand_file = 'icons/mob/inhands/weapons/rogue_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/rogue_righthand.dmi'
	//dropshrink = 0.75
	parrysound = list('sound/combat/parry/wood/parrywood (1).ogg', 'sound/combat/parry/wood/parrywood (2).ogg', 'sound/combat/parry/wood/parrywood (3).ogg')
	swingsound = BLADEWOOSH_MED
	associated_skill = /datum/skill/combat/axes
	max_blade_int = 100
	minstr = 8
	wdefense = 1
	w_class = WEIGHT_CLASS_BULKY
	wlength = WLENGTH_SHORT
	pickup_sound = 'sound/foley/equip/rummaging-03.ogg'
	gripped_intents = list(/datum/intent/axe/cut,/datum/intent/axe/chop)
	resistance_flags = FLAMMABLE

/obj/item/rogueweapon/stoneaxe/woodcut/silver
	name = "silver war axe"
	desc = "A hefty battle axe, fashioned from pure silver. Even with a one-handed grasp, an efforted swing carries enough momentum to cleave through maille-and-flesh alike."
	icon_state = "silveraxe"
	force = 25 // Forced to be 1 handed, higher force to compensate
	possible_item_intents = list(/datum/intent/axe/cut, /datum/intent/axe/chop, /datum/intent/axe/chop/heavy, /datum/intent/axe/bash/battle)
	minstr = 11
	max_blade_int = 400
	smeltresult = /obj/item/ingot/silver
	gripped_intents = null
	wdefense = 5
	is_silver = TRUE
	blade_dulling = DULLING_SHAFT_METAL
	is_tool = FALSE
	special = /datum/special_intent/axe_swing //Cannot be wielded, otherwise.
	resistance_flags = FIRE_PROOF

/obj/item/rogueweapon/stoneaxe/woodcut/silver/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_TENNITE,\
		added_force = 0,\
		added_blade_int = 50,\
		added_int = 50,\
		added_def = 2,\
	)

/obj/item/rogueweapon/stoneaxe/battle/psyaxe
	name = "psydonic war axe"
	desc = "An ornate battle axe, plated in a ceremonial veneer of silver. The premiere instigator of conflict against elven attachees."
	icon_state = "psyaxe"
	force = 25
	force_wielded = 25
	minstr = 11
	wdefense = 6
	blade_dulling = DULLING_SHAFT_METAL
	is_silver = TRUE
	smeltresult = /obj/item/ingot/silverblessed
	special = /datum/special_intent/axe_swing //Cannot be wielded, otherwise.
	resistance_flags = FIRE_PROOF

/obj/item/rogueweapon/stoneaxe/battle/psyaxe/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_PSYDONIAN,\
		added_force = 0,\
		added_blade_int = 50,\
		added_int = 50,\
		added_def = 1,\
	)

/obj/item/rogueweapon/stoneaxe/battle/psyaxe/old
	name = "enduring war axe"
	desc = "An ornate battle axe, its silver tarnished by neglect. Even a dim light can pierce the dark."
	icon_state = "psyaxe"
	force = 20
	force_wielded = 25
	is_silver = FALSE
	smeltresult = /obj/item/ingot/steel
	color = COLOR_FLOORTILE_GRAY

/obj/item/rogueweapon/stoneaxe/battle/psyaxe/old/ComponentInitialize()
	return

/obj/item/rogueweapon/stoneaxe/handaxe/psy
	name = "psydonic tomahawk"
	desc = "'History prefers legends to men. It prefers nobility to brutality, soaring speeches to \
	quiet deeds. History remembers the battle, but forgets the blood. However history remembers me, \
	if it remembers me at all, shall only be a fraction of the truth.'"
	icon_state = "tomahawk_silver"
	embedding = list("embedded_pain_multiplier" = 6, "embed_chance" = 100, "embedded_fall_chance" = 30) //high chance at embed, high chance to fall out on its own.
	gripped_intents = null
	thrown_damage_flag = "piercing"
	minstr = 8
	smeltresult = /obj/item/ingot/silverblessed
	special = /datum/special_intent/side_sweep
	is_tool = FALSE
	is_silver = TRUE
	resistance_flags = FIRE_PROOF

/obj/item/rogueweapon/stoneaxe/handaxe/psy/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_PSYDONIAN,\
		added_force = 0,\
		added_blade_int = 50,\
		added_int = 50,\
		added_def = 2,\
	)

/obj/item/rogueweapon/stoneaxe/handaxe/psy/preblessed/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_PSYDONIAN,\
		silver_type = SILVER_PSYDONIAN,\
		added_force = 0,\
		added_blade_int = 50,\
		added_int = 50,\
		added_def = 2,\
	)


/obj/item/rogueweapon/stoneaxe/battle/steppesman
	name = "aavnic valaška"
	desc = "A steel axe of Aavnic make that combines a deadly weapon with a walking stick - hence its pointed end. It has a flat head that fits the hand comfortably, and it's usable for chopping and smashing. You could probably stab someone if you tried really hard."
	possible_item_intents = list(/datum/intent/axe/cut, /datum/intent/axe/chop, /datum/intent/mace/smash, /datum/intent/pick)
	gripped_intents = list(/datum/intent/axe/cut, /datum/intent/axe/chop, /datum/intent/stab, /datum/intent/pick)
	force_wielded = 28	//No damage changes for wielded/unwielded
	icon = 'icons/roguetown/weapons/axes32.dmi'
	icon_state = "valaskapick"
	walking_stick = TRUE

/obj/item/rogueweapon/stoneaxe/battle/steppesman/chupa
	name = "Czwarteki ćiupaga"
	desc = "A steel axe of Czwarteki make that combines a deadly weapon with a walking stick - hence its pointed end. It has a flat head that fits the hand comfortably, and it's usable for chopping and smashing. It can hook an opponent's weapon in a pinch. It carries the colours of Szöréndnížina."
	possible_item_intents = list(/datum/intent/axe/cut, /datum/intent/axe/cut/lunge, /datum/intent/sword/disarm)
	gripped_intents = list(/datum/intent/axe/cut, /datum/intent/axe/chop, /datum/intent/mace/smash, /datum/intent/pick)
	force = 22
	force_wielded = 25
	icon = 'icons/roguetown/weapons/special/freifechter.dmi'
	icon_state = "ciupaga"
	pixel_y = -10
	pixel_x = 0
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	bigboy = TRUE

/obj/item/rogueweapon/stoneaxe/battle/steppesman/chupa/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -7,"sy" = 9,"nx" = 9,"ny" = 6,"wx" = -2,"wy" = 7,"ex" = 1,"ey" = 7,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -38,"sturn" = 37,"wturn" = 30,"eturn" = -30,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("wielded")
				return list("shrink" = 0.6,"sx" = 8,"sy" = -4,"nx" = -8,"ny" = -4,"wx" = -10,"wy" = -5,"ex" = 10,"ey" = -5,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -45,"sturn" = 45,"wturn" = -45,"eturn" = 45,"nflip" = 8,"sflip" = 0,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/datum/intent/axe/cut/lunge
	name = "ćiupaga lunge"
	desc = "Grip your ćiupaga by the tail-end of the handle and swing in a circular motion to reach further ahead. It will deal extra damage if perfectly positioned, otherwise you'll just hit them with the handle."
	damfactor = 1.75
	penfactor = PEN_HEAVY
	effective_range = 2
	effective_range_type = EFF_RANGE_EXACT
	sharpness_penalty = 2
	blade_class = BCLASS_CHOP
	reach = 2
	swingdelay = 2
	icon_state = "inchop"
	attack_verb = list("lunges and chops", "lunges and hacks")
	animname = "chop"
	hitsound = list('sound/combat/hits/bladed/genchop (1).ogg', 'sound/combat/hits/bladed/genchop (2).ogg', 'sound/combat/hits/bladed/genchop (3).ogg')
	clickcd = 14
	item_d_type = "slash"

/datum/intent/axe/sweep
	name = "sweeping cut"
	icon_state = "insweep"
	blade_class = BCLASS_CUT
	attack_verb = list("sweeps through", "cuts across")
	animname = "cut"
	hitsound = list('sound/combat/hits/bladed/smallslash (1).ogg', 'sound/combat/hits/bladed/smallslash (2).ogg', 'sound/combat/hits/bladed/smallslash (3).ogg')
	penfactor = PEN_NONE
	damfactor = 1.1
	clickcd = CLICK_CD_MASSIVE
	chargetime = 0
	item_d_type = "slash"
	cleave = /datum/cleave_pattern/frontal_arc
	desc = "A heavy sweep that cuts through targets to the sides and front."

/obj/item/rogueweapon/greataxe
	force = 15
	force_wielded = 30
	possible_item_intents = list(/datum/intent/axe/cut, /datum/intent/axe/chop, /datum/intent/axe/bash) //bash is for nonlethal takedowns, only targets limbs
	gripped_intents = list(/datum/intent/axe/cut/long, /datum/intent/axe/chop/long, /datum/intent/axe/chop/heavy, /datum/intent/axe/sweep)
	name = "greataxe"
	desc = "A iron great axe, a long-handled axe with a single blade made for ruining someone's day beyond any measure.."
	icon_state = "igreataxe"
	icon = 'icons/roguetown/weapons/axes64.dmi'
	pixel_y = -16
	pixel_x = -16
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	bigboy = TRUE
	gripsprite = TRUE
	wlength = WLENGTH_GREAT
	w_class = WEIGHT_CLASS_BULKY
	minstr = 11
	max_blade_int = 200
	anvilrepair = /datum/skill/craft/weaponsmithing
	smeltresult = /obj/item/ingot/iron
	associated_skill = /datum/skill/combat/axes
	wdefense = 6
	special = /datum/special_intent/axe_swing

/obj/item/rogueweapon/greataxe/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -7,"sy" = 2,"nx" = 7,"ny" = 3,"wx" = -2,"wy" = 1,"ex" = 1,"ey" = 1,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -38,"sturn" = 37,"wturn" = 30,"eturn" = -30,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("wielded")
				return list("shrink" = 0.6,"sx" = 5,"sy" = -3,"nx" = -5,"ny" = -2,"wx" = -5,"wy" = -1,"ex" = 5,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 7,"sturn" = -7,"wturn" = 16,"eturn" = -22,"nflip" = 8,"sflip" = 0,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)
			if("altgrip") // for poleaxe alt grip
				return list("shrink" = 0.6,"sx" = 5,"sy" = -3,"nx" = -5,"ny" = -2,"wx" = -5,"wy" = -1,"ex" = 5,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 187,"sturn" = -7,"wturn" = 196,"eturn" = -22,"nflip" = 0,"sflip" = 2,"wflip" = 0,"eflip" = 2)


/obj/item/rogueweapon/greataxe/steel
	force = 15
	force_wielded = 30
	possible_item_intents = list(/datum/intent/axe/cut, /datum/intent/axe/chop, /datum/intent/axe/bash) //bash is for nonlethal takedowns, only targets limbs
	gripped_intents = list(/datum/intent/axe/cut/long, /datum/intent/axe/chop/long, /datum/intent/axe/chop/heavy, /datum/intent/axe/sweep)
	name = "steel greataxe"
	desc = "A steel great axe, a long-handled axe with a single blade made for ruining someone's day beyond any measure.."
	icon_state = "sgreataxe"
	minstr = 11
	max_blade_int = 250
	smeltresult = /obj/item/ingot/steel

/obj/item/rogueweapon/greataxe/blacksteel
	name = "blacksteel greataxe"
	desc = "A magnificent greataxe of blacksteel, tipped with spikes to keep the horrors at bay. No one's quite sure as to whether it's meant \
	to be called a 'poleaxe' or 'greataxe'; at this point, however, the terms might as well be interchangeable amongst the laymen."
	icon_state = "bs_greataxe"
	force = 20
	force_wielded = 40//on par with blacksteel flamberg
	smeltresult = /obj/item/ingot/blacksteel
	possible_item_intents = list(/datum/intent/axe/cut, /datum/intent/axe/chop, /datum/intent/mace/strike)
	gripped_intents = list(/datum/intent/axe/cut/long, /datum/intent/axe/chop/long, /datum/intent/axe/chop/heavy, /datum/intent/mace/strike, /datum/intent/mace/rangedthrust) //Axe-equivalent to the Godendag or Grand Mace.
	max_blade_int = 500
	wdefense_wbonus = 3 //Increased defense when wielded.
	resistance_flags = FIRE_PROOF

/obj/item/rogueweapon/greataxe/bronze
	force = 15
	force_wielded = 30
	possible_item_intents = list(/datum/intent/axe/cut, /datum/intent/axe/chop, /datum/intent/axe/bash) //bash is for nonlethal takedowns, only targets limbs
	gripped_intents = list(/datum/intent/axe/cut/long, /datum/intent/axe/chop/long, /datum/intent/axe/chop/heavy, /datum/intent/axe/sweep)
	name = "bronze greataxe"
	desc = "A massive staff with a bronze axhead mantled onto the wood. It splits and carves from afar with lethal force; be it lumber or limbs."
	icon_state = "bronzegreataxe"
	minstr = 11
	wdefense = 7
	max_blade_int = 400
	smeltresult = /obj/item/ingot/bronze
	throwforce = 32
	throw_speed = 3
	embedding = list("embedded_pain_multiplier" = 4, "embed_chance" = 33, "embedded_fall_chance" = 2)

/obj/item/rogueweapon/greataxe/steel/necran
	name = "Respite"
	desc = "An axe, anointed in censer soot and wrapped with linens. The tool of a headsman, for a purpose far greater than mere servitude. \
	Fit with a well-honed head, coupled to a well balanced shaft. It bears the blessing of respite."
	icon = 'icons/roguetown/weapons/64.dmi'
	icon_state = "necroberd"
	force = 18//+3, typical of Templar weapons.
	force_wielded = 33//As above. No peel, unlike Tidecleaver.
	max_blade_int = 300//+50
	max_integrity = 300//+50 - Tidecleaver is +150. This gets blade int AND integrity, by comparison.
	walking_stick = TRUE
	vorpal = TRUE // snicker snack this shit cuts heads off effortlessly (DO NOT PUT THIS ON ANYTHING ELSE UNLESS IT'S SUPER FUCKING RARE!!!)

/datum/intent/spear/bash/poleaxe
	name = "poleaxe bash"
	damfactor = 1 // worse than dedicated mace
	reach = 2

/datum/intent/mace/smash/poleaxe
	name = "poleaxe smash"
	damfactor = 1 // worse than dedicated mace
	reach = 2
	clickcd = CLICK_CD_HEAVY // longer because of range

/datum/intent/mace/strike/poleaxe
	damfactor = 1.2

// See 'Le Jeu de la Hache' , the 15th century French manual on poleaxe combat, on why this functions as an AXE and not a POLEARM.
/obj/item/rogueweapon/greataxe/poleaxe
	possible_item_intents = POLEAXE_STOCK_INTENTS
	gripped_intents = POLEAXE_STOCK_GRIPPED_INTENTS
	name = "poleaxe"
	desc = "A poleaxe, fitted with a reinforced shaft and a beaked axhead of steel. It is the ultimate weapon for a well-seasoned knight, capable of \
	humbling any foe that may assail their presence. </br>'Away with you, vile beggar!'"
	icon_state = "steelpoleaxe"
	special = /datum/special_intent/side_sweep
	max_blade_int = 300
	/// One-handed intents a TRAIT_BARBARICFIGHTER fights with.
	var/list/barbaric_item_intents = list(/datum/intent/axe/cut, /datum/intent/sword/disarm, /datum/intent/axe/sweep, /datum/intent/mace/strike)
	/// Two-handed intents a TRAIT_BARBARICFIGHTER fights with.
	var/list/barbaric_gripped_intents = list(/datum/intent/axe/cut/saigasplitter, /datum/intent/axe/chop/saigasplitter, /datum/intent/axe/split, /datum/intent/effect/daze/saigasplitter)
	/// Whether this poleaxe is valid for TRAIT_BARBARICFIGHTER
	var/barbaric_trainable = FALSE
	/// Flag for if the master intents are active, e.g., this is being held by someone with TRAIT_BARBARICFIGHTER.
	var/barbaric_training_active = FALSE


/obj/item/rogueweapon/greataxe/poleaxe/Initialize(mapload)
	. = ..(mapload)
	barbaric_trainable = uses_stock_poleaxe_kit()
	// The master's skill and the master's intents go together. No master skill unless using master intents.
	if(barbaric_trainable)
		AddComponent(/datum/component/skill_blessed, TRAIT_BARBARICFIGHTER, /datum/skill/combat/polearms, SKILL_LEVEL_EXPERT)

/// Whether this poleaxe is still a plain poleaxe. 
/obj/item/rogueweapon/greataxe/poleaxe/proc/uses_stock_poleaxe_kit()
	if(!length(barbaric_item_intents) || !length(barbaric_gripped_intents))
		return FALSE
	if(!compare_list(possible_item_intents, POLEAXE_STOCK_INTENTS))
		return FALSE
	if(!compare_list(gripped_intents, POLEAXE_STOCK_GRIPPED_INTENTS))
		return FALSE
	return TRUE

/obj/item/rogueweapon/greataxe/poleaxe/equipped(mob/user, slot, initial = FALSE)
	. = ..()
	update_barbaric_training(user, slot == ITEM_SLOT_HANDS)

/obj/item/rogueweapon/greataxe/poleaxe/dropped(mob/user, silent = FALSE)
	. = ..()
	if(QDELETED(src))
		return
	update_barbaric_training(user, FALSE)

/// Swaps the master kit in while a TRAIT_BARBARICFIGHTER has the poleaxe in hand, and back out the moment
/// it leaves their hands - the poleaxe is not special in any way, the fighter is.
/obj/item/rogueweapon/greataxe/poleaxe/proc/update_barbaric_training(mob/user, held)
	if(!barbaric_trainable)
		return
	var/should_train = (held && user && HAS_TRAIT(user, TRAIT_BARBARICFIGHTER)) ? TRUE : FALSE
	if(should_train == barbaric_training_active)
		return
	if(altgripped || wielded)
		ungrip(iscarbon(user) ? user : null, FALSE)
	if(should_train)
		possible_item_intents = barbaric_item_intents.Copy()
		gripped_intents = barbaric_gripped_intents.Copy()
	else
		// barbaric_trainable is only ever set on a sword still carrying the stock kit so we give it the stock back.
		possible_item_intents = POLEAXE_STOCK_INTENTS
		gripped_intents = POLEAXE_STOCK_GRIPPED_INTENTS
	barbaric_training_active = should_train

/obj/item/rogueweapon/greataxe/poleaxe/silver
	force = 15
	force_wielded = 25
	name = "silver poleaxe"
	desc = "A poleaxe, fitted with a reinforced shaft and a beaked axhead of pure silver. It may not stop the darkness; but it will halt its march, long enough, to shepherd away the defenseless. </br>'O'er the Horizon, the stars and spirals I see; and below it, the horrors that've been felled by me. Through the darkness, I see my home and its beautiful light; and it will continue to shimmer, as long as I fight. Forever I stand, forever I'll hold - 'til the Horizon grows still, and my spirit trails home..'"
	icon_state = "silverpolearm"
	minstr = 12
	max_blade_int = 350
	max_integrity = 150 // compensates for the potential of using it to parry without actually using blunt parry integrity loss
	is_silver = TRUE
	smeltresult = /obj/item/ingot/silver

/obj/item/rogueweapon/greataxe/poleaxe/silver/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_TENNITE,\
		added_force = 0,\
		added_blade_int = 100,\
		added_int = 50,\
		added_def = 2,\
	)

/obj/item/rogueweapon/greataxe/poleaxe/psy
	name = "psydonic poleaxe"
	desc = "A poleaxe, fitted with a reinforced shaft and a beaked axhead of alloyed silver. As the fragility of swords've become more apparent, the Psydonic Orders - following the disastrous Massacre of Blastenghyll - have shifted their focus towards arming their paladins with longer-lasting greatweapons."
	icon_state = "silverpolearm"
	minstr = 12
	max_blade_int = 350
	max_integrity = 150 // compensates for the potential of using it to parry without actually using blunt parry integrity loss
	is_silver = TRUE
	smeltresult = /obj/item/ingot/silverblessed
	special = /datum/special_intent/polearm_backstep

/obj/item/rogueweapon/greataxe/poleaxe/psy/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_PSYDONIAN,\
		added_force = 0,\
		added_blade_int = 100,\
		added_int = 50,\
		added_def = 2,\
	)

/obj/item/rogueweapon/greataxe/poleaxe/psy/preblessed/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_PSYDONIAN,\
		silver_type = SILVER_PSYDONIAN,\
		added_force = 0,\
		added_blade_int = 100,\
		added_int = 50,\
		added_def = 2,\
	)

/obj/item/rogueweapon/greataxe/steel/doublehead
	force = 15
	force_wielded = 35
	possible_item_intents = list(/datum/intent/axe/cut, /datum/intent/axe/chop, /datum/intent/axe/bash) //bash is for nonlethal takedowns, only targets limbs
	gripped_intents = list(/datum/intent/axe/cut/long, /datum/intent/axe/chop/long, /datum/intent/axe/chop/heavy, /datum/intent/axe/sweep)
	name = "double-headed steel greataxe"
	desc = "A steel great axe with a wicked double-bladed head. Perfect for cutting either men or trees into stumps.."
	icon_state = "doublegreataxe"
	max_blade_int = 230
	minstr = 12

/obj/item/rogueweapon/greataxe/steel/doublehead/graggar
	name = "vicious greataxe"
	desc = "A greataxe who's edge thrums with the motive force, violence, oh, sweet violence!"
	icon_state = "graggargaxe"
	unenchantable = TRUE
	force = 20
	force_wielded = 40
	max_blade_int = 400
	gripped_intents = list(/datum/intent/axe/cut/long, /datum/intent/axe/chop/long, /datum/intent/axe/chop/heavy, /datum/intent/axe/sweep)
	special = /datum/special_intent/graggar_break_the_ranks

/obj/item/rogueweapon/greataxe/steel/doublehead/graggar/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/cursed_item, TRAIT_HORDE, "AXE", "RENDERED ASUNDER")

/obj/item/rogueweapon/stoneaxe/woodcut/steel/graggar
	name = "vicious tomahawk"
	icon_state = "graggartomahawk"
	desc = "A handaxe of greater stature, intricately decorated with the Sinistar's heraldry. Worshippers wield it to strengthen their soul's connection \
	to the force of violence; a blessing, before they pursue the most dangerous game of all."
	possible_item_intents = list(/datum/intent/axe/cut, /datum/intent/axe/chop, /datum/intent/axe/bash)
	force = 30
	force_wielded = 35
	throwforce = 30 // Hey it's a throwing axe
	throw_speed = 4 //not as lightweight as a hurlbat - reduced range.
	armor_penetration = PEN_BSTEEL
	embedding = list("embedded_pain_multiplier" = 3, "embed_chance" = 40, "embedded_fall_chance" = 30) //high chance at embed, high chance to fall out on its own.
	wdefense = 5
	unenchantable = TRUE

/obj/item/rogueweapon/stoneaxe/woodcut/steel/graggar/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/cursed_item, TRAIT_HORDE, "AXE", "RENDERED ASUNDER")

/obj/item/rogueweapon/greataxe/poleaxe/saigasplitter
	name = "\"Saigasplitter\""
	desc = "A crude fusion of different arms - \
	the length of the weapon resembles a Naledian staff, stripped of gold, \
	the forcibly-embedded blade of the implement is reminiscent of an aavnic sabre, \
	and the jagged protrusions resemble bloodletting teeth, akin to those of dwarven mauls.\
	This was naught the work of a blacksmith, but a madman's abomination."
	icon_state = "saigasplitter"
	max_blade_int = 300
	minstr = 12
	force = 25
	force_wielded = 35
	wdefense = 8
	wbalance = WBALANCE_HEAVY
	special = /datum/special_intent/greatsword_swing

/obj/item/rogueweapon/greataxe/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.7,"sx" = -7,"sy" = 2,"nx" = 7,"ny" = 3,"wx" = -2,"wy" = 1,"ex" = 1,"ey" = 1,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -38,"sturn" = 37,"wturn" = 30,"eturn" = -30,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("wielded")
				return list("shrink" = 0.7,"sx" = 5,"sy" = -3,"nx" = -5,"ny" = -2,"wx" = -5,"wy" = -1,"ex" = 5,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 7,"sturn" = -7,"wturn" = 16,"eturn" = -22,"nflip" = 8,"sflip" = 0,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)
			if("altgrip") // for poleaxe alt grip
				return list("shrink" = 0.7,"sx" = 5,"sy" = -3,"nx" = -5,"ny" = -2,"wx" = -5,"wy" = -1,"ex" = 5,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 187,"sturn" = -7,"wturn" = 196,"eturn" = -22,"nflip" = 0,"sflip" = 2,"wflip" = 0,"eflip" = 2)


/datum/intent/axe/cut/saigasplitter
	name = "wicked overhead"
	icon_state = "incut"
	desc = "Heft your ungodly implement of Malum above your head, and bring it crashing down upon your foe. Keeping the attack ready costs stamina."
	attack_verb = list("brutishly swings", "piledrives the axe into")
	chargetime = 7
	swingdelay = 9
	min_intent_damage = 30
	max_intent_damage = 40
	penfactor = PEN_MEDIUM
	chargedrain = 0.5
	misscost = 10

/datum/intent/axe/chop/saigasplitter
	name = "dentmaker"
	icon_state = "inchop"
	desc = "Drive the the blunted edge of your implement into your foe in a chopping arc, denting whatever plate remains in your way. The follow-through leaves you momentarily vulnerable."
	attack_verb = list("recklessly hammers", "vivaciously bashes")
	min_intent_damage = 25
	max_intent_damage = 35
	penfactor = PEN_NONE
	misscost = 10
	blade_class = BCLASS_BLUNT
	icon_state = "instrike"
	item_d_type = "blunt"
	intent_intdamage_factor = BLUNT_DEFAULT_INT_DAMAGEFACTOR_HEAVY
	hitsound = list('sound/foley/binds/bind_heavy12.ogg', 'sound/foley/binds/bind_heavy9.ogg', 'sound/foley/binds/bind_heavy1.ogg')
	swingdelay_type = SWINGDELAY_PENALTY
	clickcd = CLICK_CD_CHARGED

/datum/intent/axe/split
	name = "iron swan"
	icon_state = "intear"
	desc = "Grip your implement firmly with both hands, placing all of your strength in a horizontal arc and sinking every perforating spike into your target - there's no going back on this maneuver, and will leave you exposed."
	damfactor = 2
	penfactor = PEN_BSTEEL
	animname = "strike"
	item_d_type = "piercing"
	blade_class = BCLASS_PICK
	chargetime = 0
	clickcd = 14 // Just like knife pick!
	swingdelay = 12
	attack_verb = list("heaves and swings", "haphazardly hacks")
	hitsound = list('sound/combat/hits/bladed/genchop (1).ogg', 'sound/combat/hits/bladed/genchop (2).ogg', 'sound/combat/hits/bladed/genchop (3).ogg')
	dodgeable_intent = FALSE
	parriable_intent = FALSE
	swingdelay_type = SWINGDELAY_CANCEL
	misscost = 20

/datum/intent/effect/daze/saigasplitter
	name = "raucous rampart"
	icon_state = "indaze"
	desc = "Flip your weapon to the blunt end of its length and drive it forward against your target's throat or mouth, leaving them reeling."
	damfactor = 0.8
	penfactor = PEN_NONE
	blade_class = BCLASS_BLUNT
	hitsound = list('sound/foley/binds/bind_heavy4.ogg', 'sound/foley/binds/bind_heavy2.ogg', 'sound/foley/binds/bind_heavy5.ogg')
	attack_verb = list("furiously slams", "fearsomely lunges at")
	intent_effect = /datum/status_effect/debuff/dazed/saigasplitter
	target_parts = list(BODY_ZONE_PRECISE_MOUTH, BODY_ZONE_PRECISE_NECK)
	swingdelay = 10
	misscost = 5

////////////////////////////////////////
// Unique loot axes; mostly from mobs //
////////////////////////////////////////

/obj/item/rogueweapon/greataxe/steel/doublehead/minotaur
	name = "minotaur greataxe"
	desc = "An incredibly heavy and large axe, pried from the cold-dead hands of Dendor's most wicked of beasts."
	icon_state = "minotaurgreataxe"
	max_blade_int = 250
	minstr = 14 //Double-headed greataxe with extra durability. Rare dungeon loot in minotaur dungeons; no longer drops from every single minotaur.

/obj/item/rogueweapon/stoneaxe/woodcut/troll
	name = "crude heavy axe"
	desc = "An axe clearly made for some large crecher. Though crude in design, it appears to have a fair amount of weight to it.."
	icon_state = "trollaxe"
	force = 25
	force_wielded = 30					//Basically a slight better steel cutting axe.
	max_integrity = 150					//50% less than normal axe
	max_blade_int = 300
	minstr = 13							//Heavy, but still good.
	wdefense = 3						//Slightly better than norm, has 6 defense 2 handing it.
	is_tool = FALSE

#undef POLEAXE_STOCK_INTENTS
#undef POLEAXE_STOCK_GRIPPED_INTENTS
