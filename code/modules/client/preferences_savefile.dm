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
		write_preference(/datum/preference/keybinds, hotkeys ? GLOB.hotkey_keybinding_list_by_key : GLOB.classic_keybinding_list_by_key)
		to_chat(parent, span_danger("Empty keybindings, setting default to [hotkeys ? "Hotkey" : "Classic"] mode"))
	if(current_version < 31) // RAISE THIS TO SAVEFILE_VERSION_MAX (and make sure to add +1 to the version) EVERY TIME YOU ADD SERVER-CHANGING KEYBINDS LIKE CHANGING HOW SAY WORKS!!
		force_reset_keybindings_direct(TRUE)
		addtimer(CALLBACK(src, PROC_REF(force_reset_keybindings)), 30)
	if(current_version < 35)
		patreon_say_color = "ff7a05"
		patreon_say_color_enabled = FALSE
	var/list/keybinds = read_preference(/datum/preference/keybinds)
	if(current_version < 39 && keybinds["ShiftG"])
		keybinds = keybinds.Copy()
		keybinds["ShiftG"] = list("toggle_arc_mode")
		write_preference(/datum/preference/keybinds, keybinds)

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
	flush_preferences()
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
	lastchangelog = S["lastchangelog"]
	UI_style = S["UI_style"]
	hotkeys = S["hotkeys"]
	buttons_locked = S["buttons_locked"]
	triumphs = S["triumphs"]
	migrate_legacy_preferences(S, savefile)
	load_preference_entries(S, PREFERENCE_PLAYER)
	load_gallery_preview_layout(S)
	feint_hud = S["feint_hud"]
	hide_tongue_noise_warnings = S["hide_tongue_noise_warnings"]
	lastclass = S["lastclass"]
	runmode = S["runmode"]


	default_slot = S["default_slot"]
	family_blocks = S["family_blocks"]
	family_blocks = SANITIZE_LIST(family_blocks)
	chat_toggles = S["chat_toggles"]
	toggles = S["toggles"]
	floating_text_toggles = S["floating_text_toggles"]
	admin_ghost_icon = (S["admin_ghost_icon"] && fexists(admin_ghost_icon_path(path))) ? icon(file(admin_ghost_icon_path(path))) : null
	admin_ghost_name = S["admin_ghost_name"]
	uses_glasses_colour = S["uses_glasses_colour"]
	load_emote_favourites(S)
	parallax = S["parallax"]
	menuoptions = S["menuoptions"]
	pda_style = S["pda_style"]
	pda_color = S["pda_color"]

	// Patreon-dependent settings
	patreon_say_color = S["patreon_say_color"]
	patreon_say_color_enabled = S["patreon_say_color_enabled"]

	//try to fix any outdated data if necessary
	if(needs_update >= 0)
		update_preferences(needs_update, S)		//needs_update = savefile_version if we need an update (positive integer)

	//Sanitize
	lastchangelog	= sanitize_text(lastchangelog, initial(lastchangelog))
	UI_style		= sanitize_inlist(UI_style, GLOB.available_ui_styles, GLOB.available_ui_styles[1])
	hotkeys			= sanitize_integer(hotkeys, 0, 1, initial(hotkeys))
	buttons_locked	= sanitize_integer(buttons_locked, 0, 1, initial(buttons_locked))
	default_slot	= sanitize_integer(default_slot, 1, max_save_slots, initial(default_slot))
	toggles			= sanitize_integer(toggles, 0, INFINITY, initial(toggles))
	floating_text_toggles = sanitize_integer(floating_text_toggles, 0, INFINITY, initial(floating_text_toggles))
	chat_toggles = sanitize_integer(chat_toggles, 0, INFINITY, initial(chat_toggles))
	parallax		= sanitize_integer(parallax, PARALLAX_INSANE, PARALLAX_DISABLE, null)
	if(admin_ghost_icon && !isicon(admin_ghost_icon))
		admin_ghost_icon = null
	if(admin_ghost_name && !istext(admin_ghost_name))
		admin_ghost_name = null
	menuoptions		= SANITIZE_LIST(menuoptions)
	pda_style		= sanitize_inlist(pda_style, GLOB.pda_styles, initial(pda_style))
	pda_color		= sanitize_hexcolor(pda_color, 6, 1, initial(pda_color))

	//ROGUETOWN
	parallax = PARALLAX_INSANE

	return TRUE

/client/verb/export_savefile()
	set name = "Export Preferences"
	set desc = "Export your preferences to a file."
	set category = "OOC"
	if(!prefs.path)
		return

	if(alert("Are you sure you want to export your preferences? This will create a file on your computer that contains your preferences.", "Export Preferences", "Yes", "No") == "No")
		return

	prefs.flush_preferences()
	if(!fexists(prefs.path))
		to_chat(src, span_warning("No savefile, what?!"))
		return

	var/file_name = "[ckey].json"
	var/exportable_file = file(prefs.path)

	DIRECT_OUTPUT(src, ftp(exportable_file, file_name))

/// Queues a write of the player preferences, see flush_preferences(). Use save_preferences_now() where the file must be current at once
/datum/preferences/proc/save_preferences()
	queue_save(PREFERENCE_PLAYER)

/// Writes the player preferences to disk at once. Returns whether the file was written
/datum/preferences/proc/save_preferences_now()
	pending_saves -= PREFERENCE_PLAYER
	if(!path)
		return FALSE
	var/datum/json_savefile/savefile = get_savefile()
	if(savefile.broken)
		return FALSE
	var/list/S = savefile.get_root()

	parallax = PARALLAX_INSANE

	S["version"] = SAVEFILE_VERSION_MAX		//updates (or failing that the sanity checks) will ensure data is not invalid at load. Assume up-to-date

	//general preferences
	S["triumphs"] = triumphs
	S["feint_hud"] = feint_hud
	S["hide_tongue_noise_warnings"] = hide_tongue_noise_warnings
	S["lastclass"] = lastclass
	S["lastchangelog"] = lastchangelog
	S["UI_style"] = UI_style
	S["hotkeys"] = hotkeys
	S["buttons_locked"] = buttons_locked
	S["default_slot"] = default_slot
	S["family_blocks"] = family_blocks
	S["toggles"] = toggles
	S["chat_toggles"] = chat_toggles
	S["floating_text_toggles"] = floating_text_toggles
	S["admin_ghost_icon"] = save_admin_ghost_icon(admin_ghost_icon, path)
	S["admin_ghost_name"] = admin_ghost_name
	S["uses_glasses_colour"] = uses_glasses_colour
	save_emote_favourites(S)
	S["parallax"] = parallax
	S["menuoptions"] = menuoptions
	S["pda_style"] = pda_style
	S["pda_color"] = pda_color
	S["runmode"] = runmode
	S["patreon_say_color"] = patreon_say_color
	S["patreon_say_color_enabled"] = patreon_say_color_enabled
	S["gallery_artwork_preview_layout"] = gallery_artwork_preview_layout
	save_preference_entries(S, PREFERENCE_PLAYER)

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

/// Reads the presets, each stored as JSON text
/datum/preferences/proc/load_trait_presets(list/save_data)
	for(var/i in 1 to PRESET_SLOTS)
		var/stored = save_data["loadout_preset_[i]"]
		var/list/preset = stored && safe_json_decode(stored)
		trait_presets[i] = length(preset) ? preset : null

/// Writes the presets, each as JSON text
/datum/preferences/proc/save_trait_presets(list/save_data)
	for(var/i in 1 to PRESET_SLOTS)
		save_data["loadout_preset_[i]"] = trait_presets[i] && json_encode(trait_presets[i])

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

/datum/preferences/proc/_load_appearence(S)
//	S["alignment"]			>> alignment
	hair_color = S["hair_color"]
	facial_hair_color = S["facial_hair_color"]
	eye_color = S["eye_color"]
	family_links = S["family_links"]
	family_ad = S["family_ad"]
	hairstyle = S["hairstyle_name"]
	facial_hairstyle = S["facial_style_name"]
	accessory = S["accessory"]
	detail = S["detail"]
	backpack = S["backpack"]
	jumpsuit_style = S["jumpsuit_style"]
	uplink_spawn_loc = S["uplink_loc"]
	randomise = S["randomise"]
	features["ethcolor"] = S["feature_ethcolor"]
	features["standard_penis"] = S["standard_penis"]
	features["standard_testicles"] = S["standard_testicles"]


/datum/preferences/proc/load_character(slot)
	flush_preferences()
	begin_gallery_load()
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

	load_traits(S)
	if(!length(vices))
		var/old_vice_type = S["charflaw"]
		vices += ispath(old_vice_type, /datum/charflaw) ? new old_vice_type : create_random_vice()
	load_trait_presets(S)

	be_special = S["be_special"]
	be_special = SANITIZE_LIST(be_special)


	var/list/loaded_pref_brands
	loaded_pref_brands = S["pref_brands"]
	pref_brands = sanitize_pref_brands(loaded_pref_brands)

	_load_combat_music(S)

	// These are stored under the "feature_*" keys (see save_character + _load_appearence).
	if(!S["feature_ethcolor"] || S["feature_ethcolor"] == "#000")
		S["feature_ethcolor"] = "9c3030"

	//Character
	_load_appearence(S)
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

	//try to fix any outdated data if necessary
	if(needs_update >= 0)
		update_character(needs_update, S)		//needs_update == savefile_version if we need an update (positive integer)

	load_preference_entries(S, PREFERENCE_CHARACTER)

	//Sanitize

	for(var/custom_name_id in GLOB.preferences_custom_names)
		var/namedata = GLOB.preferences_custom_names[custom_name_id]
		custom_names[custom_name_id] = reject_bad_name(custom_names[custom_name_id],namedata["allow_numbers"])
		if(!custom_names[custom_name_id])
			custom_names[custom_name_id] = get_default_name(custom_name_id)

	if(!features["ethcolor"] || features["ethcolor"] == "#000")
		features["ethcolor"] = GLOB.color_list_ethereal[pick(GLOB.color_list_ethereal)]

	randomise = SANITIZE_LIST(randomise)

	eye_color		= sanitize_hexcolor(eye_color, 3, 0)
	family_links = SANITIZE_LIST(family_links)
	for(var/link in family_links.Copy())
		if(!islist(link) || length(link) < 5)
			family_links -= list(link)
	if(!islist(family_ad))
		family_ad = null
	backpack		= sanitize_inlist(backpack, GLOB.backpacklist, initial(backpack))
	jumpsuit_style	= sanitize_inlist(jumpsuit_style, GLOB.jumpsuitlist, initial(jumpsuit_style))
	uplink_spawn_loc = sanitize_inlist(uplink_spawn_loc, GLOB.uplink_spawn_loc_list, initial(uplink_spawn_loc))
	features["ethcolor"]	= copytext(features["ethcolor"],1,7)
	features["feature_lizard_legs"]	= sanitize_inlist(features["legs"], GLOB.legs_list, "Normal Legs")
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

	validate_traits()
	validate_customizer_entries()

	finish_gallery_load(gnoll_gallery_loaded)
	character_unsaved = FALSE
	update_preference_windows()
	preferences_window?.update_static_data_for_all_viewers()
	queue_window_preview()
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

/// Writes only the presets to the current character slot, so they don't wait for Save or bring other changes along. They do wait if the slot was never saved
/datum/preferences/proc/save_trait_presets_now()
	var/datum/json_savefile/savefile = path && get_savefile()
	if(!savefile || savefile.broken || !savefile.has_character(default_slot))
		character_unsaved = TRUE
		to_chat(parent, span_warning("Your presets will be saved once you save this character."))
		return FALSE
	var/list/save_data = savefile.get_character(default_slot)
	save_trait_presets(save_data)
	savefile.set_character(default_slot, save_data)
	if(savefile.save())
		return TRUE
	to_chat(parent, span_warning("Couldn't save your presets!"))
	return FALSE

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
	save_preference_entries(S, PREFERENCE_CHARACTER)

	//Character
//	S["alignment"] = alignment
	S["hair_color"] = hair_color
	S["facial_hair_color"] = facial_hair_color
	S["eye_color"] = eye_color
	S["hairstyle_name"] = hairstyle
	S["facial_style_name"] = facial_hairstyle
	S["accessory"] = accessory
	S["detail"] = detail
	S["backpack"] = backpack
	S["jumpsuit_style"] = jumpsuit_style
	S["uplink_loc"] = uplink_spawn_loc
	S["randomise"] = randomise
	S["species"] = pref_species?.name
	S["be_special"] = be_special
	S["family_links"] = family_links
	S["family_ad"] = family_ad
	S["feature_ethcolor"] = features["ethcolor"]
	S["standard_penis"] = features["standard_penis"]
	S["standard_testicles"] = features["standard_testicles"]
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

	// Organs
	S["customizer_entries"] = customizer_entries
	S["body_markings"] = body_markings
	S["descriptor_entries"] = descriptor_entries
	S["custom_descriptors"] = custom_descriptors

	S["dnr"] = dnr_pref
	save_gallery_images(S, src, "")
	S["headshot_frame_chat"] = headshot_frame_chat
	S["flavortext"] = html_decode(flavortext)
	S["ooc_notes"] = html_decode(ooc_notes)
	S["ooc_extra"] = ooc_extra
	S["rumour"] = html_decode(rumour)
	S["noble_gossip"] = html_decode(noble_gossip)
	S["song_artist"] = song_artist
	S["song_title"] = song_title
	save_traits(S)
	save_trait_presets(S)
	S["combat_music"] = preferences_typepath_or_null(combat_music)
	S["nsfwflavortext"] = html_decode(nsfwflavortext)
	S["erpprefs"] = html_decode(erpprefs)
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
	character_unsaved = FALSE
	update_preference_windows()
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
