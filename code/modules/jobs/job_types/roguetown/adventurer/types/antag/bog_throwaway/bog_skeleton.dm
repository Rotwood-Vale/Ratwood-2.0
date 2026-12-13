/datum/job/roguetown/bog_skeleton
	title = "Bog Skeleton"
	flag = SKELETON
	department_flag = SLOP
	faction = "Station"
	total_positions = 3
	spawn_positions = 0
	min_pq = 0
	max_pq = null
	job_reopens_slots_on_death = TRUE
	same_job_respawn_delay = 15 MINUTES
	allowed_races = RACES_ALL_KINDS
	can_random = FALSE
	antag_job = TRUE
	announce_latejoin = FALSE
	give_bank_account = FALSE
	show_in_credits = FALSE

	job_traits = list(TRAIT_OUTLANDER, TRAIT_MEDIUMARMOR, TRAIT_INFINITE_STAMINA, TRAIT_BOGBOUND, TRAIT_OUTLAW, TRAIT_SHATTER_WEAKNESS, TRAIT_NO_VOICEPACK_OVERRIDE, TRAIT_NOSLEEP)
	outfit = /datum/outfit/job/roguetown/bog_skeleton

	tutorial = "You are a rotting remnant of the dead, risen from the depths of the Rockhill bog. Your flesh is gone, your soul is forgotten, and nothing remains but hatred for the living. Slaughter trespassers, break their bones and leave their corpses to rot in the mire. You have no mercy, no fear and no purpose beyond death. The bog is your grave. Make it theirs."

/datum/job/roguetown/bog_skeleton/after_spawn(mob/living/L, mob/M, latejoin = TRUE)
	..()
	if(!ishuman(L))
		return

	var/mob/living/carbon/human/H = L

	H.become_skeleton()

	H.job = title
	if(H.mind)
		H.mind.assigned_role = title

	H.name = "Bog Skeleton"
	H.real_name = "Bog Skeleton"

	if(H.mind)
		var/datum/antagonist/new_antag = new /datum/antagonist/bog_skeleton()
		H.mind.add_antag_datum(new_antag)

	H.STASTR = 10
	H.STASPD = 8
	H.STACON = 5
	H.STAWIL = 10
	H.STAPER = 3
	H.STAINT = 3
	H.STALUC = 10

	H.adjust_skillrank_up_to(/datum/skill/combat/polearms, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/axes, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/swords, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/maces, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/knives, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/wrestling, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/unarmed, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/misc/athletics, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/misc/climbing, SKILL_LEVEL_NOVICE, TRUE)

/datum/outfit/job/roguetown/bog_skeleton
	head = /obj/item/clothing/head/roguetown/helmet/leather
	armor = /obj/item/clothing/suit/roguetown/armor/chainmail/iron
	shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt/vagrant
	pants = /obj/item/clothing/under/roguetown/chainlegs/iron
	shoes = /obj/item/clothing/shoes/roguetown/boots
	wrists = /obj/item/clothing/wrists/roguetown/bracers/leather
	belt = /obj/item/storage/belt/rogue/leather
	beltl = /obj/item/rogueweapon/huntingknife/stoneknife

/datum/outfit/job/roguetown/bog_skeleton/pre_equip(mob/living/carbon/human/H)
	..()
	r_hand = pick(
		/obj/item/rogueweapon/spear,
		/obj/item/rogueweapon/stoneaxe/woodcut,
		/obj/item/rogueweapon/sword/iron,
		/obj/item/rogueweapon/sword/short/iron/chipped,
		/obj/item/rogueweapon/mace/spiked,
	)

