/datum/job/roguetown/guardsman
	title = "City Guard"
	flag = GUARDSMAN
	department_flag = GARRISON
	faction = "Station"
	total_positions = 4
	spawn_positions = 4
	selection_color = JCOLOR_SOLDIER
	allowed_sexes = list(MALE, FEMALE)
	allowed_races = ACCEPTED_RACES
	allowed_ages = list(AGE_ADULT, AGE_MIDDLEAGED, AGE_OLD)
	job_traits = list(TRAIT_GUARDSMAN, TRAIT_STEELHEARTED, TRAIT_CITY_WATCH)
	tutorial = "Responsible for the safety of the city and the enforcement of the law, \
	you patrol the city streets, on the look out for crime and disorder. \
	Armed with chains and a trusty beating stick, you are charged with catching \
	thieves, vagrants and troublemakers, confiscating illicit goods, and administering swift and orderly justice.\
	Obey your Watch Captain's orders, and enforce the Marshal's laws"
	display_order = JDO_TOWNGUARD
	whitelist_req = TRUE

	outfit = /datum/outfit/job/roguetown/guardsman
	advclass_cat_rolls = list(CTAG_WATCH = 20)

	give_bank_account = 20
	min_pq = 2
	max_pq = null
	round_contrib_points = 2
	social_rank = SOCIAL_RANK_YEOMAN

	cmode_music = 'sound/music/combat_citywatch.ogg'

/datum/outfit/job/roguetown/guardsman
	job_bitflag = BITFLAG_GARRISON

/datum/job/roguetown/guardsman/after_spawn(mob/living/L, mob/M, latejoin = TRUE)
	. = ..()
	if(ishuman(L))
		var/mob/living/carbon/human/H = L
		if(istype(H.wear_armor, /obj/item/clothing/suit/roguetown/armor/plate/citywatch))
			var/obj/item/clothing/S = H.wear_armor
			var/index = findtext(H.real_name, " ")
			if(index)
				index = copytext(H.real_name, 1,index)
			if(!index)
				index = H.real_name
			S.name = "citywatch armor ([index])"

/datum/outfit/job/roguetown/guardsman
	neck = /obj/item/clothing/neck/roguetown/gorget
	pants = /obj/item/clothing/under/roguetown/chainlegs/iron
	armor = /obj/item/clothing/suit/roguetown/armor/plate/citywatch
	head = /obj/item/clothing/head/roguetown/helmet/citywatch
	shirt = /obj/item/clothing/suit/roguetown/armor/gambeson
	gloves = /obj/item/clothing/gloves/roguetown/chain/iron
	shoes = /obj/item/clothing/shoes/roguetown/boots/leather/reinforced
	belt = /obj/item/storage/belt/rogue/leather/black
	wrists = /obj/item/clothing/wrists/roguetown/bracers/iron
	beltr = /obj/item/rogueweapon/mace/stunmace
	belt = /obj/item/storage/belt/rogue/leather
	backr = /obj/item/storage/backpack/rogue/satchel
	id = /obj/item/scomstone/bad/garrison

/datum/advclass/guardsman/cityguard
	name = "City Guard"
	tutorial = "Responsible for the safety of the city and the enforcement of the law, \
	you patrol the city streets, on the look out for crime and disorder. \
	Armed with chains and a trusty beating stick, you are charged with catching \
	thieves, vagrants and troublemakers, confiscating illicit goods, and administering swift and orderly justice.\
	While you may be called upon as members of the garrison by the Marshal and Crown, your true loyalty resides with the Watch Captain and the city."
	outfit = /datum/outfit/job/roguetown/guardsman/cityguard

	category_tags = list(CTAG_WATCH)
	traits_applied = list(TRAIT_MEDIUMARMOR, TRAIT_KNOWN_FACES)
	subclass_stats = list(
		STATKEY_STR = 2,
		STATKEY_CON = 1,
		STATKEY_WIL = 1,
		STATKEY_PER = 1,//on the lookout for perps
	)
	subclass_skills = list(
		/datum/skill/combat/maces = 3,//They're serviceable with all weapons but I really don't want them to get expert outside of the weapons that fit them - blunt weapons are the role's identity. It's not their job to kill people.
		/datum/skill/combat/swords = 3,
		/datum/skill/combat/polearms = 3,
		/datum/skill/combat/axes = 3,
		/datum/skill/combat/whipsflails = 3,
		/datum/skill/combat/wrestling = SKILL_LEVEL_APPRENTICE,//Expert in town, from the watch bonus.
		/datum/skill/combat/unarmed = 3,
		/datum/skill/combat/knives = 3,
		/datum/skill/combat/shields = 3,
		/datum/skill/combat/crossbows = 2,
		/datum/skill/combat/bows = 2,
		/datum/skill/combat/slings = 2,
		/datum/skill/misc/climbing = 3,
		/datum/skill/misc/swimming = 2,//moating practice
		/datum/skill/misc/sneaking = 2,
		/datum/skill/misc/reading = 1,
		/datum/skill/misc/medicine = 1,
		/datum/skill/misc/athletics = 4,//Chasin' suspects
		/datum/skill/misc/tracking = 3,//Looking for Clues
	)
	extra_context = "This subclass recognizes people with a bounty on their head."

/datum/outfit/job/roguetown/guardsman/cityguard/pre_equip(mob/living/carbon/human/guard)
	..()
	guard.adjust_blindness(-3)
	beltl = /obj/item/watch_horn
	if(guard.mind)
		var/weapons = list("Mace & Shield","Lucerne", "Quarterstaff", "Crossbow - +1 PER, -1 CON")
		var/weapon_choice = input(guard, "Choose your weapon.", "TAKE UP ARMS") as anything in weapons
		guard.set_blindness(0)
		switch(weapon_choice)
			if("Mace & Shield")
				r_hand = /obj/item/rogueweapon/mace
				backl = /obj/item/rogueweapon/shield/iron
				guard.adjust_skillrank_up_to(/datum/skill/combat/maces, 4, TRUE)
			if("Lucerne")
				r_hand = /obj/item/rogueweapon/eaglebeak/lucerne
				backl = /obj/item/rogueweapon/scabbard/gwstrap
				guard.adjust_skillrank_up_to(/datum/skill/combat/polearms, 4, TRUE)
			if("Quarterstaff")
				r_hand = /obj/item/rogueweapon/woodstaff/quarterstaff/iron
				backl = /obj/item/rogueweapon/scabbard/gwstrap
				guard.adjust_skillrank_up_to(/datum/skill/combat/staves, 4, TRUE)
			if("Crossbow - +1 PER, -1 CON")
				r_hand = /obj/item/gun/ballistic/revolver/grenadelauncher/crossbow
				backl = /obj/item/quiver/heavybluntbolts
				guard.adjust_skillrank_up_to(/datum/skill/combat/crossbows, 4, TRUE)
				guard.change_stat(STATKEY_PER, 1)
				guard.change_stat(STATKEY_CON, -1)

		backpack_contents = list(
			/obj/item/rogueweapon/huntingknife/idagger/steel = 1,
			/obj/item/rope/chain = 1,
			/obj/item/storage/keyring/guardcastle = 1,
			/obj/item/rogueweapon/scabbard/sheath = 1,
			)

	add_verb(guard, /mob/proc/haltyell)
	guard.add_watch_verbs()

//The Watch's grabber. Nets, chains and fists, no real weapon past the stunmace.
//Slow, so the nets are there to even the odds.
/datum/advclass/guardsman/catchpole
	name = "Catchpole"
	tutorial = "Not quite the professional. Not quite the soldier. The Watch hands you a net, a chain and a name, and you drag back whoever it belongs to. \
	You were never asked to win a battle, only to make sure nobody walks away from one owing the city."
	outfit = /datum/outfit/job/roguetown/guardsman/catchpole

	category_tags = list(CTAG_WATCH)
	traits_applied = list(TRAIT_MEDIUMARMOR)
	subclass_stats = list(
		STATKEY_CON = 3,//+1 from watch bonus, so +4 in town.
		STATKEY_STR = 2,
		STATKEY_WIL = 2,//+2 from watch bonus, so +4 in town.
		STATKEY_INT = -2,
		STATKEY_SPD = -2,//+2 from watch bonus, so 0 in town.
	)
	subclass_skills = list(//You get no reading, m'lord. Go smack a dummy with a book, if you don't like soul.
		/datum/skill/combat/maces = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/wrestling = SKILL_LEVEL_APPRENTICE,//Expert in town, from the watch bonus.
		/datum/skill/combat/unarmed = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/knives = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/shields = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/climbing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/sneaking = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/swimming = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/tracking = SKILL_LEVEL_JOURNEYMAN,
	)
	extra_context = "This subclass carries nets for catching people, and has no weapon besides its stunmace and a dagger."

/datum/outfit/job/roguetown/guardsman/catchpole/pre_equip(mob/living/carbon/human/guard)
	..()
	beltl = /obj/item/net
	backl = /obj/item/rogueweapon/shield/iron
	backpack_contents = list(
		/obj/item/rogueweapon/huntingknife/idagger/steel = 1,
		/obj/item/rope/chain = 1,
		/obj/item/net = 1,
		/obj/item/watch_horn = 1,
		/obj/item/storage/keyring/guardcastle = 1,
		/obj/item/rogueweapon/scabbard/sheath = 1,
		)
	add_verb(guard, /mob/proc/haltyell)
	guard.add_watch_verbs()

//The Watch's investigator. Finds out who did it, leaves the fighting to the others.
/datum/advclass/guardsman/thief_taker
	name = "Thief-Taker"
	tutorial = "Any brute can swing a cudgel. The Watch keeps you for what comes before that: the picked lock, the cold body, the print left on a cup. \
	Find out whose hand it was, write it in your casebook, and let the Catchpole do the running."
	outfit = /datum/outfit/job/roguetown/guardsman/thief_taker

	category_tags = list(CTAG_WATCH)
	traits_applied = list(TRAIT_THIEF_TAKER, TRAIT_PERFECT_TRACKER, TRAIT_SLEUTH)
	subclass_stats = list(
		STATKEY_PER = 2,
		STATKEY_INT = 2,
		STATKEY_SPD = 1,
	)
	subclass_skills = list(
		/datum/skill/misc/tracking = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/lockpicking = SKILL_LEVEL_JOURNEYMAN,//To know a picked lock, you have to pick a few.
		/datum/skill/misc/sneaking = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/reading = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/athletics = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/climbing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/medicine = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/maces = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/knives = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/wrestling = SKILL_LEVEL_APPRENTICE,//Expert in town, from the watch bonus.
		/datum/skill/combat/unarmed = SKILL_LEVEL_APPRENTICE,
	)
	maximum_possible_slots = 1
	extra_context = "This subclass studies scenes with a magnifying glass and matches prints with a casebook. Gloves hide prints."

/datum/outfit/job/roguetown/guardsman/thief_taker/pre_equip(mob/living/carbon/human/guard)
	..()
	head = /obj/item/clothing/head/roguetown/brimmed
	cloak = /obj/item/clothing/suit/roguetown/armor/longcoat/brown
	armor = /obj/item/clothing/suit/roguetown/armor/leather
	pants = /obj/item/clothing/under/roguetown/heavy_leather_pants
	wrists = /obj/item/clothing/wrists/roguetown/bracers/leather
	gloves = /obj/item/clothing/gloves/roguetown/angle
	beltl = /obj/item/casebook
	r_hand = /obj/item/magnifying_glass
	backpack_contents = list(
		/obj/item/rogueweapon/huntingknife/idagger/steel = 1,
		/obj/item/rope/chain = 1,
		/obj/item/lockpickring/mundane = 1,
		/obj/item/watch_horn = 1,
		/obj/item/storage/keyring/guardcastle = 1,
		/obj/item/rogueweapon/scabbard/sheath = 1,
		)
	add_verb(guard, /mob/proc/haltyell)
	guard.add_watch_verbs()
