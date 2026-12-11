/datum/job/roguetown/wardenmaster
	title = "Master Warden"
	flag = BOGMASTER
	department_flag = GARRISON
	faction = "Station"
	total_positions = 1
	spawn_positions = 1
	allowed_sexes = list(MALE, FEMALE)
	allowed_races = ACCEPTED_RACES
	allowed_ages = list(AGE_ADULT, AGE_MIDDLEAGED, AGE_OLD)//I like the idea of making it set you to middle aged, but having the requirement removes it from the latejoin menu which I think is bad for visibility
	tutorial = "You are the most experienced of the Wardens, the elite rangers that patrol, scout and fiercely defend the lower city and wilderness surrounding it, attending to threats and crimes below the city's attention. Your job is to lead the aloof Wardens and wrangle the unruly vanguard, carving order out of the chaos south of the city's walls. Obey the orders of the lowtown baron, and enact their will beyond the wall as the first line of defence from threats beyond the borders of civilisation. Keep the roads safe, and hold the vanguard fortress. The Crown is counting on you."
	display_order = JDO_BOGMASTER
	whitelist_req = TRUE
	round_contrib_points = 3
	social_rank = SOCIAL_RANK_YEOMAN

	outfit = null
	advclass_cat_rolls = list(CTAG_BOGMASTER = 20)

	give_bank_account = 50
	min_pq = 6
	max_pq = null
	cmode_music = 'sound/music/combat_hornofthebeast.ogg'
	job_traits = list(TRAIT_OUTDOORSMAN, TRAIT_STEELHEARTED, TRAIT_WOODSMAN, TRAIT_SURVIVAL_EXPERT, TRAIT_EXPERT_HUNTER, TRAIT_PERFECT_TRACKER, TRAIT_SLEUTH)
	job_subclasses = list(
		/datum/advclass/wardenmaster/bogmaster,
		/datum/advclass/wardenmaster/huntmaster
	)

/datum/outfit/job/roguetown/wardenmaster
	job_bitflag = BITFLAG_GARRISON

//All skills/traits are on the loadouts. All are identical. Welcome to the stupid way we have to make sub-classes...
/datum/outfit/job/roguetown/wardenmaster
	head = /obj/item/clothing/head/roguetown/helmet/bascinet/antler
	neck = /obj/item/clothing/neck/roguetown/bevor
	cloak = /obj/item/clothing/cloak/darkcloak/bear/wardenmaster
	armor = /obj/item/clothing/suit/roguetown/armor/leather/studded/warden/upgraded
	belt = /obj/item/storage/belt/rogue/leather
	shoes = /obj/item/clothing/shoes/roguetown/boots/leather/reinforced
	backr = /obj/item/storage/backpack/rogue/satchel
	id = /obj/item/scomstone/garrison
	backpack_contents = list(
		/obj/item/rogueweapon/huntingknife/idagger/warden_machete = 1,
		/obj/item/rope/chain = 1,
		/obj/item/storage/keyring/wardenmaster = 1,
		/obj/item/rogueweapon/scabbard/sheath = 1,
		/obj/item/reagent_containers/glass/bottle/rogue/healthpot = 1,
		/obj/item/flashlight/flare/torch/lantern = 1,
		/obj/item/signal_horn = 1
		)

/datum/outfit/job/roguetown/wardenmaster/post_equip(mob/living/carbon/human/H)
	. = ..()
	if(istype(H.belt, /obj/item/storage/belt/rogue/leather))
		if(locate(/obj/item/signal_flare_gun) in H.belt)
			return
		var/obj/item/signal_flare_gun/loaded/gun = new(H.belt.loc)
		if(!SEND_SIGNAL(H.belt, COMSIG_TRY_STORAGE_INSERT, gun, null, TRUE, TRUE))
			gun.forceMove(get_turf(H))
		var/obj/item/signal_flare/spare = new(H.belt.loc)
		if(!SEND_SIGNAL(H.belt, COMSIG_TRY_STORAGE_INSERT, spare, null, TRUE, TRUE))
			spare.forceMove(get_turf(H))

/datum/advclass/wardenmaster/bogmaster
	name = "Bogmaster"
	tutorial = "Bogmaster is the most experienced of the Wardens, the elite close-quarter rangers that patrol, scout and order their\
	 fellow Wardens and the unruly vanguard, carving order out of the chaos of the city's walls. Obey the orders of the lowtown baron,\
	 and enact their will beyond the wall as the first line of defence from threats beyond the borders of civilisation.\
	 Keep the roads safe, and hold the vanguard fortress. The Crown is counting on you."
	
	outfit = /datum/outfit/job/roguetown/wardenmaster/bogmaster

	category_tags = list(CTAG_BOGMASTER)
	subclass_stats = list(
		STATKEY_STR = 2,
		STATKEY_CON = 2, 
		STATKEY_WIL = 2,
	)
	subclass_skills = list(
		/datum/skill/combat/polearms = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/axes = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/swords = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/knives = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/maces = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/shields = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/crossbows = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/bows = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/wrestling = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/unarmed = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/tanning = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/sewing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/cooking = SKILL_LEVEL_NOVICE,
		/datum/skill/labor/butchering = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/crafting = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/swimming = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/sneaking = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/reading = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/riding = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/tracking = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/hunting = SKILL_LEVEL_EXPERT,
	)
/datum/outfit/job/roguetown/wardenmaster/bogmaster/pre_equip(mob/living/carbon/human/H)
	. = ..()
	if(H.mind)
		var/weapons = list("Oath(Greataxe)", "Broadsword", "Messer & Shield", "Bardiche")
		var/weapon_choice = input(H, "Choose your weapon.", "TAKE UP ARMS") as anything in weapons
		var/armor = list("Light Armor", "Medium Armor")
		var/armor_choice = input(H, "Choose your armor.", "TAKE UP ARMS") as anything in armor
		var/sidearm = list(("Seax"), ("Steel Shortsword"), ("Warden Axe"))
		var/sidearm_choice = input(H, "Choose your sidearm.", "TAKE UP ARMS") as anything in sidearm
		H.set_blindness(0)
		switch(weapon_choice)
			if("Oath(Greataxe)")
				l_hand = /obj/item/rogueweapon/greataxe/oath
				backl = /obj/item/rogueweapon/scabbard/gwstrap
				H.adjust_skillrank_up_to(/datum/skill/combat/axes, 4, TRUE)
			if("Broadsword")
				l_hand = /obj/item/rogueweapon/sword/long/broadsword
				H.adjust_skillrank_up_to(/datum/skill/combat/swords, 4, TRUE)
			if("Messer & Shield")
				l_hand = /obj/item/rogueweapon/sword/short/messer
				backl = /obj/item/rogueweapon/shield/tower
				H.adjust_skillrank_up_to(/datum/skill/combat/swords, 4, TRUE)
			if("Bardiche")
				l_hand = /obj/item/rogueweapon/halberd/bardiche
				backl = /obj/item/rogueweapon/scabbard/gwstrap
		switch(armor_choice)
			if("Light Armor")
				shirt = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy
				pants = /obj/item/clothing/under/roguetown/heavy_leather_pants
				wrists = /obj/item/clothing/wrists/roguetown/bracers/jackchain
				gloves = /obj/item/clothing/gloves/roguetown/angle
				ADD_TRAIT(H,TRAIT_DODGEEXPERT, TRAIT_GENERIC)
			if("Medium Armor")
				shirt = /obj/item/clothing/suit/roguetown/armor/chainmail
				pants = /obj/item/clothing/under/roguetown/chainlegs
				wrists = /obj/item/clothing/wrists/roguetown/splintarms
				gloves = /obj/item/clothing/gloves/roguetown/chain
				ADD_TRAIT(H, TRAIT_MEDIUMARMOR, TRAIT_GENERIC)

		switch(sidearm_choice)
			if("Seax")
				beltl = /obj/item/rogueweapon/huntingknife/combat
			if("Steel Shortsword")
				beltl = /obj/item/rogueweapon/sword/short
				H.adjust_skillrank_up_to(/datum/skill/combat/swords, 3, TRUE)
			if("Warden Axe")
				beltl = /obj/item/rogueweapon/stoneaxe/woodcut/wardenpick
				H.adjust_skillrank_up_to(/datum/skill/combat/axes, 3, TRUE)

/datum/advclass/wardenmaster/huntmaster
	name = "Huntmaster"
	tutorial = "Huntmaster is the most experienced of the Wardens, an experienced, elite archer and tracker that patrols,\
	 scouts and orders their fellow Wardens and the unruly vanguard, carving order out of the chaos of the city's walls.\
	 Obey the orders of the lowtown baron, and enact their will beyond the wall as the first line of defence from threats beyond the borders of civilisation.\
	 Keep the roads safe, and hold the vanguard fortress. The Crown is counting on you."
	outfit = /datum/outfit/job/roguetown/wardenmaster/huntmaster
	category_tags = list(CTAG_BOGMASTER)
	subclass_stats = list(
		STATKEY_PER = 2,
		STATKEY_WIL = 2,
		STATKEY_SPD = 2, 
	)
	subclass_skills = list(
		/datum/skill/combat/bows = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/crossbows = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/knives = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/swords = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/axes = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/wrestling = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/unarmed = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/tanning = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/crafting = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/sewing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/cooking = SKILL_LEVEL_NOVICE,
		/datum/skill/labor/butchering = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/crafting = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/climbing = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/swimming = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/sneaking = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/reading = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/hunting = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/tracking = SKILL_LEVEL_EXPERT,)

/datum/outfit/job/roguetown/wardenmaster/huntmaster/pre_equip(mob/living/carbon/human/H)
	. = ..()
	if(H.mind)
		var/weapons = list("Longbow", "Crossbow", "Recurve Bow")
		var/weapon_choice = input(H, "Choose your weapon.", "TAKE UP ARMS") as anything in weapons
		var/armor = list("Light Armor", "Medium Armor")
		var/armor_choice = input(H, "Choose your armor.", "TAKE UP ARMS") as anything in armor
		var/sidearm = list(("Seax"), ("Steel Shortsword"), ("Warden Axe"))
		var/sidearm_choice = input(H, "Choose your sidearm.", "TAKE UP ARMS") as anything in sidearm
		H.set_blindness(0)
		switch(weapon_choice)
			if("Longbow")
				l_hand = /obj/item/gun/ballistic/revolver/grenadelauncher/bow/longbow/warden
				beltr = /obj/item/quiver/arrows
			if("Crossbow")
				l_hand = /obj/item/gun/ballistic/revolver/grenadelauncher/crossbow
				beltr = /obj/item/quiver/bolts
			if("Recurve Bow")
				l_hand = /obj/item/gun/ballistic/revolver/grenadelauncher/bow/recurve/warden
				beltr = /obj/item/quiver/arrows

		switch(armor_choice)
			if("Light Armor")
				shirt = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy
				pants = /obj/item/clothing/under/roguetown/heavy_leather_pants
				wrists = /obj/item/clothing/wrists/roguetown/bracers/jackchain
				gloves = /obj/item/clothing/gloves/roguetown/angle
				ADD_TRAIT(H, TRAIT_DODGEEXPERT, TRAIT_GENERIC)
			if("Medium Armor")
				shirt = /obj/item/clothing/suit/roguetown/armor/chainmail
				pants = /obj/item/clothing/under/roguetown/chainlegs
				wrists = /obj/item/clothing/wrists/roguetown/splintarms
				gloves = /obj/item/clothing/gloves/roguetown/chain
				ADD_TRAIT(H, TRAIT_MEDIUMARMOR, TRAIT_GENERIC)

		switch(sidearm_choice)
			if("Seax")
				beltl = /obj/item/rogueweapon/huntingknife/combat
			if("Steel Shortsword")
				beltl = /obj/item/rogueweapon/sword/short
				H.adjust_skillrank_up_to(/datum/skill/combat/swords, 3, TRUE)
			if("Warden Axe")
				beltl = /obj/item/rogueweapon/stoneaxe/woodcut/wardenpick
				H.adjust_skillrank_up_to(/datum/skill/combat/axes, 3, TRUE)

/datum/outfit/job/roguetown/wardenmaster/pre_equip(mob/living/carbon/human/H)
	..()
	if(H.mind)
		H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/order/movemovemove)
		H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/order/takeaim)
		H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/order/onfeet)
		H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/order/hold)
		H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/order/focustarget)
		H.mind.AddSpell(new /obj/effect/proc_holder/spell/self/convertrole/vanguard)
	add_verb(H, list(/mob/living/carbon/human/proc/request_outlaw, /mob/proc/haltyell, /mob/living/carbon/human/mind/proc/setorders))

/obj/effect/proc_holder/spell/self/convertrole/vanguard
	name = "Recruit Vanguard"
	new_role = "Vanguard"
	overlay_state = "recruit_guard"
	recruitment_faction = "Vanguard"
	recruitment_message = "Serve the vanguard, %RECRUIT!"
	accept_message = "FOR THE CROWN!"
	refuse_message = "I refuse."
