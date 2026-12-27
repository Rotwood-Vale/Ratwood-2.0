/// A setting that is on or off, stored as 1 or 0
/datum/preference/toggle
	abstract_type = /datum/preference/toggle
	default_value = TRUE
	/// Whether TRUE turns the feature off, so the windows show FALSE as on
	var/inverted = FALSE

/datum/preference/toggle/deserialize(input)
	return !!input

/datum/preference/toggle/is_valid(value)
	return value == TRUE || value == FALSE

/datum/preference/toggle/compile_constant_data()
	. = ..()
	.["kind"] = "toggle"
	.["inverted"] = inverted

/// A number between minimum and maximum, rounded to step. Out of range is invalid rather than clamped, as sanitize_integer() did
/datum/preference/numeric
	abstract_type = /datum/preference/numeric
	/// The lowest valid value
	var/minimum = 0
	/// The highest valid value
	var/maximum = 100
	/// Values are rounded to a multiple of this
	var/step = 1
	/// Shown after the number in the preferences windows
	var/unit = ""

/datum/preference/numeric/deserialize(input)
	if(istext(input))
		input = text2num(input)
	return isnum(input) ? round(input, step) : input

/datum/preference/numeric/is_valid(value)
	return isnum(value) && value >= minimum && value <= maximum

/datum/preference/numeric/compile_constant_data()
	. = ..()
	.["kind"] = "numeric"
	.["minimum"] = minimum
	.["maximum"] = maximum
	.["step"] = step
	.["unit"] = unit

/// Several on/off settings packed into one stored number
/datum/preference/bitflags
	abstract_type = /datum/preference/bitflags
	default_value = 0
	/// Each flag's id, mapped to its bit
	var/list/flags
	/// Each flag's id, mapped to its row label in the preferences windows
	var/list/flag_names
	/// Each flag's id, mapped to its description in the preferences windows
	var/list/flag_descs
	/// Whether a set bit turns its feature off, so the windows show a cleared bit as on
	var/inverted = FALSE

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

/datum/preference/bitflags/compile_constant_data()
	. = ..()
	.["kind"] = "bitflags"
	.["inverted"] = inverted
	var/list/flag_rows = list()
	for(var/flag_id in flags)
		flag_rows += list(list(
			"id" = flag_id,
			"bit" = flags[flag_id],
			"name" = flag_names[flag_id],
			"desc" = flag_descs[flag_id],
		))
	.["flags"] = flag_rows

/// One value out of a fixed list
/datum/preference/choiced
	abstract_type = /datum/preference/choiced
	/// Each valid value, mapped to its label in the preferences windows, in display order
	var/list/choices

/datum/preference/choiced/is_valid(value)
	return !isnull(value) && (value in choices)

/datum/preference/choiced/compile_constant_data()
	. = ..()
	.["kind"] = "choiced"
	var/list/options = list()
	for(var/choice in choices)
		options += list(list("value" = choice, "name" = choices[choice]))
	.["options"] = options

/// A colour, stored as "#rrggbb"
/datum/preference/color
	abstract_type = /datum/preference/color

/datum/preference/color/deserialize(input)
	return istext(input) ? lowertext(input) : input

/datum/preference/color/is_valid(value)
	var/static/regex/hex_color = regex(@"^#[0-9a-f]{6}$")
	return istext(value) && hex_color.Find(value)

/// Without a value, opens BYOND's colour picker instead
/datum/preference/color/change_from_ui(datum/preferences/prefs, value)
	if(value)
		return ..()
	INVOKE_ASYNC(src, PROC_REF(pick_color), prefs)
	return FALSE

/// Asks the player for a colour and stores it
/datum/preference/color/proc/pick_color(datum/preferences/prefs)
	var/new_color = input(prefs.parent, "Choose a color.", name, prefs.read_preference(type)) as color|null
	if(new_color)
		prefs.write_preference(type, new_color)

/datum/preference/color/compile_constant_data()
	. = ..()
	.["kind"] = "color"
	.["default"] = default_value
