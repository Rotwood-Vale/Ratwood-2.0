/*
		Component used in place of AdjustClothes() proc where it's meant to cycle between simple states with changes in basic flags.
		It hooks into attack_right and cycles through states, swapping flags, FOV fields and coverage as needed, then back to the default. Equipping or dropping resets it.
		Note: The component assumes the item's default state (sprite & flags wise) is "ON". IE visor closed, hood on, coif on, mask on etc.
		Make sure to adjust your inv flags & body coverage accordingly.

		1. Define the item in its default state and set adjustable = CAN_CADJUST.
		2. Add the component in ComponentInitialize(). Args: the states after the default in click order, toggle sound (or null), worn slots to redraw.
		3. Reuse a shared state below, or declare a /datum/clothing_adjust_state subtype next to the item.
			Unset vars are null. icon_state defaults to the item's "[icon_state]_t".
		States are shared singletons: never change their vars at runtime.

		A helmet with a visor, using a shared state:
			AddComponent(/datum/component/adjustable_clothing, list(/datum/clothing_adjust_state/visor_raised), 'sound/items/visor.ogg', UPD_HEAD)

		The full chain coif, full -> plain coif -> down to the neck, using its own states (see neck.dm):
			AddComponent(/datum/component/adjustable_clothing, list(
				/datum/clothing_adjust_state/full_coif_lowered,
				/datum/clothing_adjust_state/full_coif_neck,
			), 'sound/foley/equip/chain_equip.ogg', UPD_HEAD|UPD_MASK|UPD_NECK)

			/datum/clothing_adjust_state/full_coif_lowered
				coverage = NECK|HAIR|EARS|HEAD
				flags_inv = HIDEHAIR
				icon_state = "chaincoif"
*/
#define UPD_HEAD (1 << 0)
#define UPD_MASK (1 << 1)
#define UPD_NECK (1 << 2)

/datum/clothing_adjust_state
	///Body coverage zones (For armor) it should have in this state. body_coverage_dynamic will take these.
	var/coverage
	///flags_inv the object will have in this state.
	var/flags_inv
	///flags_cover the object will have in this state. This is NOT armor. This is for covering your mouth for eating / face for identity, etc.
	var/flags_cover
	///The block2add the item is meant to have in this state.
	var/fov
	var/icon_state

/datum/clothing_adjust_state/closed/New(obj/item/clothing/item)
	coverage = initial(item.body_parts_covered)
	flags_inv = initial(item.flags_inv)
	flags_cover = initial(item.flags_cover)
	fov = initial(item.block2add)
	icon_state = initial(item.icon_state)

/datum/clothing_adjust_state/pulled_down
	coverage = NECK

/datum/clothing_adjust_state/veil_lifted
	coverage = NECK|HEAD|EARS|HAIR
	flags_inv = HIDEEARS|HIDEHAIR

/datum/clothing_adjust_state/visor_raised
	coverage = HEAD|EARS|HAIR
	flags_inv = HIDEEARS|HIDEHAIR

/datum/clothing_adjust_state/visor_raised/ears_hidden
	flags_inv = HIDEEARS

/datum/clothing_adjust_state/visor_raised/hair_hidden
	flags_inv = HIDEHAIR

/datum/clothing_adjust_state/visor_raised/aventail
	coverage = HEAD|EARS|HAIR|MOUTH|NECK

/datum/component/adjustable_clothing
	var/list/datum/clothing_adjust_state/states
	var/stage = 1
	///Dynamic variable that keeps track of any missing coverage zones and applies them to either applicable state. Do not change this.
	var/flags_removed = NONE
	///Sound to be played on toggle.
	var/toggle_sound
	///Inv. update flags
	var/update_flags
	var/static/list/shared_states = list()

/datum/component/adjustable_clothing/Initialize(list/arg_open_states, arg_sound, arg_update_flags)
	if(!isclothing(parent))
		return COMPONENT_INCOMPATIBLE
	RegisterSignal(parent, COMSIG_ATOM_ATTACK_RIGHT, PROC_REF(on_attack_right))
	RegisterSignals(parent, list(COMSIG_ITEM_EQUIPPED, COMSIG_ITEM_DROPPED), PROC_REF(force_closed))
	toggle_sound = arg_sound
	update_flags = arg_update_flags
	states = list(new /datum/clothing_adjust_state/closed(parent))
	for(var/state_type in arg_open_states)
		if(!shared_states[state_type])
			shared_states[state_type] = new state_type
		states += shared_states[state_type]

/datum/component/adjustable_clothing/proc/on_attack_right(mob/user)
	var/obj/item/clothing/C = parent
	var/mob/living/carbon/human/H = C.loc
	if(!ishuman(H))
		var/obj/item/clothing/head/hat = C.get_storing_hat()
		H = hat?.loc
		if(!ishuman(H))
			return
	if(C.adjustable != CAN_CADJUST)
		return
	set_stage(stage == length(states) ? 1 : stage + 1)
	if(toggle_sound)
		playsound(C, toggle_sound, 50, TRUE, -1)
	C.update_icon()
	update_inv(H)
	H.update_fov_angles()

//We force it closed to make sure we can't equip an opened item if one IS on the ground somehow.
//We force it closed to make sure an opened item cannot be dropped.
//In both of these cases it's to prevent fringe bugs with coverage.
/datum/component/adjustable_clothing/proc/force_closed(datum/source)
	var/obj/item/clothing/C = parent
	if(!ishuman(C.loc))
		return
	set_stage(1)
	var/mob/living/carbon/human/H = C.loc
	H.update_fov_angles()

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

/datum/component/adjustable_clothing/proc/update_inv(mob/living/carbon/human/H)
	if(update_flags & (UPD_HEAD|UPD_MASK|UPD_NECK))
		H.update_inv_head()
		H.update_inv_wear_mask()
		H.update_inv_neck()
		return
	if(update_flags & (UPD_HEAD|UPD_MASK))
		H.update_inv_head()
		H.update_inv_wear_mask()
		return
	if(update_flags & (UPD_MASK|UPD_NECK))
		H.update_inv_wear_mask()
		H.update_inv_neck()
		return
	if(update_flags & UPD_HEAD)
		H.update_inv_head()
		return
	if(update_flags & UPD_NECK)
		H.update_inv_neck()
		return
	if(update_flags & UPD_MASK)
		H.update_inv_wear_mask()
		return
