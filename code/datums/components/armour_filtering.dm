/datum/component/armour_filtering
	dupe_mode = COMPONENT_DUPE_ALLOWED
	var/required_trait
	var/additive
	var/positive
	var/filter_id

/datum/component/armour_filtering/Initialize(skill_trait, id, bonus_additive = FALSE)
	. = ..()
	if(!isitem(parent))
		return COMPONENT_INCOMPATIBLE
	required_trait = skill_trait
	additive = bonus_additive
	filter_id = id

	RegisterSignal(parent, COMSIG_ITEM_EQUIPPED, PROC_REF(on_equip))
	RegisterSignal(parent, COMSIG_ITEM_DROPPED, PROC_REF(on_drop))
	RegisterSignal(parent, COMSIG_PARENT_EXAMINE, PROC_REF(on_obj_examine))

/datum/component/armour_filtering/positive
	positive = TRUE

/datum/component/armour_filtering/negative
	positive = FALSE

/datum/component/armour_filtering/proc/on_equip()
	SIGNAL_HANDLER
	var/obj/item/I = parent
	var/mob/living/carbon/human/user

	if(ishuman(I.loc))
		user = I.loc

	if(!user)
		return
	if(!user_has_required_trait(user))
		return

	if(!isclothing(I))
		return
	var/obj/item/clothing/worn_thing = I
	if(worn_thing.item_flags & IN_STORAGE)
		return
	var/list/obj/item/held_list = user.get_held_items()
	for(var/obj/item/held_thing in held_list)
		if(held_thing == parent)
			return
	if(is_magedex_dislike())
		magedex_dislike_feedback(user, TRUE)
		return
	handle_boons(user, TRUE)

	return

/datum/component/armour_filtering/proc/on_drop(datum/source, mob/dropper)
	SIGNAL_HANDLER
	var/obj/item/I = parent
	var/mob/living/carbon/human/user

	if(ishuman(dropper))
		user = dropper
	else if(ishuman(I.loc))
		user = I.loc

	if(!user)
		return
	if(!HAS_TRAIT(user, required_trait))
		return
	if(!user_has_required_trait(user))
		REMOVE_TRAIT(user, positive ? TRAIT_ARMOUR_LIKED : TRAIT_ARMOUR_DISLIKED, TRAIT_GENERIC)
		return
	if(is_magedex_dislike())
		magedex_dislike_feedback(user, FALSE)
		return

	handle_boons(user, FALSE)

	for(var/thing in user.contents)
		if(!isclothing(thing))
			continue
		var/obj/item/clothing/worn_thing = thing
		if(worn_thing == I)
			continue
		if(!(worn_thing.item_flags & IN_INVENTORY))
			continue
		if(worn_thing.item_flags & IN_STORAGE)
			continue
		var/list/datum/component/armour_filtering/comps = worn_thing.GetComponents(/datum/component/armour_filtering)
		if(!comps)
			continue
		for(var/datum/component/armour_filtering/af_comp in comps)
			if(af_comp.required_trait != required_trait)
				continue
			if(af_comp.positive != positive)
				continue
			if(af_comp.positive)
				ADD_TRAIT(user, TRAIT_ARMOUR_LIKED, TRAIT_GENERIC)
			else
				ADD_TRAIT(user, TRAIT_ARMOUR_DISLIKED, TRAIT_GENERIC)
			return

	return

/datum/component/armour_filtering/proc/on_obj_examine(datum/source, mob/M, list/examine_list)
	SIGNAL_HANDLER
	if(!user_has_required_trait(M))
		return
	if(positive)
		examine_list += span_green("[parent] suits me. ([required_trait])")
		return
	if(required_trait == TRAIT_MAGEDEXTERITY)
		if(ishuman(M))
			var/mob/living/carbon/human/H = M
			if(H.is_magedex_piece_free(parent))
				examine_list += span_yellow("Tough and unruly, but I can bear it. ([required_trait])")
				return
		examine_list += span_red("Tough and unruly. This will impede my spellcasting. ([required_trait])")
		return
	examine_list += span_red("[parent] does not suit me. ([required_trait])")

/datum/component/armour_filtering/proc/handle_boons(mob/living/carbon/human/user, equip)
	if(equip)
		if(!positive)
			to_chat(user, span_info("[parent] is not to my liking. ([required_trait])"))
			if(HAS_TRAIT(user, TRAIT_ARMOUR_DISLIKED) && !additive)
				to_chat(user, span_info("...yet, another piece of my armour is on my mind."))
				return
			ADD_TRAIT(user, TRAIT_ARMOUR_DISLIKED, TRAIT_GENERIC)
		else
			to_chat(user, span_info("[parent] fits me well. ([required_trait])"))
			if(HAS_TRAIT(user, TRAIT_ARMOUR_LIKED) && !additive)
				to_chat(user, span_info("..yet another piece of my armour is on my mind."))
				// Id-specific boons (e.g. clearing the lost mask debuff) must still apply.
				trait_boon_equip(user, filter_id)
				return
			ADD_TRAIT(user, TRAIT_ARMOUR_LIKED, TRAIT_GENERIC)
		trait_boon_equip(user, filter_id)
		return

	if(!positive)
		to_chat(user, span_info("Free at last of [parent]. ([required_trait])"))
		if(HAS_TRAIT(user, TRAIT_ARMOUR_DISLIKED))
			REMOVE_TRAIT(user, TRAIT_ARMOUR_DISLIKED, TRAIT_GENERIC)
	else
		to_chat(user, span_info("I miss [parent] already. ([required_trait])"))
		if(HAS_TRAIT(user, TRAIT_ARMOUR_LIKED))
			REMOVE_TRAIT(user, TRAIT_ARMOUR_LIKED, TRAIT_GENERIC)
	trait_boon_drop(user, filter_id)
	return


/*
TRAIT UNIQUE PROCS
*/


/datum/component/armour_filtering/proc/trait_boon_equip(mob/living/carbon/human/user, id)
	if(!positive)
		if(required_trait == TRAIT_FENCERDEXTERITY)
			user.dropItemToGround(parent, TRUE, TRUE)
			if(HAS_TRAIT(user, TRAIT_ARMOUR_DISLIKED))
				REMOVE_TRAIT(user, TRAIT_ARMOUR_DISLIKED, TRAIT_GENERIC)
		return

	if(HAS_TRAIT(user, TRAIT_PSYDONIAN_GRIT) && id == "ornate_plate")
		if(positive)
			user.apply_status_effect(/datum/status_effect/buff/psydonic_endurance)
		return
	if(HAS_TRAIT(user, TRAIT_NALEDI) && id == "naledi_mask")
		if(positive)
			user.remove_status_effect(/datum/status_effect/debuff/lost_naledi_mask)
			user.remove_stress(/datum/stressevent/naledimasklost)
	return

/datum/component/armour_filtering/proc/trait_boon_drop(mob/living/carbon/human/user, id)
	if(HAS_TRAIT(user, TRAIT_PSYDONIAN_GRIT) && id == "ornate_plate")
		if(positive)
			if(!user.has_status_effect(/datum/status_effect/buff/psydonic_endurance))
				return
			user.remove_status_effect(/datum/status_effect/buff/psydonic_endurance)
		return
	if(HAS_TRAIT(user, TRAIT_NALEDI) && id == "naledi_mask")
		if(positive)
			if(user.has_status_effect(/datum/status_effect/debuff/lost_naledi_mask))
				return
			if(user.has_stress_event(/datum/stressevent/naledimasklost))
				return
			user.apply_status_effect(/datum/status_effect/debuff/lost_naledi_mask)
			user.add_stress(/datum/stressevent/naledimasklost)
		return

	return

/datum/component/armour_filtering/proc/is_magedex_dislike()
	return required_trait == TRAIT_MAGEDEXTERITY && !positive

/datum/component/armour_filtering/proc/magedex_dislike_feedback(mob/living/carbon/human/user, equip)
	var/list/worn_slots = user.get_magedex_body_slots() + user.get_magedex_free_slots()
	if(!(parent in worn_slots))
		return
	var/penalized = user.is_magedex_piece_penalized(parent)
	if(equip)
		if(penalized)
			to_chat(user, span_red("[parent] is not to my liking. It will impede my spellcasting. ([required_trait])"))
		else
			to_chat(user, span_info("[parent] weighs me down, but I can handle it. ([required_trait])"))
		return
	if(penalized)
		to_chat(user, span_info("Free at last of [parent]. ([required_trait])"))

/datum/component/armour_filtering/proc/user_has_required_trait(mob/wearer)
	if(!positive && HAS_TRAIT(wearer, TRAIT_DREAMWALKER)) // Dream plate must stay usable whatever class they rolled
		return FALSE
	if(required_trait == TRAIT_MAGEDEXTERITY)
		return wearer.has_active_magedex()
	return HAS_TRAIT(wearer, required_trait)

/mob/proc/has_active_magedex()
	if(!HAS_TRAIT(src, TRAIT_MAGEDEXTERITY))
		return FALSE
	if(HAS_TRAIT(src, TRAIT_DREAMWALKER)) // Their arcyne spells are gone, and dream powers are not hindered by plate
		return FALSE
	if(mind?.has_aspect(/datum/magic_aspect/ferramancy))
		return FALSE
	if(mind?.has_aspect(/datum/magic_aspect/armigery))
		return FALSE
	return TRUE

/obj/item/clothing/proc/is_magedex_disliked()
	for(var/datum/component/armour_filtering/af_comp in GetComponents(/datum/component/armour_filtering))
		if(af_comp.required_trait == TRAIT_MAGEDEXTERITY && !af_comp.positive)
			return TRUE
	return FALSE

/mob/proc/get_magedex_penalty_pieces()
	return 0

/mob/living/carbon/human/proc/get_magedex_body_slots()
	return list(wear_armor, wear_shirt, wear_pants)

/mob/living/carbon/human/proc/get_magedex_free_slots()
	return list(head, wear_neck, gloves, wear_wrists, shoes)

/mob/living/carbon/human/proc/count_magedex_disliked(list/slots)
	. = 0
	for(var/obj/item/clothing/worn in slots)
		if(worn.is_magedex_disliked())
			.++

/mob/living/carbon/human/proc/get_magedex_free_allowance()
	. = MAGEDEX_FREE_PIECES
	if(get_skill_level(/datum/skill/magic/arcane) >= SKILL_LEVEL_MASTER)
		.++

/mob/living/carbon/human/proc/is_magedex_piece_penalized(obj/item/piece)
	if(piece in get_magedex_body_slots())
		return TRUE
	return count_magedex_disliked(get_magedex_free_slots()) > get_magedex_free_allowance()

/mob/living/carbon/human/proc/is_magedex_piece_free(obj/item/clothing/piece)
	if(piece in get_magedex_body_slots())
		return FALSE
	if(piece in get_magedex_free_slots())
		return !is_magedex_piece_penalized(piece)
	if(piece.slot_flags & (ITEM_SLOT_ARMOR|ITEM_SLOT_SHIRT|ITEM_SLOT_PANTS))
		return FALSE
	return count_magedex_disliked(get_magedex_free_slots()) < get_magedex_free_allowance()

/mob/living/carbon/human/get_magedex_penalty_pieces()
	if(!has_active_magedex())
		return 0
	var/body_pieces = count_magedex_disliked(get_magedex_body_slots())
	var/free_slot_pieces = count_magedex_disliked(get_magedex_free_slots())
	return body_pieces + max(0, free_slot_pieces - get_magedex_free_allowance())

/mob/proc/get_magedex_penalty_mult()
	return get_magedex_penalty_pieces() * MAGEDEX_PENALTY_PER_PIECE
