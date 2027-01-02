#define SPEECH_WINDOW_ID "tgui_say"

/// The speech window, while the TGUI Speech Input setting is on
/client/var/datum/speech_window/speech_window
/// Ids of the macros that open the speech window, see update_speech_macros()
/client/var/list/speech_macros

/// Loads the hidden speech window or takes it away, to match the TGUI Speech Input setting
/client/proc/update_speech_window()
	if(!prefs.read_preference(/datum/preference/toggle/tgui_speech))
		QDEL_NULL(speech_window)
		update_speech_macros()
		return
	if(!speech_window)
		speech_window = new(src)
		speech_window.load()

/// Opens the speech window for a keybinding. Returns FALSE when the player has no loaded speech window, so the caller has to ask for the text itself. Does nothing while such a box is already open
/client/proc/open_speech_window(datum/keybinding/keybind)
	if(speech_input_open)
		return TRUE
	if(!speech_window?.ready)
		return FALSE
	speech_window.window.send_raw_message(speech_window.get_open_message(keybind))
	return TRUE

/**
 * Makes the speech keys open the speech window on the player's side, without waiting for the server.
 * In classic input mode the keys still go through the server, as the input bar has the focus there.
 */
/client/proc/update_speech_macros()
	for(var/macro_id in speech_macros)
		winset(src, macro_id, "parent=null")
	speech_macros = null
	if(!prefs.hotkeys || !speech_window?.ready)
		return
	var/list/macros = speech_window.get_macros(prefs)
	for(var/key_combination in macros)
		var/macro_id = "speech-[length(speech_macros)]"
		LAZYADD(speech_macros, macro_id)
		winset(src, macro_id, "parent=[SKIN_MACROSET_HOTKEYS];name=\"[key_combination]\";command=[macros[key_combination]]")

/**
 * A small window for typing what the character says and does, and for OOC messages.
 *
 * It is loaded once and then stays hidden. The page shows and hides itself, so opening it takes no trip to the server.
 * The channels it can speak in are the /datum/speech_channel types.
 */
/datum/speech_window
	/// The player it belongs to
	var/client/client
	/// The window the page is in
	var/datum/tgui_window/window
	/// Whether the page has loaded
	var/ready = FALSE
	/// Whether the player has the window open
	var/window_open = FALSE

/datum/speech_window/New(client/client)
	src.client = client

/datum/speech_window/Destroy(force)
	close()
	if(window)
		window.unsubscribe(src)
		window.close(can_be_suspended = FALSE)
		client?.tgui_windows -= window.id
		QDEL_NULL(window)
	client = null
	return ..()

/// Loads the page into a hidden window
/datum/speech_window/proc/load()
	window = new(client, SPEECH_WINDOW_ID)
	window.subscribe(src, PROC_REF(on_message))
	window.initialize(
		strict_mode = TRUE,
		fancy = TRUE,
		assets = list(
			get_asset_datum(/datum/asset/simple/roguefonts),
			get_asset_datum(/datum/asset/simple/tgui_say),
		),
		hidden = TRUE,
	)

/// Returns the encoded message that opens the page in the channel of a keybinding
/datum/speech_window/proc/get_open_message(datum/keybinding/keybind)
	var/datum/speech_channel/channel = keybind.speech_channel
	return TGUI_CREATE_MESSAGE("open", list("channel" = initial(channel.name), "big" = keybind.speech_big))

/**
 * Returns the macros for the speech keys, as key combinations mapped to their commands.
 *
 * BYOND also runs the macro of "T" for Shift+T, unless that has its own. So every other combination of the key
 * gets a macro too, which passes the key to the server as usual.
 */
/datum/speech_window/proc/get_macros(datum/preferences/prefs)
	var/list/keybinds = prefs.read_preference(/datum/preference/keybinds)
	var/list/speech_keys = list()
	for(var/keys in keybinds)
		if(get_speech_keybind(prefs, keybinds[keys]))
			var/plain_key = keys
			for(var/modifier in list("Alt", "Ctrl", "Shift"))
				plain_key = replacetext(plain_key, regex("^[modifier](?=.)"), "")
			speech_keys |= plain_key
	var/list/macros = list()
	for(var/key in speech_keys)
		for(var/alt in list("", "Alt+"))
			for(var/ctrl in list("", "Ctrl+"))
				for(var/shift in list("", "Shift+"))
					var/modifiers = "[alt][ctrl][shift]"
					var/datum/keybinding/keybind = get_speech_keybind(prefs, keybinds["[replacetext(modifiers, "+", "")][key]"])
					macros["[modifiers][key]"] = keybind \
						? "\".output [SPEECH_WINDOW_ID].browser:update [get_open_message(keybind)]\"" \
						: "\"KeyDown [key]\""
	return macros

/// Returns the keybinding if a key does nothing but open the speech window
/datum/speech_window/proc/get_speech_keybind(datum/preferences/prefs, list/keybind_names)
	if(length(keybind_names) != 1)
		return null
	var/datum/keybinding/keybind = GLOB.keybindings_by_name[keybind_names[1]]
	return keybind?.speech_channel && keybind.is_accessible(prefs) ? keybind : null

/// Sends the page its channels and look
/datum/speech_window/proc/send_props()
	var/list/channels = list()
	for(var/channel_name in GLOB.speech_channels)
		var/datum/speech_channel/channel = GLOB.speech_channels[channel_name]
		channels += list(list(
			"name" = channel.name,
			"color" = channel.color,
			"maxLength" = channel.max_length,
			"multiline" = channel.multiline,
			"cycles" = channel.cycles,
		))
	window.send_message("props", list(
		"channels" = channels,
		"theme" = client.prefs.read_preference(/datum/preference/choiced/tgui_theme),
	))

/// Shows or hides the typing indicator, depending on the channel
/datum/speech_window/proc/show_typing(datum/speech_channel/channel)
	if(channel.shows_typing)
		client.mob.display_typing_indicator()
	else
		client.mob.clear_typing_indicator("changed channel")

/// Handles the messages of the page. Returns TRUE to keep them from the window datum
/datum/speech_window/proc/on_message(type, list/payload, list/href_list)
	switch(type)
		if("ready")
			ready = TRUE
			winset(client, null, "[window.id].is-visible=false;[window.id].can-close=false;[window.id].background-color=#000000;[window.id].browser.background-color=#000000")
			send_props()
			client.update_speech_macros()
			return TRUE
		if("close")
			close()
			return TRUE
		if("open", "channel", "act/entry")
			var/datum/speech_channel/channel = islist(payload) && istext(payload["channel"]) && GLOB.speech_channels[payload["channel"]]
			if(!channel)
				return TRUE
			if(type == "open")
				open(channel)
			else if(!window_open)
				return TRUE
			else if(type == "channel")
				show_typing(channel)
			else
				say_entry(channel, payload["entry"])
			return TRUE
	return FALSE

/// The page was opened with a key
/datum/speech_window/proc/open(datum/speech_channel/channel)
	client.release_held_keys()
	if(!channel.can_speak(client))
		window.send_message("close")
		close()
		return
	window_open = TRUE
	show_typing(channel)

/// The page was closed
/datum/speech_window/proc/close()
	window_open = FALSE
	client?.mob?.clear_typing_indicator("closed input")

/// Gives the focus back to the window if the player has it open. Called when another window took it
/datum/speech_window/proc/take_focus()
	if(!window_open)
		return FALSE
	winset(client, "[window.id].browser", "focus=true")
	return TRUE

/// Says what the player typed. The page has closed itself already
/datum/speech_window/proc/say_entry(datum/speech_channel/channel, text)
	close()
	if(!istext(text) || !channel.can_speak(client))
		return
	text = trim(copytext_char(text, 1, channel.max_length + 1))
	if(!channel.multiline)
		text = replacetext(text, regex("\[\\r\\n]+", "g"), " ")
	if(length(text))
		INVOKE_ASYNC(channel, TYPE_PROC_REF(/datum/speech_channel, speak), client.mob, text)

#undef SPEECH_WINDOW_ID
