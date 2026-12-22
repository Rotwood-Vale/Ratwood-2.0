// Goods only the COPPERFACE sells. Its "Outlaw Goods" category is its own, so nothing here
// shows up on the black market or the bathhouse vendors.

/datum/supply_pack/rogue/outlaw_goods
	group = "Outlaw Goods"
	crate_name = "suspicious chest"
	crate_type = /obj/structure/closet/crate/chest/merchant

/datum/supply_pack/rogue/outlaw_goods/castifico_key
	name = "Key of Liberation"
	cost = 67 // About 100 after the COPPERFACE fee.
	contains = list(/obj/item/castifico_key/liberation)
