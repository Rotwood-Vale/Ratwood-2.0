GLOBAL_LIST_EMPTY(outlawed_players)
GLOBAL_LIST_EMPTY(lord_decrees)
GLOBAL_LIST_EMPTY(court_agents)
GLOBAL_LIST_INIT(laws_of_the_land, initialize_laws_of_the_land())
GLOBAL_VAR_INIT(last_crown_announcement_time, -1000)

/// Range in tiles of the throat's 'Silence!!' command.
#define THROAT_SILENCE_RANGE 10
/// How long 'Silence!!' mutes people for.
#define THROAT_SILENCE_DURATION (10 SECONDS)
/// Time between uses of 'Silence!!'.
#define THROAT_SILENCE_COOLDOWN (3 MINUTES)
/// How close someone must be to the throat to have their position changed.
#define THROAT_POSITION_RANGE 2

/proc/initialize_laws_of_the_land()
	var/list/laws = strings("laws_of_the_land.json", "lawsets")
	var/list/lawsets_weighted = list()
	for(var/lawset_name as anything in laws)
		var/list/lawset = laws[lawset_name]
		lawsets_weighted[lawset_name] = lawset["weight"]
	var/chosen_lawset = pickweight(lawsets_weighted)
	return laws[chosen_lawset]["laws"]

/obj/structure/roguemachine/titan
	name = "throat"
	desc = "He who wears the crown holds the key to this strange thing. If all else fails, demand the \"secrets of the throat!\""
	icon = 'icons/roguetown/misc/machines.dmi'
	icon_state = ""
	density = FALSE
	blade_dulling = DULLING_BASH
	integrity_failure = 0.5
	max_integrity = 0
	anchored = TRUE
	var/mode = 0
	/// Rite menu entries for the open rite selection UI.
	var/list/rite_selection_data
	/// The user the rite selection UI was opened for.
	var/mob/living/carbon/human/rite_selector
	/// Time between uses of the 'Silence!!' command.
	COOLDOWN_DECLARE(silence_cooldown)

/obj/structure/roguemachine/titan/obj_break(damage_flag)
	..()
	cut_overlays()
//	icon_state = "[icon_state]-br"
	set_light(0)
	return

/obj/structure/roguemachine/titan/Destroy()
	lose_hearing_sensitivity()
	set_light(0)
	return ..()

/obj/structure/roguemachine/titan/Initialize(mapload)
	. = ..()
	icon_state = null
	become_hearing_sensitive()
//	var/mutable_appearance/eye_lights = mutable_appearance(icon, "titan-eyes")
//	eye_lights.plane = ABOVE_LIGHTING_PLANE //glowy eyes
//	eye_lights.layer = ABOVE_LIGHTING_LAYER
//	add_overlay(eye_lights)
	set_light(5)

/obj/structure/roguemachine/titan/Hear(message, atom/movable/speaker, message_language, raw_message, radio_freq, list/spans, message_mode, original_message)
//	. = ..()
	if(speaker == src)
		return
	if(speaker.loc != loc)
		return
	if(obj_broken)
		return
	if(!ishuman(speaker))
		return
	var/mob/living/carbon/human/speaker_human = speaker
	var/nocrown
	if(!istype(speaker_human.head, /obj/item/clothing/head/roguetown/crown/serpcrown))
		nocrown = TRUE
	var/notlord = TRUE
	if(SSticker.rulermob == speaker_human || SSticker.regentmob == speaker_human)
		notlord = FALSE

	// original_message is the text as typed, before accents and stutters change it
	if(mode)
		if(findtext(original_message, "nevermind"))
			mode = 0
			return
	if(findtext(original_message, "summon crown")) //This must never fail, thus place it before all other modestuffs.
		if(!SSroguemachine.crown)
			new /obj/item/clothing/head/roguetown/crown/serpcrown(src.loc)
			say("The crown is summoned!")
			playsound(src, 'sound/misc/machinetalk.ogg', 100, FALSE, -1)
			playsound(src, 'sound/misc/hiss.ogg', 100, FALSE, -1)
		if(SSroguemachine.crown)
			var/obj/item/clothing/head/roguetown/crown/serpcrown/summoned_crown = SSroguemachine.crown
			if(!summoned_crown)
				summoned_crown = new /obj/item/clothing/head/roguetown/crown/serpcrown(src.loc)
			if(summoned_crown && !ismob(summoned_crown.loc))//You MUST MUST MUST keep the Crown on a person to prevent it from being summoned (magical interference)
				var/area/crown_area = get_area(summoned_crown)
				if(crown_area && istype(crown_area, /area/rogue/indoors/town/vault) && notlord) //Anti throat snipe from vault
					say("The crown is within the vault.")
					playsound(src, 'sound/misc/machinetalk.ogg', 100, FALSE, -1)
					return
				summoned_crown.anti_stall()
				summoned_crown = new /obj/item/clothing/head/roguetown/crown/serpcrown(src.loc)
				say("The crown is summoned!")
				playsound(src, 'sound/misc/machinetalk.ogg', 100, FALSE, -1)
				playsound(src, 'sound/misc/hiss.ogg', 100, FALSE, -1)
				return
			if(ishuman(summoned_crown.loc))
				var/mob/living/carbon/human/holder = summoned_crown.loc
				if(holder.stat != DEAD)
					if(summoned_crown in holder.held_items)
						say("[holder.real_name] holds the crown!")
						playsound(src, 'sound/misc/machinetalk.ogg', 100, FALSE, -1)
						return
					if(holder.head == summoned_crown)
						say("[holder.real_name] wears the crown!")
						playsound(src, 'sound/misc/machinetalk.ogg', 100, FALSE, -1)
						return
				else
					holder.dropItemToGround(summoned_crown, TRUE) //If you're dead, forcedrop it, then move it.
			summoned_crown.forceMove(src.loc)
			say("The crown is summoned!")
			playsound(src, 'sound/misc/machinetalk.ogg', 100, FALSE, -1)
			playsound(src, 'sound/misc/hiss.ogg', 100, FALSE, -1)
	if(findtext(original_message, "summon key"))
		if(nocrown)
			say("You need the crown.")
			playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
			return
		if(!SSroguemachine.key)
			new /obj/item/roguekey/lord(src.loc)
			say("The key is summoned!")
			playsound(src, 'sound/misc/machinetalk.ogg', 100, FALSE, -1)
			playsound(src, 'sound/misc/hiss.ogg', 100, FALSE, -1)
		if(SSroguemachine.key)
			var/obj/item/roguekey/lord/summoned_key = SSroguemachine.key
			if(!summoned_key)
				summoned_key = new /obj/item/roguekey/lord(src.loc)
			if(summoned_key && !ismob(summoned_key.loc))
				summoned_key.anti_stall()
				summoned_key = new /obj/item/roguekey/lord(src.loc)
				say("The key is summoned!")
				playsound(src, 'sound/misc/machinetalk.ogg', 100, FALSE, -1)
				playsound(src, 'sound/misc/hiss.ogg', 100, FALSE, -1)
				return
			if(ishuman(summoned_key.loc))
				var/mob/living/carbon/human/holder = summoned_key.loc
				if(holder.stat != DEAD)
					say("[holder.real_name] holds the key!")
					playsound(src, 'sound/misc/machinetalk.ogg', 100, FALSE, -1)
					return
				else
					holder.dropItemToGround(summoned_key, TRUE) //If you're dead, forcedrop it, then move it.
			summoned_key.forceMove(src.loc)
			say("The key is summoned!")
			playsound(src, 'sound/misc/machinetalk.ogg', 100, FALSE, -1)
			playsound(src, 'sound/misc/hiss.ogg', 100, FALSE, -1)

	if(findtext(original_message, "i ascend"))
		start_ascension(speaker_human)
		return

	switch(mode)
		if(0)
			if(findtext(original_message, "secrets of the throat"))
				say("My commands are: Make Decree, Make Announcement, Set Taxes, Revise Charter, Declare Outlaw, Summon Crown, Summon Key, Set Laws, Make Law, Purge Laws, Purge Decrees, Become Regent, Change Position, Change Colors, Silence!!, I Ascend, Nevermind")
				playsound(src, 'sound/misc/machinelong.ogg', 100, FALSE, -1)
			if(findtext(original_message, "make announcement"))
				if(nocrown)
					say("You need the crown.")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				if (world.time < GLOB.last_crown_announcement_time + 2 MINUTES)
					say(("Tis not yet time for another announcement my liege."))
					return
				if(!SScommunications.can_announce(speaker_human))
					say("I must gather my strength!")
					return
				say("Speak and they will listen.")
				playsound(src, 'sound/misc/machineyes.ogg', 100, FALSE, -1)
				mode = 1
				return
			if(findtext(original_message, "make decree"))
				if(!SScommunications.can_announce(speaker_human))
					say("I must gather my strength!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				if(notlord || nocrown)
					say("You are not my master!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				say("Speak and they will obey.")
				playsound(src, 'sound/misc/machineyes.ogg', 100, FALSE, -1)
				mode = 2
				return
			if(findtext(original_message, "purge decrees"))
				if(!SScommunications.can_announce(speaker_human))
					say("I must gather my strength!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				if(notlord || nocrown)
					say("You are not my master!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				say("All decrees shall be purged!")
				playsound(src, 'sound/misc/machineyes.ogg', 100, FALSE, -1)
				purge_decrees()
				return
			if(findtext(original_message, "make law"))
				if(!SScommunications.can_announce(speaker_human))
					say("I must gather my strength!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				if(notlord || nocrown)
					say("You are not my master!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				say("Speak and they will obey.")
				playsound(src, 'sound/misc/machineyes.ogg', 100, FALSE, -1)
				mode = 4
				return
			if(findtext(original_message, "set laws"))
				if(!SScommunications.can_announce(speaker_human))
					say("I must gather my strength!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				if(notlord || nocrown)
					say("You are not my master!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				say("The new laws shall be as such...")
				playsound(src, 'sound/misc/machinetalk.ogg', 100, FALSE, -1)
				give_law_popup(speaker_human)
				return
			if(findtext(original_message, "purge laws"))
				if(!SScommunications.can_announce(speaker_human))
					say("I must gather my strength!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				if(notlord || nocrown)
					say("You are not my master!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				say("All laws shall be purged!")
				playsound(src, 'sound/misc/machineyes.ogg', 100, FALSE, -1)
				purge_laws()
				return
			if(findtext(original_message, "declare outlaw"))
				if(notlord || nocrown)
					say("You are not my master!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				say("Who should be outlawed?")
				playsound(src, 'sound/misc/machinequestion.ogg', 100, FALSE, -1)
				mode = 3
				return
			if(findtext(original_message, "set taxes"))
				if(notlord || nocrown)
					say("You are not my master!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				say("The new tax percent shall be...")
				playsound(src, 'sound/misc/machinetalk.ogg', 100, FALSE, -1)
				give_tax_popup(speaker_human)
				return
			if(findtext(original_message, "revise charter"))
				if(notlord || nocrown)
					say("You are not my master!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				say("The charters of the realm lay before thee...")
				playsound(src, 'sound/misc/machinetalk.ogg', 100, FALSE, -1)
				give_decree_popup(speaker_human)
				return
			if(findtext(original_message, "become regent"))
				if(nocrown)
					say("You need the crown.")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				if(SSticker.rulermob && SSticker.rulermob == speaker_human) //failsafe for edge cases
					say("No others share the throne with you, master.")
					playsound(src, 'sound/misc/machinetalk.ogg', 100, FALSE, -1)
					SSticker.regentmob = null
					return
				var/mob/living/current_lord = SSticker.rulermob
				if(current_lord && !QDELETED(current_lord) && current_lord.stat != DEAD)
					say("The true lord is already present in the realm.")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				if(!(HAS_TRAIT(speaker_human, TRAIT_NOBLE)))
					say("You have not the noble blood to be regent.")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				if(!(speaker_human.job in GLOB.noble_positions))
					say("You are too estranged from this realm to be regent.")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				if(SSticker.regentday == GLOB.dayspassed)
					say("A regent has already been declared this dae!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				if(SSticker.regentmob == speaker_human)
					say("You are already the regent!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				become_regent(speaker_human)
				return
			if(findtext(original_message, "change colors"))
				if(notlord || nocrown)
					say("You are not my master!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				say("Choose the colors of your realm, my liege.")
				playsound(src, 'sound/misc/machinetalk.ogg', 100, FALSE, -1)
				speaker_human.lord_color_choice()
				return
			if(findtext(original_message, "change position"))
				if(!SScommunications.can_announce(speaker_human))
					say("I must gather my strength!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				if(notlord || nocrown)
					say("You are not my master!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				INVOKE_ASYNC(src, PROC_REF(change_position), speaker_human)
				return
			if(findtext(original_message, "silence!!"))
				if(notlord || nocrown)
					say("You are not my master!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				if(!COOLDOWN_FINISHED(src, silence_cooldown))
					say("I must gather my strength!")
					playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
					return
				silence_court(speaker_human)
				return

		if(1)
			make_announcement(speaker_human, raw_message)
			mode = 0
		if(2)
			make_decree(speaker_human, raw_message)
			mode = 0
		if(3)
			// The name must match exactly, so use the typed text. If it has a prefix or escape brackets, use raw_message, which has them removed.
			var/has_markup = message_mode || copytext(original_message, 1, 2) == "," || findtext(original_message, "\[")
			declare_outlaw(speaker_human, (original_message && !has_markup) ? original_message : raw_message)
			mode = 0
		if(4)
			if(!SScommunications.can_announce(speaker))
				return
			make_law(raw_message)
			mode = 0

/obj/structure/roguemachine/titan/proc/summon_crown()
	var/obj/item/clothing/head/roguetown/crown/serpcrown/I = SSroguemachine.crown

	if(I)
		I.anti_stall()

	I = new /obj/item/clothing/head/roguetown/crown/serpcrown(src.loc)
	SSroguemachine.crown = I

	say("The crown is summoned!")
	playsound(src, 'sound/misc/machinetalk.ogg', 100, FALSE, -1)
	playsound(src, 'sound/misc/hiss.ogg', 100, FALSE, -1)

	return I

/obj/structure/roguemachine/titan/proc/give_tax_popup(mob/living/carbon/human/user)
	if(!Adjacent(user))
		return
	var/datum/taxsetter/taxsetter = new("The Generous Lord Decrees")
	taxsetter.ui_interact(user)

/obj/structure/roguemachine/titan/proc/give_law_popup(mob/living/carbon/human/user)
	if(!Adjacent(user))
		return
	var/datum/laws_menu/lawmenu = new
	lawmenu.ui_interact(user)

/obj/structure/roguemachine/titan/proc/give_decree_popup(mob/living/carbon/human/user)
	if(!Adjacent(user))
		return
	var/datum/decree_setter/panel = new
	panel.ui_interact(user)

/obj/structure/roguemachine/titan/proc/make_announcement(mob/living/user, raw_message)
	if(!SScommunications.can_announce(user))
		return
	SScommunications.make_announcement(user, FALSE, raw_message)
	GLOB.last_crown_announcement_time = world.time

/obj/structure/roguemachine/titan/proc/make_decree(mob/living/user, raw_message)
	record_round_statistic(STATS_LAWS_AND_DECREES_MADE)
	SScommunications.make_announcement(user, TRUE, raw_message)

/obj/structure/roguemachine/titan/proc/declare_outlaw(mob/living/user, raw_message)
	if(!SScommunications.can_announce(user))
		return
	if(user.job)
		if(!istype(SSjob.GetJob(user.job), /datum/job/roguetown/lord))
			return
	else
		return
	return make_outlaw(raw_message)

/// Briefly mutes everyone near the ruler and turns them to face the throne.
/obj/structure/roguemachine/titan/proc/silence_court(mob/living/carbon/human/user)
	COOLDOWN_START(src, silence_cooldown, THROAT_SILENCE_COOLDOWN)
	playsound(src, 'sound/magic/invoke_general.ogg', 40, TRUE)
	for(var/mob/living/listener in get_hearers_in_view(THROAT_SILENCE_RANGE, user))
		if(listener == user || listener.stat != CONSCIOUS)
			continue
		// The bishop answers to the Ten, not the crown
		if(listener.job == "Bishop")
			continue
		listener.face_atom(user)
		listener.do_alert_effect()
		if(prob(40))
			listener.emote("gasp")
		else if(prob(10))
			listener.emote("scream")
		listener.set_silence_if_lower(THROAT_SILENCE_DURATION)

/// Lets the ruler give someone near the throne a new position in the realm.
/obj/structure/roguemachine/titan/proc/change_position(mob/living/carbon/human/user)
	var/list/candidates = list()
	for(var/mob/living/carbon/human/candidate in range(THROAT_POSITION_RANGE, src))
		if(can_change_position(user, candidate))
			candidates += candidate
	if(!length(candidates))
		say("There is no one here whose post I can change.")
		playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
		return

	say("Who should change their post?")
	playsound(src, 'sound/misc/machinequestion.ogg', 100, FALSE, -1)
	var/mob/living/carbon/human/subject = tgui_input_list(user, "Who should change their post?", "Change Position", candidates)
	if(!subject || !can_change_position(user, subject))
		return

	var/list/positions = get_grantable_positions()
	say("Select their new position.")
	playsound(src, 'sound/misc/machinetalk.ogg', 100, FALSE, -1)
	var/chosen_title = tgui_input_list(user, "Select their new position.", "Change Position", positions)
	if(!chosen_title || !can_change_position(user, subject))
		return
	if(!SScommunications.can_announce(user))
		say("I must gather my strength!")
		playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
		return

	set_position(user, subject, positions[chosen_title])

/// Moves the subject to the new job and announces it to the realm.
/obj/structure/roguemachine/titan/proc/set_position(mob/living/carbon/human/user, mob/living/carbon/human/subject, datum/job/new_job)
	var/old_title = subject.get_role_title()
	// mind.assigned_role stays the same, since it tracks the job slot they spawned in
	subject.job = new_job.title
	subject.migrant_type = null
	// These jobs show the subclass as the title, which would be the one from their old job
	if(new_job.advjob_examine)
		subject.advjob = null
	// Cosmetic titles replace the job title on examine
	subject.mind?.cosmetic_class_title = null
	REMOVE_TRAIT(subject, TRAIT_OUTLANDER, null)

	var/new_title = subject.get_role_title()
	log_game("[key_name(user)] used the throat to change the position of [key_name(subject)] from [old_title] to [new_title].")
	priority_announce("Henceforth, the vassal known as [subject.real_name] shall hold the title of [new_title].", "The [SSticker.rulertype] Decrees", pick('sound/misc/royal_decree.ogg', 'sound/misc/royal_decree2.ogg'), "Captain")

/// Checks that the user still commands the throat and that the subject can be given a new position.
/obj/structure/roguemachine/titan/proc/can_change_position(mob/living/carbon/human/user, mob/living/carbon/human/subject)
	if(QDELETED(src) || QDELETED(user) || QDELETED(subject) || obj_broken)
		return FALSE
	if(user.stat != CONSCIOUS || user.loc != loc)
		return FALSE
	if(SSticker.rulermob != user && SSticker.regentmob != user)
		return FALSE
	if(!istype(user.head, /obj/item/clothing/head/roguetown/crown/serpcrown))
		return FALSE
	// A regent can't demote the true ruler
	if(subject == user || subject == SSticker.rulermob)
		return FALSE
	if(!subject.mind || subject.stat == DEAD || !subject.get_face_name(null))
		return FALSE
	// The clergy and the Inquisition don't answer to the crown
	if((subject.job in GLOB.church_positions) || (subject.job in GLOB.inquisition_positions))
		return FALSE
	return get_dist(src, subject) <= THROAT_POSITION_RANGE

/// Returns the jobs the ruler can hand out on this map, as display title = job datum.
/obj/structure/roguemachine/titan/proc/get_grantable_positions()
	var/list/job_titles = GLOB.noble_positions | GLOB.courtier_positions | GLOB.garrison_positions | GLOB.yeoman_positions | GLOB.peasant_positions | GLOB.youngfolk_positions
	// Titles that aren't the ruler's to give
	job_titles -= list("Grand Duke", "Suitor", "Prince", "Churchling")
	var/list/positions = list()
	for(var/job_title in job_titles)
		var/datum/job/position = SSjob.GetJob(job_title)
		if(!position)
			continue
		// Consort has no slots if the ruler started the round single, but they can still marry later
		if(!position.total_positions && position.title != "Consort")
			continue
		positions[position.display_title || position.title] = position
	return positions

/proc/get_containing_mob(atom/A) // Returns the mob that ultimately contains A (A in bag in clothing in mob, etc.), or null.
	var/atom/current = A
	var/safety = 0
	while(current && safety++ < 30)
		if(ismob(current))
			return current
		current = current.loc
	return null

/proc/make_outlaw(raw_message)
	// Strip trailing punctuation/whitespace from typed input ("Eduard." -> "Eduard")
	raw_message = trim(raw_message)
	while(length(raw_message))
		var/last_char = copytext(raw_message, length(raw_message))
		if(!(last_char in list(".", ",", "!", "?", ";", ":")))
			break
		raw_message = copytext(raw_message, 1, length(raw_message))
	var/mob/living/carbon/human/found_human
	for(var/mob/living/carbon/human/H in GLOB.human_list)
		if(H.real_name == raw_message)
			found_human = H
			break
	if(raw_message in GLOB.outlawed_players)
		GLOB.outlawed_players -= raw_message
		priority_announce("[raw_message] is no longer an outlaw in [SSticker.realm_name].", "The [SSticker.rulertype] Decrees", 'sound/misc/royal_decree.ogg', "Captain")
		if(istype(found_human))
			REMOVE_TRAIT(found_human, TRAIT_OUTLAW, TRAIT_GENERIC)
		return FALSE
	if(!found_human)
		return FALSE
	GLOB.outlawed_players += raw_message
	ADD_TRAIT(found_human, TRAIT_OUTLAW, TRAIT_GENERIC)
	SScrediticons.queue_wanted_capture(found_human)
	priority_announce("[raw_message] has been declared an outlaw and must be captured or slain.", "The [SSticker.rulertype] Decrees", 'sound/misc/royal_decree2.ogg', "Captain")
	return TRUE

/proc/make_law(raw_message)
	raw_message = html_encode(raw_message)
	GLOB.laws_of_the_land += raw_message
	priority_announce("[length(GLOB.laws_of_the_land)]. [raw_message]", "A LAW IS DECLARED", pick('sound/misc/new_law.ogg', 'sound/misc/new_law2.ogg'), "Captain")
	record_round_statistic(STATS_LAWS_AND_DECREES_MADE)

/proc/remove_law(law_index)
	if(!GLOB.laws_of_the_land[law_index])
		return
	var/law_text = GLOB.laws_of_the_land[law_index]
	GLOB.laws_of_the_land -= law_text
	priority_announce("[law_index]. [law_text]", "A LAW IS ABOLISHED", pick('sound/misc/new_law.ogg', 'sound/misc/new_law2.ogg'), "Captain")
	record_round_statistic(STATS_LAWS_AND_DECREES_MADE, -1)

/proc/purge_laws()
	GLOB.laws_of_the_land = list()
	priority_announce("All laws of the land have been purged!", "LAWS PURGED", 'sound/misc/lawspurged.ogg', "Captain")

/proc/purge_decrees()
	GLOB.lord_decrees = list()
	priority_announce("All of the land's prior decrees have been purged!", "DECREES PURGED", pick('sound/misc/royal_decree.ogg', 'sound/misc/royal_decree2.ogg'), "Captain")

/proc/become_regent(mob/living/carbon/human/H)
	priority_announce("[H.real_name], the [H.get_role_title()], sits as the regent of the realm.", "A New Regent Resides", pick('sound/misc/royal_decree.ogg', 'sound/misc/royal_decree2.ogg'), "Captain")
	SSticker.regentmob = H
	SSticker.regentday = GLOB.dayspassed

/// Handles 'I ascend'. Checks the throne can be claimed, then opens the rite menu.
/obj/structure/roguemachine/titan/proc/start_ascension(mob/living/carbon/human/user)
	var/obj/structure/roguethrone/throne = GLOB.king_throne
	if(!throne)
		say("There is no throne to claim.")
		playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
		return
	if(throne.active_rite)
		say("A rite of succession is already underway.")
		playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
		return
	if(!SSticker.had_ruler)
		say("There is no ruler to usurp.")
		playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
		return
	if(SSticker.rulermob == user)
		say("You already hold the throne.")
		playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
		return
	if(SSgamemode.roundvoteend)
		say("The realm's fate is already sealed. It is too late for a change of power.")
		playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
		return
	// One rite per day, whether or not it succeeded
	if(SSticker.rite_day == GLOB.dayspassed)
		say("A rite of succession has already been attempted this dae. Let the dust settle.")
		playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
		return

	var/static/list/available_rites = list(
		/datum/usurpation_rite/solar_succession,
		/datum/usurpation_rite/lunar_ascension,
		/datum/usurpation_rite/martial_supercession,
		/datum/usurpation_rite/golden_accord,
		/datum/usurpation_rite/sacred_supercession,
		/datum/usurpation_rite/progressive_dominion,
		/datum/usurpation_rite/popular_acclaim,
		/datum/usurpation_rite/psydonian_tribunal,
		/datum/usurpation_rite/stolen_crown,
		/datum/usurpation_rite/velvet_revel,
	)

	// One reusable copy of each rite, only for the menu's eligibility checks. can_invoke() doesn't change rite state.
	var/static/list/rite_prototypes
	if(!rite_prototypes)
		rite_prototypes = list()
		for(var/rite_type in available_rites)
			rite_prototypes[rite_type] = new rite_type()

	var/list/all_rites = list()
	var/any_eligible = FALSE
	for(var/rite_type in available_rites)
		var/datum/usurpation_rite/prototype = rite_prototypes[rite_type]
		var/can_use = prototype.can_invoke(user)
		if(can_use)
			any_eligible = TRUE
		all_rites += list(list(
			"name" = prototype.name,
			"desc" = prototype.desc,
			"explanation" = prototype.get_explanation(),
			"type_path" = "[rite_type]",
			"eligible" = can_use,
		))

	if(!any_eligible)
		say("No rites of succession are available to you.")
		playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
		return

	rite_selection_data = all_rites
	rite_selector = user
	ui_interact(user)

/// Starts the chosen rite, after checking nothing changed while the menu was open.
/obj/structure/roguemachine/titan/proc/on_rite_chosen(mob/living/carbon/human/user, rite_type_path)
	rite_selection_data = null
	rite_selector = null

	if(QDELETED(user) || user.stat != CONSCIOUS)
		return
	var/obj/structure/roguethrone/throne = GLOB.king_throne
	if(!throne)
		return
	if(throne.active_rite)
		say("A rite has already begun.")
		playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
		return
	// Re-check: another rite may have started and ended while this one was being chosen
	if(SSticker.rite_day == GLOB.dayspassed)
		say("A rite of succession has already been attempted this dae. Let the dust settle.")
		playsound(src, 'sound/misc/machineno.ogg', 100, FALSE, -1)
		return

	SSticker.rite_day = GLOB.dayspassed
	var/datum/usurpation_rite/new_rite = new rite_type_path()
	throne.active_rite = new_rite
	new_rite.begin(user)
	say("So it begins.")
	playsound(src, 'sound/misc/machineyes.ogg', 100, FALSE, -1)

/obj/structure/roguemachine/titan/ui_interact(mob/user, datum/tgui/ui)
	if(!rite_selection_data)
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "RiteSelection", "Rites of Succession")
		ui.open()

/obj/structure/roguemachine/titan/ui_data(mob/user)
	var/list/data = ..()
	data["rites"] = rite_selection_data
	return data

/obj/structure/roguemachine/titan/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	switch(action)
		if("choose_rite")
			var/type_path = text2path(params["type_path"])
			if(!type_path)
				return TRUE
			var/mob/living/carbon/human/user = ui.user
			ui.close()
			on_rite_chosen(user, type_path)
			return TRUE

#undef THROAT_SILENCE_RANGE
#undef THROAT_SILENCE_DURATION
#undef THROAT_SILENCE_COOLDOWN
#undef THROAT_POSITION_RANGE
