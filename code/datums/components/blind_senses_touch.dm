// What things feel like to a blind mob that touches them. See /datum/component/blind_senses.

/// Describes what this feels like to a blind mob touching it.
/atom/proc/get_touch_description(mob/living/toucher)
	return "I feel \a [src]."

/// Describes what this item is made of by feel, or returns null if nothing gives it away.
/obj/item/proc/get_touch_material()
	switch(anvilrepair)
		if(/datum/skill/craft/armorsmithing, /datum/skill/craft/blacksmithing, /datum/skill/craft/weaponsmithing)
			return "cold metal"
		if(/datum/skill/craft/engineering)
			return "fitted metal parts"
		if(/datum/skill/craft/carpentry)
			return "smooth wood"
		if(/datum/skill/craft/ceramics)
			return "glazed clay"
	var/lower_name = LOWER_TEXT(name)
	if(sewrepair)
		if(findtext(lower_name, "leather") || findtext(lower_name, "hide"))
			return "supple leather"
		if(findtext(lower_name, "fur") || findtext(lower_name, "pelt"))
			return "soft fur"
		if(findtext(lower_name, "silk"))
			return "smooth silk"
		if(findtext(lower_name, "wool"))
			return "rough wool"
		if(findtext(lower_name, "linen"))
			return "light linen"
		return "woven cloth"
	if(findtext(lower_name, "glass") || findtext(lower_name, "bottle"))
		return "smooth glass"
	if(findtext(lower_name, "bone"))
		return "dry bone"
	if(findtext(lower_name, "stone"))
		return "cold stone"
	return null

/obj/item/clothing/get_touch_material()
	. = ..()
	if(. != "cold metal")
		return
	switch(armor_class)
		if(ARMOR_CLASS_HEAVY)
			return "heavy metal plates"
		if(ARMOR_CLASS_MEDIUM)
			return "interlocking metal"

/obj/item/get_touch_description(mob/living/toucher)
	var/list/details = list()
	var/material = get_touch_material()
	if(material)
		details += material
	switch(w_class)
		if(WEIGHT_CLASS_TINY)
			details += "small enough to hide in a fist"
		if(WEIGHT_CLASS_SMALL)
			details += "light in the hand"
		if(WEIGHT_CLASS_BULKY)
			details += "bulky"
		if(WEIGHT_CLASS_HUGE, WEIGHT_CLASS_GIGANTIC)
			details += "large and heavy"
	if(sharpness != IS_BLUNT)
		details += "a keen edge"
	if(reagents?.total_volume)
		details += "something sloshes inside"
	if(!length(details))
		return ..()
	return "I feel \a [src]: [english_list(details)]."

/**
 * Feeling a person tells you about the body part the toucher aims at, never their name.
 *
 * Only the outermost layer over that part is felt, with a few extra clues for some parts.
 * Their descriptors decide the rest: build and height through clothing, face shape on a
 * bare face, and skin, scales, fur or feathers wherever they are bare.
 */
/mob/living/carbon/human/get_touch_description(mob/living/toucher)
	var/zone = toucher.zone_selected
	if(!get_bodypart(check_zone(zone)))
		return "I reach for [p_their()] [parse_zone(zone)], but there is nothing there."
	var/list/details = list()
	var/body_flag
	var/bare_text
	switch(zone)
		if(BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND)
			body_flag = HANDS
			bare_text = (STASTR >= 11) ? "calloused hands" : "soft hands"
		if(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)
			body_flag = FEET
			bare_text = "bare feet"
		else
			switch(check_zone(zone))
				if(BODY_ZONE_HEAD)
					body_flag = HEAD
					bare_text = (hairstyle == "Bald") ? "a bare scalp" : "hair"
				if(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM)
					body_flag = ARMS
					bare_text = "bare arms"
				if(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
					body_flag = LEGS
					bare_text = "bare legs"
				else
					body_flag = CHEST
					bare_text = "a bare chest"

	var/skin_text = get_touch_skin_text()
	var/obj/item/covering = get_touch_covering(body_flag)
	if(covering)
		details += covering.get_touch_material() || "\a [covering]"
	else
		details += bare_text
		if(skin_text && body_flag != HEAD)
			details += skin_text

	switch(body_flag)
		if(HEAD)
			if(wear_mask)
				details += "[wear_mask.get_touch_material() || "something"] over the face"
			else if(head && (head.flags_inv & HIDEFACE))
				details += "a covered face"
			else
				details += get_touch_face_text()
				if(skin_text)
					details += skin_text
				if(facial_hairstyle && facial_hairstyle != "Shaved")
					details += "a beard"
		if(CHEST)
			if(belt)
				details += "a belt of [belt.get_touch_material() || "something"]"
			details += get_touch_build_text()
		if(HANDS)
			if(wear_ring)
				details += "a ring on one finger"

	return "I feel [p_their()] [parse_zone(zone)]: [english_list(details)]."

/// Returns our descriptor in the given slot, or null if we have none there that can be described.
/mob/living/carbon/human/proc/get_touch_descriptor(descriptor_slot)
	var/descriptor_type = get_descriptor_of_slot(descriptor_slot, mob_descriptors)
	if(!descriptor_type)
		return null
	var/datum/mob_descriptor/descriptor = MOB_DESCRIPTOR(descriptor_type)
	if(!descriptor.can_describe(src))
		return null
	return descriptor

/// Describes our build by touch from our height and body descriptors, falling back on strength without them.
/mob/living/carbon/human/proc/get_touch_build_text()
	var/datum/mob_descriptor/height_descriptor = get_touch_descriptor(MOB_DESCRIPTOR_SLOT_HEIGHT)
	var/datum/mob_descriptor/body_descriptor = get_touch_descriptor(MOB_DESCRIPTOR_SLOT_BODY)
	var/list/build_words = list()
	if(height_descriptor)
		build_words += LOWER_TEXT(height_descriptor.get_description(src))
	if(body_descriptor)
		build_words += LOWER_TEXT(body_descriptor.get_description(src))
	if(length(build_words))
		var/build_text = jointext(build_words, ", ")
		return "\a [build_text] build"
	if(STASTR >= 14)
		return "a broad, powerful build"
	if(STASTR <= 6)
		return "a slight build"
	return "an ordinary build"

/// Describes the shape of our bare face by touch, or a muzzle for those who have one.
/mob/living/carbon/human/proc/get_touch_face_text()
	var/datum/mob_descriptor/face_descriptor = get_touch_descriptor(MOB_DESCRIPTOR_SLOT_FACE_SHAPE)
	if(!face_descriptor)
		return "a bare face"
	var/face_shape = LOWER_TEXT(face_descriptor.get_description(src))
	return "\a [face_shape][face_descriptor.post_string || " face"]"

/// Describes how our skin, scales, fur or feathers feel, or returns null if only its colour sets it apart.
/mob/living/carbon/human/proc/get_touch_skin_text()
	// These only describe how skin looks, which a blind toucher cannot tell.
	var/static/list/visual_only_skin = list(
		/datum/mob_descriptor/skin/normal,
		/datum/mob_descriptor/skin/sunkissed,
		/datum/mob_descriptor/skin/dusky,
		/datum/mob_descriptor/skin/ashen,
	)
	var/datum/mob_descriptor/skin_descriptor = get_touch_descriptor(MOB_DESCRIPTOR_SLOT_SKIN)
	if(!skin_descriptor || (skin_descriptor.type in visual_only_skin))
		return null
	return LOWER_TEXT("[skin_descriptor.get_description(src)][skin_descriptor.post_string]")

/// Returns the outermost thing worn over the given body flag, or null if that part is bare.
/mob/living/carbon/human/proc/get_touch_covering(body_flag)
	// Ordered from the outermost layer inward.
	for(var/obj/item/worn in list(head, wear_mask, cloak, wear_armor, wear_wrists, gloves, wear_shirt, wear_pants, shoes))
		if(worn.body_parts_covered & body_flag)
			return worn
	return null
