/datum/job/roguetown/gnoll
	title = "Gnoll"
	flag = GNOLL
	antag_job = TRUE
	faction = "Station"
	total_positions = 0
	spawn_positions = 0
	allowed_races = RACES_NO_CONSTRUCT
	tutorial = "You have proven yourself worthy to Graggar, and he's granted you his blessing most divine. Now you hunt for worthy opponents, seeking out those strong enough to make you bleed."
	outfit = null
	outfit_female = null
	display_order = JDO_GNOLL
	show_in_credits = TRUE
	min_pq = 30 //Same as wretches for now
	max_pq = null

	obsfuscated_job = TRUE

	advclass_cat_rolls = list(CTAG_GNOLL = 20)
	PQ_boost_divider = 10
	round_contrib_points = 2

	announce_latejoin = FALSE
	wanderer_examine = TRUE
	advjob_examine = TRUE
	always_show_on_latechoices = TRUE
	job_reopens_slots_on_death = FALSE
	same_job_respawn_delay = 1 MINUTES
	quirk_restrictions = list(/datum/quirk/noble) //Are you for real?
	job_subclasses = list(
		/datum/advclass/gnoll/berserker,
		/datum/advclass/gnoll/knight,
		/datum/advclass/gnoll/templar,
		/datum/advclass/gnoll/shaman,
	)

/datum/job/roguetown/gnoll/after_spawn(mob/living/L, mob/M, latejoin = TRUE)
	..()
	if(L)
		var/mob/living/carbon/human/H = L
		// Ensure gnolls are represented in the antagonist list.
		if(H.mind && !H.mind.has_antag_datum(/datum/antagonist/gnoll))
			var/datum/antagonist/new_antag = new /datum/antagonist/gnoll()
			H.mind.add_antag_datum(new_antag)
			add_verb(H, /mob/living/carbon/human/proc/gnoll_inspect_skin)
			add_verb(H, /mob/living/carbon/human/proc/gnoll_view_tracked_char)


/mob/living/carbon/human/proc/apply_gnoll_preferences(initial_setup = TRUE, keep_name = FALSE)
	if(!client?.prefs)
		return FALSE

	// Species swaps do not always clear extra body zones from prior forms.
	// Purge lamia/taur leftovers so gnolls only use gnoll body setup.
	ensure_not_taur()

	reset_gnoll_sprite_scale()

	// Gnoll role always belongs to Graggar, regardless of the source slot's faith.
	set_patron(/datum/patron/inhumen/graggar)

	if(initial_setup)
		// Gnolls should be a blank slate at spawn; strip inherited vice/virtue state from base character prefs.
		if(length(vices))
			for(var/datum/charflaw/vice as anything in vices)
				vice.on_removal(src)
		if(charflaw && !(charflaw in vices))
			charflaw.on_removal(src)
		vices = list()
		charflaw = null
		headshot_link = null

	// Gnolls should not inherit player-authored social metadata from their base slot.
	headshot_link = null
	flavortext = null
	ooc_notes = null
	rumour = null
	noble_gossip = null
	nsfwflavortext = null
	nsfw_ooc_extra_img = null
	nsfw_ooc_extra_img_link = null
	song_artist = null
	song_title = null
	erpprefs = null
	img_gallery = list()
	nsfw_img_gallery = list()
	ooc_extra = null
	ooc_extra_img = null
	ooc_extra_img_link = null

	if(status_traits)
		for(var/trait in status_traits.Copy())
			if(HAS_TRAIT_FROM(src, trait, TRAIT_VIRTUE))
				REMOVE_TRAIT(src, trait, TRAIT_VIRTUE)

	// Explicitly purge known lamia/mount carryover paths that can survive species swaps.
	REMOVE_TRAIT(src, TRAIT_PONYGIRL_RIDEABLE, BODY_ZONE_TAUR)
	REMOVE_TRAIT(src, TRAIT_PONYGIRL_RIDEABLE, TRAIT_VIRTUE)
	REMOVE_TRAIT(src, TRAIT_PONYGIRL_RIDEABLE, TRAIT_GENERIC)
	REMOVE_TRAIT(src, TRAIT_LAMIAN_TAIL, INNATE_TRAIT)
	REMOVE_TRAIT(src, TRAIT_LAMIAN_TAIL, TRAIT_VIRTUE)
	REMOVE_TRAIT(src, TRAIT_LAMIAN_TAIL, TRAIT_GENERIC)

	var/datum/preferences/prefs = client.prefs
	var/datum/gnoll_prefs/images = prefs.gnoll_prefs

	// We will be ignoring the slot's statpack in favor of what's set in our Gnoll Preferences.
	statpack = GLOB.statpacks[prefs.read_preference(/datum/preference/gnoll_statpack)]

	if(initial_setup)
		roll_stats()
	refresh_live_vocal_preferences()

	if(!keep_name)
		fully_replace_character_name(real_name, prefs.read_preference(/datum/preference/text/name/gnoll))
		pref_base_name = real_name

	pronouns = prefs.read_preference(/datum/preference/choiced/form_pronouns/gnoll)

	voice_color = prefs.read_preference(/datum/preference/color/bare/voice/gnoll)

	icon_state = prefs.read_preference(/datum/preference/choiced/gnoll_pelt)
	dna?.species?.custom_base_icon = icon_state

	var/wants_penis = prefs.read_preference(/datum/preference/toggle/gnoll_genitals/penis)
	var/wants_vagina = prefs.read_preference(/datum/preference/toggle/gnoll_genitals/vagina)
	var/wants_breasts = prefs.read_preference(/datum/preference/toggle/gnoll_genitals/breasts)

	var/obj/item/organ/penis/penis = getorganslot(ORGAN_SLOT_PENIS)
	if(wants_penis)
		// Gnolls always get a free massive pintle (TRAIT_MASSIVE_PINTLE is a gnoll species trait).
		// A carried-over pintle of any other kind is swapped out.
		if(penis && penis.type != /obj/item/organ/penis/knotted/big)
			penis.Remove(src)
			qdel(penis)
			penis = null
		if(!penis)
			penis = new /obj/item/organ/penis/knotted/big()
			penis.Insert(src, TRUE, FALSE)
		penis.set_massive(TRUE)
		var/obj/item/organ/testicles/testicles = getorganslot(ORGAN_SLOT_TESTICLES)
		if(!testicles)
			testicles = new()
			testicles.ball_size = MAX_TESTICLES_SIZE
			testicles.Insert(src, TRUE, FALSE)
	else if(penis)
		penis.Remove(src)
		qdel(penis)
		var/obj/item/organ/testicles/testicles = getorganslot(ORGAN_SLOT_TESTICLES)
		if(testicles)
			testicles.Remove(src)
			qdel(testicles)

	var/obj/item/organ/vagina/vagina = getorganslot(ORGAN_SLOT_VAGINA)
	if(wants_vagina)
		if(!vagina)
			vagina = new /obj/item/organ/vagina()
			vagina.accessory_type = /datum/sprite_accessory/vagina/furred
			vagina.Insert(src, TRUE, FALSE)
	else if(vagina)
		vagina.Remove(src)
		qdel(vagina)

	var/obj/item/organ/breasts/breasts = getorganslot(ORGAN_SLOT_BREASTS)
	if(wants_breasts)
		if(!breasts)
			breasts = new()
			breasts.Insert(src, TRUE, FALSE)
	else if(breasts)
		breasts.Remove(src)
		qdel(breasts)

	queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
	ambushable = FALSE
	clear_mob_descriptors()
	add_mob_descriptor(/datum/mob_descriptor/stature/gnoll)
	add_mob_descriptor(prefs.read_preference(/datum/preference/choiced/gnoll_descriptor/height))
	add_mob_descriptor(prefs.read_preference(/datum/preference/choiced/gnoll_descriptor/body))
	add_mob_descriptor(prefs.read_preference(/datum/preference/choiced/gnoll_descriptor/fur))
	add_mob_descriptor(prefs.read_preference(/datum/preference/choiced/gnoll_descriptor/voice))
	add_mob_descriptor(prefs.read_preference(/datum/preference/choiced/gnoll_descriptor/muzzle))
	add_mob_descriptor(prefs.read_preference(/datum/preference/choiced/gnoll_descriptor/expression))

	// Copy gnoll flavortext to gnoll mob
	headshot_link = images.headshot_link
	COPY_GALLERY_PRESENTATION(src, images)
	flavortext = prefs.read_preference(/datum/preference/text/profile/long/flavor_text/gnoll)
	ooc_notes = prefs.read_preference(/datum/preference/text/profile/long/ooc_notes/gnoll)
	rumour = prefs.read_preference(/datum/preference/text/profile/long/rumours/gnoll)
	noble_gossip = prefs.read_preference(/datum/preference/text/profile/long/noble_gossip/gnoll)
	nsfwflavortext = prefs.read_preference(/datum/preference/text/profile/long/nsfw_flavor_text/gnoll)
	nsfw_ooc_extra_img = images.nsfw_ooc_extra_img
	nsfw_ooc_extra_img_link = images.nsfw_ooc_extra_img_link
	song_artist = prefs.read_preference(/datum/preference/text/profile/song_artist/gnoll)
	song_title = prefs.read_preference(/datum/preference/text/profile/song_title/gnoll)
	erpprefs = prefs.read_preference(/datum/preference/text/profile/long/erp_preferences/gnoll)
	img_gallery = images.img_gallery
	nsfw_img_gallery = images.nsfw_img_gallery
	ooc_extra = prefs.read_preference(/datum/preference/text/profile/song_link/gnoll)
	ooc_extra_img = images.ooc_extra_img
	ooc_extra_img_link = images.ooc_extra_img_link

	return TRUE

/mob/living/carbon/human/proc/reset_gnoll_sprite_scale()
	if(!dna?.features)
		return FALSE
	dna.features["body_size"] = BODY_SIZE_NORMAL
	dna.update_body_size()
	return TRUE

/datum/outfit/job/roguetown/gnoll/proc/don_pelt(mob/living/carbon/human/H)
	if(H.mind)
		H.apply_gnoll_preferences()
		H.set_blindness(0)
		H.regenerate_icons()
		H.AddSpell(new /obj/effect/proc_holder/spell/self/claws/gnoll)
		H.AddSpell(new /obj/effect/proc_holder/spell/self/howl/gnoll)
		H.AddComponent(/datum/component/gnoll_combat_tracker)

		var/obj/effect/proc_holder/spell/invoked/gnoll_sniff/F = new()
		var/obj/effect/proc_holder/spell/invoked/invisibility/gnoll/I = new()

		var/obj/effect/proc_holder/spell/invoked/abduct/S = new /obj/effect/proc_holder/spell/invoked/abduct()
		S.destination_turf = get_turf(H) // Set the anchor to where they spawn/don the outfit
		H.AddSpell(S)
		H.AddSpell(F)
		H.AddSpell(I)

		to_chat(H, span_boldwarning("As a Gnoll, roleplaying expectations still apply. Gnolls are cunning hunters, not mindless beasts. \
									The Dark Star expects much of you; there is little glory in slaughtering the meek."))
		to_chat(H, span_biginfo("You are not interested in the lowest-hanging fruit, and effortless catches bore your Master. Rushing to take these quarries is <i>beneath you.</i> \n") \
			+ span_notice("Rather, it is best to seek the worthiest among your prey, and to ensure a thrilling hunt for all involved."))
		to_chat(H, span_biginfo("*-------*"))

		to_chat(H, span_info("Patience and careful planning are the virtues of my craft. If I can't isolate my mark, it would be wise to stalk another. \n\
									When tracking difficult marks, I should set up camp and make alliances out in the field."))
		to_chat(H, span_warning("The Bandit filth are unworthy of my assistance."))
		to_chat(H, span_biginfo("*------*"))

/mob/living/carbon/human/proc/gnoll_inspect_skin()
	set name = "Inspect Pelt"
	set category = "RoleUnique.Gnoll"
	set desc = "Examine your gnoll skin armor"
	if(!istype(skin_armor, /obj/item/clothing/suit/roguetown/armor/regenerating/skin/gnoll_armor))
		to_chat(src, span_warning("You don't have any gnoll skin armor to inspect!"))
		return
	var/obj/item/clothing/suit/roguetown/armor/regenerating/skin/gnoll_armor/GA = skin_armor
	GA.Topic(null, list("inspect" = "1"), src)

/mob/living/carbon/human/proc/gnoll_view_tracked_char()
	set name = "Remember Your Prey"
	set category = "RoleUnique.Gnoll"
	set desc = "View your Track target's flavortext panel."
	var/datum/antagonist/gnoll/gnoll_antag = mind?.has_antag_datum(/datum/antagonist/gnoll)
	if(!gnoll_antag)
		to_chat(src, span_warning(pick("What?", "Huh?", "How?")))
		return
	var/datum/weakref/tracked_target_ref = gnoll_antag.tracked_target_ref
	if(!tracked_target_ref)
		to_chat(src, span_warning("I can't remember anything. Did I forget to track my prey?"))
		return
	var/mob/living/carbon/human/tracked_target = tracked_target_ref.resolve()
	if(!istype(tracked_target))
		to_chat(src, span_warning("My prey is gone..."))
		return

	to_chat(src, span_warning("I recall my mark with blessed foreknowledge..."))
	var/datum/examine_panel/mob_examine_panel = new(src)
	mob_examine_panel.holder = tracked_target
	mob_examine_panel.viewing = src
	mob_examine_panel.ui_interact(src)

