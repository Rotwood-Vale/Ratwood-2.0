/client/proc/frozen_nexus_lab()
	set name = "Frozen Nexus Encounter Lab"
	set category = "Debug"
	if(!check_rights(R_DEBUG))
		return
	var/action = input(src, "Spawn uses your Ratworld Projectile Lab arena. Forced attacks run in isolated mode.", "Frozen Nexus") as null|anything in list("Spawn Avatar", "Register nearby participants", "Begin", "Diagonal Shotguns", "Circling Frost", "Spawn Adds", "Frost Lightning", "Ice Tomb", "Living Bomb", "Frozen Bonds", "Test phase", "Lizicle scale", "Next phase", "Automatic scheduling", "Invulnerability", "Shield melee immunity", "Reset", "Seed", "Inspect", "Destroy")
	if(!action || !check_rights(R_DEBUG))
		return
	if(action == "Spawn Avatar")
		if(QDELETED(ratworld_debug) || istype(ratworld_debug, /datum/ratworld_encounter/frozen_nexus))
			to_chat(src, "Create a Ratworld Projectile Lab arena first, or destroy the existing Nexus.")
			return
		var/datum/ratworld_encounter/old = ratworld_debug
		var/turf/origin = locate(round((old.bottom_left.x + old.top_right.x) / 2), round((old.bottom_left.y + old.top_right.y) / 2), old.bottom_left.z)
		var/datum/ratworld_encounter/frozen_nexus/E = new(old.bottom_left, old.top_right, old.seed, origin)
		if(!E.avatar)
			qdel(E)
			to_chat(src, "The Avatar needs an empty open arena center. Move off the center tile or ghost, then try again.")
			return
		for(var/mob/living/M as anything in old.members.Copy())
			E.register(M)
		qdel(old)
		ratworld_debug = E
		E.RegisterSignal(src, COMSIG_QDELETING, TYPE_PROC_REF(/datum/ratworld_encounter, debug_owner_deleted))
		return
	if(!istype(ratworld_debug, /datum/ratworld_encounter/frozen_nexus) || QDELETED(ratworld_debug))
		to_chat(src, "Spawn an Avatar first.")
		return
	var/datum/ratworld_encounter/frozen_nexus/E = ratworld_debug
	switch(action)
		if("Register nearby participants")
			E.register_lab_participants(mob)
			to_chat(src, "Registered [E.members.len] adventurers. Register living mounts explicitly with the encounter's register proc.")
		if("Begin")
			E.register_lab_participants(mob)
			E.begin()
		if("Diagonal Shotguns", "Circling Frost", "Spawn Adds", "Frost Lightning", "Ice Tomb", "Living Bomb", "Frozen Bonds")
			var/list/ids = list("Diagonal Shotguns" = "diagonal_shotguns", "Circling Frost" = "circling_frost", "Spawn Adds" = "spawn_adds", "Frost Lightning" = "frost_lightning", "Ice Tomb" = "ice_tomb", "Living Bomb" = "living_bomb", "Frozen Bonds" = "frozen_bonds")
			E.register_lab_participants(mob)
			if(!E.force_attack(ids[action], TRUE))
				to_chat(src, "Attack rejected: [E.last_rejection]")
			else if(action == "Circling Frost")
				to_chat(src, "Circling Frost: [E.last_frost_description]")
			if(E.isolated_test)
				to_chat(src, "Isolated preview: automatic attacks disabled, previous mechanics cleared, empty-arena wipe suspended. Toggle Automatic scheduling or Reset to leave preview mode.")
			if(!E.members.len)
				to_chat(src, "No living participants registered: this is a visual preview. Enter the arena in a living body and select Register nearby participants to test damage.")
		if("Shield melee immunity")
			E.settings.shield_melee_immune = !E.settings.shield_melee_immune
			to_chat(src, "Melee immunity while the summon wave survives: [E.settings.shield_melee_immune]. Ranged damage remains enabled.")
		if("Next phase")
			E.force_transition()
		if("Test phase")
			var/selected = input(src, "Isolated combat phase (Begin first). Clears current mechanics and disables automatic attacks.", "Frozen Nexus", E.phase) as null|anything in list(1, 2, 3, 4)
			if(selected && !QDELETED(E) && check_rights(R_DEBUG))
				if(!E.set_lab_phase(selected))
					to_chat(src, "Begin combat and wait for any active transition before selecting a test phase.")
		if("Lizicle scale")
			var/selected = input(src, "Raid Lizicle appearance scale", "Frozen Nexus", E.settings.add_visual_scale) as null|anything in list(1, 1.5, 2)
			if(selected && !QDELETED(E) && check_rights(R_DEBUG))
				E.settings.add_visual_scale = selected
				for(var/mob/living/simple_animal/hostile/ratworld_lizicle/M as anything in E.wave)
					M.apply_visual_scale(selected)
		if("Automatic scheduling")
			E.automatic = !E.automatic
			E.isolated_test = FALSE
			to_chat(src, "Automatic scheduling: [E.automatic].")
		if("Invulnerability")
			E.invulnerable = !E.invulnerable
			to_chat(src, "Manual invulnerability: [E.invulnerable]. Phase gates and Celestial always remain invulnerable.")
		if("Reset")
			E.reset()
		if("Seed")
			var/seed = input(src, "Seed (reset before reproducing an attack)", "Frozen Nexus", E.seed) as num|null
			if(!isnull(seed) && !QDELETED(E) && check_rights(R_DEBUG))
				E.reset(clamp(round(seed), 1, 65535))
		if("Inspect")
			to_chat(src, "Player mechanic states [E.mechanics.len], assigned adventurers [E.mechanic_claims.len], automatic player mechanics [E.settings.player_mechanics_automatic].")
			for(var/datum/frozen_nexus_mechanic/M as anything in E.mechanics)
				to_chat(src, "[M.type]: [M.state], targets [M.targets.len], countdown [max(0, M.deadline - E.clock)]ds.")
			if(isliving(mob))
				var/mob/living/body = mob
				to_chat(src, "Your body: registered=[body.ratworld_encounter == E], inside arena=[E.contains(get_turf(body))], stat=[body.stat], GODMODE=[!!(body.status_flags & GODMODE)]. Hits dispatched=[E.hits]; paused=[E.paused].")
			to_chat(src, "State [E.state], phase [E.phase], HP [E.avatar?.health]/[E.settings.boss_health], participants [E.members.len], seed [E.seed].")
			to_chat(src, "Shots [E.projectiles.len]/[E.projectile_limit], peak [E.peak_projectiles], emitted [E.emitted_projectiles], reserved [E.reserved] + [E.persistent_capacity()] persistent, casts [E.running.len], events [E.events.len], adds [E.wave.len], live shields [E.live_shield_count()]/[E.settings.shield_count], shield loss reasons [json_encode(E.shield_losses)], rejected attempts [E.budget_deferrals].")
			to_chat(src, "Automatic [E.automatic], isolated preview [E.isolated_test]. Frost damage BURN; shield radius [E.settings.shield_radius]px, [E.settings.shield_angular_speed] degrees/second.")
			to_chat(src, "Last rejection: [E.last_rejection || "none"]. Circling layout: [E.last_frost_description || "not resolved"]. Shield melee immunity: [E.settings.shield_melee_immune].")
			to_chat(src, "Subsystem average [SSratworld.cost] ms, [SSratworld.tick_usage]% tick. Encounter simulation [E.clock] ds; cumulative processing [E.cost]% tick.")
		if("Destroy")
			qdel(E)
			ratworld_debug = null



/datum/ratworld_encounter/frozen_nexus/proc/register_lab_participants(mob/tester)
	for(var/turf/T in block(bottom_left, top_right))
		for(var/mob/living/M in T)
			if((M == tester || M.client) && M.stat != DEAD && M.ratworld_encounter != src)
				register(M)

/datum/ratworld_encounter/frozen_nexus/proc/set_lab_phase(selected)
	if(state != "combat" || selected < 1 || selected > 4 || selected != round(selected))
		return FALSE
	clear()
	automatic = FALSE
	isolated_test = TRUE
	phase = selected
	category_ready.Cut()
	avatar.bruteloss = avatar.maxHealth * (phase - 1) / 4
	avatar.health = avatar.maxHealth - avatar.bruteloss
	update_appearance()
	return TRUE
