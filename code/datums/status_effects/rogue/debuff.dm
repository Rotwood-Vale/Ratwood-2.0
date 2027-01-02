/datum/status_effect/debuff
	status_type = STATUS_EFFECT_REFRESH

///////////////////////////

/datum/status_effect/debuff/hungryt1
	id = "hungryt1"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/hungryt1
	effectedstats = list(STATKEY_CON = -1)
	duration = 100
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/hungryt1
	name = "Hungry"
	desc = "Hunger weakens this living body."
	icon_state = "hunger1"

/datum/status_effect/debuff/hungryt2
	id = "hungryt2"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/hungryt2
	effectedstats = list(STATKEY_STR = -2, STATKEY_CON = -2, STATKEY_WIL = -1)
	duration = 100
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/hungryt2
	name = "Hungry"
	desc = "This living body suffers heavily from hunger."
	icon_state = "hunger2"

/datum/status_effect/debuff/hungryt3
	id = "hungryt3"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/hungryt3
	effectedstats = list(STATKEY_STR = -5, STATKEY_CON = -3, STATKEY_WIL = -2)
	duration = 100
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/hungryt3
	name = "Hungry"
	desc = "My body can barely hold it!"
	icon_state = "hunger3"

/datum/status_effect/debuff/thirstyt1
	id = "thirsty1"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/thirstyt1
	effectedstats = list(STATKEY_WIL = -1)
	duration = 100
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/thirstyt1
	name = "Thirsty"
	desc = "I need water."
	icon_state = "thirst1"

/datum/status_effect/debuff/thirstyt2
	id = "thirsty2"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/thirstyt2
	effectedstats = list(STATKEY_SPD = -1, STATKEY_WIL = -2)
	duration = 100
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/thirstyt2
	name = "Thirsty"
	desc = "My mouth feels much drier."
	icon_state = "thirst2"

/datum/status_effect/debuff/thirstyt3
	id = "thirsty3"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/thirstyt3
	effectedstats = list(STATKEY_STR = -1, STATKEY_SPD = -2, STATKEY_WIL = -3)
	duration = 100
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/thirstyt3
	name = "Thirsty"
	desc = "I urgently need water!"
	icon_state = "thirst3"

/////////

/datum/status_effect/debuff/uncookedfood
	id = "uncookedfood"
	effectedstats = null
	duration = 1

/datum/status_effect/debuff/uncookedfood/on_apply()
	if(HAS_TRAIT(owner, TRAIT_NASTY_EATER) || HAS_TRAIT(owner, TRAIT_ORGAN_EATER) || HAS_TRAIT(owner, TRAIT_WILD_EATER) || HAS_TRAIT(owner, TRAIT_RAW_EATER))
		return ..()
	if(iscarbon(owner))
		var/mob/living/carbon/C = owner
		C.add_nausea(100)
	return ..()

/datum/status_effect/debuff/badmeal
	id = "badmeal"
	effectedstats = null
	duration = 1

/datum/status_effect/debuff/badmeal/on_apply()
	owner.add_stress(/datum/stressevent/badmeal)
	return ..()

/datum/status_effect/debuff/burnedfood
	id = "burnedfood"
	effectedstats = null
	duration = 1

/datum/status_effect/debuff/burnedfood/on_apply()
	if(HAS_TRAIT(owner, TRAIT_NASTY_EATER))
		return ..()
	owner.add_stress(/datum/stressevent/burntmeal)
	if(iscarbon(owner))
		var/mob/living/carbon/C = owner
		C.add_nausea(100)
	return ..()

/datum/status_effect/debuff/rotfood
	id = "rotfood"
	effectedstats = null
	duration = 1

/datum/status_effect/debuff/rotfood/on_apply()
	if(HAS_TRAIT(owner, TRAIT_NASTY_EATER) || HAS_TRAIT(owner, TRAIT_ROT_EATER))
		return ..()
	owner.add_stress(/datum/stressevent/rotfood)
	if(iscarbon(owner))
		var/mob/living/carbon/C = owner
		C.add_nausea(200)
	return ..()

/datum/status_effect/debuff/bleeding
	id = "bleedingt1"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/bleedingt1
	effectedstats = list(STATKEY_SPD = -1)
	duration = -1
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/bleedingt1
	name = "Dizzy"
	desc = ""
	icon_state = "bleed1"

/datum/status_effect/debuff/bleedingworse
	id = "bleedingt2"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/bleedingt2
	effectedstats = list(STATKEY_STR = -1, STATKEY_SPD = -2)
	duration = -1
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/bleedingt2
	name = "Faint"
	desc = ""
	icon_state = "bleed2"

/datum/status_effect/debuff/bleedingworst
	id = "bleedingt3"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/bleedingt3
	effectedstats = list(STATKEY_STR = -3, STATKEY_SPD = -4)
	duration = -1
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/bleedingt3
	name = "Drained"
	desc = ""
	icon_state = "bleed3"

/datum/status_effect/debuff/sleepytime
	id = "sleepytime"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/sleepytime
	needs_processing = FALSE

/datum/status_effect/debuff/sleepytime/t2
	id = "sleepytime2"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/sleepytimet2

/datum/status_effect/debuff/sleepytime/t3
	id = "sleepytime3"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/sleepytimet3

/datum/status_effect/debuff/sleepytime/t3/on_apply()
	. = ..()
	owner.add_movespeed_modifier("SLEEP_TIER3", update=TRUE, priority=100, multiplicative_slowdown=1.25)

/datum/status_effect/debuff/sleepytime/t3/on_remove()
	owner.remove_movespeed_modifier("SLEEP_TIER3")
	return ..()

/atom/movable/screen/alert/status_effect/debuff/netted
	name = "Net"
	desc = "A net was thrown on me.. how can I move?"
	icon_state = "muscles"

/datum/status_effect/debuff/netted
	id = "net"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/netted
	effectedstats = list(STATKEY_SPD = -5, STATKEY_WIL = -2)
	duration = 30 SECONDS

/atom/movable/screen/alert/status_effect/debuff/sleepytime
	name = "Tired"
	desc = "I should get some rest."
	icon_state = "sleepy"

/atom/movable/screen/alert/status_effect/debuff/sleepytimet2
	name = "Fatigued"
	desc = "When was the last time I even slept...?"
	icon_state = "sleepy2"

/atom/movable/screen/alert/status_effect/debuff/sleepytimet3
	name = "Exhausted"
	desc = "Just... one little quick nap... five minute rest... please..."
	icon_state = "sleepy3"

/datum/status_effect/debuff/muscle_sore
	id = "muscle_sore"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/muscle_sore
	effectedstats = list(STATKEY_STR = -1, STATKEY_WIL = -1)

/atom/movable/screen/alert/status_effect/debuff/muscle_sore
	name = "Muscle Soreness"
	desc = "My muscles need some sleep to recover."
	icon_state = "muscles"

/datum/status_effect/debuff/sunder_stacks
	id = "sundered"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/sunder_stacks
	effectedstats = list(STATKEY_STR = -1, STATKEY_WIL = -1, STATKEY_CON = -1, STATKEY_SPD = -1, STATKEY_LCK = -1)	//Slightly punishing.
	duration = 10 SECONDS	//Punishing and tied to the duration of your sundering stacks.

/atom/movable/screen/alert/status_effect/debuff/sunder_stacks
	name = "Sundered!"
	desc = "Something has been taken from me, and it will take time to recover."
	icon_state = "luxstrain"

/datum/status_effect/debuff/devitalised
	id = "devitalised"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/devitalised
	effectedstats = list(STATKEY_STR = -1, STATKEY_WIL = -1, STATKEY_CON = -1, STATKEY_SPD = -1, STATKEY_LCK = -1)	//Slightly punishing.
	duration = 15 MINUTES	//Punishing, same time as revival, but mildly less punishing than revival itself.

/datum/status_effect/debuff/devitalised/lux_ripped
	id = "lux_ripped"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/devitalised/lux_ripped
	effectedstats = list(STATKEY_STR = -5, STATKEY_WIL = -5, STATKEY_CON = -5, STATKEY_SPD = -5, STATKEY_LCK = -5)	//apparently zizite miraclists killing people is BAD so we have to make the debuff so much worse than death to encourage people to just lacrima rather than remove gorget neck chop. this also prevents necromancers from doing a lacrima circle-jerk to farm lux. have fun.
	duration = 30 MINUTES

/atom/movable/screen/alert/status_effect/debuff/devitalised
	name = "Devitalised"
	desc = "Something has been taken from me, and it will take time to recover."

/atom/movable/screen/alert/status_effect/debuff/devitalised/lux_ripped
	name = "Lux Ripped"
	desc = "The very essence of my lyfe was roughly torn from me."

/// Death's Door: no revival while it lasts. Dying under it keeps the DNR for good.
/datum/status_effect/debuff/permadeath
	id = "permadeath"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/permadeath
	duration = 15 MINUTES
	examine_text = "<font color='#b40000'>SUBJECTPRONOUN seems mentally and spiritually unstable. Another death could well be their last.</font>"

/datum/status_effect/debuff/permadeath/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_DNR, id)
	owner.add_stress(/datum/stressevent/permadeath_threat)

/datum/status_effect/debuff/permadeath/on_remove()
	. = ..()
	if(owner.stat != DEAD)
		REMOVE_TRAIT(owner, TRAIT_DNR, id)
	owner.remove_stress(/datum/stressevent/permadeath_threat)

/atom/movable/screen/alert/status_effect/debuff/permadeath
	name = "Death's Door"
	desc = "My heart beats with arrhythmic fright, as an otherworldly chill rolls through my very spirit. Should I perish before it passes, nothing will be able to bring me back."
	icon_state = "permadeath"

/// Castifico collar debuffs, picked by castifico_debuff_for_bounty(). Bounties over CASTIFICO_PACIFY_ABOVE pacify instead.
/datum/status_effect/debuff/castifico
	id = "castifico"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/castifico
	effectedstats = list(STATKEY_STR = -3, STATKEY_WIL = -3, STATKEY_CON = -3, STATKEY_SPD = -3, STATKEY_LCK = -3)
	duration = -1
	needs_processing = FALSE

/datum/status_effect/debuff/castifico/tier2
	effectedstats = list(STATKEY_STR = -4, STATKEY_WIL = -4, STATKEY_CON = -4, STATKEY_SPD = -4, STATKEY_LCK = -4)

/datum/status_effect/debuff/castifico/tier3
	effectedstats = list(STATKEY_STR = -5, STATKEY_WIL = -5, STATKEY_CON = -5, STATKEY_SPD = -5, STATKEY_LCK = -5)

/atom/movable/screen/alert/status_effect/debuff/castifico
	name = "Weakened"
	desc = "This accursed collar saps my energy, weakening my body..."
	icon_state = "collar"

/// The collar debuff for a claimed bounty, or null when the bounty is high enough to pacify instead.
/proc/castifico_debuff_for_bounty(amount)
	if(amount > CASTIFICO_PACIFY_ABOVE)
		return null
	if(amount > CASTIFICO_TIER3_ABOVE)
		return /datum/status_effect/debuff/castifico/tier3
	if(amount > CASTIFICO_TIER2_ABOVE)
		return /datum/status_effect/debuff/castifico/tier2
	return /datum/status_effect/debuff/castifico

/datum/status_effect/debuff/vamp_dreams
	id = "sleepytime"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/vamp_dreams
	needs_processing = FALSE

/atom/movable/screen/alert/status_effect/debuff/vamp_dreams
	name = "Insight"
	desc = "With some sleep in a coffin I feel like I could become better."
	icon_state = "sleepy"

/datum/status_effect/debuff/ritualdefiled
	id = "ritualdefiled"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/ritualdefiled
	effectedstats = list(STATKEY_STR = -1, STATKEY_WIL = -1, STATKEY_CON = -1, STATKEY_SPD = -1, STATKEY_LCK = -1)
	duration = 30 MINUTES // Punishing AS FUCK, but not as punishing as being dead.


/atom/movable/screen/alert/status_effect/debuff/ritualdefiled
	name = "Tainted Lux"
	desc = "My Lux has been tainted in a vile heretic ritual."

/// SURRENDERING DEBUFFS

/datum/status_effect/debuff/breedable
	id = "breedable"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/breedable
	duration = 60 SECONDS

/datum/status_effect/debuff/breedable/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_CRITICAL_RESISTANCE, TRAIT_STATUS_EFFECT(id))
	ADD_TRAIT(owner, TRAIT_BLOOD_RESISTANCE, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/debuff/breedable/on_remove()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_CRITICAL_RESISTANCE, TRAIT_STATUS_EFFECT(id))
	REMOVE_TRAIT(owner, TRAIT_BLOOD_RESISTANCE, TRAIT_STATUS_EFFECT(id))

/atom/movable/screen/alert/status_effect/debuff/breedable
	name = "Obedient"
	desc = "They won't hurt me too much..."
	icon_state = "yielded"

/datum/status_effect/debuff/submissive
	id = "submissive"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/submissive
	duration = 60 SECONDS

/datum/status_effect/debuff/submissive/on_apply()
	. = ..()
	owner.add_movespeed_modifier("SUBMISSIVE", multiplicative_slowdown = 4)

/datum/status_effect/debuff/submissive/on_remove()
	. = ..()
	owner.remove_movespeed_modifier("SUBMISSIVE")

/atom/movable/screen/alert/status_effect/debuff/submissive
	name = "Conformable"
	desc = "Falling in line is my only choice."
	icon_state = "yielded"

/datum/status_effect/debuff/omegamale
	id = "omegamale"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/omegamale
	effectedstats = list(STATKEY_STR = -15, STATKEY_PER = -15, STATKEY_SPD = -15, STATKEY_LCK = -15)//everything but CON & WIL since these keep you alive
	duration = 5 MINUTES

/atom/movable/screen/alert/status_effect/debuff/omegamale
	name = "Conceded"
	desc = "I conceded and won't be fighting for some time."
	icon_state = "yielded"

/datum/status_effect/debuff/yield_prompt
	id = "yieldprompt"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/yield_prompt
	duration = 20 SECONDS

/datum/status_effect/debuff/yield_prompt/on_creation(mob/living/new_owner, message_mode)
	if(new_owner.has_flaw(/datum/charflaw/compliant) && message_mode == MODE_WHISPER)
		new_owner.submit(TRUE)
		return FALSE
	return ..()

/atom/movable/screen/alert/status_effect/debuff/yield_prompt
	name = "Yield?"
	desc = "I am being told to yield, shall I comply? Or will I continue to fight!"
	icon_state = "compliance"
	alert_group = ALERT_DEBUFF

/atom/movable/screen/alert/status_effect/debuff/yield_prompt/handle_click(location, control, params)
	if(!usr || !usr.client)
		return FALSE
	var/mob/user = usr
	var/paramslist = params2list(params)
	if(paramslist["shift"] && paramslist["left"]) // screen objects don't do the normal Click() stuff so we'll cheat
		examine_ui(user)
		return FALSE
	var/mob/living/L = usr
	if(!istype(L))
		return
	L.submit()
	L.remove_status_effect(attached_effect)

/datum/status_effect/debuff/chilled
	id = "chilled"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/chilled
	effectedstats = list(STATKEY_SPD = -5, STATKEY_STR = -2, STATKEY_WIL = -2)
	duration = 15 SECONDS

/atom/movable/screen/alert/status_effect/debuff/chilled
	name = "Chilled"
	desc = "I can barely feel my limbs!"
	icon_state = "chilled"


/datum/status_effect/debuff/ritesexpended
	id = "ritesexpended"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/ritesexpended
	duration = 30 MINUTES

/atom/movable/screen/alert/status_effect/debuff/ritesexpended
	name = "Rites Complete"
	desc = "It will take time before I can next perform a rite."
	icon_state = "ritesexpended"

/datum/status_effect/debuff/ritesexpended_heavy
	id = "ritesexpended_heavy"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/ritesexpended_heavy
	duration = 1 HOURS

/atom/movable/screen/alert/status_effect/debuff/ritesexpended_heavy
	name = "Rites Complete"
	desc = "It will take a lot of time before I can perform a next rite. I am drained."
	icon_state = "ritesexpended"

/datum/status_effect/debuff/ritesexpended_lesser
	id = "ritesexpended_lesser"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/ritesexpended_lesser
	duration = 5 MINUTES

/atom/movable/screen/alert/status_effect/debuff/ritesexpended_lesser
	name = "Rites Complete"
	desc = "It will be a short period before I can perform another rite."
	icon_state = "ritesexpended"

/datum/status_effect/debuff/call_to_arms
	id = "call_to_arms"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/call_to_arms
	effectedstats = list(STATKEY_WIL = -2, STATKEY_CON = -2)
	duration = 2.5 MINUTES

/atom/movable/screen/alert/status_effect/debuff/call_to_arms
	name = "Ravox's Call to Arms"
	desc = "His voice keeps ringing in your ears, rocking your soul.."
	icon_state = "call_to_arms"

/datum/status_effect/debuff/ravox_burden
	id = "ravox_burden"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/ravox_burden
	effectedstats = list(STATKEY_SPD = -2, STATKEY_WIL = -3)
	duration = 12 SECONDS

/atom/movable/screen/alert/status_effect/debuff/ravox_burden
	name = "Ravox's Burden"
	desc = "My arms and legs are restrained by divine chains!\n"
	icon_state = "restrained"

/datum/status_effect/debuff/call_to_slaughter
	id = "call_to_slaughter"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/call_to_slaughter
	effectedstats = list(STATKEY_WIL = -2, STATKEY_CON = -2)
	duration = 2.5 MINUTES

/atom/movable/screen/alert/status_effect/debuff/call_to_slaughter
	name = "Call to Slaughter"
	desc = "A putrid rotting scent fills your nose as Graggar's call for slaughter rattles you to your core.."
	icon_state = "call_to_slaughter"

//For revive - your body DIDN'T rot, but it did suffer damage. Unlike being rotted, this one is only timed. Not forever.
/datum/status_effect/debuff/revived
	id = "revived"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/revived
	effectedstats = list(STATKEY_STR = -1, STATKEY_PER = -1, STATKEY_INT = -1, STATKEY_WIL = -1, STATKEY_CON = -1, STATKEY_SPD = -1, STATKEY_LCK = -1)
	duration = 15 MINUTES		//Should be long enough to stop someone from running back into battle. Plus, this stacks with body-rot debuff. RIP.

/atom/movable/screen/alert/status_effect/debuff/revived
	name = "Revival Sickness"
	desc = "You felt lyfe itself course through you, restoring your lux and your essance. You.. live - but your body aches. It still needs time to recover.."
	icon_state = "revived"

//For de-rot - your body ROTTED. Harsher penalty for longer, can be fully off-set with a cure-rot potion.
/datum/status_effect/debuff/rotted
	id = "rotted_body"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/rotted
	effectedstats = list(STATKEY_STR = -2, STATKEY_PER = -2, STATKEY_INT = -2, STATKEY_WIL = -2, STATKEY_CON = -2, STATKEY_SPD = -2, STATKEY_LCK = -2)
	duration = 30 MINUTES	//Back to a temporary 30 min duration. It hurts.

/atom/movable/screen/alert/status_effect/debuff/rotted
	name = "Body Rot Paralysis"
	desc = "You came back from death, but everything aches.. you can feel it in your muscles. Even in your nose, you can smell something putrid and foul. You live yet, but at what cost..?"
	icon_state = "rotted_body"

//Replaces the flat-stat change, this should ONLY apply to zombies who have been dead for some time. Makes them easier to kill.
/datum/status_effect/debuff/rotted_zombie
	id = "rotted_zombie"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/rotted_zombie
	effectedstats = list(STATKEY_CON = -8)
	//No duration = infinate in time - this is removed on de-rot miricle OR de-rot surgery. Won't be applied unless you've been a zombie for ~20 min.

/atom/movable/screen/alert/status_effect/debuff/rotted_zombie
	name = "Decomposing Corpse"
	desc = "You've been dead for some time.. your body is finally starting to give out on you."
	icon_state = "rotted_body"	//Temp holdover, no idea what I'd do for a new icon for this.

/datum/status_effect/debuff/dazed
	id = "dazed"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/dazed
	effectedstats = list(STATKEY_PER = -2, STATKEY_INT = -2)
	duration = 15 SECONDS
	status_type = STATUS_EFFECT_REFRESH

/datum/status_effect/debuff/dazed/shield
	effectedstats = list(STATKEY_PER = -3, STATKEY_LCK = -1)
	duration = 8 SECONDS

/datum/status_effect/debuff/dazed/unarmed
	effectedstats = list(STATKEY_INT = -2, STATKEY_LCK = -1)
	duration = 10 SECONDS

/atom/movable/screen/alert/status_effect/debuff/dazed
	name = "Dazed"
	desc = "You've been smacked on the head very hard. Which way is left, again?"
	icon_state = "dazed"

/// wrestler verison of daze////
/datum/status_effect/debuff/dazed/stunner
	id = "discombobulated"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/dazed
	effectedstats = list(STATKEY_CON = -2, STATKEY_INT = -2)
	duration = 15 SECONDS
	status_type = STATUS_EFFECT_REFRESH

/datum/status_effect/debuff/cold
	id = "Frostveiled"
	alert_type =  /atom/movable/screen/alert/status_effect/debuff/cold
	effectedstats = list(STATKEY_SPD = -2)
	duration = 12 SECONDS

/datum/status_effect/debuff/cold/on_apply()
	. = ..()
	var/mob/living/target = owner
	var/newcolor = rgb(136, 191, 255)
	target.add_atom_colour(newcolor, TEMPORARY_COLOUR_PRIORITY)
	addtimer(CALLBACK(target, TYPE_PROC_REF(/atom, remove_atom_colour), TEMPORARY_COLOUR_PRIORITY, newcolor), 12 SECONDS)

/atom/movable/screen/alert/status_effect/debuff/cold
	name = "Cold"
	desc = "Something has chilled me to the bone! It's hard to move."
	icon_state = "muscles"

/datum/status_effect/debuff/blackvitae
	id = "blackvitae"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/blackvitae
	duration = 20 SECONDS

/atom/movable/screen/alert/status_effect/debuff/blackvitae
	name = "Bloodrot"
	desc = span_bloody("BLACKENED ROT SEEPS INTO MY WOUNDS! IT HURTS, IT HURTS, IT HURTS, IT HURTS!!")
	icon_state = "ritesexpended"

/datum/status_effect/debuff/blackvitae/on_apply()
	. = ..()
	if(iscarbon(owner))
		var/mob/living/carbon/human/target = owner
		var/newcolor = rgb(67, 67, 67)
		var/datum/physiology/phy = target.physiology
		phy.bleed_mod *= 2
		phy.pain_mod *= 2
		target.add_atom_colour(newcolor, TEMPORARY_COLOUR_PRIORITY)
		addtimer(CALLBACK(target, TYPE_PROC_REF(/atom, remove_atom_colour), TEMPORARY_COLOUR_PRIORITY, newcolor), 20 SECONDS)

/datum/status_effect/debuff/blackvitae/on_remove()
	. = ..()
	if(iscarbon(owner))
		var/mob/living/carbon/human/target = owner
		var/datum/physiology/phy = target.physiology
		phy.bleed_mod /= 2
		phy.pain_mod /= 2

/*/atom/movable/screen/alert/status_effect/debuff/dazed/shield
	name = "Dazed by fencer's wrap"
	desc = "That stupid piece of cloth is so distracting! It pisses me off!"
	icon_state = "dazed" */

///// Freifechter Daze Variants /////
/datum/status_effect/debuff/dazed/longsword
	id = "durchlauffen"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/dazed/longsword
	effectedstats = list(STATKEY_SPD = -3, STATKEY_INT = -1)
	duration = 10 SECONDS
	status_type = STATUS_EFFECT_REFRESH

/atom/movable/screen/alert/status_effect/debuff/dazed/longsword
	name = "CAN'T FUCKING BREATHE"
	desc = "HOW THE FUCK DID THEY DO THAT?! MY EARS RING, MY BREATHING IS HEAVY."
	icon_state = "mstrike"

/datum/status_effect/debuff/dazed/longsword2h
	id = "zorn ort"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/dazed/longsword2h
	effectedstats = list(STATKEY_PER = -4, STATKEY_LCK = -3)
	duration = 16 SECONDS
	status_type = STATUS_EFFECT_REFRESH

/atom/movable/screen/alert/status_effect/debuff/dazed/longsword2h
	name = "CAN'T FUCKING SEE"
	desc = "HOW THE FUCK DID THEY DO THAT?! MY EYE!!"
	icon_state = "mstrike"

/datum/status_effect/debuff/dazed/freisabre
	id = "uszkodzić"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/dazed/freisabre
	effectedstats = list(STATKEY_STR = -2, STATKEY_SPD = -3)
	duration = 16 SECONDS
	status_type = STATUS_EFFECT_REFRESH

/atom/movable/screen/alert/status_effect/debuff/dazed/freisabre
	name = "Master Strike"
	desc = "How the fuck did they do that!? My wrist!"
	icon_state = "mstrike"

/datum/status_effect/debuff/dazed/swipe
	id = "clinch & swipe"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/dazed/swipe
	effectedstats = list(STATKEY_CON = -4, STATKEY_STR = -1)
	duration = 1.5 SECONDS	//Should last BARELY ENOUGH for someone who's actively grappling and swiping you to get a constant refresh of the dedbuff, otherwise it's useless.
	status_type = STATUS_EFFECT_REFRESH

/atom/movable/screen/alert/status_effect/debuff/dazed/swipe
	name = "Clinched and Swiped!"
	desc = "Urgh! My face! My grip is weakened!"
	icon_state = "swiped"

/datum/status_effect/debuff/dazed/saigasplitter
	id = "saigasplitter"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/dazed/saigasplitter
	effectedstats = list(STATKEY_LCK = -3, STATKEY_INT = -3)
	duration = 15 SECONDS
	status_type = STATUS_EFFECT_REFRESH

/atom/movable/screen/alert/status_effect/debuff/dazed/saigasplitter
	name = "THROAT-CHECKED"
	desc = "THAT PIECE OF SHIT BARBARIAN! MY LUNGS ARE ON FIRE - I CAN'T THINK STRAIGHT."
	icon_state = "mstrike"

/datum/status_effect/debuff/staggered
	id = "staggered"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/staggered
	effectedstats = list(STATKEY_PER = -2, STATKEY_SPD = -2, STATKEY_CON = -2)
	duration = 10 SECONDS

/atom/movable/screen/alert/status_effect/debuff/staggered
	name = "Staggered"
	desc = "You've been smacked by something big. The force of impact has left you staggered."
	icon_state = "dazed"

/datum/status_effect/debuff/staggered/on_apply()
		. = ..()
		var/mob/living/carbon/C = owner
		C.add_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN, multiplicative_slowdown = 1.5)

/datum/status_effect/debuff/staggered/on_remove()
	. = ..()
	if(iscarbon(owner))
		var/mob/living/carbon/C = owner
		C.remove_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN)

/datum/status_effect/debuff/excomm
	id = "Excommunicated!"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/excomm
	effectedstats = list(STATKEY_LCK = -2, STATKEY_INT = -2, STATKEY_SPD = -1, STATKEY_WIL = -1, STATKEY_CON = -1)
	duration = -1

/atom/movable/screen/alert/status_effect/debuff/excomm
	name = "Excommunicated!"
	desc = "The Ten have forsaken me!"
	icon_state = "muscles"
	color ="#6d1313"

/datum/status_effect/debuff/apostasy
	id = "Apostasy!"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/apostasy
	effectedstats = list(STATKEY_LCK = -5, STATKEY_INT = -3, STATKEY_PER = -2, STATKEY_SPD = -2, STATKEY_WIL = -2, STATKEY_CON = -2)
	duration = -1
	var/resistant = FALSE
	var/original_devotion = 0
	var/original_prayer_effectiveness = 0
	var/original_passive_devotion_gain = 0
	var/original_passive_progression_gain = 0

/datum/status_effect/debuff/apostasy/on_creation(mob/living/new_owner, resistant = FALSE)
	src.resistant = resistant
	return ..()

/datum/status_effect/debuff/apostasy/on_apply()
	. = ..()
	if(!ishuman(owner))
		return FALSE
	var/mob/living/carbon/human/H = owner
	if(!H.devotion)
		return FALSE

	var/datum/devotion/D = H.devotion
	original_devotion = D.devotion
	original_prayer_effectiveness = D.prayer_effectiveness
	original_passive_devotion_gain = D.passive_devotion_gain
	original_passive_progression_gain = D.passive_progression_gain

	if(resistant)
		D.devotion = original_devotion * 0.5
		D.prayer_effectiveness = original_prayer_effectiveness * 0.5
		D.passive_devotion_gain = original_passive_devotion_gain * 0.5
		D.passive_progression_gain = original_passive_progression_gain * 0.5
	else
		D.devotion = 0
		D.prayer_effectiveness = 0
		D.passive_devotion_gain = 0
		D.passive_progression_gain = 0

	to_chat(H, span_boldnotice("I have been excommunicated. I am now unable to gain devotion."))
	return ..()

/datum/status_effect/debuff/apostasy/on_remove()
	. = ..()
	if(ishuman(owner))
		var/mob/living/carbon/human/H = owner
		if(H.devotion)
			var/datum/devotion/D = H.devotion
			D.devotion = original_devotion
			D.prayer_effectiveness = original_prayer_effectiveness
			D.passive_devotion_gain = original_passive_devotion_gain
			D.passive_progression_gain = original_passive_progression_gain

		to_chat(H, span_boldnotice("I have been welcomed back to the Church. I am now able to gain devotion again."))

/atom/movable/screen/alert/status_effect/debuff/apostasy
	name = "Apostasy!"
	desc = "Shame upon the member of clergy!"
	icon_state = "debuff"
	color ="#7a0606"

/datum/status_effect/debuff/hereticsermon
	id = "Heretic on sermon!"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/hereticsermon
	effectedstats = list(STATKEY_INT = -2, STATKEY_SPD = -2, STATKEY_LCK = -2)
	duration = 20 MINUTES

/atom/movable/screen/alert/status_effect/debuff/hereticsermon
	name = "Heretic on sermon!"
	desc = "I was on the sermon. My patron is not proud of me."
	icon_state = "debuff"
	color ="#af9f9f"

/datum/status_effect/debuff/necrandeathdoorwilloss
	id = "Necran Deathly calm!"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/necranwilloss
	effectedstats = list(STATKEY_WIL = -4)
	tick_interval = 5 SECONDS

/datum/status_effect/debuff/necrandeathdoorwilloss/on_apply()
	. = ..()
	owner.add_movespeed_modifier(MOVESPEED_ID_BULKY_DRAGGING, multiplicative_slowdown = PULL_PRONE_SLOWDOWN)
	ADD_TRAIT(owner, TRAIT_BLOODLOSS_IMMUNE, TRAIT_STATUS_EFFECT(id))
	ADD_TRAIT(owner, TRAIT_NOBREATH, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/debuff/necrandeathdoorwilloss/on_remove()
	. = ..()
	owner.remove_movespeed_modifier(MOVESPEED_ID_BULKY_DRAGGING)
	REMOVE_TRAIT(owner, TRAIT_BLOODLOSS_IMMUNE, TRAIT_STATUS_EFFECT(id))
	REMOVE_TRAIT(owner, TRAIT_NOBREATH, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/debuff/necrandeathdoorwilloss/process()
	.=..()
	owner.energy_add(-1)	//being in death's edge drains energy from people
	var/area/rogue/our_area = get_area(owner)
	if(isnull(our_area) || !(our_area.necra_area))
		owner.remove_status_effect(src)

/atom/movable/screen/alert/status_effect/debuff/necranwilloss
	name = "Necran Deathly calm!"
	desc = "I am on the edge of my lady's realm. My motivation slackens with such deathly tranquility."
	icon_state = "debuff"
	color ="#af9f9f"

/datum/status_effect/debuff/deathdoorwilloss
	id = "Deathly calm!"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/deathdoorwilloss
	effectedstats = list(STATKEY_WIL = -8)
	tick_interval = 5 SECONDS

/datum/status_effect/debuff/deathdoorwilloss/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_BLOODLOSS_IMMUNE, TRAIT_STATUS_EFFECT(id))
	ADD_TRAIT(owner, TRAIT_NOBREATH, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/debuff/deathdoorwilloss/on_remove()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_BLOODLOSS_IMMUNE, TRAIT_STATUS_EFFECT(id))
	REMOVE_TRAIT(owner, TRAIT_NOBREATH, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/debuff/deathdoorwilloss/process()
	.=..()
	owner.energy_add(-1)	//being in death's edge drains energy from people
	var/area/rogue/our_area = get_area(owner)
	if(isnull(our_area) || !(our_area.necra_area))
		owner.remove_status_effect(src)

/atom/movable/screen/alert/status_effect/debuff/deathdoorwilloss
	name = "Deathly calm!"
	desc = "I am on the edge of Death's realm. It is hard to feel motivated with such deathly tranquility."
	icon_state = "debuff"
	color ="#af9f9f"

/atom/movable/screen/alert/status_effect/emberwine
	name = "Aphrodesiac"
	desc = "The warmth is spreading through my body..."
	icon_state = "emberwine"

/datum/status_effect/debuff/emberwine
	id = "emberwine"
	effectedstats = list("strength" = -1, "willpower" = -2, "speed" = -2, "intelligence" = -3)
	duration = 1 MINUTES
	alert_type = /atom/movable/screen/alert/status_effect/emberwine

/* Kockout */
/datum/status_effect/debuff/knockout
	id = "knockout"
	effectedstats = null
	alert_type = null
	duration = 12 SECONDS
	var/time = 0

/datum/status_effect/debuff/knockout/tick()
	time += 1
	switch(time)
		if(3)
			if(prob(50)) //You don't always know...
				var/msg = pick("I feel sleepy...", "I feel relaxed.", "My eyes feel a little heavy.")
				to_chat(owner, span_warn(msg))

		if(5)
			if(prob(50))
				owner.Slowdown(20)
			else
				owner.Slowdown(10)
		if(8)
			if(iscarbon(owner))
				var/mob/living/carbon/C = owner
				var/msg = pick("yawn", "cough", "clearthroat")
				C.emote(msg, forced = TRUE)
		if(12)
			// it's possible that stacking effects delay this.
			// If we hit 12 regardless we end
			Destroy()

/datum/status_effect/debuff/knockout/on_remove()
	if(iscarbon(owner))
		var/mob/living/carbon/C = owner
		if(C.IsSleeping()) //No need to add more it's already pretty long.
			return ..()
		C.SetSleeping(20 SECONDS)
	..()

/atom/movable/screen/alert/status_effect/debuff/knockout
	name = "Drowsy"

/datum/status_effect/debuff/lost_naledi_mask
	id = "naledimask"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/naledimask
	effectedstats = list(STATKEY_WIL = -3, STATKEY_LCK = -3)

/atom/movable/screen/alert/status_effect/debuff/naledimask
	name = "Lost Mask"
	desc = "Djinns and daemons may claim me at any moment without the mask. It is not safe."
	icon_state = "muscles"

/datum/status_effect/debuff/lost_shaman_hood
	id = "shaman_hood"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/shamanhood
	effectedstats = list(STATKEY_WIL = -3, STATKEY_LCK = -3)

/atom/movable/screen/alert/status_effect/debuff/shamanhood
	name = "Lost Hood"
	desc = "The sacred hood is lost. I feel frail and sapped without it."

/datum/status_effect/debuff/lost_oath_ring
	id = "oath_ring"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/oath_ring
	effectedstats = list(STATKEY_PER = -2, STATKEY_INT = -2)

/atom/movable/screen/alert/status_effect/debuff/oath_ring
	name = "Lost Oathmark"
	desc = "The proof of my oath... it's gone!"

///////////////////////
/// CLIMBING STUFF ///
/////////////////////

/// OPEN SPACE TURF BASED CLIMBING, MOB DRAG-DROP TILE
/datum/status_effect/debuff/climbing_lfwb
	id = "climbing_lfwb"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/climbing_lfwb
	tick_interval = 10
	var/stamcost = 30
	var/stamcost_final = 30
	var/mob/living/carbon/human/climber

/datum/status_effect/debuff/climbing_lfwb/on_creation(mob/living/new_owner, new_stamcost)
	stamcost = new_stamcost
	return ..()

/datum/status_effect/debuff/climbing_lfwb/on_apply()
	. = ..()
	climber = owner
	climber.climbing = TRUE
	climber.put_in_hands(new /obj/item/clothing/wall_grab, TRUE, FALSE, TRUE) // gotta have new before /obj/... , otherwise its gonna die

/datum/status_effect/debuff/climbing_lfwb/tick() // do we wanna do this shit every single second? I guess we do boss
	. = ..()
	climber = owner
	if((istype(climber.backr, /obj/item/clothing/climbing_gear)) || (istype(climber.backl, /obj/item/clothing/climbing_gear)))
		stamcost_final = stamcost / 2
		climber.stamina_add(stamcost_final) // every tick interval this much stamina is deducted
	else
		stamcost_final = stamcost
		climber.stamina_add(stamcost_final) // every tick interval this much stamina is deducted
//	to_chat(climber, span_warningbig("[stamcost_final] REMOVED!")) // debug msg
	var/turf/tile_under_climber = climber.loc
	var/list/random_shit_under_climber = list()
	for(var/obj/structure/flora/newbranch/branch in climber.loc)
		random_shit_under_climber += branch
	for(var/obj/machinery/light/rogue/chand/chandelier in climber.loc)
		random_shit_under_climber += chandelier
	for(var/obj/structure/kybraxor/fucking_hatch in climber.loc)
		random_shit_under_climber += fucking_hatch
	if(!istype(tile_under_climber, /turf/open/transparent/openspace))// if we aren't on open space turf, remove debuff (aka our feet are on solid shi or water)
		climber.remove_status_effect(/datum/status_effect/debuff/climbing_lfwb)
	if(random_shit_under_climber.len) // branches dont remove open space turf, so we have to check for it separately
		climber.remove_status_effect(/datum/status_effect/debuff/climbing_lfwb)
	else if(climber.stamina >= climber.max_stamina) // if we run out of green bar stamina, we fall
		to_chat(climber, span_dead("I can't hold onto the ledge for any longer!"))
		climber.remove_status_effect(/datum/status_effect/debuff/climbing_lfwb)
		tile_under_climber.zFall(climber)


/datum/status_effect/debuff/climbing_lfwb/on_remove()
	. = ..()
	climber = owner
	climber.climbing = FALSE
	climber.reset_offsets("wall_press")
	if(climber.is_holding_item_of_type(/obj/item/clothing/wall_grab)) // the slop slops itself holy shit
		for(var/obj/item/clothing/wall_grab/I in climber.held_items)
			if(istype(I, /obj/item/clothing/wall_grab))
				qdel(I)
				return

/atom/movable/screen/alert/status_effect/debuff/climbing_lfwb
	name = "Climbing..."
	desc = "Guess what, you are climbing, buddy."
	icon_state = "muscles"

/datum/status_effect/debuff/mesmerised
	id = "mesmerised"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/mesmerised
	effectedstats = list(STATKEY_STR = -2, STATKEY_LCK = -2, STATKEY_PER = -2, STATKEY_SPD = -2)
	duration = 30 SECONDS

/atom/movable/screen/alert/status_effect/debuff/mesmerised
	name = "Mesmerised"
	desc = span_warning("Their beauty is otherworldly..")
	icon_state = "acid"

/////////////////////////
///HARPY FLIGHT STUFF///
///////////////////////

/datum/status_effect/debuff/harpy_flight
	id = "harpy_flight"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/harpy_flight
	/// The shadow that shows up on the turf the harpy is over
	var/obj/effect/flyer_shadow/shadow
	/// Stores a ref to the owner, basically just a lazy way to type cast
	var/mob/living/carbon/human/harpy
	/// The poor victim that a harpy decides to grab with their talons
	var/mob/living/carbon/human/passenger
	/// How much stamina is drained per tick. Baseline number, affected by new_stamcost and if you are grabbing with talons
	var/stamcost = 9
	/// Buckled mob if someone decides to mount the flying harpy
	var/datum/weakref/buckled_mob
	/// How much armor the harpy is wearing when they began flight. Anything above ARMOR_CLASS_NONE is only temporary flight
	var/armor_class

/datum/status_effect/debuff/harpy_flight/on_creation(mob/living/new_owner, new_stamcost, armor_class)
	stamcost = new_stamcost
	src.armor_class = armor_class
	if(armor_class > ARMOR_CLASS_NONE)
		duration = 30 SECONDS - (10 SECONDS * (armor_class - 1)) // 30s in light, 20s in med, 10s in heavy
	return ..()

/datum/status_effect/debuff/harpy_flight/on_apply()
	. = ..()
	harpy = owner
	var/obj/item/organ/wings/harpy/harpy_wings = harpy.getorganslot(ORGAN_SLOT_WINGS)
	if(!harpy_wings)
		return FALSE // How the fuck are you flying with no wings

	animate(harpy, pixel_y = harpy.pixel_y + 3, time = 6, loop = -1) // thank you shadowdeath6
	animate(pixel_y = harpy.pixel_y - 3, time = 6) // thank you oog
	harpy.drop_all_held_items()
	for(var/obj/item/rogueweapon/huntingknife/idagger/harpy_talons/talons in harpy_wings.nullspace_items)
		var/talons_final = talons
		harpy.put_in_hands(talons_final, TRUE, FALSE, TRUE)
		break
	harpy.movement_type |= FLYING
	harpy.dna.species.speedmod += 0.3
	harpy.remove_movespeed_modifier(MOVESPEED_ID_LIVING_TURF_SPEEDMOD) // If they are slowed down (like being in water) remove it
	harpy.add_movespeed_modifier(MOVESPEED_ID_SPECIES, TRUE, 100, override=TRUE, multiplicative_slowdown = harpy.dna.species.speedmod)
	harpy.apply_status_effect(/datum/status_effect/debuff/flight_sound_loop)
	ADD_TRAIT(harpy, TRAIT_SPELLCOCKBLOCK, TRAIT_STATUS_EFFECT(id))
	harpy.flying = TRUE
	init_signals()
	if(!length(harpy.buckled_mobs))
		return
	var/mob/buckled_rider = harpy.buckled_mobs[1]
	buckled_mob = WEAKREF(buckled_rider)
	buckled_rider.movement_type |= FLYING

/datum/status_effect/debuff/harpy_flight/tick()
	. = ..()
	harpy = owner
	var/stamcost_final = stamcost
	if(harpy.pulling)
		stamcost_final = stamcost * 2
	harpy.stamina_add(stamcost_final)
//	to_chat(harpy, span_warningbig("[stamcost_final] REMOVED!")) // debug msg
	if(harpy.pulledby)
		passenger = harpy.pulling
		if(harpy.pulledby != passenger)
			to_chat(harpy, span_bloody("I can't fly while someone's grabbing me like this, AGHH!!"))
			harpy.remove_status_effect(/datum/status_effect/debuff/harpy_flight)
	if(harpy.buckled)
		to_chat(harpy, span_bloody("Ha-ha, time to rest my wings!"))
		harpy.remove_status_effect(/datum/status_effect/debuff/harpy_flight)
	if(harpy.mind)
		harpy.mind.add_sleep_experience(/datum/skill/misc/athletics, (harpy.STAINT*0.03), FALSE)
	if(!(harpy.mobility_flags & MOBILITY_STAND))
		to_chat(harpy, span_bloody("I can't flap my wings while imbalanced like this! AGHH!!"))
		harpy.remove_status_effect(/datum/status_effect/debuff/harpy_flight)
	if(harpy.stamina >= harpy.max_stamina)
		to_chat(harpy, span_bloody("I can't flap my wings for much more! AGHH!!"))
		harpy.remove_status_effect(/datum/status_effect/debuff/harpy_flight)

/datum/status_effect/debuff/harpy_flight/on_remove()
	. = ..()
	harpy = owner
	if(harpy.pulling)
		harpy.stop_pulling()
	harpy.remove_status_effect(/datum/status_effect/debuff/flight_sound_loop)
	harpy.dna.species.speedmod -= 0.3
	harpy.remove_movespeed_modifier(MOVESPEED_ID_SPECIES, TRUE)
	var/turf/tile_under_harpy = harpy.loc
	harpy.movement_type &= ~FLYING
	tile_under_harpy.zFall(harpy)
	remove_signals()
	animate(harpy)
	REMOVE_TRAIT(harpy, TRAIT_SPELLCOCKBLOCK, TRAIT_STATUS_EFFECT(id))
	harpy.flying = FALSE
	if(harpy.is_holding_item_of_type(/obj/item/rogueweapon/huntingknife/idagger/harpy_talons))
		for(var/obj/item/rogueweapon/huntingknife/idagger/harpy_talons/talons in harpy.held_items)
			harpy.dropItemToGround(talons, TRUE)
			return
	var/mob/buckled_rider = buckled_mob?.resolve()
	if(!isnull(buckled_rider))
		buckled_rider.movement_type &= ~FLYING
	buckled_mob = null

/atom/movable/screen/alert/status_effect/debuff/harpy_flight
	name = "Flying..."
	desc = "Tehee!!"
	icon_state = "muscles"

/obj/effect/flyer_shadow
	name = "humanoid shadow"
	desc = "A shadow cast from something flying above."
	icon = 'icons/effects/effects.dmi'
	icon_state = "shadow"
	anchored = TRUE
	layer = BELOW_MOB_LAYER
	alpha = 130
	pixel_y = -5
	var/datum/weakref/flying_ref

/obj/effect/flyer_shadow/Initialize(mapload, flying_mob)
	. = ..()
	if(flying_mob)
		flying_ref = WEAKREF(flying_mob)
	transform = matrix() * 0.8 // Make the shadow slightly smaller

/obj/effect/flyer_shadow/Destroy()
	flying_ref = null
	return ..()

/datum/status_effect/debuff/harpy_flight/proc/init_signals()
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(check_movement))
	RegisterSignal(owner, COMSIG_LIVING_UPDATE_TURF_MOVESPEED, PROC_REF(on_turf_movespeed_update))
	RegisterSignal(owner, COMSIG_MOVABLE_BUCKLE, PROC_REF(harpy_mob_buckled))
	RegisterSignal(owner, COMSIG_MOVABLE_UNBUCKLE, PROC_REF(harpy_mob_unbuckle))

/datum/status_effect/debuff/harpy_flight/proc/check_movement(datum/source) // rewritten by @tmyqlfpir
	SIGNAL_HANDLER

	var/turf/cur_turf = get_turf(owner)
	if(!cur_turf)
		return
	if(!shadow)
		shadow = new /obj/effect/flyer_shadow(cur_turf, owner)
	while(isopenspace(cur_turf))
		var/turf/temp_turf = GET_TURF_BELOW(cur_turf)
		if(!temp_turf || isclosedturf(temp_turf))
			break
		cur_turf = temp_turf
	shadow.forceMove(cur_turf)

/datum/status_effect/debuff/harpy_flight/proc/on_turf_movespeed_update()
	SIGNAL_HANDLER
	return TURF_MOVESPEED_BLOCKED // Flying harpies do not get slowed down from turfs

/// Updates flight when a mob is buckled as a harpy is already in flight
/datum/status_effect/debuff/harpy_flight/proc/harpy_mob_buckled(datum/source, mob/living/M, force = FALSE)
	SIGNAL_HANDLER
	if(isnull(M))
		return
	buckled_mob = WEAKREF(M)
	M.movement_type |= FLYING

/// Updates flight when a mob is unbuckled as a harpy is already in flight
/datum/status_effect/debuff/harpy_flight/proc/harpy_mob_unbuckle(datum/source, mob/living/M, force = FALSE)
	SIGNAL_HANDLER
	var/mob/living/unbuckling_mob = buckled_mob.resolve()
	if(!unbuckling_mob && isnull(M))
		buckled_mob = null
		return
	unbuckling_mob.movement_type &= ~FLYING
	var/turf/tile_under_rider = get_turf(unbuckling_mob)
	tile_under_rider.zFall(unbuckling_mob)
	buckled_mob = null

/datum/status_effect/debuff/harpy_flight/proc/remove_signals()
	UnregisterSignal(owner, list(
		COMSIG_MOVABLE_MOVED,
		COMSIG_LIVING_UPDATE_TURF_MOVESPEED,
		COMSIG_MOVABLE_BUCKLE,
		COMSIG_MOVABLE_UNBUCKLE,
	))
	QDEL_NULL(shadow)

/datum/status_effect/debuff/harpy_passenger
	id = "harpy_passenger"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/harpy_passenger
	tick_interval = 5
	var/mob/living/carbon/human/passenger
	var/mob/living/carbon/human/harpy

/datum/status_effect/debuff/harpy_passenger/on_apply()
	. = ..()
	passenger = owner
	animate(passenger, pixel_y = passenger.pixel_y + 3, time = 6, loop = -1) // thank you shadowdeath6
	animate(pixel_y = passenger.pixel_y - 3, time = 6) // thank you oog
	passenger.movement_type |= FLYING
	passenger.drop_all_held_items() // think fast chucklenuts
	passenger.put_in_hands(new /obj/item/harpy_leg, TRUE, FALSE, TRUE) // will have to make it so ppl can't dismount themselves

/datum/status_effect/debuff/harpy_passenger/tick()
	. = ..()
	passenger = owner
	if(!passenger.pulledby)
		passenger.remove_status_effect(/datum/status_effect/debuff/harpy_passenger)

/datum/status_effect/debuff/harpy_passenger/on_remove()
	. = ..()
	passenger = owner
	animate(passenger)
	if(passenger.is_holding_item_of_type(/obj/item/harpy_leg))
		for(var/obj/item/harpy_leg/I in passenger.held_items)
			if(istype(I, /obj/item/harpy_leg))
				qdel(I)
	if(passenger.pulledby)
		harpy = passenger.pulledby
		harpy.stop_pulling()
	var/turf/tile_under_passenger = passenger.loc
	passenger.movement_type &= ~FLYING
	tile_under_passenger.zFall(passenger)

/atom/movable/screen/alert/status_effect/debuff/harpy_passenger
	name = "Being carried..."
	desc = "ARGHHHH GET ME DOWN!!"
	icon_state = "muscles"

//////////////////////////////////////
///FLIGHT SOUND LOOP STATUS EFFECT///
////////////////////////////////////

///I MEAN it's the easiest fucking way to do so in my mind LOL
/datum/status_effect/debuff/flight_sound_loop
	id = "flight_sound_loop"
	tick_interval = 16
	alert_type = null
	var/list/wing_flap_sound = list(
		'sound/foley/footsteps/flight_sounds/wingflap1.ogg',
		'sound/foley/footsteps/flight_sounds/wingflap2.ogg',
		'sound/foley/footsteps/flight_sounds/wingflap3.ogg',
		'sound/foley/footsteps/flight_sounds/wingflap4.ogg',
		'sound/foley/footsteps/flight_sounds/wingflap5.ogg',
		'sound/foley/footsteps/flight_sounds/wingflap6.ogg',
	)

/datum/status_effect/debuff/flight_sound_loop/tick()
	. = ..()
	var/mob/living/carbon/human/harpy = owner
	playsound(harpy, pick(wing_flap_sound), 100)

/////////////////////////////
///HARPY FLIGHT STUFF END///
///////////////////////////

/datum/status_effect/debuff/specialcd
	id = "specialcd"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/specialcd
	duration = 30 SECONDS
	status_type = STATUS_EFFECT_UNIQUE

/datum/status_effect/debuff/specialcd/on_creation(mob/living/new_owner, new_dur)
	if(new_dur)
		duration = new_dur
	return ..()

/atom/movable/screen/alert/status_effect/debuff/specialcd
	name = "Special Manouevre Cooldown"
	desc = "I used it. I must wait."
	icon_state = "debuff"

/datum/status_effect/debuff/liver_failure
	id = "liver_failure"
	alert_type = null
	tick_interval = -1
	status_type = STATUS_EFFECT_UNIQUE

/datum/status_effect/debuff/liver_failure/on_apply()
	if(!iscarbon(owner))
		return FALSE

	RegisterSignal(owner, COMSIG_LIVING_LIFE, PROC_REF(on_life))
	return ..()

/datum/status_effect/debuff/liver_failure/on_remove()
	UnregisterSignal(owner, COMSIG_LIVING_LIFE)
	return ..()

/datum/status_effect/debuff/liver_failure/proc/on_life(mob/living/carbon/carbon, seconds, times_fired)
	SIGNAL_HANDLER

	INVOKE_ASYNC(carbon, TYPE_PROC_REF(/mob/living/carbon, liver_failure))

/datum/status_effect/debuff/vampbite
	id = "Vampire Bite"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/vampbite
	duration = 30 SECONDS

/datum/status_effect/debuff/vampbite/on_apply()
	. = ..()
	ADD_TRAIT(owner, TRAIT_DRUQK, TRAIT_STATUS_EFFECT(id))
	owner.add_stress(/datum/stressevent/high)
	to_chat(owner, span_love("Momentarily, you feel a sharp pain but it quickly shifts into a pleasant feeling washing over you..."))
	owner.overlay_fullscreen("vampirebite", /atom/movable/screen/fullscreen/weedsm)
	if(owner?.client)
		if(owner.client.screen && owner.client.screen.len)
			var/atom/movable/screen/plane_master/game_world/PM = locate(/atom/movable/screen/plane_master/game_world) in owner.client.screen
			PM.backdrop(owner)
			PM = locate(/atom/movable/screen/plane_master/game_world_fov_hidden) in owner.client.screen
			PM.backdrop(owner)
			PM = locate(/atom/movable/screen/plane_master/game_world_above) in owner.client.screen
			PM.backdrop(owner)

/datum/status_effect/debuff/vampbite/on_remove()
	. = ..()
	REMOVE_TRAIT(owner, TRAIT_DRUQK, TRAIT_STATUS_EFFECT(id))
	owner.remove_stress(/datum/stressevent/high)
	owner.clear_fullscreen("vampirebite")
	owner.visible_message("[owner]'s eyes appear to return to normal.")
	if(owner?.client)
		if(owner.client.screen && owner.client.screen.len)
			var/atom/movable/screen/plane_master/game_world/PM = locate(/atom/movable/screen/plane_master/game_world) in owner.client.screen
			PM.backdrop(owner)
			PM = locate(/atom/movable/screen/plane_master/game_world_fov_hidden) in owner.client.screen
			PM.backdrop(owner)
			PM = locate(/atom/movable/screen/plane_master/game_world_above) in owner.client.screen
			PM.backdrop(owner)

/atom/movable/screen/alert/status_effect/debuff/vampbite
	name = "Vampire biten"
	desc = "You are feeling something... Interesting.."
	icon_state = "acid"

/datum/status_effect/debuff/hobbled
	id = "hobbled"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/hobbled
	effectedstats = list(STATKEY_SPD = -2)
	duration = 8 SECONDS

/atom/movable/screen/alert/status_effect/debuff/hobbled
	name = "Hobbled"
	desc = "You've been struck in the leg! The force has left you staggered!"
	icon_state = "dazed"

/datum/status_effect/debuff/hobbled/on_apply()
		. = ..()
		var/mob/living/carbon/C = owner
		C.add_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN, multiplicative_slowdown = 1.5)

/datum/status_effect/debuff/hobbled/on_remove()
	. = ..()
	if(iscarbon(owner))
		var/mob/living/carbon/C = owner
		C.remove_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN)

/datum/status_effect/debuff/freezing
	id = "freezing"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/freezing
	effectedstats = list(STATKEY_CON = -1)
	duration = 100

/atom/movable/screen/alert/status_effect/debuff/freezing
	name = "Freezing"
	desc = "It's so cold!"
	icon_state = "chilled"

/datum/status_effect/debuff/brittle
	id = "brittle cold"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/brittle
	duration = 10 SECONDS

/datum/status_effect/debuff/brittle/on_apply()
	. = ..()
	var/mob/living/carbon/C = owner
	to_chat(C, span_warning("My joints stiffen as the cold hardens my frame."))
	ADD_TRAIT(C, TRAIT_CRITICAL_WEAKNESS, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/debuff/brittle/on_remove()
	. = ..()
	var/mob/living/carbon/C = owner
	to_chat(C, span_notice("My frame loosens as warmth returns."))
	REMOVE_TRAIT(C, TRAIT_CRITICAL_WEAKNESS, TRAIT_STATUS_EFFECT(id))

/atom/movable/screen/alert/status_effect/debuff/brittle
	name = "brittle cold"
	desc = "My frame is so cold it's brittle!"
	icon_state = "chilled"

/datum/status_effect/debuff/overheat
	id = "overheating"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/overheat
	duration = 10 SECONDS
	effectedstats = list(STATKEY_SPD = 2, STATKEY_WIL = -4)

/datum/status_effect/debuff/overheat/on_apply()
	. = ..()
	var/mob/living/carbon/C = owner
	to_chat(C, span_userdanger("My core temperature rises, overheating my frame."))

/datum/status_effect/debuff/overheat/on_remove()
	. = ..()
	var/mob/living/carbon/C = owner
	to_chat(C, span_userdanger("My core temperature returns to normal."))

/atom/movable/screen/alert/status_effect/debuff/overheat
	name = "overheating"
	desc = "My frame is overheating!"
	icon_state = "fire"

/datum/status_effect/debuff/kiss_ecstasy
	id = "kiss_ecstasy"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/kiss_ecstasy
	effectedstats = list(STATKEY_CON = -2, STATKEY_WIL = -2)
	duration = 30 SECONDS

/atom/movable/screen/alert/status_effect/debuff/kiss_ecstasy
	name = "The Kiss"
	desc = "A terrible sweetness floods my senses."
	icon_state = "vampirebite"

/datum/status_effect/debuff/enchantmenttriggered
	id = "enchantmenttriggered"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/enchantmenttriggered
	duration = -1 // set explicitly when applied, see below

/datum/status_effect/debuff/enchantmenttriggered/on_creation(mob/living/new_owner, new_dur)
	if(new_dur)
		duration = new_dur
	return ..()

/atom/movable/screen/alert/status_effect/debuff/enchantmenttriggered
	name = "Enchantment Dormant"
	desc = "The Enchantments you wear have activated and are temporarily Dormant!"
	icon_state = "dazed"

/datum/status_effect/debuff/slip_recovery
	id = "slip_recovery"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/slip_recovery
	duration = 30 SECONDS // Lower than the CD

/atom/movable/screen/alert/status_effect/debuff/slip_recovery
	name = "Winded"
	desc = "I am too winded to slip between spaces again!"
	icon_state = "debuff"

/// RITUOS DEBUFFS

/datum/status_effect/debuff/weapon_binded
	id = "wep_bind_debuff"
	duration = 5 SECONDS
	status_type = STATUS_EFFECT_REFRESH
	alert_type = /atom/movable/screen/alert/status_effect/debuff/weapon_bind_debuff

/datum/status_effect/debuff/weapon_binded/on_apply()
	. = ..()
	owner.stamina_add(10)


/datum/status_effect/debuff/sun_blinded
	id = "sun_blinded"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/sun_blinded
	effectedstats = list(STATKEY_PER = -5)

/atom/movable/screen/alert/status_effect/debuff/sun_blinded
	name = "Sun Blinded"
	desc = "The light smites my eyes!"
	icon_state = "debuff"

/datum/status_effect/debuff/sun_blinded/on_apply()
	. = ..()
	owner.overlay_fullscreen("sunlight", /atom/movable/screen/fullscreen/dustoverlay_light)
	owner.update_fov_angles()

/datum/status_effect/debuff/sun_blinded/on_remove()
	. = ..()
	owner.clear_fullscreen("sunlight")
	owner.update_fov_angles()

/atom/movable/screen/alert/status_effect/debuff/weapon_bind_debuff
	name = "Weapon Binded"
	desc = "Our weapons binded! That conniving sod knew right where I was aiming! I can't benefit from a weapon bind!"
	icon = 'icons/mob/combat_debuffs.dmi'
	icon_state = "weapon_bind_debuff"


/datum/status_effect/debuff/parasitized
	id = "parasitized"
	status_type = STATUS_EFFECT_UNIQUE
	alert_type = /atom/movable/screen/alert/status_effect/debuff/parasitized
	tick_interval = 2 SECONDS
	effectedstats = list(STATKEY_SPD = 0)
	var/obj/item/organ/belly/egg_belly

/datum/status_effect/debuff/parasitized/tick()
	var/mob/living/carbon/human/H = owner
	var/obj/item/organ/eggs/eggs = H.getorganslot(ORGAN_SLOT_EGGS)
	if(egg_belly && (!eggs || eggs.quantity < 10))
		egg_belly.Remove(H)
		qdel(egg_belly)
		egg_belly = null
		H.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
	if(!eggs)
		qdel(src)
		return
	H.adjust_nutrition(-0.05)
	var/new_speed = -min(round(eggs.quantity / 2), 5)
	H.change_stat(STATKEY_SPD, new_speed - effectedstats[STATKEY_SPD])
	effectedstats[STATKEY_SPD] = new_speed
	if(eggs.quantity >= 10 && !H.getorganslot(ORGAN_SLOT_BELLY))
		egg_belly = new()
		egg_belly.Insert(H)
		egg_belly.build_colors_for_accessory(null)
		H.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
	if(eggs.quantity >= 10 && H.wear_shirt)
		var/obj/item/clothing/shirt = H.wear_shirt
		if(H.dropItemToGround(shirt))
			to_chat(H, span_userdanger("So many eggs... I feel my stomach swell. My shirt rips!")) // fun !
			shirt.obj_break()

/datum/status_effect/egg_gestation
	id = "egg_gestation"
	status_type = STATUS_EFFECT_MULTIPLE
	alert_type = null

/datum/status_effect/egg_gestation/on_creation(mob/living/new_owner)
	duration = rand(10, 20) MINUTES
	return ..()

/datum/status_effect/egg_gestation/on_remove()
	. = ..()
	var/mob/living/carbon/human/H = owner
	if(!H || H.stat == DEAD)
		return
	var/obj/item/organ/eggs/eggs = H.getorganslot(ORGAN_SLOT_EGGS)
	if(eggs)
		eggs.quantity++
	else
		eggs = new /obj/item/organ/eggs()
		eggs.Insert(H)
	eggs.color = "#[H.voice_color]"
	eggs.name = "[H.dna.species.name] eggs"
	H.apply_status_effect(/datum/status_effect/debuff/parasitized)
	to_chat(H, span_love("I feel bloated. Something is inside my stomach..."))

/atom/movable/screen/alert/status_effect/debuff/parasitized
	name = "Parasitized"
	desc = "Something is growing inside you! Click to push it out."
	icon_state = "muscles"
	alert_group = ALERT_DEBUFF

/atom/movable/screen/alert/status_effect/debuff/parasitized/handle_click(location, control, params)
	var/mob/living/carbon/human/H = usr
	var/paramslist = params2list(params)
	if(paramslist["shift"] && paramslist["left"])
		examine_ui(H)
		return FALSE
	var/obj/item/organ/eggs/eggs = H.getorganslot(ORGAN_SLOT_EGGS)
	if(!eggs)
		return
	to_chat(H, span_warning("I clench and push the eggs out of me..."))
	if(!do_after(H, 5 SECONDS) || eggs.owner != H)
		return
	var/pushed = min(max(3, round(ceil(eggs.quantity * 0.25))), eggs.quantity) // in case someone's got a LOTTA eggs
	eggs.quantity -= pushed
	to_chat(H, span_warning("I squeeze out [pushed] egg\s!"))
	playsound(H, 'sound/magic/slimesquish.ogg', 50, TRUE, -1)
	var/obj/item/organ/eggs/dropped = new(get_turf(H))
	dropped.quantity = pushed
	dropped.color = eggs.color
	dropped.name = eggs.name
	if(eggs.quantity <= 0)
		eggs.Remove(H)
		qdel(eggs)

// Swallowed glass. Shards stack, and the only way out is coughing them up in blood.
/datum/status_effect/debuff/glass_gut
	id = "glass_gut"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/glass_gut
	duration = 3 MINUTES
	tick_interval = 10 SECONDS
	var/shards = 1

/atom/movable/screen/alert/status_effect/debuff/glass_gut
	name = "Glass Gut"
	desc = "I ate glass. It is still in there, cutting its way through."
	icon_state = "bleed1"

/datum/status_effect/debuff/glass_gut/refresh()
	. = ..()
	shards = min(shards + 1, 5)
	to_chat(owner, span_userdanger("Another shard joins the others. My gut screams."))

/datum/status_effect/debuff/glass_gut/tick(wait, delta_time)
	if(!iscarbon(owner) || owner.stat == DEAD)
		return
	var/mob/living/carbon/victim = owner
	victim.apply_damage(3 * shards, BRUTE, BODY_ZONE_CHEST)
	victim.bleed(5 * shards)
	if(prob(35))
		victim.vomit(0, TRUE)
		// Sometimes a shard comes up with the blood
		if(prob(30))
			shards--
			to_chat(victim, span_notice("Something sharp comes up with the blood. One less, at least."))
			if(shards <= 0)
				victim.remove_status_effect(/datum/status_effect/debuff/glass_gut)
		return
	to_chat(victim, span_danger(pick("Something tears inside my gut.", \
		"I feel every shard as it moves.", \
		"My stomach is full of knives.", \
		"Each breath sends glass deeper into me.")))
	victim.emote(pick("painmoan", "groan", "cough"))
