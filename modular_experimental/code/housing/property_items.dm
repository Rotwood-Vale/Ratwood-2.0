/obj/item
	// Null uses normal housing rules; FALSE forbids saving. TRUE opts in only
	// when the hard safety rules allow it.
	var/experimental_property_persistence_override = null
	var/housing_sealed = FALSE

/obj/item/proc/experimental_housing_hard_excluded()
	if(retainer_gear_owner)
		return TRUE
	if(is_type_in_typecache(src, GLOB.experimental_housing_hard_blacklist) || is_type_in_typecache(src, GLOB.experimental_safe_blacklist) || length(contents))
		return TRUE
	if(item_flags & (ABSTRACT|DROPDEL) || HAS_TRAIT(src, TRAIT_NODROP) || HAS_TRAIT(src, TRAIT_NO_SELF_UNEQUIP))
		return TRUE
	if(GetComponent(/datum/component/conjured_item) || GetComponent(/datum/component/magic_item) || GetComponent(/datum/component/enchanted_weapon) || GetComponent(/datum/component/skill_blessed) || GetComponent(/datum/component/cursed_item))
		return TRUE
	return FALSE

GLOBAL_LIST_INIT(experimental_housing_hard_blacklist, typecacheof(list(
	/obj/item/roguecoin,
	/obj/item/rogueore,
	/obj/item/ingot,
	/obj/item/stack,
	/obj/item/ammo_casing,
	/obj/item/quiver,
	/obj/item/storage,
	/obj/item/reagent_containers,
	/obj/item/roguekey,
	/obj/item/paper/housing_document,
	/obj/item/paper/housing_blueprint,
	/obj/item/paper/landwarden_credentials,
	/obj/item/royal_permanence_seal
)))

/obj/item/proc/experimental_housing_can_seal()
	if(housing_sealed || (!isnull(experimental_property_persistence_override) && !experimental_property_persistence_override) || experimental_housing_hard_excluded() || craft_blocked || anchored || obj_destroyed)
		return FALSE
	var/datum/component/silverbless/blessing = GetComponent(/datum/component/silverbless)
	if(blessing?.is_blessed)
		return FALSE
	if(istype(src, /obj/item/rogueweapon))
		return TRUE
	var/obj/item/clothing/C = src
	return istype(C) && C.armor_class != ARMOR_CLASS_NONE

/obj/item/proc/experimental_can_persist_in_property()
	if(experimental_housing_hard_excluded())
		return FALSE
	if(!isnull(experimental_property_persistence_override))
		return experimental_property_persistence_override
	if(istype(src, /obj/item/rogueweapon))
		return housing_sealed
	var/obj/item/clothing/C = src
	if(istype(C) && C.armor_class != ARMOR_CLASS_NONE)
		return housing_sealed
	return TRUE

/obj/item/experimental_get_save_vars()
	. = ..()
	if(housing_sealed)
		. |= experimental_safe_get_save_vars()
		. |= list("housing_sealed", "obj_broken")

// A physical, auditable authorization rather than a blanket override of all
// restrictions. It can only be used by the current Landwarden.
/obj/item/royal_permanence_seal
	name = "Royal Seal of Permanence"
	desc = "The Landwarden's authority to mark eligible arms and armour as permanent estate possessions."
	icon = 'icons/roguetown/items/stamps.dmi'
	icon_state = "stamp"
	item_state = "stamp"
	w_class = WEIGHT_CLASS_TINY
	experimental_property_persistence_override = FALSE
	experimental_safe_persistence_override = FALSE

/obj/item/royal_permanence_seal/pre_attack(atom/A, mob/living/user, params)
	if(!isitem(A))
		return TRUE
	var/obj/item/I = A
	if(!experimental_housing_is_landwarden(user) || !user.is_holding(src) || !user.canUseTopic(I, BE_CLOSE) || !I.experimental_housing_can_seal())
		to_chat(user, span_warning("Only the Landwarden may seal eligible arms and armour. This item cannot be sealed."))
		return TRUE
	if(alert(user, "Authorize [I] for estate persistence? Once restored, it cannot be resold.", "Royal Seal of Permanence", "Seal", "Cancel") != "Seal")
		return TRUE
	if(QDELETED(src) || QDELETED(I) || QDELETED(user) || !experimental_housing_is_landwarden(user) || !user.is_holding(src) || !user.canUseTopic(I, BE_CLOSE) || !I.experimental_housing_can_seal())
		return TRUE
	I.housing_sealed = TRUE
	I.desc = "[I.desc] It bears the Royal Seal of Permanence."
	user.visible_message(span_notice("[user] marks [I] with the Royal Seal of Permanence."))
	log_game("EXPERIMENTAL HOUSING: [key_name(user)] authorized [I] ([I.type]) for estate persistence at [AREACOORD(I)].")
	return TRUE
