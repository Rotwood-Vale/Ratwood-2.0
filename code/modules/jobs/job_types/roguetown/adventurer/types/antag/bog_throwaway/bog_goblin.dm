/datum/job/roguetown/bog_goblin
	title = "Bog Goblin"
	flag = GOBLIN
	department_flag = SLOP
	faction = "Station"
	total_positions = 3
	spawn_positions = 0
	job_reopens_slots_on_death = TRUE
	same_job_respawn_delay = 15 MINUTES
	allowed_races = RACES_ALL_KINDS
	allowed_sexes = list(MALE, FEMALE)
	min_pq = 0
	max_pq = null
	can_random = FALSE
	antag_job = TRUE
	announce_latejoin = FALSE
	give_bank_account = FALSE
	show_in_credits = FALSE

	job_traits = list(TRAIT_OUTLANDER, TRAIT_LONGSTRIDER, TRAIT_BOGBOUND)
	outfit = /datum/outfit/job/roguetown/bog_goblin

	tutorial = "You are a filthy, vicious goblin of the Rockhill bog. Little more than a feral beast, driven by hunger, greed and bloodlust. Ambush the weak, butcher trespassers, rob their corpses and drag your spoils back into the mire. Alone, you are vermin. Together, you are a menace. The bog is your home. Everything beyond it is prey. Apes. Together. Strong."

/mob/living/carbon/human/species/goblin/cave/bog
	gob_outfit = null

/mob/living/carbon/human/species/goblin/cave/bog/after_creation()
	return

/datum/job/roguetown/bog_goblin/equip(mob/living/carbon/human/H, visualsOnly, announce, latejoin, datum/outfit/outfit_override, client/preference_source)
	if(visualsOnly)
		return ..()

	var/old_gender = H.gender
	var/mob/living/carbon/human/species/goblin/cave/bog/G = H.change_mob_type(/mob/living/carbon/human/species/goblin/cave/bog, delete_old_mob = TRUE)
	if(!G)
		return FALSE

	G.set_species(/datum/species/goblin/cave)
	G.gender = old_gender
	G.islatejoin = latejoin
	G.job = title

	..(G, visualsOnly, announce, latejoin, outfit_override, preference_source)
	return G

/datum/job/roguetown/bog_goblin/after_spawn(mob/living/L, mob/M, latejoin = TRUE)
	..()
	if(!ishuman(L))
		return

	var/mob/living/carbon/human/H = L

	H.job = title
	if(H.mind)
		H.mind.assigned_role = title

	H.name = "Bog Goblin"
	H.real_name = "Bog Goblin"

	H.ambushable = FALSE
	H.underwear = null

	if(H.charflaw)
		QDEL_NULL(H.charflaw)

	if(H.dna?.species)
		H.dna.species.species_traits |= NOBLOOD
		H.dna.species.soundpack_m = new /datum/voicepack/other/goblin()
		H.dna.species.soundpack_f = new /datum/voicepack/other/goblin()

	var/obj/item/bodypart/headdy = H.get_bodypart("head")
	if(headdy)
		headdy.icon = 'icons/roguetown/mob/monster/goblins.dmi'
		headdy.icon_state = "[H.dna.species.id]_head"
		headdy.sellprice = rand(7, 20)

	H.regenerate_limb(BODY_ZONE_R_ARM)
	H.regenerate_limb(BODY_ZONE_L_ARM)

	var/obj/item/organ/eyes/eyes = H.getorganslot(ORGAN_SLOT_EYES)
	if(eyes)
		eyes.Remove(H, TRUE)
		QDEL_NULL(eyes)
	eyes = new /obj/item/organ/eyes/night_vision/zombie
	eyes.Insert(H)

	H.base_intents = list(INTENT_HELP, INTENT_DISARM, INTENT_GRAB, /datum/intent/simple/claw)
	H.update_a_intents()

	ADD_TRAIT(H, TRAIT_NOMOOD, TRAIT_GENERIC)
	ADD_TRAIT(H, TRAIT_NOHUNGER, TRAIT_GENERIC)
	ADD_TRAIT(H, TRAIT_CRITICAL_WEAKNESS, TRAIT_GENERIC)
	ADD_TRAIT(H, TRAIT_TOXIMMUNE, TRAIT_GENERIC)

	if(H.mind)
		var/datum/antagonist/new_antag = new /datum/antagonist/bog_goblin()
		H.mind.add_antag_datum(new_antag)

	H.STASTR = 5
	H.STASPD = 10
	H.STACON = 5
	H.STAWIL = 10
	H.STAPER = 10
	H.STAINT = 3
	H.STALUC = 8

	H.adjust_skillrank_up_to(/datum/skill/combat/knives, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/polearms, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/axes, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/maces, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/swords, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/shields, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/whipsflails, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/bows, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/crossbows, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/wrestling, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/unarmed, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/slings, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/firearms, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/arcyne, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/combat/staves, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/misc/sneaking, SKILL_LEVEL_MASTER, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/misc/tracking, SKILL_LEVEL_MASTER, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/misc/climbing, SKILL_LEVEL_EXPERT, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/misc/swimming, SKILL_LEVEL_EXPERT, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/misc/athletics, SKILL_LEVEL_EXPERT, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/craft/crafting, SKILL_LEVEL_APPRENTICE, TRUE) 
	H.adjust_skillrank_up_to(/datum/skill/craft/masonry, SKILL_LEVEL_APPRENTICE, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/craft/carpentry, SKILL_LEVEL_APPRENTICE, TRUE)

	if(H.gender == MALE)
		if(!H.getorganslot(ORGAN_SLOT_PENIS))
			var/obj/item/organ/penis/P = new()
			P.Insert(H)
		if(!H.getorganslot(ORGAN_SLOT_TESTICLES))
			var/obj/item/organ/testicles/T = new()
			T.Insert(H)
	else if(H.gender == FEMALE)
		if(!H.getorganslot(ORGAN_SLOT_BREASTS))
			var/obj/item/organ/breasts/B = new()
			B.Insert(H)
		if(!H.getorganslot(ORGAN_SLOT_VAGINA))
			var/obj/item/organ/vagina/V = new()
			V.Insert(H)
	H.update_body()

/datum/outfit/job/roguetown/bog_goblin
	armor = /obj/item/clothing/suit/roguetown/armor/leather/hide/goblin
	head = /obj/item/clothing/head/roguetown/helmet/leather/goblin
	belt = /obj/item/storage/belt/rogue/leather/rope
	beltl = /obj/item/rogueweapon/huntingknife/stoneknife

/datum/outfit/job/roguetown/bog_goblin/pre_equip(mob/living/carbon/human/H)
	..()
	r_hand = pick(
		/obj/item/rogueweapon/spear/stone,
		/obj/item/rogueweapon/stoneaxe,
		/obj/item/rogueweapon/mace/woodclub,
		/obj/item/rogueweapon/huntingknife/stoneknife,
		/obj/item/rogueweapon/sword/short/iron/chipped,
		/obj/item/rogueweapon/stoneaxe/woodcut,
	)


//fluff 

/datum/element/bog_death
	element_flags = ELEMENT_DETACH_ON_HOST_DESTROY

/datum/element/bog_death/Attach(datum/target)
	. = ..()
	if(!isliving(target))
		return ELEMENT_INCOMPATIBLE
	RegisterSignal(target, COMSIG_LIVING_DEATH, PROC_REF(on_death))

/datum/element/bog_death/Detach(datum/source, ...)
	. = ..()
	UnregisterSignal(source, COMSIG_LIVING_DEATH)

/datum/element/bog_death/proc/on_death(mob/living/source, gibbed)
	SIGNAL_HANDLER
	UnregisterSignal(source, COMSIG_LIVING_DEATH)
	if(!gibbed)
		addtimer(CALLBACK(src, PROC_REF(turn_to_ash), source), 1 SECONDS)

/datum/element/bog_death/proc/turn_to_ash(mob/living/source)
	if(QDELETED(source) || source.stat != DEAD)
		return
	source.ghostize(FALSE, TRUE)
	source.visible_message(span_warning("[source] crumbles into ash!"))
	source.dust(TRUE, TRUE)	

/spell

/datum/action/cooldown/spell/bog_fury
	name = "Wrath of the Mire"
	desc = "Unleash a savage battle cry before drawing upon the strength of the mire."
	button_icon_state = "bcry"
	click_to_activate = FALSE
	primary_resource_type = SPELL_COST_NONE
	primary_resource_cost = 0
	charge_required = TRUE
	charge_time = 5 SECONDS
	freeze_cast = TRUE
	cooldown_time = 50 SECONDS
	ignore_armor_penalty = TRUE
	spell_requirements = SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_NO_MOVE

/datum/action/cooldown/spell/bog_fury/can_cast_spell(feedback = TRUE)
	var/mob/living/carbon/human/H = owner
	if(!istype(H))
		return FALSE
	if(H.has_status_effect(/datum/status_effect/debuff/bogbound))
		if(feedback)
			to_chat(H, span_warning("The withering curse weakens me!"))
		return FALSE
	return ..()

/datum/action/cooldown/spell/bog_fury/on_start_charge()
	. = ..()
	playsound(owner, 'sound/magic/skeletonshieldbash.ogg', 100, FALSE)
	owner.say(pick(
		"THE MIRE SHALL BE YOUR GRAVE!",
		"LEAVE NOW OR FEED THE BOG!",
		"THE BOG HUNGERS FOR YOUR BLOOD!",
	), forced = "spell")
	owner.emote("rage", forced = TRUE)

/datum/action/cooldown/spell/bog_fury/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/H = owner
	if(!istype(H))
		return FALSE
	H.apply_status_effect(/datum/status_effect/buff/bogfury)
	return TRUE
