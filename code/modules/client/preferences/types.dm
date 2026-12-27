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

/// A number moved to the nearest end of its range when it is outside, instead of being refused
/datum/preference/numeric/clamped
	abstract_type = /datum/preference/numeric/clamped

/datum/preference/numeric/clamped/is_valid(value)
	return isnum(value)

/datum/preference/numeric/clamped/fit_value(datum/preferences/prefs, value)
	var/list/range = get_range(prefs)
	return clamp(value, range[1], range[2])

/// Returns the lowest and highest value for this player, for ranges that depend on another setting
/datum/preference/numeric/clamped/proc/get_range(datum/preferences/prefs)
	return list(minimum, maximum)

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

/// Returns the valid values
/datum/preference/choiced/proc/get_choices()
	return choices

/// Returns the label of a valid value
/datum/preference/choiced/proc/get_choice_name(choice)
	return choices[choice]

/// Returns whether this player is offered a valid value in the preferences windows
/datum/preference/choiced/proc/is_choice_offered(datum/preferences/prefs, choice)
	return TRUE

/datum/preference/choiced/is_valid(value)
	return !isnull(value) && (value in get_choices())

/datum/preference/choiced/compile_constant_data(datum/preferences/prefs)
	. = ..()
	.["kind"] = "choiced"
	var/list/options = list()
	for(var/choice in get_choices())
		if(is_choice_offered(prefs, choice))
			options += list(list("value" = choice, "name" = get_choice_name(choice)))
	.["options"] = options

/// One value out of a global list, each its own label. Override get_choices()
/datum/preference/choiced/listed
	abstract_type = /datum/preference/choiced/listed

/datum/preference/choiced/listed/get_choice_name(choice)
	return choice

/// Any number of items of a list. Items that are no longer on it are dropped
/datum/preference/subset
	abstract_type = /datum/preference/subset

/// Returns the items that can be picked
/datum/preference/subset/proc/get_choices()
	CRASH("get_choices() is not implemented on [type]")

/datum/preference/subset/create_default_value()
	return list()

/datum/preference/subset/deserialize(input)
	return islist(input) ? get_choices() & input : input

/datum/preference/subset/is_valid(value)
	return islist(value)

/datum/preference/subset/compile_constant_data()
	. = ..()
	.["kind"] = "subset"
	.["options"] = get_choices()

/// A colour, stored as "#rrggbb"
/datum/preference/color
	abstract_type = /datum/preference/color
	/// Told to the player when the colour they picked is refused
	var/refusal = "That color can't be used."

/datum/preference/color/deserialize(input)
	return istext(input) ? lowertext(input) : input

/datum/preference/color/is_valid(value)
	var/static/regex/hex_color = regex(@"^#[0-9a-f]{6}$")
	return istext(value) && hex_color.Find(value)

/// Without a value, opens BYOND's colour picker instead
/datum/preference/color/change_from_ui(datum/preferences/prefs, value)
	if(value)
		. = ..()
		if(!.)
			to_chat(prefs.parent, span_warning(refusal))
		return
	INVOKE_ASYNC(src, PROC_REF(pick_color), prefs)
	return FALSE

/// Asks the player for a colour and stores it
/datum/preference/color/proc/pick_color(datum/preferences/prefs)
	var/new_color = input(prefs.parent, "Choose a color.", name, get_picker_color(prefs)) as color|null
	if(new_color && !prefs.write_preference(type, new_color))
		to_chat(prefs.parent, span_warning(refusal))

/// Returns the current value as "#rrggbb", which the colour picker opens on
/datum/preference/color/proc/get_picker_color(datum/preferences/prefs)
	return prefs.read_preference(type)

/datum/preference/color/compile_constant_data()
	. = ..()
	.["kind"] = "color"
	.["default"] = default_value

/// A colour kept without its "#", as the older character colours are
/datum/preference/color/bare
	abstract_type = /datum/preference/color/bare

/datum/preference/color/bare/deserialize(input)
	return istext(input) ? replacetext(lowertext(input), "#", "") : input

/datum/preference/color/bare/is_valid(value)
	return istext(value) && ..("#[value]")

/datum/preference/color/bare/get_picker_color(datum/preferences/prefs)
	return "#[..()]"

/// A line of text the player types
/datum/preference/text
	abstract_type = /datum/preference/text
	/// The most characters the windows let the player type
	var/max_length = MAX_NAME_LEN
	/// Told to the player when what they typed is refused
	var/refusal = "That can't be used."
	/// The window action behind a dice button beside the box, which fills it in. Null leaves the button out
	var/random_action

/datum/preference/text/is_valid(value)
	return istext(value) && length(value) <= max_length

/datum/preference/text/change_from_ui(datum/preferences/prefs, value)
	. = ..()
	if(!.)
		to_chat(prefs.parent, span_warning(refusal))

/datum/preference/text/compile_constant_data()
	. = ..()
	.["kind"] = "text"
	.["max_length"] = max_length
	.["random_action"] = random_action
