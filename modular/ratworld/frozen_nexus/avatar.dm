/mob/living/simple_animal/hostile/ratworld_avatar
	name = "Avatar of Stillness"
	desc = "A motionless presence at the heart of the Frozen Nexus."
	icon = 'modular/ratworld/sprites/frozen_avatar_phases.dmi'
	icon_state = "phase1"
	icon_living = "phase1"
	icon_dead = "phase1"
	pixel_x = -16
	health = 20000
	maxHealth = 20000
	status_flags = 0
	move_resist = INFINITY
	wander = FALSE
	can_have_ai = FALSE
	melee_damage_lower = 0
	melee_damage_upper = 0
	obj_damage = 0
	environment_smash = ENVIRONMENT_SMASH_NONE
	faction = list("frozen_nexus")
	loot = list()
	flip_on_death = FALSE
	var/datum/ratworld_encounter/frozen_nexus/nexus

/mob/living/simple_animal/hostile/ratworld_avatar/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_STUNIMMUNE, "frozen_nexus")
	ADD_TRAIT(src, TRAIT_SLEEPIMMUNE, "frozen_nexus")
	ADD_TRAIT(src, TRAIT_PUSHIMMUNE, "frozen_nexus")

/mob/living/simple_animal/hostile/ratworld_avatar/Move()
	return FALSE

/mob/living/simple_animal/hostile/ratworld_avatar/CanAttack(atom/target)
	return FALSE

/mob/living/simple_animal/hostile/ratworld_avatar/forceMove(atom/destination)
	if(nexus && !QDELETED(src))
		return FALSE
	return ..()

/mob/living/simple_animal/hostile/ratworld_avatar/throw_at(atom/target, range, speed, mob/thrower, spin = TRUE, diagonals_first = FALSE, datum/callback/callback, force, extra = FALSE)
	return FALSE



/mob/living/simple_animal/hostile/ratworld_avatar/attacked_by(obj/item/I, mob/living/user)
	if(nexus?.shield_blocks_melee())
		return FALSE
	return ..()

/mob/living/simple_animal/hostile/ratworld_avatar/attack_hand(mob/living/carbon/human/M)
	if(nexus?.shield_blocks_melee())
		return FALSE
	return ..()

/mob/living/simple_animal/hostile/ratworld_avatar/attack_animal(mob/living/simple_animal/M)
	if(nexus?.shield_blocks_melee())
		return FALSE
	return ..()

/mob/living/simple_animal/hostile/ratworld_avatar/onbite(mob/living/carbon/human/user)
	if(nexus?.shield_blocks_melee())
		return FALSE
	return ..()



/mob/living/simple_animal/hostile/ratworld_avatar/adjustHealth(amount, updating_health = TRUE, forced = FALSE)
	if(!nexus || nexus.state != "combat" || nexus.invulnerable || amount <= 0)
		return 0
	var/floor_health = maxHealth * (4 - nexus.phase) / 4
	amount = min(amount, max(0, health - floor_health))
	. = ..(amount, updating_health, forced)
	if(!QDELETED(nexus) && nexus.phase < 4 && health <= floor_health)
		nexus.transition()

/mob/living/simple_animal/hostile/ratworld_avatar/death(gibbed)
	nexus?.complete()
	return ..()

/mob/living/simple_animal/hostile/ratworld_avatar/Destroy()
	var/datum/ratworld_encounter/frozen_nexus/E = nexus
	nexus = null
	if(E && !QDELETED(E) && E.avatar == src)
		E.avatar = null
		E.stop("Avatar removed")
	return ..()

/mob/living/simple_animal/hostile/ratworld_lizicle
	name = "Lizicle"
	desc = "A slow frostbound guardian sustaining the Avatar's shield."
	icon = 'modular/ratworld/sprites/lizicle.dmi'
	icon_state = "idle"
	icon_living = "idle"
	icon_dead = "idle"
	move_to_delay = 7
	faction = list("frozen_nexus")
	health = 150
	maxHealth = 150
	melee_damage_lower = 10
	melee_damage_upper = 10
	obj_damage = 0
	environment_smash = ENVIRONMENT_SMASH_NONE
	wander = FALSE
	del_on_death = TRUE
	loot = list()
	var/datum/ratworld_encounter/frozen_nexus/nexus
	var/last_walk_delay
	var/visual_scale = 1
	var/attack_reset_timer
	var/attack_animation_generation = 0



/mob/living/simple_animal/hostile/ratworld_lizicle/proc/apply_visual_scale(new_scale)
	if(new_scale <= 0)
		return FALSE
	visual_scale = new_scale
	transform = matrix(new_scale, 0, 0, 0, new_scale, 0)
	return TRUE


/mob/living/simple_animal/hostile/ratworld_lizicle/Goto(target, delay, minimum_distance)
	last_walk_delay = max(move_to_delay, delay)
	return ..(target, last_walk_delay, minimum_distance)

/mob/living/simple_animal/hostile/ratworld_lizicle/handle_automated_action()
	if(!attack_reset_timer)
		icon_state = nexus ? nexus.settings.add_state : "idle"
	return ..()

/mob/living/simple_animal/hostile/ratworld_lizicle/AttackingTarget()
	if(stat == DEAD || QDELETED(src))
		return FALSE
	stop_attack_animation()
	icon_state = nexus ? nexus.settings.add_state : "idle"
	icon_state = nexus ? nexus.settings.add_attack_state : "attack"
	flick(icon_state, src)
	. = ..()
	if(!QDELETED(src) && stat != DEAD)
		attack_reset_timer = addtimer(CALLBACK(src, PROC_REF(finish_attack_animation), attack_animation_generation), max(1, nexus ? nexus.settings.add_attack_duration : 3), TIMER_STOPPABLE)

/mob/living/simple_animal/hostile/ratworld_lizicle/proc/stop_attack_animation()
	attack_animation_generation++
	if(attack_reset_timer)
		deltimer(attack_reset_timer)
		attack_reset_timer = null

/mob/living/simple_animal/hostile/ratworld_lizicle/proc/finish_attack_animation(expected_generation)
	if(expected_generation != attack_animation_generation || stat == DEAD || QDELETED(src))
		return
	attack_reset_timer = null
	icon_state = nexus ? nexus.settings.add_state : "idle"

/mob/living/simple_animal/hostile/ratworld_lizicle/death(gibbed)
	stop_attack_animation()
	icon_state = nexus ? nexus.settings.add_state : "idle"
	return ..()

/mob/living/simple_animal/hostile/ratworld_lizicle/CanAttack(atom/target)
	if(!nexus?.active || !nexus.contains(get_turf(target)) || !isliving(target))
		return FALSE
	var/mob/living/L = target
	return L.ratworld_encounter == nexus && ..()

/mob/living/simple_animal/hostile/ratworld_lizicle/toggle_ai(togglestatus)
	if(QDELETED(src))
		return
	return ..()

/mob/living/simple_animal/hostile/ratworld_lizicle/Move(atom/newloc, direction)
	if(nexus && !nexus.contains(get_turf(newloc)))
		return FALSE
	return ..()

/mob/living/simple_animal/hostile/ratworld_lizicle/Destroy()
	stop_attack_animation()
	nexus = null
	return ..()
