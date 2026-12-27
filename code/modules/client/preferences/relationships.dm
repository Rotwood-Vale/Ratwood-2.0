/// Whom your character may be related to, on the relationship board and in random matches
/datum/preference_group/relationships
	category = "Relationships"
	name = "Preferences"
	entry_order = list(
		/datum/preference/toggle/take_house_name,
		/datum/preference/toggle/avoid_species,
		/datum/preference/subset/relationship_species,
	)

/// Being given relatives and partners at random when you spawn
/datum/preference_group/random_matches
	category = "Relationships"
	name = "Random Matches"
	entry_order = list(
		/datum/preference/toggle/random_match,
		/datum/preference/subset/random_match,
		/datum/preference/choiced/listed/match_gender,
	)

/// Your character's family uses the house name of whoever they are related to
/datum/preference/toggle/take_house_name
	savefile_key = "take_house_name"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = FALSE
	group = /datum/preference_group/relationships
	name = "Take House Name"
	desc = "Take the house name of the family your character ends up in."

/// Whether /datum/preference/subset/relationship_species lists the species to avoid, rather than the only ones allowed
/datum/preference/toggle/avoid_species
	savefile_key = "species_blacklist"
	savefile_identifier = PREFERENCE_CHARACTER
	group = /datum/preference_group/relationships
	name = "Checked Species"
	desc = "Applies to the board, both ways, and to random matches. With nothing checked, every species is allowed."

/datum/preference/toggle/avoid_species/compile_constant_data()
	. = ..()
	.["kind"] = "choiced"
	.["options"] = list(list("value" = TRUE, "name" = "Avoid"), list("value" = FALSE, "name" = "Allow only these"))

/// Names of the species to avoid, or the only ones allowed. See /datum/preference/toggle/avoid_species
/datum/preference/subset/relationship_species
	savefile_key = "species_filter"
	savefile_identifier = PREFERENCE_CHARACTER
	group = /datum/preference_group/relationships
	name = "Species"

/datum/preference/subset/relationship_species/get_choices()
	return get_selectable_species()

/// Whether your character is matched with others at random when they spawn
/datum/preference/toggle/random_match
	savefile_key = "random_match_on"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = FALSE
	group = /datum/preference_group/random_matches
	name = "Be Matched at Random"
	desc = "When you spawn, be related to other players who are looking for the same."

/// The relationships random matches may give your character
/datum/preference/subset/random_match
	savefile_key = "random_match"
	savefile_identifier = PREFERENCE_CHARACTER
	group = /datum/preference_group/random_matches
	name = "Looking For"

/datum/preference/subset/random_match/get_choices()
	return SSfamilytree.relation_options

/// Whom random matches may make your character's spouse or lover, compared by pronouns
/datum/preference/choiced/listed/match_gender
	savefile_key = "gender_choice"
	savefile_identifier = PREFERENCE_CHARACTER
	default_value = ANY_GENDER
	priority = 2
	group = /datum/preference_group/random_matches
	name = "Spouse or Lover"
	desc = "Compares your pronouns with theirs. With neutral pronouns this is always Any gender."

/datum/preference/choiced/listed/match_gender/get_choices()
	var/static/list/genders = list(ANY_GENDER, SAME_GENDER, DIFFERENT_GENDER)
	return genders

/datum/preference/choiced/listed/match_gender/fit_value(datum/preferences/prefs, value)
	if(prefs.read_preference(/datum/preference/choiced/listed/pronouns) in list(THEY_THEM, THEY_THEM_F, IT_ITS))
		return ANY_GENDER
	return value

/datum/preference/choiced/listed/match_gender/change_from_ui(datum/preferences/prefs, value)
	. = ..()
	if(. && prefs.read_preference(type) != value)
		to_chat(prefs.parent, span_warning("With neutral pronouns, you may only choose [ANY_GENDER]."))
