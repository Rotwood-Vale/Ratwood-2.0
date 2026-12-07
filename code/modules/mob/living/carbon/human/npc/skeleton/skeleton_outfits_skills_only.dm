// Skeleton with no equipments but skills and stats
// Mostly meant for Tomb of Alotheos
/mob/living/carbon/human/species/skeleton/npc/medium/noequip
	skel_outfit = /datum/outfit/job/roguetown/skeleton/npc/medium_skills_only

/datum/outfit/job/roguetown/skeleton/npc/medium_skills_only/pre_equip(mob/living/carbon/human/H)
	..()
	name = "Skeleton Soldier"
	H.STASTR = 11
	H.STASPD = 8
	H.STACON = 6 // Slightly tougher now!
	H.STAWIL = 15
	H.STAINT = 1
	H.adjust_skillrank(/datum/skill/combat/polearms, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank(/datum/skill/combat/maces, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank(/datum/skill/combat/axes, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank(/datum/skill/combat/swords, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank(/datum/skill/combat/knives, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank(/datum/skill/combat/shields, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank(/datum/skill/combat/unarmed, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank(/datum/skill/combat/wrestling, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank(/datum/skill/misc/swimming, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank(/datum/skill/misc/climbing, SKILL_LEVEL_JOURNEYMAN, TRUE)

	//Medium Skills, smart.
	H.smart_combatant = TRUE

/mob/living/carbon/human/species/skeleton/npc/hard/noequip
	skel_outfit = /datum/outfit/job/roguetown/skeleton/npc/hard_skills_only

/datum/outfit/job/roguetown/skeleton/npc/hard_skills_only/pre_equip(mob/living/carbon/human/H)
	..()
	H.STASTR = 12
	H.STACON = 8 // Woe, actual limb health.
	H.STAWIL = 15
	H.STAINT = 1
	name = "Skeleton Dreadnought"
	H.adjust_skillrank(/datum/skill/combat/polearms, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank(/datum/skill/combat/maces, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank(/datum/skill/combat/axes, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank(/datum/skill/combat/swords, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank(/datum/skill/combat/knives, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank(/datum/skill/combat/shields, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank(/datum/skill/combat/unarmed, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank(/datum/skill/combat/wrestling, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank(/datum/skill/misc/swimming, SKILL_LEVEL_JOURNEYMAN, TRUE)
	H.adjust_skillrank(/datum/skill/misc/climbing, SKILL_LEVEL_JOURNEYMAN, TRUE)

	//Hard skills. Capable of a LOT.
	H.smart_combatant = TRUE
	H.special_attacker = TRUE
