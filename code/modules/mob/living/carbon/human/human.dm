#ifdef MATURESERVER
/mob/living/carbon/human/MiddleClick(mob/user, params)
	..()
	if(!user)
		return
	var/obj/item/held_item = user.get_active_held_item()
	if(held_item && (user.zone_selected == BODY_ZONE_PRECISE_MOUTH))
		if(held_item.get_sharpness() && held_item.wlength == WLENGTH_SHORT)
			if(has_stubble)
				if(user == src)
					user.visible_message("<span class='danger'>[user] starts to shave [user.p_their()] stubble with [held_item].</span>")
				else
					user.visible_message("<span class='danger'>[user] starts to shave [src]'s stubble with [held_item].</span>")
				if(do_after(user, 50, needhand = 1, target = src))
					has_stubble = FALSE
				else
					held_item.melee_attack_chain(user, src, params)
			else if(facial_hairstyle != "None")
				if(user == src)
					user.visible_message("<span class='danger'>[user] starts to shave [user.p_their()] facehairs with [held_item].</span>")
				else
					user.visible_message("<span class='danger'>[user] starts to shave [src]'s facehairs with [held_item].</span>")
				if(do_after(user, 50, needhand = 1, target = src))
					facial_hairstyle = "None"
					record_round_statistic(STATS_BEARDS_SHAVED)
					if(dna?.species)
						if(dna.species.id == "dwarf")
							add_stress(/datum/stressevent/dwarfshaved)
				else
					held_item.melee_attack_chain(user, src, params)
		return
	if(get_num_arms(FALSE) < 1)
		return
	if(user.zone_selected == BODY_ZONE_PRECISE_GROIN)
		if(get_location_accessible(src, BODY_ZONE_PRECISE_GROIN, skipundies = TRUE))
			if(!underwear)
				modular_handle_chastity_middleclick_strip(user)
				return
			src.visible_message(span_notice("[user] begins to take off [(src==user)?" ":"[src]'s"][underwear]..."))
			if(do_after(user, 30, needhand = 1, target = src))
				var/obj/item/bodypart/chest = get_bodypart(BODY_ZONE_CHEST)
				var/obj/item/undies/undies = underwear
				underwear = null
				undies.forceMove(get_turf(src))
				user.put_in_hands(undies)
				chest.remove_bodypart_feature(undies.undies_feature)
			return
	if((user.zone_selected == BODY_ZONE_L_LEG) || (user.zone_selected == BODY_ZONE_R_LEG))
		if(get_location_accessible(src, BODY_ZONE_PRECISE_GROIN, skipundies = TRUE))
			if(!legwear_socks)
				return
			src.visible_message(span_notice("[user] begins to take off [(src==user)?" ":"[src]'s"][legwear_socks]..."))
			if(do_after(user, 30, needhand = 1, target = src))
				var/obj/item/bodypart/chest = get_bodypart(BODY_ZONE_CHEST)
				var/obj/item/legwears/legwears = legwear_socks
				legwear_socks = null
				legwears.forceMove(get_turf(src))
				user.put_in_hands(legwears)
				chest.remove_bodypart_feature(legwears.legwears_feature)
			return
	if(HAS_TRAIT(src, TRAIT_PONYGIRL_RIDEABLE))
		var/mob/living/livinguser = user
		user.visible_message(span_notice("[livinguser] is trying to mount [src]..."))
		if(!do_after(livinguser, 15, target = src))
			return
		if(!istype(livinguser))
			return
		if(livinguser.incapacitated())
			return
		if(livinguser.restrained())
			return
		if(livinguser.mobility_flags & (MOBILITY_MOVE|MOBILITY_STAND) != (MOBILITY_MOVE|MOBILITY_STAND))
			return
		if(!can_buckle)
			return
		if(buckled_mobs?.len)
			return
		if(!buckle_mob(user, TRUE, FALSE))
			return
		return TRUE
#endif

/mob/living/carbon/human/Initialize(mapload)
#ifdef MATURESERVER
	sexcon = new /datum/sex_controller(src)
#endif
	add_verb(src, /mob/living/proc/lay_down)
	RegisterSignal(src, list(SIGNAL_ADDTRAIT(TRAIT_PONYGIRL_RIDEABLE), SIGNAL_REMOVETRAIT(TRAIT_PONYGIRL_RIDEABLE)), PROC_REF(update_rider_steering_verb))
	update_rider_steering_verb()

	icon_state = ""		//Remove the inherent human icon that is visible on the map editor. We're rendering ourselves limb by limb, having it still be there results in a bug where the basic human icon appears below as south in all directions and generally looks nasty.

	//initialize limbs first
	create_bodyparts()

	setup_human_dna()
	setup_species()

	//initialise organs
	create_internal_organs() //most of it is done in set_species now, this is only for parent call
	physiology = new()

	. = ..()

	RegisterSignal(src, COMSIG_COMPONENT_CLEAN_ACT, PROC_REF(clean_blood))
	RegisterSignal(src, SIGNAL_ADDTRAIT(TRAIT_KEENEARS), PROC_REF(on_keen_ears_trait_changed))
	RegisterSignal(src, SIGNAL_REMOVETRAIT(TRAIT_KEENEARS), PROC_REF(on_keen_ears_trait_changed))
	RegisterSignal(src, SIGNAL_ADDTRAIT(TRAIT_DECEIVING_MEEKNESS), PROC_REF(on_guarded_gained))
	RegisterSignal(src, SIGNAL_REMOVETRAIT(TRAIT_DECEIVING_MEEKNESS), PROC_REF(on_guarded_lost))
	RegisterSignal(src, list(SIGNAL_ADDTRAIT(TRAIT_ANONYMOUS), SIGNAL_REMOVETRAIT(TRAIT_ANONYMOUS)), PROC_REF(on_anonymous_changed))
	AddComponent(/datum/component/personal_crafting)
	AddComponent(/datum/component/footstep, footstep_type, 1, 2)
	GLOB.human_list += src
	unarmed_special = new /datum/special_intent/upper_cut()
	update_tongue_noise_verbs()
	update_keen_ears_verb()

/mob/living/carbon/human/proc/on_keen_ears_trait_changed(datum/source, trait)
	SIGNAL_HANDLER
	update_keen_ears_verb()

/mob/living/carbon/human/proc/update_keen_ears_verb()
	var/verb_path = /mob/living/carbon/human/verb/toggle_keen_ears_ic
	remove_verb(src, verb_path)
	if(HAS_TRAIT(src, TRAIT_KEENEARS))
		add_verb(src, verb_path)

/mob/living/carbon/human/proc/toggle_keen_ears()
	if(!HAS_TRAIT(src, TRAIT_KEENEARS))
		to_chat(src, span_warning("I do not possess keen ears."))
		return FALSE
	keen_ears_disabled = !keen_ears_disabled
	if(keen_ears_disabled)
		to_chat(src, span_notice("Your keen ears are now dulled."))
	else
		to_chat(src, span_notice("Your keen ears are now sharp again."))
	return !keen_ears_disabled

/mob/living/carbon/human/verb/toggle_keen_ears_ic()
	set name = "Toggle Keen Ears"
	set category = "IC"
	toggle_keen_ears()

/mob/living/carbon/human/verb/relationship_board()
	set name = "Relationship Board"
	set category = "IC"
	if(!client)
		return
	client.prefs.open_preferences_window(src, "character", "Relationships")

/mob/living/carbon/human/ZImpactDamage(turf/T, levels)
	var/obj/item/bodypart/affecting
	var/dam = levels * rand(10,50)
	add_stress(/datum/stressevent/felldown)
	record_round_statistic(STATS_MOAT_FALLERS, -1)
	record_round_statistic(STATS_ANKLES_BROKEN)
	var/chat_message
	switch(rand(1,4))
		if(1)
			affecting = get_bodypart(pick(BODY_ZONE_R_LEG, BODY_ZONE_L_LEG))
			chat_message = span_danger("I fall on my [affecting]!")
		if(2)
			affecting = get_bodypart(pick(BODY_ZONE_R_ARM, BODY_ZONE_L_ARM))
			chat_message = span_danger("I fall on my arm!")
		if(3)
			affecting = get_bodypart(BODY_ZONE_CHEST)
			chat_message = span_danger("I fall flat! I'm winded!")
			emote("gasp")
			adjustOxyLoss(50)
		if(4)
			affecting = get_bodypart(BODY_ZONE_HEAD)
			chat_message = span_danger("I fall on my head!")
	if(affecting && apply_damage(dam, BRUTE, affecting, run_armor_check(affecting, "blunt", damage = dam)))
		update_damage_overlays()
		if(levels >= 1)
			//absurd damage to guarantee a crit
			affecting.try_crit(BCLASS_TWIST, 300)

	if(chat_message)
		to_chat(src, chat_message)

	AdjustKnockdown(levels * 15)

/mob/living/carbon/human/proc/setup_species()
	if(dna.species)
		set_species(dna.species.type)

/mob/living/carbon/human/proc/setup_human_dna()
	//initialize dna. for spawned humans; overwritten by other code
	create_dna(src)
	randomize_human(src)
	dna.initialize_dna()

/mob/living/carbon/human/Destroy()
	QDEL_NULL(unarmed_special)
	if(SScity_assembly?.is_alderman(src))
		var/departing_name = real_name
		var/departing_job = job
		SScity_assembly.demote_alderman("Alderman's mob was deleted")
		SScity_assembly.notify_alderman_lost_ref(departing_name, departing_job, "disconnected")
	QDEL_NULL(sexcon)
	STOP_PROCESSING(SShumannpc, src)
	QDEL_NULL(physiology)
	QDEL_NULL(sunder_light_obj)
	QDEL_NULL(devotion)
	GLOB.human_list -= src
	SSfamilytree.viable_spouses -= src
	if(current_fellowship)
		current_fellowship.remove_member(src, reason = FELLOWSHIP_REASON_DESTROYED)
		current_fellowship = null
	if(length(incoming_fellowship_invites))
		for(var/datum/weakref/W as anything in incoming_fellowship_invites)
			var/datum/fellowship/F = W.resolve()
			if(F)
				F.remove_pending_invite(real_name)
		incoming_fellowship_invites.Cut()
	var/mob/living/carbon/human/spouse = spouse_mob
	spouse_mob = null
	if(istype(spouse) && spouse.spouse_mob == src)
		spouse.spouse_mob = null
		if(spouse.spouse_indicator)
			spouse.client?.images -= spouse.spouse_indicator
			spouse.spouse_indicator = null
	if(spouse_indicator)
		client?.images -= spouse_indicator
		spouse_indicator = null
	. = ..()
	// after the parent chain, or damage overlay updates during it put us straight back in
	STOP_PROCESSING(SSdamoverlays, src)

/mob/living/carbon/human/get_stats_tab_items()
	. = ..()
	if(get_vampire_generation())
		. += "Vitae: [bloodpool]"

/mob/living/carbon/human/get_status_tab_items()
	. = ..()
	if(mind)
		if((mind.assigned_role == "Shepherd") || (mind.assigned_role == "Inquisitor"))
			. += "Confessions sent: [GLOB.confessors.len]"

/mob/living/carbon/human/show_inv(mob/user)
	user.set_machine(src)
	var/list/obscured = check_obscured_slots()
	var/list/dat = list()

	dat += "<table>"

	if(handcuffed)
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_HANDCUFFED]'>Remove [handcuffed]</A></td></tr>"
	if(legcuffed)
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_LEGCUFFED]'>Remove [legcuffed]</A></td></tr>"

	dat += "<tr><td><hr></td></tr>"

	for(var/i in 1 to held_items.len)
		var/obj/item/I = get_item_for_held_index(i)
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_HANDS];hand_index=[i]'>[(I && !(I.item_flags & ABSTRACT)) ? I : "<font color=grey>[get_held_index_name(i)]</font>"]</a></td></tr>"

	dat += "<tr><td><hr></td></tr>"

//	if(has_breathable_mask && istype(back, /obj/item/tank))
//		dat += "&nbsp;<A href='?src=[REF(src)];internal=[SLOT_BACK]'>[internal ? "Disable Internals" : "Set Internals"]</A>"

//	dat += "<tr><td><B>HEAD</B></td></tr>"

	//head
	if(SLOT_HEAD in obscured)
		dat += "<tr><td><font color=grey>Obscured</font></td></tr>"
	else
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_HEAD]'>[(head && !(head.item_flags & ABSTRACT)) ? head : "<font color=grey>Head</font>"]</A></td></tr>"

	if(SLOT_WEAR_MASK in obscured)
		dat += "<tr><td><font color=grey>Obscured</font></td></tr>"
	else
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_WEAR_MASK]'>[(wear_mask && !(wear_mask.item_flags & ABSTRACT)) ? wear_mask : "<font color=grey>Mask</font>"]</A></td></tr>"

	if(SLOT_MOUTH in obscured)
		dat += "<tr><td><font color=grey>Obscured</font></td></tr>"
	else
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_MOUTH]'>[(mouth && !(mouth.item_flags & ABSTRACT)) ? mouth : "<font color=grey>Mouth</font>"]</A></td></tr>"

	if(SLOT_NECK in obscured)
		dat += "<tr><td><font color=grey>Obscured</font></td></tr>"
	else
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_NECK]'>[(wear_neck && !(wear_neck.item_flags & ABSTRACT)) ? wear_neck : "<font color=grey>Neck</font>"]</A></td></tr>"

	dat += "<tr><td><hr></td></tr>"

//	dat += "<tr><td><B>BACK</B></td></tr>"

	if(SLOT_CLOAK in obscured)
		dat += "<tr><td><font color=grey>Obscured</font></td></tr>"
	else
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_CLOAK]'>[(cloak && !(cloak.item_flags & ABSTRACT)) ? cloak : "<font color=grey>Cloak</font>"]</A></td></tr>"

	if(SLOT_BACK_R in obscured)
		dat += "<tr><td><font color=grey>Obscured</font></td></tr>"
	else
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_BACK_R]'>[(backr && !(backr.item_flags & ABSTRACT)) ? backr : "<font color=grey>Back</font>"]</A></td></tr>"

	if(SLOT_BACK_L in obscured)
		dat += "<tr><td><font color=grey>Obscured</font></td></tr>"
	else
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_BACK_L]'>[(backl && !(backl.item_flags & ABSTRACT)) ? backl : "<font color=grey>Back</font>"]</A></td></tr>"

	dat += "<tr><td><hr></td></tr>"

//	dat += "<tr><td><B>TORSO</B></td></tr>"

	if(SLOT_ARMOR in obscured)
		dat += "<tr><td><font color=grey>Obscured</font></td></tr>"
	else
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_ARMOR]'>[(wear_armor && !(wear_armor.item_flags & ABSTRACT)) ? wear_armor : "<font color=grey>Armor</font>"]</A></td></tr>"

	if(SLOT_SHIRT in obscured)
		dat += "<tr><td><font color=grey>Obscured</font></td></tr>"
	else
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_SHIRT]'>[(wear_shirt && !(wear_shirt.item_flags & ABSTRACT)) ? wear_shirt : "<font color=grey>Shirt</font>"]</A></td></tr>"

	if(SLOT_GLOVES in obscured)
		dat += "<tr><td><font color=grey>Obscured</font></td></tr>"
	else
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_GLOVES]'>[(gloves && !(gloves.item_flags & ABSTRACT)) ? gloves : "<font color=grey>Gloves</font>"]</A></td></tr>"

	if(SLOT_RING in obscured)
		dat += "<tr><td><font color=grey>Obscured</font></td></tr>"
	else
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_RING]'>[(wear_ring && !(wear_ring.item_flags & ABSTRACT)) ? wear_ring : "<font color=grey>Ring</font>"]</A></td></tr>"

	if(SLOT_WRISTS in obscured)
		dat += "<tr><td><font color=grey>Obscured</font></td></tr>"
	else
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_WRISTS]'>[(wear_wrists && !(wear_wrists.item_flags & ABSTRACT)) ? wear_wrists : "<font color=grey>Wrists</font>"]</A></td></tr>"

	dat += "<tr><td><hr></td></tr>"

//	dat += "<tr><td><B>WAIST</B></td></tr>"

	if(SLOT_BELT in obscured)
		dat += "<tr><td><font color=grey>Obscured</font></td></tr>"
	else
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_BELT]'>[(belt && !(belt.item_flags & ABSTRACT)) ? belt : "<font color=grey>Belt</font>"]</A></td></tr>"

	if(SLOT_BELT_R in obscured)
		dat += "<tr><td><font color=grey>Obscured</font></td></tr>"
	else
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_BELT_R]'>[(beltr && !(beltr.item_flags & ABSTRACT)) ? beltr : "<font color=grey>Hip</font>"]</A></td></tr>"

	if(SLOT_BELT_L in obscured)
		dat += "<tr><td><font color=grey>Obscured</font></td></tr>"
	else
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_BELT_L]'>[(beltl && !(beltl.item_flags & ABSTRACT)) ? beltl : "<font color=grey>Hip</font>"]</A></td></tr>"

	dat += "<tr><td><hr></td></tr>"

//	dat += "<tr><td><B>LEGS</B></td></tr>"

	if(SLOT_PANTS in obscured)
		dat += "<tr><td><font color=grey>Obscured</font></td></tr>"
	else
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_PANTS]'>[(wear_pants && !(wear_pants.item_flags & ABSTRACT)) ? wear_pants : "<font color=grey>Trousers</font>"]</A></td></tr>"

	if(SLOT_SHOES in obscured)
		dat += "<tr><td><font color=grey>Obscured</font></td></tr>"
	else
		dat += "<tr><td><A href='?src=[REF(src)];item=[SLOT_SHOES]'>[(shoes && !(shoes.item_flags & ABSTRACT)) ? shoes : "<font color=grey>Boots</font>"]</A></td></tr>"

	dat += "<tr><td><hr></td></tr>"

#ifdef MATURESERVER
	if(get_location_accessible(src, BODY_ZONE_PRECISE_GROIN, skipundies = TRUE))
		dat += "<tr><td><BR><B>Underwear:</B> <A href='?src=[REF(src)];undiesthing=1'>[!underwear ? "Nothing" : "Remove"]</A></td></tr>"
	dat += "<tr><td><hr></td></tr>"
	if(get_location_accessible(src, BODY_ZONE_PRECISE_GROIN, skipundies = TRUE))
		dat += "<tr><td><BR><B>Legwear:</B> <A href='?src=[REF(src)];legwearsthing=1'>[!legwear_socks ? "Nothing" : "Remove"]</A></td></tr>"
		var/chastity_row = modular_strippanel_chastity_row()
		if(chastity_row)
			dat += "<tr><td><hr></td></tr>"
			dat += chastity_row
#endif

	dat += {"</table>"}

	var/datum/browser/popup = new(user, "mob[REF(src)]", "[src]", 220, 690)
	popup.set_content(dat.Join())
	popup.open()

// called when something steps onto a human
// this could be made more general, but for now just handle mulebot
/mob/living/carbon/human/Crossed(atom/movable/AM)
	. = ..()
	spreadFire(AM)

/mob/living/carbon/human/proc/canUseHUD()
	return (mobility_flags & MOBILITY_USE)

/mob/living/carbon/human/can_inject(mob/user, error_msg, target_zone, penetrate_thick = 0)
	. = 1 // Default to returning true.
	if(user && !target_zone)
		target_zone = user.zone_selected
	if(HAS_TRAIT(src, TRAIT_PIERCEIMMUNE))
		. = 0
	// If targeting the head, see if the head item is thin enough.
	// If targeting anything else, see if the wear suit is thin enough.
	if (!penetrate_thick)
		if(above_neck(target_zone))
			if(head && istype(head, /obj/item/clothing))
				var/obj/item/clothing/CH = head
				if (CH.clothing_flags & THICKMATERIAL)
					. = 0
		else
			if(wear_armor && istype(wear_armor, /obj/item/clothing))
				var/obj/item/clothing/CS = wear_armor
				if (CS.clothing_flags & THICKMATERIAL)
					. = 0
	if(!. && error_msg && user)
		// Might need re-wording.
		to_chat(user, span_alert("There is no exposed flesh or thin material [above_neck(target_zone) ? "on [p_their()] head" : "on [p_their()] body"]."))

//Used for new human mobs created by cloning/constructing/podding
/mob/living/carbon/human/proc/set_cloned_appearance()
	if(gender == MALE)
		facial_hairstyle = "Full Beard"
	else
		facial_hairstyle = "Shaved"
	hairstyle = pick("Bedhead", "Bedhead 2", "Bedhead 3")
	queue_icon_update(PENDING_UPDATE_BODY_REDRAW)

/mob/living/carbon/human/proc/do_cpr(mob/living/carbon/C)
	CHECK_DNA_AND_SPECIES(C)

	if(C.stat == DEAD || (HAS_TRAIT(C, TRAIT_FAKEDEATH)))
		to_chat(src, span_warning("[C.name] is dead!"))
		return
	if(is_mouth_covered())
		to_chat(src, span_warning("Remove your mask first!"))
		return 0
	if(C.is_mouth_covered())
		to_chat(src, span_warning("Remove [p_their()] mask first!"))
		return 0

	if(C.cpr_time < world.time + 30)
		visible_message(span_notice("[src] is trying to perform CPR on [C.name]!"), \
						span_notice("I try to perform CPR on [C.name]... Hold still!"))
		if(!do_mob(src, C))
			to_chat(src, span_warning("I fail to perform CPR on [C]!"))
			return 0

		var/they_breathe = !HAS_TRAIT(C, TRAIT_NOBREATH)
		var/they_lung = C.getorganslot(ORGAN_SLOT_LUNGS)

		if(C.health > C.crit_threshold)
			return

		src.visible_message(span_notice("[src] performs CPR on [C.name]!"), span_notice("I perform CPR on [C.name]."))
		C.cpr_time = world.time
		log_combat(src, C, "CPRed")

		if(they_breathe && they_lung)
			var/suff = min(C.getOxyLoss(), 7)
			C.adjustOxyLoss(-suff)
			C.updatehealth()
			to_chat(C, span_unconscious("I feel a breath of fresh air enter your lungs... It feels good..."))
		else if(they_breathe && !they_lung)
			to_chat(C, span_unconscious("I feel a breath of fresh air... but you don't feel any better..."))
		else
			to_chat(C, span_unconscious("I feel a breath of fresh air... which is a sensation you don't recognise..."))

/mob/living/carbon/human/cuff_resist(obj/item/I)
	if(..())
		dropItemToGround(I)

/mob/living/carbon/human/proc/clean_blood(datum/source, strength)
	if(strength < CLEAN_STRENGTH_BLOOD)
		return
	if(gloves)
		if(SEND_SIGNAL(gloves, COMSIG_COMPONENT_CLEAN_ACT, CLEAN_STRENGTH_BLOOD))
			update_inv_gloves()
	else
		if(bloody_hands)
			bloody_hands = 0
			update_inv_gloves()

//Turns a mob black, flashes a skeleton overlay
//Just like a cartoon!
/mob/living/carbon/human/proc/electrocution_animation(anim_duration)
	//Handle mutant parts if possible
	if(dna && dna.species)
		add_atom_colour("#000000", TEMPORARY_COLOUR_PRIORITY)
		var/static/mutable_appearance/electrocution_skeleton_anim
		if(!electrocution_skeleton_anim)
			electrocution_skeleton_anim = mutable_appearance(icon, "electrocuted_base")
			electrocution_skeleton_anim.appearance_flags |= RESET_COLOR|KEEP_APART
		add_overlay(electrocution_skeleton_anim)
		addtimer(CALLBACK(src, PROC_REF(end_electrocution_animation), electrocution_skeleton_anim), anim_duration)

	else //or just do a generic animation
		flick_overlay_view(image(icon,src,"electrocuted_generic",ABOVE_MOB_LAYER), src, anim_duration)

/mob/living/carbon/human/proc/end_electrocution_animation(mutable_appearance/MA)
	remove_atom_colour(TEMPORARY_COLOUR_PRIORITY, "#000000")
	cut_overlay(MA)

/mob/living/carbon/human/canUseTopic(atom/movable/M, be_close=FALSE, no_dexterity=FALSE, no_tk=FALSE)
	if(!(mobility_flags & MOBILITY_UI))
		to_chat(src, span_warning("I can't do that right now!"))
		return FALSE
	if(incapacitated())
		to_chat(src, span_warning("I can't do that right now!"))
		return FALSE
	if(be_close && !in_range(M, src))
		to_chat(src, span_warning("I am too far away!"))
		return FALSE
	return TRUE

/mob/living/carbon/human/resist_restraints()
	if(wear_armor && wear_armor.breakouttime)
		changeNext_move(CLICK_CD_BREAKOUT)
		last_special = world.time + CLICK_CD_BREAKOUT
		cuff_resist(wear_armor)
	else
		..()

/mob/living/carbon/human/replace_records_name(oldname,newname) // Only humans have records right now, move this up if changed.
	for(var/list/L in list(GLOB.data_core.general,GLOB.data_core.medical,GLOB.data_core.security,GLOB.data_core.locked))
		var/datum/data/record/R = find_record("name", oldname, L)
		if(R)
			R.fields["name"] = newname

/mob/living/carbon/human/get_total_tint()
	if(isdullahan(src))
		var/datum/species/dullahan/species = dna.species
		var/obj/item/bodypart/head/dullahan/user_head = species.my_head
		if(species.headless && user_head)
			var/obj/item/organ/dullahan_vision/vision = getorganslot(ORGAN_SLOT_HUD)

			if(vision && vision.viewing_head && user_head.eyes)
				. = user_head.eyes.tint
				remove_client_colour(/datum/client_colour/monochrome/blind/dullahan)
				clear_fullscreen("dullahan_body_vision")
			else if(vision && !vision.viewing_head && user_head.eyes)
				. = user_head.eyes.tint
				add_client_colour(/datum/client_colour/monochrome/blind/dullahan)
				overlay_fullscreen("dullahan_body_vision", /atom/movable/screen/fullscreen/curse)
			else
				. = INFINITY
				remove_client_colour(/datum/client_colour/monochrome/blind)
				clear_fullscreen("dullahan_body_vision")
			return

	. = ..()
	if(glasses)
		. += glasses.tint

/mob/living/carbon/human/update_tod_hud()
	if(!client || !hud_used)
		return
	if(hud_used.clock)
		hud_used.clock.update_icon()

/mob/living/carbon/human/update_health_hud()
	if(!hud_used)
		return
	if(dna.species.update_health_hud())
		return
	else
		update_blood_hud()

/*		if(hud_used.healthdoll)
			hud_used.healthdoll.cut_overlays()
			if(stat != DEAD)
				hud_used.healthdoll.icon_state = "healthdoll_OVERLAY"
				for(var/X in bodyparts)
					var/obj/item/bodypart/BP = X
					var/damage = BP.burn_dam + BP.brute_dam
					var/comparison = (BP.max_damage/5)
					var/icon_num = 0
					if(damage)
						icon_num = 1
					if(damage > (comparison))
						icon_num = 2
					if(damage > (comparison*2))
						icon_num = 3
					if(damage > (comparison*3))
						icon_num = 4
					if(damage > (comparison*4))
						icon_num = 5
					if(hal_screwyhud == SCREWYHUD_HEALTHY)
						icon_num = 0
					if(icon_num)
						hud_used.healthdoll.add_overlay(mutable_appearance('icons/mob/screen_gen.dmi', "[BP.body_zone][icon_num]"))
				for(var/t in get_missing_limbs()) //Missing limbs
					hud_used.healthdoll.add_overlay(mutable_appearance('icons/mob/screen_gen.dmi', "[t]6"))
				for(var/t in get_disabled_limbs()) //Disabled limbs
					hud_used.healthdoll.add_overlay(mutable_appearance('icons/mob/screen_gen.dmi', "[t]7"))
			else
				hud_used.healthdoll.icon_state = "healthdoll_DEAD"*/
		. = update_stamina_hud() || update_energy_hud() || update_temperature_hud()


/mob/living/carbon/human/proc/update_temperature_hud()
	if(isnull(hud_used?.temperature) || stat == DEAD)
		return FALSE
	if(bodytemperature >= BODYTEMP_NORMAL_MIN && bodytemperature <= BODYTEMP_NORMAL_MAX)
		hud_used.temperature.icon_state = "tempnormal"
	else if(bodytemperature < BODYTEMP_NORMAL_MIN && bodytemperature >= BODYTEMP_COLD_LEVEL_ONE_MAX)
		hud_used.temperature.icon_state = "tempcold"
	else if(bodytemperature < BODYTEMP_COLD_LEVEL_ONE_MAX)
		hud_used.temperature.icon_state = "tempverycold"
	else if(bodytemperature >= BODYTEMP_NORMAL_MAX && bodytemperature <= BODYTEMP_HEAT_LEVEL_ONE_MAX)
		hud_used.temperature.icon_state = "temphot"
	else if(bodytemperature > BODYTEMP_HEAT_LEVEL_ONE_MAX)
		hud_used.temperature.icon_state = "tempveryhot"
	var/atom/movable/screen/temperature/tempicon = hud_used.temperature
	var/turf/open/floor/F = loc
	if(isfloorturf(F) && F.heat)
		if(!tempicon.heated_tile)
			tempicon.heated_tile = TRUE
			tempicon.add_overlay("tempheated")
	else if(tempicon.heated_tile)
		tempicon.heated_tile = FALSE
		tempicon.cut_overlay("tempheated")

/mob/living/carbon/human/update_stamina_hud()
	if(!hud_used || stat == DEAD || !hud_used.stamina)
		return FALSE
	var/ratio = max_stamina ? (1 - (stamina / max_stamina)) : 0
	hud_used.stamina.set_meter_fill(ratio, "stam100", "stam20", "stam10")
	return TRUE

/mob/living/carbon/human/update_energy_hud()
	if(!hud_used || stat == DEAD || !hud_used.energy)
		return FALSE
	var/ratio = max_energy ? (energy / max_energy) : 0
	hud_used.energy.set_meter_fill(ratio, "energy100", "energy20", "energy10")
	return TRUE

/mob/living/carbon/human/update_blood_hud()
	if(!hud_used?.bloods)
		return FALSE
	var/bloodloss = ((BLOOD_VOLUME_NORMAL - blood_volume) / BLOOD_VOLUME_NORMAL) * 100

	var/toxloss = getToxLoss()
	var/oxyloss = getOxyLoss()
	var/painpercent = get_complex_pain() / pain_threshold
	painpercent = painpercent * 100

	var/usedloss = 0
	if(bloodloss > 0)
		usedloss = bloodloss

	var/toxoverlay = null
	var/oxyoverlay = null
	var/painoverlay = null
	if(usedloss <= 0)
		hud_used.bloods.icon_state = "dam0"
		if(toxloss > 0)
			switch(toxloss)
				if(1 to 20)
					toxoverlay = "toxloss20"
				if(21 to 49)
					toxoverlay = "toxloss40"
				if(50 to 79)
					toxoverlay = "toxloss60"
				if(80 to 99)
					toxoverlay = "toxloss80"
				if(100 to 999)
					toxoverlay = "toxloss100"

		if(oxyloss > 0)
			switch(oxyloss)
				if(1 to 20)
					oxyoverlay = "oxyloss20"
				if(21 to 49)
					oxyoverlay = "oxyloss40"
				if(50 to 79)
					oxyoverlay = "oxyloss60"
				if(80 to 99)
					oxyoverlay = "oxyloss80"
				if(100 to 999)
					oxyoverlay = "oxyloss100"
	else
		var/used = round(usedloss, 10)
		if(used <= 80)
			hud_used.bloods.icon_state = "dam[used]"
		else
			hud_used.bloods.icon_state = "damelse"
	if(painpercent > 0)
		switch(painpercent)
			if(1 to 29)
				painoverlay = "painloss20"
			if(30 to 59)
				painoverlay = "painloss40"
			if(60 to 79)
				painoverlay = "painloss60"
			if(80 to 99)
				painoverlay = "painloss80"
			if(100 to 999)
				painoverlay = "painloss100"
	var/atom/movable/screen/healths/blood/blood_hud = hud_used.bloods
	if(istype(blood_hud))
		blood_hud.update_indicator_states(toxoverlay, oxyoverlay, painoverlay)
	return TRUE

/mob/living/carbon/human/fully_heal(admin_revive = FALSE, break_restraints = FALSE)
	dna?.species.spec_fully_heal(src)
	if(admin_revive)
		regenerate_limbs()
		regenerate_organs()
	spill_embedded_objects()
	set_heartattack(FALSE)
	drunkenness = 0
	sunder_stacks = 0
	. = ..()
	mark_zone_selector_hud_dirty()

/mob/living/carbon/human/check_weakness(obj/item/weapon, mob/living/attacker)
	. = ..()
	if (dna && dna.species)
		. += dna.species.check_species_weakness(weapon, attacker)

/**
 * Whether this body is a temporary shell a player is piloting rather than their own.
 *
 * Currently the wildshape forms and werewolf. Both roots cover every shell and new forms are
 * subtypes, so they are caught without touching each species. The OOC card must never be captured
 * out of one or stamped onto one, see [/datum/mind/proc/transfer_to].
 */
/mob/living/carbon/human/proc/is_shapeshift_shell()
	return istype(src, /mob/living/carbon/human/species/wildshape) || istype(src, /mob/living/carbon/human/species/werewolf)

/mob/living/carbon/human/is_literate()
	if(mind)
		if(get_skill_level(/datum/skill/misc/reading) > 0)
			return TRUE
		else
			return FALSE
	return TRUE

/mob/living/carbon/human/can_hold_items()
	return TRUE

/mob/living/carbon/human/vomit(lost_nutrition = 10, blood = 0, stun = 1, distance = 0, message = 1, toxic = 0)
	if(blood && (NOBLOOD in dna.species.species_traits) && !HAS_TRAIT(src, TRAIT_TOXINLOVER))
		if(message)
			visible_message(span_warning("[src] dry heaves!"), \
							span_danger("I try to throw up, but there's nothing in your stomach!"))
		if(stun)
			Immobilize(200)
		return 1
	..()

/mob/living/carbon/human/vv_get_dropdown()
	. = ..()
	VV_DROPDOWN_OPTION("", "---------")
	VV_DROPDOWN_OPTION(VV_HK_REAPPLY_PREFS, "Reapply Preferences")
	VV_DROPDOWN_OPTION(VV_HK_SET_SPECIES, "Set Species")
	VV_DROPDOWN_OPTION(VV_HK_PURGE_PARTOF_SLOT, "Purge Part of Slot")
	VV_DROPDOWN_OPTION(VV_HK_PURGE_SLOT, "Purge Slot")

/mob/living/carbon/human/vv_do_topic(list/href_list)
	. = ..()
	if(href_list[VV_HK_PURGE_PARTOF_SLOT])
		if(!check_rights(R_SPAWN))
			return
		if(!client || !client.prefs)
			return
		if(alert(usr,"This will irreversibly purge an INDIVIDUAL PORTION of this slot. Is this what you want?","DON'T FATFINGER THIS","PURGE","Nevermind") == "PURGE")
			if(alert(usr,"The next prompt will not have a Nevermind option. Are you sure you want this?","ITS NOT REVERSIBLE","Yes","Nevermind") == "Yes")
				var/choice = alert(usr,"What would you like to purge?","ITS TOO LATE NOW","Flavor","Notes","Extra")
				if(choice)
					var/datum/mind/purge_mind = mind || last_mind
					purge_mind?.player_card?.vv_purge(choice)
					switch(choice)
						if("Flavor")
							flavortext = null
							nsfwflavortext = null
							ooc_extra_img = null
							ooc_extra_img_link = null
							nsfw_ooc_extra_img = null
							nsfw_ooc_extra_img_link = null
							client.prefs?.clear_profile_texts(list(/datum/preference/text/profile/long/flavor_text, /datum/preference/text/profile/long/nsfw_flavor_text))
							client.prefs?.ooc_extra_img = null
							client.prefs?.ooc_extra_img_link = null
							client.prefs?.nsfw_ooc_extra_img = null
							client.prefs?.nsfw_ooc_extra_img_link = null
						if("Notes")
							ooc_notes = null
							erpprefs = null
							client.prefs?.clear_profile_texts(list(/datum/preference/text/profile/long/ooc_notes, /datum/preference/text/profile/long/erp_preferences))
						if("Extra")
							ooc_extra = null
							song_artist = null
							song_title = null
							client.prefs?.clear_profile_texts(list(/datum/preference/text/profile/song_link, /datum/preference/text/profile/song_title, /datum/preference/text/profile/song_artist))
							img_gallery = list()
							nsfw_img_gallery = list()
							client.prefs?.img_gallery = list()
							client.prefs?.nsfw_img_gallery = list()
							client.prefs?.blocked_links = list()
						else
							return
					client.prefs?.save_preferences()
					client.prefs?.save_character()
					client.prefs?.refresh_character_gallery()

	if(href_list[VV_HK_PURGE_SLOT])
		if(!check_rights(R_SPAWN))
			return
		if(!client || !client.prefs)
			return
		if(alert(usr,"This will irreversibly purge this ENTIRE character's slot (flavor text, OOC notes, rumours, song, art)","PURGE","PURGE","Nevermind") == "PURGE")
			if(alert(usr,"This cannot be undone. Are you sure?","DON'T FATFINGER THIS","Yes","No") == "Yes")
				var/datum/mind/purge_mind = mind || last_mind
				purge_mind?.player_card?.vv_purge("All")
				flavortext = null
				nsfwflavortext = null
				ooc_extra_img = null
				ooc_extra_img_link = null
				nsfw_ooc_extra_img = null
				nsfw_ooc_extra_img_link = null
				erpprefs = null
				ooc_notes = null
				rumour = null
				noble_gossip = null
				ooc_extra = null
				song_artist = null
				song_title = null
				img_gallery = list()
				nsfw_img_gallery = list()
				if(client)
					client.prefs?.clear_profile_texts()
					client.prefs?.ooc_extra_img = null
					client.prefs?.ooc_extra_img_link = null
					client.prefs?.nsfw_ooc_extra_img = null
					client.prefs?.nsfw_ooc_extra_img_link = null
					client.prefs?.img_gallery = list()
					client.prefs?.nsfw_img_gallery = list()
					client.prefs?.blocked_links = list()
					client.prefs?.save_preferences()
					client.prefs?.save_character()
					client.prefs?.refresh_character_gallery()
					to_chat(usr, span_warn("Slot purged successfully."))
				else
					to_chat(usr, span_warn("Slot purged partially. (Client inaccessible -- likely disconnected)"))
	if(href_list[VV_HK_REAPPLY_PREFS])
		if(!check_rights(R_SPAWN))
			return
		admin_pref_refresh(usr)
	if(href_list[VV_HK_SET_SPECIES])
		if(!check_rights(R_SPAWN))
			return
		var/result = input(usr, "Please choose a new species","Species") as null|anything in GLOB.species_list
		if(result)
			var/newtype = GLOB.species_list[result]
			admin_ticket_log("[key_name_admin(usr)] has modified the bodyparts of [src] to [result]")
			set_species(newtype)

/mob/living/carbon/human/MouseDrop_T(atom/dragged, mob/living/user)
	if(istype(dragged, /mob/living))
		var/mob/living/target = dragged
		if(pulling == target && stat == CONSCIOUS)
			//If they dragged themselves and we're currently aggressively grabbing them try to piggyback (not on cmode)
			if(user == target && can_piggyback(target))
				if(cmode)
					to_chat(target, span_warning("[src] won't let you on!"))
					return FALSE
				piggyback(target)
				return TRUE
			//If you dragged them to you and you're aggressively grabbing try to carry them
			else if(user != target && can_be_firemanned(target))
				var/obj/G = get_active_held_item()
				if(G)
					if(istype(G, /obj/item/grabbing))
						fireman_carry(target)
						return TRUE
	else if(istype(dragged, /obj/item/bodypart/head/dullahan/))
		var/obj/item/bodypart/head/dullahan/item_head = dragged
		item_head.show_inv(user)
	. = ..()

//src is the user that will be carrying, target is the mob to be carried
/mob/living/carbon/human/proc/can_piggyback(mob/living/carbon/target)
	return (istype(target) && target.stat == CONSCIOUS)

/mob/living/carbon/human/proc/can_be_firemanned(mob/living/carbon/target)
	return (ishuman(target) && !(target.mobility_flags & MOBILITY_STAND))

/mob/living/carbon/human/get_mob_buckling_height(mob/seat)
	if(istype(seat, /mob/living/simple_animal))
		var/mob/living/simple_animal/animal_mount = seat
		if(animal_mount.GetComponent(/datum/component/riding))
			return 0
	return ..()

/mob/living/carbon/human/proc/fireman_carry(mob/living/carbon/target)
	var/carrydelay = 50 //if you have latex you are faster at grabbing

	var/backnotshoulder = FALSE
	if(r_grab && l_grab)
		if(r_grab.grabbed == target)
			if(l_grab.grabbed == target)
				backnotshoulder = TRUE

	if(can_be_firemanned(target) && !incapacitated(FALSE, TRUE))
		if(backnotshoulder)
			visible_message(span_notice("[src] starts lifting [target] onto their back.."))
		else
			visible_message(span_notice("[src] starts lifting [target] onto their shoulder.."))
		if(do_after(src, carrydelay, TRUE, target))
			//Second check to make sure they're still valid to be carried
			if(can_be_firemanned(target) && !incapacitated(FALSE, TRUE))
				buckle_mob(target, TRUE, TRUE, 90, 0, 0)
				return
	to_chat(src, span_warning("I fail to carry [target]."))

/mob/living/carbon/human/proc/piggyback(mob/living/carbon/target)
	if(can_piggyback(target))
		visible_message(span_notice("[target] starts to climb onto [src]..."))
		if(do_after(target, 15, target = src))
			if(can_piggyback(target))
				if(target.incapacitated(FALSE, TRUE) || incapacitated(FALSE, TRUE))
					to_chat(target, span_warning("I can't piggyback ride [src]."))
					return
				buckle_mob(target, TRUE, TRUE, FALSE, 0, 0)
	else
		to_chat(target, span_warning("I can't piggyback ride [src]."))

/mob/living/carbon/human/buckle_mob(mob/living/target, force = FALSE, check_loc = TRUE, lying_buckle = FALSE, hands_needed = 0, target_hands_needed = 0)
	if(!force)//humans are only meant to be ridden through piggybacking and special cases
		return
	if(!is_type_in_typecache(target, can_ride_typecache))
		target.visible_message(span_warning("[target] really can't seem to mount [src]..."))
		return
	if(HAS_TRAIT(src, TRAIT_PONYGIRL_RIDEABLE) && (IsKnockdown() || IsParalyzed() || IsUnconscious() || stat != CONSCIOUS))
		return FALSE
	buckle_lying = lying_buckle
	var/datum/component/riding/human/riding_datum = LoadComponent(/datum/component/riding/human)
	if(target_hands_needed)
		riding_datum.ride_check_rider_restrained = TRUE
	if(buckled_mobs && ((target in buckled_mobs) || (buckled_mobs.len >= max_buckled_mobs)) || buckled)
		return
	var/equipped_hands_self
	var/equipped_hands_target
	if(hands_needed)
		equipped_hands_self = riding_datum.equip_buckle_inhands(src, hands_needed, target)
	if(target_hands_needed)
		equipped_hands_target = riding_datum.equip_buckle_inhands(target, target_hands_needed)

	if(hands_needed || target_hands_needed)
		if(hands_needed && !equipped_hands_self)
			src.visible_message(span_warning("[src] can't get a grip on [target] because their hands are full!"),
				span_warning("I can't get a grip on [target] because your hands are full!"))
			return
		else if(target_hands_needed && !equipped_hands_target)
			target.visible_message(span_warning("[target] can't get a grip on [src] because their hands are full!"),
				span_warning("I can't get a grip on [src] because your hands are full!"))
			return

	//stop_pulling()
	riding_datum.handle_vehicle_layer()
	. = ..(target, force, check_loc)

/mob/living/carbon/human/proc/is_shove_knockdown_blocked() //If you want to add more things that block shove knockdown, extend this
	var/list/body_parts = list(head, wear_mask, wear_armor, wear_pants, back, gloves, shoes, belt, s_store, glasses, ears, wear_ring) //Everything but pockets. Pockets are l_store and r_store. (if pockets were allowed, putting something armored, gloves or hats for example, would double up on the armor)
	for(var/bp in body_parts)
		if(istype(bp, /obj/item/clothing))
			var/obj/item/clothing/C = bp
			if(C.clothing_flags & BLOCKS_SHOVE_KNOCKDOWN)
				return TRUE
	return FALSE

/mob/living/carbon/human/proc/clear_shove_slowdown()
	remove_movespeed_modifier(MOVESPEED_ID_SHOVE)
	var/active_item = get_active_held_item()
	if(is_type_in_typecache(active_item, GLOB.shove_disarming_types))
		visible_message(span_warning("[src.name] regains their grip on \the [active_item]!"), span_warning("I regain your grip on \the [active_item]"), null, COMBAT_MESSAGE_RANGE)

/mob/living/carbon/human/do_after_coefficent()
	. = ..()
	. *= physiology.do_after_speed

/mob/living/carbon/human/updatehealth()
	. = ..()
	dna?.species.spec_updatehealth(src)
	if(HAS_TRAIT(src, TRAIT_IGNOREDAMAGESLOWDOWN))
		remove_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN)
		remove_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN_FLYING)
		return
	var/health_deficiency = max((maxHealth - health), 0)
	if(health_deficiency >= 80)
		add_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN, override = TRUE, multiplicative_slowdown = (health_deficiency / 75), blacklisted_movetypes = FLOATING|FLYING)
		add_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN_FLYING, override = TRUE, multiplicative_slowdown = (health_deficiency / 25), movetypes = FLOATING)
	else
		remove_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN)
		remove_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN_FLYING)

/mob/living/carbon/human/adjust_nutrition(change) //Honestly FUCK the oldcoders for putting nutrition on /mob someone else can move it up because holy hell I'd have to fix SO many typechecks
	if(HAS_TRAIT(src, TRAIT_NOHUNGER))
		remove_status_effect(/datum/status_effect/debuff/hungryt1)
		remove_status_effect(/datum/status_effect/debuff/hungryt2)
		remove_status_effect(/datum/status_effect/debuff/hungryt3)
		return FALSE
	return ..()

/mob/living/carbon/human/set_nutrition(change) //Seriously fuck you oldcoders.
	if(HAS_TRAIT(src, TRAIT_NOHUNGER))
		return FALSE
	return ..()

/mob/living/carbon/human/adjust_hydration(change)
	if(HAS_TRAIT(src, TRAIT_NOHUNGER))
		remove_status_effect(/datum/status_effect/debuff/thirstyt1)
		remove_status_effect(/datum/status_effect/debuff/thirstyt2)
		remove_status_effect(/datum/status_effect/debuff/thirstyt3)
		return FALSE
	return ..()

/mob/living/carbon/human/set_hydration(change)
	if(HAS_TRAIT(src, TRAIT_NOHUNGER))
		return FALSE
	return ..()

/// copies the physical cosmetic features of another human mob.
/mob/living/carbon/human/proc/copy_physical_features(mob/living/carbon/human/target)
	if(!istype(target))
		return

	icon = target.icon

	copy_bodyparts(target)

	target.dna.transfer_identity(src)

	updateappearance(mutcolor_update = TRUE)

	job = target.job // NOT assigned_role
	faction = target.faction
	deathsound = target.deathsound
	set_gender(target.gender)
	real_name = target.real_name
	voice_color = target.voice_color
	voice_pitch = target.voice_pitch
	detail_color = target.detail_color
	set_skin_tone(target.skin_tone)
	lip_style = target.lip_style
	lip_color = target.lip_color
	age = target.age
	underwear = target.underwear
	shavelevel = target.shavelevel
	socks = target.socks
	has_stubble = target.has_stubble
	flavortext = target.flavortext
	clear_gallery_images()

	var/obj/item/bodypart/head/target_head = target.get_bodypart(BODY_ZONE_HEAD)
	if(!isnull(target_head))
		var/obj/item/bodypart/head/user_head = get_bodypart(BODY_ZONE_HEAD)
		user_head.bodypart_features = target_head.bodypart_features

	regenerate_icons()

/mob/living/carbon/human/proc/clear_gallery_images()
	headshot_link = null
	reset_gallery_frame(src)
	headshot_frame_chat = FALSE
	image_backdrop = GALLERY_BACKDROP_TAVERN
	ooc_extra_img = null
	ooc_extra_img_link = null
	nsfw_ooc_extra_img = null
	nsfw_ooc_extra_img_link = null
	img_gallery = list()
	nsfw_img_gallery = list()
	card_backgrounds = list()
	art_view_settings = list()

/mob/living/carbon/human/proc/chat_headshot_markup()
	if(!headshot_frame_chat)
		return chat_headshot(GALLERY_ATTRIBUTE_LINK(headshot_link))
	return "<div class='chat_headshot'><div class='chat_headshot_frame'><img src='[GALLERY_ATTRIBUTE_LINK(headshot_link)]' style='[headshot_picture_style(headshot_zoom, headshot_x, headshot_y)]'/></div></div>"


/mob/living/carbon/human/proc/copy_bodyparts(mob/living/carbon/human/target)
	var/mob/living/carbon/human/self = src
	var/list/target_missing = target.get_missing_limbs()
	var/list/my_missing = self.get_missing_limbs()

	// Store references to bodyparts
	var/list/original_parts = list()
	var/list/target_parts = list()

	var/list/full = list(
		BODY_ZONE_HEAD,
		BODY_ZONE_CHEST,
		BODY_ZONE_R_ARM,
		BODY_ZONE_L_ARM,
		BODY_ZONE_R_LEG,
		BODY_ZONE_L_LEG,
	)

	for(var/zone in full)
		original_parts[zone] = self.get_bodypart(zone)
		target_parts[zone] = target.get_bodypart(zone)

	bodyparts = list()

	// Rebuild bodyparts list with typepaths
	for(var/zone_2 in full)
		var/obj/item/bodypart/target_part = target_parts[zone_2]
		var/obj/item/bodypart/my_part = original_parts[zone_2]

		if(zone_2 in my_missing)
			continue
		else if(zone_2 in target_missing)
			if(my_part)
				bodyparts += my_part.type
		else
			if(target_part)
				bodyparts += target_part.type

	create_bodyparts()

/mob/living/carbon/human/species
	var/race = null

/mob/living/carbon/human/species/setup_species()
	if(!race)
		return ..()

/mob/living/carbon/human/species/Initialize(mapload)
	. = ..()
	if(race)
		set_species(race)

//Vrell - Moving this here to fix load order bugs
/mob/living/carbon/human/has_penis()
	return getorganslot(ORGAN_SLOT_PENIS)

/mob/living/carbon/human/has_testicles()
	return getorganslot(ORGAN_SLOT_TESTICLES)

/mob/living/carbon/human/has_vagina()
	return getorganslot(ORGAN_SLOT_VAGINA)

/mob/living/carbon/human/has_breasts()
	RETURN_TYPE(/obj/item/organ/breasts)
	return getorganslot(ORGAN_SLOT_BREASTS)

/mob/living/carbon/human/proc/is_fertile(orifice = SEX_PART_CUNT)
	if(orifice & SEX_PART_TAIL_MAW)
		var/obj/item/organ/tail/manticore/tail = get_manticore_tail(src)
		return tail?.fertility
	var/obj/item/organ/vagina/vagina = getorganslot(ORGAN_SLOT_VAGINA)
	return vagina?.fertility

/mob/living/carbon/human/proc/is_virile()
	var/obj/item/organ/testicles/testicles = getorganslot(ORGAN_SLOT_TESTICLES)
	return testicles.virility

/mob/living/carbon/human/update_mobility()
	. = ..()
	if(!(mobility_flags & MOBILITY_CANSTAND) && mouth?.spitoutmouth)
		visible_message(span_warning("[src] spits out [mouth]."))
		dropItemToGround(mouth, silent = FALSE)

/mob/living/carbon/human/proc/cold_warn()
	if(src.bodytemperature <= BODYTEMP_COLD_LEVEL_ONE_MAX)
		to_chat(src, span_danger("I feel so cold and numb, I can't stop shivering."))
	else
		to_chat(src, span_warning("Everything is cold."))
	return
/mob/living/carbon/human/proc/heat_warn()
	if(src.bodytemperature >= BODYTEMP_HEAT_LEVEL_ONE_MAX)
		to_chat(src, span_danger("My lips feel cracked and dry, and it is unbearably hot."))
	else
		to_chat(src, span_warning("Sweat drips down my brow."))
	return

/mob/living/carbon/human/proc/apply_hypothermia()
	if(bodytemperature >= BODYTEMP_COLD_LEVEL_ONE_MAX)
		return
	src.hypothermia_timer_id = null
	var/list/zones = list(
		BODY_ZONE_HEAD,
		BODY_ZONE_CHEST,
		BODY_ZONE_R_ARM,
		BODY_ZONE_L_ARM,
		BODY_ZONE_R_LEG,
		BODY_ZONE_L_LEG
	)

	var/list/valid = list()

	for(var/zone in zones)
		var/obj/item/bodypart/BP = get_bodypart(zone)
		if(!BP)
			continue

		var/has_hypo = FALSE
		for(var/datum/wound/W in BP.wounds)
			if(istype(W, /datum/wound/hypothermia) || istype(W, /datum/wound/frostbite))
				has_hypo = TRUE

		if(!has_hypo)
			valid += zone

	if(!length(valid))
		return

	var/def_zone = pick(valid)
	var/obj/item/bodypart/BP = get_bodypart(def_zone)

	if(BP)
		to_chat(src, span_warning("I feel painfully cold in my [BP]..."))
		BP.add_wound(/datum/wound/hypothermia)


/mob/living/carbon/human/proc/apply_heatexhaust()
	var/mob/living/carbon/human/H = src
	if(H.bodytemperature <= BODYTEMP_HEAT_LEVEL_ONE_MAX)	//if not hot enough after timer, kill
		return
	H.heatstroke_timer_id = null
	var/def_zone = BODY_ZONE_HEAD
	var/obj/item/bodypart/BP = H.get_bodypart(def_zone)
	if(!BP)
		return
	for(var/datum/wound/W in BP.wounds)
		if(istype(W, /datum/wound/heatexhaustion)||istype(W, /datum/wound/heatstroke))
			return
	if(BP)
		to_chat(H, span_userdanger("My head is spinning and I feel terrible!"))
		BP.add_wound(/datum/wound/heatexhaustion)
		BP.update_disabled()

/mob/living/carbon/human/proc/relieve_heatstroke_from_cold()
	var/found = FALSE
	clear_fullscreen("heatstroke")
	for(var/obj/item/bodypart/BP in bodyparts)
		if(!length(BP.wounds))
			continue

		for(var/datum/wound/W in BP.wounds)
			if(istype(W, /datum/wound/heatstroke))
				W.remove_from_bodypart()
				found = TRUE

	if(found)
		visible_message(
			span_notice("[src]'s breathing steadies as the heat leaves their body."),
			span_notice("The cold helps draw the heat out of your body.")
		)

/mob/living/carbon/human/proc/apply_weather_temperature(base_delta, exposure_temp = null)

	if(!base_delta)
		return 0

	var/current_temp = bodytemperature
	var/new_temp = current_temp + base_delta

	// If caller didn't supply exposure temp, assume resulting temp
	if(isnull(exposure_temp))
		exposure_temp = new_temp

	var/protection = 0

	if(base_delta > 0)
		// Only apply protection if:
		// Normal temperature to overheating
		if(current_temp >= BODYTEMP_NORMAL_MIN || new_temp > BODYTEMP_NORMAL_MIN)
			protection = get_heat_protection(exposure_temp)

	else if(base_delta < 0)
		// Only apply protection if:
		// Normal temperature to cold
		if(current_temp <= BODYTEMP_NORMAL_MAX || new_temp < BODYTEMP_NORMAL_MAX)
			protection = get_cold_protection(exposure_temp)

	// ---------------------------
	// APPLY PROTECTION SCALING
	// ---------------------------
	var/final_delta = base_delta
	var/three_quarter_delta = (base_delta * 0.75)
	if(protection > 0)
		(final_delta -= (three_quarter_delta * protection))

	if(base_delta < 0 && HAS_TRAIT(src, TRAIT_COLD_RESISTANCE))
		final_delta *= 0.75
	else if(base_delta > 0 && HAS_TRAIT(src, TRAIT_HEAT_RESISTANCE))
		final_delta *= 0.5

	adjust_bodytemperature(final_delta)

	return final_delta

/mob/living/carbon/human/adjust_bodytemperature(amount, min_temp = 0, max_temp = 600)
	. = ..()
	update_temperature_hud()

/*/mob/living/carbon/human/proc/update_heretic_commune()
	if(HAS_TRAIT(src, TRAIT_COMMIE) || HAS_TRAIT(src, TRAIT_CABAL) || HAS_TRAIT(src, TRAIT_HORDE) || HAS_TRAIT(src, TRAIT_DEPRAVED))
		verbs |= /mob/living/carbon/human/verb/commune
		verbs |= /mob/living/carbon/human/verb/show_heretics
		verbs |= /mob/living/carbon/human/verb/bad_omen
	else
		verbs -= /mob/living/carbon/human/verb/commune
		verbs -= /mob/living/carbon/human/verb/show_heretics
		verbs -= /mob/living/carbon/human/verb/bad_omen*/

/// Reapplies the player's saved preferences to this character, as the VV "Reapply Preferences" option does.
/// admin is told if their saved name could not be applied.
/mob/living/carbon/human/proc/reapply_preferences(mob/admin)
	if(!client?.prefs)
		return FALSE
	var/saved_name = get_saved_name()
	//make reapply prefs work for gnolls
	if(dna?.species?.id == "gnoll")
		if(!apply_gnoll_preferences(FALSE, keep_name = TRUE))
			reapply_live_preferences()
		set_blindness(0)
		regenerate_icons()
	else
		reapply_live_preferences()
	take_saved_name(saved_name, admin)
	return TRUE

/// The name this character's player has saved for them: their gnoll name as a gnoll, otherwise their slot's name.
/mob/living/carbon/human/proc/get_saved_name()
	if(dna?.species?.id == "gnoll" && client.prefs.gnoll_prefs)
		return client.prefs.gnoll_prefs.ensure_gnoll_name()
	return client.prefs.read_preference(/datum/preference/text/name/character)

/// real_name with saved_name in place of the saved name it was built from, keeping what roles added around it,
/// so "Ser John" becomes "Ser Jon". Null if the name was replaced outright, as by a villain's chosen name or a marriage.
/mob/living/carbon/human/proc/get_refreshed_name(saved_name)
	// Padded so the old name only matches as whole words
	var/base_at = findtextEx(" [real_name] ", " [pref_base_name] ")
	if(!base_at)
		return null
	return copytext(real_name, 1, base_at) + saved_name + copytext(real_name, base_at + length(pref_base_name))

/// Renames a character already in the round to their saved name, keeping any title or surname a role gave them. Returns TRUE if it did.
/mob/living/carbon/human/proc/take_saved_name(saved_name, mob/admin)
	if(!saved_name || saved_name == pref_base_name)
		return FALSE
	// Not spawned from their preferences, such as an admin-made character, so the name is not theirs to replace
	if(!pref_base_name)
		to_chat(admin, span_warning("[real_name] was not spawned from a saved character, so they keep their name."))
		return FALSE
	var/list/randomise = client.prefs.randomise
	if(randomise[RANDOM_NAME] || (randomise[RANDOM_NAME_ANTAG] && mind?.special_role))
		to_chat(admin, span_warning("[ckey] has random names on, so [real_name] keeps their name."))
		return FALSE
	var/new_name = get_refreshed_name(saved_name)
	if(!new_name)
		to_chat(admin, span_warning("[real_name] was renamed in the round, so they keep that name rather than their saved [saved_name]."))
		return FALSE
	// Spawning refuses a saved name already in the round, so this does too
	if((new_name in GLOB.chosen_names) || (saved_name in GLOB.chosen_names))
		to_chat(admin, span_warning("Another character is already named [saved_name], so [real_name] keeps their name."))
		return FALSE
	var/old_name = real_name
	// Roles that add a title do not all update this, so it holds either the full name or the saved name it was built from
	var/name_index = GLOB.chosen_names.Find(old_name)
	if(name_index)
		GLOB.chosen_names[name_index] = new_name
	else
		name_index = GLOB.chosen_names.Find(pref_base_name)
		if(name_index)
			GLOB.chosen_names[name_index] = saved_name
	fully_replace_character_name(old_name, new_name)
	pref_base_name = saved_name
	rename_character_records(old_name, new_name)
	log_admin("[key_name(admin)]'s preferences refresh renamed [old_name] to [new_name].")
	to_chat(admin, span_notice("[old_name] now goes by [new_name]."))
	return TRUE

/// Moves everything kept under a character's name over to their new one, so a rename cannot lift an outlawry,
/// excommunication or bounty, or make everyone who knew them forget them.
/proc/rename_character_records(old_name, new_name)
	for(var/list/names as anything in list(GLOB.outlawed_players, GLOB.excommunicated_players, GLOB.apostasy_players, GLOB.court_agents))
		var/index = names.Find(old_name)
		if(index)
			names[index] = new_name
	if(old_name in GLOB.lord_titles)
		GLOB.lord_titles[new_name] = GLOB.lord_titles[old_name]
		GLOB.lord_titles -= old_name
	// Kept under both, as logs from before the rename name them the old way
	if(old_name in GLOB.character_ckey_list)
		GLOB.character_ckey_list[new_name] = GLOB.character_ckey_list[old_name]
	for(var/datum/bounty/bounty as anything in GLOB.head_bounties)
		if(bounty.target == old_name)
			bounty.target = new_name
		if(bounty.target_hidden == old_name)
			bounty.target_hidden = new_name
	for(var/datum/mind/knower as anything in SSticker.minds)
		var/list/known = knower.known_people
		if(known && (old_name in known))
			known[new_name] = known[old_name]
			known -= old_name

/// Admin preferences refresh from VV, the player panel and the ticket window.
/mob/living/carbon/human/proc/admin_pref_refresh(mob/admin)
	if(!client?.prefs)
		to_chat(admin, span_warning("[src] has no connected player whose preferences can be reapplied."))
		return FALSE
	// copy_to would set_species the saved species onto the wildshape or werewolf form itself
	if(is_shapeshift_shell())
		to_chat(admin, span_warning("[src] is shapeshifted. Wait until they return to their own body."))
		return FALSE
	// Logged before acting so the record survives a runtime partway through copy_to
	log_admin("[key_name(admin)] refreshed the preferences of [key_name(src)].")
	message_admins(span_adminnotice("[key_name_admin(admin)] refreshed the preferences of [key_name_admin(src)]."))
	admin_ticket_log(src, "<font color='green'>[key_name_admin(admin)] refreshed the preferences of [key_name_admin(src)].</font>")
	reapply_preferences(admin)
	return TRUE

/// Everything but the name, which reapply_preferences() sets. copy_to would hand them a random one, as theirs is always in GLOB.chosen_names mid-round
/mob/living/carbon/human/proc/reapply_live_preferences()
	if(!client?.prefs)
		return FALSE

	var/datum/language_holder/language_holder = get_language_holder()
	var/list/preserved_languages = language_holder?.languages?.Copy()
	var/selected_default_language = language_holder?.selected_default_language

	client.prefs.copy_to(src, TRUE, FALSE, keep_name = TRUE)
	refresh_live_vocal_preferences()

	if(language_holder && length(preserved_languages))
		for(var/language_type in preserved_languages)
			grant_language(language_type)
		language_holder.selected_default_language = selected_default_language

	return TRUE

/mob/living/carbon/human/proc/refresh_live_vocal_preferences()
	if(!client?.prefs)
		return FALSE

	if(dna?.species)
		var/default_soundpack_m = initial(dna.species.soundpack_m)
		var/default_soundpack_f = initial(dna.species.soundpack_f)
		if(default_soundpack_m)
			dna.species.soundpack_m = new default_soundpack_m()
		if(default_soundpack_f)
			dna.species.soundpack_f = new default_soundpack_f()

	voice_color = client.prefs.read_preference(/datum/preference/color/bare/voice)
	voice_pitch = client.prefs.read_preference(/datum/preference/numeric/clamped/voice_pitch)
	voice_type = client.prefs.read_preference(/datum/preference/choiced/listed/voice_type)
	set_bark(client.prefs.read_preference(/datum/preference/choiced/listed/bark))
	vocal_speed = client.prefs.read_preference(/datum/preference/numeric/clamped/bark/speed)
	vocal_pitch = client.prefs.read_preference(/datum/preference/numeric/clamped/bark/pitch)
	vocal_pitch_range = client.prefs.read_preference(/datum/preference/numeric/clamped/bark/variance)
	vocal_volume = client.prefs.read_preference(/datum/preference/numeric/clamped/bark/volume)
	apply_voicepacks(src, client)
	return TRUE

/mob/living/carbon/human/Topic(href, href_list)
	..()

/mob/living/carbon/human/do_attack_animation(atom/A, visual_effect_icon, obj/item/used_item, no_effect, item_animation_override, datum/intent/used_intent, simplified)
	update_proj_parry_timer()
	. = ..()

///This is used to allow the thrown item "deflect". Minor and mostly just for aurafarming. Hooks into do_attack_animation because it's the most reliable access to a "valid" attack.
/mob/living/carbon/human/proc/update_proj_parry_timer()
	projectile_parry_timer = (world.time + PROJ_PARRY_TIMER)
