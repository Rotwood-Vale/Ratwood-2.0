GLOBAL_LIST_EMPTY_TYPED(schizohelps, /datum/schizohelp)

/mob
	COOLDOWN_DECLARE(schizohelp_cooldown)

/mob/proc/schizohelp(msg as text)
	if(!msg)
		return
	msg = copytext(sanitize(msg), 1, MAX_MESSAGE_LEN)
	if(!msg)
		return

	to_chat(src, span_info("<i>You ask the mentors...</i>\n[msg]"))
	var/datum/schizohelp/ticket = new(src)
	var/display_name = get_schizo_name()
	var/message = span_info("<i>[display_name] meditates...</i>\n[msg]")
	var/message_admins = span_info("<i>[display_name] ([key || "NO KEY"]) [ADMIN_FLW(src)] [ADMIN_SM(src)] meditates...</i>\n[msg]")
	for(var/client/voice in (GLOB.clients - client))
		if(!voice.prefs.read_preference(/datum/preference/toggle/be_voice) || check_rights_for(voice, R_ADMIN))
			continue
		var/answer_button = span_info("(<a href='?src=[voice];schizohelp=[REF(ticket)];'>ANSWER</a>)")
		to_chat(voice, "[message] [answer_button]")

	for(var/client/admin in GLOB.admins)
		if(!admin.prefs.read_preference(/datum/preference/toggle/admin/prayers))
			continue
		var/answer_button = span_info("(<a href='?src=[admin];schizohelp=[REF(ticket)];'>ANSWER</a>)")
		to_chat(admin, type = MESSAGE_TYPE_PRAYER, html = "[message_admins] [answer_button]")
	COOLDOWN_START(src, schizohelp_cooldown, 1 MINUTES)
	// Comes out as... GAME: MENTOR HELP: GreedyPelican42/(Lord Featherton the Great) asked : How do I fly?
	log_game("MENTOR HELP: [key_name(src)] asked : [msg]")

/mob/proc/get_schizo_name()
	var/static/list/possible_adjectives = list(
		"Indecisive",
		"Doubtful",
		"Confused",
		"Hysteric",
		"Unstable",
		"Unsure",
		"Unsettled",
	)
	var/static/list/possible_nouns = list(
		"Fool",
		"Madman",
		"Nimrod",
		"Lunatic",
		"Imbecile",
		"Simpleton",
	)
	/// generate a consistent but anonymous name
	var/static/fumbling_seed = text2num(GLOB.rogue_round_id)
	var/md5_num = text2num(md5(real_name || src.name))
	var/adjective = possible_adjectives[(md5_num % length(possible_adjectives)) + 1]
	var/noun = possible_nouns[(round(md5_num * noise_hash(md5_num, fumbling_seed)) % length(possible_nouns)) + 1]
	return "[adjective] [noun]"

/client/proc/answer_schizohelp(datum/schizohelp/schizo)
	if(QDELETED(schizo))
		to_chat(src, span_warning("This meditation can no longer be answered..."))
		return
	if(schizo.owner == src.mob)
		to_chat(src, span_warning("I can't answer my own meditation!"))
		return
	var/answer = input("Answer their meditations...", "VOICE")
	if(!answer || QDELETED(schizo))
		return
	schizo.answer_schizo(answer, src.mob)

/datum/schizohelp
	/// Guy who made this schizohelp "ticket"
	var/mob/owner
	/// Answers we got so far, indexed by client key
	var/list/answers = list()
	/// How many answers we can get at maximum
	var/max_answers = 5
	/// How much time we have to be answered
	var/timeout = 5 MINUTES

/datum/schizohelp/New(mob/owner)
	. = ..()
	if(owner)
		src.owner = owner
		RegisterSignal(owner, COMSIG_QDELETING, PROC_REF(owner_qdeleted))
	GLOB.schizohelps += src
	if(timeout)
		QDEL_IN(src, timeout)
	
/datum/schizohelp/Destroy(force)
	. = ..()
	owner = null
	answers = null
	GLOB.schizohelps -= src

/datum/schizohelp/proc/answer_schizo(answer, mob/voice)
	if(QDELETED(src) || !voice.client)
		return
	answer = copytext(sanitize(answer), 1, MAX_MESSAGE_LEN)
	to_chat(owner, "<i>I hear a voice in my head...\n<b>[answer]</i></b>")

	for(var/client/listener in (GLOB.clients - owner.client))
		if(listener in GLOB.admins)
			if(!listener.prefs.read_preference(/datum/preference/toggle/admin/prayers))
				continue
			to_chat(listener, span_info("<i>[voice] ([voice.key || "NO KEY"]) [ADMIN_FLW(owner)] [ADMIN_SM(owner)] answered [owner] ([owner.key || "NO KEY"])'s [ADMIN_FLW(owner)] [ADMIN_SM(owner)] meditation:</i>\n[answer]"))
		else
			if(!listener.prefs.read_preference(/datum/preference/toggle/be_voice))
				continue
			to_chat(listener, span_info("Someone answers:<i>[answer]</i>"))
	// Comes out to GAME: MENTOR HELP: GilbertRobert1337/(Generic Bandito) answered CluelessSherlock01/(Greatest Detective)'s medition : You can look for footsteps by right clicking the eyeball HUD.
	log_game("MENTOR HELP: [key_name(voice)] answered [key_name(owner)]'s meditation : [answer]")
	answers[voice.key] = answer
	if(length(answers) >= max_answers)
		qdel(src)

/datum/schizohelp/proc/owner_qdeleted(mob/source)
	if(QDELETED(src))
		return
	UnregisterSignal(owner, COMSIG_QDELETING)
	qdel(src)
