/datum/job/roguetown/greater_skeleton/bog
	title = "Bog Skeleton"
	total_positions = 3
	spawn_positions = 0
	job_reopens_slots_on_death = TRUE
	same_job_respawn_delay = 15 MINUTES
	respawn_delay_on_spawn = TRUE
	allowed_races = RACES_ALL_KINDS
	can_random = FALSE
	antag_job = TRUE
	announce_latejoin = FALSE
	give_bank_account = FALSE
	show_in_credits = FALSE

	job_traits = list(TRAIT_OUTLANDER, TRAIT_MEDIUMARMOR, TRAIT_INFINITE_STAMINA, TRAIT_BOGBOUND, TRAIT_DUSTABLE)
	outfit = /datum/outfit/job/roguetown/greater_skeleton/bog

	tutorial = "You are a rotting remnant of the dead, risen from the depths of the Rockhill bog. Your flesh is gone, your soul is forgotten, and nothing remains but hatred for the living. Slaughter trespassers, break their bones and leave their corpses to rot in the mire. You have no mercy, no fear and no purpose beyond death. The bog is your grave. Make it theirs."

/datum/job/roguetown/greater_skeleton/bog/after_spawn(mob/living/L, mob/M, latejoin = TRUE)
	..()
	if(!ishuman(L))
		return

	var/mob/living/carbon/human/H = L
	H.advsetup = FALSE
	H.invisibility = 0
	H.cure_blind("advsetup")
	H.become_skeleton()

	H.set_patron(/datum/patron/inhumen/zizo)

	H.job = title
	if(H.mind)
		H.mind.assigned_role = title
	else if(M?.mind)
		M.mind.assigned_role = title

	H.name = "Bog Skeleton"
	H.real_name = "Bog Skeleton"

	H.STASTR = 13
	H.STASPD = 10
	H.STACON = 5
	H.STAWIL = 10
	H.STAPER = 5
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

	H.faction = list("orcs", "undead", "wolfs", "spiders", "trolls", "crabs", "bears", "boars", "rats", "beetles", "ifrit", "mimic", "zombie")
	H.remove_all_languages()
	H.grant_language(/datum/language/otavan)
	H.grant_language(/datum/language/undead)

	var/datum/language_holder/language_holder = H.get_language_holder()
	language_holder.selected_default_language = /datum/language/undead

	H.mind?.AddSpell(new /datum/action/cooldown/spell/bog_fury)

/datum/outfit/job/roguetown/greater_skeleton/bog
	head = /obj/item/clothing/head/roguetown/helmet/leather
	armor = /obj/item/clothing/suit/roguetown/armor/chainmail/iron
	shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt/vagrant
	pants = /obj/item/clothing/under/roguetown/chainlegs/iron
	shoes = /obj/item/clothing/shoes/roguetown/boots
	wrists = /obj/item/clothing/wrists/roguetown/bracers/leather
	belt = /obj/item/storage/belt/rogue/leather
	beltl = /obj/item/rogueweapon/huntingknife/stoneknife

/datum/outfit/job/roguetown/greater_skeleton/bog/pre_equip(mob/living/carbon/human/H)
	..()
	r_hand = pick(
		/obj/item/rogueweapon/spear,
		/obj/item/rogueweapon/stoneaxe/woodcut,
		/obj/item/rogueweapon/sword/iron,
		/obj/item/rogueweapon/sword/short/iron/chipped,
		/obj/item/rogueweapon/mace/spiked,
	)
