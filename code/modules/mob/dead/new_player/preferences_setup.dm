
	//The mob should have a gender you want before running this proc. Will run fine without H
/datum/preferences/proc/random_character(gender_override, antag_override = FALSE, ft_reset = TRUE)
	if(!pref_species)
		random_species()
	var/gender = gender_override || pick(MALE, FEMALE)
	write_preference(/datum/preference/choiced/body_type, gender)
	write_preference(/datum/preference/text/name/character, pref_species.random_name(gender, 1))
	write_preference(/datum/preference/choiced/by_species/age, AGE_ADULT)
	var/list/skins = pref_species.get_skin_list()
	write_preference(/datum/preference/choiced/by_species/skin_tone, skins[pick(skins)])
	eye_color = random_eye_color()
	if(ft_reset)
		slot_randomized = TRUE
		reset_gallery_links()
		flavortext = null
		nsfwflavortext = null
		ooc_extra_img = null
		ooc_extra_img_link = null
		ooc_extra_img_size = OOC_EXTRA_SIZE_MAX
		nsfw_ooc_extra_img = null
		nsfw_ooc_extra_img_link = null
		nsfw_ooc_extra_img_size = OOC_EXTRA_SIZE_MAX
		erpprefs = null
		ooc_notes = null
		ooc_extra = null
		song_title = null
		song_artist = null
		headshot_link = null
		reset_gallery_frame(src)
		headshot_frame_chat = FALSE
		image_backdrop = GALLERY_BACKDROP_TAVERN
		img_gallery = null
		nsfw_img_gallery = null
	features = pref_species.get_random_features()
	write_preference(/datum/preference/color/bare/body/mutant/first, features["mcolor"])
	write_preference(/datum/preference/color/bare/body/mutant/second, features["mcolor2"])
	write_preference(/datum/preference/color/bare/body/mutant/third, features["mcolor3"])
	write_preference(/datum/preference/numeric/clamped/body_size, features["body_size"])
	body_markings = pref_species.get_random_body_markings(features)
	accessory = "Nothing"
	set_bark_id(pick(GLOB.bark_random_list))
	write_preference(/datum/preference/numeric/clamped/bark/pitch, BARK_PITCH_RAND(gender))
	write_preference(/datum/preference/numeric/clamped/bark/variance, BARK_VARIANCE_RAND)
	reset_all_customizer_accessory_colors()
	randomize_all_customizer_accessories()
	refresh_character_gallery()

/datum/preferences/proc/random_species()
	var/random_species_type = GLOB.species_list[pick(get_selectable_species())]
	set_new_race(new random_species_type)

/datum/preferences/proc/update_preview_icon(jobOnly = FALSE)
	set waitfor = 0
	if(!parent)
		return
	if(parent.is_new_player())
		return
//	last_preview_update = world.time
	// Set up the dummy for its photoshoot
	var/datum/job/previewJob
	var/highest_pref = 0
	for(var/job in job_preferences)
		if(job_preferences[job] > highest_pref)
			previewJob = SSjob.GetJob(job)
			highest_pref = job_preferences[job]
	var/mob/living/carbon/human/dummy/mannequin = generate_or_wait_for_human_dummy(DUMMY_HUMAN_SLOT_PREFERENCES)
	copy_to(mannequin, FALSE, TRUE, TRUE)
	if(mannequin.resting)
		mannequin.set_resting(FALSE)

	if(jobOnly)
		mannequin.job = previewJob.title
		previewJob.equip(mannequin, TRUE, preference_source = parent)

	if(preview_subclass && !jobOnly)
		testing("previewjob")
		mannequin.job = previewJob.title
		mannequin.patron = GLOB.patronlist[read_preference(/datum/preference/patron)]
		preview_subclass.equipme(mannequin, dummy = TRUE)

	mannequin.regenerate_clothes()
	apply_preview_erect_state_to_mannequin(mannequin)
	mannequin.rebuild_obscured_flags()
	mannequin.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
	mannequin.process_pending_icon_updates()
	var/mutable_appearance/preview = new(mannequin)
	parent?.show_character_previews(preview)
	if(window_preview_shown)
		show_window_preview(preview)
	unset_busy_human_dummy(DUMMY_HUMAN_SLOT_PREFERENCES)

/datum/preferences/proc/apply_preview_erect_state_to_mannequin(mob/living/carbon/human/mannequin)
	if(!mannequin)
		return
	var/obj/item/organ/penis/preview_penis = mannequin.getorganslot(ORGAN_SLOT_PENIS)
	if(preview_penis)
		preview_penis.erect_state = preview_erect_state

/datum/preferences/proc/spec_check(mob/user)
	if(!istype(pref_species))
		return FALSE
	if(!(pref_species.name in get_selectable_species()))
		return FALSE
	if(!pref_species.check_roundstart_eligible())
		return FALSE
	if(user && (pref_species.patreon_req > user.patreonlevel()))
		return FALSE
	return TRUE

/mob/proc/patreonlevel()
	if(client)
		return client.patreonlevel()
