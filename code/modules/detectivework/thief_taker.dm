/// Most prints one look will show, newest first.
#define CASE_PRINTS_SHOWN 5
/// Most scenes a casebook holds. The oldest drops off first.
#define CASE_SCENES_MAX 20

/// Rough age of a round time, kept vague on purpose.
/proc/describe_case_age(round_time)
	if(!round_time)
		return "age unknown"
	var/age = STATION_TIME_PASSED() - round_time
	if(age < 5 MINUTES)
		return "very fresh"
	if(age < 15 MINUTES)
		return "fresh"
	if(age < 40 MINUTES)
		return "a while old"
	return "old"

/// Turns a print into words. Two prints can read alike, so matching always uses the print itself.
/proc/describe_fingerprint(print)
	var/static/list/patterns = list("plain whorl", "double whorl", "tall arch", "flat arch", "left loop", "right loop", "twin loop", "broken spiral")
	var/static/list/quirks = list("split by a scar", "worn smooth at the tip", "crossed by a fold", "crooked at the edge", "deep and even", "thin and faint", "pitted at the center", "callused")
	var/pattern = patterns[(hex2num(copytext(print, 1, 4)) % length(patterns)) + 1]
	var/ridges = 20 + (hex2num(copytext(print, 4, 7)) % 60)
	var/quirk = quirks[(hex2num(copytext(print, 7, 10)) % length(quirks)) + 1]
	return "[pattern], [ridges] ridges, [quirk]"

/// The print this person leaves behind.
/mob/living/carbon/human/proc/get_fingerprint()
	return dna ? md5(dna.uni_identity) : null

/// What was done here, worded to follow "it was", or null. Never use the raw action, it can hold names.
/datum/forensic_action/proc/get_deed()
	// First match wins. Hits and breaks name the item, so they go before words an item could hold.
	var/static/list/deeds = list(
		"hit with" = "struck",
		"broke prying" = "broken by prying at the latch",
		"broke" = "broken in",
		"smashed open" = "smashed open",
		"lockpicked" = "lockpicked",
		"tried to lockpick" = "scratched by someone trying to pick the lock",
		"skeleton key" = "unlocked without leaving a mark",
		"cast knock" = "opened without leaving a mark",
		"tried to pry" = "scratched by someone prying at the latch",
		"pried the latch open" = "pried open",
		"pried the latch shut" = "pried shut",
		"breaking the lock" = "kicked in hard enough to break the lock",
		"kicked" = "kicked",
		"smashed through" = "smashed through",
		"bashed" = "rammed by something heavy",
		"thrown into it" = "hit by somebody thrown into it",
		"pickpocket" = "handled by a pickpocket",
		"poison" = "tampered with",
		"spiked the rim" = "smeared with something on the rim",
	)
	if(findtext(action, "ate or drank"))
		return
	for(var/keyword in deeds)
		if(findtext(action, keyword))
			return "[deeds[keyword]][weapon_words ? " with [weapon_words]" : ""]"

/// What was done to this, newest first, worded to follow "it was".
/atom/proc/get_case_deeds()
	. = list()
	var/datum/component/forensics/evidence = GetComponent(/datum/component/forensics)
	var/list/deed_times = list()
	for(var/datum/forensic_action/entry as anything in evidence?.actions)
		var/deed = entry.get_deed()
		if(deed)
			deed_times[deed] = max(deed_times[deed], entry.time)
	// The blow that broke it is logged as a hit too, so only tell the break
	for(var/deed in deed_times)
		var/same_blow = replacetext(replacetext(deed, "broken in", "struck"), "smashed open", "struck")
		if(same_blow != deed && deed_times[same_blow] <= deed_times[deed])
			deed_times -= same_blow
	sortTim(deed_times, GLOBAL_PROC_REF(cmp_numeric_dsc), TRUE)
	for(var/deed in deed_times)
		. += "[deed] ([describe_case_age(deed_times[deed])])"

/// Other lines of text an investigator can read off this.
/atom/proc/get_case_clues()
	. = list()
	for(var/datum/reagent/reagent as anything in (ismob(src) ? null : reagents?.reagent_list))
		if(reagent.is_poison())
			. += "A bitter film clings to it. Poison."
			break
	var/datum/component/forensics/evidence = GetComponent(/datum/component/forensics)
	if(!evidence)
		return
	if(length(evidence.blood_DNA))
		. += "There are traces of blood."
	for(var/fiber in evidence.fibers)
		// Watch armor has its wearer's name in brackets
		var/bracket = findtext(fiber, " (")
		. += bracket ? "[copytext(fiber, 1, bracket)]." : fiber

/mob/living
	/// What hurt us in the last fight, as weapon words = damage done. Stops at death so a corpse cant be dressed up.
	var/list/case_marks
	/// The last thing to hurt us and where, in words
	var/last_case_mark
	/// Strength of whoever landed the last mark, null if nobody swung it
	var/last_case_strength
	/// What killed us, worded to follow "the body of Name, ". Set on death.
	var/case_death_cause
	COOLDOWN_DECLARE(case_marks_fresh)

/// What kind of weapon leaves a mark like this. Keeps to the kind, never the exact item.
/proc/describe_case_weapon(bclass, atom/weapon)
	var/static/list/projectile_words = list(
		/obj/projectile/bullet/reusable/arrow = "an arrow",
		/obj/projectile/bullet/arrow = "an arrow",
		/obj/projectile/bullet/reusable/bolt = "a crossbow bolt",
		/obj/projectile/bullet/reusable/heavy_bolt = "a crossbow bolt",
		/obj/projectile/bullet/bolt = "a crossbow bolt",
		/obj/projectile/bullet/reusable/sling_bullet = "a sling stone",
		/obj/projectile/bullet/firearm = "a lead ball",
		/obj/projectile/magic = "sorcery",
	)
	var/static/list/skill_words = list(
		/datum/skill/combat/knives = "a knife",
		/datum/skill/combat/swords = "a sword",
		/datum/skill/combat/axes = "an axe",
		/datum/skill/combat/maces = "a mace or club",
		/datum/skill/combat/polearms = "a polearm",
		/datum/skill/combat/whipsflails = "a whip or flail",
		/datum/skill/combat/staves = "a staff",
		/datum/skill/combat/shields = "a shield",
		/datum/skill/labor/mining = "a pickaxe",
		/datum/skill/labor/farming = "a farming tool",
	)
	if(istype(weapon, /obj/projectile))
		for(var/projectile_type in projectile_words)
			if(istype(weapon, projectile_type))
				return projectile_words[projectile_type]
	else if(isitem(weapon))
		var/obj/item/weapon_item = weapon
		if(skill_words[weapon_item.associated_skill])
			return skill_words[weapon_item.associated_skill]
	switch(bclass)
		if(BCLASS_BITE)
			return "teeth"
		if(BCLASS_BURN)
			return "fire"
		if(BCLASS_PUNCH)
			return "bare fists"
		if(BCLASS_TWIST)
			return "a wrenching grip"
		if(BCLASS_CUT, BCLASS_CHOP)
			return "something sharp"
		if(BCLASS_STAB, BCLASS_PICK, BCLASS_PIERCE)
			return "something pointed"
		if(BCLASS_LASHING, BCLASS_PUNISH)
			return "a whip or flail"
	return "something blunt"

/// Remembers a hit for anyone who studies our body later.
/mob/living/proc/note_case_mark(bclass, damage, mob/living/attacker, zone, atom/weapon)
	if(stat == DEAD)
		return
	// A new fight, forget the old one
	if(COOLDOWN_FINISHED(src, case_marks_fresh))
		case_marks = null
	COOLDOWN_START(src, case_marks_fresh, 10 MINUTES)
	var/weapon_words = describe_case_weapon(bclass, weapon)
	LAZYSET(case_marks, weapon_words, LAZYACCESS(case_marks, weapon_words) + damage)
	last_case_mark = "[weapon_words], to the [parse_zone(zone)]"
	last_case_strength = (istype(attacker) && attacker != src) ? attacker.STASTR : null

/// Works out what is killing us, worded to follow "the body of Name, ". Called as we die.
/mob/living/proc/get_death_cause()
	return

/mob/living/carbon/human/get_death_cause()
	// The brain goes just before the head does. Dullahans walk around like that.
	var/obj/item/bodypart/skull = get_bodypart(BODY_ZONE_HEAD)
	if((!skull || !getorganslot(ORGAN_SLOT_BRAIN)) && !isdullahan(src))
		return "beheaded"
	if(skull?.grievously_wounded)
		return "killed by one savage blow to the head or neck"
	// What did the harm comes first. Bleeding out is only how it ended.
	var/bled_out = blood_volume <= BLOOD_VOLUME_BAD && !(NOBLOOD in dna?.species?.species_traits)
	var/weapon_words
	for(var/mark in case_marks)
		if(mark != "fire" && (!weapon_words || case_marks[mark] > case_marks[weapon_words]))
			weapon_words = mark
	var/list/harm = list(
		"killed by [weapon_words || "their wounds"]" = getBruteLoss(),
		"burned to death" = getFireLoss(),
		"killed by poison or sickness" = getToxLoss(),
	)
	// Blood loss starves the lungs too, so it would always look like choking
	if(!bled_out)
		harm["dead from drowning, choking or lack of breath"] = getOxyLoss()
	var/cause
	var/worst_harm = 0
	for(var/harm_words in harm)
		if(harm[harm_words] > worst_harm)
			worst_harm = harm[harm_words]
			cause = harm_words
	var/datum/wound/worst_wound
	for(var/datum/wound/wound as anything in get_wounds())
		if(bled_out)
			if(wound.bleed_rate > worst_wound?.bleed_rate)
				worst_wound = wound
		else if((wound.critical || wound.mortal) && (!worst_wound || wound.severity > worst_wound.severity))
			worst_wound = wound
	var/wound_words
	if(worst_wound)
		wound_words = "a [LOWER_TEXT(worst_wound.name)][worst_wound.bodypart_owner ? " on the [worst_wound.bodypart_owner.name]" : ""]"
	if(bled_out)
		var/blood_words = "bled out[wound_words ? ", mostly from [wound_words]" : ""]"
		return cause ? "[cause] and [blood_words]" : blood_words
	if(!cause)
		cause = "dead of no cause I can make out"
	return wound_words ? "[cause], the worst of it [wound_words]" : cause

/// Who this body was, what killed them and how long ago
/mob/living/proc/get_body_opener()
	return "This is the body of \a [src][case_death_cause ? ", [case_death_cause]" : ""] ([describe_case_age(timeofdeath - SSticker.round_start_time)])."

/mob/living/get_case_clues()
	. = ..()
	if(stat != DEAD)
		return
	for(var/datum/reagent/reagent as anything in reagents?.reagent_list)
		if(reagent.is_poison())
			. += "There is poison in their blood."
			break
	if(!length(case_marks))
		return
	var/list/sorted_marks = sortTim(case_marks.Copy(), GLOBAL_PROC_REF(cmp_numeric_dsc), TRUE)
	. += "The marks were left by [english_list(sorted_marks)]."
	. += "The last blow was from [last_case_mark]."
	if(isnull(last_case_strength))
		return
	switch(last_case_strength)
		if(-INFINITY to 9)
			. += "Whoever landed it was weak."
		if(13 to INFINITY)
			. += "Whoever landed it was strong."
		else
			. += "Whoever landed it was of common strength."

/// Newest prints on this, as print = round time left.
/atom/proc/get_case_prints()
	. = list()
	var/datum/component/forensics/evidence = GetComponent(/datum/component/forensics)
	for(var/print in evidence?.fingerprints)
		.[print] = LAZYACCESS(evidence.print_times, print) || 0
	return trim_case_prints(.)

/mob/living/carbon/human/get_case_prints()
	. = ..()
	for(var/obj/item/worn as anything in list(wear_armor, wear_shirt, wear_pants, cloak))
		var/list/worn_prints = worn?.get_case_prints()
		for(var/print in worn_prints)
			.[print] = max(.[print], worn_prints[print])
	. -= get_fingerprint()
	return trim_case_prints(.)

/// Newest first, cut to what one look shows
/proc/trim_case_prints(list/prints)
	sortTim(prints, GLOBAL_PROC_REF(cmp_numeric_dsc), TRUE)
	if(length(prints) > CASE_PRINTS_SHOWN)
		prints.Cut(CASE_PRINTS_SHOWN + 1)
	return prints

/obj/item/magnifying_glass
	w_class = WEIGHT_CLASS_SMALL
	slot_flags = ITEM_SLOT_HIP
	/// Stops several looks at once
	var/studying = FALSE

/obj/item/magnifying_glass/pre_attack(atom/evidence, mob/living/user, params)
	. = ..()
	if(. || !HAS_TRAIT(user, TRAIT_THIEF_TAKER))
		return
	// Leave bees, putting the glass away and setting it down alone
	if(isopenturf(evidence) || istype(evidence, /obj/structure/apiary) || istype(evidence, /obj/structure/table) || istype(evidence, /obj/structure/rack))
		return
	if(evidence.loc == user && evidence.GetComponent(/datum/component/storage))
		return
	. = TRUE
	if(studying)
		return
	studying = TRUE
	user.visible_message(span_notice("[user] studies [evidence] through [src]."), span_notice("I study [evidence] through [src]."))
	var/study_time = max(5 SECONDS - user.get_skill_level(/datum/skill/misc/tracking) * 0.5 SECONDS, 1 SECONDS)
	if(do_after(user, study_time, target = evidence))
		study_evidence(evidence, user)
	studying = FALSE

/// Reads out the findings and notes them in a casebook
/obj/item/magnifying_glass/proc/study_evidence(atom/evidence, mob/living/user)
	var/list/deeds = evidence.get_case_deeds()
	var/list/clues = evidence.get_case_clues()
	var/list/prints = evidence.get_case_prints()
	var/mob/living/body = evidence
	var/is_body = istype(body) && body.stat == DEAD
	if(!is_body && !length(deeds) && !length(clues) && !length(prints))
		to_chat(user, span_notice("I find nothing of note on [evidence]."))
		return
	// One line each in the book, so later looks only add what is new
	var/list/book_lines = list()
	for(var/deed in deeds)
		book_lines += "It was [deed]."
	var/opener = "This is \a [evidence][length(deeds) ? ", it was [english_list(deeds)]" : ""]."
	if(is_body)
		opener = body.get_body_opener()
		clues = book_lines + clues
		book_lines = list(opener)
	var/list/findings = list("<b>[opener]</b>")
	for(var/clue in clues)
		findings += html_encode(clue)
	for(var/print in prints)
		findings += "A print: [describe_fingerprint(print)] ([describe_case_age(prints[print])])."
	to_chat(user, span_info(findings.Join("<br>")))
	var/obj/item/casebook/casebook = locate() in user.GetAllContents()
	casebook?.record_scene(evidence, book_lines + clues, prints, user)

/// One place or thing written up in a casebook.
/datum/case_scene
	/// What it was and where
	var/title
	/// When it was last studied
	var/time
	/// Lines found there, plain text
	var/list/clues
	/// print = round time left
	var/list/prints
	/// So a second look updates the same scene
	var/datum/weakref/evidence_ref

/obj/item/casebook
	name = "casebook"
	desc = "A thief-taker's book of scenes, prints and names. Press it to a bare hand to take a print."
	icon = 'icons/roguetown/items/books.dmi'
	icon_state = "basic_book_0"
	slot_flags = ITEM_SLOT_HIP
	w_class = WEIGHT_CLASS_SMALL
	resistance_flags = FLAMMABLE
	dropshrink = 0.6
	grid_width = 32
	grid_height = 64
	/// Scenes studied, oldest first
	var/list/datum/case_scene/scenes = list()
	/// Prints taken from people, print = name they went by
	var/list/suspects = list()

/obj/item/casebook/Destroy()
	QDEL_LIST(scenes)
	return ..()

/// Adds or updates a scene, and checks it against known prints
/obj/item/casebook/proc/record_scene(atom/evidence, list/clues, list/prints, mob/living/user)
	var/datum/case_scene/scene
	for(var/datum/case_scene/known_scene as anything in scenes)
		if(known_scene.evidence_ref?.resolve() == evidence)
			scene = known_scene
			break
	if(!scene)
		scene = new
		scene.evidence_ref = WEAKREF(evidence)
		scenes += scene
		if(length(scenes) > CASE_SCENES_MAX)
			var/datum/case_scene/oldest = scenes[1]
			scenes -= oldest
			qdel(oldest)
	scene.title = "[evidence.name], [get_area_name(evidence)]"
	scene.time = STATION_TIME_PASSED()
	// Kept from earlier looks, so cleaning up after the book has it is too late
	scene.clues = clues | (scene.clues || list())
	scene.prints = prints | (scene.prints || list())
	to_chat(user, span_notice("I note it down in [src]."))
	for(var/print in prints)
		if(suspects[print])
			to_chat(user, span_boldnotice("One print matches [html_encode(suspects[print])]!"))

/obj/item/casebook/pre_attack(atom/target, mob/living/user, params)
	. = ..()
	if(. || !ishuman(target) || !HAS_TRAIT(user, TRAIT_THIEF_TAKER))
		return
	take_print(target, user)
	return TRUE

/// Takes a print and checks it against every scene
/obj/item/casebook/proc/take_print(mob/living/carbon/human/suspect, mob/living/user)
	if(!can_take_print(suspect, user))
		return
	user.visible_message(span_warning("[user] starts pressing [suspect]'s fingers to [src]."), span_notice("I start pressing [suspect]'s fingers to [src]."))
	if(!do_mob(user, suspect, 5 SECONDS, double_progress = TRUE) || !can_take_print(suspect, user))
		return
	var/print = suspect.get_fingerprint()
	if(!print)
		return
	suspects[print] = suspect.get_visible_name()
	to_chat(user, span_notice("I take a clean print: [describe_fingerprint(print)]."))
	var/matched = FALSE
	for(var/datum/case_scene/scene as anything in scenes)
		if(print in scene.prints)
			matched = TRUE
			to_chat(user, span_boldnotice("It matches a print from [html_encode(scene.title)]!"))
	if(!matched)
		to_chat(user, span_notice("It matches nothing in [src]."))

/// Needs a bare hand
/obj/item/casebook/proc/can_take_print(mob/living/carbon/human/suspect, mob/living/user)
	if(!suspect.get_num_arms(FALSE))
		to_chat(user, span_warning("There is no hand to take a print from."))
		return FALSE
	if(suspect.gloves)
		to_chat(user, span_warning("Their hands need to be bare."))
		return FALSE
	return TRUE

/obj/item/casebook/attack_self(mob/user)
	. = ..()
	if(!user.is_literate())
		to_chat(user, span_warning("I can't make sense of these scribbles."))
		return
	var/list/page = list("<h3>Scenes</h3>")
	if(!length(scenes))
		page += "Nothing yet."
	for(var/datum/case_scene/scene as anything in scenes)
		page += "<b>[html_encode(scene.title)]</b> (seen [time2text(scene.time, "hh:mm", 0)] in)<ul>"
		for(var/clue in scene.clues)
			page += "<li>[html_encode(clue)]</li>"
		for(var/print in scene.prints)
			page += "<li>Print: [describe_fingerprint(print)]. <b>[suspects[print] ? html_encode(suspects[print]) : "Unknown hand"]</b></li>"
		page += "</ul>"
	page += "<h3>Prints taken</h3>"
	if(!length(suspects))
		page += "None yet."
	for(var/print in suspects)
		page += "<b>[html_encode(suspects[print])]</b>: [describe_fingerprint(print)]<br>"
	var/datum/browser/popup = new(user, "casebook", "Casebook", 480, 600)
	popup.set_content(page.Join())
	popup.open()

#undef CASE_PRINTS_SHOWN
#undef CASE_SCENES_MAX
