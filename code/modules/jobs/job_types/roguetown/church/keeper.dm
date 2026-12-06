/datum/job/roguetown/keeper
	title = "Keeper"
	tutorial = "Disfigured, shunned, or simply filled with purpose and dedication for Pestra. \
	Some of you are horrifically mutated, disfigured, or diseased. \
	No matter, even the pretty ones feel the toll as it leaves their strength atrophied. \
	Someone has to harvest the holy blood required to purify lux and perpetuate Pestra's gift of medicine. \
	Unfortunately, that's you. That's correct, I'm the one tasked with protecting the sacred Heart Beast of Pestra here. \
	To study it and empower it so that Pestra's medicine may blossom even in the furthest reaches of Ferentia. \
	Keep in mind you are NOT directly affiliated with the church of the see, the local bishop is not your boss. You answer to the sect of Pestra foremost."
	flag = KEEPER
	department_flag = CHURCHMEN
	faction = "Station"
	total_positions = 2
	spawn_positions = 2
	allowed_races = ACCEPTED_RACES
	allowed_ages = ALL_AGES_LIST
	allowed_patrons = list(/datum/patron/divine/pestra)

	outfit = /datum/outfit/job/roguetown/keeper
	display_order = JDO_KEEPER
	give_bank_account = 1
	min_pq = 10
	max_pq = null
	round_contrib_points = 5

	job_traits = list(
		TRAIT_MEDICINE_EXPERT, TRAIT_HOMESTEAD_EXPERT,
		TRAIT_ALCHEMY_EXPERT, TRAIT_SEWING_EXPERT,
		TRAIT_SURVIVAL_EXPERT, TRAIT_NOSTINK,
		TRAIT_STEELHEARTED, TRAIT_RITUALIST,
		TRAIT_NUMBED_LIMBS,
	)

	//You're part of a Pestran sect. Not nobility.
	quirk_restrictions = list(/datum/quirk/noble)

	advclass_cat_rolls = list(CTAG_KEEPER = 2)
	job_subclasses = list(
		/datum/advclass/keeper
	)

/datum/advclass/keeper
	name = "Keeper"
	tutorial = "Disfigured, shunned, or simply filled with purpose and dedication for Pestra. \
	Some of you are horrifically mutated, disfigured, or diseased. \
	No matter, even the pretty ones feel the toll as it leaves their strength atrophied. \
	Someone has to harvest the holy blood required to purify lux and perpetuate Pestra's gift of medicine. \
	Unfortunately, that's you. That's correct, I'm the one tasked with protecting the sacred Heart Beast of Pestra here. \
	To study it and empower it so that Pestra's medicine may blossom even in the furthest reaches of Ferentia. \
	Keep in mind you are NOT directly affiliated with the church of the see, the local bishop is not your boss. You answer to the sect of Pestra foremost."
	outfit = /datum/outfit/job/roguetown/keeper/basic
	category_tags = list(CTAG_KEEPER)
	// No perception as to dissuade picking statpacks to negate the strength penalty.
	// Positive stat delta of 3. It's lower than a towner (5) & Acolyte (7), but you have outlier stats and master skills, so less stats for you.
	subclass_stats = list(
		STATKEY_INT = 3,
		STATKEY_WIL = 5,
		STATKEY_CON = 3,
		STATKEY_STR = -5,
		STATKEY_PER = 2
	)
	subclass_skills = list(
		/datum/skill/combat/knives = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/wrestling = SKILL_LEVEL_NOVICE,
		/datum/skill/combat/unarmed = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/alchemy = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/crafting = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/carpentry = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/masonry = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/sewing = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/tanning = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/reading = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/medicine = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/climbing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/athletics = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/swimming = SKILL_LEVEL_NOVICE,
		/datum/skill/labor/farming = SKILL_LEVEL_NOVICE,
		/datum/skill/labor/butchering = SKILL_LEVEL_EXPERT,
		/datum/skill/magic/holy = SKILL_LEVEL_MASTER,
	)
	pure_heart = TRUE
	adv_stat_ceiling = list(STAT_STRENGTH = 6)

/datum/job/roguetown/keeper/after_spawn(mob/living/L, mob/M, latejoin = TRUE)
	..()
	if(!ishuman(L))
		return

	var/mob/living/carbon/human/H = L

	addtimer(CALLBACK(src, PROC_REF(_delayed_path_choice), H), 50)

/datum/job/roguetown/keeper/proc/_delayed_path_choice(mob/living/carbon/human/H)
	if(!H || !H.client || !H.mind)
		return

	var/choice = alert(H, {"Choose thy path.

Loyalist -- Devote thyself to a single patron and keep their rites.

Radical -- Seek wisdom beyond the teachings of thy patron. Long years of study have sharpened thy mind and left thy body weary.

Radical effects: -1 Constitution, +2 Will, +1 Speed, and Critical Weakness.
Wrestling and Fistfighting start at level 2."}, "Keeper Doctrine", "Loyalist", "Radical")

	if(choice == "Radical")
		grant_radical_path(H)
	else
		grant_old_path(H)

/datum/outfit/job/roguetown/keeper/basic/pre_equip(mob/living/carbon/human/H)
	..()
	neck = /obj/item/clothing/neck/roguetown/psicross/pestra
	cloak = /obj/item/clothing/cloak/templar/pestran
	gloves = /obj/item/clothing/gloves/roguetown/leather
	head = /obj/item/clothing/head/roguetown/helmet/heavy/pestran
	armor = /obj/item/clothing/suit/roguetown/armor/leather/vest
	pants = /obj/item/clothing/under/roguetown/heavy_leather_pants
	shoes = /obj/item/clothing/shoes/roguetown/boots/leather
	belt = /obj/item/storage/belt/rogue/leather
	beltr = /obj/item/rogueweapon/huntingknife/idagger/steel/pestrasickle
	beltl = /obj/item/flashlight/flare/torch/lantern
	backl = /obj/item/storage/backpack/rogue/backpack
	backpack_contents = list(/obj/item/rogueweapon/huntingknife/idagger/steel/special = 1,
							/obj/item/storage/belt/rogue/pouch/coins/mid = 1,
							/obj/item/heart_canister = 2,
							/obj/item/heart_blood_vial/filled = 2,
							/obj/item/heart_blood_canister/filled = 1,
							/obj/item/heart_blood_vial = 5,
							/obj/item/heart_blood_canister = 4,
							/obj/item/rogueweapon/huntingknife/idagger/steel/parrying = 1,
							/obj/item/roguekey/keeper = 1,
							/obj/item/roguekey/keeper_inner = 1,
							/obj/item/storage/keyring/churchie = 1,
							/obj/item/book/rogue/alchemy = 1,
							/obj/item/ritechalk = 1,
							/obj/item/rogueweapon/scabbard/sheath = 2)
	H.put_in_hands(new /obj/item/storage/belt/rogue/surgery_bag/full/physician(H), TRUE)


/datum/job/roguetown/keeper/proc/grant_old_path(mob/living/carbon/human/H)
	if(!H || !H.mind || !H.patron)
		return

	REMOVE_TRAIT(H, TRAIT_CLERGYRADICAL, "job")

	var/datum/devotion/C = new /datum/devotion(H, H.patron)
	C.grant_miracles(H, cleric_tier = CLERIC_T4, passive_gain = CLERIC_REGEN_MAJOR, start_maxed = TRUE)

	if(!H.mind.has_spell(/obj/effect/proc_holder/spell/invoked/projectile/divineblast))
		H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/projectile/divineblast, H)

	to_chat(H, span_notice("I remain on the old path of Pestra's devotion."))


/datum/job/roguetown/keeper/proc/grant_radical_path(mob/living/carbon/human/H)
	if(!H || !H.mind || !H.patron)
		return

	ADD_TRAIT(H, TRAIT_CLERGYRADICAL, "job")
	ADD_TRAIT(H, TRAIT_CRITICAL_WEAKNESS, TRAIT_GENERIC)
	H.miracle_points += 3
	H.church_favor += 1500
	H.adjust_skillrank_down_to(/datum/skill/combat/unarmed, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_down_to(/datum/skill/combat/wrestling, SKILL_LEVEL_APPRENTICE, TRUE)
	H.change_stat(STATKEY_CON, -1)
	H.change_stat(STATKEY_WIL, 2)
	H.change_stat(STATKEY_SPD, 1)

	var/datum/devotion/C = new /datum/devotion(H, H.patron)
	C.grant_miracles(H, cleric_tier = CLERIC_T4, passive_gain = CLERIC_REGEN_MAJOR, start_maxed = TRUE)

	if(!H.mind.has_spell(/obj/effect/proc_holder/spell/invoked/projectile/divineblast))
		H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/projectile/divineblast, H)
	if(!H.mind.has_spell(/obj/effect/proc_holder/spell/self/learnmiracle))
		H.mind.AddSpell(new /obj/effect/proc_holder/spell/self/learnmiracle, H)
	if(!H.mind.has_spell(/obj/effect/proc_holder/spell/invoked/resurrect/pestra))
		H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/resurrect/pestra, H)

	to_chat(H, span_notice("I embrace Pestra's radical doctrine."))

