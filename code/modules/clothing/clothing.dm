/obj/item/clothing
	name = "clothing"
	resistance_flags = FLAMMABLE
	obj_flags = CAN_BE_HIT | UNIQUE_RENAME | CLAMP_BREAK
	break_sound = 'sound/foley/cloth_rip.ogg'
	blade_dulling = FALSE
	max_integrity = 200
	integrity_failure = 0.1
	drop_sound = 'sound/foley/dropsound/cloth_drop.ogg'
	sewrepair = TRUE
	dropshrink = 0.85
	has_item_quality = TRUE
	///What level of bright light protection item has.
	var/flash_protect = FLASH_PROTECTION_NONE
	var/tint = 0				//Sets the item's level of visual impairment tint, normally set to the same as flash_protect
	var/up = 0					//but separated to allow items to protect but not impair vision, like space helmets
	var/visor_flags = 0			//flags that are added/removed when an item is adjusted up/down
	var/visor_flags_inv = 0		//same as visor_flags, but for flags_inv
	var/visor_flags_cover = 0	//same as above, but for flags_cover
//what to toggle when toggled with weldingvisortoggle()
	var/visor_vars_to_toggle = VISOR_FLASHPROTECT | VISOR_TINT | VISOR_VISIONFLAGS | VISOR_DARKNESSVIEW | VISOR_INVISVIEW
	lefthand_file = 'icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/clothing_righthand.dmi'
	var/alt_desc = null
	var/toggle_message = null
	var/alt_toggle_message = null
	var/active_sound = null
	var/toggle_cooldown = null
	var/cooldown = 0

	var/emote_environment = -1

	var/clothing_flags = NONE

	salvage_result = /obj/item/natural/cloth
	salvage_amount = 1
	fiber_salvage = TRUE

	var/toggle_icon_state = TRUE //appends _t to our icon state when toggled

	//Var modification - PLEASE be careful with this I know who you are and where you live
	var/list/user_vars_to_edit //VARNAME = VARVALUE eg: "name" = "butts"
	var/list/user_vars_remembered //Auto built by the above + dropped() + equipped()

	var/pocket_storage_component_path

	//These allow head/mask items to dynamically alter the user's hair
	// and facial hair, checking hair_extensions.dmi and facialhair_extensions.dmi
	// for a state matching hair_state+dynamic_hair_suffix
	// THESE OVERRIDE THE HIDEHAIR FLAGS
	var/dynamic_hair_suffix = ""//head > mask for head hair
	var/dynamic_fhair_suffix = ""//mask > head for facial hair
	edelay_type = 0
	var/list/allowed_sex = list(MALE,FEMALE)
	var/list/allowed_race = CLOTHED_RACES_TYPES
	var/immune_to_genderswap = FALSE
	var/armor_class = ARMOR_CLASS_NONE

	/// List of color slots that can be changed by the user, with the key being the slot name and the value being the variable name to change. Example: list("Primary" = "color", "Detail" = "detail_color", "Tertiary" = "altdetail_color")
	var/list/colorable_color_slots
	/// Whether the user has already picked colors for this item. If TRUE, choose_colorable_colors() will not run again until the item is reloaded.
	var/colorable_colors_picked = FALSE

	var/naledicolor = FALSE
	var/chunkcolor = "#5e5e5e"
	var/is_cult = FALSE
	var/material_category = ARMOR_MAT_LEATHER

	///Adjust states after the default look, in click order: one /datum/clothing_adjust_state type or a list. Setting it adds the adjustable_clothing component.
	var/adjust_states
	///Sound played when adjusting, unless the state has its own.
	var/adjust_sound
	var/snouting = FALSE //do we have the snout-snug sprite toggled?
	var/adjusted_inv_mask = NONE
	var/adjusted_inv_value = NONE
	var/snoutable_for
	var/snoutable_cached = FALSE

	var/hiked = FALSE
	var/hiked_overlay_icon
	var/hiked_base_icon
	var/hikeable_for
	var/hikeable_cached = FALSE
	var/hem_overlay_restore
	var/hem_flags_restore
	var/hem_coverage_restore
	var/mob/hem_holder
	var/list/hem_grips

/obj/item
	var/blocking_behavior
	var/wetness = 0
	var/block2add
	var/detail_tag
	var/altdetail_tag
	var/detail_color
	var/altdetail_color
	var/boobed_detail = TRUE
	var/sleeved_detail = TRUE
	var/list/original_armor //For restoring broken armor
	var/ducal_primary = FALSE // Uses duchy primary color for base color
	var/ducal_detail = FALSE // Uses duchy secondary color for detail_color
	var/ducal_altdetail = FALSE // Uses duchy secondary color for altdetail_color
	var/barony_primary = FALSE // Uses barony primary color for base color
	var/barony_detail = FALSE // Uses barony secondary color for detail_color
	var/barony_altdetail = FALSE // Uses barony secondary color for altdetail_color
	var/shoddy_repair = FALSE // if we've been field repaired by an unskilled person, set this to true

/obj/item/clothing/New()
	..()

/obj/item/clothing/proc/choose_colorable_colors(mob/user)
	if(!length(colorable_color_slots) || colorable_colors_picked)
		return FALSE

	var/original_color = color
	var/original_detail_color = detail_color
	var/original_altdetail_color = altdetail_color
	var/list/color_choices = list("ORIGINAL" = "ORIGINAL")
	for(var/color_name in GLOB.colorlist)
		color_choices[color_name] = GLOB.colorlist[color_name]
	var/list/selected_colors = list()
	for(var/slot_name in colorable_color_slots)
		var/choice = input(user, "Choose a color for [slot_name].", "[name] colors") as null|anything in color_choices
		if(isnull(choice))
			return FALSE
		if(choice == "ORIGINAL")
			switch(colorable_color_slots[slot_name])
				if("color")
					selected_colors[slot_name] = original_color
				if("detail_color")
					selected_colors[slot_name] = original_detail_color
				if("altdetail_color")
					selected_colors[slot_name] = original_altdetail_color
		else
			selected_colors[slot_name] = color_choices[choice]

	for(var/slot_name in colorable_color_slots)
		switch(colorable_color_slots[slot_name])
			if("color")
				color = selected_colors[slot_name]
			if("detail_color")
				detail_color = selected_colors[slot_name]
			if("altdetail_color")
				altdetail_color = selected_colors[slot_name]

	var/list/color_changes = list()
	for(var/slot_name in colorable_color_slots)
		var/color_field = colorable_color_slots[slot_name]
		var/selected_color = selected_colors[slot_name]
		if(!isnull(selected_color))
			color_changes[color_field] = selected_color

	if(!preview_color_changes(user, color_changes))
		return FALSE
	/// We don't want to run this again until the item is reloaded, so we set this to TRUE
	colorable_colors_picked = TRUE
	return TRUE
/// returns TRUE if the user accepts the changes, FALSE if they cancel
/obj/item/clothing/proc/preview_color_changes(mob/user, list/color_changes)
	var/original_color = color
	var/original_detail_color = detail_color
	var/original_altdetail_color = altdetail_color
	var/original_detail_tag = detail_tag
	var/original_altdetail_tag = altdetail_tag
	var/original_chunkcolor = chunkcolor
	var/original_boobed_detail = boobed_detail
	var/original_icon_state = icon_state
	var/original_item_state = item_state
	var/original_base_icon_state = base_icon_state
	/// Apply the color changes to the item
	for(var/color_field in color_changes)
		switch(color_field)
			if("color")
				color = color_changes[color_field]
			if("detail_color")
				detail_color = color_changes[color_field]
			if("altdetail_color")
				altdetail_color = color_changes[color_field]
			if("detail_tag")
				detail_tag = color_changes[color_field]
			if("altdetail_tag")
				altdetail_tag = color_changes[color_field]
			if("chunkcolor")
				chunkcolor = color_changes[color_field]
			if("boobed_detail")
				boobed_detail = color_changes[color_field]
			if("icon_state")
				icon_state = color_changes[color_field]
			if("item_state")
				item_state = color_changes[color_field]
			if("base_icon_state")
				base_icon_state = color_changes[color_field]

	update_colorable_appearance(user)
	if(alert(user, "Keep these colors?", name, "Accept", "Cancel") == "Accept")
		return TRUE

	color = original_color
	detail_color = original_detail_color
	altdetail_color = original_altdetail_color
	detail_tag = original_detail_tag
	altdetail_tag = original_altdetail_tag
	chunkcolor = original_chunkcolor
	boobed_detail = original_boobed_detail
	icon_state = original_icon_state
	item_state = original_item_state
	base_icon_state = original_base_icon_state
	update_colorable_appearance(user)
	return FALSE

/obj/item/clothing/proc/choose_colorable_detail_variant(mob/user, list/variants, prompt, title, tag_prefix = "_")
	var/list/variant_choices = list("ORIGINAL" = "ORIGINAL")
	for(var/variant in variants)
		var/detail_variant = variants[variant]
		if(isnull(detail_variant))
			detail_variant = "[tag_prefix][variant]"
		variant_choices[variant] = detail_variant

	var/choice = input(user, prompt, title) as null|anything in variant_choices
	if(isnull(choice))
		return FALSE

	var/list/color_changes = list()
	if(choice != "ORIGINAL")
		color_changes["detail_tag"] = variant_choices[choice]
	return preview_color_changes(user, color_changes)

/obj/item/clothing/proc/update_colorable_appearance(mob/user)
	update_icon()
	if(ishuman(user) && is_worn_or_stored_by(user))
		var/mob/living/carbon/human/wearer = user
		wearer.regenerate_icons()

/obj/item/clothing/Topic(href, href_list)
	. = ..()
	if(href_list["inspect"])
		if(!usr.canUseTopic(src, be_close=TRUE))
			return
		if(armor_class == ARMOR_CLASS_HEAVY)
			to_chat(usr, "AC: <b>HEAVY</b>")
		if(armor_class == ARMOR_CLASS_MEDIUM)
			to_chat(usr, "AC: <b>MEDIUM</b>")
		if(armor_class == ARMOR_CLASS_LIGHT)
			to_chat(usr, "AC: <b>LIGHT</b>")

/obj/item/clothing/examine(mob/user)
	. = ..()
	if(torn_sleeve_number)
		if(torn_sleeve_number == 1)
			. += span_notice("It has one torn sleeve.")
		else
			. += span_notice("Both its sleeves have been torn!")

///Remembers that the wearer set these flags_inv bits by hand, so re-equipping doesn't undo it.
/obj/item/clothing/proc/persist_inv_flags(flag)
	adjusted_inv_mask |= flag
	adjusted_inv_value &= ~flag
	adjusted_inv_value |= (flags_inv & flag)

///Reapplies any remembered manual toggles on top of a fresh flags_inv value.
/obj/item/clothing/proc/adjust_inv_flags(base)
	if(!adjusted_inv_mask)
		return base
	return (base & ~adjusted_inv_mask) | (adjusted_inv_value & adjusted_inv_mask)

///The state the _snout suffix hangs off. Override where an item has more than one base look.
/obj/item/clothing/proc/snout_base_state()
	return initial(icon_state)

///Runs after the swap, before the wearer is redrawn, so coverage changes land in the same refresh.
/obj/item/clothing/proc/on_snout_toggled()
	return

///Called after the item enters an adjust state, with that state's type. Override for side effects.
/obj/item/clothing/proc/on_adjusted(state_type)
	return

///Whether the item is out of its default look.
/obj/item/clothing/proc/is_adjusted()
	var/datum/component/adjustable_clothing/adjust = GetComponent(/datum/component/adjustable_clothing)
	return adjust && adjust.stage != 1

/obj/item/clothing/proc/is_snoutable()
	var/base = snout_base_state()
	var/key = "[base]|[mob_overlay_icon]"	//some items swap mob_overlay_icon by slot
	if(snoutable_for == key)	//building an icon just to read its states is expensive
		return snoutable_cached
	snoutable_for = key
	snoutable_cached = FALSE
	if(mob_overlay_icon)
		var/icon/worn = new(mob_overlay_icon)
		snoutable_cached = ("[base]_snout" in worn.IconStates())
	return snoutable_cached

/obj/item/clothing/proc/toggle_snout()
	if(snouting)
		snouting = FALSE
		icon_state = snout_base_state()
	else
		if(!is_snoutable())
			return FALSE
		snouting = TRUE
		icon_state = "[snout_base_state()]_snout"
	update_icon()
	on_snout_toggled()
	if(isliving(loc))
		var/mob/living/L = loc
		L.rebuild_obscured_flags()
	return TRUE

/obj/item/clothing/proc/restore_snout()
	if(!snouting)
		return
	if(!is_snoutable())	//base look changed under us and has no snouted cut
		snouting = FALSE
		return
	icon_state = "[snout_base_state()]_snout"

/obj/item/clothing/proc/is_hikeable()
	if(hiked)
		return TRUE
	if(!hiked_overlay_icon || mob_overlay_icon != hiked_base_icon)
		return FALSE
	var/key = "[icon_state]|[hiked_overlay_icon]"
	if(hikeable_for == key)
		return hikeable_cached
	hikeable_for = key
	var/icon/worn = new(hiked_overlay_icon)
	hikeable_cached = (icon_state in worn.IconStates())
	return hikeable_cached

/obj/item/clothing/proc/free_hands_for_hem(mob/living/carbon/user)
	var/left
	var/right
	for(var/index in 1 to length(user.held_items))
		if(user.held_items[index])
			continue
		if(!user.has_hand_for_held_index(index))
			continue
		if(index % 2)
			if(!left)
				left = index
		else
			if(!right)
				right = index
	if(!left || !right)
		return null
	return list(left, right)

/obj/item/clothing/proc/toggle_hike(mob/living/carbon/user, skip_hands = FALSE)
	if(hiked)
		lower_hem()
		return TRUE
	if(!istype(user) || loc != user || user.is_holding(src))
		return FALSE
	if(!is_hikeable())
		return FALSE
	if(!skip_hands)
		var/list/free = free_hands_for_hem(user)
		if(length(free) < 2)
			to_chat(user, span_warning("I need both hands free to hold up \the [src]."))
			return FALSE
		var/list/grips = list()
		for(var/i in 1 to 2)
			var/obj/item/hem_grip/grip = new(user)
			grip.wearer = user
			if(!user.put_in_hand(grip, free[i]))
				grip.wearer = null
				qdel(grip)
				for(var/obj/item/hem_grip/placed in grips)
					placed.wearer = null
					qdel(placed)
				return FALSE
			grips += grip
		hem_grips = grips
	hiked = TRUE
	hem_holder = user
	hem_overlay_restore = mob_overlay_icon
	mob_overlay_icon = hiked_overlay_icon
	hem_flags_restore = flags_inv
	flags_inv &= ~HIDECROTCH
	hem_coverage_restore = body_parts_covered_dynamic & GROIN
	body_parts_covered_dynamic &= ~GROIN
	RegisterSignal(user, list(COMSIG_MOB_APPLY_DAMGE, COMSIG_MOB_ITEM_ATTACK, COMSIG_MOB_ITEM_BEING_ATTACKED, COMSIG_MOB_ATTACK_HAND, COMSIG_MOB_ATTACKED_BY_HAND), PROC_REF(on_hem_interrupt))
	update_icon()
	refresh_hem_visuals(user)
	return TRUE

/obj/item/clothing/proc/refresh_hem_visuals(mob/living/carbon/wearer)
	if(!iscarbon(wearer) || QDELETED(wearer))
		return
	wearer.rebuild_obscured_flags()
	wearer.update_inv_armor_real()
	wearer.update_inv_shirt_real()
	wearer.update_inv_pants_real()
	wearer.update_inv_cloak_real()
	wearer.update_inv_belt()
	wearer.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)

/obj/item/clothing/proc/lower_hem()
	if(!hiked)
		return
	var/mob/living/carbon/wearer = hem_holder
	if(!iscarbon(wearer))
		wearer = loc
	hiked = FALSE
	mob_overlay_icon = hem_overlay_restore
	hem_overlay_restore = null
	if(!isnull(hem_flags_restore))
		flags_inv = hem_flags_restore
		hem_flags_restore = null
	if(hem_coverage_restore)
		body_parts_covered_dynamic |= hem_coverage_restore
		hem_coverage_restore = null
	if(hem_holder)
		if(!QDELETED(hem_holder))
			UnregisterSignal(hem_holder, list(COMSIG_MOB_APPLY_DAMGE, COMSIG_MOB_ITEM_ATTACK, COMSIG_MOB_ITEM_BEING_ATTACKED, COMSIG_MOB_ATTACK_HAND, COMSIG_MOB_ATTACKED_BY_HAND))
		hem_holder = null
	var/list/grips = hem_grips
	hem_grips = null
	for(var/obj/item/hem_grip/grip in grips)
		grip.wearer = null
		qdel(grip)
	update_icon()
	refresh_hem_visuals(wearer)

/obj/item/clothing/proc/on_hem_interrupt(datum/source)
	SIGNAL_HANDLER
	lower_hem()

/obj/item/clothing/Moved(atom/OldLoc, Dir, Forced = FALSE)
	. = ..()
	if(hiked && loc != OldLoc)
		lower_hem()

/mob/living/proc/drop_hiked_hem()
	for(var/obj/item/clothing/worn in get_equipped_items())
		if(worn.hiked)
			worn.lower_hem()


///Maps a worn state back onto the plain state its detail overlays are drawn for.
/obj/item/proc/get_detail_state(base_state)
	return base_state

/obj/item/proc/get_detail_tag() //this is for extra layers on clothes
	return detail_tag

/obj/item/proc/get_altdetail_tag() //this is for extra layers on clothes
	return altdetail_tag

/obj/item/proc/get_detail_color() //this is for extra layers on clothes
	return detail_color

/obj/item/proc/get_altdetail_color() //this is for extra layers on clothes
	return altdetail_color

/obj/item/clothing/MiddleClick(mob/user, params)
	..()
	var/mob/living/L = user
	var/altheld //Is the user pressing alt?
	var/list/modifiers = params2list(params)
	if(modifiers["alt"])
		altheld = TRUE
	if(!isliving(user))
		return
	if(nodismemsleeves)
		return
	if(altheld)
		if(user.zone_selected == l_sleeve_zone)
			if(l_sleeve_status == SLEEVE_ROLLED)
				l_sleeve_status = SLEEVE_NORMAL
				if(l_sleeve_zone == BODY_ZONE_L_ARM)
					body_parts_covered |= ARM_LEFT
				if(l_sleeve_zone == BODY_ZONE_L_LEG)
					body_parts_covered |= LEG_LEFT
			else
				if(l_sleeve_zone == BODY_ZONE_L_ARM)
					body_parts_covered &= ~ARM_LEFT
				if(l_sleeve_zone == BODY_ZONE_L_LEG)
					body_parts_covered &= ~LEG_LEFT
				l_sleeve_status = SLEEVE_ROLLED
			return
		else if(user.zone_selected == r_sleeve_zone)
			if(r_sleeve_status == SLEEVE_ROLLED)
				if(r_sleeve_zone == BODY_ZONE_R_ARM)
					body_parts_covered |= ARM_RIGHT
				if(r_sleeve_zone == BODY_ZONE_R_LEG)
					body_parts_covered |= LEG_RIGHT
				r_sleeve_status = SLEEVE_NORMAL
			else
				if(r_sleeve_zone == BODY_ZONE_R_ARM)
					body_parts_covered &= ~ARM_RIGHT
				if(r_sleeve_zone == BODY_ZONE_R_LEG)
					body_parts_covered &= ~LEG_RIGHT
				r_sleeve_status = SLEEVE_ROLLED
			return
	else
		if(user.zone_selected == r_sleeve_zone)
			if(r_sleeve_status == SLEEVE_NOMOD)
				return
			if(r_sleeve_status == SLEEVE_TORN)
				to_chat(user, span_info("It's torn away."))
				return
			if(!do_after(user, 20, target = user))
				return
			if(prob(L.STASTR * 8))
				torn_sleeve_number += 1
				r_sleeve_status = SLEEVE_TORN
				user.visible_message(span_notice("[user] tears [src]."))
				playsound(src, 'sound/foley/cloth_rip.ogg', 50, TRUE)
				if(r_sleeve_zone == BODY_ZONE_R_ARM)
					body_parts_covered &= ~ARM_RIGHT
				if(r_sleeve_zone == BODY_ZONE_R_LEG)
					body_parts_covered &= ~LEG_RIGHT
				var/obj/item/Sr = new salvage_result(get_turf(src))
				Sr.color = color
				user.put_in_hands(Sr)
				return
			else
				user.visible_message(span_warning("[user] tries to tear [src]."))
				return
		if(user.zone_selected == l_sleeve_zone)
			if(l_sleeve_status == SLEEVE_NOMOD)
				return
			if(l_sleeve_status == SLEEVE_TORN)
				to_chat(user, span_info("It's torn away."))
				return
			if(!do_after(user, 20, target = user))
				return
			if(prob(L.STASTR * 8))
				torn_sleeve_number += 1
				l_sleeve_status = SLEEVE_TORN
				user.visible_message(span_notice("[user] tears [src]."))
				playsound(src, 'sound/foley/cloth_rip.ogg', 50, TRUE)
				if(l_sleeve_zone == BODY_ZONE_L_ARM)
					body_parts_covered &= ~ARM_LEFT
				if(l_sleeve_zone == BODY_ZONE_L_LEG)
					body_parts_covered &= ~LEG_LEFT
				var/obj/item/Sr = new salvage_result(get_turf(src))
				Sr.color = color
				user.put_in_hands(Sr)
				return
			else
				user.visible_message(span_warning("[user] tries to tear [src]."))
				return
	if(loc == L)
		L.regenerate_clothes()


/obj/item/clothing/mob_can_equip(mob/M, mob/equipper, slot, disable_warning = 0)
	. = ..()
	if(!.)
		return FALSE
	var/list/allowed_sexes = list()
	if(length(allowed_sex))
		allowed_sexes |= allowed_sex
	var/mob/living/carbon/human/H
	if(ishuman(M))
		H = M
		if(!immune_to_genderswap && H.dna?.species?.gender_swapping)
			if(MALE in allowed_sex)
				allowed_sexes -= MALE
				allowed_sexes += FEMALE
			if(FEMALE in allowed_sex)
				allowed_sexes -= FEMALE
				allowed_sexes += MALE
	if(slot_flags & slotdefine2slotbit(slot))
		if(!length(allowed_sexes) || (M.gender in allowed_sex))
			if(length(allowed_race) && H)
				if(H.dna.species.type in allowed_race)
					return TRUE
				return FALSE
			return TRUE
		return FALSE

/obj/item/clothing/Initialize(mapload)
	if(CHECK_BITFIELD(clothing_flags, VOICEBOX_TOGGLABLE))
		actions_types += /datum/action/item_action/toggle_voice_box
	. = ..()
	if(ispath(pocket_storage_component_path))
		LoadComponent(pocket_storage_component_path)
	if(adjust_states)
		AddComponent(/datum/component/adjustable_clothing)

/obj/item/clothing/MouseDrop(atom/over_object)
	. = ..()
	var/mob/M = usr

	if(!M.incapacitated() && loc == M && istype(over_object, /atom/movable/screen/inventory/hand))
		var/atom/movable/screen/inventory/hand/H = over_object
		if(M.putItemFromInventoryInHandIfPossible(src, H.held_index))
			add_fingerprint(usr)

/obj/item/reagent_containers/food/snacks/clothing
	name = "temporary moth clothing snack item"
	desc = ""
	list_reagents = list(/datum/reagent/consumable/nutriment = 1)
	tastes = list("dust" = 1, "lint" = 1)
	foodtype = CLOTH

/obj/item/clothing/attack(mob/living/M, mob/living/user, def_zone)
	if(user.used_intent.type != INTENT_HARM && ismoth(M))
		var/obj/item/reagent_containers/food/snacks/clothing/clothing_as_food = new
		clothing_as_food.name = name
		if(clothing_as_food.attack(M, user, def_zone))
			take_damage(15, sound_effect=FALSE)
		qdel(clothing_as_food)
	else if(M.on_fire)
		if(user == M)
			return
		user.changeNext_move(CLICK_CD_MELEE)
		M.visible_message(span_warning("[user] pats out the flames on [M] with [src]!"))
		M.adjust_fire_stacks(-2, /datum/status_effect/fire_handler/fire_stacks/divine)
		M.adjust_fire_stacks(-2)
		M.adjust_fire_stacks(-2, /datum/status_effect/fire_handler/fire_stacks/sunder)
		M.adjust_fire_stacks(-2, /datum/status_effect/fire_handler/fire_stacks/sunder/blessed)
		take_damage(10, BURN, "fire")
	else
		return ..()


/*	if(damaged_clothes && istype(W, /obj/item/stack/sheet/cloth))
		var/obj/item/stack/sheet/cloth/C = W
		C.use(1)
		update_clothes_damaged_state(FALSE)
		obj_integrity = max_integrity
		to_chat(user, span_notice("I fix the damage on [src] with [C]."))
		return 1*/
	return ..()

/obj/item/clothing/Destroy()
	user_vars_remembered = null //Oh god somebody put REFERENCES in here? not to worry, we'll clean it up
	return ..()

/obj/item/clothing/dropped(mob/user)
	..()
	if(!istype(user))
		return
	if(LAZYLEN(user_vars_remembered))
		for(var/variable in user_vars_remembered)
			if(variable in user.vars)
				if(user.vars[variable] == user_vars_to_edit[variable]) //Is it still what we set it to? (if not we best not change it)
					user.vars[variable] = user_vars_remembered[variable]
		user_vars_remembered = initial(user_vars_remembered) // Effectively this sets it to null.

/obj/item/clothing/equipped(mob/user, slot)
	..()
	if (!istype(user))
		return
	if(slot_flags & slotdefine2slotbit(slot)) //Was equipped to a valid slot for this item?
		if (LAZYLEN(user_vars_to_edit))
			for(var/variable in user_vars_to_edit)
				if(variable in user.vars)
					LAZYSET(user_vars_remembered, variable, user.vars[variable])
					user.vv_edit_var(variable, user_vars_to_edit[variable])
		warn_armor_class(user)

/obj/item/clothing/proc/warn_armor_class(mob/living/carbon/human/user, removed = FALSE)
	if(armor_class <= ARMOR_CLASS_NONE)
		return
	if(!ishuman(user))
		return
	// Was this item's armor class actually beyond the user's training?
	var/dominated = FALSE
	if(armor_class == ARMOR_CLASS_HEAVY && !HAS_TRAIT(user, TRAIT_HEAVYARMOR))
		dominated = TRUE
	else if(armor_class == ARMOR_CLASS_MEDIUM && !HAS_TRAIT(user, TRAIT_HEAVYARMOR) && !HAS_TRAIT(user, TRAIT_MEDIUMARMOR))
		dominated = TRUE
	if(!dominated)
		return
	if(removed)
		if(user.check_armor_skill())
			to_chat(user, span_info("I feel lighter and more agile without that armor weighing me down."))
		else
			to_chat(user, span_info("I feel the weight lessens, but another piece of armor is still impairing my movements."))
		return
	to_chat(user, span_warning("I'm not trained to wear armor of this weight. My ability to parry, dodge, run and cast spells will be greatly impaired."))

/obj/item/clothing/examine(mob/user)
	. = ..()
//	switch (max_heat_protection_temperature)
//		if (400 to 1000)
/*			. += "[src] offers the wearer limited protection from fire."
		if (1001 to 1600)
			. += "[src] offers the wearer some protection from fire."
		if (1601 to 35000)
			. += "[src] offers the wearer robust protection from fire."
	if(damaged_clothes)
		. += span_warning("It looks damaged!")
	var/datum/component/storage/pockets = GetComponent(/datum/component/storage)
	if(pockets)
		var/list/how_cool_are_your_threads = list("<span class='notice'>")
		if(pockets.attack_hand_interact)
			how_cool_are_your_threads += "[src]'s storage opens when clicked.\n"
		else
			how_cool_are_your_threads += "[src]'s storage opens when dragged to myself.\n"
		if (pockets.can_hold?.len) // If pocket type can hold anything, vs only specific items
			how_cool_are_your_threads += "[src] can store [pockets.max_items] <a href='?src=[REF(src)];show_valid_pocket_items=1'>item\s</a>.\n"
		else
			how_cool_are_your_threads += "[src] can store [pockets.max_items] item\s that are [weightclass2text(pockets.max_w_class)] or smaller.\n"
		if(pockets.quickdraw)
			how_cool_are_your_threads += "You can quickly remove an item from [src] using Alt-Click.\n"
		if(pockets.silent)
			how_cool_are_your_threads += "Adding or removing items from [src] makes no noise.\n"
		how_cool_are_your_threads += "</span>"
		. += how_cool_are_your_threads.Join()
*/
/obj/item/clothing/proc/get_flung_off()
	if(!ishuman(loc))
		return
	var/mob/living/carbon/human/H = loc
	var/max_range = (H.mind ? 2 : 3)
	var/throwprob = (H.mind ? 8 : 80) + ((10 - H.STALUC))    // More FOR we have the less likely it is to happen.
	if(!prob(throwprob))
		return
	perform_fling(H, max_range)

/// Proc mostly for admins to use that omits probabilities. We could use an arg in the proc above, but navigating proccall is simpler without them.
/obj/item/clothing/proc/get_flung_off_forced()
	if(!ishuman(loc))
		return
	var/mob/living/carbon/human/H = loc
	var/max_range = rand(2, 3)
	perform_fling(H, max_range)

/// Actual proc for flinging the item off. This shouldn't really 'fail' if it is getting called.
/obj/item/clothing/proc/perform_fling(mob/living/carbon/human/H, max_range)
	if(!H.dropItemToGround(src, silent = TRUE))
		return
	H.update_fov_angles()
	if(istype(src, /obj/item/clothing/suit/roguetown/armor/chainmail) || istype(src, /obj/item/clothing/suit/roguetown/armor/plate))
		do_sparks(2, TRUE, get_turf(H))
	var/turnangle = (prob(10) ? 180 : prob(50) ? 270 : 90)
	var/turndir = turn(H.dir, turnangle)
	var/dist = rand(1, max_range)
	var/current_turf = get_turf(H)
	var/target_turf = get_ranged_target_turf(current_turf, turndir, dist)
	playsound(get_turf(H), 'sound/misc/obj_toss.ogg', 100, TRUE)
	throw_at(target_turf, dist, 6, H, FALSE)

/obj/item/clothing/obj_break(damage_flag)
	original_armor = armor
	var/list/armorlist = armor.getList()
	for(var/x in armorlist)
		if(armorlist[x] > 0)
			armorlist[x] = 0
	var/mob/living/carbon/human/wearer = loc
	if(istype(wearer))
		if(HAS_TRAIT(wearer, TRAIT_LOOSE_STRAPS) && !HAS_TRAIT(src, TRAIT_NODROP))
			wearer.visible_message(span_danger("[src] gets flung off!"))
			get_flung_off_forced()
	..()

/obj/item/clothing/obj_fix(mob/user, full_repair = TRUE)
	..()
	armor = original_armor

/*
SEE_SELF  // can see self, no matter what
SEE_MOBS  // can see all mobs, no matter what
SEE_OBJS  // can see all objs, no matter what
SEE_TURFS // can see all turfs (and areas), no matter what
SEE_PIXELS// if an object is located on an unlit area, but some of its pixels are
		  // in a lit area (via pixel_x,y or smooth movement), can see those pixels
BLIND     // can't see anything
*/

/proc/generate_female_clothing(index,t_color,icon,type)
	var/icon/female_clothing_icon	= icon("icon"=icon, "icon_state"=t_color)
	var/icon/female_s				= icon("icon"='icons/mob/clothing/under/masking_helpers.dmi', "icon_state"="[(type == FEMALE_UNIFORM_FULL) ? "female_full" : "female_top"]")
	female_clothing_icon.Blend(female_s, ICON_MULTIPLY)
	female_clothing_icon 			= fcopy_rsc(female_clothing_icon)
	GLOB.female_clothing_icons[index] = female_clothing_icon

/proc/generate_dismembered_clothing(index, t_color, icon, sleeveindex, sleevetype)
	testing("GDC [index]")
	if(sleevetype)
		var/icon/dismembered		= icon("icon"=icon, "icon_state"=t_color)
		var/icon/r_mask				= icon("icon"='icons/roguetown/clothing/onmob/helpers/dismemberment.dmi', "icon_state"="r_[sleevetype]")
		var/icon/l_mask				= icon("icon"='icons/roguetown/clothing/onmob/helpers/dismemberment.dmi', "icon_state"="l_[sleevetype]")
		switch(sleeveindex)
			if(1)
				dismembered.Blend(r_mask, ICON_MULTIPLY)
				dismembered.Blend(l_mask, ICON_MULTIPLY)
			if(2)
				dismembered.Blend(l_mask, ICON_MULTIPLY)
			if(3)
				dismembered.Blend(r_mask, ICON_MULTIPLY)
		dismembered 			= fcopy_rsc(dismembered)
		testing("GDC added [index]")
		GLOB.dismembered_clothing_icons[index] = dismembered

/obj/item/clothing/under/verb/toggle()
	set name = "Adjust Suit Sensors"
	set hidden = 1
	set src in usr
	if(!usr.client.holder)
		return
	var/mob/M = usr
	if (istype(M, /mob/dead/))
		return
	if (!can_use(M))
		return
	if(src.has_sensor == LOCKED_SENSORS)
		to_chat(usr, "The controls are locked.")
		return 0
	if(src.has_sensor == BROKEN_SENSORS)
		to_chat(usr, "The sensors have shorted out!")
		return 0
	if(src.has_sensor <= NO_SENSORS)
		to_chat(usr, "This suit does not have any sensors.")
		return 0

	var/list/modes = list("Off", "Binary vitals", "Exact vitals", "Tracking beacon")
	var/switchMode = input("Select a sensor mode:", "Suit Sensor Mode", modes[sensor_mode + 1]) in modes
	if(get_dist(usr, src) > 1)
		to_chat(usr, span_warning("I have moved too far away!"))
		return
	sensor_mode = modes.Find(switchMode) - 1

	if (src.loc == usr)
		switch(sensor_mode)
			if(0)
				to_chat(usr, span_notice("I disable my suit's remote sensing equipment."))
			if(1)
				to_chat(usr, span_notice("My suit will now only report whether you are alive or dead."))
			if(2)
				to_chat(usr, span_notice("My suit will now only report my exact vital lifesigns."))
			if(3)
				to_chat(usr, span_notice("My suit will now report my exact vital lifesigns as well as my coordinate position."))

/obj/item/clothing/under/AltClick(mob/user)
	if(..())
		return 1

	if(!istype(user) || !user.canUseTopic(src, BE_CLOSE))
		return
	else
		if(attached_accessory)
			remove_accessory(user)
		else
			rolldown()

/obj/item/clothing/under/verb/jumpsuit_adjust()
	set name = "Adjust Jumpsuit Style"
	set category = null
	set src in usr
	rolldown()

/obj/item/clothing/under/proc/rolldown()
	if(!can_use(usr))
		return
	if(!can_adjust)
		to_chat(usr, span_warning("I cannot wear this suit any differently!"))
		return
	if(toggle_jumpsuit_adjust())
		to_chat(usr, span_notice("I adjust the suit to wear it more casually."))
	else
		to_chat(usr, span_notice("I adjust the suit back to normal."))
	if(ishuman(usr))
		var/mob/living/carbon/human/H = usr
		H.update_inv_pants()

/obj/item/clothing/under/proc/toggle_jumpsuit_adjust()
	if(adjusted == DIGITIGRADE_STYLE)
		return
	adjusted = !adjusted
	if(adjusted)
		if(fitted != FEMALE_UNIFORM_TOP)
			fitted = NO_FEMALE_UNIFORM
		if(!alt_covers_chest) // for the special snowflake suits that expose the chest when adjusted
			body_parts_covered &= ~CHEST
	else
		fitted = initial(fitted)
		if(!alt_covers_chest)
			body_parts_covered |= CHEST
	return adjusted

/obj/item/clothing/proc/weldingvisortoggle(mob/user) //proc to toggle welding visors on helmets, masks, goggles, etc.
	if(!can_use(user))
		return FALSE

	visor_toggling()

	to_chat(user, span_notice("I adjust \the [src] [up ? "up" : "down"]."))

	if(iscarbon(user))
		var/mob/living/carbon/C = user
		C.head_update(src, forced = 1)
	for(var/X in actions)
		var/datum/action/A = X
		A.build_all_button_icons()
	return TRUE

/obj/item/clothing/proc/visor_toggling() //handles all the actual toggling of flags
	up = !up
	clothing_flags ^= visor_flags
	flags_inv ^= visor_flags_inv
	flags_cover ^= initial(flags_cover)
	icon_state = "[initial(icon_state)][up ? "up" : ""]"
	if(visor_vars_to_toggle & VISOR_FLASHPROTECT)
		flash_protect ^= initial(flash_protect)
	if(visor_vars_to_toggle & VISOR_TINT)
		tint ^= initial(tint)

/obj/item/clothing/proc/can_use(mob/user)
	if(user && ismob(user))
		if(!user.incapacitated())
			return 1
	return 0

/obj/item/clothing/proc/pick_damage_sound(tier)
	var/picked_sound
	switch(material_category)
		if(ARMOR_MAT_PLATE)
			switch(tier)
				if(1)
					picked_sound = 'sound/combat/armor_degrade_plate1.ogg'
				if(2)
					picked_sound = 'sound/combat/armor_degrade_plate2.ogg'
				if(3)
					picked_sound = 'sound/combat/armor_degrade_plate3.ogg'
		if(ARMOR_MAT_CHAINMAIL)
			switch(tier)
				if(1)
					picked_sound = 'sound/combat/armor_degrade_chain1.ogg'
				if(2)
					picked_sound = 'sound/combat/armor_degrade_chain2.ogg'
				if(3)
					picked_sound = 'sound/combat/armor_degrade_chain3.ogg'
		if(ARMOR_MAT_LEATHER)
			switch(tier)
				if(1)
					picked_sound = 'sound/combat/armor_degrade_leather1.ogg'
				if(2)
					picked_sound = 'sound/combat/armor_degrade_leather2.ogg'
				if(3)
					picked_sound = 'sound/combat/armor_degrade_leather3.ogg'
	return (picked_sound ? picked_sound : FALSE)

/obj/item/clothing/take_damage(damage_amount, damage_type = BRUTE, damage_flag, sound_effect, attack_dir, armor_penetration)
	var/newdam = run_obj_armor(damage_amount, damage_type, damage_flag, attack_dir, armor_penetration)
	var/eff_maxint = max_integrity - (max_integrity * integrity_failure)
	var/eff_currint = max(obj_integrity - (max_integrity * integrity_failure), 0)
	var/ratio =	(eff_currint / eff_maxint)
	var/ratio_newinteg = (eff_currint - newdam) / eff_maxint
	var/text
	var/y_offset
	var/chunkicon
	var/sfx
	if(ratio > 0.75 && ratio_newinteg < 0.75)
		text = "Armor <br><font color = '#8aaa4d'>marred</font>"
		y_offset = -5
		sfx = pick_damage_sound(1)
		chunkicon = "chunkfall1"
	if(ratio > 0.5 && ratio_newinteg < 0.5)
		text = "Armor <br><font color = '#d4d36c'>damaged</font>"
		y_offset = 15
		sfx = pick_damage_sound(2)
		chunkicon = "chunkfall2"
	if(ratio > 0.25 && ratio_newinteg < 0.25)
		text = "Armor <br><font color = '#a8705a'>sundered</font>"
		y_offset = 30
		sfx = pick_damage_sound(3)
		chunkicon = "chunkfall3"
	if(text)
		new /obj/effect/temp_visual/armor_chunk(get_turf(src), 0.7 SECONDS, chunkcolor, chunkicon)
		playsound(src, sfx, 100, TRUE)
		filtered_balloon_alert(TRAIT_COMBAT_AWARE, text, -20, y_offset)
	. = ..()

/obj/proc/generate_tooltip(examine_text)
	return examine_text

/obj/item/clothing/generate_tooltip(examine_text)
	if(!armor)	// No armor
		return examine_text

	// Fake armor
	if(armor.getRating("slash") == 0 && armor.getRating("stab") == 0 && armor.getRating("blunt") == 0 && armor.getRating("piercing") == 0)
		return examine_text

	var/str
	str += "<b>ABSORPTION:</b> [colorgrade_rating("🔨 BLUNT", armor.blunt, elaborate = TRUE, max_tier = 5)]<br>"
	str += "<b>BLOCK:</b> "
	str += "[colorgrade_rating("🪓 SLASH", armor.slash, elaborate = TRUE)] | "
	str += "[colorgrade_rating("🗡️ STAB", armor.stab, elaborate = TRUE)] | "
	str += "[colorgrade_rating("🏹 PIERCE", armor.piercing, elaborate = TRUE)]"
	str += "<br><b>RESIST:</b> [colorgrade_rating("🔥 FIRE", armor.fire, elaborate = TRUE)]"
	examine_text = "<font color = '#ffffff'>[examine_text]</font>"
	return SPAN_TOOLTIP_DANGEROUS_HTML(str, examine_text)

/obj/item/clothing/proc/get_armor_integ()
	var/eff_maxint = max_integrity - (max_integrity * integrity_failure)
	var/eff_currint = max(obj_integrity - (max_integrity * integrity_failure), 0)
	var/ratio =	(eff_currint / eff_maxint)
	switch(ratio)
		if(0.75 to 1)
			return null
		if(0.5 to 0.74)
			return VISMSG_ARMOR_INT_STAGEONE
		if(0.25 to 0.49)
			return VISMSG_ARMOR_INT_STAGETWO
		if(0 to 0.24)
			return VISMSG_ARMOR_INT_STAGETHREE

/obj/item/clothing
	var/base_icon_state
	var/custom_design
