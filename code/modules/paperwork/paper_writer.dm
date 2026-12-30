/// Letter editor of one user for one paper. Keeps their draft until it is written down or the paper is gone.
/datum/paper_writer
	/// The paper being written on.
	var/obj/item/paper/paper
	/// Text as typed, not yet encoded for HTML.
	var/draft = ""
	/// Font picked for the new text, one of `fonts`.
	var/font = "default"
	/// Number of the latest accepted window action; older ones that arrive late are ignored.
	var/action_seq = 0
	/// How often a draft was written down, so the window knows when to empty its text box.
	var/times_written = 0
	/// Fonts a letter can be written in.
	var/static/list/fonts = list(
		"default",
		FOUNTAIN_PEN_FONT,
		"Times New Roman",
		"Garamond",
		"Book Antiqua",
		"Courier New",
		"Verdana",
	)

/datum/paper_writer/New(obj/item/paper/paper)
	. = ..()
	src.paper = paper

/datum/paper_writer/Destroy()
	paper = null
	return ..()

/datum/paper_writer/ui_host(mob/user)
	return paper

/datum/paper_writer/ui_status(mob/user, datum/ui_state/state)
	return paper ? paper.ui_status(user, state) : UI_CLOSE

/datum/paper_writer/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		action_seq = 0
		ui = new(user, src, "PaperWriterPanel", "Letter Editor")
		ui.set_autoupdate(FALSE)
		ui.open()

/datum/paper_writer/ui_static_data(mob/user)
	var/list/data = list()
	data["maxlen"] = paper.maxlen
	data["standard_font"] = FOUNTAIN_PEN_FONT
	data["fonts"] = fonts
	return data

/datum/paper_writer/ui_data(mob/user)
	var/list/data = list()
	var/page = get_page(user)
	data["draft"] = draft
	data["font"] = font
	data["preview_html"] = page
	data["page_length"] = length(page)
	data["times_written"] = times_written
	data["action_seq"] = action_seq
	return data

/datum/paper_writer/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	switch(action)
		if("update_draft", "sign")
			var/seq = text2num("[params["seq"]]")
			if(!isnum(seq) || seq < action_seq)
				return FALSE
			action_seq = seq
			set_draft(params["draft"], params["font"])
			if(action == "sign")
				write_down(ui.user)
			return TRUE

/// Stores what the user typed, cut to what fits on the paper.
/datum/paper_writer/proc/set_draft(new_draft, new_font)
	draft = istext(new_draft) ? copytext_char(new_draft, 1, paper.maxlen + 1) : ""
	font = (new_font in fonts) ? new_font : "default"

/// The page as HTML with the draft added at the end.
/datum/paper_writer/proc/get_page(mob/user)
	var/added = paper.parsepencode(html_encode(draft), paper.get_writer_tool(user), user, FALSE, font)
	if(!added)
		return paper.info || ""
	return paper.info ? "[paper.info]<br>[added]" : added

/// Writes the draft on the paper. Returns TRUE if it was written.
/datum/paper_writer/proc/write_down(mob/user)
	if(!paper.get_writer_tool(user))
		to_chat(user, span_warning("I need a feather or thorn in hand to write."))
		return FALSE
	if(!paper.can_use_writer(user))
		to_chat(user, span_warning("I can't write on [paper] like this."))
		return FALSE
	if(!trim(draft))
		to_chat(user, span_warning("I have nothing to add."))
		return FALSE
	var/page = get_page(user)
	if(length(page) > paper.maxlen)
		to_chat(user, span_warning("Too long. Try again."))
		return FALSE
	log_paper("[key_name(user)] writing to [paper] [REF(paper)]: [draft]")
	paper.info = page
	LAZYOR(paper.writer_ckeys, user.ckey)
	draft = ""
	times_written++
	playsound(paper, 'sound/items/write.ogg', 100, FALSE)
	to_chat(user, span_notice("I write on [paper]."))
	paper.page_changed()
	return TRUE
