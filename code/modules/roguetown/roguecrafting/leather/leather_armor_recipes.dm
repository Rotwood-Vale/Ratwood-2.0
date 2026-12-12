/datum/crafting_recipe/roguetown/leather/armor
	abstract_type = /datum/crafting_recipe/roguetown/leather/armor
	category = "Armor"

/datum/crafting_recipe/roguetown/leather/armor/lgorget
	name = "hardened leather gorget"
	result = /obj/item/clothing/neck/roguetown/leather
	reqs = list(/obj/item/natural/hide/cured = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 4
	display_category = ITEM_CAT_ARMOR_NECK

/datum/crafting_recipe/roguetown/leather/armor/heavybracers
	name = "hardened leather bracers"
	result = /obj/item/clothing/wrists/roguetown/bracers/leather/heavy
	reqs = list(/obj/item/natural/hide/cured = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 4
	display_category = ITEM_CAT_ARMOR_BRACERS

/datum/crafting_recipe/roguetown/leather/armor/bracers
	name = "leather bracers"
	result = /obj/item/clothing/wrists/roguetown/bracers/leather
	reqs = list(/obj/item/natural/hide/cured = 1)
	sellprice = 10
	craftdiff = 2
	display_category = ITEM_CAT_ARMOR_BRACERS

/datum/crafting_recipe/roguetown/leather/armor/pants
	name = "leather pants"
	result = /obj/item/clothing/under/roguetown/trou/leather
	reqs = list(/obj/item/natural/hide/cured = 2)
	sellprice = 10
	craftdiff = 2
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/crafting_recipe/roguetown/leather/armor/kneelpads
	name = "leather poleyns"
	result = /obj/item/clothing/under/roguetown/trou/leathertights/kneelpads
	reqs = list(/obj/item/natural/hide/cured = 2,
				/obj/item/reagent_containers/food/snacks/tallow = 1,
				/obj/item/natural/fibers = 1)
	sellprice = 10
	craftdiff = 3
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/crafting_recipe/roguetown/leather/armor/volfhelm
	name = "volf helm"
	result = list(/obj/item/clothing/head/roguetown/helmet/leather/volfhelm)
	reqs = list(/obj/item/natural/hide/cured = 1, /obj/item/natural/fur/wolf = 1, /obj/item/natural/head/volf = 1)
	sellprice = 20
	craftdiff = 2
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/crafting_recipe/roguetown/leather/armor/volfmantle
	name = "volf mantle"
	result = /obj/item/clothing/cloak/volfmantle
	reqs = list(
		/obj/item/natural/hide/cured = 2,
		/obj/item/natural/head/volf = 1)
	display_category = ITEM_CAT_TAILOR_MISC

/datum/crafting_recipe/roguetown/leather/armor/saigahelm
	name = "saiga skull helm"
	result = list(/obj/item/clothing/head/roguetown/helmet/leather/saiga)
	reqs = list(/obj/item/natural/hide/cured = 1, /obj/item/natural/hide = 2, /obj/item/natural/head/saiga = 1)
	sellprice = 20
	craftdiff = 2
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/crafting_recipe/roguetown/leather/armor/heavy_leather_pants
	name = "hardened leather pants"
	result = list(/obj/item/clothing/under/roguetown/heavy_leather_pants)
	reqs = list(
		/obj/item/natural/hide/cured = 3,
		/obj/item/reagent_containers/food/snacks/tallow = 1,
		/obj/item/natural/fibers = 1,
		)
	sellprice = 20
	craftdiff = 4
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/crafting_recipe/roguetown/leather/armor/heavy_leather_pants/shorts
	name = "hardened leather shorts"
	result = list(/obj/item/clothing/under/roguetown/heavy_leather_pants/shorts)
	reqs = list(
		/obj/item/natural/hide/cured = 2, //they cover less, you see
		/obj/item/reagent_containers/food/snacks/tallow = 1,
		/obj/item/natural/fibers = 1,
		)
	sellprice = 20
	craftdiff = 3
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/crafting_recipe/roguetown/leather/armor/helmet/advanced
	name = "hardened leather helmet"
	result = /obj/item/clothing/head/roguetown/helmet/leather/advanced
	reqs = list(/obj/item/natural/hide/cured = 1,
				/obj/item/natural/fibers = 1,
				/obj/item/reagent_containers/food/snacks/tallow = 1)
	craftdiff = 4
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/crafting_recipe/roguetown/leather/armor/armor
	name = "leather armor"
	result = /obj/item/clothing/suit/roguetown/armor/leather
	reqs = list(/obj/item/natural/hide/cured = 2)
	craftdiff = 2
	display_category = ITEM_CAT_ARMOR_LIGHT

/datum/crafting_recipe/roguetown/leather/armor/cuirass
	name = "leather cuirass"
	result = /obj/item/clothing/suit/roguetown/armor/leather/cuirass
	reqs = list(/obj/item/natural/hide/cured = 2)
	craftdiff = 2
	display_category = ITEM_CAT_ARMOR_LIGHT

/datum/crafting_recipe/roguetown/leather/armor/hidearmor
	name = "hide armor"
	result = /obj/item/clothing/suit/roguetown/armor/leather/hide
	reqs = list(/obj/item/natural/hide/cured = 1,
				/obj/item/natural/fur = 1)
	craftdiff = 2
	display_category = ITEM_CAT_ARMOR_LIGHT

/datum/crafting_recipe/roguetown/leather/armor/heavy_leather_armor
	name = "hardened leather armor"
	result = /obj/item/clothing/suit/roguetown/armor/leather/heavy
	reqs = list(
		/obj/item/natural/hide/cured = 3,
		/obj/item/reagent_containers/food/snacks/tallow = 1,
		/obj/item/natural/fibers = 1)
	craftdiff = 4
	display_category = ITEM_CAT_ARMOR_LIGHT

/datum/crafting_recipe/roguetown/leather/armor/freivest
	name = "fencing jacket"	//Expensive on purpose.
	result = /obj/item/clothing/suit/roguetown/armor/leather/heavy/freifechter
	reqs = list(
		/obj/item/natural/hide/cured = 4,
		/obj/item/reagent_containers/food/snacks/tallow = 2,
		/obj/item/natural/fibers = 4
	)
	craftdiff = 4
	display_category = ITEM_CAT_ARMOR_LIGHT

/datum/crafting_recipe/roguetown/leather/armor/heavy_leather_armor/coat
	name = "hardened leather coat"
	result = /obj/item/clothing/suit/roguetown/armor/leather/heavy/coat
	reqs = list(
		/obj/item/natural/hide/cured = 4,
		/obj/item/reagent_containers/food/snacks/tallow = 1,
		/obj/item/natural/fibers = 1)
	craftdiff = 5
	display_category = ITEM_CAT_ARMOR_LIGHT

/datum/crafting_recipe/roguetown/leather/armor/heavy_leather_armor/jacket
	name = "hardened leather jacket"
	result = /obj/item/clothing/suit/roguetown/armor/leather/heavy/jacket
	reqs = list(
		/obj/item/natural/hide/cured = 3,
		/obj/item/reagent_containers/food/snacks/tallow = 1,
		/obj/item/natural/fibers = 1)
	craftdiff = 4
	display_category = ITEM_CAT_ARMOR_LIGHT

/datum/crafting_recipe/roguetown/leather/armor/helmet
	name = "leather helmet"
	result = /obj/item/clothing/head/roguetown/helmet/leather
	reqs = list(/obj/item/natural/hide/cured = 1)
	craftdiff = 2
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/crafting_recipe/roguetown/leather/studhood
	name = "leather padded hood"
	result = /obj/item/clothing/head/roguetown/helmet/leather/armorhood
	reqs = list(/obj/item/natural/hide/cured = 2,
		/obj/item/natural/fibers = 1)
	craftdiff = 4
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/crafting_recipe/roguetown/leather/armor/duelcoat
	name = "leather coat"
	result = /obj/item/clothing/armor/leather/jacket/leathercoat/duelcoat
	reqs = list(
		/obj/item/natural/hide/cured = 4,
		/obj/item/reagent_containers/food/snacks/tallow = 1,
		/obj/item/natural/fibers = 1)
	craftdiff = 5
	display_category = ITEM_CAT_ARMOR_LIGHT

//lewd stuff
/datum/supply_pack/rogue/bath_clothes/corslet
	name = "Corslet (Leather)"
	cost = 25
	contains = list(/obj/item/clothing/suit/roguetown/armor/leather/bikini)

/datum/supply_pack/rogue/bath_clothes/corslet/studded
	name = "Corslet, (Leather, studded)"
	cost = 35
	contains = list(/obj/item/clothing/suit/roguetown/armor/leather/studded/bikini)

/datum/supply_pack/rogue/bath_clothes/corslet/hide
	name = "Corslet (Leather, barbarian-fashion)"
	cost = 25
	contains = list(/obj/item/clothing/suit/roguetown/armor/leather/hide/bikini)

/datum/supply_pack/rogue/bath_clothes/corslet/chain
	name = "Corslet (Chain)"
	cost = 40
	contains = list(/obj/item/clothing/suit/roguetown/armor/chainmail/bikini)

/datum/supply_pack/rogue/bath_clothes/corslet/platehalf
	name = "Corslet (Half Plate)"
	cost = 60
	contains = list(/obj/item/clothing/suit/roguetown/armor/plate/bikini)

/datum/supply_pack/rogue/bath_clothes/corslet/plate
	name = "Corslet (Full Plate)"
	cost = 80
	contains = list(/obj/item/clothing/suit/roguetown/armor/plate/full/bikini)
