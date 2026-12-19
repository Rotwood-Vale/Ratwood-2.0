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
/// How many suitor slots open when the ruler's relationship allows suitors.
#define DUCAL_SUITOR_SLOTS 3
/// How many consort slots open for a married ruler.
#define DUCAL_CONSORT_SLOTS_MARRIED 1
/// How many consort slots open for a polygamous ruler.
#define DUCAL_CONSORT_SLOTS_POLYGAMOUS 2

/// How the current ruler's heirs are related to them, one of the DUCAL_HEIR_RELATIONSHIP_* defines.
GLOBAL_VAR(ducal_heir_relationship)
/// Real name of the ruler who last recorded a lineage.
GLOBAL_VAR(ducal_lineage_ruler)
/// Mind of the ruler who last recorded a lineage, used to recognize them on examine.
GLOBAL_VAR(ducal_lineage_ruler_mind)
/// The current ruler's relationship status, one of the DUCAL_RELATIONSHIP_* defines.
GLOBAL_VAR(ducal_relationship_status)
/// Bumped each time a lineage is recorded, so heirs are told about each new one exactly once.
GLOBAL_VAR_INIT(ducal_lineage_revision, 0)
/// Relationship statuses the ruler can pick.
GLOBAL_LIST_INIT(ducal_relationship_choices, list(DUCAL_RELATIONSHIP_MARRIED, DUCAL_RELATIONSHIP_POLYGAMOUS, DUCAL_RELATIONSHIP_SINGLE, DUCAL_RELATIONSHIP_WIDOWED))
/// Consort genders the ruler can pick.
GLOBAL_LIST_INIT(ducal_affection_choices, list(DUCAL_AFFECTION_MEN, DUCAL_AFFECTION_WOMEN, DUCAL_AFFECTION_NONBINARY))
/// Heir relationships the ruler can pick.
GLOBAL_LIST_INIT(ducal_heir_choices, list(DUCAL_HEIR_RELATIONSHIP_CHILDREN, DUCAL_HEIR_RELATIONSHIP_SIBLINGS, DUCAL_HEIR_RELATIONSHIP_NIECES_NEPHEWS))
/// Pronoun sets the ruler will accept from a consort.
GLOBAL_LIST_INIT(ducal_consort_pronouns, list())

/// This mob's open lineage menu, if it is the ruler and has yet to confirm one.
/mob/var/datum/ducal_lineage_menu/ducal_lineage_menu
/// The lineage revision this heir was last told about.
/mob/living/var/ducal_lineage_notified_revision = 0
/// This royal's pending offer to take the ruler's surname.
/mob/living/carbon/human/var/datum/ducal_surname_offer/ducal_surname_offer
/// The royal job this mob queued its spawn setup for, so it only runs once.
/mob/living/carbon/human/var/ducal_spawn_setup_role
/// Set once this royal has finished class selection and may receive lineage messages.
/mob/living/carbon/human/var/ducal_spawn_ready = FALSE

/// Queues the royal family setup for after class selection, if this mob holds a royal job.
/mob/living/carbon/human/proc/queue_ducal_spawn_setup()
	if(ducal_spawn_setup_role || !(job in list("Grand Duke", "Prince", "Consort")) || mind?.assigned_role != job)
		return
	ducal_spawn_setup_role = job
	// Allow the class selection handler to close before displaying royal choices.
	addtimer(CALLBACK(src, PROC_REF(finish_ducal_spawn_setup)), 1)

/// Opens the lineage menu for the ruler, or tells heirs and consorts about the lineage and offers the surname.
/mob/living/carbon/human/proc/finish_ducal_spawn_setup()
	if(QDELETED(src) || job != ducal_spawn_setup_role || mind?.assigned_role != ducal_spawn_setup_role)
		return
	ducal_spawn_ready = TRUE
	switch(job)
		if("Grand Duke")
			open_ducal_lineage()
		if("Prince")
			RegisterSignal(src, COMSIG_MOB_LOGIN, PROC_REF(on_ducal_heir_login))
			notify_ducal_heir(src, src)
			offer_ducal_surname()
		if("Consort")
			offer_ducal_surname()

/// Tells a reconnecting heir about any lineage recorded while they were away.
/mob/living/carbon/human/proc/on_ducal_heir_login()
	SIGNAL_HANDLER
	notify_ducal_heir(src, src)

/// Offers this royal the ruler's surname, replacing any earlier offer.
/mob/living/carbon/human/proc/offer_ducal_surname()
	if(ducal_surname_offer)
		qdel(ducal_surname_offer)
	ducal_surname_offer = new(src)
	ducal_surname_offer.show_prompt()

/// A pending chat prompt offering a royal the ruler's surname.
/datum/ducal_surname_offer
	/// The royal being offered the surname.
	var/mob/living/carbon/human/owner
	/// The job the owner held when the offer was made. The offer lapses if it changes.
	var/role
	/// The ruler's surname, filled in once a ruler exists.
	var/surname
	/// Whether the owner has been told to wait for a ruler.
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

/// Shows the prompt again when the owner reconnects.
/datum/ducal_surname_offer/proc/on_login()
	SIGNAL_HANDLER
	show_prompt()

/// Cleans up the offer when its owner is deleted.
/datum/ducal_surname_offer/proc/on_owner_deleted()
	SIGNAL_HANDLER
	qdel(src)

/// Shows the prompt once a ruler arrives, if the owner was waiting on one.
/datum/ducal_surname_offer/proc/on_ruler_set()
	SIGNAL_HANDLER
	if(!surname)
		show_prompt()

/// Sends the owner the yes or no surname prompt, or tells them to wait for a ruler.
/datum/ducal_surname_offer/proc/show_prompt()
	if(!owner.client)
		return
	if(owner.job != role || owner.mind?.assigned_role != role)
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
			// A ruler with a one word name has no surname to offer.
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

/// Opens the lineage menu for the ruler, retrying until they have a client.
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

/// The ruler's spawn menu for choosing their relationship status, consort genders and heirs.
/datum/ducal_lineage_menu
	/// The ruler using this menu.
	var/mob/owner
	/// The chosen relationship status.
	var/relationship
	/// The chosen consort genders.
	var/list/affections
	/// The chosen heir relationship.
	var/heirs
	/// Set once the ruler confirms, so closing the window does not reopen it.
	var/confirmed = FALSE

/datum/ducal_lineage_menu/New(mob/new_owner)
	owner = new_owner
	affections = list()

/datum/ducal_lineage_menu/Destroy()
	SStgui.close_uis(src)
	if(owner?.ducal_lineage_menu == src)
		owner.ducal_lineage_menu = null
	owner = null
	return ..()

/datum/ducal_lineage_menu/ui_state(mob/user)
	return GLOB.always_state

/datum/ducal_lineage_menu/ui_interact(mob/user, datum/tgui/ui)
	if(user != owner || SSticker.rulermob != owner)
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "DucalLineage", "Your Story and Lineage")
		if(!ui.open())
			qdel(ui)
			addtimer(CALLBACK(user, TYPE_PROC_REF(/mob, open_ducal_lineage)), 5 SECONDS)

/datum/ducal_lineage_menu/ui_close(mob/user)
	. = ..()
	var/reopen = !confirmed && !QDELETED(src) && user == owner && SSticker.rulermob == owner
	qdel(src)
	if(reopen)
		addtimer(CALLBACK(user, TYPE_PROC_REF(/mob, open_ducal_lineage)), 5 SECONDS)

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
	if(usr != owner || SSticker.rulermob != owner)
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

/// Whether a relationship status opens a consort slot.
/proc/ducal_relationship_has_consort(relationship)
	return relationship == DUCAL_RELATIONSHIP_MARRIED || relationship == DUCAL_RELATIONSHIP_POLYGAMOUS

/// Whether a relationship status opens suitor slots.
/proc/ducal_relationship_has_suitors(relationship)
	return relationship == DUCAL_RELATIONSHIP_SINGLE || relationship == DUCAL_RELATIONSHIP_POLYGAMOUS

/// Whether a consort gender selection is non-empty and made only of valid choices.
/proc/valid_ducal_affection_selection(list/affections)
	if(!islist(affections) || !length(affections))
		return FALSE
	for(var/choice in affections)
		if(!(choice in GLOB.ducal_affection_choices))
			return FALSE
	return TRUE

/// Whether a full set of lineage choices is valid.
/proc/valid_ducal_lineage(relationship, list/affections, heirs)
	if(!(relationship in GLOB.ducal_relationship_choices) || !(heirs in GLOB.ducal_heir_choices))
		return FALSE
	if(ducal_relationship_has_consort(relationship))
		return valid_ducal_affection_selection(affections)
	return TRUE

/// Records the ruler's lineage choices, opens the matching court slots and tells any heirs. Returns TRUE on success.
/proc/apply_ducal_lineage(mob/owner, relationship, list/affections, heirs)
	if(SSticker.rulermob != owner)
		return FALSE
	if(!valid_ducal_lineage(relationship, affections, heirs))
		to_chat(owner, span_warning("Your court choices are invalid. Please choose them again."))
		return FALSE
	var/datum/job/consort = SSjob.GetJob("Consort")
	var/datum/job/suitor = SSjob.GetJob("Suitor")
	if(!consort || !suitor)
		to_chat(owner, span_warning("The court positions could not be found. Please notify an administrator."))
		return FALSE
	if(!configure_ducal_court(consort, suitor, relationship, affections))
		to_chat(owner, span_warning("Your court choices are invalid. Please choose them again."))
		return FALSE
	GLOB.ducal_heir_relationship = heirs
	GLOB.ducal_lineage_ruler = owner.real_name
	GLOB.ducal_lineage_ruler_mind = owner.mind
	GLOB.ducal_relationship_status = relationship
	GLOB.ducal_lineage_revision++
	for(var/mob/living/carbon/human/heir as anything in GLOB.human_list)
		if(heir.job == "Prince" && heir.mind?.assigned_role == "Prince")
			notify_ducal_heir(heir, heir)
	to_chat(owner, span_notice("Your story and lineage have been recorded."))
	return TRUE

/// Sets the consort and suitor slots and the accepted consort pronouns for a relationship status. Returns TRUE on success.
/proc/configure_ducal_court(datum/job/consort, datum/job/suitor, relationship, list/affections)
	if(!(relationship in GLOB.ducal_relationship_choices))
		return FALSE
	var/has_consort = ducal_relationship_has_consort(relationship)
	var/has_suitors = ducal_relationship_has_suitors(relationship)
	if(has_consort && !valid_ducal_affection_selection(affections))
		return FALSE
	GLOB.ducal_consort_pronouns = list()
	if(has_consort)
		if(DUCAL_AFFECTION_MEN in affections)
			GLOB.ducal_consort_pronouns += list(HE_HIM, HE_HIM_F)
		if(DUCAL_AFFECTION_WOMEN in affections)
			GLOB.ducal_consort_pronouns += list(SHE_HER, SHE_HER_M)
		if(DUCAL_AFFECTION_NONBINARY in affections)
			GLOB.ducal_consort_pronouns += list(THEY_THEM, THEY_THEM_F, IT_ITS)
	if(!has_consort)
		consort.total_positions = 0
	else if(relationship == DUCAL_RELATIONSHIP_POLYGAMOUS)
		consort.total_positions = DUCAL_CONSORT_SLOTS_POLYGAMOUS
	else
		consort.total_positions = DUCAL_CONSORT_SLOTS_MARRIED
	consort.spawn_positions = consort.total_positions
	suitor.total_positions = has_suitors ? DUCAL_SUITOR_SLOTS : 0
	suitor.spawn_positions = suitor.total_positions
	return TRUE

/// Whether the ruler will accept a consort with these pronouns.
/proc/ducal_consort_pronoun_allowed(pronouns)
	return pronouns in GLOB.ducal_consort_pronouns

/// Closes the consort and suitor slots, as when the ruler leaves the round.
/proc/close_ducal_court(datum/job/consort, datum/job/suitor)
	if(consort)
		consort.total_positions = 0
		consort.spawn_positions = 0
	if(suitor)
		suitor.total_positions = 0
		suitor.spawn_positions = 0

/// Returns "Ruler", "Consort" or "Heir" for a member of the royal family, or null for anyone else.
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

/// Returns the examine line one royal sees on another, such as "My sister.", or null if they are not related.
/proc/ducal_family_relationship(viewer_role, target_role, heirs, target_pronouns)
	var/list/terms
	if(viewer_role == "Heir" && target_role == "Heir")
		terms = list("brother", "sister", "sibling")
	else if(viewer_role == "Heir" && (target_role == "Ruler" || target_role == "Consort"))
		switch(heirs)
			if(DUCAL_HEIR_RELATIONSHIP_CHILDREN)
				terms = list("father", "mother", "parent")
			if(DUCAL_HEIR_RELATIONSHIP_SIBLINGS)
				terms = target_role == "Ruler" ? list("brother", "sister", "sibling") : list("brother-in-law", "sister-in-law", "sibling-in-law")
			if(DUCAL_HEIR_RELATIONSHIP_NIECES_NEPHEWS)
				terms = target_role == "Ruler" ? list("uncle", "aunt", "parent's sibling") : list("uncle-in-law", "aunt-in-law", "parent's sibling-in-law")
	else if(target_role == "Heir" && (viewer_role == "Ruler" || viewer_role == "Consort"))
		switch(heirs)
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

/// Returns the flavor message telling an heir how they are related to the ruler.
/proc/get_ducal_heir_message(relationship)
	switch(relationship)
		if(DUCAL_HEIR_RELATIONSHIP_CHILDREN)
			return "Whether by birth or merely adopted into the royal family, you are counted among the Grand Duke's children, raised as their own and entrusted with the legacy of the crown."
		if(DUCAL_HEIR_RELATIONSHIP_SIBLINGS)
			return "You are the Grand Duke's sibling, kin to the reigning house and a member of the royal bloodline. The Grand Duke has yet to produce any children of their own, and in their passing, the crown will fall to you."
		if(DUCAL_HEIR_RELATIONSHIP_NIECES_NEPHEWS)
			return "You are the Grand Duke's niece or nephew, born to their late sibling. With no living siblings or children of their own, the Grand Duke has named you next in line to inherit the crown."
	return null

/// Returns the heir message for the latejoin menu, or a fallback if no lineage is recorded.
/proc/get_ducal_heir_preview(relationship)
	return get_ducal_heir_message(relationship) || "The Grand Duke is away. Make your own story until they return."

/// Tells an heir about the current lineage once per revision and stores it in their memory.
/proc/notify_ducal_heir(mob/living/carbon/human/heir, mob/recipient)
	if(heir.job != "Prince" || heir.mind?.assigned_role != "Prince" || !heir.ducal_spawn_ready || !recipient?.client)
		return
	if(!GLOB.ducal_heir_relationship || !GLOB.ducal_lineage_ruler)
		return
	if(heir.ducal_lineage_notified_revision == GLOB.ducal_lineage_revision)
		return
	var/message = get_ducal_heir_message(GLOB.ducal_heir_relationship)
	if(!message)
		return
	heir.ducal_lineage_notified_revision = GLOB.ducal_lineage_revision
	heir.mind?.store_memory(message)
	to_chat(recipient, span_notice(message))
