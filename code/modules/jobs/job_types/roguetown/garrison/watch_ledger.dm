//Crime reports, arrests and warrants, all kept in one ledger the whole Watch shares
#define WATCH_REPORTS_MAX 30
#define WATCH_CLOSED_MAX 30
#define WATCH_ARRESTS_SHOWN 30
#define WARRANT_LIFETIME (30 MINUTES)
/// Pause after each line of the arrest speech
#define ARREST_LINE_TIME (3 SECONDS)
/// How far they can drift from where the speech began
#define ARREST_FLEE_RANGE 3
/// How far the watchman can be and still be heard
#define ARREST_HEARING_RANGE 7

GLOBAL_DATUM_INIT(watch_ledger, /datum/watch_ledger, new)

/// Day and time for the ledger
/proc/get_ledger_time()
	return "Dae [GLOB.dayspassed], [station_time_timestamp("hh:mm")]"

/// One crime report
/datum/watch_report
	/// Case number
	var/number
	/// Picked from a list
	var/crime
	/// Already html encoded
	var/place
	/// Already html encoded
	var/details
	/// Name they signed with, or "Anonymous"
	var/reporter
	/// When it was reported
	var/made_at
	/// Name of the watchman on the case
	var/taken_by
	/// Who closed it
	var/closed_by
	/// When it was closed
	var/closed_at
	/// How it ended, already html encoded
	var/closing_note

/// The part of the ledger entry open and closed cases share
/datum/watch_report/proc/get_entry_text()
	return "<b>No. [number], [crime]</b> ([made_at])<br>Where: [place]<br>[details]<br><i>Signed: [html_encode(reporter)]</i><br>"

/// One booked prisoner
/datum/watch_arrest
	/// Their real name
	var/prisoner_name
	/// Already html encoded
	var/crime
	/// Already html encoded
	var/sentence
	/// Who booked them
	var/officer_name
	/// When they were booked
	var/made_at
	/// Who let them go, null while held
	var/released_by
	/// Who signed the warrant, null if there was none
	var/warrant_signer

/// The ledger itself
/datum/watch_ledger
	/// Open ones, newest first
	var/list/datum/watch_report/reports = list()
	/// Closed ones, newest first
	var/list/datum/watch_report/closed_reports = list()
	/// Every booking, oldest first
	var/list/datum/watch_arrest/arrests = list()
	/// Signed and waiting ones
	var/list/datum/watch_request/warrant/warrants = list()
	/// Reports made so far, for numbering
	var/report_count = 0
	/// People outlawed by a warrant, name = TRUE if they had the trait before it, like bandits
	var/list/warrant_outlaws = list()
	/// Places with a town key, label = lock hash. Built on first use
	var/list/key_places
	/// Claimed homes, label = lock hash
	var/list/homes = list()

/// Only the Watch and the Marshal
/datum/watch_ledger/proc/can_read(mob/living/carbon/human/reader)
	if(!istype(reader) || reader.stat != CONSCIOUS)
		return FALSE
	return HAS_TRAIT(reader, TRAIT_CITY_WATCH) || reader.job == "Marshal"

/// Opens the ledger window
/datum/watch_ledger/proc/show_page(mob/living/carbon/human/reader)
	if(!can_read(reader))
		return
	var/is_watch = HAS_TRAIT(reader, TRAIT_CITY_WATCH)
	var/list/page = list("<h3>Crime reports</h3>")
	if(!length(reports))
		page += "Nothing reported.<br>"
	for(var/datum/watch_report/report as anything in reports)
		page += report.get_entry_text()
		page += report.taken_by ? "On the case: [html_encode(report.taken_by)]" : "Nobody is on the case."
		if(is_watch)
			if(!report.taken_by)
				page += " <a href='?src=[REF(src)];take_report=[REF(report)]'>Take the case</a>"
			page += " <a href='?src=[REF(src)];close_report=[REF(report)]'>Close the case</a>"
		page += "<hr>"
	page += "<h3>Closed cases</h3>"
	if(!length(closed_reports))
		page += "No closed cases.<br>"
	for(var/datum/watch_report/report as anything in closed_reports)
		page += report.get_entry_text()
		if(report.taken_by)
			page += "On the case: [html_encode(report.taken_by)]<br>"
		page += "<b>Outcome:</b> [report.closing_note]<br><i>Closed by [html_encode(report.closed_by)], [report.closed_at]</i><hr>"
	page += "<h3>Warrants</h3>"
	var/any_warrant = FALSE
	for(var/datum/watch_request/warrant/warrant as anything in warrants)
		if(!warrant.approved)
			continue
		any_warrant = TRUE
		page += "<b>[warrant.door_hash ? "Search" : "Arrest"]: [html_encode(warrant.target_name)]</b><br>For: [warrant.reason]<br>[warrant.seized_goods ? "To seize: [warrant.seized_goods]<br>" : ""]<i>Signed by [html_encode(warrant.signed_by)], good [warrant.door_hash ? "for [DisplayTimeText(COOLDOWN_TIMELEFT(warrant, expires_in), 60)]" : "until they are booked"]</i> <a href='?src=[REF(src)];tear_warrant=[REF(warrant)]'>Tear it up</a><hr>"
	if(!any_warrant)
		page += "No warrants.<br>"
	if(is_watch)
		page += "<a href='?src=[REF(src)];ask_warrant=1'>Ask for a warrant</a> <a href='?src=[REF(src)];serve_warrant=1'>Serve an arrest warrant</a><br>"
	page += "<h3>Arrests</h3>"
	if(is_watch)
		page += "<a href='?src=[REF(src)];book_prisoner=1'>Book a prisoner</a><hr>"
	if(!length(arrests))
		page += "Nobody was arrested yet.<br>"
	for(var/index in length(arrests) to max(1, length(arrests) - WATCH_ARRESTS_SHOWN + 1) step -1)
		var/datum/watch_arrest/arrest = arrests[index]
		var/total = length(get_arrests(arrest.prisoner_name))
		page += "<b>[html_encode(arrest.prisoner_name)]</b>[total > 1 ? " (arrested [total] times)" : ""]<br>Crime: [arrest.crime]<br>Sentence: [arrest.sentence]<br><i>[arrest.made_at], by [html_encode(arrest.officer_name)]</i><br>"
		if(arrest.warrant_signer)
			page += "<i>By warrant, signed by [html_encode(arrest.warrant_signer)]</i><br>"
		if(arrest.released_by)
			page += "Released by [html_encode(arrest.released_by)]."
		else
			page += "Still held."
			if(is_watch)
				page += " <a href='?src=[REF(src)];release=[REF(arrest)]'>Mark as released</a>"
		page += "<hr>"
	var/datum/browser/popup = new(reader, "watch_ledger", "Watch Ledger", 480, 640)
	popup.set_content(page.Join())
	popup.open()

/datum/watch_ledger/Topic(href, list/href_list)
	. = ..()
	var/mob/living/carbon/human/reader = usr
	if(!can_read(reader))
		return
	if(href_list["tear_warrant"])
		var/datum/watch_request/warrant/warrant = locate(href_list["tear_warrant"]) in warrants
		if(warrant?.approved)
			notify_watch(span_notice("[reader.real_name] tore up the warrant for [warrant.target_name]."))
			log_game("WATCH: [key_name(reader)] tore up the warrant for [warrant.target_name]")
			warrant.close()
		show_page(reader)
		return
	if(!HAS_TRAIT(reader, TRAIT_CITY_WATCH))
		return
	if(href_list["take_report"])
		var/datum/watch_report/report = locate(href_list["take_report"]) in reports
		if(report && !report.taken_by)
			report.taken_by = reader.real_name
			notify_watch(span_notice("[reader.real_name] took case No. [report.number], [report.crime]."))
	else if(href_list["close_report"])
		var/datum/watch_report/report = locate(href_list["close_report"]) in reports
		if(report)
			var/note = stripped_input(reader, "How did case No. [report.number], [report.crime], end?", "CLOSE THE CASE", "", 300)
			if(note && can_read(reader))
				close_report(report, reader, note)
	else if(href_list["release"])
		var/datum/watch_arrest/arrest = locate(href_list["release"]) in arrests
		if(arrest && !arrest.released_by)
			arrest.released_by = reader.real_name
			notify_watch(span_notice("[reader.real_name] marked [arrest.prisoner_name] as released."))
	else if(href_list["book_prisoner"])
		reader.book_prisoner()
	else if(href_list["ask_warrant"])
		reader.ask_warrant()
	else if(href_list["serve_warrant"])
		reader.serve_warrant()
	show_page(reader)

//Reports
/// Files a new report and tells the Watch
/datum/watch_ledger/proc/add_report(crime, place, details, reporter)
	var/datum/watch_report/report = new
	report_count++
	report.number = report_count
	report.crime = crime
	report.place = place
	report.details = details
	report.reporter = reporter
	report.made_at = get_ledger_time()
	reports.Insert(1, report)
	if(length(reports) > WATCH_REPORTS_MAX)
		reports.Cut(WATCH_REPORTS_MAX + 1)
	notify_watch(span_userdanger("A crime was reported! No. [report.number], [crime]. Where: [place]. The Watch Ledger has the rest."))
	return report

/// Moves a report to the closed cases, note and all
/datum/watch_ledger/proc/close_report(datum/watch_report/report, mob/living/carbon/human/watchman, note)
	if(!(report in reports))
		return
	reports -= report
	report.closed_by = watchman.real_name
	report.closed_at = get_ledger_time()
	report.closing_note = note
	closed_reports.Insert(1, report)
	if(length(closed_reports) > WATCH_CLOSED_MAX)
		closed_reports.Cut(WATCH_CLOSED_MAX + 1)
	notify_watch(span_notice("[watchman.real_name] closed case No. [report.number], [report.crime]. Outcome: [note]"))
	log_game("WATCH: [key_name(watchman)] closed report No. [report.number] ([note])")

/mob/living/carbon/human
	COOLDOWN_DECLARE(crime_report_cooldown)
	COOLDOWN_DECLARE(watch_warrant_cooldown)

/// Asks what happened and files it
/obj/structure/roguemachine/noticeboard/proc/report_crime(mob/living/carbon/human/reporter)
	if(!COOLDOWN_FINISHED(reporter, crime_report_cooldown))
		to_chat(reporter, span_warning("I only just left a report. The Watch needs time to read it."))
		return
	var/crime = input(reporter, "What happened?", "REPORT A CRIME") as null|anything in list("Theft", "Break-in", "Assault", "Murder", "Missing person", "Something else")
	if(!crime)
		return
	var/place = stripped_input(reporter, "Where did it happen?", "REPORT A CRIME", "", 60)
	if(!place)
		return
	var/details = stripped_input(reporter, "What should the Watch know?", "REPORT A CRIME", "", 300)
	if(!details)
		return
	var/signature = alert(reporter, "Will you sign it?", "REPORT A CRIME", "Sign my name", "Stay anonymous", "Never mind")
	if(signature != "Sign my name" && signature != "Stay anonymous")
		return
	if(!reporter.canUseTopic(src, BE_CLOSE) || !COOLDOWN_FINISHED(reporter, crime_report_cooldown))
		return
	COOLDOWN_START(reporter, crime_report_cooldown, 3 MINUTES)
	GLOB.watch_ledger.add_report(crime, place, details, signature == "Sign my name" ? reporter.real_name : "Anonymous")
	playsound(loc, 'sound/foley/dropsound/paper_drop.ogg', 50, FALSE, -1)
	to_chat(reporter, span_notice("I leave my report for the Watch."))
	log_game("WATCH: [key_name(reporter)] reported a crime ([signature]): [crime], [place], [details]")

//Arrests
/// Every arrest under this name
/datum/watch_ledger/proc/get_arrests(prisoner_name)
	var/list/found = list()
	for(var/datum/watch_arrest/arrest as anything in arrests)
		if(arrest.prisoner_name == prisoner_name)
			found += arrest
	return found

/// Books them, settles their warrant and lifts the outlawing
/datum/watch_ledger/proc/add_arrest(mob/living/carbon/human/prisoner, mob/living/carbon/human/officer, crime, sentence)
	var/datum/watch_arrest/arrest = new
	arrest.prisoner_name = prisoner.real_name
	arrest.crime = crime
	arrest.sentence = sentence
	arrest.officer_name = officer.real_name
	arrest.made_at = get_ledger_time()
	arrests += arrest
	var/datum/watch_request/warrant/warrant = find_warrant(prisoner)
	if(warrant)
		arrest.warrant_signer = warrant.signed_by
		warrant.close()
	lift_outlaw(prisoner)
	var/total = length(get_arrests(prisoner.real_name))
	notify_watch(span_notice("[officer.real_name] booked [prisoner.real_name] for: [crime]. Sentence: [sentence].[total > 1 ? " That makes [total] arrests." : ""]"))
	to_chat(prisoner, span_userdanger("The Watch books me for: [crime]. My sentence: [sentence]."))
	log_game("WATCH: [key_name(officer)] booked [key_name(prisoner)] for [crime], sentence [sentence]")
	return arrest

/// Why this person can't be booked, null if they can
/mob/living/carbon/human/proc/get_booking_refusal(mob/living/carbon/human/prisoner)
	if(QDELETED(prisoner) || !Adjacent(prisoner))
		return "They are too far away."
	if(prisoner.get_face_name(null) != prisoner.real_name)
		return "I can't make out who they are."
	var/area/rogue/prisoner_area = get_area(prisoner)
	if(!prisoner.handcuffed && !(istype(prisoner_area) && prisoner_area.cell_area))
		return "They must be tied up or in a cell."
	for(var/datum/watch_arrest/arrest as anything in GLOB.watch_ledger.get_arrests(prisoner.real_name))
		if(!arrest.released_by)
			return "The ledger already has them as held."

/// Books someone next to us
/mob/living/carbon/human/proc/book_prisoner()
	var/list/prisoners = list()
	for(var/mob/living/carbon/human/prisoner in view(1, src))
		if(prisoner != src && !get_booking_refusal(prisoner))
			prisoners[prisoner.real_name] = prisoner
	if(!length(prisoners))
		to_chat(src, span_warning("Nobody here can be booked. They must be next to me, tied up or in a cell, with their face bare."))
		return
	var/chosen_name = input(src, "Who did we catch?", "BOOK A PRISONER") as null|anything in prisoners
	if(!chosen_name)
		return
	var/mob/living/carbon/human/prisoner = prisoners[chosen_name]
	var/crime = stripped_input(src, "What did they do?", "BOOK A PRISONER", html_decode(GLOB.watch_ledger.find_warrant(prisoner)?.reason), 200)
	if(!crime)
		return
	var/sentence = stripped_input(src, "What is their sentence?", "BOOK A PRISONER", "Awaiting judgement", 120)
	if(!sentence || stat != CONSCIOUS)
		return
	var/refusal = get_booking_refusal(prisoner)
	if(refusal)
		to_chat(src, span_warning(refusal))
		return
	GLOB.watch_ledger.add_arrest(prisoner, src, crime, sentence)

//Warrants
/// An arrest or search warrant
/datum/watch_request/warrant
	name = "warrant"
	/// Covers every door this key opens, null if it's for a person
	var/door_hash
	/// What a search warrant lets them seize, already html encoded
	var/seized_goods
	/// Name of whoever signed it
	var/signed_by
	/// Time left on a search warrant
	COOLDOWN_DECLARE(expires_in)
	/// Stops it being read over and over
	COOLDOWN_DECLARE(serve_cooldown)
	/// Where they stood when the speech began, null when nobody is reading
	var/turf/speech_spot
	/// The watchman reading it
	var/mob/living/carbon/human/speaker

/datum/watch_request/warrant/New(mob/living/carbon/human/new_officer, mob/living/carbon/human/new_target, new_reason, place, place_hash)
	. = ..()
	if(place_hash)
		door_hash = place_hash
		target_name = place
	GLOB.watch_ledger.warrants += src

/datum/watch_request/warrant/close()
	end_speech()
	GLOB.watch_ledger.warrants -= src
	return ..()

/// Outlaws them until they are booked, with a softer notice than make_outlaw
/datum/watch_request/warrant/proc/declare_outlaw()
	if(target_name in GLOB.outlawed_players)
		return
	GLOB.watch_ledger.warrant_outlaws[target_name] = HAS_TRAIT(target, TRAIT_OUTLAW)
	GLOB.outlawed_players += target_name
	ADD_TRAIT(target, TRAIT_OUTLAW, TRAIT_GENERIC)
	SScrediticons.queue_wanted_capture(target)
	priority_announce("[target_name] is wanted for arrest by the City Watch for: [reason]. They are to be taken alive.", "A Warrant Is Signed", 'sound/misc/royal_decree2.ogg', "Captain")

/// Booking is the only thing that undoes declare_outlaw
/datum/watch_ledger/proc/lift_outlaw(mob/living/carbon/human/prisoner)
	var/prisoner_name = prisoner.real_name
	if(!(prisoner_name in warrant_outlaws))
		return
	var/was_outlaw = warrant_outlaws[prisoner_name]
	warrant_outlaws -= prisoner_name
	// The throne might have pardoned them already
	if(!(prisoner_name in GLOB.outlawed_players))
		return
	GLOB.outlawed_players -= prisoner_name
	if(!was_outlaw)
		REMOVE_TRAIT(prisoner, TRAIT_OUTLAW, TRAIT_GENERIC)
	priority_announce("[prisoner_name] was arrested by the City Watch and is no longer an outlaw.", "An Arrest Is Made", 'sound/misc/royal_decree.ogg', "Captain")

/// Reads it out. They can come quietly or not
/datum/watch_request/warrant/proc/serve(mob/living/carbon/human/watchman)
	COOLDOWN_START(src, serve_cooldown, 1 MINUTES)
	watchman.visible_message(span_danger("[watchman] reads out a warrant for the arrest of [target]!"), span_notice("I read out the warrant for [target]."))
	to_chat(target, span_userdanger("I am under arrest for: [reason]. It is signed by [signed_by]."))
	to_chat(target, span_warning("If I run or attack them before they finish, guilt will weigh on my legs."))
	log_game("WATCH: [key_name(watchman)] served a warrant to [key_name(target)]")
	if(!give_speech(watchman))
		return
	var/choice = tgui_alert(target, "[watchman.real_name] of the Watch arrests you for: [html_decode(reason)]. Come quietly and you yield on the spot. Resist, or say nothing, and the whole Watch will know.", "ARREST WARRANT", list("Come quietly", "Resist"), 20 SECONDS, FALSE)
	answer(choice)

/// Speaks the warrant aloud. TRUE if they stayed for all of it
/datum/watch_request/warrant/proc/give_speech(mob/living/carbon/human/watchman)
	var/list/speech = list(
		"[target_name]! By warrant of [signed_by], you are under arrest!",
		"You stand accused of this: [html_decode(reason)]",
		"Come quietly, and you will answer to the law and not to my mace.",
		"Run, and the whole Watch will be at your heels. What say you?",
	)
	speech_spot = get_turf(target)
	speaker = watchman
	RegisterSignal(target, COMSIG_MOVABLE_MOVED, PROC_REF(check_flight))
	RegisterSignal(target, COMSIG_MOB_KICKED, PROC_REF(check_kick))
	speaker.AddElement(/datum/element/relay_attackers)
	RegisterSignal(speaker, list(COMSIG_ATOM_WAS_ATTACKED, COMSIG_MOB_ATTACKED_BY_BITE), PROC_REF(check_attack))
	for(var/line in speech)
		watchman.say(line, forced = "arrest warrant")
		sleep(ARREST_LINE_TIME)
		// They ran or fought, or the warrant is gone
		if(!speech_spot)
			return FALSE
		if(!can_be_heard(watchman))
			end_speech()
			to_chat(target, span_notice("The warrant was never read to the end."))
			if(!QDELETED(watchman))
				to_chat(watchman, span_warning("I didn't get to finish reading the warrant."))
			return FALSE
	end_speech()
	return TRUE

/// The watchman has to stay close and awake
/datum/watch_request/warrant/proc/can_be_heard(mob/living/carbon/human/watchman)
	if(QDELETED(watchman) || watchman.stat != CONSCIOUS)
		return FALSE
	return watchman.z == target.z && get_dist(watchman, target) <= ARREST_HEARING_RANGE

/// Stops watching what they do
/datum/watch_request/warrant/proc/end_speech()
	if(!speech_spot)
		return
	speech_spot = null
	UnregisterSignal(target, list(COMSIG_MOVABLE_MOVED, COMSIG_MOB_KICKED))
	UnregisterSignal(speaker, list(COMSIG_ATOM_WAS_ATTACKED, COMSIG_MOB_ATTACKED_BY_BITE))
	speaker = null

/// Did they walk out on the speech. Being dragged off doesnt count
/datum/watch_request/warrant/proc/check_flight()
	SIGNAL_HANDLER
	if(target.pulledby || target.stat != CONSCIOUS)
		return
	var/turf/target_turf = get_turf(target)
	if(target_turf?.z == speech_spot.z && get_dist(target_turf, speech_spot) <= ARREST_FLEE_RANGE)
		return
	end_speech()
	INVOKE_ASYNC(src, PROC_REF(defy_speech), "Run")

/// Did the suspect go for whoever is reading. Friends of theirs dont count
/datum/watch_request/warrant/proc/check_attack(mob/living/victim, mob/living/attacker)
	SIGNAL_HANDLER
	if(attacker != target)
		return
	end_speech()
	INVOKE_ASYNC(src, PROC_REF(defy_speech), "Attack")

/// Kicks only tell us through the one kicking
/datum/watch_request/warrant/proc/check_kick(mob/living/kicker, mob/living/victim)
	SIGNAL_HANDLER
	if(victim && victim == speaker)
		check_attack(victim, kicker)

/// Slows them down and counts as resisting
/datum/watch_request/warrant/proc/defy_speech(choice)
	target.apply_status_effect(/datum/status_effect/debuff/defied_arrest)
	answer(choice)

/datum/status_effect/debuff/defied_arrest
	id = "defied_arrest"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/defied_arrest
	effectedstats = list(STATKEY_SPD = -3)
	duration = 20 SECONDS

/atom/movable/screen/alert/status_effect/debuff/defied_arrest
	name = "Defying the Law"
	desc = "I wouldn't hear my warrant out. My legs feel like lead."
	icon_state = "restrained"

/// What they do once it is read, or instead of hearing it out
/datum/watch_request/warrant/proc/answer(choice)
	if(closed || target.stat != CONSCIOUS)
		return
	if(choice == "Come quietly")
		target.visible_message(span_notice("[target] comes quietly."), span_notice("I come quietly."))
		target.submit(TRUE)
		return
	if(choice == "Run")
		target.visible_message(span_danger("[target] runs from the warrant!"), span_userdanger("I run from the warrant! My legs feel heavy."))
	else if(choice == "Attack")
		target.visible_message(span_danger("[target] attacks instead of hearing the warrant!"), span_userdanger("I attack instead of hearing them out! My legs feel heavy."))
	else
		target.visible_message(span_danger("[target] refuses to come quietly!"), span_userdanger("I refuse to come quietly!"))
	// Saying nothing at all stays quiet
	if(choice)
		var/static/list/parting_words = list(
			"You'll never take me alive!",
			"Catch me if you can, tin-heads!",
			"Tell it to the rats!",
			"I've done nothing wrong! Nothing you can prove!",
			"That's not even my name!",
			"Your warrant isn't worth the parchment!",
			"Not todae, watchman!",
			"You'll have to be faster than that!",
			"I have somewhere else to be!",
			"Hang your own self!",
		)
		target.say(pick(parting_words), forced = "resisting arrest")
	notify_watch(span_userdanger("[target_name] is resisting arrest at [get_area_name(target)]!"))

/datum/watch_request/warrant/get_request_text()
	if(door_hash)
		return "[officer.real_name] of the Watch asks for a search warrant on [target_name], to seize: [html_decode(seized_goods)]. Reason: [html_decode(reason)]. The Watch could break down every door that key opens for the next [DisplayTimeText(WARRANT_LIFETIME)]."
	return "[officer.real_name] of the Watch asks for an arrest warrant on [target_name] for: [html_decode(reason)]. Signing it declares them an outlaw until they are booked. The Watch could search them faster and break into their home."

/datum/watch_request/warrant/approve(mob/living/carbon/human/noble)
	. = ..()
	signed_by = noble.real_name
	notify_watch(span_userdanger("[signed_by] signed [door_hash ? "a search" : "an arrest"] warrant for [target_name]. [door_hash ? "To seize: [seized_goods]. " : ""]Reason: [reason]."))
	if(!door_hash)
		declare_outlaw()
		to_chat(target, span_userdanger("There is a warrant out for my arrest! I am accused of: [reason]. It is signed by [signed_by]."))
		to_chat(target, span_warning("The Watch can search me and break into my home. I will be an outlaw until they book me."))
		return
	COOLDOWN_START(src, expires_in, WARRANT_LIFETIME)
	addtimer(CALLBACK(src, PROC_REF(expire)), WARRANT_LIFETIME)
	if(officer)
		officer.put_in_hands(new /obj/item/paper/scroll/search_warrant(get_turf(officer), src))
		to_chat(officer, span_notice("I have the signed warrant in writing, [officer == noble ? "to hand to the Watch" : "to show at the door"]."))

/// Written copy of a search warrant, only for show. The ledger is what counts
/obj/item/paper/scroll/search_warrant
	name = "search warrant"
	desc = "A signed warrant of the City Watch."
	slot_flags = ITEM_SLOT_HIP

/obj/item/paper/scroll/search_warrant/Initialize(mapload, datum/watch_request/warrant/warrant)
	. = ..()
	if(!warrant)
		return
	info = "<center><h3>SEARCH WARRANT</h3></center><hr>By this warrant the City Watch may enter and search <b>[html_encode(warrant.target_name)]</b>.<br><br><b>To be seized:</b> [warrant.seized_goods]<br><b>Reason:</b> [warrant.reason]<br><br>[warrant.officer.real_name == warrant.signed_by ? "" : "Asked for by [html_encode(warrant.officer.real_name)] of the City Watch.<br>"]Signed by <b>[html_encode(warrant.signed_by)]</b>.<br><br><i>Good for [DisplayTimeText(WARRANT_LIFETIME)] from signing.</i>"
	update_icon_state()

/obj/item/paper/scroll/search_warrant/update_icon_state()
	. = ..()
	if(!mailer)
		name = initial(name)

/// Ends a search warrant that ran its time
/datum/watch_request/warrant/proc/expire()
	if(closed)
		return
	notify_watch(span_warning("The warrant for [target_name] ran out."))
	close()

/// Warrant for this person or lock, signed or not
/datum/watch_ledger/proc/find_warrant(mob/living/carbon/human/suspect, door_hash)
	RETURN_TYPE(/datum/watch_request/warrant)
	for(var/datum/watch_request/warrant/warrant as anything in warrants)
		if((suspect && warrant.target == suspect) || (door_hash && warrant.door_hash == door_hash))
			return warrant

/// TRUE if this watchman holds a signed warrant for the person
/datum/watch_ledger/proc/can_search(mob/living/watchman, mob/suspect)
	if(!HAS_TRAIT(watchman, TRAIT_CITY_WATCH) || !ishuman(suspect))
		return FALSE
	return find_warrant(suspect)?.approved

/// TRUE if this watchman holds a signed warrant for the door
/datum/watch_ledger/proc/can_break_in(mob/living/watchman, obj/structure/mineral_door/door)
	if(!HAS_TRAIT(watchman, TRAIT_CITY_WATCH) || !door.lockhash)
		return FALSE
	for(var/datum/watch_request/warrant/warrant as anything in warrants)
		if(warrant.approved && (warrant.door_hash == door.lockhash || warrant.target?.home_lock == door.lockhash))
			return TRUE
	return FALSE

/// Keys that open a door in town, as label = lock hash. Places outside town and in the manor stay off it
/datum/watch_ledger/proc/get_key_places()
	if(key_places)
		return key_places
	// Locks no warrant can name
	var/static/list/barred_locks = list(
		"manor", "royal", "knight", "sheriff", "vault", "armory", "priest", "keeper2", "cphysician",
		"guestroom1", "guestroom2", "guestroom3",
		"counsil1", "counsil2", "counsil3",
		"BaronManor", "BaronManorGuest",
	)
	var/static/list/manor_areas = typecacheof(list(/area/rogue/indoors/town/manor, /area/rogue/under/town/basement/keep))
	var/list/town_locks = list()
	for(var/obj/structure/mineral_door/door in world)
		if(!door.lockid || !door.lockhash || town_locks[door.lockid] || (door.lockid in barred_locks))
			continue
		var/area/rogue/door_area = get_area(door)
		if(istype(door_area) && door_area.town_area && !is_type_in_typecache(door_area, manor_areas))
			town_locks[door.lockid] = door
	key_places = list()
	for(var/obj/item/roguekey/key_type as anything in subtypesof(/obj/item/roguekey))
		var/key_lock = initial(key_type.lockid)
		var/obj/structure/mineral_door/door = key_lock ? town_locks[key_lock] : null
		if(!door)
			continue
		town_locks -= door.lockid
		add_place(key_places, "[initial(key_type.name)] ([get_area_name(door)])", door.lockhash)
	sortTim(key_places, GLOBAL_PROC_REF(cmp_text_asc))
	return key_places

/// Adds a place without overwriting one of the same name
/datum/watch_ledger/proc/add_place(list/places, label, lockhash)
	var/unique_label = label
	var/copies = 1
	while(places[unique_label])
		copies++
		unique_label = "[label] [copies]"
	places[unique_label] = lockhash

/// Writes up a warrant for signing
/mob/living/carbon/human/proc/ask_warrant()
	if(!COOLDOWN_FINISHED(src, watch_warrant_cooldown))
		to_chat(src, span_warning("I asked for a warrant only a moment ago."))
		return
	var/mob/living/carbon/human/suspect
	var/place
	var/place_hash
	switch(alert(src, "What is the warrant for?", "WARRANT", "Arrest a person", "Search a building", "Never mind"))
		if("Arrest a person")
			var/suspect_name = html_decode(stripped_input(src, "What is their full name?", "WARRANT", "", MAX_NAME_LEN))
			if(!suspect_name)
				return
			for(var/mob/living/carbon/human/person in GLOB.human_list)
				if(person != src && person.mind && LOWER_TEXT(person.real_name) == LOWER_TEXT(suspect_name))
					suspect = person
					break
			if(!suspect)
				to_chat(src, span_warning("Nobody in the city goes by that name."))
				return
			if(suspect.is_current_ruler())
				to_chat(src, span_warning("No warrant reaches the ruler."))
				return
		if("Search a building")
			var/list/places = GLOB.watch_ledger.homes + GLOB.watch_ledger.get_key_places()
			if(!length(places))
				to_chat(src, span_warning("There is no such place in town."))
				return
			place = input(src, "Which place? Homes are listed by owner, the rest by their key.", "WARRANT") as null|anything in places
			if(!place)
				return
			place_hash = places[place]
		else
			return
	if(GLOB.watch_ledger.find_warrant(suspect, place_hash))
		to_chat(src, span_warning("There already is a warrant for that, signed or waiting."))
		return
	var/seized_goods
	if(place_hash)
		seized_goods = stripped_input(src, "What are we there to seize? It will be written on the warrant.", "WARRANT", "", 120)
		if(!seized_goods)
			return
	var/reason = stripped_input(src, "Why do we need it?", "WARRANT", "", 200)
	if(!reason || stat != CONSCIOUS || (!place_hash && QDELETED(suspect)))
		return
	if(!COOLDOWN_FINISHED(src, watch_warrant_cooldown) || GLOB.watch_ledger.find_warrant(suspect, place_hash))
		return
	var/datum/watch_request/warrant/warrant = new(src, suspect, reason, place, place_hash)
	warrant.seized_goods = seized_goods
	// The Marshal and the ruler sign their own
	if(job == "Marshal" || is_current_ruler())
		COOLDOWN_START(src, watch_warrant_cooldown, 2 MINUTES)
		to_chat(src, span_notice("I sign the warrant. The Watch will see to it."))
		warrant.approve(src)
		return
	if(!warrant.request_approval())
		return
	COOLDOWN_START(src, watch_warrant_cooldown, 2 MINUTES)
	to_chat(src, span_notice("I ask for a warrant. It needs [warrant.get_signer_names()] to sign it."))

/// For the Marshal and the ruler, needs nobody elses signature
/mob/living/carbon/human/proc/issue_warrant()
	set name = "Issue Warrant"
	set category = "RoleUnique.Voice of Command"
	if(stat != CONSCIOUS)
		return
	// Old dukes and regents keep the verb
	if(job != "Marshal" && !is_current_ruler())
		to_chat(src, span_warning("My signature means nothing to the Watch anymore."))
		return
	ask_warrant()

/// Reads a signed warrant to someone next to us
/mob/living/carbon/human/proc/serve_warrant()
	set name = "Serve Warrant"
	set category = "RoleUnique.Voice of Command"
	if(stat != CONSCIOUS)
		return
	var/list/suspects = list()
	for(var/mob/living/carbon/human/suspect in view(1, src))
		if(GLOB.watch_ledger.can_search(src, suspect) && suspect.stat == CONSCIOUS && suspect.get_face_name(null) == suspect.real_name)
			suspects[suspect.real_name] = suspect
	if(!length(suspects))
		to_chat(src, span_warning("Nobody next to me has a warrant out for them, or I can't see their face."))
		return
	var/chosen_name = suspects[1]
	if(length(suspects) > 1)
		chosen_name = input(src, "Who is under arrest?", "SERVE WARRANT") as null|anything in suspects
	var/mob/living/carbon/human/suspect = suspects[chosen_name]
	if(QDELETED(suspect) || stat != CONSCIOUS || !Adjacent(suspect))
		return
	var/datum/watch_request/warrant/warrant = GLOB.watch_ledger.find_warrant(suspect)
	if(!warrant?.approved)
		return
	if(!can_speak_vocal())
		to_chat(src, span_warning("I can't read it out like this."))
		return
	if(!COOLDOWN_FINISHED(warrant, serve_cooldown))
		to_chat(src, span_warning("They only just had it read to them."))
		return
	INVOKE_ASYNC(warrant, TYPE_PROC_REF(/datum/watch_request/warrant, serve), src)

/// Opens the ledger from anywhere
/mob/living/carbon/human/proc/open_watch_ledger()
	set name = "Watch Ledger"
	set category = "RoleUnique.Voice of Command"
	GLOB.watch_ledger.show_page(src)

#undef WATCH_REPORTS_MAX
#undef WATCH_CLOSED_MAX
#undef WATCH_ARRESTS_SHOWN
#undef WARRANT_LIFETIME
#undef ARREST_LINE_TIME
#undef ARREST_FLEE_RANGE
#undef ARREST_HEARING_RANGE
