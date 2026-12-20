/// How the examine Image Gallery looks and sounds
/datum/preference_group/gallery
	category = "Character Gallery"
	name = "Character Gallery"
	icon = "images"

/// Only the artwork and basic navigation, overriding the other gallery settings
/datum/preference/toggle/gallery_plain
	savefile_key = "gallery_plain"
	default_value = FALSE
	group = /datum/preference_group/gallery
	name = "Plain Gallery"
	desc = "The I Hate Whimsy toggle or the My Poor Computer toggle. Shows only the artwork and basic navigation: no cards, frames, backdrops, gallery animations, sounds or candle flicker. Your appearance and effects settings are kept for when you turn it off."

/// A gallery setting that Plain Gallery turns off
/datum/preference/toggle/gallery_effect
	abstract_type = /datum/preference/toggle/gallery_effect
	group = /datum/preference_group/gallery
	overridden_by = /datum/preference/toggle/gallery_plain
	override_note = "off while Plain Gallery is on"

/// The backdrop each character's owner chose behind the art card
/datum/preference/toggle/gallery_effect/backdrop
	savefile_key = "gallery_backdrop"
	name = "Gallery Backdrop"
	desc = "Show the backdrop each character's owner chose behind the art card in the examine Image Gallery. Turn it off if the gallery stutters."

/datum/preference/toggle/gallery_effect/backdrop/deserialize(input)
	return sanitize_gallery_backdrop_toggle(input)

/// Art cards are dealt in rather than faded in
/datum/preference/toggle/gallery_effect/card_deal
	savefile_key = "gallery_card_deal"
	name = "Art Card Deal"
	desc = "Deal the art cards in like a hand of cards in the examine Image Gallery. Turned off, they fade instead."

/// A sound when changing art cards
/datum/preference/toggle/gallery_effect/image_sounds
	savefile_key = "gallery_image_sounds"
	name = "Art Card Sounds"
	desc = "Play a sound when changing art cards in the examine Image Gallery."

/// The art card leans toward the mouse
/datum/preference/toggle/gallery_effect/image_tilt
	savefile_key = "gallery_image_tilt"
	name = "Art Card Tilt"
	desc = "Lean the art card toward your mouse in the examine Image Gallery."

/// The candle glow flickers and backdrops blink
/datum/preference/toggle/gallery_effect/candle_flicker
	savefile_key = "gallery_candle_flicker"
	name = "Candle Flicker"
	desc = "Make the candle glow flicker while your mouse moves over the examine Image Gallery, and anything in its backdrop blink now and then."

/// Hidden surprises in the gallery
/datum/preference/toggle/gallery_effect/easter_eggs
	savefile_key = "gallery_easter_eggs"
	name = "Easter Eggs"
	desc = "A few surprises hidden in the Image Gallery. Your other gallery settings stay as they are."
