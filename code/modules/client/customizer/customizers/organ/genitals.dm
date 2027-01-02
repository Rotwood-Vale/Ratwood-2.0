/datum/customizer/organ/penis
	abstract_type = /datum/customizer/organ/penis
	name = "Penis"
	allows_disabling = TRUE
	default_disabled = TRUE
	gender_enabled = MALE

/datum/customizer_choice/organ/penis
	abstract_type = /datum/customizer_choice/organ/penis
	name = "Penis"
	organ_type = /obj/item/organ/penis
	organ_slot = ORGAN_SLOT_PENIS
	organ_dna_type = /datum/organ_dna/penis
	customizer_entry_type = /datum/customizer_entry/organ/penis
	var/can_customize_functional = TRUE

/datum/customizer_choice/organ/penis/validate_entry(datum/preferences/prefs, datum/customizer_entry/entry)
	..()
	var/datum/customizer_entry/organ/penis/penis_entry = entry
	penis_entry.set_penis_size(penis_entry.penis_size)
	penis_entry.sheath_type = sanitize_integer(penis_entry.sheath_type, SHEATH_TYPE_NONE, SHEATH_TYPE_SLIT, SHEATH_TYPE_NONE)

/datum/customizer_choice/organ/penis/imprint_organ_dna(datum/organ_dna/organ_dna, datum/customizer_entry/entry, datum/preferences/prefs)
	..()
	var/datum/organ_dna/penis/penis_dna = organ_dna
	var/datum/customizer_entry/organ/penis/penis_entry = entry
	penis_dna.penis_size = penis_entry.penis_size
	penis_dna.functional = !can_customize_functional || penis_entry.functional
	penis_dna.sheath_type = penis_entry.sheath_type

/datum/customizer_choice/organ/penis/get_controls(datum/preferences/prefs, datum/customizer_entry/entry)
	. = ..()
	var/datum/customizer_entry/organ/penis/penis_entry = entry
	var/static/list/sheath_types = list("None" = SHEATH_TYPE_NONE, "Sheath" = SHEATH_TYPE_NORMAL, "Slit" = SHEATH_TYPE_SLIT)
	var/static/list/arousal_states = list("None" = ERECT_STATE_NONE, "Partial" = ERECT_STATE_PARTIAL, "Hard" = ERECT_STATE_HARD)
	. += prefs.genital_sprite_controls(organ_slot)
	. += list(feature_control("penis_size", "Size", "choiced", penis_entry.penis_size, list("options" = compile_named_options(GLOB.named_penis_sizes))))
	if(penis_entry.can_be_massive())
		. += list(feature_control("massive", "Massive ([MASSIVE_PENIS_TRIUMPH_COST] TRI per round)", "toggle", penis_entry.massive))
	if(can_customize_functional)
		. += list(feature_control("functional", "Functional", "toggle", penis_entry.functional))
	. += list(feature_control("sheath_type", "Sheath", "choiced", penis_entry.sheath_type, list("options" = compile_named_options(sheath_types))))
	. += list(feature_control("preview_erect_state", "Arousal Preview", "choiced", prefs.preview_erect_state, list("options" = compile_named_options(arousal_states))))

/datum/customizer_choice/organ/penis/set_control(datum/preferences/prefs, datum/customizer_entry/entry, list/control, value)
	var/datum/customizer_entry/organ/penis/penis_entry = entry
	switch(control["key"])
		if("sprite_type")
			prefs.toggle_genital_sprites(organ_slot, entry)
			return TRUE
		if("penis_size")
			penis_entry.set_penis_size(value)
			return TRUE
		if("massive")
			penis_entry.set_massive(value)
			return TRUE
		if("preview_erect_state")
			prefs.preview_erect_state = value
			return FALSE
	return ..()

/datum/customizer_entry/organ/penis
	var/penis_size = DEFAULT_PENIS_SIZE
	var/functional = TRUE
	var/sheath_type = SHEATH_TYPE_NONE
	/// Wants to buy a massive pintle at each spawn. Only valid with MAX_PENIS_SIZE.
	var/massive = FALSE

/datum/customizer_entry/organ/penis/proc/can_be_massive()
	return penis_size == MAX_PENIS_SIZE

/datum/customizer_entry/organ/penis/proc/set_massive(new_massive)
	massive = new_massive && can_be_massive()

/// Sets a sanitized size, dropping massive if the new size can't carry it.
/datum/customizer_entry/organ/penis/proc/set_penis_size(new_size)
	penis_size = sanitize_integer(new_size, MIN_PENIS_SIZE, MAX_PENIS_SIZE, DEFAULT_PENIS_SIZE)
	set_massive(massive)

/// TRUE if the active slot has an enabled Large pintle with the massive option ticked.
/datum/preferences/proc/wants_massive_pintle()
	for(var/datum/customizer_entry/organ/penis/penis_entry in get_enabled_customizer_entries())
		if(penis_entry.massive && penis_entry.can_be_massive())
			return TRUE
	return FALSE

/datum/customizer/organ/penis/human
	customizer_choices = list(/datum/customizer_choice/organ/penis/human)

/datum/customizer/organ/penis/anthro
	customizer_choices = list(
		/datum/customizer_choice/organ/penis/human_anthro,
		/datum/customizer_choice/organ/penis/knotted,
		/datum/customizer_choice/organ/penis/equine,
		/datum/customizer_choice/organ/penis/equine_knotted,
		/datum/customizer_choice/organ/penis/equine_slit,
		/datum/customizer_choice/organ/penis/equine_knotted_slit,
		/datum/customizer_choice/organ/penis/tapered_mammal,
		/datum/customizer_choice/organ/penis/tapered_double_mammal,
		/datum/customizer_choice/organ/penis/tapered,
		/datum/customizer_choice/organ/penis/tapered_knot,
		/datum/customizer_choice/organ/penis/tapered_knot_mammal,
		/datum/customizer_choice/organ/penis/tapered_double,
		/datum/customizer_choice/organ/penis/tapered_double_knot,
		/datum/customizer_choice/organ/penis/tapered_double_knot_mammal,
		/datum/customizer_choice/organ/penis/barbed,
		/datum/customizer_choice/organ/penis/barbed_knotted,
		/datum/customizer_choice/organ/penis/tentacle,
		)

/datum/customizer/organ/penis/lamia
	customizer_choices = list(
		/datum/customizer_choice/organ/penis/tapered,
		/datum/customizer_choice/organ/penis/tapered_knot,
		/datum/customizer_choice/organ/penis/tapered_double,
		/datum/customizer_choice/organ/penis/tapered_double_knot,
		/datum/customizer_choice/organ/penis/tentacle,
		)

/datum/customizer/organ/penis/canine
	customizer_choices = list(
		/datum/customizer_choice/organ/penis/human_anthro,
		/datum/customizer_choice/organ/penis/knotted,
		/datum/customizer_choice/organ/penis/tapered_knot_mammal,
		)

/datum/customizer/organ/penis/feline
	customizer_choices = list(
		/datum/customizer_choice/organ/penis/human_anthro,
		/datum/customizer_choice/organ/penis/barbed,
		/datum/customizer_choice/organ/penis/barbed_knotted,
		)

/datum/customizer/organ/penis/lizard
	customizer_choices = list(
		/datum/customizer_choice/organ/penis/human_anthro,
		/datum/customizer_choice/organ/penis/tapered,
		/datum/customizer_choice/organ/penis/tapered_knot,
		/datum/customizer_choice/organ/penis/tapered_double,
		/datum/customizer_choice/organ/penis/tapered_double_knot,
		)

/datum/customizer/organ/penis/equine
	customizer_choices = list(
		/datum/customizer_choice/organ/penis/human_anthro,
		/datum/customizer_choice/organ/penis/equine,
		/datum/customizer_choice/organ/penis/equine_knotted,
		/datum/customizer_choice/organ/penis/equine_slit,
		/datum/customizer_choice/organ/penis/equine_knotted_slit,
		)

/datum/customizer_choice/organ/penis/human
	name = "Plain Penis"
	organ_type = /obj/item/organ/penis
	sprite_accessories = list(/datum/sprite_accessory/penis/human)
	allows_accessory_color_customization = FALSE

/datum/customizer_choice/organ/penis/human_anthro
	name = "Plain Penis"
	organ_type = /obj/item/organ/penis
	sprite_accessories = list(/datum/sprite_accessory/penis/human)
	allows_accessory_color_customization = TRUE

/datum/customizer_choice/organ/penis/knotted
	name = "Knotted Penis"
	organ_type = /obj/item/organ/penis/knotted
	sprite_accessories = list(
		/datum/sprite_accessory/penis/knotted,
		)

/datum/customizer_choice/organ/penis/equine
	name = "Equine Penis"
	organ_type = /obj/item/organ/penis/equine
	sprite_accessories = list(
		/datum/sprite_accessory/penis/flared,
		)

/datum/customizer_choice/organ/penis/equine_knotted
	name = "Equine Knotted Penis"
	organ_type = /obj/item/organ/penis/equine_knotted
	sprite_accessories = list(
		/datum/sprite_accessory/penis/flared_knotted,
		)

/datum/customizer_choice/organ/penis/equine_slit
	name = "Equine Penis (Slit)"
	organ_type = /obj/item/organ/penis/equine_slit
	sprite_accessories = list(
		/datum/sprite_accessory/penis/flared,
		)

/datum/customizer_choice/organ/penis/equine_knotted_slit
	name = "Equine Knotted Penis (Slit)"
	organ_type = /obj/item/organ/penis/equine_knotted_slit
	sprite_accessories = list(
		/datum/sprite_accessory/penis/flared_knotted,
		)

/datum/customizer_choice/organ/penis/tapered_mammal
	name = "Tapered Penis (Mammal)"
	organ_type = /obj/item/organ/penis/tapered_mammal
	sprite_accessories = list(
		/datum/sprite_accessory/penis/tapered_mammal,
		)

/datum/customizer_choice/organ/penis/tapered
	name = "Tapered Penis"
	organ_type = /obj/item/organ/penis/tapered
	sprite_accessories = list(
		/datum/sprite_accessory/penis/tapered,
		)

/datum/customizer_choice/organ/penis/tapered_knot
	name = "Knotted Tapered Penis"
	organ_type = /obj/item/organ/penis/tapered_knotted
	sprite_accessories = list(
		/datum/sprite_accessory/penis/taperedknot,
		)

/datum/customizer_choice/organ/penis/tapered_knot_mammal
	name = "Knotted Tapered Penis (Mammal)"
	organ_type = /obj/item/organ/penis/tapered_knotted_mammal
	sprite_accessories = list(
		/datum/sprite_accessory/penis/taperedknot_mammal,
		)

/datum/customizer_choice/organ/penis/tapered_double
	name = "Hemi Tapered Penis"
	organ_type = /obj/item/organ/penis/tapered_double
	sprite_accessories = list(
		/datum/sprite_accessory/penis/hemi,
		)

/datum/customizer_choice/organ/penis/tapered_double_mammal
	name = "Hemi Tapered Penis (Mammal)"
	organ_type = /obj/item/organ/penis/tapered_mammal
	sprite_accessories = list(
		/datum/sprite_accessory/penis/hemi_mammal,
		)

/datum/customizer_choice/organ/penis/tapered_double_knot
	name = "Knotted Hemi Tapered Penis"
	organ_type = /obj/item/organ/penis/tapered_double_knotted
	sprite_accessories = list(
		/datum/sprite_accessory/penis/hemiknot,
		)

/datum/customizer_choice/organ/penis/tapered_double_knot_mammal
	name = "Knotted Hemi Tapered Penis (mammal)"
	organ_type = /obj/item/organ/penis/tapered_double_knotted_mammal
	sprite_accessories = list(
		/datum/sprite_accessory/penis/hemiknot,
		)

/datum/customizer_choice/organ/penis/barbed
	name = "Barbed Penis"
	organ_type = /obj/item/organ/penis/barbed
	sprite_accessories = list(
		/datum/sprite_accessory/penis/barbknot,
		)

/datum/customizer_choice/organ/penis/barbed_knotted
	name = "Barbed Knotted Penis"
	organ_type = /obj/item/organ/penis/barbed_knotted
	sprite_accessories = list(
		/datum/sprite_accessory/penis/barbknot,
		)

/datum/customizer_choice/organ/penis/tentacle
	name = "Tentacle Penis"
	organ_type = /obj/item/organ/penis/tentacle
	sprite_accessories = list(
		/datum/sprite_accessory/penis/tentacle,
		)

/datum/customizer/organ/testicles
	abstract_type = /datum/customizer/organ/testicles
	name = "Testicles"
	allows_disabling = TRUE
	default_disabled = TRUE
	gender_enabled = MALE

/datum/customizer_choice/organ/testicles
	abstract_type = /datum/customizer_choice/organ/testicles
	name = "Testicles"
	organ_type = /obj/item/organ/testicles
	organ_dna_type = /datum/organ_dna/testicles
	customizer_entry_type = /datum/customizer_entry/organ/testicles
	organ_slot = ORGAN_SLOT_TESTICLES
	var/can_customize_size = TRUE

/datum/customizer_choice/organ/testicles/validate_entry(datum/preferences/prefs, datum/customizer_entry/entry)
	..()
	var/datum/customizer_entry/organ/testicles/testicles_entry = entry
	testicles_entry.ball_size = sanitize_integer(testicles_entry.ball_size, MIN_TESTICLES_SIZE, MAX_TESTICLES_SIZE, DEFAULT_TESTICLES_SIZE)

/datum/customizer_choice/organ/testicles/imprint_organ_dna(datum/organ_dna/organ_dna, datum/customizer_entry/entry, datum/preferences/prefs)
	..()
	var/datum/organ_dna/testicles/testicles_dna = organ_dna
	var/datum/customizer_entry/organ/testicles/testicles_entry = entry
	if(can_customize_size)
		testicles_dna.ball_size = testicles_entry.ball_size
	testicles_dna.virility = testicles_entry.virility

/datum/customizer_choice/organ/testicles/get_controls(datum/preferences/prefs, datum/customizer_entry/entry)
	. = ..()
	var/datum/customizer_entry/organ/testicles/testicles_entry = entry
	. += prefs.genital_sprite_controls(organ_slot)
	if(can_customize_size)
		. += list(feature_control("ball_size", "Size", "choiced", testicles_entry.ball_size, list("options" = compile_named_options(GLOB.named_ball_sizes))))
	. += list(feature_control("virility", "Virile", "toggle", testicles_entry.virility))

/datum/customizer_choice/organ/testicles/set_control(datum/preferences/prefs, datum/customizer_entry/entry, list/control, value)
	if(control["key"] == "sprite_type")
		prefs.toggle_genital_sprites(organ_slot, entry)
		return TRUE
	return ..()

/datum/customizer/organ/testicles/external
	customizer_choices = list(/datum/customizer_choice/organ/testicles/external)

/datum/customizer/organ/testicles/human
	customizer_choices = list(/datum/customizer_choice/organ/testicles/human)

/datum/customizer/organ/testicles/internal
	customizer_choices = list(/datum/customizer_choice/organ/testicles/internal)

/datum/customizer/organ/testicles/anthro
	customizer_choices = list(
		/datum/customizer_choice/organ/testicles/external,
		/datum/customizer_choice/organ/testicles/internal,
	)

/datum/customizer_choice/organ/testicles/external
	name = "Testicles"
	sprite_accessories = list(/datum/sprite_accessory/testicles/pair)

/datum/customizer_choice/organ/testicles/human
	name = "Testicles"
	sprite_accessories = list(/datum/sprite_accessory/testicles/pair)
	allows_accessory_color_customization = FALSE

/datum/customizer_choice/organ/testicles/internal
	name = "Internal testicles"
	organ_type = /obj/item/organ/testicles/internal
	sprite_accessories = null
	can_customize_size = FALSE

/datum/customizer_entry/organ/testicles
	var/ball_size = DEFAULT_TESTICLES_SIZE
	var/virility = TRUE

/datum/customizer/organ/breasts
	abstract_type = /datum/customizer/organ/breasts
	name = "Breasts"
	allows_disabling = TRUE
	default_disabled = TRUE
	gender_enabled = FEMALE

/datum/customizer/organ/breasts/is_allowed(datum/preferences/prefs)
	return TRUE

/datum/customizer_choice/organ/breasts
	abstract_type = /datum/customizer_choice/organ/breasts
	name = "Breasts"
	customizer_entry_type = /datum/customizer_entry/organ/breasts
	organ_type = /obj/item/organ/breasts
	organ_slot = ORGAN_SLOT_BREASTS
	organ_dna_type = /datum/organ_dna/breasts

/datum/customizer_choice/organ/breasts/validate_entry(datum/preferences/prefs, datum/customizer_entry/entry)
	..()
	var/datum/customizer_entry/organ/breasts/breasts_entry = entry
	breasts_entry.breast_size = sanitize_integer(breasts_entry.breast_size, MIN_BREASTS_SIZE, MAX_BREASTS_SIZE, DEFAULT_BREASTS_SIZE)
	breasts_entry.lactating = sanitize_integer(breasts_entry.lactating, LACTATION_DISABLED, LACTATION_AFTER_IMPREGNATION, LACTATION_DISABLED)

/datum/customizer_choice/organ/breasts/imprint_organ_dna(datum/organ_dna/organ_dna, datum/customizer_entry/entry, datum/preferences/prefs)
	..()
	var/datum/organ_dna/breasts/breasts_dna = organ_dna
	var/datum/customizer_entry/organ/breasts/breasts_entry = entry
	breasts_dna.breast_size = breasts_entry.breast_size
	breasts_dna.lactation_mode = breasts_entry.lactating

/datum/customizer_choice/organ/breasts/get_controls(datum/preferences/prefs, datum/customizer_entry/entry)
	. = ..()
	var/datum/customizer_entry/organ/breasts/breasts_entry = entry
	var/static/list/lactation_modes = list("Disabled" = LACTATION_DISABLED, "Enabled" = LACTATION_ENABLED, "After Impregnation" = LACTATION_AFTER_IMPREGNATION)
	. += list(feature_control("breast_size", "Size", "choiced", breasts_entry.breast_size, list("options" = compile_named_options(GLOB.named_breast_sizes))))
	. += list(feature_control("lactating", "Lactation", "choiced", breasts_entry.lactating, list("options" = compile_named_options(lactation_modes))))

/datum/customizer_entry/organ/breasts
	var/breast_size = DEFAULT_BREASTS_SIZE
	/// LACTATION_* mode. Keeps this name because savefiles store it by name.
	var/lactating = LACTATION_DISABLED

/datum/customizer/organ/breasts/human
	customizer_choices = list(/datum/customizer_choice/organ/breasts/human)

/datum/customizer_choice/organ/breasts/human
	sprite_accessories = list(/datum/sprite_accessory/breasts/pair, /datum/sprite_accessory/breasts/pecs, /datum/sprite_accessory/breasts/pecs/nippleless)
	allows_accessory_color_customization = FALSE

/datum/customizer/organ/breasts/animal
	customizer_choices = list(/datum/customizer_choice/organ/breasts/animal)

/datum/customizer_choice/organ/breasts/animal
	sprite_accessories = list(
		/datum/sprite_accessory/breasts/pair,
		/datum/sprite_accessory/breasts/quad,
		/datum/sprite_accessory/breasts/sextuple,
		/datum/sprite_accessory/breasts/pecs,
		/datum/sprite_accessory/breasts/pecs/nippleless,
		)

/datum/customizer/organ/vagina
	abstract_type = /datum/customizer/organ/vagina
	name = "Vagina"
	allows_disabling = TRUE
	default_disabled = TRUE
	gender_enabled = FEMALE

/datum/customizer/organ/vagina/is_allowed(datum/preferences/prefs)
	return TRUE

/datum/customizer_choice/organ/vagina
	abstract_type = /datum/customizer_choice/organ/vagina
	name = "Vagina"
	customizer_entry_type = /datum/customizer_entry/organ/vagina
	organ_type = /obj/item/organ/vagina
	organ_slot = ORGAN_SLOT_VAGINA
	organ_dna_type = /datum/organ_dna/vagina

/datum/customizer_entry/organ/vagina
	var/fertility = TRUE

/datum/customizer_choice/organ/vagina/imprint_organ_dna(datum/organ_dna/organ_dna, datum/customizer_entry/entry, datum/preferences/prefs)
	..()
	var/datum/organ_dna/vagina/vagina_dna = organ_dna
	var/datum/customizer_entry/organ/vagina/vagina_entry = entry
	vagina_dna.fertility = vagina_entry.fertility

/datum/customizer_choice/organ/vagina/get_controls(datum/preferences/prefs, datum/customizer_entry/entry)
	. = ..()
	var/datum/customizer_entry/organ/vagina/vagina_entry = entry
	. += list(feature_control("fertility", "Fertile", "toggle", vagina_entry.fertility))

/datum/customizer/organ/vagina/human
	customizer_choices = list(/datum/customizer_choice/organ/vagina/human)

/datum/customizer_choice/organ/vagina/human
	sprite_accessories = list(
		/datum/sprite_accessory/vagina/human,
		/datum/sprite_accessory/vagina/gaping,
		/datum/sprite_accessory/vagina/hairy,
		/datum/sprite_accessory/vagina/trimmed,
		)
	allows_accessory_color_customization = FALSE

/datum/customizer/organ/vagina/human_anthro
	customizer_choices = list(/datum/customizer_choice/organ/vagina/human_anthro)

/datum/customizer_choice/organ/vagina/human_anthro
	sprite_accessories = list(
		/datum/sprite_accessory/vagina/human,
		/datum/sprite_accessory/vagina/gaping,
		/datum/sprite_accessory/vagina/hairy,
		/datum/sprite_accessory/vagina/trimmed,
		)
	allows_accessory_color_customization = TRUE

/datum/customizer/organ/vagina/animal
	customizer_choices = list(/datum/customizer_choice/organ/vagina/animal)

/datum/customizer_choice/organ/vagina/animal
	sprite_accessories = list(
		/datum/sprite_accessory/vagina/human,
		/datum/sprite_accessory/vagina/gaping,
		/datum/sprite_accessory/vagina/hairy,
		/datum/sprite_accessory/vagina/trimmed,
		/datum/sprite_accessory/vagina/spade,
		/datum/sprite_accessory/vagina/furred,
		)

/datum/customizer/organ/vagina/anthro
	customizer_choices = list(/datum/customizer_choice/organ/vagina/anthro)

/datum/customizer_choice/organ/vagina/anthro
	sprite_accessories = list(
		/datum/sprite_accessory/vagina/human,
		/datum/sprite_accessory/vagina/gaping,
		/datum/sprite_accessory/vagina/hairy,
		/datum/sprite_accessory/vagina/trimmed,
		/datum/sprite_accessory/vagina/spade,
		/datum/sprite_accessory/vagina/furred,
		/datum/sprite_accessory/vagina/cloaca,
		)
