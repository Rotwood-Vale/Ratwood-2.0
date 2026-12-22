/// Notes in every round, before difficulty is added
#define ANVIL_BASE_NOTES 5
/// Highest difficulty a round can reach
#define ANVIL_MAX_DIFFICULTY 5
/// How far from the beat a click can land and still hit, before skill, hammer and ping are added
#define ANVIL_HIT_WINDOW (0.2 SECONDS)
/// How close to the beat a click must land to count as a precise hit
#define ANVIL_PRECISE_WINDOW (0.05 SECONDS)
/// How long after its beat a note waits before it counts as missed
#define ANVIL_NOTE_GRACE (0.6 SECONDS)
/// Delay before the first note of a round
#define ANVIL_LEAD_IN (1 SECONDS)
/// Where notes appear on the strip, in pixels
#define ANVIL_NOTE_START_X 138
/// Where a note sits on its beat, in pixels. Centers notes and the accept zone over the anvil at the left end of the frame
#define ANVIL_BEAT_X -32
/// How long a finished note takes to fade out
#define ANVIL_NOTE_FADE (0.4 SECONDS)
/// Highest difficulty in relaxed mode
#define ANVIL_RELAXED_MAX_DIFFICULTY 3
/// Extra hit window in relaxed mode
#define ANVIL_RELAXED_WINDOW_BONUS (0.1 SECONDS)
/// Extra gap between notes in relaxed mode
#define ANVIL_RELAXED_SPACING_BONUS (0.2 SECONDS)

/// The note was missed, clicked wrong, or let scroll past
#define ANVIL_NOTE_MISS 0
/// The note was clicked inside the hit window
#define ANVIL_NOTE_HIT 1
/// The note was clicked within ANVIL_PRECISE_WINDOW of its beat
#define ANVIL_NOTE_PRECISE 2

/// Returns the smithing modes for the preferences dropdown
/proc/smithing_mode_options()
	return list(
		list("value" = SMITHING_MODE_FULL, "label" = "Full"),
		list("value" = SMITHING_MODE_NO_MIDDLE, "label" = "No Middle-Click"),
		list("value" = SMITHING_MODE_RELAXED, "label" = "Relaxed"),
		list("value" = SMITHING_MODE_PASSIVE, "label" = "Passive"),
	)

/// Returns TRUE if the value is one of the SMITHING_MODE_* defines
/proc/is_smithing_mode(value)
	return value in list(SMITHING_MODE_FULL, SMITHING_MODE_NO_MIDDLE, SMITHING_MODE_RELAXED, SMITHING_MODE_PASSIVE)

/**
 * One round of the smithing rhythm minigame.
 *
 * Notes scroll across a strip on the smith's screen and the smith clicks each one as it reaches the hit zone.
 * Every note is one hammer strike: a hit lands the strike and a miss fails it. A precise hit uses the full
 * breakthrough chance, a normal hit uses the reduced chance passive smithing gives after its first swing.
 * The round ends after its last note. The smith swings the hammer again to start the next one.
 */
/datum/anvil_challenge
	/// The anvil being worked
	var/obj/machinery/anvil/host_anvil
	/// The smith playing the round
	var/mob/living/smith
	/// The smith's client, kept so cleanup still works if the mob changes hands
	var/client/smith_client
	/// The hammer the round was started with. Putting it away ends the round
	var/obj/item/rogueweapon/hammer/hammer
	/// The forging component of the workpiece
	var/datum/component/forging/forging_comp
	/// The strip the notes scroll across
	var/atom/movable/screen/anvil_hud/anvil_hud
	/// Notes waiting to be clicked, oldest first, each mapped to the REALTIMEOFDAY of its beat
	var/list/pending_notes = list()
	/// From 1 to ANVIL_MAX_DIFFICULTY. Raises the note count and adds note types, and the top two levels shorten the gaps
	var/difficulty = 1
	/// Whether the smith's preferences allow middle-click notes
	var/allow_middle_click = TRUE
	/// Whether the smith chose relaxed mode: capped difficulty, slower notes, a wider window
	var/relaxed = FALSE
	/// How far from the beat, in deciseconds, a click can land and still hit
	var/hit_window = ANVIL_HIT_WINDOW
	/// Whether the smith had right-click menus on before the round turned them off
	var/had_popup_menus = TRUE
	/// Notes hit this round
	var/hits = 0
	/// Notes missed this round
	var/misses = 0

/datum/anvil_challenge/New(obj/machinery/anvil/anvil, mob/living/user, obj/item/rogueweapon/hammer/used_hammer, datum/component/forging/forging)
	. = ..()
	host_anvil = anvil
	smith = user
	smith_client = user.client
	hammer = used_hammer
	forging_comp = forging

	var/smithing_mode = smith_client?.prefs?.smithing_mode
	relaxed = (smithing_mode == SMITHING_MODE_RELAXED)
	allow_middle_click = (smithing_mode != SMITHING_MODE_NO_MIDDLE)

	// Difficulty follows the recipe, and eases off when the smith is above the recipe's level
	var/skill_level = user.get_skill_level(forging_comp.current_recipe.appro_skill)
	var/craft_difficulty = forging_comp.current_recipe.craftdiff
	var/max_difficulty = relaxed ? ANVIL_RELAXED_MAX_DIFFICULTY : ANVIL_MAX_DIFFICULTY
	difficulty = clamp(1 + craft_difficulty - max(skill_level - craft_difficulty, 0), 1, max_difficulty)

	// Skill and a better hammer widen the window a little. Ping widens it so lag doesn't cost strikes
	hit_window = ANVIL_HIT_WINDOW + (skill_level * 0.1) + ((hammer.quality - 1) * 0.5)
	if(relaxed)
		hit_window += ANVIL_RELAXED_WINDOW_BONUS
	if(smith_client)
		hit_window += smith_client.avgping * 0.01

/datum/anvil_challenge/Destroy(force)
	STOP_PROCESSING(SSfastprocess, src)
	if(smith_client)
		smith_client.show_popup_menus = had_popup_menus
		smith_client.screen -= anvil_hud
	QDEL_NULL(anvil_hud)
	if(host_anvil?.active_challenge == src)
		host_anvil.active_challenge = null
	pending_notes = null
	host_anvil = null
	smith = null
	smith_client = null
	hammer = null
	forging_comp = null
	return ..()

/// Builds the notes and the strip and starts listening for clicks. Returns FALSE if the round can't start
/datum/anvil_challenge/proc/start()
	if(!round_can_continue())
		return FALSE

	generate_notes()
	anvil_hud = new
	anvil_hud.prepare(smith_client, pending_notes)

	had_popup_menus = smith_client.show_popup_menus
	smith_client.show_popup_menus = FALSE // Right-click has to reach Click() instead of opening a menu
	RegisterSignal(smith_client, COMSIG_CLIENT_CLICK_DIRTY, PROC_REF(on_click))
	START_PROCESSING(SSfastprocess, src)
	return TRUE

/// Queues this round's notes and starts them scrolling toward the hit zone
/datum/anvil_challenge/proc/generate_notes()
	var/note_count = ANVIL_BASE_NOTES + difficulty
	var/beat_time = REALTIMEOFDAY + ANVIL_LEAD_IN
	for(var/note_number in 1 to note_count)
		beat_time += note_spacing()
		var/atom/movable/screen/anvil_note/note = new
		note.pick_click_type(difficulty, allow_middle_click)
		note.pixel_x = ANVIL_NOTE_START_X
		animate(note, time = beat_time - REALTIMEOFDAY, pixel_x = ANVIL_BEAT_X)
		animate(alpha = 0, time = ANVIL_NOTE_FADE)
		pending_notes[note] = beat_time

/// Returns the gap between two notes in deciseconds. The two highest difficulties get shorter gaps, relaxed mode longer ones
/datum/anvil_challenge/proc/note_spacing()
	if(relaxed)
		return rand(5, 7) + ANVIL_RELAXED_SPACING_BONUS
	switch(difficulty)
		if(5)
			return rand(3, 5)
		if(4)
			return rand(4, 6)
	return rand(5, 7)

/// Swallows every click the smith makes during the round and judges it against the next note
/datum/anvil_challenge/proc/on_click(client/source, atom/target, atom/location, control, params, mob/user)
	SIGNAL_HANDLER
	// Timing is taken now, before anything can delay the judgement
	INVOKE_ASYNC(src, PROC_REF(judge_click), params2list(params), REALTIMEOFDAY)
	return COMPONENT_CLIENT_CLICK_HANDLED

/// Decides whether a click hit the next note. Any click counts against it, so spam clicking doesn't work
/datum/anvil_challenge/proc/judge_click(list/modifiers, click_time)
	if(!length(pending_notes))
		return
	// Shift-click is examine. Ignore it rather than punish it
	if(LAZYACCESS(modifiers, SHIFT_CLICKED))
		return

	var/atom/movable/screen/anvil_note/note = pending_notes[1]
	var/offset = abs(click_time - pending_notes[note])
	var/result = ANVIL_NOTE_MISS
	if(note.matches_click(modifiers) && offset <= hit_window)
		result = (offset <= ANVIL_PRECISE_WINDOW) ? ANVIL_NOTE_PRECISE : ANVIL_NOTE_HIT
	resolve_note(note, result)

/// Turns a judged note into a hammer strike, then ends the round if it is over
/datum/anvil_challenge/proc/resolve_note(atom/movable/screen/anvil_note/note, result)
	if(QDELETED(src) || !(note in pending_notes))
		return
	pending_notes -= note
	anvil_hud.pop_note(note, result != ANVIL_NOTE_MISS)

	if(!round_can_continue())
		end_round()
		return

	if(result == ANVIL_NOTE_MISS)
		misses++
		host_anvil.strike_workpiece(smith, hammer, forging_comp, ANVIL_STRIKE_MISS, 0.5)
	else
		hits++
		host_anvil.strike_workpiece(smith, hammer, forging_comp, ANVIL_STRIKE_HIT, 0.5, result == ANVIL_NOTE_PRECISE ? 1 : 0.5)

	// The strike may have finished the piece, called for a part, or destroyed the bar
	if(!length(pending_notes) || !round_can_continue(TRUE))
		end_round()

/// Returns TRUE while the smith can keep playing. Only checks what a strike can change when strike_only is TRUE
/datum/anvil_challenge/proc/round_can_continue(strike_only = FALSE)
	if(QDELETED(host_anvil) || QDELETED(forging_comp) || host_anvil.current_workpiece != forging_comp.parent)
		return FALSE
	if(forging_comp.forging_stage != FORGING_STAGE_ACTIVE || forging_comp.needed_item)
		return FALSE
	if(strike_only)
		return TRUE
	if(QDELETED(smith) || !smith_client || smith.client != smith_client)
		return FALSE
	if(smith.incapacitated() || !smith.Adjacent(host_anvil) || smith.get_active_held_item() != hammer)
		return FALSE
	return host_anvil.workpiece_hot_enough(smith, TRUE)

/datum/anvil_challenge/process(seconds_per_tick)
	if(!round_can_continue())
		end_round()
		return

	// Notes that scrolled past without a click are misses
	var/now = REALTIMEOFDAY
	for(var/atom/movable/screen/anvil_note/note as anything in pending_notes.Copy())
		if(pending_notes[note] + ANVIL_NOTE_GRACE > now)
			break
		resolve_note(note, ANVIL_NOTE_MISS)
		if(QDELETED(src))
			return

/// Ends the round, tells the smith how it went and why it stopped, and cleans up
/datum/anvil_challenge/proc/end_round()
	if(QDELETED(src))
		return
	if(smith && (hits + misses))
		to_chat(smith, span_info("You land [hits] of [hits + misses] strikes."))
		if(!QDELETED(forging_comp) && forging_comp.forging_stage == FORGING_STAGE_ACTIVE && !forging_comp.needed_item)
			if(!host_anvil.workpiece_hot_enough(smith, TRUE))
				to_chat(smith, span_warning("The metal has gone too cold to work."))
			else if(length(pending_notes))
				to_chat(smith, span_warning("You lose your rhythm."))
	qdel(src)

/// The strip the smithing minigame's notes scroll across
/atom/movable/screen/anvil_hud
	name = "anvil"
	icon = 'icons/roguetown/hud/anvil_hud.dmi'
	icon_state = ""
	screen_loc = "CENTER:8,CENTER+2:2"
	appearance_flags = APPEARANCE_UI|KEEP_TOGETHER
	alpha = 230
	/// Notes currently drawn on the strip
	var/list/shown_notes = list()

/atom/movable/screen/anvil_hud/Destroy()
	vis_contents.Cut()
	QDEL_LIST(shown_notes)
	return ..()

/// Draws the frame, the accept zone and the notes, and puts the strip on the smith's screen
/atom/movable/screen/anvil_hud/proc/prepare(client/smith_client, list/notes)
	add_overlay("frame")
	var/mutable_appearance/accept_zone = mutable_appearance(icon, "accept_zone")
	accept_zone.pixel_x = ANVIL_BEAT_X // Over the anvil, where a note sits on its beat
	add_overlay(accept_zone)

	for(var/atom/movable/screen/anvil_note/note as anything in notes)
		shown_notes += note
		vis_contents += note
	smith_client.screen += src

/// Flashes a hit note, or fades a missed one, then removes it
/atom/movable/screen/anvil_hud/proc/pop_note(atom/movable/screen/anvil_note/note, good_hit)
	if(good_hit)
		flick("hit_state", note)
		note.alpha = 255
	animate(note, alpha = 0, time = ANVIL_NOTE_FADE)
	addtimer(CALLBACK(src, PROC_REF(remove_note), note), ANVIL_NOTE_FADE)

/// Takes a finished note off the strip and deletes it
/atom/movable/screen/anvil_hud/proc/remove_note(atom/movable/screen/anvil_note/note)
	vis_contents -= note
	shown_notes -= note
	qdel(note)

/// One beat of the smithing minigame. Its icon shows which click it needs
/atom/movable/screen/anvil_note
	name = "strike"
	icon = 'icons/roguetown/hud/anvil_hud.dmi'
	icon_state = "note"
	layer = ABOVE_HUD_LAYER // Above the accept zone, so notes pass over the line
	vis_flags = VIS_INHERIT_ID
	/// Mouse buttons and modifier keys the click must have, and no others
	var/list/required_inputs

/**
 * Picks the click this note needs.
 *
 * Difficulty 1 is left only, 2 adds right and 3 adds alt. When middle-click is allowed,
 * 4 adds middle and 5 adds middle with alt. Otherwise 4 and 5 stay on the first three types.
 */
/atom/movable/screen/anvil_note/proc/pick_click_type(difficulty, allow_middle_click = TRUE)
	switch(rand(1, min(difficulty, allow_middle_click ? 5 : 3)))
		if(1)
			required_inputs = list(LEFT_CLICK)
			icon_state = "note"
		if(2)
			required_inputs = list(RIGHT_CLICK)
			icon_state = "note-right"
		if(3)
			if(prob(50))
				required_inputs = list(LEFT_CLICK, ALT_CLICKED)
				icon_state = "note-alt"
			else
				required_inputs = list(RIGHT_CLICK, ALT_CLICKED)
				icon_state = "note-right-alt"
		if(4)
			required_inputs = list(MIDDLE_CLICK)
			icon_state = "note-middle"
		if(5)
			required_inputs = list(MIDDLE_CLICK, ALT_CLICKED)
			icon_state = "note-middle-alt"

/// Returns TRUE if the click used exactly the buttons and keys this note needs
/atom/movable/screen/anvil_note/proc/matches_click(list/modifiers)
	for(var/input in list(LEFT_CLICK, RIGHT_CLICK, MIDDLE_CLICK, ALT_CLICKED, CTRL_CLICKED))
		if(!!LAZYACCESS(modifiers, input) != (input in required_inputs))
			return FALSE
	return TRUE

#undef ANVIL_BASE_NOTES
#undef ANVIL_MAX_DIFFICULTY
#undef ANVIL_HIT_WINDOW
#undef ANVIL_PRECISE_WINDOW
#undef ANVIL_NOTE_GRACE
#undef ANVIL_LEAD_IN
#undef ANVIL_NOTE_START_X
#undef ANVIL_BEAT_X
#undef ANVIL_NOTE_FADE
#undef ANVIL_RELAXED_MAX_DIFFICULTY
#undef ANVIL_RELAXED_WINDOW_BONUS
#undef ANVIL_RELAXED_SPACING_BONUS
#undef ANVIL_NOTE_MISS
#undef ANVIL_NOTE_HIT
#undef ANVIL_NOTE_PRECISE
