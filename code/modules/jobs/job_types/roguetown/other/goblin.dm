/datum/job/roguetown/goblin
	title = "Goblin"
	flag = GOBLIN
	department_flag = SLOP
	faction = "Station"
	total_positions = 0
	spawn_positions = 0
	min_pq = null //no pq
	max_pq = null

	allowed_sexes = list(MALE, FEMALE)
	allowed_races = list(
		"Humen",
		"Rakshari",
		"Elf",
		"Half-Elf",
		"Dwarf",
		"Tiefling",
		"Dark Elf",
		"Aasimar",
		"Half-Orc"
	)
	tutorial = ""

	outfit = /datum/outfit/job/roguetown/npc/goblin
	show_in_credits = FALSE
	give_bank_account = FALSE
/datum/job/roguetown/goblin/equip(mob/living/carbon/human/H, visualsOnly, announce, latejoin, datum/outfit/outfit_override, client/preference_source)
	. = ..()
	return  H.change_mob_type(/mob/living/carbon/human/species/goblin/cave, delete_old_mob = TRUE)

/datum/job/roguetown/goblin/after_spawn(mob/living/spawned, mob/spawning_mob, latejoin = TRUE)
	..()
	if(spawned)
		var/mob/living/carbon/human/goblin_body = spawned
		goblin_body.set_species(/datum/species/goblin/cave)
		if(spawning_mob.mind)
			spawning_mob.mind.special_role = "goblin"
			spawning_mob.mind.assigned_role = "goblin"
			if(spawning_mob.mind.current)
				spawning_mob.mind.current.job = null
		if(goblin_body.dna && goblin_body.dna.species)
			goblin_body.dna.species.species_traits |= NOBLOOD
			goblin_body.dna.species.soundpack_m = new /datum/voicepack/other/goblin()
			goblin_body.dna.species.soundpack_f = new /datum/voicepack/other/goblin()
		var/obj/item/headdy = goblin_body.get_bodypart("head")
		if(headdy)
			headdy.icon = 'icons/roguetown/mob/monster/goblins.dmi'
			headdy.icon_state = "[goblin_body.dna.species.id]_head"
			headdy.sellprice = rand(7,20)
		goblin_body.regenerate_limb(BODY_ZONE_R_ARM)
		goblin_body.regenerate_limb(BODY_ZONE_L_ARM)
		goblin_body.remove_all_languages()
		goblin_body.base_intents = list(INTENT_HELP, INTENT_DISARM, INTENT_GRAB, /datum/intent/simple/claw)
		goblin_body.update_a_intents()

		var/obj/item/organ/eyes/eyes = goblin_body.getorganslot(ORGAN_SLOT_EYES)
		if(eyes)
			eyes.Remove(goblin_body,1)
			QDEL_NULL(eyes)
		eyes = new /obj/item/organ/eyes/night_vision/zombie
		eyes.Insert(goblin_body)
		goblin_body.ambushable = FALSE
		goblin_body.underwear = null
		goblin_body.remove_charflaw()
		goblin_body.queue_icon_update(PENDING_UPDATE_BODY_REDRAW)
		goblin_body.faction = list("orcs")
		goblin_body.name = "goblin"
		goblin_body.real_name = "goblin"
		ADD_TRAIT(goblin_body, TRAIT_NOMOOD, TRAIT_GENERIC)
		ADD_TRAIT(goblin_body, TRAIT_NOHUNGER, TRAIT_GENERIC)
		ADD_TRAIT(goblin_body, TRAIT_CRITICAL_WEAKNESS, TRAIT_GENERIC)
