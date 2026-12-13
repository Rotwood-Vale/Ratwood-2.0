// Light Armor Pack. Only includes the "highest tier" plus a special package of budget armor.
// Pricing principles - Based on uhh sell price x 1.5 approx lol.

/datum/supply_pack/rogue/light_armor
	group = "Armor (Light)"
	crate_name = "merchant guild's crate"
	crate_type = /obj/structure/closet/crate/chest/merchant

/datum/supply_pack/rogue/light_armor/padded_gambeson
	name = "Padded Gambeson"
	cost = 40 // Base sellprice of 25
	contains = list(/obj/item/clothing/suit/roguetown/armor/gambeson/heavy)

/datum/supply_pack/rogue/light_armor/paddedchausses
	name = "Chausses, Padded"
	cost = 18
	contains = list(/obj/item/clothing/under/roguetown/tights/clothlegs)

/datum/supply_pack/rogue/light_armor/paddedmittens
	name = "Mittens, Padded"
	cost = 15
	contains = list(/obj/item/clothing/gloves/roguetown/cloth)

/datum/supply_pack/rogue/light_armor/leather_gorget
	name = "Leather Gorget"
	cost = 20 // Base sellprice of 10
	contains = list(/obj/item/clothing/neck/roguetown/leather)

/datum/supply_pack/rogue/light_armor/leather_bracers
	name = "Hardened Leather Bracers"
	cost = 20 // Base sellprice of 10
	contains = list(/obj/item/clothing/wrists/roguetown/bracers/leather/heavy)

/datum/supply_pack/rogue/light_armor/basic_leather_bracers
	name = "Leather Bracers"
	cost = 10
	contains = list(/obj/item/clothing/wrists/roguetown/bracers/leather)

/datum/supply_pack/rogue/light_armor/heavy_leather_pants
	name = "Hardened Leather Pants"
	cost = 30 // Base sellprice of 20
	contains = list(/obj/item/clothing/under/roguetown/heavy_leather_pants)

/datum/supply_pack/rogue/light_armor/leather_trousers
	name = "Leather Trousers"
	cost = 15
	contains = list(/obj/item/clothing/under/roguetown/trou/leather)

/datum/supply_pack/rogue/light_armor/hide_armor
	name = "Hide Armor"
	cost = 30 // Base sellprice of 20
	contains = list(/obj/item/clothing/suit/roguetown/armor/leather/hide)

/datum/supply_pack/rogue/light_armor/leather_cuirass
	name = "Leather Cuirass"
	cost = 15
	contains = list(/obj/item/clothing/suit/roguetown/armor/leather/cuirass)

/datum/supply_pack/rogue/light_armor/leather_armor
	name = "Leather Armor"
	cost = 15
	contains = list(/obj/item/clothing/suit/roguetown/armor/leather)

/datum/supply_pack/rogue/light_armor/leather_helmet
	name = "Leather Helmet"
	cost = 20
	contains = list(/obj/item/clothing/head/roguetown/helmet/leather)

/datum/supply_pack/rogue/light_armor/heavy_leather_armor
	name = "Hardened Leather Armor"
	cost = 30 // Base sellprice of 20
	contains = list(/obj/item/clothing/suit/roguetown/armor/leather/heavy)

/datum/supply_pack/rogue/light_armor/studded_leather_armor
	name = "Studded Leather Armor"
	cost = 40 // I added 5 to the base sellprice of 25 because it cost 1 ingot
	contains = list(/obj/item/clothing/suit/roguetown/armor/leather/studded)

/datum/supply_pack/rogue/light_armor/heavy_leather_coat
	name = "Hardened Leather Coat"
	cost = 35 // Base sellprice of 25
	contains = list(/obj/item/clothing/suit/roguetown/armor/leather/heavy/coat)

/datum/supply_pack/rogue/light_armor/heavy_leather_jacket
	name = "Hardened Leather Jacket"
	cost = 35 // Base sellprice of 25
	contains = list(/obj/item/clothing/suit/roguetown/armor/leather/heavy/jacket)

/datum/supply_pack/rogue/light_armor/heavy_leather_gloves
	name = "Heavy Leather Gloves"
	cost = 20 // No one buying this lmao it costs 1 fur
	contains = list(/obj/item/clothing/gloves/roguetown/angle)

/datum/supply_pack/rogue/light_armor/heavy_leather_boots
	name = "Heavy Leather Boots"
	cost = 25
	contains = list(/obj/item/clothing/shoes/roguetown/boots/leather/reinforced)

/datum/supply_pack/rogue/light_armor/fingerless_leather_gloves
	name = "Fingerless Leather Gloves"
	cost = 20
	contains = list(/obj/item/clothing/gloves/roguetown/fingerless_leather)

/datum/supply_pack/rogue/light_armor/leather_gloves
	name = "Leather Gloves"
	cost = 15
	contains = list(/obj/item/clothing/gloves/roguetown/leather)

/datum/supply_pack/rogue/light_armor/padded_arming_cap
	name = "Padded Arming Cap"
	cost = 15
	contains = list(/obj/item/clothing/head/roguetown/paddedcap)

/datum/supply_pack/rogue/light_armor/heavy_padded_coif
	name = "Heavy Padded Coif"
	cost = 35 // Equivalent to a padded gambeson on the head, so pricier
	contains = list(/obj/item/clothing/neck/roguetown/coif/heavypadding)

/datum/supply_pack/rogue/light_armor/reinforced_hood
	name = "Reinforced Hood"
	cost = 40 // The mage hood type, in a sense. This is the one that fits on the face or head but not the neck.
	contains = list(
					/obj/item/clothing/head/roguetown/roguehood/reinforced)

/datum/supply_pack/rogue/light_armor/padded_leather_hood
	name = "Padded Leather Hood" // The newer version of the hood that fits around the neck like a coif.
	cost = 40
	contains = list(
					/obj/item/clothing/head/roguetown/helmet/leather/armorhood)

/datum/supply_pack/rogue/light_armor/studded_leather_hood
	name = "Studded Leather Hood"
	cost = 50
	contains = list(/obj/item/clothing/head/roguetown/helmet/leather/armorhood/advanced,)
