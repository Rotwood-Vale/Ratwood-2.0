/datum/frozen_nexus_attack
	var/id
	var/category = "primary"
	var/min_phase = 1
	var/max_phase = 4
	var/list/incompatible = list()
	var/player_mechanic = FALSE

/datum/frozen_nexus_attack/shotgun
	id = "diagonal_shotguns"
	incompatible = list("circling_frost")

/datum/frozen_nexus_attack/frost
	id = "circling_frost"
	category = "special"
	incompatible = list("diagonal_shotguns")

/datum/frozen_nexus_attack/adds
	id = "spawn_adds"
	category = "secondary"

/datum/frozen_nexus_attack/lightning
	id = "frost_lightning"
	category = "player"
	player_mechanic = TRUE

/datum/frozen_nexus_attack/tomb
	id = "ice_tomb"
	category = "player"
	player_mechanic = TRUE
	incompatible = list("diagonal_shotguns", "circling_frost", "spawn_adds", "frost_lightning", "living_bomb", "frozen_bonds")

/datum/frozen_nexus_attack/bomb
	id = "living_bomb"
	category = "player"
	player_mechanic = TRUE

/datum/frozen_nexus_attack/bond
	id = "frozen_bonds"
	category = "player"
	player_mechanic = TRUE

/datum/frozen_nexus_attack/proc/slots(datum/ratworld_encounter/frozen_nexus/E)
	switch(id)
		if("diagonal_shotguns")
			return 72 * min(E.phase, 3)
		if("circling_frost")
			return E.settings.frost_count * E.settings.frost_phase_lines[E.phase]
		if("frost_lightning")
			return E.settings.lightning_phase_strikes[E.phase] * 4
	return 0

/datum/frozen_nexus_attack/proc/cooldown(datum/ratworld_encounter/frozen_nexus/E)
	switch(id)
		if("diagonal_shotguns")
			return E.settings.shotgun_cooldown
		if("circling_frost")
			return E.settings.frost_cooldown
		if("frost_lightning")
			return E.settings.lightning_cooldown
		if("ice_tomb")
			return E.settings.tomb_cooldown
		if("living_bomb")
			return E.settings.bomb_cooldown
		if("frozen_bonds")
			return E.settings.bond_cooldown
	return E.settings.add_cooldown

/datum/ratworld_encounter/frozen_nexus/proc/can_start(datum/frozen_nexus_attack/A)
	return !attack_rejection(A, A.id == "circling_frost" ? 0 : A.slots(src))

/datum/ratworld_encounter/frozen_nexus/proc/attack_rejection(datum/frozen_nexus_attack/A, slots)
	if(state != "combat" || !active || QDELETED(avatar))
		return "Encounter state is [state], active=[active]; a living Avatar in combat is required"
	if(phase < A.min_phase || phase > A.max_phase)
		return "[A.id] requires phases [A.min_phase]..[A.max_phase]; current phase [phase]"
	if(category_ready[A.category] > clock)
		return "[A.category] cooldown: [category_ready[A.category] - clock] simulation ds remaining"
	if(A.id == "spawn_adds" && wave.len)
		return "Previous summon wave still has [wave.len] members"
	if(A.id == "ice_tomb" && (wave.len || projectiles.len))
		return "Ice Tomb requires an arena without active hazards or Lizicles"
	for(var/datum/frozen_nexus_cast/C as anything in running)
		if(C.definition.category == A.category || (C.definition.id in A.incompatible) || (A.id in C.definition.incompatible))
			return "[A.id] ([A.category]) conflicts with active [C.definition.id] ([C.definition.category])"
	var/used = max(reserved, projectiles.len - shield.len)
	if(used + slots > projectile_limit - persistent_capacity())
		return "Capacity: [used] ordinary used/reserved + [slots] requested + [persistent_capacity()] persistent exceeds budget [projectile_limit]"
	return null

/datum/ratworld_encounter/frozen_nexus/proc/start_attack(id)
	last_rejection = null
	for(var/datum/frozen_nexus_attack/A as anything in attacks)
		if(A.id != id)
			continue
		var/reason = attack_rejection(A, A.id == "circling_frost" ? 0 : A.slots(src))
		if(reason)
			budget_deferrals++
			return reject(reason)
		var/datum/frozen_nexus_frost_plan/plan
		if(A.id == "circling_frost")
			plan = resolve_frost_plan()
			if(!plan)
				category_ready[A.category] = clock + max(1, settings.failure_retry)
				return FALSE
			reason = attack_rejection(A, plan.count * plan.line_count)
			if(reason)
				qdel(plan)
				category_ready[A.category] = clock + max(1, settings.failure_retry)
				return reject(reason)
		var/datum/frozen_nexus_cast/C = new(src, A, plan)
		if(!C.start())
			C.cancel()
			qdel(C)
			category_ready[A.category] = clock + max(1, settings.failure_retry)
			if(!last_rejection)
				reject("[id] failed during preparation; inspect its configuration and arena")
			return FALSE
		category_ready[A.category] = clock + A.cooldown(src)
		return TRUE
	return reject("Unknown attack [id]")

/datum/ratworld_encounter/frozen_nexus/proc/scheduler_tick()

	for(var/category in list("primary", "secondary", "special", "ultimate", "player"))
		var/list/eligible = list()
		for(var/datum/frozen_nexus_attack/A as anything in attacks)
			if(A.player_mechanic && !settings.player_mechanics_automatic)
				continue
			if(A.category == category && can_start(A))
				eligible += A
		if(eligible.len)
			var/datum/frozen_nexus_attack/chosen = eligible[1 + FLOOR(random_unit() * eligible.len, 1)]
			start_attack(chosen.id)


/datum/ratworld_encounter/frozen_nexus/proc/force_attack(id, isolated = FALSE)
	if(state != "combat")
		return reject("Cannot force [id] while encounter state is [state]; Begin first and wait for any transition/Celestial")
	for(var/datum/frozen_nexus_attack/A as anything in attacks)
		if(A.id != id)
			continue
		if(isolated)
			automatic = FALSE
			isolated_test = TRUE
			clear()
			category_ready.Cut()
		for(var/datum/frozen_nexus_cast/C as anything in running.Copy())
			if(C.definition.category == A.category || (C.definition.id in A.incompatible) || (A.id in C.definition.incompatible))
				C.cancel()
				qdel(C)
		if(id == "spawn_adds")
			clear_wave()
		category_ready[A.category] = clock
		return start_attack(id)
	return reject("Unknown attack [id]")

/datum/frozen_nexus_cast
	var/datum/ratworld_encounter/frozen_nexus/encounter
	var/datum/frozen_nexus_attack/definition
	var/generation
	var/cancelled = FALSE
	var/reservation = 0
	var/list/markers = list()
	var/list/directions = list()
	var/emitted = 0
	var/datum/ratworld_pattern/pattern
	var/datum/frozen_nexus_frost_plan/frost_plan
	var/list/warning_turfs = list()
	var/list/units = list()
	var/list/landings = list()
	var/retain_projectiles = FALSE

/datum/frozen_nexus_cast/New(datum/ratworld_encounter/frozen_nexus/E, datum/frozen_nexus_attack/A, datum/frozen_nexus_frost_plan/plan)
	encounter = E
	definition = A
	generation = E.generation
	frost_plan = plan
	reservation = plan ? plan.count * plan.line_count : A.slots(E)
	E.reserved += reservation
	E.running += src
	..()

/datum/frozen_nexus_cast/proc/valid()
	return !cancelled && !QDELETED(encounter) && encounter.active && encounter.state == "combat" && generation == encounter.generation

/datum/frozen_nexus_cast/proc/queue(delay, datum/callback/action)
	var/datum/ratworld_event/E = encounter.schedule(encounter.clock + max(0, delay), null, null, action)
	if(E)
		E.event_owner = src
	return E

/datum/frozen_nexus_cast/proc/start()
	switch(definition.id)
		if("diagonal_shotguns")
			return shotgun()
		if("circling_frost")
			return circling()
		if("spawn_adds")
			if(!encounter.spawn_wave())
				return FALSE
			queue(1, CALLBACK(src, PROC_REF(finish)))
			return TRUE
		if("frost_lightning", "ice_tomb", "living_bomb", "frozen_bonds")
			return start_player_mechanic()
	return FALSE

/datum/frozen_nexus_cast/proc/finish()
	cancel()
	qdel(src)

/datum/frozen_nexus_cast/proc/cancel()
	if(cancelled)
		return
	cancelled = TRUE
	while(units.len)
		qdel(units[units.len])
	landings.Cut()
	if(encounter && !QDELETED(encounter))
		encounter.reserved -= reservation
		encounter.running -= src
		for(var/datum/ratworld_event/E as anything in encounter.events.Copy())
			if(E.event_owner == src)
				encounter.events -= E
				qdel(E)
		for(var/obj/projectile/ratworld/frozen/P in encounter.projectiles.Copy())
			if(P.attack_owner == src)
				qdel(P)
	clear_markers()

/datum/frozen_nexus_cast/Destroy()
	cancel()
	QDEL_NULL(pattern)
	QDEL_NULL(frost_plan)
	encounter = null
	definition = null
	return ..()
