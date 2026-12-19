/// The fullscreen category used for the blind darkness overlay.
#define BLIND_SENSES_SCREEN "blind_senses"
/// How far the darkness reaches past each edge of the screen, in pixels, so the edge blur never shows there.
#define BLIND_SENSES_DARKNESS_MARGIN 32
/// How soft the edge of the visible oval is, in pixels.
#define BLIND_SENSES_EDGE_BLUR 6
/// Extra tiles of vision while another person leads us by the arm or hand.
#define BLIND_SENSES_LED_BONUS 1

/**
 * The senses a blind mob uses in place of sight.
 *
 * The screen is black apart from a small oval around the mob. The oval reaches
 * further ahead of and behind the mob than to its sides, and turns as it turns.
 * Being led by a sighted person, hand in hand or by the arm, widens the oval. Combat mode is not considered being "led".
 */
/datum/component/blind_senses
	/// The darkness overlay shown to our mob.
	var/atom/movable/screen/fullscreen/blind_senses/darkness
	/// How many tiles ahead of and behind us we can make out.
	var/forward_range = 3
	/// How many tiles to our left and right we can make out.
	var/side_range = 2
	/// Extra tiles added to both ranges, such as while being led.
	var/range_bonus = 0
	/// Whether a sighted person is leading us right now.
	var/being_led = FALSE
	/// Body zones that count as leading when one person grips the other there.
	var/static/list/guiding_zones = list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND)

/datum/component/blind_senses/Initialize()
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE

/datum/component/blind_senses/RegisterWithParent()
	var/mob/living/owner = parent
	RegisterSignal(owner, COMSIG_ATOM_DIR_CHANGE, PROC_REF(on_dir_change))
	darkness = owner.overlay_fullscreen(BLIND_SENSES_SCREEN, /atom/movable/screen/fullscreen/blind_senses)
	update_vision(owner.dir)
	// Grabs send no signal to both sides when they start or end, so leading is checked on a slow tick.
	START_PROCESSING(SSprocessing, src)

/datum/component/blind_senses/UnregisterFromParent()
	var/mob/living/owner = parent
	STOP_PROCESSING(SSprocessing, src)
	UnregisterSignal(owner, COMSIG_ATOM_DIR_CHANGE)
	owner.clear_fullscreen(BLIND_SENSES_SCREEN)
	darkness = null

/datum/component/blind_senses/Destroy(force, silent)
	// UnregisterFromParent() is skipped when our parent is deleted, so processing is stopped here as well.
	STOP_PROCESSING(SSprocessing, src)
	return ..()

/datum/component/blind_senses/process()
	if(QDELETED(parent))
		return PROCESS_KILL
	var/now_led = is_being_led()
	if(now_led == being_led)
		return
	set_being_led(now_led)

/// Returns TRUE if a sighted person holds our arm or hand, or we hold theirs.
/datum/component/blind_senses/proc/is_being_led()
	var/mob/living/owner = parent
	for(var/obj/item/grabbing/grip in owner.grabbedby)
		if(is_guiding_grip(grip, grip.grabbee))
			return TRUE
	// Holding a guide's arm ourselves counts too, the way a blind person takes someone's elbow.
	for(var/obj/item/grabbing/grip in list(owner.r_grab, owner.l_grab))
		if(is_guiding_grip(grip, grip.grabbed))
			return TRUE
	return FALSE

/// Returns TRUE if the grip joins us to a person who can lead us: an arm or hand, held outside of combat mode, by someone who can see.
/datum/component/blind_senses/proc/is_guiding_grip(obj/item/grabbing/grip, mob/living/other_person)
	if(QDELETED(grip) || !(grip.sublimb_grabbed in guiding_zones))
		return FALSE
	if(!isliving(other_person) || other_person == parent)
		return FALSE
	if(other_person.stat != CONSCIOUS || other_person.cmode)
		return FALSE
	// The blind cannot lead the blind.
	if(other_person.GetComponent(/datum/component/blind_senses) || HAS_TRAIT(other_person, TRAIT_BLIND) || other_person.eye_blind)
		return FALSE
	return TRUE

/// Starts or stops being led, widening or narrowing vision to match.
/datum/component/blind_senses/proc/set_being_led(now_led)
	var/mob/living/owner = parent
	being_led = now_led
	range_bonus = being_led ? BLIND_SENSES_LED_BONUS : 0
	update_vision(owner.dir)
	if(being_led)
		to_chat(owner, span_notice("Someone guides me along. The way ahead feels a little clearer."))
	else
		to_chat(owner, span_notice("I am on my own again."))

/// Turns the visible oval to match the way our mob now faces.
/datum/component/blind_senses/proc/on_dir_change(datum/source, old_dir, new_dir)
	SIGNAL_HANDLER
	update_vision(new_dir)

/// Reshapes the visible oval from our current ranges and the given facing.
/datum/component/blind_senses/proc/update_vision(facing)
	if(QDELETED(darkness))
		return
	darkness.set_shape(forward_range + range_bonus, side_range + range_bonus, facing)

/**
 * A black screen with a soft oval cut out of its middle.
 *
 * The oval is an inverted alpha mask, so changing its size or facing only swaps
 * the mask icon. Mask icons are built once per size and shared by every blind mob.
 */
/atom/movable/screen/fullscreen/blind_senses
	icon = null
	icon_state = null
	screen_loc = "CENTER-7:-32,CENTER-7:-32"
	layer = BLIND_LAYER
	plane = FULLSCREEN_PLANE
	color = "#000000"
	/// Tiles visible ahead of and behind the mob.
	var/forward_tiles = 0
	/// Tiles visible to the left and right of the mob.
	var/side_tiles = 0
	/// The direction the mob faces, which decides which way the oval is long.
	var/facing = SOUTH
	/// The plain square that gets darkened and masked, shared by every instance.
	var/static/icon/darkness_icon
	/// The icon state name of darkness_icon.
	var/static/darkness_state
	/// Oval mask icons, keyed by "[half_width]x[half_height]" in pixels.
	var/static/list/mask_cache = list()

/atom/movable/screen/fullscreen/blind_senses/Initialize(mapload)
	. = ..()
	if(!darkness_icon)
		var/darkness_size = FULLSCREEN_OVERLAY_RESOLUTION_X * world.icon_size + BLIND_SENSES_DARKNESS_MARGIN * 2
		darkness_icon = icon('icons/mob/screen_gen.dmi', "flash", SOUTH, 1)
		darkness_icon.Scale(darkness_size, darkness_size)
		darkness_state = icon_states(darkness_icon)[1]
	icon = darkness_icon
	add_filter("vision_edge", 2, list("type" = "blur", "size" = BLIND_SENSES_EDGE_BLUR))

/atom/movable/screen/fullscreen/blind_senses/update_for_view(client_view)
	if(view == client_view)
		return
	view = client_view
	var/list/actual_view = getviewsize(client_view)
	transform = matrix(actual_view[1] / FULLSCREEN_OVERLAY_RESOLUTION_X, 0, 0, 0, actual_view[2] / FULLSCREEN_OVERLAY_RESOLUTION_Y, 0)
	// The mask is drawn before the transform, so it has to be rebuilt to keep its size on screen.
	apply_mask()

/// Sets how far the mob can see and which way it faces, then recuts the oval.
/atom/movable/screen/fullscreen/blind_senses/proc/set_shape(new_forward_tiles, new_side_tiles, new_facing)
	forward_tiles = new_forward_tiles
	side_tiles = new_side_tiles
	facing = new_facing
	// overlay_fullscreen() resets icon_state after creation, so it is restored here.
	icon_state = darkness_state
	apply_mask()

/// Cuts the oval for the current shape, facing and view size.
/atom/movable/screen/fullscreen/blind_senses/proc/apply_mask()
	var/list/actual_view = getviewsize(view)
	var/scale_x = actual_view[1] / FULLSCREEN_OVERLAY_RESOLUTION_X
	var/scale_y = actual_view[2] / FULLSCREEN_OVERLAY_RESOLUTION_Y
	var/facing_sideways = facing & (EAST|WEST)
	var/horizontal_tiles = facing_sideways ? forward_tiles : side_tiles
	var/vertical_tiles = facing_sideways ? side_tiles : forward_tiles
	// The extra half tile keeps the outermost visible tiles fully inside the oval.
	var/half_width = round((horizontal_tiles + 0.5) * world.icon_size / scale_x)
	var/half_height = round((vertical_tiles + 0.5) * world.icon_size / scale_y)
	add_filter("vision_oval", 1, alpha_mask_filter(icon = get_oval_mask(half_width, half_height), flags = MASK_INVERSE))

/// Returns a solid oval icon of the given half sizes in pixels, building and caching it if needed.
/atom/movable/screen/fullscreen/blind_senses/proc/get_oval_mask(half_width, half_height)
	var/cache_key = "[half_width]x[half_height]"
	if(mask_cache[cache_key])
		return mask_cache[cache_key]
	var/icon/mask = icon('icons/mob/screen_gen.dmi', "flash", SOUTH, 1)
	mask.Scale(half_width * 2, half_height * 2)
	for(var/row in 1 to half_height * 2)
		// How far this row sits from the middle, from 0 at the centre to 1 at the top and bottom.
		var/row_offset = abs(row - 0.5 - half_height) / half_height
		var/row_half_width = round(half_width * sqrt(max(0, 1 - row_offset * row_offset)))
		var/cut_width = half_width - row_half_width
		if(cut_width < 1)
			continue
		mask.DrawBox(null, 1, row, cut_width, row)
		mask.DrawBox(null, half_width * 2 - cut_width + 1, row, half_width * 2, row)
	mask_cache[cache_key] = mask
	return mask

#undef BLIND_SENSES_SCREEN
#undef BLIND_SENSES_DARKNESS_MARGIN
#undef BLIND_SENSES_EDGE_BLUR
#undef BLIND_SENSES_LED_BONUS
