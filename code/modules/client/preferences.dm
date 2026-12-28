GLOBAL_LIST_EMPTY(preferences_datums)

GLOBAL_LIST_EMPTY(chosen_names)


/datum/preferences
	var/client/parent
	//doohickeys for savefiles
	var/path
	var/tmp/datum/json_savefile/cached_savefile
	var/default_slot = 1				//Holder so it doesn't default to slot 1, rather the last one used
	var/max_save_slots = 60

	//non-preference stuff
	var/muted = 0
	var/last_ip
	var/last_id

	//game-preferences
	var/lastchangelog = ""				//Saved changlog filesize to detect if there was a change
	var/triumphs = 0
	// Commend variable on prefs instead of client to prevent reconnect abuse (is persistant on prefs, opposed to not on client)
	var/commendedsomeone = FALSE
	/// Saved sets of traits and loadout of this character, in the form save_traits() writes. Null for an empty one
	var/list/trait_presets[PRESET_SLOTS]

	//Antag preferences
	var/list/be_special = list()		//Special role selection
	var/tmp/old_be_special = 0			//Bitflag version of be_special, used to update old savefiles and nothing more
										//If it's 0, that's good, if it's anything but 0, the owner of this prefs file's antag choices were,
										//autocorrected this round, not that you'd need to check that.

	var/UI_style = null
	var/buttons_locked = TRUE
	var/hotkeys = TRUE

	var/toggles = TOGGLES_DEFAULT
	var/floating_text_toggles = TOGGLES_TEXT_DEFAULT
	var/db_flags
	var/chat_toggles = TOGGLES_DEFAULT_CHAT
	var/icon/admin_ghost_icon
	/// The name an admin's admin ghost takes instead of the name of the mob they left.
	var/admin_ghost_name
	var/allow_midround_antag = 1
	var/pda_style = MONO
	var/pda_color = "#808000"

	var/uses_glasses_colour = 0

	//character preferences
	var/slot_randomized					//keeps track of round-to-round randomization of the character slot, prevents overwriting
	var/datum/statpack/statpack	= new /datum/statpack/wildcard/fated // LETHALSTONE EDIT: the statpack we're giving our char instead of racial bonuses
	var/datum/virtue/virtue = new /datum/virtue/none // LETHALSTONE EDIT: the virtue we get for not picking a statpack
	var/datum/virtue/virtuetwo = new /datum/virtue/none
	var/list/quirks = list()
	var/accessory = "Nothing"
	var/detail = "Nothing"
	var/backpack = DBACKPACK				//backpack type
	var/jumpsuit_style = PREF_SUIT		//suit/skirt
	var/hairstyle = "Bald"				//Hair type
	var/hair_color = "000"				//Hair color
	var/facial_hairstyle = "Shaved"	//Face hair type
	var/facial_hair_color = "000"		//Facial hair color
	var/eye_color = "000"				//Eye color
	var/detail_color = "000"
	var/datum/species/pref_species = new /datum/species/human/northern()	//Mutant race
	var/const/datum/species/default_species = /datum/species/human/northern
	var/list/features = MANDATORY_FEATURE_LIST
	var/list/randomise = list(RANDOM_UNDERWEAR = TRUE, RANDOM_UNDERWEAR_COLOR = TRUE, RANDOM_UNDERSHIRT = TRUE, RANDOM_SOCKS = TRUE, RANDOM_BACKPACK = TRUE, RANDOM_JUMPSUIT_STYLE = FALSE, RANDOM_SKIN_TONE = TRUE, RANDOM_EYE_COLOR = TRUE)
	var/phobia = "spiders"

	var/list/custom_names = list()
	var/preferred_ai_core_display = "Blue"
	var/prefered_security_department = SEC_DEPT_RANDOM

	//Quirk list
	var/list/all_quirks = list()

	//Job preferences 2.0 - indexed by job title , no key or value implies never
	var/list/job_preferences = list()

		// Want randomjob if preferences already filled - Donkie
	var/joblessrole = RETURNTOLOBBY  //defaults to 1 for fewer assistants

// Point-buy system helpers
// Base points available to every character
/datum/preferences/proc/get_base_points()
	return 10

// Points gained from additional selected vices (+1 per vice after slot one)
/datum/preferences/proc/get_vice_points()
	return length(vices)

// Quirk points gained from selected vices.
/datum/preferences/proc/get_quirk_points_earned()
	var/points = 0
	var/lowest = 1
	for(var/datum/charflaw/vice as anything in vices)
		if(vice.fits_preferences(src))
			points += vice.point_value
			lowest = min(lowest, vice.point_value)
	return max(points - lowest, 0)

/datum/preferences/proc/get_quirk_points_spent()
	var/points = 0
	for(var/datum/quirk/Q in quirks)
		if(Q)
			points += Q.point_cost
	return points

/datum/preferences/proc/get_quirk_points_remaining()
	return get_quirk_points_earned() - get_quirk_points_spent()

// For when you don't have enough quirk points, you can pay the collateral with triumphs
/datum/preferences/proc/get_triumph_collateral()
	var/remaining = get_quirk_points_remaining()
	if(remaining >= 0)
		return 0
	return -remaining * 2

/datum/preferences/proc/get_quirk_typepaths()
	var/list/types = list()
	for(var/datum/quirk/Q in quirks)
		if(Q)
			types += Q.type
	return types

/datum/preferences/proc/has_quirk(quirk_typepath)
	for(var/datum/quirk/Q in quirks)
		if(Q && Q.type == quirk_typepath)
			return TRUE
	return FALSE

// Points spent on selected loadout items (uses triumph_cost as point cost)
/datum/preferences/proc/get_loadout_points_spent()
	var/spent = 0
	for(var/list/entry as anything in loadout)
		var/datum/loadout_item/item = GLOB.loadout_items[entry["item"]]
		spent += item.triumph_cost
	return spent

// Total points available = base + points from vices
/datum/preferences/proc/get_total_points()
	return get_base_points() + get_vice_points()

// Legacy proc - remaining points after accounting for both loadouts and languages
// NOTE: Languages now use ACTUAL triumphs (player.get_triumphs()), not vice points
// This proc only calculates loadout point usage now
/datum/preferences/proc/get_remaining_points()
	var/total = get_total_points()
	var/spent = get_loadout_points_spent() // Languages no longer count toward this
	return total - spent


/datum/preferences
	var/unlock_content = 0


	var/list/emote_favourites = list()

	var/parallax

	/// Live values of /datum/preference entries, by type. Read and write them through read_preference() and write_preference()
	var/list/value_cache = list()
	/// Savefile identifiers with changes from write_preference() not yet on disk
	var/list/pending_saves = list()
	/// Whether a character setting changed since the slot was loaded or saved. Read it through has_unsaved_character()
	var/character_unsaved = FALSE
	/// The tabbed preferences window, created when first opened
	var/datum/preferences_window/preferences_window
	/// The window for choosing loadout items, made when first opened
	var/datum/loadout_window/loadout_window

	var/gallery_artwork_preview_layout = "popup"
	var/runmode = FALSE
	var/hide_tongue_noise_warnings = FALSE
	var/lastclass

	var/uplink_spawn_loc = UPLINK_PDA

	var/list/exp = list()
	var/list/menuoptions

	var/datum/migrant_pref/migrant
	var/next_special_trait = null

	var/action_buttons_screen_locs = list()

	/// The vices of this character, VICE_SLOTS at most. Always at least one once loaded
	var/list/datum/charflaw/vices = list()
	/// The loadout of this character, LOADOUT_SLOTS items at most. See find_loadout_entry() for what each entry holds
	var/list/loadout = list()

	var/list/family_links = list()
	var/list/family_ad
	var/list/family_blocks = list()
	/// Time until this player may answer another relationship ad
	COOLDOWN_DECLARE(relationship_request_cooldown)

	var/list/customizer_entries = list()
	var/list/list/body_markings = list()

	var/headshot_link
	var/list/gallery_alternates = list()
	var/list/blocked_links = list()
	var/headshot_zoom = HEADSHOT_ZOOM_MIN
	var/headshot_x = HEADSHOT_X_DEFAULT
	var/headshot_y = HEADSHOT_Y_DEFAULT
	var/headshot_framed = FALSE
	var/headshot_frame_chat = FALSE
	var/image_backdrop = GALLERY_BACKDROP_TAVERN
	var/list/card_backgrounds = list()
	var/list/art_view_settings = list()
	var/list/artwork_defaults
	var/ooc_extra_img
	var/ooc_extra_img_link
	var/ooc_extra_img_size = OOC_EXTRA_SIZE_MAX
	var/list/descriptor_entries = list()
	var/list/custom_descriptors = list()

	COOLDOWN_DECLARE(bark_previewing)
	/// Saves and Undo each open the whole savefile, which stalls the server for longer the more slots it holds
	COOLDOWN_DECLARE(savefile_cooldown)
	/// As savefile_cooldown for Change Character, apart from it so a save can be followed straight away by a change
	COOLDOWN_DECLARE(slot_choice_cooldown)

	// PATREON
	// Vrell - I fucking hate how inconsistent the variable style is for this shit. underscores? all lowercase? camelcase?
	var/patreon_say_color = "ff7a05"
	var/patreon_say_color_enabled = FALSE
	// END PATREON


	var/nsfw_ooc_extra_img
	var/nsfw_ooc_extra_img_link
	var/nsfw_ooc_extra_img_size = OOC_EXTRA_SIZE_MAX

	var/erpprefs

	var/list/img_gallery = list()

	var/list/nsfw_img_gallery = list()

	var/datum/gnoll_prefs/gnoll_prefs



	/// Assoc list of brand slot label to html-encoded brand text, applied as healed brands on spawn
	var/list/pref_brands = list()

	var/preview_erect_state = ERECT_STATE_NONE//toggle pintle floppy, half-chubbed, or full mast on preview dummy.


	/// Whether we can see the feint HUD bar.
	var/feint_hud = FALSE

/datum/preferences/New(client/C)
	parent = C
	migrant  = new /datum/migrant_pref(src)
	gnoll_prefs = new /datum/gnoll_prefs

	for(var/custom_name_id in GLOB.preferences_custom_names)
		custom_names[custom_name_id] = get_default_name(custom_name_id)

	UI_style = GLOB.available_ui_styles[1]
	if(istype(C))
		if(!IsGuestKey(C.key))
			try_savefile_type_migration(C.ckey)
			unlock_content = C.IsByondMember()
			if(unlock_content)
				max_save_slots = 100
	var/loaded_preferences_successfully = load_preferences()
	if(loaded_preferences_successfully)
		if(load_character())
			if(check_nameban(C.ckey) || (C.blacklisted() == 1))
				write_preference(/datum/preference/text/name/character, pref_species.random_name(read_preference(/datum/preference/choiced/body_type), 1))
				character_unsaved = FALSE
			return
	//Set the race to properly run race setter logic
	set_new_race(pref_species)
	if(!length(vices))
		vices += create_random_vice()
	C?.update_movement_keys()
	if(!loaded_preferences_successfully)
		save_preferences_now()
	save_character()		//let's save this new random character so it doesn't keep generating new ones.
	menuoptions = list()
	return

/datum/preferences/proc/get_roguehud_icon()
	return roguehud_icon_for_palette(read_preference(/datum/preference/choiced/hud_colorblind_palette))

/datum/preferences/proc/get_rogueheat_icon()
	return rogueheat_icon_for_palette(read_preference(/datum/preference/choiced/hud_colorblind_palette))

/datum/preferences/proc/set_new_race(datum/species/new_race)
	pref_species = new_race
	ResetJobs()
	random_character(read_preference(/datum/preference/choiced/body_type), FALSE, FALSE)
	accessory = "Nothing"

	var/list/taur_types = pref_species.get_taur_list()
	write_preference(/datum/preference/toggle/mutant_skin, read_preference(/datum/preference/toggle/mutant_skin))
	write_preference(/datum/preference/choiced/by_species/taur, pref_species.forced_taur ? pick(taur_types) : null)

	write_preference(/datum/preference/choiced/by_species/title, "None")
	write_preference(/datum/preference/choiced/by_species/bonus, read_preference(/datum/preference/choiced/by_species/bonus))
	write_preference(/datum/preference/choiced/by_species/language, read_preference(/datum/preference/choiced/by_species/language))

	customizer_entries = list()
	validate_traits()
	validate_customizer_entries()
	reset_all_customizer_accessory_colors()
	randomize_all_customizer_accessories()
	reset_descriptors()
	preferences_window?.update_static_data_for_all_viewers()
	queue_window_preview()


/// Handles the links to the preferences in chat messages
/datum/preferences/proc/process_link(mob/user, list/href_list)
	switch(href_list["preference"])
		if("save_changes")
			save_character_changes(user)
		if("family_board")
			open_preferences_window(user, "character", "Relationships")

/**
 * Whether Save and Undo may open the savefile, warning the user while savefile_cooldown runs
 *
 * It never starts the cooldown, so each caller starts it once it goes ahead
 */
/datum/preferences/proc/savefile_ready(mob/user, action_text)
	if(COOLDOWN_FINISHED(src, savefile_cooldown))
		return TRUE
	to_chat(user, span_warning("Wait a moment before [action_text] again."))
	return FALSE

/datum/preferences/proc/copy_to(mob/living/carbon/human/character, icon_updates = 1, roundstart_checks = TRUE, character_setup = FALSE, antagonist = FALSE, skip_normal_prefs = FALSE, keep_name = FALSE)
	if(!character_setup)
		log_headshot_framing("spawned")
	if(skip_normal_prefs)
		// For gnolls spawning from a non-gnoll base slot, we must not apply any base-slot state.
		// Set species to gnoll immediately so advclass check_requirements can read dna.species.type.
		character.set_species(/datum/species/gnoll, icon_update = FALSE)
		// Set gender to MALE as a neutral default. Gnoll pronouns override the displayed pronoun
		character.set_gender(MALE)
		character.pronouns = read_preference(/datum/preference/choiced/form_pronouns/gnoll)
		var/gnoll_name = read_preference(/datum/preference/text/name/gnoll)
		character.real_name = gnoll_name
		character.name = gnoll_name
		character.dna.real_name = gnoll_name
		character.pref_base_name = gnoll_name
		return

	if(randomise[RANDOM_SPECIES] && !character_setup)
		random_species()

	if((randomise[RANDOM_BODY] || randomise[RANDOM_BODY_ANTAG] && antagonist) && !character_setup)
		slot_randomized = TRUE
		random_character(read_preference(/datum/preference/choiced/body_type), antagonist)

	// Bandaid to undo no arm flaw prosthesis
	if(length(vices))
		var/obj/item/bodypart/O = character.get_bodypart(BODY_ZONE_R_ARM)
		if(O)
			O.drop_limb(TRUE)
			qdel(O)
		O = character.get_bodypart(BODY_ZONE_L_ARM)
		if(O)
			O.drop_limb(TRUE)
			qdel(O)
		character.regenerate_limb(BODY_ZONE_R_ARM)
		character.regenerate_limb(BODY_ZONE_L_ARM)
		if(!character.get_taur_tail())
			for(var/leg_zone in list(BODY_ZONE_R_LEG, BODY_ZONE_L_LEG))
				O = character.get_bodypart(leg_zone)
				if(O)
					O.drop_limb(TRUE)
					qdel(O)
				character.regenerate_limb(leg_zone)

	var/datum/species/chosen_species
	chosen_species = pref_species.type
	if(!(pref_species.name in get_selectable_species()))
		set_new_race(new /datum/species/human/northern)

		random_character(read_preference(/datum/preference/choiced/body_type), FALSE, FALSE)
	if(parent)
		if(pref_species.patreon_req > parent.patreonlevel())
			set_new_race(new /datum/species/human/northern)
			random_character(read_preference(/datum/preference/choiced/body_type), FALSE, FALSE)

	character.age = read_preference(/datum/preference/choiced/by_species/age)
	character.dna.features = get_dna_features()
	var/gender = read_preference(/datum/preference/choiced/body_type)
	character.set_gender(gender)
	character.set_species(chosen_species, icon_update = FALSE, pref_load = src)
	character.dna.update_body_size()

	// keep_name is a live refresh of a character already in the round, whose own name is always in GLOB.chosen_names.
	// /mob/living/carbon/human/proc/reapply_preferences() renames them itself
	if(!keep_name)
		if((randomise[RANDOM_NAME] || randomise[RANDOM_NAME_ANTAG] && antagonist) && !character_setup)
			slot_randomized = TRUE
			write_preference(/datum/preference/text/name/character, pref_species.random_name(gender))

		var/real_name = read_preference(/datum/preference/text/name/character)
		if(roundstart_checks)
			if(CONFIG_GET(flag/humans_need_surnames) && ((pref_species.id == "human") || (pref_species.id == "humen")))
				var/firstspace = findtext(real_name, " ")
				var/name_length = length(real_name)
				if(!firstspace)	//we need a surname
					real_name += " [pick(GLOB.last_names)]"
				else if(firstspace == name_length)
					real_name += "[pick(GLOB.last_names)]"
				if(!firstspace || firstspace == name_length)
					write_preference(/datum/preference/text/name/character, real_name)

		if(real_name in GLOB.chosen_names)
			character.real_name = pref_species.random_name(gender)
		else
			character.real_name = real_name
		character.name = character.real_name
		character.pref_base_name = character.real_name

	var/selected_title = read_preference(/datum/preference/choiced/by_species/title)
	if(selected_title != "None")
		character.dna.species.name = selected_title

	character.domhand = read_preference(/datum/preference/choiced/listed/dominant_hand)
	var/datum/combat_music/combat_music = get_combat_music()
	character.cmode_music_override = combat_music.musicpath
	character.cmode_music_override_name = combat_music.name
	character.highlight_color = read_preference(/datum/preference/color/bare/nickname)
	character.nickname = read_preference(/datum/preference/text/name/nickname)

	if(character.sexcon && read_preference(/datum/preference/toggle/free_use_default))
		character.sexcon.freeuse = TRUE

	character.eye_color = eye_color
	var/datum/origin/origin = GLOB.origins[read_preference(/datum/preference/origin)]
	var/extra_language = read_preference(/datum/preference/choiced/by_species/language)
	if(!origin?.origin_language && extra_language != "None")
		character.grant_language(extra_language)
	character.voice_color = read_preference(/datum/preference/color/bare/voice)
	character.voice_pitch = read_preference(/datum/preference/numeric/clamped/voice_pitch)
	var/obj/item/organ/eyes/organ_eyes = character.getorgan(/obj/item/organ/eyes)
	if(organ_eyes)
		if(!initial(organ_eyes.eye_color))
			organ_eyes.eye_color = eye_color
	character.hair_color = hair_color
	character.facial_hair_color = facial_hair_color
	character.set_skin_tone(read_preference(/datum/preference/choiced/by_species/skin_tone))
	character.set_mutant_skin(read_preference(/datum/preference/toggle/mutant_skin))
	character.hairstyle = hairstyle
	character.facial_hairstyle = facial_hairstyle
	character.detail = detail
	character.set_patron(GLOB.patronlist[read_preference(/datum/preference/patron)])
	character.backpack = backpack

	character.gender_choice_pref = read_preference(/datum/preference/choiced/listed/match_gender)
	if(parent)
		character.family_id = "[parent.ckey]/[default_slot]"
	if(read_preference(/datum/preference/toggle/random_match))
		var/list/random_match = read_preference(/datum/preference/subset/random_match)
		character.random_match = random_match.Copy()
	var/list/species_filter = read_preference(/datum/preference/subset/relationship_species)
	character.species_filter = species_filter.Copy()
	character.species_blacklist = read_preference(/datum/preference/toggle/avoid_species)
	character.take_house_name = read_preference(/datum/preference/toggle/take_house_name)

	character.jumpsuit_style = jumpsuit_style

	// Apply multiple vices system
	character.vices = list()
	for(var/datum/charflaw/vice as anything in vices)
		var/datum/charflaw/new_vice = new vice.type()
		new_vice.load_config(vice.save_config())
		character.vices += new_vice
		new_vice.on_mob_creation(character)
		// Set first vice as the legacy charflaw for compatibility
		if(length(character.vices) == 1)
			character.charflaw = new_vice

	character.dna.real_name = character.real_name

	character.headshot_link = headshot_link
	COPY_GALLERY_PRESENTATION(character, src)
	character.headshot_frame_chat = headshot_frame_chat

	character.origin = origin ? origin.name : "Unknown"
	for(var/trait in origin?.origin_traits)
		ADD_TRAIT(character, trait, ORIGIN_TRAIT)

	character.statpack = statpack

	character.flavortext = read_preference(/datum/preference/text/profile/long/flavor_text)

	character.ooc_notes = read_preference(/datum/preference/text/profile/long/ooc_notes)

	// Rumours / Noble gossip
	character.rumour = read_preference(/datum/preference/text/profile/long/rumours)
	character.noble_gossip = read_preference(/datum/preference/text/profile/long/noble_gossip)

	character.nsfwflavortext = read_preference(/datum/preference/text/profile/long/nsfw_flavor_text)

	character.nsfw_ooc_extra_img = nsfw_ooc_extra_img

	character.nsfw_ooc_extra_img_link = nsfw_ooc_extra_img_link

	character.erpprefs = read_preference(/datum/preference/text/profile/long/erp_preferences)

	character.img_gallery = img_gallery

	character.nsfw_img_gallery = nsfw_img_gallery

	character.ooc_extra = read_preference(/datum/preference/text/profile/song_link)

	character.ooc_extra_img = ooc_extra_img

	character.ooc_extra_img_link = ooc_extra_img_link

	character.song_title = read_preference(/datum/preference/text/profile/song_title)

	character.song_artist = read_preference(/datum/preference/text/profile/song_artist)
	// LETHALSTONE ADDITION BEGIN: additional customizations

	character.pronouns = read_preference(/datum/preference/choiced/listed/pronouns)
	character.voice_type = read_preference(/datum/preference/choiced/listed/voice_type)

	// LETHALSTONE ADDITION END

	character.set_bark(read_preference(/datum/preference/choiced/listed/bark))
	character.vocal_speed = read_preference(/datum/preference/numeric/clamped/bark/speed)
	character.vocal_pitch = read_preference(/datum/preference/numeric/clamped/bark/pitch)
	character.vocal_pitch_range = read_preference(/datum/preference/numeric/clamped/bark/variance)
	character.vocal_volume = read_preference(/datum/preference/numeric/clamped/bark/volume)

	//if(parent)
	//	var/list/L = get_player_curses(parent.ckey)
	//	if(L)
	//		for(var/X in L)
	//			ADD_TRAIT(character, curse2trait(X), TRAIT_GENERIC)

	var/taur_type = read_preference(/datum/preference/choiced/by_species/taur)
	if(taur_type)
		var/taur_color = read_preference(/datum/preference/color/bare/body/taur/base)
		var/taur_markings = read_preference(/datum/preference/color/bare/body/taur/markings)
		var/taur_tertiary = read_preference(/datum/preference/color/bare/body/taur/tertiary)
		character.Taurize(taur_type, "#[taur_color]", "#[taur_markings]", "#[taur_tertiary]")
	else if(character_setup)
		// This should only ever ~do~ anything for previews
		character.ensure_not_taur()

	if(character_setup && istype(character, /mob/living/carbon/human/dummy))
		// Preview mannequin only. Living mobs (e.g. Pestra fleshcraft) also pass character_setup, and must not get it free.
		var/obj/item/organ/penis/preview_penis = character.getorganslot(ORGAN_SLOT_PENIS)
		preview_penis?.set_massive(wants_massive_pintle())

	if(icon_updates)
		character.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)

	character.char_accent = read_preference(/datum/preference/choiced/listed/accent)
	character.char_mannerism = read_preference(/datum/preference/choiced/listed/mannerism)

	var/list/culinary_preferences = read_preference(/datum/preference/culinary)
	character.culinary_preferences = culinary_preferences.Copy()

	// Not on the preview mannequin or Pestra fleshcraft (character_setup), nor on gnolls (skip_normal_prefs),
	// nor on pooled dummies (get_flat_human_icon passes character_setup FALSE, and fill-empty would carry brands to the next user)
	if(!character_setup && !skip_normal_prefs && !istype(character, /mob/living/carbon/human/dummy))
		apply_pref_brands(character)

/datum/preferences/proc/get_default_name(name_id)
	switch(name_id)
		if("human")
			return random_unique_name()
		if("ai")
			return pick(GLOB.ai_names)
		if("cyborg")
			return DEFAULT_CYBORG_NAME
		if("clown")
			return pick(GLOB.clown_names)
		if("mime")
			return pick(GLOB.mime_names)
		if("religion")
			return DEFAULT_RELIGION
		if("deity")
			return DEFAULT_DEITY
	return random_unique_name()

/// Resets the client's keybindings. Asks them for which
/datum/preferences/proc/force_reset_keybindings()
	var/choice = tgalert(parent.mob, "Your basic keybindings need to be reset, the custom keybinds you've set will remain. Would you prefer 'hotkey' or 'classic TG' mode? DO NOT CLICK CLASSIC UNLESS YOU KNOW WHAT YOU'RE DOING.", "Reset keybindings", "Hotkey", "Classic")
	hotkeys = (choice != "Classic")
	force_reset_keybindings_direct(hotkeys)

/// Does the actual reset
/datum/preferences/proc/force_reset_keybindings_direct(hotkeys = TRUE)
	var/list/keybinds = deepCopyList(hotkeys ? GLOB.hotkey_keybinding_list_by_key : GLOB.classic_keybinding_list_by_key)
	var/list/old_keybinds = read_preference(/datum/preference/keybinds)
	for(var/key in old_keybinds)
		if(!keybinds[key])
			keybinds[key] = old_keybinds[key]
	write_preference(/datum/preference/keybinds, keybinds)
	parent?.ensure_keys_set(src)

/// Resets the colours of markings and features to follow the skin and mutant colours, unless the player turned that off
/datum/preferences/proc/try_update_mutant_colors()
	if(read_preference(/datum/preference/toggle/update_mutant_colors))
		reset_body_marking_colors()
		reset_all_customizer_accessory_colors()

/proc/valid_headshot_link(mob/user, value, silent = FALSE, list/valid_extensions = list("jpg", "png", "jpeg"))
	// IMAGE_LINK_HOSTS_TEXT must name the same hosts
	var/static/link_regex = regex(@"i\.gyazo\.com/|.\.l3n\.co/|(images2|thumbs2)\.imgbox\.com/|files\.catbox\.moe/|i\.ibb\.co/|file\.garden/") //gyazo, lensdump, imgbox, catbox, imgbb, filegarden

	if(!length(value))
		return FALSE

	var/find_index = findtext(value, "https://")
	if(find_index != 1)
		if(!silent)
			to_chat(user, "<span class='warning'>Your link must be https!</span>")
		return FALSE

	if(!findtext(value, ".") || findtext(value, "<") || findtext(value, ">") || findtext(value, "]") || findtext(value, "\[") || findtext(value, "'") || findtext(value, "\""))	//there is no link in the world that would ever need < or >
		if(!silent)
			to_chat(user, "<span class='warning'>Invalid link!</span>")
		return FALSE

	// Text after a ? or # would let the link end in an allowed extension that is not the file's own
	if(findtext(value, "?") || findtext(value, "#"))
		if(!silent)
			to_chat(user, "<span class='warning'>The link must be a direct link to the file, without '?' or '#'!</span>")
		return FALSE
	var/list/value_split = splittext(value, ".")

	// extension will always be the last entry
	var/extension = value_split[length(value_split)]
	if(!(extension in valid_extensions))
		if(!silent)
			to_chat(usr, "<span class='warning'>The link must be one of the following extensions: '[english_list(valid_extensions)]'</span>")
		return FALSE

	find_index = findtext(value, link_regex)
	if(find_index != 9)
		if(!silent)
			to_chat(usr, "<span class='warning'>The link must be hosted on one of the following sites: 'Gyazo, Lensdump, Imgbox, Catbox, ImgBB, File Garden'</span>")
		return FALSE
	return TRUE

/datum/preferences/proc/is_active_migrant()
	if(!migrant)
		return FALSE
	if(!migrant.queued_wave)
		return FALSE
	return TRUE
