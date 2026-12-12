GLOBAL_LIST_EMPTY(recall_anchors)
GLOBAL_LIST_EMPTY(recall_cooldowns)
/// Base reagent type for high-tier rainbow-distilled potions with rank-based scaling
/datum/reagent/medicine/mythic
	name = "Mythic Concoction"
	reagent_state = LIQUID
	metabolization_rate = REAGENTS_METABOLISM * 0.1
	/// Potency rank (1-3) inherited from the rainbow rune
	var/potency_tier = 1

/datum/reagent/medicine/mythic/New()
	..()
	if(!islist(data))
		data = list()
	data["potency_tier"] = potency_tier

/datum/reagent/medicine/mythic/on_new(list/new_data)
	..()
	if(islist(new_data) && new_data["potency_tier"])
		potency_tier = new_data["potency_tier"]
	if(!islist(data))
		data = list()
	data["potency_tier"] = potency_tier

/datum/reagent/medicine/mythic/on_merge(list/new_data, amount)
	..()
	if(islist(new_data) && new_data["potency_tier"])
		potency_tier = max(potency_tier, new_data["potency_tier"])
	if(!islist(data))
		data = list()
	data["potency_tier"] = potency_tier

/datum/reagent/medicine/mythic/health
	name = "Elixir of Life III"
	description = "A mythical panacea shimmering with prismatic light. Legend says it can knit flesh, blood, and severed limbs."
	color = "#ff007f"
	taste_description = "pure revitalizing warmth"
	/// World time threshold controlling the cooldown between limb regenerations.
	var/next_limb_regen = 0

/datum/reagent/medicine/mythic/health/on_mob_life(mob/living/carbon/carbon_mob)
	if(volume <= 0.05)
		return ..()

	carbon_mob.adjustBruteLoss(-12 * REM, 0)
	carbon_mob.adjustFireLoss(-12 * REM, 0)
	carbon_mob.adjustOxyLoss(-8, 0)
	carbon_mob.adjustToxLoss(-6, 0)
	var/list/wounds = carbon_mob.get_wounds()

	if(length(wounds))
		carbon_mob.heal_wounds(9)

	if(potency_tier >= 2)
		if(carbon_mob.get_blood_volume() < BLOOD_VOLUME_NORMAL)
			carbon_mob.set_blood_volume(min(carbon_mob.get_blood_volume() + 40, BLOOD_VOLUME_NORMAL))

		carbon_mob.apply_status_effect(/datum/status_effect/buff/alch/strengthpot)
		carbon_mob.apply_status_effect(/datum/status_effect/buff/alch/endurancepot)

	if(potency_tier >= 3 && ishuman(carbon_mob))
		var/mob/living/carbon/human/human = carbon_mob
		if(world.time >= next_limb_regen)
			var/list/missing_zones = list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
			for(var/zone in missing_zones)
				if(!human.get_bodypart(zone))
					if(human.regenerate_limb(zone))
						human.visible_message(span_userdanger("The flesh on [human]'s stump erupts with iridescent light, regrowing the limb!"))
						playsound(human.loc, 'sound/magic/heal.ogg', 70, TRUE)
						next_limb_regen = world.time + 8 SECONDS
						break
	..()

/datum/reagent/medicine/mythic/mana
	name = "Archon's Surge III"
	description = "Pure condensed aether. Restores immense magical reservoirs and sharpens spellcasting focus."
	color = "#00d4ff"
	taste_description = "crackling lightning"

/datum/reagent/medicine/mythic/mana/on_mob_metabolize(mob/living/living_mob)
	. = ..()

	if(potency_tier >= 3 && ishuman(living_mob))
		var/mob/living/carbon/human/human = living_mob
		var/obj/item/organ/eyes/eyes = human.getorganslot(ORGAN_SLOT_EYES)

		ADD_TRAIT(human, TRAIT_DARKVISION, type)
		human.lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE
		if(eyes)
			eyes.see_in_dark = 8
			eyes.lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE
		human.update_sight()
		human.sync_lighting_plane_alpha()

		if(human.mind)
			for(var/obj/effect/proc_holder/spell/spell in (human.mind.spell_list | human.mob_spell_list))
				spell.finish_recharge()
			to_chat(human, span_notice("Arcane energy surges through your mind, refreshing all spells!"))

/datum/reagent/medicine/mythic/mana/on_mob_end_metabolize(mob/living/living_mob)
	if(potency_tier >= 3 && ishuman(living_mob))
		var/mob/living/carbon/human/human = living_mob
		var/obj/item/organ/eyes/eyes = human.getorganslot(ORGAN_SLOT_EYES)
		REMOVE_TRAIT(human, TRAIT_DARKVISION, type)
		human.lighting_alpha = LIGHTING_PLANE_ALPHA_VISIBLE
		if(eyes)
			eyes.see_in_dark = initial(eyes.see_in_dark)
			eyes.lighting_alpha = initial(eyes.lighting_alpha)
		human.update_sight()
		human.sync_lighting_plane_alpha()
	..()

/datum/reagent/medicine/mythic/mana/on_mob_life(mob/living/carbon/carbon_mob)
	if(volume <= 0.05)
		return ..()

	if(!HAS_TRAIT(carbon_mob, TRAIT_INFINITE_STAMINA))
		carbon_mob.energy_add(250)

	if(potency_tier >= 2)
		carbon_mob.apply_status_effect(/datum/status_effect/buff/alch/intelligencepot)
		carbon_mob.stamina_add(-30)

	..()

/datum/reagent/medicine/mythic/stamina
	name = "Endless Wind III"
	description = "Turns the blood into pure kinetic wind, rendering the drinker inexhaustible."
	color = "#00ff66"
	taste_description = "sparkling static shock"

/datum/reagent/medicine/mythic/stamina/on_mob_metabolize(mob/living/living_mob)
	. = ..()
	if(potency_tier >= 3)
		ADD_TRAIT(living_mob, TRAIT_STUNIMMUNE, type)
		living_mob.SetAllImmobility(0, TRUE)
		to_chat(living_mob, span_notice("A violent wind courses through your veins, making you completely unstoppable!"))

/datum/reagent/medicine/mythic/stamina/on_mob_end_metabolize(mob/living/living_mob)
	if(potency_tier >= 3)
		REMOVE_TRAIT(living_mob, TRAIT_STUNIMMUNE, type)
		to_chat(living_mob, span_warning("The unstoppable winds settle down."))
	..()

/datum/reagent/medicine/mythic/stamina/on_mob_life(mob/living/carbon/carbon_mob)
	if(volume <= 0.05)
		return ..()

	carbon_mob.stamina_add(-100)

	if(potency_tier >= 2)
		carbon_mob.apply_status_effect(/datum/status_effect/buff/alch/speedpot)

	if(potency_tier >= 3)
		carbon_mob.SetAllImmobility(0, FALSE)
		carbon_mob.stam_paralyzed = FALSE

	..()

/datum/reagent/medicine/mythic/antidote
	name = "Pestra's Cleansing III"
	description = "The pinnacle of physician mastery. Purges all biological and spiritual contagions."
	color = "#005522"
	taste_description = "pure mountain spring water"

/datum/reagent/medicine/mythic/antidote/on_mob_life(mob/living/carbon/carbon_mob)
	if(volume <= 0.05)
		return ..()

	carbon_mob.adjustToxLoss(-25, 0)
	for(var/datum/reagent/reagent in carbon_mob.reagents.reagent_list)
		if(reagent.harmful && reagent != src)
			holder.remove_reagent(reagent.type, 8)

	if(potency_tier >= 2)
		holder.remove_reagent(/datum/reagent/infection, 15)
		holder.remove_reagent(/datum/reagent/infection/minor, 15)
		holder.remove_reagent(/datum/reagent/infection/major, 15)

		for(var/datum/reagent/consumable/ethanol/ethanol_reagent in carbon_mob.reagents.reagent_list)
			holder.remove_reagent(ethanol_reagent.type, 15)

		carbon_mob.drunkenness = 0
		carbon_mob.slurring = 0
		carbon_mob.dizziness = 0
		carbon_mob.jitteriness = 0
		carbon_mob.confused = 0
		carbon_mob.drowsyness = 0

		if(ishuman(carbon_mob))
			var/mob/living/carbon/human/human = carbon_mob
			human.set_disgust(0)

	if(potency_tier >= 3)
		if(carbon_mob.has_status_effect(/datum/status_effect/debuff/ritualdefiled))
			carbon_mob.remove_status_effect(/datum/status_effect/debuff/ritualdefiled)

		if(carbon_mob.mind && length(carbon_mob.mind.curses))
			for(var/c_name in carbon_mob.mind.curses)
				var/datum/modular_curse/curse = carbon_mob.mind.curses[c_name]
				if(istype(curse))
					qdel(curse)
			carbon_mob.mind.curses.Cut()
			to_chat(carbon_mob, span_notice("A brilliant radiance purges all curses from your spirit!"))

	..()

/datum/reagent/medicine/mythic/strength
	name = "Titan's Might III"
	color = "#e65100"
	taste_description = "raw iron and molten marrow"

/datum/reagent/medicine/mythic/strength/on_mob_metabolize(mob/living/living_mob)
	. = ..()
	living_mob.apply_status_effect(/datum/status_effect/buff/alch/mythic_str)

	if(potency_tier >= 3)
		ADD_TRAIT(living_mob, TRAIT_STRENGTH_UNCAPPED, type)
		living_mob.apply_status_effect(/datum/status_effect/buff/potence, 2)
		to_chat(living_mob, span_notice("Your muscles swell with unrestrained titan strength!"))

/datum/reagent/medicine/mythic/strength/on_mob_end_metabolize(mob/living/living_mob)
	living_mob.remove_status_effect(/datum/status_effect/buff/alch/mythic_str)

	if(potency_tier >= 3)
		REMOVE_TRAIT(living_mob, TRAIT_STRENGTH_UNCAPPED, type)
		living_mob.remove_status_effect(/datum/status_effect/buff/potence)
		to_chat(living_mob, span_warning("The titanic power in your sinews subsides."))
	..()

/datum/reagent/medicine/mythic/strength/on_mob_life(mob/living/carbon/carbon_mob)
	if(volume <= 0.05)
		return ..()

	if(potency_tier >= 2)
		carbon_mob.stamina_add(-25)
	..()

/datum/reagent/medicine/mythic/constitution
	name = "Adamantine Flesh III"
	color = "#212121"
	taste_description = "stone dust and heavy minerals"

/datum/reagent/medicine/mythic/constitution/on_mob_metabolize(mob/living/living_mob)
	. = ..()
	living_mob.apply_status_effect(/datum/status_effect/buff/alch/mythic_con)

	if(potency_tier >= 3)
		ADD_TRAIT(living_mob, TRAIT_CRITICAL_RESISTANCE, type)
		ADD_TRAIT(living_mob, TRAIT_NOPAIN, type)
		to_chat(living_mob, span_notice("Your skin hardens into adamantine stone!"))

/datum/reagent/medicine/mythic/constitution/on_mob_end_metabolize(mob/living/living_mob)
	living_mob.remove_status_effect(/datum/status_effect/buff/alch/mythic_con)

	if(potency_tier >= 3)
		REMOVE_TRAIT(living_mob, TRAIT_CRITICAL_RESISTANCE, type)
		REMOVE_TRAIT(living_mob, TRAIT_NOPAIN, type)
		to_chat(living_mob, span_warning("The mineral density of your skin returns to normal."))
	..()

/datum/reagent/medicine/mythic/constitution/on_mob_life(mob/living/carbon/carbon_mob)
	if(volume <= 0.05)
		return ..()

	if(potency_tier >= 2)
		carbon_mob.heal_wounds(5)

	if(potency_tier >= 3)
		carbon_mob.adjustBruteLoss(-2, 0)
	..()

/datum/reagent/medicine/mythic/speed
	name = "Phantom Celerity III"
	color = "#ffd600"
	taste_description = "sparkling static"

/datum/reagent/medicine/mythic/speed/on_mob_metabolize(mob/living/living_mob)
	. = ..()
	living_mob.apply_status_effect(/datum/status_effect/buff/alch/mythic_spd)

	if(potency_tier >= 2)
		ADD_TRAIT(living_mob, TRAIT_DODGEEXPERT, type)

	if(potency_tier >= 3)
		ADD_TRAIT(living_mob, TRAIT_IGNORESLOWDOWN, type)
		ADD_TRAIT(living_mob, TRAIT_LONGSTRIDER, type)
		ADD_TRAIT(living_mob, TRAIT_NOSLIPALL, type)
		ADD_TRAIT(living_mob, TRAIT_LIGHT_STEP, type)
		to_chat(living_mob, span_notice("Your feet feel weightless, detached from the burden of the earth!"))

/datum/reagent/medicine/mythic/speed/on_mob_end_metabolize(mob/living/living_mob)
	living_mob.remove_status_effect(/datum/status_effect/buff/alch/mythic_spd)

	if(potency_tier >= 2)
		REMOVE_TRAIT(living_mob, TRAIT_DODGEEXPERT, type)
	if(potency_tier >= 3)
		REMOVE_TRAIT(living_mob, TRAIT_IGNORESLOWDOWN, type)
		REMOVE_TRAIT(living_mob, TRAIT_LONGSTRIDER, type)
		REMOVE_TRAIT(living_mob, TRAIT_NOSLIPALL, type)
		REMOVE_TRAIT(living_mob, TRAIT_LIGHT_STEP, type)
		to_chat(living_mob, span_warning("Your supernatural lightness fades away."))
	..()

/datum/reagent/medicine/mythic/speed/on_mob_life(mob/living/carbon/carbon_mob)
	if(volume <= 0.05)
		return ..()

	if(potency_tier >= 2)
		carbon_mob.stamina_add(-25)
	..()

/datum/reagent/medicine/mythic/perception
	name = "All-Seeing Eye III"
	color = "#ffff8d"
	taste_description = "glowing embers"

/datum/reagent/medicine/mythic/perception/on_mob_metabolize(mob/living/living_mob)
	. = ..()

	living_mob.apply_status_effect(/datum/status_effect/buff/alch/mythic_per)
	if(potency_tier >= 2)
		ADD_TRAIT(living_mob, TRAIT_DARKVISION, "[type]")
		to_chat(living_mob, span_notice("The shadows part as your eyes adapt to the darkness!"))

	if(potency_tier >= 3)
		ADD_TRAIT(living_mob, TRAIT_XRAY_VISION, "[type]")
		to_chat(living_mob, span_userdanger("The veil of reality dissolves! You see through stone and flesh!"))

	living_mob.update_sight()
	living_mob.sync_lighting_plane_alpha()

/datum/reagent/medicine/mythic/perception/on_mob_end_metabolize(mob/living/living_mob)
	living_mob.remove_status_effect(/datum/status_effect/buff/alch/mythic_per)
	if(potency_tier >= 2)
		REMOVE_TRAIT(living_mob, TRAIT_DARKVISION, "[type]")
		to_chat(living_mob, span_warning("Your supernatural sight fades away."))

	if(potency_tier >= 3)
		REMOVE_TRAIT(living_mob, TRAIT_XRAY_VISION, "[type]")

	living_mob.update_sight()
	living_mob.sync_lighting_plane_alpha()
	..()

/datum/reagent/medicine/mythic/perception/on_mob_life(mob/living/carbon/carbon_mob)
	if(volume <= 0.05)
		return ..()

	carbon_mob.cure_nearsighted(type)
	carbon_mob.adjustOrganLoss(ORGAN_SLOT_EYES, -2 * REM)
	..()

/datum/reagent/medicine/mythic/intelligence
	name = "Arcane Omniscience III"
	color = "#00e676"
	taste_description = "sweet glowing nectar"

/datum/reagent/medicine/mythic/intelligence/on_mob_metabolize(mob/living/living_mob)
	. = ..()

	living_mob.apply_status_effect(/datum/status_effect/buff/alch/mythic_int)
	if(potency_tier >= 3)
		living_mob.apply_status_effect(/datum/status_effect/buff/alch/mythic_max_int)
		to_chat(living_mob, span_userdanger("Your mind transcends mortal limits! Pure intellect illuminates your soul!"))

/datum/reagent/medicine/mythic/intelligence/on_mob_end_metabolize(mob/living/living_mob)
	living_mob.remove_status_effect(/datum/status_effect/buff/alch/mythic_int)

	if(potency_tier >= 3)
		living_mob.remove_status_effect(/datum/status_effect/buff/alch/mythic_max_int)
		to_chat(living_mob, span_warning("The cosmic knowledge slips from your grasp."))
	..()

/datum/reagent/medicine/mythic/intelligence/on_mob_life(mob/living/carbon/carbon_mob)
	if(volume <= 0.05)
		return ..()

	if(potency_tier >= 2)
		if(!HAS_TRAIT(carbon_mob, TRAIT_INFINITE_STAMINA))
			carbon_mob.energy_add(40)
		carbon_mob.adjustOrganLoss(ORGAN_SLOT_BRAIN, -4 * REM)
	..()

/datum/reagent/medicine/mythic/fortune
	name = "Fortune's Chosen III"
	color = "#ffea00"
	taste_description = "sparkling champagne"

/datum/reagent/medicine/mythic/fortune/on_mob_metabolize(mob/living/living_mob)
	. = ..()
	living_mob.apply_status_effect(/datum/status_effect/buff/alch/mythic_lck)

	if(potency_tier >= 2)
		ADD_TRAIT(living_mob, TRAIT_CRITICAL_RESISTANCE, type)
		to_chat(living_mob, span_notice("You feel an unseen force shielding you from fatal mishaps!"))

	if(potency_tier >= 3)
		living_mob.apply_status_effect(/datum/status_effect/buff/alch/mythic_max_lck)
		to_chat(living_mob, span_userdanger("You are anointed by Destiny! Fate bends completely to your will!"))

/datum/reagent/medicine/mythic/fortune/on_mob_end_metabolize(mob/living/living_mob)
	living_mob.remove_status_effect(/datum/status_effect/buff/alch/mythic_lck)

	if(potency_tier >= 2)
		REMOVE_TRAIT(living_mob, TRAIT_CRITICAL_RESISTANCE, type)

	if(potency_tier >= 3)
		living_mob.remove_status_effect(/datum/status_effect/buff/alch/mythic_max_lck)
		to_chat(living_mob, span_warning("The threads of fortune loosen."))
	..()

/datum/reagent/medicine/mythic/fortune/on_mob_life(mob/living/carbon/carbon_mob)
	if(volume <= 0.05)
		return ..()

	if(potency_tier >= 2)
		carbon_mob.stamina_add(-25)

	..()

/datum/reagent/medicine/mythic/fire_resist
	name = "Infernal Sovereign III"
	color = "#ff3d00"
	taste_description = "burning brimstone and honey"
	var/next_ash_burst = 0

/datum/reagent/medicine/mythic/fire_resist/on_mob_metabolize(mob/living/living_mob)
	. = ..()
	living_mob.apply_status_effect(/datum/status_effect/buff/alch/fire_resist/mythic)
	to_chat(living_mob, span_notice("The warmth of primordial fire wraps around you, shielding your flesh!"))

/datum/reagent/medicine/mythic/fire_resist/on_mob_end_metabolize(mob/living/living_mob)
	living_mob.remove_status_effect(/datum/status_effect/buff/alch/fire_resist/mythic)
	to_chat(living_mob, span_warning("The protective flames fade from your skin."))
	..()

/datum/reagent/medicine/mythic/fire_resist/on_mob_life(mob/living/carbon/carbon_mob)
	if(volume <= 0.05)
		return ..()

	carbon_mob.adjustFireLoss(-10, 0)
	carbon_mob.adjust_fire_stacks(-10)

	if(potency_tier >= 2)
		var/turf/open/open_turf = get_turf(carbon_mob)
		if(istype(open_turf) && !locate(/obj/effect/hotspot) in open_turf)
			new /obj/effect/hotspot(open_turf)

	if(potency_tier >= 3 && world.time >= next_ash_burst)
		next_ash_burst = world.time + 5 SECONDS
		var/turf/center = get_turf(carbon_mob)

		new /obj/effect/temp_visual/small_smoke(center)

		for(var/mob/living/target_mob in range(2, center))
			if(target_mob == carbon_mob || target_mob.stat == DEAD)
				continue

			target_mob.blur_eyes(5)
			target_mob.adjustOxyLoss(12)
			target_mob.stamina_add(15)
			if(prob(25))
				to_chat(target_mob, span_userdanger("Choking black ash billows from [carbon_mob], searing your throat and blinding your eyes!"))
	..()

/datum/reagent/medicine/mythic/strong_poison
	name = "Venom of the Void III"
	color = "#050005"
	taste_description = "pure agony and rot"
	harmful = TRUE
	metabolization_rate = 0.2 * REAGENTS_METABOLISM

/datum/reagent/medicine/mythic/strong_poison/on_mob_metabolize(mob/living/living_mob)
	. = ..()
	if(potency_tier >= 3)
		to_chat(living_mob, span_userdanger("A PITCH-BLACK ICHOR FREEZES YOUR SOUL! YOUR HEART TURNS TO DUST!"))
		living_mob.playsound_local('sound/magic/heartbeat.ogg', 100)
		living_mob.death(FALSE)

/datum/reagent/medicine/mythic/strong_poison/on_mob_life(mob/living/carbon/carbon_mob)
	if(volume <= 0.05)
		return ..()

	carbon_mob.adjustToxLoss(5)

	if(potency_tier >= 2)
		carbon_mob.Paralyze(3 SECONDS)
		carbon_mob.blur_eyes(5)
		if(prob(30))
			to_chat(carbon_mob, span_userdanger("My limbs refuse to respond! The poison paralyzes my spine!"))
	..()

/datum/reagent/magic/recall // Spatial recall potion: first sip sets an anchor turf, subsequent sips teleport back once 15+ units are in the body.
	name = "Chronowarp Tincture"
	description = "A shimmering, iridescent liquid that hums with unstable spatial arcana. The first sip anchors your physical presence in space; building up 15 units in your body snaps you back to that anchor."
	color = "#7b1fa2"
	taste_description = "ozone and metallic deja-vu"
	metabolization_rate = REAGENTS_METABOLISM * 0.5

/datum/reagent/magic/recall/on_mob_add(mob/living/living_mob)
	. = ..()
	handle_sip(living_mob)

/datum/reagent/magic/recall/on_merge(data, amount)
	. = ..()
	if(holder && isliving(holder.my_atom))
		handle_sip(holder.my_atom)

/datum/reagent/magic/recall/proc/handle_sip(mob/living/living_mob)
	if(!istype(living_mob))
		return

	var/mob_key = "\ref[living_mob]"

	var/last_sip = GLOB.recall_cooldowns[mob_key]
	if(last_sip && (world.time < last_sip + 1 SECONDS))
		return

	if(!GLOB.recall_anchors[mob_key])
		var/turf/anchor = get_turf(living_mob)
		GLOB.recall_anchors[mob_key] = anchor
		GLOB.recall_cooldowns[mob_key] = world.time

		playsound(anchor, 'sound/magic/blink.ogg', 70, TRUE)
		new /obj/effect/temp_visual/small_smoke(anchor)
		to_chat(living_mob, span_boldnotice("A spatial rift imprints beneath your feet! Your presence is anchored to this location."))
		return

	// Require at least 15 units in the body before triggering the recall teleport.
	if(round(volume, CHEMICAL_QUANTISATION_LEVEL) < 15)
		to_chat(living_mob, span_notice("The spatial rift hums faintly, waiting for a stronger dose to pull you back..."))
		return

	var/turf/destination = GLOB.recall_anchors[mob_key]
	GLOB.recall_anchors -= mob_key
	GLOB.recall_cooldowns[mob_key] = world.time

	if(istype(destination))
		to_chat(living_mob, span_userdanger("Space bends violently around you, pulling you back to your anchor!"))
		playsound(get_turf(living_mob), 'sound/magic/teleport_diss.ogg', 80, TRUE)
		new /obj/effect/temp_visual/small_smoke(get_turf(living_mob))

		do_teleport(living_mob, destination, 0, asoundin = 'sound/magic/teleport_diss.ogg', channel = TELEPORT_CHANNEL_BLUESPACE)
		new /obj/effect/temp_visual/small_smoke(destination)
	else
		to_chat(living_mob, span_warning("Your spatial anchor has collapsed!"))

	holder?.remove_reagent(type, 15, safety = TRUE)

/datum/reagent/magic/transmutation // Chaos potion that temporarily wildshapes a human into a random beast for 5 minutes.
	name = "Beastblood Transmutagen"
	description = "A chaotic, primordial brew smelling of wild musk and raw untamed fury. Realigns mortal bone and humours into the form of a beast for 5 minutes."
	color = "#5d4037"
	taste_description = "raw game and wild pine"
	metabolization_rate = REAGENTS_METABOLISM * 0.1

/datum/reagent/magic/transmutation/on_mob_metabolize(mob/living/living_mob)
	. = ..()
	if(!ishuman(living_mob))
		return

	var/mob/living/carbon/human/human = living_mob
	if(istype(human, /mob/living/carbon/human/species/wildshape))
		to_chat(human, span_warning("Your beastly flesh rejects further metamorphosis!"))
		return

	var/list/shapes = list(
		"bear",
		"volf",
		"fox",
		"cat",
		"cabbit",
		"saiga",
		"spider"
	)

	var/picked_name = pick(shapes)
	var/target_shape = GLOB.wildshapes[picked_name]

	if(!target_shape)
		var/list/fallback_shapes = list(
			/mob/living/carbon/human/species/wildshape/bear,
			/mob/living/carbon/human/species/wildshape/volf,
			/mob/living/carbon/human/species/wildshape/fox,
			/mob/living/carbon/human/species/wildshape/cat,
			/mob/living/carbon/human/species/wildshape/cabbit,
			/mob/living/carbon/human/species/wildshape/saiga,
			/mob/living/carbon/human/species/wildshape/spider
		)
		target_shape = pick(fallback_shapes)

	to_chat(human, span_userdanger("Your skeleton twists and warps violently! You are becoming a beast!"))
	playsound(human.loc, 'sound/magic/charged.ogg', 80, TRUE)
	human.Stun(20)
	human.Knockdown(20)

	var/datum/mind/player_mind = human.mind
	INVOKE_ASYNC(human, TYPE_PROC_REF(/mob/living/carbon/human, wildshape_transformation), target_shape)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(revert_transmutation_by_mind), player_mind), 5 MINUTES)

/proc/revert_transmutation_by_mind(datum/mind/target_mind)
	if(!target_mind || QDELETED(target_mind))
		return
	var/mob/living/carbon/human/current_mob = target_mind.current
	if(!current_mob || QDELETED(current_mob))
		return
	if(current_mob.stat == DEAD)
		return
	if(istype(current_mob, /mob/living/carbon/human/species/wildshape))
		to_chat(current_mob, span_notice("The wild animal humours leave your blood. You return to your mortal shell!"))
		current_mob.wildshape_untransform()

/datum/status_effect/buff/alch/mythic_str
	id = "mythic_str"
	alert_type = /atom/movable/screen/alert/status_effect/buff/alch/strengthpot
	effectedstats = list(STATKEY_STR = 5)

/datum/status_effect/buff/alch/mythic_con
	id = "mythic_con"
	alert_type = /atom/movable/screen/alert/status_effect/buff/alch/constitutionpot
	effectedstats = list(STATKEY_CON = 5)

/datum/status_effect/buff/alch/mythic_spd
	id = "mythic_spd"
	alert_type = /atom/movable/screen/alert/status_effect/buff/alch/speedpot
	effectedstats = list(STATKEY_SPD = 5)

/datum/status_effect/buff/alch/mythic_per
	id = "mythic_per"
	alert_type = /atom/movable/screen/alert/status_effect/buff/alch/perceptionpot
	effectedstats = list(STATKEY_PER = 5)

/datum/status_effect/buff/alch/mythic_int
	id = "mythic_int"
	alert_type = /atom/movable/screen/alert/status_effect/buff/alch/intelligencepot
	effectedstats = list(STATKEY_INT = 5)

/datum/status_effect/buff/alch/mythic_lck
	id = "mythic_lck"
	alert_type = /atom/movable/screen/alert/status_effect/buff/alch/fortunepot
	effectedstats = list(STATKEY_LCK = 5)

/datum/status_effect/buff/alch/mythic_max_int
	id = "mythic_max_int"
	alert_type = /atom/movable/screen/alert/status_effect/buff/alch/intelligencepot
	effectedstats = list(STATKEY_INT = 10)

/datum/status_effect/buff/alch/mythic_max_lck
	id = "mythic_max_lck"
	alert_type = /atom/movable/screen/alert/status_effect/buff/alch/fortunepot
	effectedstats = list(STATKEY_LCK = 10)

/datum/status_effect/buff/alch/fire_resist/mythic
	id = "mythic_fire_resist"
