GLOBAL_LIST_INIT(cross_training_map, list(
	//skill name then list cross trained skills at their multiplier
	"lumberjacking" = list("axes" = 0.25, "athletics" = 0.05),
	"crafting" = list("carpentry" = 0.1, "masonry" = 0.1),
	"weaponsmithing" = list("armorsmithing" = 0.25, "blacksmithing" = 0.25),
	"armorsmithing" = list("weaponsmithing" = 0.25, "blacksmithing" = 0.25),
	"blacksmithing" = list("armorsmithing" = 0.25, "weaponsmithing" = 0.25, "smelting" = 0.1),
	//"smelting" = (),
	"carpentry" = list("crafting" = 0.25, "masonry" = 0.1),
	"masonry" = list("crafting" = 0.25, "carpentry" = 0.1),
	"traps" = list("tracking" = 0.25, "engineering" = 0.25),
	//"cooking" = list("alchemy" = 0.1),
	"engineering" = list("traps" = 0.5, "crafting" = 0.1),
	"tanning" = list("sewing" = 0.5, "butchering" = 0.1),
	"alchemy" = list("cooking" = 0.1),

	"knives" = list("swords" = 0.25, "unarmed" = 0.1),
	"swords" = list("knives" = 0.25),
	"polearms" = list("axes" = 0.25),
	"maces" = list("whipsflails" = 0.25),
	"axes" = list("lumberjacking" = 0.5, "polearms" = 0.25),
	"whipsflails" = list("maces" = 0.25),
	"bows" = list("crossbows" = 0.25),
	"crossbows" = list("bows" = 0.25),
	"wrestling" = list("unarmed" = 0.25),
	"unarmed" = list("wrestling" = 0.25),
	//"shields" = (),
	//"slings" = (),

	//"farming" = (),
	"mining" = list("axes" = 0.1, "maces" = 0.1, "athletics" = 0.1),
	//"fishing" = (),
	"butchering" = list("tanning" = 0.25, "medicine" = 0.25, "knives" = 0.25),
	"lumberjacking" = list("axes" = 0.25, "unarmed" = 0.05, "athletics" = 0.1),

	"athletics" = list("swimming" = 1, "climbing" = 1),
	"climbing" = list("athletics" = 0.25, "swimming" = 0.25),
	//"reading" = (),
	"swimming" = list("athletics" = 0.1, "climbing" = 0.1),
	//"stealing" = (),
	//"sneaking" = (),
	//"lockpicking" = (),
	//"riding" = (),
	//"music" = (),
	"medicine" = list("sewing" = 0.25, "butchering" = 0.1),
	"sewing" = list("sewing" = 0.5, "medicine" = 0.1),
	"tracking" = list("traps" = 0.25, "sneaking" = 0.25),
	//"ceramics" = (),
))
#define STOCKPILE_COMMUNITY_CONTRIBUTION_THRESHOLD 40
#define STOCKPILE_COMMUNITY_CONTRIBUTION_DREAM_BONUS 3

/datum/sleep_adv
	var/sleep_adv_cycle = 0
	var/sleep_adv_points = 0
	var/stress_amount = 0
	var/stress_cycles = 0
	var/rolled_specials = 0
	var/retained_dust = 0
	var/list/sleep_exp = list()
	var/datum/mind/mind = null
	COOLDOWN_DECLARE(xp_show)
	COOLDOWN_DECLARE(level_up)
	var/community_contribution_count = 0
	var/community_status_points = 0
	var/pending_community_bonus = 0
	var/woke_up = TRUE

/datum/sleep_adv/New(datum/mind/passed_mind)
	. = ..()
	mind = passed_mind

/datum/sleep_adv/Destroy(force)
	mind = null
	. = ..()

/datum/sleep_adv/proc/add_stress_cycle(add_amount)
	add_amount = clamp(add_amount, -15, 15) // Only -15 to 15, clamping things like Ozmium
	stress_amount += add_amount
	stress_cycles++
	process_sleep()//This could get hooked somewhere else

/datum/sleep_adv/proc/get_sleep_xp(skill)
	if(!sleep_exp[skill])
		sleep_exp[skill] = 0
	return sleep_exp[skill]

/datum/sleep_adv/proc/adjust_sleep_xp(skill, adjust)
	var/current_xp = get_sleep_xp(skill)
	var/target_xp = current_xp + ((adjust > 0 && HAS_TRAIT(mind?.current, TRAIT_HUMEN_INGENUITY)) ? (adjust * 1.25) : adjust)
	var/cap_exp = get_requried_sleep_xp_for_skill(skill, 2)
	target_xp = clamp(target_xp, 0, cap_exp)
	sleep_exp[skill] = target_xp

/datum/sleep_adv/proc/needed_xp_for_level(skill_level)
	switch(skill_level)
		if(SKILL_LEVEL_NOVICE)
			return SLEEP_EXP_NOVICE
		if(SKILL_LEVEL_APPRENTICE)
			return SLEEP_EXP_APPRENTICE
		if(SKILL_LEVEL_JOURNEYMAN)
			return SLEEP_EXP_JOURNEYMAN
		if(SKILL_LEVEL_EXPERT)
			return SLEEP_EXP_EXPERT
		if(SKILL_LEVEL_MASTER)
			return SLEEP_EXP_MASTER
		if(SKILL_LEVEL_LEGENDARY)
			return SLEEP_EXP_LEGENDARY

/datum/sleep_adv/proc/enough_sleep_xp_to_advance(skill_type, level_amount)
	var/skill_level = mind.current.get_skill_level(skill_type, ignore_squire_bonus = TRUE)
	if(skill_level == SKILL_LEVEL_LEGENDARY)
		return FALSE
	var/needed_xp = get_requried_sleep_xp_for_skill(skill_type, level_amount)
	if(get_sleep_xp(skill_type) < needed_xp)
		return FALSE
	return TRUE

/datum/sleep_adv/proc/get_requried_sleep_xp_for_skill(skill_type, level_amount)
	var/skill_level = mind.current.get_skill_level(skill_type, ignore_squire_bonus = TRUE)
	var/next_skill_level = skill_level
	var/needed_xp = 0
	for(var/i in 1 to level_amount)
		next_skill_level++
		needed_xp += needed_xp_for_level(next_skill_level)
	return needed_xp

/datum/sleep_adv/proc/add_sleep_experience(skill, amt, silent = FALSE, _show_xp = TRUE)
	var/mob/living/learner = mind.current
	var/show_xp = _show_xp
	if(!(learner.client?.prefs.floating_text_toggles & XP_TEXT))
		show_xp = FALSE
	if((learner.get_skill_level(skill, ignore_squire_bonus = TRUE) < SKILL_LEVEL_APPRENTICE) && !is_considered_sleeping())
		var/org_lvl = learner.get_skill_level(skill, ignore_squire_bonus = TRUE)
		learner.adjust_experience(skill, amt)
		var/new_lvl = learner.get_skill_level(skill, ignore_squire_bonus = TRUE)
		var/capped_post_check = enough_sleep_xp_to_advance(skill, 2)
		if(COOLDOWN_FINISHED(src, xp_show))
			if(org_lvl == new_lvl && !capped_post_check && show_xp)
				learner.balloon_alert(learner, "[amt] XP")
				COOLDOWN_START(src, xp_show, XP_SHOW_COOLDOWN)
		return
	var/datum/skill/skillref = GetSkillRef(skill)
	var/trait_capped_level = skillref.max_untraited_level

	#ifdef USES_TRAIT_SKILL_GATING
	for(var/trait in skillref.trait_uncap)
		if(HAS_TRAIT(mind.current, trait) && (skillref.trait_uncap[trait] > trait_capped_level))
			trait_capped_level = skillref.trait_uncap[trait]
	#endif
	#ifndef USES_TRAIT_SKILL_GATING
		trait_capped_level = SKILL_LEVEL_LEGENDARY
	#endif
	trait_capped_level = min(trait_capped_level, learner.ensure_skills().get_trait_skill_limit(skillref))

	// Using this prevent a bug where you can bank xp to go one beyond cap
	if(trait_capped_level && enough_sleep_xp_to_advance(skill, trait_capped_level - mind.current.get_skill_level(skill, ignore_squire_bonus = TRUE)))
		amt = 0

		if(learner.client?.prefs.skillcap_notifs)
			// Notifying you on a cooldown if you actually hit the cap
			var/skillname = skillref.name ? skillref.name : "ERROR"
			var/captimer = LAZYACCESS(learner.mob_timers, "skillcap_[skillname]")

			if(!captimer || world.time > (captimer + SKILLCAP_NOTIF_COOLDOWN))
				learner.mob_timers["skillcap_[skillname]"] = world.time
				to_chat(learner, span_warning("I can't learn anything more about [skillname]."))
				if(show_xp)
					learner.balloon_alert(learner, "<font color = '#bb2b2b'>Skill cap!</font>")

	var/capped_pre = enough_sleep_xp_to_advance(skill, 2)
	var/can_advance_pre = enough_sleep_xp_to_advance(skill, 1)

	adjust_sleep_xp(skill, amt)
	add_cross_training_experience(skill, amt)

	var/can_advance_post = enough_sleep_xp_to_advance(skill, 1)
	var/capped_post = enough_sleep_xp_to_advance(skill, 2)

	if(capped_post || capped_pre || learner.get_skill_level(skill, ignore_squire_bonus = TRUE) == SKILL_LEVEL_LEGENDARY)
		show_xp = FALSE
	if(!can_advance_pre && can_advance_post && !silent)
		to_chat(mind.current, span_nicegreen(pick(list(
			"I'm getting a better grasp at [LOWER_TEXT(skillref.name)]...",
			"With some rest, I feel like I can get better at [LOWER_TEXT(skillref.name)]...",
			"[skillref.name] starts making more sense to me...",
		))))
		if(!COOLDOWN_FINISHED(src, level_up))
			if((learner.client?.prefs.floating_text_toggles & XP_TEXT))
				learner.balloon_alert(learner, "<font color = '#9BCCD0'>Level up...</font>")
			learner.playsound_local(learner, pick(LEVEL_UP_SOUNDS), 100, TRUE)
			COOLDOWN_START(src, level_up, XP_SHOW_COOLDOWN)
		show_xp = FALSE
	if(!capped_pre && capped_post && !silent)
		if(mind.current.construct)
			to_chat(mind.current, span_nicegreen("My [LOWER_TEXT(skillref.name)] cannot improve without a skill exhibitor."))
			return
		to_chat(mind.current, span_nicegreen("My [LOWER_TEXT(skillref.name)] can no longer improve without some rest and meditation..."))
		if(!COOLDOWN_FINISHED(src, level_up))
			if((learner.client?.prefs.floating_text_toggles & XP_TEXT))
				learner.balloon_alert(learner, "<font color = '#9BCCD0'>Level up...</font>")
			learner.playsound_local(learner, pick(LEVEL_UP_SOUNDS), 100, TRUE)
			COOLDOWN_START(src, level_up, XP_SHOW_COOLDOWN)
		show_xp = FALSE
	if(COOLDOWN_FINISHED(src, xp_show))
		if(amt && show_xp && (learner.client?.prefs.floating_text_toggles & XP_TEXT))
			learner.balloon_alert(learner, "[amt] XP")
			COOLDOWN_START(src, xp_show, XP_SHOW_COOLDOWN)
//Combat roles don't get to use community points,
/proc/is_community_contribution_eligible(mob/living/carbon/human/Human)
	if(!Human)
		return FALSE
	if(Human.job in GLOB.peasant_positions)
		return TRUE
	if(Human.job in GLOB.yeoman_positions)
		return TRUE
	if(Human.job in GLOB.youngfolk_positions)
		return TRUE
	return FALSE

// Called when a deposit lands in the town stockpile. Accumulates toward the next
// community status point; may roll over more than once on a large bundle deposit.
/datum/sleep_adv/proc/add_community_contribution(amount)
	if(!amount || amount <= 0)
		return
	community_contribution_count += amount
	while(community_contribution_count >= STOCKPILE_COMMUNITY_CONTRIBUTION_THRESHOLD)
		community_contribution_count -= STOCKPILE_COMMUNITY_CONTRIBUTION_THRESHOLD
		community_status_points++
		pending_community_bonus += STOCKPILE_COMMUNITY_CONTRIBUTION_DREAM_BONUS
		if(mind?.current)
			to_chat(mind.current, span_nicegreen("Word of my hard work to the town spreads. I can rest a bit easier with a sense of community."))

// Called when stock is withdrawn from the town stockpile. Reduces progress toward the
// next community status point; Withdrawing to free up room shouldn't let a subsequent
// deposit farm credit for stock the town already had. Never revokes status points already
// banked or a bonus already pending payout only current progress toward the next one.
/datum/sleep_adv/proc/remove_community_contribution(amount)
	if(!amount || amount <= 0)
		return
	community_contribution_count = max(0, community_contribution_count - amount)

/datum/sleep_adv/proc/add_cross_training_experience(primary_skill, amt)
	if(!amt || !(primary_skill in GLOB.cross_training_map))
		return

	var/mob/living/L = mind.current
	if(!L) return

	for(var/secondary_skill in GLOB.cross_training_map[primary_skill])
		var/multiplier = GLOB.cross_training_map[primary_skill][secondary_skill]
		if(!multiplier || multiplier <= 0)
			continue

		var/sec_amt = round(amt * multiplier)
		if(sec_amt <= 0)
			continue

		adjust_sleep_xp(secondary_skill, sec_amt)

/datum/sleep_adv/proc/advance_cycle()
	// Stuff
	if(!mind.current)
		return
	if(HAS_TRAIT(mind.current, TRAIT_CURSE_ABYSSOR))
		to_chat(mind.current, span_notice("His domain is forbidden to the likes of me."))
		return
	if(prob(0)) //TODO SLEEP ADV SPECIALS
		rolled_specials++
	var/inspirations = 1
	to_chat(mind.current, span_notice("My consciousness slips and I start dreaming..."))

	var/dream_dust = retained_dust
	dream_dust += BASE_DREAM_DUST

	var/int = mind.current.STAINT
	dream_dust += mind.current.STAINT * DREAM_DUST_PER_INT //25% dream points for each int
	if(int < 10)
		to_chat(mind.current, span_boldwarning("My shallow imagination makes them dull..."))
	else if (int > 10)
		to_chat(mind.current, span_notice("My creative thinking enhances them..."))

	var/stress_median = stress_amount / stress_cycles

	if(stress_median <= -1)
		// Unstressed, happy
		to_chat(mind.current, span_notice("With no stresses throughout the day I dream vividly..."))
		dream_dust += 100
		inspirations++
	else if (stress_median >= 5.0)
		// Stressed, unhappy
		to_chat(mind.current, span_boldwarning("Bothered by the stresses of the day my dreams are short..."))
		dream_dust -= 100

	grant_inspiration_xp(inspirations)

	stress_amount = 0
	stress_cycles = 0

	var/dream_points = FLOOR(dream_dust / 100, 1)
	var/dream_dust_modulo = dream_dust % 100

	retained_dust = dream_dust_modulo

	sleep_adv_points += dream_points + 1 //Have a dream point. Because you're awesome.
	if(pending_community_bonus > 0)
		to_chat(mind.current, span_notice("My good standing with the town enriches my dreams..."))
		sleep_adv_points += pending_community_bonus
		pending_community_bonus = 0
	sleep_adv_cycle++

	show_ui(mind.current)

/datum/sleep_adv/proc/show_ui(mob/living/user)
	var/list/dat = list()
	dat += "<center>Cycle \Roman[sleep_adv_cycle]</center>"
	dat += "<br><center>Dream, for those who dream may reach higher heights</center><br>"
	dat += "<center>\Roman[sleep_adv_points]</center>"
	for(var/skill_type in SSskills.all_skills)
		var/datum/skill/skill = GetSkillRef(skill_type)
		if(!enough_sleep_xp_to_advance(skill_type, 1))
			continue
		var/can_buy = can_buy_skill(skill_type)
		var/next_level = get_next_level_for_skill(skill_type)
		var/level_name = SSskills.level_names[next_level]
		dat += "<br><a [can_buy ? "" : "class='linkOff'"] href='?src=[REF(src)];task=buy_skill;skill_type=[skill_type]'>[skill.name] ([level_name])</a> - \Roman[get_skill_cost(skill_type)]"
	dat += "<br>"
	if(rolled_specials > 0)
		var/can_buy = can_buy_special()
		dat += "<br><a [can_buy ? "" : "class='linkOff'"] href='?src=[REF(src)];task=buy_special'>Dream something <b>special</b></a> - \Roman[get_special_cost()]"
		dat += "<br>Specials can have negative or positive effects"
	dat += "<br><br><center>Your points will be retained<br><a href='?src=[REF(src)];task=continue'>Continue</a></center>"
	var/datum/browser/popup = new(user, "dreams", "<center>Dreams</center>", 350, 450)
	popup.set_window_options("can_close=0")
	popup.set_content(dat.Join())
	popup.open(FALSE)

/datum/sleep_adv/proc/close_ui()
	if(!mind.current)
		return
	mind.current << browse(null, "window=dreams")

/datum/sleep_adv/proc/process_sleep()
	if(is_considered_sleeping())
		woke_up = FALSE // Reset flag while sleeping so on_wake can fire on next transition
		return
	if(mind.current.eyesclosed)
		return
	on_wake()
	close_ui()

/// Called when the player wakes up, whether voluntarily (clicking continue) or involuntarily (being woken).
/// Guarded by woke_up flag to ensure it only fires once per sleep session.
/datum/sleep_adv/proc/on_wake()
	if(woke_up)
		return
	woke_up = TRUE
	if(mind.aspect_resets_used > 0)
		mind.aspect_resets_used = 0

/datum/sleep_adv/proc/is_considered_sleeping()
	if(!mind.current)
		return FALSE
	var/has_vamp_trait = HAS_TRAIT(mind.current, TRAIT_VAMP_DREAMS)
	if(has_vamp_trait)
		return TRUE
	if(mind.current.IsSleeping())
		return TRUE
	return FALSE

/datum/sleep_adv/proc/can_buy_skill(skill_type)
	return (sleep_adv_points >= get_skill_cost(skill_type))

/datum/sleep_adv/proc/can_buy_special()
	return (sleep_adv_points >= get_special_cost())

/datum/sleep_adv/proc/get_next_level_for_skill(skill_type)
	if(!mind.current)
		return 0
	var/next_level = mind.current.get_skill_level(skill_type, ignore_squire_bonus = TRUE) + 1
	return next_level

/datum/sleep_adv/proc/get_skill_cost(skill_type)
	var/datum/skill/skill = GetSkillRef(skill_type)
	var/next_level = get_next_level_for_skill(skill_type)
	return skill.get_dream_cost_for_level(next_level, mind.current)

/datum/sleep_adv/proc/get_special_cost()
	return 3

/datum/sleep_adv/proc/buy_skill(skill_type)
	if(!can_buy_skill(skill_type))
		return
	if(!enough_sleep_xp_to_advance(skill_type, 1))
		return
	if(HAS_TRAIT(mind.current, TRAIT_CURSE_MALUM))
		to_chat(mind.current, span_warning("My dreams turn to nitemares."))
		return
	var/datum/skill/skill = GetSkillRef(skill_type)
	if(get_next_level_for_skill(skill_type) > mind.current.ensure_skills().get_trait_skill_limit(skill))
		to_chat(mind.current, span_warning("I can't learn anything more about [LOWER_TEXT(skill.name)]."))
		return
	var/dream_text = skill.get_random_dream()
	if(dream_text)
		to_chat(mind.current, span_notice(dream_text))

	// Notify player if they're benefiting from Malum's blessing for craft skills or sewing
	if(HAS_TRAIT(mind.current, TRAIT_FORGEBLESSED) && (istype(skill, /datum/skill/craft) || istype(skill, /datum/skill/craft/sewing)))
		to_chat(mind.current, span_notice("Malum's blessing reduces the dream point cost of your crafting training."))
	// Let them in on it being related to their trait.
	if(HAS_TRAIT(mind.current, TRAIT_HUMEN_INGENUITY))
		to_chat(mind.current, span_notice("As if someone were guiding my dreams, knowledge comes easy."))

	sleep_adv_points -= get_skill_cost(skill_type)
	adjust_sleep_xp(skill_type, -get_requried_sleep_xp_for_skill(skill_type, 1))
	mind.current.adjust_skillrank(skill_type, 1, FALSE)
	record_round_statistic(STATS_SKILLS_DREAMED)

/datum/sleep_adv/proc/grant_inspiration_xp(skill_amt)
	var/list/viable_skills = list()
	var/list/inspired_skill_names = list()
	for(var/skill_type in SSskills.all_skills)
		var/datum/skill/skill = GetSkillRef(skill_type)
		if(!skill.randomable_dream_xp)
			continue
		if(enough_sleep_xp_to_advance(skill_type, 1))
			continue
		var/current_skill_level = mind.current.get_skill_level(skill_type, ignore_squire_bonus = TRUE)
		if(current_skill_level >= INSPIRATION_MAX_SKILL_LEVEL)
			continue
		var/required_level_to_cap = INSPIRATION_MAX_SKILL_LEVEL - current_skill_level
		var/req_exp = get_requried_sleep_xp_for_skill(skill_type, required_level_to_cap)
		if(get_sleep_xp(skill_type) >= req_exp)
			continue
		viable_skills += skill_type
	viable_skills = shuffle(viable_skills)
	for(var/i in 1 to skill_amt)
		if(!length(viable_skills))
			break
		var/skill_type = pick_n_take(viable_skills)
		var/req_exp = get_requried_sleep_xp_for_skill(skill_type, 1)
		var/datum/skill/skill = GetSkillRef(skill_type)
		add_sleep_experience(skill_type, req_exp, TRUE)
		inspired_skill_names += skill.name
	var/skill_string
	for(var/i in 1 to inspired_skill_names.len)
		var/skill_name = inspired_skill_names[i]
		if(i > 1 && i == inspired_skill_names.len)
			skill_string += " and "
		else if(i != 1)
			skill_string += ", "
		skill_string += LOWER_TEXT(skill_name)
	to_chat(mind.current, span_notice("I feel inspired about [skill_string]..."))


/datum/sleep_adv/proc/buy_special()
	if(!can_buy_special())
		return
	// Apply special here
	//TODO SLEEP ADV SPECIALS
	sleep_adv_points -= get_special_cost()

/datum/sleep_adv/proc/finish()
	if(!mind.current)
		return
	on_wake()
	if(mind.has_changed_spell)
		mind.has_changed_spell = FALSE
		to_chat(mind.current, span_smallnotice("I feel like I can change my spells again."))
	to_chat(mind.current, span_notice("...and that's all I dreamt of."))
	if(HAS_TRAIT(mind.current, TRAIT_STUDENT))
		REMOVE_TRAIT(mind.current, TRAIT_STUDENT, null)
		to_chat(mind.current, span_nicegreen("I feel that I can be educated in a skill once more."))
	for(var/obj/effect/proc_holder/spell/self/martial_prowess/martialspell in mind.spell_list)
		to_chat(mind.current, span_nicegreen("My old body feels rested and renewed. I can take on another protegé."))
		martialspell.charges++
	close_ui()

/datum/sleep_adv/Topic(href, list/href_list)
	. = ..()
	if(!mind.current)
		close_ui()
		return
	if(!is_considered_sleeping())
		close_ui()
		return
	switch(href_list["task"])
		if("buy_skill")
			var/skill_type = text2path(href_list["skill_type"])
			if(!skill_type)
				return
			buy_skill(skill_type)
		if("buy_special")
			buy_special()
		if("continue")
			finish()
			return
	show_ui(mind.current)

/proc/can_train_combat_skill(mob/living/user, skill_type, target_skill_level)
	if(!user.mind)
		return FALSE
	var/user_skill_level = user.get_skill_level(skill_type, ignore_squire_bonus = TRUE)
	var/level_diff = target_skill_level - user_skill_level
	if(level_diff <= 0)
		return FALSE
	if(user.mind.sleep_adv.enough_sleep_xp_to_advance(skill_type, level_diff))
		return FALSE
	return TRUE
