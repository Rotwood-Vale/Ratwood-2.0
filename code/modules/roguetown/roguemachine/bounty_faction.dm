/// BOUNTY_FACTION_* id to its /datum/bounty_faction, in Excidium tab order.
GLOBAL_LIST_INIT(bounty_factions, init_bounty_factions())

/proc/init_bounty_factions()
	. = list()
	for(var/faction_type in list(/datum/bounty_faction/crown, /datum/bounty_faction/church, /datum/bounty_faction/inquisition))
		var/datum/bounty_faction/faction = new faction_type
		.[faction.id] = faction

/// The faction with this BOUNTY_FACTION_* id, or null.
/proc/get_bounty_faction(id) as /datum/bounty_faction
	return id ? GLOB.bounty_factions[id] : null

/**
 * A power that posts bounties at the Excidium: who manages them, which roundstart employer is theirs,
 * how it's named, and where its key of absolution fees go.
 * Bounties, collars, keys and Castificos store the id; look the faction up with get_bounty_faction().
 */
/datum/bounty_faction
	/// BOUNTY_FACTION_*
	var/id
	/// Short name for the Excidium and announcements, e.g. "The Crown".
	var/name
	/// Jobs that always manage this faction's bounties.
	var/list/leader_jobs = list()
	/// Job that manages this faction's bounties while no leader is alive and played. Null for none.
	var/fallback_job
	/// The roundstart employer string that belongs to this faction.
	var/employer
	/// The issuing body, as written on wanted posters, collar markings and keys.
	var/issuer

/datum/bounty_faction/proc/get_issuer()
	return issuer

/// Whether a roundstart bounty with this employer is this faction's.
/datum/bounty_faction/proc/matches_employer(employer_name)
	return employer_name == employer

/// The fund that receives key of absolution fees. Null burns them.
/datum/bounty_faction/proc/get_fee_fund()
	return null

/// Whether this person may post and remove this faction's bounties.
/datum/bounty_faction/proc/is_manager(mob/living/carbon/human/user)
	if(user.job in leader_jobs)
		return TRUE
	return fallback_job && user.job == fallback_job && !has_present_leader()

/// Whether someone holding a leader job is alive and played right now.
/datum/bounty_faction/proc/has_present_leader()
	for(var/mob/living/carbon/human/leader as anything in GLOB.human_list)
		if(!(leader.job in leader_jobs))
			continue
		if(leader.stat == DEAD || !leader.client)
			continue
		return TRUE
	return FALSE

/datum/bounty_faction/crown
	id = BOUNTY_FACTION_CROWN
	name = "The Crown"
	leader_jobs = list("Marshal", "Hand", "Knight Captain", "Steward")

/// The realm's name is only known once the map is loaded, so the Crown builds its strings on demand.
/datum/bounty_faction/crown/get_issuer()
	return "the Justiciary of [SSmapping.map_adjustment?.realm_name]"

/datum/bounty_faction/crown/matches_employer(employer_name)
	return istext(employer_name) && findtext(employer_name, "The Justiciary of ") == 1

/datum/bounty_faction/crown/get_fee_fund()
	return SStreasury.discretionary_fund

/datum/bounty_faction/crown/is_manager(mob/living/carbon/human/user)
	if(user == SSticker.rulermob || user == SSticker.regentmob)
		return TRUE
	return ..()

/datum/bounty_faction/church
	id = BOUNTY_FACTION_CHURCH
	name = "The Church"
	leader_jobs = list("Bishop", "Martyr")
	fallback_job = "Templar"
	employer = "The Grenzelhoftian Holy See"
	issuer = "the Grenzelhoftian Holy See"

/datum/bounty_faction/church/get_fee_fund()
	return SStreasury.church_fund

/datum/bounty_faction/inquisition
	id = BOUNTY_FACTION_INQUISITION
	name = "The Inquisition"
	leader_jobs = list("Inquisitor", "Absolver")
	fallback_job = "Orthodoxist"
	employer = "The Otavan Orthodoxy"
	issuer = "the Otavan Orthodoxy"

/// The faction this person may manage bounties for, as a BOUNTY_FACTION_* id, or null.
/proc/get_bounty_faction_for_user(mob/user)
	if(!ishuman(user))
		return null
	for(var/id in GLOB.bounty_factions)
		var/datum/bounty_faction/faction = GLOB.bounty_factions[id]
		if(faction.is_manager(user))
			return id
	return null

/// The faction behind a roundstart bounty's employer, as a BOUNTY_FACTION_* id, or null for anyone else.
/proc/get_bounty_faction_for_employer(employer_name)
	for(var/id in GLOB.bounty_factions)
		var/datum/bounty_faction/faction = GLOB.bounty_factions[id]
		if(faction.matches_employer(employer_name))
			return id
	return null
