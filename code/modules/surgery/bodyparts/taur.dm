// TAURS
/obj/item/bodypart/taur
	name = "taur"
	desc = ""
	icon = 'icons/mob/taurs.dmi'
	icon_state = ""
	attack_verb = list("hit")
	max_damage = 200
	body_zone = BODY_ZONE_TAUR
	body_part = LEGS
	body_damage_coeff = 1
	px_x = -16
	px_y = 12
	max_stamina_damage = 50
	subtargets = list(BODY_ZONE_L_LEG, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_R_FOOT)
	grabtargets = list(BODY_ZONE_L_LEG, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_R_FOOT)
	dismember_wound = /datum/wound/dismemberment/taur
	unlimited_bleeding = TRUE

	// Taur stuff!
	// offset_x forces the limb_icon to be shifted on x relative to the human (since these are >32x32)
	var/offset_x = -16
	// taur_icon_state sets which icon to use from icons/mob/taurs.dmi to render
	// (we don't use icon_state to avoid duplicate rendering on dropped organs)
	var/taur_icon_state = "naga_s"
	var/taur_markings_state = null
	var/taur_tertiary_state = null
	// Icon state for a male body, when it has its own
	var/taur_icon_state_male = null
	// TRUE if the last render drew the male state
	var/tmp/drawn_male = FALSE

	// We can Blend() a color with the base greyscale color, only some tails support this
	var/has_taur_color = FALSE
	var/color_blend_mode = BLEND_ADD
	var/taur_color = null
	var/taur_markings = null
	var/taur_tertiary = null

	// Determines which set of taur barding sprites to use. Easiest way to do this, frankly... ough.
	// "m" = mammalian (canine, feline, tempest, kitsune, venard, skunk)
	// "r" = reptilian (drake, noodle, sloog)
	// "d" = deer
	// "s" = saiga
	// null = no taur-specific clothing support
	var/taur_clothing_category = null
	var/has_barding_tassets = TRUE
	// Customizable colors for plate tasset overlays (like detail_color on clothing)
	var/tasset1_color = null
	var/tasset2_color = null

	// Clip Masks allow you to apply a clipping filter to some other parts of human rendering to avoid anything overlapping the tail.
	// Specifically: update_inv_cloak, update_inv_shirt, update_inv_armor, and update_inv_pants.
	var/icon/clip_mask_icon = 'icons/mob/taurs.dmi'
	var/clip_mask_state = "taur_clip_mask_def"
	// Separate clip mask for legs only (shoes and pants) - used for digitigrade legs that don't need body clipping
	var/clip_mask_legs_state = null
	// Instantiated at runtime for speed
	var/tmp/icon/clip_mask
	var/tmp/icon/clip_mask_legs

	// Suffix of this body's fitted clothing states, as in "trou_digi", null hides leg wear instead
	var/leg_fit_shape = null

/obj/item/bodypart/taur/New()
	. = ..()

	if(clip_mask_state)
		clip_mask = icon(icon = (clip_mask_icon || icon), icon_state = clip_mask_state)
	if(clip_mask_legs_state)
		clip_mask_legs = icon(icon = (clip_mask_icon || icon), icon_state = clip_mask_legs_state)

/obj/item/bodypart/taur/proc/get_barding_state(obj/item/clothing/clothing)
	if(!taur_clothing_category || !clothing)
		return null
	if(taur_clothing_category == "s")
		if(istype(clothing, /obj/item/clothing/cloak/psydontabard) || istype(clothing, /obj/item/clothing/cloak/templar/psydon) || istype(clothing, /obj/item/clothing/cloak/tabard/crusader/psydon))
			return "psydon"
		if(istype(clothing, /obj/item/clothing/cloak/templar/astrata) || istype(clothing, /obj/item/clothing/cloak/tabard/crusader/astrata))
			return "astrata"
	if(istype(clothing, /obj/item/clothing/cloak/tabard))
		return taur_clothing_category == "s" ? "caparison" : "caparison-tabard"
	if(istype(clothing, /obj/item/clothing/cloak/stabard))
		return "caparison"
	switch(clothing.armor_class)
		if(ARMOR_CLASS_LIGHT)
			if(istype(clothing, /obj/item/clothing/suit/roguetown/armor/chainmail))
				return "chainmail"
			if(taur_clothing_category == "s" && istype(clothing, /obj/item/clothing/suit/roguetown/armor/gambeson))
				return "padded"
			return "leather"
		if(ARMOR_CLASS_MEDIUM)
			return "chainmail"
		if(ARMOR_CLASS_HEAVY)
			return "plate"
	return null

/obj/item/bodypart/taur/proc/get_barding_overlay(obj/item/clothing/clothing, worn_layer)
	var/taur_state = get_barding_state(clothing)
	if(!taur_state)
		return null
	var/mutable_appearance/barding = mutable_appearance('icons/roguetown/clothing/special/onmob/taur_clothing.dmi', "[taur_state]_[taur_clothing_category]", -worn_layer)
	barding.pixel_x = offset_x
	if(clothing.color && (taur_state == "padded" || istype(clothing, /obj/item/clothing/cloak)))
		barding.color = clothing.color
	if(taur_clothing_category == "s" && taur_state == "caparison")
		var/mutable_appearance/detail = mutable_appearance('icons/roguetown/clothing/special/onmob/taur_clothing.dmi', "caparison-tabard_s")
		detail.appearance_flags = RESET_COLOR
		detail.color = clothing.get_detail_color()
		barding.overlays += detail
	return barding

/// TRUE if this body should draw its male state
/obj/item/bodypart/taur/proc/wants_male_state()
	if(!taur_icon_state_male || !owner)
		return FALSE
	return owner.gender != FEMALE

/// Name of an item state in fitted, a sheet of fitted wear for this body, as in "trou_digi_m"
/// A male wearer gets the _m state where the sheet has one
/obj/item/bodypart/taur/proc/get_leg_fit_state(state, icon/fitted)
	. = "[state]_[leg_fit_shape]"
	if(owner && owner.gender != FEMALE && icon_exists(fitted, "[.]_m"))
		. = "[.]_m"

/// Fitted sheet to draw state from in place of source, null if the item has no fitted state or fits as is
/obj/item/bodypart/taur/proc/get_leg_fit_icon(obj/item/worn, icon/source, state)
	if(!leg_fit_shape || !source || worn.fits_big_legs)
		return null
	var/icon/fitted = GLOB.leg_fit_sheets[source]
	if(!fitted)
		return null
	return icon_exists(fitted, "[state]_[leg_fit_shape]") ? fitted : null

/obj/item/bodypart/taur/get_limb_icon(dropped, hideaux = FALSE)
	// List of overlays
	. = list()

	var/image_dir = 0
	if(dropped)
		image_dir = SOUTH

	var/body_state = taur_icon_state
	if(!dropped)
		drawn_male = wants_male_state()
		if(drawn_male)
			body_state = taur_icon_state_male

	// This section is based on Virgo's human rendering, there may be better ways to do this now
	var/icon/tail_s = new/icon("icon" = icon, "icon_state" = body_state, "dir" = image_dir)
	if(has_taur_color)
		tail_s.Blend(taur_color, color_blend_mode)

	var/icon/taur_m = new/icon("icon" = icon, "icon_state" = taur_markings_state, "dir" = image_dir)
	if(has_taur_color)
		taur_m.Blend(taur_markings, color_blend_mode)

	var/icon/taur_t = new/icon("icon" = icon, "icon_state" = taur_tertiary_state, "dir" = image_dir)
	if(has_taur_color)
		taur_t.Blend(taur_tertiary, color_blend_mode)

	var/image/working = image(tail_s)
	// because these can overlap other organs, we need to layer slightly higher
	working.layer = -BODYPARTS_LAYER // -FRONT_MUTATIONS_LAYER = tail renders over tits, -BODYPARTS_LAYER = tail renders underneath the tits, as it should
	working.pixel_x = offset_x

	var/image/markings = image(taur_m)
	markings.layer = -BODY_ADJ_LAYER
	markings.pixel_x = offset_x

	var/image/tertiary = image(taur_t)
	tertiary.layer = -BODY_ADJ_LAYER
	tertiary.pixel_x = offset_x

	. += working
	. += markings
	. += tertiary

/*********************************/
/* TAUR TYPES                   */
/*********************************/
GLOBAL_LIST_INIT(taur_types, subtypesof(/obj/item/bodypart/taur))

/obj/item/bodypart/taur/lamia
	name = "Lamia Tail"

	offset_x = -16
	taur_icon_state = "altnaga_s"
	taur_markings_state = "naga_tail_markings_lamian_tail" // who tf named these???

	has_taur_color = TRUE

/obj/item/bodypart/taur/lamiastriped
	name = "Striped Lamia Tail"

	offset_x = -16
	taur_icon_state = "altnaga_s"
	taur_markings_state = "naga_tail_markings_lamian_tail"
	taur_tertiary_state = "nagastriped_markings"

	has_taur_color = TRUE

/obj/item/bodypart/taur/fatlamia
	name = "Fat Lamia Tail"

	offset_x = -16
	taur_icon_state = "nagafat_s"
	taur_markings_state = "nagafat_markings"

	has_taur_color = TRUE

/obj/item/bodypart/taur/mermaid
	name = "Mermaid Tail"

	offset_x = -16
	taur_icon_state = "altmermaid_s"
	taur_markings_state = "altmermaid_markings"
	taur_tertiary_state = "altmermaid_markings2"

	has_taur_color = TRUE

/obj/item/bodypart/taur/orca
	name = "Orca Tail"

	offset_x = -16
	taur_icon_state = "orcamermaid_s"

	has_taur_color = TRUE

/obj/item/bodypart/taur/tentacle
	name = "Tentacles"

	offset_x = -16
	taur_icon_state = "tentacle_s"
	taur_markings_state = "tentacle_markings"

	has_taur_color = TRUE

/obj/item/bodypart/taur/otie
	name = "Otie Body"
	offset_x = -16
	taur_icon_state = "otie_s"
	taur_markings_state = "otie_markings"
	taur_tertiary_state = "otie_markings_2"

	has_taur_color = TRUE

/obj/item/bodypart/taur/canine
	name = "Canine Body"

	offset_x = -16
	taur_icon_state = "canine_s"
	taur_clothing_category = "m"
	taur_markings_state = "canine_markings"
	taur_tertiary_state = "canine_markings_2"

	has_taur_color = TRUE

/obj/item/bodypart/taur/venard
	name = "Venard Body"

	offset_x = -16
	taur_icon_state = "venard_s"
	taur_clothing_category = "m"
	taur_markings_state = "venard_markings"
	taur_tertiary_state = "venard_markings_2"

	has_taur_color = TRUE

/obj/item/bodypart/taur/drake
	name = "Drake Body"

	offset_x = -16
	taur_icon_state = "drake_s"
	taur_clothing_category = "r"
	taur_markings_state = "drake_markings"

	has_taur_color = TRUE

/obj/item/bodypart/taur/dragon
	name = "Dragon Body"

	offset_x = -16
	taur_icon_state = "drake2_s"
	taur_markings_state = "drake2_markings"
	taur_tertiary_state = "drake2_markings_2"

	has_taur_color = TRUE

/obj/item/bodypart/taur/noodle
	name = "Noodle Dragon Body"

	offset_x = -16
	taur_icon_state = "noodle_s"
	taur_clothing_category = "r"
	taur_markings_state = "noodle_markings"
	taur_tertiary_state = "noodle_markings_2"

	has_taur_color = TRUE

/obj/item/bodypart/taur/horse
	name = "Saiga Body"
	offset_x = -16
	taur_icon_state = "saiga_s"
	taur_clothing_category = "s"
	has_barding_tassets = FALSE
	clip_mask_state = "clip_mask_saiga"

	has_taur_color = TRUE

/obj/item/bodypart/taur/deer
	name = "Deer Body"

	offset_x = -16
	taur_icon_state = "deer_s"
	taur_clothing_category = "d"
	taur_markings_state = "deer_markings"

	has_taur_color = TRUE

/obj/item/bodypart/taur/goat
	name = "Slim Digitigrade Legs"

	offset_x = -16
	taur_icon_state = "goat_s"
	taur_markings_state = "goat_markings"
	clip_mask_state = null
	clip_mask_legs_state = "clip_mask_goat"
	leg_fit_shape = "goat"

	has_taur_color = TRUE

/obj/item/bodypart/taur/biglegsstanced
	name = "Digitigrade Big Legs"
	icon = 'icons/mob/taurs/big_legs.dmi'

	offset_x = -16
	taur_icon_state = "biglegsstanced_s"
	taur_icon_state_male = "biglegsstanced_male"
	taur_markings_state = "biglegs_stanced"
	clip_mask_state = null
	clip_mask_legs_state = "taur_clip_mask_def"
	leg_fit_shape = "digi"

	has_taur_color = TRUE

/obj/item/bodypart/taur/biglegsplantigrade
	name = "Plantigrade Big Legs"
	icon = 'icons/mob/taurs/big_legs.dmi'

	offset_x = -16
	taur_icon_state = "biglegsplantigrade_s"
	taur_icon_state_male = "biglegsplantigrade_male"
	taur_markings_state = "biglegs_plantigrade"
	clip_mask_state = null
	clip_mask_legs_state = "taur_clip_mask_def"
	leg_fit_shape = "planti"

	has_taur_color = TRUE

/obj/item/bodypart/taur/redpanda
	name = "Red Panda Body"
	offset_x = -16
	taur_icon_state = "redpanda_s"
	taur_markings_state = "redpanda_markings"

	has_taur_color = TRUE

/obj/item/bodypart/taur/rat
	name = "Rat Body"
	offset_x = -16
	taur_icon_state = "rat_s"
	taur_markings_state = "rat_markings"

	has_taur_color = TRUE

/obj/item/bodypart/taur/skunk
	name = "Skunk Body"

	offset_x = -16
	taur_icon_state = "skunk_s"
	taur_markings_state = "skunk_markings"
	taur_tertiary_state = "skunk_markings_2"

	has_taur_color = TRUE

/obj/item/bodypart/taur/kitsune
	name = "Kitsune Body"

	offset_x = -16
	taur_icon_state = "kitsune_s"
	taur_clothing_category = "m"
	taur_markings_state = "kitsune_markings"
	taur_tertiary_state = "kitsune_markings_2"

	has_taur_color = TRUE

/obj/item/bodypart/taur/feline
	name = "Feline Body"

	offset_x = -16
	taur_icon_state = "feline_s"
	taur_clothing_category = "m"
	taur_markings_state = "feline_markings"
	taur_tertiary_state = "feline_markings_2"

	has_taur_color = TRUE

/obj/item/bodypart/taur/snep
	name = "Tempest Body"

	offset_x = -16
	taur_icon_state = "tempest_s"
	taur_clothing_category = "m"
	taur_markings_state = "feline_markings"
	taur_tertiary_state = "feline_markings_2"

	has_taur_color = TRUE

/obj/item/bodypart/taur/tiger
	name = "Tiger Body"
	offset_x = -16
	taur_icon_state = "feline_s"
	taur_markings_state = "tiger_markings"
	taur_tertiary_state = "tiger_markings_2"

	has_taur_color = TRUE

/obj/item/bodypart/taur/spider
	name = "Spider Body"

	offset_x = -16
	taur_icon_state = "spider_s"
	taur_markings_state = "spider_markings"
	taur_tertiary_state = "spider_markings_2"

	has_taur_color = TRUE

/obj/item/bodypart/taur/spider/weaver
	name = "Weaver Spider Body"
	icon = 'icons/mob/weaver_spider.dmi'
	taur_icon_state = "weaver_s"
	taur_markings_state = "weaver_markings"
	taur_tertiary_state = "weaver_bands"
	clip_mask_icon = 'icons/mob/weaver_spider.dmi'
	clip_mask_state = "weaver_clip_mask"
	color_blend_mode = ICON_MULTIPLY

/obj/item/bodypart/taur/spider/weaver/get_limb_icon(dropped, hideaux = FALSE)
	. = ..()
	if(dropped)
		return

	// Only the north-facing central shell is in these states. Draw it over
	// clothing, sleeves, and long hair; keep hands and held items visible.
	var/list/shell_states = list("weaver_front_s", "weaver_front_markings", "weaver_front_bands")
	var/list/shell_colors = list(taur_color, taur_markings, taur_tertiary)
	for(var/i in 1 to length(shell_states))
		var/icon/shell_icon = icon(icon, shell_states[i])
		shell_icon.Blend(shell_colors[i], color_blend_mode)
		var/image/shell = image(shell_icon)
		shell.layer = -HAIREXTRA_LAYER + 0.1
		shell.pixel_x = offset_x
		. += shell

/obj/item/bodypart/taur/centipede
	name = "Centipede Body"

	offset_x = -16
	taur_icon_state = "centipede_s"
	taur_markings_state = "centipede_markings"
	taur_tertiary_state = "centipede_markings_2"

	has_taur_color = TRUE

/obj/item/bodypart/taur/sloog
	name = "Sloog Body"

	offset_x = -16
	taur_icon_state = "sloog_s"
	taur_clothing_category = "r"
	taur_markings_state = "sloog_markings"

	has_taur_color = TRUE

/obj/item/bodypart/taur/ant
	name = "Ant Body"

	offset_x = -16
	taur_icon_state = "ant_s"
	taur_markings_state = "ant_markings"

	has_taur_color = TRUE

/obj/item/bodypart/taur/wasp
	name = "Wasp Body"

	offset_x = -16
	taur_icon_state = "wasp_s"
	taur_markings_state = "wasp_markings"

	has_taur_color = TRUE

/obj/item/bodypart/taur/insect
	name = "Insect Body"

	offset_x = -16
	taur_icon_state = "insect_s"
	taur_markings_state = "insect_markings"
	taur_tertiary_state = "insect_markings_2"

	has_taur_color = TRUE
