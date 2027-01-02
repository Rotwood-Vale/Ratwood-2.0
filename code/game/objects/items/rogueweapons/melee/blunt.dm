//intent datums ฅ^•ﻌ•^ฅ

/datum/intent/mace/strike
	name = "strike"
	blade_class = BCLASS_BLUNT
	attack_verb = list("strikes", "hits")
	hitsound = list('sound/combat/hits/blunt/metalblunt (1).ogg', 'sound/combat/hits/blunt/metalblunt (2).ogg', 'sound/combat/hits/blunt/metalblunt (3).ogg')
	chargetime = 0
	penfactor = PEN_NONE
	damfactor = 1.1
	swingdelay = 0
	icon_state = "instrike"
	item_d_type = "blunt"
	intent_intdamage_factor = BLUNT_DEFAULT_INT_DAMAGEFACTOR

/datum/intent/mace/smash
	name = "smash"
	blade_class = BCLASS_SMASH
	attack_verb = list("smashes")
	hitsound = list('sound/combat/hits/blunt/metalblunt (1).ogg', 'sound/combat/hits/blunt/metalblunt (2).ogg', 'sound/combat/hits/blunt/metalblunt (3).ogg')
	penfactor = PEN_NONE
	damfactor = 1 // It now has CC effective
	chargedrain = 1 // Slight stamina drain on use
	chargetime = 5 // Half a second of charge for a bit of a warning.
	icon_state = "insmash"
	item_d_type = "blunt"
	intent_intdamage_factor = BLUNT_DEFAULT_INT_DAMAGEFACTOR
	desc = "A powerful, charged up strike that deals normal damage but can throw a standing opponent back and slow them down, based on your strength. Ineffective below 10 strength. Slowdown & Knockback scales to your Strength up to 14 (1 - 4 tiles). Cannot be used consecutively more than every 5 seconds on the same target. Prone targets halve the knockback distance. Not fully charging the attack limits knockback to 1 tile."

/datum/intent/mace/smash/spec_on_apply_effect(mob/living/H, mob/living/user, params)
	var/chungus_khan_str = user.STASTR
	if(H.has_status_effect(/datum/status_effect/debuff/yeetcd))
		return // Recently knocked back, cannot be knocked back again yet
	if(chungus_khan_str < 10)
		return // Too weak to have any effect
	var/scaling = CLAMP((chungus_khan_str - 10), 1, 4)
	H.apply_status_effect(/datum/status_effect/debuff/yeetcd)
	H.Slowdown(scaling)
	// Copypasta from knockback proc cuz I don't want the math there
	var/knockback_tiles = scaling // 1 to 4 tiles based on strength
	if(H.resting)
		knockback_tiles = max(1, knockback_tiles / 2)
	if(user?.client?.chargedprog < 100)
		knockback_tiles = 1 // Minimal knockback on non-charged smash.
	var/turf/edge_target_turf = get_edge_target_turf(H, get_dir(user, H))
	if(istype(edge_target_turf))
		H.safe_throw_at(edge_target_turf, \
		knockback_tiles, \
		scaling, \
		user, \
		spin = FALSE, \
		force = H.move_force)
// Do not call handle_knockback like in knockback cuz that means it will hardstun

/datum/intent/mace/strike/goden
	reach = 2
	intent_intdamage_factor = BLUNT_DEFAULT_INT_DAMAGEFACTOR_HEAVY

/datum/intent/mace/smash/goden
	reach = 2
	intent_intdamage_factor = BLUNT_DEFAULT_INT_DAMAGEFACTOR_HEAVY

/datum/intent/mace/rangedthrust
	name = "thrust"
	blade_class = BCLASS_STAB
	attack_verb = list("thrusts")
	animname = "stab"
	icon_state = "instab"
	reach = 2
	clickcd = CLICK_CD_CHARGED
	recovery = 30
	warnie = "mobwarning"
	hitsound = list('sound/combat/hits/bladed/genstab (1).ogg', 'sound/combat/hits/bladed/genstab (2).ogg', 'sound/combat/hits/bladed/genstab (3).ogg')
	penfactor = PEN_MEDIUM
	damfactor = 0.9
	item_d_type = "stab"
	effective_range = 2
	effective_range_type = EFF_RANGE_EXACT


/datum/intent/mace/rangedthrust/short
	reach = 1
	swingdelay = 8
	damfactor = 0.5

//blunt objs ฅ^•ﻌ•^ฅ

/obj/item/rogueweapon/mace
	force = 20
	force_wielded = 25
	possible_item_intents = list(/datum/intent/mace/strike)
	gripped_intents = list(/datum/intent/mace/strike, /datum/intent/mace/smash, /datum/intent/effect/daze)
	name = "mace"
	desc = "Helps anyone fall asleep."
	icon_state = "mace"
	icon = 'icons/roguetown/weapons/blunt32.dmi'
	item_state = "mace_greyscale"
	lefthand_file = 'icons/mob/inhands/weapons/melee_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/melee_righthand.dmi'
	sharpness = IS_BLUNT
	//dropshrink = 0.75
	wlength = WLENGTH_NORMAL
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_HIP | ITEM_SLOT_BACK
	associated_skill = /datum/skill/combat/maces
	anvilrepair = /datum/skill/craft/weaponsmithing
	smeltresult = /obj/item/ingot/iron
	parrysound = list('sound/combat/parry/parrygen.ogg')
	swingsound = BLUNTWOOSH_MED
	minstr = 7
	wdefense = 2
	wbalance = WBALANCE_HEAVY
	icon_angle_wielded = 50
	special = /datum/special_intent/ground_smash

/obj/item/rogueweapon/mace/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -11,"sy" = -8,"nx" = 12,"ny" = -8,"wx" = -5,"wy" = -8,"ex" = 6,"ey" = -8,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 90,"sturn" = -90,"wturn" = -90,"eturn" = 90,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("wielded")
				return list("shrink" = 0.7,"sx" = 5,"sy" = -4,"nx" = -5,"ny" = -4,"wx" = -5,"wy" = -3,"ex" = 7,"ey" = -4,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -45,"sturn" = 45,"wturn" = -45,"eturn" = 45,"nflip" = 8,"sflip" = 0,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.5,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/rogueweapon/mace/bronze
	force = 23
	force_wielded = 29
	name = "bronze mace"
	icon_state = "bronzemace"
	desc = "An antiquital staff, crested with a studded sphere of bronze. Bludgeons were the first implements made for the explicit purpose of killing another; fittingly, this was the second."
	smeltresult = /obj/item/ingot/bronze
	max_integrity = 250

/obj/item/rogueweapon/mace/church
	force = 25
	force_wielded = 30
	name = "bell ringer"
	desc = "This heavy hammer is used to ring the church's bell."
	icon_state = "churchmace"
	wbalance = WBALANCE_HEAVY
	smeltresult = /obj/item/ingot/steel
	wdefense = 3

/obj/item/rogueweapon/mace/steel
	force = 25
	force_wielded = 32
	name = "steel mace"
	desc = "This steel mace is objectively superior to an iron one."
	icon_state = "smace"
	wbalance = WBALANCE_HEAVY
	smeltresult = /obj/item/ingot/steel
	wdefense = 3
	smelt_bar_num = 2

/obj/item/rogueweapon/mace/blacksteel
	force = 30
	force_wielded = 35
	max_integrity = 300
	name = "blacksteel mace"
	desc = "A magnificent mace of blacksteel. Tied around the handle is crimson silk, which was the style at the tyme."
	icon_state = "bs_mace"
	smeltresult = /obj/item/ingot/blacksteel
	wdefense = 3
	smelt_bar_num = 2

/obj/item/rogueweapon/mace/steel/ancient
	name = "ancient mace"
	desc = "Polished gilbranze, perched atop a reinforced shaft. Break the unenlightened into naught-but-giblets; like a potter's vessels, dashed against the rocks."
	icon_state = "amace"
	smeltresult = /obj/item/ingot/aaslag

/obj/item/rogueweapon/mace/steel/ancient/decrepit
	name = "decrepit mace"
	desc = "Frayed bronze, perched atop a rotwooden shaft. His sacrifice had drowned Old Syon, and - in its wake - left Man bereft of all it had accomplished. With all other prayers falling upon deaf ears, Man had crafted this idol in tribute to its new God; violence."
	force = 17
	force_wielded = 21
	max_integrity = 180
	blade_dulling = DULLING_SHAFT_CONJURED
	color = "#bb9696"
	anvilrepair = null

/obj/item/rogueweapon/mace/steel/silver
	force = 30
	force_wielded = 35
	name = "silver mace"
	desc = "A heavy flanged mace, forged from pure silver. For a lord, it's the perfect symbol of authority; a decorative piece for the courts. For a paladin, however, there's no better implement for shattering avantyne-maille into a putrid pile of debris."
	icon_state = "silvermace"
	wbalance = WBALANCE_HEAVY
	smeltresult = /obj/item/ingot/silver
	minstr = 10
	wdefense = 5
	smelt_bar_num = 2
	is_silver = TRUE

/obj/item/rogueweapon/mace/steel/silver/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_TENNITE,\
		added_force = 0,\
		added_blade_int = 100,\
		added_int = 50,\
		added_def = 2,\
	)

/obj/item/rogueweapon/mace/steel/silver/decorated
	name = "decorated mace"
	desc = "An ornate mace, inlaid with silver and decorated with golden heraldry. Formally known as a 'gada' amongst the nobility of Naledi, this heftsome scepter \
	will force anyone to bend the knee; if not through respect, then through a shattered femur."
	icon_state = "gada"
	smeltresult = /obj/item/ingot/gold
	smelt_bar_num = 1
	sellprice = 150
	is_silver = TRUE

/obj/item/rogueweapon/mace/steel/silver/decorated/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_TENNITE,\
		added_force = 0,\
		added_blade_int = 100,\
		added_int = 50,\
		added_def = 2,\
	)

// Holy See equipment

/obj/item/rogueweapon/mace/steel/holyseemace
	name = "holy see mace"
	desc = "A blessed mace, wielded by the Holy See's templars to drive the fiends in the dark back. \
			Many within the See find the shedding of blood regrettable, thus did an ancient artificer be struck by divine inspiration. \
			A holy bludgeon that would draw far less blood than its sharper cousins, but still capable of crushing steel, heretic and \
			deadite both in righteous fury. When evil is at thy doorstep, grasp the Ten's gift in hand and be ever mindful. \
			It's not what's in front of you that's important, it's what's behind you."
	icon_state = "churchmace2"
	wdefense = 5
	is_silver = TRUE

/obj/item/rogueweapon/mace/steel/holyseemace/sunburst
	name = "sunburst"
	desc = "A luminous steeled mace with a lengthened handle, adorned with vibrant golden trimmings along a faintly silvered polished metal edge, \
			the spikes that protrude from its heavy edge radiate with Astrata's glow upon the points. Often issued as a heavy-reminder of divine \
			judgement to crash against the ever-growing legions of monsters that would dare stand against the weight of Astrata's fury and judgement."
	icon = 'icons/roguetown/weapons/blunt32.dmi'
	icon_state = "astratamace"
	force_wielded = 35
	max_integrity = 250
	wdefense = 5
	is_silver = TRUE

/obj/item/rogueweapon/mace/gold
	name = "golden mace"
	desc = "A heavenly staff of besilked rosawood, crested with the golden sigil of royalty. Like the plump-bellied aristocrats who've surely commissioned this article's design, it is overbearingly heavy."
	icon_state = "goldmace"
	force = 35
	force_wielded = 40
	max_integrity = 50
	anvilrepair = null //Ceremonial. This should break comedically easily, but still have just enough toughness to work with a few strikes.
	minstr = 11
	smeltresult = /obj/item/ingot/gold
	unenchantable = TRUE

/obj/item/rogueweapon/mace/gold/king
	name = "royal golden mace"
	desc = "A heavenly staff of besilked rosawood, crested with the golden sigil of royalty and socketed with a dorpel. Like the plump-bellied aristocrats who've surely commissioned this article's design, it is overbearingly heavy."
	icon_state = "goldmaceking"
	max_integrity = 75
	sellprice = 300

/obj/item/rogueweapon/mace/woodclub
	force = 15
	force_wielded = 18
	name = "wooden club"
	desc = "A primitive cudgel carved of a stout piece of treefall."
	icon_state = "club1"
	//dropshrink = 0.75
	wbalance = WBALANCE_NORMAL
	wdefense = 1
	possible_item_intents = list(/datum/intent/mace/strike/wood)
	gripped_intents = list(/datum/intent/mace/strike/wood, /datum/intent/mace/smash/wood)
	smeltresult = /obj/item/ash
	anvilrepair = /datum/skill/craft/carpentry
	metalizer_result = /obj/item/rogueweapon/mace
	minstr = 7
	resistance_flags = FLAMMABLE

/obj/item/rogueweapon/mace/woodclub/New()
	..()
	icon_state = "club[rand(1,2)]"

/datum/intent/mace/strike/wood
	hitsound = list('sound/combat/hits/blunt/woodblunt (1).ogg', 'sound/combat/hits/blunt/woodblunt (2).ogg')
	penfactor = PEN_NONE

/datum/intent/mace/smash/wood
	hitsound = list('sound/combat/hits/blunt/woodblunt (1).ogg', 'sound/combat/hits/blunt/woodblunt (2).ogg')
	penfactor = PEN_NONE

/datum/intent/mace/smash/wood/ranged
	reach = 2

/obj/item/rogueweapon/mace/cudgel
	name = "cudgel"
	desc = "A stubby little club for used by guards, brigands, and various criminals. Perfect to cripple someone on a budget."
	force = 22
	icon_state = "cudgel"
	force_wielded = 25
	possible_item_intents = list(/datum/intent/mace/strike, /datum/intent/mace/strike/wallop)
	gripped_intents = list(/datum/intent/mace/strike, /datum/intent/mace/strike/wallop, /datum/intent/mace/smash, /datum/intent/effect/daze)
	smeltresult = /obj/item/ash
	wlength = WLENGTH_SHORT
	w_class = WEIGHT_CLASS_NORMAL
	wbalance = WBALANCE_HEAVY
	minstr = 7
	wdefense = 1
	resistance_flags = FLAMMABLE
	grid_width = 32
	grid_height = 96

// Non-lethal mace-striking (Made for cudgel specifically. Don't put this on everything. Yeah, I mean you.)
/datum/intent/mace/strike/wallop
	name = "wallop"
	blade_class = BCLASS_TWIST	//I know, it's weird, but this lets you dislocate limbs and works fine w/ -100 pen factor of blunt weapons.
	attack_verb = list("twamps", "thwacks", "wallops")
	damfactor = 1.3		// High damage mod to give high chance of dislocation against unarmored targets.
	intent_intdamage_factor = 0.5	// Purposefully bad at damaging armor.
	icon_state = "inbash"	// Wallop is too long for a button; placeholder.

/obj/item/rogueweapon/mace/cudgel/shellrungu
	name = "shell rungu"
	desc = "A ceremonial rungu carved out of clam shell. Not intended for combat. Its used in various Sea and Coastal Elven rituals and ceremonies."
	icon = 'icons/roguetown/gems/gem_shell.dmi'
	icon_state = "rungu_shell"

	max_integrity = 75
	sellprice = 35

/obj/item/rogueweapon/mace/cudgel/flanged/psy
	name = "psydonic flanged mace"
	desc = "A flanged mace of blessed silver, wielded by His children. The rosewood handle's curved nature beckons your fingers to curl along its grooves, and to never let go; \
	no matter the weather nor odds. </br>'Please do not wait for me..' \ </br>'For though I depart, my magic will never die..' </br>'Listen to my laughter in the babbling brook..' \
	</br>'Hear my song being sung by the bards..' </br>'Feel my warmth in the rays of the morning sun..' </br>'See my light in the twinkling stars at night..' \
	</br>'..and know that my spirit will always be with you..' </br>'..woven into the very fabric of the world we cherished together.'"
	force = 30
	minstr = 9
	wdefense = 5
	resistance_flags = FIRE_PROOF
	icon_state = "psyflangedmace"
	swingsound = BLUNTWOOSH_LARGE
	is_silver = TRUE
	smeltresult = /obj/item/ingot/silverblessed

/obj/item/rogueweapon/mace/cudgel/flanged/psy/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_PSYDONIAN,\
		added_force = 0,\
		added_blade_int = 100,\
		added_int = 50,\
		added_def = 1,\
	)

/obj/item/rogueweapon/mace/cudgel/flanged/psy/preblessed/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_PSYDONIAN,\
		silver_type = SILVER_PSYDONIAN,\
		added_force = 0,\
		added_blade_int = 100,\
		added_int = 50,\
		added_def = 1,\
	)

/obj/item/rogueweapon/mace/cudgel/flanged/psy/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -11,"sy" = -8,"nx" = 12,"ny" = -8,"wx" = -5,"wy" = -8,"ex" = 6,"ey" = -8,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 90,"sturn" = -90,"wturn" = -90,"eturn" = 90,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.4,"sx" = -3,"sy" = -4,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 70,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 1,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/rogueweapon/mace/cudgel/flanged/psy/old
	name = "enduring flanged mace"
	desc = "A flanged mace, weathered by tyme's gaze. It radiates a strange energy; distant, fleeting, but ever-so-familiar. </br>'Please do not wait for me..' \
	</br>'For though I depart, my magic will never die..' </br>'Listen to my laughter in the babbling brook..' </br>'Hear my song being sung by the bards..' \
	</br>'Feel my warmth in the rays of the morning sun..' </br>'See my light in the twinkling stars at night..' </br>'..and know that my spirit will always be with you..' \
	</br>'..woven into the very fabric of the world we cherished together.'"
	force_wielded = 25
	wbalance = WBALANCE_NORMAL
	icon_state = "opsyflangedmace"
	smeltresult = /obj/item/ingot/iron

/obj/item/rogueweapon/mace/cudgel/flanged/psy/old/ComponentInitialize()
	return

/obj/item/rogueweapon/mace/cudgel/psy
	name = "psydonic handmace"
	desc = "A shorter variant of the flanged silver mace, rebalanced for one-handed usage. It isn't uncommon for these sidearms to mysteriously 'vanish' from an Adjudicator's belt, only to be 'rediscovered' - and subsequently kept - by a Confessor."
	possible_item_intents = list(/datum/intent/mace/strike, /datum/intent/mace/strike/wallop)
	gripped_intents = list(/datum/intent/mace/strike, /datum/intent/mace/strike/wallop, /datum/intent/mace/smash, /datum/intent/effect/daze)
	force = 25
	force_wielded = 30
	minstr = 7
	wdefense = 5
	wbalance = WBALANCE_SWIFT
	resistance_flags = FIRE_PROOF
	icon_state = "psycudgel"
	is_silver = TRUE
	smeltresult = /obj/item/ingot/silverblessed

/obj/item/rogueweapon/mace/cudgel/psy/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_PSYDONIAN,\
		added_force = 0,\
		added_blade_int = 100,\
		added_int = 50,\
		added_def = 1,\
	)

/obj/item/rogueweapon/mace/cudgel/psy/preblessed/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_PSYDONIAN,\
		silver_type = SILVER_PSYDONIAN,\
		added_force = 0,\
		added_blade_int = 100,\
		added_int = 50,\
		added_def = 1,\
	)

/obj/item/rogueweapon/mace/cudgel/psy/old
	name = "enduring handmace"
	desc = "A flanged mace, well-balanced for usage in one hand. It radiates with a strange energy: familiar, yet ever-so-distant."
	force = 20
	force_wielded = 25
	wbalance = WBALANCE_NORMAL
	icon_state = "opsycudgel"
	is_silver = FALSE
	smeltresult = /obj/item/ingot/steel

/obj/item/rogueweapon/mace/cudgel/psy/old/ComponentInitialize()
	return

/obj/item/rogueweapon/mace/cudgel/copper
	name = "copper bludgeon"
	desc = "An extremely crude weapon for cruder bastards."
	force = 15
	icon_state = "cbludgeon"
	force_wielded = 20
	smeltresult = /obj/item/ingot/copper
	wdefense = 2

/obj/item/rogueweapon/mace/cudgel/justice
	name = "'Justice'"
	desc = "The icon of the right of office of the Marshal. While mostly ceremonial in design, it serves it's purpose in dishing out some much needed justice."
	force = 30
	icon_state = "justice"
	force_wielded = 30
	gripped_intents = list(/datum/intent/mace/strike,/datum/intent/mace/smash)
	smeltresult = /obj/item/ingot/steel
	wlength = WLENGTH_SHORT
	w_class = WEIGHT_CLASS_NORMAL
	wbalance = WBALANCE_SWIFT
	resistance_flags = FIRE_PROOF
	minstr = 7
	wdefense = 5

/obj/item/rogueweapon/mace/cudgel/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.5,"sx" = -8,"sy" = -7,"nx" = 10,"ny" = -7,"wx" = -1,"wy" = -8,"ex" = 1,"ey" = -7,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 91,"sturn" = -90,"wturn" = -90,"eturn" = 90,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.4,"sx" = -3,"sy" = -4,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 70,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 1,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/rogueweapon/mace/wsword
	name = "wooden sword"
	desc = "This wooden sword is great for training."
	force = 5
	force_wielded = 8
	icon_state = "wsword"
	//dropshrink = 0.75
	possible_item_intents = list(/datum/intent/mace/strike/wood)
	gripped_intents = list(/datum/intent/mace/strike/wood, /datum/intent/mace/smash/wood)
	smeltresult = /obj/item/ash
	minstr = 7
	wdefense = 5
	wbalance = WBALANCE_NORMAL
	associated_skill = /datum/skill/combat/swords
	anvilrepair = /datum/skill/craft/carpentry
	resistance_flags = FLAMMABLE
	metalizer_result = /obj/item/rogueweapon/sword/iron


/obj/item/rogueweapon/mace/wsword/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -11,"sy" = -8,"nx" = 12,"ny" = -8,"wx" = -5,"wy" = -8,"ex" = 6,"ey" = -8,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 90,"sturn" = -90,"wturn" = -90,"eturn" = 90,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("wielded")
				return list("shrink" = 0.7,"sx" = 5,"sy" = -4,"nx" = -5,"ny" = -4,"wx" = -5,"wy" = -3,"ex" = 7,"ey" = -4,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -45,"sturn" = 45,"wturn" = -45,"eturn" = 45,"nflip" = 8,"sflip" = 0,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.5,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)


/obj/item/rogueweapon/mace/goden
	force = 15
	force_wielded = 30
	possible_item_intents = list(/datum/intent/mace/strike)
	gripped_intents = list(/datum/intent/mace/strike/goden, /datum/intent/mace/smash/goden, /datum/intent/mace/rangedthrust, /datum/intent/effect/daze)
	name = "Goedendag"
	desc = "Good morning."
	icon_state = "goedendag"
	icon = 'icons/roguetown/weapons/64.dmi'
	slot_flags = null
	sharpness = IS_BLUNT
	//dropshrink = 0.75
	wlength = WLENGTH_LONG
	w_class = WEIGHT_CLASS_BULKY
	associated_skill = /datum/skill/combat/maces
	smeltresult = /obj/item/ash
	swingsound = BLUNTWOOSH_MED
	minstr = 10
	wdefense = 3
	pixel_y = -16
	pixel_x = -16
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	bigboy = TRUE
	gripsprite = TRUE

/obj/item/rogueweapon/mace/goden/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -7,"sy" = 2,"nx" = 7,"ny" = 3,"wx" = -2,"wy" = 1,"ex" = 1,"ey" = 1,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -38,"sturn" = 37,"wturn" = 30,"eturn" = -30,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("wielded")
				return list("shrink" = 0.6,"sx" = 5,"sy" = -3,"nx" = -5,"ny" = -2,"wx" = -5,"wy" = -1,"ex" = 3,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 7,"sturn" = -7,"wturn" = 16,"eturn" = -22,"nflip" = 8,"sflip" = 0,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/rogueweapon/mace/goden/steel
	name = "grand mace"
	desc = "Good morning, sire."
	icon_state = "polemace"
	force = 15
	force_wielded = 35
	smeltresult = /obj/item/ingot/steel
	smelt_bar_num = 2
	wdefense_wbonus = 5

/obj/item/rogueweapon/mace/goden/steel/ancient
	name = "ancient grand mace"
	desc = "A twisting lucerne, forged in polished gilbranze. What did you think this was all about? This destruction, this war, this sacrifice; it was all to prepare Man for its true ascension."
	icon_state = "ancient_supermace"
	smeltresult = /obj/item/ingot/aaslag

/obj/item/rogueweapon/mace/goden/steel/ancient/decrepit
	name = "decrepit grand mace"
	desc = "Good nite, sire."
	force = 12
	force_wielded = 22
	max_integrity = 180
	blade_dulling = DULLING_SHAFT_CONJURED
	color = "#bb9696"
	anvilrepair = null

/obj/item/rogueweapon/mace/goden/deepduke
	name = "deep duke's staff"
	desc = "A staff made of seaglass and sturdy but unusual metal, holding no power after its misled owner's death. More useful as a bashing tool than a magic focus."
	icon = 'icons/roguetown/mob/monster/pufferboss.dmi'
	icon_state = "pufferprod"
	force = 15
	force_wielded = 35
	minstr = 11
	max_integrity = 900
	smeltresult = /obj/item/ingot/steelholy
	smelt_bar_num = 2

/obj/item/rogueweapon/mace/goden/kanabo
	name = "kanabo"
	desc = "A steel-banded wooden club, made to break the enemy in spirit as much as in flesh. One of the outliers among the many more elegant weapons of Kazengun."
	icon_state = "kanabo"
	gripped_intents = list(/datum/intent/mace/strike/goden, /datum/intent/mace/smash/goden, /datum/intent/stab, /datum/intent/effect/daze)
	max_integrity = 225 // it's strong wood, but it's still wood.

/obj/item/rogueweapon/mace/goden/psy
	name = "psydonic grand mace"
	desc = "An ornate mace, plated in a ceremonial veneer of silver. Even the unholy aren't immune to discombobulation."
	icon_state = "psymace"
	force = 15
	force_wielded = 35
	minstr = 12
	smelt_bar_num = 2
	wdefense_wbonus = 5
	is_silver = TRUE
	smeltresult = /obj/item/ingot/silverblessed

/obj/item/rogueweapon/mace/goden/psy/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_PSYDONIAN,\
		added_force = 0,\
		added_blade_int = 0,\
		added_int = 50,\
		added_def = 1,\
	)

/obj/item/rogueweapon/mace/goden/psy/preblessed/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_PSYDONIAN,\
		silver_type = SILVER_PSYDONIAN,\
		added_force = 0,\
		added_blade_int = 0,\
		added_int = 50,\
		added_def = 1,\
	)

/obj/item/rogueweapon/mace/goden/psy/old
	name = "enduring mace"
	desc = "An ornate mace, its silver tarnished by neglect. Even without HIS holy blessing, its weight ENDURES."
	icon_state = "psymace"
	force = 15
	force_wielded = 30
	minstr = 10
	wdefense = 3
	is_silver = FALSE
	smeltresult = /obj/item/ingot/steel
	color = COLOR_FLOORTILE_GRAY

/obj/item/rogueweapon/mace/goden/psy/old/ComponentInitialize()
	return

/obj/item/rogueweapon/mace/spiked
	icon_state = "spiked_club"

/obj/item/rogueweapon/mace/steel/morningstar
	icon_state = "morningstar"

/obj/item/rogueweapon/mace/warhammer
	force = 20
	possible_item_intents = list(/datum/intent/mace/strike, /datum/intent/mace/smash, /datum/intent/mace/warhammer/pick)
	gripped_intents = null
	name = "warhammer"
	desc = "Made to punch through armor and skull alike."
	icon_state = "iwarhammer"
	wbalance = WBALANCE_HEAVY
	smeltresult = /obj/item/ingot/iron
	wdefense = 3

/obj/item/rogueweapon/mace/warhammer/bronze
	force = 22
	name = "bronze warclub"
	desc = "The warhammer's ancestral link, carved from a weightsome log and studded with bronze. Elven natureguards carry it to both honor their forefathers, and as a way to sunder those who'd ravage Dendor's bounties without thought-or-restraint; a toss from afar turns into a sundering hurlbat."
	icon_state = "bronzeclub"
	wbalance = WBALANCE_HEAVY
	throwforce = 30
	embedding = list("embedded_pain_multiplier" = 4, "embed_chance" = 50, "embedded_fall_chance" = 20)//hilarious
	smeltresult = /obj/item/ingot/bronze
	wdefense = 3
	max_integrity = 180

/obj/item/rogueweapon/mace/warhammer/bronze/decorated
	name = "decorated bronze warclub"
	desc = "Flowers, silk, and gold caress this carved-and-spiked log; a honored totem who's roots trace back to the daes before Syon's impact. Myths speak of ancient elve-and-humen alike, wielding such bronzen bludgeons against the Archdevil's rampaging hordes."
	icon_state = "bronzeclubdec"
	smeltresult = /obj/item/ingot/gold
	wdefense = 5
	max_integrity = 250

/obj/item/rogueweapon/mace/warhammer/steel
	force = 25
	possible_item_intents = list(/datum/intent/mace/strike, /datum/intent/mace/smash, /datum/intent/mace/warhammer/pick, /datum/intent/mace/warhammer/stab)
	name = "steel warhammer"
	desc = "A fine steel warhammer, makes a satisfying sound when paired with a knight's helm."
	icon_state = "swarhammer"
	smeltresult = /obj/item/ingot/steel
	wdefense = 4

/obj/item/rogueweapon/mace/warhammer/getonmobprop(tag)
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.5,"sx" = -9,"sy" = -8,"nx" = 9,"ny" = -7,"wx" = -7,"wy" = -8,"ex" = 3,"ey" = -8,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 90,"sturn" = -90,"wturn" = -90,"eturn" = 90,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("wielded")
				return list("shrink" = 0.6,"sx" = 3,"sy" = -7,"nx" = -6,"ny" = -3,"wx" = 3,"wy" = -4,"ex" = 4,"ey" = -3,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -44,"sturn" = 45,"wturn" = 47,"eturn" = 33,"nflip" = 8,"sflip" = 0,"wflip" = 0,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.4,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)
	return ..()

/obj/item/rogueweapon/mace/warhammer/steel/ancient
	name = "ancient warhammer"
	desc = "A macehead of polished gilbranze, spiked and perched atop a reinforced shaft. An elegant weapon from a more civilized age; when Man lived in harmony with one-another, and when 'the undying' was nothing more than a nitemare's thought."
	icon_state = "awarhammer"
	smeltresult = /obj/item/ingot/aaslag

/obj/item/rogueweapon/mace/warhammer/steel/ancient/decrepit
	name = "decrepit warhammer"
	desc = "A macehead of frayed bronze, spiked and perched atop a thin shaft. To see such a knightly implement abandoned to decay and neglect; that wounds the heart greater than any well-poised strike."
	force = 17
	max_integrity = 180
	blade_dulling = DULLING_SHAFT_CONJURED
	color = "#bb9696"
	anvilrepair = null

/obj/item/rogueweapon/mace/warhammer/blacksteel
	name = "blacksteel warhammer"
	desc = "A magnificent warhammer of blacksteel. Ornamental, resplendant, and - above all else - lethal; the ideal sidearm for a knight in the sixteenth century."
	icon_state = "bs_hammer"
	force = 30
	minstr = 10
	max_integrity = 350
	smeltresult = /obj/item/ingot/blacksteel
	possible_item_intents = list(/datum/intent/mace/strike, /datum/intent/mace/smash, /datum/intent/mace/warhammer/pick, /datum/intent/mace/warhammer/stab)
	special = /datum/special_intent/ground_smash


/obj/item/rogueweapon/mace/warhammer/steel/silver
	name = "silver warhammer"
	desc = "A heavy warhammer, forged from pure silver. It follows the Otavan design of a 'lucerne'; shortened and rebalanced for one-handed usage. Resplendent in presentation, righteous in purpose."
	icon_state = "silverhammer"
	force = 30
	force_wielded = 30
	minstr = 10
	wdefense = 5
	smeltresult = /obj/item/ingot/silver
	smelt_bar_num = 2
	is_silver = TRUE

/obj/item/rogueweapon/mace/warhammer/steel/silver/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_TENNITE,\
		added_force = 0,\
		added_blade_int = 100,\
		added_int = 50,\
		added_def = 2,\
	)


/datum/intent/mace/warhammer/stab
	name = "thrust"
	icon_state = "instab"
	blade_class = BCLASS_STAB
	attack_verb = list("thrusts", "stabs")
	animname = "stab"
	hitsound = list('sound/combat/hits/bladed/genstab (1).ogg', 'sound/combat/hits/bladed/genstab (2).ogg', 'sound/combat/hits/bladed/genstab (3).ogg')
	no_early_release = TRUE
	penfactor = PEN_LIGHT
	damfactor = 0.8
	item_d_type = "stab"

/datum/intent/mace/warhammer/pick
	name = "pick"
	icon_state = "inpick"
	blade_class = BCLASS_PICK
	attack_verb = list("picks", "impales")
	animname = "stab"
	hitsound = list('sound/combat/hits/blunt/metalblunt (1).ogg', 'sound/combat/hits/blunt/metalblunt (2).ogg', 'sound/combat/hits/blunt/metalblunt (3).ogg')
	misscost = 1
	swingdelay = 15
	clickcd = 15
	penfactor = PEN_BSTEEL
	damfactor = 0.9
	item_d_type = "stab"

//Mauls. Woe. Most characters will not be able to engage with this, beyond hobbling.
//Why? The unique strength lockout. The minimum strength is not a suggestion.
/obj/item/rogueweapon/mace/maul
	force = 12//Don't one-hand this.
	force_wielded = 32//-3 compared to grand mace(steel goden). Better intents.
	possible_item_intents = list(/datum/intent/mace/strike)
	gripped_intents = list(/datum/intent/maul, /datum/intent/mace/smash/crush, /datum/intent/mace/sweep, /datum/intent/effect/hobble)
	name = "maul"
	desc = "Who would need something this large? It looks like it was made for tearing down walls, rather than men."
	icon_state = "sledge"
	icon = 'icons/roguetown/weapons/blunt64.dmi'
	wlength = WLENGTH_LONG
	swingsound = BLUNTWOOSH_HUGE
	slot_flags = null//No.
	smelt_bar_num = 2
	minstr = 14
	wdefense = 4
	wdefense_wbonus = 2//6
	demolition_mod = 1.25//Oh, yes...
	pixel_y = -16
	pixel_x = -16
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	dropshrink = 1
	bigboy = TRUE
	gripsprite = TRUE
	minstr_req = TRUE//You MUST have the required strength. No exceptions.
	max_integrity = 300

/obj/item/rogueweapon/mace/maul/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -7,"sy" = 2,"nx" = 7,"ny" = 3,"wx" = -2,"wy" = 1,"ex" = 1,"ey" = 1,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -38,"sturn" = 37,"wturn" = 30,"eturn" = -30,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("wielded")
				return list("shrink" = 0.6,"sx" = 5,"sy" = -3,"nx" = -5,"ny" = -2,"wx" = -5,"wy" = -1,"ex" = 3,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 7,"sturn" = -7,"wturn" = 16,"eturn" = -22,"nflip" = 8,"sflip" = 0,"wflip" = 8,"eflip" = 0)

/obj/item/rogueweapon/mace/maul/grand
	name = "grand maul"
	desc = "You could probably crack a man's spine just by tapping them with this. \
	Only a lunatic would carry something so heavy, however."
	icon_state = "cross"
	force_wielded = 36//+1 compared to grand mace.
	gripped_intents = list(/datum/intent/maul, /datum/intent/mace/smash/crush, /datum/intent/mace/sweep, /datum/intent/effect/hobble)
	smeltresult = /obj/item/ingot/steel
	minstr = 15
	wdefense_wbonus = 5
	smelt_bar_num = 3
	max_integrity = 350

//Malumite maul. Intended for Templars.
/obj/item/rogueweapon/mace/maul/grand/malum
	name = "Kargrund Maul"
	desc = "Forged from the legacy of dwarven rock-hammers, this maul’s holy steel and divine runes grant it immense power. \
	Unwieldy to those weak of arm or faith, its mighty blows have the strength to shatter both stone and skull alike."
	gripped_intents = list(/datum/intent/mace/smash/crush/demolish, /datum/intent/mace/strike/reach, /datum/intent/mace/sweep, /datum/intent/effect/hobble)
	icon_state = "malumhammer"
	is_silver = TRUE
	minstr = 8//Handled by the unique interaction below. Inverted to start, since they spawn with it, and funny stuff can happen.
	dropshrink = 1
	max_integrity = 600

/obj/item/rogueweapon/mace/maul/grand/malum/pickup(mob/living/user)
	if(HAS_TRAIT(user, TRAIT_FORGEBLESSED))
		src.minstr = 8//-10, if you have the ability to use this.
	else
		src.minstr = 18
	..()

//This thing is warded. For fluff. And because it's COOL, we give them silver blessings.
//+1 DEF from it, too. For a total of 10 defence when wielded.
/obj/item/rogueweapon/mace/maul/grand/malum/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_TENNITE,\
		silver_type = SILVER_PSYDONIAN,\
		added_force = 0,\
		added_blade_int = 0,\
		added_int = 0,\
		added_def = 1,\
	)

//Dwarvish mauls. Unobtanium outside of Grudgebearer. Do not change that.
/obj/item/rogueweapon/mace/maul/steel
	name = "dwarvish maul"
	desc = "An incredibly heavy, oversized hammer. The owner is not compensating, for this maul will do the speaking. \
	This one has been well balanced, allowing for a weaker wielder to make use of it."
	icon_state = "dwarfhammer"
	smeltresult = /obj/item/ingot/steel
	minstr = 11//+2STR from Grudgebearer Soldier. Should cover this.
	wdefense_wbonus = 3//7
	smelt_bar_num = 3//You'll break my heart.
	max_integrity = 340

/obj/item/rogueweapon/mace/maul/spiked
	name = "spiked maul"
	desc = "Covered in spikes, such is the weapon of a Dwarvish smith. \
	This one has been well balanced, allowing for a weaker wielder to make use of it."
	icon_state = "spiky"
	gripped_intents = list(/datum/intent/maul/spiked, /datum/intent/mace/smash/crush, /datum/intent/mace/shatter, /datum/intent/effect/hobble)
	wdefense_wbonus = 3//7
	minstr = 10//+1STR from Grudgebearer Smith. It should be fine.
	smelt_bar_num = 3//Please don't...
	max_integrity = 320

/obj/item/rogueweapon/mace/maul/grand/ravox
	name = "duel settler"
	desc = "The tenets of Ravoxian duels are enscribed upon the head of this maul."
	icon_state = "ravoxhammer"
	gripped_intents = list(/datum/intent/mace/smash/crush/demolish, /datum/intent/mace/strike/reach, /datum/intent/mace/sweep, /datum/intent/effect/hobble)
	max_integrity = 600

/obj/item/rogueweapon/mace/maul/grand/ravox/pickup(mob/living/user)
	if(HAS_TRAIT(user, TRAIT_SHARPER_BLADES))
		src.minstr = 8//-10, if you have the ability to use this.
	else
		src.minstr = 18
	..()

/obj/item/rogueweapon/mace/maul/grand/ravox/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_TENNITE,\
		silver_type = SILVER_PSYDONIAN,\
		added_force = 0,\
		added_blade_int = 0,\
		added_int = 0,\
		added_def = 3,\
	)

//Psydonite reliquary maul. Intended for FUCKING SHIT UP.
/obj/item/rogueweapon/mace/maul/grand/psy
	name = "L'Melisende"
	gripped_intents = list(/datum/intent/mace/smash/crush/demolish, /datum/intent/mace/strike/reach, /datum/intent/mace/sweep, /datum/intent/effect/hobble)
	desc = "A lovingly-named, rune-forged maul inspired by dwarven rock-hammers. Created as the faithful's answer to heretics hiding behind walls, it provides the impure with a sermon of exceptional concussive clarity. A good hit with this is guaranteed to give even the most peppy of heretics some deserved 'respite', and in best scenarios, send them to confess directly to HIM."
	icon_state = "psyhammer"
	smeltresult = /obj/item/ingot/silverblessed
	minstr = 10
	wdefense_wbonus = 8
	dropshrink = 1
	is_silver = TRUE
	max_integrity = 600 // need a lil more cause destroying walls takes a bit of this

/obj/item/rogueweapon/mace/maul/grand/psy/pickup(mob/living/user)
	if(HAS_TRAIT(user, TRAIT_PSYDONITE))
		src.minstr = 10//-4, if you have the ability to use this.
	else
		src.minstr = 14
	..()

/obj/item/rogueweapon/mace/maul/grand/psy/ComponentInitialize()
	AddComponent(\
	/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_PSYDONIAN\
	)

/obj/item/rogueweapon/mace/maul/grand/psy/preblessed
	wdefense = 5
	max_integrity = 650

/obj/item/rogueweapon/mace/maul/grand/psy/preblessed/ComponentInitialize()
		AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_PSYDONIAN,\
		silver_type = SILVER_PSYDONIAN\
	)

/obj/item/rogueweapon/mace/attack_turf(turf/T, mob/living/user, multiplier)
	. = ..()
	if(. && istype(user?.used_intent, /datum/intent/mace/smash/crush/demolish))
		demolish_turf(T, user)

/obj/item/rogueweapon/mace/attack_obj(obj/O, mob/living/user)
	. = ..()
	if(. && istype(user?.used_intent, /datum/intent/mace/smash/crush/demolish))
		demolish_obj(O, user)

/obj/item/rogueweapon/mace/proc/demolish_turf(turf/T, mob/living/user)
	if(QDELETED(T))
		return FALSE

	if(isnull(T.max_integrity))
		return FALSE

	if(T.max_integrity > 3000)
		to_chat(user, "Too hard, sire!")
		return FALSE

	var/bonus_damage = round(T.max_integrity * 0.15)

	T.take_damage(bonus_damage, BRUTE, d_type, 1)
	to_chat(user, span_warning("Your blow expertly caves into [T]! (+[bonus_damage])"))
	return TRUE

/obj/item/rogueweapon/mace/proc/demolish_obj(obj/O, mob/living/user)
	if(QDELETED(O))
		return FALSE

	if(isnull(O.max_integrity))
		return FALSE

	if(O.max_integrity > 3000)
		to_chat(user, "Too hard, sire!")
		return FALSE

	var/bonus_damage = round(O.max_integrity * 0.15)

	O.take_damage(bonus_damage, BRUTE, d_type, 1)
	to_chat(user, span_warning("Your blow expertly caves into [O]! (+[bonus_damage])"))
	return TRUE

/datum/intent/mace/strike/reach
	name = "heavy strike"
	damfactor = 1.25
	reach = 2

/datum/intent/mace/smash/crush
	name = "crush"
	attack_verb = list("crushes")
	icon_state = "incrush"
	damfactor = 1.75
	demolition_mod = 1.25 //Deals 83 DMG when swung from the strongest Maul (at a base of 34 DMG) with XIV STR. For comparison, a Steel Flail (which can be one-handed and swung faster) deals 63 DMG under the same parameters.
	chargedrain = 1.8 //Note that the Maul series is hardlocked to characters that have abnormally high STR, and is otherwise physically unwieldable.
	chargetime = 10
	desc = "A titanic blow that delivers Strength-scaling knockback and slowdown to the target. The amount of inflicted knockback scales off your Strength, ranging from X (1 tile) to XV (5 tiles). </br>Actively drains stamina while being charged up. </br>Cannot inflict any knockback or slowdown if your Strength is below X. </br>Cannot be used consecutively more than every 5 seconds on the same target. </br>Prone targets halve the knockback distance. </br>Not fully charging the attack limits knockback to 1 tile."

/datum/intent/mace/shatter
	name = "shatter"
	desc = "A deliberate strike that is much more effective at demolishing structures."
	icon_state = "incrush"
	blade_class = BCLASS_SMASH
	attack_verb = list("demolishes", "crushes", "wrecks")
	animname = "strike"
	hitsound = list('sound/combat/hits/blunt/metalblunt (1).ogg', 'sound/combat/hits/blunt/metalblunt (2).ogg', 'sound/combat/hits/blunt/metalblunt (3).ogg')
	item_d_type = "blunt"
	penfactor = PEN_NONE
	demolition_mod = 3
	clickcd = CLICK_CD_HEAVY
	swingdelay = 10

/datum/intent/mace/smash/crush/demolish
	name = "demolish"
	attack_verb = list("demolishes", "crushes", "wrecks")
	icon_state = "incrush"
	desc = "A titanic blow that delivers Strength-scaling knockback to living targets, and massive damage to structural targets. The amount of inflicted knockback scales off your Strength, ranging from X (1 tile) to XV (5 tiles). </br>Actively drains stamina while being charged up. </br>Cannot inflict any knockback or slowdown if your Strength is below X. </br>Cannot be used consecutively more than every 5 seconds on the same target. </br>Prone targets halve the knockback distance. </br>Not fully charging the attack limits knockback to 1 tile. </br>Against structures, each attack reduces at least 15% of its maximum integrity."
	demolition_mod = 3.5

/datum/intent/mace/sweep
	name = "sweeping strike"
	icon_state = "insweep"
	blade_class = BCLASS_BLUNT
	attack_verb = list("sweeps through", "smashes across")
	animname = "strike"
	hitsound = list('sound/combat/hits/blunt/metalblunt (1).ogg', 'sound/combat/hits/blunt/metalblunt (2).ogg', 'sound/combat/hits/blunt/metalblunt (3).ogg')
	penfactor = PEN_NONE
	chargetime = 0
	damfactor = 1.2
	clickcd = CLICK_CD_GLACIAL
	item_d_type = "blunt"
	intent_intdamage_factor = BLUNT_DEFAULT_INT_DAMAGEFACTOR_HEAVY
	cleave = /datum/cleave_pattern/frontal_arc
	desc = "A heavy sweep that smashes through targets to the sides and front."

//Intents for the mauls.
/datum/intent/effect/hobble
	name = "hobbling strike"
	icon_state = "incrack"//Temp. Just so it's easy to differentiate.
	attack_verb = list("hobbles")
	animname = "strike"
	hitsound = list('sound/combat/hits/blunt/shovel_hit3.ogg')
	swingdelay = 6
	damfactor = 0.8
	penfactor = PEN_NONE
	clickcd = CLICK_CD_HEAVY
	item_d_type = "blunt"
	intent_intdamage_factor = BLUNT_DEFAULT_INT_DAMAGEFACTOR_HEAVY
	intent_effect = /datum/status_effect/debuff/hobbled
	target_parts = list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)//Intentionally leaving out feet. If you know, you know.

/datum/intent/maul
	name = "strike"
	blade_class = BCLASS_BLUNT
	attack_verb = list("strikes", "hammers", "wallops")
	hitsound = list('sound/combat/hits/blunt/metalblunt (1).ogg', 'sound/combat/hits/blunt/metalblunt (2).ogg', 'sound/combat/hits/blunt/metalblunt (3).ogg')
	chargetime = 0
	swingdelay = 0
	intent_intdamage_factor = BLUNT_DEFAULT_INT_DAMAGEFACTOR_HEAVY
	penfactor = PEN_NONE
	clickcd = CLICK_CD_HEAVY//Take a guess.
	icon_state = "instrike"
	item_d_type = "blunt"

/datum/intent/maul/spiked
	name = "perforating strike"
	attack_verb = list("rends", "hammers", "wallops")
	blade_class = BCLASS_PIERCE//TEAR CHUNKS OFF OF THEM. THROW IT ACROSS THE ROOM.
	hitsound = list('sound/combat/hits/bladed/genthrust (1).ogg', 'sound/combat/hits/bladed/genthrust (2).ogg')
	icon_state = "intear"
