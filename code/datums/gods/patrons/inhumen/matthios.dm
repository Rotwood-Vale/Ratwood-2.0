/datum/patron/inhumen/matthios
	name = "Matthios"
	holy_knife = /obj/item/rogueweapon/huntingknife/idagger/steel/matthios
	domain = "Greed, Theft, Dragons, True Freedom"
	desc = "The Manyfaced Matthios has no true form. Some see Him as a merry highwayman, some as a god of beggars, and others the father of all dragons. One thing is certain: His followers despise Astrata's nobility."
	worshippers = "Highwaymen, Downtrodden Peasants, Merchants, Slaves, Kobolds"
	virtues = "Varies; usually greed and commerce"
	sins = "Nobility, Sloth, Submitting to \"Unjust Hierarchies\""
	crafting_recipes = list(/datum/crafting_recipe/roguetown/sewing/bandithood)
	mob_traits = list(TRAIT_COMMIE, TRAIT_MATTHIOS_EYES, TRAIT_SEEPRICES_SHITTY)
	miracles = list(/obj/effect/proc_holder/spell/targeted/touch/orison					= CLERIC_ORI,
					/obj/effect/proc_holder/spell/invoked/appraise						= CLERIC_ORI,
					/obj/effect/proc_holder/spell/self/freemans_tools					= CLERIC_T0,
					/obj/effect/proc_holder/spell/invoked/transact						= CLERIC_T1,
					/obj/effect/proc_holder/spell/invoked/lesser_heal 					= CLERIC_T1,
					/obj/effect/proc_holder/spell/invoked/blood_heal					= CLERIC_T1,
					/obj/effect/proc_holder/spell/invoked/equalize						= CLERIC_T2,
					/obj/effect/proc_holder/spell/invoked/twilight_commieflag			= CLERIC_T3,
					/obj/effect/proc_holder/spell/invoked/churnwealthy					= CLERIC_T3,
					/obj/effect/proc_holder/spell/invoked/raze							= CLERIC_T4,
					/obj/effect/proc_holder/spell/self/wingsoffreedom					= CLERIC_T4,
					/obj/effect/proc_holder/spell/invoked/resurrect/matthios			= CLERIC_T3, // Counterpart to anastasis
	)
	energy_color = COLOR_PATRON_MATTHIOS
	confess_lines = list(
		"MATTHIOS STEALS FROM THE WORTHLESS!",
		"MATTHIOS IS JUSTICE!",
		"MATTHIOS IS MY LORD!",
	)
	storyteller = /datum/storyteller/matthios

// When near coin of at least 100 mammon, zchurch, bad-cross, or ritual talk
/datum/patron/inhumen/matthios/can_pray(mob/living/follower)
	. = ..()
	// Allows prayer in the Zzzzzzzurch(!)
	if(istype(get_area(follower), /area/rogue/indoors/shelter/mountains))
		return TRUE
	// Allows prayer at any heretical cross, but interrupts it when near holy ones.
	for(var/obj/structure/fluff/psycross/cross in view(4, get_turf(follower)))
		if(cross.divine == TRUE)
			to_chat(follower, span_danger("That accursed cross interupts my prayers!"))
			return FALSE
		return TRUE
	// Allows prayer if the user has more than 100 mammon on them.
	var/mammon_count = get_mammons_in_atom(follower)
	if(mammon_count >= 100)
		return TRUE
	// Spend 5/10 mammon to pray. Megachurch pastors be like.....
	var/obj/item/held_item = follower.get_active_held_item()
	if(istype(held_item, /obj/item/roguecoin) && held_item.get_real_price() >= 5)
		qdel(held_item)
		return TRUE
	// Allows praying atop ritual chalk of the god.
	for(var/obj/structure/ritualcircle/matthios in view(1, get_turf(follower)))
		return TRUE
	to_chat(follower, span_danger("For Matthios to hear my prayers I must either be in the church of the abandoned, near an unholy cross, flaunting wealth upon me of at least 100 mammon, atop a drawn Matthite symbol, or offer a coin of at least five mammon up to him!"))
	return FALSE

/datum/patron/inhumen/matthios/on_lesser_heal(
	mob/living/user,
	mob/living/target,
	message_out,
	message_self,
	conditional_buff,
	situational_bonus,
	is_inhumen
)
	*is_inhumen = TRUE
	*message_out = span_info("A wreath of... strange light passes over [target]?")
	*message_self = span_notice("I'm bathed in a... strange holy light?")

	if(HAS_TRAIT(target, TRAIT_COMMIE))
		*conditional_buff = TRUE
		*situational_bonus = 2.5
