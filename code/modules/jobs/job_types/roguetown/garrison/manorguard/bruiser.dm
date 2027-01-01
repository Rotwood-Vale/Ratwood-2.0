//Grappler. Slow, strong and hard to put down.
//Takes over from the Catchpole, who went to the City Watch.
/datum/advclass/manorguard/bruiser
	name = "Bruiser"
	tutorial = "Every line needs someone to break the other one. You were never quick, and nobody asks you to be clever. \
	You are here to knock them down with a maul, and to hold them there with your hands if that isn't enough."
	outfit = /datum/outfit/job/roguetown/manorguard/bruiser

	category_tags = list(CTAG_MENATARMS)
	traits_applied = list(TRAIT_MEDIUMARMOR)
	subclass_stats = list(
		STATKEY_CON = 3,//+1 from guard bonus, so +4 in town.
		STATKEY_STR = 2,
		STATKEY_WIL = 2,//+1 from guard bonus, so +3 in town.
		STATKEY_INT = -2,
		STATKEY_SPD = -2,//+1 from guard bonus, so -1 in town.
	)
	subclass_skills = list(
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
	extra_context = "This subclass is an expert wrestler. The maul cannot be used properly below 14 STR."

/datum/outfit/job/roguetown/manorguard/bruiser/pre_equip(mob/living/carbon/human/guard)
	..()

	shirt = /obj/item/clothing/suit/roguetown/armor/gambeson
	neck = /obj/item/clothing/neck/roguetown/chaincoif/iron
	gloves = /obj/item/clothing/gloves/roguetown/plate/iron
	wrists = /obj/item/clothing/wrists/roguetown/bracers
	pants = /obj/item/clothing/under/roguetown/chainlegs/hose/dyeable/ducal
	beltl = /obj/item/rogueweapon/mace/cudgel
	guard.adjust_blindness(-3)
	if(guard.mind)
		var/weapons = list("Maul - +1 STR, -1 SPD/INT, 14 STR Minimum","Warhammer & Shield")
		var/weapon_choice = input(guard, "Choose your weapon.", "TAKE UP ARMS") as anything in weapons
		guard.set_blindness(0)
		switch(weapon_choice)
			if("Warhammer & Shield")
				beltr = /obj/item/rogueweapon/mace/warhammer
				backl = /obj/item/rogueweapon/shield/iron
			if("Maul - +1 STR, -1 SPD/INT, 14 STR Minimum")
				r_hand = /obj/item/rogueweapon/mace/maul
				backl = /obj/item/rogueweapon/scabbard/gwstrap
				guard.change_stat(STATKEY_STR, 1) //10 base + 3, so a stat pack or race has to cover the last point
				guard.change_stat(STATKEY_SPD, -1)
				guard.change_stat(STATKEY_INT, -1)

	backpack_contents = list(
		/obj/item/rogueweapon/huntingknife/idagger/steel/special = 1,
		/obj/item/rope/chain = 1,
		/obj/item/net = 1,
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
