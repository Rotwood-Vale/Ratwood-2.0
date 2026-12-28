/datum/action/cooldown/spell/mirror_transform
	name = "Mirror Transform"
	desc = "Temporarily grants you the ability to use mirrors to change your appearance."
	button_icon = 'icons/mob/actions/mage_augmentation.dmi'
	button_icon_state = "mirror"
	sound = 'sound/magic/whiteflame.ogg'

	click_to_activate = TRUE
	self_cast_possible = TRUE

	primary_resource_type = SPELL_COST_STAMINA
	primary_resource_cost = SPELLCOST_CANTRIP

	invocations = list("Effingo")
	invocation_type = INVOCATION_WHISPER

	charge_required = TRUE
	charge_time = 1 SECONDS
	hold_drain = 1
	charge_slowdown = 3
	charge_sound = null
	cooldown_time = 150 SECONDS

	associated_skill = /datum/skill/magic/arcane
	point_cost = 1
	spell_tier = 1
	spell_impact_intensity = SPELL_IMPACT_NONE
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z

/datum/action/cooldown/spell/mirror_transform/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/user = cast_on
	if(!istype(user))
		return FALSE

	ADD_TRAIT(user, TRAIT_MIRROR_MAGIC, TRAIT_GENERIC)
	user.visible_message(span_notice("[user]'s reflection shimmers briefly."), span_notice("You feel a connection to mirrors forming..."))

	addtimer(CALLBACK(src, PROC_REF(remove_mirror_magic), user), 5 MINUTES)
	return TRUE

/datum/action/cooldown/spell/mirror_transform/proc/remove_mirror_magic(mob/living/carbon/human/user)
	if(!QDELETED(user))
		REMOVE_TRAIT(user, TRAIT_MIRROR_MAGIC, TRAIT_GENERIC)
		to_chat(user, span_warning("Your connection to mirrors fades away."))

/proc/perform_mirror_transform(mob/living/carbon/human/user)
	if (!user)
		return
	var/should_update = FALSE
	var/list/choices = list("Reset Appearance", "Accessory", "Breast Quantity", "Breast Size", "Ears", "Ear Color One", "Ear Color Two", "Eye Color", "Skin Color", "Skin Color 2", "Skin Color 3", "Facial Hairstyle", "Facial Hair Color", "Face Detail", "Hairstyle", "Hair Primary Color", "Hair Secondary Gradient", "Hair Secondary Natural Color", "Hair Third Gradient", "Hair Third Dye Color", "Horns", "Horn Color", "Penis", "Penis Color", "Penis Color 2", "Penis Size", "Tail", "Tail Color One", "Tail Color Two", "Tail Color Three", "Snout", "Snout Color One", "Snout Color Two", "Snout Color Three", "Fluff", "Fluff Color One", "Fluff Color Two", "Testicles", "Testicles Color", "Testicle Size", "Vagina", "Wings", "Wing Color")
	if(HAS_TRAIT(user, TRAIT_EDIT_DESCRIPTORS))
		choices += "Descriptors"
	var/chosen = input(user, "Change what?", "Appearance") as null|anything in choices

	if(!chosen)
		return

	switch(chosen)
		if("Reset Appearance")
			if(!user.client?.prefs)
				to_chat(user, span_warning("You don't have character preferences saved!"))
				return
			if(user.get_saved_name() != user.pref_base_name)
				to_chat(user, span_warning("You can only reset to the appearance of the character you are currently playing!"))
				return
			if(alert(user, "Reset your appearance to match your character preferences? This will reapply all physical features, colors, and descriptors but won't change your name, skills, or abilities.", "Reset Appearance", "Yes", "No") != "Yes")
				return
			if(!user.client?.prefs)
				return
			if(user.get_saved_name() != user.pref_base_name)
				to_chat(user, span_warning("You can only reset to the appearance of the character you are currently playing!"))
				return

			var/original_age = user.age
			if(!user.reapply_preferences())
				return
			user.age = original_age
			to_chat(user, span_notice("Your appearance has been reset to match your character preferences."))
			should_update = TRUE

		if("Hairstyle")
			var/datum/customizer_choice/bodypart_feature/hair/head/humanoid/hair_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/head/humanoid)
			var/list/valid_hairstyles = list()
			for(var/hair_type in hair_choice.sprite_accessories)
				var/datum/sprite_accessory/hair/head/hair = new hair_type()
				valid_hairstyles[hair.name] = hair_type

			var/new_style = input(user, "Choose your hairstyle", "Hair Styling") as null|anything in valid_hairstyles
			if(new_style)
				var/obj/item/bodypart/head/head = user.get_bodypart(BODY_ZONE_HEAD)
				if(head && head.bodypart_features)
					var/datum/bodypart_feature/hair/head/current_hair = null
					for(var/datum/bodypart_feature/hair/head/hair_feature in head.bodypart_features)
						current_hair = hair_feature
						break

					if(current_hair)
						var/datum/customizer_entry/hair/hair_entry = new()
						hair_entry.hair_color = current_hair.hair_color

						if(istype(current_hair, /datum/bodypart_feature/hair/head))
							hair_entry.natural_gradient = current_hair.natural_gradient
							hair_entry.natural_color = current_hair.natural_color
							if(hasvar(current_hair, "hair_dye_gradient"))
								hair_entry.dye_gradient = current_hair.hair_dye_gradient
							if(hasvar(current_hair, "hair_dye_color"))
								hair_entry.dye_color = current_hair.hair_dye_color

						var/datum/bodypart_feature/hair/head/new_hair = new()
						new_hair.set_accessory_type(valid_hairstyles[new_style], hair_entry.hair_color, user)

						hair_choice.customize_feature(new_hair, user, null, hair_entry)

						head.remove_bodypart_feature(current_hair)
						head.add_bodypart_feature(new_hair)
						should_update = TRUE

		if("Hair Primary Color")
			var/new_hair_color = color_pick_sanitized(user, "Choose your hair color", "Primary Hair Color", user.hair_color)
			if(new_hair_color)
				var/obj/item/bodypart/head/head = user.get_bodypart(BODY_ZONE_HEAD)
				if(head && head.bodypart_features)
					var/datum/customizer_choice/bodypart_feature/hair/head/humanoid/hair_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/head/humanoid)

					var/datum/customizer_entry/hair/hair_entry = new()
					hair_entry.hair_color = sanitize_hexcolor(new_hair_color, 6, TRUE)

					var/datum/bodypart_feature/hair/head/current_hair = null
					for(var/datum/bodypart_feature/hair/head/hair_feature in head.bodypart_features)
						current_hair = hair_feature
						break

					if(current_hair)
						var/datum/bodypart_feature/hair/head/new_hair = new()

						new_hair.set_accessory_type(current_hair.accessory_type, null, user)

						hair_choice.customize_feature(new_hair, user, null, hair_entry)

						user.hair_color = hair_entry.hair_color
						user.dna.update_ui_block(DNA_HAIR_COLOR_BLOCK)

						head.remove_bodypart_feature(current_hair)
						head.add_bodypart_feature(new_hair)

						user.dna.species.handle_body(user)
						user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
						should_update = TRUE

		if("Facial Hair Color")
			var/new_facial_hair_color = color_pick_sanitized(user, "Choose your facial hair color", "Facial Hair Color", user.facial_hair_color)
			if(new_facial_hair_color)
				var/obj/item/bodypart/head/head = user.get_bodypart(BODY_ZONE_HEAD)
				if(head && head.bodypart_features)
					var/datum/customizer_choice/bodypart_feature/hair/facial/humanoid/facial_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/facial/humanoid)

					var/datum/customizer_entry/hair/facial/facial_entry = new()

					var/datum/bodypart_feature/hair/facial/current_facial = null
					for(var/datum/bodypart_feature/hair/facial/facial_feature in head.bodypart_features)
						current_facial = facial_feature
						break

					if(current_facial)
						facial_entry.hair_color = sanitize_hexcolor(new_facial_hair_color, 6, TRUE)
						facial_entry.accessory_type = current_facial.accessory_type

						var/datum/bodypart_feature/hair/facial/new_facial = new()
						new_facial.set_accessory_type(current_facial.accessory_type, null, user)
						facial_choice.customize_feature(new_facial, user, null, facial_entry)

						user.facial_hair_color = facial_entry.hair_color
						user.dna.update_ui_block(DNA_FACIAL_HAIR_COLOR_BLOCK)
						head.remove_bodypart_feature(current_facial)
						head.add_bodypart_feature(new_facial)
						should_update = TRUE

		if("Eye Color")
			var/new_eye_color = color_pick_sanitized(user, "Choose your eye color", "Eye Color", user.eye_color)
			if(new_eye_color)
				new_eye_color = sanitize_hexcolor(new_eye_color, 6, TRUE)
				var/obj/item/organ/eyes/eyes = user.getorganslot(ORGAN_SLOT_EYES)
				if(eyes)
					eyes.Remove(user)
					eyes.eye_color = new_eye_color
					eyes.Insert(user, TRUE, FALSE)
				user.eye_color = new_eye_color
				user.dna.features["eye_color"] = new_eye_color
				user.dna.update_ui_block(DNA_EYE_COLOR_BLOCK)
				user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
				should_update = TRUE

		if("Skin Color")
			var/old_skintone = user.dna.species.use_skintones ? user.skin_tone : user.dna.features["mcolor"]
			var/new_skin_color = color_pick_sanitized(user, "Choose your skin color", "Skin Color", old_skintone)
			if(new_skin_color)
				if(user.dna.species.use_skintones)
					user.set_skin_tone(sanitize_hexcolor(new_skin_color, 6, FALSE))
				else
					user.set_mutant_color(sanitize_hexcolor(new_skin_color, 6, TRUE))
				user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
				should_update = TRUE

		if("Skin Color 2")
			var/new_skin_color = color_pick_sanitized(user, "Choose your skin color", "Skin Color", user.dna.features["mcolor2"])
			if(new_skin_color)
				user.dna.features["mcolor2"] = sanitize_hexcolor(new_skin_color, 6, TRUE)
			user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
			should_update = TRUE

		if("Skin Color 3")
			var/new_skin_color = color_pick_sanitized(user, "Choose your skin color", "Skin Color", user.dna.features["mcolor3"])
			if(new_skin_color)
				user.dna.features["mcolor3"] = sanitize_hexcolor(new_skin_color, 6, TRUE)
			user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
			should_update = TRUE

		if("Hair Secondary Gradient")
			var/datum/customizer_choice/bodypart_feature/hair/head/humanoid/hair_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/head/humanoid)
			var/list/valid_gradients = list()
			for(var/gradient_type in GLOB.hair_gradients)
				valid_gradients[gradient_type] = gradient_type

			var/new_style = input(user, "Choose your natural gradient", "Secondary Natural Hair Gradient") as null|anything in valid_gradients
			if(new_style)
				var/obj/item/bodypart/head/head = user.get_bodypart(BODY_ZONE_HEAD)
				if(head && head.bodypart_features)
					var/datum/bodypart_feature/hair/head/current_hair = null
					for(var/datum/bodypart_feature/hair/head/hair_feature in head.bodypart_features)
						current_hair = hair_feature
						break

					if(current_hair)
						var/datum/customizer_entry/hair/hair_entry = new()
						hair_entry.hair_color = current_hair.hair_color
						hair_entry.natural_gradient = valid_gradients[new_style]
						hair_entry.natural_color = current_hair.natural_color
						hair_entry.dye_gradient = current_hair.hair_dye_gradient
						hair_entry.dye_color = current_hair.hair_dye_color
						hair_entry.accessory_type = current_hair.accessory_type

						var/datum/bodypart_feature/hair/head/new_hair = new()
						new_hair.set_accessory_type(current_hair.accessory_type, null, user)
						hair_choice.customize_feature(new_hair, user, null, hair_entry)

						head.remove_bodypart_feature(current_hair)
						head.add_bodypart_feature(new_hair)
						should_update = TRUE

		if("Hair Secondary Natural Color")
			var/new_gradient_color = color_pick_sanitized(user, "Choose your natural gradient color", "Secondary Natural Hair Gradient Color", user.hair_color)
			if(new_gradient_color)
				var/obj/item/bodypart/head/head = user.get_bodypart(BODY_ZONE_HEAD)
				if(head && head.bodypart_features)
					var/datum/customizer_choice/bodypart_feature/hair/head/humanoid/hair_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/head/humanoid)

					var/datum/customizer_entry/hair/hair_entry = new()

					var/datum/bodypart_feature/hair/head/current_hair = null
					for(var/datum/bodypart_feature/hair/head/hair_feature in head.bodypart_features)
						current_hair = hair_feature
						break

					if(current_hair)
						hair_entry.hair_color = current_hair.hair_color
						hair_entry.natural_gradient = current_hair.natural_gradient
						hair_entry.natural_color = sanitize_hexcolor(new_gradient_color, 6, TRUE)
						hair_entry.dye_gradient = current_hair.hair_dye_gradient
						hair_entry.dye_color = current_hair.hair_dye_color
						hair_entry.accessory_type = current_hair.accessory_type

						var/datum/bodypart_feature/hair/head/new_hair = new()
						new_hair.set_accessory_type(current_hair.accessory_type, null, user)
						hair_choice.customize_feature(new_hair, user, null, hair_entry)

						head.remove_bodypart_feature(current_hair)
						head.add_bodypart_feature(new_hair)
						should_update = TRUE

		if("Hair Third Gradient")
			var/datum/customizer_choice/bodypart_feature/hair/head/humanoid/hair_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/head/humanoid)
			var/list/valid_gradients = list()
			for(var/gradient_type in GLOB.hair_gradients)
				valid_gradients[gradient_type] = gradient_type

			var/new_style = input(user, "Choose your dye gradient", "Hair Third Dye Gradient") as null|anything in valid_gradients
			if(new_style)
				var/obj/item/bodypart/head/head = user.get_bodypart(BODY_ZONE_HEAD)
				if(head && head.bodypart_features)
					var/datum/bodypart_feature/hair/head/current_hair = null
					for(var/datum/bodypart_feature/hair/head/hair_feature in head.bodypart_features)
						current_hair = hair_feature
						break

					if(current_hair)
						var/datum/customizer_entry/hair/hair_entry = new()
						hair_entry.hair_color = current_hair.hair_color
						hair_entry.natural_gradient = current_hair.natural_gradient
						hair_entry.natural_color = current_hair.natural_color
						hair_entry.dye_gradient = valid_gradients[new_style]
						hair_entry.dye_color = current_hair.hair_dye_color
						hair_entry.accessory_type = current_hair.accessory_type

						var/datum/bodypart_feature/hair/head/new_hair = new()
						new_hair.set_accessory_type(current_hair.accessory_type, null, user)
						hair_choice.customize_feature(new_hair, user, null, hair_entry)

						head.remove_bodypart_feature(current_hair)
						head.add_bodypart_feature(new_hair)
						should_update = TRUE

		if("Hair Third Dye Color")
			var/new_gradient_color = color_pick_sanitized(user, "Choose your third gradient hair color", "Third Hair Gradient Color", user.hair_color)
			if(new_gradient_color)
				var/obj/item/bodypart/head/head = user.get_bodypart(BODY_ZONE_HEAD)
				if(head && head.bodypart_features)
					var/datum/customizer_choice/bodypart_feature/hair/head/humanoid/hair_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/head/humanoid)

					var/datum/customizer_entry/hair/hair_entry = new()

					var/datum/bodypart_feature/hair/head/current_hair = null
					for(var/datum/bodypart_feature/hair/head/hair_feature in head.bodypart_features)
						current_hair = hair_feature
						break

					if(current_hair)
						hair_entry.hair_color = current_hair.hair_color
						hair_entry.natural_gradient = current_hair.natural_gradient
						hair_entry.natural_color = current_hair.natural_color
						hair_entry.dye_gradient = current_hair.hair_dye_gradient
						hair_entry.dye_color = sanitize_hexcolor(new_gradient_color, 6, TRUE)
						hair_entry.accessory_type = current_hair.accessory_type

						var/datum/bodypart_feature/hair/head/new_hair = new()
						new_hair.set_accessory_type(current_hair.accessory_type, null, user)
						hair_choice.customize_feature(new_hair, user, null, hair_entry)

						head.remove_bodypart_feature(current_hair)
						head.add_bodypart_feature(new_hair)
						should_update = TRUE

		if("Facial Hairstyle")
			var/datum/customizer_choice/bodypart_feature/hair/facial/humanoid/facial_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/facial/humanoid)
			var/list/valid_facial_hairstyles = list()
			for(var/facial_type in facial_choice.sprite_accessories)
				var/datum/sprite_accessory/hair/facial/facial = new facial_type()
				valid_facial_hairstyles[facial.name] = facial_type

			var/new_style = input(user, "Choose your facial hairstyle", "Hair Styling") as null|anything in valid_facial_hairstyles
			if(new_style)
				var/obj/item/bodypart/head/head = user.get_bodypart(BODY_ZONE_HEAD)
				if(head && head.bodypart_features)
					var/datum/bodypart_feature/hair/facial/current_facial = null
					for(var/datum/bodypart_feature/hair/facial/facial_feature in head.bodypart_features)
						current_facial = facial_feature
						break

					if(current_facial)
						var/datum/customizer_entry/hair/facial/facial_entry = new()
						facial_entry.hair_color = current_facial.hair_color

						var/datum/bodypart_feature/hair/facial/new_facial = new()
						new_facial.set_accessory_type(valid_facial_hairstyles[new_style], facial_entry.hair_color, user)

						facial_choice.customize_feature(new_facial, user, null, facial_entry)

						head.remove_bodypart_feature(current_facial)
						head.add_bodypart_feature(new_facial)
						should_update = TRUE

		if("Accessory")
			var/datum/customizer_choice/bodypart_feature/accessory/accessory_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/accessory)
			var/list/valid_accessories = list("none")
			for(var/accessory_type in accessory_choice.sprite_accessories)
				var/datum/sprite_accessory/accessory/acc = new accessory_type()
				valid_accessories[acc.name] = accessory_type

			var/new_style = input(user, "Choose your accessory", "Accessory Styling") as null|anything in valid_accessories
			if(new_style)
				var/obj/item/bodypart/head/head = user.get_bodypart(BODY_ZONE_HEAD)
				if(head && head.bodypart_features)
					for(var/datum/bodypart_feature/accessory/old_acc in head.bodypart_features)
						head.remove_bodypart_feature(old_acc)
						break

					if(new_style != "none")
						var/datum/bodypart_feature/accessory/accessory_feature = new()
						accessory_feature.set_accessory_type(valid_accessories[new_style], user.hair_color, user)
						head.add_bodypart_feature(accessory_feature)
					should_update = TRUE

		if("Face Detail")
			var/datum/customizer_choice/bodypart_feature/face_detail/face_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/face_detail)
			var/list/valid_details = list("none")
			for(var/detail_type in face_choice.sprite_accessories)
				var/datum/sprite_accessory/face_detail/detail = new detail_type()
				valid_details[detail.name] = detail_type

			var/new_detail = input(user, "Choose your face detail", "Face Detail") as null|anything in valid_details
			if(new_detail)
				var/obj/item/bodypart/head/head = user.get_bodypart(BODY_ZONE_HEAD)
				if(head && head.bodypart_features)
					for(var/datum/bodypart_feature/face_detail/old_detail in head.bodypart_features)
						head.remove_bodypart_feature(old_detail)
						break

					if(new_detail != "none")
						var/datum/bodypart_feature/face_detail/detail_feature = new()
						detail_feature.set_accessory_type(valid_details[new_detail], user.hair_color, user)
						head.add_bodypart_feature(detail_feature)
					should_update = TRUE

		if("Penis", "Testicles")
			var/slot = chosen == "Penis" ? ORGAN_SLOT_PENIS : ORGAN_SLOT_TESTICLES
			var/obj/item/bodypart/taur/body = user.get_bodypart(BODY_ZONE_TAUR)
			var/body_type = body?.type
			var/standard_sprites = user.dna.features["standard_[slot]"]
			var/list/options = get_mirror_genital_options(slot, body_type, standard_sprites)
			var/list/labels = list("none")
			var/list/label_counts = list()
			for(var/list/option in options)
				labels[avoid_assoc_duplicate_keys(option["name"], label_counts)] = option

			var/selection = input(user, "Choose your [LOWER_TEXT(chosen)] type", "[chosen] Customization") as null|anything in labels
			if(!selection || QDELETED(user))
				return
			body = user.get_bodypart(BODY_ZONE_TAUR)
			if(body_type != body?.type || standard_sprites != user.dna.features["standard_[slot]"])
				return
			if(selection == "none")
				var/obj/item/organ/organ = user.getorganslot(slot)
				if(!organ)
					return
				organ.Remove(user)
				qdel(organ)
			else
				var/list/choice_data = labels[selection]
				if(!apply_mirror_genital_appearance(user, slot, choice_data))
					return
			should_update = TRUE

		if("Penis Color", "Penis Color 2")
			var/obj/item/organ/penis/penis = user.getorganslot(ORGAN_SLOT_PENIS)
			if(!penis)
				to_chat(user, span_warning("You don't have a penis!"))
				return
			var/list/current_colors = color_string_to_list(penis.accessory_colors)
			var/default_color = user.dna.features["mcolor"] || "#FFFFFF"
			if(!length(current_colors))
				current_colors = list(default_color, default_color)
			else if(length(current_colors) < 2)
				current_colors += current_colors[1]
			var/color_index = chosen == "Penis Color" ? 1 : 2
			var/new_color = color_pick_sanitized(user, "Choose your [LOWER_TEXT(chosen)]", chosen, current_colors[color_index])
			if(!new_color)
				return
			penis.Remove(user)
			current_colors[color_index] = sanitize_hexcolor(new_color, 6, TRUE)
			penis.accessory_colors = color_list_to_string(current_colors)
			penis.Insert(user, TRUE, FALSE)
			user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
			should_update = TRUE

		if("Testicles Color")
			var/obj/item/organ/testicles/testicles = user.getorganslot(ORGAN_SLOT_TESTICLES)
			if(!testicles)
				to_chat(user, span_warning("You don't have testicles!"))
				return
			var/list/current_colors = color_string_to_list(testicles.accessory_colors)
			var/default_color = user.dna.features["mcolor"] || "#FFFFFF"
			if(!length(current_colors))
				current_colors = list(default_color)
			var/new_color = color_pick_sanitized(user, "Choose your testicles color", "Testicles Color", current_colors[1])
			if(!new_color)
				return
			testicles.Remove(user)
			current_colors[1] = sanitize_hexcolor(new_color, 6, TRUE)
			testicles.accessory_colors = color_list_to_string(current_colors)
			testicles.Insert(user, TRUE, FALSE)
			user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
			should_update = TRUE

		if("Breast Quantity")
			var/list/valid_breast_types = list("none")
			for(var/breast_path in subtypesof(/datum/sprite_accessory/breasts))
				var/datum/sprite_accessory/breasts/breasts = new breast_path()
				valid_breast_types[breasts.name] = breast_path

			var/new_style = input(user, "Choose your breast type", "Breast Customization") as null|anything in valid_breast_types

			if(new_style)
				if(new_style == "none")
					var/obj/item/organ/breasts/breasts = user.getorganslot(ORGAN_SLOT_BREASTS)
					if(breasts)
						breasts.Remove(user)
						qdel(breasts)
						user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
						should_update = TRUE
				else
					var/obj/item/organ/breasts/breasts = user.getorganslot(ORGAN_SLOT_BREASTS)
					if(!breasts)
						breasts = new()
						breasts.Insert(user, TRUE, FALSE)

					breasts.accessory_type = valid_breast_types[new_style]
					var/datum/sprite_accessory/breasts/breasts_type = SPRITE_ACCESSORY(breasts.accessory_type)
					breasts.accessory_colors = breasts_type.get_default_colors(color_key_source_list_from_carbon(user))
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE

		if("Vagina")
			var/list/valid_vagina_types = list("none", "human", "hairy", "spade", "furred", "gaping", "cloaca")
			var/new_style = input(user, "Choose your vagina type", "Vagina Customization") as null|anything in valid_vagina_types

			if(new_style)
				if(new_style == "none")
					var/obj/item/organ/vagina/vagina = user.getorganslot(ORGAN_SLOT_VAGINA)
					if(vagina)
						vagina.Remove(user)
						qdel(vagina)
						user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
						should_update = TRUE
				else
					var/obj/item/organ/vagina/vagina = user.getorganslot(ORGAN_SLOT_VAGINA)
					if(!vagina)
						vagina = new()
						vagina.Insert(user, TRUE, FALSE)
					vagina.accessory_type = valid_vagina_types[new_style]

					var/new_color = color_pick_sanitized(user, "Choose your vagina color", "Vagina Color", vagina.color || user.dna.features["mcolor"])
					if(new_color)
						vagina.color = sanitize_hexcolor(new_color, 6, TRUE)
					else
						var/datum/sprite_accessory/vagina/vag_type = SPRITE_ACCESSORY(vagina.accessory_type)
						vagina.color = vag_type.get_default_colors(color_key_source_list_from_carbon(user))

					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE

		if("Breast Size")
			var/list/breast_sizes = list("Flat", "Slight", "Small", "Moderate", "Large", "Generous", "Heavy", "Massive", "Heaping", "Obscene")
			var/new_size = input(user, "Choose your breast size", "Breast Size") as null|anything in breast_sizes
			if(new_size)
				var/obj/item/organ/breasts/breasts = user.getorganslot(ORGAN_SLOT_BREASTS)
				if(breasts)
					var/size_num
					switch(new_size)
						if("Flat")
							size_num = 0
						if("Slight")
							size_num = 1
						if("Small")
							size_num = 2
						if("Moderate")
							size_num = 3
						if("Large")
							size_num = 4
						if("Generous")
							size_num = 5
						if("Heavy")
							size_num = 6
						if("Massive")
							size_num = 7
						if("Heaping")
							size_num = 8
						if("Obscene")
							size_num = 9

					breasts.breast_size = size_num
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE

		if("Penis Size")
			var/list/penis_sizes = list("tiny", "small", "average", "large", "massive")
			var/new_size = input(user, "Choose your penis size", "Penis Size") as null|anything in penis_sizes
			if(new_size)
				var/obj/item/organ/penis/penis = user.getorganslot(ORGAN_SLOT_PENIS)
				if(penis)
					if(new_size == "massive" && !HAS_TRAIT(user, TRAIT_MASSIVE_PINTLE))
						if(alert(user, "Become massive for [MASSIVE_PENIS_TRIUMPH_COST] TRIUMPHS? This can be undone and reapplied without cost.", "Penis Size", "Yes", "No") != "Yes")
							return
						if(penis.owner != user || HAS_TRAIT(user, TRAIT_MASSIVE_PINTLE))
							return
						if(user.get_triumphs() < MASSIVE_PENIS_TRIUMPH_COST)
							to_chat(user, span_warning("I don't have enough TRIUMPH ([MASSIVE_PENIS_TRIUMPH_COST] TRI) to support such a great endowment."))
							return
						user.adjust_triumphs(-MASSIVE_PENIS_TRIUMPH_COST, FALSE)
						SStriumphs.record_triumph_sink(TRIUMPH_SINK_MASSIVE_PINTLE, MASSIVE_PENIS_TRIUMPH_COST)
						ADD_TRAIT(user, TRAIT_MASSIVE_PINTLE, TRAIT_GENERIC)

					var/size_num
					switch(new_size)
						if("tiny")
							size_num = 0
						if("small")
							size_num = 1
						if("average")
							size_num = 2
						if("large", "massive")
							size_num = 3

					penis.set_penis_size(size_num)
					penis.set_massive(new_size == "massive")
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE

		if("Testicle Size")
			var/list/testicle_sizes = list("small", "average", "large")
			var/new_size = input(user, "Choose your testicle size", "Testicle Size") as null|anything in testicle_sizes
			if(new_size)
				var/obj/item/organ/testicles/testicles = user.getorganslot(ORGAN_SLOT_TESTICLES)
				if(testicles)
					var/size_num
					switch(new_size)
						if("small")
							size_num = 1
						if("average")
							size_num = 2
						if("large")
							size_num = 3

					testicles.ball_size = size_num
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE

		if("Tail")
			var/list/valid_tails = list("none")
			for(var/tail_path in subtypesof(/datum/sprite_accessory/tail))
				var/datum/sprite_accessory/tail/tail = new tail_path()
				valid_tails[tail.name] = tail_path

			var/new_style = input(user, "Choose your tail", "Tail Customization") as null|anything in valid_tails
			if(new_style)
				if(new_style == "none")
					var/obj/item/organ/tail/tail = user.getorganslot(ORGAN_SLOT_TAIL)
					if(tail)
						tail.Remove(user)
						qdel(tail)
						user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
						should_update = TRUE
				else
					var/obj/item/organ/tail/tail = user.getorganslot(ORGAN_SLOT_TAIL)
					var/new_accessory_type = valid_tails[new_style]
					var/wants_tail_maw = new_accessory_type == /datum/sprite_accessory/tail/manticore || (new_accessory_type in GLOB.manticore_plain_tailmaw_accessories)
					if(!tail || wants_tail_maw != istype(tail, /obj/item/organ/tail/manticore))
						var/new_tail_type = wants_tail_maw ? /obj/item/organ/tail/manticore : /obj/item/organ/tail/anthro
						tail = new new_tail_type()
						tail.Insert(user, TRUE, FALSE)
					tail.accessory_type = new_accessory_type
					var/datum/sprite_accessory/tail/tail_type = SPRITE_ACCESSORY(tail.accessory_type)
					tail.accessory_colors = tail_type.get_default_colors(color_key_source_list_from_carbon(user))
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE

		if("Tail Color One")
			var/obj/item/organ/tail/tail = user.getorganslot(ORGAN_SLOT_TAIL)
			if(tail)
				var/new_color = color_pick_sanitized(user, "Choose your primary tail color", "Tail Color One", "#FFFFFF")
				if(new_color)
					tail.Remove(user)
					var/list/colors = list()
					if(tail.accessory_colors)
						colors = color_string_to_list(tail.accessory_colors)
					if(!length(colors))
						colors = list("#FFFFFF", "#FFFFFF", "#FFFFFF")
					colors[1] = sanitize_hexcolor(new_color, 6, TRUE)
					tail.accessory_colors = color_list_to_string(colors)
					tail.Insert(user, TRUE, FALSE)
					user.dna.features["tail_color"] = colors[1]
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE
			else
				to_chat(user, span_warning("You don't have a tail!"))

		if("Tail Color Two")
			var/obj/item/organ/tail/tail = user.getorganslot(ORGAN_SLOT_TAIL)
			if(tail)
				var/new_color = color_pick_sanitized(user, "Choose your secondary tail color", "Tail Color Two", "#FFFFFF")
				if(new_color)
					tail.Remove(user)
					var/list/colors = list()
					if(tail.accessory_colors)
						colors = color_string_to_list(tail.accessory_colors)
					if(!length(colors))
						colors = list("#FFFFFF", "#FFFFFF", "#FFFFFF")
					colors[2] = sanitize_hexcolor(new_color, 6, TRUE)
					tail.accessory_colors = color_list_to_string(colors)
					tail.Insert(user, TRUE, FALSE)
					user.dna.features["tail_color2"] = colors[2]
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE
			else
				to_chat(user, span_warning("You don't have a tail!"))

		if("Tail Color Three")
			var/obj/item/organ/tail/tail = user.getorganslot(ORGAN_SLOT_TAIL)
			if(tail)
				var/new_color = color_pick_sanitized(user, "Choose your tertiary tail color", "Tail Color Three", "#FFFFFF")
				if(new_color)
					tail.Remove(user)
					var/list/colors = list()
					if(tail.accessory_colors)
						colors = color_string_to_list(tail.accessory_colors)
					if(!length(colors))
						colors = list("#FFFFFF", "#FFFFFF", "#FFFFFF")
					colors[3] = sanitize_hexcolor(new_color, 6, TRUE)
					tail.accessory_colors = color_list_to_string(colors)
					tail.Insert(user, TRUE, FALSE)
					user.dna.features["tail_color2"] = colors[3]
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE
			else
				to_chat(user, span_warning("You don't have a tail!"))

		if("Snout")
			var/list/valid_snouts = list("none")
			for(var/snout_path in subtypesof(/datum/sprite_accessory/snout))
				var/datum/sprite_accessory/snout/snout = new snout_path()
				valid_snouts[snout.name] = snout_path

			var/new_style = input(user, "Choose your snout", "Snout Customization") as null|anything in valid_snouts
			if(new_style)
				if(new_style == "none")
					var/obj/item/organ/snout/snout = user.getorganslot(ORGAN_SLOT_SNOUT)
					if(snout)
						snout.Remove(user)
						qdel(snout)
						user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
						should_update = TRUE
				else
					var/obj/item/organ/snout/snout = user.getorganslot(ORGAN_SLOT_SNOUT)
					if(!snout)
						snout = new /obj/item/organ/snout/anthro()
						snout.Insert(user, TRUE, FALSE)
					snout.accessory_type = valid_snouts[new_style]
					var/datum/sprite_accessory/snout/snout_type = SPRITE_ACCESSORY(snout.accessory_type)
					snout.accessory_colors = snout_type.get_default_colors(color_key_source_list_from_carbon(user))
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE

		if("Snout Color One")
			var/obj/item/organ/snout/snout = user.getorganslot(ORGAN_SLOT_SNOUT)
			if(snout)
				var/new_color = color_pick_sanitized(user, "Choose your primary snout color", "Snout Color One", "#FFFFFF")
				if(new_color)
					snout.Remove(user)
					var/list/colors = list()
					if(snout.accessory_colors)
						colors = color_string_to_list(snout.accessory_colors)
					if(!length(colors))
						colors = list("#FFFFFF", "#FFFFFF", "#FFFFFF")
					colors[1] = sanitize_hexcolor(new_color, 6, TRUE)
					snout.accessory_colors = color_list_to_string(colors)
					snout.Insert(user, TRUE, FALSE)
					user.dna.features["snout_color"] = colors[1]
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE
			else
				to_chat(user, span_warning("You don't have a snout!"))

		if("Snout Color Two")
			var/obj/item/organ/snout/snout = user.getorganslot(ORGAN_SLOT_SNOUT)
			if(snout)
				var/new_color = color_pick_sanitized(user, "Choose your secondary snout color", "Snout Color Two", "#FFFFFF")
				if(new_color)
					snout.Remove(user)
					var/list/colors = list()
					if(snout.accessory_colors)
						colors = color_string_to_list(snout.accessory_colors)
					if(!length(colors))
						colors = list("#FFFFFF", "#FFFFFF", "#FFFFFF")
					colors[2] = sanitize_hexcolor(new_color, 6, TRUE)
					snout.accessory_colors = color_list_to_string(colors)
					snout.Insert(user, TRUE, FALSE)
					user.dna.features["snout_color2"] = colors[2]
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE
			else
				to_chat(user, span_warning("You don't have a snout!"))

		if("Snout Color Three")
			var/obj/item/organ/snout/snout = user.getorganslot(ORGAN_SLOT_SNOUT)
			if(snout)
				var/new_color = color_pick_sanitized(user, "Choose your tertiary snout color", "Snout Color Three", "#FFFFFF")
				if(new_color)
					snout.Remove(user)
					var/list/colors = list()
					if(snout.accessory_colors)
						colors = color_string_to_list(snout.accessory_colors)
					if(!length(colors))
						colors = list("#FFFFFF", "#FFFFFF", "#FFFFFF")
					colors[3] = sanitize_hexcolor(new_color, 6, TRUE)
					snout.accessory_colors = color_list_to_string(colors)
					snout.Insert(user, TRUE, FALSE)
					user.dna.features["snout_color2"] = colors[3]
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE
			else
				to_chat(user, span_warning("You don't have a snout!"))

		if("Fluff")
			var/list/valid_neck_features = list("none")
			for(var/neck_feature_path in subtypesof(/datum/sprite_accessory/neck_feature))
				var/datum/sprite_accessory/neck_feature/neck_feature = new neck_feature_path()
				valid_neck_features[neck_feature.name] = neck_feature_path

			var/new_style = input(user, "Choose your fluff", "Fluff Customization") as null|anything in valid_neck_features
			if(new_style)
				if(new_style == "none")
					var/obj/item/organ/neck_feature/neck_feature = user.getorganslot(ORGAN_SLOT_NECK_FEATURE)
					if(neck_feature)
						neck_feature.Remove(user)
						qdel(neck_feature)
						user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
						should_update = TRUE
				else
					var/obj/item/organ/neck_feature/neck_feature = user.getorganslot(ORGAN_SLOT_NECK_FEATURE)
					if(!neck_feature)
						neck_feature = new /obj/item/organ/neck_feature/anthro_fluff()
						neck_feature.Insert(user, TRUE, FALSE)
					neck_feature.accessory_type = valid_neck_features[new_style]
					var/datum/sprite_accessory/neck_feature/neck_feature_type = SPRITE_ACCESSORY(neck_feature.accessory_type)
					neck_feature.accessory_colors = neck_feature_type.get_default_colors(color_key_source_list_from_carbon(user))
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE

		if("Fluff Color One")
			var/obj/item/organ/neck_feature/neck_feature = user.getorganslot(ORGAN_SLOT_NECK_FEATURE)
			if(neck_feature)
				var/new_color = color_pick_sanitized(user, "Choose your primary neck_feature color", "Neck_feature Color One", "#FFFFFF")
				if(new_color)
					neck_feature.Remove(user)
					var/list/colors = list()
					if(neck_feature.accessory_colors)
						colors = color_string_to_list(neck_feature.accessory_colors)
					if(!length(colors))
						colors = list("#FFFFFF", "#FFFFFF")
					colors[1] = sanitize_hexcolor(new_color, 6, TRUE)
					neck_feature.accessory_colors = color_list_to_string(colors)
					neck_feature.Insert(user, TRUE, FALSE)
					user.dna.features["neck_feature_color"] = colors[1]
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE
			else
				to_chat(user, span_warning("You don't have fluff!"))

		if("Fluff Color Two")
			var/obj/item/organ/neck_feature/neck_feature = user.getorganslot(ORGAN_SLOT_NECK_FEATURE)
			if(neck_feature)
				var/new_color = color_pick_sanitized(user, "Choose your secondary neck_feature color", "Neck_feature Color Two", "#FFFFFF")
				if(new_color)
					neck_feature.Remove(user)
					var/list/colors = list()
					if(neck_feature.accessory_colors)
						colors = color_string_to_list(neck_feature.accessory_colors)
					if(!length(colors))
						colors = list("#FFFFFF", "#FFFFFF")
					colors[2] = sanitize_hexcolor(new_color, 6, TRUE)
					neck_feature.accessory_colors = color_list_to_string(colors)
					neck_feature.Insert(user, TRUE, FALSE)
					user.dna.features["neck_feature_color2"] = colors[2]
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE
			else
				to_chat(user, span_warning("You don't have fluff!"))

		if("Ears")
			var/list/valid_ears = list("none")
			for(var/ears_path in subtypesof(/datum/sprite_accessory/ears))
				var/datum/sprite_accessory/ears/ears = new ears_path()
				valid_ears[ears.name] = ears_path

			var/new_style = input(user, "Choose your ears", "Ears Customization") as null|anything in valid_ears
			if(new_style)
				if(new_style == "none")
					var/obj/item/organ/ears/ears = user.getorganslot(ORGAN_SLOT_EARS)
					if(ears)
						ears.Remove(user)
						qdel(ears)
						user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
						should_update = TRUE
				else
					var/obj/item/organ/ears/ears = user.getorganslot(ORGAN_SLOT_EARS)
					if(!ears)
						ears = new /obj/item/organ/ears()
						ears.Insert(user, TRUE, FALSE)
					ears.accessory_type = valid_ears[new_style]
					var/datum/sprite_accessory/ears/ears_type = SPRITE_ACCESSORY(ears.accessory_type)
					ears.accessory_colors = ears_type.get_default_colors(color_key_source_list_from_carbon(user))
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE

		if("Ear Color One")
			var/obj/item/organ/ears/ears = user.getorganslot(ORGAN_SLOT_EARS)
			if(ears)
				var/new_color = color_pick_sanitized(user, "Choose your primary ear color", "Ear Color One", "#FFFFFF")
				if(new_color)
					ears.Remove(user)
					var/list/colors = list()
					if(ears.accessory_colors)
						colors = color_string_to_list(ears.accessory_colors)
					if(!length(colors))
						colors = list("#FFFFFF", "#FFFFFF")
					colors[1] = sanitize_hexcolor(new_color, 6, TRUE)
					ears.accessory_colors = color_list_to_string(colors)
					ears.Insert(user, TRUE, FALSE)
					user.dna.features["ears_color"] = colors[1]
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE
			else
				to_chat(user, span_warning("You don't have ears!"))

		if("Ear Color Two")
			var/obj/item/organ/ears/ears = user.getorganslot(ORGAN_SLOT_EARS)
			if(ears)
				var/new_color = color_pick_sanitized(user, "Choose your secondary ear color", "Ear Color Two", "#FFFFFF")
				if(new_color)
					ears.Remove(user)
					var/list/colors = list()
					if(ears.accessory_colors)
						colors = color_string_to_list(ears.accessory_colors)
					if(!length(colors))
						colors = list("#FFFFFF", "#FFFFFF")
					colors[2] = sanitize_hexcolor(new_color, 6, TRUE)
					ears.accessory_colors = color_list_to_string(colors)
					ears.Insert(user, TRUE, FALSE)
					user.dna.features["ears_color2"] = colors[2]
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE
			else
				to_chat(user, span_warning("You don't have a ears!"))

		if("Horns")
			var/list/valid_horns = list("none")
			for(var/horns_path in subtypesof(/datum/sprite_accessory/horns))
				var/datum/sprite_accessory/horns/horns = new horns_path()
				valid_horns[horns.name] = horns_path

			var/new_style = input(user, "Choose your horns", "Horns Customization") as null|anything in valid_horns
			if(new_style)
				if(new_style == "none")
					var/obj/item/organ/horns/horns = user.getorganslot(ORGAN_SLOT_HORNS)
					if(horns)
						horns.Remove(user)
						qdel(horns)
						user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
						should_update = TRUE
				else
					var/obj/item/organ/horns/horns = user.getorganslot(ORGAN_SLOT_HORNS)
					if(!horns)
						horns = new /obj/item/organ/horns()
						horns.Insert(user, TRUE, FALSE)
					horns.accessory_type = valid_horns[new_style]
					var/datum/sprite_accessory/horns/horns_type = SPRITE_ACCESSORY(horns.accessory_type)
					horns.accessory_colors = horns_type.get_default_colors(color_key_source_list_from_carbon(user))
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE

		if("Horn Color")
			var/obj/item/organ/horns/horns = user.getorganslot(ORGAN_SLOT_HORNS)
			if(horns)
				var/new_color = color_pick_sanitized(user, "Choose your primary ear color", "Ear Color One", "#FFFFFF")
				if(new_color)
					horns.Remove(user)
					var/list/colors = list()
					if(horns.accessory_colors)
						colors = color_string_to_list(horns.accessory_colors)
					if(!length(colors))
						colors = list("#FFFFFF", "#FFFFFF")
					colors[1] = sanitize_hexcolor(new_color, 6, TRUE)
					horns.accessory_colors = color_list_to_string(colors)
					horns.Insert(user, TRUE, FALSE)
					user.dna.features["horns_color"] = colors[1]
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE
			else
				to_chat(user, span_warning("You don't have horns!"))

		if("Wings")
			var/list/valid_wings = list("none")
			for(var/wings_path in subtypesof(/datum/sprite_accessory/wings))
				var/datum/sprite_accessory/wings/wings = new wings_path()
				valid_wings[wings.name] = wings_path

			var/new_style = input(user, "Choose your wings", "Wings Customization") as null|anything in valid_wings
			if(new_style)
				if(new_style == "none")
					var/obj/item/organ/wings/wings = user.getorganslot(ORGAN_SLOT_WINGS)
					if(wings)
						wings.Remove(user)
						qdel(wings)
						user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
						should_update = TRUE
				else
					var/obj/item/organ/wings/wings = user.getorganslot(ORGAN_SLOT_WINGS)
					if(!wings)
						wings = new /obj/item/organ/wings()
						wings.Insert(user, TRUE, FALSE)
					wings.accessory_type = valid_wings[new_style]
					var/datum/sprite_accessory/wings/wings_type = SPRITE_ACCESSORY(wings.accessory_type)
					wings.accessory_colors = wings_type.get_default_colors(color_key_source_list_from_carbon(user))
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE

		if("Wing Color")
			var/obj/item/organ/wings/wings = user.getorganslot(ORGAN_SLOT_WINGS)
			if(wings)
				var/new_color = color_pick_sanitized(user, "Choose your primary wing color", "Wing Color One", "#FFFFFF")
				if(new_color)
					wings.Remove(user)
					var/list/colors = list()
					if(wings.accessory_colors)
						colors = color_string_to_list(wings.accessory_colors)
					if(!length(colors))
						colors = list("#FFFFFF", "#FFFFFF")
					colors[1] = sanitize_hexcolor(new_color, 6, TRUE)
					wings.accessory_colors = color_list_to_string(colors)
					wings.Insert(user, TRUE, FALSE)
					user.dna.features["wings_color"] = colors[1]
					user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
					should_update = TRUE
			else
				to_chat(user, span_warning("You don't have wings!"))

		if("Descriptors")
			var/list/species_choices = user.dna.species.descriptor_choices
			if(!length(species_choices))
				to_chat(user, span_warning("Your species has no standard descriptors to modify."))
				return
			var/list/choice_map = list()
			for(var/path in species_choices)
				var/datum/descriptor_choice/C = DESCRIPTOR_CHOICE(path)
				choice_map[C.name] = path
			var/choice_name = input(user, "Which feature do you want to describe?", "Standard Descriptors") as null|anything in choice_map
			if(!choice_name)
				return
			var/choice_type = choice_map[choice_name]
			var/datum/descriptor_choice/chosen_datum = DESCRIPTOR_CHOICE(choice_type)
			var/list/picklist = list()
			for(var/desc_type in chosen_datum.descriptors)
				var/datum/mob_descriptor/descriptor = MOB_DESCRIPTOR(desc_type)
				if(descriptor)
					picklist[descriptor.name] = desc_type
			var/picked_name = input(user, "Choose a new description for [choice_name]:", "Describe Myself") as null|anything in picklist
			if(picked_name)
				for(var/old_path in picklist)
					user.remove_mob_descriptor(picklist[old_path])
				user.add_mob_descriptor(picklist[picked_name])
				should_update = TRUE

	if(should_update)
		user.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)

/// Maps each selectable appearance to the organ to create if the slot is empty.
/proc/get_mirror_genital_options(slot, taur_type, standard_sprites = FALSE)
	var/list/options = list()
	var/list/choice_types
	var/taur_choice_base
	if(uses_taur_genital_sprites(taur_type, standard_sprites))
		var/datum/customizer/catalogue = slot == ORGAN_SLOT_PENIS ? CUSTOMIZER(/datum/customizer/organ/penis/taur) : CUSTOMIZER(/datum/customizer/organ/testicles/taur)
		choice_types = catalogue.customizer_choices
	else
		var/choice_base = slot == ORGAN_SLOT_PENIS ? /datum/customizer_choice/organ/penis : /datum/customizer_choice/organ/testicles
		taur_choice_base = slot == ORGAN_SLOT_PENIS ? /datum/customizer_choice/organ/penis/taur : /datum/customizer_choice/organ/testicles/taur
		choice_types = subtypesof(choice_base)

	var/list/available_accessories = list()
	for(var/choice_type in choice_types)
		if(taur_choice_base && ispath(choice_type, taur_choice_base))
			continue
		var/datum/customizer_choice/organ/choice = CUSTOMIZER_CHOICE(choice_type)
		if(!choice || !choice.organ_type)
			continue
		if(!length(choice.sprite_accessories))
			options += list(list(
				"name" = choice.name,
				"organ_type" = choice.organ_type,
			))
			continue
		for(var/accessory_type in choice.sprite_accessories)
			var/datum/sprite_accessory/accessory = SPRITE_ACCESSORY(accessory_type)
			options += list(list(
				"name" = length(choice.sprite_accessories) > 1 ? accessory.name : choice.name,
				"choice_type" = choice_type,
				"organ_type" = choice.organ_type,
				"accessory_type" = accessory_type,
			))
			available_accessories[accessory_type] = TRUE

	if(!uses_taur_genital_sprites(taur_type, standard_sprites))
		var/accessory_base = slot == ORGAN_SLOT_PENIS ? /datum/sprite_accessory/penis : /datum/sprite_accessory/testicles
		var/taur_accessory_base = slot == ORGAN_SLOT_PENIS ? /datum/sprite_accessory/penis/taur : /datum/sprite_accessory/testicles/taur
		var/default_organ_type = slot == ORGAN_SLOT_PENIS ? /obj/item/organ/penis : /obj/item/organ/testicles
		for(var/accessory_type in subtypesof(accessory_base))
			if(ispath(accessory_type, taur_accessory_base) || available_accessories[accessory_type])
				continue
			var/datum/sprite_accessory/accessory = SPRITE_ACCESSORY(accessory_type)
			options += list(list(
				"name" = accessory.name,
				"organ_type" = default_organ_type,
				"accessory_type" = accessory_type,
			))
	return options

/proc/apply_mirror_genital_appearance(mob/living/carbon/human/target, slot, list/choice_data)
	var/organ_type = choice_data["organ_type"]
	var/accessory_type = choice_data["accessory_type"]
	if(!organ_type)
		return FALSE
	var/obj/item/organ/organ = target.getorganslot(slot)
	if(organ && organ.type == organ_type)
		if(accessory_type)
			organ.set_accessory_type(accessory_type, organ.accessory_colors)
		return TRUE

	var/obj/item/organ/new_organ = new organ_type()
	if(organ)
		new_organ.damage = organ.damage
	if(istype(organ, /obj/item/organ/penis) && istype(new_organ, /obj/item/organ/penis))
		var/obj/item/organ/penis/old_penis = organ
		var/obj/item/organ/penis/new_penis = new_organ
		new_penis.penis_size = old_penis.penis_size
		new_penis.functional = old_penis.functional
		new_penis.set_massive(old_penis.massive)
		new_penis.branded_writing = old_penis.branded_writing
		new_penis.sheath_type = old_penis.sheath_type
		new_penis.erect_state = old_penis.erect_state
	else if(istype(organ, /obj/item/organ/testicles) && istype(new_organ, /obj/item/organ/testicles))
		var/obj/item/organ/testicles/old_testicles = organ
		var/obj/item/organ/testicles/new_testicles = new_organ
		new_testicles.ball_size = old_testicles.ball_size
		new_testicles.virility = old_testicles.virility

	var/old_colors = organ?.accessory_colors
	if(accessory_type)
		new_organ.set_accessory_type(accessory_type, old_colors)
		if(!old_colors)
			new_organ.build_colors_for_accessory(color_key_source_list_from_carbon(target))

	if(organ)
		organ.Remove(target)
		qdel(organ)
	new_organ.Insert(target, TRUE, FALSE)
	return TRUE
