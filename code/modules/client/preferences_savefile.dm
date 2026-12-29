//This is the lowest supported version, anything below this is completely obsolete and the entire savefile will be wiped.
#define SAVEFILE_VERSION_MIN	18

//This is the current version, anything below this will attempt to update (if it's not obsolete)
//	You do not need to raise this if you are adding new values that have sane defaults.
//	Only raise this value when changing the meaning/format/name/layout of an existing value
//	where you would want the updater procs below to run

//	This also works with decimals.
#define SAVEFILE_VERSION_MAX 39

/// Safely extract a type path from datums or type values. Returns null if unset or invalid
/proc/preferences_typepath_or_null(value)
	if(isnull(value))
		return null
	if(ispath(value))
		return value
	if(istype(value, /datum))
		var/datum/D = value
		return D.type
	return null

// Convert a string path to an actual type path, returns null if invalid
// This is needed for JSON-decoded presets where type paths become strings
/proc/string_to_typepath(value)
	if(isnull(value))
		return null
	if(ispath(value))
		return value
	if(istext(value))
		// Try to convert string to type path
		var/path = text2path(value)
		if(ispath(path))
			return path
	return null

/*
SAVEFILE UPDATING/VERSIONING - 'Simplified', or rather, more coder-friendly ~Carn
	This proc checks if the current directory of the savefile S needs updating
	It is to be used by the load_character and load_preferences procs.
	(S.cd=="/" is preferences, S.cd=="/character[integer]" is a character slot, etc)

	if the current directory's version is below SAVEFILE_VERSION_MIN it will simply wipe everything in that directory
	(if we're at root "/" then it'll just wipe the entire savefile, for instance.)

	if its version is below SAVEFILE_VERSION_MAX but above the minimum, it will load data but later call the
	respective update_preferences() or update_character() proc.
	Those procs allow coders to specify format changes so users do not lose their setups and have to redo them again.

	Failing all that, the standard sanity checks are performed. They simply check the data is suitable, reverting to
	initial() values if necessary.
*/
/datum/preferences/proc/savefile_needs_update(list/S)
	var/savefile_version
	savefile_version = S["version"]

	if(savefile_version < SAVEFILE_VERSION_MIN)
		S.Cut()
		return -2
	if(savefile_version < SAVEFILE_VERSION_MAX)
		return savefile_version
	return -1

//should these procs get fairly long
//just increase SAVEFILE_VERSION_MIN so it's not as far behind
//SAVEFILE_VERSION_MAX and then delete any obsolete if clauses
//from these procs.
//This only really meant to avoid annoying frequent players
//if your savefile is 3 months out of date, then 'tough shit'.

/datum/preferences/proc/update_preferences(current_version, list/S)
	if(current_version < 29)
		key_bindings = (hotkeys) ? deepCopyList(GLOB.hotkey_keybinding_list_by_key) : deepCopyList(GLOB.classic_keybinding_list_by_key)
		parent.update_movement_keys()
		to_chat(parent, span_danger("Empty keybindings, setting default to [hotkeys ? "Hotkey" : "Classic"] mode"))
	if(current_version < 31) // RAISE THIS TO SAVEFILE_VERSION_MAX (and make sure to add +1 to the version) EVERY TIME YOU ADD SERVER-CHANGING KEYBINDS LIKE CHANGING HOW SAY WORKS!!
		force_reset_keybindings_direct(TRUE)
		addtimer(CALLBACK(src, PROC_REF(force_reset_keybindings)), 30)
	if(current_version < 35)
		patreon_say_color = "ff7a05"
		patreon_say_color_enabled = FALSE
	if(current_version < 39 && islist(key_bindings["ShiftG"]))
		key_bindings["ShiftG"] = list("toggle_arc_mode")

/datum/preferences/proc/update_character(current_version, list/S)
	if(current_version < 19)
		pda_style = "mono"
	if(current_version < 20)
		pda_color = "#808000"
	if((current_version < 21) && features["ethcolor"] && (features["ethcolor"] == "#9c3030"))
		features["ethcolor"] = "9c3030"
	if(current_version < 22)
		job_preferences = list() //It loaded null from nonexistant savefile field.
		var/job_civilian_high = 0
		var/job_civilian_med = 0
		var/job_civilian_low = 0

		var/job_medsci_high = 0
		var/job_medsci_med = 0
		var/job_medsci_low = 0

		var/job_engsec_high = 0
		var/job_engsec_med = 0
		var/job_engsec_low = 0

		job_civilian_high = S["job_civilian_high"]
		job_civilian_med = S["job_civilian_med"]
		job_civilian_low = S["job_civilian_low"]
		job_medsci_high = S["job_medsci_high"]
		job_medsci_med = S["job_medsci_med"]
		job_medsci_low = S["job_medsci_low"]
		job_engsec_high = S["job_engsec_high"]
		job_engsec_med = S["job_engsec_med"]
		job_engsec_low = S["job_engsec_low"]

		//Can't use SSjob here since this happens right away on login
		for(var/job in subtypesof(/datum/job))
			var/datum/job/J = job
			var/new_value
			var/fval = initial(J.flag)
			switch(initial(J.department_flag))
				if(CIVILIAN)
					if(job_civilian_high & fval)
						new_value = JP_HIGH
					else if(job_civilian_med & fval)
						new_value = JP_MEDIUM
					else if(job_civilian_low & fval)
						new_value = JP_LOW
				if(MEDSCI)
					if(job_medsci_high & fval)
						new_value = JP_HIGH
					else if(job_medsci_med & fval)
						new_value = JP_MEDIUM
					else if(job_medsci_low & fval)
						new_value = JP_LOW
				if(ENGSEC)
					if(job_engsec_high & fval)
						new_value = JP_HIGH
					else if(job_engsec_med & fval)
						new_value = JP_MEDIUM
					else if(job_engsec_low & fval)
						new_value = JP_LOW
			if(new_value)
				job_preferences[initial(J.title)] = new_value
	if(current_version < 23)
		if(all_quirks)
			all_quirks -= "Physically Obstructive"
			all_quirks -= "Neat"
			all_quirks -= "NEET"
	if(current_version < 25)
		randomise = list(RANDOM_UNDERWEAR = TRUE, RANDOM_UNDERWEAR_COLOR = TRUE, RANDOM_UNDERSHIRT = TRUE, RANDOM_SOCKS = TRUE, RANDOM_BACKPACK = TRUE, RANDOM_JUMPSUIT_STYLE = FALSE, RANDOM_SKIN_TONE = TRUE, RANDOM_EYE_COLOR = TRUE)
		if(S["name_is_always_random"] == 1)
			randomise[RANDOM_NAME] = TRUE
		if(S["body_is_always_random"] == 1)
			randomise[RANDOM_BODY] = TRUE
		if(S["species_is_always_random"] == 1)
			randomise[RANDOM_SPECIES] = TRUE
		if(S["backbag"])
			backpack = S["backbag"]
		if(S["hair_style_name"])
			hairstyle = S["hair_style_name"]
		if(S["facial_style_name"])
			facial_hairstyle = S["facial_style_name"]
	if(current_version < 30)
		voice_color = S["voice_color"]
	if(current_version < 34) // Update races
		var/species_name
		species_name = S["species"]
		testing("Save version < 34, updating [species_name].")
		if(species_name)
			var/newtype = GLOB.species_list[species_name]
			if(!newtype)
				switch(species_name)
					if("Sissean")
						testing("Updating to Zardman.")
						species_name = "Zardman"
					if("Vulpkian")
						testing("Your character is now a Venardine.")
						species_name = "Venardine"
		_load_species(S, species_name)
	if(current_version < 36)
		var/species_name
		species_name = S["species"]
		testing("Save version < 36, updating [species_name].")
		if(species_name)
			var/newtype = GLOB.species_list[species_name]
			if(!newtype)
				switch(species_name)
					if("Zardman")
						testing("Zardman back to Sissean.")
						species_name = "Sissean"
		_load_species(S, species_name)
	if(current_version < 37)
		var/species_name
		species_name = S["species"]
		testing("Save version < 37, updating [species_name].")
		if(species_name)
			var/newtype = GLOB.species_list[species_name]
			if(!newtype)
				switch(species_name)
					if("Verminvolk")
						testing("Verminvolk  to Critterkin.")
						species_name = "Critterkin"
		_load_species(S, species_name)
/datum/preferences/proc/load_path(ckey,filename="preferences.json")
	if(!ckey)
		return
	path = "data/player_saves/[copytext(ckey,1,2)]/[ckey]/[filename]"

/datum/preferences/proc/try_savefile_type_migration(ckey)
	load_path(ckey, "preferences.sav")
	var/old_path = path
	load_path(ckey)
	if(!fexists(old_path) || fexists(path))
		return TRUE
	try
		var/datum/json_savefile/converted = new(path)
		import_byond_savefile(new /savefile(old_path), converted)
		if(converted.save())
			return TRUE
	catch(var/exception/err)
		stack_trace("failed to convert '[old_path]' to json: [err] at [err.file]:[err.line]")
	log_game("Preferences conversion failed for [ckey]. Nothing will be loaded or saved this session.")
	message_admins("Preferences conversion failed for [ckey]. Their old savefile is untouched.")
	to_chat(parent, span_userdanger("Your preferences could not be converted. Nothing will be saved this session. Please tell an admin."))
	path = null
	return FALSE

/datum/preferences/proc/get_savefile()
	if(cached_savefile?.path != path || cached_savefile.broken)
		cached_savefile = new(path)
	addtimer(VARSET_CALLBACK(src, cached_savefile, null), 5 MINUTES, TIMER_UNIQUE|TIMER_OVERRIDE)
	return cached_savefile

/datum/preferences/proc/load_preferences()
	if(!path)
		return FALSE
	if(!fexists(path))
		return FALSE

	var/datum/json_savefile/savefile = get_savefile()
	if(savefile.broken)
		log_game("Preferences at [path] could not be read. Nothing will be saved over them.")
		message_admins("Preferences at [path] could not be read. Nothing will be saved over them.")
		to_chat(parent, span_userdanger("Your preferences could not be read. Nothing will be saved. Please tell an admin."))
		return FALSE
	var/list/S = savefile.get_root()

	var/needs_update = savefile_needs_update(S)
	if(needs_update == -2)		//fatal, can't load any data
		return FALSE

	//general preferences
	asaycolor = S["asaycolor"]
	ooccolor = S["ooccolor"]
	lastchangelog = S["lastchangelog"]
	UI_style = S["UI_style"]
	hud_colorblind_palette = S["hud_colorblind_palette"]
	hotkeys = S["hotkeys"]
	chat_on_map = S["chat_on_map"]
	showrolls = S["showrolls"]
	chatheadshot = S["chatheadshot"]
	max_chat_length = S["max_chat_length"]
	see_chat_non_mob = S["see_chat_non_mob"]
	tgui_fancy = S["tgui_fancy"]
	tgui_lock = S["tgui_lock"]
	tgui_theme = S["tgui_theme"]
	parchment_skin = S["parchment_skin"]
	buttons_locked = S["buttons_locked"]
	windowflashing = S["windowflash"]
	triumphs = S["triumphs"]
	musicvol = S["musicvol"]
	adminmusicvol = S["adminmusicvol"]
	streamedmusicvol = S["streamedmusicvol"]
	combatmusicvol = S["combatmusicvol"]
	lobbymusicvol = S["lobbymusicvol"]
	ambiencevol = S["ambiencevol"]
	pointambiencevol = S["pointambiencevol"]
	pointambience_independent = S["pointambience_independent"]
	point_ambience_toggles = S["point_ambience_toggles"]
	overallvol = S["overallvol"]
	instrumentvol = S["instrumentvol"]
	anonymize = S["anonymize"]
	ghost_protection = S["ghost_protection"]
	masked_examine = S["masked_examine"]
	full_examine = S["full_examine"]
	top_examine = S["top_examine"]
	feint_hud = S["feint_hud"]
	show_mouseover_role = S["show_mouseover_role"]
	nsfw_examine_always = S["nsfw_examine_always"]
	load_gallery_toggles(S)
	wildshape_name = S["wildshape_name"]
	mute_anthro_noises = S["mute_animal_emotes"]
	autoconsume = S["autoconsume"]
	autoblooddrink = S["autoblooddrink"]
	autowoodcut = S["autowoodcut"]
	autopicking = S["autopicking"]
	no_examine_blocks = S["no_examine_blocks"]
	no_autopunctuate = S["no_autopunctuate"]
	no_language_fonts = S["no_language_fonts"]
	no_language_icon = S["no_language_icon"]
	hide_unavailable_emotes = S["hide_unavailable_emotes"]
	hide_tongue_noise_warnings = S["hide_tongue_noise_warnings"]
	crt = S["crt"]
	grain = S["grain"]
	sexable = S["sexable"]
	erp_visuals = S["erp_visuals"]
	chastenable = S["chastenable"]
	chastity_hardmode = S["chastity_hardmode"]
	extreme_erp = S["extreme_erp"]
	edging = S["edging"]
	oviposition = S["oviposition"]
	free_use_default = S["free_use_default"]
	sensitive_brands = S["sensitive_brands"]
	facial_brands = S["facial_brands"]
	pubes = S["pubes"]
	pits = S["pits"]
	descriptor_color = S["descriptor_color"]
	cursed_collarable = S["cursed_collarable"]
	milkable = S["milkable"]
	manticore_tail_messages = S["manticore_tail_messages"]
	shake = S["shake"]
	no_redflash = S["no_redflash"]
	mastervol = S["mastervol"]
	lastclass = S["lastclass"]
	runmode = S["runmode"]
	compliance_notifs = S["compliance_notifs"]
	skillcap_notifs = S["skillcap_notifs"]


	default_slot = S["default_slot"]
	family_blocks = S["family_blocks"]
	family_blocks = SANITIZE_LIST(family_blocks)
	chat_toggles = S["chat_toggles"]
	toggles = S["toggles"]
	floating_text_toggles = S["floating_text_toggles"]
	admin_chat_toggles = S["admin_chat_toggles"]
	ghost_form = S["ghost_form"]
	ghost_orbit = S["ghost_orbit"]
	ghost_accs = S["ghost_accs"]
	ghost_others = S["ghost_others"]
	admin_ghost_icon = (S["admin_ghost_icon"] && fexists(admin_ghost_icon_path(path))) ? icon(file(admin_ghost_icon_path(path))) : null
	admin_ghost_name = S["admin_ghost_name"]
	preferred_map = S["preferred_map"]
	ignoring = S["ignoring"]
	ghost_hud = S["ghost_hud"]
	inquisitive_ghost = S["inquisitive_ghost"]
	uses_glasses_colour = S["uses_glasses_colour"]
	clientfps = S["clientfps"]
	load_emote_favourites(S)
	parallax = S["parallax"]
	ambientocclusion = S["ambientocclusion"]
	auto_fit_viewport = S["auto_fit_viewport"]
	widescreenpref = S["widescreenpref"]
	menuoptions = S["menuoptions"]
	enable_tips = S["enable_tips"]
	tip_delay = S["tip_delay"]
	pda_style = S["pda_style"]
	pda_color = S["pda_color"]

	// Patreon-dependent settings
	patreon_say_color = S["patreon_say_color"]
	patreon_say_color_enabled = S["patreon_say_color_enabled"]

	// Custom hotkeys
	key_bindings = S["key_bindings"]

	//try to fix any outdated data if necessary
	if(needs_update >= 0)
		update_preferences(needs_update, S)		//needs_update = savefile_version if we need an update (positive integer)

	//Sanitize
	asaycolor		= sanitize_ooccolor(sanitize_hexcolor(asaycolor, 6, 1, initial(asaycolor)))
	ooccolor		= sanitize_ooccolor(sanitize_hexcolor(ooccolor, 6, 1, initial(ooccolor)))
	lastchangelog	= sanitize_text(lastchangelog, initial(lastchangelog))
	UI_style		= sanitize_inlist(UI_style, GLOB.available_ui_styles, GLOB.available_ui_styles[1])
	if(!is_hud_colorblind_palette(hud_colorblind_palette))
		hud_colorblind_palette = initial(hud_colorblind_palette)
	hotkeys			= sanitize_integer(hotkeys, 0, 1, initial(hotkeys))
	chat_on_map		= sanitize_integer(chat_on_map, 0, 1, initial(chat_on_map))
	showrolls		= sanitize_integer(showrolls, 0, 1, initial(showrolls))
	chatheadshot	= sanitize_integer(chatheadshot, 0, 1, initial(chatheadshot))
	show_mouseover_role = sanitize_integer(show_mouseover_role, 0, 1, initial(show_mouseover_role))
	chastity_hardmode = sanitize_integer(chastity_hardmode, CHASTITY_HARDMODE_DISABLED, CHASTITY_HARDMODE_ENABLED, initial(chastity_hardmode))
	max_chat_length = sanitize_integer(max_chat_length, 1, CHAT_MESSAGE_MAX_LENGTH, initial(max_chat_length))
	see_chat_non_mob	= sanitize_integer(see_chat_non_mob, 0, 1, initial(see_chat_non_mob))
	tgui_fancy		= sanitize_integer(tgui_fancy, 0, 1, initial(tgui_fancy))
	tgui_lock		= sanitize_integer(tgui_lock, 0, 1, initial(tgui_lock))
	tgui_theme		= sanitize_text(tgui_theme, initial(tgui_theme))
	parchment_skin	= sanitize_parchment_skin(parchment_skin)
	buttons_locked	= sanitize_integer(buttons_locked, 0, 1, initial(buttons_locked))
	windowflashing	= sanitize_integer(windowflashing, 0, 1, initial(windowflashing))
	default_slot	= sanitize_integer(default_slot, 1, max_save_slots, initial(default_slot))
	toggles			= sanitize_integer(toggles, 0, INFINITY, initial(toggles))
	floating_text_toggles = sanitize_integer(floating_text_toggles, 0, INFINITY, initial(floating_text_toggles))
	admin_chat_toggles = sanitize_integer(admin_chat_toggles, 0, INFINITY, initial(admin_chat_toggles))
	chat_toggles = sanitize_integer(chat_toggles, 0, INFINITY, initial(chat_toggles))
	clientfps		= sanitize_integer(clientfps, 0, 1000, 0)
	parallax		= sanitize_integer(parallax, PARALLAX_INSANE, PARALLAX_DISABLE, null)
	ambientocclusion	= sanitize_integer(ambientocclusion, 0, 1, initial(ambientocclusion))
	auto_fit_viewport	= sanitize_integer(auto_fit_viewport, 0, 1, initial(auto_fit_viewport))
	widescreenpref  = sanitize_integer(widescreenpref, 0, 1, initial(widescreenpref))
	ghost_form		= sanitize_inlist(ghost_form, GLOB.ghost_forms, initial(ghost_form))
	ghost_orbit 	= sanitize_inlist(ghost_orbit, GLOB.ghost_orbits, initial(ghost_orbit))
	ghost_accs		= sanitize_inlist(ghost_accs, GLOB.ghost_accs_options, GHOST_ACCS_DEFAULT_OPTION)
	ghost_others	= sanitize_inlist(ghost_others, GLOB.ghost_others_options, GHOST_OTHERS_DEFAULT_OPTION)
	if(admin_ghost_icon && !isicon(admin_ghost_icon))
		admin_ghost_icon = null
	if(admin_ghost_name && !istext(admin_ghost_name))
		admin_ghost_name = null
	menuoptions		= SANITIZE_LIST(menuoptions)
	pda_style		= sanitize_inlist(pda_style, GLOB.pda_styles, initial(pda_style))
	pda_color		= sanitize_hexcolor(pda_color, 6, 1, initial(pda_color))
	key_bindings 	= sanitize_islist(key_bindings, list())
	musicvol = sanitize_integer(musicvol, 0, 100, initial(musicvol))
	// Initialize the new admin slider from the saved shared music level to preserve the listener's
	// volume
	if(!isnum(adminmusicvol))
		adminmusicvol = musicvol
	adminmusicvol = sanitize_integer(adminmusicvol, 0, 100, initial(adminmusicvol))
	streamedmusicvol = sanitize_integer(streamedmusicvol, 0, 100, initial(streamedmusicvol))
	if(!isnum(combatmusicvol))
		combatmusicvol = musicvol
	combatmusicvol = sanitize_integer(combatmusicvol, 0, 100, initial(combatmusicvol))
	lobbymusicvol = sanitize_integer(lobbymusicvol, 0, 100, initial(lobbymusicvol))
	ambiencevol = sanitize_integer(ambiencevol, 0, 100, initial(ambiencevol))
	pointambiencevol = sanitize_integer(pointambiencevol, 0, 100, initial(pointambiencevol))
	pointambience_independent = sanitize_integer(pointambience_independent, 0, 1, initial(pointambience_independent))
	point_ambience_toggles = sanitize_integer(point_ambience_toggles, 0, SOUND_DISABLE_POINT_AMBIENCE | SOUND_DISABLE_TORCH_AMBIENCE, initial(point_ambience_toggles))
	overallvol = sanitize_integer(overallvol, 0, 100, initial(overallvol))
	instrumentvol = sanitize_integer(instrumentvol, 0, 100, initial(instrumentvol))
	mastervol = sanitize_integer(mastervol, 0, 100, initial(mastervol))
	hide_unavailable_emotes = sanitize_integer(hide_unavailable_emotes, 0, 1, initial(hide_unavailable_emotes))
	full_examine = sanitize_integer(full_examine, 0, 1, initial(full_examine))

	//ROGUETOWN
	parallax = PARALLAX_INSANE

	verify_keybindings_valid()
	return TRUE

/datum/preferences/proc/verify_keybindings_valid()
	// Sanitize the actual keybinds to make sure they exist.
	for(var/key in key_bindings)
		if(!islist(key_bindings[key]))
			key_bindings -= key
		var/list/binds = key_bindings[key]
		for(var/bind in binds)
			if(!GLOB.keybindings_by_name[bind])
				binds -= bind
		if(!length(binds))
			key_bindings -= key
	// End

/client/verb/export_savefile()
	set name = "Export Preferences"
	set desc = "Export your preferences to a file."
	set category = "OOC"
	if(!prefs.path)
		return

	if(alert("Are you sure you want to export your preferences? This will create a file on your computer that contains your preferences.", "Export Preferences", "Yes", "No") == "No")
		return

	if(!fexists(prefs.path))
		to_chat(src, span_warning("No savefile, what?!"))
		return

	var/file_name = "[ckey].json"
	var/exportable_file = file(prefs.path)

	DIRECT_OUTPUT(src, ftp(exportable_file, file_name))

/datum/preferences/proc/save_preferences()
	if(!path)
		return FALSE
	var/datum/json_savefile/savefile = get_savefile()
	if(savefile.broken)
		return FALSE
	var/list/S = savefile.get_root()

	parallax = PARALLAX_INSANE

	S["version"] = SAVEFILE_VERSION_MAX		//updates (or failing that the sanity checks) will ensure data is not invalid at load. Assume up-to-date

	//general preferences
	S["asaycolor"] = asaycolor
	S["triumphs"] = triumphs
	S["musicvol"] = musicvol
	S["adminmusicvol"] = adminmusicvol
	S["streamedmusicvol"] = streamedmusicvol
	S["combatmusicvol"] = combatmusicvol
	S["lobbymusicvol"] = lobbymusicvol
	S["ambiencevol"] = ambiencevol
	S["pointambiencevol"] = pointambiencevol
	S["pointambience_independent"] = pointambience_independent
	S["point_ambience_toggles"] = point_ambience_toggles
	S["overallvol"] = overallvol
	S["instrumentvol"] = instrumentvol
	S["anonymize"] = anonymize
	S["masked_examine"] = masked_examine
	S["full_examine"] = full_examine
	S["top_examine"] = top_examine
	S["feint_hud"] = feint_hud
	S["show_mouseover_role"] = show_mouseover_role
	S["nsfw_examine_always"] = nsfw_examine_always
	save_gallery_toggles(S)
	S["wildshape_name"] = wildshape_name
	S["mute_animal_emotes"] = mute_anthro_noises
	S["autoconsume"] = autoconsume
	S["autoblooddrink"] = autoblooddrink
	S["autowoodcut"] = autowoodcut
	S["autopicking"] = autopicking
	S["no_examine_blocks"] = no_examine_blocks
	S["no_autopunctuate"] = no_autopunctuate
	S["no_language_fonts"] = no_language_fonts
	S["no_language_icon"] = no_language_icon
	S["hide_unavailable_emotes"] = hide_unavailable_emotes
	S["hide_tongue_noise_warnings"] = hide_tongue_noise_warnings
	S["crt"] = crt
	S["sexable"] = sexable
	S["erp_visuals"] = erp_visuals
	S["chastenable"] = chastenable
	S["chastity_hardmode"] = chastity_hardmode
	S["extreme_erp"] = extreme_erp
	S["edging"] = edging
	S["oviposition"] = oviposition
	S["free_use_default"] = free_use_default
	S["sensitive_brands"] = sensitive_brands
	S["facial_brands"] = facial_brands
	S["pubes"] = pubes
	S["pits"] = pits
	S["descriptor_color"] = descriptor_color
	S["cursed_collarable"] = cursed_collarable
	S["milkable"] = milkable
	S["manticore_tail_messages"] = manticore_tail_messages
	S["shake"] = shake
	S["no_redflash"] = no_redflash
	S["lastclass"] = lastclass
	S["mastervol"] = mastervol
	S["ooccolor"] = ooccolor
	S["lastchangelog"] = lastchangelog
	S["UI_style"] = UI_style
	S["hud_colorblind_palette"] = hud_colorblind_palette
	S["hotkeys"] = hotkeys
	S["chat_on_map"] = chat_on_map
	S["showrolls"] = showrolls
	S["chatheadshot"] = chatheadshot
	S["max_chat_length"] = max_chat_length
	S["see_chat_non_mob"] = see_chat_non_mob
	S["tgui_fancy"] = tgui_fancy
	S["tgui_lock"] = tgui_lock
	S["tgui_theme"] = tgui_theme
	S["parchment_skin"] = parchment_skin
	S["buttons_locked"] = buttons_locked
	S["windowflash"] = windowflashing
	S["default_slot"] = default_slot
	S["family_blocks"] = family_blocks
	S["toggles"] = toggles
	S["chat_toggles"] = chat_toggles
	S["floating_text_toggles"] = floating_text_toggles
	S["admin_chat_toggles"] = admin_chat_toggles
	S["ghost_protection"] = ghost_protection
	S["ghost_form"] = ghost_form
	S["ghost_orbit"] = ghost_orbit
	S["ghost_accs"] = ghost_accs
	S["ghost_others"] = ghost_others
	S["admin_ghost_icon"] = save_admin_ghost_icon(admin_ghost_icon, path)
	S["admin_ghost_name"] = admin_ghost_name
	S["preferred_map"] = preferred_map
	S["ignoring"] = ignoring
	S["ghost_hud"] = ghost_hud
	S["inquisitive_ghost"] = inquisitive_ghost
	S["uses_glasses_colour"] = uses_glasses_colour
	S["clientfps"] = clientfps
	save_emote_favourites(S)
	S["parallax"] = parallax
	S["ambientocclusion"] = ambientocclusion
	S["auto_fit_viewport"] = auto_fit_viewport
	S["widescreenpref"] = widescreenpref
	S["menuoptions"] = menuoptions
	S["enable_tips"] = enable_tips
	S["tip_delay"] = tip_delay
	S["pda_style"] = pda_style
	S["pda_color"] = pda_color
	S["key_bindings"] = key_bindings
	S["runmode"] = runmode
	S["patreon_say_color"] = patreon_say_color
	S["patreon_say_color_enabled"] = patreon_say_color_enabled
	S["compliance_notifs"] = compliance_notifs
	S["skillcap_notifs"] = skillcap_notifs

	savefile.set_root(S)
	return savefile.save()


/datum/preferences/proc/_load_species(S, species_name = null)
	testing("begin _load_species()")
	if(!species_name)
		species_name = S["species"]

	if(species_name)
		var/newtype = GLOB.species_list[species_name]
		if(newtype)
			pref_species = new newtype
			if(!spec_check())
				testing("spec_check() failed on type [newtype] and name [species_name], defaulting to [default_species::name].")
				pref_species = new default_species
			else
				testing("spec_check() succeeded on type [newtype] and name [species_name].")
		else
			testing("GLOB.species_list failed on name [species_name], defaulting to [default_species::name].")
			pref_species = new default_species
	else
		pref_species = new default_species
	if(pref_species.custom_selection)
		race_bonus = S["race_bonus"]

/datum/preferences/proc/_load_flaw(S)
	var/charflaw_type
	charflaw_type = S["charflaw"]
	if(charflaw_type && ispath(charflaw_type))
		charflaw = new charflaw_type()
	else
		charflaw = pick(GLOB.character_flaws)
		charflaw = GLOB.character_flaws[charflaw]
		charflaw = new charflaw()

	// Load new vice system
	var/vice1_type, vice2_type, vice3_type, vice4_type, vice5_type, vice6_type
	vice1_type = S["vice1"]
	vice2_type = S["vice2"]
	vice3_type = S["vice3"]
	vice4_type = S["vice4"]
	vice5_type = S["vice5"]
	vice6_type = S["vice6"]

	// Vice1 is required - use charflaw as fallback for old characters, only randomize if both are missing
	if(vice1_type && ispath(vice1_type))
		vice1 = new vice1_type()
	else if(charflaw_type && ispath(charflaw_type))
		// Old character without vice1 saved - use their charflaw
		vice1 = new charflaw_type()
	else
		// Truly new/corrupted save - pick random
		var/random_vice = pick(GLOB.character_flaws)
		var/random_vice_path = GLOB.character_flaws[random_vice]
		vice1 = new random_vice_path()

	// Other vices are optional
	vice2 = (vice2_type && ispath(vice2_type)) ? new vice2_type() : null
	vice3 = (vice3_type && ispath(vice3_type)) ? new vice3_type() : null
	vice4 = (vice4_type && ispath(vice4_type)) ? new vice4_type() : null
	vice5 = (vice5_type && ispath(vice5_type)) ? new vice5_type() : null
	vice6 = (vice6_type && ispath(vice6_type)) ? new vice6_type() : null
	var/list/vice_configs
	vice_configs = S["vice_configs"]
	if(islist(vice_configs))
		for(var/i = 1 to VICE_SLOTS)
			var/datum/charflaw/vice = vars["vice[i]"]
			if(vice)
				vice.load_config(vice_configs["[vice.type]"])

/datum/preferences/proc/_load_culinary_preferences(S)
	var/list/loaded_culinary_preferences
	loaded_culinary_preferences = S["culinary_preferences"]
	if(loaded_culinary_preferences)
		culinary_preferences = loaded_culinary_preferences
		validate_culinary_preferences()
	else
		reset_culinary_preferences()

/datum/preferences/proc/_load_statpack(S)
	var/statpack_type
	statpack_type = S["statpack"]
	if (statpack_type && ispath(statpack_type))
		statpack = new statpack_type()
	else
		statpack = new /datum/statpack/wildcard/fated()

/datum/preferences/proc/_load_virtue(S)
	var/virtue_type
	var/virtuetwo_type
	virtue_type = S["virtue"]
	virtuetwo_type = S["virtuetwo"]

	// Only instantiate if valid type path exists, otherwise use none
	if (virtue_type && ispath(virtue_type))
		virtue = new virtue_type()
	else
		virtue = new /datum/virtue/none

	if(virtuetwo_type && ispath(virtuetwo_type))
		virtuetwo = new virtuetwo_type()
	else
		virtuetwo = new /datum/virtue/none

	var/list/virtue_configs
	virtue_configs = S["virtue_configs"]
	if(islist(virtue_configs))
		for(var/datum/virtue/V in list(virtue, virtuetwo))
			V.load_config(virtue_configs["[V.type]"])

/datum/preferences/proc/_load_quirks(S)
	var/list/quirk_types
	quirk_types = S["quirks"]

	quirks = list()
	if(!islist(quirk_types))
		return
	for(var/quirk_type in quirk_types)
		if(ispath(quirk_type, /datum/quirk))
			quirks += new quirk_type()
	// passing S so redolent shit don't get lost
	var/list/configs
	configs = S["quirk_configs"]
	if(!islist(configs))
		configs = list()
	for(var/datum/quirk/Q in quirks)
		Q.load_config(configs["[Q.type]"], S)

/datum/preferences/proc/_load_loadout(S)
	var/loadout_type
	loadout_type = S["loadout"]
	loadout = (loadout_type && ispath(loadout_type)) ? new loadout_type() : null

/datum/preferences/proc/_load_loadout2(S)
	var/loadout_type2
	loadout_type2 = S["loadout2"]
	loadout2 = (loadout_type2 && ispath(loadout_type2)) ? new loadout_type2() : null

/datum/preferences/proc/_load_loadout3(S)
	var/loadout_type3
	loadout_type3 = S["loadout3"]
	loadout3 = (loadout_type3 && ispath(loadout_type3)) ? new loadout_type3() : null

/datum/preferences/proc/_load_loadout4(S)
	var/loadout_type4
	loadout_type4 = S["loadout4"]
	loadout4 = (loadout_type4 && ispath(loadout_type4)) ? new loadout_type4() : null

/datum/preferences/proc/_load_loadout5(S)
	var/loadout_type5
	loadout_type5 = S["loadout5"]
	loadout5 = (loadout_type5 && ispath(loadout_type5)) ? new loadout_type5() : null

/datum/preferences/proc/_load_loadout6(S)
	var/loadout_type6
	loadout_type6 = S["loadout6"]
	loadout6 = (loadout_type6 && ispath(loadout_type6)) ? new loadout_type6() : null

/datum/preferences/proc/_load_loadout7(S)
	var/loadout_type7
	loadout_type7 = S["loadout7"]
	loadout7 = (loadout_type7 && ispath(loadout_type7)) ? new loadout_type7() : null

/datum/preferences/proc/_load_loadout8(S)
	var/loadout_type8
	loadout_type8 = S["loadout8"]
	loadout8 = (loadout_type8 && ispath(loadout_type8)) ? new loadout_type8() : null

/datum/preferences/proc/_load_loadout9(S)
	var/loadout_type9
	loadout_type9 = S["loadout9"]
	loadout9 = (loadout_type9 && ispath(loadout_type9)) ? new loadout_type9() : null

/datum/preferences/proc/_load_loadout10(S)
	var/loadout_type10
	loadout_type10 = S["loadout10"]
	loadout10 = (loadout_type10 && ispath(loadout_type10)) ? new loadout_type10() : null

/datum/preferences/proc/_load_loadout_presets(S)
	var/preset1_json
	var/preset2_json
	var/preset3_json
	preset1_json = S["loadout_preset_1"]
	preset2_json = S["loadout_preset_2"]
	preset3_json = S["loadout_preset_3"]

	// Load and validate preset 1
	if(preset1_json)
		var/decoded = json_decode(preset1_json)
		if(decoded && istype(decoded, /list))
			loadout_preset_1 = decoded
		else
			loadout_preset_1 = null
	else
		loadout_preset_1 = null

	// Load and validate preset 2
	if(preset2_json)
		var/decoded = json_decode(preset2_json)
		if(decoded && istype(decoded, /list))
			loadout_preset_2 = decoded
		else
			loadout_preset_2 = null
	else
		loadout_preset_2 = null

	// Load and validate preset 3
	if(preset3_json)
		var/decoded = json_decode(preset3_json)
		if(decoded && istype(decoded, /list))
			loadout_preset_3 = decoded
		else
			loadout_preset_3 = null
	else
		loadout_preset_3 = null

/datum/preferences/proc/_save_loadout_presets(S)
	// Save loadout presets as JSON
	if(loadout_preset_1)
		S["loadout_preset_1"] = json_encode(loadout_preset_1)
	else
		S["loadout_preset_1"] = null

	if(loadout_preset_2)
		S["loadout_preset_2"] = json_encode(loadout_preset_2)
	else
		S["loadout_preset_2"] = null

	if(loadout_preset_3)
		S["loadout_preset_3"] = json_encode(loadout_preset_3)
	else
		S["loadout_preset_3"] = null


/datum/preferences/proc/_load_loadout_colours(S)
	loadout_1_hex = S["loadout_1_hex"]
	loadout_2_hex = S["loadout_2_hex"]
	loadout_3_hex = S["loadout_3_hex"]
	loadout_4_hex = S["loadout_4_hex"]
	loadout_5_hex = S["loadout_5_hex"]
	loadout_6_hex = S["loadout_6_hex"]
	loadout_7_hex = S["loadout_7_hex"]
	loadout_8_hex = S["loadout_8_hex"]
	loadout_9_hex = S["loadout_9_hex"]
	loadout_10_hex = S["loadout_10_hex"]
	// Load custom names
	loadout_1_name = S["loadout_1_name"]
	loadout_2_name = S["loadout_2_name"]
	loadout_3_name = S["loadout_3_name"]
	loadout_4_name = S["loadout_4_name"]
	loadout_5_name = S["loadout_5_name"]
	loadout_6_name = S["loadout_6_name"]
	loadout_7_name = S["loadout_7_name"]
	loadout_8_name = S["loadout_8_name"]
	loadout_9_name = S["loadout_9_name"]
	loadout_10_name = S["loadout_10_name"]
	// Load custom descriptions
	loadout_1_desc = S["loadout_1_desc"]
	loadout_2_desc = S["loadout_2_desc"]
	loadout_3_desc = S["loadout_3_desc"]
	loadout_4_desc = S["loadout_4_desc"]
	loadout_5_desc = S["loadout_5_desc"]
	loadout_6_desc = S["loadout_6_desc"]
	loadout_7_desc = S["loadout_7_desc"]
	loadout_8_desc = S["loadout_8_desc"]
	loadout_9_desc = S["loadout_9_desc"]
	loadout_10_desc = S["loadout_10_desc"]


/datum/preferences/proc/_load_height(S)
	var/preview_height
	preview_height = S["body_height"]
	if (preview_height)
		preview_height = new preview_height()

/datum/preferences/proc/_load_combat_music(S)
	var/combat_music_type
	combat_music_type = S["combat_music"]
	if (GLOB.cmode_tracks_by_type[combat_music_type])
		combat_music = GLOB.cmode_tracks_by_type[combat_music_type]
	else
		combat_music = GLOB.cmode_tracks_by_type[default_cmusic_type]

/datum/preferences/proc/_load_barks(S)
	bark_id = S["bark_id"]
	bark_speed = S["bark_speed"]
	bark_pitch = S["bark_pitch"]
	bark_variance = S["bark_variance"]
	bark_volume = S["bark_volume"]
	hear_barks = S["hear_barks"]

	if(!(bark_id in GLOB.bark_list))
		bark_id = pick(GLOB.bark_random_list)
	var/datum/bark/B = GLOB.bark_list[bark_id]
	bark_speed = round(clamp(bark_speed, initial(B.minspeed), initial(B.maxspeed)), 1)
	bark_pitch = clamp(bark_pitch, initial(B.minpitch), initial(B.maxpitch))
	bark_variance = clamp(bark_variance, initial(B.minvariance), initial(B.maxvariance))
	if(isnull(bark_volume))
		bark_volume = 70
	bark_volume = round(clamp(bark_volume, 10, 70), 1)

/datum/preferences/proc/_load_appearence(S)
	real_name = S["real_name"]
	gender = S["gender"]
	domhand = S["domhand"]
//	S["alignment"]			>> alignment
	age = S["age"]
	hair_color = S["hair_color"]
	facial_hair_color = S["facial_hair_color"]
	eye_color = S["eye_color"]
	gender_choice = S["gender_choice"]
	random_match = S["random_match"]
	random_match_on = S["random_match_on"]
	take_house_name = S["take_house_name"]
	species_filter = S["species_filter"]
	species_blacklist = S["species_blacklist"]
	family_links = S["family_links"]
	family_ad = S["family_ad"]
	extra_language = S["extra_language"]
	origin = S["origin"]
	selected_title = S["selected_title"]
	voice_color = S["voice_color"]
	voice_pitch = S["voice_pitch"]
	if (!voice_pitch)
		voice_pitch = 1
	skin_tone = S["skin_tone"]
	mutant_skin = S["mutant_skin"]
	hairstyle = S["hairstyle_name"]
	facial_hairstyle = S["facial_style_name"]
	accessory = S["accessory"]
	detail = S["detail"]
	backpack = S["backpack"]
	jumpsuit_style = S["jumpsuit_style"]
	uplink_spawn_loc = S["uplink_loc"]
	randomise = S["randomise"]
	features["mcolor"] = S["feature_mcolor"]
	features["mcolor2"] = S["feature_mcolor2"]
	features["mcolor3"] = S["feature_mcolor3"]
	features["ethcolor"] = S["feature_ethcolor"]
	pronouns = S["pronouns"]
	voice_type = S["voice_type"]
	voice_pack = S["voice_pack"]
	nickname = S["nickname"]
	highlight_color = S["highlight_color"]
	taur_type = S["taur_type"]
	features["standard_penis"] = S["standard_penis"]
	features["standard_testicles"] = S["standard_testicles"]
	taur_color = S["taur_color"]
	taur_markings = S["taur_markings"]
	taur_tertiary = S["taur_tertiary"]


/datum/preferences/proc/load_character(slot)
	begin_gallery_load()
	spawn_at_estate = FALSE // Do not carry this preference into an old or empty slot.
	if(!path)
		return FALSE
	if(!fexists(path))
		return FALSE
	var/datum/json_savefile/savefile = get_savefile()
	if(savefile.broken)
		return FALSE
	if(!slot)
		slot = default_slot
	slot = sanitize_integer(slot, 1, max_save_slots, initial(default_slot))
	if(slot != default_slot)
		default_slot = slot
		savefile.set_root(list("default_slot" = slot))
		savefile.save()

	var/list/S = savefile.get_character(slot)
	var/needs_update = savefile_needs_update(S)
	if(needs_update == -2)		//fatal, can't load any data
		return FALSE

	//Species
	_load_species(S)

	_load_virtue(S)
	_load_quirks(S)
	_load_flaw(S)

	be_special = S["be_special"]
	be_special = SANITIZE_LIST(be_special)

	_load_culinary_preferences(S)

	var/list/loaded_pref_brands
	loaded_pref_brands = S["pref_brands"]
	pref_brands = sanitize_pref_brands(loaded_pref_brands)

	// LETHALSTONE edit: jank-ass load our statpack choice
	_load_statpack(S)

	_load_loadout(S)
	_load_loadout2(S)
	_load_loadout3(S)
	_load_loadout4(S)
	_load_loadout5(S)
	_load_loadout6(S)
	_load_loadout7(S)
	_load_loadout8(S)
	_load_loadout9(S)
	_load_loadout10(S)
	_load_loadout_colours(S)
	_load_loadout_presets(S)

	_load_combat_music(S)
	_load_barks(S)

	// These are stored under the "feature_*" keys (see save_character + _load_appearence).
	if(!S["feature_mcolor"] || S["feature_mcolor"] == "#000")
		S["feature_mcolor"] = "#FFF"
	if(!S["feature_mcolor2"] || S["feature_mcolor2"] == "#000")
		S["feature_mcolor2"] = "#FFF"
	if(!S["feature_mcolor3"] || S["feature_mcolor3"] == "#000")
		S["feature_mcolor3"] = "#FFF"

	if(!S["feature_ethcolor"] || S["feature_ethcolor"] == "#000")
		S["feature_ethcolor"] = "9c3030"

	//Character
	_load_appearence(S)
	spawn_at_estate = (S["spawn_at_estate"] == TRUE)
	_load_height(S)

	// External pref datums have their save/load moved to local procs, to avoid constant reference access

	if(istype(familiar_prefs))
		if(!familiar_prefs.load_familiar_prefs(S))
			to_chat(parent, span_warning("Couldn't load familiar prefs!"))
	else
		to_chat(parent, span_warning("Couldn't load familiar prefs!"))

	var/gnoll_gallery_loaded = FALSE
	if(istype(gnoll_prefs))
		if(!gnoll_prefs.load_gnoll_prefs(S))
			to_chat(parent, span_warning("Couldn't load gnoll prefs!"))
		else
			gnoll_gallery_loaded = TRUE
	else
		to_chat(parent, span_warning("Couldn't load gnoll prefs!"))

	var/patron_typepath
	patron_typepath = S["selected_patron"]
	if(patron_typepath)
		selected_patron = GLOB.patronlist[patron_typepath]
		if(!selected_patron) //failsafe
			selected_patron = GLOB.patronlist[default_patron]
		if(selected_patron.disabled_patron) //double failsafe
			selected_patron = GLOB.patronlist[default_patron]
	else
		// No patron saved, set default
		selected_patron = GLOB.patronlist[default_patron]

	//Custom names
	for(var/custom_name_id in GLOB.preferences_custom_names)
		var/savefile_slot_name = custom_name_id + "_name" //TODO remove this
		custom_names[custom_name_id] = S[savefile_slot_name]

	preferred_ai_core_display = S["preferred_ai_core_display"]
	prefered_security_department = S["prefered_security_department"]

	//Jobs
	joblessrole = S["joblessrole"]
	//Load prefs
	job_preferences = S["job_preferences"]

	//Quirks
	all_quirks = S["all_quirks"]

	dnr_pref = S["dnr"]

	update_mutant_colors = S["update_mutant_colors"]
	update_mutant_colors = sanitize_integer(update_mutant_colors, FALSE, TRUE, initial(update_mutant_colors))

	load_gallery_images(S, src, "")
	headshot_frame_chat = S["headshot_frame_chat"]
	headshot_frame_chat = sanitize_integer(headshot_frame_chat, FALSE, TRUE, FALSE)

	flavortext = S["flavortext"]
	ooc_notes = S["ooc_notes"]
	ooc_extra = S["ooc_extra"]
	rumour = S["rumour"]
	noble_gossip = S["noble_gossip"]
	song_artist = S["song_artist"]
	song_title = S["song_title"]
	nsfwflavortext = S["nsfwflavortext"]
	erpprefs = S["erpprefs"]

	char_accent = S["char_accent"]
	if (!char_accent)
		char_accent = "No accent"
	char_mannerism = S["char_mannerism"]
	if (!char_mannerism)
		char_mannerism = "No mannerism"

	pronouns = S["pronouns"]
	voice_type = S["voice_type"]
	voice_pack = S["voice_pack"]
	features["body_size"] = S["body_size"]
	if (!features["body_size"])
		features["body_size"] = BODY_SIZE_NORMAL
	//try to fix any outdated data if necessary
	if(needs_update >= 0)
		update_character(needs_update, S)		//needs_update == savefile_version if we need an update (positive integer)

	//Sanitize

	real_name = reject_bad_name(real_name)
	gender = sanitize_gender(gender)
	if(!real_name)
		real_name = random_unique_name(gender)

	for(var/custom_name_id in GLOB.preferences_custom_names)
		var/namedata = GLOB.preferences_custom_names[custom_name_id]
		custom_names[custom_name_id] = reject_bad_name(custom_names[custom_name_id],namedata["allow_numbers"])
		if(!custom_names[custom_name_id])
			custom_names[custom_name_id] = get_default_name(custom_name_id)

	if(!features["mcolor"] || features["mcolor"] == "#000")
		features["mcolor"] = pick("FFFFFF","7F7F7F", "7FFF7F", "7F7FFF", "FF7F7F", "7FFFFF", "FF7FFF", "FFFF7F")
	if(!features["mcolor2"] || features["mcolor2"] == "#000")
		features["mcolor2"] = pick("FFFFFF","7F7F7F", "7FFF7F", "7F7FFF", "FF7F7F", "7FFFFF", "FF7FFF", "FFFF7F")
	if(!features["mcolor3"] || features["mcolor3"] == "#000")
		features["mcolor3"] = pick("FFFFFF","7F7F7F", "7FFF7F", "7F7FFF", "FF7F7F", "7FFFFF", "FF7FFF", "FFFF7F")

	if(!features["ethcolor"] || features["ethcolor"] == "#000")
		features["ethcolor"] = GLOB.color_list_ethereal[pick(GLOB.color_list_ethereal)]

	randomise = SANITIZE_LIST(randomise)

	age				= sanitize_inlist(age, pref_species.possible_ages)
	eye_color		= sanitize_hexcolor(eye_color, 3, 0)
	gender_choice 	= gender_choice
	random_match 	= SANITIZE_LIST(random_match)
	if(isnull(species_blacklist))
		species_blacklist = TRUE
	species_filter 	= SANITIZE_LIST(species_filter)
	family_links = SANITIZE_LIST(family_links)
	for(var/link in family_links.Copy())
		if(!islist(link) || length(link) < 5)
			family_links -= list(link)
	if(!islist(family_ad))
		family_ad = null
	extra_language  = string_to_typepath(extra_language) || "None"
	selected_title  = selected_title
	voice_color		= voice_color
	voice_pitch		= voice_pitch
	skin_tone		= skin_tone
	backpack		= sanitize_inlist(backpack, GLOB.backpacklist, initial(backpack))
	jumpsuit_style	= sanitize_inlist(jumpsuit_style, GLOB.jumpsuitlist, initial(jumpsuit_style))
	uplink_spawn_loc = sanitize_inlist(uplink_spawn_loc, GLOB.uplink_spawn_loc_list, initial(uplink_spawn_loc))
	pronouns = sanitize_text(pronouns, THEY_THEM)
	voice_type = sanitize_text(voice_type, VOICE_TYPE_MASC)
	features["mcolor"]	= sanitize_hexcolor(features["mcolor"], 6, 0)
	features["mcolor2"]	= sanitize_hexcolor(features["mcolor2"], 6, 0)
	features["mcolor3"]	= sanitize_hexcolor(features["mcolor3"], 6, 0)
	features["ethcolor"]	= copytext(features["ethcolor"],1,7)
	features["feature_lizard_legs"]	= sanitize_inlist(features["legs"], GLOB.legs_list, "Normal Legs")
	var/list/valid_taur_types = pref_species.get_taur_list()
	if(!(taur_type in valid_taur_types))
		taur_type = null
	taur_color = sanitize_hexcolor(taur_color, 6, 0)
	taur_markings = sanitize_hexcolor(taur_markings, 6, 0)
	taur_tertiary = sanitize_hexcolor(taur_tertiary, 6, 0)
	features["standard_penis"] = sanitize_integer(features["standard_penis"], FALSE, TRUE, FALSE)
	features["standard_testicles"] = sanitize_integer(features["standard_testicles"], FALSE, TRUE, FALSE)

	body_markings = S["body_markings"]
	body_markings = SANITIZE_LIST(body_markings)
	validate_body_markings()

	descriptor_entries = S["descriptor_entries"]
	descriptor_entries = SANITIZE_LIST(descriptor_entries)
	custom_descriptors = S["custom_descriptors"]
	custom_descriptors = SANITIZE_LIST(custom_descriptors)
	validate_descriptors()

	var/list/valid_skin_tones = pref_species.get_skin_list()
	var/list/valid_skin_colors = list()
	for(var/skin_tone in pref_species.get_skin_list())
		valid_skin_colors += valid_skin_tones[skin_tone]
	skin_tone = sanitize_inlist(skin_tone, valid_skin_colors, valid_skin_colors[1])
	mutant_skin = pref_species.mutant_skin_option && sanitize_integer(mutant_skin, FALSE, TRUE, FALSE)

	joblessrole	= sanitize_integer(joblessrole, 1, 3, initial(joblessrole))
	//Validate job prefs
	for(var/j in job_preferences)
		if(job_preferences[j] != JP_LOW && job_preferences[j] != JP_MEDIUM && job_preferences[j] != JP_HIGH)
			job_preferences -= j

	all_quirks = SANITIZE_LIST(all_quirks)

	customizer_entries = S["customizer_entries"]

	var/save_version = savefile_needs_update(S)
	if(save_version > 0 && save_version < 38)
	// Here's the plan, we save the old type and the old color, then re-apply them after validation. Should be seamless
		var/old_accessory_type
		var/old_selected_color
		testing("Save version < 37, updating wings.")
		var/list/wing_types = subtypesof(/datum/sprite_accessory/wings)
		for(var/datum/customizer_entry/old_entry as anything in customizer_entries)
			if(!(old_entry.accessory_type in wing_types))
				continue
			old_accessory_type = old_entry.accessory_type
			old_selected_color = old_entry.accessory_colors
			validate_customizer_entries() // Here we do validation which rebuilds the customizers
			var/datum/customizer_entry/organ/wings/new_wing_entry = locate(/datum/customizer_entry/organ/wings) in customizer_entries
			if(!istype(new_wing_entry))
				continue
			new_wing_entry.wings_color = old_selected_color
			new_wing_entry.accessory_type = old_accessory_type

	validate_customizer_entries()

	finish_gallery_load(gnoll_gallery_loaded)
	return TRUE

/datum/preferences/proc/save_family_data()
	if(!path || !fexists(path))
		return FALSE
	var/datum/json_savefile/savefile = get_savefile()
	if(savefile.broken)
		return FALSE
	savefile.set_root(list("family_blocks" = family_blocks))
	if(!savefile.has_character(default_slot))
		savefile.save()
		return FALSE
	var/list/S = savefile.get_character(default_slot)
	S["family_links"] = family_links
	S["family_ad"] = family_ad
	savefile.set_character(default_slot, S)
	return savefile.save()

/datum/preferences/proc/save_character()
	if(!path)
		return FALSE
	var/datum/json_savefile/savefile = get_savefile()
	if(savefile.broken)
		return FALSE
	var/slot = sanitize_integer(default_slot, 1, max_save_slots, initial(default_slot))
	default_slot = slot
	var/list/S = savefile.get_character(slot)

	S["version"] = SAVEFILE_VERSION_MAX	//load_character will sanitize any bad data, so assume up-to-date.

	//Character
	S["real_name"] = real_name
	S["spawn_at_estate"] = spawn_at_estate
	S["gender"] = gender
	S["domhand"] = domhand
//	S["alignment"] = alignment
	S["age"] = age
	S["hair_color"] = hair_color
	S["facial_hair_color"] = facial_hair_color
	S["eye_color"] = eye_color
	S["extra_language"] = extra_language
	S["origin"] = origin
	S["selected_title"] = selected_title
	S["voice_color"] = voice_color
	S["voice_pitch"] = voice_pitch
	S["skin_tone"] = skin_tone
	S["mutant_skin"] = mutant_skin
	S["hairstyle_name"] = hairstyle
	S["facial_style_name"] = facial_hairstyle
	S["accessory"] = accessory
	S["detail"] = detail
	S["backpack"] = backpack
	S["jumpsuit_style"] = jumpsuit_style
	S["uplink_loc"] = uplink_spawn_loc
	S["randomise"] = randomise
	S["species"] = pref_species?.name
	S["charflaw"] = preferences_typepath_or_null(charflaw)
	S["be_special"] = be_special
	S["gender_choice"] = gender_choice
	S["random_match"] = random_match
	S["random_match_on"] = random_match_on
	S["take_house_name"] = take_house_name
	S["species_filter"] = species_filter
	S["species_blacklist"] = species_blacklist
	S["family_links"] = family_links
	S["family_ad"] = family_ad
	// Save new vice system
	S["vice1"] = preferences_typepath_or_null(vice1)
	S["vice2"] = preferences_typepath_or_null(vice2)
	S["vice3"] = preferences_typepath_or_null(vice3)
	S["vice4"] = preferences_typepath_or_null(vice4)
	S["vice5"] = preferences_typepath_or_null(vice5)
	S["vice6"] = preferences_typepath_or_null(vice6)
	S["vice_configs"] = get_vice_configs()
	S["feature_mcolor"] = features["mcolor"]
	S["feature_mcolor2"] = features["mcolor2"]
	S["feature_mcolor3"] = features["mcolor3"]
	S["feature_ethcolor"] = features["ethcolor"]
	S["nickname"] = nickname
	S["highlight_color"] = highlight_color
	S["taur_type"] = taur_type
	S["standard_penis"] = features["standard_penis"]
	S["standard_testicles"] = features["standard_testicles"]
	S["taur_color"] = taur_color
	S["taur_markings"] = taur_markings
	S["taur_tertiary"] = taur_tertiary
	S["culinary_preferences"] = culinary_preferences
	S["pref_brands"] = pref_brands

	//Custom names
	for(var/custom_name_id in GLOB.preferences_custom_names)
		var/savefile_slot_name = custom_name_id + "_name" //TODO remove this
		S[savefile_slot_name] = custom_names[custom_name_id]

	S["preferred_ai_core_display"] = preferred_ai_core_display
	S["prefered_security_department"] = prefered_security_department

	//Jobs
	S["joblessrole"] = joblessrole
	//Write prefs
	S["job_preferences"] = job_preferences

	//Quirks
	S["all_quirks"] = all_quirks

	//Patron
	S["selected_patron"] = preferences_typepath_or_null(selected_patron)

	// Organs
	S["customizer_entries"] = customizer_entries
	S["body_markings"] = body_markings
	S["descriptor_entries"] = descriptor_entries
	S["custom_descriptors"] = custom_descriptors

	//Barks
	S["bark_id"] = bark_id
	S["bark_speed"] = bark_speed
	S["bark_pitch"] = bark_pitch
	S["bark_variance"] = bark_variance
	S["bark_volume"] = bark_volume
	S["hear_barks"] = hear_barks

	S["dnr"] = dnr_pref
	S["update_mutant_colors"] = update_mutant_colors
	save_gallery_images(S, src, "")
	S["headshot_frame_chat"] = headshot_frame_chat
	S["flavortext"] = html_decode(flavortext)
	S["ooc_notes"] = html_decode(ooc_notes)
	S["ooc_extra"] = ooc_extra
	S["rumour"] = html_decode(rumour)
	S["noble_gossip"] = html_decode(noble_gossip)
	S["song_artist"] = song_artist
	S["song_title"] = song_title
	S["char_accent"] = char_accent
	S["char_mannerism"] = char_mannerism
	S["voice_type"] = voice_type
	S["voice_pack"] = voice_pack
	S["pronouns"] = pronouns
	S["statpack"] = preferences_typepath_or_null(statpack)
	// Save virtues with explicit null-safety
	var/virtue_typepath = preferences_typepath_or_null(virtue)
	if(!virtue_typepath)
		virtue_typepath = /datum/virtue/none
	S["virtue"] = virtue_typepath
	var/virtue2_typepath = preferences_typepath_or_null(virtuetwo)
	if(!virtue2_typepath)
		virtue2_typepath = /datum/virtue/none
	S["virtuetwo"] = virtue2_typepath
	S["virtue_configs"] = get_virtue_configs()
	S["quirks"] = get_quirk_typepaths()
	S["quirk_configs"] = get_quirk_configs()
	S["race_bonus"] = race_bonus
	S["combat_music"] = preferences_typepath_or_null(combat_music)
	S["body_size"] = features["body_size"]
	S["nsfwflavortext"] = html_decode(nsfwflavortext)
	S["erpprefs"] = html_decode(erpprefs)
	S["loadout"] = preferences_typepath_or_null(loadout)
	S["loadout2"] = preferences_typepath_or_null(loadout2)
	S["loadout3"] = preferences_typepath_or_null(loadout3)
	S["loadout4"] = preferences_typepath_or_null(loadout4)
	S["loadout5"] = preferences_typepath_or_null(loadout5)
	S["loadout6"] = preferences_typepath_or_null(loadout6)
	S["loadout7"] = preferences_typepath_or_null(loadout7)
	S["loadout8"] = preferences_typepath_or_null(loadout8)
	S["loadout9"] = preferences_typepath_or_null(loadout9)
	S["loadout10"] = preferences_typepath_or_null(loadout10)

	_save_loadout_presets(S)


	S["loadout_1_hex"] = loadout_1_hex
	S["loadout_2_hex"] = loadout_2_hex
	S["loadout_3_hex"] = loadout_3_hex
	S["loadout_4_hex"] = loadout_4_hex
	S["loadout_5_hex"] = loadout_5_hex
	S["loadout_6_hex"] = loadout_6_hex
	S["loadout_7_hex"] = loadout_7_hex
	S["loadout_8_hex"] = loadout_8_hex
	S["loadout_9_hex"] = loadout_9_hex
	S["loadout_10_hex"] = loadout_10_hex
	// Save custom names
	S["loadout_1_name"] = loadout_1_name
	S["loadout_2_name"] = loadout_2_name
	S["loadout_3_name"] = loadout_3_name
	S["loadout_4_name"] = loadout_4_name
	S["loadout_5_name"] = loadout_5_name
	S["loadout_6_name"] = loadout_6_name
	S["loadout_7_name"] = loadout_7_name
	S["loadout_8_name"] = loadout_8_name
	S["loadout_9_name"] = loadout_9_name
	S["loadout_10_name"] = loadout_10_name
	// Save custom descriptions
	S["loadout_1_desc"] = loadout_1_desc
	S["loadout_2_desc"] = loadout_2_desc
	S["loadout_3_desc"] = loadout_3_desc
	S["loadout_4_desc"] = loadout_4_desc
	S["loadout_5_desc"] = loadout_5_desc
	S["loadout_6_desc"] = loadout_6_desc
	S["loadout_7_desc"] = loadout_7_desc
	S["loadout_8_desc"] = loadout_8_desc
	S["loadout_9_desc"] = loadout_9_desc
	S["loadout_10_desc"] = loadout_10_desc

	// External pref datums have their save/load moved to local procs, to avoid constant reference access

	var/external_prefs_saved = TRUE
	saved_character_gallery = character_gallery_state()
	if(istype(familiar_prefs))
		if(!familiar_prefs.save_familiar_prefs(S))
			external_prefs_saved = FALSE
			to_chat(parent, span_warning("Couldn't save familiar prefs!"))
	else
		external_prefs_saved = FALSE
		to_chat(parent, span_warning("Couldn't save familiar prefs!"))

	if(istype(gnoll_prefs))
		if(!gnoll_prefs.save_gnoll_prefs(S))
			external_prefs_saved = FALSE
			to_chat(parent, span_warning("Couldn't save gnoll prefs!"))
		else
			saved_gnoll_gallery = gnoll_gallery_state()
	else
		external_prefs_saved = FALSE
		to_chat(parent, span_warning("Couldn't save gnoll prefs!"))

	// save_gallery_images() runs sync_gallery_alternates(), which can drop stale sources, so gallery_fingerprints taken
	// before this save no longer match the values. Dropping them here stops the window showing unsaved changes right
	// after a save, even though saved_character_gallery and saved_gnoll_gallery were just set
	gallery_changed()
	log_headshot_framing("saved")
	savefile.set_character(slot, S)
	if(!savefile.save())
		return FALSE
	return external_prefs_saved


#undef SAVEFILE_VERSION_MAX
#undef SAVEFILE_VERSION_MIN

/datum/preferences/proc/load_emote_favourites(list/preferences_file)
	var/list/saved
	saved = preferences_file["emote_favourites"]
	emote_favourites = list()
	if(!islist(saved))
		return
	for(var/name in saved)
		if(istext(name) && length_char(name) && length_char(name) <= MAX_NAME_LEN)
			emote_favourites |= name
			if(length(emote_favourites) >= 200)
				break

/datum/preferences/proc/save_emote_favourites(list/preferences_file)
	preferences_file["emote_favourites"] = emote_favourites
