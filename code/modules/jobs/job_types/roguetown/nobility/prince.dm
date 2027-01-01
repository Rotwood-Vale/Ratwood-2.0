/datum/job/roguetown/prince
	title = "Prince"
	f_title = "Princess"
	flag = PRINCE
	department_flag = NOBLEMEN
	faction = "Station"
	total_positions = 2
	spawn_positions = 2
	f_title = "Princess"
	allowed_races = RACES_TOLERATED_UP //the duke isn't giving up their throne to a goblin
	allowed_sexes = list(MALE, FEMALE)
	allowed_ages = list(AGE_ADULT)
	advclass_cat_rolls = list(CTAG_HEIR = 20)

	tutorial = "You've never felt the gnawing of the winter, never known the bite of hunger and certainly have never known a honest day's work. You are as free as any bird in the sky, and you may revel in your debauchery for as long as your parents remain upon the throne: But someday you'll have to grow up, and that will be the day your carelessness will cost you more than a few mammons."

	display_order = JDO_PRINCE
	give_bank_account = 30
	noble_income = 20
	min_pq = 1
	max_pq = null
	round_contrib_points = 3
	social_rank = SOCIAL_RANK_ROYAL
	cmode_music = 'sound/music/combat_noble.ogg'
	virtue_restrictions = list(/datum/virtue/utility/blacksmith, /datum/virtue/utility/artificer, /datum/virtue/utility/tailor, /datum/virtue/utility/mining)
	quirk_restrictions = list(/datum/quirk/noble)
	job_traits = list(TRAIT_NOBLE)
	job_subclasses = list(
		/datum/advclass/heir/daring,
		/datum/advclass/heir/bookworm,
		/datum/advclass/heir/aristocrat,
		/datum/advclass/heir/inbred,
		/datum/advclass/heir/scamp
	)

/datum/outfit/job/roguetown/heir/pre_equip(mob/living/carbon/human/heir)
	..()
	add_verb(heir, /mob/living/carbon/human/proc/declarechampion)
	add_verb(heir, /mob/living/carbon/human/proc/rallychampion)
	heir.mind?.special_items["Gem-encrusted Crown"] = /obj/item/clothing/head/roguetown/nyle/consortcrown

/datum/advclass/heir/daring
	name = "Daring Twit"
	tutorial = "You're a somebody, someone important. It only makes sense you want to make a name for yourself, to gain your own glory so people see how great you really are beyond your bloodline. Plus, if you're beloved by the people for your exploits you'll be chosen! Probably. Shame you're as useful and talented as a squire, despite your delusions to the contrary."
	outfit = /datum/outfit/job/roguetown/heir/daring
	category_tags = list(CTAG_HEIR)
	traits_applied = list(TRAIT_MEDIUMARMOR)
	subclass_stats = list(
		STATKEY_STR = 1,
		STATKEY_PER = 1,
		STATKEY_CON = 1,
		STATKEY_SPD = 1,
		STATKEY_LCK = 1,
	)
	pure_heart = TRUE
	subclass_skills = list(
		/datum/skill/combat/maces = SKILL_LEVEL_NOVICE,
		/datum/skill/combat/bows = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/crossbows = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/swords = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/shields = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/wrestling = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/unarmed = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/knives = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/athletics = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/riding = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/reading = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/hunting = SKILL_LEVEL_APPRENTICE,
	)

/datum/outfit/job/roguetown/heir/daring/pre_equip(mob/living/carbon/human/heir)
	..()
	head = /obj/item/clothing/head/roguetown/circlet
	if(should_wear_masc_clothes(heir))
		shirt = /obj/item/clothing/suit/roguetown/armor/leather/newkeep/heir
	if(should_wear_femme_clothes(heir))
		shirt = /obj/item/clothing/suit/roguetown/armor/leather/newkeep/heiress
	armor = /obj/item/clothing/suit/roguetown/armor/gambeson/lord/heavy
	pants = /obj/item/clothing/under/roguetown/tights
	shoes = /obj/item/clothing/shoes/roguetown/boots/nobleboot
	belt = /obj/item/storage/belt/rogue/leather/plaquegold/steward
	l_hand = /obj/item/rogueweapon/sword/sabre
	beltl = /obj/item/rogueweapon/scabbard/sword/royal
	beltr = /obj/item/storage/keyring/heir
	neck = /obj/item/storage/belt/rogue/pouch/coins/rich
	backr = /obj/item/storage/backpack/rogue/satchel
	backl = /obj/item/rogueweapon/shield/buckler
	if(SSmapping.current_map.map_name == "Desert Town")
		cloak = /obj/item/clothing/cloak/raincloak/amir
		shoes = /obj/item/clothing/shoes/roguetown/gladiator
		armor = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy/zyb
		if(should_wear_masc_clothes(heir))
			head = /obj/item/clothing/head/roguetown/sultan/amir
			mask = /obj/item/clothing/head/roguetown/circlet
			shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt
			belt = /obj/item/storage/belt/rogue/leather/cloth/sash/yellow
			pants = /obj/item/clothing/under/roguetown/sirwal/fancy/red
		if(should_wear_femme_clothes(heir))
			shirt = /obj/item/clothing/suit/roguetown/shirt/dress/amiradress
			pants = /obj/item/clothing/under/roguetown/thong
			mask = /obj/item/clothing/mask/rogue/exoticsilkmask/red
			belt = /obj/item/storage/belt/rogue/leather/exoticsilkbelt/skirtred
			head = /obj/item/clothing/head/roguetown/circlet

/datum/advclass/heir/bookworm
	name = "Introverted Bookworm"
	tutorial = "Despite your standing, sociability is not your strong suit, and you have kept mostly to yourself and your books. This hardly makes you a favourite among the lords and ladies of the court, and an exit from your room is often met with amusement from nobility and servants alike. At least you're always welcome in the mage's tower."
	outfit = /datum/outfit/job/roguetown/heir/bookworm
	traits_applied = list(TRAIT_ARCYNE, TRAIT_GOODWRITER, TRAIT_MAGEDEXTERITY, TRAIT_INTELLECTUAL) //As it turns out, Battlemage Princess DID become a prevalent problem.
	category_tags = list(CTAG_HEIR)
	virtue_restrictions = list(/datum/virtue/combat/tough_hide)
	subclass_stats = list(
		STATKEY_STR = -1,
		STATKEY_INT = 2,
		STATKEY_SPD = 1,
		STATKEY_CON = -1,
		STATKEY_LCK = 2,
	)
	pure_heart = TRUE
	subclass_mage_aspects = list("mastery" = FALSE, "major" = 0, "minor" = 2, "utilities" = 4)
	subclass_skills = list(
		/datum/skill/combat/staves = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/reading = SKILL_LEVEL_MASTER,
		/datum/skill/magic/arcane = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/crafting = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/alchemy = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/knives = SKILL_LEVEL_NOVICE,
	)

/datum/outfit/job/roguetown/heir/bookworm/pre_equip(mob/living/carbon/human/H)
	..()
	if(should_wear_masc_clothes(H))
		pants = /obj/item/clothing/under/roguetown/tights/random
		cloak = /obj/item/clothing/suit/roguetown/armor/longcoat
		armor = /obj/item/clothing/suit/roguetown/shirt/dress/royal/prince
		shirt = /obj/item/clothing/suit/roguetown/armor/leather/newkeep/heir
	if(should_wear_femme_clothes(H))
		shirt = /obj/item/clothing/suit/roguetown/armor/leather/newkeep/heiress
		armor = /obj/item/clothing/suit/roguetown/shirt/dress/royal/princess
	head = /obj/item/clothing/head/roguetown/circlet
	belt = /obj/item/storage/belt/rogue/leather/plaquegold/steward
	beltr = /obj/item/storage/keyring/heir
	beltl = /obj/item/rogueweapon/huntingknife/idagger/steel/special
	backr = /obj/item/storage/backpack/rogue/satchel
	backl = /obj/item/rogueweapon/woodstaff/implement/greater/blacksteel
	shoes = /obj/item/clothing/shoes/roguetown/boots/nobleboot
	mask = /obj/item/clothing/mask/rogue/spectacles
	neck = /obj/item/storage/belt/rogue/pouch/coins/rich
	backpack_contents = list(
		/obj/item/roguegem/amethyst = 1,
		/obj/item/rogueweapon/spellbook = 1,
		/obj/item/recipe_book/alchemy = 1,
		/obj/item/recipe_book/magic = 1,
		/obj/item/chalk = 1,
		)

	if(SSmapping.current_map.map_name == "Desert Town")
		cloak = /obj/item/clothing/cloak/raincloak/amir
		shoes = /obj/item/clothing/shoes/roguetown/gladiator
		if(should_wear_masc_clothes(H))
			head = /obj/item/clothing/head/roguetown/sultan/amir
			mask = /obj/item/clothing/head/roguetown/circlet
			shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt
			belt = /obj/item/storage/belt/rogue/leather/cloth/sash/yellow
			pants = /obj/item/clothing/under/roguetown/sirwal/fancy/red
		if(should_wear_femme_clothes(H))
			armor = /obj/item/clothing/suit/roguetown/shirt/dress/amiradress
			shirt = /obj/item/clothing/suit/roguetown/shirt/exoticsilkbra/red
			pants = /obj/item/clothing/under/roguetown/thong
			mask = /obj/item/clothing/mask/rogue/exoticsilkmask/red
			belt = /obj/item/storage/belt/rogue/leather/exoticsilkbelt/skirtred
			head = /obj/item/clothing/head/roguetown/circlet

/datum/advclass/heir/aristocrat
	name = "Sheltered Aristocrat"
	tutorial = "Life has been kind to you; you've an entire keep at your disposal, servants to wait on you, and a whole retinue of guards to guard you. You've nothing to prove; just live the good life and you'll be a lord someday, too. A lack of ambition translates into a lacking skillset beyond schooling, though, and your breaks from boredom consist of being a damsel or court gossip."
	outfit = /datum/outfit/job/roguetown/heir/aristocrat
	traits_applied = list(TRAIT_SEEPRICES, TRAIT_GOODLOVER, TRAIT_SEWING_EXPERT, TRAIT_EMPATH, TRAIT_ROYALSERVANT, TRAIT_BEAUTIFUL)
	category_tags = list(CTAG_HEIR)
	subclass_stats = list(
		STATKEY_PER = 2,
		STATKEY_STR = -1,
		STATKEY_INT = 2,
		STATKEY_LCK = 1,
		STATKEY_SPD = 1
	)
	pure_heart = TRUE
	subclass_skills = list(
		/datum/skill/combat/bows = SKILL_LEVEL_NOVICE,
		/datum/skill/combat/wrestling = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_NOVICE,
		/datum/skill/combat/crossbows = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/unarmed = SKILL_LEVEL_NOVICE,
		/datum/skill/combat/knives = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/riding = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/reading = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/cooking = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/sewing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/hunting = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/tanning = SKILL_LEVEL_JOURNEYMAN,
	)

/datum/outfit/job/roguetown/heir/aristocrat/pre_equip(mob/living/carbon/human/heir)
	..()
	head = /obj/item/clothing/head/roguetown/circlet
	wrists = /obj/item/storage/keyring/heir
	belt = /obj/item/storage/belt/rogue/leather/plaquegold/steward
	beltl = /obj/item/rogueweapon/huntingknife/scissors/steel
	beltr = /obj/item/quiver/bolts
	neck = /obj/item/storage/belt/rogue/pouch/coins/rich
	backr = /obj/item/storage/backpack/rogue/satchel
	backl = /obj/item/gun/ballistic/revolver/grenadelauncher/crossbow/slurbow
	id = /obj/item/clothing/ring/signet
	backpack_contents = list(
		/obj/item/needle,
		/obj/item/natural/bundle/fibers,
	)
	if(should_wear_masc_clothes(heir))
		pants = /obj/item/clothing/under/roguetown/tights
		shirt = /obj/item/clothing/suit/roguetown/shirt/dress/royal/prince
		belt = /obj/item/storage/belt/rogue/leather/plaquegold/steward
		shoes = /obj/item/clothing/shoes/roguetown/boots/nobleboot
	if(should_wear_femme_clothes(heir))
		belt = /obj/item/storage/belt/rogue/leather/plaquegold/steward
		head = /obj/item/clothing/head/roguetown/hennin
		armor = /obj/item/clothing/suit/roguetown/armor/silkcoat
		shirt = /obj/item/clothing/suit/roguetown/shirt/dress/royal/princess
		shoes = /obj/item/clothing/shoes/roguetown/shortboots
	if(SSmapping.current_map.map_name == "Desert Town")
		cloak = /obj/item/clothing/cloak/raincloak/amir
		shoes = /obj/item/clothing/shoes/roguetown/gladiator
		if(should_wear_masc_clothes(heir))
			head = /obj/item/clothing/head/roguetown/sultan/amir
			mask = /obj/item/clothing/head/roguetown/circlet
			shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt
			belt = /obj/item/storage/belt/rogue/leather/cloth/sash/yellow
			pants = /obj/item/clothing/under/roguetown/sirwal/fancy/red
		if(should_wear_femme_clothes(heir))
			armor = /obj/item/clothing/suit/roguetown/shirt/dress/amiradress
			shirt = /obj/item/clothing/suit/roguetown/shirt/exoticsilkbra/red
			pants = /obj/item/clothing/under/roguetown/thong
			mask = /obj/item/clothing/mask/rogue/exoticsilkmask/red
			belt = /obj/item/storage/belt/rogue/leather/exoticsilkbelt/skirtred
			head = /obj/item/clothing/head/roguetown/circlet

/datum/advclass/heir/inbred
	name = "Inbred wastrel"
	tutorial = "Your bloodline ensures Psydon smiles upon you by divine right, the blessing of nobility... until you were born, anyway. You are a child forsaken, and even though your body boils as you go about your day, your spine creaks, and your drooling form needs to be waited on tirelessly you are still considered more important then the peasant that keeps the town fed and warm. Remind them of that fact when your lungs are particularly pus free."
	outfit = /datum/outfit/job/roguetown/heir/inbred
	traits_applied = list(TRAIT_CRITICAL_WEAKNESS, TRAIT_NORUN, TRAIT_GOODLOVER, TRAIT_TOXIMMUNE, TRAIT_DECEIVING_MEEKNESS, TRAIT_NUTCRACKER)
	category_tags = list(CTAG_HEIR)
	//They already can't run, no need to do speed and torture their move speed.
	subclass_stats = list(
		STATKEY_STR = -2,
		STATKEY_PER = -2,
		STATKEY_INT = -2,
		STATKEY_CON = -2,
		STATKEY_WIL = -1,
		STATKEY_LCK = -2
	)
	pure_heart = TRUE
	subclass_skills = list(
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/riding = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/reading = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/cooking = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/sewing = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/tanning = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/alchemy = SKILL_LEVEL_JOURNEYMAN,
	)

/datum/outfit/job/roguetown/heir/inbred/pre_equip(mob/living/carbon/human/H)
	..()
	head = /obj/item/clothing/head/roguetown/circlet
	neck = /obj/item/storage/belt/rogue/pouch/coins/rich
	wrists = /obj/item/storage/keyring/heir
	belt = /obj/item/storage/belt/rogue/leather/plaquegold/steward
	beltl = /obj/item/rogueweapon/huntingknife/idagger/steel
	beltr = /obj/item/rogueweapon/scabbard/sheath/noble
	backr = /obj/item/storage/backpack/rogue/satchel
	id = /obj/item/clothing/ring/decrepit
	backpack_contents = list(
		/obj/item/reagent_containers/glass/bottle/rogue/berrypoison = 1,
		/obj/item/reagent_containers/glass/bottle/rogue/strongstampoison = 1,
		/obj/item/reagent_containers/glass/mortar = 1,
		/obj/item/pestle = 1)
	if(should_wear_masc_clothes(H))
		pants = /obj/item/clothing/under/roguetown/tights
		armor = /obj/item/clothing/suit/roguetown/shirt/dress/royal/prince
		shirt = /obj/item/clothing/suit/roguetown/armor/leather/newkeep/heir
		belt = /obj/item/storage/belt/rogue/leather/plaquegold/steward
		shoes = /obj/item/clothing/shoes/roguetown/boots/nobleboot
	if(should_wear_femme_clothes(H))
		belt = /obj/item/storage/belt/rogue/leather/plaquegold/steward
		head = /obj/item/clothing/head/roguetown/hennin
		armor = /obj/item/clothing/suit/roguetown/armor/silkcoat
		armor = /obj/item/clothing/suit/roguetown/shirt/dress/royal/princess
		shirt = /obj/item/clothing/suit/roguetown/armor/leather/newkeep/heiress
		shoes = /obj/item/clothing/shoes/roguetown/shortboots
	if(SSmapping.current_map.map_name == "Desert Town")
		cloak = /obj/item/clothing/cloak/raincloak/amir
		shoes = /obj/item/clothing/shoes/roguetown/gladiator
		if(should_wear_masc_clothes(H))
			head = /obj/item/clothing/head/roguetown/sultan/amir
			mask = /obj/item/clothing/head/roguetown/circlet
			shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt
			belt = /obj/item/storage/belt/rogue/leather/cloth/sash/yellow
			pants = /obj/item/clothing/under/roguetown/sirwal/fancy/red
			armor = null
		if(should_wear_femme_clothes(H))
			armor = /obj/item/clothing/suit/roguetown/shirt/dress/amiradress
			shirt = /obj/item/clothing/suit/roguetown/shirt/exoticsilkbra/red
			pants = /obj/item/clothing/under/roguetown/thong
			mask = /obj/item/clothing/mask/rogue/exoticsilkmask/red
			belt = /obj/item/storage/belt/rogue/leather/exoticsilkbelt/skirtred
			head = /obj/item/clothing/head/roguetown/circlet


/**
	Nettlesome Scamp subclass. Reworked into the black sheep of the ducal family.
	The family disgrace: a liar, a cheat and a petty thief with bathhouse friends and thieves' cant,
	but not a cloak-and-dagger rogue and not a combatant. Standard weighted +5 statline.
*/
/datum/advclass/heir/scamp
	name = "Nettlesome Scamp"
	tutorial = "Every noble house has one, and you are this one's. While your siblings were tutored in letters and the sword, you were learning to palm a coin, load a pair of dice and speak the cant of the town's lowest corners. The bathhouse knows you by name, and its debts and favors are worth more to you than any title. The court whispers that you will ruin the family. You intend to prove them wrong, or at least not get caught."
	outfit = /datum/outfit/job/roguetown/heir/scamp
	traits_applied = list(TRAIT_SEEPRICES, TRAIT_DECEIVING_MEEKNESS, TRAIT_GOODLOVER, TRAIT_CICERONE, TRAIT_LOADED_DICE)
	subclass_languages = list(/datum/language/thievescant)
	category_tags = list(CTAG_HEIR)
	subclass_stats = list(
		STATKEY_SPD = 2,
		STATKEY_INT = 2,
		STATKEY_PER = 1,
		STATKEY_LCK = 1,
		STATKEY_STR = -1,
	)
	pure_heart = TRUE
	subclass_skills = list(
		/datum/skill/misc/stealing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/sneaking = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/athletics = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/climbing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/lockpicking = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/knives = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/reading = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/riding = SKILL_LEVEL_APPRENTICE,
	)

/datum/outfit/job/roguetown/heir/scamp/pre_equip(mob/living/carbon/human/heir)
	..()
	head = /obj/item/clothing/head/roguetown/circlet
	neck = /obj/item/storage/keyring/heir
	belt = /obj/item/storage/belt/rogue/leather/plaquegold/steward
	beltl = /obj/item/storage/belt/rogue/pouch/coins/rich
	beltr = /obj/item/rogueweapon/huntingknife/idagger/steel
	backr = /obj/item/storage/backpack/rogue/satchel
	pants = /obj/item/clothing/under/roguetown/tights
	if(should_wear_masc_clothes(heir))
		shirt = /obj/item/clothing/suit/roguetown/armor/leather/newkeep/heir
	if(should_wear_femme_clothes(heir))
		shirt = /obj/item/clothing/suit/roguetown/armor/leather/newkeep/heiress
	shoes = /obj/item/clothing/shoes/roguetown/boots/nobleboot
	armor = /obj/item/clothing/suit/roguetown/armor/longcoat
	if(SSmapping.current_map.map_name == "Desert Town")
		cloak = /obj/item/clothing/cloak/raincloak/amir
		shoes = /obj/item/clothing/shoes/roguetown/gladiator
		if(should_wear_masc_clothes(heir))
			head = /obj/item/clothing/head/roguetown/sultan/amir
			mask = /obj/item/clothing/head/roguetown/circlet
			shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt
			belt = /obj/item/storage/belt/rogue/leather/cloth/sash/yellow
			pants = /obj/item/clothing/under/roguetown/sirwal/fancy/red
		if(should_wear_femme_clothes(heir))
			armor = /obj/item/clothing/suit/roguetown/shirt/dress/amiradress
			shirt = /obj/item/clothing/suit/roguetown/shirt/exoticsilkbra/red
			pants = /obj/item/clothing/under/roguetown/thong
			mask = /obj/item/clothing/mask/rogue/exoticsilkmask/red
			belt = /obj/item/storage/belt/rogue/leather/exoticsilkbelt/skirtred
			head = /obj/item/clothing/head/roguetown/circlet
	backpack_contents = list(
		/obj/item/storage/pill_bottle/dice = 1,
		/obj/item/reagent_containers/food/snacks/grown/rogue/swampweeddry = 2,
	)



/mob/living/carbon/human/proc/declarechampion()
	set name = "Declare Champion"
	set category = "RoleUnique.Noble"


	if(stat)
		return
	if(!mind)
		return

	if(!src.mind.champion)
		var/list/folksnearby = list()
		for(var/mob/living/carbon/human/newchampionpotential in (view(1)))
			folksnearby += newchampionpotential
		var/target = input(src, "Choose a champion") as null|anything in folksnearby
		if(istype(target, /mob/living/carbon))
			var/mob/living/carbon/guy = target
			if(!guy)
				return
			if(guy == src)
				return
			if(!guy.mind)
				return
			src.say("Be my Champion, [guy]!")
			var/prompt = alert(guy, "Do wish to be [src]'s Champion?", "Champion", "Yes", "No")
			if(prompt == "No")
				return

			guy.say("I serve you, [src]!")
			src.visible_message(span_warning("[src] begins tying the golden ribbon to [guy]'s wrist."))
			if(do_after(src, 10 SECONDS))
				src.visible_message(span_warning("[src] ties a golden ribbon to [guy]'s wrist."))
				guy.mind.ward = src
				src.mind.champion = guy
				var/datum/status_effect/buff/champion/new_champion = guy.apply_status_effect(/datum/status_effect/buff/champion)
				var/datum/status_effect/buff/ward/new_ward = src.apply_status_effect(/datum/status_effect/buff/ward)
				new_champion.ward = src
				new_ward.champion = guy

	else
		var/list/folksnearby = list()
		for(var/mob/living/carbon/human/championremoval in (view(1)))
			if(championremoval == src.mind.champion)
				folksnearby += championremoval
		var/mob/living/target = input(src, "Choose a champion") as null|anything in folksnearby
		if(!target)
			return

		else
			src.visible_message(span_warning("[src] begins untying the golden ribbon from [src.mind.champion]'s wrist."))
			if(do_after(src, 10 SECONDS))
				src.visible_message(span_warning("[src] unties a golden ribbon from [src.mind.champion]'s wrist."))
				src.say("I revoke your championship, [target]!")
				src.mind.champion = null
				if(target.has_status_effect(/datum/status_effect/buff/champion))
					target.remove_status_effect(/datum/status_effect/buff/champion)
				if(src.has_status_effect(/datum/status_effect/buff/ward))
					src.remove_status_effect(/datum/status_effect/buff/ward)


/datum/status_effect/buff/champion
	id = "heir_champion"
	alert_type = /atom/movable/screen/alert/status_effect/buff/champion
	/// The heir this champion has sworn to protect.
	var/mob/living/carbon/ward = null
	effectedstats = list(STATKEY_CON = 1, STATKEY_WIL = 1)
	duration = -1

/atom/movable/screen/alert/status_effect/buff/champion
	name = "Champion"
	desc = "I am a Chosen by a Heir!"
	icon_state = "buff"


/datum/status_effect/buff/champion/on_creation()
	addtimer(CALLBACK(src, PROC_REF(build_examine_text)), 5)
	return ..()

/// Sets the examine line naming whose champion this is. Delayed because the ward is assigned after creation.
/datum/status_effect/buff/champion/proc/build_examine_text()
	examine_text = "<font color='yellow'>SUBJECTPRONOUN is the Champion Of [owner.mind.ward.real_name]!</font>"

/datum/status_effect/buff/champion/tick()
	if(!ward || ward.stat == DEAD || !(ward in view(world.view, owner)))
		return
	owner.apply_status_effect(/datum/status_effect/buff/champion_near)
	if(!owner.has_stress_event(/datum/stressevent/champion))
		owner.add_stress(/datum/stressevent/champion)

/datum/status_effect/buff/champion/on_remove()
	. = ..()
	owner.remove_status_effect(/datum/status_effect/buff/champion_near)
	if(owner.mind)
		owner.mind.ward = null
	if(!ward)
		return
	ward.add_stress(/datum/stressevent/lostchampion)
	if(ward.mind)
		ward.mind.champion = null
	ward.remove_status_effect(/datum/status_effect/buff/ward)


/// Short bonus the champion keeps while their ward is in sight. Refreshed every tick by the champion buff.
/datum/status_effect/buff/champion_near
	id = "heir_champion_near"
	status_type = STATUS_EFFECT_REFRESH
	alert_type = /atom/movable/screen/alert/status_effect/buff/champion_near
	effectedstats = list(STATKEY_CON = 1, STATKEY_WIL = 1)
	duration = 3 SECONDS

/atom/movable/screen/alert/status_effect/buff/champion_near
	name = "Ward at Hand"
	desc = "My ward is in sight. None shall touch them."
	icon_state = "buff"


/// Granted to a champion who watches their ward die. Leaves permanent stress once it ends.
/datum/status_effect/buff/champion_vengeance
	id = "heir_champion_vengeance"
	alert_type = /atom/movable/screen/alert/status_effect/buff/champion_vengeance
	effectedstats = list(STATKEY_STR = 2, STATKEY_WIL = 2)
	duration = 3 MINUTES

/datum/status_effect/buff/champion_vengeance/on_remove()
	. = ..()
	to_chat(owner, span_userdanger("My fury fades, and only the shame is left. I failed them."))
	owner.add_stress(/datum/stressevent/ward_died)

/atom/movable/screen/alert/status_effect/buff/champion_vengeance
	name = "Vengeance"
	desc = "I have failed my ward. Their killer will not leave here alive."
	icon_state = "buff"


/datum/status_effect/buff/ward
	id = "heir_ward"
	alert_type = /atom/movable/screen/alert/status_effect/buff/ward
	/// The champion sworn to this heir.
	var/mob/living/carbon/champion = null
	effectedstats = list(STATKEY_LCK = 1, STATKEY_WIL = 1)
	duration = -1
	/// Stops the champion from being spammed with danger alerts while the ward is being beaten on.
	COOLDOWN_DECLARE(danger_alert_cooldown)
	/// Cooldown on the ward's Rally Champion verb.
	COOLDOWN_DECLARE(rally_cooldown)

/atom/movable/screen/alert/status_effect/buff/ward
	name = "Ward"
	desc = "I have declared a champion."
	icon_state = "buff"

/datum/status_effect/buff/ward/on_apply()
	. = ..()
	if(!.)
		return
	RegisterSignal(owner, COMSIG_MOB_APPLY_DAMGE, PROC_REF(on_ward_damaged))
	RegisterSignal(owner, COMSIG_LIVING_STATUS_UNCONSCIOUS, PROC_REF(on_ward_unconscious))
	RegisterSignal(owner, COMSIG_LIVING_DEATH, PROC_REF(on_ward_death))

/datum/status_effect/buff/ward/tick()
	check_ward_revived()
	if(!champion || !(champion in view(world.view, owner)))
		return
	if(!owner.has_stress_event(/datum/stressevent/ward))
		owner.add_stress(/datum/stressevent/ward)

/datum/status_effect/buff/ward/on_remove()
	. = ..()
	UnregisterSignal(owner, list(COMSIG_MOB_APPLY_DAMGE, COMSIG_LIVING_STATUS_UNCONSCIOUS, COMSIG_LIVING_DEATH))
	if(owner.mind)
		owner.mind.champion = null
	if(!champion)
		return
	champion.add_stress(/datum/stressevent/lostward)
	if(champion.mind)
		champion.mind.ward = null
	champion.remove_status_effect(/datum/status_effect/buff/champion)

/// Warns the champion once the ward drops to half health or lower.
/datum/status_effect/buff/ward/proc/on_ward_damaged(datum/source, damage, damagetype, def_zone)
	SIGNAL_HANDLER
	if(owner.health > owner.maxHealth * 0.5)
		return
	alert_champion("is badly hurt")

/// Warns the champion when the ward is knocked out.
/datum/status_effect/buff/ward/proc/on_ward_unconscious(datum/source, amount)
	SIGNAL_HANDLER
	if(amount <= 0)
		return
	alert_champion("has collapsed")

/// Tells the champion their ward has died. Grants Vengeance if they saw it, otherwise the stress hits right away.
/datum/status_effect/buff/ward/proc/on_ward_death(datum/source, gibbed)
	SIGNAL_HANDLER
	if(!champion || champion.stat == DEAD)
		return
	champion.remove_stress(/datum/stressevent/ward_revived)
	if(!(owner in view(world.view, champion)))
		to_chat(champion, span_userdanger("My golden ribbon goes cold. [owner.real_name] is dead, and I was not there!"))
		champion.add_stress(/datum/stressevent/ward_died)
		return
	to_chat(champion, span_userdanger("I watched [owner.real_name] fall! Their killer will pay for this!"))
	champion.apply_status_effect(/datum/status_effect/buff/champion_vengeance)

/// Eases the champion's stress once the ward is alive again.
/datum/status_effect/buff/ward/proc/check_ward_revived()
	var/mob/living/carbon/heir = owner
	if(!champion || heir.stat == DEAD || heir.is_risen_deadite())
		return
	if(!champion.has_stress_event(/datum/stressevent/ward_died))
		return
	champion.remove_stress(/datum/stressevent/ward_died)
	champion.add_stress(/datum/stressevent/ward_revived)
	to_chat(champion, span_boldnotice("My golden ribbon grows warm again. [owner.real_name] lives! I cannot fail again."))

/// Sends the champion a rate-limited danger message with the ward's direction.
/datum/status_effect/buff/ward/proc/alert_champion(reason)
	if(!champion || champion.stat == DEAD || owner.stat == DEAD)
		return
	if(!COOLDOWN_FINISHED(src, danger_alert_cooldown))
		return
	COOLDOWN_START(src, danger_alert_cooldown, 30 SECONDS)
	to_chat(champion, span_userdanger("My golden ribbon pulls tight. [owner.real_name] [reason]! [describe_ward_direction()]"))

/// Answers the Rally Champion verb, telling the champion where the ward is calling from.
/datum/status_effect/buff/ward/proc/rally_champion()
	to_chat(owner, span_notice("I tug at my golden ribbon, calling [champion.real_name] to my side."))
	to_chat(champion, span_boldwarning("My golden ribbon tugs at my wrist. [owner.real_name] calls for me from [get_area_name(owner, TRUE)]! [describe_ward_direction()]"))

/// Returns a sentence describing which way the ward is from the champion.
/datum/status_effect/buff/ward/proc/describe_ward_direction()
	if(champion.z != owner.z)
		return "They are somewhere far from here."
	var/direction = get_dir(champion, owner)
	if(!direction)
		return "They are right beside me."
	return "They are to the [dir2text(direction)]."


/// Lets the heir call their champion to them, on a cooldown.
/mob/living/carbon/human/proc/rallychampion()
	set name = "Rally Champion"
	set category = "RoleUnique.Noble"

	if(stat == DEAD)
		return
	var/datum/status_effect/buff/ward/ward_effect = has_status_effect(/datum/status_effect/buff/ward)
	if(!ward_effect?.champion)
		to_chat(src, span_warning("I have no champion to call."))
		return
	if(ward_effect.champion.stat == DEAD)
		to_chat(src, span_warning("My champion does not answer."))
		return
	if(!COOLDOWN_FINISHED(ward_effect, rally_cooldown))
		to_chat(src, span_warning("I called for my champion too recently."))
		return
	COOLDOWN_START(ward_effect, rally_cooldown, 2 MINUTES)
	ward_effect.rally_champion()
