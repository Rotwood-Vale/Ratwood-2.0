/*
		Component for clothing that cycles between simple states with changes in basic flags.
		It hooks into attack_right and cycles through states, swapping flags, FOV fields and coverage as needed, then back to the default. Equipping or dropping resets it.
		Note: The component assumes the item's default state (sprite & flags wise) is "ON". IE visor closed, hood on, coif on, mask on etc.
		Make sure to adjust your inv flags & body coverage accordingly.

		1. Define the item in its default state.
		2. Set adjust_states to the states after the default (one type, or a list in click order) and adjust_sound to the toggle sound.
			Subtypes turn it off with adjust_states = null.
		3. Reuse a shared state below, or declare a /datum/clothing_adjust_state subtype next to the item.
			Unset vars are null. icon_state defaults to the item's "[icon_state]_t". A state's sound overrides adjust_sound.
		4. Override on_adjusted(state_type) for side effects; it gets the entered state's type, /datum/clothing_adjust_state/closed for the default.
			Use is_adjusted() to check whether the item is out of its default state.
		States are shared singletons: never change their vars at runtime.

		A helmet with a visor, using a shared state:
			adjust_states = /datum/clothing_adjust_state/visor_raised
			adjust_sound = 'sound/items/visor.ogg'

		The full chain coif, full -> plain coif -> down to the neck, using its own states (see neck.dm):
			adjust_states = list(
				/datum/clothing_adjust_state/full_coif_lowered,
				/datum/clothing_adjust_state/full_coif_neck,
			)
			adjust_sound = 'sound/foley/equip/chain_equip.ogg'

			/datum/clothing_adjust_state/full_coif_lowered
				coverage = NECK|HAIR|EARS|HEAD
				flags_inv = HIDEHAIR
				icon_state = "chaincoif"
*/
/datum/clothing_adjust_state
	///Body coverage zones (For armor) it should have in this state. body_coverage_dynamic will take these.
	var/coverage
	///flags_inv the object will have in this state.
	var/flags_inv
	///flags_cover the object will have in this state. This is NOT armor. This is for covering your mouth for eating / face for identity, etc.
	var/flags_cover
	///The block2add the item is meant to have in this state.
	var/fov
	///Icon state in this state. Null uses the item's "[icon_state]_t".
	var/icon_state
	///Sound played when entering this state. Null uses the item's adjust_sound.
	var/sound

///The item's default look, built per item from its initial vars. Always stage 1.
/datum/clothing_adjust_state/closed

/datum/clothing_adjust_state/closed/New(obj/item/clothing/item)
	coverage = initial(item.body_parts_covered)
	flags_inv = initial(item.flags_inv)
	flags_cover = initial(item.flags_cover)
	fov = initial(item.block2add)
	icon_state = initial(item.icon_state)

///Mask, hood or coif pulled down to the neck.
/datum/clothing_adjust_state/pulled_down
	coverage = NECK

///Face veil lifted. The headcover still hides hair and ears.
/datum/clothing_adjust_state/veil_lifted
	coverage = NECK|HEAD|EARS|HAIR
	flags_inv = HIDEEARS|HIDEHAIR

///Visor up. Hair and ears stay hidden.
/datum/clothing_adjust_state/visor_raised
	coverage = HEAD|EARS|HAIR
	flags_inv = HIDEEARS|HIDEHAIR

///Visor up on a helmet that only hides the ears.
/datum/clothing_adjust_state/visor_raised/ears_hidden
	flags_inv = HIDEEARS

///Visor up on a helmet that only hides the hair.
/datum/clothing_adjust_state/visor_raised/hair_hidden
	flags_inv = HIDEHAIR

///Visor up, with the aventail still covering mouth and neck.
/datum/clothing_adjust_state/visor_raised/aventail
	coverage = HEAD|EARS|HAIR|MOUTH|NECK

/datum/component/adjustable_clothing
	///The item's states in click order. The first is its default look, the rest are shared instances.
	var/list/datum/clothing_adjust_state/states
	///Index of the current state in states. 1 is the default look.
	var/stage = 1
	///Dynamic variable that keeps track of any missing coverage zones and applies them to either applicable state. Do not change this.
	var/flags_removed = NONE
	///One instance per state type, shared by every adjustable item.
	var/static/list/shared_states = list()

/datum/component/adjustable_clothing/Initialize()
	if(!isclothing(parent))
		return COMPONENT_INCOMPATIBLE
	var/obj/item/clothing/C = parent
	RegisterSignal(C, COMSIG_ATOM_ATTACK_RIGHT, PROC_REF(on_attack_right))
	RegisterSignals(C, list(COMSIG_ITEM_EQUIPPED, COMSIG_ITEM_DROPPED), PROC_REF(force_closed))
	states = list(new /datum/clothing_adjust_state/closed(C))
	for(var/state_type in islist(C.adjust_states) ? C.adjust_states : list(C.adjust_states))
		if(!shared_states[state_type])
			shared_states[state_type] = new state_type
		states += shared_states[state_type]

///Right-click: moves to the next state, back to the default after the last, and redraws what changed.
/datum/component/adjustable_clothing/proc/on_attack_right(mob/user)
	var/obj/item/clothing/C = parent
	var/mob/living/carbon/human/H = C.loc
	if(!ishuman(H))
		var/obj/item/clothing/head/hat = C.get_storing_hat()
		H = hat?.loc
		if(!ishuman(H))
			return
	H.rebuild_obscured_flags()
	var/previous_obscured = H.obscured_flags
	set_stage(stage == length(states) ? 1 : stage + 1)
	var/sound = states[stage].sound || C.adjust_sound
	if(sound)
		playsound(C, sound, 50, TRUE, -1)
	C.update_icon()
	C.update_slot_icon()
	H.refresh_obscured(previous_obscured)
	H.update_fov_angles()

//We force it closed to make sure we can't equip an opened item if one IS on the ground somehow.
//We force it closed to make sure an opened item cannot be dropped.
//In both of these cases it's to prevent fringe bugs with coverage.
/datum/component/adjustable_clothing/proc/force_closed(datum/source)
	var/obj/item/clothing/C = parent
	set_stage(1)
	if(ishuman(C.loc))
		var/mob/living/carbon/human/H = C.loc
		H.update_fov_angles()

///Applies states[new_stage] to the item, carrying torn coverage zones across states.
/datum/component/adjustable_clothing/proc/set_stage(new_stage)
	var/obj/item/clothing/C = parent
	var/datum/clothing_adjust_state/leaving = states[stage]
	var/damaged = leaving.coverage & ~C.body_parts_covered_dynamic
	flags_removed = (flags_removed & ~leaving.coverage) | damaged

	stage = new_stage
	var/datum/clothing_adjust_state/entering = states[stage]
	C.body_parts_covered_dynamic = entering.coverage & ~flags_removed
	C.flags_inv = C.adjust_inv_flags(entering.flags_inv)
	C.flags_cover = entering.flags_cover
	C.block2add = entering.fov
	if(stage == 1 && C.snouting)
		C.icon_state = "[entering.icon_state]_snout"
	else
		C.icon_state = entering.icon_state || "[initial(C.icon_state)]_t"
	C.on_adjusted(entering.type)
