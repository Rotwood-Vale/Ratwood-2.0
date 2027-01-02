/// The fullscreen category used for the blind darkness overlay.
#define BLIND_SENSES_SCREEN "blind_senses"
/// How wide the faded edge of the visible circle is, in pixels.
#define BLIND_SENSES_EDGE_BLUR 10
/// The colour of the darkness, a near black with a cold cast that shows faintly inside the circle.
#define BLIND_SENSES_DARKNESS_COLOR "#070a12"
/// How much of the darkness still lies over the circle, from 0 for none to 1 for all, so it reads as sensed rather than seen.
#define BLIND_SENSES_CIRCLE_TINT 0.5
/// Extra tiles of vision while another person leads us by the arm or hand.
#define BLIND_SENSES_LED_BONUS 1
/// The source of the traits this component grants.
#define BLIND_SENSES_TRAIT "blind_senses"
/// How much of the dark still shows inside the circle. Shapes stay clear at night, but night still looks like night.
#define BLIND_SENSES_LIGHTING_ALPHA LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
/// How long an echo outline stays on screen.
#define BLIND_SENSES_ECHO_TIME (2.5 SECONDS)
/// How long an echo takes to fade in.
#define BLIND_SENSES_ECHO_FADE_IN (0.2 SECONDS)
/// Echoes sit on the HUD plane, above all the darkness and overlays on the fullscreen plane, but under the HUD buttons.
#define BLIND_SENSES_ECHO_PLANE HUD_PLANE
/// Below the HUD buttons that share the plane.
#define BLIND_SENSES_ECHO_LAYER (HUD_LAYER - 0.5)
/// The pale colour echoes are drawn in, so they stand out against the darkness.
#define BLIND_SENSES_ECHO_COLOR "#e4ebf7"
/// How strong a wall's echo is next to other things, since a wall fills its whole tile.
#define BLIND_SENSES_WALL_ECHO_STRENGTH 0.45
/// How much a wall's echo is blurred, in pixels, to soften its hard square edges.
#define BLIND_SENSES_WALL_ECHO_BLUR 2
/// Chance to stumble walking down stairs alone, without a staff.
#define BLIND_SENSES_STAIRS_DOWN_CHANCE 35
/// Chance to stumble walking up stairs alone, without a staff.
#define BLIND_SENSES_STAIRS_UP_CHANCE 20
/// The time between touches, so feeling things cannot be spammed.
#define BLIND_SENSES_TOUCH_COOLDOWN (1 SECONDS)
/// How long it takes to feel the shape of someone's bare face.
#define BLIND_SENSES_FACE_TOUCH_TIME (5 SECONDS)
/// Sounds quieter than this, after distance, leave no trace at all.
#define BLIND_SENSES_QUIET_THRESHOLD 8
/// Sounds at least this loud also outline the walls and furniture right around them.
#define BLIND_SENSES_LOUD_THRESHOLD 60
/// Sounds at least this loud outline a wider area around them.
#define BLIND_SENSES_VERY_LOUD_THRESHOLD 85
/// How blurry a silhouette made by sound is, in pixels.
#define BLIND_SENSES_SOUND_BLUR 1.5
/// The loudest a worn or carried item's noise can seem, like heels or a jingling hauberk, so it is no louder than a footstep.
#define BLIND_SENSES_CARRIED_NOISE_CAP 45
/// Most echo images a blind mob is shown at once, so a noisy fight cannot flood their screen.
#define BLIND_SENSES_MAX_ECHOES 60
/// How loud speech counts as, by how it is spoken.
#define BLIND_SENSES_WHISPER_VOLUME 25
#define BLIND_SENSES_SPEECH_VOLUME 55
#define BLIND_SENSES_YELL_VOLUME 90
/// How far speech carries, for working out how loud it is when it reaches us.
#define BLIND_SENSES_SPEECH_RANGE 7
/// How many lines a blind mob must hear someone speak before they know their voice.
#define BLIND_SENSES_LINES_TO_LEARN_VOICE 10
/// How close someone must be for their speech to count as talking to, not overheard.
#define BLIND_SENSES_CONVERSATION_RANGE 4
/// Positions in the hearing args list from /atom/movable/proc/Hear().
#define BLIND_SENSES_HEARING_RADIO_FREQ 5
#define BLIND_SENSES_HEARING_SPANS 6
#define BLIND_SENSES_HEARING_MESSAGE_MODE 7

/**
 * The senses a blind mob uses in place of sight.
 *
 * The screen is black apart from a small circle around the mob, reaching one tile out.
 * Being led by a sighted person, hand in hand or by the arm, widens the circle. Combat mode is not considered being "led".
 * Echoes, such as a staff tapping nearby, briefly outline things beyond the circle.
 * Stairs are risky without a guide or a walking stick.
 * Examining is done by touch: things in reach are felt, anything further cannot be made out.
 * Sounds and speech leave a faint, blurry silhouette of whatever made them. Louder sounds show
 * more of what surrounds them, quiet ones nothing, and the silent stay unseen. Footsteps on
 * stone, wood and tile ring off the walls around the walker.
 * Strangers are heard as their voice type alone, and sensed within the circle by build and bearing, as if hooded. People we know at the start of the round, or have
 * since come to know by talking with them or feeling their face, are named when they speak.
 * The circle is a sense of space, not sight: light and darkness barely matter in it, and flashes do nothing.
 */
/datum/component/blind_senses
	/// The darkness overlay shown to our mob.
	var/atom/movable/screen/fullscreen/blind_senses/darkness
	/// How many tiles out from us we can make out, in every direction.
	var/sense_range = 1
	/// Extra tiles added to the range, such as while being led.
	var/range_bonus = 0
	/// Whether a sighted person is leading us right now.
	var/being_led = FALSE
	/// Floor types hard enough that a footstep on them rings off the walls nearby.
	var/static/list/echoing_floors = list(FOOTSTEP_STONE, FOOTSTEP_WOOD, FOOTSTEP_FLOOR)
	/// Body zones that count as leading when one person grips the other there.
	var/static/list/guiding_zones = list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND)
	/// Echo images currently shown to our client, so they can be cleared if we lose this component.
	var/list/active_echoes = list()
	/// Stops touching from being spammed.
	COOLDOWN_DECLARE(touch_cooldown)
	/// Whether we are partway through feeling someone's face, so a second one cannot start on top of it.
	var/feeling_face = FALSE
	/// Lines heard from each stranger, keyed by real name, counting toward learning their voice.
	var/list/voice_familiarity = list()
	/// Real names of everyone whose face we have traced in full, who we can picture in our mind from then on.
	var/list/traced_faces = list()
	/// Copies of typing indicators drawn above our darkness, keyed by the mob typing.
	var/list/typing_images = list()
	/// The client each typing indicator copy was shown to, keyed by the mob typing, so it comes off the right one.
	var/list/typing_viewers = list()

/datum/component/blind_senses/Initialize()
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE

/datum/component/blind_senses/RegisterWithParent()
	var/mob/living/owner = parent
	RegisterSignal(owner, COMSIG_LIVING_TRAVELED_STAIRS, PROC_REF(on_traveled_stairs))
	RegisterSignal(owner, COMSIG_MOB_PRE_EXAMINATE, PROC_REF(on_pre_examinate))
	RegisterSignal(owner, COMSIG_MOB_HEARD_SOUND, PROC_REF(on_heard_sound))
	RegisterSignal(owner, COMSIG_MOVABLE_HEAR, PROC_REF(on_hear_speech))
	RegisterSignal(owner, COMSIG_MOB_UPDATE_SIGHT, PROC_REF(on_update_sight))
	RegisterSignal(owner, COMSIG_MOB_HOVER_NAME_CHECK, PROC_REF(on_hover_name_check))
	RegisterSignal(owner, COMSIG_MOB_PERCEIVE_NAME, PROC_REF(on_perceive_name))
	RegisterSignal(owner, COMSIG_MOB_PERCEIVE_VISIBLE_MESSAGE, PROC_REF(on_perceive_visible_message))
	RegisterSignal(owner, COMSIG_MOB_PERCEIVE_AUDIBLE_MESSAGE, PROC_REF(on_perceive_audible_message))
	RegisterSignal(owner, COMSIG_MOVABLE_PERCEIVE_SPEAKER_NAME, PROC_REF(on_perceive_speaker_name))
	RegisterSignal(owner, COMSIG_MOB_SENSE_ECHOES, PROC_REF(on_sense_echoes))
	RegisterSignal(owner, COMSIG_MOB_SENSE_TYPING, PROC_REF(on_sense_typing))
	ADD_TRAIT(owner, TRAIT_NOFLASH, BLIND_SENSES_TRAIT)
	ADD_TRAIT(owner, TRAIT_BLIND_SENSES, BLIND_SENSES_TRAIT)
	// A blindfold or hurt eyes would otherwise black out the screen we replace.
	owner.update_blindness()
	owner.update_sight()
	darkness = owner.overlay_fullscreen(BLIND_SENSES_SCREEN, /atom/movable/screen/fullscreen/blind_senses)
	update_vision()
	// Grabs send no signal to both sides when they start or end, so leading is checked on a slow tick.
	START_PROCESSING(SSprocessing, src)

/datum/component/blind_senses/UnregisterFromParent()
	var/mob/living/owner = parent
	STOP_PROCESSING(SSprocessing, src)
	UnregisterSignal(owner, list(
		COMSIG_LIVING_TRAVELED_STAIRS,
		COMSIG_MOB_PRE_EXAMINATE,
		COMSIG_MOB_HEARD_SOUND,
		COMSIG_MOVABLE_HEAR,
		COMSIG_MOB_UPDATE_SIGHT,
		COMSIG_MOB_HOVER_NAME_CHECK,
		COMSIG_MOB_PERCEIVE_NAME,
		COMSIG_MOB_PERCEIVE_VISIBLE_MESSAGE,
		COMSIG_MOB_PERCEIVE_AUDIBLE_MESSAGE,
		COMSIG_MOVABLE_PERCEIVE_SPEAKER_NAME,
		COMSIG_MOB_SENSE_ECHOES,
		COMSIG_MOB_SENSE_TYPING,
	))
	REMOVE_TRAIT(owner, TRAIT_NOFLASH, BLIND_SENSES_TRAIT)
	REMOVE_TRAIT(owner, TRAIT_BLIND_SENSES, BLIND_SENSES_TRAIT)
	owner.update_blindness()
	owner.update_sight()
	owner.clear_fullscreen(BLIND_SENSES_SCREEN)
	darkness = null
	clear_all_echoes()
	clear_all_typing()

/datum/component/blind_senses/Destroy(force, silent)
	// UnregisterFromParent() is skipped when our parent is deleted, so processing is stopped here as well.
	STOP_PROCESSING(SSprocessing, src)
	clear_all_echoes()
	clear_all_typing()
	return ..()

/// Clears every echo still showing from every client, since the timers that would have faded them die with us.
/datum/component/blind_senses/proc/clear_all_echoes()
	if(!length(active_echoes))
		return
	for(var/client/viewer_client in GLOB.clients)
		viewer_client.images -= active_echoes
	active_echoes.Cut()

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
	if(HAS_TRAIT(other_person, TRAIT_BLIND_SENSES) || HAS_TRAIT(other_person, TRAIT_BLIND) || other_person.eye_blind)
		return FALSE
	return TRUE

/// Starts or stops being led, widening or narrowing vision to match.
/datum/component/blind_senses/proc/set_being_led(now_led)
	var/mob/living/owner = parent
	being_led = now_led
	range_bonus = being_led ? BLIND_SENSES_LED_BONUS : 0
	update_vision()
	if(being_led)
		to_chat(owner, span_notice("Someone guides me along. The way ahead feels a little clearer."))
	else
		to_chat(owner, span_notice("I am on my own again."))

/// Lets us make out shapes in the dark. Everything outside the circle is black anyway, so this only reaches inside it.
/datum/component/blind_senses/proc/on_update_sight(datum/source)
	SIGNAL_HANDLER
	var/mob/living/owner = parent
	owner.lighting_alpha = min(owner.lighting_alpha, BLIND_SENSES_LIGHTING_ALPHA)
	owner.see_in_dark = max(owner.see_in_dark, 8)

/// Resizes the visible circle to our current range.
/datum/component/blind_senses/proc/update_vision()
	if(QDELETED(darkness))
		return
	darkness.set_radius(sense_range + range_bonus)

/// Returns TRUE if the turf lies inside the circle we can make out, the same shape the darkness overlay cuts.
/datum/component/blind_senses/proc/can_see_turf(turf/target_turf)
	var/mob/living/owner = parent
	var/turf/owner_turf = get_turf(owner)
	if(!target_turf || !owner_turf || target_turf.z != owner_turf.z)
		return FALSE
	var/x_offset = target_turf.x - owner_turf.x
	var/y_offset = target_turf.y - owner_turf.y
	// The extra half tile matches the overlay, which keeps the outermost tiles inside the circle.
	var/reach = sense_range + range_bonus + 0.5
	return (x_offset ** 2 + y_offset ** 2) <= reach ** 2

/// Returns TRUE if our mob holds a staff or anything else it can feel its way with.
/datum/component/blind_senses/proc/holds_walking_stick()
	var/mob/living/owner = parent
	for(var/obj/item/held in owner.held_items)
		if(held.walking_stick)
			return TRUE
	return FALSE

/// Walking stairs alone and empty-handed risks a stumble, worse going down than up.
/datum/component/blind_senses/proc/on_traveled_stairs(datum/source, going_up)
	SIGNAL_HANDLER
	var/mob/living/owner = parent
	if(owner.stat != CONSCIOUS || being_led || holds_walking_stick())
		return
	if(!prob(going_up ? BLIND_SENSES_STAIRS_UP_CHANCE : BLIND_SENSES_STAIRS_DOWN_CHANCE))
		return
	// Damage and knockdown can lead to emotes and other procs that sleep, which a signal handler must not do.
	INVOKE_ASYNC(src, PROC_REF(stumble_on_stairs), going_up)

/// Trips our mob on the stairs: a caught foot going up, a fall going down.
/datum/component/blind_senses/proc/stumble_on_stairs(going_up)
	var/mob/living/owner = parent
	if(QDELETED(owner))
		return
	if(going_up)
		owner.visible_message(span_warning("[owner] catches [owner.p_their()] foot on a step."), \
			span_warning("I catch my foot on a step I did not expect."))
		owner.stamina_add(15)
		owner.Immobilize(1 SECONDS)
		return
	owner.visible_message(span_warning("[owner] misses a step and stumbles down the stairs!"), \
		span_warning("I miss a step and stumble down!"))
	owner.Knockdown(2 SECONDS)
	owner.apply_damage(5, BRUTE, pick(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG))

/**
 * Replaces examining with touch. Our own body and whatever we carry are known by heart and examine as normal,
 * and so do HUD elements like alerts, which have no place in the world to touch.
 */
/datum/component/blind_senses/proc/on_pre_examinate(datum/source, atom/target)
	SIGNAL_HANDLER
	var/mob/living/owner = parent
	if(owner.stat != CONSCIOUS || target == owner || !get_turf(target) || is_carried(target))
		return NONE
	// A face we have traced is remembered, so whoever wears it can be pictured from anywhere in our circle.
	if(!owner.Adjacent(target) && remembers_face(target) && can_see_turf(get_turf(target)))
		var/mob/living/carbon/human/remembered = target
		to_chat(owner, span_notice("I know [remembered.real_name] by the shape of [remembered.p_their()] face."))
		offer_examine_panel(remembered)
		return COMPONENT_DENY_EXAMINATE
	if(!owner.Adjacent(target))
		to_chat(owner, span_warning("I cannot make that out from here. I would have to touch it."))
		return COMPONENT_DENY_EXAMINATE
	if(COOLDOWN_FINISHED(src, touch_cooldown))
		COOLDOWN_START(src, touch_cooldown, BLIND_SENSES_TOUCH_COOLDOWN)
		// Feeling a face takes a moment, which a signal handler cannot wait out.
		INVOKE_ASYNC(src, PROC_REF(touch), target)
	return COMPONENT_DENY_EXAMINATE

/// Returns TRUE if the target is somewhere on our person, however deep in our bags.
/datum/component/blind_senses/proc/is_carried(atom/target)
	for(var/atom/container = target.loc; container && !isturf(container); container = container.loc)
		if(container == parent)
			return TRUE
	return FALSE

/// Feels the target by hand, telling our mob what it is like. Anything in reach is already within the circle, so it needs no echo.
/datum/component/blind_senses/proc/touch(atom/target)
	var/mob/living/owner = parent
	var/mob/living/carbon/human/face_owner
	if(ishuman(target) && check_zone(owner.zone_selected) == BODY_ZONE_HEAD)
		var/mob/living/carbon/human/touched_human = target
		if(face_is_covered(touched_human))
			to_chat(owner, span_warning("Something covers [touched_human.p_their()] face. I cannot feel it."))
			return
		face_owner = touched_human
	// Tracing a bare face takes a few moments, and the person being felt knows it is happening.
	if(face_owner)
		if(feeling_face)
			return
		feeling_face = TRUE
		// A fabled lover cannot help but linger a little.
		if(HAS_TRAIT(owner, TRAIT_GOODLOVER))
			to_chat(face_owner, span_love("[owner]'s fingertips wander slowly along my jaw and brush across my lips, lingering far longer than they need to..."))
		else
			to_chat(face_owner, span_warning("[owner]'s fingers press and trace across my face."))
		to_chat(owner, span_notice("I trace the shape of [face_owner.p_their()] face..."))
		var/finished = do_after(owner, BLIND_SENSES_FACE_TOUCH_TIME, target = face_owner)
		feeling_face = FALSE
		if(QDELETED(src))
			return
		if(!finished || QDELETED(face_owner))
			to_chat(owner, span_warning("I lose the shape of the face."))
			return
	var/description = target.get_touch_description(owner)
	// A face we already know is recognised by touch.
	if(face_owner && knows_person(face_owner))
		description += " It is [face_owner.real_name]."
	if(isliving(target))
		owner.visible_message(span_notice("[owner] feels [target]'s [parse_zone(owner.zone_selected)]."), span_notice(description))
	else
		owner.visible_message(span_notice("[owner] runs [owner.p_their()] hands over [target]."), span_notice(description))
	if(face_owner && owner.mind && !knows_person(face_owner))
		learn_person(face_owner, "I commit the shape of [face_owner.real_name]'s face to memory.")
	// A face felt in full is remembered from then on.
	if(face_owner)
		traced_faces |= face_owner.real_name
	// Touching someone whose face we remember lets us picture them, which is how the blind reach the examine panel. I can picture them in my mind palace...where all the mind goblins are...
	if(remembers_face(target))
		offer_examine_panel(target)

/// Returns TRUE if the target is a person whose face we have traced in full, and whose face is bare enough now to know them by.
/datum/component/blind_senses/proc/remembers_face(atom/target)
	if(!ishuman(target))
		return FALSE
	var/mob/living/carbon/human/person = target
	return (person.real_name in traced_faces) && !face_is_covered(person)

/// Returns TRUE if a mask or hood hides the person's face.
/datum/component/blind_senses/proc/face_is_covered(mob/living/carbon/human/person)
	return (person.wear_mask && (person.wear_mask.flags_inv & HIDEFACE)) || (person.head && (person.head.flags_inv & HIDEFACE))

/// Gives us a link to picture the person in our mind, opening their examine panel, if they have anything to show in it.
/datum/component/blind_senses/proc/offer_examine_panel(mob/living/carbon/human/person)
	if(!(person.flavortext || person.headshot_link || person.ooc_notes || person.nsfwflavortext || person.erpprefs))
		return
	to_chat(parent, span_notice("<a href='?src=[REF(person)];task=view_headshot;'>Picture [person.p_them()] in my mind</a>"))

/// A sound reached us: work out how loud it was here and picture whatever made it.
/datum/component/blind_senses/proc/on_heard_sound(datum/source, atom/sound_source, turf/sound_turf, volume, max_distance, muffled)
	SIGNAL_HANDLER
	var/mob/living/owner = parent
	if(!sound_turf || sound_turf.z != owner.z || !max_distance)
		return
	var/loudness = volume * max(0, 1 - get_dist(owner, sound_turf) / max_distance)
	// Through a wall we can tell something is there, but not much of it.
	if(muffled)
		loudness *= 0.5
	sense_noise(sound_source, sound_turf, loudness)

/// Someone spoke within earshot: their voice gives away where they stand.
/datum/component/blind_senses/proc/on_hear_speech(datum/source, list/hearing_args)
	SIGNAL_HANDLER
	var/mob/living/owner = parent
	var/atom/movable/speaker = hearing_args[HEARING_SPEAKER]
	// A voice from a distant scrying or message has no place in the room to point to.
	if(!speaker || speaker == owner || hearing_args[BLIND_SENSES_HEARING_RADIO_FREQ])
		return
	var/turf/speaker_turf = get_turf(speaker)
	if(!speaker_turf || speaker_turf.z != owner.z)
		return
	var/volume = BLIND_SENSES_SPEECH_VOLUME
	var/list/spans = hearing_args[BLIND_SENSES_HEARING_SPANS]
	if(hearing_args[BLIND_SENSES_HEARING_MESSAGE_MODE] == MODE_WHISPER)
		volume = BLIND_SENSES_WHISPER_VOLUME
	else if(islist(spans) && (SPAN_YELL in spans))
		volume = BLIND_SENSES_YELL_VOLUME
	var/loudness = volume * max(0, 1 - get_dist(owner, speaker_turf) / BLIND_SENSES_SPEECH_RANGE)
	sense_noise(speaker, speaker_turf, loudness)
	if(ishuman(speaker))
		listen_to_voice(speaker)

/// Returns TRUE if we know who this person is.
/datum/component/blind_senses/proc/knows_person(mob/living/carbon/human/person)
	var/mob/living/owner = parent
	return !!(owner.mind && owner.mind.known_people[person.real_name])

/// Returns TRUE if we can put a name to this person's voice. A disguised voice fools us like anyone else.
/datum/component/blind_senses/proc/recognizes_voice(mob/living/carbon/human/speaker)
	if(speaker.GetSpecialVoice())
		return FALSE
	return knows_person(speaker)

/**
 * Swaps a stranger's name in a heard message, such as an audible emote, for their voice type.
 *
 * Only people whose voice we know keep their name, the same as in speech.
 */
/datum/component/blind_senses/proc/hide_stranger_name(message, atom/source)
	if(!ishuman(source) || source == parent || !message)
		return message
	var/mob/living/carbon/human/stranger = source
	if(recognizes_voice(stranger))
		return message
	return replacetextEx(message, "[stranger]", stranger.get_alt_name(TRUE))

/**
 * Returns the name a stranger shows as within our circle: their build and bearing, as with someone hooded.
 *
 * Returns null for anyone we know, who keeps their usual name.
 */
/datum/component/blind_senses/proc/get_stranger_look(atom/source)
	if(!ishuman(source) || source == parent)
		return null
	var/mob/living/carbon/human/stranger = source
	if(knows_person(stranger))
		return null
	return stranger.get_descriptor_name()

/// Swaps a stranger's name in a message we sense within our circle, such as a visible emote, for their build and bearing.
/datum/component/blind_senses/proc/hide_stranger_look(message, atom/source)
	var/stranger_look = get_stranger_look(source)
	if(!stranger_look || !message)
		return message
	return replacetextEx(message, "[source]", stranger_look)

/// Hides the hover name of anything outside our circle. HUD elements and the things we carry have no place in the dark to hide.
/datum/component/blind_senses/proc/on_hover_name_check(datum/source, atom/hovered)
	SIGNAL_HANDLER
	var/turf/hovered_turf = get_turf(hovered)
	if(!hovered_turf || is_carried(hovered) || can_see_turf(hovered_turf))
		return NONE
	return COMPONENT_HIDE_HOVER_NAME

/// Names a stranger's hover text by their build and bearing.
/datum/component/blind_senses/proc/on_perceive_name(datum/source, atom/target, name_pointer)
	SIGNAL_HANDLER
	var/stranger_look = get_stranger_look(target)
	if(!stranger_look)
		return NONE
	*name_pointer = stranger_look
	return COMPONENT_NAME_PERCEIVED

/**
 * Rewords a visible message for us.
 *
 * Anything outside our circle is only heard, with strangers named by voice. Inside it, strangers are named by their build and bearing.
 */
/datum/component/blind_senses/proc/on_perceive_visible_message(datum/source, atom/message_source, turf/source_turf, message_pointer, blind_message_pointer)
	SIGNAL_HANDLER
	*blind_message_pointer = hide_stranger_name(*blind_message_pointer, message_source)
	if(!can_see_turf(source_turf))
		return COMPONENT_PERCEIVE_HEARD_ONLY
	*message_pointer = hide_stranger_look(*message_pointer, message_source)
	return NONE

/// Names a stranger by their voice in a message we hear, such as a laugh or a cough.
/datum/component/blind_senses/proc/on_perceive_audible_message(datum/source, atom/message_source, message_pointer)
	SIGNAL_HANDLER
	*message_pointer = hide_stranger_name(*message_pointer, message_source)

/// Names a stranger who speaks by their voice type, unless we know whose voice it is.
/datum/component/blind_senses/proc/on_perceive_speaker_name(datum/source, atom/movable/speaker, radio_freq, name_pointer)
	SIGNAL_HANDLER
	// A voice over a distance carries no place in the room, and is named as usual.
	if(radio_freq || !ishuman(speaker) || speaker == parent)
		return
	var/mob/living/carbon/human/stranger = speaker
	if(recognizes_voice(stranger))
		return
	*name_pointer = stranger.get_alt_name(TRUE)

/// Something nearby was tapped, poked or otherwise made to answer: show what it outlined.
/datum/component/blind_senses/proc/on_sense_echoes(datum/source, list/echoes)
	SIGNAL_HANDLER
	show_echoes(echoes)

/// Someone in view started typing: show their typing indicator above our darkness until they stop.
/datum/component/blind_senses/proc/on_sense_typing(datum/source, mob/typer, mutable_appearance/indicator)
	SIGNAL_HANDLER
	var/mob/living/owner = parent
	if(!owner.client || typing_images[typer])
		return
	var/image/typing_copy = image(null, typer)
	typing_copy.appearance = indicator
	typing_copy.plane = BLIND_SENSES_ECHO_PLANE
	typing_copy.layer = BLIND_SENSES_ECHO_LAYER
	typing_copy.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	owner.client.images += typing_copy
	typing_images[typer] = typing_copy
	typing_viewers[typer] = owner.client
	RegisterSignals(typer, list(COMSIG_MOB_TYPING_INDICATOR_CLEARED, COMSIG_PARENT_QDELETING), PROC_REF(on_typing_cleared))

/// Someone we showed typing has stopped or is gone: take their indicator back off the client it was shown to.
/datum/component/blind_senses/proc/on_typing_cleared(mob/typer)
	SIGNAL_HANDLER
	UnregisterSignal(typer, list(COMSIG_MOB_TYPING_INDICATOR_CLEARED, COMSIG_PARENT_QDELETING))
	var/client/viewer_client = typing_viewers[typer]
	viewer_client?.images -= typing_images[typer]
	typing_images -= typer
	typing_viewers -= typer

/// Takes every typing indicator copy off, for when we lose this component.
/datum/component/blind_senses/proc/clear_all_typing()
	for(var/mob/typer as anything in typing_images.Copy())
		on_typing_cleared(typer)

/// Hearing a stranger speak up close counts toward learning their voice.
/datum/component/blind_senses/proc/listen_to_voice(mob/living/carbon/human/speaker)
	var/mob/living/owner = parent
	if(!owner.mind || speaker.GetSpecialVoice() || knows_person(speaker))
		return
	if(get_dist(owner, speaker) > BLIND_SENSES_CONVERSATION_RANGE)
		return
	var/lines_heard = (voice_familiarity[speaker.real_name] || 0) + 1
	if(lines_heard < BLIND_SENSES_LINES_TO_LEARN_VOICE)
		voice_familiarity[speaker.real_name] = lines_heard
		return
	learn_person(speaker, "I know [speaker.real_name]'s voice well enough now.")

/// Adds the person to those we know, so we can name them by voice from now on.
/datum/component/blind_senses/proc/learn_person(mob/living/carbon/human/person, message)
	var/mob/living/owner = parent
	voice_familiarity -= person.real_name
	owner.mind.i_know_person(person)
	to_chat(owner, span_notice(message))

/**
 * Pictures a noise of the given loudness, as it reached us.
 *
 * Whatever made the noise shows as a blurry silhouette, fainter the quieter it was.
 * Loud noises also outline the walls and furniture around them, very loud ones further out.
 */
/datum/component/blind_senses/proc/sense_noise(atom/noise_source, turf/noise_turf, loudness)
	var/mob/living/owner = parent
	if(loudness < BLIND_SENSES_QUIET_THRESHOLD || owner.stat != CONSCIOUS || !owner.client || !owner.can_hear())
		return
	if(length(active_echoes) >= BLIND_SENSES_MAX_ECHOES)
		return
	var/atom/movable/noise_maker = find_noise_maker(noise_source, noise_turf)
	// Our own footsteps and voice tell us nothing new.
	if(noise_maker == owner)
		return
	// Footsteps play on the tile, and heels or armour play from what is worn. Both are the noise of someone walking.
	var/is_carried_noise = ismovable(noise_source) && !isturf(noise_source.loc)
	var/is_walking_noise = is_carried_noise || (isturf(noise_source) && isliving(noise_maker))
	// Something worn or carried is never louder to us than a footstep, however loud it was made.
	if(is_carried_noise)
		loudness = min(loudness, BLIND_SENSES_CARRIED_NOISE_CAP)
	var/peak_alpha = clamp(round(loudness * 2.5), 50, 220)
	var/list/echoes = list()
	if(noise_maker && !noise_maker.invisibility)
		echoes += build_blind_echo(noise_maker, peak_alpha, BLIND_SENSES_SOUND_BLUR)

	var/reveal_radius = 0
	if(loudness >= BLIND_SENSES_VERY_LOUD_THRESHOLD)
		reveal_radius = 2
	else if(loudness >= BLIND_SENSES_LOUD_THRESHOLD)
		reveal_radius = 1
	else if(is_walking_noise && is_echoing_floor(get_turf(noise_maker)))
		reveal_radius = 1
	if(reveal_radius)
		// The surroundings bounce the noise back more faintly than its source.
		var/surround_alpha = round(peak_alpha * 0.6)
		for(var/turf/nearby_turf in range(reveal_radius, noise_turf))
			if(isclosedturf(nearby_turf) || nearby_turf.density)
				echoes += build_blind_echo(nearby_turf, surround_alpha, BLIND_SENSES_SOUND_BLUR)
				continue
			for(var/obj/structure/nearby_structure in nearby_turf)
				if(nearby_structure.density && !nearby_structure.invisibility)
					echoes += build_blind_echo(nearby_structure, surround_alpha, BLIND_SENSES_SOUND_BLUR)
	show_echoes(echoes)

/// Returns TRUE if the floor is hard enough for footsteps on it to ring off the walls nearby.
/datum/component/blind_senses/proc/is_echoing_floor(turf/open/floor)
	if(!istype(floor))
		return FALSE
	return (floor.footstep in echoing_floors) || floor.barefootstep == FOOTSTEP_HARD_BAREFOOT

/// Finds what made a noise: the outermost thing holding the source, or for a sound played on a tile, whoever stands there.
/datum/component/blind_senses/proc/find_noise_maker(atom/noise_source, turf/noise_turf)
	if(ismovable(noise_source))
		return get_atom_on_turf(noise_source)
	// Footsteps and the like play on the tile, not the walker.
	for(var/mob/living/stander in noise_turf)
		if(stander != parent)
			return stander
	if(locate(parent) in noise_turf)
		return parent
	return null

/// Shows echo outlines to our client for a moment, if we are awake to notice them.
/datum/component/blind_senses/proc/show_echoes(list/echoes)
	var/mob/living/owner = parent
	if(!owner.client || owner.stat != CONSCIOUS || !length(echoes))
		return
	if(length(active_echoes) >= BLIND_SENSES_MAX_ECHOES)
		return
	owner.client.images |= echoes
	active_echoes |= echoes
	// The client is passed along, so the echoes still come off it if we ghost or swap bodies before they fade.
	addtimer(CALLBACK(src, PROC_REF(clear_echoes), echoes, owner.client), BLIND_SENSES_ECHO_TIME)

/// Takes faded echo outlines off the client they were shown to.
/datum/component/blind_senses/proc/clear_echoes(list/echoes, client/viewer_client)
	viewer_client?.images -= echoes
	active_echoes -= echoes

/**
 * Builds a pale silhouette of the target, drawn above the blind darkness.
 *
 * The image copies the target's shape and fills it with one pale colour, so it stands
 * out against the darkness, then fades in and out on its own. A blur softens it, for
 * things known only by the noise they make.
 */
/proc/build_blind_echo(atom/target, peak_alpha = 170, blur_size = 0)
	// Walls fill their whole tile, so they are drawn fainter and softer to keep a run of them from glaring.
	if(isturf(target))
		peak_alpha = round(peak_alpha * BLIND_SENSES_WALL_ECHO_STRENGTH)
		blur_size = max(blur_size, BLIND_SENSES_WALL_ECHO_BLUR)
	// Turns every pixel the pale echo colour while keeping its transparency, so only the shape remains.
	var/static/list/silhouette_matrix
	if(!silhouette_matrix)
		var/list/echo_rgb = rgb2num(BLIND_SENSES_ECHO_COLOR)
		silhouette_matrix = list(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, echo_rgb[1] / 255, echo_rgb[2] / 255, echo_rgb[3] / 255, 0)
	var/image/echo = image(null, target)
	echo.appearance = target.appearance
	echo.plane = BLIND_SENSES_ECHO_PLANE
	echo.layer = BLIND_SENSES_ECHO_LAYER
	echo.color = silhouette_matrix
	echo.alpha = 0
	echo.appearance_flags |= KEEP_TOGETHER
	echo.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	echo.filters = null
	if(blur_size)
		echo.filters += filter(type = "blur", size = blur_size)
	animate(echo, alpha = peak_alpha, time = BLIND_SENSES_ECHO_FADE_IN)
	animate(alpha = 0, time = BLIND_SENSES_ECHO_TIME - BLIND_SENSES_ECHO_FADE_IN, easing = SINE_EASING | EASE_IN)
	return echo

/// Shows the echoes to every blind mob within hearing range of the source that can still hear.
/proc/broadcast_blind_echoes(atom/source, list/echoes, hearing_range)
	if(!length(echoes))
		return
	for(var/mob/living/listener in get_hearers_in_view(hearing_range, source))
		if(!HAS_TRAIT(listener, TRAIT_BLIND_SENSES) || !listener.can_hear())
			continue
		SEND_SIGNAL(listener, COMSIG_MOB_SENSE_ECHOES, echoes)

/**
 * A black screen with a soft circle cut out of its middle.
 *
 * The circle is an inverted alpha mask, so changing its size only swaps
 * the mask icon. Mask icons are built once per size and shared by every blind mob.
 * The soft edge is drawn into the mask itself. A blur filter would also fade the
 * darkness at the screen's borders, and drawing the darkness past them instead
 * makes BYOND shrink the whole map to fit it.
 */
/atom/movable/screen/fullscreen/blind_senses
	icon = null
	icon_state = null
	screen_loc = "CENTER-7,CENTER-7"
	layer = BLIND_LAYER
	plane = FULLSCREEN_PLANE
	color = BLIND_SENSES_DARKNESS_COLOR
	/// Tiles visible out from the mob in every direction.
	var/radius_tiles = 0
	/// The plain square that gets darkened and masked, shared by every instance.
	var/static/icon/darkness_icon
	/// The icon state name of darkness_icon.
	var/static/darkness_state
	/// Circle mask icons, keyed by "[half_width]x[half_height]" in pixels.
	var/static/list/mask_cache = list()

/atom/movable/screen/fullscreen/blind_senses/Initialize(mapload)
	. = ..()
	if(!darkness_icon)
		darkness_icon = icon('icons/mob/screen_gen.dmi', "flash", SOUTH, 1)
		darkness_icon.Scale(FULLSCREEN_OVERLAY_RESOLUTION_X * world.icon_size, FULLSCREEN_OVERLAY_RESOLUTION_Y * world.icon_size)
		darkness_state = icon_states(darkness_icon)[1]
	icon = darkness_icon

/atom/movable/screen/fullscreen/blind_senses/update_for_view(client_view)
	if(view == client_view)
		return
	view = client_view
	var/list/actual_view = getviewsize(client_view)
	transform = matrix(actual_view[1] / FULLSCREEN_OVERLAY_RESOLUTION_X, 0, 0, 0, actual_view[2] / FULLSCREEN_OVERLAY_RESOLUTION_Y, 0)
	// The mask is drawn before the transform, so it has to be rebuilt to keep its size on screen.
	apply_mask()

/// Sets how far the mob can see, then recuts the circle.
/atom/movable/screen/fullscreen/blind_senses/proc/set_radius(new_radius_tiles)
	radius_tiles = new_radius_tiles
	// overlay_fullscreen() resets icon_state after creation, so it is restored here.
	icon_state = darkness_state
	apply_mask()

/// Cuts the circle for the current radius and view size.
/atom/movable/screen/fullscreen/blind_senses/proc/apply_mask()
	var/list/actual_view = getviewsize(view)
	var/scale_x = actual_view[1] / FULLSCREEN_OVERLAY_RESOLUTION_X
	var/scale_y = actual_view[2] / FULLSCREEN_OVERLAY_RESOLUTION_Y
	// The overlay is stretched to fit the view, which may not be square, so the mask is drawn squashed to come out round on screen.
	// The extra half tile keeps the outermost visible tiles fully inside the circle, and half the soft edge sits outside it.
	var/half_width = round((radius_tiles + 0.5) * world.icon_size / scale_x + BLIND_SENSES_EDGE_BLUR / 2)
	var/half_height = round((radius_tiles + 0.5) * world.icon_size / scale_y + BLIND_SENSES_EDGE_BLUR / 2)
	add_filter("vision_circle", 1, alpha_mask_filter(icon = get_circle_mask(half_width, half_height), flags = MASK_INVERSE))

/**
 * Returns a circle mask icon of the given half sizes in pixels, building and caching it if needed.
 *
 * The circle is drawn as rings from the outside in, each a little more solid than the last,
 * which fades its edge. Even the middle stops short of solid, leaving a haze of the darkness over it.
 */
/atom/movable/screen/fullscreen/blind_senses/proc/get_circle_mask(half_width, half_height)
	var/cache_key = "[half_width]x[half_height]"
	if(mask_cache[cache_key])
		return mask_cache[cache_key]
	var/icon/mask = icon('icons/mob/screen_gen.dmi', "flash", SOUTH, 1)
	mask.Scale(half_width * 2, half_height * 2)
	mask.DrawBox(null, 1, 1, half_width * 2, half_height * 2)
	var/full_alpha = round(255 * (1 - BLIND_SENSES_CIRCLE_TINT))
	for(var/ring in 1 to BLIND_SENSES_EDGE_BLUR)
		var/inset = ring - 1
		var/ring_half_width = half_width - inset
		var/ring_half_height = half_height - inset
		if(ring_half_width < 1 || ring_half_height < 1)
			break
		var/ring_color = rgb(255, 255, 255, round(full_alpha * ring / BLIND_SENSES_EDGE_BLUR))
		for(var/row in 1 to half_height * 2)
			// How far this row sits from the middle, against the ring's own height.
			var/row_offset = abs(row - 0.5 - half_height) / ring_half_height
			if(row_offset >= 1)
				continue
			var/span = round(ring_half_width * sqrt(1 - row_offset * row_offset))
			if(span < 1)
				continue
			mask.DrawBox(ring_color, half_width - span + 1, row, half_width + span, row)
	mask_cache[cache_key] = mask
	return mask

#undef BLIND_SENSES_SCREEN
#undef BLIND_SENSES_EDGE_BLUR
#undef BLIND_SENSES_DARKNESS_COLOR
#undef BLIND_SENSES_CIRCLE_TINT
#undef BLIND_SENSES_LED_BONUS
#undef BLIND_SENSES_TRAIT
#undef BLIND_SENSES_LIGHTING_ALPHA
#undef BLIND_SENSES_ECHO_TIME
#undef BLIND_SENSES_ECHO_FADE_IN
#undef BLIND_SENSES_ECHO_PLANE
#undef BLIND_SENSES_ECHO_LAYER
#undef BLIND_SENSES_ECHO_COLOR
#undef BLIND_SENSES_WALL_ECHO_STRENGTH
#undef BLIND_SENSES_WALL_ECHO_BLUR
#undef BLIND_SENSES_STAIRS_DOWN_CHANCE
#undef BLIND_SENSES_STAIRS_UP_CHANCE
#undef BLIND_SENSES_TOUCH_COOLDOWN
#undef BLIND_SENSES_FACE_TOUCH_TIME
#undef BLIND_SENSES_QUIET_THRESHOLD
#undef BLIND_SENSES_LOUD_THRESHOLD
#undef BLIND_SENSES_VERY_LOUD_THRESHOLD
#undef BLIND_SENSES_SOUND_BLUR
#undef BLIND_SENSES_MAX_ECHOES
#undef BLIND_SENSES_CARRIED_NOISE_CAP
#undef BLIND_SENSES_WHISPER_VOLUME
#undef BLIND_SENSES_SPEECH_VOLUME
#undef BLIND_SENSES_YELL_VOLUME
#undef BLIND_SENSES_SPEECH_RANGE
#undef BLIND_SENSES_LINES_TO_LEARN_VOICE
#undef BLIND_SENSES_CONVERSATION_RANGE
#undef BLIND_SENSES_HEARING_RADIO_FREQ
#undef BLIND_SENSES_HEARING_SPANS
#undef BLIND_SENSES_HEARING_MESSAGE_MODE
