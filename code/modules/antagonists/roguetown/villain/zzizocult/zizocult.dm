#define LIST_PRAISE_ZIZO list("Praise Zizo!", "Hail Zizo!", "Glory to the Pale Lady!", "ZIZO! ZIZO! ZIZO!")

/datum/antagonist/zizocultist
	name = "Zizoid Cultist"
	roundend_category = "Zizoid Cultists"
	antagpanel_category = "Zizoid Cult"
	rogue_enabled = TRUE
	job_rank = ROLE_ZIZOIDCULTIST
	antag_hud_type = ANTAG_HUD_ZIZO
	antag_hud_name = "zcult_hud"
	confess_lines = list(
		"DEATH TO THE TEN!",
		"PRAISE ZIZO!",
		"I AM THE FUTURE!",
		"NO GODS! ONLY MASTERS!",
	)
	var/islesser = TRUE
	var/start_budget = 20
	var/start_points = 0
	var/change_stats = TRUE
	var/mutable_appearance/halo
	var/list/innate_traits = list(
		TRAIT_STEELHEARTED,
		TRAIT_CABAL,
		TRAIT_HERESIARCH,
	)

/datum/antagonist/zizocultist/roundstart
	start_budget = 26
	start_points = 5

/datum/antagonist/zizocultist/leader
	name = "Zizoid Cultist"
	islesser = FALSE
	innate_traits = list(
		TRAIT_DECEIVING_MEEKNESS,
		TRAIT_STEELHEARTED,
		TRAIT_NOMOOD,
		TRAIT_CRITICAL_RESISTANCE,
		TRAIT_CABAL,
		TRAIT_HERESIARCH,
	)

/datum/antagonist/zizocultist/apply_innate_effects(mob/living/mob_override)
	var/mob/living/M = mob_override || owner.current
	for(var/trait in innate_traits)
		ADD_TRAIT(M, trait, "zizocultist")
	if(has_world_trait(/datum/world_trait/zizo_bite))
		ADD_TRAIT(M, TRAIT_RESISTCOLD, "zizocultist")
	if(has_world_trait(/datum/world_trait/zizo_rot))
		ADD_TRAIT(M, TRAIT_NOHUNGER, "zizocultist")
	M.apply_status_effect(/datum/status_effect/buff/zizo_gate_sense)
	M.faction |= "zizo_cult"

/datum/antagonist/zizocultist/remove_innate_effects(mob/living/mob_override)
	var/mob/living/M = mob_override || owner.current
	for(var/trait in innate_traits)
		REMOVE_TRAIT(M, trait, "zizocultist")
	REMOVE_TRAIT(M, TRAIT_RESISTCOLD, "zizocultist")
	REMOVE_TRAIT(M, TRAIT_NOHUNGER, "zizocultist")
	REMOVE_TRAIT(M, TRAIT_CRITICAL_RESISTANCE, "zizocultist")
	M.remove_status_effect(/datum/status_effect/buff/zizo_gate_sense)
	M.remove_status_effect(/datum/status_effect/buff/zizo_gate_pull)
	M.faction -= "zizo_cult"

/datum/antagonist/zizocultist/on_gain()
	. = ..()
	var/mob/living/carbon/human/H = owner.current
	SSmapping.retainer.cultists |= owner
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(refresh_zizo_marks)), 15 SECONDS, TIMER_UNIQUE | TIMER_LOOP)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(zizo_roll_start)), 1 MINUTES, TIMER_UNIQUE)
	H.set_patron(/datum/patron/inhumen/zizo)
	H.cmode_music = 'sound/music/cmode/antag/combat_cult.ogg'
	H.playsound_local(get_turf(H), 'sound/music/maniac.ogg', 80, FALSE, pressure_affected = FALSE)
	add_verb(H, /mob/living/carbon/human/proc/communicate)
	add_verb(H, /mob/living/carbon/human/proc/zizo_targets_list)
	H.purity = FALSE

	owner.special_role = ROLE_ZIZOIDCULTIST
	add_objective(/datum/objective/zizo)
	if(!islesser)
		add_verb(H, /mob/living/carbon/human/proc/release_minion)
	H.grant_language(/datum/language/undead)
	owner.zizo_points += start_points
	new /datum/antag_setup(owner.current, start_budget, "https://github.com/Rotwood-Vale/Ratwood-2.0/wiki/Zizo-Cult-Guide")
	add_antag_hud(antag_hud_type, antag_hud_name, owner.current)
	greet()

/datum/antagonist/zizocultist/proc/add_halo()
	halo = mutable_appearance('icons/roguetown/cult/halo.dmi', "halo1", ABOVE_ALL_MOB_LAYER)
	owner.current.add_overlay(halo)

/datum/antagonist/zizocultist/on_removal()
	SSmapping.retainer.cultists -= owner
	owner.current?.cut_overlay(halo)
	remove_own_antag_hud()
	var/mob/living/carbon/human/H = owner?.current
	if(istype(H))
		remove_verb(H, /mob/living/carbon/human/proc/communicate)
		remove_verb(H, /mob/living/carbon/human/proc/zizo_targets_list)
		remove_verb(H, /mob/living/carbon/human/proc/release_minion)
		for(var/key in owner.antag_setup_stats)
			H.change_stat(key, -owner.antag_setup_stats[key])
		for(var/skill in owner.antag_setup_skills)
			H.adjust_skillrank(skill, -owner.antag_setup_skills[skill], TRUE)
		if(owner.antag_setup_trait)
			REMOVE_TRAIT(H, owner.antag_setup_trait, TRAIT_GENERIC)
		for(var/datum/antag_setup/S in GLOB.antag_setups)
			if(S.user == H)
				qdel(S)
	owner.antag_setup_stats = null
	owner.antag_setup_skills = null
	owner.antag_setup_trait = null
	return ..()

/datum/antagonist/zizocultist/greet()
	to_chat(owner, span_danger("I'm a cultist to the ALMIGHTY. They call it the UNSPEAKABLE. A new future begins."))
	owner.announce_objectives()

/datum/antagonist/zizocultist/leader/greet()
	to_chat(owner, span_danger("I'm a cultist to the ALMIGHTY. They call it the UNSPEAKABLE. I require LACKEYS to make my RITUALS easier. I SHALL ASCEND."))
	owner.announce_objectives()

/datum/antagonist/zizocultist/examine_friendorfoe(datum/antagonist/examined_datum, mob/examiner, mob/examined)
	var/datum/antagonist/zizocultist/Z = examined_datum
	if(istype(Z) && !Z.islesser)
		return span_boldnotice("OUR LEADER!")
	if(istype(examined_datum, /datum/antagonist/zizocultist))
		return span_boldnotice("A cultist of ZIZO.")
	if(istype(examined_datum, /datum/antagonist/assassin))
		return span_boldnotice("A GRAGGAROID! A CULTIST OF GRAGGAR!")

/datum/antagonist/zizocultist/can_be_owned(datum/mind/new_owner)
	. = ..()
	if(.)
		if(new_owner.current == SSticker.rulermob)
			return FALSE
		if(new_owner.unconvertable)
			return FALSE

/datum/antagonist/zizocultist/proc/add_cultist(datum/mind/cult_mind)
	cult_mind.add_antag_datum(/datum/antagonist/zizocultist)
	for(var/datum/mind/M in SSmapping.retainer.cultists)
		to_chat(M, span_boldnotice("[cult_mind.name] HAS JOINED THE CULT."))

#define ZIZOCULTIST (1<<8)

/datum/job/roguetown/zizocultist
	title = "Cultist"
	flag = ZIZOCULTIST
	department_flag = WANDERERS
	faction = "Station"
	total_positions = 0
	spawn_positions = 0
	antag_job = TRUE
	allowed_races = RACES_ALL_KINDS
	tutorial = "ASSIST THE CULT."
	class_categories = TRUE
	outfit = null
	outfit_female = null
	obsfuscated_job = TRUE
	display_order = 30.8
	announce_latejoin = FALSE
	min_pq = 0
	max_pq = null
	advclass_cat_rolls = list(CTAG_ADVENTURER = 20)
	PQ_boost_divider = 10
	wanderer_examine = TRUE
	advjob_examine = TRUE
	always_show_on_latechoices = FALSE
	job_reopens_slots_on_death = FALSE

/datum/job/roguetown/zizocultist/after_spawn(mob/living/L, mob/M, latejoin = TRUE)
	..()
	L.mind?.add_antag_datum(/datum/antagonist/zizocultist)

/datum/antagonist/zizocultist/proc/add_objective(datum/objective/O)
	objectives += new O

/datum/objective/zizo
	name = "ASCEND"
	explanation_text = "Ensure that a member of the cult ASCENDS. You can look at your research menu to familiarize myself with your rituals."
	team_explanation_text = "Ensure that a member of the cult ASCENDS. You can look at your research menu to familiarize myself with your rituals."
	triumph_count = 5

/datum/objective/zizo/check_completion()
	if(SSmapping.retainer.cult_ascended)
		return TRUE

/mob/living/carbon/human/proc/praise()
	set name = "Praise the Dark Lady!"
	set category = "RoleUnique.Zizo"

	if(stat >= UNCONSCIOUS || !can_speak_vocal())
		return
	say(pick(LIST_PRAISE_ZIZO), spans = list("god_zizo"), sanitize = FALSE, language = /datum/language/undead)
	playsound(src, 'sound/vo/cult/praise.ogg', 45, 1)
	log_say("[src] has praised zizo! (zizo cultist verb)")
	if(istype(get_area(src), /area/rogue/indoors/town/church))
		complete_zgoal(src, /datum/zizogoal/worshipzizo_church)
	if(istype(get_area(src), /area/rogue/indoors/town/garrison))
		complete_zgoal(src, /datum/zizogoal/worshipzizo_garrison)
	if(istype(get_area(src), /area/rogue/indoors/town/warden))
		complete_zgoal(src, /datum/zizogoal/worshipzizo_warden)
	var/observers = 0
	for(var/mob/living/carbon/human/L in hearers(7, src))
		if(L != src && L.stat != DEAD && L.mind && !is_zizo(L))
			observers++
	if(observers > 2)
		complete_zgoal(src, /datum/zizogoal/worshipzizo)

/mob/living/carbon/human/proc/zizo_objectives()
	set name = "Secret Objectives"
	set category = "RoleUnique.Zizo"

	if(!length(zizo_goals))
		reroll_goals(src)
	for(var/datum/zizogoal/gl in zizo_goals)
		if(gl.complete)
			to_chat(src, "<B>[gl.name]:</B> [gl.desc]<BR><B>COMPLETED.</B><BR>")
		else
			to_chat(src, "<B>[gl.name]:</B> [gl.desc]<BR><B>[gl.reward] SECRETS.</B><BR>")

/mob/living/carbon/human/proc/zizo_targets_list()
	set name = "Cult Objectives"
	set category = "RoleUnique.Zizo"

	var/datum/ritual/servantry/aspect/gate = GLOB.ritualslist["Open Gate"]
	var/step = "ASCEND!"
	if(gate.gate_count == 0)
		step = "Open first gate"
	if(gate.gate_count == 1)
		step = "Open second gate"
	if(gate.gate_count == 2)
		step = "Open third gate"
	var/list/lines = list("<B>Next Step:</B> [step]", "<a href='https://github.com/Rotwood-Vale/Ratwood-2.0/wiki/Zizo-Cult-Guide'>Open Guide</a>")
	if(length(GLOB.gate_targets))
		lines += "<B>GATE TARGETS:</B>"
		for(var/mob/living/carbon/human/T in GLOB.gate_targets)
			lines += "- [T.real_name] ([T.mind?.assigned_role])"
	for(var/atype in GLOB.zizo_bestow_areas)
		var/area/A = atype
		lines += "GATE RITE LOCATION: [initial(A.name)]"
	lines += "<B>CULT MEMBERS:</B>"
	for(var/datum/mind/M in SSmapping.retainer.cultists)
		lines += "- [M.name] ([M.assigned_role])"
	to_chat(src, jointext(lines, "<BR>"))

/mob/living/carbon/human/proc/communicate()
	set name = "Communicate with Cult"
	set category = "RoleUnique.Zizo"

	if(stat >= UNCONSCIOUS || !can_speak_vocal())
		return

	var/speak = input("What do you speak of?", "ZIZO") as text|null
	if(!speak)
		return
	whisper("O schlet'a ty'schkotot ty'skvoro...")
	sleep(5)
	if(stat >= UNCONSCIOUS || !can_speak_vocal())
		return
	whisper("[speak]")

	for(var/datum/mind/V in SSmapping.retainer.cultists)
		to_chat(V, "<span style = \"font-size:110%; font-weight:bold\"><span style = 'color:#8a13bd'>A message from </span><span style = 'color:#[voice_color]'>[real_name]</span>: [speak]</span>")
		playsound_local(V.current, 'sound/vo/cult/skvor.ogg', 100)

	log_say("[key_name(src)] used cultist telepathy to say: [speak]")

/mob/living/carbon/human/proc/release_minion()
	set name = "Release Lackey"
	set category = "RoleUnique.Zizo"

	if(stat == DEAD)
		return

	var/list/mob/living/carbon/human/possible = list()
	for(var/datum/mind/V in SSmapping.retainer.cultists)
		if(is_zizolackey(V))
			possible |= V.current

	var/mob/living/carbon/human/choice = input(src, "Whom do you no longer have use for?", "ZIZO") as null|anything in possible
	if(choice)
		var/alert = tgui_alert(src, "Are you sure?", "ZIZO", list("Yes", "Cancel"))
		if(alert == "Yes")
			visible_message(span_danger("[src] reaches out, ripping up [choice]'s soul!"))
			to_chat(choice, span_danger("I HAVE FAILED MY LEADER! I HAVE FAILED ZIZO! NOTHING ELSE BUT DEATH REMAINS FOR ME NOW!"))
			sleep(20)
			choice.gib()
			SSmapping.retainer.cultists -= choice.mind

#undef LIST_PRAISE_ZIZO

/mob/living/carbon/human/proc/zizo_lore()
	set name = "Research"
	set category = "RoleUnique.Zizo"
	GLOB.zizo_research.ui_interact(src)
