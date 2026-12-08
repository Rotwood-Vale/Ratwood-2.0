/datum/action/cooldown/spell/groundshaker/fissure
	name = "Fissure"
	desc = "Split the ground in a line in front of you. After a moment the earth erupts, holding anyone on the line in place and leaving a ridge of rock that blocks the way for a few seconds. \
	The rocks echo your Aftershock if you cast near them."
	button_icon_state = "magicians_rock"
	sound = 'sound/magic/groundshaker/fissure.ogg'
	invocations = list("Findere terram!")
	click_to_activate = TRUE
	self_cast_possible = FALSE
	cast_range = SPELL_RANGE_GROUND
	primary_resource_cost = SPELLCOST_MAJOR_AOE
	cooldown_time = 30 SECONDS
	var/fissure_length = 7
	var/warning_time = 1 SECONDS
	var/fissure_damage = 25
	var/fissure_hold = 1.5 SECONDS

/datum/action/cooldown/spell/groundshaker/fissure/cast(atom/cast_on)
	. = ..()
	var/mob/living/carbon/human/caster = owner
	if(!istype(caster))
		return FALSE
	var/facing = telegraph_cardinal(get_dir(caster, cast_on) || caster.dir)
	caster.setDir(facing)

	var/list/line = list()
	var/turf/current = get_turf(caster)
	for(var/i in 1 to fissure_length)
		current = get_step(current, facing)
		if(!current || current.density)
			break
		line += current
		new /obj/effect/temp_visual/telegraph(current, warning_time)

	caster.visible_message(span_danger("[caster] drives a heel into the ground and it starts to split!"))
	aftershock(caster)
	addtimer(CALLBACK(src, PROC_REF(erupt), caster, line), warning_time)
	return TRUE

/datum/action/cooldown/spell/groundshaker/fissure/proc/erupt(mob/living/caster, list/line)
	if(!length(line))
		return
	playsound(line[1], 'sound/combat/ground_smash_start.ogg', 80, TRUE)
	var/list/shaken = list()
	for(var/turf/T in line)
		var/occupied = FALSE
		for(var/mob/living/victim in T)
			occupied = TRUE
			if(!groundshaker_can_quake(caster, victim))
				continue
			groundshaker_quake_damage(victim, fissure_damage)
			victim.Immobilize(fissure_hold)
		for(var/mob/living/nearby in view(2, T))
			shaken |= nearby
		// no rock on someone's head, they just stay held on the line
		if(occupied || T.density)
			continue
		var/blocked = FALSE
		for(var/obj/O in T)
			if(O.density)
				blocked = TRUE
				break
		if(!blocked)
			new /obj/structure/roguerock/fissure(T, caster)
	for(var/mob/living/nearby in shaken)
		shake_camera(nearby, 3, 2)
