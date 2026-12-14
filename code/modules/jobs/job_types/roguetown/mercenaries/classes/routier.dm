/datum/advclass/mercenary/routier
	name = "Otavan Routiers"
	tutorial = "The Routiers are a formidable Otavan mercenary band, a brotherhood of knights from noble families serving lords who seek to profit in peacetime. The Otavan nobility at large and even some of the clergy eagerly awaits to hear about your feats, they expect you to ENDURE, to be the champion of their faith and represent the true values of nobility, will you?"
	allowed_sexes = list(MALE, FEMALE)
	allowed_races = NON_DWARVEN_RACE_TYPES
	outfit = /datum/outfit/job/roguetown/mercenary/routier
	subclass_languages = list(/datum/language/otavan)
	class_select_category = CLASS_CAT_OTAVA
	category_tags = list(CTAG_MERCENARY)
	traits_applied = list(TRAIT_NOBLE, TRAIT_EQUESTRIAN)
	cmode_music = 'sound/music/combat_routier.ogg'
	subclass_stats = list(
		STATKEY_CON = 4,
		STATKEY_WIL = 2,
		STATKEY_STR = 2,
		STATKEY_PER = 1,
		STATKEY_SPD = -1
	)
	subclass_skills = list(
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/sneaking = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/maces = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/crossbows = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/wrestling = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/unarmed = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/swords = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/shields = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/polearms = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/whipsflails = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/knives = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/reading = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/riding = SKILL_LEVEL_JOURNEYMAN,
	)
	subclass_stashed_items = list("Caparison (Saiga)" = /obj/item/caparison, "Caparison (Fogbeast)" = /obj/item/caparison/fogbeast)
	extra_context = "All archetypes except the Arbalester receive Plate Training. This subclass receives a caparison in its stash; use the Saiga or Fogbeast version depending on your mount."

/datum/advclass/mercenary/routier/check_requirements(mob/living/carbon/human/H)
	if(!istype(H.client?.prefs?.origin, /datum/origin/otava))
		return FALSE
	return ..()

/datum/outfit/job/roguetown/mercenary/routier/pre_equip(mob/living/carbon/human/H)
	..()

	// CLASS ARCHETYPES
	H.adjust_blindness(-3)
	backl = /obj/item/rogueweapon/shield/tower/metal
	wrists = /obj/item/clothing/wrists/roguetown/bracers
	belt = /obj/item/storage/belt/rogue/leather
	neck = /obj/item/clothing/neck/roguetown/fencerguard
	shirt = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy/otavan
	head = /obj/item/clothing/head/roguetown/helmet/otavan
	armor = /obj/item/clothing/suit/roguetown/armor/plate/otavan
	pants = /obj/item/clothing/under/roguetown/heavy_leather_pants/otavan
	shoes = /obj/item/clothing/shoes/roguetown/boots/otavan
	gloves = /obj/item/clothing/gloves/roguetown/otavan
	backr = /obj/item/storage/backpack/rogue/satchel/black
	backpack_contents = list(
		/obj/item/roguekey/mercenary = 1,
		/obj/item/flashlight/flare/torch = 1,
		/obj/item/rogueweapon/huntingknife = 1,
		/obj/item/rogueweapon/scabbard/sheath/noble = 1,
		/obj/item/storage/belt/rogue/pouch/coins/poor = 1
	)
	var/classes = list("Swordsman","Macebearer","Flailman", "Lancer", "Arbalester", "Fencer")
	if(H.mind)
		var/classchoice = input(H, "Choose your archetypes", "Available archetypes") as anything in classes
		H.set_blindness(0)
		to_chat(H, span_warning("You are a Knight of Otava, well experienced in the use of your chosen arms."))
		switch(classchoice)
			if("Fencer")
				H.adjust_skillrank_up_to(/datum/skill/combat/swords, 4, TRUE)
				backl = /obj/item/rogueweapon/scabbard/gwstrap
				l_hand = /obj/item/rogueweapon/estoc
			if("Swordsman")
				H.adjust_skillrank_up_to(/datum/skill/combat/swords, 4, TRUE)
				beltl = /obj/item/rogueweapon/scabbard/sword/noble
				l_hand = /obj/item/rogueweapon/sword/short/falchion
			if("Macebearer")
				H.adjust_skillrank_up_to(/datum/skill/combat/maces, 4, TRUE)
				beltl = /obj/item/rogueweapon/mace/steel/morningstar
			if("Flailman")
				H.adjust_skillrank_up_to(/datum/skill/combat/whipsflails, 4, TRUE)
				beltl = /obj/item/rogueweapon/flail/sflail
			if("Lancer")
				H.adjust_skillrank_up_to(/datum/skill/combat/polearms, 4, TRUE)
				H.adjust_skillrank_up_to(/datum/skill/combat/swords, 3, TRUE)
				l_hand = /obj/item/rogueweapon/sword/short
				beltl = /obj/item/rogueweapon/scabbard/sword/noble
				r_hand = /obj/item/rogueweapon/spear/lance
			if("Arbalester")
				H.adjust_skillrank_up_to(/datum/skill/combat/crossbows, 4, TRUE)
				H.adjust_skillrank_up_to(/datum/skill/combat/swords, 4, TRUE)
				H.change_stat(STATKEY_STR, -1)
				H.change_stat(STATKEY_PER, 2)
				backl = /obj/item/gun/ballistic/revolver/grenadelauncher/crossbow
				beltr = /obj/item/quiver/bolts
				beltl = /obj/item/rogueweapon/scabbard/sword/noble
				l_hand = /obj/item/rogueweapon/sword/short/falchion
				var/armor_options = list("Light Brigandine", "Studded Leather Vest")
				var/armor_choice = input(H, "Choose your armor.", "DRESS UP") as anything in armor_options
				switch(armor_choice)
					if("Light Brigandine")
						armor = /obj/item/clothing/suit/roguetown/armor/brigandine/light
					if("Studded Leather Vest")
						armor = /obj/item/clothing/suit/roguetown/armor/leather/studded
		if(classchoice != "Arbalester" && !(TRAIT_HEAVYARMOR in H.dna.species.banned_traits))
			ADD_TRAIT(H, TRAIT_HEAVYARMOR, ADVENTURER_TRAIT)
		H.AddSpell(new /obj/effect/proc_holder/spell/self/choose_riding_virtue_mount)
	H.merctype = 10
