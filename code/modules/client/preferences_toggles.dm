//this works as is to create a single checked item, but has no back end code for toggleing the check yet
#define TOGGLE_CHECKBOX(PARENT, CHILD) PARENT/CHILD/abstract = TRUE;PARENT/CHILD/checkbox = CHECKBOX_TOGGLE;PARENT/CHILD/verb/CHILD

//Example usage TOGGLE_CHECKBOX(datum/verbs/menu/Settings/Ghost/chatterbox, toggle_ghost_ears)()
#ifdef TESTING
//override because we don't want to save preferences twice.
/datum/verbs/menu/Settings/Set_checked(client/C, verbpath)
	if (checkbox == CHECKBOX_GROUP)
		C.prefs.menuoptions[type] = verbpath
	else if (checkbox == CHECKBOX_TOGGLE)
		var/checked = Get_checked(C)
		C.prefs.menuoptions[type] = !checked
		winset(C, "[verbpath]", "is-checked = [!checked]")

/datum/verbs/menu/Settings/verb/setup_character()
	set name = "Character Preferences"
	set category = "Preferences.Options"
	set desc = ""
	set hidden = 1
	usr.client.prefs.current_tab = 1
	usr.client.prefs.ShowChoices(usr)
#endif

/client/verb/setup_character()
	set name = "Character Preferences"
	set category = "Preferences.Options"
	set desc = ""
	if(prefs)
		usr.client.prefs.current_tab = 1
		usr.client.prefs.ShowChoices(usr, 4)

/client/verb/toggle_options_menu()
	set name = "Toggles"
	set category = "Preferences.Options"
	set desc = ""

	if(!prefs)
		return

	if(!toggles_menu)
		toggles_menu = new(src)

	toggles_menu.ui_interact(mob)

/client/verb/keybindings_menu()
	set name = "Keybindings"
	set category = "Preferences.Options"
	set desc = ""

	if(!prefs)
		return

	prefs.SetKeybinds(mob, FALSE)

/datum/toggle_options_menu
	var/client/owner

/datum/toggle_options_menu/New(client/C)
	. = ..()
	owner = C

/datum/toggle_options_menu/Destroy(force)
	if(owner?.toggles_menu == src)
		owner.toggles_menu = null
	owner = null
	return ..()

/datum/toggle_options_menu/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ToggleOptionsMenu", "Toggles")
		ui.set_state(GLOB.always_state)
		ui.open()

/datum/toggle_options_menu/ui_static_data(mob/user)
	var/static/list/toggle_categories = list("Character", "Graphics", "Visuals", "Character Gallery", "Gameplay", "Audio", "Content")
	var/list/categories = list()
	for(var/category in toggle_categories)
		categories += list(compile_preference_category(category))
	return list("categories" = categories)

/datum/toggle_options_menu/ui_data(mob/user)
	var/list/values = list()
	for(var/category in GLOB.preference_categories)
		values += owner?.prefs?.compile_preference_values(category)
	return list("values" = values)

/datum/toggle_options_menu/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(. || action != "set_preference" || !owner?.prefs)
		return
	return owner.prefs.set_preference_from_ui(params["key"], params["value"])

/client/verb/toggle_fullscreen()
	set name = "ToggleFullscreen"
	set desc = ""
	set hidden = 1
	prefs?.flip_preference(/datum/preference/toggle/fullscreen)

/client/verb/toggle_screenshake()
	set name = "Toggle Screen Shake"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/shake) ? "Screen shake enabled." : "Screen shake disabled.")

/client/verb/toggle_redflash()
	set name = "Toggle Anti-Eyestrain"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/no_redflash) ? "Your screen will no longer flash red or white from pain or other events." : "Your screen will now flash red or white from pain or other events.")

/client/verb/masked_examine()
	set name = "Toggle Masked Examine"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/masked_examine) ? "Your character information will be viewable when masked." : "Your character information will no longer be viewable when masked.")

/client/verb/toggle_topexamine()
	set name = "Toggle Top Examine"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/top_examine) ? "Main examine text will now be shown at the top of the examine block." : "Main examine text will now be shown at the bottom of the examine block.")

/client/verb/toggle_mouseover_role()
	set name = "Toggle Mouseover Role"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/show_mouseover_role) ? "Role text will now be shown under player mouseover names." : "Role text will no longer be shown under player mouseover names.")

/client/verb/toggle_gallery_plain()
	set name = "Toggle Plain Gallery"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/gallery_plain) ? "The Image Gallery will show only artwork and basic navigation the next time you open it, with no cards, frames, backdrops, gallery animations or sounds." : "The Image Gallery will follow your other gallery settings the next time you open it.")

/client/verb/toggle_gallery_backdrop()
	set name = "Toggle Gallery Backdrop"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/gallery_effect/backdrop) ? "Gallery backdrops enabled." : "Gallery backdrops disabled.")

/client/verb/toggle_gallery_card_deal()
	set name = "Toggle Art Card Deal"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/gallery_effect/card_deal) ? "Art cards will now be dealt in." : "Art cards will now fade in.")

/client/verb/toggle_gallery_image_sounds()
	set name = "Toggle Art Card Sounds"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/gallery_effect/image_sounds) ? "Art card sounds enabled." : "Art card sounds disabled.")

/client/verb/toggle_gallery_image_tilt()
	set name = "Toggle Art Card Tilt"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/gallery_effect/image_tilt) ? "Art card tilt enabled." : "Art card tilt disabled.")

/client/verb/toggle_gallery_candle_flicker()
	set name = "Toggle Gallery Candle Flicker"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/gallery_effect/candle_flicker) ? "Gallery candle flicker enabled." : "Gallery candle flicker disabled.")

/client/verb/toggle_gallery_easter_eggs()
	set name = "Toggle Gallery Easter Eggs"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/gallery_effect/easter_eggs) ? "Gallery easter eggs enabled." : "Gallery easter eggs disabled.")

/client/verb/nsfw_examine_always()
	set name = "Toggle NSFW Examine"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/nsfw_examine_always) ? "Your character NSFW information will always be visible." : "Your character NSFW information will only be visible when nude.")

/client/verb/mute_anthro_noises()
	set name = "Toggle Anthro Noise Emotes"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/mute_anthro_noises) ? "You can no longer hear anthro noise emotes." : "You will now hear anthro noise emotes.")

/client/verb/autoconsume()
	set name = "Toggle AutoConsume"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/autoconsume) ? "You will now try to repeatedly consume/feed food/drinks" : "You will no longer try to repeatedly consume/feed food/drinks")

/client/verb/toggle_autoblooddrink()
	set name = "Toggle Auto Blood Drinking"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/autoblooddrink) ? "You will now automatically repeat blood drinking from a grabbed limb." : "You will no longer automatically repeat blood drinking.")

/client/verb/toggle_autowoodcut()
	set name = "Toggle AutoWoodcut"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/autowoodcut) ? "You will now automatically continue chopping trees." : "You will no longer automatically continue chopping trees.")

/client/verb/toggle_autopicking()
	set name = "Toggle AutoPicking"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/autopicking) ? "You will now automatically continue mining rock walls." : "You will no longer automatically continue mining rock walls.")

/client/verb/toggle_hide_unavailable_emotes()
	set name = "Toggle Hide Unavailable Noises"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/hide_unavailable_emotes) ? "Unavailable noise verbs are now hidden." : "Unavailable noise verbs are now visible.")

/client/verb/toggle_ERP()
	set name = "Toggle ERP Panel"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/sexable) ? "Others can play with you." : "Others can't touch you.")

/client/verb/toggle_ERP_visuals()
	set name = "Toggle ERP Visual Effects"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/erp_visuals) ? "ERP visual effects enabled." : "ERP visual effects disabled.")

/client/verb/toggle_Chastity()
	set name = "Toggle Chastity Content"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/chastenable) ? "Chastity content enabled." : "Chastity content disabled.")

/client/verb/toggle_extreme_ERP()
	set name = "Toggle Extreme ERP Content"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/extreme_erp) ? "Extreme ERP content enabled in the ERP panel." : "Extreme ERP content disabled in the ERP panel.")

/client/verb/toggle_facial_brands()
	set name = "Toggle Facial Branding"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/facial_brands) ? "Your head area can now be branded by others." : "Your head area can no longer be branded by others.")

/client/verb/toggle_sensitive_brands()
	set name = "Toggle Sensitive Branding"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/sensitive_brands) ? "Your genital and breast organs can now be branded by others." : "Your genital and breast organs can no longer be branded by others.")

/client/verb/toggle_pubes()
	set name = "Toggle Pubic Hair Descriptors"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/pubes) ? "Pubic hair descriptors are now visible when examining exposed players." : "You will no longer see pubic hair descriptions when examining exposed players.")

/client/verb/toggle_pits()
	set name = "Toggle Armpit Hair Descriptors"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/pits) ? "Armpit hair descriptors are now visible when examining exposed players." : "You will no longer see armpit hair descriptors when examining players.")

/client/verb/toggle_descriptor_color()
	set name = "Toggle Colored Descriptors"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/descriptor_color) ? "Genital and body hair descriptor colors are now visible." : "Genital and body hair descriptor colors are no longer visible.")

/client/verb/toggle_oviposition()
	set name = "Toggle Oviposition Content"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/oviposition) ? "Oviposition content enabled." : "Oviposition content disabled.")

/client/verb/toggle_edging()
	set name = "Toggle Edging Content"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/edging) ? "You ENDVRE through orgasms." : "You will no longer ENDVRE through orgasms.")

/client/verb/toggle_free_use_default()
	set name = "Toggle Free Use Default"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/free_use_default) ? "You will now start with Free Use enabled by default." : "You will no longer start with Free Use enabled by default.")

/client/verb/toggle_voting_popup()
	set name = "Toggle Voting Popup"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/voting_popup) ? "You will see a popup of the voting ui as a vote is called." : "You will no longer see a popup of the voting ui as a vote is called.")

/client/verb/toggle_cursed_collars()
	set name = "Toggle Cursed Collars"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/cursed_collarable) ? "You can now be collared." : "You are no longer able to be collared")

/client/verb/toggle_milkable()
	set name = "Toggle Breast Milking"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/milkable) ? "You can now be milked by other players." : "Other players can no longer milk you.")

/client/verb/toggle_manticore_tail_messages_pref()
	set name = "Toggle Tailmaws"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/manticore_tail_messages) ? "You will now see tailmaw content." : "You will no longer see tailmaw content.")

/client/verb/toggle_compliance_notifs()
	set name = "Toggle Compliance Notifs"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/compliance_notifs) ? "You will receive chat notifications when enabling or disabling Compliance Mode." : "You will no longer be notified in chat when toggling Compliance Mode.")

/client/verb/toggle_skillcap_notifs()
	set name = "Toggle Skillcap Notifs"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/skillcap_notifs) ? "You will receive notifications when hitting your character's experience cap in a skill." : "You will no longer be notified in chat when hitting your character's experience cap in a skill.")

/client/verb/toggle_examine_blocks()
	set name = "Toggle Examine Blocks"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/no_examine_blocks) ? "You will no longer see examined items in boxes." : "You will now see examined items in boxes.")

/client/verb/toggle_wildshape_name()
	set name = "Toggle Wildshape Name"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/wildshape_name) ? "You will show your character's name when wildshaping as a Druid." : "You will hide your character's name when wildshaping as a Druid and appear solely as your animal form.")

/client/verb/toggle_autopunctuation()
	set name = "Toggle Autopunctuation"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/no_autopunctuate) ? "Your messages will no longer be automatically punctuated." : "Your messages will now be automatically punctuated.")

/client/verb/toggle_language_fonts()
	set name = "Toggle Language Fonts"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/no_language_fonts) ? "You will no longer see languages in their stylized fonts." : "You will now see languages in their stylized fonts.")

/client/verb/toggle_language_icon()
	set name = "Toggle Language Icon"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/no_language_icon) ? "You will no longer see the language icon in front of a language." : "You will now see the language icon in front of a language.")

/client/verb/toggle_lobby_music()
	set name = "Toggle Lobby Music"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/lobby_music) ? "You will now hear music in the lobby." : "You will no longer hear music in the lobby.")

/client/verb/toggle_roleplay_ads()
	set name = "Roleplay Ads (Toggle)"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/roleplay_ads) ? "You will now be notified of new roleplay ads." : "You will no longer be notified of new roleplay ads.")

/client/verb/cmode_strip()
	set name = "Combat Mode Stripping"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/cmode_stripping) ? "You will be able to open the strip menu in combat mode." : "You will not be able to open the strip menu in combat mode.")

/client/verb/vocal_barks()
	set name = "Hear Vocal Barks"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/hear_barks) ? "You will hear vocal barks." : "You will not hear vocal barks.")

/client/verb/toggle_xptext()
	set name = "Toggle XP Text"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/xp_text) ? "You will see XP pop ups." : "You will not see XP pop ups.")

/client/verb/toggle_floatingtext()
	set name = "Toggle Floating Text"
	set hidden = 1
	if(prefs)
		to_chat(src, prefs.flip_preference(/datum/preference/toggle/floating_text) ? "You will see floating text." : "You will not see any floating text.")

/client/verb/toggle_Chastity_Hardmode()
	set name = "Toggle Permanent Binding"
	set hidden = 1
	if(prefs)
		request_permanent_binding(!prefs.read_preference(/datum/preference/toggle/chastity_hardmode))

/client/verb/stop_sounds_rogue()
	set name = "StopSounds"
	set category = "Preferences.Audio"
	if(mob)
		SEND_SOUND(mob, sound(null))
	tgui_panel?.stop_music()

/client/verb/toggle_hitzonetext() // Whether the user can see a text popup for where they got hit.
	set category = "Preferences.Options"
	set name = "Toggle Hitzone Text"
	if(prefs)
		prefs.floating_text_toggles ^= HITZONE_TEXT
		prefs.save_preferences()
	to_chat(src, "You will[prefs.floating_text_toggles & HITZONE_TEXT ? "" : " not"] see floating text for where you were hit.")

/client/verb/toggle_deadchat() // Whether the user can see DSAY or not.
	set name = "Show/Hide Deadchat"
	set desc ="Toggles seeing deadchat"
	set hidden = 1
	if(!prefs)
		return
	var/enabled = prefs.flip_preference(/datum/preference/toggle/deadchat)
	to_chat(src, "You will [enabled ? "now" : "no longer"] see deadchat.")
	if(holder)
		SSblackbox.record_feedback("nested tally", "admin_toggle", 1, list("Toggle Deadchat Visibility", "[enabled ? "Enabled" : "Disabled"]"))

/*
//toggles
/datum/verbs/menu/Settings/Ghost/chatterbox
	name = "Chat Box Spam"

TOGGLE_CHECKBOX(/datum/verbs/menu/Settings/Ghost/chatterbox, toggle_ghost_ears)()
	set name = "Show/Hide GhostEars"
	set category = "Preferences.Options"
	set desc = ""
	set hidden = 1
	usr.client.prefs.chat_toggles ^= CHAT_GHOSTEARS
	to_chat(usr, "As a ghost, you will now [(usr.client.prefs.chat_toggles & CHAT_GHOSTEARS) ? "see all speech in the world" : "only see speech from nearby mobs"].")
	usr.client.prefs.save_preferences()
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Toggle Ghost Ears", "[usr.client.prefs.chat_toggles & CHAT_GHOSTEARS ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!
/datum/verbs/menu/Settings/Ghost/chatterbox/toggle_ghost_ears/Get_checked(client/C)
	return C.prefs.chat_toggles & CHAT_GHOSTEARS

TOGGLE_CHECKBOX(/datum/verbs/menu/Settings/Ghost/chatterbox, toggle_ghost_sight)()
	set name = "Show/Hide GhostSight"
	set category = "Preferences.Options"
	set desc = ""
	set hidden = 1
	usr.client.prefs.chat_toggles ^= CHAT_GHOSTSIGHT
	to_chat(usr, "As a ghost, you will now [(usr.client.prefs.chat_toggles & CHAT_GHOSTSIGHT) ? "see all emotes in the world" : "only see emotes from nearby mobs"].")
	usr.client.prefs.save_preferences()
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Toggle Ghost Sight", "[usr.client.prefs.chat_toggles & CHAT_GHOSTSIGHT ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!
/datum/verbs/menu/Settings/Ghost/chatterbox/toggle_ghost_sight/Get_checked(client/C)
	return C.prefs.chat_toggles & CHAT_GHOSTSIGHT

TOGGLE_CHECKBOX(/datum/verbs/menu/Settings/Ghost/chatterbox, toggle_ghost_whispers)()
	set name = "Show/Hide GhostWhispers"
	set category = "Preferences.Options"
	set desc = ""
	set hidden = 1
	usr.client.prefs.chat_toggles ^= CHAT_GHOSTWHISPER
	to_chat(usr, "As a ghost, you will now [(usr.client.prefs.chat_toggles & CHAT_GHOSTWHISPER) ? "see all whispers in the world" : "only see whispers from nearby mobs"].")
	usr.client.prefs.save_preferences()
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Toggle Ghost Whispers", "[usr.client.prefs.chat_toggles & CHAT_GHOSTWHISPER ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!
/datum/verbs/menu/Settings/Ghost/chatterbox/toggle_ghost_whispers/Get_checked(client/C)
	return C.prefs.chat_toggles & CHAT_GHOSTWHISPER

TOGGLE_CHECKBOX(/datum/verbs/menu/Settings/Ghost/chatterbox, toggle_ghost_radio)()
	set name = "Show/Hide GhostRadio"
	set category = "Preferences.Options"
	set desc = ""
	set hidden = 1
	usr.client.prefs.chat_toggles ^= CHAT_GHOSTRADIO
	to_chat(usr, "As a ghost, you will now [(usr.client.prefs.chat_toggles & CHAT_GHOSTRADIO) ? "see radio chatter" : "not see radio chatter"].")
	usr.client.prefs.save_preferences()
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Toggle Ghost Radio", "[usr.client.prefs.chat_toggles & CHAT_GHOSTRADIO ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc! //social experiment, increase the generation whenever you copypaste this shamelessly GENERATION 1
/datum/verbs/menu/Settings/Ghost/chatterbox/toggle_ghost_radio/Get_checked(client/C)
	return C.prefs.chat_toggles & CHAT_GHOSTRADIO

TOGGLE_CHECKBOX(/datum/verbs/menu/Settings/Ghost/chatterbox, toggle_ghost_pda)()
	set name = "Show/Hide GhostPDA"
	set category = "Preferences.Options"
	set desc = ""
	set hidden = 1
	usr.client.prefs.chat_toggles ^= CHAT_GHOSTPDA
	to_chat(usr, "As a ghost, you will now [(usr.client.prefs.chat_toggles & CHAT_GHOSTPDA) ? "see all pda messages in the world" : "only see pda messages from nearby mobs"].")
	usr.client.prefs.save_preferences()
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Toggle Ghost PDA", "[usr.client.prefs.chat_toggles & CHAT_GHOSTPDA ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!
/datum/verbs/menu/Settings/Ghost/chatterbox/toggle_ghost_pda/Get_checked(client/C)
	return C.prefs.chat_toggles & CHAT_GHOSTPDA

/datum/verbs/menu/Settings/Ghost/chatterbox/Events
	name = "Events"

//please be aware that the following two verbs have inverted stat output, so that "Toggle Deathrattle|1" still means you activated it
TOGGLE_CHECKBOX(/datum/verbs/menu/Settings/Ghost/chatterbox/Events, toggle_deathrattle)()
	set name = "Toggle Deathrattle"
	set category = "Preferences.Options"
	set desc = ""
	set hidden = 1
	usr.client.prefs.toggles ^= DISABLE_DEATHRATTLE
	usr.client.prefs.save_preferences()
	to_chat(usr, "You will [(usr.client.prefs.toggles & DISABLE_DEATHRATTLE) ? "no longer" : "now"] get messages when a sentient mob dies.")
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Toggle Deathrattle", "[!(usr.client.prefs.toggles & DISABLE_DEATHRATTLE) ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, maybe you should spend some time reading the comments.
/datum/verbs/menu/Settings/Ghost/chatterbox/Events/toggle_deathrattle/Get_checked(client/C)
	return !(C.prefs.toggles & DISABLE_DEATHRATTLE)

TOGGLE_CHECKBOX(/datum/verbs/menu/Settings/Ghost/chatterbox/Events, toggle_arrivalrattle)()
	set name = "Toggle Arrivalrattle"
	set category = "Preferences.Options"
	set desc = ""
	set hidden = 1
	usr.client.prefs.toggles ^= DISABLE_ARRIVALRATTLE
	to_chat(usr, "You will [(usr.client.prefs.toggles & DISABLE_ARRIVALRATTLE) ? "no longer" : "now"] get messages when someone joins the station.")
	usr.client.prefs.save_preferences()
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Toggle Arrivalrattle", "[!(usr.client.prefs.toggles & DISABLE_ARRIVALRATTLE) ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, maybe you should rethink where your life went so wrong.
/datum/verbs/menu/Settings/Ghost/chatterbox/Events/toggle_arrivalrattle/Get_checked(client/C)
	return !(C.prefs.toggles & DISABLE_ARRIVALRATTLE)

TOGGLE_CHECKBOX(/datum/verbs/menu/Settings/Ghost, togglemidroundantag)()
	set name = "Toggle Midround Antagonist"
	set category = "Preferences.Options"
	set desc = ""
	set hidden = 1
	usr.client.prefs.toggles ^= MIDROUND_ANTAG
	usr.client.prefs.save_preferences()
	to_chat(usr, "You will [(usr.client.prefs.toggles & MIDROUND_ANTAG) ? "now" : "no longer"] be considered for midround antagonist positions.")
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Toggle Midround Antag", "[usr.client.prefs.toggles & MIDROUND_ANTAG ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!
/datum/verbs/menu/Settings/Ghost/togglemidroundantag/Get_checked(client/C)
	return C.prefs.toggles & MIDROUND_ANTAG*/
/*
TOGGLE_CHECKBOX(/datum/verbs/menu/Settings/Sound, toggletitlemusic)()
	set name = "LobbyMusic"
	set category = "Preferences.Options"
	set desc = ""
	set hidden = 1
	usr.client.prefs.toggles ^= SOUND_LOBBY
	usr.client.prefs.save_preferences()
	if(usr.client.prefs.toggles & SOUND_LOBBY)
		to_chat(usr, "You will now hear music in the lobby.")
		if(isnewplayer(usr))
			usr.client.playtitlemusic()
	else
		to_chat(usr, "You will no longer hear music in the lobby.")
		usr.stop_sound_channel(CHANNEL_LOBBYMUSIC)
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Toggle Lobby Music", "[usr.client.prefs.toggles & SOUND_LOBBY ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!
/datum/verbs/menu/Settings/Sound/toggletitlemusic/Get_checked(client/C)
	return C.prefs.toggles & SOUND_LOBBY


TOGGLE_CHECKBOX(/datum/verbs/menu/Settings/Sound, togglemidis)()
	set name = "Hear/Silence Midis"
	set category = "Preferences.Audio"
	set desc = ""
	set hidden = 1
	usr.client.prefs.toggles ^= SOUND_MIDI
	usr.client.prefs.save_preferences()
	if(usr.client.prefs.toggles & SOUND_MIDI)
		to_chat(usr, "You will now hear any sounds uploaded by admins.")
	else
		to_chat(usr, "You will no longer hear sounds uploaded by admins")
		usr.stop_sound_channel(CHANNEL_ADMIN)
		var/client/C = usr.client
		if(C && C.chatOutput && !C.chatOutput.broken && C.chatOutput.loaded)
			C.chatOutput.stopMusic()
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Toggle Hearing Midis", "[usr.client.prefs.toggles & SOUND_MIDI ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!
/datum/verbs/menu/Settings/Sound/togglemidis/Get_checked(client/C)
	return C.prefs.toggles & SOUND_MIDI


TOGGLE_CHECKBOX(/datum/verbs/menu/Settings/Sound, Toggle_Soundscape)()
	set name = "Hear/Silence Ambience"
	set category = "Preferences.Audio"
	set desc = ""
	set hidden = 1
	usr.client.prefs.toggles ^= SOUND_AMBIENCE
	usr.client.prefs.save_preferences()
	if(usr.client.prefs.toggles & SOUND_AMBIENCE)
		to_chat(usr, "You will now hear ambient sounds.")
	else
		to_chat(usr, "You will no longer hear ambient sounds.")
		usr.stop_sound_channel(CHANNEL_AMBIENCE)
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Toggle Ambience", "[usr.client.prefs.toggles & SOUND_AMBIENCE ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!
/datum/verbs/menu/Settings/Sound/Toggle_Soundscape/Get_checked(client/C)
	return C.prefs.toggles & SOUND_AMBIENCE


TOGGLE_CHECKBOX(/datum/verbs/menu/Settings/Sound, toggle_ship_ambience)()
	set name = "Hear/Silence Ship Ambience"
	set category = "Preferences.Audio"
	set desc = ""
	set hidden = 1
	usr.client.prefs.toggles ^= SOUND_SHIP_AMBIENCE
	usr.client.prefs.save_preferences()
	if(usr.client.prefs.toggles & SOUND_SHIP_AMBIENCE)
		to_chat(usr, "You will now hear ship ambience.")
	else
		to_chat(usr, "You will no longer hear ship ambience.")
		usr.client.ambience_playing = 0
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Toggle Ship Ambience", "[usr.client.prefs.toggles & SOUND_SHIP_AMBIENCE ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, I bet you read this comment expecting to see the same thing :^)
/datum/verbs/menu/Settings/Sound/toggle_ship_ambience/Get_checked(client/C)
	return C.prefs.toggles & SOUND_SHIP_AMBIENCE


TOGGLE_CHECKBOX(/datum/verbs/menu/Settings/Sound, toggle_announcement_sound)()
	set name = "Hear/Silence Announcements"
	set category = "Preferences.Audio"
	set desc = ""
	set hidden = 1
	usr.client.prefs.toggles ^= SOUND_ANNOUNCEMENTS
	to_chat(usr, "You will now [(usr.client.prefs.toggles & SOUND_ANNOUNCEMENTS) ? "hear announcement sounds" : "no longer hear announcements"].")
	usr.client.prefs.save_preferences()
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Toggle Announcement Sound", "[usr.client.prefs.toggles & SOUND_ANNOUNCEMENTS ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!
/datum/verbs/menu/Settings/Sound/toggle_announcement_sound/Get_checked(client/C)
	return C.prefs.toggles & SOUND_ANNOUNCEMENTS


/datum/verbs/menu/Settings/Sound/verb/stop_client_sounds()
	set name = "Stop Sounds"
	set category = "Preferences.Audio"
	set desc = ""
	SEND_SOUND(usr, sound(null))
	var/client/C = usr.client
	if(C && C.chatOutput && !C.chatOutput.broken && C.chatOutput.loaded)
		C.chatOutput.stopMusic()
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Stop Self Sounds")) //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!


TOGGLE_CHECKBOX(/datum/verbs/menu/Settings, listen_ooc)()
	set name = "Show/Hide OOC"
	set category = "Preferences.Audio"
	set desc = ""
	set hidden = 1
	usr.client.prefs.chat_toggles ^= CHAT_OOC
	usr.client.prefs.save_preferences()
	to_chat(usr, "You will [(usr.client.prefs.chat_toggles & CHAT_OOC) ? "now" : "no longer"] see messages on the OOC channel.")
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Toggle Seeing OOC", "[usr.client.prefs.chat_toggles & CHAT_OOC ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!
/datum/verbs/menu/Settings/listen_ooc/Get_checked(client/C)
	return C.prefs.chat_toggles & CHAT_OOC

TOGGLE_CHECKBOX(/datum/verbs/menu/Settings, listen_bank_card)()
	set name = "Show/Hide Income Updates"
	set category = "Preferences.Options"
	set desc = ""
	set hidden = 1
	usr.client.prefs.chat_toggles ^= CHAT_BANKCARD
	usr.client.prefs.save_preferences()
	to_chat(usr, "You will [(usr.client.prefs.chat_toggles & CHAT_BANKCARD) ? "now" : "no longer"] be notified when you get paid.")
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Toggle Income Notifications", "[(usr.client.prefs.chat_toggles & CHAT_BANKCARD) ? "Enabled" : "Disabled"]"))
/datum/verbs/menu/Settings/listen_bank_card/Get_checked(client/C)
	return C.prefs.chat_toggles & CHAT_BANKCARD*/


GLOBAL_LIST_INIT(ghost_forms, sortList(list("ghost","ghostking","ghostian2","skeleghost","ghost_red","ghost_black", \
							"ghost_blue","ghost_yellow","ghost_green","ghost_pink", \
							"ghost_cyan","ghost_dblue","ghost_dred","ghost_dgreen", \
							"ghost_dcyan","ghost_grey","ghost_dyellow","ghost_dpink", "ghost_purpleswirl","ghost_funkypurp","ghost_pinksherbert","ghost_blazeit",\
							"ghost_mellow","ghost_rainbow","ghost_camo","ghost_fire", "catghost")))
/client/proc/pick_form()
	if(!is_content_unlocked())
		alert("This setting is for accounts with BYOND premium only.")
		return
	var/new_form = input(src, "Thanks for supporting BYOND - Choose your ghostly form:","Thanks for supporting BYOND",null) as null|anything in GLOB.ghost_forms
	if(new_form)
		prefs.ghost_form = new_form
		prefs.save_preferences()
		if(isobserver(mob))
			var/mob/dead/observer/O = mob
			O.update_icon(new_form)

GLOBAL_LIST_INIT(ghost_orbits, list(GHOST_ORBIT_CIRCLE,GHOST_ORBIT_TRIANGLE,GHOST_ORBIT_SQUARE,GHOST_ORBIT_HEXAGON,GHOST_ORBIT_PENTAGON))

/client/proc/pick_ghost_orbit()
	if(!is_content_unlocked())
		alert("This setting is for accounts with BYOND premium only.")
		return
	var/new_orbit = input(src, "Thanks for supporting BYOND - Choose your ghostly orbit:","Thanks for supporting BYOND",null) as null|anything in GLOB.ghost_orbits
	if(new_orbit)
		prefs.ghost_orbit = new_orbit
		prefs.save_preferences()
		if(isobserver(mob))
			var/mob/dead/observer/O = mob
			O.ghost_orbit = new_orbit

/client/proc/pick_ghost_accs()
	var/new_ghost_accs = alert("Do you want your ghost to show full accessories where possible, hide accessories but still use the directional sprites where possible, or also ignore the directions and stick to the default sprites?",,"full accessories", "only directional sprites", "default sprites")
	if(new_ghost_accs)
		switch(new_ghost_accs)
			if("full accessories")
				prefs.ghost_accs = GHOST_ACCS_FULL
			if("only directional sprites")
				prefs.ghost_accs = GHOST_ACCS_DIR
			if("default sprites")
				prefs.ghost_accs = GHOST_ACCS_NONE
		prefs.save_preferences()
		if(isobserver(mob))
			var/mob/dead/observer/O = mob
			O.update_icon()

/client/verb/pick_ghost_customization()
	set name = "Ghost Customization"
	set category = "Preferences.Options"
	set desc = ""
	set hidden = 1
	if(!holder)
		return
	if(is_content_unlocked())
		switch(alert("Which setting do you want to change?",,"Ghost Form","Ghost Orbit","Ghost Accessories"))
			if("Ghost Form")
				pick_form()
			if("Ghost Orbit")
				pick_ghost_orbit()
			if("Ghost Accessories")
				pick_ghost_accs()
	else
		pick_ghost_accs()

/client/verb/pick_ghost_others()
	set name = "Ghosts of Others"
	set category = "Preferences.Options"
	set desc = ""
	set hidden = 1
	if(!holder)
		return
	var/new_ghost_others = alert("Do you want the ghosts of others to show up as their own setting, as their default sprites or always as the default white ghost?",,"Their Setting", "Default Sprites", "White Ghost")
	if(new_ghost_others)
		switch(new_ghost_others)
			if("Their Setting")
				prefs.ghost_others = GHOST_OTHERS_THEIR_SETTING
			if("Default Sprites")
				prefs.ghost_others = GHOST_OTHERS_DEFAULT_SPRITE
			if("White Ghost")
				prefs.ghost_others = GHOST_OTHERS_SIMPLE
		prefs.save_preferences()
		if(isobserver(mob))
			var/mob/dead/observer/O = mob
			O.update_sight()

/client/verb/toggle_intent_style()
	set name = "Toggle Intent Selection Style"
	set category = "Preferences.Options"
	set desc = ""
	set hidden = 1
	if(!holder)
		return
	prefs.toggles ^= INTENT_STYLE
	to_chat(src, "[(prefs.toggles & INTENT_STYLE) ? "Clicking directly on intents selects them." : "Clicking on intents rotates selection clockwise."]")
	prefs.save_preferences()
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Toggle Intent Selection", "[prefs.toggles & INTENT_STYLE ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

/client/verb/toggle_ghost_hud_pref()
	set name = "Toggle Ghost HUD"
	set category = "Preferences.Options"
	set desc = ""
	set hidden = 1
	if(!holder)
		return
	prefs.ghost_hud = !prefs.ghost_hud
	to_chat(src, "Ghost HUD will now be [prefs.ghost_hud ? "visible" : "hidden"].")
	prefs.save_preferences()
	if(isobserver(mob))
		mob.hud_used.show_hud()
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Toggle Ghost HUD", "[prefs.ghost_hud ? "Enabled" : "Disabled"]"))

/client/verb/toggle_inquisition() // warning: unexpected inquisition
	set name = "Toggle Inquisitiveness"
	set desc = ""
	set category = "Preferences.Options"
	set hidden = 1
	if(!holder)
		return
	prefs.inquisitive_ghost = !prefs.inquisitive_ghost
	prefs.save_preferences()
	if(prefs.inquisitive_ghost)
		to_chat(src, span_notice("I will now examine everything you click on."))
	else
		to_chat(src, span_notice("I will no longer examine things you click on."))
	SSblackbox.record_feedback("nested tally", "preferences_verb", 1, list("Toggle Ghost Inquisitiveness", "[prefs.inquisitive_ghost ? "Enabled" : "Disabled"]"))

//Admin Preferences
/client/proc/toggleadminhelpsound()
	set name = "Hear/Silence Adminhelps"
	set desc = ""
	set hidden = 1
	if(!holder)
		return
	prefs.toggles ^= SOUND_ADMINHELP
	prefs.save_preferences()
	to_chat(usr, "You will [(prefs.toggles & SOUND_ADMINHELP) ? "now" : "no longer"] hear a sound when adminhelps arrive.")
	SSblackbox.record_feedback("nested tally", "admin_toggle", 1, list("Toggle Adminhelp Sound", "[prefs.toggles & SOUND_ADMINHELP ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

/client/proc/toggledeathalarmsound()
	set name = "Hear/Silence Death Alarms"
	set category = "Admin.Preferences"
	set desc = ""
	if(!holder)
		return
	prefs.toggles ^= SOUND_DEATH_ALARM
	prefs.save_preferences()
	to_chat(usr, "You will [(prefs.toggles & SOUND_DEATH_ALARM) ? "now" : "no longer"] hear a sound when deaths appear in the admin log.")
	SSblackbox.record_feedback("nested tally", "admin_toggle", 1, list("Toggle Death Alarm Sound", "[prefs.toggles & SOUND_DEATH_ALARM ? "Enabled" : "Disabled"]"))

/client/proc/toggleannouncelogin()
	set name = "Do/Don't Announce Login"
	set category = "Admin.Preferences"
	set desc = ""
	if(!holder)
		return
	prefs.toggles ^= ANNOUNCE_LOGIN
	prefs.save_preferences()
	to_chat(usr, "You will [(prefs.toggles & ANNOUNCE_LOGIN) ? "now" : "no longer"] have an announcement to other admins when you login.")
	SSblackbox.record_feedback("nested tally", "admin_toggle", 1, list("Toggle Login Announcement", "[prefs.toggles & ANNOUNCE_LOGIN ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

/client/proc/toggle_hear_radio()
	set name = "Show/Hide Radio Chatter"
	set category = "Admin.Preferences"
	set desc = ""
	set hidden = 1
	if(!holder)
		return
	prefs.chat_toggles ^= CHAT_RADIO
	prefs.save_preferences()
	to_chat(usr, "You will [(prefs.chat_toggles & CHAT_RADIO) ? "now" : "no longer"] see radio chatter from nearby radios or speakers")
	SSblackbox.record_feedback("nested tally", "admin_toggle", 1, list("Toggle Radio Chatter", "[prefs.chat_toggles & CHAT_RADIO ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

/client/proc/toggleprayers()
	set name = "Show/Hide Prayers"
	set category = "Admin.Preferences"
	set desc = ""
	if(!holder)
		return
	prefs.chat_toggles ^= CHAT_PRAYER
	prefs.save_preferences()
	to_chat(src, "You will [(prefs.chat_toggles & CHAT_PRAYER) ? "now" : "no longer"] see prayerchat.")
	SSblackbox.record_feedback("nested tally", "admin_toggle", 1, list("Toggle Prayer Visibility", "[prefs.chat_toggles & CHAT_PRAYER ? "Enabled" : "Disabled"]")) //If you are copy-pasting this, ensure the 2nd parameter is unique to the new proc!

/client/proc/toggle_prayer_sound()
	set name = "Toggle Prayer Sounds"
	set category = "Admin.Preferences"
	set desc = ""
	if(!holder)
		return
	prefs.toggles ^= SOUND_PRAYERS
	prefs.save_preferences()
	to_chat(usr, "You will [(prefs.toggles & SOUND_PRAYERS) ? "now" : "no longer"] hear a sound when prayers arrive.")
	SSblackbox.record_feedback("nested tally", "admin_toggle", 1, list("Toggle Prayer Sounds", "[usr.client.prefs.toggles & SOUND_PRAYERS ? "Enabled" : "Disabled"]"))

/client/proc/colorasay()
	set name = "Set Asay Color"
	set category = "Admin.Preferences"
	set desc = ""
	if(!holder)
		return
	if(!CONFIG_GET(flag/allow_admin_asaycolor))
		to_chat(src, "Custom Asay color is currently disabled by the server.")
		return
	var/new_asaycolor = input(src, "Please select your ASAY color.", "ASAY color", prefs.asaycolor) as color|null
	if(new_asaycolor)
		prefs.asaycolor = sanitize_ooccolor(new_asaycolor)
		prefs.save_preferences()
	SSblackbox.record_feedback("tally", "admin_verb", 1, "Set ASAY Color")
	return

/client/proc/resetasaycolor()
	set name = "Reset your Admin Say Color"
	set desc = ""
	set category = "Admin.Preferences"
	if(!holder)
		return
	if(!CONFIG_GET(flag/allow_admin_asaycolor))
		to_chat(src, "Custom Asay color is currently disabled by the server.")
		return
	prefs.asaycolor = initial(prefs.asaycolor)
	prefs.save_preferences()

/client/proc/hearallasghost()
	set category = "Admin.Preferences"
	set name = "HearAllAsAdmin"
	if(!holder)
		return
	if(!prefs)
		return
	prefs.chat_toggles ^= CHAT_GHOSTEARS
//	prefs.chat_toggles ^= CHAT_GHOSTSIGHT
	prefs.chat_toggles ^= CHAT_GHOSTWHISPER
	prefs.save_preferences()
	if(prefs.chat_toggles & CHAT_GHOSTEARS)
		to_chat(src, span_notice("I will hear all now."))
	else
		to_chat(src, span_info("I will hear like a mortal."))

/client/proc/hearglobalLOOC()
	set category = "Admin.Preferences"
	set name = "Show/Hide Global LOOC"
	if(!holder)
		return
	if(!prefs)
		return
	prefs.admin_chat_toggles ^= CHAT_ADMINLOOC
	prefs.save_preferences()
	if(prefs.admin_chat_toggles & CHAT_ADMINLOOC)
		to_chat(src, span_notice("I will now hear all LOOC chatter."))
	else
		to_chat(src, span_info("I will now only hear LOOC chatter around me."))

/client/proc/togglespawnmessages()
	set category = "Admin.Preferences"
	set name = "Show/Hide Spawn Logs"
	if(!holder)
		return
	if(!prefs)
		return
	prefs.admin_chat_toggles ^= CHAT_ADMINSPAWN
	prefs.save_preferences()
	to_chat(src, "You will [prefs.admin_chat_toggles & CHAT_ADMINSPAWN ? "see" : "not see any"] spawn logs.")

/client/proc/toggle_split_admin_tabs()
	set category = "Admin.Preferences"
	set name = "Toggle Split Admin Tabs"
	if(!holder)
		return
	if(!prefs)
		return
	prefs.admin_chat_toggles ^= ADMIN_SPLIT_TABS
	prefs.save_preferences()
	statbrowser_split_tabs = !!(prefs.admin_chat_toggles & ADMIN_SPLIT_TABS)
	stat_panel.send_message("update_split_admin_tabs", statbrowser_split_tabs)
	to_chat(src, "Admin verb sections will [statbrowser_split_tabs ? "now get their own tabs" : "now share the Admin tab"].")

/client/proc/toggle_fast_mc_refresh()
	set category = "Admin.Preferences"
	set name = "Toggle Fast MC Refresh"
	if(!holder)
		return
	if(!prefs)
		return
	prefs.admin_chat_toggles ^= ADMIN_FAST_MC_REFRESH
	prefs.save_preferences()
	to_chat(src, "The MC tab will now refresh [prefs.admin_chat_toggles & ADMIN_FAST_MC_REFRESH ? "every 0.4 seconds" : "every 2 seconds"].")

/client/verb/full_examine()
	set category = "Preferences.Options"
	set name = "Toggle Full Examine"
	if(prefs)
		prefs.full_examine = !prefs.full_examine
		prefs.save_preferences()
		if(prefs.full_examine)
			to_chat(src, "Examines will be fully shown.")
		else
			to_chat(src, "Examines will have some information behind dropdowns.")
