/datum/job/roguetown/baron_retainer
	title = "Retainer"
	flag = RETAINER
	department_flag = GARRISON
	faction = "Station"
	total_positions = 1
	spawn_positions = 1
	selection_color = JCOLOR_SOLDIER
	allowed_sexes = list(MALE, FEMALE)
	allowed_races = ACCEPTED_RACES
	allowed_ages = list(AGE_ADULT, AGE_MIDDLEAGED, AGE_OLD)
	always_show_on_latechoices = TRUE
	tutorial = "You hold the trust and responsibility of being the baron's closest confidant. You are tasked with protecting the baron and advising him on any matter he deems necessary. You enjoy the benefits of living in relative luxury and the status that comes with your position, although the higher nobility of the keep look down on you as a minor functionary."
	display_order = JDO_RETAINER
	whitelist_req = FALSE
	outfit = /datum/outfit/job/roguetown/baron_retainer
	advclass_cat_rolls = list(CTAG_RETAINER = 20)
	give_bank_account = 30
	min_pq = 5
	max_pq = null
	round_contrib_points = 3
	cmode_music = 'sound/music/combat_ManAtArms.ogg'
	social_rank = SOCIAL_RANK_YEOMAN
	job_subclasses = list(/datum/advclass/baron_retainer/henchman, /datum/advclass/baron_retainer/duelist, /datum/advclass/baron_retainer/greyleaf)

/datum/outfit/job/roguetown/baron_retainer
	job_bitflag = BITFLAG_GARRISON
	belt = /obj/item/storage/belt/rogue/leather/black
	backr = /obj/item/storage/backpack/rogue/satchel
	id = /obj/item/scomstone/bad/garrison

/datum/advclass/baron_retainer/henchman
	name = "Henchman"
	tutorial = "A brute to back up the baron whenever needed, actions speak louder than words and you are the embodiment of this saying."
	outfit = /datum/outfit/job/roguetown/baron_retainer/henchman
	category_tags = list(CTAG_RETAINER)
	traits_applied = list(TRAIT_HEAVYARMOR, TRAIT_STEELHEARTED)
	subclass_stats = list(STATKEY_STR = 2, STATKEY_CON = 2, STATKEY_WIL = 3, STATKEY_PER = 2)
	subclass_skills = list(
		/datum/skill/combat/polearms = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/maces = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/swords = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/whipsflails = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/shields = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/wrestling = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/unarmed = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/knives = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/climbing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/reading = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/cooking = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/sewing = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/armorsmithing = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/weaponsmithing = SKILL_LEVEL_NOVICE,
	)

/datum/outfit/job/roguetown/baron_retainer/henchman
	has_loadout = TRUE

/datum/outfit/job/roguetown/baron_retainer/henchman/pre_equip(mob/living/carbon/human/H)
	..()
	pants = /obj/item/clothing/under/roguetown/chainlegs/hose/dyeable/barony
	shirt = /obj/item/clothing/suit/roguetown/armor/chainmail/hauberk
	cloak = /obj/item/clothing/cloak/tabard/retinue/baronycloak
	shoes = /obj/item/clothing/shoes/roguetown/boots/armor
	neck = /obj/item/clothing/neck/roguetown/bevor
	head = /obj/item/clothing/head/roguetown/helmet/bascinet/etruscan
	armor = /obj/item/clothing/suit/roguetown/armor/brigandine/heavy/henry/retinue //Come on, KCD is Retainer: The Game. 
	wrists = /obj/item/clothing/wrists/roguetown/bracers
	gloves = /obj/item/clothing/gloves/roguetown/angle
	backpack_contents = list(/obj/item/roguekey/baron = 1, /obj/item/storage/keyring/baronretainer = 1, /obj/item/flashlight/flare/torch/lantern = 1, /obj/item/reagent_containers/glass/bottle/rogue/healthpot = 1,)
	add_verb(H, list(/mob/proc/haltyell))

/datum/outfit/job/roguetown/baron_retainer/henchman/post_equip(mob/living/carbon/human/H)
	. = ..()
	var/obj/item/rogueweapon/scabbard/sheath/sheath = new(H)
	sheath.insert_weapon(new /obj/item/rogueweapon/huntingknife/idagger/steel(H))
	if(!H.backr || !SEND_SIGNAL(H.backr, COMSIG_TRY_STORAGE_INSERT, sheath, null, TRUE, TRUE))
		H.put_in_hands(sheath)

/datum/outfit/job/roguetown/baron_retainer/henchman/choose_loadout(mob/living/carbon/human/H)
	. = ..()
	var/weapon_options = list(
		"Polearm"			= /obj/item/rogueweapon/halberd,
		"Poleaxe"			= /obj/item/rogueweapon/greataxe/poleaxe,
		"Bludgeon"			= /obj/item/rogueweapon/mace/maul,
		"Grand Mace"		= /obj/item/rogueweapon/mace/goden/steel,
		"Sword & Shield"	= /obj/item/rogueweapon/sword,
		"Flail & Shield"	= /obj/item/rogueweapon/flail/sflail,
		"Greatsword"		= /obj/item/rogueweapon/greatsword/grenz,
		)
	if(H.mind)
		var/weapon_choice = input(H, "Choose your weapon.", "TAKE UP ARMS") as anything in weapon_options
		var/weapon_choice_path = weapon_options[weapon_choice]
		switch(weapon_choice)
			if("Sword & Shield")
				H.adjust_skillrank_up_to(/datum/skill/combat/swords, SKILL_LEVEL_EXPERT, TRUE)
				var/obj/item/rogueweapon/scabbard/scabbard = new(H)
				scabbard.insert_weapon(new weapon_choice_path(H))
				H.equip_to_slot_or_del(scabbard, SLOT_BELT_L, TRUE)
				H.equip_to_slot_or_del(new /obj/item/rogueweapon/shield/iron(H), SLOT_BACK_L, TRUE)
				return
			if("Flail & Shield")
				H.adjust_skillrank_up_to(/datum/skill/combat/whipsflails, SKILL_LEVEL_EXPERT, TRUE)
				H.equip_to_slot_or_del(new weapon_choice_path(H), SLOT_BELT_L, TRUE)
				H.equip_to_slot_or_del(new /obj/item/rogueweapon/shield/iron(H), SLOT_BACK_L, TRUE)
				return
			if("Polearm")
				H.adjust_skillrank_up_to(/datum/skill/combat/polearms, SKILL_LEVEL_EXPERT, TRUE)
			if("Poleaxe")
				H.adjust_skillrank_up_to(/datum/skill/combat/axes, SKILL_LEVEL_EXPERT, TRUE)
			if("Bludgeon")
				H.adjust_skillrank_up_to(/datum/skill/combat/maces, SKILL_LEVEL_EXPERT, TRUE)
			if("Grand Mace")
				H.adjust_skillrank_up_to(/datum/skill/combat/maces, SKILL_LEVEL_EXPERT, TRUE)
			if("Greatsword")
				H.adjust_skillrank_up_to(/datum/skill/combat/swords, SKILL_LEVEL_EXPERT, TRUE)
		var/obj/item/rogueweapon/scabbard/gwstrap/strap = new(H)
		strap.insert_weapon(new weapon_choice_path(H))
		H.equip_to_slot_or_del(strap, SLOT_BACK_L, TRUE)

/datum/advclass/baron_retainer/duelist
	name = "Retired Duelist"
	tutorial = "You flicked, you feinted, you pirouetted and striked - a mastery of the blade at a sword's edge. But the age of firearms came, and a crippling musket round to the knee ended your career. The Baron offered you a place in his service - perhaps, in due time, you can relive your glory daes."
	outfit = /datum/outfit/job/roguetown/baron_retainer/duelist
	category_tags = list(CTAG_RETAINER)
	traits_applied = list(TRAIT_DECEIVING_MEEKNESS, TRAIT_COMBAT_AWARE, TRAIT_INTELLECTUAL, TRAIT_STEELHEARTED) //That musket round really did a number on your dodging reflexes, but you can still strike true with the blade.
	subclass_stats = list(STATKEY_INT = 2, STATKEY_PER = 2, STATKEY_SPD = 3, STATKEY_WIL = 2, STATKEY_CON = -1) //4 speed was the most ridiculous thing anyone's ever added
	subclass_skills = list(
		/datum/skill/combat/swords = SKILL_LEVEL_EXPERT, //So-called "Grapplebait" by my peer group session. Ok bro
		/datum/skill/combat/knives = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/wrestling = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/athletics = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/climbing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/reading = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/medicine = SKILL_LEVEL_NOVICE,
		/datum/skill/combat/unarmed = SKILL_LEVEL_APPRENTICE,
	)

/datum/outfit/job/roguetown/baron_retainer/duelist
	has_loadout = TRUE

/datum/outfit/job/roguetown/baron_retainer/duelist/pre_equip(mob/living/carbon/human/H)
	..()
	armor = /obj/item/clothing/suit/roguetown/armor/plate/half/fencer
	shirt = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy/otavan
	pants = /obj/item/clothing/under/roguetown/heavy_leather_pants/otavan/generic
	shoes = /obj/item/clothing/shoes/roguetown/boots/maille
	wrists = /obj/item/clothing/wrists/roguetown/bracers/jackchain
	gloves = /obj/item/clothing/gloves/roguetown/plate
	neck = /obj/item/clothing/neck/roguetown/gorget/steel
	var/obj/item/rogueweapon/scabbard/sheath/noble/sheath = new(H)
	sheath.insert_weapon(new /obj/item/rogueweapon/huntingknife/idagger/steel/rondel(H)) //ANTI-GRAPPLER DAGGER, ACTIVATE!!
	H.equip_to_slot_or_del(sheath, SLOT_BELT_R, TRUE)
	backpack_contents = list(/obj/item/roguekey/baron = 1, /obj/item/storage/keyring/baronretainer = 1, /obj/item/flashlight/flare/torch/lantern = 1)

/datum/outfit/job/roguetown/baron_retainer/duelist/choose_loadout(mob/living/carbon/human/H)
	. = ..()
	var/weapon_options = list(
		"La Bête (Executioner)"				= /obj/item/rogueweapon/sword/long/exe,
		"The Ferentian (Longsword)"			= /obj/item/rogueweapon/sword/long,
		"El Zorro (Rapier)"					= /obj/item/rogueweapon/sword/rapier/vaquero,
		"AAVNIK (Shishka Sabre)"			= /obj/item/rogueweapon/sword/sabre/steppesman,
		"Mubarizun (Shalal)"				= /obj/item/rogueweapon/sword/long/marlin,
		"Der Schwertkämpfer (Kriegsmesser)"	= /obj/item/rogueweapon/sword/long/kriegmesser,
		"The Vagabond (Hwando)"				= /obj/item/rogueweapon/sword/sabre/mulyeog,
		"The Wayfarer (Nodachi)"			= /obj/item/rogueweapon/greatsword/nodachi,
		)
	if(H.mind)
		var/weapon_choice = input(H, "Choose your weapon.", "TAKE UP ARMS") as anything in weapon_options
		var/weapon_choice_path = weapon_options[weapon_choice]
		switch(weapon_choice)
			if("La Bête (Executioner)")
				H.equip_to_slot_or_del(new /obj/item/clothing/mask/rogue/sack, SLOT_WEAR_MASK, TRUE)
				H.equip_to_slot_or_del(new /obj/item/clothing/suit/roguetown/armor/longcoat, SLOT_CLOAK, TRUE)
				H.change_stat(STATKEY_STR, 2)
				H.change_stat(STATKEY_SPD, -2)
				var/obj/item/rogueweapon/scabbard/gwstrap/strap = new(H)
				strap.insert_weapon(new weapon_choice_path(H))
				H.equip_to_slot_or_del(strap, SLOT_BACK_L, TRUE)
				return
			if("The Vagabond (Hwando)")
				H.equip_to_slot_or_del(new /obj/item/clothing/head/roguetown/mentorhat, SLOT_HEAD, TRUE)
				H.equip_to_slot_or_del(new /obj/item/clothing/cloak/eastcloak2, SLOT_CLOAK, TRUE)
				var/obj/item/rogueweapon/scabbard/sword/kazengun/kazengun_scabbard = new(H)
				kazengun_scabbard.insert_weapon(new weapon_choice_path(H))
				H.equip_to_slot_or_del(kazengun_scabbard, SLOT_BACK_L, TRUE)
				return
			if("The Wayfarer (Nodachi)")
				H.equip_to_slot_or_del(new /obj/item/clothing/head/roguetown/mentorhat, SLOT_HEAD, TRUE)
				H.equip_to_slot_or_del(new /obj/item/clothing/cloak/eastcloak2, SLOT_CLOAK, TRUE)
				var/obj/item/rogueweapon/scabbard/gwstrap/nodachi/saya = new(H)
				saya.insert_weapon(new weapon_choice_path(H))
				H.equip_to_slot_or_del(saya, SLOT_BACK_L, TRUE)
				return
			if("AAVNIK (Shishka Sabre)")
				H.equip_to_slot_or_del(new /obj/item/clothing/mask/rogue/facemask/steel/steppesman, SLOT_WEAR_MASK, TRUE)
				H.equip_to_slot_or_del(new /obj/item/clothing/head/roguetown/papakha, SLOT_HEAD, TRUE)
				H.equip_to_slot_or_del(new /obj/item/clothing/cloak/raincloak/furcloak, SLOT_CLOAK, TRUE)
				H.equip_to_slot_or_del(new /obj/item/rogueweapon/shield/buckler(H), SLOT_BACK_L, TRUE)
			if("The Ferentian (Longsword)")
				H.equip_to_slot_or_del(new /obj/item/clothing/cloak/duelistcape, SLOT_CLOAK, TRUE)
				H.equip_to_slot_or_del(new /obj/item/clothing/head/roguetown/duelisthat, SLOT_HEAD, TRUE)
			if("El Zorro (Rapier)")
				H.equip_to_slot_or_del(new /obj/item/clothing/mask/rogue/duelmask, SLOT_WEAR_MASK, TRUE)
				H.equip_to_slot_or_del(new /obj/item/clothing/cloak/duelistcape, SLOT_CLOAK, TRUE)
				H.equip_to_slot_or_del(new /obj/item/clothing/head/roguetown/duelisthat, SLOT_HEAD, TRUE)
			if("Mubarizun (Shalal)")
				H.equip_to_slot_or_del(new /obj/item/clothing/cloak/cape/red, SLOT_CLOAK, TRUE)
				H.equip_to_slot_or_del(new /obj/item/clothing/head/roguetown/roguehood/shalal/hijab/zyb, SLOT_HEAD, TRUE)
			if("Der Schwertkämpfer (Kriegsmesser)")
				H.equip_to_slot_or_del(new /obj/item/clothing/head/roguetown/caplessgrenzelhofthat, SLOT_HEAD, TRUE)
				H.equip_to_slot_or_del(new /obj/item/clothing/cloak/stabard/grenzelhoft, SLOT_CLOAK, TRUE)
		var/obj/item/rogueweapon/scabbard/sword/noble/scabbard = new(H)
		scabbard.insert_weapon(new weapon_choice_path(H))
		H.equip_to_slot_or_del(scabbard, SLOT_BELT_L, TRUE)

/datum/advclass/baron_retainer/greyleaf
	name = "Greyleaf"
	tutorial = "Honorably discharged from the warden corps, you have found new purpose in protecting the baron from the shadows and advising him on matters of Lowtown as someone who has shed blood to protect it."
	outfit = /datum/outfit/job/roguetown/baron_retainer/greyleaf
	category_tags = list(CTAG_RETAINER)
	traits_applied = list(TRAIT_MEDIUMARMOR, TRAIT_SURVIVAL_EXPERT, TRAIT_WOODWALKER, TRAIT_PERFECT_TRACKER, TRAIT_STEELHEARTED)
	subclass_stats = list(STATKEY_STR = 1, STATKEY_SPD = 3, STATKEY_PER = 4)
	subclass_skills = list(
		/datum/skill/combat/bows = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/crossbows = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/knives = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/slings = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/axes = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/sneaking = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/lockpicking = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/climbing = SKILL_LEVEL_MASTER,
		/datum/skill/misc/tracking = SKILL_LEVEL_EXPERT,
		/datum/skill/labor/lumberjacking = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/labor/butchering = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/reading = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_EXPERT,
	)

/datum/outfit/job/roguetown/baron_retainer/greyleaf
	has_loadout = TRUE

/datum/outfit/job/roguetown/baron_retainer/greyleaf/pre_equip(mob/living/carbon/human/H)
	..()
	armor = /obj/item/clothing/suit/roguetown/armor/leather/heavy/coat
	pants = /obj/item/clothing/under/roguetown/heavy_leather_pants
	wrists = /obj/item/clothing/wrists/roguetown/bracers/leather/heavy
	shoes = /obj/item/clothing/shoes/roguetown/boots/leather/reinforced
	gloves = /obj/item/clothing/gloves/roguetown/angle
	shirt = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy
	neck = /obj/item/clothing/neck/roguetown/coif/heavypadding
	var/obj/item/rogueweapon/scabbard/sheath/sheath = new(H)
	sheath.insert_weapon(new /obj/item/rogueweapon/huntingknife/idagger/warden_machete(H))
	H.equip_to_slot_or_del(sheath, SLOT_BELT_L, TRUE)
	backpack_contents = list(/obj/item/roguekey/baron = 1, /obj/item/storage/keyring/baronretainer = 1, /obj/item/flashlight/flare/torch/lantern = 1)

/datum/outfit/job/roguetown/baron_retainer/greyleaf/choose_loadout(mob/living/carbon/human/H)
	. = ..()
	var/helmet_options = list(
		"Warden Bearskull"				= /obj/item/clothing/head/roguetown/helmet/sallet/warden/bear,
		"Warden Goatskull"				= /obj/item/clothing/head/roguetown/helmet/sallet/warden/goat,
		"Warden Wolfskull"				= /obj/item/clothing/head/roguetown/helmet/sallet/warden/wolf,
		"Warden Rouskull"				= /obj/item/clothing/head/roguetown/helmet/sallet/warden/rat,
		"Studded Hood and Hound Mask"	= /obj/item/clothing/head/roguetown/helmet/leather/armorhood/advanced,
		)
	var/weapon_options = list(
		"Crossbow"			= /obj/item/gun/ballistic/revolver/grenadelauncher/crossbow,
		"Blackhorn Longbow"	= /obj/item/gun/ballistic/revolver/grenadelauncher/bow/longbow/warden,
		"Recurve Bow"		= /obj/item/gun/ballistic/revolver/grenadelauncher/bow/recurve/warden,
		"Slurbow"			= /obj/item/gun/ballistic/revolver/grenadelauncher/crossbow/slurbow,
		)
	if(H.mind)
		var/helmet_choice = input(H, "Choose your Outfit", "EQUIP THINESELF") as anything in helmet_options
		var/helmet_choice_path = helmet_options[helmet_choice]
		switch(helmet_choice)
			if("Warden Bearskull", "Warden Goatskull", "Warden Wolfskull", "Warden Rouskull")
				H.equip_to_slot_or_del(new /obj/item/clothing/head/roguetown/roguehood/warden(H), SLOT_WEAR_MASK, TRUE)
				H.equip_to_slot_or_del(new /obj/item/clothing/cloak/wardencloak(H), SLOT_CLOAK, TRUE)
			if("Studded Hood and Hound Mask")
				H.equip_to_slot_or_del(new /obj/item/clothing/mask/rogue/facemask/steel/hound(H), SLOT_WEAR_MASK, TRUE)
				H.equip_to_slot_or_del(new /obj/item/clothing/cloak/raincloak/furcloak(H), SLOT_CLOAK, TRUE)
		H.equip_to_slot_or_del(new helmet_choice_path(H), SLOT_HEAD, TRUE)

		var/weapon_choice = input(H, "Choose your weapon", "TAKE UP ARMS") as anything in weapon_options
		var/weapon_choice_path = weapon_options[weapon_choice]
		switch(weapon_choice)
			if("Crossbow")
				H.equip_to_slot_or_del(new /obj/item/quiver/bolts(H), SLOT_BELT_R, TRUE)
				H.adjust_skillrank_up_to(/datum/skill/combat/crossbows, SKILL_LEVEL_EXPERT, TRUE)
			if("Blackhorn Longbow")
				H.equip_to_slot_or_del(new /obj/item/quiver/poisonarrows(H), SLOT_BELT_R, TRUE)
				H.adjust_skillrank_up_to(/datum/skill/combat/bows, SKILL_LEVEL_EXPERT, TRUE)
			if("Recurve Bow")
				H.equip_to_slot_or_del(new /obj/item/quiver/poisonarrows(H), SLOT_BELT_R, TRUE)
				H.adjust_skillrank_up_to(/datum/skill/combat/bows, SKILL_LEVEL_EXPERT, TRUE)
			if("Slurbow")
				H.equip_to_slot_or_del(new /obj/item/quiver/bolts(H), SLOT_BELT_R, TRUE)
				H.adjust_skillrank_up_to(/datum/skill/combat/crossbows, SKILL_LEVEL_EXPERT, TRUE)
		H.equip_to_slot_or_del(new weapon_choice_path(H), SLOT_BACK_L, TRUE)
