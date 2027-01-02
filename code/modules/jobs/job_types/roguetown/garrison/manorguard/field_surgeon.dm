//Frontline medic. Patches people up so the line holds.
//No STR and light armour in exchange. Expert only in the weapon they pick.
//Chirurgeon's Mate trait stops them reviving the dead. They keep people alive until a real healer can take over.
/datum/advclass/manorguard/field_surgeon
	name = "Field Surgeon"
	tutorial = "You've sewn shut more men than you've cut down. When the line buckles, you're the one dragging them back to it. \
	You keep the wounded breathing, but the dead are beyond you. Leave those to the keep's physicians."
	outfit = /datum/outfit/job/roguetown/manorguard/field_surgeon
	category_tags = list(CTAG_MENATARMS)
	traits_applied = list(TRAIT_MEDIUMARMOR, TRAIT_EMPATH, TRAIT_NOSTINK, TRAIT_MEDICINE_EXPERT, TRAIT_CHIRURGEONS_MATE)
	subclass_stats = list(
		STATKEY_WIL = 2,
		STATKEY_CON = 1,
		STATKEY_PER = 1,
		STATKEY_INT = 1,
	)
	subclass_skills = list(
		/datum/skill/misc/medicine = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/wrestling = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/athletics = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/maces = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/swords = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/knives = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/shields = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/unarmed = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/climbing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/reading = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/riding = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/tracking = SKILL_LEVEL_NOVICE,
	)
	maximum_possible_slots = 1
	extra_context = "This subclass cannot revive the dead, but bandages twice as fast and stops more bleeding. They become an expert in the weapon they choose."

/datum/outfit/job/roguetown/manorguard/field_surgeon/pre_equip(mob/living/carbon/human/guard)
	..()
	armor = /obj/item/clothing/suit/roguetown/armor/brigandine/light/retinue
	shirt = /obj/item/clothing/suit/roguetown/armor/gambeson
	neck = /obj/item/clothing/neck/roguetown/gorget
	gloves = /obj/item/clothing/gloves/roguetown/angle
	pants = /obj/item/clothing/under/roguetown/chainlegs/hose/dyeable/ducal
	wrists = /obj/item/clothing/wrists/roguetown/bracers
	beltl = /obj/item/storage/belt/rogue/surgery_bag/full
	backl = /obj/item/rogueweapon/shield/iron
	backpack_contents = list(
		/obj/item/rogueweapon/huntingknife/idagger/steel/special = 1,
		/obj/item/rogueweapon/scabbard/sheath = 1,
		/obj/item/storage/keyring/guardcastle = 1,
		/obj/item/reagent_containers/glass/bottle/rogue/healthpot = 2,
		)
	add_verb(guard, /mob/proc/haltyell)
	guard.adjust_blindness(-3)
	if(guard.mind)
		guard.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/diagnose/secular)

		var/weapons = list("Mace & Shield","Arming Sword & Shield")
		var/weapon_choice = input(guard, "Choose your weapon.", "TAKE UP ARMS") as anything in weapons
		guard.set_blindness(0)
		switch(weapon_choice)
			if("Mace & Shield")
				beltr = /obj/item/rogueweapon/mace
				guard.adjust_skillrank_up_to(/datum/skill/combat/maces, SKILL_LEVEL_EXPERT, TRUE)
			if("Arming Sword & Shield")
				beltr = /obj/item/rogueweapon/scabbard/sword
				r_hand = /obj/item/rogueweapon/sword
				guard.adjust_skillrank_up_to(/datum/skill/combat/swords, SKILL_LEVEL_EXPERT, TRUE)

		var/helmets = list(
		"Simple Helmet" 	= /obj/item/clothing/head/roguetown/helmet,
		"Kettle Helmet" 	= /obj/item/clothing/head/roguetown/helmet/kettle,
		"Bascinet Helmet"		= /obj/item/clothing/head/roguetown/helmet/bascinet,
		"Sallet Helmet"		= /obj/item/clothing/head/roguetown/helmet/sallet,
		"Winged Helmet" 	= /obj/item/clothing/head/roguetown/helmet/winged,
		"Skull Cap"			= /obj/item/clothing/head/roguetown/helmet/skullcap,
		"Iron Aventailed Bascinet" = /obj/item/clothing/head/roguetown/helmet/bascinet/iron/aventail,
		"None"
		)
		var/helmchoice = input(guard, "Choose your Helm.", "TAKE UP HELMS") as anything in helmets
		if(helmchoice != "None")
			head = helmets[helmchoice]
