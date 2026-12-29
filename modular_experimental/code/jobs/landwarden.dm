/datum/job/roguetown/landwarden
	title = "Landwarden"
	flag = LANDWARDEN
	department_flag = NOBLEMEN
	faction = "Station"
	total_positions = 1
	spawn_positions = 1
	selection_color = JCOLOR_NOBLE
	allowed_races = RACES_NO_CONSTRUCT
	allowed_sexes = list(MALE, FEMALE)
	allowed_ages = list(AGE_ADULT, AGE_MIDDLEAGED, AGE_OLD)
	display_order = JDO_LANDWARDEN
	tutorial = "Kingsfield entrusted you with its lands and the people who dwell upon them. Hear the petitions of those seeking a hearth, oversee the letting of properties, settle disputes over deeds and see that the Crown's dues are paid. You answer to Kingsfield for the decisions you make. No hearth should stand empty while a worthy soul seeks shelter."
	outfit = /datum/outfit/job/roguetown/landwarden
	give_bank_account = 50
	noble_income = 20
	min_pq = 100
	max_pq = null
	round_contrib_points = 4
	can_random = FALSE
	req_admin_notify = TRUE
	cmode_music = 'sound/music/combat_noble.ogg'
	social_rank = SOCIAL_RANK_ROYAL
	vice_restrictions = list(/datum/charflaw/mute, /datum/charflaw/unintelligible)
	quirk_restrictions = list(/datum/quirk/hunted)
	job_traits = list(TRAIT_NOBLE, TRAIT_SEEPRICES, TRAIT_GOODWRITER)
	advclass_cat_rolls = list(CTAG_LANDWARDEN = 2)
	job_subclasses = list(
		/datum/advclass/landwarden
	)

/datum/job/roguetown/landwarden/special_job_check(mob/dead/new_player/player)
	return !!length(GLOB.jobspawn_overrides[title])

/datum/job/roguetown/landwarden/special_check_latejoin(client/C)
	return !!length(GLOB.jobspawn_overrides[title])

/datum/advclass/landwarden
	name = "Landwarden"
	tutorial = "The Crown sent you to administer its holdings. Your word carries weight in matters of property, but a pen is your trade, not a sword."
	outfit = /datum/outfit/job/roguetown/landwarden/basic
	category_tags = list(CTAG_LANDWARDEN)
	subclass_stats = list(
		STATKEY_INT = 4,
		STATKEY_PER = 2,
		STATKEY_WIL = 2,
		STATKEY_LCK = 1,
		STATKEY_STR = -2,
		STATKEY_CON = -1,
		STATKEY_SPD = -1
	)
	subclass_skills = list(
		/datum/skill/misc/reading = SKILL_LEVEL_LEGENDARY,
		/datum/skill/misc/riding = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/medicine = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_NOVICE,
		/datum/skill/labor/farming = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/cooking = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/carpentry = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/sewing = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/crafting = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/masonry = SKILL_LEVEL_NOVICE,
	)

/datum/outfit/job/roguetown/landwarden
	job_bitflag = BITFLAG_ROYALTY

/datum/outfit/job/roguetown/landwarden/basic/pre_equip(mob/living/carbon/human/H)
	..()
	H.adjust_blindness(-3)
	head = /obj/item/clothing/head/roguetown/circlet/carvedgem/porcelain
	shirt = /obj/item/clothing/suit/roguetown/shirt/tunic/rosacoat/two
	cloak = /obj/item/clothing/cloak/rosa/two
	gloves = /obj/item/clothing/gloves/roguetown/rosa/eight
	shoes = /obj/item/clothing/shoes/roguetown/rosa/eight
	pants = /obj/item/clothing/under/roguetown/trou/formal
	neck = /obj/item/clothing/neck/roguetown/cravat
	mask = /obj/item/clothing/mask/rogue/spectacles/thin
	belt = /obj/item/storage/belt/rogue/leather/plaquegold
	beltr = /obj/item/storage/belt/rogue/pouch/coins/mid
	backr = /obj/item/storage/backpack/rogue/satchel
	backpack_contents = list(
		/obj/item/paper/landwarden_credentials = 1,
		/obj/item/roguekey/landwarden = 1,
		/obj/item/roguekey/landwardenv = 1,
		/obj/item/royal_permanence_seal = 1,
		/obj/item/natural/feather = 1,
		/obj/item/paper = 5,
	)
	id = /obj/item/scomstone
	if(H.mind)
		H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/appraise/secular)

/obj/effect/landmark/start/landwarden
	name = "Landwarden"
	icon_state = "arrow"
	jobspawn_override = list("Landwarden")
	delete_after_roundstart = FALSE

/datum/job/roguetown/registry_clerk
	title = "Registry Clerk"
	flag = REGISTRY_CLERK
	department_flag = NOBLEMEN
	faction = "Station"
	total_positions = 1
	spawn_positions = 1
	selection_color = JCOLOR_NOBLE
	allowed_races = RACES_NO_CONSTRUCT
	allowed_sexes = list(MALE, FEMALE)
	allowed_ages = list(AGE_ADULT, AGE_MIDDLEAGED, AGE_OLD)
	display_order = JDO_REGISTRY_CLERK
	tutorial = "Assist the Landwarden with petitions, records, correspondence and the daily running of the housing registry. The power to grant estates remains with the Landwarden."
	outfit = /datum/outfit/job/roguetown/registry_clerk
	give_bank_account = 50
	noble_income = 10
	min_pq = 50
	max_pq = null
	round_contrib_points = 2
	can_random = FALSE
	cmode_music = 'sound/music/combat_noble.ogg'
	social_rank = SOCIAL_RANK_NOBLE
	vice_restrictions = list(/datum/charflaw/mute, /datum/charflaw/unintelligible)
	job_traits = list(TRAIT_NOBLE, TRAIT_SEEPRICES, TRAIT_GOODWRITER)
	advclass_cat_rolls = list(CTAG_REGISTRY_CLERK = 2)
	job_subclasses = list(/datum/advclass/registry_clerk)

/datum/job/roguetown/registry_clerk/special_job_check(mob/dead/new_player/player)
	return !!length(GLOB.jobspawn_overrides[title])

/datum/job/roguetown/registry_clerk/special_check_latejoin(client/C)
	return !!length(GLOB.jobspawn_overrides[title])

/datum/advclass/registry_clerk
	name = "Registry Clerk"
	tutorial = "Keep the land registry in order, help petitioners and assist the Landwarden."
	outfit = /datum/outfit/job/roguetown/registry_clerk/basic
	category_tags = list(CTAG_REGISTRY_CLERK)
	subclass_stats = list(
		STATKEY_INT = 3,
		STATKEY_PER = 2,
		STATKEY_STR = -1
	)
	subclass_skills = list(
		/datum/skill/misc/reading = SKILL_LEVEL_MASTER,
		/datum/skill/misc/medicine = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/crafting = SKILL_LEVEL_NOVICE
	)

/datum/outfit/job/roguetown/registry_clerk

/datum/outfit/job/roguetown/registry_clerk/basic/pre_equip(mob/living/carbon/human/H)
	..()
	H.adjust_blindness(-3)
	shirt = /obj/item/clothing/suit/roguetown/shirt/tunic/rosacoat/two
	gloves = /obj/item/clothing/gloves/roguetown/rosa/eight
	shoes = /obj/item/clothing/shoes/roguetown/rosa/eight
	pants = /obj/item/clothing/under/roguetown/trou/formal
	neck = /obj/item/clothing/neck/roguetown/cravat
	mask = /obj/item/clothing/mask/rogue/spectacles/thin
	belt = /obj/item/storage/belt/rogue/leather/plaquegold
	beltr = /obj/item/storage/belt/rogue/pouch/coins/mid
	backr = /obj/item/storage/backpack/rogue/satchel
	backpack_contents = list(
		/obj/item/roguekey/landwarden = 1,
		/obj/item/natural/feather = 1,
		/obj/item/paper = 5,
	)
	id = /obj/item/scomstone

/obj/effect/landmark/start/registry_clerk
	name = "Registry Clerk"
	icon_state = "arrow"
	jobspawn_override = list("Registry Clerk")
	delete_after_roundstart = FALSE

/area/rogue/indoors/town/housing_registry
	name = "Housing Registry"
