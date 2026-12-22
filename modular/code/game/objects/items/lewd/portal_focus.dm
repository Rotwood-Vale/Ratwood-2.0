// What differs by the part a portal opens onto. The light cycles through GLOB.portal_foci in order.

/datum/portal_focus
	/// The SEX_PART_* the portal opens onto.
	var/part
	var/name
	/// The organ the wearer needs. Null needs only a chest.
	var/organ_slot
	/// The light's overlay. Null draws the wearer's own cock instead.
	var/overlay_state
	/// What the wearer feels when the panties go on.
	var/worn_line
	/// The examine descriptor the light's view line borrows.
	var/descriptor_type

/// Whether this person has the part behind this focus.
/datum/portal_focus/proc/available_on(mob/living/carbon/human/wearer)
	if(!wearer)
		return FALSE
	return organ_slot ? !!wearer.getorganslot(organ_slot) : !!wearer.get_bodypart(BODY_ZONE_CHEST)

/// Whether chastity, or a part that doesn't work when needs_functional, keeps actions off this part.
/datum/portal_focus/proc/is_blocked(mob/living/carbon/human/wearer, needs_functional)
	return FALSE

/datum/portal_focus/cunt
	part = SEX_PART_CUNT
	name = "cunt"
	organ_slot = ORGAN_SLOT_VAGINA
	overlay_state = "portal_vag"
	worn_line = "I feel magical energies focus around my loins."
	descriptor_type = /datum/mob_descriptor/vagina

/datum/portal_focus/cunt/is_blocked(mob/living/carbon/human/wearer, needs_functional)
	return wearer.sexcon.has_chastity_vagina() || (needs_functional && !wearer.sexcon.can_use_vagina())

/datum/portal_focus/cock
	part = SEX_PART_COCK
	name = "cock"
	organ_slot = ORGAN_SLOT_PENIS
	worn_line = "I feel magical energies focus around my cock."
	descriptor_type = /datum/mob_descriptor/penis

/datum/portal_focus/cock/is_blocked(mob/living/carbon/human/wearer, needs_functional)
	return wearer.sexcon.has_chastity_penis() || (needs_functional && !wearer.sexcon.can_use_penis())

/datum/portal_focus/ass
	part = SEX_PART_ANUS
	name = "ass"
	overlay_state = "portal_anus"
	worn_line = "I feel magical energies focus around my backside."
	descriptor_type = /datum/mob_descriptor/portal_anus

/datum/portal_focus/ass/is_blocked(mob/living/carbon/human/wearer, needs_functional)
	return wearer.sexcon.has_chastity_anal()

GLOBAL_LIST_INIT(portal_foci, list(
	new /datum/portal_focus/cunt,
	new /datum/portal_focus/cock,
	new /datum/portal_focus/ass,
))

/// Anus descriptor for the portal light's view only; never on a mob's examine.
/datum/mob_descriptor/portal_anus
	name = "ass"
	descriptor_color = "#ff66cc"
	aroused_descriptor_color = "#ff5555"

/datum/mob_descriptor/portal_anus/can_describe(mob/living/described)
	return FALSE

/datum/mob_descriptor/portal_anus/get_description_for_watcher(mob/living/described, mob/watcher)
	var/mob/living/carbon/human/H = described
	var/arousal_modifier = ""
	switch(H.sexcon?.arousal)
		if(80 to INFINITY)
			arousal_modifier = ", clenching and twitching eagerly"
		if(50 to 80)
			arousal_modifier = ", flushed and twitching"
		if(20 to 50)
			arousal_modifier = ", flushed"
	return "a tight, puckered hole[arousal_modifier]"
