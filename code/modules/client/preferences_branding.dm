/// Brand slots a character can pre-pick in prefs, in menu order. Mouth is left out: the iron only burns it, nothing is stored.
GLOBAL_LIST_INIT(pref_brand_slots, list(
	"Head",
	"Neck",
	"Chest",
	"Stomach",
	"Hind",
	"Left Arm",
	"Right Arm",
	"Left Leg",
	"Right Leg",
	"Tauric Half",
	"Breasts",
	"Dick",
	"Vagina",
	"Testes",
))

#define PREF_BRAND_MAX_LENGTH 64

/// Drops unknown slots and non-text values, and re-caps the length. Values are already html-encoded by stripped_input, so they are not encoded again.
/proc/sanitize_pref_brands(list/brands)
	var/list/sanitized = list()
	if(!islist(brands))
		return sanitized
	for(var/slot in GLOB.pref_brand_slots)
		var/brand_text = brands[slot]
		if(!istext(brand_text))
			continue
		brand_text = trim(brand_text, PREF_BRAND_MAX_LENGTH)
		if(length(brand_text))
			sanitized[slot] = brand_text
	return sanitized

/// The slots this character's current setup can hold. Missing ones keep their saved text, they just aren't shown.
/datum/preferences/proc/get_available_pref_brand_slots()
	var/list/slots = GLOB.pref_brand_slots.Copy()
	if(read_preference(/datum/preference/choiced/by_species/taur))
		slots -= list("Left Leg", "Right Leg")
	else
		slots -= "Tauric Half"
	var/has_breasts = FALSE
	var/has_penis = FALSE
	var/has_vagina = FALSE
	var/has_testicles = FALSE
	for(var/datum/customizer_entry/entry as anything in get_enabled_customizer_entries())
		if(istype(entry, /datum/customizer_entry/organ/breasts))
			has_breasts = TRUE
		else if(istype(entry, /datum/customizer_entry/organ/penis))
			has_penis = TRUE
		else if(istype(entry, /datum/customizer_entry/organ/vagina))
			has_vagina = TRUE
		else if(istype(entry, /datum/customizer_entry/organ/testicles))
			has_testicles = TRUE
	if(!has_breasts)
		slots -= "Breasts"
	if(!has_penis)
		slots -= "Dick"
	if(!has_vagina)
		slots -= "Vagina"
	if(!has_testicles)
		slots -= "Testes"
	return slots

/// Returns the brand slots this character can hold as text settings, for the preferences window
/datum/preferences/proc/compile_pref_brands()
	var/list/controls = list()
	for(var/slot in get_available_pref_brand_slots())
		var/brand_text = pref_brands[slot]
		controls += list(feature_control(slot, slot, "text", brand_text ? html_decode(brand_text) : "", list("max_length" = PREF_BRAND_MAX_LENGTH - 1)))
	return controls

/// Sets the brand of one slot from plain text, or clears it if the text is empty. Returns whether the slot can hold one
/datum/preferences/proc/change_pref_brand(slot, new_text)
	if(!istext(new_text) || !(slot in get_available_pref_brand_slots()))
		return FALSE
	new_text = trim(html_encode(new_text), PREF_BRAND_MAX_LENGTH)
	if(length(new_text))
		pref_brands[slot] = new_text
	else
		pref_brands -= slot
	on_character_changed(FALSE)
	return TRUE

/datum/preferences/proc/apply_pref_brands(mob/living/carbon/human/character)
	if(!length(pref_brands))
		return
	character.apply_pref_brands(pref_brands)

#undef PREF_BRAND_MAX_LENGTH
