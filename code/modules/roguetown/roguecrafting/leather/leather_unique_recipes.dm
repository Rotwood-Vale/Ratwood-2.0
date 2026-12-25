// Unique class drip or something that might fit into another category
/datum/crafting_recipe/roguetown/leather/unique
	abstract_type = /datum/crafting_recipe/roguetown/leather/unique

/datum/crafting_recipe/roguetown/leather/unique/artipants
	name = "tinker trousers"
	result = list(/obj/item/clothing/under/roguetown/trou/artipants)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/hide/cured = 2)
	tools = list(/obj/item/needle)
	craftdiff = 3
	sellprice = 11
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/crafting_recipe/roguetown/leather/unique/baggyleatherpants
	name = "pontifex's chaqchur"
	result = list(/obj/item/clothing/under/roguetown/trou/leather/pontifex)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1,
				/obj/item/natural/hide/cured = 2)
	tools = list(/obj/item/needle)
	craftdiff = 5
	sellprice = 20
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/crafting_recipe/roguetown/leatherunique/gladsandals
	name = "gladiator sandals"
	result = list(/obj/item/clothing/shoes/roguetown/gladiator)
	reqs = list(/obj/item/natural/hide/cured = 2,
				/obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	craftdiff = 3
	sellprice = 12
	display_category = ITEM_CAT_ARMOR_BOOTS

/datum/crafting_recipe/roguetown/leather/unique/grenzelboots
	name = "grenzelhoftian boots"
	result = list(/obj/item/clothing/shoes/roguetown/boots/grenzelhoft)
	reqs = list(/obj/item/natural/hide/cured = 1,
				/obj/item/reagent_containers/food/snacks/tallow = 1,
				/obj/item/natural/fur = 1,
				/obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	craftdiff = 6
	sellprice = 15
	display_category = ITEM_CAT_ARMOR_BOOTS

/datum/crafting_recipe/roguetown/leather/unique/otavanleatherpants
	name = "otavan leather trousers"
	result = list(/obj/item/clothing/under/roguetown/heavy_leather_pants/otavan)
	reqs = list(/obj/item/reagent_containers/food/snacks/tallow = 1,
				/obj/item/natural/fibers = 1,
				/obj/item/natural/hide/cured = 2,
				/obj/item/natural/fur = 1)
	tools = list(/obj/item/needle)
	craftdiff = 6
	sellprice = 30
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/crafting_recipe/roguetown/leather/unique/fencingbreeches
	name = "fencing breeches"
	result = list(/obj/item/clothing/under/roguetown/heavy_leather_pants/otavan/generic)
	reqs = list(/obj/item/natural/fibers = 1,
				/obj/item/natural/hide/cured = 2,
				/obj/item/natural/cloth = 4)
	tools = list(/obj/item/needle)
	craftdiff = 6
	sellprice = 20
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/crafting_recipe/roguetown/leather/unique/otavanboots
	name = "otavan leather boots"
	result = list(/obj/item/clothing/shoes/roguetown/boots/otavan)
	reqs = list(/obj/item/natural/hide/cured = 1,
				/obj/item/reagent_containers/food/snacks/tallow = 1,
				/obj/item/natural/fur = 1,
				/obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	craftdiff = 6
	sellprice = 25
	display_category = ITEM_CAT_ARMOR_BOOTS

/datum/crafting_recipe/roguetown/leather/unique/buckleshoes
	name = "buckled shoes"
	result = list(/obj/item/clothing/shoes/roguetown/simpleshoes/buckle)
	reqs = list(/obj/item/natural/hide/cured = 2,
				/obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	craftdiff = 6
	sellprice = 25
	display_category = ITEM_CAT_ARMOR_BOOTS

/datum/crafting_recipe/roguetown/leather/unique/monkleather
	name = "pontifex's kaftan"
	result = list(/obj/item/clothing/suit/roguetown/armor/gambeson/heavy/pontifex)
	reqs = list(/obj/item/natural/hide/cured = 4,
				/obj/item/natural/cloth = 1,
				/obj/item/reagent_containers/food/snacks/tallow = 1)
	tools = list(/obj/item/needle)
	craftdiff = 5
	sellprice = 23
	display_category = ITEM_CAT_ARMOR_LIGHT

/datum/crafting_recipe/roguetown/leather/unique/furlinedjacket
	name = "artificer jacket"
	result = list(/obj/item/clothing/suit/roguetown/armor/leather/jacket/artijacket)
	reqs = list(/obj/item/natural/hide/cured = 2,
				/obj/item/natural/fur = 1,
				/obj/item/natural/cloth = 1)
	tools = list(/obj/item/needle)
	craftdiff = 5
	sellprice = 21
	display_category = ITEM_CAT_ARMOR_LIGHT

/datum/crafting_recipe/roguetown/leather/unique/winterjacket
	name = "winter jacket"
	result = list(/obj/item/clothing/suit/roguetown/armor/leather/vest/winterjacket)
	reqs = list(/obj/item/natural/hide/cured = 2,
				/obj/item/natural/fur = 2,
				/obj/item/natural/cloth = 1)
	tools = list(/obj/item/needle)
	craftdiff = 5
	sellprice = 24
	display_category = ITEM_CAT_ARMOR_LIGHT

/datum/crafting_recipe/roguetown/leather/unique/openrobes
	name = "shamanic coat"
	result = list(/obj/item/clothing/suit/roguetown/armor/leather/heavy/coat/atgervi)
	reqs = list(/obj/item/natural/hide/cured = 2,
				/obj/item/natural/fibers = 1,
				/obj/item/natural/cloth = 1)
	tools = list(/obj/item/needle)
	craftdiff = 5
	sellprice = 20
	display_category = ITEM_CAT_ARMOR_LIGHT

/datum/crafting_recipe/roguetown/leather/unique/monkrobes
	name = "holy monk vestments"
	result = list(/obj/item/clothing/suit/roguetown/shirt/robe/monk/holy)
	reqs = list(/obj/item/natural/hide/cured = 2,
				/obj/item/reagent_containers/food/snacks/tallow = 1,
				/obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	craftdiff = 6 //Can be a bit strong, reduce to 5 if too high.
	display_category = ITEM_CAT_ARMOR_LIGHT

/datum/crafting_recipe/roguetown/leather/unique/crafteast
	name = "decorated dopo robe"
	result = list(/obj/item/clothing/suit/roguetown/armor/basiceast/crafteast)
	reqs = list(
		/obj/item/natural/hide/cured = 2,
		/obj/item/reagent_containers/food/snacks/tallow = 1,
		/obj/item/natural/fibers = 2,
		/obj/item/clothing/suit/roguetown/armor/basiceast = 1)
	tools = list(/obj/item/needle)
	craftdiff = 5
	display_category = ITEM_CAT_ARMOR_LIGHT

/datum/crafting_recipe/roguetown/leather/unique/horsey_gloves
	name = "hoof gloves"
	result = list(/obj/item/clothing/gloves/roguetown/leather/horsey)
	reqs = list(/obj/item/natural/hide/cured = 1)
	tools = list(/obj/item/needle)
	craftdiff = 3
	display_category = ITEM_CAT_ARMOR_GLOVES

/datum/crafting_recipe/roguetown/leather/unique/horsey_bit
	name = "head bit"
	result = list(/obj/item/clothing/head/roguetown/horsey)
	reqs = list(/obj/item/natural/hide/cured = 1)
	tools = list(/obj/item/needle)
	craftdiff = 3
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/crafting_recipe/roguetown/leather/unique/horsey_legs
	name = "hoof boots"
	result = list(/obj/item/clothing/shoes/roguetown/boots/horsey)
	reqs = list(/obj/item/natural/hide/cured = 1)
	tools = list(/obj/item/needle)
	craftdiff = 3
	display_category = ITEM_CAT_ARMOR_BOOTS

/datum/crafting_recipe/roguetown/leather/unique/horsey_blinders
	name = "head blinders"
	result = list(/obj/item/clothing/mask/rogue/horsey)
	reqs = list(/obj/item/natural/hide/cured = 1)
	tools = list(/obj/item/needle)
	craftdiff = 3
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/crafting_recipe/roguetown/leather/unique/horsey_corset
	name = "harness corset"
	result = list(/obj/item/clothing/suit/roguetown/armor/leather/studded/bikini/horsey)
	reqs = list(/obj/item/natural/hide/cured = 1)
	tools = list(/obj/item/needle)
	craftdiff = 3
	display_category = ITEM_CAT_ARMOR_CHESTPIECES
