#define CLERIC_SPELLS "Cleric"
#define PRIEST_SPELLS "Priest"

GLOBAL_LIST_EMPTY(patronlist)
GLOBAL_LIST_EMPTY(patrons_by_faith)
GLOBAL_LIST_EMPTY(preference_patrons)
GLOBAL_LIST_EMPTY(prayers)

/datum/patron
	/// Name of the god
	var/name
	/// Domain of the god, such as earth, fire, water, murder etc
	var/domain = "Bad coding practices"
	/// Description of the god
	var/desc = "A god that ordains you to report this on GitHub - You shouldn't be seeing this, someone forgot to set the description of this patron."
	/// String that represents who worships this guy
	var/worshippers = "Shitty coders"
	///Which qualities the god approves of.
	var/virtues = "Good coding"
	///Which qualities the god despises.
	var/sins = "Spaghetti coding"
	/// Faith this god belongs to
	var/datum/faith/associated_faith = /datum/faith
	/// The unique knife associated with this patron
	var/obj/item/holy_knife
	/// Whether or not we are accessible in preferences
	var/preference_accessible = TRUE
	/// Is this disabled for most uses? Hides it from both list and sets patron to the default.
	var/disabled_patron = FALSE
	/// Whether or not this patron hates undead - Mostly so we know whether miracles should actually harm
	var/undead_hater = TRUE
	/// Some gods have related confessions, if they're evil and such
	var/list/confess_lines
	/// Some patrons have related traits, why not?
	var/list/mob_traits
	/// Assoc list of miracles it grants. Type = Cleric_Tier
	var/list/miracles = list()
	/// Energy colors assigned to this patron. Used for miracle/lay on hands color (But not the light because any other light color is awful)
	var/energy_color = "#c42424"
	/// List of words that this god considers profane. (Master for all faiths. Inhumen have their own list.)
	var/list/profane_words = list("zizo","matthios","graggar","baotha","cock","dick","fuck","shit","pussy","cuck","cunt","asshole","pintle")

	/// List of traits associated with rank. Trait = Cleric_Tier
	var/list/traits_tier = list()

	///verbs applied by set_patron and removed when changed
	var/list/added_verbs

	var/datum/storyteller/storyteller
	/// Common titles of the god - used for prayers
	var/list/titles = list()

/datum/patron/proc/on_gain(mob/living/pious)
	for(var/trait in mob_traits)
		ADD_TRAIT(pious, trait, "[type]")
	for(var/verb in added_verbs)
		add_verb(pious, verb)
	if(istype(src, /datum/patron/divine/xylix) || istype(src, /datum/patron/inhumen/matthios))
		pious.grant_language(/datum/language/thievescant, source = "[type]")
	if(istype(src, /datum/patron/divine/xylix))
		add_verb(pious, /mob/living/carbon/human/proc/emote_ffsalute)
	if (HAS_TRAIT(pious, TRAIT_CABAL))
		pious.faction |= "cabal"

/datum/patron/proc/on_loss(mob/living/pious)
	if (HAS_TRAIT(pious, TRAIT_CABAL))
		pious.faction -= "cabal"
	for(var/verb in added_verbs)
		remove_verb(pious, verb)
	if(istype(src, /datum/patron/divine/xylix) || istype(src, /datum/patron/inhumen/matthios))
		pious.remove_language(/datum/language/thievescant, source = "[type]")
	if(istype(src, /datum/patron/divine/xylix) && !HAS_TRAIT(pious, TRAIT_DECEIVING_MEEKNESS))
		remove_verb(pious, /mob/living/carbon/human/proc/emote_ffsalute)
	for(var/trait in mob_traits)
		REMOVE_TRAIT(pious, trait, "[type]")

/datum/patron/proc/post_equip(mob/living/pious)
	return

/datum/patron/proc/on_lesser_heal(
	mob/living/user,
	mob/living/target,
	message_out,
	message_self,
	conditional_buff,
	situational_bonus,
	is_inhumen
	)
	return

/* -----PRAYERS----- */

/// Called when a patron's follower attempts to pray.
/// Returns TRUE if they satisfy the needed conditions.
/datum/patron/proc/can_pray(mob/living/follower)
	SHOULD_CALL_PARENT(TRUE)
	// Allows death-bed prayers
	if(follower.has_status_effect(STATUS_EFFECT_UNCONSCIOUS))
		if(follower.has_status_effect(STATUS_EFFECT_SLEEPING))
			to_chat(follower, span_danger("I mustn't be sleeping to pray!"))
			return FALSE	//Stops praying just by sleeping.
	. = TRUE

/// Called when a patron's follower prays to them.
/// Returns TRUE if their prayer was heard and the patron was not insulted
/datum/patron/proc/hear_prayer(mob/living/follower, message)
	if(!follower || !message)
		return FALSE
	if(length(message) < 15)
		to_chat(follower, span_warning("Your prayer is too weak to be considered!"))
		return FALSE
	var/prayer = sanitize_hear_message(message)
	for(var/profanity in profane_words)
		var/regex/cussjar = regex("([profanity])", "im")
		if(cussjar.Find(prayer))
			punish_prayer(follower)
			return FALSE

	var/patron_name = follower?.patron.name
	if(!patron_name)
		CRASH("check_prayer called with null patron")

	if(follower.has_flaw(/datum/charflaw/addiction/godfearing) && !can_pray(follower))
		return FALSE

	var/last_prayer = follower.mob_timers[MT_PSYPRAY]
	if(!isnull(last_prayer) && world.time < last_prayer + 1 MINUTES)
		to_chat(follower, span_warning("I must wait [DisplayTimeText(last_prayer + 1 MINUTES - world.time)] before another prayer can be answered."))
		return FALSE

	follower.mob_timers[MT_PSYPRAY] = world.time
	if(HAS_TRAIT(follower, TRAIT_CONVICTION))
		follower.apply_status_effect(/datum/status_effect/prayer_cooldown)

	. = TRUE //the prayer has succeeded by this point forward
	GLOB.prayers |= prayer
	record_round_statistic(STATS_PRAYERS_MADE)

	if(findtext(prayer, name))
		reward_prayer(follower)

/// The follower has somehow offended the patron and is now being punished.
/datum/patron/proc/punish_prayer(mob/living/follower)
	follower.adjust_fire_stacks(20, /datum/status_effect/fire_handler/fire_stacks/divine)
	follower.ignite_mob()
	follower.add_stress(/datum/stressevent/psycurse)
	record_round_statistic(STATS_PEOPLE_SMITTEN)

/// The follower has prayed in a special way to the patron and is being rewarded.
/datum/patron/proc/reward_prayer(mob/living/follower)
	SHOULD_CALL_PARENT(TRUE)
	follower.playsound_local(follower, 'sound/misc/notice (2).ogg', 100, FALSE)
	follower.add_stress(/datum/stressevent/psyprayer)
