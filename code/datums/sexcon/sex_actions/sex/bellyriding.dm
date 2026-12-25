// Ported from Rivermist Hollow.
/datum/sex_action/bellyriding
	abstract_type = /datum/sex_action/bellyriding
	name = "Bellyriding"
	continous = FALSE
	stamina_cost = 0.2
	user_sex_part = SEX_PART_COCK

/datum/sex_action/bellyriding/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	return FALSE

/datum/sex_action/bellyriding/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	var/datum/component/bellyriding/comp = user.GetComponent(/datum/component/bellyriding)
	if(!comp || comp.current_victim != target || !comp.erp_allowed())
		return FALSE
	return ..()

/datum/sex_action/bellyriding/groin_rub
	name = "Bellyriding Grind"

/datum/sex_action/bellyriding/groin_rub/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.sexcon_action_message(user.sexcon.spanify_force("[user] grinds [user.p_their()] cock along [target]'s belly."), ignored_mobs = bellyride_hidden_from(user))
	user.sexcon.outercourse_noise(target, TRUE)
	user.sexcon.do_thrust_animate(target)

	user.sexcon.perform_sex_action(user, 1, 0, TRUE)
	user.sexcon.handle_passive_ejaculation(target)
	user.sexcon.perform_sex_action(target, 0.5, 0, FALSE)

/datum/sex_action/bellyriding/frot
	name = "Bellyriding Frot"
	target_sex_part = SEX_PART_COCK

/datum/sex_action/bellyriding/frot/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.sexcon_action_message(user.sexcon.spanify_force("[user] frots [user.p_their()] cock against [target]'s while they hang from the harness."), ignored_mobs = bellyride_hidden_from(user))
	user.sexcon.outercourse_noise(target, TRUE)
	user.sexcon.do_thrust_animate(target)

	user.sexcon.perform_sex_action(user, 1, 0, TRUE)
	user.sexcon.handle_passive_ejaculation(target)
	user.sexcon.perform_sex_action(target, 1, 0, TRUE)
	target.sexcon.handle_passive_ejaculation(user)

/datum/sex_action/bellyriding/anal
	name = "Bellyriding Anal"
	target_sex_part = SEX_PART_ANUS
	user_needs_functional = TRUE

/datum/sex_action/bellyriding/anal/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.sexcon_action_message(user.sexcon.spanify_force("[user] [user.sexcon.get_generic_force_adjective()] thrusts into [target]'s ass while they dangle from the harness."), ignored_mobs = bellyride_hidden_from(user))
	user.sexcon.intercourse_noise(target)
	user.sexcon.do_thrust_animate(target)

	user.sexcon.perform_sex_action(user, 2, 0, TRUE)
	if(user.sexcon.check_active_ejaculation())
		user.visible_message(span_love("[user] cums into [target]'s ass while the harness holds them still!"), ignored_mobs = bellyride_hidden_from(user))
		for(var/i = 1; i <= user.sexcon.get_load_bursts(); i++)
			user.sexcon.cum_into(splashed_user = target, orifice = SEX_PART_ANUS, skip_knot_try = TRUE, consume_charge = i == 1 ? TRUE : FALSE)
			if(HAS_TRAIT(target, TRAIT_BAOTHA_FERTILITY_BOON) && !target.getorganslot(ORGAN_SLOT_VAGINA))
				user.try_impregnate(target)
			sleep(10)
		user.virginity = FALSE
		target.virginity = FALSE

	user.sexcon.perform_sex_action(target, 1.5, 5, FALSE)
	target.sexcon.handle_passive_ejaculation()

/datum/sex_action/bellyriding/vaginal
	name = "Bellyriding Vaginal"
	target_sex_part = SEX_PART_CUNT
	user_needs_functional = TRUE

/datum/sex_action/bellyriding/vaginal/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.sexcon_action_message(user.sexcon.spanify_force("[user] [user.sexcon.get_generic_force_adjective()] pistons into [target]'s pussy, held tight by the harness."), ignored_mobs = bellyride_hidden_from(user))
	user.sexcon.intercourse_noise(target, TRUE)
	user.sexcon.do_thrust_animate(target)

	user.sexcon.perform_sex_action(user, 2, 0, TRUE)
	if(user.sexcon.check_active_ejaculation())
		user.visible_message(span_love("[user] cums into [target]'s pussy while the harness holds them tight!"), ignored_mobs = bellyride_hidden_from(user))
		for(var/i = 1; i <= user.sexcon.get_load_bursts(); i++)
			user.sexcon.cum_into(splashed_user = target, orifice = SEX_PART_CUNT, skip_knot_try = TRUE, consume_charge = i == 1 ? TRUE : FALSE)
			user.try_impregnate(target)
			sleep(10)
		user.virginity = FALSE
		target.virginity = FALSE

	user.sexcon.perform_sex_action(target, 1.5, 2, FALSE)
	target.sexcon.handle_passive_ejaculation()
