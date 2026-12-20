/// A setting that is on or off, stored as 1 or 0
/datum/preference/toggle
	abstract_type = /datum/preference/toggle
	default_value = TRUE

/datum/preference/toggle/deserialize(input)
	return !!input

/datum/preference/toggle/is_valid(value)
	return value == TRUE || value == FALSE

/// A number between minimum and maximum, rounded to step. Out of range is invalid rather than clamped, as sanitize_integer() did
/datum/preference/numeric
	abstract_type = /datum/preference/numeric
	/// The lowest valid value
	var/minimum = 0
	/// The highest valid value
	var/maximum = 100
	/// Values are rounded to a multiple of this
	var/step = 1

/datum/preference/numeric/deserialize(input)
	if(istext(input))
		input = text2num(input)
	return isnum(input) ? round(input, step) : input

/datum/preference/numeric/is_valid(value)
	return isnum(value) && value >= minimum && value <= maximum

/// Several on/off settings packed into one stored number
/datum/preference/bitflags
	abstract_type = /datum/preference/bitflags
	default_value = 0
	/// Each flag's name for the UI, mapped to its bit
	var/list/flags

/datum/preference/bitflags/deserialize(input)
	if(istext(input))
		input = text2num(input)
	return input

/datum/preference/bitflags/is_valid(value)
	if(!isnum(value) || value < 0 || value != round(value))
		return FALSE
	for(var/flag_name in flags)
		value &= ~flags[flag_name]
	return value == 0
