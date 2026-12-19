GLOBAL_VAR_INIT(year, time2text(world.realtime,"YYYY"))
GLOBAL_VAR_INIT(year_integer, text2num(year)) // = 2013???

/mob/living/carbon/human/Topic(href, href_list)
	var/observer_privilege = isobserver(usr)

	if(href_list["task"] == "bloodpoolinfo")
		to_chat(usr, span_notice("Usable blood that yields Vitae and total blood is not the same thing. It takes some time for blood to become nourishing for us."))
		return

	if(href_list["task"] == "open_language_menu")
		if(!ismob(usr))
			return
		var/datum/language_holder/language_holder = get_language_holder()
		language_holder.open_language_menu(usr)

	if(href_list["task"] == "view_headshot")
		if(!ismob(usr))
			return
		var/datum/examine_panel/mob_examine_panel = new(src)
		mob_examine_panel.holder = src
		mob_examine_panel.viewing = usr
		mob_examine_panel.ui_interact(usr)
		return

	if(href_list["task"] == "gnoll_view_tracked")
		if(!ismob(usr) || usr != src)
			return
		gnoll_view_tracked_char()

	if(href_list["inspect_limb"] && (observer_privilege || usr.canUseTopic(src, BE_CLOSE, NO_DEXTERITY)))
		var/list/msg = list()
		var/mob/user = usr
		var/checked_zone = check_zone(href_list["inspect_limb"])
		var/obj/item/bodypart/bodypart = get_bodypart(checked_zone)
		if(bodypart)
			var/list/bodypart_status = bodypart.inspect_limb(user)
			if(length(bodypart_status))
				msg += bodypart_status
			else
				msg += "<B>[capitalize(bodypart.name)]:</B>"
				msg += "[bodypart] is healthy."
		else
			msg += "<B>[capitalize(parse_zone(checked_zone))]:</B>"
			msg += "<span class='dead'>Limb is missing!</span>"
		to_chat(usr, "<span class='info'>[msg.Join("\n")]</span>")

	if(href_list["embedded_object"] && usr.canUseTopic(src, BE_CLOSE, NO_DEXTERITY))
		var/obj/item/bodypart/limb = locate(href_list["embedded_limb"]) in bodyparts
		if(!limb)
			return
		var/obj/item/embedded_item = locate(href_list["embedded_object"]) in limb.embedded_objects
		if(!embedded_item) //no item, no limb, or item is not in limb or in the person anymore
			return
		var/time_taken = embedded_item.embedding.embedded_unsafe_removal_time*embedded_item.w_class
		if(usr == src)
			usr.visible_message("<span class='warning'>[usr] attempts to remove [embedded_item] from [usr.p_their()] [limb.name].</span>","<span class='warning'>I attempt to remove [embedded_item] from my [limb.name]...</span>")
		else
			usr.visible_message("<span class='warning'>[usr] attempts to remove [embedded_item] from [src]'s [limb.name].</span>","<span class='warning'>I attempt to remove [embedded_item] from [src]'s [limb.name]...</span>")
		if(do_after(usr, time_taken, needhand = TRUE, target = src))
			if(QDELETED(embedded_item) || QDELETED(limb) || !limb.remove_embedded_object(embedded_item))
				return
			var/hort = FALSE
			hort = limb.receive_damage(embedded_item.embedding.embedded_unsafe_removal_pain_multiplier*embedded_item.w_class)//It hurts to rip it out, get surgery you dingus.
			usr.put_in_hands(embedded_item)
			if (hort && limb.is_organic_limb())
				emote("pain", TRUE)
			playsound(loc, limb.is_organic_limb() ? 'sound/foley/flesh_rem.ogg' : 'sound/foley/stone_scrape.ogg', 100, TRUE, -2)
			if(usr == src)
				usr.visible_message("<span class='notice'>[usr] rips [embedded_item] out of [usr.p_their()] [limb.name]!</span>", "<span class='notice'>I successfully remove [embedded_item] from my [limb.name].</span>")
			else
				usr.visible_message("<span class='notice'>[usr] rips [embedded_item] out of [src]'s [limb.name]!</span>", "<span class='notice'>I successfully remove [embedded_item] from [src]'s [limb.name].</span>")

	if(href_list["bandage"] && usr.canUseTopic(src, BE_CLOSE, NO_DEXTERITY))
		var/obj/item/bodypart/limb = locate(href_list["bandaged_limb"]) in bodyparts
		if(!limb)
			return

		if(!usr.Adjacent(src))
			to_chat(usr, span_warning("I need to be closer to remove that!"))
			return

		var/obj/item/bandage_item = limb.bandage
		if(!bandage_item)
			return
		var/time_to_unbandage = 5 SECONDS
		time_to_unbandage *= (1 - (usr.get_skill_level(/datum/skill/misc/medicine) * 0.15))
		if(usr == src)
			usr.visible_message("<span class='warning'>[usr] starts unbandaging [usr.p_their()] [limb.name].</span>","<span class='warning'>I start unbandaging [limb.name]...</span>")
		else
			usr.visible_message("<span class='warning'>[usr] starts unbandaging [src]'s [limb.name].</span>","<span class='warning'>I start unbandaging [src]'s [limb.name]...</span>")
		if(do_after(usr, time_to_unbandage, needhand = TRUE, target = src))
			if(QDELETED(bandage_item) || QDELETED(limb) || (limb.bandage != bandage_item))
				return
			limb.remove_bandage()
			usr.put_in_hands(bandage_item)

	if(href_list["item"]) //canUseTopic check for this is handled by mob/Topic()
		var/slot = text2num(href_list["item"])
		if(slot in check_obscured_slots(TRUE))
			to_chat(usr, span_warning("I can't reach that! Something is covering it."))
			return

	if(href_list["species_lore"])
		if(!dna?.species?.desc)
			return
		var/datum/browser/popup = new(usr, "species_info", "<center>Lore</center>", 460, 550)
		popup.set_content(dna.species.desc)
		popup.open()
		return

		//Social rank
	if(href_list["social_strata"])
		var/is_clergy = FALSE
		var/is_jester = FALSE
		var/is_druid = FALSE
		var/datum/job/examined_job = SSjob.GetJob(job)
		if(examined_job)
			if(examined_job.department_flag == CHURCHMEN) //There may be a better way to check who is clergy, but this will do for now
				is_clergy = TRUE
			if(examined_job.title == "Jester")
				is_jester = TRUE
			if(examined_job.title == "Druid")
				is_druid = TRUE
		if(social_rank && !HAS_TRAIT(src, TRAIT_OUTLANDER))
			var/examiner_rank = usr.social_rank
			var/rank_name
			if(HAS_TRAIT(src, TRAIT_NOBLE) && social_rank < 4) //anyone with the noble trait that wasn't a noble is now at least a minor noble
				social_rank = SOCIAL_RANK_MINOR_NOBLE
			switch(social_rank)
				if(SOCIAL_RANK_DIRT)
					rank_name = "dirt"
				if(SOCIAL_RANK_PEASANT)
					rank_name = "a peasant"
				if(SOCIAL_RANK_YEOMAN)
					rank_name = "a yeoman"
				if(SOCIAL_RANK_MINOR_NOBLE)
					rank_name = is_clergy ? "low clergy" : "a minor noble"
				if(SOCIAL_RANK_NOBLE)
					rank_name = is_clergy ? "clergy" : "a noble"
				if(SOCIAL_RANK_ROYAL)
					rank_name = is_clergy ? "head of the clergy" : "the ducal family"
			if(HAS_TRAIT(src, TRAIT_DISGRACED_NOBLE))
				rank_name = "a disgraced noble"
				social_rank = 3
			if(is_jester)
				rank_name = "the jester"
			if(is_druid)
				rank_name = "a druid"
			if(social_rank > examiner_rank)
				to_chat(usr, span_notice("This person's social standing is equivalent to <EM>[rank_name]</EM>. They are my better."))
			if(social_rank == examiner_rank)
				to_chat(usr, span_notice("This person's social standing is equivalent to <EM>[rank_name]</EM>. They are my equal."))
			if(social_rank < examiner_rank)
				to_chat(usr, span_notice("This person's social standing is equivalent to <EM>[rank_name]</EM>. They are my lesser."))
		if(family_datum && !HAS_TRAIT(src, TRAIT_OUTLANDER))
			var/datum/family_member/FM = family_datum.GetMemberForPerson(src)
			to_chat(usr, span_notice("They are a member of house [trim(family_datum.housename)]."))
			if(FM)
				var/list/relation_list = list()
				for(var/datum/family_member/relative in family_datum.members)
					var/relation = FM.GetRelationshipTo(relative)
					if(relative.person && relation && relation != "distant relative")
						if(relative.adoption_status && (relation in list("son", "daughter", "child", "brother", "sister")))
							relation += ", adopted"
						relation_list += "[relative.person.real_name] ([relation])"
				if(relation_list.len)
					to_chat(usr, span_notice("Relations: [jointext(relation_list, ", ")]."))



	if(href_list["reveal_cosmetic"])
		if(mind && mind.cosmetic_class_title)
			var/actual_job = job ? job : "Unknown"
			to_chat(usr, span_notice("[mind.cosmetic_class_title] is [actual_job]."))
		return

	if(href_list["undiesthing"]) //canUseTopic check for this is handled by mob/Topic()
		if(!get_location_accessible(src, BODY_ZONE_PRECISE_GROIN, grabs = FALSE, skipundies = TRUE))
			to_chat(usr, span_warning("I can't reach that! Something is covering it."))
			return
		if(!underwear)
			return
		usr.visible_message(span_warning("[usr] starts taking off [src]'s [underwear.name]."),span_warning("I start taking off [src]'s [underwear.name]..."))
		if(do_after(usr, 50, needhand = 1, target = src))
			var/obj/item/bodypart/chest = get_bodypart(BODY_ZONE_CHEST)
			chest.remove_bodypart_feature(underwear.undies_feature)
			underwear.forceMove(get_turf(src))
			if(iscarbon(usr))
				var/mob/living/carbon/carbon_user = usr
				carbon_user.put_in_hands(underwear)
			underwear = null

	if(href_list["legwearsthing"]) //canUseTopic check for this is handled by mob/Topic()
		if(!get_location_accessible(src, BODY_ZONE_PRECISE_GROIN, grabs = FALSE, skipundies = TRUE))
			to_chat(usr, span_warning("I can't reach that! Something is covering it."))
			return
		if(!legwear_socks)
			return
		usr.visible_message(span_warning("[usr] starts taking off [src]'s [legwear_socks.name]."),span_warning("I start taking off [src]'s [legwear_socks.name]..."))
		if(do_after(usr, 50, needhand = 1, target = src))
			var/obj/item/bodypart/chest = get_bodypart(BODY_ZONE_CHEST)
			chest.remove_bodypart_feature(legwear_socks.legwears_feature)
			legwear_socks.forceMove(get_turf(src))
			if(iscarbon(usr))
				var/mob/living/carbon/carbon_user = usr
				carbon_user.put_in_hands(legwear_socks)
			legwear_socks = null
	if(href_list["chastitything"])
		modular_handle_chastitything(usr)
		return

	if(href_list["pockets"] && usr.canUseTopic(src, BE_CLOSE, NO_DEXTERITY)) //TODO: Make it match (or intergrate it into) strippanel so you get 'item cannot fit here' warnings if mob_can_equip fails
		var/pocket_side = href_list["pockets"]
		var/pocket_id = (pocket_side == "right" ? SLOT_R_STORE : SLOT_L_STORE)
		var/obj/item/pocket_item = (pocket_id == SLOT_R_STORE ? r_store : l_store)
		var/obj/item/place_item = usr.get_active_held_item() // Item to place in the pocket, if it's empty

		var/delay_denominator = 1
		if(pocket_item && !(pocket_item.item_flags & ABSTRACT))
			if(HAS_TRAIT(pocket_item, TRAIT_NODROP))
				to_chat(usr, "<span class='warning'>I try to empty [src]'s [pocket_side] pocket, it seems to be stuck!</span>")
			to_chat(usr, "<span class='notice'>I try to empty [src]'s [pocket_side] pocket.</span>")
		else if(place_item && place_item.mob_can_equip(src, usr, pocket_id, 1) && !(place_item.item_flags & ABSTRACT))
			to_chat(usr, "<span class='notice'>I try to place [place_item] into [src]'s [pocket_side] pocket.</span>")
			delay_denominator = 4
		else
			return

		if(do_mob(usr, src, POCKET_STRIP_DELAY/delay_denominator)) //placing an item into the pocket is 4 times faster
			if(pocket_item)
				if(pocket_item == (pocket_id == SLOT_R_STORE ? r_store : l_store)) //item still in the pocket we search
					dropItemToGround(pocket_item)
			else
				if(place_item)
					if(place_item.mob_can_equip(src, usr, pocket_id, FALSE, TRUE))
						usr.temporarilyRemoveItemFromInventory(place_item, TRUE)
						equip_to_slot(place_item, pocket_id, TRUE)
					//do nothing otherwise
				//updating inv screen after handled by living/Topic()
		else
			// Display a warning if the user mocks up
			to_chat(src, "<span class='warning'>I feel your [pocket_side] pocket being fumbled with!</span>")

	if(href_list["task"] == "assess")
		if(!ishuman(usr))
			return
		if(!ishuman(src))
			return
		var/success = FALSE
		var/obscured_name = FALSE

		var/static/list/unknown_names = list(
		"Unknown",
		"Unknown Man",
		"Unknown Woman",
		)

		var/mob/living/carbon/human/assessed_human = src
		var/mob/living/carbon/human/user = usr
		var/intellectual = HAS_TRAIT(user, TRAIT_INTELLECTUAL)

		if(assessed_human.get_visible_name() in unknown_names)
			obscured_name = TRUE

		if(get_dist(user, assessed_human) <= (2 + clamp(floor(((user.STAPER - 10))),-1, 4) + intellectual))
			success = TRUE
		if(!success)
			to_chat(user, span_info("They've moved too far away!"))
			return
		user.visible_message("[user] begins assessing [src].")

		if(do_mob(user, src, ((intellectual ? 20 : 40)) - (user.STAINT - 10) - (user.STAPER - 10) - user.get_skill_level(/datum/skill/misc/reading), uninterruptible = intellectual, double_progress = (intellectual ? FALSE : TRUE)))
			var/is_guarded = HAS_TRAIT(src, TRAIT_GUARD_RAISED)	//Will scramble Stats and prevent skills from being shown
			var/is_smart = FALSE	//Maximum info (all skills, gear and stats) either Intellectual virtue or having high enough PER / INT / Reading
			var/is_stupid = FALSE	//Less than 9 INT, Intellectual virtue overrides it.
			var/is_normal = FALSE	//High amount of info -- most gear slots, combat skills. No stats.
			//If you don't get any of these, you'll still get to see 3 gear slots and shown weapon skills in Assess.
			if(intellectual || ((user.STAINT - 10) + (user.STAPER - 10) + user.get_skill_level(/datum/skill/misc/reading)) >= 10)
				is_smart = TRUE
			if(user.STAINT < 10 && !is_smart)
				is_stupid = TRUE
			if(!is_smart && !is_stupid && ((user.STAINT - 10) + (user.STAPER - 10) + user?.get_skill_level(/datum/skill/misc/reading)) >= 5)
				is_normal = TRUE
			var/list/dat = list()
			dat += "<div style='display:flex;width:100%'>"
			dat += "<span style='width:20%;text-align:center;vertical-align: text-top;box-sizing:border-box'>"
			if(intellectual && (!obscured_name || assessed_human.client?.prefs.masked_examine))
				dat += "<b>STATS:</b><br><br>"
				if(!is_guarded)
					dat +=("STR: \Roman [assessed_human.STASTR]<br>")
					dat +=("PER: \Roman [assessed_human.STAPER]<br>")
					dat +=("INT: \Roman [assessed_human.STAINT]<br>")
					dat +=("CON: \Roman [assessed_human.STACON]<br>")
					dat +=("END: \Roman [assessed_human.STAWIL]<br>")
					dat +=("SPD: \Roman [assessed_human.STASPD]<br>")
				else
					dat +=("STR: \Roman [rand(1,20)]<br>")
					dat +=("PER: \Roman [rand(1,20)]<br>")
					dat +=("INT: \Roman [rand(1,20)]<br>")
					dat +=("CON: \Roman [rand(1,20)]<br>")
					dat +=("END: \Roman [rand(1,20)]<br>")
					dat +=("SPD: \Roman [rand(1,20)]<br>")
				if(is_guarded || job == "Jester")
					dat += "Something feels off..."
			dat += "</span><span style='width:50%;text-align:center;vertical-align: text-top;box-sizing:border-box'><table style='width:100%'>"
			var/list/damtypes = list("blunt","slash","stab","piercing")
			var/list/body_parts = list(skin_armor, head, wear_mask, wear_wrists, gloves, wear_neck, cloak, wear_armor, wear_shirt, shoes, wear_pants, backr, backl, belt, s_store, glasses, ears, wear_ring)
			var/list/coverage_exposed = list(READABLE_ZONE_HEAD, READABLE_ZONE_CHEST, READABLE_ZONE_ARMS, READABLE_ZONE_L_ARM, READABLE_ZONE_R_ARM, READABLE_ZONE_LEGS, READABLE_ZONE_L_LEG, READABLE_ZONE_R_LEG, READABLE_ZONE_NOSE, READABLE_ZONE_MOUTH, READABLE_ZONE_EYES, READABLE_ZONE_NECK, READABLE_ZONE_VITALS, READABLE_ZONE_GROIN, READABLE_ZONE_HANDS, READABLE_ZONE_L_HAND, READABLE_ZONE_R_HAND, READABLE_ZONE_FEET, READABLE_ZONE_L_FOOT, READABLE_ZONE_R_FOOT)
			var/list/coverage = list()	//All of the covered areas
			var/list/blunt_max = list()	//Highest armor prot values
			var/list/slash_max = list()
			var/list/stab_max = list()
			var/list/piercing_max = list()
			for(var/part in body_parts)
				if(!part)
					continue
				if(part && istype(part, /obj/item/clothing))
					var/obj/item/clothing/clothing_piece = part
					var/list/readable_coverage
					if(clothing_piece.max_integrity)
						if(clothing_piece.obj_integrity <= 0)
							continue
						if(clothing_piece.integrity_failure)
							if(clothing_piece.obj_broken)
								continue
					if(!clothing_piece.armor)	//No armor -- no need to care about it
						continue
					if(clothing_piece.armor)
						if(clothing_piece.armor.slash == 0 && clothing_piece.armor.stab == 0 && clothing_piece.armor.blunt == 0 && clothing_piece.armor.piercing == 0)	//No armor but there's an armor datum. Useless for Assess, so we skip it.
							continue
					if(clothing_piece.body_parts_covered_dynamic)
						readable_coverage = body_parts_covered2organ_names(clothing_piece.body_parts_covered_dynamic, verbose = TRUE)
					for(var/coverageflag in readable_coverage)
						for(var/type in damtypes)
							switch(type)			//We get the max armor  values for this coverage flag
								if("blunt")
									blunt_max[coverageflag] = max(clothing_piece.armor.getRating(type), blunt_max[coverageflag])
								if("slash")
									slash_max[coverageflag] = max(clothing_piece.armor.getRating(type), slash_max[coverageflag])
								if("stab")
									stab_max[coverageflag] = max(clothing_piece.armor.getRating(type), stab_max[coverageflag])
								if("piercing")
									piercing_max[coverageflag] = max(clothing_piece.armor.getRating(type), piercing_max[coverageflag])
						coverage[coverageflag] += 1
						switch(coverageflag)		//This removes covered zones from the _exposed list. The remainder, if any, will be highlighted in red as an "exposed" zone.
							if(READABLE_ZONE_L_ARM)
								coverage_exposed.Remove(READABLE_ZONE_ARMS, READABLE_ZONE_L_ARM)
							if(READABLE_ZONE_R_ARM)
								coverage_exposed.Remove(READABLE_ZONE_ARMS, READABLE_ZONE_R_ARM)	//Since individual limbs can be exposed, this is needed for the accuracy / granularity of the printout.
							if(READABLE_ZONE_L_LEG)
								coverage_exposed.Remove(READABLE_ZONE_LEGS, READABLE_ZONE_L_LEG)	//However it do be ugly.
							if(READABLE_ZONE_R_LEG)
								coverage_exposed.Remove(READABLE_ZONE_LEGS, READABLE_ZONE_R_LEG)
							if(READABLE_ZONE_L_HAND)
								coverage_exposed.Remove(READABLE_ZONE_HANDS, READABLE_ZONE_L_HAND)
							if(READABLE_ZONE_R_HAND)
								coverage_exposed.Remove(READABLE_ZONE_HANDS, READABLE_ZONE_R_HAND)
							if(READABLE_ZONE_R_FOOT)
								coverage_exposed.Remove(READABLE_ZONE_FEET, READABLE_ZONE_R_FOOT)
							if(READABLE_ZONE_L_FOOT)
								coverage_exposed.Remove(READABLE_ZONE_FEET, READABLE_ZONE_L_FOOT)
							else
								coverage_exposed.Remove(coverageflag)
			for(var/coverageflag in coverage)	//We go through the set up list and filter out redundancies. (ie Left Arm & Right Arm having identical stats to Arms)
				switch(coverageflag)
					if(READABLE_ZONE_ARMS)
						if(coverage[READABLE_ZONE_L_ARM] == coverage[READABLE_ZONE_R_ARM])
							if((blunt_max[READABLE_ZONE_L_ARM] == blunt_max[READABLE_ZONE_R_ARM]) && (slash_max[READABLE_ZONE_L_ARM] == slash_max[READABLE_ZONE_R_ARM]) && (stab_max[READABLE_ZONE_L_ARM] == stab_max[READABLE_ZONE_R_ARM]))
								coverage.Remove(READABLE_ZONE_L_ARM, READABLE_ZONE_R_ARM)
							else
								coverage.Remove(READABLE_ZONE_ARMS)
						else
							coverage.Remove(READABLE_ZONE_ARMS)
					if(READABLE_ZONE_LEGS)
						if(coverage[READABLE_ZONE_L_LEG] == coverage[READABLE_ZONE_R_LEG])
							if((blunt_max[READABLE_ZONE_L_LEG] == blunt_max[READABLE_ZONE_R_LEG]) && (slash_max[READABLE_ZONE_L_LEG] == slash_max[READABLE_ZONE_R_LEG]) && (stab_max[READABLE_ZONE_L_LEG] == stab_max[READABLE_ZONE_R_LEG]))
								coverage.Remove(READABLE_ZONE_L_LEG, READABLE_ZONE_R_LEG)
							else
								coverage.Remove(READABLE_ZONE_LEGS)
						else
							coverage.Remove(READABLE_ZONE_LEGS)
					if(READABLE_ZONE_HANDS)
						if(coverage[READABLE_ZONE_L_HAND] == coverage[READABLE_ZONE_R_HAND])
							if((blunt_max[READABLE_ZONE_L_HAND] == blunt_max[READABLE_ZONE_R_HAND]) && (slash_max[READABLE_ZONE_L_HAND] == slash_max[READABLE_ZONE_R_HAND]) && (stab_max[READABLE_ZONE_L_HAND] == stab_max[READABLE_ZONE_R_HAND]))
								coverage.Remove(READABLE_ZONE_L_HAND, READABLE_ZONE_R_HAND)
							else
								coverage.Remove(READABLE_ZONE_HANDS)
						else
							coverage.Remove(READABLE_ZONE_HANDS)
					if(READABLE_ZONE_FEET)
						if(coverage[READABLE_ZONE_L_FOOT] == coverage[READABLE_ZONE_R_FOOT])
							if((blunt_max[READABLE_ZONE_L_FOOT] == blunt_max[READABLE_ZONE_R_FOOT]) && (slash_max[READABLE_ZONE_L_FOOT] == slash_max[READABLE_ZONE_R_FOOT]) && (stab_max[READABLE_ZONE_L_FOOT] == stab_max[READABLE_ZONE_R_FOOT]))
								coverage.Remove(READABLE_ZONE_L_FOOT, READABLE_ZONE_R_FOOT)
							else
								coverage.Remove(READABLE_ZONE_FEET)
						else
							coverage.Remove(READABLE_ZONE_FEET)
			for(var/exposedzone in coverage_exposed)	//We also filter out redundancies from the exposed remainder. Mostly L / Rs if there's a combined flag that slipped through.
				switch(exposedzone)
					if(READABLE_ZONE_HANDS)
						coverage_exposed.Remove(READABLE_ZONE_L_HAND, READABLE_ZONE_R_HAND)
					if(READABLE_ZONE_ARMS)
						coverage_exposed.Remove(READABLE_ZONE_L_ARM, READABLE_ZONE_R_ARM)
					if(READABLE_ZONE_LEGS)
						coverage_exposed.Remove(READABLE_ZONE_L_LEG, READABLE_ZONE_R_LEG)
					if(READABLE_ZONE_FEET)
						coverage_exposed.Remove(READABLE_ZONE_L_FOOT, READABLE_ZONE_R_FOOT)
					if(READABLE_ZONE_HEAD)
						coverage_exposed.Remove(READABLE_ZONE_MOUTH, READABLE_ZONE_EYES, READABLE_ZONE_NOSE)

			if(!is_stupid)
				dat += "<tr><td colspan='6'><b><center>BODY:</center></b></tr><tr><td>NAME</td><td>LAYERS</td><td>BLUNT</td><td>SLASH</td><td>STAB</td><td>PIERCE</td></tr>"
			if(length(coverage))
				var/str
				if(!is_smart && !is_normal)	//We get a significantly simplified printout if we don't have the stats / trait
					coverage.Remove(READABLE_ZONE_NECK, READABLE_ZONE_MOUTH, READABLE_ZONE_EYES, READABLE_ZONE_NOSE, READABLE_ZONE_FACE, READABLE_ZONE_VITALS, READABLE_ZONE_GROIN, READABLE_ZONE_HANDS, READABLE_ZONE_FEET, READABLE_ZONE_L_FOOT, READABLE_ZONE_R_FOOT, READABLE_ZONE_L_HAND, READABLE_ZONE_R_HAND, READABLE_ZONE_L_ARM, READABLE_ZONE_R_ARM, READABLE_ZONE_L_LEG, READABLE_ZONE_R_LEG)
				if(!is_smart && is_normal)
					coverage.Remove(READABLE_ZONE_NECK, READABLE_ZONE_MOUTH, READABLE_ZONE_EYES, READABLE_ZONE_NOSE, READABLE_ZONE_FACE, READABLE_ZONE_VITALS, READABLE_ZONE_GROIN, READABLE_ZONE_HANDS, READABLE_ZONE_FEET, READABLE_ZONE_L_FOOT, READABLE_ZONE_R_FOOT, READABLE_ZONE_L_HAND, READABLE_ZONE_R_HAND)
				if(!is_stupid)
					if(is_normal || is_smart)
						if(length(coverage_exposed))
							for(var/exposed in coverage_exposed)
								str += "<tr><td><b>[exposed]</b></td><td colspan='5'> <font color = '#770404'><b>EXPOSED!</B></font><td></tr>"
					for(var/thing in coverage)
						str += "<tr><td><b>[thing]</b></td><td><b>[coverage[thing]]</b></td><td>[colorgrade_rating("", blunt_max[thing], TRUE)]</td><td>[colorgrade_rating("", slash_max[thing], TRUE)]</td><td>[colorgrade_rating("", stab_max[thing], TRUE)]</td><td>[colorgrade_rating("", piercing_max[thing], TRUE)]</td></tr>"
					dat += str
				else
					dat += "<tr><td colspan='6'><b><center>I don't know! Just hit them!</center></b></td></tr>"
			else
				dat += "<tr><td colspan='6'><b><center>They're wearing nothing. The naked man fears no pickpocket.</center></b></td></tr>"
			dat += "</table></span>"

			dat += "<span style='width:30%;text-align:center;vertical-align: text-top;box-sizing:border-box'>"
			if(!is_guarded && !is_stupid && (!obscured_name || assessed_human.client?.prefs.masked_examine))	//We don't see Guarded people's skills at all.
				dat += "<b>SKILLS:</b><br><br>"
				var/list/wornstuff = list(assessed_human.backr, assessed_human.backl, assessed_human.beltl, assessed_human.beltr)
				if(!is_normal && !is_smart)	//At minimum we get to see the skills of the weapons the person is holding, if we have them.
					for(var/stuff in wornstuff)
						if(stuff)
							if(istype(stuff, /obj/item))
								var/obj/item/wornthing = stuff
								if(wornthing.associated_skill)
									var/datum/skill/SK = wornthing.associated_skill
									if(user.get_skill_level(SK) > 0)
										dat += "<font size = 4; font color = '#dddada'><b>[SK.name]</b><br></font>"
										var/skilldiff = user.get_skill_level(SK) - assessed_human.get_skill_level(SK)
										dat += "[skilldiff_report(skilldiff)] <br>"
										dat += "-----------------------<br>"
					for(var/obj/item/held_item in held_items)	//Also what's in their hands!
						if(!(held_item.item_flags & ABSTRACT))
							if(held_item.associated_skill)
								var/datum/skill/SK = held_item.associated_skill
								if(user.get_skill_level(SK) > 0)
									dat += "<font size = 4; font color = '#dddada'><b>[SK.name]</b><br></font>"
									var/skilldiff = user.get_skill_level(SK) - assessed_human.get_skill_level(SK)
									dat += "[skilldiff_report(skilldiff)] <br>"
									dat += "-----------------------<br>"
				else	//Otherwise, we get to see all of their combat skills
					for(var/skill_type in subtypesof(/datum/skill/combat))
						var/datum/skill/combat/SK = skill_type
						if(user.get_skill_level(skill_type) > 0)
							dat += "<font size = 4; font color = '#dddada'><b>[SK.name]</b><br></font>"
							var/skilldiff = user.get_skill_level(skill_type) - assessed_human.get_skill_level(skill_type)
							dat += "[skilldiff_report(skilldiff)] <br>"
							dat += "-----------------------<br>"
					if(is_smart)	//And if we're smart enough, /all/ skills.
						for(var/skill_type in subtypesof(/datum/skill))
							if(user.get_skill_level(skill_type) > 0)
								if(!ispath(skill_type, /datum/skill/combat))	//We already did these.
									var/datum/skill/SL = skill_type
									dat += "<font size = 4; font color = '#dddada'><b>[SL.name]</b><br></font>"
									var/skilldiff = user.get_skill_level(skill_type) - assessed_human.get_skill_level(skill_type)
									dat += "[skilldiff_report(skilldiff)] <br>"
									dat += "-----------------------<br>"
								else
									continue

			dat += "</span>"
			dat += "</div>"
			var/datum/browser/popup = new(user, "assess", ntitle = "[src] Assesment", nwidth = 1000, nheight = 600)
			popup.set_content(dat.Join())
			popup.open(FALSE)
		else
			user.visible_message("[user] fails to assess [src]!")
		return

	if(href_list["task"] == "view_rumours_gossip")
		if(!ismob(usr))
			return
		var/msg = ""
		if(rumour && length(rumour))
			var/rumour_display = rumour
			rumour_display = html_encode(rumour_display)
			rumour_display = parsemarkdown_basic(rumour_display, hyperlink = TRUE)
			msg += "<b>You recall what you heard around Town about [src]...</b><br>[rumour_display]"
		if(((HAS_TRAIT(usr, TRAIT_NOBLE)) || (HAS_TRAIT(usr, TRAIT_SLEUTH)) || (HAS_TRAIT(usr, TRAIT_GOSSIPER)) || observer_privilege) && length(noble_gossip))
			if(msg)
				msg += "<br><br>"
			var/gossip_display = noble_gossip
			gossip_display = html_encode(gossip_display)
			gossip_display = parsemarkdown_basic(gossip_display, hyperlink = TRUE)
			msg += "<b>You recall what the other Blue-bloods hushed about [src]...</b><br>[gossip_display]"
		if(msg)
			to_chat(usr, "<span class='info'>[msg]</span>")
		else //Edge-case of there being ONLY noble gossip, but we aren't a noble.
			to_chat(usr, "<span class='info'>Any tales of intrigue of this one are reserved to the nobility...</span>")
		return

	return ..() //end of this massive fucking chain. TODO: make the hud chain not spooky. - Yeah, great job doing that. - I made it worse sorry guys.

/// Renders an armor tier as colored dots.
/// label: display name (e.g. "SLASH", "BLUNT")
/// tier: the DBLOCK or DR tier value (0-5)
/// max_tier: maximum dots to show (4 for DBLOCK, 5 for DR)
/proc/colorgrade_rating(label, tier, elaborate = FALSE, max_tier = 4)
	if(isnull(tier))
		tier = 0
	var/color
	switch(tier)
		if(0)
			color = "#808080"
		if(1)
			color = "#c0a739"
		if(2)
			color = "#e3e63c"
		if(3)
			color = "#1a9c00"
		if(4)
			color = "#339dff"
		if(5)
			color = "#c757af"
		else
			return "[label] (Invalid tier [tier]! Contact coders.)"
	// Build dot display
	var/dots = ""
	for(var/i in 1 to max_tier)
		if(i <= tier)
			dots += "<font color='[color]'>&#9679;</font>"
		else
			dots += "<font color='#404040'>&#9675;</font>"
	return "<font color='[color]'>[label]</font> [dots]"

/proc/skilldiff_report(input)
	switch (input)
		if(-6)
			return "<font color = '#ff4ad2'>I know nothing. They -- everything</font>"
		if(-5)
			return "<font color = '#eb0000'><i>I stand no chance against them</i></font>"
		if(-4)
			return "<font color = '#c53c3c'><i>I am inferior</i></font>"
		if(-3)
			return "<font color = '#db8484'><i>I am notably worse</i></font>"
		if(-2)
			return "<font color = '#e4a1a1'><i>I am worse</i></font>"
		if(-1)
			return "<font color = '#f8d3d3'><i>I am slightly worse</i></font>"
		if(0)
			return "We are equal"
		if(1)
			return "<font color = '#3f6343'>I am slightly better</font>"
		if(2)
			return "<font color = '#49944f'>I am better</font>"
		if(3)
			return "<font color = '#44db51'>I am notably better</font>"
		if(4)
			return"<font color = '#62b4be'>I am superior</font>"
		if(5)
			return "<font color = '#2bdcfc'>They have no chance in this field</font>"
		if(6)
			return "<font color = '#ff4ad2'>They know nothing. A whelp</font>"
