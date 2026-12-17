SUBSYSTEM_DEF(frostchallenger)
	name = "Frost Challenger"
	wait = 1
	ss_flags = SS_KEEP_TIMING|SS_NO_INIT
	priority = FIRE_PRIORITY_NPC_ACTIONS
	var/list/processing = list()
	var/list/currentrun = list()
	var/list/controllers = list()

/datum/controller/subsystem/frostchallenger/fire(resumed)
	if(!resumed)
		currentrun = processing.Copy()
	while(length(currentrun))
		var/datum/frost_challenger_ai/AI = currentrun[currentrun.len]
		currentrun.len--
		if(QDELETED(AI) || QDELETED(AI.owner))
			processing -= AI
		else
			process_challenger(AI)
		if(MC_TICK_CHECK)
			return

/datum/controller/subsystem/frostchallenger/proc/process_challenger(datum/frost_challenger_ai/AI)
	set waitfor = FALSE
	if(QDELETED(AI) || QDELETED(AI.owner) || !AI.configuration_ready || AI.paused)
		return
	AI.owner.flush_challenger_taunt()
	if(AI.busy)
		return
	AI.busy = TRUE
	AI.tick()
	if(!QDELETED(AI))
		AI.busy = FALSE
