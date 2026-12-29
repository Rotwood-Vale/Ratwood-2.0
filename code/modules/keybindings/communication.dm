/datum/keybinding/client/communication
	category = CATEGORY_COMMUNICATION

/datum/keybinding/client/communication/say
	hotkey_keys = list("T")
	name = "Say"
	full_name = "Say"
	speech_channel = /datum/speech_channel/say

/datum/keybinding/client/communication/say/down(client/user)
	if(!user.open_speech_window(src))
		user.mob.say_typing_indicator()
	return TRUE

/datum/keybinding/client/communication/me
	hotkey_keys = list("M")
	name = "Me"
	full_name = "Me (emote)"
	speech_channel = /datum/speech_channel/me

/datum/keybinding/client/communication/me/down(client/user)
	if(!user.open_speech_window(src))
		user.mob.me_typing_indicator()
	return TRUE

/datum/keybinding/client/communication/me_big
	hotkey_keys = list(",")
	name = "Me (big)"
	full_name = "Me (big emote)"
	speech_channel = /datum/speech_channel/me
	speech_big = TRUE

/datum/keybinding/client/communication/me_big/down(client/user)
	if(!user.open_speech_window(src))
		user.mob.me_big_verb_indicator()
	return TRUE

/datum/keybinding/client/communication/subtle
	hotkey_keys = list()
	name = "Subtle"
	full_name = "Subtle (emote)"
	speech_channel = /datum/speech_channel/subtle

/datum/keybinding/client/communication/subtle/down(client/user)
	if(!user.open_speech_window(src))
		user.mob.subtle_verb()
	return TRUE

/datum/keybinding/client/communication/subtle_big
	hotkey_keys = list()
	name = "Subtle (big)"
	full_name = "Subtle (big emote)"
	speech_channel = /datum/speech_channel/subtle
	speech_big = TRUE

/datum/keybinding/client/communication/subtle_big/down(client/user)
	if(!user.open_speech_window(src))
		user.mob.subtle_big_verb()
	return TRUE
