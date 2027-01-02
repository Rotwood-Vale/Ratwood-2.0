/obj/effect/proc_holder/spell/targeted/touch/orison
	name = "Orison"
	overlay_icon = 'icons/mob/actions/genericmiracles.dmi'
	action_icon = 'icons/mob/actions/genericmiracles.dmi'
	overlay_state = "orison"
	desc = "The basic precept of holy magic orients around the power of prayer and soliciting a Divine Patron for a tiny sliver of Their might."
	clothes_req = FALSE
	drawmessage = "I calm my mind and prepare to draw upon an orison."
	dropmessage = "I return my mind to the now."
	school = "transmutation"
	chargedrain = 0
	chargetime = 0
	releasedrain = 5
	miracle = TRUE
	skipcharge = TRUE
	devotion_cost = 5
	chargedloop = /datum/looping_sound/invokegen
	associated_skill = /datum/skill/magic/holy
	hand_path = /obj/item/melee/touch_attack/orison

/obj/item/melee/touch_attack/orison
	name = "\improper lesser prayer"
	desc = "The fundamental teachings of theology return to you:\n \
		<b>Fill</b>: Beseech your Divine to create a small quantity of water in a container that you touch for some devotion.\n \
		<b>Touch</b>: Direct a sliver of divine thaumaturgy into your being, causing your voice to become LOUD when you next speak. Known to sometimes scare the rats inside the SCOMlines. Can be used on light sources at range, and it will cause them flicker.\n \
		<b>Use</b>: Issue a prayer for illumination, causing you or another living creature to begin glowing with light for five minutes - this stacks each time you cast it, with no upper limit. Using thaumaturgy on a person will remove this blessing from them, and MMB on your praying hand will remove any light blessings from yourself.\n \
		<b>Shove</b>: Lay hands upon an adjacent creature to channel divine restorative power through your touch. Both you and your target must remain still for the channeling to continue."
	catchphrase = null
	possible_item_intents = list(/datum/intent/fill, INTENT_HELP, /datum/intent/use, INTENT_DISARM)
	icon = 'icons/mob/roguehudgrabs.dmi'
	icon_state = "pulling"
	icon_state = "grabbing_greyscale"
	color = "#FFFFFF"
	associated_skill = /datum/skill/magic/holy
	var/right_click = FALSE
	var/thaumaturgy_devotion = 10
	/// The amount of devotion used to apply/add light to a mob
	var/light_devotion = 5
	var/water_moisten = 2
	var/lay_hands_devotion = 10

/obj/item/melee/touch_attack/orison/attack_self()
	qdel(src)

/obj/item/melee/touch_attack/orison/MiddleClick(mob/living/user, params)
	. = ..()
	if (user.has_status_effect(/datum/status_effect/light_buff))
		user.remove_status_effect(/datum/status_effect/light_buff)
		user.visible_message(span_notice("[user] closes [user.p_their()] eyes, and the holy light surrounding them retreats into their chest and disappears."), span_notice("I relinquish the gift of [user.patron.name]'s light."))
		return

/obj/item/melee/touch_attack/orison/afterattack(atom/target, mob/living/carbon/human/user, proximity)
	var/fatigue_used
	switch (user.used_intent.type)
		if (/datum/intent/fill)
			fatigue_used = create_water(target, user)
			if (fatigue_used)
				qdel(src)
		if (INTENT_HELP)
			fatigue_used = thaumaturgy(target, user)
			if (fatigue_used)
				user.devotion?.update_devotion(-fatigue_used * user.get_revival_casting_mult())
				qdel(src)
		if (/datum/intent/use)
			fatigue_used = cast_light(target, user)
			if (fatigue_used)
				user.devotion?.update_devotion(-fatigue_used * user.get_revival_casting_mult())
				qdel(src)
		if (INTENT_DISARM)
			fatigue_used = lay_hands(target, user)
			if (fatigue_used)
				user.devotion?.update_devotion(-fatigue_used * user.get_revival_casting_mult())
				qdel(src)

#define BLESSINGOFLIGHT_FILTER "bol_glow"

/atom/movable/screen/alert/status_effect/light_buff
	name = "Miraculous Light"
	desc = "A blessing of light wards off the darkness surrounding me."
	icon_state = "stressvg"

/datum/status_effect/light_buff
	id = "orison_light_buff"
	alert_type = /atom/movable/screen/alert/status_effect/light_buff
	duration = 5 MINUTES
	status_type = STATUS_EFFECT_REFRESH
	examine_text = "SUBJECTPRONOUN is surrounded by an aura of gentle light."
	var/outline_colour = "#ffffff"
	/// The object attached to the mob that emits light
	var/obj/effect/dummy/lighting_obj/moblight/mob_light_obj
	/// Amount of light our buff emits, can be buffed by someone with higher miracles skill
	var/holy_light_power = 1

/datum/status_effect/light_buff/on_creation(mob/living/new_owner, light_power)
	if(light_power > holy_light_power)
		holy_light_power = light_power
	return ..()

/datum/status_effect/light_buff/refresh(mob/living/owner, light_power)
	duration += initial(duration) // stack this up as much as we can be bothered to cast it
	if(holy_light_power > mob_light_obj.light_power)
		mob_light_obj.light_power = holy_light_power

/datum/status_effect/light_buff/on_apply()
	. = ..()
	if (!.)
		return
	playsound(owner, 'sound/magic/whiteflame.ogg', 75, FALSE)
	to_chat(owner, span_notice("Light blossoms into being around me!"))
	var/filter = owner.get_filter(BLESSINGOFLIGHT_FILTER)
	if (!filter)
		owner.add_filter(BLESSINGOFLIGHT_FILTER, 2, list("type" = "outline", "color" = outline_colour, "alpha" = 60, "size" = 1))
	mob_light_obj = owner.mob_light(7, 7, _color ="#f5edda")
	mob_light_obj.light_power = holy_light_power
	return TRUE

/datum/status_effect/light_buff/on_remove()
	playsound(owner, 'sound/items/firesnuff.ogg', 75, FALSE)
	to_chat(owner, span_notice("The miraculous light surrounding me has fled..."))
	owner.remove_filter(BLESSINGOFLIGHT_FILTER)
	QDEL_NULL(mob_light_obj)

/obj/item/melee/touch_attack/orison/proc/cast_light(atom/thing, mob/living/carbon/human/user)
	var/holy_skill = user.get_skill_level(attached_spell.associated_skill)
	var/cast_time = 35 - (holy_skill * 3)
	if (!thing.Adjacent(user))
		to_chat(user, span_info("I need to be next to [thing] to channel a blessing of light!"))
		return

	if(!isliving(thing))
		to_chat(user, span_notice("Only living creachers can bear the blessing of [user.patron.name]'s light."))
		return

	if(thing != user)
		user.visible_message(span_notice("[user] reaches gently towards [thing], beads of light glimmering at [user.p_their()] fingertips..."), span_notice("Blessed [user.patron.name], I ask but for a light to guide the way..."))
	else
		user.visible_message(span_notice("[user] closes [user.p_their()] eyes and places a glowing hand upon [user.p_their()] chest..."), span_notice("Blessed [user.patron.name], I ask but for a light to guide the way..."))

	if(!do_after(user, cast_time, target = thing))
		return
	var/mob/living/living_thing = thing
	if (living_thing.has_status_effect(/datum/status_effect/light_buff))
		user.visible_message(span_notice("The holy light emanating from [living_thing] becomes brighter!"), span_notice("I feed further devotion into [living_thing]'s blessing of light."))
	else
		user.visible_message(span_notice("A gentle illumination suddenly blossoms into being around [living_thing]!"), span_notice("I grant [living_thing] a blessing of light."))

	var/light_power = clamp(4 + (holy_skill - 3), 4, 7)
	living_thing.apply_status_effect(/datum/status_effect/light_buff, light_power)

	return light_devotion

#undef BLESSINGOFLIGHT_FILTER
/atom/movable/screen/alert/status_effect/thaumaturgy
	name = "Thaumaturgical Voice"
	desc = "The power of my god will make the next thing I say carry much further!"
	icon_state = "stressvg"

/datum/status_effect/thaumaturgy
	id = "thaumaturgy"
	alert_type = /atom/movable/screen/alert/status_effect/thaumaturgy
	duration = 30 SECONDS
	var/potency = 1

/datum/status_effect/thaumaturgy/on_creation(mob/living/new_owner, skill_power)
	potency = skill_power
	return ..()

/obj/item/melee/touch_attack/orison/proc/thaumaturgy(thing, mob/living/carbon/human/user)
	var/holy_skill = user.get_skill_level(attached_spell.associated_skill)
	if (thing == user)
		// give us a buff that makes our next spoken thing really loud and also cause any linked, un-muted scom to shriek out the phrase at a 15% chance
		var/cast_time = 50 - (holy_skill * 5)
		user.visible_message(span_notice("[user] lowers [user.p_their()] head solemnly, whispered prayers spilling from [user.p_their()] lips..."), span_notice("O holy [user.patron.name], share unto me a sliver of your power..."))

		if (!user.has_status_effect(/datum/status_effect/thaumaturgy))
			if (do_after(user, cast_time, target = user))
				user.apply_status_effect(/datum/status_effect/thaumaturgy, holy_skill)
				user.visible_message(span_notice("[user] throws open [user.p_their()] eyes, suddenly emboldened!"), span_notice("A feeling of power wells up in my throat: speak, and many will hear!"))
				return thaumaturgy_devotion
		else
			to_chat(user, span_notice("I'm already empowered with divine thaumaturgy!"))
			return
	else
		// make a light source flicker, and others around it within a radius
		if (istype(thing, /obj/machinery/light) || istype(thing, /obj/item/flashlight))
			for (var/obj/maybe_light in view(3 + holy_skill, thing))
				if (istype(maybe_light, /obj/machinery/light))
					var/obj/machinery/light/other_light = maybe_light
					other_light.flicker(holy_skill * 5)
					user.devotion?.update_devotion(-1)
				else if (istype(maybe_light, /obj/item/flashlight/flare))
					var/obj/item/flashlight/flare/mobile_light = maybe_light
					if (mobile_light.on)
						mobile_light.turn_off()
						user.devotion?.update_devotion(-1)

			to_chat(user, span_notice("I direct the weight of my faith towards nearby flames, causing them to flicker!"))

			return thaumaturgy_devotion
		else if (isturf(thing))

			var/did_flicker = FALSE
			for (var/obj/machinery/light/other_lights in view(3 + holy_skill, thing))
				other_lights.flicker(holy_skill * 5)
				user.devotion?.update_devotion(-1)
				did_flicker = TRUE

			if (did_flicker)
				to_chat(user, span_notice("I direct the weight of my faith towards nearby flames, causing them to flicker!"))

				return thaumaturgy_devotion
			else
				to_chat(user, span_notice("My faith finds no flames to show its passage..."))
				qdel(src)
		else if (isliving(thing))

			var/mob/living/living_thing = thing
			if (living_thing.has_status_effect(/datum/status_effect/light_buff))
				living_thing.remove_status_effect(/datum/status_effect/light_buff)
				user.visible_message(span_notice("[user] issues a reserved gesture towards [living_thing], and the holy light leaves [living_thing.p_them()]."), span_notice("I gesture towards [living_thing], and [living_thing.p_their()] blessing of light recedes."))
				return
			else
				to_chat(user, span_notice("My divine thaumaturgy can only augment my own voice, or dismiss the blessing of light on others."))
				return
		else
			to_chat(user, span_warning("I can only direct thaumaturgical prayers towards myself, the ground, and any nearby light sources."))
			return

/datum/reagent/water/blessed
	name = "blessed water"
	description = "A gift of Devotion. Heals the body from within, but not physical wounds."

/datum/reagent/water/blessed/on_mob_life(mob/living/carbon/M)
	. = ..()
	if (M.mob_biotypes & MOB_UNDEAD)
		M.adjustFireLoss(1.5*REM)
	else
		// Heals internal damage very well like potions
		if(M.get_blood_volume() < BLOOD_VOLUME_NORMAL)
			M.set_blood_volume(min(M.get_blood_volume()+10, BLOOD_VOLUME_NORMAL))
		M.adjustToxLoss(-3*REM, 0)
		M.adjustOxyLoss(-3*REM, 0)
		M.adjustOrganLoss(ORGAN_SLOT_BRAIN, -3*REM)
		M.adjustCloneLoss(-3*REM, 0)
		// Does NOT heal brute or fire damage

/datum/reagent/water/blessed/on_mob_metabolize(mob/living/L)
	..()
	if(L.mob_biotypes & MOB_UNDEAD)
		L.adjust_fire_stacks(2)
		L.ignite_mob()
		L.emote("scream")
		L.visible_message(span_warning("[L] erupts into angry fizzling and hissing!"), span_warning("BLESSED WATER!!! IT BURNS!!!"))

/datum/reagent/water/blessed/reaction_mob(mob/living/M, method=TOUCH, reac_volume)
	if (!istype(M))
		return ..()

	if (method == TOUCH)
		if (M.mob_biotypes & MOB_UNDEAD)
			M.adjustFireLoss(2*reac_volume, 0)
			M.visible_message(span_warning("[M] erupts into angry fizzling and hissing!"), span_warning("BLESSED WATER!!! IT BURNS!!!"))
			M.emote("scream")

	return ..()

/datum/reagent/water/cursed
	name = "cursed water"
	description = "A gift of Devotion. Heals the body from within, but not physical wounds."

/datum/reagent/water/cursed/on_mob_life(mob/living/carbon/M)
	. = ..()
	var/mob/living/carbon/human/M_hum
	if(istype(M,/mob/living/carbon/human/))
		M_hum = M
	if((M.mob_biotypes & MOB_UNDEAD) || (M_hum.patron.undead_hater == FALSE))
		// Heals internal damage very well like potions for undead/dark patrons
		if(M.get_blood_volume() < BLOOD_VOLUME_NORMAL)
			M.set_blood_volume(min(M.get_blood_volume()+10, BLOOD_VOLUME_NORMAL))
		M.adjustToxLoss(-3*REM, 0)
		M.adjustOxyLoss(-3*REM, 0)
		M.adjustOrganLoss(ORGAN_SLOT_BRAIN, -3*REM)
		M.adjustCloneLoss(-3*REM, 0)
		// Does NOT heal brute or fire damage
	else
		// Heals less for divine worshippers, but still internal damage only
		if(M.get_blood_volume() < BLOOD_VOLUME_NORMAL)
			M.set_blood_volume(min(M.get_blood_volume()+5, BLOOD_VOLUME_NORMAL))
		M.adjustToxLoss(-1.5*REM, 0)
		M.adjustOxyLoss(-1.5*REM, 0)
		M.adjustOrganLoss(ORGAN_SLOT_BRAIN, -1.5*REM)
		M.adjustCloneLoss(-1.5*REM, 0)
		// Does NOT heal brute or fire damage
		M.stamina_add(1*REM)


/datum/reagent/medicine/pestra
	abstract_type = /datum/reagent/medicine/pestra
	color = "#008145"
	taste_description = "terrible bitterness"
	taste_mult = 3
	/// Brute and burn healed per tick, other damage heals more
	var/heal = 1
	var/other_heal = 3
	var/wound_heal = 1.5
	var/blood_heal = 10
	/// Fraction of STAWIL * 10 dealt as pain to the unaccustomed
	var/pain_mult = 2.5
	var/heal_message = "Your wounds stitch together, as if under the hands of a competent surgeon."
	var/pain_message = "Your flesh moves on its own volition causing pain!"

/datum/reagent/medicine/pestra/on_mob_life(mob/living/carbon/M)
	if(volume >= 60)
		M.reagents.remove_reagent(type, 2) //No overhealing.
	if(M.get_blood_volume() < BLOOD_VOLUME_NORMAL)
		M.set_blood_volume(min(M.get_blood_volume() + blood_heal, BLOOD_VOLUME_NORMAL))
	var/should_pain = M.heal_all_wounds(wound_heal)
	if(M.getBruteLoss() > 0 || M.getFireLoss() > 0)
		should_pain = TRUE
		M.adjustBruteLoss(-heal * REM, FALSE)
		M.adjustFireLoss(-heal * REM, FALSE)
	M.adjustToxLoss(-other_heal * REM, FALSE)
	M.adjustOxyLoss(-other_heal * REM, FALSE)
	M.adjustOrganLoss(ORGAN_SLOT_BRAIN, -other_heal * REM)
	M.adjustCloneLoss(-other_heal * REM, FALSE)
	pain = 0
	if(should_pain && !HAS_TRAIT(M, TRAIT_NOPAIN))
		if(istype(M.patron, /datum/patron/divine/pestra) || M.get_skill_level(/datum/skill/misc/medicine) >= SKILL_LEVEL_EXPERT)
			if(prob(3))
				to_chat(M, span_green(heal_message))
		else
			pain = M.STAWIL * pain_mult
			if(prob(3))
				to_chat(M, span_infection(pain_message))
	return ..()

/datum/reagent/medicine/pestra/lesser
	name = "Pestra's Medicine"
	description = "A bitter green draught that knits flesh, painfully for those unused to it."

/datum/reagent/medicine/pestra/greater
	name = "Pestra's Sacred Medicine"
	description = "A dark, bitter draught that knits even grievous wounds, at great pain to the unaccustomed."
	color = "#002e18"
	taste_description = "terrible bitterness and a hint of suffering"
	taste_mult = 5
	heal = 2
	other_heal = 5
	wound_heal = 3
	blood_heal = 20
	pain_mult = 5
	heal_message = "Your wounds stitch together, as if under the hands of a master surgeon."
	pain_message = "Your flesh shifts and writhes causing immense suffering!"


/obj/item/melee/touch_attack/orison/proc/lay_hands(atom/thing, mob/living/carbon/human/user)
	var/holy_skill = user.get_skill_level(attached_spell.associated_skill)
	var/cast_time = (40 - (holy_skill * 4)) * user.get_revival_casting_mult()

	if (!thing.Adjacent(user))
		to_chat(user, span_info("I need to be next to [thing] to lay hands upon them!"))
		return

	if (!isliving(thing))
		to_chat(user, span_notice("I can only channel healing through living beings."))
		return

	var/mob/living/target = thing

	if (target.stat == DEAD)
		to_chat(user, span_warning("The dead are beyond my reach..."))
		return

	if (target.has_status_effect(/datum/status_effect/buff/lay_hands))
		to_chat(user, span_notice("[target] is already receiving the laying of hands."))
		return

	user.visible_message(span_notice("[user] places [user.p_their()] hands upon [target], divine power beginning to gather..."), span_notice("I lay my hands upon [target], channeling [user.patron.name]'s restorative power..."))

	// Initial channel to establish the connection
	if (do_after(user, cast_time, target = target))
		// Healing power scales better with holy skill: 0.3 to 0.8
		var/healing_power = clamp(0.3 + (holy_skill * 0.1), 0.3, 0.8)
		// Devotion cost per tick scales down with skill: 3 to 1
		var/devotion_per_tick = clamp(4 - holy_skill, 1, 20)

		user.visible_message(span_notice("Divine energy suffuses [target] as [user]'s channeling takes hold!"), span_notice("The connection is established - [user.patron.name]'s power flows through me into [target]."))

		// Continuous healing loop - keeps going as long as both stay still and adjacent
		var/first_application = TRUE
		var/tick_time = 50 - (holy_skill * 3) // Faster ticks for more skilled clerics

		while(do_after(user, tick_time, target = target))
			// Check if we have enough devotion to continue
			if (user.devotion?.devotion < devotion_per_tick)
				to_chat(user, span_warning("My devotion is exhausted - I can no longer maintain the channeling!"))
				break

			// Break if target dies
			if (target.stat == DEAD)
				to_chat(user, span_warning("[target] has passed beyond my healing touch..."))
				break

			// Break if no longer adjacent
			if (!target.Adjacent(user))
				to_chat(user, span_warning("I am too far from [target] - the blessing fades!"))
				break

			// Apply or refresh the healing effect
			target.apply_status_effect(/datum/status_effect/buff/lay_hands, healing_power, user.patron)

			// Consume devotion for this healing cycle
			user.devotion?.update_devotion(-devotion_per_tick)

			if (first_application)
				to_chat(user, span_notice("I maintain my focus, channeling [user.patron.name]'s restorative power through my hands..."))
				first_application = FALSE

		// When the loop ends (player moved or stopped)
		user.visible_message(span_notice("[user] withdraws [user.p_their()] hands from [target], the divine energy fading."), span_notice("I release my concentration and the channeling ends."))

		return lay_hands_devotion

	return

/obj/item/melee/touch_attack/orison/proc/create_water(atom/thing, mob/living/carbon/human/user)
	// normally we wouldn't use fatigue here to keep in line w/ other holy magic, but we have to since water is a persistent resource
	if (!thing.Adjacent(user))
		to_chat(user, span_info("I need to be closer to [thing] in order to try filling it with water."))
		return

	var/holy_skill = user.get_skill_level(attached_spell.associated_skill)
	var/drip_speed = 56 - (holy_skill * 8)
	var/fatigue_used = max(3, holy_skill)
	if (thing.is_refillable())
		if (thing.reagents.holder_full())
			to_chat(user, span_warning("[thing] is full."))
			return

		user.visible_message(span_info("[user] closes [user.p_their()] eyes in prayer and extends a hand over [thing] as water begins to stream from [user.p_their()] fingertips..."), span_notice("I utter forth a plea to [user.patron.name] for succour, and hold my hand out above [thing]..."))

		var/fatigue_spent = 0
		while (do_after(user, drip_speed, target = thing))
			if (thing.reagents.holder_full() || (user.devotion.devotion - fatigue_used <= 0))
				break

			var/water_qty = max(1, holy_skill) + 1
			var/list/water_contents = list(/datum/reagent/water/cursed = water_qty)
			if(user.patron.undead_hater == TRUE)
				water_contents = list(/datum/reagent/water/blessed = water_qty)
			
			if(istype(user.patron, /datum/patron/divine/pestra))
				if(istype(user.rmb_intent, /datum/rmb_intent/weak)|| holy_skill < SKILL_LEVEL_APPRENTICE)
					water_contents = list(/datum/reagent/water/blessed = water_qty)
				else
					if(holy_skill >= SKILL_LEVEL_MASTER)
						water_contents = list(/datum/reagent/medicine/pestra/greater = water_qty)
					else
						water_contents = list(/datum/reagent/medicine/pestra/lesser = water_qty)

			var/datum/reagents/reagents_to_add = new()
			reagents_to_add.add_reagent_list(water_contents)
			reagents_to_add.trans_to(thing, reagents_to_add.total_volume, transfered_by = user, method = INGEST)

			fatigue_spent += fatigue_used
			user.stamina_add(fatigue_used)
			user.devotion?.update_devotion(-1.0)

			if (prob(80))
				playsound(user, 'sound/items/fillcup.ogg', 55, TRUE)

		return min(50, fatigue_spent)
	if(istype(thing, /obj/structure/soil))
		var/obj/structure/soil/soil_plot = thing
		if(soil_plot.water >= MAX_PLANT_WATER)
			to_chat(user, span_warning("The soil is already wet!"))
			return

		user.visible_message(span_info("[user] closes [user.p_their()] eyes in prayer and streams water over [thing]."), span_notice("I utter forth a plea to [user.patron.name] and water the soil..."))
		var/fatigue_spent = 0
		while(soil_plot.water < MAX_PLANT_WATER && do_after(user, drip_speed, target = soil_plot))
			if(user.devotion.devotion - fatigue_used <= 0)
				break

			soil_plot.adjust_water(MAX_PLANT_WATER / 4)
			soil_plot.update_icon()

			fatigue_spent += fatigue_used
			user.stamina_add(fatigue_used)
			user.devotion?.update_devotion(-1.0)

			if(prob(80))
				playsound(user, 'sound/items/fillcup.ogg', 55, TRUE)

		return min(50, fatigue_spent)
	else if (istype(thing, /obj/item/natural/cloth))
		// stupid little easter egg here: you can dampen a cloth to clean with it, because prestidigitation also lets you clean things. also a lot cheaper devotion-wise than filling a bucket
		var/obj/item/natural/cloth/the_cloth = thing
		if(the_cloth.wet >= holy_skill * 5) // Don't reduce the wetness if someone better than you already blessed it
			to_chat(user, span_warning("I cannot soak this cloth any further"))
			return
		the_cloth.wet = holy_skill * 5
		user.visible_message(span_info("[user] closes [user.p_their()] eyes in prayer, beads of moisture coalescing in [user.p_their()] hands to moisten [the_cloth]."), span_notice("I utter forth a plea to [user.patron.name] for succour, and will moisture into [the_cloth]. I should be able to clean with it properly now."))
		return water_moisten
	else
		to_chat(user, span_info("I'll need to find a container that can hold water."))

/proc/get_god_name(datum/patron/to_check)
	return to_check.name
