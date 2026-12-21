// Councillor offices. Each one is a narrow court post that no other job already fills.
// Every office can still petition a ministry, like the base Councillor. I am not sure why huntmaster was excluded?

/// Keeper of the Duke's private chambers(in flavor) and audiences. The Seneschal runs the servants; the Chamberlain decides who gets through the door.
/datum/advclass/councillor/chamberlain
	name = "Chamberlain"
	tutorial = "You keep the Grand Duke's chambers, wardrobe and calendar. Petitioners, envoys and would-be assassins alike must get past you to reach your liege, and you remember every face that tries. It is you that the populace must impress, for it is you that decides who is worth your lords time."
	outfit = /datum/outfit/job/roguetown/councillor/office/chamberlain
	category_tags = list(CTAG_COUNCILLOR)
	traits_applied = list(TRAIT_KEENEARS, TRAIT_EMPATH, TRAIT_ROYALSERVANT)
	subclass_stats = list(
		STATKEY_PER = 2,
		STATKEY_INT = 1,
		STATKEY_WIL = 1,
		STATKEY_SPD = 1,
		STATKEY_STR = -1,
	)
	subclass_skills = list(
		/datum/skill/misc/reading = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/knives = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/wrestling = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/unarmed = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/sewing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/sneaking = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
	)

/// The court's judge. The Marshal enforces the law; the Magistrate rules on it.
/datum/advclass/councillor/magistrate
	name = "Magistrate"
	tutorial = "You sit in judgement on behalf of the Crown. The Marshal may drag the accused before you, but it is your word, weighed against the Tome of Justice, that decides whether they hang, pay or walk free. Ferentian law is long, dull and full of loopholes, and you know every one of them."
	outfit = /datum/outfit/job/roguetown/councillor/office/magistrate
	category_tags = list(CTAG_COUNCILLOR)
	traits_applied = list(TRAIT_INTELLECTUAL, TRAIT_GOODWRITER, TRAIT_EMPATH)
	subclass_stats = list(
		STATKEY_INT = 3,
		STATKEY_PER = 1,
		STATKEY_WIL = 1,
		STATKEY_STR = -1,
	)
	subclass_skills = list(
		/datum/skill/misc/reading = SKILL_LEVEL_MASTER,
		/datum/skill/combat/knives = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/swords = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/wrestling = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/unarmed = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/riding = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
	)

/// The court's diplomat. Speaks for the realm to foreign courts, migrant nobles and visiting envoys.
/datum/advclass/councillor/envoy
	name = "Envoy"
	tutorial = "You have dined in dwarven halls, haggled in Grenzelhoft and bowed in the courts of Otava. Now you speak for the Crown to every foreign noble, merchant prince and wandering retinue that passes through the realm. A war averted over supper is worth a hundred won on the field."
	outfit = /datum/outfit/job/roguetown/councillor/office/envoy
	category_tags = list(CTAG_COUNCILLOR)
	traits_applied = list(TRAIT_EMPATH, TRAIT_CICERONE)
	subclass_languages = list(
		/datum/language/dwarvish,
		/datum/language/elvish,
		/datum/language/grenzelhoftian,
		/datum/language/otavan,
	)
	subclass_stats = list(
		STATKEY_PER = 2,
		STATKEY_INT = 2,
		STATKEY_SPD = 1,
		STATKEY_CON = -1,
	)
	subclass_skills = list(
		/datum/skill/misc/reading = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/riding = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/athletics = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/music = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/swords = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/knives = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/wrestling = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
	)

/// Eats first so the Duke doesn't die. Discerning Palate warns them of poison, but they still take the dose, so they carry antidotes.
/datum/advclass/councillor/taster
	name = "Royal Taster"
	tutorial = "Every cup and every plate that reaches the Grand Duke passes your lips first. Years at the high table have trained your tongue to catch the bitterness of poison, though catching it does not stop it from working. Keep your antidotes close. The day you are not needed is the day someone has stopped trying."
	outfit = /datum/outfit/job/roguetown/councillor/office/taster
	category_tags = list(CTAG_COUNCILLOR)
	traits_applied = list(TRAIT_DISCERNING_PALATE, TRAIT_CICERONE)
	subclass_stats = list(
		STATKEY_CON = 2,
		STATKEY_PER = 2,
		STATKEY_INT = 1,
		STATKEY_SPD = -1,
	)
	subclass_skills = list(
		/datum/skill/misc/reading = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/cooking = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/alchemy = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/medicine = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/knives = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/wrestling = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
	)

/// Keeps the keep standing. Repairs walls, gates and halls after a siege, or before one.
/datum/advclass/councillor/works
	name = "Master of Works"
	tutorial = "Every wall, gate and drafty hall in the keep is your responsibility. You draw the plans, hire the masons and, when the coffers run dry, pick up the chisel yourself. When the siege ends and the walls are rubble, the court will finally remember that you exist."
	outfit = /datum/outfit/job/roguetown/councillor/office/works
	category_tags = list(CTAG_COUNCILLOR)
	traits_applied = list()
	subclass_stats = list(
		STATKEY_INT = 2,
		STATKEY_STR = 1,
		STATKEY_CON = 1,
		STATKEY_PER = 1,
		STATKEY_SPD = -1,
	)
	subclass_skills = list(
		/datum/skill/misc/reading = SKILL_LEVEL_EXPERT,
		/datum/skill/craft/masonry = SKILL_LEVEL_EXPERT,
		/datum/skill/craft/carpentry = SKILL_LEVEL_EXPERT,
		/datum/skill/craft/engineering = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/crafting = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/labor/mining = SKILL_LEVEL_APPRENTICE,
		/datum/skill/labor/lumberjacking = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/maces = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/climbing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
	)

/// Utility mage. No majors and one minor, but more utility points than any other class. The Court Magician still owns the battle magic.
/datum/advclass/councillor/thaumaturge
	name = "Thaumaturge"
	tutorial = "You never had the stomach or the talent for fireballs, so you mastered everything else. You mend the Duke's broken heirlooms, carry the court's messages across the city in an instant, copy its decrees by a wave of the hand and light its halls when the candles run short. The Court Magician wins the wars. You keep the keep running."
	outfit = /datum/outfit/job/roguetown/councillor/office/thaumaturge
	category_tags = list(CTAG_COUNCILLOR)
	traits_applied = list(TRAIT_ARCYNE, TRAIT_GOODWRITER)
	subclass_stats = list(
		STATKEY_INT = 3,
		STATKEY_PER = 1,
		STATKEY_WIL = 1,
		STATKEY_STR = -1,
	)
	subclass_mage_aspects = list("mastery" = FALSE, "major" = 0, "minor" = 1, "utilities" = 12)
	subclass_skills = list(
		/datum/skill/misc/reading = SKILL_LEVEL_EXPERT,
		/datum/skill/magic/arcane = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/alchemy = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/staves = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/knives = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
	)

/// Shared outfit for the councillor offices: the base Councillor's clothes and map variants, plus the ministry petition.
/datum/outfit/job/roguetown/councillor/office/pre_equip(mob/living/carbon/human/councillor)
	..()
	neck = /obj/item/storage/belt/rogue/pouch/coins/rich
	armor = /obj/item/clothing/suit/roguetown/armor/gambeson/lord/councillor
	shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt/random
	pants = /obj/item/clothing/under/roguetown/tights/random
	shoes = /obj/item/clothing/shoes/roguetown/boots
	backl = /obj/item/storage/backpack/rogue/satchel
	belt = /obj/item/storage/belt/rogue/leather/plaquesilver
	beltl = /obj/item/storage/keyring/steward
	beltr = /obj/item/rogueweapon/huntingknife/idagger/steel
	cloak = /obj/item/clothing/cloak/stabard/surcoat/councillor
	if(SSmapping.current_map.map_name == "Rockhill")
		armor = /obj/item/clothing/suit/roguetown/armor/leather/newkeep/councillor
		cloak = null
	if(SSmapping.current_map.map_name == "Desert Town")
		armor = /obj/item/clothing/suit/roguetown/shirt/robe/hierophant
		shirt = /obj/item/clothing/suit/roguetown/armor/gambeson/lord/councillor
		shoes = /obj/item/clothing/shoes/roguetown/shalal
		cloak = null
	if(SSroguemachine.ministry_bureau) // No bureau mapped in, no ministries to be had.
		councillor.mind?.AddSpell(new /obj/effect/proc_holder/spell/self/petition_ministry, councillor)

/datum/outfit/job/roguetown/councillor/office/chamberlain/pre_equip(mob/living/carbon/human/councillor)
	..()
	backpack_contents = list(
		/obj/item/needle = 1,
		/obj/item/natural/feather = 1,
		/obj/item/paper/scroll = 2,
	)

/datum/outfit/job/roguetown/councillor/office/magistrate/pre_equip(mob/living/carbon/human/councillor)
	..()
	backpack_contents = list(
		/obj/item/book/rogue/law = 1,
		/obj/item/natural/feather = 1,
		/obj/item/paper/scroll = 3,
	)

/datum/outfit/job/roguetown/councillor/office/envoy/pre_equip(mob/living/carbon/human/councillor)
	..()
	id = /obj/item/clothing/ring/signet
	backpack_contents = list(
		/obj/item/natural/feather = 1,
		/obj/item/paper/scroll = 2,
	)

/datum/outfit/job/roguetown/councillor/office/taster/pre_equip(mob/living/carbon/human/councillor)
	..()
	backpack_contents = list(
		/obj/item/reagent_containers/glass/bottle/rogue/antidote = 2,
	)

/datum/outfit/job/roguetown/councillor/office/thaumaturge/pre_equip(mob/living/carbon/human/councillor)
	..()
	backr = /obj/item/rogueweapon/woodstaff/implement
	backpack_contents = list(
		/obj/item/rogueweapon/spellbook = 1,
		/obj/item/chalk = 1,
		/obj/item/natural/feather = 1,
		/obj/item/paper/scroll = 2,
	)

/datum/outfit/job/roguetown/councillor/office/works/pre_equip(mob/living/carbon/human/councillor)
	..()
	beltr = /obj/item/rogueweapon/hammer/iron
	backpack_contents = list(
		/obj/item/rogueweapon/huntingknife/idagger/steel = 1,
		/obj/item/rogueweapon/chisel = 1,
		/obj/item/rogueweapon/handsaw = 1,
		/obj/item/roguekey/walls = 1,
	)
