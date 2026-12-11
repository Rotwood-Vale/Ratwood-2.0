/datum/job/roguetown/ashen_host
	title = "Ashen Host"
	flag = ASHENHOST
	department_flag = WANDERERS
	faction = "Station"
	total_positions = 0
	spawn_positions = 0
	antag_job = TRUE
	allowed_races = RACES_ALL_KINDS
	tutorial = "You are a soldier of the Ashen Host, sworn to its Commander and the cause of the Host."
	outfit = null
	outfit_female = null
	display_order = JDO_WRETCH
	show_in_credits = FALSE
	min_pq = 5
	max_pq = null
	obsfuscated_job = TRUE
	class_categories = TRUE
	advclass_cat_rolls = list(CTAG_ASHEN = 20)
	PQ_boost_divider = 10
	round_contrib_points = 2
	announce_latejoin = FALSE
	wanderer_examine = TRUE
	advjob_examine = TRUE
	always_show_on_latechoices = FALSE
	job_reopens_slots_on_death = FALSE
	same_job_respawn_delay = 1 MINUTES
	job_traits = list(TRAIT_STEELHEARTED, TRAIT_OUTLAW, TRAIT_HERESIARCH, TRAIT_SELF_SUSTENANCE, TRAIT_ASHEN_HOST, TRAIT_CABAL)
	job_subclasses = list(
		/datum/advclass/ashen_host/hollow,
		/datum/advclass/ashen_host/hollow_ballistiares,
		/datum/advclass/ashen_host/hollow_sapper,
		/datum/advclass/ashen_host/legionary,
		/datum/advclass/ashen_host/speculator,
		/datum/advclass/ashen_host/haruspex,
		/datum/advclass/ashen_host/praetorian,
		/datum/advclass/ashen_host/cornicen,
		/datum/advclass/ashen_host/commander,
	)

/datum/round_modifier/ashen_host
	var/army_march_announced = FALSE
	var/arrival_announced = FALSE

/datum/job/roguetown/ashen_host/after_spawn(mob/living/L, mob/M, latejoin = TRUE)
	. = ..()
	if(!ishuman(L) || !L.mind)
		return
	for(var/datum/round_modifier/ashen_host/host_modifier in SSgamemode.active_modifiers)
		if(!host_modifier.army_march_announced)
			host_modifier.army_march_announced = TRUE
			priority_announce("An army is marching towards the Realm!", "A Distant March", 'sound/misc/evilevent.ogg')
		break
	var/mob/living/carbon/human/H = L
	H.set_patron(/datum/patron/inhumen/zizo)
	H.faction += "Ashen Host"
	RegisterSignal(H, COMSIG_PARENT_EXAMINE, PROC_REF(ashen_host_examine))
	H.apply_status_effect(/datum/status_effect/buff/ashen_host_omen_delay)
	H.apply_status_effect(/datum/status_effect/buff/ashen_host_reawakening)
	ADD_TRAIT(H, TRAIT_LICHLAIR, TRAIT_GENERIC)
	if(!H.mind.has_antag_datum(/datum/antagonist/ashen_host))
		H.mind.add_antag_datum(new /datum/antagonist/ashen_host())
	H.ambushable = FALSE

/datum/status_effect/buff/ashen_host_omen_delay
/atom/movable/screen/alert/status_effect/ashen_host_omen
	name = "Ashen Omen"
	desc = "A distant army's arrival is foretold."

/datum/status_effect/buff/ashen_host_omen_delay
	id = "ashen_host_omen_delay"
	alert_type = /atom/movable/screen/alert/status_effect/ashen_host_omen
	duration = 30 MINUTES

/datum/status_effect/buff/ashen_host_omen_delay/on_remove()
	. = ..()
	if(duration > world.time)
		return
	for(var/datum/round_modifier/ashen_host/host_modifier in SSgamemode.active_modifiers)
		if(host_modifier.arrival_announced)
			return
		host_modifier.arrival_announced = TRUE
		priority_announce("Lo, the scent of bones, rot and ashes rides on the wind... A most Grim Banner can be seen from across the land, bearing HER horrors.", "The Ashen Host Has Arrived", 'sound/villain/siegestart_zizo.ogg')
		SSParticleWeather.run_weather(/datum/particle_weather/blood_rain_gentle, TRUE)
		break

/atom/movable/screen/alert/status_effect/buff/ashen_host_reawakening
	name = "Manifesting Spite"
	desc = "As I am roused for battle, my form is little more than the firmaments of a wraith, barely clinging to mortality. Astrata has hollowed my bones, it will take time for the Pale Lady to fill me with her Profane Lux."
	icon_state = "buff"

/datum/status_effect/buff/ashen_host_reawakening
	id = "ashen_host_reawakening"
	alert_type = /atom/movable/screen/alert/status_effect/buff/ashen_host_reawakening
	duration = 30 MINUTES
	tick_interval = 6 MINUTES
	effectedstats = list(STATKEY_SPD = 5, STATKEY_STR = -6, STATKEY_CON = -6, STATKEY_WIL = -6, STATKEY_PER = -6)

/datum/status_effect/buff/ashen_host_reawakening/tick()
	. = ..()
	for(var/stat in effectedstats)
		var/current_adjustment = effectedstats[stat]
		if(current_adjustment > 0)
			owner.change_stat(stat, -1)
			effectedstats[stat]--
		else if(current_adjustment < 0)
			owner.change_stat(stat, 1)
			effectedstats[stat]++

/datum/job/roguetown/ashen_host/proc/ashen_host_examine(mob/living/carbon/human/target, mob/user, list/examine_list)
	SIGNAL_HANDLER
	if(!ishuman(user) || !("Ashen Host" in target.faction) || ("Ashen Host" in user.faction))
		return
	if(target.mind?.has_antag_datum(/datum/antagonist/ashen_host/leader))
		examine_list += span_userdanger("<i>The Archenemy's will, manifested.</i>")
	else
		examine_list += span_userdanger("<i>By Psydon, the Pale Lady's legionnaires!</i>")

/datum/antagonist/ashen_host
	name = "Ashen Host"
	roundend_category = "Ashen Host"
	antagpanel_category = "Ashen Host"
	job_rank = ROLE_ASHEN_HOST
	rogue_enabled = TRUE

/datum/antagonist/ashen_host/examine_friendorfoe(datum/antagonist/examined_datum, mob/examiner, mob/examined)
	if(!istype(examined_datum, /datum/antagonist/ashen_host))
		return
	if(istype(examined_datum, /datum/antagonist/ashen_host/leader))
		return span_notice("<i>The Legate of the Ashen Host.</i>")
	if(ishuman(examined))
		var/mob/living/carbon/human/host_soldier = examined
		if(host_soldier.advjob == "Ancient Champion")
			return span_notice("<i>A fellow Ashen Host soldier. An Ashen Praetorian, veteran of the Godslaying War!</i>")
		return span_notice("<i>A fellow Ashen Host soldier. They serve as an [host_soldier.advjob].</i>")

/datum/antagonist/ashen_host/on_gain()
	. = ..()
	if(owner)
		owner.special_role = name

/datum/antagonist/ashen_host/on_removal()
	var/datum/mind/old_owner = owner
	. = ..()
	if(old_owner && old_owner.special_role == name)
		old_owner.special_role = null

/datum/antagonist/ashen_host/leader
	name = "Ashen Host Commander"
	antagpanel_category = "Ashen Host"
