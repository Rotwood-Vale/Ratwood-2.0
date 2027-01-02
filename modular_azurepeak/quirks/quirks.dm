// Quirks are mostly for flavor or provide very little (or focused on roleplay) benefits.
// At best they should be very minor conveniences as a reward for leaning into vices.
// The baseline point_cost is one.
// The bronze limbs are the exception to the above, and are priced to match.

/datum/quirk/acquiredtastes
	name = "Acquired Tastes"
	desc = "Despite my unorthodox tastes, I'm always prepared to handle a guest with the toys I keep stashed."
	custom_text = "This quirk adds a bag containing various sexual instruments including a small vial of emberwine to your stash."
	added_stashed_items = list("Bag of Fetish Gear" = /obj/item/storage/roguebag/fetish)

/datum/quirk/annoyingface
	name = "Annoying Face"
	desc = "I am cursed with an odd voice and appearance."
	point_cost = 0
	added_traits = list(TRAIT_COMICSANS)

/datum/quirk/bronzearm_r
	name = "Bronze Arm (R)"
	desc = "Through connections or wealth, my right arm has been replaced by one of bronze and gears."
	custom_text = "Replaces your right arm with a bronze prosthetic. It feels no pain and cannot bleed, but it does not heal on its own, can jam, and can be twisted off if unarmored. Anyone can repair it with a hammer, slowly without Engineering. Incompatible with the Wood Arm (R) vice."
	warning_text = "This quirk costs nothing and does not apply to constructs, dolls, oozes or risen skeletons!"
	point_cost = 3
	fitted_prosthetics = list(/obj/item/bodypart/r_arm/prosthetic/bronzeright/fitted)
	incompatible_vices = list(/datum/charflaw/limbloss/arm_r)
	incompatible_virtues = list(/datum/virtue/utility/bronzegolem)

/datum/quirk/bronzearm_l
	name = "Bronze Arm (L)"
	desc = "Through connections or wealth, my left arm has been replaced by one of bronze and gears."
	custom_text = "Replaces your left arm with a bronze prosthetic. It feels no pain and cannot bleed, but it does not heal on its own, can jam, and can be twisted off if unarmored. Anyone can repair it with a hammer, slowly without Engineering. Incompatible with the Wood Arm (L) vice."
	warning_text = "This quirk costs nothing and does not apply to constructs, dolls, oozes or risen skeletons!"
	point_cost = 3
	fitted_prosthetics = list(/obj/item/bodypart/l_arm/prosthetic/bronzeleft/fitted)
	incompatible_vices = list(/datum/charflaw/limbloss/arm_l)
	incompatible_virtues = list(/datum/virtue/utility/bronzegolem)

/datum/quirk/bronzeleg_r
	name = "Bronze Leg (R)"
	desc = "Through connections or wealth, my right leg has been replaced by one of bronze and gears."
	custom_text = "Replaces your right leg with a bronze prosthetic. It feels no pain and cannot bleed, but it does not heal on its own, can jam, and can be twisted off if unarmored. Anyone can repair it with a hammer, slowly without Engineering. Incompatible with the Wood Leg (R) vice."
	warning_text = "This quirk costs nothing and does not apply to constructs, dolls, oozes, risen skeletons, harpies, or bodies with a tail in place of legs!"
	point_cost = 2
	fitted_prosthetics = list(/obj/item/bodypart/r_leg/prosthetic/bronzeright/fitted)
	incompatible_vices = list(/datum/charflaw/limbloss/leg_r)
	incompatible_virtues = list(/datum/virtue/utility/bronzegolem)

/datum/quirk/bronzeleg_l
	name = "Bronze Leg (L)"
	desc = "Through connections or wealth, my left leg has been replaced by one of bronze and gears."
	custom_text = "Replaces your left leg with a bronze prosthetic. It feels no pain and cannot bleed, but it does not heal on its own, can jam, and can be twisted off if unarmored. Anyone can repair it with a hammer, slowly without Engineering. Incompatible with the Wood Leg (L) vice."
	warning_text = "This quirk costs nothing and does not apply to constructs, dolls, oozes, risen skeletons, harpies, or bodies with a tail in place of legs!"
	point_cost = 2
	fitted_prosthetics = list(/obj/item/bodypart/l_leg/prosthetic/bronzeleft/fitted)
	incompatible_vices = list(/datum/charflaw/limbloss/leg_l)
	incompatible_virtues = list(/datum/virtue/utility/bronzegolem)

/datum/quirk/deadnose
	name = "Dead Nose"
	desc = "My nose is numb to the smell of decay."
	added_traits = list(TRAIT_NOSTINK)
	incompatible_traits = list(TRAIT_NOSTINK)

/datum/quirk/disgracednoble
	name = "Disgraced Noble"
	desc = "I was a scion of a noble house... long ago. Now I am a commoner, and my family name is a source of shame."
	added_traits = list(TRAIT_DISGRACED_NOBLE)
	incompatible_traits = list(TRAIT_NOBLE)

/datum/quirk/dwarvenchef
	name = "Dwarven Chef"
	desc = "A dwarf once showed me the trick to cutting a proper pretzel from butterdough."
	custom_text = "Lets you cut pretzels from butterdough."
	warning_text = "This quirk does nothing if you are already a dwarf!"
	added_traits = list(TRAIT_DWARVEN_CHEF)

/datum/quirk/empath
	name = "Empath"
	desc = "I can notice when people are in pain."
	added_traits = list(TRAIT_EMPATH)
	incompatible_virtues = list(/datum/virtue/utility/socialite)
	incompatible_traits = list(TRAIT_EMPATH)

/datum/quirk/fabledlover
	name = "Fabled Lover"
	desc = "It's a lucky thing to share my bed."
	point_cost = 2
	added_traits = list(TRAIT_GOODLOVER)
	incompatible_virtues = list(/datum/virtue/utility/socialite, /datum/virtue/utility/performer)
	incompatible_traits = list(TRAIT_GOODLOVER)

/datum/quirk/gossiper
	name = "Gossiper"
	desc = "Despite my lowborn blood, I've made a habit out of brushing shoulders with the nobility and learning their secrets."
	custom_text = "Lets you view noble gossip."
	point_cost = 2
	added_traits = list(TRAIT_GOSSIPER)
	incompatible_virtues = list(/datum/virtue/utility/tracker)
	incompatible_traits = list(TRAIT_NOBLE)

/datum/quirk/hobbyistmusician
	name = "Hobbyist Musician"
	desc = "I've dabbled in music over the years, and I've stashed away an instrument of my own."
	custom_text = "Comes with a stashed instrument of your choice. You choose the instrument after spawning in."
	added_skills = list(list(/datum/skill/misc/music, 1, 6))

/datum/quirk/hobbyistmusician/apply_to_human(mob/living/carbon/human/recipient)
	addtimer(CALLBACK(src, TYPE_PROC_REF(/datum/customization_trait, pick_stashed_instrument), recipient), 50)

/datum/quirk/talented_singer
	name = "Talented Singer"
	desc = "My voice has always been melodic. I have the innate ability to project my voice through song."
	custom_text = "Grants the harpy's song organ and its singing ability. Harpies cannot take this quirk."

/datum/quirk/talented_singer/fits_preferences(datum/preferences/prefs)
	if(ispath(prefs.pref_species.type, /datum/species/harpy))
		return FALSE
	return ..()

/datum/quirk/talented_singer/fits_or_warn(mob/living/carbon/human/recipient)
	if(ispath(recipient.dna.species.type, /datum/species/harpy))
		to_chat(recipient, span_warning("[name] is already innate to harpies. It will not be applied."))
		return FALSE
	return ..()

/datum/quirk/talented_singer/apply_to_human(mob/living/carbon/human/recipient)
	var/obj/item/organ/vocal_cords/harpy/singing_cords = new()
	singing_cords.Insert(recipient, drop_if_replaced = FALSE)

/datum/quirk/ovipositor
	name = "Oviposition"
	desc = "My species reproduces via egg-laying. Getting pregnant will fill me with eggs. If I have a penis, I shall deposit eggs inside my partner during climax."
	point_cost = 0
	added_traits = list(TRAIT_OVIPOSITOR) 
	allowed_species = list(/datum/species/anthromorph, /datum/species/kobold, /datum/species/harpy, /datum/species/akula, /datum/species/anthromorphsmall, /datum/species/lamia, /datum/species/arachnid, /datum/species/dullahan, /datum/species/ooze, /datum/species/moth, /datum/species/demihuman, /datum/species/dracon, /datum/species/lizardfolk)

/datum/quirk/linguist
	name = "Trilingual"
	desc = "Through education, travel, or circumstance, I have picked up a third language."
	custom_text = "Start with one extra language of your choice."
	configurable = TRUE
	incompatible_quirks = list(/datum/quirk/quadrilingual)
	var/language

/datum/quirk/linguist/apply_to_human(mob/living/carbon/human/recipient)
	if(ispath(language, /datum/language))
		recipient.grant_language(language)

/datum/quirk/linguist/config_summary()
	if(!ispath(language, /datum/language))
		return "<b>Language</b>: None chosen"
	var/datum/language/L = language
	return "<b>Language</b>: [initial(L.name)]"

/datum/quirk/linguist/save_config()
	return list("language" = language)

/datum/quirk/linguist/load_config(list/data, list/S)
	if(islist(data))
		language = string_to_typepath(data["language"])

/datum/quirk/linguist/configure(mob/user)
	var/datum/preferences/prefs = user.client?.prefs
	if(!prefs)
		return
	var/list/choices = prefs.get_language_choices()
	choices -= "None"
	var/choice = tgui_input_list(user, "Choose Language:", "Linguist", choices)
	if(choice)
		language = choices[choice]

/datum/quirk/quadrilingual
	name = "Quadrilingual"
	desc = "I have an abundance of experience with different languages!"
	custom_text = "Start with two extra languages of your choice."
	point_cost = 2
	configurable = TRUE
	incompatible_quirks = list(/datum/quirk/linguist)
	var/list/languages = list()

/datum/quirk/quadrilingual/apply_to_human(mob/living/carbon/human/recipient)
	for(var/language in languages)
		recipient.grant_language(language)

/datum/quirk/quadrilingual/config_summary()
	var/list/names = list()
	for(var/datum/language/L as anything in languages)
		names += initial(L.name)
	if(!length(names))
		return "<b>Languages</b>: None chosen"
	return "<b>Languages</b>: [names.Join(", ")]"

/datum/quirk/quadrilingual/save_config()
	return list("languages" = languages)

/datum/quirk/quadrilingual/load_config(list/data, list/S)
	languages = list()
	if(!islist(data) || !islist(data["languages"]))
		return
	for(var/language in data["languages"])
		var/language_path = string_to_typepath(language)
		if(ispath(language_path, /datum/language) && !(language_path in languages))
			languages += language_path

/datum/quirk/quadrilingual/configure(mob/user)
	var/datum/preferences/prefs = user.client?.prefs
	if(!prefs)
		return
	var/list/chosen = list()
	for(var/i in 1 to 2)
		var/list/choices = prefs.get_language_choices()
		choices -= "None"
		for(var/language_name in choices.Copy())
			if(choices[language_name] in chosen)
				choices -= language_name
		var/choice = tgui_input_list(user, "Choose language [i] of 2:", "Quadrilingual", choices)
		if(!choice)
			return
		chosen += choices[choice]
	languages = chosen

/datum/quirk/largeframe
	name = "Large Frame"
	desc = "I'm simply built bigger than most. My strength and hardiness has nothing to show for my size, though."
	custom_text = "This quirk increases your sprite size. Incompatible with the Giant virtue."
	point_cost = 3
	incompatible_virtues = list(/datum/virtue/size/giant)

/datum/quirk/largeframe/apply_to_human(mob/living/carbon/human/recipient)
	recipient.transform = recipient.transform.Scale(1.25, 1.25)
	recipient.transform = recipient.transform.Translate(0, (0.25 * 16))
	recipient.update_transform()

/datum/quirk/redolent
	name = "Redolent"
	desc = "My body odor is strong and distinct. Without regular baths, others will notice..."
	point_cost = 1
	added_traits = list(TRAIT_REDOLENT)
	configurable = TRUE
	var/scent_type = REDOLENT_SMELL_NEUTRAL
	var/scent = ""

/datum/quirk/redolent/apply_to_human(mob/living/carbon/human/recipient)
	var/datum/status_effect/redolent/strong_smell = recipient.apply_status_effect(/datum/status_effect/redolent)
	strong_smell.redolent_scent_type = scent_type
	strong_smell.redolent_scent = scent
	if(!length(scent))
		strong_smell.redolent_scent = get_default_redolent_scent(scent_type)

/datum/quirk/redolent/config_summary()
	return "<b>[scent_type]</b>: [scent || get_default_redolent_scent(scent_type)]"

/datum/quirk/redolent/save_config()
	return list("scent_type" = scent_type, "scent" = scent)

/datum/quirk/redolent/load_config(list/data, list/S)
	if(islist(data))
		scent_type = data["scent_type"]
		scent = data["scent"]
	// ppl will get pissed if they have 2 rewrite their stink text
	else if(S)
		scent_type = S["redolent_type"]
		scent = S["redolent_scent"]
		if(isnull(scent_type))
			scent_type = S["malodorous_type"]
			scent = S["malodorous_scent"]
	if(scent_type == "Positive")
		scent_type = REDOLENT_SMELL_GOOD
	if(!(scent_type in REDOLENT_SMELLS))
		scent_type = REDOLENT_SMELL_NEUTRAL
	if(isnull(scent))
		scent = ""

/datum/quirk/redolent/configure(mob/user)
	var/new_scent_type = tgui_input_list(user, "Choose how others perceive your scent:", "Redolent", REDOLENT_SMELLS)
	if(!new_scent_type)
		return
	var/scent_action = tgui_input_list(user, "Describe the scent:", "Redolent", list("Describe scent", "Use default"))
	if(!scent_action)
		return
	var/new_scent = get_default_redolent_scent(new_scent_type)
	if(scent_action == "Describe scent")
		var/leadin = "They smell of"
		if(new_scent_type == REDOLENT_SMELL_BAD)
			leadin = "They reek of"
		new_scent = tgui_input_text(user, "Describe the scent:", "Redolent", scent, max_length = 100, multiline = TRUE, preview_leadin = leadin)
		if(isnull(new_scent))
			return
		if(!length(trim(new_scent)))
			new_scent = get_default_redolent_scent(new_scent_type)
	scent_type = new_scent_type
	scent = new_scent
	to_chat(user, span_notice("Set my Redolent scent to [scent_type]."))

/datum/quirk/redolent/proc/get_default_redolent_scent(scent_type)
	switch(scent_type)
		if(REDOLENT_SMELL_GOOD)
			return "wildflowers and clean rain"
		if(REDOLENT_SMELL_NEUTRAL)
			return "earth and sweat"
		if(REDOLENT_SMELL_BAD)
			return "rotting meat and sour sweat"

/datum/status_effect/redolent
	id = "redolent"
	duration = 999 MINUTES
	alert_type = null

	/// How others perceive our scent
	var/redolent_scent_type = REDOLENT_SMELL_NEUTRAL
	/// Player-written description of our scent.
	var/redolent_scent = null
	/// If the smell is currently suppressed
	COOLDOWN_DECLARE(smell_suppressed)
	/// Cooldown before we emit another scent to people around
	COOLDOWN_DECLARE(emit_scent)

/datum/status_effect/redolent/process(wait)
	. = ..()
	if(!COOLDOWN_FINISHED(src, smell_suppressed))
		return
	emit_smell()

/// Temporarily suppressed the status and particle effects for a time after being cleaned
/datum/status_effect/redolent/proc/on_wash(mob/cleaner)
	if(cleaner == owner)
		to_chat(owner, span_notice("I scrub the stink away. I should stay fresh for a while."))
	else
		to_chat(cleaner, span_notice("I wash their stink away, but it's only a matter of time before they smell again."))
		to_chat(owner, span_notice("[cleaner] has given me a proper bath. My scent will be suppressed for a while"))

	COOLDOWN_START(src, smell_suppressed, 30 MINUTES)

/datum/status_effect/redolent/proc/get_examine_text()
	if(!COOLDOWN_FINISHED(src, smell_suppressed)) // Means they have been washed so not currently stinky
		return
	var/scent_text = "an unusual scent"
	if(!isnull(redolent_scent))
		scent_text = html_encode(redolent_scent)
	switch(redolent_scent_type)
		if(REDOLENT_SMELL_GOOD)
			return "<span style='color:#FFB6C1'>They smell of [scent_text].</span>"
		if(REDOLENT_SMELL_NEUTRAL)
			return "<span style='color:#d8cf8a'>They smell of [scent_text].</span>"
		if(REDOLENT_SMELL_BAD)
			return span_greentext("They reek of [scent_text].")

/// Called by process, emits our scent
/datum/status_effect/redolent/proc/emit_smell()
	if(!COOLDOWN_FINISHED(src, emit_scent))
		return
	COOLDOWN_START(src, emit_scent, 30 SECONDS)

	// Emits the visual effect
	switch(redolent_scent_type)
		if(REDOLENT_SMELL_GOOD)
			new /obj/effect/temp_visual/pleasant_scent(get_turf(owner))
		if(REDOLENT_SMELL_BAD)
			new /obj/effect/temp_visual/flies(get_turf(owner))

	// Emits a stench in an AOE
	for(var/mob/living/nearby in view(2, owner))
		if(nearby == owner) // Immune to your own stench
			continue
		if(nearby.stat) // Unconscious can't smell
			continue
		if(HAS_TRAIT(nearby, TRAIT_MISSING_NOSE)) // No nose
			continue
		if(HAS_TRAIT(nearby, TRAIT_NOSTINK)) // Numb to smells
			continue
		if(HAS_TRAIT(nearby, TRAIT_NOBREATH)) // Can't breath / Holding breath
			continue
		switch(redolent_scent_type)
			if(REDOLENT_SMELL_GOOD)
				if(!nearby.has_stress_event(/datum/stressevent/pleasant_scent))
					to_chat(nearby, "<span class='warning' style='color:#ffb6c1'>A pleasant scent drifts through the air.</span>")
					nearby.add_stress(/datum/stressevent/pleasant_scent)
			if(REDOLENT_SMELL_NEUTRAL)
				if(!nearby.has_stress_event(/datum/stressevent/prominent_scent))
					to_chat(nearby, "<span class='warning' style='color:#d8cf8a'>There's a prominent scent in the air.</span>")
					nearby.add_stress(/datum/stressevent/prominent_scent)
			if(REDOLENT_SMELL_BAD)
				if(!nearby.has_stress_event(/datum/stressevent/stinky_aura))
					to_chat(nearby, "<span class='warning' style='color:#48c75a'>Something nearby reeks.</span>")
					nearby.add_stress(/datum/stressevent/stinky_aura)

/// Applies our stench to someone else
/datum/status_effect/redolent/proc/apply_on_contact(mob/living/carbon/human/target)
	if(!COOLDOWN_FINISHED(src, smell_suppressed)) // Can't spread a smell we don't have
		return
	// Step 1: Check to see if they have OUR smell
	for(var/datum/status_effect/redolent/stinky_contact/stink_to_check in target.has_status_effect_list(/datum/status_effect/redolent/stinky_contact))
		if(stink_to_check.redolent_scent == redolent_scent) // Check if they have our custom string
			// If they do, we refresh their smell
			stink_to_check.refresh()
			return

	// Step 2: Apply our smell if they don't already have ours
	var/datum/status_effect/redolent/stinky_contact/applied_smell = target.apply_status_effect(/datum/status_effect/redolent/stinky_contact)
	applied_smell.redolent_scent_type = redolent_scent_type
	applied_smell.redolent_scent = redolent_scent
	applied_smell.notify_new_stinker()
	// Yes, this means a person can smell of many things at once

/datum/status_effect/redolent/stinky_contact // Temporary subtype. Works the same as normal, except it can be washed away and expire
	id = "stinky_contact"
	duration = 15 MINUTES
	tick_interval = 5 SECONDS
	status_type = STATUS_EFFECT_MULTIPLE
	alert_type = /atom/movable/screen/alert/status_effect/debuff/stinky_contact // Fancy alert letting you know you've become a stinker

/// Lets the smelly person that they have now become smelly
/datum/status_effect/redolent/stinky_contact/proc/notify_new_stinker()
	switch(redolent_scent_type)
		if(REDOLENT_SMELL_GOOD)
			to_chat(owner, span_notice("I share someone else's pleasant scent now!"))
		if(REDOLENT_SMELL_NEUTRAL)
			to_chat(owner, span_notice("I stink of someone else now..."))
		if(REDOLENT_SMELL_BAD)
			to_chat(owner, span_warning("I reek of someone else's stench now...ew..."))

/datum/status_effect/redolent/stinky_contact/on_wash(mob/cleaner)
	if(cleaner == owner)
		to_chat(owner, span_notice("I scrub the smell away..."))
	else
		to_chat(cleaner, span_notice("I wash their smell away."))
		to_chat(owner, span_notice("[cleaner] has given me a proper bath, I am no longer tainted by the scent."))
	qdel(src)

/datum/status_effect/redolent/stinky_contact/on_remove()
	to_chat(owner, span_notice("The lingering scent finally fades off me."))
	return ..()

/atom/movable/screen/alert/status_effect/debuff/stinky_contact
	name = "Musked"
	desc = "Someone's stench rubbed off on me. I should be able to wash it off, or wait it out."
	icon_state = "debuff"

/datum/quirk/hunted
	name = "Marked by Gnolls"
	desc = "For one reason or another, I have been deemed a target worthy of Graggar's champions. I hear their cackles anywhere I go."
	warning_text = "<span style='font-size:120%;'>THIS QUIRK ENCOURAGES GNOLLS TO HUNT YOU DOWN!</span><br>\
	You may potentially be killed in the process!"
	point_cost = 0
	added_traits = list(TRAIT_GNOLL_HUNTED)
	var/attempts_left = 10

// I genuinely couldn't tell you why this needs to be a thing, but it existed when hunted was a vice.
// Therefore, we're keeping the behavior now that it's a quirk.
/datum/quirk/hunted/apply_to_human(mob/living/carbon/human/recipient)
	log_hunted_pick(recipient)

/datum/quirk/hunted/proc/log_hunted_pick(mob/living/carbon/human/H)
	if(!H.name) // The vice version of hunted used Life() for its timing, so deleted mobs would automatically stop timing.
		if(attempts_left <= 0) // We're not riding off of that anymore, so let's have it give up after ten attemps a la Lawless.
			return
		attempts_left--
		addtimer(CALLBACK(src, PROC_REF(log_hunted_pick), H), 1 SECONDS)
		return
	log_hunted("[H.ckey] playing as [H.name] had the hunted trait by quirk.")

/datum/quirk/assassintarget
	name = "Marked for Death"
	desc = "Something in my past has made me a target. I'm always looking over my shoulder."
	warning_text = "<span style='font-size:120%;'>THIS QUIRK ENCOURAGES ASSASSINS TO HUNT YOU DOWN!</span><br>\
	You may be PERMANENTLY KILLED WITHOUT ESCALATION in the process!"
	point_cost = 0
	added_traits = list(TRAIT_ASSASSIN_TARGET)

/datum/quirk/nightowl
	name = "Night Owl"
	desc = "I've always preferred Noc over his other half."
	added_traits = list(TRAIT_NIGHT_OWL)

/datum/quirk/resident
	name = "Resident"
	desc = "I'm a resident of these lands. I have an account in the city's treasury and a home in the city."
	point_cost = 3
	added_traits = list(TRAIT_RESIDENT)

/datum/quirk/resident/apply_to_human(mob/living/carbon/human/recipient)
	if(!recipient?.mind)
		return

	var/assigned_role = recipient.mind.assigned_role
	if(!(assigned_role in list("Adventurer", "Mercenary", "Court Agent")))
		return

	sync_towner_knowledge(recipient)
	SSjob.sync_resident_wanderer_knowledge(recipient, TRUE)

/datum/quirk/resident/proc/sync_towner_knowledge(mob/living/carbon/human/recipient)
	if(!recipient?.mind)
		return

	var/datum/job/roguetown/villager/towner_job = SSjob.GetJob("Towner")
	if(!towner_job)
		return

	for(var/known_mind_ref in towner_job.peopleknowme)
		for(var/datum/mind/known_mind in get_minds(known_mind_ref))
			if(isnull(recipient.mind?.special_role) && (known_mind?.special_role in list(ROLE_VAMPIRE, ROLE_NBEAST, ROLE_BANDIT, ROLE_LICH, ROLE_WRETCH, ROLE_UNBOUND_DEATHKNIGHT)))
				continue
			recipient.mind.person_knows_me(known_mind)

	for(var/known_mind_ref in towner_job.peopleiknow)
		for(var/datum/mind/known_mind in get_minds(known_mind_ref))
			if(isnull(recipient.mind?.special_role) && (known_mind?.special_role in list(ROLE_VAMPIRE, ROLE_NBEAST, ROLE_BANDIT, ROLE_LICH, ROLE_WRETCH, ROLE_UNBOUND_DEATHKNIGHT)))
				continue
			recipient.mind.i_know_person(known_mind)

/datum/quirk/resident/apply_generic_effects(mob/living/carbon/human/recipient)
	if(!..())
		return FALSE

	if(HAS_TRAIT(recipient, TRAIT_RESIDENT))
		if(recipient in SStreasury.bank_accounts)
			SStreasury.generate_money_account(20, recipient)
		else
			SStreasury.create_bank_account(recipient, 20)
		REMOVE_TRAIT(recipient, TRAIT_OUTLANDER, ADVENTURER_TRAIT)
		REMOVE_TRAIT(recipient, TRAIT_OUTLANDER, JOB_TRAIT)
		REMOVE_TRAIT(recipient, TRAIT_OUTLANDER, TRAIT_GENERIC)

	return TRUE

// Gives minor nobility, but what is a minor noble anyways?
// If we were being realistic then only the grand duke and baron would be real nobles.
// I guess we're saying that real nobility is people who are recognized by Astrata??????????
// Who fucking cares, bro.
/datum/quirk/noble
	name = "Noble"
	desc = "By birth, blade or brain, I carry noble blood, if only a minor and untitled line of it. I've cleverly stashed away a healthy amount of coinage, alongside a familial heirloom."
	custom_text = "This quirk grants you MINOR nobility, meaning you are still subjected to the Great Writ and poll tax."
	point_cost = 4
	added_traits = list(TRAIT_NOBLE)
	added_skills = list(list(/datum/skill/misc/reading, 1, 6))
	added_stashed_items = list(
	"Heirloom Amulet" = /obj/item/clothing/neck/roguetown/ornateamulet/noble,
	"Hefty Coinpurse" = /obj/item/storage/belt/rogue/pouch/coins/virtuepouch
	)
	incompatible_vices = list(/datum/charflaw/lawless)
	incompatible_quirks = list(/datum/quirk/disgracednoble, /datum/quirk/gossiper)

/datum/quirk/noble/apply_to_human(mob/living/carbon/human/recipient)
	var/estate_income = SStreasury.noble_incomes[recipient]
	if(isnull(estate_income))
		estate_income = 0
	SStreasury.noble_incomes[recipient] = estate_income + 15
	recipient.social_rank = max(recipient.social_rank, SOCIAL_RANK_MINOR_NOBLE)

/datum/quirk/outdoorsy
	name = "Outdoorsy"
	desc = "My experience in the wilds allows me to fall asleep on surfaces like treebranches as if they were beds."
	custom_text = "This does not make branches effective beds or allow you to walk on them, simply that you can sleep on them easily."
	added_traits = list(TRAIT_OUTDOORSMAN)
	incompatible_virtues = list(/datum/virtue/utility/woodwalker)

/datum/quirk/pretty
	name = "Pretty"
	desc = "I'm no great beauty, but people seem to like looking at my face well enough."
	point_cost = 2
	added_traits = list(TRAIT_PRETTY)
	incompatible_virtues = list(/datum/virtue/utility/socialite)
	incompatible_quirks = list(/datum/quirk/ugly)
	incompatible_traits = list(TRAIT_BEAUTIFUL)

/datum/quirk/rawdiet
	name = "Raw Diet"
	desc = "Be it from unnatural anatomy or simply a bizarre tolerance, I can eat raw meat and uncooked food as if it were natural."
	custom_text = "Lets you eat raw meat and uncooked food without getting poisoned. Rotten food, organs, and dirty water will still poison you."
	point_cost = 2
	added_traits = list(TRAIT_RAW_EATER)
	incompatible_virtues = list(/datum/virtue/utility/feral_appetite)
	incompatible_traits = list(TRAIT_NASTY_EATER, TRAIT_ORGAN_EATER, TRAIT_WILD_EATER)

/datum/quirk/roughlover
	name = "Rough Lover"
	desc = "With strong intent, I am a violent partner in bed. Breaking pelvis and spirit alike."
	point_cost = 2
	added_traits = list(TRAIT_DEATHBYSNUSNU)
	incompatible_traits = list(TRAIT_DEATHBYSNUSNU)

/datum/quirk/scarred
	name = "Scarred"
	desc = "My face bears terrible scars that make identification difficult, but not impossible."
	point_cost = 0
	added_traits = list(TRAIT_SCARRED)

/datum/quirk/sealbearer
	name = "Seal Bearer"
	desc = "I keep a custom seal of my own, for marking my letters and documents."
	custom_text = "Adds a blank custom seal, a tallowpot and a lump of soft tallow to your stash. Incompatible with the Intellectual virtue, which already stashes them."
	added_stashed_items = list(
		"Blank Custom Seal" = /obj/item/seal/custom,
		"Tallowpot" = /obj/item/inqarticles/tallowpot,
		"Soft Tallow" = /obj/item/reagent_containers/food/snacks/tallow/soft,
	)
	incompatible_virtues = list(/datum/virtue/utility/linguist)

/datum/quirk/secondvoice
	name = "Second Voice"
	desc = "From performance, deception, or by a need to change yourself in uncanny ways, you've acquired a second, perfect voice. You may switch between them at any point."
	custom_text = "Grants access to a new 'Memory' tab. It will have the options for setting and changing your voice."
	incompatible_vices = list(/datum/charflaw/mute, /datum/charflaw/unintelligible)
	incompatible_quirks = list(/datum/quirk/multivoice)

/datum/quirk/secondvoice/apply_to_human(mob/living/carbon/human/recipient)
	add_verb(recipient, /mob/living/carbon/human/proc/second_voice)
	add_verb(recipient, /mob/living/carbon/human/proc/swap_voice)

/mob/living/carbon/human/proc/second_voice()
	set name = "Change Second Voice (Can only use Once!)"
	set category = "IC"

	var/newcolor = input(src, "Choose your character's SECOND voice color:", "VIRTUE","#a0a0a0") as color|null
	if(newcolor)
		second_voice = sanitize_hexcolor(newcolor)
		remove_verb(src, /mob/living/carbon/human/proc/second_voice)
		return TRUE
	else
		return FALSE

/mob/living/carbon/human/proc/swap_voice()
	set name = "Swap Voice"
	set category = "IC"

	if(!second_voice)
		to_chat(src, span_info("I haven't decided on my second voice yet."))
		return FALSE
	if(voice_color != second_voice)
		original_voice = voice_color
		voice_color = second_voice
		to_chat(src, span_info("I've changed my voice to the second one."))
	else
		voice_color = original_voice
		to_chat(src, span_info("I've returned to my natural voice."))
	return TRUE

/datum/quirk/multivoice
	name = "Many Voiced"
	desc = "Wether arcyne, divine, or some other bizarre way, you have many voices. You have the ability to switch between any of them at any time."
	custom_text = "Grants you a new verb in your IC tab. It allows you the option to select a new voice at any time."
	point_cost = 2
	incompatible_vices = list(/datum/charflaw/mute, /datum/charflaw/unintelligible)
	incompatible_quirks = list(/datum/quirk/secondvoice)

/datum/quirk/multivoice/apply_to_human(mob/living/carbon/human/recipient)
	add_verb(recipient, /mob/living/carbon/human/proc/change_voice)

/mob/living/carbon/human/proc/change_voice()
	set name = "Change Voice"
	set category = "IC"

	var/newcolor = input(src, "Choose your character's voice color:", "VOICE COLOR","#a0a0a0") as color|null
	if(!newcolor)
		return FALSE
	voice_color = sanitize_hexcolor(newcolor)
	return TRUE

/datum/quirk/tolerant
	name = "Tolerant"
	desc = "Whether fostered through travel or care, you just don't see an issue with certain folks."
	custom_text = "Prevents you from experiencing negative stress events or examine text when looking at select species and origins."
	point_cost = 0
	added_traits = list(TRAIT_TOLERANT)

/datum/quirk/ugly
	name = "Ugly"
	desc = "My face is ugly and makes everyone who looks at me miserable."
	point_cost = 0
	added_traits = list(TRAIT_UNSEEMLY)
	incompatible_virtues = list(/datum/virtue/utility/socialite)

/datum/quirk/underdarkchef
	name = "Underdark Chef"
	desc = "I've picked up a few culinary secrets from the Underdark. Spider meat is more versatile than you'd think."
	custom_text = "Allows you to prepare recipes utilizing spider meat."
	warning_text = "This quirk does nothing if you are already a drow!"
	added_traits = list(TRAIT_UNDERDARK_CHEF)

/datum/quirk/unsettling
	name = "Unsettling"
	desc = "My appearance is deeply unsettling to most. There's something profoundly wrong about my features."
	point_cost = 1
	added_traits = list(TRAIT_UNSETTLING)
	incompatible_virtues = list(/datum/virtue/utility/socialite)
	incompatible_quirks = list(/datum/quirk/ugly, /datum/quirk/pretty)

/datum/quirk/selfaware
	name = "Self Aware"
	desc = "I've always been conscious about how hurt my body can get."
	added_traits = list(TRAIT_SELF_AWARE)
	incompatible_traits = list(TRAIT_SELF_AWARE)
