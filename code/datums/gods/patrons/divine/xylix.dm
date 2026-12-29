/datum/patron/divine/xylix
	name = "Xylix"
	holy_knife = /obj/item/rogueweapon/huntingknife/idagger/steel/devilsknife
	domain = "Trickery, Freedom, Inspiration, Fate, Fluvians"
	desc = "The Trickster is an unknown amongst the Pantheon. They created the Fluvian race with the gift of Fate, and serve the sole purpose of pulling pranks on Gods and Mortals alike. Their followers see freedom as an absolute, and despise slavery."
	worshippers = "Gamblers, Bards, Artists, The Silver-Tongued, Fluvians"
	virtues = "Humor, Friendship, Joy"
	sins = "Slavery, Seriousness, Servility"
	mob_traits = list(TRAIT_XYLIX)
	miracles = list(/obj/effect/proc_holder/spell/targeted/touch/orison				= CLERIC_ORI,
					/obj/effect/proc_holder/spell/self/xylixslip					= CLERIC_T0,
					/obj/effect/proc_holder/spell/invoked/ventriloquism				= CLERIC_T0,
					/obj/effect/proc_holder/spell/invoked/xylixlian_luck        	= CLERIC_T1,
					/obj/effect/proc_holder/spell/invoked/lesser_heal 				= CLERIC_T1,
					/obj/effect/proc_holder/spell/invoked/mockery					= CLERIC_T1,
					/obj/effect/proc_holder/spell/invoked/blood_heal				= CLERIC_T2,
					/datum/action/cooldown/spell/projectile/fetch/miracle 			= CLERIC_T2,
					/datum/action/cooldown/spell/projectile/repel/miracle 			= CLERIC_T2,
					/obj/effect/proc_holder/spell/invoked/mimicry					= CLERIC_T2,
					/obj/effect/proc_holder/spell/invoked/mastersillusion			= CLERIC_T2,
					/datum/action/cooldown/spell/slick_trick/small					= CLERIC_T3,
					/datum/action/cooldown/spell/slick_trick/grand					= CLERIC_T4,
					/obj/effect/proc_holder/spell/invoked/abscond					= CLERIC_T4,
					/obj/effect/proc_holder/spell/invoked/wound_heal				= CLERIC_T4,
	)
	energy_color = COLOR_PATRON_XYLIX
	traits_tier = list(TRAIT_XYLIX_DEVOTEE = CLERIC_T0) //Requires a minimal holy skill or the 'Devotee' virtue to unlock. Rerolls luck events
	confess_lines = list(
		"ASTRATA IS MY LIGHT!",
		"NOC IS NIGHT!",
		"DENDOR PROVIDES!",
		"ABYSSOR COMMANDS THE WAVES!",
		"RAVOX IS JUSTICE!",
		"ALL SOULS FIND THEIR WAY TO NECRA!",
		"HAHAHAHA! AHAHAHA! HAHAHAHA!",
		"PESTRA SOOTHES ALL ILLS!",
		"MALUM IS MY MUSE!",
		"EORA BRINGS US TOGETHER!",
		"LONG LIVE ZIZO!",
		"GRAGGAR IS THE BEAST I WORSHIP!",
		"MATTHIOS IS MY LORD!",
		"BAOTHA IS MY JOY!",
		"REBUKE THE HERETICAL- PSYDON ENDURES!",
	)
	storyteller = /datum/storyteller/xylix

// Near a gambling machine, cross, or within the church
/datum/patron/divine/xylix/can_pray(mob/living/follower)
	. = ..()
	// Allows prayer near psycross
	for(var/obj/structure/fluff/psycross/cross in view(4, get_turf(follower)))
		if(cross.divine == FALSE)
			to_chat(follower, span_danger("That defiled cross interupts my prayers!"))
			return FALSE
		return TRUE
	// Allows prayer in the church
	if(istype(get_area(follower), /area/rogue/indoors/town/church))
		return TRUE
	// Allows prayer near gambling machines.
	for(var/obj/structure/roguemachine/lottery_roguetown/L in view(4, get_turf(follower)))
		return TRUE
	to_chat(follower, span_danger("For Xylix to hear my prayer I must either pray within the church, near a psycross, or near a machine of fortune blessed by the grand jester.."))
	return FALSE

/datum/patron/divine/xylix/on_lesser_heal(
	mob/living/user,
	mob/living/target,
	message_out,
	message_self,
	conditional_buff,
	situational_bonus
)
	*message_out = span_info("A fugue seems to manifest briefly across [target]!")
	*message_self = span_notice("My wounds vanish as if they had never been there! ")

	if(prob(20))
		*conditional_buff = TRUE
		*situational_bonus = -1.25
		*message_out = span_warning("Xylix twists the fate of [target] to heal less than usual!")
		*message_self = span_warning("Xylix twists your fate to heal less than usual!")
	else if(prob(60))
		*conditional_buff = TRUE
		*situational_bonus = rand(1, 2.5)
		*message_out = span_notice("Xylix brings fortune and heals [target] more than usual!")
		*message_self = span_notice("Xylix brings fortune and heals you more than usual!")
