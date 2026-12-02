/datum/status_effect/buff
	status_type = STATUS_EFFECT_REFRESH
	/// Buffs sharing this group are mutually exclusive; only the highest exclusive_priority stays.
	var/exclusive_group = null
	/// Higher wins within a group; on a tie the incumbent is kept.
	var/exclusive_priority = 0
	/// TRUE if refused on-apply by a stronger group member
	var/rejected_by_exclusion = FALSE


/datum/status_effect/buff/drunk
	id = "drunk"
	alert_type = /atom/movable/screen/alert/status_effect/buff/drunk
	effectedstats = list(STATKEY_INT = -2, STATKEY_WIL = 1)
	duration = 5 MINUTES

/atom/movable/screen/alert/status_effect/buff/drunk
	name = "Drunk"
	desc = ""
	icon_state = "drunk"

/atom/movable/screen/alert/status_effect/buff/drunkmurk
	name = "Murk-Knowledge"
	desc = ""
	icon_state = "drunk"

/atom/movable/screen/alert/status_effect/buff/drunknoc
	name = "Noc-Shine Strength"
	desc = ""
	icon_state = "drunk"

/datum/status_effect/buff/murkwine
	id = "murkwine"
	alert_type = /atom/movable/screen/alert/status_effect/buff/drunkmurk
	effectedstats = list(STATKEY_INT = 5)
	duration = 2 MINUTES

/datum/status_effect/buff/nocshine
	id = "nocshine"
	alert_type = /atom/movable/screen/alert/status_effect/buff/drunknoc
	effectedstats = list(STATKEY_STR = 1, STATKEY_WIL = 1)
	duration = 2 MINUTES

/datum/status_effect/buff/snackbuff
	id = "snack"
	alert_type = /atom/movable/screen/alert/status_effect/buff/snackbuff
	effectedstats = list(STATKEY_WIL = 1)
	duration = 8 MINUTES

/atom/movable/screen/alert/status_effect/buff/snackbuff
	name = "Good snack"
	desc = "Better than plain bread. Tasty."
	icon_state = "foodbuff"

/datum/status_effect/buff/snackbuff/on_apply() //can't stack two snack buffs, it'll keep the highest one
	. = ..()
	owner.add_stress(/datum/stressevent/goodsnack)
	if(owner.has_status_effect(/datum/status_effect/buff/greatsnackbuff))
		owner.remove_status_effect(/datum/status_effect/buff/snackbuff)


/datum/status_effect/buff/greatsnackbuff
	id = "greatsnack"
	alert_type = /atom/movable/screen/alert/status_effect/buff/greatsnackbuff
	effectedstats = list(STATKEY_CON = 1,STATKEY_WIL = 1)
	duration = 10 MINUTES

/atom/movable/screen/alert/status_effect/buff/greatsnackbuff
	name = "Great Snack!"
	desc = "Nothing like a great and nutritious snack to help you on that final stretch. I feel invigorated."
	icon_state = "foodbuff"

/datum/status_effect/buff/greatsnackbuff/on_apply()
	. = ..()
	owner.add_stress(/datum/stressevent/greatsnack)
	if(owner.has_status_effect(/datum/status_effect/buff/snackbuff)) //most of the time you technically shouldn't need to check this, but otherwise you get runtimes, so keep it
		owner.remove_status_effect(/datum/status_effect/buff/snackbuff)

/datum/status_effect/buff/mealbuff
	id = "meal"
	alert_type = /atom/movable/screen/alert/status_effect/buff/mealbuff
	effectedstats = list(STATKEY_CON = 1)
	duration = 30 MINUTES

/atom/movable/screen/alert/status_effect/buff/mealbuff
	name = "Good meal"
	desc = "A meal a day keeps the barber away, or at least it makes it slightly easier."
	icon_state = "foodbuff"

/datum/status_effect/buff/mealbuff/on_apply()
	. = ..()
	owner.add_stress(/datum/stressevent/goodmeal)
	if(owner.has_status_effect(/datum/status_effect/buff/greatmealbuff))
		owner.remove_status_effect(/datum/status_effect/buff/mealbuff)

/datum/status_effect/buff/greatmealbuff
	id = "greatmeal"
	alert_type = /atom/movable/screen/alert/status_effect/buff/greatmealbuff
	effectedstats = list(STATKEY_CON = 1, STATKEY_WIL = 1)
	duration = 30 MINUTES

/atom/movable/screen/alert/status_effect/buff/greatmealbuff
	name = "Great meal!"
	desc = "That meal was something akin to a noble's feast! It's bound to keep me energized for an entire day."
	icon_state = "foodbuff"

/datum/status_effect/buff/greatmealbuff/on_apply()
	. = ..()
	owner.add_stress(/datum/stressevent/greatmeal)
	if(owner.has_status_effect(/datum/status_effect/buff/mealbuff))
		owner.remove_status_effect(/datum/status_effect/buff/mealbuff) //can't stack two meal buffs, it'll keep the highest one

/datum/status_effect/buff/sweet
	id = "sugar"
	alert_type = /atom/movable/screen/alert/status_effect/buff/sweet
	effectedstats = list(STATKEY_LCK = 1)
	duration = 8 MINUTES

/atom/movable/screen/alert/status_effect/buff/sweet
	name = "Sweet embrace"
	desc = "Sweets are always a sign of good luck, everything goes well when you eat some of them."
	icon_state = "foodbuff"

/datum/status_effect/buff/sweet/on_apply()
	. = ..()
	owner.add_stress(/datum/stressevent/sweet)

/datum/status_effect/buff/druqks
	id = "druqks"
	alert_type = /atom/movable/screen/alert/status_effect/buff/druqks
	effectedstats = list(STATKEY_INT = 5,STATKEY_SPD = 3,STATKEY_LCK = -5)
	duration = 2 MINUTES

/datum/status_effect/buff/druqks/baotha
	id = "baothadruqks"

/datum/status_effect/buff/druqks/baotha/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_CRACKHEAD, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/buff/druqks/baotha/on_remove()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_CRACKHEAD, TRAIT_STATUS_EFFECT(id))
	owner.visible_message("[owner]'s eyes appear to return to normal.")

/datum/status_effect/buff/druqks/on_apply()
	. = ..()
	if(owner?.client)
		if(owner.client.screen && owner.client.screen.len)
			var/atom/movable/screen/plane_master/game_world/PM = locate(/atom/movable/screen/plane_master/game_world) in owner.client.screen
			PM.backdrop(owner)
			PM = locate(/atom/movable/screen/plane_master/game_world_fov_hidden) in owner.client.screen
			PM.backdrop(owner)
			PM = locate(/atom/movable/screen/plane_master/game_world_above) in owner.client.screen
			PM.backdrop(owner)
			owner.add_stress(/datum/stressevent/high)

/datum/status_effect/buff/druqks/on_remove()
	if(owner?.client)
		if(owner.client.screen && owner.client.screen.len)
			var/atom/movable/screen/plane_master/game_world/PM = locate(/atom/movable/screen/plane_master/game_world) in owner.client.screen
			PM.backdrop(owner)
			PM = locate(/atom/movable/screen/plane_master/game_world_fov_hidden) in owner.client.screen
			PM.backdrop(owner)
			PM = locate(/atom/movable/screen/plane_master/game_world_above) in owner.client.screen
			PM.backdrop(owner)
			owner.remove_stress(/datum/stressevent/high)

	. = ..()

/atom/movable/screen/alert/status_effect/buff/druqks
	name = "High"
	desc = ""
	icon_state = "acid"

/datum/status_effect/buff/ozium
	id = "ozium"
	alert_type = /atom/movable/screen/alert/status_effect/buff/druqks
	effectedstats = list(STATKEY_SPD = -5, STATKEY_PER = 2)
	duration = 30 SECONDS

/datum/status_effect/buff/ozium/on_apply()
	. = ..()
	owner.add_stress(/datum/stressevent/ozium)
	ADD_TRAIT(owner, TRAIT_NOPAIN, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/buff/ozium/on_remove()
	owner.remove_stress(/datum/stressevent/ozium)
	REMOVE_TRAIT(owner, TRAIT_NOPAIN, TRAIT_STATUS_EFFECT(id))
	. = ..()

/datum/status_effect/buff/moondust
	id = "moondust"
	alert_type = /atom/movable/screen/alert/status_effect/buff/druqks
	effectedstats = list(STATKEY_SPD = 2, STATKEY_WIL = 2, STATKEY_INT = -2)
	duration = 30 SECONDS

/datum/status_effect/buff/moondust/nextmove_modifier()
	return 0.8

/datum/status_effect/buff/moondust/on_apply()
	. = ..()
	owner.add_stress(/datum/stressevent/moondust)

/datum/status_effect/buff/moondust_purest
	id = "purest moondust"
	alert_type = /atom/movable/screen/alert/status_effect/buff/druqks
	effectedstats = list(STATKEY_SPD = 3, STATKEY_WIL = 3, STATKEY_INT = -2)
	duration = 40 SECONDS

/datum/status_effect/buff/moondust_purest/nextmove_modifier()
	return 0.8

/datum/status_effect/buff/moondust_purest/on_apply()
	. = ..()
	owner.add_stress(/datum/stressevent/moondust_purest)

/datum/status_effect/buff/herozium
	id = "herozium"
	alert_type = /atom/movable/screen/alert/status_effect/buff/druqks
	effectedstats = list(STATKEY_SPD = -5, STATKEY_WIL = 4, STATKEY_INT = -3, STATKEY_CON = 3)
	duration = 80 SECONDS
	var/originalcmode = ""

/datum/status_effect/buff/herozium/nextmove_modifier()
	return 1.2

/datum/status_effect/buff/herozium/on_apply()
	. = ..()
	owner.add_stress(/datum/stressevent/ozium)
	ADD_TRAIT(owner, TRAIT_NOPAIN, TRAIT_STATUS_EFFECT(id))
	ADD_TRAIT(owner, TRAIT_CRITICAL_RESISTANCE, TRAIT_STATUS_EFFECT(id))
	originalcmode = owner.cmode_music
	owner.cmode_music = 'sound/music/combat_ozium.ogg'

/datum/status_effect/buff/herozium/on_remove()
	owner.remove_stress(/datum/stressevent/ozium)
	REMOVE_TRAIT(owner, TRAIT_NOPAIN, TRAIT_STATUS_EFFECT(id))
	REMOVE_TRAIT(owner, TRAIT_CRITICAL_RESISTANCE, TRAIT_STATUS_EFFECT(id))
	owner.cmode_music = originalcmode
	. = ..()

/datum/status_effect/buff/starsugar
	id = "starsugar"
	alert_type = /atom/movable/screen/alert/status_effect/buff/druqks
	effectedstats = list(STATKEY_SPD = 4, STATKEY_WIL = 4, STATKEY_INT = -3, STATKEY_CON = -3)
	duration = 80 SECONDS
	var/originalcmode = ""

/datum/status_effect/buff/starsugar/nextmove_modifier()
	return 0.7

/datum/status_effect/buff/starsugar/on_apply()
	. = ..()
	owner.add_stress(/datum/stressevent/starsugar)
	ADD_TRAIT(owner, TRAIT_DODGEEXPERT, TRAIT_STATUS_EFFECT(id))
	ADD_TRAIT(owner, TRAIT_DARKVISION, TRAIT_STATUS_EFFECT(id))
	if(owner.has_status_effect(/datum/status_effect/debuff/sleepytime) || owner.has_status_effect(/datum/status_effect/debuff/sleepytime/t2) || owner.has_status_effect(/datum/status_effect/debuff/sleepytime/t3))
		var/mob/living/carbon/human/H = owner
		H.remove_sleep_depravation(TRUE)
	originalcmode = owner.cmode_music
	owner.cmode_music = 'sound/music/combat_starsugar.ogg'


/datum/status_effect/buff/starsugar/on_remove()
	REMOVE_TRAIT(owner, TRAIT_DODGEEXPERT, TRAIT_STATUS_EFFECT(id))
	REMOVE_TRAIT(owner, TRAIT_DARKVISION, TRAIT_STATUS_EFFECT(id))
	owner.remove_stress(/datum/stressevent/starsugar)
	owner.cmode_music = originalcmode
	. = ..()

/datum/status_effect/buff/weed
	id = "weed"
	alert_type = /atom/movable/screen/alert/status_effect/buff/weed
	effectedstats = list(STATKEY_INT = 2,STATKEY_SPD = -2,STATKEY_LCK = 2)
	duration = 10 SECONDS

/datum/status_effect/buff/weed/on_apply()
	. = ..()
	owner.add_stress(/datum/stressevent/weed)
	if(owner?.client)
		if(owner.client.screen && owner.client.screen.len)
			var/atom/movable/screen/plane_master/game_world/PM = locate(/atom/movable/screen/plane_master/game_world) in owner.client.screen
			PM.backdrop(owner)
			PM = locate(/atom/movable/screen/plane_master/game_world_fov_hidden) in owner.client.screen
			PM.backdrop(owner)
			PM = locate(/atom/movable/screen/plane_master/game_world_above) in owner.client.screen
			PM.backdrop(owner)

/datum/status_effect/buff/weed/on_remove()
	if(owner?.client)
		if(owner.client.screen && owner.client.screen.len)
			var/atom/movable/screen/plane_master/game_world/PM = locate(/atom/movable/screen/plane_master/game_world) in owner.client.screen
			PM.backdrop(owner)
			PM = locate(/atom/movable/screen/plane_master/game_world_fov_hidden) in owner.client.screen
			PM.backdrop(owner)
			PM = locate(/atom/movable/screen/plane_master/game_world_above) in owner.client.screen
			PM.backdrop(owner)

	. = ..()

/atom/movable/screen/alert/status_effect/buff/weed
	name = "Dazed"
	desc = ""
	icon_state = "weed"

/datum/status_effect/buff/vitae
	id = "druqks"
	alert_type = /atom/movable/screen/alert/status_effect/buff/vitae
	effectedstats = list(STATKEY_LCK = 2)
	duration = 1 MINUTES

/datum/status_effect/buff/vitae/on_apply()
	. = ..()
	owner.add_stress(/datum/stressevent/high)
	SEND_SIGNAL(owner, COMSIG_LUX_TASTED)
	if(ishuman(owner))
		complete_zgoal(owner, /datum/zizogoal/drinklux)

/datum/status_effect/buff/vitae/on_remove()
	owner.remove_stress(/datum/stressevent/high)

	. = ..()

/datum/status_effect/buff/abyss //for smokes
	id = "abyss"
	alert_type = /atom/movable/screen/alert/status_effect/buff/druqks
	effectedstats = list(STATKEY_SPD = -1, STATKEY_PER = 1)
	duration = 30 SECONDS

/datum/status_effect/buff/abyss/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_PSYCHOSIS, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/buff/abyss/on_remove()
	REMOVE_TRAIT(owner, TRAIT_PSYCHOSIS, TRAIT_STATUS_EFFECT(id))
	. = ..()

/datum/status_effect/buff/fermented_crab
	id = "fermented_crab"
	alert_type = /atom/movable/screen/alert/status_effect/buff/fermented_crab
	effectedstats = list(STATKEY_WIL = 2, STATKEY_CON = -2)
	duration = 5 MINUTES
	/// TRUE if the user had TRAIT_LIMPDICK and we have to reapply if after the trait expires
	var/had_limpdick = FALSE
	/// TRUE if the user had disfunctional pintle and we have to make it disfunctional again on trait expiration
	var/had_disfunctional_pintle = FALSE

/datum/status_effect/buff/fermented_crab/on_apply()
	. = ..()
	if(HAS_TRAIT(owner, TRAIT_LIMPDICK))
		REMOVE_TRAIT(owner, TRAIT_LIMPDICK, TRAIT_STATUS_EFFECT(id))
		had_limpdick = TRUE

	var/obj/item/organ/penis/pintle = owner.getorganslot(ORGAN_SLOT_PENIS)
	if(!pintle.functional)
		pintle.functional = TRUE
		had_disfunctional_pintle = TRUE

	owner?.sexcon?.set_charge(owner?.sexcon?.get_max_charge())

/datum/status_effect/buff/fermented_crab/on_remove()
	. = ..()
	if(had_limpdick)
		ADD_TRAIT(owner, TRAIT_LIMPDICK, TRAIT_STATUS_EFFECT(id))
	if(had_disfunctional_pintle)
		var/obj/item/organ/penis/pintle = owner.getorganslot(ORGAN_SLOT_PENIS)
		pintle.functional = FALSE

/atom/movable/screen/alert/status_effect/buff/fermented_crab
	name = "INVIGORATED"
	desc = "Fermented crab tasted like shit. But I'm full of vigor now!"

/datum/status_effect/buff/cum_consumed
	id = "cum_consumed"
	alert_type = /atom/movable/screen/alert/status_effect/buff/cum_consumed
	duration = 10 MINUTES

/datum/status_effect/buff/cum_consumed/on_apply()
	. = ..()
	if(owner.has_flaw(/datum/charflaw/addiction/lovefiend))
		owner.add_stress(/datum/stressevent/cumconsumed)

/datum/status_effect/buff/cum_consumed/on_remove()
	if(owner.has_flaw(/datum/charflaw/addiction/lovefiend))
		owner.remove_stress(/datum/stressevent/cumconsumed)
	. = ..()

/atom/movable/screen/alert/status_effect/buff/cum_consumed
	name = "Cumdrunk"
	desc = "I've swallowed someone's load..."
	icon_state = "drunk"

/atom/movable/screen/alert/status_effect/buff/vitae
	name = "Invigorated"
	desc = "I have supped on the finest of delicacies: life!"

/atom/movable/screen/alert/status_effect/buff/featherfall
	name = "Featherfall"
	desc = "I am somewhat protected against falling from heights."
	icon_state = "buff"

/datum/status_effect/buff/featherfall
	id = "featherfall"
	alert_type = /atom/movable/screen/alert/status_effect/buff/featherfall
	duration = 1 MINUTES

/datum/status_effect/buff/featherfall/on_apply()
	. = ..()
	to_chat(owner, span_warning("I feel lighter."))
	ADD_TRAIT(owner, TRAIT_NOFALLDAMAGE2, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/buff/featherfall/on_remove()
	. = ..()
	to_chat(owner, span_warning("The feeling of lightness fades."))
	REMOVE_TRAIT(owner, TRAIT_NOFALLDAMAGE2, TRAIT_STATUS_EFFECT(id))

/atom/movable/screen/alert/status_effect/buff/darkvision
	name = "Darkvision"
	desc = "I can see in the dark somewhat."
	icon_state = "buff"

/datum/status_effect/buff/darkvision
	id = "darkvision"
	alert_type = /atom/movable/screen/alert/status_effect/buff/darkvision
	duration = 15 MINUTES

/datum/status_effect/buff/darkvision/on_apply(mob/living/new_owner, assocskill)
	if(assocskill)
		duration += 5 MINUTES * assocskill
	. = ..()
	to_chat(owner, span_warning("The darkness fades somewhat."))
	ADD_TRAIT(owner, TRAIT_DARKVISION, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/buff/darkvision/on_remove()
	. = ..()
	to_chat(owner, span_warning("The darkness returns to normal."))
	REMOVE_TRAIT(owner, TRAIT_DARKVISION, TRAIT_STATUS_EFFECT(id))

/atom/movable/screen/alert/status_effect/buff/longstrider
	name = "Longstrider"
	desc = "I can easily walk through rough terrain."
	icon_state = "buff"

/datum/status_effect/buff/longstrider
	id = "longstrider"
	alert_type = /atom/movable/screen/alert/status_effect/buff/longstrider
	duration = 15 MINUTES

/datum/status_effect/buff/longstrider/on_apply()
	. = ..()
	to_chat(owner, span_warning("I am unburdened by the terrain."))
	ADD_TRAIT(owner, TRAIT_LONGSTRIDER, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/buff/longstrider/on_remove()
	. = ..()
	to_chat(owner, span_warning("The rough floors slow my travels once again."))
	REMOVE_TRAIT(owner, TRAIT_LONGSTRIDER, TRAIT_STATUS_EFFECT(id))

/atom/movable/screen/alert/status_effect/buff/magearmor
	name = "Weakened Barrier"
	desc = "My magical barrier is weakened."
	icon_state = "stressvg"

/datum/status_effect/buff/magearmor
	id = "magearmor"
	alert_type = /atom/movable/screen/alert/status_effect/buff/magearmor

/datum/status_effect/buff/magearmor/on_apply()
	. = ..()
	playsound(owner, 'sound/magic/magearmordown.ogg', 75, FALSE)
	duration = (7-owner.get_skill_level(/datum/skill/magic/arcane)) MINUTES

/datum/status_effect/buff/magearmor/on_remove()
	. = ..()
	to_chat(owner, span_warning("My magical barrier reforms."))
	playsound(owner, 'sound/magic/magearmorup.ogg', 75, FALSE)
	owner.magearmor = 0

/atom/movable/screen/alert/status_effect/buff/scalearmor
	name = "Scale Struck"
	desc = "My scales were struck. They can't take another strike in place of my armour!"
	icon_state = "stressvg"

/datum/status_effect/buff/scalearmor
	id = "scalearmor"
	alert_type = /atom/movable/screen/alert/status_effect/buff/scalearmor

/datum/status_effect/buff/scalearmor/on_apply()
	. = ..()
	playsound(owner, 'sound/combat/sharpness_loss1.ogg', 75, FALSE)
	duration = 3 MINUTES//A flat rate of 3 minutes, no matter what. Maybe change this to CON?

/datum/status_effect/buff/scalearmor/on_remove()
	. = ..()
	to_chat(owner, span_warning("My scales could probably stand another blow."))
	playsound(owner, 'sound/combat/sharpness_loss2.ogg', 75, FALSE)
	owner.scalearmor = 0

// Warden area buff
/datum/status_effect/buff/wardenbuff
	id = "wardenbuff"
	alert_type = /atom/movable/screen/alert/status_effect/buff/wardenbuff
	effectedstats = list(STATKEY_SPD = 1, STATKEY_PER = 3)

/datum/status_effect/buff/wardenbuff/process()
	. = ..()
	var/area/rogue/our_area = get_area(owner)
	if(!istype(our_area) || !(our_area.warden_area))
		owner.remove_status_effect(/datum/status_effect/buff/wardenbuff)

/datum/status_effect/buff/wardenbuff/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_LONGSTRIDER, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/buff/wardenbuff/on_remove()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_LONGSTRIDER, TRAIT_STATUS_EFFECT(id))

/atom/movable/screen/alert/status_effect/buff/wardenbuff
	name = "Woodsman"
	desc = "I've trekked these woods for some time now. I find traversal easier here."
	icon_state = "guardsman"

// Innkeeper area buff
/datum/status_effect/buff/barkeepbuff
	id = "barkeepbuff"
	alert_type = /atom/movable/screen/alert/status_effect/buff/barkeepbuff
	effectedstats = list(STATKEY_CON = 1,STATKEY_WIL = 1, STATKEY_SPD = 1, STATKEY_STR = 3)

/datum/status_effect/buff/barkeepbuff/process()
	. = ..()
	var/area/rogue/our_area = get_area(owner)
	if(!istype(our_area) || !(our_area.tavern_area))
		owner.remove_status_effect(/datum/status_effect/buff/barkeepbuff)

/atom/movable/screen/alert/status_effect/buff/barkeepbuff
	name = "Vigilant Tavernkeep"
	desc = "My home. I watch vigilantly and respond swiftly."
	icon_state = "drunk"

// Guard area buff
/datum/status_effect/buff/guardbuffone
	id = "guardbuffone"
	alert_type = /atom/movable/screen/alert/status_effect/buff/guardbuffone
	effectedstats = list(STATKEY_CON = 1,STATKEY_WIL = 1, STATKEY_SPD = 1, STATKEY_PER = 2)

/datum/status_effect/buff/guardbuffone/process()
	. = ..()
	var/area/rogue/our_area = get_area(owner)
	if(!istype(our_area) || !(our_area.town_area))
		owner.remove_status_effect(/datum/status_effect/buff/guardbuffone)

/atom/movable/screen/alert/status_effect/buff/guardbuffone
	name = "Vigilant Guardsman"
	desc = "My home. I watch vigilantly and respond swiftly."
	icon_state = "guardsman"

// Dungeoneer area buff
/datum/status_effect/buff/dungeoneerbuff
	id = "dungeoneerbuff"
	alert_type = /atom/movable/screen/alert/status_effect/buff/dungeoneerbuff
	effectedstats = list(STATKEY_CON = 1,STATKEY_WIL = 1, STATKEY_STR = 2)//This only works in 2 small areas on the entire map

/datum/status_effect/buff/dungeoneerbuff/process()
	. = ..()
	var/area/rogue/our_area = get_area(owner)
	if(!istype(our_area) || !(our_area.cell_area))
		owner.remove_status_effect(/datum/status_effect/buff/dungeoneerbuff)

/datum/status_effect/buff/dungeoneerbuff/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_CIVILIZEDBARBARIAN, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/buff/dungeoneerbuff/on_remove()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_CIVILIZEDBARBARIAN, TRAIT_STATUS_EFFECT(id))

/atom/movable/screen/alert/status_effect/buff/dungeoneerbuff
	name = "Ruthless Jailor"
	desc = "This is my sanctuary. I can overpower any opposition that dares breach it."
	icon_state = "buff"

// Viewing arena buff
/datum/status_effect/buff/viewingbuff
	id = "viewingbuff"
	alert_type = /atom/movable/screen/alert/status_effect/buff/viewingbuff
	effectedstats = list(STATKEY_PER = 2)

/datum/status_effect/buff/viewingbuff/process()
	. = ..()
	var/area/rogue/our_area = get_area(owner)
	if(!istype(our_area) || !(our_area.viewing_area))
		owner.remove_status_effect(/datum/status_effect/buff/viewingbuff)

/atom/movable/screen/alert/status_effect/buff/viewingbuff
	name = "Good View"
	desc = "This area is built to give a better view."
	icon_state = "guardsman"

// Holy area buff
/datum/status_effect/debuff/holy_blessing
	id = "holyblessing"
	alert_type = /atom/movable/screen/alert/status_effect/holy_empowerement
	effectedstats = list(
		STATKEY_STR = 2,
		STATKEY_PER = 2,
		STATKEY_INT = 2,
		STATKEY_CON = 2,
		STATKEY_WIL = 2,
		STATKEY_SPD = 2,
		STATKEY_LCK = 2,
	)

/datum/status_effect/debuff/holy_blessing/process()
	. = ..()
	var/area/rogue/our_area = get_area(owner)
	if(!istype(our_area) || !(our_area.holy_area))
		owner.remove_status_effect(/datum/status_effect/debuff/holy_blessing)

/atom/movable/screen/alert/status_effect/holy_empowerement
	name = "Holy Ground"
	desc = "These grounds are where I feel the most connection to my patron. Their blessing is strongest here!"
	icon_state = "guardsman"

// Lesser Miracle effect
/atom/movable/screen/alert/status_effect/buff/healing
	name = "Healing Miracle"
	desc = "Divine intervention relieves me of my ailments."
	icon_state = "lesser_heal"

#define MIRACLE_HEALING_FILTER "miracle_heal_glow"

/datum/status_effect/buff/healing
	id = "healing"
	alert_type = /atom/movable/screen/alert/status_effect/buff/healing
	duration = 10 SECONDS
	examine_text = "SUBJECTPRONOUN is bathed in a restorative aura!"
	var/healing_on_tick = 1
	var/tech_healing_modifier = 1
	/// Wound types this healing effect must leave untouched.
	var/list/excluded_wound_types
	/// Color of the outline applied during the heal
	var/outline_colour = "#c42424"

/datum/status_effect/buff/healing/on_creation(mob/living/new_owner, new_healing_on_tick, is_inhumen = FALSE, datum/patron/patron = /datum/patron/godless)
	healing_on_tick = new_healing_on_tick
	tech_healing_modifier = SSchimeric_tech.get_healing_multiplier()
	if(is_inhumen)
		// The penalty/benefit of healing tech is halved for inhumen followers
		tech_healing_modifier = 1 + ((tech_healing_modifier - 1) * 0.5)
	healing_on_tick *= tech_healing_modifier
	outline_colour = patron.energy_color
	return ..()

/datum/status_effect/buff/healing/on_apply()
	SEND_SIGNAL(owner, COMSIG_LIVING_MIRACLE_HEAL_APPLY, healing_on_tick, src)
	var/filter = owner.get_filter(MIRACLE_HEALING_FILTER)
	if(outline_colour == COLOR_PATRON_XYLIX)
		outline_colour = RANDOM_COLOUR
	if(!filter)
		owner.add_filter(MIRACLE_HEALING_FILTER, 2, list("type" = "outline", "color" = outline_colour, "alpha" = 60, "size" = 1))
	return TRUE

/datum/status_effect/buff/healing/tick()
	var/obj/effect/temp_visual/heal/heal_particle = new /obj/effect/temp_visual/heal_rogue(get_turf(owner))
	heal_particle.color = outline_colour
	if(heal_particle.color == COLOR_PATRON_XYLIX)
		animate(heal_particle, time = 2, loop = -1, color = "#FF0000")
		animate(time = 2, color = "#00FF00")
		animate(time = 2, color = "#0000FF")
	var/list/wCount = owner.get_wounds()
	if(owner.construct)
		return
	if(owner.get_blood_volume() < BLOOD_VOLUME_NORMAL)
		owner.set_blood_volume(min(owner.get_blood_volume()+healing_on_tick, BLOOD_VOLUME_NORMAL))
	if(wCount.len > 0)
		owner.heal_wounds(healing_on_tick, excluded_types = excluded_wound_types)
		owner.update_damage_overlays()
	if(HAS_TRAIT(owner, TRAIT_SIMPLE_WOUNDS))
		if(wCount.len > 0)
			owner.heal_wounds(healing_on_tick * 2, excluded_types = excluded_wound_types)
		owner.bleed_rate = owner.get_bleed_rate()
		if(!length(owner.get_wounds()) && !length(owner.get_embedded_objects()))
			owner.simple_bleeding = 0
			owner.bleed_rate = 0
	owner.adjustBruteLoss(-healing_on_tick, 0)
	owner.adjustFireLoss(-healing_on_tick, 0)
	owner.adjustOxyLoss(-healing_on_tick, 0)
	owner.adjustToxLoss(-healing_on_tick, 0)
	owner.adjustOrganLoss(ORGAN_SLOT_BRAIN, -healing_on_tick)
	owner.adjustCloneLoss(-healing_on_tick, 0)
	owner.updatehealth()
// Lesser miracle effect end

#define REWIND_AURA "originhealing"

/datum/status_effect/buff/originhealing // not affected by the heartbeast, since this is not really "healing", you're restoring someone in time. It will also only heal one limb at a time, to differ from other heals that are more uniform.
	id = "originhealing"
	alert_type = /atom/movable/screen/alert/status_effect/buff/healing
	duration = 10 SECONDS
	examine_text = "<font color='#ffae00'>SUBJECTPRONOUN is slowly being rewound in time!</font>"
	var/healing_on_tick = 2.5
	var/outline_colour = "#ffc558"
	var/increment

/datum/status_effect/buff/originhealing/on_creation(mob/living/new_owner, new_healing_on_tick)
	if(!isnull(new_healing_on_tick))
		healing_on_tick = new_healing_on_tick
	return ..()

/datum/status_effect/buff/originhealing/on_apply()
	var/filter = owner.get_filter(REWIND_AURA)
	if (!filter)
		owner.add_filter(REWIND_AURA, 2, list("type" = "outline", "color" = outline_colour, "alpha" = 60, "size" = 1))
	if(owner.has_status_effect(/datum/status_effect/buff/convergence))
		duration = 20 SECONDS
	return TRUE

/datum/status_effect/buff/originhealing/on_remove()
	. = ..()
	owner.remove_filter(REWIND_AURA)

/datum/status_effect/buff/originhealing/tick()
	var/obj/effect/temp_visual/heal/H = new /obj/effect/temp_visual/psyheal_rogue(get_turf(owner))
	H.color = "#ffda95"
	if(owner.get_blood_volume() < BLOOD_VOLUME_NORMAL)
		owner.set_blood_volume(min(owner.get_blood_volume()+healing_on_tick, BLOOD_VOLUME_NORMAL))

	// Rewind the most damaged limb.
	if(ishuman(owner))
		var/mob/living/carbon/human/HM = owner
		var/obj/item/bodypart/most_damaged
		for(var/obj/item/bodypart/BP in HM.bodyparts)
			if(QDELETED(BP) || !BP.is_organic_limb())
				continue
			if(!most_damaged || (BP.brute_dam + BP.burn_dam) > (most_damaged.brute_dam + most_damaged.burn_dam))
				most_damaged = BP

		if(most_damaged)
			var/total_damage = most_damaged.brute_dam + most_damaged.burn_dam
			if(total_damage > 0)
				//Vizier Time magic. SCALED HEALING. 36 healing over 10 seconds(Worse then over half acolyte heals with condition met, and basic keeper research)
				//with convergence extra duration, scales to 120 over 20 seconds. Worse then Eora and ravox, but better then others.
				increment++
				healing_on_tick = round((3 + (1/3)) * (2.71828 ** (0.08986 * increment)))
				most_damaged.heal_damage(healing_on_tick, healing_on_tick)
				HM.update_damage_overlays()

	var/list/wCount = owner.get_wounds()

	if(length(wCount))
		owner.heal_wounds(healing_on_tick * 2)
		owner.update_damage_overlays()

	owner.adjustOxyLoss(-healing_on_tick, 0)
	owner.adjustToxLoss(-healing_on_tick, 0)

	owner.adjustOrganLoss(ORGAN_SLOT_BRAIN, -healing_on_tick)
	owner.adjustCloneLoss(-healing_on_tick, 0)

	owner.stamina_add(-6)
	owner.energy_add(9)

#undef REWIND_AURA

/atom/movable/screen/alert/status_effect/buff/healing/campfire
	name = "Warming Respite"
	desc = "The warmth of a fire soothes my ails."
	icon_state = "campfire"

/datum/status_effect/buff/healing/campfire
	id = "healing_campfire"
	alert_type = /atom/movable/screen/alert/status_effect/buff/healing/campfire
	examine_text = null
	duration = 10 SECONDS
	excluded_wound_types = list(/datum/wound/slash/incision)

/atom/movable/screen/alert/status_effect/buff/campfire_stamina
	name = "Camp Rest"
	desc = "A break by the fire restores some of my energy."
	icon_state = "campfire"

/atom/movable/screen/alert/status_effect/buff/fireplace_stamina
	name = "Warming Respite"
	desc = "The warmth of a fire restores some of my energy."
	icon_state = "fireplace"

#define CAMPFIRE_BASE_FILTER "campfire_stamina"

/datum/status_effect/buff/campfire_stamina
	id = "stamina_campfire"
	alert_type = /atom/movable/screen/alert/status_effect/buff/campfire_stamina
	duration = 5 SECONDS
	examine_text = "SUBJECTPRONOUN is enjoying a brief respite."
	var/healing_on_tick = 5
	var/outline_colour = "#7e6a3e"
	var/tech_healing_modifier = 1

/datum/status_effect/buff/campfire_stamina/on_apply()
	var/filter = owner.get_filter(CAMPFIRE_BASE_FILTER)
	if (!filter)
		owner.add_filter(CAMPFIRE_BASE_FILTER, 2, list("type" = "outline", "color" = outline_colour, "alpha" = 60, "size" = 1))
	return TRUE

/datum/status_effect/buff/campfire_stamina/tick()
	if(owner.construct)
		return
	var/stamheal = healing_on_tick
	if(!owner.cmode)
		stamheal *= 2
	owner.energy_add(stamheal)
	if(owner.bodytemperature < 300)	//Apply heat to player if below certain normal
		owner.adjust_bodytemperature(5)

/datum/status_effect/buff/campfire_stamina/on_remove()
	owner.remove_filter(CAMPFIRE_BASE_FILTER)

/datum/status_effect/buff/campfire_stamina/fireplace
	alert_type = /atom/movable/screen/alert/status_effect/buff/fireplace_stamina

/datum/status_effect/buff/campfire
	id = "healing_campfire"
	alert_type = /atom/movable/screen/alert/status_effect/buff/healing/campfire
	examine_text = null
	var/healing_on_tick = 2
	duration = 6 SECONDS

/datum/status_effect/buff/campfire/tick()
	if(owner.cmode)
		return
	if(owner.construct)
		return
	var/obj/effect/temp_visual/heal/H = new /obj/effect/temp_visual/heal_rogue/campfire(get_turf(owner))
	H.color = "#c7aa5c"
	if(owner.get_blood_volume() < BLOOD_VOLUME_OKAY)
		owner.set_blood_volume(min(owner.get_blood_volume()+healing_on_tick, BLOOD_VOLUME_OKAY))
	var/list/wCount = owner.get_wounds()
	if(length(wCount))
		// Surgical openings must remain open until deliberately closed.
		owner.heal_wounds(healing_on_tick, list(/datum/wound/slash, /datum/wound/puncture, /datum/wound/bite, /datum/wound/bruise, /datum/wound/dynamic, /datum/wound/dislocation), list(/datum/wound/slash/incision))
		owner.update_damage_overlays()
	owner.adjustBruteLoss(-healing_on_tick, 0)
	owner.adjustFireLoss(-healing_on_tick, 0)
	owner.adjustOxyLoss(-healing_on_tick, 0)
	owner.adjustToxLoss(-healing_on_tick, 0)
	owner.adjustOrganLoss(ORGAN_SLOT_BRAIN, -healing_on_tick)
	owner.adjustCloneLoss(-healing_on_tick, 0)

#undef CAMPFIRE_BASE_FILTER

//Self healing for Martyr.
/datum/status_effect/buff/healing/prayer
	id = "healing_prayer_self"
	alert_type = /atom/movable/screen/alert/status_effect/buff/healing/prayer
	examine_text = "SUBJECTPRONOUN is burning with divine radiance!"
	outline_colour = "#b280df"
	duration = 12 SECONDS

/atom/movable/screen/alert/status_effect/buff/healing/prayer
	name = "Conviction"
	desc = "By faith alone, I will mend."

//BY FAITH ALONE. When Martyr heals via another Tennite praying.
/datum/status_effect/buff/healing/prayer_power
	id = "healing_prayer_received"
	alert_type = /atom/movable/screen/alert/status_effect/buff/healing/prayer_power
	examine_text = "SUBJECTPRONOUN is lit by divine radiance!"
	outline_colour = "#b280df"
	duration = 2 SECONDS

/atom/movable/screen/alert/status_effect/buff/healing/prayer_power
	name = "Blessed Respite"
	desc = "By faith, I lyve."

/datum/status_effect/prayer_cooldown
	id = "prayer_cooldown"
	status_type = STATUS_EFFECT_REFRESH
	duration = 1 MINUTES
	tick_interval = -1
	alert_type = /atom/movable/screen/alert/status_effect/prayer_cooldown

/atom/movable/screen/alert/status_effect/prayer_cooldown
	name = "Prayer Recovering"
	desc = "I must wait before another prayer can be answered. Prayers from others can still heal me."
	icon_state = "lesser_heal"
	color = "#b280df"

// Lay hands orison effect - gentle, slow healing
#define LAY_HANDS_FILTER "lay_hands_glow"

/atom/movable/screen/alert/status_effect/buff/lay_hands
	name = "Laying of Hands"
	desc = "Divine power flows through me, knitting my wounds."
	icon_state = "buff"

/datum/status_effect/buff/lay_hands
	id = "lay_hands"
	alert_type = /atom/movable/screen/alert/status_effect/buff/lay_hands
	duration = 10 SECONDS // Short duration - continuously refreshed while channeling
	examine_text = "SUBJECTPRONOUN is suffused with divine energy."
	var/healing_on_tick = 0.3 // Very weak healing compared to normal miracles
	/// Color outlining the mob being healed
	var/outline_colour = "#FFD700"

/datum/status_effect/buff/lay_hands/on_creation(mob/living/new_owner, new_healing_on_tick, datum/patron/patron = /datum/patron/godless)
	healing_on_tick = new_healing_on_tick
	outline_colour = patron.energy_color
	return ..()

/datum/status_effect/buff/lay_hands/on_apply()
	var/filter = owner.get_filter(LAY_HANDS_FILTER)
	if(outline_colour == COLOR_PATRON_XYLIX)
		outline_colour = RANDOM_COLOUR
	if (!filter)
		owner.add_filter(LAY_HANDS_FILTER, 2, list("type" = "outline", "color" = outline_colour, "alpha" = 50, "size" = 1))
	playsound(owner, 'sound/magic/churn.ogg', 50, FALSE)
	to_chat(owner, span_notice("Divine energy suffuses my body..."))
	return TRUE

/datum/status_effect/buff/lay_hands/tick()
	var/obj/effect/temp_visual/heal/heal_particle = new /obj/effect/temp_visual/heal_rogue(get_turf(owner))
	heal_particle.color = outline_colour
	if(heal_particle.color == COLOR_PATRON_XYLIX)
		animate(heal_particle, time = 2, loop = -1, color = "#FF0000")
		animate(time = 2, color = "#00FF00")
		animate(time = 2, color = "#0000FF")
	var/list/wCount = owner.get_wounds()
	if(!owner.construct)
		if(owner.get_blood_volume() < BLOOD_VOLUME_NORMAL)
			owner.set_blood_volume(min(owner.get_blood_volume()+(healing_on_tick * 0.5), BLOOD_VOLUME_NORMAL))
		if(wCount.len > 0)
			owner.heal_wounds(healing_on_tick)
			owner.update_damage_overlays()
		if(HAS_TRAIT(owner, TRAIT_SIMPLE_WOUNDS) && !length(owner.get_wounds()) && !length(owner.get_embedded_objects()))
			owner.simple_bleeding = 0
			owner.bleed_rate = 0
		owner.adjustBruteLoss(-healing_on_tick, 0)
		owner.adjustFireLoss(-healing_on_tick, 0)
		owner.adjustOxyLoss(-healing_on_tick * 0.5, 0)
		owner.adjustToxLoss(-healing_on_tick * 0.5, 0)
		owner.adjustOrganLoss(ORGAN_SLOT_BRAIN, -healing_on_tick * 0.5)

/datum/status_effect/buff/lay_hands/on_remove()
	owner.remove_filter(LAY_HANDS_FILTER)
	to_chat(owner, span_notice("The divine energy fades from my body."))

#undef LAY_HANDS_FILTER

#define BLOODHEAL_DUR_SCALE_PER_LEVEL 3 SECONDS
#define BLOODHEAL_RESTORE_DEFAULT 5
#define BLOODHEAL_RESTORE_SCALE_PER_LEVEL 2
#define BLOODHEAL_DUR_DEFAULT 10 SECONDS
// Bloodheal miracle effect
/atom/movable/screen/alert/status_effect/buff/bloodheal
	name = "Blood Miracle"
	desc = "Divine intervention is infusing me with lyfe's blood."
	icon_state = "bloodheal"

#define MIRACLE_BLOODHEAL_FILTER "miracle_bloodheal_glow"

/datum/status_effect/buff/bloodheal
	id = "bloodheal"
	alert_type = /atom/movable/screen/alert/status_effect/buff/bloodheal
	duration = BLOODHEAL_DUR_DEFAULT
	examine_text = "SUBJECTPRONOUN is bathed in a thick, pungent aura of iron!"
	var/healing_on_tick = BLOODHEAL_RESTORE_DEFAULT
	var/skill_level
	var/outline_colour = "#c42424"

/datum/status_effect/buff/bloodheal/on_creation(mob/living/new_owner, associated_skill)
	healing_on_tick = BLOODHEAL_RESTORE_DEFAULT + ((associated_skill > SKILL_LEVEL_NOVICE) ? (BLOODHEAL_RESTORE_SCALE_PER_LEVEL * associated_skill) : 0)
	skill_level = associated_skill
	duration = BLOODHEAL_DUR_DEFAULT + ((associated_skill > SKILL_LEVEL_NOVICE) ? (BLOODHEAL_DUR_SCALE_PER_LEVEL * associated_skill) : 0)
	return ..()

/datum/status_effect/buff/bloodheal/on_apply()
	var/filter = owner.get_filter(MIRACLE_BLOODHEAL_FILTER)
	if (!filter)
		owner.add_filter(MIRACLE_BLOODHEAL_FILTER, 2, list("type" = "outline", "color" = outline_colour, "alpha" = 60, "size" = 1))
	return TRUE

/datum/status_effect/buff/bloodheal/on_remove()
	. = ..()
	owner.remove_filter(MIRACLE_BLOODHEAL_FILTER)

/datum/status_effect/buff/bloodheal/tick()
	var/obj/effect/temp_visual/heal/H = new /obj/effect/temp_visual/heal_blood(get_turf(owner))
	H.color = "#FF0000"
	if(!owner.construct)
		if(skill_level >= SKILL_LEVEL_JOURNEYMAN)
			if(owner.get_blood_volume() < BLOOD_VOLUME_SURVIVE)
				owner.set_blood_volume(BLOOD_VOLUME_SURVIVE)
		if(owner.get_blood_volume() < BLOOD_VOLUME_NORMAL)
			owner.set_blood_volume(min(owner.get_blood_volume() + healing_on_tick, BLOOD_VOLUME_NORMAL))

#undef BLOODHEAL_DUR_SCALE_PER_LEVEL
#undef BLOODHEAL_RESTORE_DEFAULT
#undef BLOODHEAL_RESTORE_SCALE_PER_LEVEL
#undef BLOODHEAL_DUR_DEFAULT
// Bloodheal miracle effect end

// Necra's Vow healing effect
/datum/status_effect/buff/healing/necras_vow
	id = "healing"
	alert_type = /atom/movable/screen/alert/status_effect/buff/healing
	duration = -1
	healing_on_tick = 3
	outline_colour = "#bbbbbb"
	var/oh_god_it_hurts = FALSE

/datum/status_effect/buff/healing/necras_vow/on_apply()
	healing_on_tick = max(owner.get_skill_level(/datum/skill/magic/holy), 3)
	return TRUE

/datum/status_effect/buff/healing/necras_vow/tick()
	// In crit (by damage or by blood loss), Necra stops mending you and waits.
	// No self-revive and no extra damage from the Vow; someone else must save you.
	if(owner.stat != CONSCIOUS && (owner.health <= owner.crit_threshold || (owner.get_blood_volume() <= BLOOD_VOLUME_SURVIVE && !HAS_TRAIT(owner, TRAIT_BLOODLOSS_IMMUNE))))
		if(!oh_god_it_hurts)
			to_chat(owner, span_boldwarning("The everblack settles around you. Oblivion. Then, you hear it. You hear <i>HER</i>."))
			to_chat(owner, span_crit("<B>\"MINE.\"</B>"))
			owner.visible_message(span_warning("[owner]'s unconscious form suddenly arches back into a silent, rictus scream, blue motes spilling from their mouth!"))
			oh_god_it_hurts = TRUE
		var/obj/effect/temp_visual/heal/H = new /obj/effect/temp_visual/heal_rogue(get_turf(owner))
		H.color = "#33cabc"
		return
	if(oh_god_it_hurts)
		// Saved. The vow's mending resumes.
		oh_god_it_hurts = FALSE
		to_chat(owner, span_warning("The vice-like grip around your mortal coil eases, reluctantly. Not yet, then."))
	var/obj/effect/temp_visual/heal/H = new /obj/effect/temp_visual/heal_rogue(get_turf(owner))
	H.color = "#a5a5a5"
	var/list/wCount = owner.get_wounds()
	if(!owner.construct)
		if(owner.get_blood_volume() < BLOOD_VOLUME_NORMAL)
			owner.set_blood_volume(min(owner.get_blood_volume() + (healing_on_tick + 10), BLOOD_VOLUME_NORMAL))
		if(wCount.len > 0)
			owner.heal_wounds(healing_on_tick, list(/datum/wound/slash, /datum/wound/puncture, /datum/wound/bite, /datum/wound/bruise))
			owner.update_damage_overlays()
		owner.adjustBruteLoss(-healing_on_tick, 0)
		owner.adjustFireLoss(-healing_on_tick, 0)
		owner.adjustOxyLoss(-healing_on_tick, 0)
		owner.adjustToxLoss(-healing_on_tick, 0)
		owner.adjustOrganLoss(ORGAN_SLOT_BRAIN, -healing_on_tick)
		owner.adjustCloneLoss(-healing_on_tick, 0)

/atom/movable/screen/alert/status_effect/buff/psyhealing
	name = "Enduring"
	desc = "I am awash with sentimentality."
	icon_state = "buff"

/atom/movable/screen/alert/status_effect/buff/psyvived
	name = "Absolved"
	desc = "I feel a strange sense of peace."
	icon_state = "buff"

#define PSYDON_HEALING_FILTER "psydon_heal_glow"
#define PSYDON_REVIVED_FILTER "psydon_revival_glow"

/datum/status_effect/buff/psyhealing
	id = "psyhealing"
	alert_type = /atom/movable/screen/alert/status_effect/buff/psyhealing
	duration = 15 SECONDS
	examine_text = "SUBJECTPRONOUN stirs with a sense of ENDURING!"
	var/healing_on_tick = 1
	var/outline_colour = "#d3d3d3"

/datum/status_effect/buff/psyhealing/on_creation(mob/living/new_owner, new_healing_on_tick)
	healing_on_tick = new_healing_on_tick
	return ..()

/datum/status_effect/buff/psyhealing/on_apply()
	SEND_SIGNAL(owner, COMSIG_LIVING_MIRACLE_HEAL_APPLY, healing_on_tick, src)
	var/filter = owner.get_filter(PSYDON_HEALING_FILTER)
	if (!filter)
		owner.add_filter(PSYDON_HEALING_FILTER, 2, list("type" = "outline", "color" = outline_colour, "alpha" = 60, "size" = 1))
	return TRUE

/datum/status_effect/buff/psyhealing/tick()
	var/obj/effect/temp_visual/heal/H = new /obj/effect/temp_visual/psyheal_rogue(get_turf(owner))
	H.color = "#d3d3d3"
	var/list/wCount = owner.get_wounds()
	if(!owner.construct)
		if(wCount.len > 0)
			owner.heal_wounds(healing_on_tick * 1.75)
			owner.update_damage_overlays()
		owner.adjustOxyLoss(-healing_on_tick, 0)
		owner.adjustToxLoss(-healing_on_tick, 0)
		if(HAS_TRAIT(owner, TRAIT_SIMPLE_WOUNDS))
			if(wCount.len > 0)
				owner.heal_wounds(healing_on_tick * 2)
			owner.bleed_rate = owner.get_bleed_rate()
			if(!length(owner.get_wounds()) && !length(owner.get_embedded_objects()))
				owner.simple_bleeding = 0
				owner.bleed_rate = 0
		owner.adjustOrganLoss(ORGAN_SLOT_BRAIN, -healing_on_tick)
		owner.adjustCloneLoss(-healing_on_tick, 0)

/datum/status_effect/buff/psyvived
	id = "psyvived"
	alert_type = /atom/movable/screen/alert/status_effect/buff/psyvived
	duration = 30 SECONDS
	examine_text = "SUBJECTPRONOUN moves with an air of ABSOLUTION!"
	var/outline_colour = "#aa1717"

/datum/status_effect/buff/psyvived/on_creation(mob/living/new_owner)
	return ..()

/datum/status_effect/buff/psyvived/on_apply()
	var/filter = owner.get_filter(PSYDON_REVIVED_FILTER)
	if (!filter)
		owner.add_filter(PSYDON_REVIVED_FILTER, 2, list("type" = "outline", "color" = outline_colour, "alpha" = 60, "size" = 1))
	return TRUE

/datum/status_effect/buff/psyvived/tick()
	var/obj/effect/temp_visual/heal/H = new /obj/effect/temp_visual/psyheal_rogue(get_turf(owner))
	H.color = "#aa1717"

/datum/status_effect/buff/rockmuncher
	id = "rockmuncher"
	duration = 10 SECONDS
	var/healing_on_tick = 4

/datum/status_effect/buff/rockmuncher/on_creation(mob/living/new_owner, new_healing_on_tick)
	healing_on_tick = new_healing_on_tick
	return ..()

/datum/status_effect/buff/rockmuncher/tick()
	var/obj/effect/temp_visual/heal/H = new /obj/effect/temp_visual/heal_rogue(get_turf(owner))
	H.color = "#FF0000"
	var/list/wCount = owner.get_wounds()
	if(owner.construct)
		if(wCount.len > 0)
			owner.heal_wounds(healing_on_tick)
			owner.update_damage_overlays()
		owner.adjustBruteLoss(0.15*-healing_on_tick, 0)
		owner.adjustFireLoss(0.15*-healing_on_tick, 0)
		owner.adjustOxyLoss(0.15*-healing_on_tick, 0)
		owner.adjustToxLoss(0.15*-healing_on_tick, 0)
		owner.adjustOrganLoss(ORGAN_SLOT_BRAIN, 0.15*-healing_on_tick)
		owner.adjustCloneLoss(0.15*-healing_on_tick, 0)

//A very brief burst heal, from eating gems. Not stones.
//The better the gem, the better the heal.
/datum/status_effect/buff/gemmuncher
	id = "gemmuncher"
	alert_type = /atom/movable/screen/alert/status_effect/buff/gemmuncher
	duration = 4 SECONDS
	var/healing_on_tick = 3

/datum/status_effect/buff/gemmuncher/on_creation(mob/living/new_owner, new_healing_on_tick)
	healing_on_tick = new_healing_on_tick
	return ..()

/datum/status_effect/buff/gemmuncher/tick()
	var/obj/effect/temp_visual/heal/H = new /obj/effect/temp_visual/heal_rogue(get_turf(owner))
	H.color = "#FF0000"
	var/list/wCount = owner.get_wounds()
	if(iskobold(owner))
		if(wCount.len > 0)
			owner.heal_wounds(healing_on_tick)
			owner.update_damage_overlays()
		owner.adjustBruteLoss(0.15*-healing_on_tick, 0)
		owner.adjustFireLoss(0.15*-healing_on_tick, 0)
		owner.adjustOxyLoss(0.15*-healing_on_tick, 0)
		owner.adjustToxLoss(0.15*-healing_on_tick, 0)
		owner.adjustOrganLoss(ORGAN_SLOT_BRAIN, 0.15*-healing_on_tick)
		owner.adjustCloneLoss(0.15*-healing_on_tick, 0)

/atom/movable/screen/alert/status_effect/buff/gemmuncher
	name = "Gorged"
	desc = "I've devoured a gem."
	icon_state = "buff"

//Lesser stone eating. Far, far less ideal.
//Heals wounds based on stone level. Restores blood at a static rate.
/datum/status_effect/buff/rockmuncher_lesser
	id = "rockmuncher_lesser"
	alert_type = /atom/movable/screen/alert/status_effect/buff/rockmuncher_lesser
	duration = 10 SECONDS
	var/healing_on_tick = 1

/datum/status_effect/buff/rockmuncher_lesser/on_creation(mob/living/new_owner, new_healing_on_tick)
	healing_on_tick = new_healing_on_tick
	return ..()

/datum/status_effect/buff/rockmuncher_lesser/tick()
	var/obj/effect/temp_visual/heal/H = new /obj/effect/temp_visual/heal_rogue(get_turf(owner))
	H.color = "#FF0000"
	var/list/wCount = owner.get_wounds()
	if(iskobold(owner))
		if(wCount.len > 0)
			owner.heal_wounds(healing_on_tick)
			owner.update_damage_overlays()
		if(owner.get_blood_volume() < BLOOD_VOLUME_NORMAL)
			owner.set_blood_volume(min(owner.get_blood_volume()+4, BLOOD_VOLUME_NORMAL))

/atom/movable/screen/alert/status_effect/buff/rockmuncher_lesser
	name = "Sated"
	desc = "I've devoured a stone."
	icon_state = "buff"

/datum/status_effect/buff/mount_apple_healing
	id = "mount_apple_healing"
	duration = 8 SECONDS
	var/healing_on_tick = 1

/datum/status_effect/buff/mount_apple_healing/on_creation(mob/living/new_owner, new_healing_on_tick)
	healing_on_tick = new_healing_on_tick
	return ..()

/datum/status_effect/buff/mount_apple_healing/tick()
	var/obj/effect/temp_visual/heal/H = new /obj/effect/temp_visual/heal_rogue(get_turf(owner))
	H.color = "#FF6666"
	owner.adjustBruteLoss(-healing_on_tick, 0)
	owner.adjustFireLoss(-healing_on_tick, 0)
	owner.adjustOxyLoss(-healing_on_tick, 0)
	owner.adjustToxLoss(-healing_on_tick, 0)
	owner.adjustOrganLoss(ORGAN_SLOT_BRAIN, -healing_on_tick)
	owner.adjustCloneLoss(-healing_on_tick, 0)

/datum/status_effect/buff/healing/on_remove()
	owner.remove_filter(MIRACLE_HEALING_FILTER)
	owner.update_damage_hud()

/datum/status_effect/buff/psyhealing/on_remove()
	owner.remove_filter(PSYDON_HEALING_FILTER)
	owner.update_damage_hud()

/datum/status_effect/buff/psyvived/on_remove()
	owner.remove_filter(PSYDON_REVIVED_FILTER)
	owner.update_damage_hud()

/atom/movable/screen/alert/status_effect/buff/convergence
	name = "Convergence Miracle"
	desc = "My body converges to whence it found strength and health."
	icon_state = "buff"

/atom/movable/screen/alert/status_effect/buff/stasis
	name = "Stasis Miracle"
	desc = "A part of me has been put in stasis."
	icon_state = "buff"

/atom/movable/screen/alert/status_effect/buff/censerbuff
	name = "Inspired by SYON."
	desc = "The shard of the great comet had inspired me to ENDURE."
	icon_state = "censerbuff"

#define FORTIFY_FILTER "fortify_glow"
/datum/status_effect/buff/fortify //Increases all healing while it lasts.
	id = "fortify"
	alert_type = /atom/movable/screen/alert/status_effect/buff/fortify
	duration = 1 MINUTES
	examine_text = "SUBJECTPRONOUN stands alight with divine energy!"
	var/outline_colour = "#fbe59d"

/atom/movable/screen/alert/status_effect/buff/fortify
	name = "Fortifying Miracle"
	desc = "Divine intervention bolsters me and aids my recovery."
	icon_state = "buff"

/datum/status_effect/buff/fortify/on_apply()
	. = ..()
	var/filter = owner.get_filter(FORTIFY_FILTER)
	if (!filter)
		owner.add_filter(FORTIFY_FILTER, 2, list("type" = "outline", "color" = outline_colour, "alpha" = 200, "size" = 1))

/datum/status_effect/buff/fortify/on_remove()
	. = ..()
	owner.remove_filter(FORTIFY_FILTER)
#undef FORTIFY_FILTER

/datum/status_effect/buff/censerbuff
	id = "censer"
	alert_type = /atom/movable/screen/alert/status_effect/buff/censerbuff
	duration = 15 MINUTES
	effectedstats = list(STATKEY_WIL = 1, STATKEY_CON = 1)

#define CONVERGENCE_FILTER "convergence_glow"
/datum/status_effect/buff/convergence //Increases  duration of Naledi buffs
	id = "convergence"
	alert_type = /atom/movable/screen/alert/status_effect/buff/convergence
	duration = 1 MINUTES
	var/outline_colour = "#90D5FF"

/datum/status_effect/buff/convergence/on_apply()
	. = ..()
	var/filter = owner.get_filter(CONVERGENCE_FILTER)
	if (!filter)
		owner.add_filter(CONVERGENCE_FILTER, 2, list("type" = "outline", "color" = outline_colour, "alpha" = 200, "size" = 1))

/datum/status_effect/buff/convergence/on_remove()
	. = ..()
	owner.remove_filter(CONVERGENCE_FILTER)

#undef CONVERGENCE_FILTER

/datum/status_effect/buff/stasis //Increases all healing while it lasts.
	id = "stasis"
	alert_type = /atom/movable/screen/alert/status_effect/buff/stasis
	duration = 10 SECONDS

#define CRANKBOX_FILTER "crankboxbuff_glow"
/atom/movable/screen/alert/status_effect/buff/churnerprotection
	name = "Magick Distorted"
	desc = "The wailing box is disrupting magicks around me!"
	icon_state = "buff"

/atom/movable/screen/alert/status_effect/buff/churnernegative
	name = "Magick Distorted"
	desc = "That infernal contraption is sapping my very arcyne essence!"
	icon_state = "buff"

/datum/status_effect/buff/churnerprotection
	var/outline_colour = "#fad55a"
	id = "soulchurnerprotection"
	alert_type = /atom/movable/screen/alert/status_effect/buff/churnerprotection
	duration = 20 SECONDS

/datum/status_effect/buff/churnerprotection/on_apply()
	. = ..()
	var/filter = owner.get_filter(CRANKBOX_FILTER)
	if (!filter)
		owner.add_filter(CRANKBOX_FILTER, 2, list("type" = "outline", "color" = outline_colour, "alpha" = 200, "size" = 1))
	to_chat(owner, span_warning("I feel the wailing box distorting magicks around me!"))
	ADD_TRAIT(owner, TRAIT_ANTIMAGIC, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/buff/churnerprotection/on_remove()
	. = ..()
	to_chat(owner, span_warning("The wailing box's protection fades..."))
	owner.remove_filter(CRANKBOX_FILTER)
	REMOVE_TRAIT(owner, TRAIT_ANTIMAGIC, TRAIT_STATUS_EFFECT(id))

#undef CRANKBOX_FILTER
#undef MIRACLE_HEALING_FILTER

/datum/status_effect/buff/churnernegative
	id = "soulchurnernegative"
	alert_type = /atom/movable/screen/alert/status_effect/buff/churnernegative
	duration = 23 SECONDS

/datum/status_effect/buff/churnernegative/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_SPELLCOCKBLOCK, TRAIT_STATUS_EFFECT(id))
	ADD_TRAIT(owner, TRAIT_ANTIMAGIC, TRAIT_STATUS_EFFECT(id))
	to_chat(owner, span_warning("I feel as if my connection to the Arcyne disappears entirely. The air feels still..."))
	owner.visible_message("[owner]'s arcyne aura seems to fade.")

/datum/status_effect/buff/churnernegative/on_remove()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_SPELLCOCKBLOCK, TRAIT_STATUS_EFFECT(id))
	REMOVE_TRAIT(owner, TRAIT_ANTIMAGIC, TRAIT_STATUS_EFFECT(id))
	to_chat(owner, span_warning("I feel my connection to the arcyne surround me once more."))
	owner.visible_message("[owner]'s arcyne aura seems to return once more.")

#define BLESSINGOFSUN_FILTER "sun_glow"
/atom/movable/screen/alert/status_effect/buff/guidinglight
	name = "Guiding Light"
	desc = "Astrata's gaze follows me, lighting the path!"
	icon_state = "stressvg"

/datum/status_effect/buff/guidinglight // Hey did u follow us from ritualcircles? Cool, okay this stuff is pretty simple yeah? Most ritual circles use some sort of status effects to get their effects ez.
	id = "guidinglight"
	alert_type = /atom/movable/screen/alert/status_effect/buff/guidinglight
	duration = 30 MINUTES // Lasts for 30 minutes, roughly an ingame day. This should be the gold standard for rituals, unless its some particularly powerul effect or one-time effect(Flylord's triage)
	status_type = STATUS_EFFECT_REFRESH
	effectedstats = list(STATKEY_PER = 2) // This is for basic stat effects, I would consider these a 'little topping' and not what you should rlly aim for for rituals. Ideally we have cool flavor boons, rather than combat stims.
	examine_text = "SUBJECTPRONOUN walks with Her Light!"
	var/list/mobs_affected
	var/obj/effect/dummy/lighting_obj/moblight/mob_light_obj
	var/outline_colour = "#ffffff"

/datum/status_effect/buff/guidinglight/on_apply()
	. = ..()
	if (!.)
		return
	to_chat(owner, span_notice("Light blossoms into being around me!"))
	var/filter = owner.get_filter(BLESSINGOFSUN_FILTER)
	if (!filter)
		owner.add_filter(BLESSINGOFSUN_FILTER, 2, list("type" = "outline", "color" = outline_colour, "alpha" = 60, "size" = 1))
	mob_light_obj = owner.mob_light("#fdfbd3", 10, 10)
	return TRUE


/datum/status_effect/buff/guidinglight/on_remove()
	. = ..()
	playsound(owner, 'sound/items/firesnuff.ogg', 75, FALSE)
	to_chat(owner, span_notice("The miraculous light surrounding me has fled..."))
	owner.remove_filter(BLESSINGOFSUN_FILTER)
	QDEL_NULL(mob_light_obj)

#undef BLESSINGOFSUN_FILTER
/datum/status_effect/buff/moonlightdance
	id = "Moonsight"
	alert_type = /atom/movable/screen/alert/status_effect/buff/moonlightdance
	effectedstats = list(STATKEY_INT = 2)
	duration = 25 MINUTES

/datum/status_effect/buff/moonlightdance/on_apply()
	. = ..()
	to_chat(owner, span_warning("I see through the Moonlight. Silvery threads dance in my vision."))
	ADD_TRAIT(owner, TRAIT_DARKVISION, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/buff/moonlightdance/on_remove()
	. = ..()
	to_chat(owner, span_warning("Noc's silver light leaves my sight."))
	REMOVE_TRAIT(owner, TRAIT_DARKVISION, TRAIT_STATUS_EFFECT(id))

/atom/movable/screen/alert/status_effect/buff/moonlightdance
	name = "Moonlight Dance"
	desc = "Noc's stony touch lay upon my mind, bringing me wisdom."
	icon_state = "moonlightdance"

/atom/movable/screen/alert/status_effect/buff/flylordstriage
	name = "Flylord's Triage"
	desc = "Pestra's servants crawl through my pores and wounds!"
	icon_state = "buff"

/datum/status_effect/buff/flylordstriage
	id = "healing"
	alert_type = /atom/movable/screen/alert/status_effect/buff/healing
	duration = 20 SECONDS
	var/healing_on_tick = 40

/datum/status_effect/buff/flylordstriage/tick()
	playsound(owner, 'sound/misc/fliesloop.ogg', 100, FALSE, -1)
	owner.fullscreen_redflash("redflash3")
	owner.emote("agony")
	new /obj/effect/temp_visual/flies(get_turf(owner))
	var/list/wCount = owner.get_wounds()
	if(owner.get_blood_volume() < BLOOD_VOLUME_NORMAL)
		owner.set_blood_volume(min(owner.get_blood_volume()+100, BLOOD_VOLUME_NORMAL))
	if(wCount.len > 0)
		owner.heal_wounds(healing_on_tick)
		owner.update_damage_overlays()
	owner.adjustBruteLoss(-healing_on_tick, 0)
	owner.adjustFireLoss(-healing_on_tick, 0)
	owner.adjustOxyLoss(-healing_on_tick, 0)
	owner.adjustToxLoss(-healing_on_tick, 0)
	owner.adjustOrganLoss(ORGAN_SLOT_BRAIN, -healing_on_tick)
	owner.adjustCloneLoss(-healing_on_tick, 0)

/obj/effect/temp_visual/flies
	name = "Flylord's triage"
	icon_state = "flies"
	duration = 15
	plane = GAME_PLANE_UPPER
	layer = ABOVE_ALL_MOB_LAYER
	icon = 'icons/roguetown/mob/rotten.dmi'
	icon_state = "rotten"


/datum/status_effect/buff/flylordstriage/on_remove()
	to_chat(owner,span_userdanger("It's finally over..."))



/atom/movable/screen/alert/status_effect/buff/undermaidenbargain
	name = "Undermaiden's Bargain"
	desc = "A horrible deal was struck in my name..."
	icon_state = "buff"

/datum/status_effect/buff/undermaidenbargain
	id = "undermaidenbargain"
	alert_type = /atom/movable/screen/alert/status_effect/buff/undermaidenbargain
	duration = 30 MINUTES

/datum/status_effect/buff/undermaidenbargain/on_apply()
	. = ..()
	to_chat(owner, span_danger("You feel as though some horrible deal has been prepared in your name. May you never see it fulfilled..."))
	playsound(owner, 'sound/misc/bell.ogg', 100, FALSE, -1)
	ADD_TRAIT(owner, TRAIT_DEATHBARGAIN, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/buff/undermaidenbargain/on_remove()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_DEATHBARGAIN, TRAIT_STATUS_EFFECT(id))


/datum/status_effect/buff/undermaidenbargainheal/on_apply()
	. = ..()
	owner.remove_status_effect(/datum/status_effect/buff/undermaidenbargain)
	to_chat(owner, span_warning("You feel the deal struck in your name is being fulfilled..."))
	playsound(owner, 'sound/misc/deadbell.ogg', 100, FALSE, -1)
	ADD_TRAIT(owner, TRAIT_NODEATH, TRAIT_STATUS_EFFECT(id))
	var/dirgeline = rand(1,6)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(undermaiden_dirge), owner, dirgeline), 15)

/proc/undermaiden_dirge(mob/living/owner, dirgeline)
	switch(dirgeline)
		if(1)
			to_chat(owner, span_cultsmall("She watches the city skyline as her crimson pours into the drain."))
		if(2)
			to_chat(owner, span_cultsmall("He only wanted more for his family. He feels comfort on the pavement, the Watchman's blade having met its mark."))
		if(3)
			to_chat(owner, span_cultsmall("A sailor's leg is caught in naval rope. Their last thoughts are of home."))
		if(4)
			to_chat(owner, span_cultsmall("She sobbed over the Venardine's corpse. The Brigand's mace stemmed her tears."))
		if(5)
			to_chat(owner, span_cultsmall("A farm son chokes up his last. At his bedside, a sister and mother weep."))
		if(6)
			to_chat(owner, span_cultsmall("A woman begs at a Headstone. It is your fault."))

/datum/status_effect/buff/undermaidenbargainheal/on_remove()
	. = ..()
	to_chat(owner, span_warning("The Bargain struck in my name has been fulfilled... I am thrown from Necra's embrace, another in my place..."))
	playsound(owner, 'sound/misc/deadbell.ogg', 100, FALSE, -1)
	REMOVE_TRAIT(owner, TRAIT_NODEATH, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/buff/undermaidenbargainheal
	id = "undermaidenbargainheal"
	alert_type = /atom/movable/screen/alert/status_effect/buff/undermaidenbargainheal
	duration = 10 SECONDS
	var/healing_on_tick = 20

/datum/status_effect/buff/undermaidenbargainheal/tick()
	var/list/wCount = owner.get_wounds()
	if(owner.get_blood_volume() < BLOOD_VOLUME_NORMAL)
		owner.set_blood_volume(min(owner.get_blood_volume()+60, BLOOD_VOLUME_NORMAL))
	if(wCount.len > 0)
		owner.heal_wounds(100) // we're gonna try really hard to heal someone's arterials and also stabilize their blood, so they don't instantly bleed out again. Ideally they should be 'just' alive.
		owner.update_damage_overlays()
	owner.adjustBruteLoss(-healing_on_tick, 0)
	owner.adjustFireLoss(-healing_on_tick, 0)
	owner.adjustOxyLoss(-healing_on_tick, 0)
	owner.adjustToxLoss(-healing_on_tick, 0)
	owner.adjustOrganLoss(ORGAN_SLOT_BRAIN, -healing_on_tick)
	owner.adjustCloneLoss(-healing_on_tick, 0)

/atom/movable/screen/alert/status_effect/buff/undermaidenbargainheal
	name = "The Fulfillment"
	desc = "My bargain is being fulfilled..."
	icon_state = "buff"



/atom/movable/screen/alert/status_effect/buff/lesserwolf
	name = "Blessing of the Lesser Wolf"
	desc = "I swell with the embuement of a predator..."
	icon_state = "buff"

/datum/status_effect/buff/lesserwolf
	id = "lesserwolf"
	alert_type = /atom/movable/screen/alert/status_effect/buff/lesserwolf
	duration = 30 MINUTES

/datum/status_effect/buff/lesserwolf/on_apply()
	. = ..()
	to_chat(owner, span_warning("I feel my leg muscles grow taut, my teeth sharp, I am embued with the power of a predator. Branches and brush reach out for my soul..."))
	ADD_TRAIT(owner, TRAIT_LONGSTRIDER, TRAIT_STATUS_EFFECT(id))
	ADD_TRAIT(owner, TRAIT_STRONGBITE, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/buff/lesserwolf/on_remove()
	. = ..()
	to_chat(owner, span_warning("I feel Dendor's blessing leave my body..."))
	REMOVE_TRAIT(owner, TRAIT_LONGSTRIDER, TRAIT_STATUS_EFFECT(id))
	REMOVE_TRAIT(owner, TRAIT_STRONGBITE, TRAIT_STATUS_EFFECT(id))

/atom/movable/screen/alert/status_effect/buff/xylix_pratfall
	name = "Blessing of the Pratfall"
	desc = "My body has become a treacherous obstacle."
	icon_state = "buff"

/obj/effect/xylix_pratfall_proxy
	name = ""
	icon = 'icons/mob/mob.dmi'
	icon_state = null
	mouse_opacity = 0
	layer = ABOVE_MOB_LAYER
	anchored = TRUE
	invisibility = INVISIBILITY_ABSTRACT

	var/datum/weakref/owner_ref

/obj/effect/xylix_pratfall_proxy/Initialize(mapload, mob/living/_owner)
	. = ..()
	if(istype(_owner))
		owner_ref = WEAKREF(_owner)

/datum/status_effect/buff/xylix_pratfall
	id = "xylix_pratfall"
	alert_type = /atom/movable/screen/alert/status_effect/buff/xylix_pratfall
	duration = 20 MINUTES

	var/obj/effect/xylix_pratfall_proxy/proxy

/datum/status_effect/buff/xylix_pratfall/on_apply()
	. = ..()

	if(!isliving(owner))
		return

	proxy = new(owner.loc, owner)

	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(on_owner_moved))
	RegisterSignal(owner, COMSIG_QDELETING, PROC_REF(on_owner_deleted))
	RegisterSignal(proxy, COMSIG_QDELETING, PROC_REF(on_proxy_deleted))

/datum/status_effect/buff/xylix_pratfall/on_remove()
	. = ..()
	cleanup()

/datum/status_effect/buff/xylix_pratfall/proc/on_owner_moved()
	if(proxy && owner)
		proxy.loc = owner.loc

/datum/status_effect/buff/xylix_pratfall/proc/on_owner_deleted()
	cleanup()

/datum/status_effect/buff/xylix_pratfall/proc/on_proxy_deleted()
	proxy = null

/datum/status_effect/buff/xylix_pratfall/proc/cleanup()
	UnregisterSignal(owner, COMSIG_MOVABLE_MOVED)
	UnregisterSignal(owner, COMSIG_QDELETING)

	QDEL_NULL(proxy)

/obj/effect/xylix_pratfall_proxy/Crossed(atom/movable/AM)
	. = ..()

	if(!isliving(AM))
		return

	var/mob/living/M = owner_ref?.resolve()
	if(!M)
		return

	var/mob/living/L = AM

	if(L.buckled)
		return
	if(L.patron?.type == /datum/patron/divine/xylix)
		return

	var/list/messages = list(
		"[L] tries to be graceful, but [M] has other plans!",
		"[L] discovers that stepping on friends is hazardous!",
		"[L] flails wildly as [M] turns into a slippery obstacle!",
		"[L] forgets the art of walking thanks to [M]'s treachery!",
		"[L] meets the floor in a most undignified manner, courtesy of [M]!"
	)

	L.visible_message(span_warning(pick(messages)))

	var/list/sounds = list(
		'sound/misc/clownedsitcomlaugh1.ogg',
		'sound/misc/clownedsitcomlaugh2.ogg',
		'sound/misc/clownedsitcomlaugh3.ogg'
	)

	playsound(L, pick(sounds), 50, TRUE)

	L.AdjustKnockdown(2)

// escalating buffs applied on bleed out tied to TRAIT_RIVER / MOUNTAIN / FOREST_END, currently only used by mistwalker
/atom/movable/screen/alert/status_effect/buff/journey_ending
	name = "An end in sight..."
	desc = "Is this to be my story?"
	icon_state = "buff"

/atom/movable/screen/alert/status_effect/buff/journey_end
	name = "The chapter's closing."
	desc = "Treading the fine line of lyfe and death."
	icon_state = "buff"

/atom/movable/screen/alert/status_effect/buff/journey_end_final
	name = "The final act!"
	desc = "A death worthy of song!"
	icon_state = "buff"

/datum/status_effect/buff/journey_river_ending
	id = "journey_river_ending"
	alert_type = /atom/movable/screen/alert/status_effect/buff/journey_ending
	effectedstats = list(STATKEY_SPD = 2, STATKEY_WIL = 2)
	examine_text = "<font color= 'blue'>SUBJECTPRONOUN coughs out a portion of blood. They appear to be quicker..</font>"
	duration = -1

/datum/status_effect/buff/journey_river_end
	id = "journey_river_end"
	alert_type = /atom/movable/screen/alert/status_effect/buff/journey_end
	effectedstats = list(STATKEY_INT = 2, STATKEY_SPD = 3, STATKEY_WIL = 3)
	examine_text = "<font color= 'blue'>SUBJECTPRONOUN is infused with an unatural determination to fight! Their movements are even quicker!</font>"
	duration = -1

/datum/status_effect/buff/journey_river_final //takes ages for them to die to bloodloss, but they *do* die to it
	id = "journey_river_final"
	alert_type = /atom/movable/screen/alert/status_effect/buff/journey_end_final
	effectedstats = list(STATKEY_INT = 3, STATKEY_SPD = 6, STATKEY_WIL = 4)
	examine_text = "<font color= 'blue'>SUBJECTPRONOUN appears to have a final burst of determination! Their movements are practically unreadable!..</font>"
	duration = -1

/datum/status_effect/buff/journey_rock_ending
	id = "journey_rock_ending"
	alert_type = /atom/movable/screen/alert/status_effect/buff/journey_ending
	effectedstats = list(STATKEY_STR = 2, STATKEY_CON = 2)
	examine_text = "<font color= 'blue'>SUBJECTPRONOUN coughs out a portion of blood. They appear to be stronger..</font>"
	duration = -1

/datum/status_effect/buff/journey_rock_end
	id = "journey_rock_end"
	alert_type = /atom/movable/screen/alert/status_effect/buff/journey_end
	effectedstats = list(STATKEY_STR = 3, STATKEY_WIL = 3, STATKEY_CON = 3)
	examine_text = "<font color= 'blue'>SUBJECTPRONOUN is infused with an unatural determination to fight! Their muscles have seemed to have hardened.</font>"
	duration = -1

/datum/status_effect/buff/journey_rock_final //takes ages for them to die to bloodloss, but they *do* die to it
	id = "journey_rock_final"
	alert_type = /atom/movable/screen/alert/status_effect/buff/journey_end_final
	effectedstats = list(STATKEY_STR = 5, STATKEY_WIL = 5, STATKEY_CON = 5)
	examine_text = "<font color= 'blue'>SUBJECTPRONOUN appears to have a final burst of strength! You dont think you will be able to hold them down..</font>"
	duration = -1

/datum/status_effect/buff/journey_forest_ending
	id = "journey_forest_ending"
	alert_type = /atom/movable/screen/alert/status_effect/buff/journey_ending
	effectedstats = list(STATKEY_PER = 2, STATKEY_INT = 2)
	examine_text = "<font color= 'blue'>SUBJECTPRONOUN coughs out a portion of blood. There is an odd glint in their eye..</font>"
	duration = -1

/datum/status_effect/buff/journey_forest_end
	id = "journey_forest_end"
	alert_type = /atom/movable/screen/alert/status_effect/buff/journey_end
	effectedstats = list(STATKEY_PER = 3, STATKEY_INT = 3, STATKEY_STR = 1)
	examine_text = "<font color= 'blue'>SUBJECTPRONOUN is infused with an unatural determination to fight! Their movements are more percise!</font>"
	duration = -1

/datum/status_effect/buff/journey_forest_final //takes ages for them to die to bloodloss, but they *do* die to it
	id = "journey_forest_final"
	alert_type = /atom/movable/screen/alert/status_effect/buff/journey_end_final
	effectedstats = list(STATKEY_PER = 5, STATKEY_INT = 5, STATKEY_STR = 3, STATKEY_WIL = 3)
	examine_text = "<font color= 'blue'>SUBJECTPRONOUN appears to have a final burst of strength! Their percision and intellect are unmatched!</font>"
	duration = -1

/datum/status_effect/buff/journey_river_final/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_DECEIVING_MEEKNESS, TRAIT_STATUS_EFFECT(id))
	ADD_TRAIT(owner, TRAIT_LONGSTRIDER, TRAIT_STATUS_EFFECT(id))
	to_chat(owner, span_warning("You feel a wave of calming tides throughout your body... Are you truly free?"))

/datum/status_effect/buff/journey_river_final/on_remove()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_DECEIVING_MEEKNESS, TRAIT_STATUS_EFFECT(id))
	REMOVE_TRAIT(owner, TRAIT_LONGSTRIDER, TRAIT_STATUS_EFFECT(id))
	to_chat(owner, span_warning("The tides of your failures were too strong.. It seems your freedom will have to wait another dae.."))

/datum/status_effect/buff/journey_river_end/on_apply()
	. = ..()
	to_chat(owner, span_warning("You feel the raging currents coursing through your veins.."))

/datum/status_effect/buff/journey_river_ending/on_apply()
	. = ..()
	to_chat(owner, span_warning("You feel the lake of guilt swallowing you whole."))

/datum/status_effect/buff/journey_rock_final/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_STRENGTH_UNCAPPED, TRAIT_STATUS_EFFECT(id))
	ADD_TRAIT(owner, TRAIT_BIGGUY, TRAIT_STATUS_EFFECT(id))
	to_chat(owner, span_warning("You feel the world quake with your every step... Will you finally crumble?"))

/datum/status_effect/buff/journey_rock_final/on_remove()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_STRENGTH_UNCAPPED, TRAIT_STATUS_EFFECT(id))
	REMOVE_TRAIT(owner, TRAIT_BIGGUY, TRAIT_STATUS_EFFECT(id))
	to_chat(owner, span_warning("Even a mountain couldn't hold your failures.. A rocky road still lies ahead.."))

/datum/status_effect/buff/journey_rock_end/on_apply()
	. = ..()
	to_chat(owner, span_warning("You feel the cold winds of the mountain piercing through you.."))

/datum/status_effect/buff/journey_rock_ending/on_apply()
	. = ..()
	to_chat(owner, span_warning("You feel your body harden with the weight of your failures."))

/datum/status_effect/buff/journey_forest_final/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_WOODWALKER, TRAIT_STATUS_EFFECT(id))
	ADD_TRAIT(owner, TRAIT_KNEESTINGER_IMMUNITY, TRAIT_STATUS_EFFECT(id))
	ADD_TRAIT(owner, TRAIT_WILDERNESSGUIDE, TRAIT_STATUS_EFFECT(id))
	to_chat(owner, span_warning("Your body lightens like the falling leaves off a tree... Are you finally free from your burdens..?"))

/datum/status_effect/buff/journey_forest_final/on_remove()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_WOODWALKER, TRAIT_STATUS_EFFECT(id))
	REMOVE_TRAIT(owner, TRAIT_KNEESTINGER_IMMUNITY, TRAIT_STATUS_EFFECT(id))
	REMOVE_TRAIT(owner, TRAIT_WILDERNESSGUIDE, TRAIT_STATUS_EFFECT(id))
	to_chat(owner, span_warning("Your failures hold you back from achieving true freedom.. Will you ever find salvation..?"))

/datum/status_effect/buff/journey_forest_end/on_apply()
	. = ..()
	to_chat(owner, span_warning("You feel as free as the trees swaying in the wind..."))

/datum/status_effect/buff/journey_forest_ending/on_apply()
	. = ..()
	to_chat(owner, span_warning("The calming sounds of the forest sharpen your mind... It feels amazing.."))


/datum/status_effect/buff/stagehands_silence
	id = "Stagehand"
	alert_type = /atom/movable/screen/alert/status_effect/buff/stagehands_silence
	duration = 20 MINUTES
	var/speed_bonus_applied = FALSE

/atom/movable/screen/alert/status_effect/buff/stagehands_silence
	name = "Stangehand's Silence"
	desc = "The slow quicken. My footsteps are quiet and I can move faster while sneaking."

/datum/status_effect/buff/stagehands_silence/on_apply()
	. = ..()
	if(owner?.STASPD < 12)
		owner.change_stat(STATKEY_SPD, 1)
		speed_bonus_applied = TRUE
	to_chat(owner, span_warning("My footsteps feel lighter and quieter. What is that droning sound in my head...?"))
	// inspired by matthiosmuffle
	ADD_TRAIT(owner, TRAIT_SILENT_FOOTSTEPS,TRAIT_STATUS_EFFECT(id))
	ADD_TRAIT(owner, TRAIT_LIGHT_STEP,TRAIT_STATUS_EFFECT(id))

/datum/status_effect/buff/stagehands_silence/on_remove()
	. = ..()
	if(speed_bonus_applied)
		owner?.change_stat(STATKEY_SPD, -1)
		speed_bonus_applied = FALSE
	to_chat(owner, span_warning("The droning quiets. My footsteps are noisy, again."))
	REMOVE_TRAIT(owner, TRAIT_SILENT_FOOTSTEPS,TRAIT_STATUS_EFFECT(id))
	REMOVE_TRAIT(owner, TRAIT_LIGHT_STEP,TRAIT_STATUS_EFFECT(id))

/atom/movable/screen/alert/status_effect/buff/pacify
	name = "Blessing of Eora"
	desc = "I feel my heart as light as feathers. All my worries have washed away."
	icon_state = "buff"

/datum/status_effect/buff/pacify
	id = "pacify"
	alert_type = /atom/movable/screen/alert/status_effect/buff/pacify
	duration = 30 MINUTES

/datum/status_effect/buff/pacify/on_apply()
	. = ..()
	to_chat(owner, span_green("Everything feels great!"))
	owner.add_stress(/datum/stressevent/pacified)
	ADD_TRAIT(owner, TRAIT_PACIFISM, TRAIT_STATUS_EFFECT(id))
	playsound(owner, 'sound/misc/peacefulwake.ogg', 100, FALSE, -1)

/datum/status_effect/buff/pacify/on_remove()
	. = ..()
	to_chat(owner, span_warning("My mind is my own again, no longer awash with foggy peace!"))
	REMOVE_TRAIT(owner, TRAIT_PACIFISM, TRAIT_STATUS_EFFECT(id))

//A lesser variant of Eoran blessing meant for peacecake consumption.
/atom/movable/screen/alert/status_effect/buff/peacecake
	name = "Lesser blessing of Eora"
	desc = "I feel my heart lighten. All my worries ease away."
	icon_state = "buff"

/datum/status_effect/buff/peacecake
	id = "peacecake"
	alert_type = /atom/movable/screen/alert/status_effect/buff/peacecake
	duration = 5 MINUTES

/datum/status_effect/buff/peacecake/on_apply()
	. = ..()
	to_chat(owner, span_green("Everything feels better."))
	owner.add_stress(/datum/stressevent/pacified)
	ADD_TRAIT(owner, TRAIT_PACIFISM, TRAIT_STATUS_EFFECT(id))
	playsound(owner, 'sound/misc/peacefulwake.ogg', 100, FALSE, -1)

/datum/status_effect/buff/peacecake/on_remove()
	. = ..()
	to_chat(owner, span_warning("My mind is clear again, no longer clouded with foggy peace!"))
	REMOVE_TRAIT(owner, TRAIT_PACIFISM, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/buff/call_to_arms
	id = "call_to_arms"
	alert_type = /atom/movable/screen/alert/status_effect/buff/call_to_arms
	duration = 2.5 MINUTES
	effectedstats = list(STATKEY_STR = 1, STATKEY_WIL = 2, STATKEY_CON = 1)

/atom/movable/screen/alert/status_effect/buff/call_to_arms
	name = "Call to Arms"
	desc = span_bloody("FOR GLORY AND HONOR!")
	icon_state = "call_to_arms"

/datum/status_effect/buff/call_to_slaughter
	id = "call_to_slaughter"
	alert_type = /atom/movable/screen/alert/status_effect/buff/call_to_slaughter
	duration = 2.5 MINUTES
	effectedstats = list(STATKEY_STR = 1, STATKEY_WIL = 2, STATKEY_CON = 1)

/atom/movable/screen/alert/status_effect/buff/call_to_slaughter
	name = "Call to Slaughter"
	desc = span_bloody("LAMBS TO THE SLAUGHTER!")
	icon_state = "call_to_slaughter"

/atom/movable/screen/alert/status_effect/buff/xylix_joy
	name = "Trickster's Joy"
	desc = "The sound of merriment fills me with fortune."
	icon_state = "joy"

/datum/status_effect/buff/xylix_joy
	id = "xylix_joy"
	alert_type = /atom/movable/screen/alert/status_effect/buff/xylix_joy
	effectedstats = list(STATKEY_LCK = 1)
	duration = 5 MINUTES
	status_type = STATUS_EFFECT_REFRESH

/datum/status_effect/buff/xylix_joy/on_apply()
	. = ..()
	to_chat(owner, span_info("The sounds of joy fill me with fortune!"))

/datum/status_effect/buff/xylix_joy/on_remove()
	. = ..()
	to_chat(owner, span_info("My fortune returns to normal."))

/datum/status_effect/buff/vigorized
	id = "vigorized"
	alert_type = /atom/movable/screen/alert/status_effect/vigorized
	duration = 10 MINUTES
	effectedstats = list(STATKEY_SPD = 1, STATKEY_INT = 1)

/atom/movable/screen/alert/status_effect/vigorized
	name = "Vigorized"
	desc = "I feel a surge of energy inside, quickening my speed and sharpening my focus."
	icon_state = "drunk"

/datum/status_effect/buff/vigorized/on_apply()
	. = ..()
	to_chat(owner, span_warning("I feel a surge of energy inside me!"))

/datum/status_effect/buff/vigorized/on_remove()
	. = ..()
	to_chat(owner, span_warning("The surge of energy inside me fades..."))

/datum/status_effect/buff/seelie_drugs
	id = "seelie drugs"
	alert_type = /atom/movable/screen/alert/status_effect/buff/druqks
	effectedstats = list(STATKEY_INT = 2, STATKEY_WIL = 4, STATKEY_SPD = -3)
	duration = 20 SECONDS


/datum/status_effect/buff/clash
	id = "clash"
	duration = 4 SECONDS
	var/expired_naturally = FALSE
	var/sfx_on_apply = 'sound/combat/clash_initiate.ogg'
	var/swingdelay_mod = 5
	alert_type = /atom/movable/screen/alert/status_effect/buff/clash

	mob_effect_icon = 'icons/mob/mob_effects.dmi'
	mob_effect_icon_state = "eff_riposte"
	mob_effect_layer = MOB_EFFECT_LAYER_GUARD
	/// Set TRUE when guard successfully deflects a spell. Halves the guard cooldown as reward.
	var/deflected_spell = FALSE
	var/dur

//We have a lot of signals as the ability is meant to be interrupted by or interact with a lot of mechanics.
/datum/status_effect/buff/clash/on_creation(mob/living/new_owner, ...)
	//!Danger! Zone!
	//These signals use OVERRIDES and can OVERLAP with anything else using them.
	//At the moment we have no way of prioritising one signal over the other, it's first-come first-serve. Keep this in mind.
	RegisterSignal(new_owner, COMSIG_MOB_ITEM_ATTACK, PROC_REF(process_attack))
	RegisterSignal(new_owner, COMSIG_MOB_ITEM_BEING_ATTACKED, PROC_REF(process_attack))


	RegisterSignal(new_owner, COMSIG_MOB_ATTACKED_BY_HAND, PROC_REF(process_touch))
	RegisterSignal(new_owner, COMSIG_MOB_ATTACKED_BY_BITE, PROC_REF(process_bite))
	RegisterSignal(new_owner, COMSIG_MOB_ON_KICK, PROC_REF(guard_on_kick))
	RegisterSignal(new_owner, COMSIG_MOB_KICKED, PROC_REF(guard_kicked))
	RegisterSignal(new_owner, COMSIG_LIVING_ONJUMP, PROC_REF(guard_disrupted))
	RegisterSignal(new_owner, COMSIG_CARBON_SWAPHANDS, PROC_REF(guard_swaphands))
	RegisterSignal(new_owner, COMSIG_ITEM_GUN_PROCESS_FIRE, PROC_REF(guard_cancelled))
	RegisterSignal(new_owner, COMSIG_ATOM_BULLET_ACT, PROC_REF(guard_struck_by_projectile))
	RegisterSignal(new_owner, COMSIG_LIVING_IMPACT_ZONE, PROC_REF(guard_struck_by_projectile))
	RegisterSignal(new_owner, COMSIG_LIVING_SWINGDELAY_MOD, PROC_REF(guard_swingdelay_mod))	//I dunno if a signal is better here rather than theoretically cycling through _all_ status effects to apply a var'd swingdelay mod.
	. = ..()

/datum/status_effect/buff/clash/proc/guard_swingdelay_mod()
	return swingdelay_mod

/datum/status_effect/buff/clash/proc/process_touch(mob/living/carbon/human/parent, mob/living/carbon/human/attacker, mob/living/carbon/human/defender)
	var/obj/item/I = defender.get_active_held_item()
	defender.process_clash(attacker, I, null)
	return COMPONENT_HAND_NO_ATTACK

/datum/status_effect/buff/clash/proc/process_attack(mob/living/parent, mob/living/target, mob/user, obj/item/I)
	var/bad_guard = FALSE
	var/mob/living/U = user
	//We have Guard / Clash active, and are hitting someone who doesn't. Cheesing a 'free' hit with a defensive buff is a no-no. You get punished.
	if(U.has_status_effect(/datum/status_effect/buff/clash) && !target.has_status_effect(/datum/status_effect/buff/clash))
		if(user == parent)
			bad_guard = TRUE
	if(ishuman(target) && (target.get_active_held_item() || target.has_status_effect(/datum/status_effect/buff/clash)) && !bad_guard)
		var/mob/living/carbon/human/HM = target
		var/obj/item/IM = target.get_active_held_item()
		var/obj/item/IU
		if(user.used_intent.masteritem)
			IU = user.used_intent.masteritem
		HM.process_clash(user, IM, IU)
		return COMPONENT_NO_ATTACK
	if(bad_guard)
		guard_cancelled()

//Mostly here so the child (limbguard) can have special behaviour.
/datum/status_effect/buff/clash/proc/guard_struck_by_projectile()
	guard_disrupted()

/datum/status_effect/buff/clash/proc/guard_on_kick()
	guard_disrupted()

/datum/status_effect/buff/clash/proc/guard_kicked()
	guard_disrupted()

/datum/status_effect/buff/clash/proc/guard_swaphands()
	guard_disrupted()

/datum/status_effect/buff/clash/proc/apply_cooldown()
	owner.apply_status_effect(/datum/status_effect/debuff/clashcd)

//Our guard was disrupted by normal means. Big red balloon alert to exemplify that this was due to combatant intervention.
/datum/status_effect/buff/clash/proc/guard_disrupted()
	if(ishuman(owner))
		var/mob/living/carbon/human/H = owner
		owner.balloon_alert_to_viewers("<font color = '#bb2b2b'><b>Guard DISRUPTED!</b></font>")
		H.bad_guard("My focus was disrupted!")

//We cancelled guard ourselves (swapping hands, attacking, etc) instead of it expiring or another player disrupting it. More punishing since it's deliberate.
/datum/status_effect/buff/clash/proc/guard_cancelled()
	if(ishuman(owner))
		var/mob/living/carbon/human/H = owner
		owner.balloon_alert_to_viewers("<font color = '#bb2b2b'><b>Guard CANCELLED!</b></font>")
		H.bad_guard(span_warning("I carelessly dropped my focus!"), cheesy = TRUE)

/datum/status_effect/buff/clash/on_apply()
	. = ..()
	if(!ishuman(owner))
		return
	var/mob/living/carbon/human/H = owner
	if(sfx_on_apply)
		playsound(H, sfx_on_apply, 100, TRUE)

/datum/status_effect/buff/clash/tick()
	if(!(owner.mobility_flags & MOBILITY_STAND))
		var/mob/living/carbon/human/H = owner
		H.bad_guard()
		return
	if(!owner.get_active_held_item())
		if(!ishuman(owner) || owner.get_skill_level(/datum/skill/combat/unarmed) < 3)
			var/mob/living/carbon/human/H = owner
			H.bad_guard(span_warning("I'm not skilled enough in the art of unarmed combat to maintain my guard without a weapon!"))

/datum/status_effect/buff/clash/process(wait)
	if(duration != -1 && duration < world.time)
		expired_naturally = TRUE
	return ..()

/datum/status_effect/buff/clash/on_remove()
	. = ..()
	apply_cooldown()
	if(expired_naturally)
		owner.balloon_alert_to_viewers("<font color = '#ffffff'>Guard expired!</font>")
	UnregisterSignal(owner, COMSIG_ATOM_BULLET_ACT)
	UnregisterSignal(owner, COMSIG_MOB_ATTACKED_BY_HAND)
	UnregisterSignal(owner, COMSIG_MOB_ATTACKED_BY_BITE)
	UnregisterSignal(owner, COMSIG_MOB_ITEM_ATTACK)
	UnregisterSignal(owner, COMSIG_MOB_ITEM_BEING_ATTACKED)
	UnregisterSignal(owner, COMSIG_MOB_ON_KICK)
	UnregisterSignal(owner, COMSIG_MOB_KICKED)
	UnregisterSignal(owner, COMSIG_ITEM_GUN_PROCESS_FIRE)
	UnregisterSignal(owner, COMSIG_CARBON_SWAPHANDS)
	UnregisterSignal(owner, COMSIG_LIVING_IMPACT_ZONE)
	UnregisterSignal(owner, COMSIG_LIVING_ONJUMP)
	UnregisterSignal(owner, COMSIG_LIVING_SWINGDELAY_MOD)

/atom/movable/screen/alert/status_effect/buff/clash
	name = "Ready to Clash"
	desc = span_notice("I am on guard, and ready to clash. If I am hit, I will successfully defend. Attacking will make me lose my focus.")
	icon_state = "clash"

/atom/movable/screen/alert/status_effect/buff/clash/limbguard
	name = "Limb Guard"
	desc = span_notice("I have focused my attention to guarding one limb. I shall deflect projectiles and blows to that limb with ease.")
	icon_state = "limbguard"

/datum/status_effect/buff/clash/limbguard
	id = "limbguard"
	duration = -1
	alert_type = /atom/movable/screen/alert/status_effect/buff/clash/limbguard
	sfx_on_apply = 'sound/combat/limbguard.ogg'

	var/protected_zone
	var/obj/shield_origin
	var/start_delay = 0.5 SECONDS
	var/is_active = FALSE

	mob_effect_dur = 9999 SECONDS	//It's a toggle, so we'll try to delete this manually when we can.
	mob_effect_icon = 'icons/mob/mob_effects.dmi'
	mob_effect_icon_state = "eff_guard"
	mob_effect_layer = MOB_EFFECT_LAYER_LIMBGUARD

/datum/status_effect/buff/clash/limbguard/on_creation(mob/living/new_owner, zone)
	if(!zone)
		CRASH("Guard (Defend rclick) was called with no valid zone!")
	protected_zone = zone
	set_offsets()
	. = ..()

/datum/status_effect/buff/clash/limbguard/on_apply()
	. = ..()
	if(mob_effect)
		mob_effect.alpha = 0
		animate(mob_effect, alpha = 100, time = start_delay)
		addtimer(CALLBACK(src, PROC_REF(update_status)), start_delay)

/datum/status_effect/buff/clash/limbguard/proc/update_status()
	if(mob_effect && !is_active)
		mob_effect.icon_state = initial(mob_effect_icon_state)+"_[protected_zone]"
		mob_effect.alpha = 255
		is_active = TRUE

/datum/status_effect/buff/clash/limbguard/guard_swaphands()
	return

/datum/status_effect/buff/clash/limbguard/on_creation(mob/living/new_owner, ...)
	. = ..()
	shield_origin = owner.get_active_held_item()

/datum/status_effect/buff/clash/limbguard/on_apply()
	. = ..()

/datum/status_effect/buff/clash/limbguard/on_remove()
	. = ..()
	QDEL_NULL(mob_effect)

/datum/status_effect/buff/clash/limbguard/process()
	if(owner)	//Avoids a runtime where this is called, apparently, before it has time to assign an owner via initialization (???)

		//Anti Sci main measures
		var/datum/reagents/reag = owner.reagents
		var/datum/reagent/medicine/stampot/stpot = reag.has_reagent(/datum/reagent/medicine/stampot)
		var/datum/reagent/medicine/strongstam/stpotstrong = reag.has_reagent(/datum/reagent/medicine/strongstam)
		if(stpot)
			stpot.metabolization_rate = 20 * REAGENTS_METABOLISM
		if(stpotstrong)
			stpotstrong.metabolization_rate = 20 * REAGENTS_METABOLISM

		if(!owner.cmode)
			remove_self()
			return // owner is nulled once removed
		//We lost the shield we used this with from our hands.
		if((owner.get_inactive_held_item() != shield_origin) && (owner.get_active_held_item() != shield_origin))
			remove_self()
			return
		if(!owner.stamina_add(0.2))	//It essentially halts green regen. Token price so it can't be maintained forever.
			remove_self()

/datum/status_effect/buff/clash/limbguard/proc/set_offsets()
	switch(protected_zone)
		if(BODY_ZONE_L_ARM)
			mob_effect_offset_x = 9
			mob_effect_offset_y = 0
		if(BODY_ZONE_R_ARM)
			mob_effect_offset_x = -9
			mob_effect_offset_y = 0
		if(BODY_ZONE_HEAD)
			mob_effect_offset_x = 0
			mob_effect_offset_y = 17
		if(BODY_ZONE_L_LEG)
			mob_effect_offset_x = 6
			mob_effect_offset_y = -9
		if(BODY_ZONE_R_LEG)
			mob_effect_offset_x = -6
			mob_effect_offset_y = -9

/datum/status_effect/buff/clash/limbguard/process_attack(mob/living/parent, mob/living/target, mob/user, obj/item/I, zone_override)
	if(is_active)
		if(ishuman(user) && target == owner)
			var/mob/living/carbon/human/HM = user
			if(check_zone(HM.zone_selected) == protected_zone || zone_override == protected_zone)	//User has struck the exact limb that was being protected. Bad!
				if(ishuman(user))
					apply_debuffs(HM)
					perform_disarm(HM)
				playsound(owner, 'sound/combat/limbguard_struck.ogg', 100, TRUE)
				if(HM.mind)
					owner.stamina_add(-(owner.max_stamina / 3))
					owner.energy_add((owner.max_energy / 5))
				remove_self()
				return COMPONENT_NO_ATTACK	//We cancel the attack that triggered this.
	if(user == owner && owner.get_active_held_item() == shield_origin)
		remove_self()

/datum/status_effect/buff/clash/limbguard/proc/apply_debuffs(mob/living/carbon/human/target)
	target.Immobilize(3 SECONDS)
	target.apply_status_effect(/datum/status_effect/debuff/clickcd, 5 SECONDS)
	target.apply_status_effect(/datum/status_effect/debuff/exposed, 10 SECONDS)
	target.remove_status_effect(/datum/status_effect/buff/clash/limbguard)
	target.stamina_add((target.max_stamina / 3))
	target.energy_add((-target.max_energy / 5))

#define LGUARD_SHARPNESS_LOSS     150
#define LGUARD_INTEG_LOSS		  100

/datum/status_effect/buff/clash/limbguard/proc/perform_disarm(mob/living/carbon/human/target)
	var/obj/item/I = target.get_active_held_item()
	owner.visible_message(span_boldwarning("[owner] anticipated the strike, disarming [target] in a decisive guard!"))
	owner.flash_fullscreen("whiteflash")
	target.flash_fullscreen("whiteflash")
	var/datum/effect_system/spark_spread/S = new()
	var/turf/front = get_step(owner,owner.dir)
	S.set_up(1, 1, front)
	S.start()
	if(I)
		target.disarmed(I)
		if(I.remove_bintegrity(LGUARD_SHARPNESS_LOSS))
			if(I.obj_integrity > (LGUARD_INTEG_LOSS * 0.5))
				I.take_damage((LGUARD_INTEG_LOSS * 0.5), BRUTE, "blunt")
			else
				I.take_damage((I.obj_integrity - 10), BRUTE, "blunt")
		else
			if(I.obj_integrity > LGUARD_INTEG_LOSS)
				I.take_damage((LGUARD_INTEG_LOSS), BRUTE, "blunt")
			else
				I.take_damage((I.obj_integrity - 10), BRUTE, "blunt")	//We try not to annihilate the weapon out of existence.

#undef LGUARD_SHARPNESS_LOSS
#undef LGUARD_INTEG_LOSS

/datum/status_effect/buff/clash/limbguard/proc/remove_self()
	owner.remove_status_effect(/datum/status_effect/buff/clash/limbguard)

//Projectile struck our protected limb. Unlike regular Riposte, this will deflect the projectile at no cost.
/datum/status_effect/buff/clash/limbguard/guard_struck_by_projectile(mob/living/target, obj/P, hit_zone)
	var/obj/IP = P
	if(istype(P, /obj/projectile/bullet/reusable))
		var/obj/projectile/bullet/reusable/RP = P	//This will ensure it gets dropped as an item first. Otherwise a non-reusable projectile will get poofed in a cloud of sparks.
		IP = RP.handle_drop()
	if(check_zone(hit_zone) == protected_zone)
		do_sparks(2, TRUE, get_turf(IP))
		target.visible_message(span_warning("[target] deflects \the [IP]!"))
		if(istype(IP, /obj/item))
			var/obj/item/I = IP
			I.throw_at(get_step(target, get_dir(target, I)), 3, 1, target)
		return COMPONENT_CANCEL_THROW //Also returns COMPONENT_ATOM_BLOCK_BULLET

/datum/status_effect/buff/clash/limbguard/process_touch(mob/living/carbon/human/parent, mob/living/carbon/human/attacker, mob/living/carbon/human/defender)
	if(attacker && check_zone(attacker.zone_selected) == protected_zone)
		if(attacker.gloves?.obj_broken == FALSE)	//Gloved hands eat the punishment -- we shred their gloves against our guard instead of breaking their arm (for now).
			attacker.gloves.take_damage(201, BRUTE) // Breaks regular leather gloves and unarmed knuckles. Does not break metal gloves instantly.
			var/obj/item/I = defender.get_active_held_item()
			defender.process_clash(attacker, I, null)
		else	//Bare hands -- your bone is forfeit.
			var/arm_zone = (attacker.active_hand_index % 2 == 0) ? BODY_ZONE_R_ARM : BODY_ZONE_L_ARM
			var/obj/item/bodypart/arm = attacker.get_bodypart(arm_zone)
			if(arm)
				arm.add_wound(/datum/wound/fracture, crit_message = FALSE)
				owner.flash_fullscreen("whiteflash")
				defender.flash_fullscreen("whiteflash")
				var/obj/item/I = defender.get_active_held_item()
				defender.process_clash(attacker, I, null)
				owner.visible_message("<span class='crit'><b>Critical hit!</b> [owner] catches [attacker]'s bare-handed strike and SNAPS [attacker.p_their()] [parse_zone(arm_zone)]!")
		playsound(owner, 'sound/combat/limbguard_struck.ogg', 100, TRUE)
		remove_self()
		return COMPONENT_HAND_NO_ATTACK

//Unlike a weapon strike, there's nothing to disarm here -- we just wrench the guarded limb free and rough them up for it.
/datum/status_effect/buff/clash/limbguard/process_bite(mob/living/parent, mob/user)
	if(!is_active || !istype(user, /mob/living/carbon/human))
		return
	if(check_zone(user.zone_selected) != protected_zone)
		return
	apply_debuffs(user)
	counter_bite(user)
	playsound(owner, 'sound/combat/limbguard_struck.ogg', 100, TRUE)
	if(user.mind)
		owner.stamina_add(-(owner.max_stamina / 3))
		owner.energy_add((owner.max_energy / 5))
	remove_self()
	return COMPONENT_HAND_NO_ATTACK


/datum/status_effect/buff/clash/limbguard/apply_cooldown()
	owner.apply_status_effect(/datum/status_effect/debuff/specialcd, 60 SECONDS)
	owner.apply_status_effect(/datum/status_effect/debuff/clashcd)

/datum/status_effect/buff/clash/limbguard/guard_kicked()
	return

/datum/status_effect/buff/psydonic_endurance
	id = "psydonic_endurance"
	alert_type = /atom/movable/screen/alert/status_effect/buff/psydonic_endurance
	effectedstats = list(STATKEY_CON = 1,STATKEY_WIL = 1)

/atom/movable/screen/alert/status_effect/buff/psydonic_endurance
	name = "Psydonic Endurance"
	desc = "I am protected by blessed Psydonian plate armor."
	icon_state = "buff"

#define EORANAURA_FILTER "eoranaura"

/datum/status_effect/eoranaura
	id = "eoranaura"
	var/outline_colour = "#EEBBBB"
	duration = -1
	tick_interval = -1
	examine_text = span_good("SUBJECTPRONOUN is bathed in Eora's Light!")
	alert_type = null

/datum/status_effect/eoranaura/on_apply()
	. = ..()

	owner.visible_message(span_userdanger("A tide of Eoran light surges from [owner], it fills you with peace and hope!"))

	var/mutable_appearance/effect = mutable_appearance('icons/effects/effects.dmi', "curse", -JOYBRINGER_LAYER, alpha = 128)
	effect.appearance_flags = RESET_COLOR
	effect.blend_mode = BLEND_ADD
	effect.color = "#EEBBBB"

	owner.overlays_standing[EORANAURA_FILTER] = effect
	owner.apply_overlay(EORANAURA_FILTER)

	RegisterSignal(owner, COMSIG_LIVING_LIFE, PROC_REF(on_life))

/datum/status_effect/eoranaura/on_remove()
	. = ..()

	owner.remove_overlay(EORANAURA_FILTER)

	UnregisterSignal(owner, COMSIG_LIVING_LIFE)

/datum/status_effect/eoranaura/proc/on_life()
	SIGNAL_HANDLER

	for(var/mob/living/mob in get_hearers_in_view(2, owner))
		if(HAS_TRAIT(mob, TRAIT_PSYDONITE))
			continue

		mob.apply_status_effect(/datum/status_effect/eora_blessing)
		mob.apply_status_effect(/datum/status_effect/buff/recuperation/eoran)

#undef EORANAURA_FILTER

#define INVIGORATION_FILTER "invigoration_filter"

/atom/movable/screen/alert/status_effect/buff/invigoration
	name = "Invigoration"
	desc = "My energy is being replenished."
	icon_state = "buff"

/datum/status_effect/buff/invigoration
	id = "invigoration"
	alert_type = /atom/movable/screen/alert/status_effect/buff/invigoration
	duration = 10 SECONDS
	var/outline_colour = "#3a86ff"
	var/energy_per_tick = 12

/datum/status_effect/buff/invigoration/on_creation(mob/living/new_owner, set_duration = 10 SECONDS)
	if(set_duration)
		duration = set_duration
	return ..()

/datum/status_effect/buff/invigoration/on_apply()
	owner.add_filter(INVIGORATION_FILTER, 2, list("type" = "outline", "color" = outline_colour, "alpha" = 80, "size" = 1))
	to_chat(owner, span_notice("A surge of energy begins to circulate through my body!"))
	return TRUE

/datum/status_effect/buff/invigoration/tick()
	if(!owner || owner.stat == DEAD)
		return
	var/obj/effect/temp_visual/heal/H = new /obj/effect/temp_visual/heal_rogue(get_turf(owner))
	H.color = outline_colour
	owner.energy_add(energy_per_tick)

/datum/status_effect/buff/invigoration/on_remove()
	owner.remove_filter(INVIGORATION_FILTER)
	return ..()

#undef INVIGORATION_FILTER

/atom/movable/screen/alert/status_effect/buff/recuperation
	name = "Recuperation"
	desc = "A brief respite for my ailments."
	icon_state = "recuperation"

#define RECUPERATION_BASE_FILTER "recuperation"

/datum/status_effect/buff/recuperation
	id = "recuperation"
	alert_type = /atom/movable/screen/alert/status_effect/buff/recuperation
	duration = 5 SECONDS
	var/healing_on_tick = 5
	var/outline_colour = "#2e8d8d"

/datum/status_effect/buff/recuperation/eoran
	duration = 1 MINUTES
	healing_on_tick = 3
	outline_colour = "#EEBBBB"

/datum/status_effect/buff/recuperation/on_apply()
	var/filter = owner.get_filter(RECUPERATION_BASE_FILTER)
	if (!filter)
		owner.add_filter(RECUPERATION_BASE_FILTER, 2, list("type" = "outline", "color" = outline_colour, "alpha" = 90, "size" = 1))
	return TRUE

/datum/status_effect/buff/recuperation/tick()
	if(owner.construct)
		return
	var/stamheal = healing_on_tick
	if(!owner.cmode)
		stamheal *= 2
	owner.energy_add(stamheal)

/datum/status_effect/buff/recuperation/on_remove()
	owner.remove_filter(RECUPERATION_BASE_FILTER)

#undef RECUPERATION_BASE_FILTER

/datum/status_effect/buff/sermon
	id = "sermon"
	alert_type = /atom/movable/screen/alert/status_effect/buff/sermon
	effectedstats = list(STATKEY_LCK = 1, STATKEY_CON = 1, STATKEY_WIL = 1, STATKEY_INT = 2)
	duration = 20 MINUTES

/atom/movable/screen/alert/status_effect/buff/sermon
	name = "sermon"
	desc = "I feel inspired by the sermon!"
	icon_state = "buff"

/datum/status_effect/buff/griefflower
	id = "griefflower"
	alert_type = /atom/movable/screen/alert/status_effect/buff/griefflower
	effectedstats = list(STATKEY_CON = 1,STATKEY_WIL = 1)

/datum/status_effect/buff/griefflower/on_apply()
	. = ..()
	to_chat(owner, span_notice("The Rosa's ring draws blood, but it's the memories that truly wound. Failure after failure surging through you like thorns blooming inward."))
	ADD_TRAIT(owner, TRAIT_CRACKHEAD, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/buff/griefflower/on_remove()
	. = ..()
	to_chat(owner, span_notice("You part from the Rosa's touch. The ache retreats..."))
	REMOVE_TRAIT(owner, TRAIT_CRACKHEAD, TRAIT_STATUS_EFFECT(id))

/atom/movable/screen/alert/status_effect/buff/griefflower
	name = "Rosa Ring"
	desc = "The Rosa's ring draws blood, but it's the memories that truly wound. Failure after failure surging through you like thorns blooming inward."
	icon_state = "buff"

/atom/movable/screen/alert/status_effect/buff/adrenaline_rush
	name = "Adrenaline Rush"
	desc = "The gambit worked! I can do anything! My heart races, the throb of my wounds wavers."
	icon_state = "adrrush"

/datum/status_effect/buff/adrenaline_rush
	id = "adrrush"
	alert_type = /atom/movable/screen/alert/status_effect/buff/adrenaline_rush
	duration = 18 SECONDS
	examine_text = "SUBJECTPRONOUN is amped up!"
	effectedstats = list(STATKEY_WIL = 1)
	var/blood_restore = 30

/datum/status_effect/buff/adrenaline_rush/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_ADRENALINE_RUSH, TRAIT_STATUS_EFFECT(id))
	if(ishuman(owner))
		var/mob/living/carbon/human/H = owner
		H.playsound_local(get_turf(H), 'sound/misc/adrenaline_rush.ogg', 100, TRUE)
		H.stamina -= max((H.stamina - (H.max_stamina / 2)), 0)
		if(H.dna?.species?.type != /datum/species/gnoll)
			H.set_blood_volume(min((H.get_blood_volume() + blood_restore), BLOOD_VOLUME_NORMAL))

/datum/status_effect/buff/adrenaline_rush/on_remove()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_ADRENALINE_RUSH, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/buff/magicknowledge
	id = "intelligence"
	alert_type = /atom/movable/screen/alert/status_effect/buff/knowledge
	effectedstats = list("intelligence" = 2)
	duration = 10 MINUTES

/atom/movable/screen/alert/status_effect/buff/knowledge
	name = "runic cunning"
	desc = "I am magically astute."
	icon_state = "buff"

/datum/status_effect/buff/magicstrength
	id = "strength"
	alert_type = /atom/movable/screen/alert/status_effect/buff/strength
	effectedstats = list("strength" = 3)
	duration = 20 MINUTES

/atom/movable/screen/alert/status_effect/buff/strength
	name = "arcane reinforced strength"
	desc = "I am magically strengthened."
	icon_state = "buff"

/datum/status_effect/buff/magicstrength/lesser
	id = "lesser strength"
	alert_type = /atom/movable/screen/alert/status_effect/buff/strength/lesser
	effectedstats = list("strength" = 1)
	duration = 20 MINUTES

/atom/movable/screen/alert/status_effect/buff/strength/lesser
	name = "lesser arcane strength"
	desc = "I am magically strengthened."
	icon_state = "buff"


/datum/status_effect/buff/magicspeed
	id = "speed"
	alert_type = /atom/movable/screen/alert/status_effect/buff/speed
	effectedstats = list("speed" = 3)
	duration = 20 MINUTES

/atom/movable/screen/alert/status_effect/buff/speed
	name = "arcane swiftness"
	desc = "I am magically swift."
	icon_state = "buff"

/datum/status_effect/buff/magicspeed/lesser
	id = "lesser speed"
	alert_type = /atom/movable/screen/alert/status_effect/buff/speed/lesser
	effectedstats = list("speed" = 1)
	duration = 20 MINUTES

/atom/movable/screen/alert/status_effect/buff/speed/lesser
	name = "arcane swiftness"
	desc = "I am magically swift."
	icon_state = "buff"

/datum/status_effect/buff/magicwillpower
	id = "willpower"
	alert_type = /atom/movable/screen/alert/status_effect/buff/willpower
	effectedstats = list("willpower" = 3)
	duration = 20 MINUTES

/atom/movable/screen/alert/status_effect/buff/willpower
	name = "arcane willpower"
	desc = "I am magically resilient."
	icon_state = "buff"

/datum/status_effect/buff/magicwillpower/lesser
	id = "lesser willpower"
	alert_type = /atom/movable/screen/alert/status_effect/buff/willpower/lesser
	effectedstats = list("willpower" = 1)
	duration = 20 MINUTES

/atom/movable/screen/alert/status_effect/buff/willpower/lesser
	name = "lesser arcane willpower"
	desc = "I am magically resilient."
	icon_state = "buff"


/datum/status_effect/buff/magicconstitution
	id = "constitution"
	alert_type = /atom/movable/screen/alert/status_effect/buff/constitution
	effectedstats = list("constitution" = 3)
	duration = 20 MINUTES

/atom/movable/screen/alert/status_effect/buff/constitution
	name = "arcane constitution"
	desc = "I feel reinforced by magick."
	icon_state = "buff"

/datum/status_effect/buff/magicconstitution/lesser
	id = "lesser constitution"
	alert_type = /atom/movable/screen/alert/status_effect/buff/constitution/lesser
	effectedstats = list("constitution" = 1)
	duration = 20 MINUTES

/atom/movable/screen/alert/status_effect/buff/constitution/lesser
	name = "lesser arcane constitution"
	desc = "I feel reinforced by magick."
	icon_state = "buff"

/datum/status_effect/buff/magicperception
	id = "perception"
	alert_type = /atom/movable/screen/alert/status_effect/buff/perception
	effectedstats = list("perception" = 3)
	duration = 20 MINUTES

/atom/movable/screen/alert/status_effect/buff/perception
	name = "arcane perception"
	desc = "I can see everything."
	icon_state = "buff"

/datum/status_effect/buff/magicperception/lesser
	id = "lesser perception"
	alert_type = /atom/movable/screen/alert/status_effect/buff/perception/lesser
	effectedstats = list("perception" = 1)
	duration = 20 MINUTES

/atom/movable/screen/alert/status_effect/buff/perception/lesser
	name = "lesser arcane perception"
	desc = "I can see somethings."
	icon_state = "buff"

/datum/status_effect/buff/nocblessing
	id = "nocblessing"
	alert_type = /atom/movable/screen/alert/status_effect/buff/nocblessing
	effectedstats = list("intelligence" = 1)
	duration = 30 MINUTES

/atom/movable/screen/alert/status_effect/buff/nocblessing
	name = "Noc's blessing"
	desc = "Gazing Noc helps me think."
	icon_state = "buff"
/datum/status_effect/buff/goodloving
	id = "Good Loving"
	alert_type = /atom/movable/screen/alert/status_effect/buff/goodloving
	effectedstats = list("fortune" = 2)
	duration = 60 MINUTES //Note, you can only benefit from this buff ONCE

/atom/movable/screen/alert/status_effect/buff/goodloving
	name = "Good Loving"
	desc = "Some good loving has left me feeling very fortunate."
	icon_state = "stressg"

/datum/status_effect/buff/massage
	id = "massage"
	alert_type = /atom/movable/screen/alert/status_effect/buff/massage
	effectedstats = list(STATKEY_CON = 1)
	duration = 30 MINUTES

/atom/movable/screen/alert/status_effect/buff/massage
	name = "Massage"
	desc = "My muscles feel relaxed"
	icon_state = "buff"

/datum/status_effect/buff/goodmassage
	id = "goodmassage"
	alert_type = /atom/movable/screen/alert/status_effect/buff/goodmassage
	effectedstats = list(STATKEY_CON = 1, STATKEY_SPD = 1, STATKEY_STR = 1)
	duration = 30 MINUTES

/atom/movable/screen/alert/status_effect/buff/goodmassage
	name = "Good Massage"
	desc = "My muscles feel relaxed and better than before"
	icon_state = "buff"

/datum/status_effect/buff/greatmassage
	id = "greatmassage"
	alert_type = /atom/movable/screen/alert/status_effect/buff/greatmassage
	effectedstats = list(STATKEY_CON = 2, STATKEY_SPD = 1, STATKEY_STR = 1, STATKEY_LCK =1)
	duration = 30 MINUTES

/atom/movable/screen/alert/status_effect/buff/greatmassage
	name = "Great Massage"
	desc = "My body feels better than ever!"
	icon_state = "buff"

/datum/status_effect/buff/ravox_vow
	id = "ravox_vow"
	alert_type = /atom/movable/screen/alert/status_effect/buff/ravox_vow
	effectedstats = list(STATKEY_WIL = 1)
	status_type = STATUS_EFFECT_UNIQUE
	duration = 30 MINUTES
	tick_interval = -1

/datum/status_effect/buff/ravox_vow/proc/on_life()
	owner.heal_wounds(0.6)

/atom/movable/screen/alert/status_effect/buff/ravox_vow
	name = "Ravox Vow"
	desc = "I vowed to Ravox. I shall bring justice to Grimoria."


/datum/status_effect/buff/refocus
	id = "refocus"
	alert_type = /atom/movable/screen/alert/status_effect/buff/refocus
	effectedstats = list(STATKEY_INT = 2, STATKEY_WIL = -1)
	duration = 15 MINUTES

/atom/movable/screen/alert/status_effect/buff/refocus
	name = "Refocus"
	desc = "I've sacrificed some of my learning to help me learn something new"
	icon_state = "buff"


/datum/status_effect/buff/celerity
	id = "celerity"
	alert_type = /atom/movable/screen/alert/status_effect/buff
	effectedstats = list(STATKEY_SPD = 1)
	status_type = STATUS_EFFECT_REPLACE

/datum/status_effect/buff/celerity/New(list/arguments)
	effectedstats[STATKEY_SPD] = arguments[2]
	. = ..()

/datum/status_effect/buff/potence
	id = "potence"
	alert_type = /atom/movable/screen/alert/status_effect/buff
	effectedstats = list(STATKEY_STR = 1)
	status_type = STATUS_EFFECT_REPLACE

/atom/movable/screen/alert/status_effect/buff/potence
	name = "Potence"
	desc = "I am a force of destruction."
	icon_state = "buff"

/datum/status_effect/buff/potence/New(list/arguments)
	effectedstats[STATKEY_STR] = arguments[2]
	. = ..()

/datum/status_effect/buff/obfuscate_veil
	id = "obfuscate_veil"
	alert_type = /atom/movable/screen/alert/status_effect/buff/obfuscate_veil
	tick_interval = 2 SECONDS

/atom/movable/screen/alert/status_effect/buff/obfuscate_veil
	name = "Obfuscated"
	desc = "A supernatural veil hides me from sight."
	icon_state = "buff"

/datum/status_effect/buff/obfuscate_veil/on_apply()
	. = ..()
	owner.alpha = 0
	refresh_invisibility()

/datum/status_effect/buff/obfuscate_veil/on_remove()
	. = ..()
	owner.mob_timers[MT_INVISIBILITY] = 0
	owner.alpha = initial(owner.alpha)

/datum/status_effect/buff/obfuscate_veil/tick()
	refresh_invisibility()

/datum/status_effect/buff/obfuscate_veil/proc/refresh_invisibility()
	owner.mob_timers[MT_INVISIBILITY] = world.time + 5 SECONDS

/datum/status_effect/buff/fotv
	id = "fotv"
	alert_type = /atom/movable/screen/alert/status_effect/buff
	effectedstats = list(STATKEY_SPD = 3, STATKEY_WIL = 1, STATKEY_CON = 1)
	status_type = STATUS_EFFECT_REPLACE

/datum/status_effect/buff/oath_ring
	id = "oath_ring_buff"
	alert_type = /atom/movable/screen/alert/status_effect/buff/oath_ring
	effectedstats = list(STATKEY_CON = 1, STATKEY_WIL = 1)

/atom/movable/screen/alert/status_effect/buff/oath_ring
	name = "Oathmarked"
	desc = "The oath drives me forward, so long as the reminder is kept near."

/datum/status_effect/buff/phase
	id = "phase"
	alert_type = /atom/movable/screen/alert/status_effect/buff/phase
	effectedstats = list(STATKEY_SPD = 4)
	status_type = STATUS_EFFECT_UNIQUE
	duration = 5 SECONDS
	var/original_alpha = 255

/datum/status_effect/buff/phase/on_creation(mob/living/new_owner, duration_mult = 1)
	if(ishuman(new_owner))
		var/mob/living/carbon/human/H = new_owner
		switch(H.highest_ac_worn())
			if(ARMOR_CLASS_NONE)
				duration = 5 SECONDS
				effectedstats[STATKEY_SPD] = 4
			if(ARMOR_CLASS_LIGHT)
				duration = 4 SECONDS
				effectedstats[STATKEY_SPD] = 3
			if(ARMOR_CLASS_MEDIUM)
				duration = 3 SECONDS
				effectedstats[STATKEY_SPD] = 2
			if(ARMOR_CLASS_HEAVY)
				duration = 2 SECONDS
				effectedstats[STATKEY_SPD] = 1
	duration *= duration_mult
	. = ..()

/datum/status_effect/buff/phase/on_apply()
	owner.pass_flags |= PASSMOB
	ADD_TRAIT(owner, TRAIT_GRABIMMUNE, TRAIT_STATUS_EFFECT(id))
	original_alpha = owner.alpha
	animate(owner, alpha = 180, time = 2)
	. = ..()

/datum/status_effect/buff/phase/on_remove()
	owner.pass_flags &= ~PASSMOB
	REMOVE_TRAIT(owner, TRAIT_GRABIMMUNE, TRAIT_STATUS_EFFECT(id))
	animate(owner, alpha = original_alpha, time = 2)
	. = ..()

/atom/movable/screen/alert/status_effect/buff/phase
	name = "Phase"
	desc = "I'm slipping between the realms!"
	icon_state = "daggerdash"

/datum/status_effect/buff/adrenaline_rush/ranged
	effectedstats = list(STATKEY_SPD = 2)

// When a spell is blocked and a weapon isn't logically involved. It will deflect, blocks the spell, but will not remotely disarm them, since that make no sense. I.e. Dragons Breath.
/datum/status_effect/buff/clash/limbguard/proc/block_spell(mob/living/target, mob/living/attacker, spell_name = "the spell")
	if(!is_active || target != owner)
		return FALSE
	do_sparks(2, TRUE, get_turf(owner))
	playsound(owner, 'sound/combat/limbguard_struck.ogg', 100, TRUE)
	owner.visible_message(span_warning("[owner] wards [owner.p_their()] [parse_zone(protected_zone)] against [spell_name]!"), \
		span_notice("My guard wards off [spell_name]!"))
	return TRUE

//Unlike a weapon strike, there's nothing to disarm here -- we just wrench the guarded limb free and rough them up for it.
/datum/status_effect/buff/clash/limbguard/process_bite(mob/living/parent, mob/user)
	if(!is_active || !ishuman(user))
		return
	var/mob/living/carbon/human/HM = user
	if(check_zone(HM.zone_selected) != protected_zone)
		return
	apply_debuffs(HM)
	counter_bite(HM)
	playsound(owner, 'sound/combat/limbguard_struck.ogg', 100, TRUE)
	if(HM.mind)
		owner.stamina_add(-(owner.max_stamina / 3))
		owner.energy_add((owner.max_energy / 5))
	remove_self()
	return COMPONENT_HAND_NO_ATTACK

/datum/status_effect/buff/clash/limbguard/proc/counter_bite(mob/living/carbon/human/target)
	owner.visible_message("<span class='crit'><b>Critical hit!</b> [owner] deftly counters [target]'s bite with a THUNDEROUS bash, SHATTERING [target.p_their()] jaw!</span>")
	owner.flash_fullscreen("whiteflash")
	target.flash_fullscreen("whiteflash")
	var/obj/item/bodypart/dumb_biter_skull = target.get_bodypart(BODY_ZONE_HEAD)
	dumb_biter_skull.add_wound(/datum/wound/fracture/mouth)
	var/datum/effect_system/spark_spread/S = new()
	var/turf/front = get_step(owner, owner.dir)
	S.set_up(1, 1, front)
	S.start()

//We tried to cheese it. Generally reserved for egregious things, like attacking / casting while its active.
/datum/status_effect/buff/clash/proc/guard_disrupted_cheesy()
	if(ishuman(owner))
		var/mob/living/carbon/human/H = owner
		H.bad_guard("My focus was <b>heavily</b> disrupted!")

/datum/status_effect/buff/clash/proc/process_bite(mob/living/carbon/human/parent, mob/living/user)
	if(!ishuman(user))
		return
	var/obj/item/I = parent.get_active_held_item()
	parent.process_clash(user, I, null, is_bite = TRUE)
	return COMPONENT_HAND_NO_ATTACK

/datum/status_effect/buff/emberward
	id = "emberward"
	duration = 1 SECONDS
	alert_type = null

/// Brief buffer after a successful deflection (guard vs spells, projectiles, or weapon specials).
/// While active, subsequent deflectable attacks are also deflected without requiring guard.
/datum/status_effect/buff/parry_buffer
	id = "parry_buffer"
	duration = 1 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/buff/parry_buffer

/datum/status_effect/buff/parry_buffer/on_apply()
	. = ..()
	RegisterSignal(owner, COMSIG_ATOM_BULLET_ACT, PROC_REF(buffer_struck_by_projectile), TRUE)

/datum/status_effect/buff/parry_buffer/on_remove()
	UnregisterSignal(owner, COMSIG_ATOM_BULLET_ACT)
	. = ..()

/datum/status_effect/buff/parry_buffer/proc/buffer_struck_by_projectile(datum/source, obj/projectile/P)
	if(P.guard_deflectable)
		if(P.on_guard_deflect(owner, silent = TRUE))
			return COMPONENT_ATOM_BLOCK_BULLET

/atom/movable/screen/alert/status_effect/buff/parry_buffer
	name = "Parry"
	desc = span_notice("A brief window of deflection lingers from my guard.")
	icon_state = "clash"

/atom/movable/screen/alert/status_effect/buff/hearty_drinker
	name = "Hearty Drinker"
	desc = "Dwarven blood pumps through the veins of all true Hammerholdians!"
	icon_state = "drunk"

/datum/status_effect/buff/hearty_drinker
	id = "hearty_drinker"
	alert_type = /atom/movable/screen/alert/status_effect/buff/hearty_drinker
	effectedstats = list(STATKEY_LCK = 1)
	duration = 5 MINUTES
	status_type = STATUS_EFFECT_REFRESH

/atom/movable/screen/alert/status_effect/buff/battle_cry
	name = "Battle Cry"
	desc = "THE MEN OF GRONN NEVER FALTER!"
	icon_state = "buff"

/datum/status_effect/buff/battle_cry
	id = "battle_cry"
	alert_type = /atom/movable/screen/alert/status_effect/buff/battle_cry
	duration = 1 MINUTES
	status_type = STATUS_EFFECT_REFRESH

/atom/movable/screen/alert/status_effect/buff/dagger_dash
	name = "Dagger Dash"
	desc = "I'm slipping through!"
	icon_state = "daggerdash"

/atom/movable/screen/alert/status_effect/buff/dagger_boost
	name = "Dagger Boost"
	desc = "I'm rushing!"
	icon_state = "daggerboost"

/datum/status_effect/buff/dagger_dash
	id = "dagger_dash"
	alert_type = /atom/movable/screen/alert/status_effect/buff/dagger_dash
	effectedstats = list(STATKEY_SPD = 1)
	status_type = STATUS_EFFECT_UNIQUE
	duration = 3 SECONDS
	mob_effect_icon_state = "eff_daggerboost"
	mob_effect_layer = MOB_EFFECT_LAYER_DBOOST

/datum/status_effect/buff/dagger_dash/on_creation(mob/living/new_owner)
	if(!ishuman(new_owner))
		return
	var/spd_bonus = 1
	var/highest_ac
	var/mob/living/carbon/human/H = new_owner
	highest_ac = H.highest_ac_worn()
	switch(highest_ac)
		if(ARMOR_CLASS_NONE)
			duration = 5 SECONDS
			spd_bonus = 4
		if(ARMOR_CLASS_LIGHT)
			duration = 4 SECONDS
			spd_bonus = 3
		if(ARMOR_CLASS_MEDIUM)
			duration = 3 SECONDS
			spd_bonus = 2
		if(ARMOR_CLASS_HEAVY)
			duration = 2 SECONDS
			spd_bonus = 1
	new_owner.apply_status_effect(/datum/status_effect/buff/dagger_boost, spd_bonus)
	. = ..()

/datum/status_effect/buff/dagger_dash/on_apply()
	owner.pass_flags |= PASSMOB
	ADD_TRAIT(owner, TRAIT_GRABIMMUNE, TRAIT_STATUS_EFFECT(id))
	. = ..()

/datum/status_effect/buff/dagger_dash/on_remove()
	owner.pass_flags &= ~PASSMOB
	REMOVE_TRAIT(owner, TRAIT_GRABIMMUNE, TRAIT_STATUS_EFFECT(id))
	. = ..()

/datum/status_effect/buff/dagger_boost
	id = "dagger_boost"
	alert_type = /atom/movable/screen/alert/status_effect/buff/dagger_boost
	effectedstats = list(STATKEY_SPD = 1)
	status_type = STATUS_EFFECT_UNIQUE
	duration = 30 SECONDS
	var/obj/item/rogueweapon/held_dagger

/datum/status_effect/buff/dagger_boost/on_creation(mob/living/new_owner, spd_boost)
	if(spd_boost)
		effectedstats[STATKEY_SPD] = spd_boost
	held_dagger = new_owner.get_active_held_item()
	. = ..()

/datum/status_effect/buff/dagger_boost/process()
	. = ..()
	if(QDELETED(owner))
		return
	if(!istype(owner.get_active_held_item(), held_dagger))
		owner.remove_status_effect(/datum/status_effect/buff/dagger_boost)
