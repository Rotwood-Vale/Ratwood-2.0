GLOBAL_LIST_INIT(experimental_safe_blacklist, typecacheof(list(
	/obj/item/clothing/head/roguetown/crown/serpcrown,

	/obj/item/rogueweapon/sword/long/martyr,
	/obj/item/rogueweapon/greataxe/steel/doublehead/martyr,
	/obj/item/rogueweapon/mace/goden/martyr,
	/obj/item/rogueweapon/spear/partizan/martyr
)))


/obj/item
	var/experimental_safe_persistence_override = null


/obj/item/proc/experimental_can_persist_in_safe()
	if(!experimental_can_persist_in_property())
		return FALSE
	if(!isnull(experimental_safe_persistence_override))
		return experimental_safe_persistence_override
	return TRUE
