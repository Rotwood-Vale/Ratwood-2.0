/datum/ratworld_encounter/frozen_nexus/proc/mechanic_player(mob/living/M)
	return !!M.client

/datum/ratworld_encounter/frozen_nexus/proc/valid_mechanic_target(mob/living/M)
	return active && state == "combat" && !QDELETED(M) && M.stat == CONSCIOUS && M.ratworld_encounter == src && (M in members) && isturf(M.loc) && contains(get_turf(M)) && M != avatar && !(M in wave) && mechanic_player(M)

/datum/ratworld_encounter/frozen_nexus/proc/player_candidates()
	var/list/result = list()
	for(var/mob/living/M as anything in members)
		if(valid_mechanic_target(M) && (M.mobility_flags & MOBILITY_MOVE) && !HAS_TRAIT(M, TRAIT_MOVEMENT_BLOCKED) && !length(mechanic_claims[M]))
			result += M
	return result


/datum/ratworld_encounter/frozen_nexus/proc/shuffled_players()
	var/list/bag = player_candidates()
	var/list/result = list()
	while(bag.len)
		var/index = 1 + FLOOR(random_unit() * bag.len, 1)
		result += bag[index]
		bag.Cut(index, index + 1)
	return result

/datum/ratworld_encounter/frozen_nexus/proc/mechanic_disk(turf/center, radius)
	var/list/offsets = list()
	for(var/dx = -radius; dx <= radius; dx++)
		for(var/dy = -radius; dy <= radius; dy++)
			if(dx * dx + dy * dy <= radius * radius)
				offsets += list(list(dx, dy))
	var/list/resolved = telegraph_resolve_turfs(center, NORTH, offsets, TRUE)
	for(var/turf/T as anything in resolved.Copy())
		if(!contains(T))
			resolved -= T
	return resolved



/datum/ratworld_encounter/frozen_nexus/proc/mechanic_damage(list/tiles, amount, datum/frozen_nexus_mechanic/source, mob/living/immune, list/only)
	if(amount <= 0)
		return
	var/obj/projectile/ratworld/frozen/P = new(get_turf(avatar))
	P.invisibility = INVISIBILITY_ABSTRACT
	P.encounter = src
	P.firer = avatar
	P.damage = amount
	P.hit_interval = 0
	P.cooldown_group = "mechanic_[REF(source)]"
	for(var/mob/living/M as anything in members.Copy())
		if(M != immune && !QDELETED(M) && (!only || (M in only)) && (get_turf(M) in tiles))
			P.try_hit(M)
	qdel(P)

/datum/frozen_nexus_cast/proc/start_player_mechanic()
	var/datum/frozen_nexus_config/S = encounter.settings
	var/list/players = encounter.shuffled_players()
	if(!players.len)
		return encounter.reject("[definition.id]: no connected, conscious, unassigned adventurers inside the arena")
	switch(definition.id)
		if("frost_lightning")
			var/count = S.lightning_phase_strikes[encounter.phase]
			if(count < 1 || count > 16 || count != round(count) || S.lightning_travel < 1 || S.lightning_warning < 10 || S.lightning_shard_lifetime < 1 || S.lightning_shard_speed <= 0 || S.lightning_shard_speed > 640 || S.lightning_strike_scale <= 0 || S.lightning_strike_scale > 1 || S.lightning_strike_duration < 13)
				return encounter.reject("Frost Lightning: count 1..16, positive travel/lifetime/speed (<=640), warning >=10ds, visual scale (0,1] and visual duration >=13ds required")
			retain_projectiles = TRUE
			for(var/i in 1 to count)
				var/datum/frozen_nexus_mechanic/lightning/M = new(src)
				M.begin(players[1 + ((i - 1) % players.len)])
				if(!M.landing)
					return encounter.reject("Frost Lightning cannot fit [count] distinct safe strike tiles near the selected adventurers")
			queue(S.lightning_travel + S.lightning_warning + max(S.lightning_shard_lifetime, S.lightning_strike_duration) + 4, CALLBACK(src, PROC_REF(finish)))
		if("ice_tomb")


			if(players.len < 2 || S.tomb_duration < 1 || S.tomb_warning < 1 || S.tomb_hits < 1 || S.tomb_fraction <= 0 || S.tomb_max_targets < 1)
				return encounter.reject("Ice Tomb needs at least two unassigned adventurers and positive timing/hit/scaling settings")
			var/count = min(FLOOR(players.len / 2, 1), max(1, FLOOR(players.len * S.tomb_fraction, 1)), round(S.tomb_max_targets))
			for(var/i in 1 to count)
				var/datum/frozen_nexus_mechanic/tomb/M = new(src)
				M.begin(players[i])
		if("living_bomb")
			if(S.bomb_countdown < 10 || S.bomb_radius < 1 || S.bomb_radius > 5 || S.bomb_radius != round(S.bomb_radius))
				return encounter.reject("Living Bomb needs countdown >=10ds and integer radius 1..5 tiles")
			var/count = min(players.len, S.bomb_phase_targets[encounter.phase])
			if(count < 1)
				return encounter.reject("Living Bomb has no targets configured for phase [encounter.phase]")
			for(var/i in 1 to count)
				var/datum/frozen_nexus_mechanic/bomb/M = new(src)
				M.begin(players[i])
		if("frozen_bonds")
			if(players.len < 2 || S.bond_countdown < 10 || S.bond_distance < 0)
				return encounter.reject("Frozen Bonds needs two free adventurers, countdown >=10ds and nonnegative breaking distance")
			var/count = min(FLOOR(players.len / 2, 1), S.bond_phase_pairs[encounter.phase])
			if(count < 1)
				return encounter.reject("Frozen Bonds has no pairs configured for phase [encounter.phase]")
			for(var/i in 1 to count)


				var/mob/living/A
				var/mob/living/B
				var/best_distance = S.bond_distance
				for(var/a in 1 to players.len)
					for(var/b = a + 1; b <= players.len; b++)
						var/mob/living/first = players[a]
						var/mob/living/second = players[b]
						var/distance = get_dist(first, second)
						if(distance > best_distance && !telegraph_path_blocked(get_turf(first), get_turf(second)))
							A = first
							B = second
							best_distance = distance
				if(!A)
					break
				players -= A
				players -= B
				var/datum/frozen_nexus_mechanic/bond/M = new(src)
				M.begin(A, B)
			if(!units.len)
				return encounter.reject("Frozen Bonds found no separated pair with a clear rescue route")
	return TRUE


/datum/frozen_nexus_mechanic
	var/datum/frozen_nexus_cast/cast
	var/datum/ratworld_encounter/frozen_nexus/encounter
	var/list/targets = list()
	var/claim
	var/deadline
	var/started
	var/state = "warning"
	var/list/markers = list()
	var/list/tiles = list()
	var/obj/effect/nexus_indicator/indicator
	var/last_countdown = -1
	var/finishing = FALSE

/datum/frozen_nexus_mechanic/New(datum/frozen_nexus_cast/C)
	cast = C
	encounter = C.encounter
	started = encounter.clock
	cast.units += src
	encounter.mechanics += src
	..()

/datum/frozen_nexus_mechanic/proc/bind(mob/living/M)
	targets += M
	RegisterSignal(M, list(COMSIG_LIVING_DEATH, COMSIG_PARENT_QDELETING, COMSIG_MOB_LOGOUT), PROC_REF(target_lost))
	if(claim)
		var/list/claims = encounter.mechanic_claims[M]
		if(!claims)
			claims = list()
			encounter.mechanic_claims[M] = claims
		claims[claim] = src

/datum/frozen_nexus_mechanic/proc/unbind(mob/living/M)
	UnregisterSignal(M, list(COMSIG_LIVING_DEATH, COMSIG_PARENT_QDELETING, COMSIG_MOB_LOGOUT))
	var/list/claims = encounter.mechanic_claims[M]
	if(claim && claims && claims[claim] == src)
		claims -= claim
		if(!claims.len)
			encounter.mechanic_claims -= M
	targets -= M

/datum/frozen_nexus_mechanic/proc/target_lost()
	SIGNAL_HANDLER
	finish()

/datum/frozen_nexus_mechanic/proc/valid()
	if(!cast?.valid())
		return FALSE
	for(var/mob/living/M as anything in targets)
		if(!encounter.valid_mechanic_target(M))
			return FALSE
	return TRUE

/datum/frozen_nexus_mechanic/proc/tick()
	if(!valid())
		finish()

/datum/frozen_nexus_mechanic/proc/countdown()
	var/value = max(0, CEILING((deadline - encounter.clock) / 10, 1))
	if(indicator && value != last_countdown)
		last_countdown = value
		indicator.maptext = "<span style='color:white;font-size:12px'>[value]</span>"

/datum/frozen_nexus_mechanic/proc/finish()
	if(finishing || QDELETED(src))
		return
	finishing = TRUE
	var/datum/frozen_nexus_cast/C = cast
	qdel(src)
	if(!QDELETED(C) && !C.cancelled && !C.units.len && !C.retain_projectiles)
		C.finish()

/datum/frozen_nexus_mechanic/Destroy()
	for(var/mob/living/M as anything in targets.Copy())
		unbind(M)
	telegraph_clear(markers)
	QDEL_NULL(indicator)
	cast.units -= src
	cast.landings -= src
	encounter.mechanics -= src
	cast = null
	encounter = null
	return ..()

/obj/effect/nexus_indicator
	name = "gathering frost"
	icon = 'modular/ratworld/sprites/frozen_nexus_bullets.dmi'
	icon_state = "frost_star"
	density = FALSE
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	layer = ABOVE_MOB_LAYER
	plane = GAME_PLANE_FOV_HIDDEN
	maptext_x = 10
	maptext_y = 20



/obj/effect/nexus_indicator/strike
	name = "frost lightning strike"
	icon = 'modular/ratworld/sprites/frost_attack.dmi'
	icon_state = "frost_attack"

/obj/effect/nexus_indicator/strike/proc/set_strike_scale(scale)
	transform = matrix(scale, 0, 0, 0, scale, 0)
	pixel_x = (world.icon_size - 96) / 2
	pixel_y = round(-(176 - world.icon_size) / 2 * (1 - scale), 1)

/obj/effect/temp_visual/telegraph/frozen_nexus/bomb
	name = "living bomb blast radius"
	desc = "Leave this marked adventurer's blast radius before the countdown ends!"
	color = "#ff8866"

/obj/effect/temp_visual/telegraph/frozen_nexus/lightning
	name = "locked frost lightning"
	desc = "Lightning has locked onto this ground. Move clear before it strikes!"

/datum/frozen_nexus_mechanic/lightning
	var/turf/landing
	var/turf/last_target_turf
	var/start_x
	var/start_y
	var/dx
	var/dy
	var/curve_x
	var/curve_y
	var/warning_duration
	var/travel_duration
	var/impact_damage
	var/shard_damage
	var/shard_speed
	var/shard_lifetime
	var/strike_scale
	var/strike_duration

/datum/frozen_nexus_mechanic/lightning/proc/begin(mob/living/M)
	bind(M)
	state = "travel"
	var/datum/frozen_nexus_config/S = encounter.settings
	travel_duration = S.lightning_travel
	warning_duration = S.lightning_warning
	impact_damage = S.lightning_damage
	shard_damage = S.lightning_shard_damage
	shard_speed = S.lightning_shard_speed
	shard_lifetime = S.lightning_shard_lifetime
	strike_scale = S.lightning_strike_scale
	strike_duration = S.lightning_strike_duration
	deadline = started + travel_duration
	var/turf/C = get_turf(encounter.avatar)
	start_x = (C.x - 0.5) * 32
	start_y = (C.y - 0.5) * 32
	indicator = new(C)
	indicator.name = "traveling frost lightning"
	update_landing()

/datum/frozen_nexus_mechanic/lightning/proc/update_landing()
	var/mob/living/M = targets[1]
	var/turf/center = get_turf(M)
	last_target_turf = center
	landing = null
	for(var/radius in 0 to 3)
		for(var/dx = -radius; dx <= radius; dx++)
			for(var/dy = -radius; dy <= radius; dy++)
				if(max(abs(dx), abs(dy)) != radius)
					continue
				var/turf/T = locate(center.x + dx, center.y + dy, center.z)
				if(!encounter.clear_terrain(T))
					continue
				var/used = FALSE
				for(var/datum/frozen_nexus_mechanic/other as anything in cast.landings)
					if(other != src && cast.landings[other] == T)
						used = TRUE
						break
				if(used)
					continue
				landing = T
				break
			if(landing)
				break
		if(landing)
			break
	cast.landings[src] = landing
	if(landing)
		src.dx = (landing.x - 0.5) * 32 - start_x
		src.dy = (landing.y - 0.5) * 32 - start_y
		var/length = max(1, sqrt(src.dx * src.dx + src.dy * src.dy))
		curve_x = -src.dy / length * 32
		curve_y = src.dx / length * 32

/datum/frozen_nexus_mechanic/lightning/tick()
	if(!valid())
		finish()
		return
	if(state == "travel")
		if(get_turf(targets[1]) != last_target_turf)
			update_landing()
		if(!landing || !encounter.clear_terrain(landing))
			finish()
			return
		var/progress = clamp((encounter.clock - started) / travel_duration, 0, 1)
		var/px = start_x + dx * progress + sin(progress * 180) * curve_x
		var/py = start_y + dy * progress + sin(progress * 180) * curve_y
		var/turf/T = locate(FLOOR(px / 32, 1) + 1, FLOOR(py / 32, 1) + 1, landing.z)
		if(encounter.contains(T))
			if(indicator.loc != T)
				indicator.forceMove(T)
			indicator.pixel_x = px - (T.x - 0.5) * 32
			indicator.pixel_y = py - (T.y - 0.5) * 32
		if(encounter.clock >= deadline)

			unbind(targets[1])
			QDEL_NULL(indicator)
			state = "locked"
			deadline = encounter.clock + warning_duration
			tiles = list(landing)
			telegraph_apply(markers, tiles, /obj/effect/temp_visual/telegraph/frozen_nexus/lightning)


			var/warning_scale = max(1, 96 * strike_scale / world.icon_size)
			for(var/obj/effect/marker as anything in markers)
				marker.transform = matrix(warning_scale, 0, 0, 0, warning_scale, 0)
		return
	if(encounter.clock < deadline)
		return
	if(state == "locked")
		if(!encounter.clear_terrain(landing))
			finish()
			return
		telegraph_clear(markers)
		encounter.mechanic_damage(tiles, impact_damage, src)

		if(QDELETED(src) || !cast?.valid())
			return
		for(var/angle in list(0, 90, 180, 270))
			var/obj/projectile/ratworld/frozen/P = new(landing)
			P.setup(encounter, angle, shard_speed)
			if(QDELETED(P))
				continue
			P.firer = encounter.avatar
			P.damage = shard_damage
			P.visual_only = shard_damage <= 0
			P.hit_interval = encounter.settings.damage_cooldown
			P.lifetime = shard_lifetime
			P.max_distance = 320
			P.attack_owner = cast
		var/obj/effect/nexus_indicator/strike/strike = new(landing)
		strike.set_strike_scale(strike_scale)
		flick("frost_attack", strike)
		indicator = strike
		state = "impact"
		deadline = encounter.clock + strike_duration
	else
		finish()

/datum/frozen_nexus_mechanic/bomb
	claim = "bomb"
	var/radius
	var/damage
	var/turf/last_turf

/datum/frozen_nexus_mechanic/bomb/proc/begin(mob/living/M)
	bind(M)
	radius = encounter.settings.bomb_radius
	damage = encounter.settings.bomb_damage
	deadline = started + encounter.settings.bomb_countdown
	indicator = new(get_turf(M))
	indicator.name = "living bomb"
	indicator.color = "#ff9966"
	indicator.pixel_y = 20
	to_chat(M, span_userdanger("Living Bomb! Move away from other adventurers before your countdown ends!"))
	update_position()

/datum/frozen_nexus_mechanic/bomb/proc/update_position()
	var/turf/T = get_turf(targets[1])
	if(T != last_turf)
		last_turf = T
		indicator.forceMove(T)
		tiles = encounter.mechanic_disk(T, radius)
		telegraph_apply(markers, tiles, /obj/effect/temp_visual/telegraph/frozen_nexus/bomb)
	countdown()

/datum/frozen_nexus_mechanic/bomb/tick()
	if(!valid())
		finish()
		return
	update_position()
	if(encounter.clock >= deadline)
		tiles = encounter.mechanic_disk(get_turf(targets[1]), radius)
		encounter.mechanic_damage(tiles, damage, src, targets[1])
		finish()

/datum/frozen_nexus_mechanic/bond
	claim = "bond"
	var/distance
	var/damage
	var/datum/beam/beam

/datum/frozen_nexus_mechanic/bond/proc/begin(mob/living/A, mob/living/B)
	bind(A)
	bind(B)
	distance = encounter.settings.bond_distance
	damage = encounter.settings.bond_damage
	deadline = started + encounter.settings.bond_countdown


	beam = new(A, B, time = INFINITY, max_distance = INFINITY, beam_color = "#66ddff", emissive = FALSE)
	beam.Start()
	indicator = new(get_turf(A))
	indicator.name = "frozen bond countdown"
	indicator.pixel_y = 20
	to_chat(A, span_userdanger("Frozen Bonds! Move next to [B] before the countdown ends!"))
	to_chat(B, span_userdanger("Frozen Bonds! Move next to [A] before the countdown ends!"))

/datum/frozen_nexus_mechanic/bond/tick()
	if(!valid())
		finish()
		return
	var/mob/living/A = targets[1]
	var/mob/living/B = targets[2]
	if(telegraph_path_blocked(get_turf(A), get_turf(B)))
		finish()
		return
	if(indicator.loc != get_turf(A))
		indicator.forceMove(get_turf(A))
	countdown()
	if(get_dist(A, B) <= distance)
		finish()
	else if(encounter.clock >= deadline)
		encounter.mechanic_damage(list(get_turf(A), get_turf(B)), damage, src, null, list(A, B))
		finish()

/datum/frozen_nexus_mechanic/bond/Destroy()
	QDEL_NULL(beam)
	return ..()

/datum/frozen_nexus_mechanic/tomb
	claim = "tomb"
	var/obj/structure/nexus_ice_tomb/tomb
	var/remaining_hits
	var/duration
	var/list/rescue_ready = list()

/datum/frozen_nexus_mechanic/tomb/proc/begin(mob/living/M)
	bind(M)
	remaining_hits = round(encounter.settings.tomb_hits)
	duration = encounter.settings.tomb_duration
	deadline = started + encounter.settings.tomb_warning
	indicator = new(get_turf(M))
	indicator.name = "forming ice tomb"
	to_chat(M, span_userdanger("Ice is forming around you! Allies must strike your tomb [remaining_hits] times to free you!"))

/datum/frozen_nexus_mechanic/tomb/tick()
	if(!valid())
		finish()
		return
	var/mob/living/M = targets[1]
	if(state == "warning")
		if(indicator.loc != get_turf(M))
			indicator.forceMove(get_turf(M))
		if(encounter.clock < deadline)
			return
		QDEL_NULL(indicator)
		tomb = new(get_turf(M))
		tomb.owner = src
		ADD_TRAIT(M, TRAIT_MOVEMENT_BLOCKED, REF(src))
		RegisterSignal(M, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(block_move))
		state = "imprisoned"
		deadline = encounter.clock + duration
		to_chat(M, span_userdanger("You are imprisoned! Your allies must break the ice!"))
	else if(encounter.clock >= deadline || get_turf(M) != get_turf(tomb))
		finish()

/datum/frozen_nexus_mechanic/tomb/proc/block_move()
	SIGNAL_HANDLER
	return COMPONENT_MOVABLE_BLOCK_PRE_MOVE

/datum/frozen_nexus_mechanic/tomb/proc/rescue_hit(mob/living/rescuer, ranged = FALSE)
	if(state != "imprisoned" || !valid() || rescuer == targets[1] || !encounter.valid_mechanic_target(rescuer) || length(encounter.mechanic_claims[rescuer]) || (!ranged && get_dist(rescuer, tomb) > 1) || rescue_ready[rescuer] > encounter.clock)
		return FALSE
	rescue_ready[rescuer] = encounter.clock + 4
	remaining_hits--
	tomb.visible_message(span_notice("[rescuer] cracks the ice! [remaining_hits] strikes remain."))
	if(remaining_hits <= 0)
		finish()
	return TRUE

/datum/frozen_nexus_mechanic/tomb/Destroy()
	for(var/mob/living/M as anything in targets)
		REMOVE_TRAIT(M, TRAIT_MOVEMENT_BLOCKED, REF(src))
		UnregisterSignal(M, COMSIG_MOVABLE_PRE_MOVE)
	if(tomb)
		tomb.owner = null
		QDEL_NULL(tomb)
	return ..()

/obj/structure/nexus_ice_tomb
	name = "ice tomb"
	desc = "An adventurer is trapped inside. Two successful allied attacks will shatter it."
	icon = 'icons/effects/ice_wall.dmi'
	icon_state = "ice_cube"
	color = "#99ddff"
	alpha = 210
	density = TRUE
	layer = ABOVE_MOB_LAYER
	plane = GAME_PLANE_FOV_HIDDEN
	resistance_flags = INDESTRUCTIBLE
	var/datum/frozen_nexus_mechanic/tomb/owner

/obj/structure/nexus_ice_tomb/attacked_by(obj/item/I, mob/living/user)
	if(!I || !user?.used_intent || user.used_intent.no_attack || get_complex_damage(I, user) <= 0)
		return FALSE
	user.changeNext_move(CLICK_CD_INTENTCAP)
	return owner?.rescue_hit(user)

/obj/structure/nexus_ice_tomb/attack_hand(mob/living/user)
	if(!user?.used_intent || user.used_intent.no_attack)
		return FALSE
	user.changeNext_move(CLICK_CD_INTENTCAP)
	return owner?.rescue_hit(user)

/obj/structure/nexus_ice_tomb/attack_animal(mob/living/simple_animal/user)
	if(user.melee_damage_upper > 0)
		return owner?.rescue_hit(user)

/obj/structure/nexus_ice_tomb/bullet_act(obj/projectile/P)
	if(isliving(P.firer) && P.damage > 0 && !P.nodamage)
		var/harmless = FALSE
		if(istype(P, /obj/projectile/ratworld))
			var/obj/projectile/ratworld/R = P
			harmless = R.visual_only
		if(!harmless)
			owner?.rescue_hit(P.firer, TRUE)

	return BULLET_ACT_BLOCK

/obj/structure/nexus_ice_tomb/Destroy()
	var/datum/frozen_nexus_mechanic/tomb/M = owner
	owner = null
	if(!QDELETED(M))
		M.finish()
	return ..()
