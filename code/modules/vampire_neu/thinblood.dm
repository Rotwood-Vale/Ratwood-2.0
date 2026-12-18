/datum/virtue/thinblood
	name = "Thinblooded"
	desc = "The Curse of Kain reached me, but it runs thin in my veins. I am no true vampyre, yet I share nearly all of their misery and none of their might. <br>\
	<small>Only vitae drunk from the living sustains me, and I hold little of it. Running dry leaves me a husk of myself, and mortal food will not stay down. <br>\
	The sun burns me, silver is my bane, and sleep never finds me, though a day's rest in a coffin sharpens me. <br>\
	Being struck down sends me into torpor, and a true death leaves nothing but ash. <br>\
	My blood is cursed in the eyes of the Inquisition, and there is no cure for it. I can sire no spawn of my own, though a true vampyre may yet sire me in full.</small>"
	incompatible_vices = list(/datum/charflaw/hemophage, /datum/charflaw/silverweakness, /datum/charflaw/sleepless)

/datum/virtue/thinblood/apply_to_human(mob/living/carbon/human/recipient)
	if(recipient.get_vampire_generation())
		return
	recipient.AddComponent(/datum/component/vampirism/thinblood)

/mob/living/carbon/human/proc/shed_thin_blood()
	qdel(GetComponent(/datum/component/vampirism/thinblood))

/datum/component/vampirism/thinblood
	vitae_drain = THINBLOOD_VITAE_DRAIN
	vitae_per_blood_tick = THINBLOOD_VITAE_PER_BLOOD_TICK
	can_frenzy = FALSE
	endless_blood = FALSE
	bloodheal_type = /datum/coven/bloodheal/thinblood
	var/blood_skill_granted = 0

/datum/component/vampirism/thinblood/Initialize(generation = GENERATION_THINBLOOD, list/traits = THINBLOOD_TRAITS)
	return ..()

/datum/component/vampirism/thinblood/RegisterWithParent()
	var/mob/living/carbon/human/thinblood = parent
	vitae_cap_adjust = THINBLOOD_MAX_VITAE - thinblood.get_maxbloodpool()
	. = ..()
	RegisterSignal(thinblood, COMSIG_PARENT_EXAMINE, PROC_REF(on_examine))
	thinblood.AddComponent(/datum/component/sunlight_vulnerability, damage = THINBLOOD_SUN_DAMAGE, drain = THINBLOOD_SUN_DRAIN)
	thinblood.AddComponent(/datum/component/vampire_disguise/thinblood, 0, THINBLOOD_DISGUISE_VITAE)
	thinblood.AddComponent(/datum/component/vitae_blood, THINBLOOD_VITAE_PER_BLOOD_LOST)
	thinblood.set_bloodpool(THINBLOOD_START_VITAE)
	blood_skill_granted = max(0, SKILL_LEVEL_APPRENTICE - thinblood.get_skill_level(/datum/skill/magic/blood))
	thinblood.adjust_skillrank_up_to(/datum/skill/magic/blood, SKILL_LEVEL_APPRENTICE, TRUE)
	to_chat(thinblood, span_bloody("My thin blood stirs. I must drink of the living, shun the sun and silver, and find a coffin to rest in."))

/datum/component/vampirism/thinblood/UnregisterFromParent()
	var/mob/living/carbon/human/thinblood = parent
	UnregisterSignal(thinblood, COMSIG_PARENT_EXAMINE)
	if(!QDELETED(thinblood))
		thinblood.remove_status_effect(/datum/status_effect/debuff/vitae_starved)
		qdel(thinblood.GetComponent(/datum/component/vitae_blood))
		thinblood.remove_vampire_weaknesses()
		if(blood_skill_granted)
			thinblood.adjust_skillrank(/datum/skill/magic/blood, -blood_skill_granted, TRUE)
	return ..()

/// True vampires know thin blood when they see it, disguise or not
/datum/component/vampirism/thinblood/proc/on_examine(mob/living/carbon/human/thinblood, mob/user, list/examine_list)
	SIGNAL_HANDLER
	if(user == thinblood)
		return
	if(!isobserver(user) && !user.mind?.has_antag_datum(/datum/antagonist/vampire))
		return
	examine_list += span_boldnotice("A thinblood. The Curse runs too weak in [thinblood.p_them()] to sire spawn, though [thinblood.p_they()] could yet be sired in full.")

/datum/component/vampirism/thinblood/handle_thirst(mob/living/carbon/human/vampire)
	if(vampire.get_bloodpool() > 0)
		vampire.remove_status_effect(/datum/status_effect/debuff/vitae_starved)
	else if(!vampire.has_status_effect(/datum/status_effect/debuff/vitae_starved))
		vampire.apply_status_effect(/datum/status_effect/debuff/vitae_starved)

/datum/component/vampirism/thinblood/feed(mob/living/carbon/human/vampire, mob/living/carbon/victim)
	if(gags_on(vampire, victim))
		return
	if(victim.get_vampire_generation())
		to_chat(vampire, span_warning("This blood is as dead as my own. There is no lyfe in it to take."))
		return
	var/vitae = THINBLOOD_VITAE_PER_SIP
	if(victim.mind)
		vitae *= CLIENT_VITAE_MULTIPLIER
	victim.set_blood_volume(max(victim.get_blood_volume() - THINBLOOD_BLOOD_PER_SIP, 0))
	vampire.adjust_bloodpool(vitae)

/// Thinbloods are disguised by default
/datum/component/vampire_disguise/thinblood

/datum/component/vampire_disguise/thinblood/Initialize(upkeep = 0, min_blood = 50)
	. = ..()
	if(. == COMPONENT_INCOMPATIBLE)
		return
	disguised = TRUE

/datum/component/vampire_disguise/thinblood/handle_disguise_upkeep(mob/living/carbon/human/source)
	if(!disguised || source.get_bloodpool() >= min_bloodpool)
		return
	to_chat(source, span_warning("My disguise fails as I run out of blood!"))
	remove_disguise(source)

/datum/component/vampire_disguise/thinblood/apply_true_look(mob/living/carbon/human/H)
	// they've looked like themselves up until now, so this is the look to go back to
	cache_original_appearance(H)
	H.take_vampire_look()

/datum/status_effect/debuff/vitae_starved
	id = "vitae_starved"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/vitae_starved
	effectedstats = list(STATKEY_STR = -5, STATKEY_PER = -5, STATKEY_INT = -5, STATKEY_SPD = -5, STATKEY_LCK = -5)
	duration = -1

/atom/movable/screen/alert/status_effect/debuff/vitae_starved
	name = "Bloodless"
	desc = "There is not a drop of vitae left in me. I am withering."
	icon_state = "thirst3"
