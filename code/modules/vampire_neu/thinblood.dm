/datum/charflaw/thinblood
	name = "Thinblooded"
	desc = "The Curse of Kain reached me, but it runs thin in my veins. I am no true vampire, yet I share nearly all of their misery and none of their might. <br>\
	<small>Only vitae drunk from the living sustains me, and I hold little of it. Running dry leaves me a husk of myself, and mortal food will not stay down. <br>\
	The sun burns me, silver is my bane, and sleep finds me only in a coffin. <br>\
	Being struck down sends me into torpor, and a true death leaves nothing but ash. <br>\
	My blood is cursed in the eyes of the Inquisition, and there is no cure for it. I cannot pass the Curse on, though a true vampire may still claim me.</small>"
	point_value = 2
	incompatible_vices = list(/datum/charflaw/silverweakness, /datum/charflaw/sleepless)

/datum/charflaw/thinblood/on_mob_creation(mob/living/carbon/human/thinblood)
	if(!ishuman(thinblood) || istype(thinblood, /mob/living/carbon/human/dummy) || thinblood.get_vampire_generation())
		return
	if(type in thinblood.dna?.species?.restricted_vices)
		return
	thinblood.AddComponent(/datum/component/vampirism/thinblood)

/datum/charflaw/thinblood/on_removal(mob/user)
	..()
	qdel(user.GetComponent(/datum/component/vampirism/thinblood))

/// Remove thinblooded's effect
/mob/living/carbon/human/proc/shed_thin_blood()
	var/datum/charflaw/thinblood/vice = get_flaw(/datum/charflaw/thinblood)
	if(vice)
		vices?.Remove(vice)
		if(charflaw == vice)
			charflaw = null
	qdel(GetComponent(/datum/component/vampirism/thinblood))

/datum/component/vampirism/thinblood
	vitae_fed = THINBLOOD_VITAE_FED
	vitae_hungry = THINBLOOD_VITAE_HUNGRY
	vitae_starving = THINBLOOD_VITAE_STARVING
	vitae_drain = THINBLOOD_VITAE_DRAIN
	vitae_per_blood_tick = THINBLOOD_VITAE_PER_BLOOD_TICK
	can_frenzy = FALSE
	endless_blood = FALSE
	bloodheal_max_level = 1

/datum/component/vampirism/thinblood/Initialize(generation = GENERATION_THINBLOOD, list/traits = THINBLOOD_TRAITS)
	return ..()

/datum/component/vampirism/thinblood/RegisterWithParent()
	var/mob/living/carbon/human/thinblood = parent
	vitae_cap_adjust = THINBLOOD_MAX_VITAE - thinblood.get_maxbloodpool()
	. = ..()
	RegisterSignal(thinblood, COMSIG_CARBON_RATE_SLEEP_SPOT, PROC_REF(on_rate_sleep_spot))
	RegisterSignal(thinblood, COMSIG_PARENT_EXAMINE, PROC_REF(on_examine))
	thinblood.AddComponent(/datum/component/sunlight_vulnerability, damage = THINBLOOD_SUN_DAMAGE, drain = THINBLOOD_SUN_DRAIN)
	thinblood.AddComponent(/datum/component/vampire_disguise/thinblood, 0, THINBLOOD_DISGUISE_VITAE)
	thinblood.AddComponent(/datum/component/vitae_blood, THINBLOOD_VITAE_PER_BLOOD_LOST)
	thinblood.set_bloodpool(THINBLOOD_START_VITAE)
	to_chat(thinblood, span_bloody("My thin blood stirs. I must drink of the living, shun the sun and silver, and find a coffin to sleep in."))

/datum/component/vampirism/thinblood/UnregisterFromParent()
	var/mob/living/carbon/human/thinblood = parent
	UnregisterSignal(thinblood, list(COMSIG_CARBON_RATE_SLEEP_SPOT, COMSIG_PARENT_EXAMINE))
	if(!QDELETED(thinblood))
		thinblood.remove_status_effect(/datum/status_effect/debuff/vitae_starved)
		qdel(thinblood.GetComponent(/datum/component/vitae_blood))
		thinblood.remove_vampire_weaknesses()
	return ..()

/// True vampires know thin blood when they see it, disguise or not
/datum/component/vampirism/thinblood/proc/on_examine(mob/living/carbon/human/thinblood, mob/user, list/examine_list)
	SIGNAL_HANDLER
	if(user == thinblood)
		return
	if(!isobserver(user) && !user.mind?.has_antag_datum(/datum/antagonist/vampire))
		return
	examine_list += span_boldnotice("A thinblood. The Curse runs too weak in [thinblood.p_them()] to be passed on, though [thinblood.p_they()] could yet be sired in full.")

/// Unlike full vampires, you get tired, but have to sleep in a coffin
/datum/component/vampirism/thinblood/proc/on_rate_sleep_spot(mob/living/carbon/human/thinblood, list/sleep_spot)
	SIGNAL_HANDLER
	if(istype(thinblood.loc, /obj/structure/closet/crate/coffin))
		sleep_spot[SLEEP_SPOT_SLEEPY] = THINBLOOD_COFFIN_SLEEPY
		return
	sleep_spot[SLEEP_SPOT_SLEEPY] = 0
	sleep_spot[SLEEP_SPOT_REFUSAL] = "Sleep will not take me outside of a coffin."

/datum/component/vampirism/thinblood/handle_thirst(mob/living/carbon/human/vampire)
	. = ..()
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
	effectedstats = list(STATKEY_STR = -5, STATKEY_PER = -5, STATKEY_INT = -5, STATKEY_CON = -5, STATKEY_WIL = -5, STATKEY_SPD = -5, STATKEY_LCK = -5)
	duration = -1

/atom/movable/screen/alert/status_effect/debuff/vitae_starved
	name = "Bloodless"
	desc = "There is not a drop of vitae left in me. I am withering."
	icon_state = "thirst3"
