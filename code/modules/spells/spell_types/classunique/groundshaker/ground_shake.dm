/datum/action/cooldown/spell/groundshaker/ground_shake
	name = "Ground Shake"
	desc = "Slam the ground and send a shockwave through everyone around you. Every living thing it reaches sends an echo into everyone else caught in it, \
	so the more of them are packed together the harder it hits. People echo twice, beasts and the mindless once. One person alone barely feels it. \
	Everyone caught is stunned and thrown off balance, and if six or more people are caught they are all knocked to the ground."
	button_icon = 'icons/mob/actions/classuniquespells/spellblade.dmi'
	button_icon_state = "tremor"
	sound = 'sound/magic/groundshaker/ground_shake.ogg'
	invocations = list("Terra, tremisce!")
	click_to_activate = FALSE
	self_cast_possible = TRUE
	primary_resource_cost = SPELLCOST_MAJOR_AOE
	cooldown_time = 5 MINUTES
	var/slam_range = 4
	var/base_damage = 20
	var/echo_damage = 8
	var/stun_time = 3 SECONDS
	/// how many players have to be caught before everyone gets knocked down
	var/knockdown_threshold = 6

/datum/action/cooldown/spell/groundshaker/ground_shake/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/caster = owner
	if(!istype(caster))
		return FALSE

	// work out every echo before dealing any damage, so the order people are hit in doesn't matter
	var/list/victims = list()
	var/list/echoes = list()
	var/total_echoes = 0
	for(var/mob/living/L in view(slam_range, caster))
		// marked allies are spared, so they don't add echoes either
		if(L == caster || L.stat == DEAD || groundshaker_get_mark(caster, L))
			continue
		if(L.stat == CONSCIOUS)
			echoes[L] = L.client ? 2 : 1
			total_echoes += echoes[L]
		if(groundshaker_can_quake(caster, L))
			victims += L

	var/players_caught = 0
	for(var/mob/living/victim in victims)
		if(victim.client)
			players_caught++
	var/knockdown = players_caught >= knockdown_threshold

	for(var/mob/living/victim in victims)
		groundshaker_quake_damage(victim, base_damage)
		// every echo lands on its own random body part, so a big slam is spread over the whole body
		var/incoming = total_echoes - (echoes[victim] || 0)
		for(var/i in 1 to incoming)
			groundshaker_quake_damage(victim, echo_damage)
		victim.Stun(stun_time)
		victim.OffBalance(stun_time)
		if(knockdown)
			victim.Knockdown(stun_time)
		shake_camera(victim, 10, 3)

	groundshaker_shockwave(get_turf(caster), slam_range)

	for(var/mob/living/onlooker in view(7, caster))
		if(onlooker == caster || (onlooker in victims))
			continue
		shake_camera(onlooker, 5, 1)
	shake_camera(caster, 6, 2)

	caster.visible_message(span_userdanger("[caster] slams the ground and the earth roars back!"))
	if(knockdown)
		caster.visible_message(span_userdanger("The ground heaves and throws everyone off their feet!"))
	aftershock(caster)
	return TRUE
