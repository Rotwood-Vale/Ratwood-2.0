/datum/advclass/wretch/mistwalker
	name = "Mistwalker" //works
	tutorial = "Hailing from Kazengun you were once a sacred guardian, dedicating your lyfe to protecting your chosen shrine of the gods against brigands and fiends from beyond alike... now? Your sacred home has fallen, claimed by ruinous forces and you are banished to wander the realm. What will you find in your search for purpose?"
	allowed_sexes = list(MALE, FEMALE)
	allowed_races = ALL_BUT_BLOODLESS
	allowed_patrons = ALL_PATRONS 
	outfit = /datum/outfit/job/roguetown/wretch/mistwalker
	subclass_languages = list(/datum/language/kazengunese)
	class_select_category = CLASS_CAT_WARRIOR
	category_tags = list(CTAG_WRETCH)
	traits_applied = list(TRAIT_NOPAINSTUN, TRAIT_JOURNEYS_END, TRAIT_BOGWALKER)
	maximum_possible_slots = 2 //you probably don't want many of these

	cmode_music = 'sound/music/combat_Kazengun_Firestorm.ogg'
	subclass_stats = list(
		STATKEY_STR = 2,
		STATKEY_CON = 1,
		STATKEY_INT = 2,
		STATKEY_WIL = 1,
	)
	subclass_skills = list(
		/datum/skill/combat/polearms = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/axes = SKILL_LEVEL_JOURNEYMAN, 
		/datum/skill/combat/swords = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/knives = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/wrestling = SKILL_LEVEL_JOURNEYMAN, //do NOT buff this
		/datum/skill/misc/swimming = SKILL_LEVEL_EXPERT,
		/datum/skill/combat/bows = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/unarmed = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/athletics = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/climbing = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/medicine = SKILL_LEVEL_JOURNEYMAN, //you'll get real familiar with bleeding
		/datum/skill/labor/butchering = SKILL_LEVEL_JOURNEYMAN, //flavour and useful for making armour
		/datum/skill/misc/reading = SKILL_LEVEL_NOVICE, //social outcast but can still read protective charms
	)
	subclass_stashed_items = list(
		"Sewing Kit" =  /obj/item/repair_kit,
	)
	extra_context = "This subclass gains additional stat points from weapon selection, and is race-limited from: Constructs and Ooze."
	adv_stat_ceiling = list(STAT_STRENGTH = 15, STAT_INTELLIGENCE = 14, STAT_WILLPOWER = 14) //grapplebeast/feintbeast protection. trust the plan.

/datum/advclass/wretch/mistwalker/check_requirements(mob/living/carbon/human/H)
	if(H.client?.prefs?.read_preference(/datum/preference/origin) != /datum/origin/kazengun)
		return FALSE
	return ..()

/datum/outfit/job/roguetown/wretch/mistwalker/pre_equip(mob/living/carbon/human/H)
	..()
	to_chat(H, span_warning("Failed in your duty, outcast from whence you came you wander. Only the steel in your hand can be trusted."))

	head = /obj/item/clothing/head/roguetown/mentorhat
	mask = /obj/item/clothing/mask/rogue/facemask/steel/kazengun //let them have this
	neck = /obj/item/clothing/neck/roguetown/leather
	wrists = /obj/item/clothing/wrists/roguetown/bracers/leather/heavy
	cloak = /obj/item/clothing/cloak/eastcloak1
	belt = /obj/item/storage/belt/rogue/leather/black
	beltl = /obj/item/storage/belt/rogue/pouch/coins/poor
	backl = /obj/item/storage/backpack/rogue/satchel
	backpack_contents = list(
		/obj/item/rogueweapon/huntingknife/idagger/steel/kazengun = 1,
		/obj/item/flashlight/flare/torch/lantern/prelit = 1,
		/obj/item/rope/chain = 1,
		/obj/item/rogueweapon/scabbard/sheath/kazengun = 1,
		/obj/item/reagent_containers/glass/bottle/alchemical/healthpot = 1,	//Small health vial
		)
	if(H.mind)
		var/armor_options = list("The Land. (Thick Blood, Enchanted Inks)", "The Forest. (Thick Blood, Ceremonial Robes)", "The River. (Dodge Expert, Ceremonial Robes)")
		var/armor_choice = input(H, "Remember where you walked.", "A HOME FORGOTTEN") as anything in armor_options
		var/weapons = list("Ssangsudo +1 STR +2 PER", "Kanabo +2 STR", "Naginata +1 STR +2 PER", "Hwando +1 SPD", "Kodachi +1 SPD", "Longbow +2 PER", "Nodachi +1 STR +2 PER")
		var/weapon_choice = input(H, "Cling tightly to fate.", "EMBERS REMAINING") as anything in weapons
		H.set_blindness(0)
		H.mind.AddSpell(new /obj/effect/proc_holder/spell/self/bloodlet)
		switch(armor_choice)
			if("The Land. (Thick Blood, Enchanted Inks)")
				armor = /obj/item/clothing/suit/roguetown/armor/manual/meditation/body/easttats/mistwalker //another chest-only leather armor.
				shirt = /obj/item/clothing/suit/roguetown/armor/manual/meditation/chest/easttats/mistwalker //a full-body leather armor with 150% integ.
				if(H.dna.species.type in NON_DWARVEN_RACE_TYPES) //We REALLY need short sprites
					pants = /obj/item/clothing/under/roguetown/heavy_leather_pants/kazengun/black
					gloves = /obj/item/clothing/gloves/roguetown/eastgloves1
					shoes = /obj/item/clothing/shoes/roguetown/armor/rumaclan
				else
					pants = /obj/item/clothing/under/roguetown/heavy_leather_pants
					gloves = /obj/item/clothing/gloves/roguetown/angle
					shoes = /obj/item/clothing/shoes/roguetown/boots/leather/reinforced
				ADD_TRAIT(H, TRAIT_BLOOD_RESISTANCE, TRAIT_GENERIC)
				ADD_TRAIT(H, TRAIT_IGNOREDAMAGESLOWDOWN, TRAIT_GENERIC)
				to_chat(H, span_warning("Unyielding, lyke the earth."))
			if("The Forest. (Thick Blood, Ceremonial Robes)")
				shirt = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy/black
				if(H.dna.species.type in NON_DWARVEN_RACE_TYPES) //dwarves like to blow up my patience
					armor = /obj/item/clothing/suit/roguetown/armor/basiceast/mentorsuit
					pants = /obj/item/clothing/under/roguetown/heavy_leather_pants/kazengun/black
					gloves = /obj/item/clothing/gloves/roguetown/eastgloves1
					shoes = /obj/item/clothing/shoes/roguetown/armor/rumaclan
				else
					armor = /obj/item/clothing/suit/roguetown/armor/leather/heavy/jacket/black
					pants = /obj/item/clothing/under/roguetown/heavy_leather_pants
					gloves = /obj/item/clothing/gloves/roguetown/angle
					shoes = /obj/item/clothing/shoes/roguetown/boots/leather/reinforced 
				ADD_TRAIT(H, TRAIT_BLOOD_RESISTANCE, TRAIT_GENERIC)
				ADD_TRAIT(H, TRAIT_IGNOREDAMAGESLOWDOWN, TRAIT_GENERIC)
				to_chat(H, span_warning("Sturdy and flexible, lyke the trees."))
			if("The River. (Dodge Expert, Ceremonial Robes)") //enduring dexpert? spicy. no thick blood, lyfe on the edge.
				shirt = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy/black
				if(H.dna.species.type in NON_DWARVEN_RACE_TYPES) //MAKE IT STOOOOOOOP
					armor = /obj/item/clothing/suit/roguetown/armor/basiceast/mentorsuit
					pants = /obj/item/clothing/under/roguetown/heavy_leather_pants/kazengun/black
					gloves = /obj/item/clothing/gloves/roguetown/eastgloves1
					shoes = /obj/item/clothing/shoes/roguetown/armor/rumaclan
				else
					armor = /obj/item/clothing/suit/roguetown/armor/leather/heavy/jacket/black
					pants = /obj/item/clothing/under/roguetown/heavy_leather_pants
					gloves = /obj/item/clothing/gloves/roguetown/angle
					shoes = /obj/item/clothing/shoes/roguetown/boots/leather/reinforced
				ADD_TRAIT(H, TRAIT_DODGEEXPERT, TRAIT_GENERIC)
				H.change_stat(STATKEY_SPD, 1) //dexpert needs 11 SPD to function, even if you don't pick a race, statpack or weapon with it
				H.change_stat(STATKEY_STR, -1)
				to_chat(H, span_warning("Flowing, lyke water."))
		switch(weapon_choice)
			if("Ssangsudo +1 STR +2 PER")
				H.adjust_skillrank_up_to(/datum/skill/combat/swords, SKILL_LEVEL_EXPERT, TRUE)
				r_hand = /obj/item/rogueweapon/sword/long/kriegmesser/ssangsudo
				beltr = /obj/item/rogueweapon/scabbard/sword/kazengun/noparry
				H.change_stat(STATKEY_STR, 1)
				H.change_stat(STATKEY_PER, 2)
			if("Kanabo +2 STR")
				H.adjust_skillrank_up_to(/datum/skill/combat/maces, SKILL_LEVEL_EXPERT, TRUE)
				r_hand = /obj/item/rogueweapon/mace/goden/kanabo
				backr = /obj/item/rogueweapon/scabbard/gwstrap
				H.change_stat(STATKEY_STR, 2)
			if("Naginata +1 STR +2 PER")
				H.adjust_skillrank_up_to(/datum/skill/combat/polearms, SKILL_LEVEL_EXPERT, TRUE)
				r_hand = /obj/item/rogueweapon/spear/naginata
				backr = /obj/item/rogueweapon/scabbard/gwstrap
				H.change_stat(STATKEY_STR, 1)
				H.change_stat(STATKEY_PER, 2)
			if("Hwando +1 SPD")
				H.adjust_skillrank_up_to(/datum/skill/combat/swords, SKILL_LEVEL_EXPERT, TRUE)
				r_hand = /obj/item/rogueweapon/sword/sabre/mulyeog
				beltr = /obj/item/rogueweapon/scabbard/sword/kazengun
				H.change_stat(STATKEY_SPD, 1)
			if("Kodachi +1 SPD")
				H.adjust_skillrank_up_to(/datum/skill/combat/swords, SKILL_LEVEL_EXPERT, TRUE)
				r_hand = /obj/item/rogueweapon/sword/short/kazengun
				beltr = /obj/item/rogueweapon/scabbard/sword/kazengun/kodachi
				H.change_stat(STATKEY_SPD, 1)
			if("Longbow +2 PER") //has a dagger for melee
				H.adjust_skillrank_up_to(/datum/skill/combat/bows, SKILL_LEVEL_EXPERT, TRUE)
				r_hand = /obj/item/gun/ballistic/revolver/grenadelauncher/bow/longbow
				beltr = /obj/item/quiver/arrows
				H.change_stat(STATKEY_PER, 2)
			if("Nodachi +1 STR +2 PER")
				H.adjust_skillrank_up_to(/datum/skill/combat/swords, SKILL_LEVEL_EXPERT, TRUE)
				r_hand = /obj/item/rogueweapon/greatsword/nodachi
				backr = /obj/item/rogueweapon/scabbard/gwstrap/nodachi
				H.change_stat(STATKEY_STR, 1)
				H.change_stat(STATKEY_PER, 2)
		wretch_select_bounty(H)

/obj/effect/proc_holder/spell/self/bloodlet
	source_aspect = /datum/magic_aspect/pseudo/mistwalker
	name = "Red Tides"
	desc = "Take a brief moment to open yourself up to the flow of battle, both in body and mynd. Allow the raging tides of blood to wash through you and embrace the current driven by its dissipation. Teetering on the edge of sanity and heresy, Gaiyuke will find no joy in your suffering, only the resolve to see it through."
	antimagic_allowed = TRUE
	clothes_req = FALSE
	chargetime = 3 SECONDS
	recharge_time = 3 MINUTES
	invocations = list("surrenders their lyfeblood to the tide of battle!")
	invocation_type = "emote"

/obj/effect/proc_holder/spell/self/bloodlet/cast(mob/living/carbon/human/user)
	. = ..()
	var/bloodbuff_duration = 15 SECONDS
	if(!ishuman(user))
		revert_cast()
		return FALSE
	if(user.get_blood_volume() <= BLOOD_VOLUME_OKAY) //336
		to_chat(user, span_warning("I can't let go of more willingly!"))
		revert_cast()
		return FALSE
	if(!do_after(user, 3 SECONDS, TRUE, null, TRUE, null, FALSE, FALSE, TRUE))
		to_chat(user, span_warning("Action interrupted!"))
		revert_cast()
		return FALSE
	user.set_blood_volume(max(user.get_blood_volume()-150, BLOOD_VOLUME_BAD)) //226 - do not change this, this is to prevent self T3 activation
	user.apply_status_effect(/datum/status_effect/buff/empowered_strike, bloodbuff_duration)
	to_chat(user, span_notice("Calm as the mountain lake. Inevitable as the raging tides."))
	playsound(user, 'sound/combat/hits/bladed/genthrust (1).ogg', 100, TRUE)
	return TRUE

/obj/item/clothing/suit/roguetown/armor/leather/heavy/jacket/black
	color = CLOTHING_BLACK
/obj/item/clothing/under/roguetown/heavy_leather_pants/kazengun/black
	color = CLOTHING_BLACK
/obj/item/clothing/suit/roguetown/armor/gambeson/heavy/black
	color = CLOTHING_BLACK
