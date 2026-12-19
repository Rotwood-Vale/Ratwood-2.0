
/// Names of absent organs expected by this patient's species and customized anatomy.
/mob/living/carbon/human/proc/get_missing_organs()
	var/list/missing_organs = list()
	var/datum/species/species = dna?.species
	if(!species)
		return missing_organs
	var/list/expected_organs = species.organs.Copy()
	for(var/slot in dna.organ_dna)
		var/datum/organ_dna/organ_dna = dna.organ_dna[slot]
		expected_organs[slot] = organ_dna.can_create_organ() ? organ_dna.organ_type : null
	// A detached Dullahan head stores its organs directly.
	var/list/detached_head_slots
	var/datum/species/dullahan/dullahan = species
	if(istype(dullahan) && dullahan.headless && !QDELETED(dullahan.my_head))
		for(var/obj/item/organ/organ in dullahan.my_head.contents)
			LAZYSET(detached_head_slots, organ.slot, TRUE)
	for(var/slot in expected_organs)
		if(getorganslot(slot) || detached_head_slots?[slot] || !species.is_organ_slot_allowed(src, slot))
			continue
		var/obj/item/organ/organ_type = expected_organs[slot]
		if(!organ_type)
			continue
		missing_organs += initial(organ_type.name)
	return missing_organs

/mob/living/carbon/human/proc/change_name(new_name)
	real_name = new_name

/// Moves this mob's entry in every player's known people from its current real name to a new one. Call before real_name changes.
/mob/living/carbon/human/proc/update_known_name(new_name)
	for(var/mob/living/carbon/human/player in GLOB.player_list)
		var/datum/mind/player_mind = player.mind
		if(player_mind && (real_name in player_mind.known_people))
			player_mind.known_people[new_name] = player_mind.known_people[real_name]
			player_mind.known_people.Remove(real_name)

/mob/living/carbon/human/restrained(ignore_grab = TRUE)
	. = ((wear_armor && wear_armor.breakouttime) || ..())

/mob/living/carbon/human/check_language_hear(language)
	if(!language)
		return
	if(wear_neck)
		if(istype(wear_neck, /obj/item/clothing/neck/roguetown/talkstone))
			return TRUE
	if(!has_language(language))
		if(has_flaw(/datum/charflaw/paranoid))
			add_stress(/datum/stressevent/paratalk)


/mob/living/carbon/human/canBeHandcuffed()
	if(get_num_arms(FALSE) >= 2)
		return TRUE
	else
		return FALSE

//gets assignment from ID or ID inside PDA or PDA itself
//Useful when player do something with computers
/mob/living/carbon/human/proc/get_assignment(if_no_id = "No id", if_no_job = "No job", hand_first = TRUE)
	return if_no_job

//gets name from ID or ID inside PDA or PDA itself
//Useful when player do something with computers
/mob/living/carbon/human/proc/get_authentification_name(if_no_id = "Unknown")
	return if_no_id

//repurposed proc. Now it combines get_id_name() and get_face_name() to determine a mob's name variable. Made into a separate proc as it'll be useful elsewhere
/mob/living/carbon/human/get_visible_name()
	var/face_name = get_face_name("")
	var/id_name = get_id_name("")
	if(name_override)
		return name_override
	if(face_name)
		if(id_name && (id_name != face_name))
			return "Unknown [(gender == FEMALE) ? "Woman" : "Man"]"
		return face_name
	if(id_name)
		return id_name
	if(HAS_TRAIT(src, TRAIT_ANONYMOUS))
		return "Unknown"
	var/list/d_list = get_mob_descriptors()
	var/trait_desc = "[capitalize(build_coalesce_description_nofluff(d_list, src, list(MOB_DESCRIPTOR_SLOT_TRAIT), "%DESC1%"))]"
	var/stature_desc = "[capitalize(build_coalesce_description_nofluff(d_list, src, list(MOB_DESCRIPTOR_SLOT_STATURE), "%DESC1%"))]"
	var/descriptor_name = "[trait_desc] [stature_desc]"
	if(descriptor_name != " ")
		return descriptor_name
	return "Unknown"

/mob/living/carbon/human/proc/has_active_ownership_mark()
	for(var/obj/item/bodypart/bodypart as anything in bodyparts)
		if(bodypart.enslavement_mark)
			return TRUE
	for(var/obj/item/organ/organ as anything in internal_organs)
		if(organ.enslavement_mark)
			return TRUE
	return FALSE

// For adding roundstart slavery mark, this has explicit fallbacks to ensure the owner is always the slaver. Does not apply to ownership marks after the fact
/mob/living/carbon/human/proc/update_owned_slave_trait()
	if(has_active_ownership_mark())
		ADD_TRAIT(src, TRAIT_OWNED_SLAVE, "ownership_mark")
	else
		// Clear all non-roundstart sources to avoid stale ownership flags from legacy source keys.
		REMOVE_TRAIT(src, TRAIT_OWNED_SLAVE, null)

/proc/get_current_slaver_owner()
	for(var/mob/living/carbon/human/slaver in GLOB.human_list)
		if(slaver.mind?.assigned_role == "Slaver")
			return slaver
	return null

/proc/is_slaver_owner(mob/living/owner)
	return istype(owner) && owner.mind?.assigned_role == "Slaver"

/mob/living/carbon/human/proc/apply_ownership_mark(mob/living/owner, branding_text = "", owner_name = null, use_slaver_fallback = TRUE)
	var/obj/item/bodypart/head/neck_bodypart = get_bodypart(BODY_ZONE_HEAD)
	if(!neck_bodypart)
		return FALSE

	var/mob/living/owner_to_use = owner
	if(use_slaver_fallback && !owner_to_use)
		owner_to_use = get_current_slaver_owner()

	var/owner_display_name = owner_name
	if(!length(owner_display_name))
		if(owner_to_use)
			owner_display_name = owner_to_use.real_name || owner_to_use.name
		else if(use_slaver_fallback)
			owner_display_name = "the Slaver"
		else
			owner_display_name = ""

	// Empty text only adds the mark, so a neck brand already there (e.g. from prefs) reads "<brand>, a mark of ownership"
	if(length(branding_text))
		neck_bodypart.branded_writing_on_neck = branding_text
	neck_bodypart.enslavement_mark = TRUE
	neck_bodypart.brand_owner_name = owner_display_name
	neck_bodypart.brand_owner = WEAKREF(owner_to_use)

	branded = TRUE
	update_owned_slave_trait()
	return TRUE

/mob/living/carbon/human/proc/update_ownership_marks_for_slaver(mob/living/owner)
	var/mob/living/owner_to_use = owner || get_current_slaver_owner()
	var/owner_display_name = owner_to_use ? (owner_to_use.real_name || owner_to_use.name) : "the Slaver"
	for(var/mob/living/carbon/human/slave in GLOB.human_list)
		if(slave == owner_to_use)
			continue
		for(var/obj/item/bodypart/bodypart as anything in slave.bodyparts)
			if(bodypart.enslavement_mark && (!bodypart.brand_owner?.resolve() || is_slaver_owner(bodypart.brand_owner.resolve()) || bodypart.brand_owner_name == "the Slaver" || !length(bodypart.brand_owner_name)))
				bodypart.brand_owner_name = owner_display_name
				bodypart.brand_owner = WEAKREF(owner_to_use)
		for(var/obj/item/organ/organ as anything in slave.internal_organs)
			if(organ.enslavement_mark && (!organ.brand_owner?.resolve() || is_slaver_owner(organ.brand_owner.resolve()) || organ.brand_owner_name == "the Slaver" || !length(organ.brand_owner_name)))
				organ.brand_owner_name = owner_display_name
				organ.brand_owner = WEAKREF(owner_to_use)

	return TRUE

/// Maps a brand slot label to list("holder", "text_var") on this mob, or null if the part or organ is missing. Shared by pref brands and the branding iron.
/mob/living/carbon/human/proc/get_brand_slot_data(slot)
	var/obj/item/holder
	var/text_var = "branded_writing"
	switch(slot)
		if("Head")
			holder = get_bodypart(BODY_ZONE_HEAD)
		if("Neck")
			holder = get_bodypart(BODY_ZONE_HEAD)
			if(!istype(holder, /obj/item/bodypart/head))
				return null
			text_var = "branded_writing_on_neck"
		if("Chest")
			holder = get_bodypart(BODY_ZONE_CHEST)
		if("Stomach")
			holder = get_bodypart(BODY_ZONE_CHEST)
			if(!istype(holder, /obj/item/bodypart/chest))
				return null
			text_var = "branded_writing_on_stomach"
		if("Hind")
			holder = get_bodypart(BODY_ZONE_CHEST)
			if(!istype(holder, /obj/item/bodypart/chest))
				return null
			text_var = "branded_writing_on_buttocks"
		if("Left Arm")
			holder = get_bodypart(BODY_ZONE_L_ARM)
		if("Right Arm")
			holder = get_bodypart(BODY_ZONE_R_ARM)
		if("Left Leg")
			holder = get_bodypart(BODY_ZONE_L_LEG)
		if("Right Leg")
			holder = get_bodypart(BODY_ZONE_R_LEG)
		if("Tauric Half")
			holder = get_bodypart(BODY_ZONE_TAUR)
		if("Breasts")
			holder = getorganslot(ORGAN_SLOT_BREASTS)
		if("Dick")
			holder = getorganslot(ORGAN_SLOT_PENIS)
		if("Vagina")
			holder = getorganslot(ORGAN_SLOT_VAGINA)
		if("Testes")
			holder = getorganslot(ORGAN_SLOT_TESTICLES)
	if(QDELETED(holder) || !(text_var in holder.vars))
		return null
	return list("holder" = holder, "text_var" = text_var)

/// Writes saved pref brands as old healed brands. Missing parts are skipped and existing brands are never overwritten.
/mob/living/carbon/human/proc/apply_pref_brands(list/brands)
	for(var/slot in brands)
		var/list/slot_data = get_brand_slot_data(slot)
		if(!slot_data)
			continue
		var/obj/item/holder = slot_data["holder"]
		var/text_var = slot_data["text_var"]
		if(length(holder.vars[text_var]))
			continue
		holder.vars[text_var] = brands[slot]
	branded = has_any_branding()

/// Recomputes whether any brand or ownership mark exists, for the cheap `branded` examine flag
/mob/living/carbon/human/proc/has_any_branding()
	for(var/obj/item/bodypart/bodypart as anything in bodyparts)
		if(length(bodypart.branded_writing) || bodypart.enslavement_mark)
			return TRUE
		if(istype(bodypart, /obj/item/bodypart/chest))
			var/obj/item/bodypart/chest/chest = bodypart
			if(length(chest.branded_writing_on_buttocks) || length(chest.branded_writing_on_stomach))
				return TRUE
		else if(istype(bodypart, /obj/item/bodypart/head))
			var/obj/item/bodypart/head/head = bodypart
			if(length(head.branded_writing_on_neck))
				return TRUE
	for(var/obj/item/organ/organ as anything in internal_organs)
		if(organ.enslavement_mark)
			return TRUE
		if(("branded_writing" in organ.vars) && length(organ.vars["branded_writing"]))
			return TRUE
	return FALSE

/mob/living/carbon/human/proc/get_active_ownership_brand_info()
	var/list/info = list("name" = "", "owner" = null)
	for(var/obj/item/bodypart/bodypart as anything in bodyparts)
		if(bodypart.enslavement_mark)
			if(length(bodypart.brand_owner_name))
				info["name"] = bodypart.brand_owner_name
				info["owner"] = bodypart.brand_owner?.resolve()
				return info
			if(!bodypart.brand_owner?.resolve())
				info["name"] = "the Slaver"
				info["owner"] = null
				return info
	for(var/obj/item/organ/organ as anything in internal_organs)
		if(organ.enslavement_mark)
			if(length(organ.brand_owner_name))
				info["name"] = organ.brand_owner_name
				info["owner"] = organ.brand_owner?.resolve()
				return info
			if(!organ.brand_owner?.resolve())
				info["name"] = "the Slaver"
				info["owner"] = null
				return info
	return info

//Returns "Unknown" if facially disfigured and real_name if not. Useful for setting name when Fluacided or when updating a human's name variable
/mob/living/carbon/human/proc/get_face_name(if_no_face="Unknown")
	if( wear_mask && (wear_mask.flags_inv&HIDEFACE) )	//Wearing a mask which hides our face, use id-name if possible
		return if_no_face
	if( head && (head.flags_inv&HIDEFACE) )
		return if_no_face		//Likewise for hats
	if( wear_neck && (wear_neck.flags_inv&HIDEFACE) )
		return if_no_face		//Likewise for hats
	if( istype(buckled, /obj/structure/bondage/gloryhole) ) // gloryhole buckled mobs should always remain masked/anonymous
		return if_no_face
	if( istype(src, /mob/living/carbon/human/species/skeleton)) //SPOOKY BONES
		return real_name
	var/obj/item/bodypart/O = get_bodypart(BODY_ZONE_HEAD)
	if( !O || (HAS_TRAIT(src, TRAIT_DISFIGURED) && !HAS_TRAIT(src, TRAIT_SCARRED)) || !real_name || (O.skeletonized && !mind?.has_antag_datum(/datum/antagonist/lich)))	//disfigured. use id-name if possible (but scarred people are still recognizable)
		return if_no_face
	return real_name

//gets name from ID or PDA itself, ID inside PDA doesn't matter
//Useful when player is being seen by other mobs
/mob/living/carbon/human/proc/get_id_name(if_no_id = "Unknown")
	. = if_no_id	//to prevent null-names making the mob unclickable
	return

/mob/living/carbon/human/IsAdvancedToolUser()
	if(HAS_TRAIT(src, TRAIT_MONKEYLIKE))
		return FALSE
	return TRUE//Humans can use guns and such

/mob/living/carbon/human/reagent_check(datum/reagent/R)
	return dna.species.handle_chemicals(R,src)
	// if it returns 0, it will run the usual on_mob_life for that reagent. otherwise, it will stop after running handle_chemicals for the species.


/mob/living/carbon/human/can_track(mob/living/user)
	if(istype(head, /obj/item/clothing/head))
		var/obj/item/clothing/head/hat = head
		if(hat.blockTracking)
			return 0

	return ..()

/mob/living/carbon/human/can_use_guns(obj/item/G)
	. = ..()
	if(G.trigger_guard == TRIGGER_GUARD_NORMAL)
		if(HAS_TRAIT(src, TRAIT_CHUNKYFINGERS) || HAS_TRAIT(src, TRAIT_GNARLYDIGITS))
			to_chat(src, span_warning("My meaty finger is much too large for the trigger guard!"))
			return FALSE
	if(HAS_TRAIT(src, TRAIT_NOGUNS))
		to_chat(src, span_warning("I can't bring myself to use a ranged weapon!"))
		return FALSE

/mob/living/carbon/human/get_policy_keywords()
	. = ..()
	. += "[dna.species.type]"

/mob/living/carbon/human/can_see_reagents()
	. = ..()
	if(.) //No need to run through all of this if it's already true.
		return
	if(isclothing(glasses) && (glasses.clothing_flags & SCAN_REAGENTS))
		return TRUE
	if(isclothing(head) && (head.clothing_flags & SCAN_REAGENTS))
		return TRUE
	if(isclothing(wear_mask) && (wear_mask.clothing_flags & SCAN_REAGENTS))
		return TRUE

/mob/living/carbon/human/get_punch_dmg()

	var/damage = UNARMED_DAMAGE_DEFAULT
	if(HAS_TRAIT(src, TRAIT_CIVILIZEDBARBARIAN))
		damage += UNARMED_DAMAGE_CIVILBARB

	var/used_str = STASTR

	if(domhand)
		used_str = get_str_arms(used_hand)

	if(used_str >= 11)
		var/strmod
		if(used_str > STRENGTH_SOFTCAP && !HAS_TRAIT(src, TRAIT_STRENGTH_UNCAPPED))
			strmod = ((STRENGTH_SOFTCAP - 10) * STRENGTH_MULT)
			strmod += ((used_str - STRENGTH_SOFTCAP) * STRENGTH_CAPPEDMULT)
		else
			strmod = ((used_str - 10) * STRENGTH_MULT)
		damage = damage + (damage * strmod)
	else if(used_str <= 9)
		damage = max(damage + (damage * ((10 - used_str) * 0.1)), 1)

	if(used_str <= 9)
		damage = max(damage - (damage * ((10 - used_str) * 0.1)), 1)

	var/obj/G = get_item_by_slot(SLOT_GLOVES)
	if(istype(G, /obj/item/clothing/gloves/roguetown))
		var/obj/item/clothing/gloves/roguetown/GL = G
		damage += GL.unarmed_bonus

	if(mind)
		if(mind.has_antag_datum(/datum/antagonist/werewolf))
			return 50

	damage += dna.species.punch_damage
	return damage

/mob/living/carbon/human/is_floor_hazard_immune()
	. = ..()
	if(dna?.species?.is_floor_hazard_immune(src))
		return TRUE


// this does more than marriage Technically
/mob/living/carbon/human/proc/MarryTo(mob/living/carbon/human/spouse, relation = "spouse")
	if(!ishuman(spouse))
		return null

	// Set basic spouse relationship
	if(relation == "spouse")
		spouse_mob = spouse
		spouse.spouse_mob = src

	// Handle family integration
	var/datum/heritage/primary_family = null
	//var/datum/heritage/secondary_family = null
	var/datum/family_member/primary_member = null
	var/datum/family_member/secondary_member = null

	// Determine which family takes precedence
	if(family_datum && !spouse.family_datum)
		// Spouse joins our family
		primary_family = family_datum
		primary_member = family_member_datum
		secondary_member = primary_family.CreateFamilyMember(spouse)

	else if(!family_datum && spouse.family_datum)
		// We join spouse's family
		primary_family = spouse.family_datum
		primary_member = spouse.family_member_datum
		secondary_member = primary_family.CreateFamilyMember(src)

	else if(family_datum && spouse.family_datum)
		// Both have families - keep separate but mark as married
		primary_family = family_datum
		primary_member = family_member_datum
		secondary_member = spouse.family_member_datum

	else
		// Neither has family - create new one
		primary_family = new /datum/heritage(src, null, null, spouse)
		SSfamilytree.families += primary_family
		primary_member = primary_family.founder
		secondary_member = primary_family.CreateFamilyMember(spouse)

	for(var/datum/family_member/member in list(primary_member, secondary_member))
		if(primary_family.housename && member?.person && member.person.take_house_name && (relation == "spouse" || relation == "sibling" || relation == "parent") && member.family == primary_family && (member != primary_member || member == primary_family.founder) && !findtext(member.person.real_name, trim(primary_family.housename)))
			member.person.TakeHouseName(primary_family.housename)

	// Add spouse relationship in family system
	if(primary_member && secondary_member && primary_family)
		switch(relation)
			if("spouse")
				primary_family.MarryMembers(primary_member, secondary_member)
			if("sibling")
				family_member_datum.AddSibling(spouse.family_member_datum)
				if(!length(dna.species.race_groups & spouse.dna.species.race_groups))
					secondary_member.adoption_status = TRUE
				to_chat(src, span_love("[spouse.real_name] is now my sibling."))
				to_chat(spouse, span_love("[real_name] is now my sibling."))
			if("parent")
				family_member_datum.AddChild(spouse.family_member_datum)
				if(!length(dna.species.race_groups & spouse.dna.species.race_groups))
					spouse.family_member_datum.adoption_status = TRUE
				to_chat(src, span_love("[spouse.real_name] is now my offspring."))
				to_chat(spouse, span_love("[real_name] is now my parent."))
			if("lover", "friend", "cousin")
				family_member_datum.other_relations[spouse.family_member_datum] = relation
				spouse.family_member_datum.other_relations[family_member_datum] = relation
				if(relation == "lover")
					family_member_datum.lover = spouse.family_member_datum
					spouse.family_member_datum.lover = family_member_datum
				mind?.i_know_person(spouse)
				spouse.mind?.i_know_person(src)
				to_chat(src, span_love("[spouse.real_name] is now my [relation]."))
				to_chat(spouse, span_love("[real_name] is now my [relation]."))

	return primary_family

/mob/living/carbon/human/proc/undo_invisibility()
	animate(src, alpha = initial(alpha), time = 1 SECONDS, easing = EASE_IN)
	addtimer(CALLBACK(src, PROC_REF(regenerate_icons)), 1)
	sneak_faded = FALSE
	rogue_sneaking = FALSE

/mob/living/carbon/human/proc/do_invisibility(timeinvis)
	animate(src, alpha = 0, time = 0 SECONDS, easing = EASE_IN)
	src.mob_timers[MT_INVISIBILITY] = world.time + timeinvis
	addtimer(CALLBACK(src, TYPE_PROC_REF(/mob/living/carbon/human, undo_invisibility)), timeinvis)
	addtimer(CALLBACK(src, TYPE_PROC_REF(/atom/movable, visible_message), span_warning("[src] fades back into view."), span_notice("You become visible again.")), timeinvis)

/mob/living/carbon/human/proc/create_walk_to(duration, mob/living/walk_to)
	ADD_TRAIT(src, TRAIT_MOVEMENT_BLOCKED, VAMPIRE_TRAIT)
	walk_to_target = walk_to
	walk_to_duration = duration
	walk_to_steps_taken = 0
	walk_to_last_pos = get_turf(src)
	walk_to_cached_path = null

	// Start the walking process
	walk_to_caster()
	addtimer(CALLBACK(src, PROC_REF(remove_walk_to_trait)), 10 SECONDS)

/mob/living/carbon/human/proc/walk_to_caster()
	if(!walk_to_target || walk_to_steps_taken >= walk_to_duration)
		remove_walk_to_trait()
		return

	if(can_frenzy_move())
		var/turf/current_pos = get_turf(src)
		var/turf/target_pos = get_turf(walk_to_target)

		// Only regenerate path if we've moved to a different position or don't have a cached path
		if(!walk_to_cached_path || walk_to_last_pos != current_pos)
			walk_to_cached_path = get_path_to(src, target_pos, TYPE_PROC_REF(/turf, Heuristic_cardinal_3d), 33, 250, 1)
			walk_to_last_pos = current_pos

		var/moved = FALSE

		if(length(walk_to_cached_path))
			walk(src, 0) // Stop any existing walk
			set_glide_size(DELAY_TO_GLIDE_SIZE(total_multiplicative_slowdown()))
			step_to(src, walk_to_cached_path[1], 0)
			face_atom(walk_to_target)

			walk_to_cached_path.Cut(1, 2)
			moved = TRUE
		else
			walk_towards(src, walk_to_target, 0, total_multiplicative_slowdown())
			moved = TRUE

		if(moved)
			walk_to_steps_taken++

	addtimer(CALLBACK(src, PROC_REF(walk_to_caster)), total_multiplicative_slowdown())

/mob/living/carbon/human/proc/remove_walk_to_trait()
	REMOVE_TRAIT(src, TRAIT_MOVEMENT_BLOCKED, VAMPIRE_TRAIT)
	walk(src, 0) // Stop any walking
	walk_to_target = null
	walk_to_duration = 0
	walk_to_steps_taken = 0
	walk_to_last_pos = null
	walk_to_cached_path = null


/mob/living/carbon/human/proc/ReturnRelation(mob/living/carbon/human/stranger)
	return family_datum.ReturnRelation(src, stranger)


/mob/living/carbon/human/proc/social_rank_color()
	if(HAS_TRAIT(src, TRAIT_NOBLE) && social_rank < 4)
		social_rank = SOCIAL_RANK_MINOR_NOBLE
	switch(social_rank)
		if(SOCIAL_RANK_PEASANT)
			return "#91733B"
		if(SOCIAL_RANK_YEOMAN)
			return "#B1892A"
		if(SOCIAL_RANK_MINOR_NOBLE)
			return "#D09F19"
		if(SOCIAL_RANK_NOBLE)
			return "#ECB20A"
		if(SOCIAL_RANK_ROYAL)
			return "#FFBF00"
	return "#725D4C"

/mob/living/carbon/human/proc/TakeHouseName(housename)
	var/old_name = real_name
	var/first_name = real_name
	var/space = findlasttext(real_name, " ")
	if(space && !(copytext(real_name, 1, space) in GLOB.name_titles))
		first_name = copytext(real_name, 1, space)
	real_name = "[first_name] [trim(housename)]"
	name = real_name
	to_chat(src, span_notice("I am now known as [real_name]."))
	for(var/mob/living/carbon/human/M in GLOB.human_list)
		if(M.mind?.known_people?[old_name])
			M.mind.known_people -= old_name
			mind?.person_knows_me(M.mind)
