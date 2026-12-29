/datum/anvil_recipe/armor
	abstract_type = /datum/anvil_recipe/armor
	appro_skill = /datum/skill/craft/armorsmithing
	i_type = "Armor"

// Material parent classes - same skill level as weapons
/datum/anvil_recipe/armor/ancient
	abstract_type = /datum/anvil_recipe/armor/ancient
	req_bar = /obj/item/ingot/gilbranze
	craftdiff = SKILL_LEVEL_JOURNEYMAN

/datum/anvil_recipe/armor/decrepit
	abstract_type = /datum/anvil_recipe/armor/decrepit
	req_bar = /obj/item/ingot/decrepit
	craftdiff = SKILL_LEVEL_NOVICE

/datum/anvil_recipe/armor/copper
	abstract_type = /datum/anvil_recipe/armor/copper
	req_bar = /obj/item/ingot/copper
	craftdiff = SKILL_LEVEL_NOVICE

/datum/anvil_recipe/armor/bronze
	abstract_type = /datum/anvil_recipe/armor/bronze
	req_bar = /obj/item/ingot/bronze
	craftdiff = SKILL_LEVEL_JOURNEYMAN

/datum/anvil_recipe/armor/decorated
	abstract_type = /datum/anvil_recipe/armor/decorated
	req_bar = /obj/item/ingot/gold
	craftdiff = SKILL_LEVEL_JOURNEYMAN

/datum/anvil_recipe/armor/iron
	abstract_type = /datum/anvil_recipe/armor/iron
	req_bar = /obj/item/ingot/iron
	req_blade = /obj/item/blade/iron_plate
	craftdiff = SKILL_LEVEL_APPRENTICE

/datum/anvil_recipe/armor/steel
	abstract_type = /datum/anvil_recipe/armor/steel
	req_bar = /obj/item/ingot/steel
	req_blade = /obj/item/blade/steel_plate
	craftdiff = SKILL_LEVEL_JOURNEYMAN

/datum/anvil_recipe/armor/silver
	abstract_type = /datum/anvil_recipe/armor/silver
	craftdiff = SKILL_LEVEL_EXPERT

/datum/anvil_recipe/armor/holysteel
	abstract_type = /datum/anvil_recipe/armor/holysteel
	req_bar = /obj/item/ingot/steelholy
	craftdiff = SKILL_LEVEL_MASTER

/datum/anvil_recipe/armor/blessedsilver
	abstract_type = /datum/anvil_recipe/armor/blessedsilver
	req_bar = /obj/item/ingot/silverblessed
	craftdiff = SKILL_LEVEL_MASTER

/datum/anvil_recipe/armor/blacksteel
	abstract_type = /datum/anvil_recipe/armor/blacksteel
	req_bar = /obj/item/ingot/blacksteel
	craftdiff = SKILL_LEVEL_MASTER

/datum/anvil_recipe/armor/blacksteel/modern
	abstract_type = /datum/anvil_recipe/armor/blacksteel/modern
	req_bar = /obj/item/ingot/blacksteel
	craftdiff = SKILL_LEVEL_MASTER

/datum/anvil_recipe/armor/gold
	abstract_type = /datum/anvil_recipe/armor/gold
	req_bar = /obj/item/ingot/gold
	craftdiff = SKILL_LEVEL_LEGENDARY

//For the sake of keeping the code modular with the introduction of new metals, each recipe has had it's main resource added to it's datum
//This way, we can avoid having to name things in strange ways and can simply have iron/cuirass, stee/cuirass, blacksteel/cuirass->
//-> and not messy names like ibreastplate and hplate


// COPPER

/datum/anvil_recipe/armor/copper/mask
	name = "Mask, Copper"
	created_item = /obj/item/clothing/mask/rogue/facemask/copper
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/copper/bracers
	name = "Bracers, Copper"
	created_item = /obj/item/clothing/wrists/roguetown/bracers/copper
	display_category = ITEM_CAT_ARMOR_BRACERS

/datum/anvil_recipe/armor/copper/cap
	name = "Lamellar Cap"
	created_item = /obj/item/clothing/head/roguetown/helmet/coppercap
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/copper/gorget
	name = "Neck Protector, Copper"
	created_item = /obj/item/clothing/neck/roguetown/gorget/copper
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/copper/chest
	name = "Heart Protector, Copper"
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/half/copper
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

// BRONZE

/datum/anvil_recipe/armor/bronze/barbute
	name = "Barbute, Bronze (+1 Bronze, +1 Cured Leather)"
	additional_items = list(/obj/item/ingot/bronze, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/bronze
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/bronze/murmillo
	name = "Murmillo-Style Helmet, Bronze (+1 Bronze, +1 Fur)"
	additional_items = list(/obj/item/ingot/bronze, /obj/item/natural/fur)
	created_item = /obj/item/clothing/head/roguetown/helmet/bronzegladiator
	display_category = ITEM_CAT_ARMOR_HELMETS
	craftdiff = 2

/datum/anvil_recipe/armor/bronze/illyria
	name = "Bascinet, Bronze (+1 Cured Leather)"
	additional_items = list( /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/bronze
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/bronze/protector
	name = "Heart Protector, Bronze (+1 Bronze, +1 Cured Leather)"
	additional_items = list(/obj/item/ingot/bronze, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/bronze/light
	display_category = ITEM_CAT_ARMOR_CHESTPIECES
	craftdiff = 2

/datum/anvil_recipe/armor/bronze/cuirass
	name = "Cuirass, Bronze (+1 Bronze, +1 Cured Leather)"
	additional_items = list(/obj/item/ingot/bronze, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/bronze
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/bronze/halfplate
	name = "Panoply Assembly, Halved, Bronze (+3 Bronze, +1 Cured Leather, +1 Fur)"
	additional_items = list(/obj/item/ingot/bronze, /obj/item/ingot/bronze, /obj/item/ingot/bronze, /obj/item/natural/hide/cured, /obj/item/natural/fur)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/full/bronze/alt
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/bronze/fullplate
	name = "Panoply Assembly, Full, Bronze (+3 Bronze, +1 Cured Leather, +1 Fur)"
	additional_items = list(/obj/item/ingot/bronze, /obj/item/ingot/bronze, /obj/item/ingot/bronze, /obj/item/natural/hide/cured, /obj/item/natural/fur)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/full/bronze
	display_category = ITEM_CAT_ARMOR_CHESTPIECES
	craftdiff = 3

/datum/anvil_recipe/armor/bronze/gorget
	name = "Neckguard, Bronze (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/neck/roguetown/gorget/bronze
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/bronze/bevor
	name = "Bevor, Bronze (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/neck/roguetown/bevor/bronze
	display_category = ITEM_CAT_ARMOR_NECK
	craftdiff = 2

/datum/anvil_recipe/armor/bronze/bracers
	name = "Bracers, Bronze (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/wrists/roguetown/bracers/bronze
	display_category = ITEM_CAT_ARMOR_BRACERS

/datum/anvil_recipe/armor/bronze/greaves
	name = "Greaves, Bronze (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/shoes/roguetown/boots/armor/bronze
	display_category = ITEM_CAT_ARMOR_BOOTS

/datum/anvil_recipe/armor/bronze/skirt
	name = "Chainskirt, Bronze (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/under/roguetown/chainlegs/skirt/bronze
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/bronze/mask
	name = "Mask, Bronze (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/mask/rogue/facemask/bronze
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/bronze/duelist
	name = "Duelist's Goggles, Bronze"
	created_item = /obj/item/clothing/mask/rogue/spectacles/duelist/bronze
	createditem_num = 2
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/bronze/maskclassic
	name = "Mask, Ornate, Bronze (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/mask/rogue/facemask/bronze/classic
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/bronze/mask
	name = "Mask, Bronze (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/mask/rogue/facemask/bronze
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/bronze/chainmail
	name = "Haubergeon, Bronze"
	created_item = /obj/item/clothing/suit/roguetown/armor/chainmail/bronze
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/bronze/hauberk
	name = "Hauberk, Bronze (+1 Bronze)"
	additional_items = list(/obj/item/ingot/bronze)
	created_item = /obj/item/clothing/suit/roguetown/armor/chainmail/hauberk/bronze
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/bronze/maillebracers
	name = "Chainsleeves, Bronze"
	created_item = /obj/item/clothing/wrists/roguetown/bracers/chain/bronze
	display_category = ITEM_CAT_ARMOR_BRACERS

/datum/anvil_recipe/armor/bronze/maillegloves
	name = "Chain Gauntlets, Bronze"
	created_item = /obj/item/clothing/gloves/roguetown/chain/bronze
	display_category = ITEM_CAT_ARMOR_GLOVES

/datum/anvil_recipe/armor/bronze/maillecoif
	name = "Chain Coif, Bronze"
	created_item = /obj/item/clothing/neck/roguetown/chaincoif/bronze
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/bronze/scalemail
	name = "Lamellar, Bronze (+1 Bronze, +1 Cured Leather)"
	additional_items = list(/obj/item/ingot/bronze, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/scale/bronze
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/bronze/mailleskirt
	name = "Chainmaille Kilt, Bronze"
	created_item = /obj/item/clothing/under/roguetown/chainlegs/kilt/bronze
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/bronze/mailleboots
	name = "Maille Boots, Bronze"
	created_item = /obj/item/clothing/shoes/roguetown/boots/maille/bronze
	display_category = ITEM_CAT_ARMOR_BOOTS
// DECREPIT/ANCIENT ALLOY

/datum/anvil_recipe/armor/ancient/barbute
	name = "Barbute, Ancient (+1 Gilbranze)"
	additional_items = list(/obj/item/ingot/gilbranze)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/ancient
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/decrepit/barbute
	name = "Barbute, Decrepit (+1 Alloy)"
	additional_items = list(/obj/item/ingot/decrepit)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/ancient/decrepit
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/ancient/savoyard
	name = "Savoyard, Ancient (+1 Gilbranze)"
	additional_items = list(/obj/item/ingot/gilbranze)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/guard/ancient
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/decrepit/savoyard
	name = "Savoyard, Decrepit (+1 Alloy)"
	additional_items = list(/obj/item/ingot/decrepit)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/guard/ancient/decrepit
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/ancient/bascinet
	name = "Bascinet, Ancient (+1 Gilbranze)"
	additional_items = list(/obj/item/ingot/gilbranze)
	created_item = 	/obj/item/clothing/head/roguetown/helmet/heavy/knight/ancient
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/decrepit/bascinet
	name = "Bascinet, Decrepit (+1 Alloy)"
	additional_items = list(/obj/item/ingot/decrepit)
	created_item = 	/obj/item/clothing/head/roguetown/helmet/heavy/knight/ancient/decrepit
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/ancient/helmetkettle
	name = "Kettle Helmet, Ancient"
	created_item = /obj/item/clothing/head/roguetown/helmet/kettle/ancient
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/decrepit/helmetkettle
	name = "Kettle Helmet, Decrepit"
	created_item = /obj/item/clothing/head/roguetown/helmet/kettle/ancient/decrepit
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/ancient/mask
	name = "Mask, Ancient"
	created_item = /obj/item/clothing/mask/rogue/facemask/ancient
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/decrepit/mask
	name = "Mask, Decrepit"
	created_item = /obj/item/clothing/mask/rogue/facemask/ancient/decrepit
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/ancient/coif
	name = "Coif, Ancient"
	created_item = /obj/item/clothing/neck/roguetown/chaincoif/ancient
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/decrepit/coif
	name = "Coif, Decrepit"
	created_item = /obj/item/clothing/neck/roguetown/chaincoif/ancient/decrepit
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/ancient/gorget
	name = "Gorget, Ancient"
	created_item = /obj/item/clothing/neck/roguetown/gorget/steel/ancient
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/decrepit/gorget
	name = "Gorget, Decrepit"
	created_item = /obj/item/clothing/neck/roguetown/gorget/steel/ancient/decrepit
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/ancient/cuirass
	name = "Cuirass, Ancient (+1 Gilbranze)"
	additional_items = list(/obj/item/ingot/gilbranze)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/half/ancient
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/decrepit/cuirass
	name = "Cuirass, Decrepit (+1 Alloy)"
	additional_items = list(/obj/item/ingot/decrepit)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/half/ancient/decrepit
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/ancient/halfplate
	name = "Half-Plate, Ancient (+1 Cuirass, Ancient, +2 Cured Leather)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate/half/ancient, /obj/item/natural/hide/cured, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/ancient
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/decrepit/halfplate
	name = "Half-Plate, Decrepit (+1 Cuirass, Decrepit, +2 Cured Leather)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate/half/ancient/decrepit, /obj/item/natural/hide/cured, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/ancient/decrepit
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/ancient/chainmail
	name = "Chainmail, Ancient"
	created_item = /obj/item/clothing/suit/roguetown/armor/chainmail/ancient
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/decrepit/chainmail
	name = "Chainmail, Decrepit"
	created_item = /obj/item/clothing/suit/roguetown/armor/chainmail/ancient/decrepit
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/ancient/hauberk
	name = "Hauberk, Ancient (+1 Gilbranze)"
	created_item = /obj/item/clothing/suit/roguetown/armor/chainmail/hauberk/ancient
	additional_items = list(/obj/item/ingot/gilbranze)
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/decrepit/hauberk
	name = "Hauberk, Decrepit (+1 Alloy)"
	created_item = /obj/item/clothing/suit/roguetown/armor/chainmail/hauberk/ancient/decrepit
	additional_items = list(/obj/item/ingot/decrepit)
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/ancient/bracers
	name = "Bracers, Ancient"
	created_item = /obj/item/clothing/wrists/roguetown/bracers/ancient
	display_category = ITEM_CAT_ARMOR_BRACERS

/datum/anvil_recipe/armor/decrepit/bracers
	name = "Bracers, Decrepit"
	created_item = /obj/item/clothing/wrists/roguetown/bracers/ancient/decrepit
	display_category = ITEM_CAT_ARMOR_BRACERS

/datum/anvil_recipe/armor/ancient/maillebracers
	name = "Chainsleeves, Ancient"
	created_item = /obj/item/clothing/wrists/roguetown/bracers/chain/ancient
	display_category = ITEM_CAT_ARMOR_BRACERS

/datum/anvil_recipe/armor/decrepit/maillebracers
	name = "Chainsleeves, Decrepit"
	created_item = /obj/item/clothing/wrists/roguetown/bracers/chain/ancient/decrepit
	display_category = ITEM_CAT_ARMOR_BRACERS

/datum/anvil_recipe/armor/ancient/chaingaunts
	name = "Chain Gauntlets, Ancient"
	created_item = /obj/item/clothing/gloves/roguetown/chain/ancient
	createditem_num = 2
	display_category = ITEM_CAT_ARMOR_GLOVES

/datum/anvil_recipe/armor/decrepit/chaingaunts
	name = "Chain Gauntlets, Decrepit"
	created_item = /obj/item/clothing/gloves/roguetown/chain/ancient/decrepit
	createditem_num = 2
	display_category = ITEM_CAT_ARMOR_GLOVES

/datum/anvil_recipe/armor/ancient/plategaunts
	name = "Plate Gauntlets, Ancient"
	created_item = /obj/item/clothing/gloves/roguetown/plate/ancient
	display_category = ITEM_CAT_ARMOR_GLOVES

/datum/anvil_recipe/armor/decrepit/plategaunts
	name = "Plate Gauntlets, Decrepit"
	created_item = /obj/item/clothing/gloves/roguetown/plate/ancient/decrepit
	display_category = ITEM_CAT_ARMOR_GLOVES

/datum/anvil_recipe/armor/ancient/plateboots
	name = "Plate Boots, Ancient"
	created_item = /obj/item/clothing/shoes/roguetown/boots/armor/ancient
	display_category = ITEM_CAT_ARMOR_BOOTS

/datum/anvil_recipe/armor/decrepit/plateboots
	name = "Plate Boots, Decrepit"
	created_item = /obj/item/clothing/shoes/roguetown/boots/armor/ancient/decrepit
	display_category = ITEM_CAT_ARMOR_BOOTS

/datum/anvil_recipe/armor/ancient/chainkilt
	name = "Chainkilt, Ancient"
	created_item = /obj/item/clothing/under/roguetown/chainlegs/kilt/ancient
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/decrepit/chainkilt
	name = "Chainkilt, Decrepit"
	created_item = /obj/item/clothing/under/roguetown/chainlegs/kilt/ancient/decrepit
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/ancient/platelegs
	name = "Plated Chausses, Ancient (+1 Gilbranze)"
	additional_items = list(/obj/item/ingot/gilbranze)
	created_item = /obj/item/clothing/under/roguetown/platelegs/ancient
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/decrepit/platelegs
	name = "Plated Chausses, Decrepit (+1 Alloy)"
	additional_items = list(/obj/item/ingot/decrepit)
	created_item = /obj/item/clothing/under/roguetown/platelegs/ancient/decrepit
	display_category = ITEM_CAT_ARMOR_LEGS

// IRON

/datum/anvil_recipe/armor/iron/haubergeon
	name = "Haubergeon, Iron"
	created_item = /obj/item/clothing/suit/roguetown/armor/chainmail/iron
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/iron/hauberk
	name = "Hauberk, Iron (+1 Iron)"
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/suit/roguetown/armor/chainmail/hauberk/iron
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/iron/chaincoif
	name = "Chain Coif, Iron"
	created_item = /obj/item/clothing/neck/roguetown/chaincoif/iron
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/iron/fullchaincoif
	name = "Full Chain Coif, Iron"
	req_bar = /obj/item/ingot/iron
	created_item = /obj/item/clothing/neck/roguetown/chaincoif/iron/full
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/iron/gorget
	name = "Gorget, Iron"
	created_item = /obj/item/clothing/neck/roguetown/gorget
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/iron/aventail
	name = "Aventail, Iron (+1 Iron)"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/neck/roguetown/gorget/aventail/iron
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/iron/bevor
	name = "Bevor, Iron"
	created_item = /obj/item/clothing/neck/roguetown/bevor/iron
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/iron/breastplate
	name = "Breastplate, Iron (+1 Iron)"
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/half/iron
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/iron/wardenbrig
	name = "Forester's Brigandine (+1 Forester's Armor, +1 Iron, +1 Essence of Wilderness)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/leather/studded/warden, /obj/item/ingot/iron, /obj/item/natural/cured/essence)
	created_item = /obj/item/clothing/suit/roguetown/armor/leather/studded/warden/upgraded
	i_type = "Armor"
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/steel/wardenmeleehauberk
	name = "Forester's Hauberk (+1 Forester's Cuirass, +1 Essence of Wilderness, +1 Steel)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/leather/studded/warden/melee, /obj/item/natural/cured/essence, /obj/item/ingot/steel)
	created_item = /obj/item/clothing/suit/roguetown/armor/leather/studded/warden/melee/upgraded
	i_type = "Armor"
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/iron/halfplate
	name = "Half-Plate, Iron (+1 Iron Breastplate, +2 Cured Leather)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate/half/iron, /obj/item/natural/hide/cured, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/iron
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/iron/bandedarmor
	name = "Banded Armor, Iron (+1 Metal Scrap Kit, +2 Fur, +2 Cured Leather)"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/repair_kit/metal/bad, /obj/item/natural/fur, /obj/item/natural/fur, /obj/item/natural/hide/cured, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/iron/banded
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/iron/fullplate
	name = "Full-Plate, Iron (+1 Iron Half-Plate, +2 Cured Leather)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate/iron, /obj/item/natural/hide/cured, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/full/iron
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/iron/scalemail
	name = "Lamellar, Iron (+1 Iron)"
	category = "Iron"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/scale/iron
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/iron/coatofplates
	name = "Coat of Plates, Iron (+1 Iron)"
	category = "Iron"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/suit/roguetown/armor/brigandine/heavy/iron
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/iron/chainglove
	name = "Chain Gauntlets, Iron (x2)"
	created_item = /obj/item/clothing/gloves/roguetown/chain/iron
	createditem_num = 2
	display_category = ITEM_CAT_ARMOR_GLOVES

/datum/anvil_recipe/armor/iron/plategauntlets
	name = "Plate Gauntlets, Iron"
	created_item = /obj/item/clothing/gloves/roguetown/plate/iron
	display_category = ITEM_CAT_ARMOR_GLOVES

/datum/anvil_recipe/armor/iron/bandedgauntlets
	name = "Banded Gauntlets, Iron (+2 Fur, + 1 Leather Gloves)"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/natural/fur, /obj/item/natural/fur, /obj/item/clothing/gloves/roguetown/leather)
	created_item = /obj/item/clothing/gloves/roguetown/plate/iron/banded
	display_category = ITEM_CAT_ARMOR_GLOVES

/datum/anvil_recipe/armor/iron/chainleg
	name = "Chain Chausses, Iron"
	created_item = /obj/item/clothing/under/roguetown/chainlegs/iron
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/iron/chainhose
	name = "Chain Hoses, Iron"
	req_bar = /obj/item/ingot/iron
	created_item = /obj/item/clothing/under/roguetown/chainlegs/iron/hose
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/iron/chainleg/kilt
	name = "Chain Kilt, Iron"
	created_item = /obj/item/clothing/under/roguetown/chainlegs/iron/kilt
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/iron/splintlegs
	name = "Splinted Chausses (+1 Leather Pants)"
	additional_items = list(/obj/item/clothing/under/roguetown/trou/leather)//basically you just add a lot of iron bits to the pants
	created_item = /obj/item/clothing/under/roguetown/splintlegs/iron
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/iron/platelegs
	name = "Plate Chausses, Iron (+1 Iron)"
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/under/roguetown/platelegs/iron
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/iron/mask
	name = "Mask, Iron"
	created_item = /obj/item/clothing/mask/rogue/facemask
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/iron/mask/hound
	name = "Hound Mask, Iron"
	created_item = /obj/item/clothing/mask/rogue/facemask/hound
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/iron/wildguard
	name = "Wild Guard, Iron"
	created_item = /obj/item/clothing/mask/rogue/wildguard
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/iron/duelist
	name = "Duelist Goggles, Iron"
	created_item = /obj/item/clothing/mask/rogue/spectacles/duelist
	createditem_num = 2
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/iron/maskmaille
	name = "Maille Mask, Iron"
	created_item = /obj/item/clothing/mask/rogue/facemask/maille
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/iron/maskmaillefluted
	name = "Fluted Maille Mask, Iron"
	created_item = /obj/item/clothing/mask/rogue/facemask/maille/fluted
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/iron/splintarms
	name = "Splinted Bracers (+1 Leather Bracers)" //you modify the bracers to have splints and cover the arm way more
	additional_items = list(/obj/item/clothing/wrists/roguetown/bracers/leather)
	created_item = /obj/item/clothing/wrists/roguetown/splintarms/iron
	display_category = ITEM_CAT_ARMOR_BRACERS

/datum/anvil_recipe/armor/iron/bracers
	name = "Plate Bracers, Iron"
	created_item = /obj/item/clothing/wrists/roguetown/bracers/iron
	display_category = ITEM_CAT_ARMOR_BRACERS

/datum/anvil_recipe/armor/iron/boot
	name = "Light Plated Boots, Iron"
	created_item = /obj/item/clothing/shoes/roguetown/boots/armor/iron
	display_category = ITEM_CAT_ARMOR_BOOTS

/datum/anvil_recipe/armor/iron/mailleboots
	name = "Maille Boots, Iron"
	created_item = /obj/item/clothing/shoes/roguetown/boots/maille/iron
	display_category = ITEM_CAT_ARMOR_BOOTS

/datum/anvil_recipe/armor/iron/bascinet
	name = "Bascinet, Iron"
	req_bar = /obj/item/ingot/iron
	created_item = /obj/item/clothing/head/roguetown/helmet/bascinet/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/skullcap
	name = "Skullcap, Iron"
	created_item = /obj/item/clothing/head/roguetown/helmet/skullcap
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/kettle
	name = "Kettle Helmet, Iron"
	created_item = /obj/item/clothing/head/roguetown/helmet/kettle/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/sallet
	name = "Sallet Helmet, Iron"
	created_item = /obj/item/clothing/head/roguetown/helmet/sallet/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/todd
	name = "Banded Helmet, Iron (+1 Metal Scrap Kit, +2 Bones)"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/repair_kit/metal/bad, /obj/item/natural/bone, /obj/item/natural/bone)
	created_item = /obj/item/clothing/head/roguetown/helmet/sallet/iron/banded
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/sallet/visor
	name = "Visored Sallet, Iron (+1 Iron)"
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/sallet/visored/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/sallet/visor_snouted
	name = "Visored Sallet, Snouted, Iron (+1 Iron)"
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/sallet/visored/iron/snouted

/datum/anvil_recipe/armor/iron/helmetroundface
	name = "Roundface Bascinet, Iron (+1 Iron)"
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/bascinet/pigface/roundface/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/helmetroundface_snouted
	name = "Roundface Bascinet, Snouted, Iron (+1 Iron)"
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/bascinet/pigface/roundface/iron/snouted
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/helmetarmet
	name = "Armet, Iron (+1 Iron)"
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/knight/armet/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/helmetarmet_snouted
	name = "Armet, Snouted, Iron (+1 Iron)"
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/knight/armet/iron/snouted
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/knighthelmet
	name = "Knight's Helmet, Iron (+1 Iron)"
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/knight/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/knightarmetgreatplume
	name = "Helmet, Greatplumed Armet, Knight, Iron (+1 Iron)"
	category = "Iron"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/knight/iron/greatplume
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/aventailbascinet
	name = "Bascinet, Aventailed, Iron (+1 Iron)"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/bascinet/iron/aventail
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/heavyaventailbascinet
	name = "Visored Bascinet, Aventailed, Iron (+2 Iron, +1 Cured Leather)"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/ingot/iron, /obj/item/ingot/iron, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/aventail/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/bucket
	name = "Iron Bucket Helmet (+1 Iron)"
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/bucket/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/helmetnasal
	name = "Nasal Helmet, Iron"
	req_bar = /obj/item/ingot/iron
	created_item = /obj/item/clothing/head/roguetown/helmet/nasal/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/helmetwinged
	name = "Winged Helmet, Iron"
	req_bar = /obj/item/ingot/iron
	created_item = /obj/item/clothing/head/roguetown/helmet/winged/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/helmetbuc
	name = "Bucket Helmet, Iron (+1 Iron)"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/bucket/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/helmetpig
	name = "Bascinet, Pigface, Iron (+1 Iron)"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/bascinet/pigface/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/helmethounskull
	name = "Bascinet, Hounskull, Iron (+1 Iron)"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/bascinet/pigface/hounskull/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/etruscanbascinet
	name = "Bascinet, Klappvisier, Iron (+1 Iron)"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/bascinet/etruscan/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/slittedkettle
	name = "Slitted Kettle, Iron (+1 Iron)"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/knight/skettle/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/savoyard
	name = "Savoyard Helmet, Iron (+1 Iron)"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/guard/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/bogman
	name = "Bogman Helmet, Iron (+1 Iron)"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/guard/bogman/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/barredhelm
	name = "Barred Helmet, Iron (+1 Iron)"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/sheriff/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/beakhelm
	name = "Beak Helmet, Iron (+1 Iron)"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/beakhelm/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/helmetbarbute
	name = "Barbute, Iron"
	req_bar = /obj/item/ingot/iron
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/barbute/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/helmetbarbutevisor
	name = "Barbute, Visored, Iron (+1 Iron)"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/barbute/visor/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/helmetbuc
	name = "Bucket Helmet, Iron (+1 Iron)"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/ingot/iron)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/bucket/iron
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/iron/studded
	name = "Studded Leather Armor (+ Leather Armor)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/leather)
	created_item = /obj/item/clothing/suit/roguetown/armor/leather/studded
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/studdedbikini
	name = "Studded Leather Corslet (+ Leather Corslet)"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/leather)
	created_item = /obj/item/clothing/suit/roguetown/armor/leather/studded/bikini
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/iron/helmethorned
	name = "Horned Helmet, Iron"
	created_item = /obj/item/clothing/head/roguetown/helmet/horned
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/studdedhood
	name = "Studded Leather Hood"
	req_bar = /obj/item/ingot/iron
	additional_items = list(/obj/item/clothing/head/roguetown/helmet/leather/armorhood)
	created_item = /obj/item/clothing/head/roguetown/helmet/leather/armorhood/advanced
	display_category = ITEM_CAT_ARMOR_HELMETS

// STEEL

/datum/anvil_recipe/armor/steel/haubergeon
	name = "Haubergeon, Steel"
	created_item = /obj/item/clothing/suit/roguetown/armor/chainmail
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/steel/chainkini
	name = "Chainmail Corslet, Steel (+1 Cloth)"
	additional_items = list(/obj/item/natural/cloth)
	created_item = /obj/item/clothing/suit/roguetown/armor/chainmail/bikini
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/steel/hauberk
	name = "Hauberk, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/suit/roguetown/armor/chainmail/hauberk
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/steel/halfplate
	name = "Half-Plate, Steel (+1 Cuirass, Steel, +2 Cured Leather)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate/half,/obj/item/natural/hide/cured,/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/steel/halfplate/fluted
	name = "Fluted Half-Plate, Steel (+1 Fluted Cuirass, Steel, +1 Steel, +2 Cured Leather)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate/half/fluted, /obj/item/natural/hide/cured, /obj/item/ingot/steel, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/fluted
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/steel/fullplate
	name = "Full-Plate, Steel (+1 Half-Plate, Steel, +2 Cured Leather)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate, /obj/item/natural/hide/cured, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/full
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/steel/fullplate/fluted
	name = "Fluted Full-Plate, Steel (+1 Fluted Half-Plate, Steel, +1 Steel, +2 Cured Leather)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate/fluted, /obj/item/natural/hide/cured, /obj/item/ingot/steel, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/full/fluted
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/steel/platebikini
	name = "Half-Plate Corslet, Steel (+1 Cuirass, Steel, +2 Cured Leather)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate/half, /obj/item/natural/hide/cured, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/bikini
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/steel/fullplatebikini
	name = "Full-Plate Corslet, Steel (+1 Half-Plate, Steel, +2 Cured Leather)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate, /obj/item/natural/hide/cured, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/full/bikini
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/steel/coatplates
	name = "Coat Of Plates, Steel (+1 Steel, +1 Cured Leather)"
	additional_items = list(/obj/item/ingot/steel,/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/brigandine/coatplates
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/steel/lbrigandine
	name = "Light Brigandine, Steel (+1 Cloth)"
	req_bar = /obj/item/ingot/steel
	req_blade = /obj/item/blade/steel_plate
	additional_items = list(/obj/item/natural/cloth)
	created_item = /obj/item/clothing/suit/roguetown/armor/brigandine/light
	i_type = "Armor"
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/steel/brigandine
	name = "Brigandine, Steel (+1 Steel, +2 Cloth)"
	additional_items = list(/obj/item/ingot/steel, /obj/item/natural/cloth, /obj/item/natural/cloth)
	created_item = /obj/item/clothing/suit/roguetown/armor/brigandine
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/steel/brigandineheavy
	name = "Heavy Brigandine, Steel (+1 Brigandine)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/brigandine)
	created_item = /obj/item/clothing/suit/roguetown/armor/brigandine/heavy/henry
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/steel/chaincoif
	name = "Chain Coif, Steel"
	created_item = /obj/item/clothing/neck/roguetown/chaincoif
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/steel/chainmantle
	name = "Chain Mantle, Steel"
	created_item = /obj/item/clothing/neck/roguetown/chaincoif/chainmantle
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/steel/fullchaincoif
	name = "Full Chain Coif, Steel (+1 steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/neck/roguetown/chaincoif/full
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/steel/chainglove
	name = "Chain Gauntlets, Steel (x2)"
	created_item = /obj/item/clothing/gloves/roguetown/chain
	createditem_num = 2
	display_category = ITEM_CAT_ARMOR_GLOVES

/datum/anvil_recipe/armor/steel/plateglove
	name = "Plate Gauntlets, Steel"
	created_item = /obj/item/clothing/gloves/roguetown/plate
	display_category = ITEM_CAT_ARMOR_GLOVES

/datum/anvil_recipe/armor/steel/chainlegs
	name = "Chain Chausses, Steel"
	created_item = /obj/item/clothing/under/roguetown/chainlegs
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/steel/chainhose
	name = "Chain Hoses, Steel"
	req_bar = /obj/item/ingot/steel
	created_item = /obj/item/clothing/under/roguetown/chainlegs/hose
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/steel/chainlegs/kilt
	name = "Chain Kilt, Steel"
	created_item = /obj/item/clothing/under/roguetown/chainlegs/kilt
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/steel/chainskirt
	name = "Chain Skirt, Steel"
	created_item = /obj/item/clothing/under/roguetown/chainlegs/skirt
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/steel/plateskirt
	name = "Plate Tassets, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/under/roguetown/platelegs/skirt
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/steel/kneelpad
	name = "Poleyns, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/under/roguetown/splintlegs/kneelpad
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/steel/platelegs
	name = "Plated Chausses, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/under/roguetown/platelegs
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/steel/cuirass
	name = "Cuirass, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/half
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/steel/lightcuirass
	name = "Fencing Cuirass, Steel (+1 Steel, +1 Cured Leather)"
	req_bar = /obj/item/ingot/steel
	req_blade = /obj/item/blade/steel_plate
	additional_items = list(/obj/item/ingot/steel, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/half/fencer
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/steel/cuirass/fluted
	name = "Fluted Cuirass, Steel (+2 Steel)"
	additional_items = list(/obj/item/ingot/steel, /obj/item/ingot/steel)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/half/fluted
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/steel/scalemail
	name = "Scalemail, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/scale
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/steel/platebracer
	name = "Plate Bracers, Steel"
	created_item = /obj/item/clothing/wrists/roguetown/bracers
	display_category = ITEM_CAT_ARMOR_BRACERS

/datum/anvil_recipe/armor/steel/maillebracers
	name = "Chainsleeves, Steel"
	created_item = /obj/item/clothing/wrists/roguetown/bracers/chain
	display_category = ITEM_CAT_ARMOR_BRACERS

/datum/anvil_recipe/armor/steel/jackchain
	name = "Jack Chain, Steel"
	created_item = /obj/item/clothing/wrists/roguetown/bracers/jackchain
	display_category = ITEM_CAT_ARMOR_BRACERS

/datum/anvil_recipe/armor/steel/helmetnasal
	name = "Nasal Helmet, Steel"
	created_item = /obj/item/clothing/head/roguetown/helmet
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/skullcaps
	name = "Skullcap, Steel"
	req_bar = /obj/item/ingot/steel
	created_item = /obj/item/clothing/head/roguetown/helmet/skullcap/steel
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/helmetwinged
	name = "Winged Helmet, Steel"
	created_item = /obj/item/clothing/head/roguetown/helmet/winged
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/helmetkettle
	name = "Kettle Helmet, Steel"
	created_item = /obj/item/clothing/head/roguetown/helmet/kettle
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/widehelmetkettle
	name = "Wide Kettle Helmet, Steel"
	created_item = /obj/item/clothing/head/roguetown/helmet/kettle/wide
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/bevor
	name = "Bevor, Steel"
	created_item = /obj/item/clothing/neck/roguetown/bevor
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/steel/sgorget
	name = "Gorget, Steel"
	created_item = /obj/item/clothing/neck/roguetown/gorget/steel
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/steel/saventail
	name = "Aventail, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/neck/roguetown/gorget/aventail
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/iron/cursed_collar
	name = "Lesser Cursed Collar"
	created_item = /obj/item/clothing/neck/roguetown/gorget/cursed_collar
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/steel/helmetsall
	name = "Sallet, Steel"
	created_item = /obj/item/clothing/head/roguetown/helmet/sallet
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/helmetsallv
	name = "Visored Sallet, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/sallet/visored
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/helmetbarbute
	name = "Barbute, Steel"
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/barbute
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/helmetbarbutevisor
	name = "Barbute, Visored, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/barbute/visor
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/helmetbarbutedunk
	name = "Barbute, Great, Steel (+1 Steel, +1 Cured Leather)"
	additional_items = list(/obj/item/ingot/steel, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/barbute/great
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/helmetsallv_snouted
	name = "Visored Sallet, Snouted, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/sallet/visored/snouted
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/helmetbuc
	name = "Bucket Helmet, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/bucket
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/helmetpig
	name = "Pigface Helmet, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/bascinet/pigface
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/helmethounskull
	name = "Hounskull Helmet, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/bascinet/pigface/hounskull
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/helmetroundface
	name = "Roundface Bascinet, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/bascinet/pigface/roundface
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/helmetroundface_snouted
	name = "Roundface Bascinet, Snouted, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/bascinet/pigface/roundface/snouted
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/bascinet
	name = "Bascinet Helmet, Steel"
	created_item = /obj/item/clothing/head/roguetown/helmet/bascinet
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/etruscanbascinet
	name = "Etruscan Bascinet, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/bascinet/etruscan
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/aventailbascinet
	name = "Bascinet, Aventailed, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/bascinet/aventail
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/heavyaventailbascinet
	name = "Visored Bascinet, Aventailed, Steel (+2 Steel, +1 Cured Leather)"
	additional_items = list(/obj/item/ingot/steel, /obj/item/ingot/steel, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/aventail
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/helmetknight
	name = "Knight's Helmet, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/knight
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/helmetarmet
	name = "Armet, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/knight/armet
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/helmetarmet_snouted
	name = "Armet, Snouted, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/knight/armet/snouted
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/slittedkettle
	name = "Slitted Kettle, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/knight/skettle
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/savoyard
	name = "Savoyard Helmet, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/guard
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/bogman
	name = "Bogman Helmet, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/guard/bogman
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/barredhelm
	name = "Barred Helmet, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/sheriff
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/beakhelm
	name = "Beak Helmet, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/beakhelm
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/helmetvolf
	name = "Volf Face Helmet, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/volfplate
	i_type = "Armor"
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/helmetowl
	name = "Strigidae Armet, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/knight/armet/owl
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/helmetknightarmetgreatplume
	name = "Knight's Greatplumed Armet, Steel (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/knight/greatplume
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/frogmouthgreatplume
	name = "Froggemund Helmet With Greatplume, Steel (+2 Steel)"
	additional_items = list(/obj/item/ingot/steel, /obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/frogmouth/greatplume
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/plateboot
	name = "Plated Boots, Steel"
	created_item = /obj/item/clothing/shoes/roguetown/boots/armor
	display_category = ITEM_CAT_ARMOR_BOOTS

/datum/anvil_recipe/armor/steel/mailleboots
	name = "Maille Boots, Steel"
	created_item = /obj/item/clothing/shoes/roguetown/boots/maille
	display_category = ITEM_CAT_ARMOR_BOOTS

/datum/anvil_recipe/armor/steel/mask
	name = "Mask, Steel"
	created_item = /obj/item/clothing/mask/rogue/facemask/steel
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/steel/mask/hound
	name = "Hound Mask, Steel"
	created_item = /obj/item/clothing/mask/rogue/facemask/steel/hound
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/steel/duelist
	name = "Duelist Goggles, Steel"
	created_item = /obj/item/clothing/mask/rogue/spectacles/duelist/steel
	createditem_num = 2
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/steel/maillemask
	name = "Maille Mask, Steel"
	created_item = /obj/item/clothing/mask/rogue/facemask/steel/maille
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/steel/maillemaskfluted
	name = "Fluted Maille Mask, Steel"
	created_item = /obj/item/clothing/mask/rogue/facemask/steel/maille/fluted
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/steel/astratahelm
	name = "Astratan Helmet (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/astratahelm
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/abyssorhelm
	name = "Abyssorite Helmet (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/abyssorgreathelm
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/necrahelm
	name = "Necran Helmet (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/necrahelm
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/nochelm
	name = "Noccian Helmet (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/nochelm
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/dendorhelm
	name = "Dendorite Helmet (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/dendorhelm
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/frogmouth
	name = "Froggemund Helmet, Steel (+2 Steel)"
	additional_items = list(/obj/item/ingot/steel, /obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/frogmouth
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/steel/belt
	name = "Plated Belt, Steel"
	created_item = /obj/item/storage/belt/rogue/leather/steel

/datum/anvil_recipe/armor/steel/belt/tasset
	name = "Tasseted Plate Belt, Steel"
	created_item = /obj/item/storage/belt/rogue/leather/steel/tasset

/datum/anvil_recipe/armor/steel/splintarms
	name = "Brigandine Bracers (+1 Leather Bracers)"
	additional_items = list(/obj/item/clothing/wrists/roguetown/bracers/leather)
	created_item = /obj/item/clothing/wrists/roguetown/splintarms
	display_category = ITEM_CAT_ARMOR_BRACERS

/datum/anvil_recipe/armor/steel/splintlegs
	name = "Brigandine Chausses (+1 Leather Pants)"
	additional_items = list(/obj/item/clothing/under/roguetown/trou/leather)//basically you just add a lot of iron bits to the pants
	created_item = /obj/item/clothing/under/roguetown/splintlegs
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/steel/barding
	name = "Saiga Barding, Chainmail (+1 Steel)"
	req_bar = /obj/item/ingot/steel
	req_blade = /obj/item/blade/steel_plate
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/barding/chain

/datum/anvil_recipe/armor/steel/barding/fogbeast
	name = "Fogbeast Barding, Chainmail (+1 Steel)"
	req_bar = /obj/item/ingot/steel
	req_blade = /obj/item/blade/steel_plate
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/barding/fogbeast/chain

// HOLY STEEL

/datum/anvil_recipe/armor/holysteel/astratahelmtemplar
	name = "Astratan Templar's Helmet (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/astratan
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/holysteel/astratahelmtemplar
	name = "Astratan Templar's Plumed Helmet (+1 Feather)"
	additional_items = list(/obj/item/natural/feather)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/astratahelm/cleric
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/holysteel/malumhelmtemplar
	name = "Malumite Templar's Helmet (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/malum
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/holysteel/necrahelmtemplar
	name = "Necran Templar's Helmet (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/necran
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/holysteel/pestrahelmtemplar
	name = "Pestran Templar's Helmet (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/pestran
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/holysteel/eorahelmtemplar
	name = "Eoran Templar's Helmet (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/eoran
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/holysteel/astratahelm
	name = "Astratan Helmet (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/astratahelm
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/holysteel/abyssorhelm
	name = "Abyssorite Helmet (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/abyssorgreathelm
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/holysteel/necrahelm
	name = "Necran Helmet (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/necrahelm
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/holysteel/nochelm
	name = "Noccian Helmet (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/nochelm
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/holysteel/nochelm_snouted
	name = "Noccian Helmet, Snouted (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/nochelm/snouted
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/holysteel/dendorhelm
	name = "Dendorite Helmet (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/dendorhelm
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/holysteel/ravoxhelm
	name = "Ravoxian Helmet (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/ravoxhelm
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/holysteel/ravoxhelmcleric
	name = "Ravoxian Bull Helmet (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/ravoxhelm/cleric
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/holysteel/xylixhelm
	name = "Xylixian Helmet (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/xylixhelm
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/holysteel/eorahelm
	name = "Eoran Helmet (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/sallet/eoran
	display_category = ITEM_CAT_ARMOR_HELMETS

// SILVER

/datum/anvil_recipe/armor/silver/belt
	name = "Plated Belt, Silver"
	req_bar = /obj/item/ingot/silver
	created_item = /obj/item/storage/belt/rogue/leather/plaquesilver

/datum/anvil_recipe/armor/silver/mask
	name = "Mask, Silver"
	req_bar = /obj/item/ingot/silver
	created_item = /obj/item/clothing/mask/rogue/facemask/silver
	display_category = ITEM_CAT_ARMOR_MASKS


// BLESSED SILVER

/datum/anvil_recipe/armor/blessedsilver/psychestplate
	name = "Psydonic Chestplate (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/half/fencer/psydon
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/blessedsilver/psycuirass
	name = "Psydonic Cuirass (+2 Cured Leather, +1 Blessed Silver)"
	additional_items = list(/obj/item/natural/hide/cured, /obj/item/natural/hide/cured, /obj/item/ingot/silverblessed)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/half/fluted/ornate
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/blessedsilver/armetpsy
	name = "Psydonic Armet"
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/psydonhelm
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/blessedsilver/greatplumearmetpsy
	name = "Psydonic Greatplumed Armet"
	category = "Blessed Silver"
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/knight/psy/greatplume

/datum/anvil_recipe/armor/blessedsilver/helmsallpsy
	name = "Psydonic Sallet (+1 Blessed Silver)"
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/psysallet
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/blessedsilver/helmbucketpsy
	name = "Psydonic Bucket Helm (+1 Blessed Silver)"
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/psybucket
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/blessedsilver/helmvolfpsy
	name = "Psydonic Volfskulle Bascinet"
	category = "Blessed Silver"
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/volfplate/psydonic

/datum/anvil_recipe/armor/blessedsilver/helmetabso
	name = "Psydonian Conical Helm (+2 Blessed Silver)"
	additional_items = list(/obj/item/ingot/silverblessed, /obj/item/ingot/silverblessed)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/absolver
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/blessedsilver/psyhalfplate
	name = "Psydonic Half-Plate (+Psydonic Cuirass, +2 Cured Leather)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate/half/fluted/ornate, /obj/item/natural/hide/cured, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/fluted/ornate
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/blessedsilver/psyfullplate
	name = "Psydonic Full-Plate (+Psydonic Half-Plate, +2 Cured Leather)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate/fluted/ornate, /obj/item/natural/hide/cured, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/full/fluted/ornate
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/blessedsilver/psyfullplatealt
	name = "Psydonic Full-Plate (+Psydonic Hauberk, +2 Blessed Silver, +2 Cured Leather)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/chainmail/hauberk/ornate, /obj/item/ingot/silverblessed, /obj/item/ingot/silverblessed, /obj/item/natural/hide/cured, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/full/fluted/ornate
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

// BLESSED SILVER BULLION

/datum/anvil_recipe/armor/blessedsilver/psychestplate/inq
	req_bar = /obj/item/ingot/silverblessed/bullion

/datum/anvil_recipe/armor/blessedsilver/psycuirass/inq
	req_bar = /obj/item/ingot/silverblessed/bullion

/datum/anvil_recipe/armor/blessedsilver/armetpsy/inq
	req_bar = /obj/item/ingot/silverblessed/bullion

/datum/anvil_recipe/armor/blessedsilver/greatplumearmetpsy/inq
	req_bar = /obj/item/ingot/silverblessed/bullion

/datum/anvil_recipe/armor/blessedsilver/helmsallpsy/inq
	req_bar = /obj/item/ingot/silverblessed/bullion

/datum/anvil_recipe/armor/blessedsilver/helmbucketpsy/inq
	req_bar = /obj/item/ingot/silverblessed/bullion

/datum/anvil_recipe/armor/blessedsilver/helmvolfpsy/inq
	req_bar = /obj/item/ingot/silverblessed/bullion

/datum/anvil_recipe/armor/blessedsilver/helmetabso/inq
	req_bar = /obj/item/ingot/silverblessed/bullion

/datum/anvil_recipe/armor/blessedsilver/psyhalfplate/inq
	req_bar = /obj/item/ingot/silverblessed/bullion

/datum/anvil_recipe/armor/blessedsilver/psyfullplate/inq
	req_bar = /obj/item/ingot/silverblessed/bullion

/datum/anvil_recipe/armor/blessedsilver/psyfullplatealt/inq
	req_bar = /obj/item/ingot/silverblessed/bullion

// DECORATED

/datum/anvil_recipe/armor/decorated/belt
	name = "Plated Belt, Gold"
	created_item = /obj/item/storage/belt/rogue/leather/plaquegold
	display_category = ITEM_CAT_ARMOR_BELTS

/datum/anvil_recipe/armor/decorated/mask
	name = "Mask, Gold"
	created_item = /obj/item/clothing/mask/rogue/facemask/goldmask
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/decorated/gilded_sallet
	name = "Sallet, Decorated (+1 Steel Sallet, +1 Silk)"
	additional_items = list(/obj/item/clothing/head/roguetown/helmet/sallet, /obj/item/natural/silk)
	created_item = /obj/item/clothing/head/roguetown/helmet/sallet/visored/gilded
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/decorated/gilded_knighthelm
	name = "Knight's Helmet, Decorated (+1 Steel Knight's Helmet, +1 Silk)"
	additional_items = list(/obj/item/clothing/head/roguetown/helmet/heavy/knight, /obj/item/natural/silk)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/knight/gilded
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/decorated/gilded_chestplate
	name = "Fencer Cuirass, Decorated (+1 Steel Cuirass, +1 Steel, +2 Silk)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate/half, /obj/item/ingot/steel, /obj/item/natural/silk, /obj/item/natural/silk)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/half/fencer/decorated
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/decorated/gilded_cuirass
	name = "Fluted Cuirass, Decorated (+1 Steel Cuirass, +1 Steel)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate/half, /obj/item/ingot/steel)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/half/fluted/decorated
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/decorated/gilded_halfplate
	name = "Fluted Halfplate, Decorated (+1 Steel Halfplate, +1 Steel)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate, /obj/item/ingot/steel)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/fluted/decorated
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/decorated/gilded_fullplate
	name = "Fluted Plate Armor, Decorated (+1 Steel Plate Armor, +1 Steel)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate/full, /obj/item/ingot/steel)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/full/fluted/decorated
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/decorated/gilded_chestplatefluted
	name = "Fencer Cuirass, Decorated (+1 Fencer's Cuirass)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate/half/fencer)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/half/fencer/decorated
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/decorated/gilded_cuirassfluted
	name = "Fluted Cuirass, Decorated (+1 Fluted Cuirass)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate/half/fluted)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/half/fluted/decorated
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/decorated/gilded_halfplatefluted
	name = "Fluted Halfplate, Decorated (+1 Fluted Halfplate)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate/fluted)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/fluted/decorated
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/decorated/gilded_fullplatefluted
	name = "Fluted Plate Armor, Decorated (+1 Fluted Plate Armor)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate/full/fluted)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/full/fluted/decorated
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

// GOLD

/datum/anvil_recipe/armor/gold/armet
	name = "Golden Knight's Armet (+1 Gold, +2 Silk)"
	additional_items = list(/obj/item/ingot/gold, /obj/item/natural/silk, /obj/item/natural/silk)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/knight/gold
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/gold/armetcrown
	name = "Golden Knight's Armet, Royal (+1 Gold, +2 Silk, +1 Dorpel)"
	additional_items = list(/obj/item/ingot/gold, /obj/item/natural/silk, /obj/item/natural/silk, /obj/item/roguegem/diamond)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/knight/gold/king
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/gold/helmet
	name = "Golden Barbute (+1 Gold, +2 Silk)"
	additional_items = list(/obj/item/ingot/gold, /obj/item/natural/silk, /obj/item/natural/silk)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/sheriff/gold
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/gold/helmetcrown
	name = "Golden Barbute, Royal (+1 Gold, +2 Silk, +1 Dorpel)"
	additional_items = list(/obj/item/ingot/gold, /obj/item/natural/silk, /obj/item/natural/silk, /obj/item/roguegem/diamond)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/sheriff/gold/king
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/gold/gorget
	name = "Golden Gorget (+1 Gold, +2 Silk)"
	additional_items = list(/obj/item/ingot/gold, /obj/item/natural/silk, /obj/item/natural/silk)
	created_item = /obj/item/clothing/neck/roguetown/gorget/gold
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/armor/gold/cuirass
	name = "Golden Cuirass (+2 Gold, +2 Silk)"
	additional_items = list(/obj/item/ingot/gold, /obj/item/ingot/gold, /obj/item/natural/silk, /obj/item/natural/silk)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/cuirass/fluted/gold
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/gold/cuirasshero
	name = "Golden Cuirass, Heroic (+2 Gold, +2 Silk, +1 Tallow)"
	additional_items = list(/obj/item/ingot/gold, /obj/item/ingot/gold, /obj/item/natural/silk, /obj/item/natural/silk, /obj/item/reagent_containers/food/snacks/tallow)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/cuirass/fluted/gold/heroic
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/gold/bracers
	name = "Golden Bracers (+1 Gold, +2 Silk)"
	additional_items = list(/obj/item/ingot/gold, /obj/item/natural/silk, /obj/item/natural/silk)
	created_item = /obj/item/clothing/wrists/roguetown/bracers/gold
	display_category = ITEM_CAT_ARMOR_BRACERS

/datum/anvil_recipe/armor/gold/greaves
	name = "Golden Greaves (+1 Gold, +2 Silk)"
	additional_items = list(/obj/item/ingot/gold, /obj/item/natural/silk, /obj/item/natural/silk)
	created_item = /obj/item/clothing/shoes/roguetown/boots/armor/gold
	display_category = ITEM_CAT_ARMOR_BOOTS

// BLACKSTEEL

/datum/anvil_recipe/armor/blacksteel/cuirass
	name = "Cuirass, Blacksteel (+1 Blacksteel)"
	additional_items = list(/obj/item/ingot/blacksteel)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/blacksteel_half_plate
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/blacksteel/modern/platechest
	name = "Full-Plate, Blacksteel (+1 Half-Plate, Blacksteel, +2 Cured Leather)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate/blacksteel_halfplate, /obj/item/natural/hide/cured, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/modern/blacksteel_full_plate
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/blacksteel/halfplatechest
	name = "Half-Plate, Blacksteel (+1 Cuirass, Blacksteel, +2 Cured Leather)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/plate/blacksteel_half_plate, /obj/item/natural/hide/cured, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/blacksteel_halfplate
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/blacksteel/ancienthalfplatechest
	name = "Ancient Blacksteel Half Plate Armor (+2 Blacksteel, +1 Cured Hide)"
	additional_items = list(/obj/item/ingot/blacksteel, /obj/item/ingot/blacksteel, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/blacksteel_halfplate/ancient
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/blacksteel/modern/plategloves
	name = "Plate Gauntlets, Blacksteel"
	created_item = /obj/item/clothing/gloves/roguetown/blacksteel/modern/plategloves
	display_category = ITEM_CAT_ARMOR_GLOVES

/datum/anvil_recipe/armor/blacksteel/modern/platelegs
	name = "Plate Chausses, Blacksteel (+1 Blacksteel)"
	additional_items = list(/obj/item/ingot/blacksteel)
	created_item = /obj/item/clothing/under/roguetown/platelegs/blacksteel/modern
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/blacksteel/modern/armet
	name = "Armet, Blacksteel (+1 Blacksteel)"
	additional_items = list(/obj/item/ingot/blacksteel)
	created_item = /obj/item/clothing/head/roguetown/helmet/blacksteel/modern/armet
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/blacksteel/modern/plateboots
	name = "Plate Boots, Blacksteel"
	created_item = /obj/item/clothing/shoes/roguetown/boots/blacksteel/modern/plateboots
	display_category = ITEM_CAT_ARMOR_BOOTS

// BLACKSTEEL, ANCIENT

/datum/anvil_recipe/armor/blacksteel/platechest
	name = "Ancient Blacksteel Plate Armor (+3 Blacksteel)"
	additional_items = list(/obj/item/ingot/blacksteel, /obj/item/ingot/blacksteel, /obj/item/ingot/blacksteel)
	created_item = /obj/item/clothing/suit/roguetown/armor/plate/blacksteel_full_plate
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/armor/blacksteel/platelegs
	name = "Ancient Blacksteel Plate Chausses (+1 Blacksteel)"
	additional_items = list(/obj/item/ingot/blacksteel)
	created_item = /obj/item/clothing/under/roguetown/platelegs/blacksteel
	display_category = ITEM_CAT_ARMOR_LEGS

/datum/anvil_recipe/armor/blacksteel/bucket
	name = "Ancient Blacksteel Bucket Helmet (+1 Blacksteel)"
	additional_items = list(/obj/item/ingot/blacksteel)
	created_item = /obj/item/clothing/head/roguetown/helmet/blacksteel/bucket
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/armor/blacksteel/plategloves
	name = "Ancient Blacksteel Plate Gauntlets"
	created_item = /obj/item/clothing/gloves/roguetown/blacksteel/plategloves
	display_category = ITEM_CAT_ARMOR_GLOVES

/datum/anvil_recipe/armor/blacksteel/plateboots
	name = "Ancient Blacksteel Plate Boots"
	created_item = /obj/item/clothing/shoes/roguetown/boots/blacksteel/plateboots
	display_category = ITEM_CAT_ARMOR_BOOTS

/datum/anvil_recipe/armor/mask_rogue_facemask_xylixmask
	name = "xylixian mask"
	req_bar = /obj/item/ingot/iron
	created_item = /obj/item/clothing/mask/rogue/facemask/xylixmask
	craftdiff = 2
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/mask_rogue_spectacles_sglasses
	name = "smokey onyxa spectacles"
	req_bar = /obj/item/ingot/iron
	created_item = /obj/item/clothing/mask/rogue/spectacles/sglasses
	craftdiff = 2
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/armor/mask_rogue_spectacles_thin
	name = "thin-lensed spectacles"
	req_bar = /obj/item/ingot/iron
	created_item = /obj/item/clothing/mask/rogue/spectacles/thin
	craftdiff = 2
	display_category = ITEM_CAT_ARMOR_MASKS
