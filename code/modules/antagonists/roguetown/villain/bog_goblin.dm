/datum/job/roguetown/goblin/bog
	title = "Bog Goblin"
	total_positions = 3
	spawn_positions = 0
	job_reopens_slots_on_death = TRUE
	same_job_respawn_delay = 30 MINUTES
	allowed_races = RACES_ALL_KINDS
	allowed_sexes = list(MALE, FEMALE)
	min_pq = 0
	can_random = FALSE
	antag_job = TRUE
	no_virtue = TRUE
	announce_latejoin = FALSE
	give_bank_account = FALSE
	show_in_credits = FALSE

	job_traits = list(TRAIT_OUTLANDER, TRAIT_LONGSTRIDER, TRAIT_BOGBOUND)
	outfit = /datum/outfit/job/roguetown/bog_goblin

	tutorial = "You are a filthy, vicious goblin of the Rockhill bog. Little more than a feral beast, driven by hunger, greed and bloodlust. Ambush the weak, butcher trespassers, rob their corpses and drag your spoils back into the mire. Alone, you are vermin. Together, you are a menace. The bog is your home. Everything beyond it is prey. Apes. Together. Strong."

/datum/job/roguetown/goblin/bog/after_spawn(mob/living/L, mob/M, latejoin = TRUE)
	..()
	if(!ishuman(L))
		return

	var/mob/living/carbon/human/H = L

	H.job = title

	if(H.mind)
		H.mind.assigned_role = title
	else if(M?.mind)
		M.mind.assigned_role = title

	H.name = "Bog Goblin"
	H.real_name = "Bog Goblin"

	H.set_patron(/datum/patron/inhumen/graggar)

	H.STASTR = 7
	H.STASPD = 13
	H.STACON = 6
	H.STAWIL = 12
	H.STAPER = 10
	H.STAINT = 5
	H.STALUC = 10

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
	H.adjust_skillrank_up_to(/datum/skill/misc/sneaking, SKILL_LEVEL_EXPERT, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/misc/climbing, SKILL_LEVEL_EXPERT, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/misc/swimming, SKILL_LEVEL_EXPERT, TRUE)
	H.adjust_skillrank_up_to(/datum/skill/misc/athletics, SKILL_LEVEL_EXPERT, TRUE)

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

	H.faction = list("orcs", "undead", "wolfs", "spiders", "trolls", "crabs", "bears", "boars", "rats", "beetles", "ifrit", "mimic", "zombie")

	H.remove_all_languages()
	H.grant_language(/datum/language/orcish)

	var/datum/language_holder/language_holder = H.get_language_holder()
	language_holder.selected_default_language = /datum/language/orcish

	H.mind?.AddSpell(new /datum/action/cooldown/spell/bog_fury)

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
	cooldown_time = 1 MINUTES
	associated_skill = null
	associated_stat = null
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

//their death element i suppose fdor some reasons the nice game not makes the slot empty if nice guy dies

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
