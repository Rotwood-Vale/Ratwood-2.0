/datum/frost_challenger_profile
	var/name = "Regular"
	var/reaction_delay = 3
	var/observation_interval = 3
	var/decision_accuracy = 90
	var/spacing_accuracy = 90
	var/defensive_timing = 85
	var/special_recognition = 85
	var/armor_targeting = 85
	var/punish_aggression = 85
	var/privileged_information = FALSE
	var/initial_confidence = 50
	var/confidence_gain = 1
	var/confidence_loss = 1
	var/taunt_threshold = 75
	var/adaptation = 1
	var/bait_prediction_threshold = 0.7
	var/counter_avoidance = 45
	var/counter_memory = 450
	var/recovery_threshold = 0.5
	var/defense_lead = 1.5
	var/footwork_interval = 3
	var/fidget_chance = 12
	var/combat_taunt_cooldown = 3 SECONDS
	var/voluntary_taunt_cooldown = 12 SECONDS
	var/mockery_cooldown = 20 SECONDS
	var/weapon_recovery_delay = 3
	var/heal_reuse = 45 SECONDS
	var/group_accuracy = 90
	var/group_risk_weight = 1
	var/target_commit_time = 3 SECONDS
	var/offensive_commitment = 4 SECONDS
	var/offensive_starvation = 3 SECONDS
	var/sustain_escape_limit = 3 SECONDS
	var/heal_health_threshold = 0.75
	var/repair_reuse = 60 SECONDS
	var/repair_integrity_threshold = 0.6
	var/repair_inactivity = 8 SECONDS
	var/potion_health_threshold = 0.5

/datum/frost_challenger_profile/noob
	name = "Noob"
	group_accuracy = 45
	group_risk_weight = 0.3
	target_commit_time = 1.5 SECONDS
	reaction_delay = 8
	observation_interval = 5
	decision_accuracy = 55
	spacing_accuracy = 50
	defensive_timing = 35
	special_recognition = 30
	armor_targeting = 25
	punish_aggression = 40
	initial_confidence = 65
	confidence_gain = 2
	confidence_loss = 1.8
	taunt_threshold = 65
	adaptation = 0.25
	bait_prediction_threshold = 0
	counter_avoidance = 12
	counter_memory = 120
	recovery_threshold = 0.8
	defense_lead = 3
	footwork_interval = 5
	fidget_chance = 25
	weapon_recovery_delay = 8

/datum/frost_challenger_profile/cheater
	name = "Cheater"
	group_accuracy = 100
	group_risk_weight = 1.2
	target_commit_time = 2 SECONDS
	reaction_delay = 0
	observation_interval = 1
	decision_accuracy = 100
	spacing_accuracy = 100
	defensive_timing = 100
	special_recognition = 100
	armor_targeting = 100
	punish_aggression = 100
	privileged_information = TRUE
	initial_confidence = 90
	confidence_gain = 1
	confidence_loss = 0.2
	taunt_threshold = 90
	adaptation = 2
	bait_prediction_threshold = 1
	counter_avoidance = 100
	counter_memory = 600
	recovery_threshold = 0.5
	defense_lead = 0.5
	footwork_interval = 2
	fidget_chance = 8
	weapon_recovery_delay = 0


/datum/frost_challenger_observation
	var/distance = 0
	var/own_reach = 1
	var/opponent_reach = 1
	var/fatigue = 0
	var/opponent_fatigue
	var/opponent_intent
	var/opponent_zone
	var/opponent_recovery
	var/winding_up = FALSE
	var/guarding = FALSE
	var/exposed = FALSE
	var/exhausted = FALSE
	var/prone = FALSE
	var/off_balance = FALSE
	var/vulnerable = FALSE
	var/preferred_distance = 2
	var/special_threat = FALSE
	var/nearby_opponents = 0
	var/selected_zone = BODY_ZONE_CHEST
	var/list/armor_integrity = list()
