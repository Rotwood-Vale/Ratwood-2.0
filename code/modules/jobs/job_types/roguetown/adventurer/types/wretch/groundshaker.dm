// Groundshaker, anti deathball antag wretch, weak in 1v1 combat but a massive force against many.
/datum/advclass/wretch/groundshaker
	name = "Groundshaker"
	tutorial = "You learned to listen to the stone in the deep places, and the stone learned to answer. Alone you are just a brute with a staff, \
	but when they come at you in a crowd the ground itself turns on them. Split the earth to pin them, and let the quake run through every body they bring."
	allowed_sexes = list(MALE, FEMALE)
	outfit = /datum/outfit/job/roguetown/wretch/groundshaker
	cmode_music = 'sound/music/cmode/antag/combat_groundshaker.ogg'
	class_select_category = CLASS_CAT_MAGE
	category_tags = list(CTAG_WRETCH)
	maximum_possible_slots = 1
	traits_applied = list(TRAIT_AFTERSHOCK, TRAIT_LEGENDARY_MINER)
	subclass_stats = list(
		STATKEY_STR = 1,
		STATKEY_CON = 1,
		STATKEY_SPD = 1,
		STATKEY_WIL = 1,
		STATKEY_PER = -1,
	)
	subclass_skills = list(
		/datum/skill/combat/staves = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/polearms = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/knives = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/swords = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/maces = SKILL_LEVEL_APPRENTICE,
		/datum/skill/magic/arcane = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/climbing = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/athletics = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/reading = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/medicine = SKILL_LEVEL_NOVICE,
		/datum/skill/labor/mining = SKILL_LEVEL_JOURNEYMAN,
	)
	subclass_stashed_items = list(
		"Sewing Kit" = /obj/item/repair_kit,
	)

/datum/outfit/job/roguetown/wretch/groundshaker/pre_equip(mob/living/carbon/human/H)
	head = /obj/item/clothing/head/roguetown/helmet/kettle/minershelm
	neck = /obj/item/clothing/neck/roguetown/coif/padded
	shirt = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy
	armor = /obj/item/clothing/suit/roguetown/armor/chainmail/iron
	cloak = /obj/item/clothing/cloak/apron/waist/brown
	wrists = /obj/item/clothing/wrists/roguetown/splintarms/iron
	gloves = /obj/item/clothing/gloves/roguetown/plate/iron
	pants = /obj/item/clothing/under/roguetown/heavy_leather_pants
	shoes = /obj/item/clothing/shoes/roguetown/boots/armor/iron
	backr = /obj/item/rogueweapon/woodstaff/quarterstaff/steel
	backl = /obj/item/storage/backpack/rogue/satchel
	belt = /obj/item/storage/belt/rogue/leather
	beltl = /obj/item/rogueweapon/pick/steel
	beltr = /obj/item/rogueweapon/huntingknife/idagger/steel
	backpack_contents = list(
		/obj/item/storage/belt/rogue/pouch/coins/poor = 1,
		/obj/item/rogueweapon/scabbard/sheath = 1,
		/obj/item/reagent_containers/glass/bottle/alchemical/healthpot = 1,	//Small health vial
	)
	if(H.mind)
		H.mind.AddSpell(new /datum/action/cooldown/spell/groundshaker/earth_mark)
		H.mind.AddSpell(new /datum/action/cooldown/spell/blink)
		H.mind.AddSpell(new /datum/action/cooldown/spell/groundshaker/fissure)
		H.mind.AddSpell(new /datum/action/cooldown/spell/groundshaker/earthen_blow)
		H.mind.AddSpell(new /datum/action/cooldown/spell/groundshaker/ground_shake)
		wretch_select_bounty(H)
