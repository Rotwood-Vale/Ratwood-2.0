/datum/keybinding/dsay
	category = CATEGORY_COMMUNICATION
	weight = WEIGHT_HIGHEST
	hotkey_keys = list("U")
	name = "DSAY"
	full_name = "Dead Chat"
	description = "Chat for ghosts."
	speech_channel = /datum/speech_channel/dead

/datum/keybinding/dsay/down(client/user)
	if(!user.open_speech_window(src))
		user.get_dead_say()
	return TRUE


/client/proc/get_dead_say()
	if (!isobserver(mob) && !holder)
		to_chat(src, span_danger("I need to be a ghost to use dead-chat!"))
		return

	var/msg = input_speech("dsay")

	if (isnull(msg))
		return

	do_dsay(msg)


/client/verb/dsay()
	set name = "DSAY"
	set desc = "Dead Chat. OOC chat visible only to ghosts."
	set category = "OOC"

	get_dead_say()


/// Returns whether this client has dead chat turned off, for everyone or only while an admin is not a ghost
/client/proc/hides_dsay()
	if(!prefs.read_preference(/datum/preference/toggle/deadchat))
		return TRUE
	return holder && !isobserver(mob) && !prefs.read_preference(/datum/preference/toggle/admin/dsay)

/client/proc/do_dsay(msg as text)
	if(!mob)
		return

	if(!holder)
		if(findtext(msg, "byond://"))
			to_chat(src, "<B>Advertising other servers is not allowed.</B>")
			log_admin("[key_name(src)] has attempted to advertise in DSAY: [msg]")
			return

	if(GLOB.say_disabled)	//This is here to try to identify lag problems
		to_chat(src, span_danger("Speech is currently admin-disabled."))
		return

	if(prefs.muted & MUTE_DEADCHAT)
		to_chat(src, span_danger("I cannot use DSAY (temp muted)."))
		return

	if(is_banned_from(ckey, "Deadchat"))
		to_chat(src, span_danger("I cannot use DSAY (perma muted)."))
		return

	if(handle_spam_prevention(msg, MUTE_DEADCHAT))
		return

	if(hides_dsay())
		to_chat(src, span_danger("You have DSAY muted."))
		return

	msg = copytext(sanitize(msg), 1, MAX_MESSAGE_LEN)
	mob.log_talk(msg, LOG_DSAY)

	if(!msg)
		return

	var/rank_name
	var/player_name = mob.name
	var/deadbarks = pick("moans", "groans", "complains", "whines")
	var/adjectives = pick("Ghastly", "Spectral", "Phantom", "Spooky")

	if(src in GLOB.admins)
		rank_name = holder.rank
		if(holder.fakekey)
			rank_name = pick(strings("admin_nicknames.json", "ranks", "config"))
			player_name = pick(strings("admin_nicknames.json", "names", "config"))
	if(ckey in GLOB.anonymize)
		player_name = "[adjectives] Spectator"

	for(var/mob/M in GLOB.player_list)
		if(M.client.hides_dsay())
			continue

		var/prefix = "DSAY: "
		if(M.client in GLOB.admins)
			prefix += "([mob.ckey]) <A href='?_src_=holder;[HrefToken()];adminplayeropts=[REF(mob)]]'>\[PP\]</font></a>"

		var/rendered = span_deadsay("<span class='prefix'>[prefix]</span> <span class='name'>[rank_name ? "([rank_name])" : ""][player_name]</span> [deadbarks], <span class='message'>\"[emoji_parse(msg)]\"</span>")
		if(isobserver(M) || (M.client in GLOB.admins))
			to_chat(M, rendered)
