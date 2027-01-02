#define DUCAL_RELATIONSHIP_MARRIED "Married"
#define DUCAL_RELATIONSHIP_POLYGAMOUS "Polygamous"
#define DUCAL_RELATIONSHIP_SINGLE "Single"
#define DUCAL_RELATIONSHIP_WIDOWED "Widowed"
#define DUCAL_AFFECTION_MEN "Men"
#define DUCAL_AFFECTION_WOMEN "Women"
#define DUCAL_AFFECTION_NONBINARY "Others"
#define DUCAL_HEIR_RELATIONSHIP_CHILDREN "Children"
#define DUCAL_HEIR_RELATIONSHIP_SIBLINGS "Siblings"
#define DUCAL_HEIR_RELATIONSHIP_NIECES_NEPHEWS "Nieces & Nephews"
#define DUCAL_HEIR_RELATIONSHIP_WARDS "Wards"
/// How long the ruler has to answer a consort before its auto accepted.
#define DUCAL_CONSORT_APPROVAL_TIMEOUT (2 MINUTES)
/// Suitor slots for a single or polygamous ruler.
#define DUCAL_SUITOR_SLOTS 3
/// Consort slots for a married ruler.
#define DUCAL_CONSORT_SLOTS_MARRIED 1
/// Consort slots for a polygamous ruler.
#define DUCAL_CONSORT_SLOTS_POLYGAMOUS 2

/// How the heirs are related to the ruler, a DUCAL_HEIR_RELATIONSHIP_* define. Null until a lineage is recorded.
GLOBAL_VAR(ducal_heir_relationship)
/// Mind of the ruler who recorded the lineage, for examine.
GLOBAL_VAR(ducal_lineage_ruler_mind)
/// The ruler's relationship status, a DUCAL_RELATIONSHIP_* define.
GLOBAL_VAR(ducal_relationship_status)
/// Goes up with each recorded lineage, so heirs are only told once.
GLOBAL_VAR_INIT(ducal_lineage_revision, 0)
/// Relationship statuses the ruler can pick.
GLOBAL_LIST_INIT(ducal_relationship_choices, list(DUCAL_RELATIONSHIP_MARRIED, DUCAL_RELATIONSHIP_POLYGAMOUS, DUCAL_RELATIONSHIP_SINGLE, DUCAL_RELATIONSHIP_WIDOWED))
/// Consort genders the ruler can pick.
GLOBAL_LIST_INIT(ducal_affection_choices, list(DUCAL_AFFECTION_MEN, DUCAL_AFFECTION_WOMEN, DUCAL_AFFECTION_NONBINARY))
/// Heir relationships the ruler can pick.
GLOBAL_LIST_INIT(ducal_heir_choices, list(DUCAL_HEIR_RELATIONSHIP_CHILDREN, DUCAL_HEIR_RELATIONSHIP_SIBLINGS, DUCAL_HEIR_RELATIONSHIP_NIECES_NEPHEWS, DUCAL_HEIR_RELATIONSHIP_WARDS))
/// Pronouns the ruler accepts from a consort.
GLOBAL_LIST_EMPTY(ducal_consort_pronouns)

/// The ruler's lineage menu, until they confirm it.
/mob/var/datum/ducal_lineage_menu/ducal_lineage_menu
/// The last lineage revision this heir was told about.
/mob/living/carbon/human/var/ducal_lineage_notified_revision = 0
/// Pending offer to take the ruler's surname.
/mob/living/carbon/human/var/datum/ducal_surname_offer/ducal_surname_offer
/// The ducal job spawn setup was queued for, so it only runs once.
/mob/living/carbon/human/var/ducal_spawn_setup_role
/// TRUE once class selection is done and lineage messages can show.
/mob/living/carbon/human/var/ducal_spawn_ready = FALSE

/// Queues ducal family setup after class selection.
/mob/living/carbon/human/proc/queue_ducal_spawn_setup()
	if(ducal_spawn_setup_role || !(job in list("Grand Duke", "Prince", "Consort")) || mind?.assigned_role != job)
		return
	ducal_spawn_setup_role = job
	// Let the class selection window close first.
	addtimer(CALLBACK(src, PROC_REF(finish_ducal_spawn_setup)), 1)

/// Opens the ruler's lineage menu, or offers heirs and consorts the surname.
/mob/living/carbon/human/proc/finish_ducal_spawn_setup()
	if(QDELETED(src) || job != ducal_spawn_setup_role || mind?.assigned_role != ducal_spawn_setup_role)
		return
	ducal_spawn_ready = TRUE
	switch(job)
		if("Grand Duke")
			open_ducal_lineage()
		if("Prince")
			RegisterSignal(src, COMSIG_MOB_LOGIN, PROC_REF(on_ducal_heir_login))
			notify_ducal_heir(src)
			offer_ducal_surname()
		if("Consort")
			offer_ducal_surname()

/// Catches a reconnecting heir up on the lineage.
/mob/living/carbon/human/proc/on_ducal_heir_login()
	SIGNAL_HANDLER
	notify_ducal_heir(src)

/// Offers the ruler's surname, replacing any earlier offer.
/mob/living/carbon/human/proc/offer_ducal_surname()
	if(ducal_surname_offer)
		qdel(ducal_surname_offer)
	ducal_surname_offer = new(src)
	ducal_surname_offer.show_prompt()

/// A chat prompt offering the ruler's surname.
/datum/ducal_surname_offer
	/// Who is being offered the surname.
	var/mob/living/carbon/human/owner
	/// The owner's job when offered. The offer lapses if it changes.
	var/role
	/// The ruler's surname, set once there is a ruler.
	var/surname
	/// TRUE once the owner was told to wait for a ruler.
	var/warned_waiting = FALSE

/datum/ducal_surname_offer/New(mob/living/carbon/human/new_owner)
	owner = new_owner
	role = owner.job
	RegisterSignal(owner, COMSIG_MOB_LOGIN, PROC_REF(on_login))
	RegisterSignal(owner, COMSIG_PARENT_QDELETING, PROC_REF(on_owner_deleted))
	RegisterSignal(SSdcs, COMSIG_TICKER_RULERMOB_SET, PROC_REF(on_ruler_set))

/datum/ducal_surname_offer/Destroy()
	if(owner)
		UnregisterSignal(owner, list(COMSIG_MOB_LOGIN, COMSIG_PARENT_QDELETING))
		if(owner.ducal_surname_offer == src)
			owner.ducal_surname_offer = null
		owner = null
	UnregisterSignal(SSdcs, COMSIG_TICKER_RULERMOB_SET)
	return ..()

/// Shows the prompt again on reconnect.
/datum/ducal_surname_offer/proc/on_login()
	SIGNAL_HANDLER
	show_prompt()

/// Drops the offer with its owner.
/datum/ducal_surname_offer/proc/on_owner_deleted()
	SIGNAL_HANDLER
	qdel(src)

/// Shows the prompt once a ruler arrives.
/datum/ducal_surname_offer/proc/on_ruler_set()
	SIGNAL_HANDLER
	if(!surname)
		show_prompt()

/// Sends the surname prompt, or tells the owner to wait for a ruler.
/datum/ducal_surname_offer/proc/show_prompt()
	if(!owner.client)
		return
	if(owner.job != role || owner.mind?.assigned_role != role)
		qdel(src)
		return
	if(role == "Prince" && SSticker.rulermob)
		// Wards keep their own house name, so wait for the lineage.
		if(!GLOB.ducal_heir_relationship)
			return
		if(GLOB.ducal_heir_relationship == DUCAL_HEIR_RELATIONSHIP_WARDS)
			qdel(src)
			return
	if(!surname)
		var/mob/ruler = SSticker.rulermob
		if(!ruler)
			if(!warned_waiting)
				to_chat(owner, span_notice("When a Grand Duke arrives, I may choose whether to take their surname."))
				warned_waiting = TRUE
			return
		surname = get_lord_surname(ruler.real_name)
		if(!surname)
			// One word names have no surname.
			qdel(src)
			return
		UnregisterSignal(SSdcs, COMSIG_TICKER_RULERMOB_SET)
	to_chat(owner, span_notice("Would I like to take the Grand Duke's surname, [html_encode(surname)]? <a href='?src=[REF(src)];ducal_surname=yes'>\[Yes\]</a> | <a href='?src=[REF(src)];ducal_surname=no'>\[No\]</a>"))

/datum/ducal_surname_offer/Topic(href, list/href_list)
	. = ..()
	if(usr != owner || !owner.client || !surname)
		return
	var/choice = href_list["ducal_surname"]
	if(!(choice in list("yes", "no")))
		return
	if(owner.job != role || owner.mind?.assigned_role != role)
		to_chat(owner, span_warning("This surname choice is no longer available for my role."))
	else if(choice == "yes")
		give_lord_surname(owner, FALSE, surname)
		to_chat(owner, span_notice("I am known as [html_encode(owner.real_name)]."))
	else
		to_chat(owner, span_notice("I will keep my own name."))
	qdel(src)

/// Opens the lineage menu, retrying untill the ruler has a client.
/mob/proc/open_ducal_lineage()
	if(SSticker.rulermob != src)
		if(ducal_lineage_menu)
			qdel(ducal_lineage_menu)
		return
	if(!client)
		addtimer(CALLBACK(src, PROC_REF(open_ducal_lineage)), 5 SECONDS)
		return
	if(!ducal_lineage_menu)
		ducal_lineage_menu = new(src)
	ducal_lineage_menu.ui_interact(src)

/// Menu where the ruler picks their relationship status, consort genders and heirs.
/datum/ducal_lineage_menu
	/// The ruler using this menu.
	var/mob/owner
	/// Chosen relationship status.
	var/relationship
	/// Chosen consort genders.
	var/list/affections = list()
	/// Chosen heir relationship.
	var/heirs
	/// TRUE once confirmed, so closing doesnt reopen it.
	var/confirmed = FALSE

/datum/ducal_lineage_menu/New(mob/new_owner)
	owner = new_owner

/datum/ducal_lineage_menu/Destroy()
	SStgui.close_uis(src)
	if(owner?.ducal_lineage_menu == src)
		owner.ducal_lineage_menu = null
	owner = null
	return ..()

/datum/ducal_lineage_menu/ui_status(mob/user, datum/ui_state/state)
	return (user == owner && SSticker.rulermob == owner) ? UI_INTERACTIVE : UI_CLOSE

/datum/ducal_lineage_menu/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "DucalLineage", "Your Story and Lineage")
		ui.set_autoupdate(FALSE)
		if(!ui.open())
			qdel(ui)
			addtimer(CALLBACK(user, TYPE_PROC_REF(/mob, open_ducal_lineage)), 5 SECONDS)

/datum/ducal_lineage_menu/ui_close(mob/user)
	. = ..()
	// The window may have moved to a ghost, so go by the owner and not the user.
	if(!confirmed && !QDELETED(src) && !QDELETED(owner) && SSticker.rulermob == owner)
		addtimer(CALLBACK(owner, TYPE_PROC_REF(/mob, open_ducal_lineage)), 5 SECONDS)
	qdel(src)

/datum/ducal_lineage_menu/ui_static_data(mob/user)
	return list(
		"realm" = SSmapping.map_adjustment?.realm_name || "these lands",
	)

/datum/ducal_lineage_menu/ui_data(mob/user)
	return list(
		"relationship" = relationship,
		"affections" = affections,
		"heirs" = heirs,
	)

/datum/ducal_lineage_menu/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE

	switch(action)
		if("relationship")
			if(params["choice"] in GLOB.ducal_relationship_choices)
				relationship = params["choice"]
				return TRUE
		if("affections")
			var/choice = params["choice"]
			if(ducal_relationship_has_consort(relationship) && (choice in GLOB.ducal_affection_choices))
				if(choice in affections)
					affections -= choice
				else
					affections += choice
				return TRUE
		if("heirs")
			if(params["choice"] in GLOB.ducal_heir_choices)
				heirs = params["choice"]
				return TRUE
		if("confirm")
			if(!apply_ducal_lineage(owner, relationship, affections, heirs))
				return TRUE
			confirmed = TRUE
			ui.close()
			return TRUE
	return FALSE

/// If this status opens consort slots.
/proc/ducal_relationship_has_consort(relationship)
	return relationship == DUCAL_RELATIONSHIP_MARRIED || relationship == DUCAL_RELATIONSHIP_POLYGAMOUS

/// If this status opens suitor slots.
/proc/ducal_relationship_has_suitors(relationship)
	return relationship == DUCAL_RELATIONSHIP_SINGLE || relationship == DUCAL_RELATIONSHIP_POLYGAMOUS

/// Records the lineage, opens the court slots and tells the heirs. Returns TRUE on success.
/proc/apply_ducal_lineage(mob/owner, relationship, list/affections, heirs)
	if(SSticker.rulermob != owner)
		return FALSE
	// ui_act only stores valid choices, so just check nothing was skipped.
	if(!relationship || !heirs || (ducal_relationship_has_consort(relationship) && !length(affections)))
		to_chat(owner, span_warning("Your court choices are invalid. Please choose them again."))
		return FALSE
	var/datum/job/consort = SSjob.GetJob("Consort")
	var/datum/job/suitor = SSjob.GetJob("Suitor")
	if(!consort || !suitor)
		to_chat(owner, span_warning("The court positions could not be found. Please notify an administrator."))
		return FALSE
	configure_ducal_court(consort, suitor, relationship, affections)
	GLOB.ducal_heir_relationship = heirs
	GLOB.ducal_lineage_ruler_mind = owner.mind
	GLOB.ducal_relationship_status = relationship
	GLOB.ducal_lineage_revision++
	for(var/mob/living/carbon/human/heir as anything in GLOB.human_list)
		if(heir.job == "Prince" && heir.mind?.assigned_role == "Prince")
			notify_ducal_heir(heir)
			heir.ducal_surname_offer?.show_prompt()
	to_chat(owner, span_notice("Your story and lineage have been recorded."))
	return TRUE

/// Sets the consort and suitor slots and the accepted consort pronouns.
/proc/configure_ducal_court(datum/job/consort, datum/job/suitor, relationship, list/affections)
	GLOB.ducal_consort_pronouns = list()
	consort.total_positions = 0
	if(ducal_relationship_has_consort(relationship))
		consort.total_positions = relationship == DUCAL_RELATIONSHIP_POLYGAMOUS ? DUCAL_CONSORT_SLOTS_POLYGAMOUS : DUCAL_CONSORT_SLOTS_MARRIED
		if(DUCAL_AFFECTION_MEN in affections)
			GLOB.ducal_consort_pronouns += list(HE_HIM, HE_HIM_F)
		if(DUCAL_AFFECTION_WOMEN in affections)
			GLOB.ducal_consort_pronouns += list(SHE_HER, SHE_HER_M)
		if(DUCAL_AFFECTION_NONBINARY in affections)
			GLOB.ducal_consort_pronouns += list(THEY_THEM, THEY_THEM_F, IT_ITS)
	consort.spawn_positions = consort.total_positions
	suitor.total_positions = ducal_relationship_has_suitors(relationship) ? DUCAL_SUITOR_SLOTS : 0
	suitor.spawn_positions = suitor.total_positions

/// Closes the consort and suitor slots and drops pending requests when the ruler leaves.
/proc/close_ducal_court()
	var/datum/job/consort = SSjob.GetJob("Consort")
	var/datum/job/suitor = SSjob.GetJob("Suitor")
	if(consort)
		consort.total_positions = 0
		consort.spawn_positions = 0
	if(suitor)
		suitor.total_positions = 0
		suitor.spawn_positions = 0
	for(var/request_ckey in GLOB.ducal_consort_requests.Copy())
		var/datum/ducal_consort_request/request = GLOB.ducal_consort_requests[request_ckey]
		if(request.approved)
			continue
		to_chat(request.applicant, span_warning("The Grand Duke has left the realm, and my suit with them. I may choose another role."))
		qdel(request)

/// Returns "Ruler", "Consort" or "Heir", or null if not ducal family.
/proc/ducal_family_role(mob/living/carbon/human/person)
	if(!person.mind)
		return null
	if(GLOB.ducal_lineage_ruler_mind == person.mind)
		return "Ruler"
	if(ducal_relationship_has_consort(GLOB.ducal_relationship_status) && person.job == "Consort" && person.mind.assigned_role == "Consort")
		return "Consort"
	if(person.job == "Prince" && person.mind.assigned_role == "Prince")
		return "Heir"
	return null

/// Returns the examine line between ducal family, like "My sister.", or null.
/proc/ducal_family_relationship(viewer_role, target_role, heirs, target_pronouns)
	if(!viewer_role || !target_role || !heirs)
		return null
	var/list/terms
	if(viewer_role == "Heir" && target_role == "Heir")
		if(heirs == DUCAL_HEIR_RELATIONSHIP_WARDS)
			terms = list("fellow ward", "fellow ward", "fellow ward")
		else
			terms = list("brother", "sister", "sibling")
	else if(viewer_role == "Heir" && (target_role == "Ruler" || target_role == "Consort"))
		switch(heirs)
			if(DUCAL_HEIR_RELATIONSHIP_WARDS)
				terms = list("guardian", "guardian", "guardian")
			if(DUCAL_HEIR_RELATIONSHIP_CHILDREN)
				terms = list("father", "mother", "parent")
			if(DUCAL_HEIR_RELATIONSHIP_SIBLINGS)
				terms = target_role == "Ruler" ? list("brother", "sister", "sibling") : list("brother-in-law", "sister-in-law", "sibling-in-law")
			if(DUCAL_HEIR_RELATIONSHIP_NIECES_NEPHEWS)
				terms = target_role == "Ruler" ? list("uncle", "aunt", "parent's sibling") : list("uncle-in-law", "aunt-in-law", "parent's sibling-in-law")
	else if(target_role == "Heir" && (viewer_role == "Ruler" || viewer_role == "Consort"))
		switch(heirs)
			if(DUCAL_HEIR_RELATIONSHIP_WARDS)
				terms = list("ward", "ward", "ward")
			if(DUCAL_HEIR_RELATIONSHIP_CHILDREN)
				terms = list("son", "daughter", "child")
			if(DUCAL_HEIR_RELATIONSHIP_SIBLINGS)
				terms = viewer_role == "Ruler" ? list("brother", "sister", "sibling") : list("brother-in-law", "sister-in-law", "sibling-in-law")
			if(DUCAL_HEIR_RELATIONSHIP_NIECES_NEPHEWS)
				terms = viewer_role == "Ruler" ? list("nephew", "niece", "sibling's child") : list("nephew-in-law", "niece-in-law", "sibling-in-law's child")
	else if((viewer_role == "Ruler" && target_role == "Consort") || (viewer_role == "Consort" && target_role == "Ruler"))
		terms = list("husband", "wife", "spouse")
	if(!terms)
		return null
	var/term_index = 3
	if(target_pronouns == HE_HIM || target_pronouns == HE_HIM_F)
		term_index = 1
	else if(target_pronouns == SHE_HER || target_pronouns == SHE_HER_M)
		term_index = 2
	return "My [terms[term_index]]."

/// Returns the flavor text for how an heir is related to the ruler.
/proc/get_ducal_heir_message(relationship)
	switch(relationship)
		if(DUCAL_HEIR_RELATIONSHIP_CHILDREN)
			return "Whether by birth or merely adopted into the ducal family, you are counted among the Grand Duke's children, raised as their own and entrusted with the legacy of the crown."
		if(DUCAL_HEIR_RELATIONSHIP_SIBLINGS)
			return "You are the Grand Duke's sibling, kin to the reigning house and a member of the ducal bloodline. The Grand Duke has yet to produce any children of their own, and in their passing, the crown will fall to you."
		if(DUCAL_HEIR_RELATIONSHIP_NIECES_NEPHEWS)
			return "You are the Grand Duke's niece or nephew, born to their late sibling. With no living siblings or children of their own, the Grand Duke has named you next in line to inherit the crown."
		if(DUCAL_HEIR_RELATIONSHIP_WARDS)
			return "You are a ward of the Grand Duke, born to another noble house and fostered at court. You share no blood with the ruling family, yet you were raised at their side, and by the Grand Duke's decree, the crown will pass to you."
	return null

/// Heir message for the latejoin menu, with a fallback if theres no lineage.
/proc/get_ducal_heir_preview(relationship)
	return get_ducal_heir_message(relationship) || "The Grand Duke is away. Make your own story until they return."

/// Tells an heir about the lineage once per revision and saves it to memory.
/proc/notify_ducal_heir(mob/living/carbon/human/heir)
	if(heir.job != "Prince" || heir.mind?.assigned_role != "Prince" || !heir.ducal_spawn_ready || !heir.client)
		return
	if(heir.ducal_lineage_notified_revision == GLOB.ducal_lineage_revision)
		return
	var/message = get_ducal_heir_message(GLOB.ducal_heir_relationship)
	if(!message)
		return
	heir.ducal_lineage_notified_revision = GLOB.ducal_lineage_revision
	heir.mind.store_memory(message)
	to_chat(heir, span_notice(message))

/// Pending consort requests, keyed by applicant ckey.
GLOBAL_LIST_EMPTY(ducal_consort_requests)

/// Counts pending consort requests besides this ckey's.
/proc/count_pending_ducal_consorts(excluded_ckey)
	return length(GLOB.ducal_consort_requests) - (excluded_ckey in GLOB.ducal_consort_requests)

/// Returns TRUE if this player can spawn as Consort now, otherwise asks the ruler and returns FALSE.
/mob/dead/new_player/proc/check_ducal_consort_approval()
	// AttemptLateSpawn() skips this check, so an old lobby link could get past it.
	var/datum/job/consort = SSjob.GetJob("Consort")
	if(!consort.special_check_latejoin(client))
		to_chat(src, span_warning(get_job_unavailable_error_message(JOB_UNAVAILABLE_GENERIC, consort.title)))
		return FALSE
	var/datum/ducal_consort_request/existing = GLOB.ducal_consort_requests[ckey]
	if(existing)
		if(existing.approved)
			return TRUE
		to_chat(src, span_warning("My suit is already before the Grand Duke. I must await their answer."))
		return FALSE
	var/mob/living/ruler = SSticker.rulermob
	if(QDELETED(ruler)) // Nobody to ask
		return TRUE
	new /datum/ducal_consort_request(src, ruler)
	return FALSE

/// A latejoiner's request to be Consort, waiting on the ruler.
/datum/ducal_consort_request
	/// The lobby mob asking to join.
	var/mob/dead/new_player/applicant
	/// The applicant's ckey, used as the key for this request.
	var/applicant_ckey
	/// The ruler who must answer.
	var/mob/living/ruler
	/// TRUE once accepted, so spawning skips approval.
	var/approved = FALSE
	/// Timer that auto accepts the request.
	var/timeout_timer
	/// The applicant's character from SSfamilytree.PrefInfo(), for the ruler to review.
	var/list/profile
	/// Window id of the review card.
	var/window_id

/datum/ducal_consort_request/New(mob/dead/new_player/new_applicant, mob/living/new_ruler)
	applicant = new_applicant
	applicant_ckey = new_applicant.ckey
	ruler = new_ruler
	window_id = "ducal_consort_[applicant_ckey]"
	profile = SSfamilytree.PrefInfo(applicant.client.prefs)
	GLOB.ducal_consort_requests[applicant_ckey] = src
	RegisterSignal(applicant, COMSIG_PARENT_QDELETING, PROC_REF(on_applicant_deleted))
	RegisterSignal(ruler, COMSIG_PARENT_QDELETING, PROC_REF(on_ruler_deleted))
	timeout_timer = addtimer(CALLBACK(src, PROC_REF(on_timeout)), DUCAL_CONSORT_APPROVAL_TIMEOUT, TIMER_STOPPABLE)
	to_chat(applicant, span_notice("My suit has been sent to the Grand Duke. If they do not answer within [DisplayTimeText(DUCAL_CONSORT_APPROVAL_TIMEOUT)], I will be welcomed at court."))
	to_chat(ruler, span_love("<b>[html_encode(profile["name"])]</b> seeks to join the court as my consort. <a href='?src=[REF(src)];ducal_consort=review'>\[Review\]</a> | <a href='?src=[REF(src)];ducal_consort=accept'>\[Accept\]</a> | <a href='?src=[REF(src)];ducal_consort=reject'>\[Reject\]</a>"))
	to_chat(ruler, span_notice("If I do not answer within [DisplayTimeText(DUCAL_CONSORT_APPROVAL_TIMEOUT)], they will be welcomed."))
	SEND_SOUND(ruler, sound('sound/misc/notice (2).ogg'))
	show_card()

/datum/ducal_consort_request/Destroy()
	deltimer(timeout_timer)
	if(GLOB.ducal_consort_requests[applicant_ckey] == src)
		GLOB.ducal_consort_requests -= applicant_ckey
	if(applicant)
		UnregisterSignal(applicant, COMSIG_PARENT_QDELETING)
	if(ruler)
		UnregisterSignal(ruler, COMSIG_PARENT_QDELETING)
		if(ruler.client)
			ruler << browse(null, "window=[window_id]")
	applicant = null
	ruler = null
	return ..()

/// Shows the ruler a card to view, accept or reject the applicant.
/datum/ducal_consort_request/proc/show_card()
	if(!ruler?.client)
		return
	var/html = "<table width='100%'><tr>"
	if(profile["headshot"])
		html += "<td width='136' valign='top'><img src='[html_encode(profile["headshot"])]' width='128' height='128'></td>"
	html += "<td valign='top'><b>[html_encode(profile["name"])]</b><br>"
	html += "[html_encode(profile["species"])], [html_encode("[profile["age"]]")], [html_encode(profile["pronouns"])]<br><br>"
	html += "<i>This noble seeks to join the court as my consort.</i><br><br>"
	html += "<a href='?src=[REF(src)];ducal_consort=view'>View Character</a><br><br>"
	html += "<a href='?src=[REF(src)];ducal_consort=accept'>Accept</a> <a href='?src=[REF(src)];ducal_consort=reject'>Reject</a>"
	html += "</td></tr></table>"
	var/datum/browser/popup = new(ruler, window_id, "<div align='center'>A Suitor for the Consort</div>", 420, 260)
	popup.set_content(html)
	popup.open(FALSE)

/// Drops the request when the applicant leaves the lobby.
/datum/ducal_consort_request/proc/on_applicant_deleted()
	SIGNAL_HANDLER
	qdel(src)

/// Forgets a deleted ruler. The timeout still answers the request.
/datum/ducal_consort_request/proc/on_ruler_deleted()
	SIGNAL_HANDLER
	ruler = null

/// Accepts the request if the ruler never answered.
/datum/ducal_consort_request/proc/on_timeout()
	timeout_timer = null
	if(ruler)
		to_chat(ruler, span_notice("I gave no answer, so the suitor has been welcomed to court as my consort."))
	accept()

/datum/ducal_consort_request/Topic(href, list/href_list)
	. = ..()
	if(!usr || usr != ruler || SSticker.rulermob != ruler || approved)
		return
	switch(href_list["ducal_consort"])
		if("review")
			show_card()
		if("view")
			open_family_profile_panel(ruler, profile)
		if("accept")
			to_chat(ruler, span_notice("I have welcomed them to court as my consort."))
			accept()
		if("reject")
			to_chat(ruler, span_notice("I have turned them away."))
			reject()

/// Lets the applicant spawn as Consort.
/datum/ducal_consort_request/proc/accept()
	if(approved)
		return
	if(QDELETED(applicant) || !applicant.client)
		qdel(src)
		return
	if(applicant.client.prefs.real_name != profile["name"])
		to_chat(applicant, span_warning("I am no longer the one who sought the Grand Duke's hand. I must send my suit again."))
		if(ruler)
			to_chat(ruler, span_warning("The suitor is no longer who they claimed to be, so their suit has been dismissed."))
		qdel(src)
		return
	approved = TRUE
	deltimer(timeout_timer)
	timeout_timer = null
	if(ruler?.client)
		ruler << browse(null, "window=[window_id]")
	to_chat(applicant, span_notice("The Grand Duke has accepted my suit."))
	INVOKE_ASYNC(src, PROC_REF(spawn_applicant))

/// Spawns the accepted applicant as Consort, then ends the request.
/datum/ducal_consort_request/proc/spawn_applicant()
	var/mob/dead/new_player/joining = applicant
	if(!SSticker?.IsRoundInProgress())
		to_chat(joining, span_warning("The round is no longer in progress."))
	else
		joining.AttemptLateSpawn("Consort")
	qdel(src)

/// Turns the applicant away, back to picking a role.
/datum/ducal_consort_request/proc/reject()
	if(!QDELETED(applicant))
		to_chat(applicant, span_warning("The Grand Duke has declined my suit. I may choose another role."))
	qdel(src)
