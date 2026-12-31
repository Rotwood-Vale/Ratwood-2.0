// this code is fun. the typescript was not. I fucking hate typescript bro.
/datum/ui_state/fax_panel_state

/datum/ui_state/fax_panel_state/can_use_topic(src_object, mob/user)
	if(check_rights_for(user.client, R_ADMIN))
		return UI_INTERACTIVE
	return UI_CLOSE

GLOBAL_DATUM_INIT(fax_panel_state, /datum/ui_state/fax_panel_state, new)
GLOBAL_DATUM_INIT(fax_panel, /datum/fax_panel, new)
/// Letter Archive entries, newest first. Holds both player HERMES mail and Letter Panel sends.
GLOBAL_LIST_EMPTY(player_letter_history)

#define LETTER_ARCHIVE_MAX 200

/datum/fax_panel
	/// Cached UI payload sections to avoid rebuilding large lists every tgui update tick.
	var/list/cached_hermes_list = list()
	var/list/cached_player_list = list()
	var/cached_master_exists = FALSE
	var/hermes_cache_expires = 0
	var/player_cache_expires = 0
	/// Copies of mail delivered to the Kingsfield HERMES, keyed by id, so admins can still read them if the original is gone.
	var/list/kingsfield_mail = list()
	var/kingsfield_mail_count = 0
	/// Sender ckey -> world.time they can next make admins' clients ping for outgoing mail.
	var/list/kingsfield_ping_times = list()
	/// Ckeys of admins who muted letter notices for this round only. Kept by ckey so a reconnect does not unmute them.
	var/list/round_letter_mutes = list()
	/// Running id for archive entries, so the UI can key them stably.
	var/archive_count = 0

/datum/fax_panel/proc/refresh_ui_cache(force = FALSE)
	if(force || world.time >= hermes_cache_expires)
		var/list/new_hermes_list = list()
		for(var/obj/structure/roguemachine/mail/H in SSroguemachine.hermailers)
			new_hermes_list += list(list(
				"num" = H.ournum,
				"tag" = H.mailtag || "",
			))
		cached_hermes_list = new_hermes_list
		hermes_cache_expires = world.time + 20

	if(force || world.time >= player_cache_expires)
		var/list/new_player_list = list()
		for(var/mob/living/carbon/human/H in GLOB.human_list)
			if(H.real_name && H.client)
				new_player_list += list(list(
					"name" = H.real_name,
					"ckey" = H.ckey,
				))
		cached_player_list = new_player_list
		player_cache_expires = world.time + 20

	cached_master_exists = SSroguemachine.hermailermaster ? TRUE : FALSE

/datum/fax_panel/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "FaxPanel", "Admin Letter Panel")
		ui.set_autoupdate(FALSE)
		ui.open()

/// Turns letter HTML into plain text for the archive. Player letters are shown escaped, so tags would only be noise.
/datum/fax_panel/proc/letter_plain_text(text)
	var/static/regex/line_breaks = regex("<\\s*br\\s*/?\\s*>|</\\s*p\\s*>", "gi")
	var/static/regex/tags = regex("<\[^>\]*>", "g")
	text = replacetext(text || "", ascii2text(13), "")
	text = line_breaks.Replace(text, "\n")
	text = tags.Replace(text, "")
	text = html_decode(text)
	return copytext(text, 1, 4000)

/// Names of the items in a package, leaving out its note.
/datum/fax_panel/proc/package_item_names(obj/item/smallDelivery/package)
	var/list/names = list()
	for(var/obj/item/contained in package.contents)
		if(contained != package.note)
			names += contained.name
	return names

/// Adds an entry to the top of the archive and pushes it to any open panels.
/datum/fax_panel/proc/add_archive_entry(list/entry)
	entry["id"] = ++archive_count
	GLOB.player_letter_history = list(entry) + GLOB.player_letter_history
	if(GLOB.player_letter_history.len > LETTER_ARCHIVE_MAX)
		GLOB.player_letter_history.Cut(LETTER_ARCHIVE_MAX + 1)
	SStgui.update_uis(src)

/datum/fax_panel/proc/register_player_letter(sender, recipient, body, sender_ckey = null, recipient_ckey = null, obj/item/smallDelivery/package = null, courier = LETTER_COURIER_HERMES)
	var/clean_sender = sanitize(copytext(sender || "Anonymous", 1, MAX_NAME_LEN))
	if(!clean_sender)
		clean_sender = "Anonymous"

	var/clean_recipient = sanitize(copytext(recipient || "Unknown", 1, MAX_NAME_LEN))
	if(!clean_recipient)
		clean_recipient = "Unknown"

	var/clean_sender_ckey = sanitize(copytext(sender_ckey || "unknown", 1, MAX_NAME_LEN))
	if(!clean_sender_ckey)
		clean_sender_ckey = "unknown"

	var/clean_recipient_ckey = sanitize(copytext(recipient_ckey || "unknown", 1, MAX_NAME_LEN))
	if(!clean_recipient_ckey)
		clean_recipient_ckey = "unknown"

	add_archive_entry(list(
		"kind" = "player",
		"is_html" = FALSE,
		"sender" = clean_sender,
		"recipient" = clean_recipient,
		"sender_ckey" = clean_sender_ckey,
		"recipient_ckey" = clean_recipient_ckey,
		"body" = letter_plain_text(body),
		"contents" = package ? package_item_names(package) : null,
		"item_path" = null,
		"courier" = courier,
	))

/datum/fax_panel/proc/register_admin_letter(mob/user, sender, recipient, recipient_ckey, body, list/contents = null, item_path = null, courier = LETTER_COURIER_HERMES)
	add_archive_entry(list(
		"kind" = "admin",
		"is_html" = TRUE,
		"sender" = sender,
		"recipient" = recipient,
		"sender_ckey" = user.ckey || "unknown",
		"recipient_ckey" = recipient_ckey || "unknown",
		"body" = body || "",
		"contents" = contents,
		"item_path" = item_path ? "[item_path]" : null,
		"courier" = courier,
	))

/// Called when mail leaves the Vale, by the Kingsfield HERMES or by messenger bird. Saves a copy, posts to admin chat and prompts online admins.
/datum/fax_panel/proc/notify_kingsfield_mail(obj/item/mail, mob/sender, destination = "Kingsfield", courier = LETTER_COURIER_HERMES)
	var/kind = istype(mail, /obj/item/smallDelivery) ? "package" : "letter"
	var/id = "[++kingsfield_mail_count]"
	kingsfield_mail[id] = list("kind" = kind, "sender" = mail.mailer, "destination" = destination, "content" = kingsfield_mail_copy(mail))
	if(kingsfield_mail.len > 200)
		kingsfield_mail.Cut(1, 2)

	var/route = courier == LETTER_COURIER_BIRD ? "by messenger bird" : "by HERMES"
	log_admin("[key_name(sender)] sent a [kind] to [destination] from '[mail.mailer]' [route].")

	// Ping sound and taskbar flash, at most once a minute per sender so spam stays quiet.
	var/sender_ckey = sender.ckey || "unknown"
	var/should_ping = world.time >= kingsfield_ping_times[sender_ckey]
	if(should_ping)
		kingsfield_ping_times[sender_ckey] = world.time + 1 MINUTES
	var/notice = span_adminnotice("<b><font color='#d4a017'>LETTER:</font> [key_name_admin(sender)] sent a [kind] to [destination] [route]</b>, signed '[mail.mailer]'. [ADMIN_FLW(sender)] <a href='?src=[REF(src)];open_kingsfield=[id]'>(READ)</a> <a href='?src=[REF(src)];mute_letters_round=1'>(MUTE ROUND)</a>")
	for(var/client/admin_client in GLOB.admins)
		if(!check_rights_for(admin_client, R_ADMIN))
			continue
		if((admin_client.prefs?.admin_chat_toggles & ADMIN_MUTE_LETTERS) || (admin_client.ckey in round_letter_mutes))
			continue
		to_chat(admin_client, type = MESSAGE_TYPE_PRAYER, html = notice)
		if(should_ping)
			SEND_SOUND(admin_client, 'sound/misc/mail.ogg')
			window_flash(admin_client)

/datum/fax_panel/proc/kingsfield_mail_copy(obj/item/mail)
	if(istype(mail, /obj/item/paper))
		var/obj/item/paper/letter = mail
		return letter.build_read_info(FALSE)
	var/obj/item/smallDelivery/package = mail
	var/note_text = package.note ? package.note.build_read_info(FALSE) : ""
	var/list/item_names = list()
	for(var/item_name in package_item_names(package))
		item_names += html_encode(item_name)
	return "[note_text]<hr><b>Package contents:</b> [item_names.len ? jointext(item_names, ", ") : "nothing"]"

/// Shows an admin the saved copy, leaving the real letter sealed, and opens the Letter Panel.
/datum/fax_panel/proc/open_kingsfield_mail(mob/user, id)
	if(!check_rights_for(user?.client, R_ADMIN))
		return
	var/list/mail = kingsfield_mail[id]
	if(!mail)
		to_chat(user, span_warning("That Kingsfield mail is no longer on record."))
		return
	var/destination = mail["destination"] || "Kingsfield"
	message_admins("[key_name_admin(user)] has opened the [mail["kind"]] sent to [destination] from '[mail["sender"]]'.")
	log_admin("[key_name(user)] opened the [mail["kind"]] sent to [destination] from '[mail["sender"]]'.")
	user << browse_rsc('html/book.png')
	user << browse("<html><head><meta charset='utf-8'><style type='text/css'>body { background-image:url('book.png');background-repeat: repeat; }</style></head><body scroll=yes>[mail["content"]]</body></html>", "window=kingsfield_mail;size=500x400;can_close=1;can_minimize=0;can_maximize=0;can_resize=1;titlebar=1;border=0")
	ui_interact(user)

/datum/fax_panel/Topic(href, href_list)
	if(!check_rights(R_ADMIN))
		return
	if(href_list["open_kingsfield"])
		open_kingsfield_mail(usr, href_list["open_kingsfield"])
	if(href_list["mute_letters_round"] && usr.ckey)
		round_letter_mutes |= usr.ckey
		to_chat(usr, span_info("Letter notices are muted until the round ends. They still reach the Letter Archive, and Show/Hide Letter Notices undoes this."))

/datum/fax_panel/ui_data(mob/user)
	var/list/data = list()
	refresh_ui_cache()

	data["hermes_list"] = cached_hermes_list
	data["player_list"] = cached_player_list
	data["master_exists"] = cached_master_exists
	data["letter_history"] = GLOB.player_letter_history

	return data

/datum/fax_panel/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE

	switch(action)
		if("refresh")
			refresh_ui_cache(TRUE)
			return TRUE

		if("send")
			var/mob/user = ui.user
			if(!check_rights_for(user.client, R_ADMIN))
				return TRUE

			var/sender    = sanitize(params["sender"])
			// Body comes through as raw text from tgui; so we allow HTML.
			// Only convert newlines → <br> so line breaks survive BYOND's dogshit browser.
			var/body=replacetext(params["body"] || "", "\n", "<br>")
			body=copytext(body, 1, 5001) // cap at 5000 chars
			var/stamp=params["stamp"]
			if(stamp == "none")
				stamp = null
			var/rim=params["rim"]
			var/send_mode=params["send_mode"]    // "player", "hermes" or "bird"
			var/hermes_num=text2num(params["hermes_num"])
			var/item_path_str=trim(params["item_path"] || "")
			var/item_name_override=sanitize(params["item_name"] || "")
			var/item_desc_override=sanitize(params["item_desc"] || "")
			var/package_size=clamp(text2num(params["package_size"]) || 0, 0, 6) // 0 = size from the item

			if(!sender)
				sender = "Anonymous"
			if(!body && !stamp && !item_path_str)
				return TRUE

			// By-name sends pick a player by ckey, so the name is whatever they're called right now.
			var/recipient
			var/recipient_ckey
			var/mob/living/carbon/human/recipient_mob
			if(send_mode != "hermes")
				recipient_ckey = params["recipient_ckey"]
				for(var/mob/living/carbon/human/H in GLOB.human_list)
					if(H.client && H.ckey == recipient_ckey)
						recipient = H.real_name
						recipient_mob = H
						break
				if(!recipient)
					to_chat(user, span_warning("That player is no longer available. The recipient list has been refreshed."))
					refresh_ui_cache(TRUE)
					return TRUE

			var/note_content = (body || stamp) ? fax_build_content(body, stamp, sender) : null
			var/rim_css = fax_rim_body_css(rim)

			if(item_path_str)
				var/parcel_type = text2path(item_path_str)
				if(!parcel_type || !ispath(parcel_type, /obj/item))
					to_chat(user, span_warning("Invalid item path: '[item_path_str]'"))
					return TRUE
				if(send_mode == "hermes")
					fax_send_parcel_to_hermes(user, note_content, rim_css, sender, body, parcel_type, hermes_num, item_name_override, item_desc_override, package_size)
				else if(send_mode == "bird")
					var/obj/item/smallDelivery/bird_parcel = build_parcel(user, get_turf(recipient_mob), note_content, rim_css, parcel_type, item_name_override, item_desc_override, package_size)
					if(bird_parcel)
						bird_parcel.mailer = sender
						bird_parcel.mailedto = recipient
						fax_send_by_bird(user, bird_parcel, recipient_mob, sender, body, recipient_ckey, package_item_names(bird_parcel), parcel_type)
				else
					fax_send_parcel_to_player(user, note_content, rim_css, sender, body, parcel_type, recipient, recipient_ckey, item_name_override, item_desc_override, package_size)
				return TRUE

			if(send_mode == "hermes")
				fax_send_to_hermes(user, note_content, rim_css, sender, body, hermes_num)
			else if(send_mode == "bird")
				var/obj/item/paper/bird_letter = new(get_turf(recipient_mob))
				bird_letter.info = note_content
				bird_letter.window_rim_style = rim_css
				bird_letter.mailer = sender
				bird_letter.mailedto = recipient
				bird_letter.update_icon()
				fax_send_by_bird(user, bird_letter, recipient_mob, sender, body, recipient_ckey)
			else
				fax_send_to_player(user, note_content, rim_css, sender, body, recipient, recipient_ckey)
			return TRUE

	return FALSE

/// Builds the letter HTML: parchment bg + sender header + body + stamp. You wouldn't believe where I copypasted this from.
/datum/fax_panel/proc/fax_build_content(body, stamp, sender)
	var/inner = ""

	// Sender header
	inner += "<p style='margin:0 0 6px 0;font-style:italic;color:#5a3e1b;border-bottom:1px solid #c8aa7a;padding-bottom:4px;'>From: [sender]</p>"

	// Body
	if(body)
		inner += "<p style='margin:8px 0;font-family:serif;color:#2c1a0e;'>[body]</p>"

	// Stamp
	var/stamp_html = fax_stamp_html(stamp)
	if(stamp_html)
		inner += stamp_html

	return "<div style='background:#fdf6e3;padding:12px;font-family:serif;min-height:100%;box-sizing:border-box;'>[inner]</div>"

/datum/fax_panel/proc/fax_rim_body_css(rim)
	switch(rim)
		if("simple")
			return "border:8px solid #2c1a0e;"
		if("ornate")
			return "border:12px double #8b6914;box-shadow:inset 0 0 14px #c9a84c;"
		if("royal")
			return "border:10px solid #4a1a6e;box-shadow:inset 0 0 16px #7a3db5;"
		if("inquisition")
			return "border:10px solid #6b0000;box-shadow:inset 0 0 14px #8b0000;"
	return ""


/datum/fax_panel/proc/fax_stamp_html(stamp)
	switch(stamp)
		if("royal")
			return "<div style='text-align:center;margin-top:12px;'><div style='display:inline-block;width:72px;height:72px;border-radius:50%;border:3px solid #4a1a6e;background:#f9f3e3;line-height:66px;font-size:9px;font-weight:bold;color:#4a1a6e;letter-spacing:1px;'>** ROYAL **</div></div>"
		if("inquisitor")
			return "<div style='text-align:center;margin-top:12px;'><div style='display:inline-block;width:72px;height:72px;border-radius:50%;border:3px solid #6b0000;background:#fff8f5;line-height:66px;font-size:9px;font-weight:bold;color:#6b0000;'>+ OTAVAN +</div></div>"
		if("merchant")
			return "<div style='text-align:center;margin-top:12px;'><div style='display:inline-block;width:72px;height:72px;border-radius:50%;border:3px solid #8b6914;background:#fdfbe8;line-height:66px;font-size:9px;font-weight:bold;color:#8b6914;'>~ GUILD ~</div></div>"
		if("steward")
			return "<div style='text-align:center;margin-top:12px;'><div style='display:inline-block;width:72px;height:72px;border-radius:50%;border:3px solid #1a3a1a;background:#f5fdf5;line-height:66px;font-size:9px;font-weight:bold;color:#1a3a1a;'>~ STEWARD ~</div></div>"
		if("kingsfield")
			return "<div style='text-align:center;margin-top:12px;'><div style='display:inline-flex;width:72px;height:72px;border-radius:50%;border:3px solid #1a2e4a;background:#eef4ff;flex-direction:column;align-items:center;justify-content:center;font-size:8px;font-weight:bold;color:#1a2e4a;'><span>CITY OF</span><span>KINGSFIELD</span></div></div>"
		if("kf_academy")
			return "<div style='text-align:center;margin-top:12px;'><div style='display:inline-flex;width:72px;height:72px;border-radius:50%;border:3px double #2a0a6e;background:#f4f0ff;flex-direction:column;align-items:center;justify-content:center;font-size:7px;font-weight:bold;color:#2a0a6e;box-shadow:inset 0 0 8px #8060d0;'><span>KINGSFIELD</span><span>ACADEMY</span></div></div>"
		if("kf_army")
			return "<div style='text-align:center;margin-top:12px;'><div style='display:inline-flex;width:72px;height:72px;border-radius:50%;border:3px solid #1c1c1c;background:#e8e8ec;flex-direction:column;align-items:center;justify-content:center;font-size:7px;font-weight:bold;color:#1c1c1c;letter-spacing:1px;'><span>KINGSFIELD</span><span>ARMY</span></div></div>"
		if("kf_tax")
			return "<div style='text-align:center;margin-top:12px;'><div style='display:inline-flex;width:72px;height:72px;border-radius:50%;border:2px solid #6b4400;background:#fffae8;flex-direction:column;align-items:center;justify-content:center;font-size:6px;font-weight:bold;color:#6b4400;line-height:1.5;'><span>KINGSFIELD</span><span>TAXATION</span><span>OFFICE</span></div></div>"
		if("kf_council")
			return "<div style='text-align:center;margin-top:12px;'><div style='display:inline-flex;width:88px;height:88px;border-radius:50%;border:4px double #8b6914;background:#fffdf0;flex-direction:column;align-items:center;justify-content:center;font-size:9px;font-weight:bold;color:#7a5500;box-shadow:inset 0 0 12px #e0b840,0 0 6px #c9a84c;'><span>HIGH</span><span>COUNCIL</span></div></div>"
		if("ferentia_crown")
			return fax_round_stamp(list("CROWN OF", "FERENTIA"), "4px double #7a5500", "#fff8e0", "#5a3a00")
		if("holy_see")
			return fax_round_stamp(list("HOLY SEE", "OF", "GRENZELHOFT"), "3px double #b8962e", "#fffdf5", "#7a5a10", 6)
		if("holy_ecclesial")
			return fax_round_stamp(list("HOLY", "ECCLESIAL"), "3px double #3a0a0a", "#1a1414", "#b02020")
		if("grenzelhoft")
			return fax_round_stamp(list("GRENZELHOFT"), "3px solid #1c1c1c", "#f4f0e0", "#1c1c1c", 6)
		if("otava")
			return fax_round_stamp(list("COURT OF", "OTAVA"), "3px solid #2a4a8a", "#f0f4ff", "#2a4a8a")
		if("zybantine")
			return fax_round_stamp(list("ZYBANTINE", "EMPIRE"), "3px solid #8a2a6a", "#fff0fa", "#8a2a6a")
		if("czwarteki")
			return fax_round_stamp(list("CZWARTEKI", "COMMONWEALTH"), "3px solid #8b1a1a", "#fff4f0", "#8b1a1a", 5)
		if("hammerhold")
			return fax_round_stamp(list("HAMMERHOLD"), "3px solid #4a4a4a", "#ececec", "#3a3a3a", 6)
		if("gronn")
			return fax_round_stamp(list("GRONN"), "3px solid #6b4a1a", "#fbf3e4", "#6b4a1a", 8)
		if("kazengun")
			return fax_round_stamp(list("KAZENGUN"), "3px solid #a01818", "#fff5f0", "#a01818")
		if("naledi")
			return fax_round_stamp(list("NALEDI"), "3px solid #a06a00", "#fffaea", "#a06a00")
		if("etruscan")
			return fax_round_stamp(list("ETRUSCAN", "ISLES"), "3px solid #1a6a6a", "#eefcfc", "#1a6a6a")
	return ""

/datum/fax_panel/proc/hermes_label(obj/structure/roguemachine/mail/X)
	return "HERMES #[X.ournum][X.mailtag ? " ([X.mailtag])" : ""]"

/// Puts mail into the Master of Mails. Warns the admin if it couldn't get a grid slot; it stays collectable at a HERMES either way.
/datum/fax_panel/proc/deliver_to_mastermail(mob/user, obj/item/mail)
	var/obj/item/roguemachine/mastermail/X = SSroguemachine.hermailermaster
	mail.forceMove(X.loc)
	var/datum/component/storage/STR = X.GetComponent(/datum/component/storage)
	if(!STR.handle_item_insertion(mail, prevent_warning=TRUE))
		if(mail.loc != X)
			mail.forceMove(X)
		to_chat(user, span_warning("The Master of Mails has no free slot for [mail]. The recipient can still collect it at any HERMES, but it won't show up in the Master of Mails."))
	X.new_mail = TRUE
	X.update_icon()

/// Pings the named recipient that mail is waiting.
/datum/fax_panel/proc/notify_recipient(recipient, kind, sender)
	send_ooc_note("New [kind] from <b>[sender].</b>", name = recipient)
	for(var/mob/living/carbon/human/H in GLOB.human_list)
		if(H.real_name == recipient)
			H.apply_status_effect(/datum/status_effect/ugotmail)
			H.playsound_local(H, 'sound/misc/mail.ogg', 100, FALSE, -1)
			break

/// Builds a package holding a freshly spawned item_type and the optional note. Returns null (and warns) if nothing survived spawning.
/datum/fax_panel/proc/build_parcel(mob/user, turf/T, note_content, rim_css, item_type, item_name_override, item_desc_override, package_size)
	var/obj/item/smallDelivery/D = new(T)
	// Spawn inside the package so stacks can't merge into whatever is lying on the turf.
	var/obj/item/I = new item_type(D)
	var/list/delivered = list()
	for(var/obj/item/contained in D.contents)
		delivered += contained
	if(!length(delivered))
		qdel(D)
		to_chat(user, span_warning("[item_type] deleted itself when spawned (spawner or stack?), so the parcel was not sent."))
		return null
	if(QDELETED(I) || I.loc != D)
		I = delivered[1]
		to_chat(user, span_warning("[item_type] replaced itself when spawned. The parcel holds: [english_list(package_item_names(D))]. Name and description overrides were not applied."))
	else
		if(item_name_override)
			I.name = item_name_override
		if(item_desc_override)
			I.desc = item_desc_override

	var/size = package_size
	if(!size)
		size = clamp(round(I.w_class), 1, 6)
		D.grid_width = I.grid_width
		D.grid_height = I.grid_height
	D.name = "[weightclass2text(min(size, 5))] package"
	D.w_class = size
	D.icon_state = "deliverypackage[min(size, 5)]"

	if(note_content)
		var/obj/item/paper/note = new(D)
		note.info = note_content
		note.window_rim_style = rim_css
		note.update_icon()
		D.note = note
	return D

/// Admin-chat summary of what a parcel holds.
/datum/fax_panel/proc/parcel_summary(obj/item/smallDelivery/D, item_type)
	return "[D.name] containing [english_list(package_item_names(D))] ([item_type])[D.note ? " with a letter" : ""]"

/// Routes a fax directly to a HERMES machine by number.
/datum/fax_panel/proc/fax_send_to_hermes(mob/user, content, rim_css, sender, body, hermes_num)
	var/obj/structure/roguemachine/mail/X = find_hermes_box("#[hermes_num]")
	if(!X)
		to_chat(user, span_warning("HERMES #[hermes_num] not found."))
		return FALSE
	var/dest = hermes_label(X)
	var/obj/item/paper/P = new(X.loc)
	P.info = content
	P.window_rim_style = rim_css
	P.mailer = sender
	P.mailedto = "#[hermes_num][X.mailtag ? " ([X.mailtag])" : ""]"
	P.update_icon()
	X.say("New mail!")
	playsound(X, 'sound/misc/hiss.ogg', 100, FALSE, -1)
	register_admin_letter(user, sender, dest, null, body)
	log_admin("[key_name(user)] sent admin letter to [dest] from '[sender]'.")
	message_admins("[key_name_admin(user)] sent an admin letter to [dest] from '[sender]'. It is on the floor under the machine.")
	return TRUE

/// Routes a fax to a player by name through the mastermail.
/datum/fax_panel/proc/fax_send_to_player(mob/user, content, rim_css, sender, body, recipient, recipient_ckey)
	if(!recipient)
		return FALSE
	if(!SSroguemachine.hermailermaster)
		to_chat(user, span_warning("The master mailer doesn't exist. Can't send by name."))
		return FALSE
	var/obj/item/paper/P = new
	P.info = content
	P.window_rim_style = rim_css
	P.mailer = sender
	P.mailedto = recipient
	P.update_icon()
	deliver_to_mastermail(user, P)
	notify_recipient(recipient, "letter", sender)
	register_admin_letter(user, sender, recipient, recipient_ckey, body)
	log_admin("[key_name(user)] sent admin letter to '[recipient]' ([recipient_ckey]) from '[sender]'.")
	message_admins("[key_name_admin(user)] sent an admin letter to '[recipient]' ([recipient_ckey]) from '[sender]'. It is waiting at the Master of Mails.")
	return TRUE

/// Has a messenger bird drop a letter or parcel straight into the recipient's hands, or at their feet if their hands are full.
/datum/fax_panel/proc/fax_send_by_bird(mob/user, obj/item/mail, mob/living/carbon/human/recipient_mob, sender, body, recipient_ckey, list/contents = null, item_type = null)
	if(QDELETED(recipient_mob))
		qdel(mail)
		to_chat(user, span_warning("That player is no longer available. Nothing was sent."))
		return FALSE
	var/kind = istype(mail, /obj/item/smallDelivery) ? "parcel" : "letter"
	if(recipient_mob.put_in_hands(mail))
		to_chat(recipient_mob, span_notice("A messenger bird swoops down and drops a [kind] into my hands!"))
	else
		mail.forceMove(get_turf(recipient_mob))
		to_chat(recipient_mob, span_notice("A messenger bird swoops down and drops a [kind] at my feet!"))
	playsound(recipient_mob, 'sound/vo/mobs/bird/birdfly.ogg', 100, FALSE, -1)
	register_admin_letter(user, sender, recipient_mob.real_name, recipient_ckey, body, contents, item_type, LETTER_COURIER_BIRD)
	log_admin("[key_name(user)] sent an admin [kind] by messenger bird to '[recipient_mob.real_name]' ([recipient_ckey]) from '[sender]'.")
	message_admins("[key_name_admin(user)] sent an admin [kind] by messenger bird to '[recipient_mob.real_name]' ([recipient_ckey]) from '[sender]'.")
	return TRUE

/// Builds a round wax stamp with one line of text per entry in lines.
/datum/fax_panel/proc/fax_round_stamp(list/lines, border_style, background, text_color, font_size = 7)
	var/list/spans = list()
	for(var/line in lines)
		spans += "<span>[line]</span>"
	return "<div style='text-align:center;margin-top:12px;'><div style='display:inline-flex;width:72px;height:72px;border-radius:50%;border:[border_style];background:[background];flex-direction:column;align-items:center;justify-content:center;font-size:[font_size]px;font-weight:bold;color:[text_color];'>[spans.Join()]</div></div>"

/datum/fax_panel/ui_state(mob/user)
	return GLOB.fax_panel_state

/// Sends a parcel (item + optional letter note) to a HERMES machine.
/datum/fax_panel/proc/fax_send_parcel_to_hermes(mob/user, note_content, rim_css, sender, body, item_type, hermes_num, item_name_override, item_desc_override, package_size)
	var/obj/structure/roguemachine/mail/X = find_hermes_box("#[hermes_num]")
	if(!X)
		to_chat(user, span_warning("HERMES #[hermes_num] not found."))
		return FALSE
	var/obj/item/smallDelivery/D = build_parcel(user, get_turf(X), note_content, rim_css, item_type, item_name_override, item_desc_override, package_size)
	if(!D)
		return FALSE
	var/dest = hermes_label(X)
	D.mailer = sender
	D.mailedto = "#[hermes_num][X.mailtag ? " ([X.mailtag])" : ""]"
	X.say("New mail!")
	playsound(X, 'sound/misc/hiss.ogg', 100, FALSE, -1)
	var/summary = parcel_summary(D, item_type)
	register_admin_letter(user, sender, dest, null, body, package_item_names(D), item_type)
	log_admin("[key_name(user)] sent admin parcel to [dest] from '[sender]': [summary].")
	message_admins("[key_name_admin(user)] sent an admin parcel to [dest] from '[sender]': [summary]. It is on the floor under the machine.")
	return TRUE

/// Sends a parcel (item + optional letter note) to a player through the mastermail.
/datum/fax_panel/proc/fax_send_parcel_to_player(mob/user, note_content, rim_css, sender, body, item_type, recipient, recipient_ckey, item_name_override, item_desc_override, package_size)
	if(!recipient)
		return FALSE
	if(!SSroguemachine.hermailermaster)
		to_chat(user, span_warning("The master mailer doesn't exist. Can't send by name."))
		return FALSE
	var/obj/item/roguemachine/mastermail/X = SSroguemachine.hermailermaster
	var/obj/item/smallDelivery/D = build_parcel(user, get_turf(X), note_content, rim_css, item_type, item_name_override, item_desc_override, package_size)
	if(!D)
		return FALSE
	D.mailer = sender
	D.mailedto = recipient
	deliver_to_mastermail(user, D)
	notify_recipient(recipient, "parcel", sender)
	var/summary = parcel_summary(D, item_type)
	register_admin_letter(user, sender, recipient, recipient_ckey, body, package_item_names(D), item_type)
	log_admin("[key_name(user)] sent admin parcel to '[recipient]' ([recipient_ckey]) from '[sender]': [summary].")
	message_admins("[key_name_admin(user)] sent an admin parcel to '[recipient]' ([recipient_ckey]) from '[sender]': [summary]. It is waiting at the Master of Mails.")
	return TRUE

#undef LETTER_ARCHIVE_MAX

// Admin verb
/client/proc/open_fax_panel()
	set category = "Admin.Admin"
	set name = "Letter Panel"
	if(!check_rights(R_ADMIN))
		return
	GLOB.fax_panel.ui_interact(mob)
