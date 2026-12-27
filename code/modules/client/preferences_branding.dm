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

/datum/preferences/proc/handle_branding_topic(mob/user, href_list)
	var/slot = href_list["slot"]
	if(!(slot in get_available_pref_brand_slots()))
		return
	switch(href_list["preference"])
		if("set_brand")
			var/current_text = pref_brands[slot]
			var/new_text = stripped_input(user, "What is branded on your [LOWER_TEXT(slot)]?\nExample: a small drawing of a rous head", "Branding", current_text ? html_decode(current_text) : null, PREF_BRAND_MAX_LENGTH)
			if(length(new_text))
				pref_brands[slot] = new_text
		if("clear_brand")
			pref_brands -= slot

/datum/preferences/proc/show_branding_ui(mob/user)
	var/list/dat = list()
	dat += "<meta http-equiv=\"Content-Type\" content=\"text/html; charset=utf-8\">"
	dat += "<div>Brands set here are already healed when you spawn. They can be burned away in the round like any other brand, and return next time.</div><hr>"
	dat += "<table>"
	for(var/slot in get_available_pref_brand_slots())
		var/brand_text = pref_brands[slot]
		dat += "<tr><td><b>[slot]:</b></td>"
		dat += "<td>[length(brand_text) ? brand_text : "<i>None</i>"]</td>"
		dat += "<td><a href='byond://?_src_=prefs;preference=set_brand;slot=[url_encode(slot)];task=change_branding'>Set</a>"
		if(length(brand_text))
			dat += " <a href='byond://?_src_=prefs;preference=clear_brand;slot=[url_encode(slot)];task=change_branding'>Clear</a>"
		dat += "</td></tr>"
	dat += "</table>"
	var/datum/browser/popup = new(user, "branding_customization", "<div align='center'>Branding</div>", 520, 520)
	popup.set_content(dat.Join())
	popup.open(FALSE)

/datum/preferences/proc/apply_pref_brands(mob/living/carbon/human/character)
	if(!length(pref_brands))
		return
	character.apply_pref_brands(pref_brands)

#undef PREF_BRAND_MAX_LENGTH
