/datum/advclass/templar/spellfist
	name = "Ascetic"
	tutorial = "You forsook everything, wealth, status, armor and weapons, all in the pursuit of your God's worship. However, you are no acolyte, clutching at a quivering amulet, no churchling baking bread or brewing wine... You are an Ascetic, the pummeling arms of the Gods. Though you lack the more noble arms of your brethren templars, you make up for it through sheer FAITH alone, in your GODS, YOURSELF and the sheer onslaught of strikes the enemies of the ten shall RECEIVE."
	outfit = /datum/outfit/job/roguetown/templar/spellfist
	category_tags = list(CTAG_TEMPLAR)
	allowed_races = ALL_BUT_BLOODLESS
	maximum_possible_slots = 2
	subclass_languages = list(/datum/language/grenzelhoftian)
	traits_applied = list(TRAIT_CIVILIZEDBARBARIAN, TRAIT_ARCYNE, TRAIT_IGNOREDAMAGESLOWDOWN)
	subclass_stats = list(
		STATKEY_STR = 2,
		STATKEY_WIL = 3,
		STATKEY_INT = 2,
		STATKEY_PER = 2,
		STATKEY_SPD = -1,
	)
	subclass_mage_aspects = list("mastery" = FALSE, "major" = 0, "minor" = 1, "utilities" = 4, ward = TRUE, "locked_aspects" = list(/datum/magic_aspect/autowardry))
	subclass_skills = list(
		/datum/skill/combat/wrestling = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/unarmed = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/arcyne = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/swimming = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/athletics = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/medicine = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/reading = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/magic/holy = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/magic/arcane = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/sneaking = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/stealing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/lockpicking = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/knives = SKILL_LEVEL_JOURNEYMAN,
	)
	subclass_stashed_items = list(
		"The Verses and Acts of the Ten" = /obj/item/book/rogue/bibble,
	)

/datum/outfit/job/roguetown/templar/spellfist
	job_bitflag = BITFLAG_HOLY_WARRIOR
	var/sidearm_selected

/datum/outfit/job/roguetown/templar/spellfist/Topic(href, href_list)
	. = ..()
	if(href_list["sidearm"])
		sidearm_selected = href_list["sidearm"]

/datum/outfit/job/roguetown/templar/spellfist/pre_equip(mob/living/carbon/human/H)
	..()
	head = /obj/item/clothing/head/roguetown/headband/monk
	neck = /obj/item/clothing/neck/roguetown/coif/padded
	armor = /obj/item/clothing/suit/roguetown/armor/leather/studded/cuirbouilli
	shirt = /obj/item/clothing/suit/roguetown/shirt/robe/monk/holy
	wrists = /obj/item/clothing/wrists/roguetown/bracers/cloth/monk
	gloves = /obj/item/clothing/gloves/roguetown/angle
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
		/obj/item/rogueweapon/spellbook = 1,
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
	if(H.patron?.holy_knife)
		backpack_contents += H.patron.holy_knife
		backpack_contents += /obj/item/rogueweapon/scabbard/sheath
	if(H.mind)
		var/datum/action/cooldown/spell/fist_of_psydon/fist_spell = new
		var/datum/action/cooldown/spell/grasp_of_psydon/grasp_spell = new
		var/datum/action/cooldown/spell/storm_of_psydon/storm_spell = new
		if(H.patron)
			fist_spell.name = "Fist of [H.patron.name]"
			grasp_spell.name = "Grasp of [H.patron.name]"
			storm_spell.name = "Storm of [H.patron.name]"
		H.mind.AddSpell(fist_spell)
		H.mind.AddSpell(grasp_spell)
		H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/shadowstep)
		H.mind.AddSpell(storm_spell)
		H.mind.AddSpell(new /datum/action/cooldown/spell/empower_weapon)
		H.mind.AddSpell(blade_spell)
		H.mind.AddSpell(new /datum/action/cooldown/spell/mending)

	var/datum/status_effect/buff/arcyne_momentum/momentum = H.apply_status_effect(/datum/status_effect/buff/arcyne_momentum)
	if(momentum)
		momentum.set_chant("unarmed")

	sidearm_selected = null
	var/chant_html = get_spellfist_chant_html(src, H)
	H << browse(chant_html, "window=spellfist_tutorial;size=650x700")
	onclose(H, "spellfist_tutorial", src)

	var/open_time = world.time
	while(!sidearm_selected && world.time - open_time < 5 MINUTES)
		stoplag(1)
	H << browse(null, "window=spellfist_tutorial")

	if(!sidearm_selected)
		sidearm_selected = "katar"

	H.cmode_music = 'sound/music/cmode/church/combat_reckoning.ogg'

	var/datum/devotion/C = new /datum/devotion(H, H.patron)
	C.grant_miracles(H, cleric_tier = CLERIC_T2, passive_gain = CLERIC_REGEN_MINOR, devotion_limit = CLERIC_REQ_2)

/datum/outfit/job/roguetown/templar/spellfist/choose_loadout(mob/living/carbon/human/H)
	. = ..()
	var/sidearm_name = sidearm_selected == "knuckledusters" ? "Knuckledusters" : "Katar"
	var/keep_sidearm = "Keep selected [sidearm_name]"
	var/list/weapons = list(keep_sidearm, "Quarterstaff")
	if(sidearm_selected == "knuckledusters")
		switch(H.patron?.type)
			if(/datum/patron/divine/eora)
				weapons += "Close Caress"
			if(/datum/patron/divine/ravox)
				weapons += "Judge and Jury"
	else
		switch(H.patron?.type)
			if(/datum/patron/divine/abyssor)
				weapons += "Barotrauma"
			if(/datum/patron/divine/ravox)
				weapons += "Arbiter"
	switch(H.patron?.type)
		if(/datum/patron/divine/astrata)
			weapons += "Solar Scepter"
		if(/datum/patron/divine/noc)
			weapons += "Lunar Crescent"

	var/weapon_choice = input(H, "Choose your weapon.", "TAKE UP THE ASCETIC'S ARMS") as anything in weapons
	if(!weapon_choice)
		weapon_choice = keep_sidearm
	if(weapon_choice == keep_sidearm)
		if(sidearm_selected == "knuckledusters")
			H.put_in_hands(new /obj/item/clothing/gloves/roguetown/knuckles(H))
		else
			H.put_in_hands(new /obj/item/rogueweapon/katar(H))
	else
		switch(weapon_choice)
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
			if("Solar Scepter")
				H.put_in_hands(new /obj/item/rogueweapon/woodstaff/quarterstaff/steel/astrata(H))
				H.adjust_skillrank_up_to(/datum/skill/combat/staves, SKILL_LEVEL_EXPERT, TRUE)
			if("Lunar Crescent")
				H.put_in_hands(new /obj/item/rogueweapon/woodstaff/quarterstaff/steel/noc(H))
				H.adjust_skillrank_up_to(/datum/skill/combat/staves, SKILL_LEVEL_EXPERT, TRUE)

	var/list/vows = list("Vow of Might (+2 STR, -1 SPD)", "Vow of Swiftness (+3 SPD, -3 STR)")
	var/vow_choice = input(H, "Choose your VOW.", "TEMPER BODY AND WILL") as anything in vows
	switch(vow_choice)
		if("Vow of Might (+2 STR, -1 SPD)")
			ADD_TRAIT(H, TRAIT_BLOOD_RESISTANCE, TRAIT_GENERIC)
		if("Vow of Swiftness (+3 SPD, -3 STR)")
			H.change_stat(STATKEY_SPD, 3)
			H.change_stat(STATKEY_STR, -3)
			ADD_TRAIT(H, TRAIT_DODGEEXPERT, TRAIT_GENERIC)
