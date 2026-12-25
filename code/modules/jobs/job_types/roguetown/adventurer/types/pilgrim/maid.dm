/datum/advclass/travelingmaid
	name = "Traveling Maid"
	tutorial = "Gone from your old Position at some noble's manor or other reason, you travel to these distant lands to serve someone as their personal maid. Cook, brew, farm and repair gear"
	outfit = /datum/outfit/job/travelingmaid
	allowed_races = RACES_ALL_KINDS
	subclass_social_rank = SOCIAL_RANK_PEASANT
	cmode_music = 'sound/music/cmode/adventurer/combat_outlander2.ogg'
	traits_applied = list(TRAIT_HOMESTEAD_EXPERT, TRAIT_PACIFISM, TRAIT_SQUIRE_REPAIR)
	maximum_possible_slots = 20
	category_tags = list(CTAG_PILGRIM, CTAG_TOWNER)

	subclass_stats = list(
		STATKEY_STR = -2,
		STATKEY_INT = 1,
		STATKEY_PER = 1,
		STATKEY_WIL = -1,
		STATKEY_SPD = 2,
	)
	subclass_skills = list(
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/reading = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/lockpicking = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/sneaking = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/medicine = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/alchemy = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/crafting = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/cooking = SKILL_LEVEL_EXPERT,
		/datum/skill/craft/sewing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/labor/farming = SKILL_LEVEL_APPRENTICE,
		/datum/skill/labor/butchering = SKILL_LEVEL_APPRENTICE,
	)
	/datum/outfit/job/travelingmaid/pre_equip(mob/living/carbon/human/H)
		to_chat(H, span_warning("Gone from your old Position at some noble's manor or other reason, you travel to these distant lands to serve someone as their personal maid. Cook, brew, farm and repair gear."))
		head = /obj/item/clothing/head/roguetown/maidband
		pants = /obj/item/clothing/under/roguetown/tights
		armor = /obj/item/clothing/suit/roguetown/shirt/dress/maid
		shirt = /obj/item/clothing/suit/roguetown/armor/gambeson/light
		backl = /obj/item/storage/backpack/rogue/backpack
		backr = /obj/item/rogueweapon/hoe
		belt = /obj/item/storage/belt/rogue/leather/sash
		shoes = /obj/item/clothing/shoes/roguetown/boots/leather
		neck = /obj/item/storage/belt/rogue/pouch/coins/poor
		wrists = /obj/item/clothing/wrists/roguetown/bracers/leather
		beltl = /obj/item/flashlight/flare/torch/lantern
		beltr = /obj/item/rogueweapon/huntingknife
		backpack_contents = list(
			/obj/item/folding_table_stored = 1,
			/obj/item/folding_table_stored/alchcauldron = 1,
			/obj/item/folding_table_stored/alchstation = 1,
			/obj/item/seeds/wheat = 2,
			/obj/item/seeds/sugarcane = 2,
			/obj/item/cooking/pan = 1,
			/obj/item/reagent_containers/food/snacks/butter = 1,
			/obj/item/reagent_containers/glass/bucket/pot/kettle = 1,
			/obj/item/needle = 1,
		)
		H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/massage)

