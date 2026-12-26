/datum/antagonist/bog_goblin
	name = "Bog Goblin"
	roundend_category = "bog goblins"
	antagpanel_category = "Bog Goblin"
	job_rank = "Bog Goblin"
	rogue_enabled = TRUE

	confess_lines = list(
		"THE MIRE SHALL BE YOUR GRAVE!",
		"THE BOG HUNGERS!",
		"GLORY TO GRAGGAR!",
	)

/datum/antagonist/bog_goblin/examine_friendorfoe(datum/antagonist/examined_datum, mob/examiner, mob/examined)
	if(istype(examined_datum, /datum/antagonist/bog_goblin) || istype(examined_datum, /datum/antagonist/bog_skeleton))
		return span_boldnotice("Another creature of the mire. My ally.")

/datum/antagonist/bog_goblin/on_gain()
	owner.special_role = "Bog Goblin"
	. = ..()
	finalize_goblin()

/datum/antagonist/bog_goblin/proc/finalize_goblin()
	var/mob/living/carbon/human/H = owner.current
	if(!istype(H))
		return

	H.set_patron(/datum/patron/inhumen/graggar)

	H.faction = list("orcs", "undead", "wolfs", "spiders", "trolls", "crabs", "bears", "boars", "rats", "beetles", "ifrit", "mimic", "zombie")

	H.remove_all_languages()
	H.grant_language(/datum/language/orcish)

	var/datum/language_holder/language_holder = H.get_language_holder()
	language_holder.selected_default_language = /datum/language/orcish
	H.mind.AddSpell(new /datum/action/cooldown/spell/bog_fury)
	H.AddElement(/datum/element/bog_death)

	to_chat(H, span_alertsyndie("I am a BOG GOBLIN!"))

