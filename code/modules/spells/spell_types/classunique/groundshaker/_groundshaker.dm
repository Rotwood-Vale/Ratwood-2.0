// Groundshaker wretch kit. Weak alone, made to break up big groups.
// Every Groundshaker spell triggers Aftershock when it goes off (see aftershock below).

/datum/action/cooldown/spell/groundshaker
	abstract_type = /datum/action/cooldown/spell/groundshaker
	button_icon = 'icons/mob/actions/mage_geomancy.dmi'
	spell_color = GLOW_COLOR_EARTHEN
	glow_intensity = GLOW_INTENSITY_MEDIUM
	associated_skill = /datum/skill/magic/arcane
	primary_resource_type = SPELL_COST_STAMINA
	invocation_type = INVOCATION_SHOUT
	charge_required = FALSE
	weapon_cast_penalized = FALSE
	spell_impact_intensity = SPELL_IMPACT_NONE
	spell_requirements = SPELL_REQUIRES_NO_ANTIMAGIC | SPELL_REQUIRES_HUMAN | SPELL_REQUIRES_SAME_Z
	var/aftershock_range = 2
	var/aftershock_damage = 15
	var/aftershock_hold = 1 SECONDS

/// Aftershock, the passive. Hits everyone close to the caster and makes their own fissure rocks nearby echo it.
/datum/action/cooldown/spell/groundshaker/proc/aftershock(mob/living/caster)
	var/turf/center = get_turf(caster)
	if(!center || !HAS_TRAIT(caster, TRAIT_AFTERSHOCK))
		return
	playsound(center, pick('sound/combat/ground_smash1.ogg', 'sound/combat/ground_smash2.ogg', 'sound/combat/ground_smash3.ogg'), 60, TRUE)
	shake_camera(caster, 2, 1)
	groundshaker_shockwave(center, aftershock_range)
	for(var/mob/living/victim in view(aftershock_range, center))
		if(!groundshaker_can_quake(caster, victim))
			continue
		groundshaker_quake_damage(victim, aftershock_damage)
		victim.Immobilize(aftershock_hold)
		shake_camera(victim, 2, 1)
	// touching any rock of a fissure makes the whole line echo
	var/list/lines = list()
	for(var/obj/structure/roguerock/fissure/rock in range(aftershock_range, center))
		if(rock.caster_ref?.resolve() != caster)
			continue
		var/list/line = rock.line_rocks || list(rock)
		if(!(line in lines))
			lines += list(line)
	// each person only takes one rock echo per cast, no matter how many rocks are next to them
	var/list/echoed = list()
	for(var/list/line in lines)
		for(var/obj/structure/roguerock/fissure/rock as anything in line)
			if(QDELETED(rock))
				continue
			rock.echo(caster, echoed, get_dist(center, rock))

/// Shared target check. Never the caster, never the dead, never their marked allies, and antimagic shrugs it off.
/proc/groundshaker_can_quake(mob/living/caster, mob/living/victim)
	if(QDELETED(victim) || victim == caster || victim.stat == DEAD)
		return FALSE
	if(groundshaker_get_mark(caster, victim))
		return FALSE
	if(victim.anti_magic_check())
		return FALSE
	return TRUE

/// Visible ring of blasts rolling out from the center, one tile further out each tick.
/proc/groundshaker_shockwave(turf/center, radius)
	for(var/turf/T in view(radius, center))
		var/dist = get_dist(center, T)
		if(!dist)
			continue
		addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(groundshaker_wave_tile), T), dist - 1)

/proc/groundshaker_wave_tile(turf/T)
	new /obj/effect/temp_visual/kinetic_blast(T)

/// Brute damage to a random body part, with no armor check.
/proc/groundshaker_quake_damage(mob/living/victim, damage)
	var/zone = BODY_ZONE_CHEST
	if(iscarbon(victim))
		var/mob/living/carbon/carbon_victim = victim
		if(length(carbon_victim.bodyparts))
			var/obj/item/bodypart/part = pick(carbon_victim.bodyparts)
			zone = part.body_zone
	victim.apply_damage(damage, BRUTE, zone, 0)

// The rocks Fissure leaves behind. Blocks movement but can be climbed, same as the rocks out in the wilds.
/obj/structure/roguerock/fissure
	name = "upheaved rock"
	desc = "A slab of earth torn up from below. It won't stay long."
	max_integrity = 100
	static_debris = null
	var/datum/weakref/caster_ref
	var/lifetime = 8 SECONDS
	var/echo_damage = 10
	var/echo_hold = 1 SECONDS
	/// direction the fissure ran in
	var/line_dir
	/// every rock from the same cast, shared between them
	var/list/line_rocks

/obj/structure/roguerock/fissure/Initialize(mapload, mob/living/caster, facing, list/line)
	. = ..()
	if(caster)
		caster_ref = WEAKREF(caster)
	line_dir = facing
	if(line)
		line_rocks = line
		line_rocks += src
	QDEL_IN(src, lifetime)

/obj/structure/roguerock/fissure/Destroy()
	if(line_rocks)
		line_rocks -= src
		line_rocks = null
	return ..()

/// Called by Aftershock. Hits the rock's own tile and the tile on each side of the line.
/obj/structure/roguerock/fissure/proc/echo(mob/living/caster, list/already_echoed, wave_delay = 0)
	var/turf/T = get_turf(src)
	var/list/tiles = list(T)
	if(line_dir)
		tiles += get_step(T, turn(line_dir, 90))
		tiles += get_step(T, turn(line_dir, -90))
	playsound(src,pick('sound/combat/hits/onrock/onrock (1).ogg', 'sound/combat/hits/onrock/onrock (2).ogg', 'sound/combat/hits/onrock/onrock (3).ogg', 'sound/combat/hits/onrock/onrock (4).ogg'), 50, TRUE)
	for(var/turf/tile in tiles)
		if(tile.density)
			continue
		addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(groundshaker_wave_tile), tile), wave_delay)
		for(var/mob/living/victim in tile)
			if(victim in already_echoed)
				continue
			if(!groundshaker_can_quake(caster, victim))
				continue
			already_echoed += victim
			groundshaker_quake_damage(victim, echo_damage)
			victim.Immobilize(echo_hold)
