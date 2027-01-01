/datum/advclass/templar/monk
	name = "Monk"
	tutorial = "You are a monk of the Church, trained in pugilism and acrobatics. You bear no armor but your faith, and your hands are lethal weapons in service to your God."
	outfit = /datum/outfit/job/roguetown/templar/monk
	category_tags = list(CTAG_TEMPLAR)
	allowed_races = ALL_BUT_BLOODLESS
	subclass_languages = list(/datum/language/grenzelhoftian)
	traits_applied = list(TRAIT_CIVILIZEDBARBARIAN, TRAIT_CICERONE, TRAIT_BLOOD_RESISTANCE, TRAIT_IGNOREDAMAGESLOWDOWN, TRAIT_NOPAINSTUN)
	subclass_stats = list(
		STATKEY_STR = 3,
		STATKEY_WIL = 3,
		STATKEY_CON = 3,
		STATKEY_INT = -1,
		STATKEY_SPD = -1,
	)
	subclass_skills = list(
		/datum/skill/combat/unarmed = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/wrestling = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/knives = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/athletics = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/swimming = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/climbing = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/reading = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/sneaking = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/cooking = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/medicine = SKILL_LEVEL_APPRENTICE,
		/datum/skill/magic/holy = SKILL_LEVEL_JOURNEYMAN,
	)
	subclass_stashed_items = list(
		"The Verses and Acts of the Ten" = /obj/item/book/rogue/bibble,
	)

/datum/outfit/job/roguetown/templar/monk
	job_bitflag = BITFLAG_HOLY_WARRIOR

/datum/outfit/job/roguetown/templar/monk/pre_equip(mob/living/carbon/human/H)
	..()
	head = /obj/item/clothing/head/roguetown/headband/monk
	neck = /obj/item/clothing/neck/roguetown/coif/padded
	armor = /obj/item/clothing/suit/roguetown/armor/leather/studded/cuirbouilli
	shirt = /obj/item/clothing/suit/roguetown/shirt/robe/monk/holy
	wrists = /obj/item/clothing/wrists/roguetown/bracers/cloth/monk
	gloves = /obj/item/clothing/gloves/roguetown/bandages/weighted
	pants = /obj/item/clothing/under/roguetown/heavy_leather_pants
	belt = /obj/item/storage/belt/rogue/leather/rope/upgraded
	beltr = /obj/item/storage/keyring/churchie
	shoes = /obj/item/clothing/shoes/roguetown/boots/footwraps/padded
	id = /obj/item/clothing/ring/silver
	backl = /obj/item/storage/backpack/rogue/satchel
	backpack_contents = list(
		/obj/item/storage/belt/rogue/pouch/coins/mid = 1,
		/obj/item/ritechalk = 1,
		/obj/item/rope/chain = 1,
	)
	switch(H.patron?.type)
		if(/datum/patron/divine/astrata)
			mask = /obj/item/clothing/head/roguetown/roguehood/astrata
			cloak = /obj/item/clothing/cloak/templar/astratancleric
			beltl = /obj/item/clothing/neck/roguetown/psicross/astrata
		if(/datum/patron/divine/abyssor)
			mask = /obj/item/clothing/head/roguetown/roguehood/abyssor
			cloak = /obj/item/clothing/cloak/abyssortabard
			beltl = /obj/item/clothing/neck/roguetown/psicross/abyssor
		if(/datum/patron/divine/xylix)
			mask = /obj/item/clothing/head/roguetown/roguehood
			cloak = /obj/item/clothing/cloak/templar/xylix
			beltl = /obj/item/clothing/neck/roguetown/psicross/xylix
		if(/datum/patron/divine/dendor)
			mask = /obj/item/clothing/head/roguetown/dendormask
			cloak = /obj/item/clothing/cloak/tabard/crusader/dendor
			beltl = /obj/item/clothing/neck/roguetown/psicross/dendor
		if(/datum/patron/divine/necra)
			mask = /obj/item/clothing/head/roguetown/necrahood
			cloak = /obj/item/clothing/cloak/templar/necra
			beltl = /obj/item/clothing/neck/roguetown/psicross/necra
		if(/datum/patron/divine/pestra)
			mask = /obj/item/clothing/head/roguetown/roguehood/phys
			cloak = /obj/item/clothing/cloak/templar/pestra
			beltl = /obj/item/clothing/neck/roguetown/psicross/pestra
		if(/datum/patron/divine/eora)
			mask = /obj/item/clothing/head/roguetown/eoramask
			cloak = /obj/item/clothing/cloak/templar/eora
			beltl = /obj/item/clothing/neck/roguetown/psicross/eora
		if(/datum/patron/divine/noc)
			mask = /obj/item/clothing/head/roguetown/nochood
			cloak = /obj/item/clothing/cloak/tabard/crusader/noc
			beltl = /obj/item/clothing/neck/roguetown/psicross/noc
		if(/datum/patron/divine/ravox)
			mask = /obj/item/clothing/head/roguetown/roguehood/ravox
			cloak = /obj/item/clothing/cloak/templar/ravox
			beltl = /obj/item/clothing/neck/roguetown/psicross/ravox
		if(/datum/patron/divine/malum)
			mask = /obj/item/clothing/head/roguetown/roguehood
			cloak = /obj/item/clothing/cloak/templar/malum
			beltl = /obj/item/clothing/neck/roguetown/psicross/malum
		if(/datum/patron/old_god)
			beltl = /obj/item/clothing/neck/roguetown/psicross
	H.cmode_music = 'sound/music/cmode/church/combat_reckoning.ogg'

	var/datum/devotion/C = new /datum/devotion(H, H.patron)
	C.grant_miracles(H, cleric_tier = CLERIC_T2, passive_gain = CLERIC_REGEN_MINOR, devotion_limit = CLERIC_REQ_2)

/datum/outfit/job/roguetown/templar/monk/choose_loadout(mob/living/carbon/human/H)
	. = ..()
	if(!H.mind)
		return

	var/list/weapons = list("Katar", "Knuckledusters", "Quarterstaff")
	if(H.patron?.type == /datum/patron/divine/eora)
		weapons += "Close Caress"
	if(H.patron?.type == /datum/patron/divine/abyssor)
		weapons += "Barotrauma"
	if(H.patron?.type == /datum/patron/divine/ravox)
		weapons += list("Arbiter", "Judge and Jury")
	if(H.patron?.type == /datum/patron/divine/astrata)
		weapons += "Solar Scepter"
	if(H.patron?.type == /datum/patron/divine/noc)
		weapons += "Lunar Crescent"
	var/weapon_choice = input(H, "Choose your weapon.", "TAKE UP THE DISCIPLE'S ARMS") as anything in weapons
	switch(weapon_choice)
		if("Katar")
			H.put_in_hands(new /obj/item/rogueweapon/katar(H))
		if("Knuckledusters")
			H.put_in_hands(new /obj/item/clothing/gloves/roguetown/knuckles(H))
		if("Close Caress")
			H.put_in_hands(new /obj/item/clothing/gloves/roguetown/knuckles/eora(H))
		if("Barotrauma")
			H.put_in_hands(new /obj/item/rogueweapon/katar/abyssor(H))
		if("Arbiter")
			H.put_in_hands(new /obj/item/rogueweapon/handclaw/ravox(H))
		if("Judge and Jury")
			H.put_in_hands(new /obj/item/clothing/gloves/roguetown/knuckles/ravox(H))
		if("Quarterstaff")
			H.put_in_hands(new /obj/item/rogueweapon/woodstaff/quarterstaff/steel(H))
			H.adjust_skillrank_up_to(/datum/skill/combat/staves, SKILL_LEVEL_EXPERT, TRUE)
			H.change_stat(STATKEY_PER, 1)
			H.change_stat(STATKEY_INT, 1)
		if("Solar Scepter")
			H.put_in_hands(new /obj/item/rogueweapon/woodstaff/quarterstaff/steel/astrata(H))
			H.adjust_skillrank_up_to(/datum/skill/combat/staves, SKILL_LEVEL_EXPERT, TRUE)
			H.change_stat(STATKEY_PER, 1)
			H.change_stat(STATKEY_INT, 1)
		if("Lunar Crescent")
			H.put_in_hands(new /obj/item/rogueweapon/woodstaff/quarterstaff/steel/noc(H))
			H.adjust_skillrank_up_to(/datum/skill/combat/staves, SKILL_LEVEL_EXPERT, TRUE)
			H.change_stat(STATKEY_PER, 1)
			H.change_stat(STATKEY_INT, 1)

	var/list/techniques = list("Dropkick - Pushback + Extra Damage", "Chokeslam - Stamina Damage", "Stunner - Dazed Debuff", "Headbutt - Vulnerable Debuff")
	var/technique_choice = input(H, "Choose your wrestling technique.", "TOSS THEM") as anything in techniques
	switch(technique_choice)
		if("Dropkick - Pushback + Extra Damage")
			H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/dropkick)
		if("Chokeslam - Stamina Damage")
			H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/chokeslam)
		if("Stunner - Dazed Debuff")
			H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/stunner)
		if("Headbutt - Vulnerable Debuff")
			H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/headbutt)
