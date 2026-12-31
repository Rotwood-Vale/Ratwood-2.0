/datum/antagonist/bog_skeleton
	parent_type = /datum/antagonist/skeleton
	name = "Bog Skeleton"
	roundend_category = "bog skeletons"
	antagpanel_category = "Bog Skeleton"
	job_rank = "Bog Skeleton"
	rogue_enabled = TRUE

	confess_lines = list(
		"DEATH AWAITS!",
		"THE MIRE SHALL CLAIM YOU!",
		"GLORY TO ZIZO!",
	)

/datum/antagonist/bog_skeleton/examine_friendorfoe(datum/antagonist/examined_datum, mob/examiner, mob/examined)
	if(istype(examined_datum, /datum/antagonist/bog_goblin) || istype(examined_datum, /datum/antagonist/bog_skeleton))
		return span_boldnotice("Another creature of the mire. My ally.")
	return ..()

/datum/antagonist/bog_skeleton/on_gain()
	owner.special_role = "Bog Skeleton"
	. = ..()
	finalize_skeleton()

/datum/antagonist/bog_skeleton/proc/finalize_skeleton()
	var/mob/living/carbon/human/H = owner.current
	if(!istype(H))
		return

	H.set_patron(/datum/patron/inhumen/zizo)

	H.faction = list("orcs", "undead", "wolfs", "spiders", "trolls", "crabs", "bears", "boars", "rats", "beetles", "ifrit", "mimic", "zombie")

	H.remove_all_languages()
	H.grant_language(/datum/language/otavan)
	H.grant_language(/datum/language/undead)

	var/datum/language_holder/language_holder = H.get_language_holder()
	language_holder.selected_default_language = /datum/language/undead

	H.mind.AddSpell(new /datum/action/cooldown/spell/bog_fury)
	H.AddElement(/datum/element/bog_death)

	to_chat(H, span_alertsyndie("I am a BOG SKELETON!"))
