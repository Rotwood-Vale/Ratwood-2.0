/client/var/commandbar_thinking = FALSE
/client/var/commandbar_typing = FALSE

/client/proc/initialize_commandbar_spy()
	src << output('html/typing_indicator.html', "commandbar_spy")

/client/proc/handle_commandbar_typing(href_list)
	// Check if user has any text typed
	if(length(href_list["verb"]) < 1)
		if(commandbar_typing)
			commandbar_typing = FALSE
			stop_typing()

		if(commandbar_thinking)
			commandbar_thinking = FALSE
			stop_thinking()
		return

	if(!commandbar_thinking)
		commandbar_thinking = TRUE
		start_thinking()

	if(!commandbar_typing)
		commandbar_typing = TRUE
		start_typing()

/** Sets the mob as "thinking" - displays typing indicator and adds trait */
/client/proc/start_thinking()
	if(!mob)
		return FALSE
	ADD_TRAIT(mob, TRAIT_THINKING_IN_CHARACTER, CURRENTLY_TYPING_TRAIT)
	mob.display_typing_indicator()

/** Removes typing/thinking indicators and clears the trait */
/client/proc/stop_thinking()
	if(!mob)
		return FALSE
	REMOVE_TRAIT(mob, TRAIT_THINKING_IN_CHARACTER, CURRENTLY_TYPING_TRAIT)
	mob.clear_typing_indicator("cleared input")

/**
 * Handles the user typing. After a brief period of inactivity,
 * signals the client mob to revert to the "thinking" icon.
 */
/client/proc/start_typing()
	if(!mob || !HAS_TRAIT(mob, TRAIT_THINKING_IN_CHARACTER))
		return FALSE
	var/mob/client_mob = mob
	client_mob.display_typing_indicator()
	addtimer(CALLBACK(src, PROC_REF(stop_typing)), 5 SECONDS, TIMER_UNIQUE | TIMER_OVERRIDE | TIMER_STOPPABLE)

/**
 * Callback to remove the typing indicator after a brief period of inactivity.
 * If the user was typing IC, the thinking indicator is shown.
 */
/client/proc/stop_typing()
	if(isnull(mob))
		return FALSE
	if(!HAS_TRAIT(mob, TRAIT_THINKING_IN_CHARACTER))
		return FALSE
	var/mob/client_mob = mob
	client_mob.display_typing_indicator()

/// Whether a box of input_speech() is open
/client/var/speech_input_open = FALSE

/**
 * Asks the player to type something their character says or does, or an OOC message. Returns the raw text, or null if there is none.
 * The TGUI Speech Input setting picks the kind of box. Only one can be open at a time, asking for another returns null.
 *
 * Arguments:
 * * title - Title of the box
 * * message - Text above the input
 * * multiline - Whether the text may have line breaks
 * * max_length - The longest text the tgui box takes
 */
/client/proc/input_speech(title, message = "", multiline = FALSE, max_length = MAX_MESSAGE_LEN)
	if(speech_input_open)
		return null
	speech_input_open = TRUE
	var/text
	if(!prefs?.read_preference(/datum/preference/toggle/tgui_speech))
		if(multiline)
			text = input(src, message, title) as message|null
		else
			text = input(src, message, title) as text|null
		if(src)
			speech_input_open = FALSE
		return text

	var/mob/speaker = mob
	text = tgui_input_text(speaker, message, capitalize(title), max_length = max_length, multiline = multiline, encode = FALSE, strict_modern = TRUE)
	if(!src)
		return null
	speech_input_open = FALSE
	if(!text || mob != speaker)
		return null
	return multiline ? text : replacetext(text, regex("\[\\r\\n]+", "g"), " ")
