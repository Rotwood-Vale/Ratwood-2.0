/datum/preferences
	/// The pictures of the character that the pages for hair, feature styles and markings draw on, null while none of them is open
	var/list/feature_guide

/// Draws the character from one side without its hair, or for other features with draw_body_guide(), and with_hair also with it but without details, and sends that to the preferences window. feature is the customizer whose hair is left out
/datum/preferences/proc/draw_feature_guide(feature, dir, with_hair)
	set waitfor = FALSE
	var/customizer_type = text2path("[feature]")
	var/datum/customizer_entry/entry = get_customizer_entry_for_customizer_type(customizer_type)
	var/datum/customizer_choice/bodypart_feature/hair/choice = CUSTOMIZER_CHOICE(entry?.customizer_choice_type)
	if(!(dir in GLOB.cardinals))
		return
	if(!istype(choice))
		draw_body_guide(feature, dir, choice)
		return
	var/mob/living/carbon/human/dummy/mannequin = generate_or_wait_for_human_dummy(DUMMY_HUMAN_SLOT_PREFERENCES)
	copy_to(mannequin, FALSE, TRUE, TRUE)
	mannequin.setDir(SOUTH)
	mannequin.equip_to_slot_or_del(new /obj/item/clothing/suit/roguetown/shirt/undershirt(mannequin), SLOT_SHIRT)
	var/list/guide = list("feature" = feature, "dir" = dir)
	var/obj/item/bodypart/head = mannequin.get_bodypart(BODY_ZONE_HEAD)
	var/datum/bodypart_feature/hair/worn = locate(choice.feature_type) in head?.bodypart_features
	if(with_hair)
		worn?.details = null
		guide["full"] = photograph_hair_area(mannequin, dir)
	if(worn)
		head.remove_bodypart_feature(worn)
	guide["bare"] = photograph_hair_area(mannequin, dir)
	unset_busy_human_dummy(DUMMY_HUMAN_SLOT_PREFERENCES)
	feature_guide = guide
	update_preference_windows()

/// Returns a base64 picture of the part of a character that hair details can be on
/datum/preferences/proc/photograph_hair_area(mob/living/carbon/human/mannequin, dir)
	mannequin.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
	mannequin.process_pending_icon_updates()
	CHECK_TICK
	var/datum/universal_icon/picture = get_flat_uni_icon(mannequin.appearance, dir, clip = TRUE)
	var/list/offset = mannequin.dna.species.offset_features[mannequin.gender == FEMALE ? OFFSET_FACE_F : OFFSET_FACE] || list(0, 0)
	var/left = HAIR_DETAIL_LEFT + offset[1]
	var/bottom = HAIR_DETAIL_BOTTOM + offset[2]
	picture.crop(left, bottom, left + HAIR_DETAIL_SIZE - 1, bottom + HAIR_DETAIL_SIZE - 1)
	return picture.to_base64()
