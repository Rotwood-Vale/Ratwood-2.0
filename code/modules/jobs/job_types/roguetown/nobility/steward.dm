/datum/job/roguetown/steward
	title = "Steward"
	flag = STEWARD
	department_flag = NOBLEMEN
	faction = "Station"
	total_positions = 1
	spawn_positions = 1

	allowed_races = RACES_NO_CONSTRUCT
	allowed_sexes = list(MALE, FEMALE)
	display_order = JDO_STEWARD
	tutorial = "Coin, Coin, Coin! Oh beautiful coin: You're addicted to it, and you hold the position as the Grand Duke's personal treasurer of both coin and information. You know the power silver and gold has on a man's mortal soul, and you know just what lengths they'll go to in order to get even more. Keep your festering economy alive- for it is the only thing you can weigh any trust into anymore."
	outfit = /datum/outfit/job/roguetown/steward
	give_bank_account = 22
	noble_income = 16
	min_pq = 3 //Please don't give the vault keys to somebody that's going to lock themselves in on accident
	max_pq = null
	round_contrib_points = 3
	cmode_music = 'sound/music/combat_noble.ogg'
	social_rank = SOCIAL_RANK_NOBLE
	advclass_cat_rolls = list(CTAG_STEWARD = 2)
	virtue_restrictions = list(/datum/virtue/utility/blacksmith, /datum/virtue/utility/artificer, /datum/virtue/utility/tailor, /datum/virtue/utility/mining)
	quirk_restrictions = list(/datum/quirk/hunted, /datum/quirk/noble)

	job_traits = list(TRAIT_NOBLE, TRAIT_SEEPRICES, TRAIT_ROYAL_SUBSIDY)
	job_subclasses = list(
		/datum/advclass/steward
	)
	spells = list(/obj/effect/proc_holder/spell/invoked/takeapprentice)

/datum/advclass/steward
	name = "Steward"
	tutorial = "Coin, Coin, Coin! Oh beautiful coin: You're addicted to it, and you hold the position as the Grand Duke's personal treasurer of both coin and information. You know the power silver and gold has on a man's mortal soul, and you know just what lengths they'll go to in order to get even more. Keep your festering economy alive- for it is the only thing you can weigh any trust into anymore."
	outfit = /datum/outfit/job/roguetown/steward/basic

	category_tags = list(CTAG_STEWARD)
	subclass_stats = list(
		STATKEY_INT = 2,
		STATKEY_PER = 2,
		STATKEY_SPD = 2,
		STATKEY_CON = 1,
		STATKEY_STR = -2
	)
	subclass_skills = list(
		/datum/skill/misc/reading = SKILL_LEVEL_LEGENDARY,
		/datum/skill/misc/riding = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/crossbows = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/wrestling = SKILL_LEVEL_APPRENTICE,
		/datum/skill/combat/unarmed = SKILL_LEVEL_APPRENTICE,
		/datum/skill/misc/swimming = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/climbing = SKILL_LEVEL_NOVICE,
		/datum/skill/misc/athletics = SKILL_LEVEL_NOVICE,
		/datum/skill/combat/swords = SKILL_LEVEL_NOVICE,
		/datum/skill/combat/knives = SKILL_LEVEL_JOURNEYMAN,
		/datum/skill/misc/medicine = SKILL_LEVEL_APPRENTICE,
		/datum/skill/craft/cooking = SKILL_LEVEL_NOVICE,
	)

/datum/outfit/job/roguetown/steward
	job_bitflag = BITFLAG_ROYALTY

/datum/outfit/job/roguetown/steward/basic/pre_equip(mob/living/carbon/human/H)
	..()
	H.adjust_blindness(-3)
	if(should_wear_femme_clothes(H))
		shirt = /obj/item/clothing/suit/roguetown/shirt/dress/silkdress/steward
	else if(should_wear_masc_clothes(H))
		shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt/guard
		pants = /obj/item/clothing/under/roguetown/tights/random
		armor = /obj/item/clothing/suit/roguetown/shirt/tunic/silktunic
		if(SSmapping.current_map.map_name == "Desert Town")
			head = /obj/item/clothing/head/roguetown/turban/red
	shoes = /obj/item/clothing/shoes/roguetown/shortboots
	belt = /obj/item/storage/belt/rogue/leather/plaquegold/steward
	beltr = /obj/item/storage/keyring/steward
	backr = /obj/item/storage/backpack/rogue/satchel
	backpack_contents = list(
		/obj/item/mini_flagpole/steward = 1,
	)
	id = /obj/item/scomstone
	if(SSmapping.current_map.map_name == "Rockhill")
		armor = /obj/item/clothing/suit/roguetown/armor/leather/newkeep/steward
		// shirt = /obj/item/clothing/suit/roguetown/shirt/undershirt/red//actually dress under overshirt doesn't look too bad
	if(H.mind)
		H.mind.AddSpell(new /obj/effect/proc_holder/spell/invoked/appraise/secular)
	add_verb(H, /mob/living/carbon/human/proc/adjust_taxes)

GLOBAL_VAR_INIT(steward_tax_cooldown, -50000) // Antispam
/mob/living/carbon/human/proc/adjust_taxes()
	set name = "Adjust Taxes"
	set category = "RoleUnique.Stewardry"
	if(stat)
		return
	if(world.time < GLOB.steward_tax_cooldown + 600 SECONDS)
		to_chat(src, span_warning("You must wait [round((GLOB.steward_tax_cooldown + 600 SECONDS - world.time)/600, 0.1)] minutes before adjusting taxes again! Think of the realm."))
		return FALSE
	var/datum/taxsetter/taxsetter = new("The Diligent Steward Intervenes", "The Greedy Steward Imposes")
	taxsetter.requesting_steward = src
	taxsetter.ui_interact(src)

/proc/lord_tax_rates_requested(mob/living/steward, mob/living/carbon/human/lord, list/category_rates, good_announcement_text, bad_announcement_text)
	var/list/lines = list()
	for(var/entry in category_rates)
		if(!islist(entry))
			continue
		var/pretty = SStreasury.get_tax_category_pretty_name(entry["category"])
		lines += "[pretty]: [entry["rate"]]%"
	var/summary = length(lines) ? jointext(lines, "\n") : "No changes specified."
	var/choice = alert(lord, "The steward requests new levy rates!\n[summary]", "STEWARD TAX REQUEST", "Yes", "No")
	if(choice != "Yes" || QDELETED(lord) || lord.stat > CONSCIOUS)
		if(steward)
			to_chat(steward, span_warning("The lord has denied the request to adjust levy rates!"))
		return
	SStreasury.apply_rate_adjustments(category_rates, steward, good_announcement_text, bad_announcement_text)

/proc/lord_poll_tax_rates_requested(mob/living/steward, mob/living/carbon/human/lord, list/poll_rates, good_announcement_text, bad_announcement_text)
	var/list/lines = list()
	for(var/entry in poll_rates)
		if(!islist(entry))
			continue
		var/pretty = SStreasury.get_poll_tax_category_pretty_name(entry["category"])
		lines += "[pretty]: [entry["rate"]]m/day"
	var/summary = length(lines) ? jointext(lines, "\n") : "No changes specified."
	var/choice = alert(lord, "The steward requests new poll tax rates!\n[summary]", "STEWARD POLL TAX REQUEST", "Yes", "No")
	if(choice != "Yes" || QDELETED(lord) || lord.stat > CONSCIOUS)
		if(steward)
			to_chat(steward, span_warning("The lord has denied the request to adjust poll tax rates!"))
		return
	SStreasury.apply_poll_rate_adjustments(poll_rates, steward, good_announcement_text, bad_announcement_text)

/// Asks the lord to sign the steward's new fine limits
/proc/lord_fine_limits_requested(mob/living/steward, mob/living/carbon/human/lord, list/fine_limits, good_announcement_text, bad_announcement_text)
	var/list/lines = list()
	for(var/entry in fine_limits)
		if(!islist(entry))
			continue
		var/pretty = SStreasury.get_poll_tax_category_pretty_name(entry["category"])
		lines += "[pretty]: [entry["rate"]]m"
	var/summary = length(lines) ? jointext(lines, "\n") : "No changes specified."
	var/choice = alert(lord, "The steward requests new fine limits!\n[summary]", "STEWARD FINE LIMIT REQUEST", "Yes", "No")
	if(choice != "Yes" || QDELETED(lord) || lord.stat > CONSCIOUS)
		if(steward)
			to_chat(steward, span_warning("The lord has denied the request to adjust fine limits!"))
		return
	SStreasury.apply_fine_limits(fine_limits, steward, good_announcement_text, bad_announcement_text)
