//A subtype of the melee goon. You're given the stunmace, which allows access off of Rockhill.
//Additionally, one of the rarer weapon types, the maul, as a choice.
//Expert unarmed to top it off. Make sah proud.
//In exchange, you're slower. Much slower. Both in matters of speed or otherwise.
/datum/advclass/manorguard/gormless
	name = "Catchpole"
	tutorial = "Not quite the professional. Not quite the soldier. More akin to a brute they've given a hammer, some leftover equipment and told to face the enemy. \
	Yet, you've proven yourself more reliable than disposable. More than most can say."
	outfit = /datum/outfit/job/roguetown/manorguard/gormless

	category_tags = list(CTAG_MENATARMS)
	traits_applied = list(TRAIT_MEDIUMARMOR)
	subclass_stats = list(//This is more like +4/+2/+3/-2/-1
		STATKEY_CON = 3,//+1 from guard bonus, so +4 in town.
		STATKEY_STR = 2,
		STATKEY_WIL = 2,//+1 from guard bonus, so +3 in town.
		STATKEY_INT = -2,
		STATKEY_SPD = -2,//+1 from guard bonus, so -1 in town.
	)
	subclass_skills = list(//You get no reading, m'lord. Go smack a dummy with a book, if you don't like soul.
		/datum/skill/combat/maces = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/wrestling = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/unarmed = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/knives = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/shields = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/climbing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/sneaking = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/swimming = SKILL_LEVEL_JOURNEYMAN,
	)

/datum/outfit/job/roguetown/manorguard/gormless/pre_equip(mob/living/carbon/human/guard)
	..()

	shirt = /obj/item/clothing/suit/roguetown/armor/gambeson
	neck = /obj/item/clothing/neck/roguetown/chaincoif/iron
	gloves = /obj/item/clothing/gloves/roguetown/plate/iron
	wrists = /obj/item/clothing/wrists/roguetown/bracers
	pants = /obj/item/clothing/under/roguetown/chainlegs/hose/dyeable/ducal
	beltl = /obj/item/rogueweapon/mace/cudgel
	guard.adjust_blindness(-3)
	if(guard.mind)
		var/weapons = list("Stunmace & Shield","Maul - 14STR Minimum")
		var/weapon_choice = input(guard, "Choose your weapon.", "TAKE UP ARMS") as anything in weapons
		guard.set_blindness(0)
		switch(weapon_choice)
			if("Stunmace & Shield")
				r_hand = /obj/item/rogueweapon/mace/stunmace
				backl = /obj/item/rogueweapon/shield/iron
			if("Maul - 14STR Minimum")
				r_hand = /obj/item/rogueweapon/mace/maul
				backl = /obj/item/rogueweapon/scabbard/gwstrap
				guard.change_stat(STATKEY_STR, 1) /// so even without a strength-specific statpack, you can at least use the weapon. With one, it allows great maul just like on city guard.
				guard.change_stat(STATKEY_SPD, -1)
				guard.change_stat(STATKEY_INT, -1)

	backpack_contents = list(
		/obj/item/rogueweapon/huntingknife/idagger/steel/special = 1,
		/obj/item/rope/chain = 1,
		/obj/item/storage/keyring/guardcastle = 1,
		/obj/item/rogueweapon/scabbard/sheath = 1,
		/obj/item/reagent_containers/glass/bottle/rogue/healthpot = 1,
		)

	add_verb(guard, /mob/proc/haltyell)

	if(guard.mind)
		var/armors = list(
			"Brigandine"		= /obj/item/clothing/suit/roguetown/armor/brigandine/retinue,
			"Steel Cuirass"		= /obj/item/clothing/suit/roguetown/armor/plate/half,
			"Scalemail"			= /obj/item/clothing/suit/roguetown/armor/plate/scale,
		)
		var/armor_choice = input(guard, "Choose your armor.", "TAKE UP ARMOR") as anything in armors
		armor = armors[armor_choice]

		var/helmets = list(
		"Simple Helmet" 	= /obj/item/clothing/head/roguetown/helmet,
		"Kettle Helmet" 	= /obj/item/clothing/head/roguetown/helmet/kettle,
		"Bascinet Helmet"		= /obj/item/clothing/head/roguetown/helmet/bascinet,
		"Sallet Helmet"		= /obj/item/clothing/head/roguetown/helmet/sallet,
		"Winged Helmet" 	= /obj/item/clothing/head/roguetown/helmet/winged,
		"Horned Helmet" 	= /obj/item/clothing/head/roguetown/helmet/horned,
		"Skull Cap"			= /obj/item/clothing/head/roguetown/helmet/skullcap,
		"Iron Aventailed Bascinet" = /obj/item/clothing/head/roguetown/helmet/bascinet/iron/aventail,
		"None"
		)
		var/helmchoice = input(guard, "Choose your Helm.", "TAKE UP HELMS") as anything in helmets
		if(helmchoice != "None")
			head = helmets[helmchoice]
