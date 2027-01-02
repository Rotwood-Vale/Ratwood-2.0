/datum/job/roguetown/suitor
	title = "Suitor"
	flag = SUITOR
	department_flag = NOBLEMEN
	faction = "Station"
	total_positions = 0
	spawn_positions = 0

	allowed_sexes = list(MALE, FEMALE)
	allowed_races = RACES_NO_CONSTRUCT
	advclass_cat_rolls = list(CTAG_SUITOR = 20)
	tutorial = "The Grand Duke is unwed, and every house with a spare child and a decent carriage has noticed. Most suitors were sent across a border with a wedding band and a list of instructions. One or two only had to cross the street. Whatever brought you to court, you are not the only guest at the table. Win the Grand Duke's hand, and do not go home without it."

	outfit = /datum/outfit/job/roguetown/suitor

	display_order = JDO_SUITOR
	give_bank_account = 40
	noble_income = 20
	min_pq = 3
	max_pq = null
	round_contrib_points = 3
	cmode_music = 'sound/music/combat_noble.ogg'
	social_rank = SOCIAL_RANK_MINOR_NOBLE
	quirk_restrictions = list(/datum/quirk/noble)
	job_traits = list(TRAIT_NOBLE)
	job_subclasses = list(
		/datum/advclass/suitor/envoy,
		/datum/advclass/suitor/schemer,
		/datum/advclass/suitor/gallant,
		/datum/advclass/suitor/magnate,
		/datum/advclass/suitor/enchanter,
		/datum/advclass/suitor/chasseur,
		/datum/advclass/suitor/devout,
		/datum/advclass/suitor/scion,
		/datum/advclass/suitor/romantic,
		/datum/advclass/suitor/proxy,
		/datum/advclass/suitor/widowed,
		/datum/advclass/suitor/runaway
	)

/datum/outfit/job/roguetown/suitor
	job_bitflag = BITFLAG_ROYALTY

// Every suitor gets the marriage objective, whatever the subclass.
/datum/advclass/suitor
	/// Suitor antag this type gets, for its greeting and round end text
	var/suitor_antag = /datum/antagonist/suitor

/datum/advclass/suitor/post_equip(mob/living/carbon/human/suitor)
	..()
	// The Proxy's employer already has theirs
	if(!suitor.mind?.has_antag_datum(/datum/antagonist/suitor))
		suitor.mind?.add_antag_datum(suitor_antag)

/// The charmer. Music, manners and no weapon at all.
/datum/advclass/suitor/envoy
	name = "Envoy"
	tutorial = "You were raised for this. Dancing masters, tutors in three tongues, and a mother who corrected your posture at every meal. You know which fork to use, which song to play and exactly how long to hold a gaze. Your rivals brought swords and coin. You brought flowers, and you intend to win."
	outfit = /datum/outfit/job/roguetown/suitor/envoy
	category_tags = list(CTAG_SUITOR)
	traits_applied = list(TRAIT_SEEPRICES, TRAIT_NUTCRACKER, TRAIT_GOODLOVER)
	subclass_languages = list(
		/datum/language/elvish,
		/datum/language/otavan,
	)
	subclass_stats = list(
		STATKEY_INT = 3,
		STATKEY_PER = 3,
		STATKEY_WIL = 1,
		STATKEY_SPD = 1,
		STATKEY_LCK = 1
	)
	subclass_skills = list(
		/datum/skill/misc/music = SKILL_LEVEL_MASTER,
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/reading = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/medicine = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/riding = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/crafting = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/cooking = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/sewing = SKILL_LEVEL_JOURNEYMAN,
	)

/datum/outfit/job/roguetown/suitor/envoy/pre_equip(mob/living/carbon/human/suitor)
	..()
	head = /obj/item/clothing/head/roguetown/circlet
	neck = /obj/item/roguekey/manor
	belt = /obj/item/storage/belt/rogue/leather/plaquesilver
	beltl = /obj/item/flashlight/flare/torch/lantern
	beltr = /obj/item/storage/belt/rogue/pouch/coins/rich
	backr = /obj/item/storage/backpack/rogue/satchel
	id = /obj/item/clothing/ring/band/gold
	r_hand = /obj/item/bouquet/rosa
	if(should_wear_femme_clothes(suitor))
		gloves = /obj/item/clothing/gloves/roguetown/rosa
		armor = /obj/item/clothing/suit/roguetown/shirt/tunic/rosa
		shoes = /obj/item/clothing/shoes/roguetown/rosa
		backl = /obj/item/rogue/instrument/harp
	else if(should_wear_masc_clothes(suitor))
		cloak = /obj/item/clothing/cloak/rosa/two
		gloves = /obj/item/clothing/gloves/roguetown/rosa/eight
		armor = /obj/item/clothing/suit/roguetown/shirt/tunic/rosacoat/two
		shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt/lowcut
		pants = /obj/item/clothing/under/roguetown/tights/black
		shoes = /obj/item/clothing/shoes/roguetown/rosa/eight
		backl = /obj/item/rogue/instrument/lute
	backpack_contents = list(
		/obj/item/perfume/rose = 1,
		/obj/item/natural/feather = 1,
		/obj/item/paper/scroll = 2,
	)

/// The poisoner. Wins by being the last suitor standing.
/datum/advclass/suitor/schemer
	name = "Schemer"
	tutorial = "Your last betrothed fell down the stairs. The one before that ate something disagreeable. Terrible luck, everyone agreed, and you wept beautifully at both funerals. Now there is a Grand Duke to be won and a handful of rivals in your way. You are certain they will all prove just as unlucky."
	outfit = /datum/outfit/job/roguetown/suitor/schemer
	traits_applied = list(TRAIT_ALCHEMY_EXPERT, TRAIT_LIGHT_STEP)
	category_tags = list(CTAG_SUITOR)
	subclass_stats = list(
		STATKEY_SPD = 3,
		STATKEY_INT = 1,
		STATKEY_PER = 1,
		STATKEY_WIL = 1,
		STATKEY_LCK = 1
	)
	subclass_skills = list(
		/datum/skill/combat/knives = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/wrestling = SKILL_LEVEL_NOVICE,
		/datum/skill/combat/unarmed = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/climbing = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/reading = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/sneaking = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/stealing = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/lockpicking = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/crafting = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/alchemy = SKILL_LEVEL_JOURNEYMAN,
	)

/datum/outfit/job/roguetown/suitor/schemer/pre_equip(mob/living/carbon/human/suitor)
	..()
	neck = /obj/item/roguekey/manor
	shirt = /obj/item/clothing/suit/roguetown/armor/gambeson/lord
	pants = /obj/item/clothing/under/roguetown/tights/black
	wrists = /obj/item/clothing/wrists/roguetown/bracers/leather/heavy
	belt = /obj/item/storage/belt/rogue/leather/black
	beltl = /obj/item/rogueweapon/scabbard/sheath/noble
	beltr = /obj/item/storage/belt/rogue/pouch/coins/mid
	backr = /obj/item/storage/backpack/rogue/satchel
	id = /obj/item/clothing/ring/band/gold
	r_hand = /obj/item/rogueweapon/huntingknife/idagger/steel
	if(should_wear_femme_clothes(suitor))
		head = /obj/item/clothing/head/roguetown/rosa
		gloves = /obj/item/clothing/gloves/roguetown/rosa/four
		armor = /obj/item/clothing/suit/roguetown/shirt/tunic/rosa/four
		shoes = /obj/item/clothing/shoes/roguetown/heels
	else if(should_wear_masc_clothes(suitor))
		head = /obj/item/clothing/head/roguetown/circlet/carvedgem/onyxa
		gloves = /obj/item/clothing/gloves/roguetown/rosa/ten
		armor = /obj/item/clothing/suit/roguetown/shirt/tunic/rosacoat/four
		shoes = /obj/item/clothing/shoes/roguetown/rosa/ten
	backpack_contents = list(
		/obj/item/reagent_containers/glass/bottle/rogue/poison = 1,
		/obj/item/reagent_containers/glass/bottle/rogue/redwine = 1,
		/obj/item/lockpick = 1,
	)

/// The duelist. Carries a pair of duelist's rings, one to wear and one to throw at a rival.
/datum/advclass/suitor/gallant
	name = "Gallant"
	tutorial = "You have fought eleven duels for love and won nine of them. The songs leave out the other two. You carry a pair of duelist's rings, one for your own hand and one for whichever rival is foolish enough to accept it. Let the others whisper and simper. You will win the Grand Duke in the open, blade in hand, with the whole court watching."
	outfit = /datum/outfit/job/roguetown/suitor/gallant
	category_tags = list(CTAG_SUITOR)
	traits_applied = list(TRAIT_MEDIUMARMOR)
	subclass_stats = list(
		STATKEY_INT = 2,
		STATKEY_STR = 1,
		STATKEY_PER = 1,
		STATKEY_CON = 1,
		STATKEY_WIL = 1,
		STATKEY_SPD = 1,
		STATKEY_LCK = 1
	)
	subclass_skills = list(
		/datum/skill/combat/wrestling = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/unarmed = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/swords = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/knives = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/reading = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/riding = SKILL_LEVEL_JOURNEYMAN,
	)

/datum/outfit/job/roguetown/suitor/gallant/pre_equip(mob/living/carbon/human/suitor)
	..()
	head = /obj/item/clothing/head/roguetown/duelhat
	mask = /obj/item/clothing/head/roguetown/roguehood/shalal/hijab/gallant
	neck = /obj/item/roguekey/manor
	// Dwarves can't wear the Otavan gambeson or the cape
	if(isdwarf(suitor))
		armor = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy
		cloak = /obj/item/clothing/cloak/half/red
	else
		armor = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy/otavan
		cloak = /obj/item/clothing/cloak/half/duelcape
	shirt = /obj/item/clothing/suit/roguetown/armor/chainmail
	pants = /obj/item/clothing/under/roguetown/tights/black
	gloves = /obj/item/clothing/gloves/roguetown/rosa/four
	wrists = /obj/item/clothing/wrists/roguetown/bracers/leather/heavy
	shoes = /obj/item/clothing/shoes/roguetown/boots/nobleboot
	belt = /obj/item/storage/belt/rogue/leather/plaquesilver
	beltl = /obj/item/rogueweapon/scabbard/sword/noble
	beltr = /obj/item/storage/belt/rogue/pouch/coins/mid
	backr = /obj/item/storage/backpack/rogue/satchel
	id = /obj/item/clothing/ring/band/gold
	r_hand = /obj/item/rogueweapon/sword/sabre/dec
	backpack_contents = list(
		/obj/item/clothing/ring/duelist = 2,
		/obj/item/flashlight/flare/torch/lantern = 1,
	)

/obj/item/clothing/head/roguetown/roguehood/shalal/hijab/gallant
	color = CLOTHING_SCARLET

/// The money. Best income of the suitors, worst in a fight.
/datum/advclass/suitor/magnate
	name = "Magnate"
	tutorial = "Your grandmother sold salt fish out of a barrel. Your father bought a title. You mean to buy a throne. The old houses sneer at your blood and then ask, very quietly, about a loan. Courtship is only another negotiation, and you have never yet met a price you could not pay."
	outfit = /datum/outfit/job/roguetown/suitor/magnate
	category_tags = list(CTAG_SUITOR)
	noble_income = 60 // Triple the other suitors, well short of the Merchant Lord's 400.
	traits_applied = list(TRAIT_SEEPRICES, TRAIT_CICERONE)
	subclass_stats = list(
		STATKEY_INT = 2,
		STATKEY_PER = 2,
		STATKEY_SPD = 1,
		STATKEY_LCK = 3,
		STATKEY_STR = -1,
	)
	subclass_skills = list(
		/datum/skill/misc/reading = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/riding = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/crossbows = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/knives = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/wrestling = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
	)

/datum/outfit/job/roguetown/suitor/magnate/pre_equip(mob/living/carbon/human/suitor)
	..()
	gloves = /obj/item/clothing/gloves/roguetown/rosa/seven
	neck = /obj/item/roguekey/manor
	belt = /obj/item/storage/belt/rogue/leather/plaquegold/steward
	beltl = /obj/item/rogueweapon/huntingknife/idagger/steel
	beltr = /obj/item/storage/belt/rogue/pouch/coins/veryrich
	backr = /obj/item/storage/backpack/rogue/satchel
	id = /obj/item/clothing/ring/band/gold
	if(should_wear_femme_clothes(suitor))
		cloak = /obj/item/clothing/cloak/lordcloak/ladycloak
		head = /obj/item/clothing/head/roguetown/circlet/headdress_gold
		armor = /obj/item/clothing/suit/roguetown/shirt/dress/silkdress/steward
		shoes = /obj/item/clothing/shoes/roguetown/rosa/seven
	else if(should_wear_masc_clothes(suitor))
		wrists = /obj/item/clothing/wrists/roguetown/royalsleeves
		head = /obj/item/clothing/head/roguetown/chaperon/noble
		armor = /obj/item/clothing/suit/roguetown/shirt/tunic/silktunic
		shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt/lowcut
		pants = /obj/item/clothing/under/roguetown/tights/black
		shoes = /obj/item/clothing/shoes/roguetown/boots/nobleboot
	// The comb is the courting gift.
	backpack_contents = list(
		/obj/item/roguestatue/ornament/gold/comb = 1,
		/obj/item/natural/feather = 1,
		/obj/item/paper/scroll = 2,
	)

/// Mage suitor. Minor aspects only, so it stays below the Laureate consort.
/datum/advclass/suitor/enchanter
	name = "Enchanter"
	tutorial = "You left the academy a year early, with a borrowed staff and a talent for making candles dance. Your masters called it parlor magic. The ladies and lords of four courts called it the best evening of their season. No true magos would waste the arcyne on romance, which is precisely why the true magi are all dining alone."
	outfit = /datum/outfit/job/roguetown/suitor/enchanter
	category_tags = list(CTAG_SUITOR)
	traits_applied = list(TRAIT_ARCYNE, TRAIT_MAGEDEXTERITY, TRAIT_GOODWRITER)
	subclass_stats = list(
		STATKEY_INT = 3,
		STATKEY_PER = 1,
		STATKEY_WIL = 1,
		STATKEY_LCK = 2,
		STATKEY_CON = -1,
	)
	subclass_mage_aspects = list("mastery" = FALSE, "major" = 0, "minor" = 2, "utilities" = 6)
	subclass_skills = list(
		/datum/skill/magic/arcane = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/staves = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/knives = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/alchemy = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/music = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/reading = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/riding = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_NOVICE,
	)

/datum/outfit/job/roguetown/suitor/enchanter/pre_equip(mob/living/carbon/human/suitor)
	..()
	head = /obj/item/clothing/head/roguetown/circlet/diadem_silver
	mask = /obj/item/clothing/mask/rogue/spectacles/monocle
	neck = /obj/item/roguekey/manor
	belt = /obj/item/storage/belt/rogue/leather/plaquesilver
	beltl = /obj/item/rogueweapon/huntingknife/idagger/steel
	beltr = /obj/item/storage/belt/rogue/pouch/coins/mid
	backr = /obj/item/storage/backpack/rogue/satchel
	backl = /obj/item/rogueweapon/woodstaff/implement
	id = /obj/item/clothing/ring/band/gold
	if(should_wear_femme_clothes(suitor))
		gloves = /obj/item/clothing/gloves/roguetown/rosa/three
		armor = /obj/item/clothing/suit/roguetown/shirt/tunic/rosa/three
		shoes = /obj/item/clothing/shoes/roguetown/rosa/three
	else if(should_wear_masc_clothes(suitor))
		cloak = /obj/item/clothing/cloak/rosa
		gloves = /obj/item/clothing/gloves/roguetown/rosa/seven
		armor = /obj/item/clothing/suit/roguetown/shirt/tunic/rosacoat
		shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt
		pants = /obj/item/clothing/under/roguetown/tights/black
		shoes = /obj/item/clothing/shoes/roguetown/rosa/seven
	backpack_contents = list(
		/obj/item/rogueweapon/spellbook = 1,
		/obj/item/roguegem/amethyst = 1,
		/obj/item/recipe_book/magic = 1,
		/obj/item/chalk = 1,
	)

/// The hunter. Bow and boar maps, for inviting the Duke on a hunt.
/datum/advclass/suitor/chasseur
	name = "Chasseur"
	tutorial = "Your family's seat is a drafty lodge at the edge of a very large forest, and you would trade every ballroom in Ferentia for one good morning in it. You have never written a poem. You can, however, put an arrow through a boar's eye at sixty paces and have it roasted by nightfall. Take the Grand Duke hunting. If they enjoy it, the rest will follow."
	outfit = /datum/outfit/job/roguetown/suitor/chasseur
	category_tags = list(CTAG_SUITOR)
	traits_applied = list(TRAIT_EXPERT_HUNTER)
	subclass_stats = list(
		STATKEY_PER = 3,
		STATKEY_SPD = 1,
		STATKEY_CON = 1,
		STATKEY_WIL = 1,
		STATKEY_LCK = 1,
	)
	subclass_skills = list(
		/datum/skill/misc/hunting = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/bows = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/knives = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/wrestling = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/unarmed = SKILL_LEVEL_NOVICE,
		/datum/skill/labor/butchering = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/cooking = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/tanning = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/riding = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/reading = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/sneaking = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/climbing = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
	)

/datum/outfit/job/roguetown/suitor/chasseur/pre_equip(mob/living/carbon/human/suitor)
	..()
	neck = /obj/item/roguekey/manor
	cloak = /obj/item/clothing/cloak/raincloak/furcloak/brown
	shirt = /obj/item/clothing/suit/roguetown/armor/gambeson/lord
	shoes = /obj/item/clothing/shoes/roguetown/boots/nobleboot
	belt = /obj/item/storage/belt/rogue/leather/plaquesilver
	beltl = /obj/item/storage/belt/rogue/pouch/coins/mid
	beltr = /obj/item/quiver/arrows
	backl = /obj/item/gun/ballistic/revolver/grenadelauncher/bow/recurve
	backr = /obj/item/storage/backpack/rogue/satchel
	id = /obj/item/clothing/ring/band/gold
	if(should_wear_femme_clothes(suitor))
		head = /obj/item/clothing/head/roguetown/rosa/six
		gloves = /obj/item/clothing/gloves/roguetown/rosa/six
		armor = /obj/item/clothing/suit/roguetown/shirt/tunic/rosa/six
	else if(should_wear_masc_clothes(suitor))
		head = /obj/item/clothing/head/roguetown/fancyhat
		gloves = /obj/item/clothing/gloves/roguetown/rosa/seven
		armor = /obj/item/clothing/suit/roguetown/shirt/tunic/rosacoat
		pants = /obj/item/clothing/under/roguetown/tights/black
	backpack_contents = list(
		/obj/item/hunting_map/boars = 2,
		/obj/item/hunting_map/white_stag = 1,
		/obj/item/rogueweapon/huntingknife = 1,
		/obj/item/flashlight/flare/torch/lantern = 1,
	)

/// The pious one. Weak miracles from whichever of the Ten they follow.
/datum/advclass/suitor/devout
	name = "Devout"
	tutorial = "You were promised to the Church until your elder sibling died and your house discovered it needed a marriage more than a prayer. You packed your amulet beside the wedding band and went where you were sent. Your rivals court the Grand Duke for power. You believe the Ten themselves have willed this match, and you are far more dangerous for it."
	outfit = /datum/outfit/job/roguetown/suitor/devout
	category_tags = list(CTAG_SUITOR)
	allowed_patrons = ALL_DIVINE_PATRONS
	traits_applied = list(TRAIT_EMPATH)
	subclass_stats = list(
		STATKEY_WIL = 3,
		STATKEY_INT = 1,
		STATKEY_CON = 1,
		STATKEY_LCK = 2,
	)
	subclass_skills = list(
		/datum/skill/magic/holy = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/medicine = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/reading = SKILL_LEVEL_EXPERT,
		/datum/skill/craft/sewing = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/cooking = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/wrestling = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/unarmed = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/riding = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_NOVICE,
	)

/datum/outfit/job/roguetown/suitor/devout/pre_equip(mob/living/carbon/human/suitor)
	..()
	head = /obj/item/clothing/head/roguetown/circlet/headdress_silver
	neck = /obj/item/clothing/neck/roguetown/psicross/ten
	armor = /obj/item/clothing/suit/roguetown/shirt/robe/see
	// Xylix and Malum have no robe, so they get a cloak over the See one
	switch(suitor.patron?.type)
		if(/datum/patron/divine/astrata)
			neck = /obj/item/clothing/neck/roguetown/psicross/astrata
			armor = /obj/item/clothing/suit/roguetown/shirt/robe/astrata
		if(/datum/patron/divine/noc)
			neck = /obj/item/clothing/neck/roguetown/psicross/noc
			armor = /obj/item/clothing/suit/roguetown/shirt/robe/noc
		if(/datum/patron/divine/dendor)
			neck = /obj/item/clothing/neck/roguetown/psicross/dendor
			armor = /obj/item/clothing/suit/roguetown/shirt/robe/dendor
		if(/datum/patron/divine/abyssor)
			neck = /obj/item/clothing/neck/roguetown/psicross/abyssor
			armor = /obj/item/clothing/suit/roguetown/shirt/robe/abyssor
		if(/datum/patron/divine/ravox)
			neck = /obj/item/clothing/neck/roguetown/psicross/ravox
			armor = /obj/item/clothing/suit/roguetown/shirt/robe/ravox
		if(/datum/patron/divine/necra)
			neck = /obj/item/clothing/neck/roguetown/psicross/necra
			armor = /obj/item/clothing/suit/roguetown/shirt/robe/necra
		if(/datum/patron/divine/xylix)
			neck = /obj/item/clothing/neck/roguetown/psicross/xylix
			cloak = /obj/item/clothing/cloak/templar/xylixian
		if(/datum/patron/divine/pestra)
			neck = /obj/item/clothing/neck/roguetown/psicross/pestra
			armor = /obj/item/clothing/suit/roguetown/shirt/robe/phys
		if(/datum/patron/divine/malum)
			neck = /obj/item/clothing/neck/roguetown/psicross/malum
			cloak = /obj/item/clothing/cloak/templar/malumite
		if(/datum/patron/divine/eora)
			neck = /obj/item/clothing/neck/roguetown/psicross/eora
			armor = /obj/item/clothing/suit/roguetown/shirt/robe/eora
	gloves = /obj/item/clothing/gloves/roguetown/rosa/four
	shoes = /obj/item/clothing/shoes/roguetown/rosa/four
	belt = /obj/item/storage/belt/rogue/leather/plaquesilver
	beltl = /obj/item/roguekey/manor
	beltr = /obj/item/storage/belt/rogue/pouch/coins/mid
	backr = /obj/item/storage/backpack/rogue/satchel
	id = /obj/item/clothing/ring/band/gold
	if(should_wear_femme_clothes(suitor))
		pants = /obj/item/clothing/under/roguetown/tights/black
	else if(should_wear_masc_clothes(suitor))
		shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt/lowcut
		pants = /obj/item/clothing/under/roguetown/tights
	backpack_contents = list(
		/obj/item/book/rogue/bibble = 1,
		/obj/item/flashlight/flare/torch/lantern = 1,
	)
	var/datum/devotion/suitor_devotion = new /datum/devotion(suitor, suitor.patron)
	suitor_devotion.grant_miracles(suitor, cleric_tier = CLERIC_T1, passive_gain = CLERIC_REGEN_WEAK, devotion_limit = CLERIC_REQ_1)

/// The broke one. Nearly no coin, but the best luck of the lot.
/datum/advclass/suitor/scion
	name = "Fallen Scion"
	tutorial = "The name is four centuries old. The roof has been missing for two winters, and the last of the silver went to pay for your carriage. Nobody at court must learn that your finery is out of season, your wedding band is bronze and three separate moneylenders expect to be invited to the wedding. Marry well or marry never. The dice have to turn eventually."
	outfit = /datum/outfit/job/roguetown/suitor/scion
	category_tags = list(CTAG_SUITOR)
	noble_income = 5 // Whatever the creditors missed.
	traits_applied = list(TRAIT_TAVERN_FIGHTER, TRAIT_DECEIVING_MEEKNESS, TRAIT_SEEPRICES_SHITTY)
	subclass_stats = list(
		STATKEY_LCK = 4,
		STATKEY_SPD = 1,
		STATKEY_CON = 1,
		STATKEY_WIL = 1,
	)
	subclass_skills = list(
		/datum/skill/combat/unarmed = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/wrestling = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/knives = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/stealing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/sneaking = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/music = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/reading = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/riding = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/athletics = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/climbing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/sewing = SKILL_LEVEL_APPRENTICE, // Someone has to mend the finery.
	)

/datum/outfit/job/roguetown/suitor/scion/pre_equip(mob/living/carbon/human/suitor)
	..()
	head = /obj/item/clothing/head/roguetown/bardhat
	neck = /obj/item/roguekey/manor
	belt = /obj/item/storage/belt/rogue/leather
	beltl = /obj/item/rogueweapon/huntingknife
	beltr = /obj/item/storage/belt/rogue/pouch/coins/poor
	backr = /obj/item/storage/backpack/rogue/satchel
	id = /obj/item/clothing/ring/band/bronze
	if(should_wear_femme_clothes(suitor))
		armor = /obj/item/clothing/suit/roguetown/shirt/dress/silkydress
		shoes = /obj/item/clothing/shoes/roguetown/shortboots
	else if(should_wear_masc_clothes(suitor))
		cloak = /obj/item/clothing/cloak/half/brown
		shirt = /obj/item/clothing/suit/roguetown/shirt/fancyjacket
		pants = /obj/item/clothing/under/roguetown/trou/formal
		shoes = /obj/item/clothing/shoes/roguetown/boots/nobleboot
	backpack_contents = list(
		/obj/item/storage/pill_bottle/dice = 1,
		/obj/item/toy/cards/deck = 1,
		/obj/item/reagent_containers/glass/bottle/rogue/redwine = 1,
		/obj/item/needle = 1,
	)

/// The local. No house sent them, they actually mean it.
/datum/advclass/suitor/romantic
	name = "Hopeless Romantic"
	tutorial = "Nobody sent you. Your family holds a small manor an hour's ride from the keep, and you have loved the Grand Duke since a harvest feast years ago, when they smiled at you across the bonfire. They may not even remember it. The others have come for a crown, an alliance or a treasury. You know the songs of this land, where the best rosas grow, and that true love is the only thing worth marrying for."
	outfit = /datum/outfit/job/roguetown/suitor/romantic
	category_tags = list(CTAG_SUITOR)
	suitor_antag = /datum/antagonist/suitor/romantic
	traits_applied = list(TRAIT_AZURENATIVE, TRAIT_VALE_GENTRY, TRAIT_EMPATH, TRAIT_GOODLOVER)
	pure_heart = TRUE
	subclass_stats = list(
		STATKEY_WIL = 2,
		STATKEY_LCK = 2,
		STATKEY_INT = 1,
		STATKEY_PER = 1,
		STATKEY_CON = 1,
	)
	subclass_skills = list(
		/datum/skill/misc/music = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/reading = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/cooking = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/labor/farming = SKILL_LEVEL_JOURNEYMAN, // They grew the rosas themselves.
		/datum/skill/craft/sewing = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/medicine = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/wrestling = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/knives = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/riding = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_JOURNEYMAN, // Balconies.
		/datum/skill/misc/swimming = SKILL_LEVEL_APPRENTICE,
	)

/datum/outfit/job/roguetown/suitor/romantic/pre_equip(mob/living/carbon/human/suitor)
	..()
	head = /obj/item/clothing/head/roguetown/circlet/carvedgem/rose
	neck = /obj/item/roguekey/manor
	belt = /obj/item/storage/belt/rogue/leather
	beltl = /obj/item/flashlight/flare/torch/lantern
	beltr = /obj/item/storage/belt/rogue/pouch/coins/mid
	backr = /obj/item/storage/backpack/rogue/satchel
	backl = /obj/item/rogue/instrument/flute
	id = /obj/item/clothing/ring/band
	r_hand = /obj/item/flowercrown/rosa
	if(should_wear_femme_clothes(suitor))
		gloves = /obj/item/clothing/gloves/roguetown/rosa/three
		armor = /obj/item/clothing/suit/roguetown/shirt/tunic/rosa/three
		shoes = /obj/item/clothing/shoes/roguetown/rosa/three
	else if(should_wear_masc_clothes(suitor))
		cloak = /obj/item/clothing/cloak/half/red
		armor = /obj/item/clothing/suit/roguetown/shirt/tunic/silktunic
		shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt/lowcut
		pants = /obj/item/clothing/under/roguetown/tights/black
		shoes = /obj/item/clothing/shoes/roguetown/boots/nobleboot
	// For the love letters.
	backpack_contents = list(
		/obj/item/natural/feather = 1,
		/obj/item/paper/scroll = 3,
		/obj/item/reagent_containers/glass/bottle/rogue/redwine = 1,
	)

/// Courting for somebody else. Wins by getting their betrothal contract signed.
/datum/advclass/suitor/proxy
	name = "Proxy"
	tutorial = "You are not the suitor. You are the suitor's voice, sent in place of a noble who is too old, too ill or too important to make the journey. You carry their cameo, their letters and a betrothal contract that wants only the Grand Duke's signature. Your instructions ran to eleven pages, and the last line was underlined twice: do not fall in love with the Grand Duke yourself."
	outfit = /datum/outfit/job/roguetown/suitor/proxy
	category_tags = list(CTAG_SUITOR)
	suitor_antag = /datum/antagonist/suitor/proxy
	traits_applied = list(TRAIT_GOODWRITER, TRAIT_INTELLECTUAL, TRAIT_KEENEARS)
	subclass_languages = list(
		/datum/language/grenzelhoftian,
		/datum/language/otavan,
	)
	subclass_stats = list(
		STATKEY_INT = 3,
		STATKEY_PER = 2,
		STATKEY_WIL = 2,
		STATKEY_LCK = 1,
		STATKEY_STR = -1,
	)
	subclass_skills = list(
		/datum/skill/misc/reading = SKILL_LEVEL_MASTER,
		/datum/skill/misc/riding = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/music = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/sneaking = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/knives = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/wrestling = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_NOVICE,
	)

// An employer can't be somebody else's Proxy
/datum/advclass/suitor/proxy/check_requirements(mob/living/carbon/human/suitor)
	if(suitor.mind?.has_antag_datum(/datum/antagonist/suitor/employer))
		return FALSE
	return ..()

/datum/outfit/job/roguetown/suitor/proxy/pre_equip(mob/living/carbon/human/suitor)
	..()
	neck = /obj/item/roguekey/manor
	belt = /obj/item/storage/belt/rogue/leather/black
	beltl = /obj/item/rogueweapon/huntingknife/idagger/steel
	beltr = /obj/item/storage/belt/rogue/pouch/coins/rich
	backr = /obj/item/storage/backpack/rogue/satchel
	id = /obj/item/clothing/ring/band/gold
	if(should_wear_femme_clothes(suitor))
		head = /obj/item/clothing/head/roguetown/rosa/five
		gloves = /obj/item/clothing/gloves/roguetown/rosa/five
		armor = /obj/item/clothing/suit/roguetown/shirt/tunic/rosa/five
		shoes = /obj/item/clothing/shoes/roguetown/rosa/five
	else if(should_wear_masc_clothes(suitor))
		head = /obj/item/clothing/head/roguetown/chaperon/noble
		gloves = /obj/item/clothing/gloves/roguetown/rosa/four
		armor = /obj/item/clothing/suit/roguetown/shirt/tunic/noblecoat
		shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt
		pants = /obj/item/clothing/under/roguetown/tights/black
		shoes = /obj/item/clothing/shoes/roguetown/boots
	// The cameo is the absent suitor's portrait.
	backpack_contents = list(
		/obj/item/roguestatue/ornament/gold/cameo = 1,
		/obj/item/natural/feather = 1,
		/obj/item/paper/scroll = 4,
	)

/// Not a poisoner, just very unlucky. The Schemer does it on purpose.
/datum/advclass/suitor/widowed
	name = "Widowed"
	tutorial = "Three weddings, three funerals, three inheritances. A fever, a fall from a saiga and a very old age, and you nursed every one of them to the end. Nobody at court believes a word of it. They count the bands in your purse, and they watch your hands whenever you pour the wine. You did not kill anyone. You would simply like, just once, to be the one who goes first."
	outfit = /datum/outfit/job/roguetown/suitor/widowed
	category_tags = list(CTAG_SUITOR)
	suitor_antag = /datum/antagonist/suitor/widowed
	noble_income = 35 // Three estates, after the lawyers.
	traits_applied = list(TRAIT_EMPATH, TRAIT_SOUL_EXAMINE, TRAIT_STEELHEARTED)
	subclass_stats = list(
		STATKEY_WIL = 3,
		STATKEY_INT = 2,
		STATKEY_PER = 2,
		STATKEY_CON = 1,
		STATKEY_LCK = -1, // Three funerals.
	)
	subclass_skills = list(
		/datum/skill/misc/medicine = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/craft/alchemy = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/cooking = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/sewing = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/reading = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/riding = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/knives = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/wrestling = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_NOVICE,
	)

/datum/outfit/job/roguetown/suitor/widowed/pre_equip(mob/living/carbon/human/suitor)
	..()
	head = /obj/item/clothing/head/roguetown/veiledhat
	neck = /obj/item/roguekey/manor
	gloves = /obj/item/clothing/gloves/roguetown/rosa/four
	belt = /obj/item/storage/belt/rogue/leather/black
	beltl = /obj/item/storage/belt/rogue/pouch/medicine
	beltr = /obj/item/storage/belt/rogue/pouch/coins/rich
	backr = /obj/item/storage/backpack/rogue/satchel
	id = /obj/item/clothing/ring/band/gold
	if(should_wear_femme_clothes(suitor))
		// Dwarves can't wear the winter dress
		if(isdwarf(suitor))
			armor = /obj/item/clothing/suit/roguetown/shirt/dress/silkdress/black
		else
			armor = /obj/item/clothing/suit/roguetown/armor/armordress/winterdress
		shoes = /obj/item/clothing/shoes/roguetown/rosa/four
	else if(should_wear_masc_clothes(suitor))
		armor = /obj/item/clothing/suit/roguetown/armor/longcoat
		shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt/black
		pants = /obj/item/clothing/under/roguetown/tights/black
		shoes = /obj/item/clothing/shoes/roguetown/boots/nobleboot
	// One band for each spouse.
	backpack_contents = list(
		/obj/item/clothing/ring/band = 1,
		/obj/item/clothing/ring/band/bronze = 1,
		/obj/item/clothing/ring/band/ancient = 1,
		/obj/item/reagent_containers/glass/bottle/rogue/antidote = 1,
	)

/// On the run from another wedding. Quick and slippery.
/datum/advclass/suitor/runaway
	name = "Runaway"
	tutorial = "You were halfway to the altar when you went out of the window instead. Your betrothed was cruel, your family was already spending the dowry, and there are riders on the road asking after someone of your description. You have slept in trees for a week. Only one marriage is grand enough that nobody would dare undo it, so you have washed your face, put on your last good clothes and come to court."
	outfit = /datum/outfit/job/roguetown/suitor/runaway
	category_tags = list(CTAG_SUITOR)
	suitor_antag = /datum/antagonist/suitor/runaway
	noble_income = 5 // They were cut off.
	traits_applied = list(TRAIT_LONGSTRIDER, TRAIT_OUTDOORSMAN, TRAIT_KEENEARS)
	subclass_stats = list(
		STATKEY_SPD = 3,
		STATKEY_WIL = 2,
		STATKEY_PER = 1,
		STATKEY_LCK = 1,
	)
	subclass_skills = list(
		/datum/skill/misc/riding = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/athletics = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/climbing = SKILL_LEVEL_EXPERT,
		/datum/skill/misc/swimming = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/sneaking = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/lockpicking = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/reading = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/combat/knives = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/wrestling = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/cooking = SKILL_LEVEL_NOVICE,
		/datum/skill/craft/sewing = SKILL_LEVEL_APPRENTICE,
	)

/datum/outfit/job/roguetown/suitor/runaway/pre_equip(mob/living/carbon/human/suitor)
	..()
	head = /obj/item/clothing/head/roguetown/circlet/carvedgem/porcelain
	mask = /obj/item/clothing/head/roguetown/roguehood/black
	neck = /obj/item/roguekey/manor
	cloak = /obj/item/clothing/cloak/raincloak/furcloak/black
	belt = /obj/item/storage/belt/rogue/leather
	beltl = /obj/item/rogueweapon/huntingknife
	beltr = /obj/item/storage/belt/rogue/pouch/coins/poor
	backr = /obj/item/storage/backpack/rogue/satchel
	id = /obj/item/clothing/ring/band/gold
	if(should_wear_femme_clothes(suitor))
		armor = /obj/item/clothing/suit/roguetown/shirt/dress/silkdress/weddingdress
		shoes = /obj/item/clothing/shoes/roguetown/heels
	else if(should_wear_masc_clothes(suitor))
		armor = /obj/item/clothing/suit/roguetown/shirt/tunic/silktunic
		shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt
		pants = /obj/item/clothing/under/roguetown/tights/black
		shoes = /obj/item/clothing/shoes/roguetown/ridingboots
	// The comb was part of the dowry.
	backpack_contents = list(
		/obj/item/roguestatue/ornament/gold/comb = 1,
		/obj/item/rope = 1,
		/obj/item/flashlight/flare/torch/lantern = 1,
	)
