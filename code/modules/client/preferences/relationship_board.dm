/// The most characters of a relationship ad
#define MAX_AD_LENGTH 300
/// The most characters of the message sent with a relationship request
#define MAX_REQUEST_LENGTH 200

/// Returns the relationship board as this player sees it, for the preferences window. Others are named by token, as their ids hold their ckey
/datum/preferences/proc/compile_relationship_board()
	if(!parent)
		return null
	var/list/me = SSfamilytree.PrefInfo(src)
	var/my_id = me["id"]
	var/list/my_ad = SSfamilytree.board[my_id]
	if(my_ad)
		for(var/key in me)
			my_ad[key] = me[key]

	var/list/requests = list()
	var/list/requested = list()
	for(var/list/request in SSfamilytree.requests)
		if(request["from"] == my_id)
			requested[request["to"]] = TRUE
		if(request["to"] == my_id)
			var/token = SSfamilytree.Token("[request["from"]]>[my_id]")
			requests += list(compile_relationship_person(request["info"], token) + list(
				"relations" = list(request["relation"]),
				"text" = html_decode(request["message"]),
			))

	var/list/linked = list()
	var/list/links = list()
	for(var/list/link in SSfamilytree.links)
		var/is_first = link[1] == my_id
		if(!is_first && link[2] != my_id)
			continue
		linked[is_first ? link[2] : link[1]] = TRUE
		if(link[is_first ? 4 : 5] != me["name"])
			continue
		var/role = capitalize(link[3])
		if(link[3] == "parent" && is_first)
			role = "Offspring"
		var/list/disabled_by = length(link) >= 6 ? link[6] : list()
		links += list(list(
			"token" = SSfamilytree.Token("[link[1]]>[link[2]]"),
			"name" = html_decode(link[is_first ? 5 : 4]),
			"role" = role,
			"disabled" = !!length(disabled_by),
			"disabled_by_me" = (my_id in disabled_by),
		))

	var/list/ads = list()
	for(var/ad_id in SSfamilytree.board)
		var/list/ad = SSfamilytree.board[ad_id]
		if(linked[ad_id] || !SSfamilytree.CanRequest(me, ad))
			continue
		ads += list(compile_relationship_person(ad, SSfamilytree.Token(ad_id)) + list(
			"relations" = SSfamilytree.OfferedRelations(ad, me["age"]),
			"text" = html_decode(ad["blurb"]),
			"requested" = !!requested[ad_id],
		))

	return list(
		"requests" = requests,
		"links" = links,
		"ad" = my_ad && (compile_relationship_person(my_ad, SSfamilytree.Token(my_id)) + list(
			"relations" = my_ad["relations"],
			"text" = html_decode(my_ad["blurb"]),
		)),
		"ads" = ads,
		"blocked" = length(family_blocks),
	)

/// Returns what the board shows of a character
/datum/preferences/proc/compile_relationship_person(list/person, token)
	return list(
		"token" = token,
		"name" = html_decode(person["name"]),
		"species" = person["species"],
		"pronouns" = person["pronouns"],
		"headshot" = person["headshot"],
	)

/// Handles an action on the relationship board of the preferences window. Returns TRUE to refresh the window
/datum/preferences/proc/relationship_board_act(action, list/params)
	if(!parent)
		return FALSE
	var/token = params["token"]
	switch(action)
		if("view")
			view_relationship_profile(token)
			return FALSE
		if("post")
			return post_relationship_ad(params["relations"], params["text"])
		if("unpost")
			SSfamilytree.RemoveAd("[parent.ckey]/[default_slot]")
			family_ad = null
			save_family_data()
			return TRUE
		if("request")
			return send_relationship_request(token, params["relation"], params["text"])
		if("withdraw")
			for(var/list/request in SSfamilytree.requests)
				if(request["from"] == "[parent.ckey]/[default_slot]" && SSfamilytree.Token(request["to"]) == token)
					SSfamilytree.requests -= list(request)
					return TRUE
		if("accept", "decline", "block")
			return answer_relationship_request(token, action)
		if("toggle_link")
			return toggle_relationship(token)
		if("unlink")
			var/list/link = find_relationship(token)
			if(!link)
				return FALSE
			SSfamilytree.RemoveLink(link)
			SSfamilytree.UnlinkCharacters(link)
			return TRUE
		if("unblock_all")
			family_blocks = list()
			save_family_data()
			return TRUE
	return FALSE

/// Opens the profile behind a token, which must be on the board, in a request to this character, or their own
/datum/preferences/proc/view_relationship_profile(token)
	var/list/me = SSfamilytree.PrefInfo(src)
	var/my_id = me["id"]
	var/list/profile
	if(token == SSfamilytree.Token(my_id))
		profile = me
	for(var/ad_id in SSfamilytree.board)
		if(SSfamilytree.Token(ad_id) == token)
			profile = SSfamilytree.board[ad_id]
	for(var/list/request in SSfamilytree.requests)
		if(request["to"] == my_id && SSfamilytree.Token("[request["from"]]>[my_id]") == token)
			profile = request["info"]
	if(!profile)
		return
	// whole ass flavor text
	var/datum/preferences/family_snapshot/snap = new
	snap.value_cache[/datum/preference/text/name/character] = profile["name"]
	snap.headshot_link = profile["headshot"]
	snap.value_cache[/datum/preference/text/profile/long/flavor_text] = profile["flavortext"]
	snap.value_cache[/datum/preference/text/profile/long/nsfw_flavor_text] = profile["nsfwflavortext"]
	snap.value_cache[/datum/preference/text/profile/long/ooc_notes] = profile["ooc_notes"]
	snap.value_cache[/datum/preference/text/profile/long/erp_preferences] = profile["erpprefs"]
	snap.value_cache[/datum/preference/text/profile/song_link] = profile["ooc_extra"]
	snap.ooc_extra_img = profile["ooc_extra_img"]
	snap.nsfw_ooc_extra_img = profile["nsfw_ooc_extra_img"]
	snap.value_cache[/datum/preference/text/profile/song_artist] = profile["song_artist"]
	snap.value_cache[/datum/preference/text/profile/song_title] = profile["song_title"]
	snap.img_gallery = profile["img_gallery"]
	snap.nsfw_img_gallery = profile["nsfw_img_gallery"]
	snap.headshot_zoom = profile["headshot_zoom"]
	snap.headshot_x = profile["headshot_x"]
	snap.headshot_y = profile["headshot_y"]
	snap.headshot_framed = profile["headshot_framed"]
	snap.image_backdrop = profile["image_backdrop"]
	snap.card_backgrounds = profile["card_backgrounds"]
	snap.art_view_settings = profile["art_view_settings"]
	var/mob/user = parent.mob
	var/datum/examine_panel/panel = new(user)
	panel.pref = snap
	panel.holder = user
	panel.viewing = user
	panel.previewing = "character"
	INVOKE_ASYNC(panel, TYPE_PROC_REF(/datum, ui_interact), user)

/// Posts this character's ad, or changes it. A player has one ad at a time, so it replaces those of their other characters
/datum/preferences/proc/post_relationship_ad(list/relations, text)
	if(!islist(relations) || !istext(text))
		return FALSE
	relations = SSfamilytree.relation_options & relations
	if(!length(relations))
		return FALSE
	family_ad = list("relations" = relations, "blurb" = html_encode(trim(text, MAX_AD_LENGTH + 1)))
	save_family_data()
	SSfamilytree.PostAd(src)
	return TRUE

/// Answers someone's ad. They are told in chat
/datum/preferences/proc/send_relationship_request(token, relation, text)
	if(!istext(text))
		return FALSE
	if(!COOLDOWN_FINISHED(src, relationship_request_cooldown))
		to_chat(parent, span_warning("TOO SOON! Wait [DisplayTimeText(COOLDOWN_TIMELEFT(src, relationship_request_cooldown))]."))
		return FALSE
	var/target_id
	for(var/ad_id in SSfamilytree.board)
		if(SSfamilytree.Token(ad_id) == token)
			target_id = ad_id
	var/list/target = SSfamilytree.board[target_id]
	if(!target)
		to_chat(parent, span_warning("It is gone."))
		return TRUE
	var/list/me = SSfamilytree.PrefInfo(src)
	if(!SSfamilytree.CanRequest(me, target) || !(relation in SSfamilytree.OfferedRelations(target, me["age"])))
		to_chat(parent, span_warning("It cannot be done."))
		return TRUE
	for(var/list/request in SSfamilytree.requests)
		if(request["from"] == me["id"] && request["to"] == target_id)
			return FALSE
	COOLDOWN_START(src, relationship_request_cooldown, 30 SECONDS)
	SSfamilytree.requests += list(list("from" = me["id"], "to" = target_id, "relation" = relation, "message" = html_encode(trim(text, MAX_REQUEST_LENGTH + 1)), "info" = me))
	notify_relationship(target["ckey"], "You have received a relationship request for: [target["name"]]!")
	return TRUE

/// Accepts or declines a request to this character, or declines it and blocks its sender
/datum/preferences/proc/answer_relationship_request(token, answer)
	var/my_id = "[parent.ckey]/[default_slot]"
	var/list/request
	for(var/list/candidate in SSfamilytree.requests)
		if(candidate["to"] == my_id && SSfamilytree.Token("[candidate["from"]]>[my_id]") == token)
			request = candidate
			break
	if(!request)
		return FALSE
	SSfamilytree.requests -= list(request)
	var/list/from = request["info"]
	switch(answer)
		if("block")
			family_blocks |= from["ckey"]
			save_family_data()
			for(var/list/other_request in SSfamilytree.requests.Copy())
				if(other_request["to"] == my_id && other_request["info"]["ckey"] == from["ckey"])
					SSfamilytree.requests -= list(other_request)
		if("accept")
			accept_relationship_request(request)
	return TRUE

/// Links this character with the sender of a request, in both savefiles and for this round
/datum/preferences/proc/accept_relationship_request(list/request)
	var/my_id = request["to"]
	var/my_name = read_preference(/datum/preference/text/name/character)
	var/list/from = request["info"]
	var/list/link = list(my_id, request["from"], LOWER_TEXT(request["relation"]), my_name, from["name"])
	if(request["relation"] == "Offspring")
		link[3] = "parent"
	if(request["relation"] == "Parent")
		link = list(request["from"], my_id, "parent", from["name"], my_name)
	var/datum/preferences/from_prefs = SSfamilytree.SlotPrefs(request["from"])
	if(!from_prefs)
		to_chat(parent, span_warning("That character is no longer available."))
		return
	if(!SSfamilytree.FindLink(family_links, link[1], link[2], link[3]))
		var/saved = TRUE
		for(var/datum/preferences/prefs in list(src, from_prefs))
			prefs.family_links += list(link + list(list()))
			if(!prefs.save_family_data())
				saved = FALSE
		if(!saved)
			for(var/datum/preferences/prefs in list(src, from_prefs))
				prefs.family_links -= list(SSfamilytree.FindLink(prefs.family_links, link[1], link[2], link[3]))
				prefs.save_family_data()
			to_chat(parent, span_warning("That relationship could not be saved."))
			return
	if(!SSfamilytree.FindLink(SSfamilytree.links, link[1], link[2], link[3]))
		SSfamilytree.links += list(link + list(list()))
	notify_relationship(from["ckey"], "[my_name] accepted the relationship request from [from["name"]].")

/// Tells another player about the board in chat, with a link that opens it
/datum/preferences/proc/notify_relationship(target_ckey, message)
	var/client/target = GLOB.directory[target_ckey]
	if(!target)
		return
	SEND_SOUND(target, sound('sound/misc/notice (2).ogg'))
	to_chat(target, span_notice("[message] <a href='?_src_=prefs;preference=family_board'>Open Relationships</a>"))

/// Returns this character's link behind a token
/datum/preferences/proc/find_relationship(token)
	var/my_id = "[parent.ckey]/[default_slot]"
	for(var/list/link in SSfamilytree.links)
		if((link[1] == my_id || link[2] == my_id) && SSfamilytree.Token("[link[1]]>[link[2]]") == token)
			return link

/// Turns a relationship off for this character, or back on. It only takes effect while neither side has it off
/datum/preferences/proc/toggle_relationship(token)
	var/list/link = find_relationship(token)
	if(!link)
		return FALSE
	var/my_id = "[parent.ckey]/[default_slot]"
	if(length(link) < 6)
		link += list(list())
	link[6] ^= my_id
	var/list/own = SSfamilytree.FindLink(family_links, link[1], link[2], link[3])
	if(own)
		if(length(own) < 6)
			own += list(list())
		own[6] = (my_id in link[6]) ? list(my_id) : list()
		save_family_data()
	return TRUE

/// Another player's character as the board shows it, for the examine panel. Has no client or savefile
/datum/preferences/family_snapshot/New()
	return

#undef MAX_AD_LENGTH
#undef MAX_REQUEST_LENGTH
