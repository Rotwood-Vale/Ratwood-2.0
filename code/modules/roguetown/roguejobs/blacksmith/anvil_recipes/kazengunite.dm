// I love the Kazengunite armour so much. Why not make it?
// Requires you to actually read the Kazengunite smithing manual to learn how to make this.
// I thought about it, why not have it in the loadout? So Kazengunite smiths can choose to ... catch up on how to actually make this.
// Franky, more content like this is really interesting.w

/datum/anvil_recipe/kazengunite
	abstract_type = /datum/anvil_recipe/kazengunite
	appro_skill = /datum/skill/craft/armorsmithing
	i_type = "Armor"
	craftdiff = SKILL_LEVEL_MASTER
	req_trait = TRAIT_KAZENGUNITE_SMITH
	hides_from_books = TRUE
	req_bar = /obj/item/ingot/steel


/datum/anvil_recipe/kazengunite/kabuto
	name = "Kabuto (+1 Steel, +1 Cured Leather)"
	additional_items = list(/obj/item/ingot/steel, /obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/kabuto
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/kazengunite/halfmask
	name = "Soldier's Half-Mask"
	created_item = /obj/item/clothing/mask/rogue/facemask/steel/kazengun
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/kazengunite/gorget
	name = "Kazengunite Gorget"
	created_item = /obj/item/clothing/neck/roguetown/gorget/steel/kazengun
	display_category = ITEM_CAT_ARMOR_NECK

/datum/anvil_recipe/kazengunite/samsibsa
	name = "Samsibsa Scaleplate (+1 Hansimhae Cuirass, +2 Cloth)"
	additional_items = list(/obj/item/clothing/suit/roguetown/armor/brigandine/haraate, /obj/item/natural/cloth, /obj/item/natural/cloth)
	created_item = /obj/item/clothing/suit/roguetown/armor/brigandine/samsibsa
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/kazengunite/kote
	name = "Jjajeungna Gauntlets"
	created_item = /obj/item/clothing/gloves/roguetown/plate/kote
	display_category = ITEM_CAT_ARMOR_GLOVES

/datum/anvil_recipe/kazengunite/ssangsudo
	name = "Ssangsudo"
	appro_skill = /datum/skill/craft/weaponsmithing
	i_type = "Weapons"
	req_blade = /obj/item/blade/steel_sword
	created_item = /obj/item/rogueweapon/sword/long/kriegmesser/ssangsudo
	display_category = ITEM_CAT_WEAPONS_SWORDS

/datum/anvil_recipe/kazengunite/nodachi
	name = "Nodachi (+2 Steel)"
	additional_items = list(/obj/item/ingot/steel, /obj/item/ingot/steel)
	appro_skill = /datum/skill/craft/weaponsmithing
	i_type = "Weapons"
	req_blade = /obj/item/blade/steel_sword
	created_item = /obj/item/rogueweapon/greatsword/nodachi
	display_category = ITEM_CAT_WEAPONS_SWORDS

// I do not know why the kazen craftbook is so limited, so here is some more stuff because YAAAY more kazen stuff! //

/datum/anvil_recipe/kazengunite/mulyeog
	name = "Hwando"
	appro_skill = /datum/skill/craft/weaponsmithing
	i_type = "Weapons"
	req_blade = /obj/item/blade/steel_sword
	created_item = /obj/item/rogueweapon/sword/sabre/mulyeog
	display_category = ITEM_CAT_WEAPONS_SWORDS

/datum/anvil_recipe/kazengunite/armoredsandals
	name = "Armored Sandals (+1 Cured Leather)"
	additional_items = list(/obj/item/natural/hide/cured)
	created_item = /obj/item/clothing/shoes/roguetown/boots/leather/reinforced/kazengun
	display_category = ITEM_CAT_ARMOR_BOOTS

/datum/anvil_recipe/kazengunite/jingasa
	name = "Jingasa (+1 Cloth)"
	additional_items = list(/obj/item/natural/cloth)
	created_item = /obj/item/clothing/head/roguetown/helmet/kettle/jingasa
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/kazengunite/tanto
	name = "Steel Tanto"
	appro_skill = /datum/skill/craft/weaponsmithing
	i_type = "Weapons"
	req_blade = /obj/item/blade/steel_knife
	created_item = /obj/item/rogueweapon/huntingknife/idagger/steel/kazengun
	display_category = ITEM_CAT_WEAPONS_DAGGERS

/datum/anvil_recipe/kazengunite/haraate
	name = "Hansimhae Cuirass (+1 Steel, +2 Cloth)"
	additional_items = list(/obj/item/ingot/steel, /obj/item/natural/cloth, /obj/item/natural/cloth)
	created_item = /obj/item/clothing/suit/roguetown/armor/brigandine/haraate
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/kazengunite/naginata
	name = "Naginata (+1 Big Log)"
	additional_items = list(/obj/item/grown/log/tree/)
	appro_skill = /datum/skill/craft/weaponsmithing
	i_type = "Weapons"
	req_blade = /obj/item/blade/steel_polearm
	created_item = /obj/item/rogueweapon/spear/naginata
	display_category = ITEM_CAT_WEAPONS_POLEARMS

/datum/anvil_recipe/kazengunite/kanabo
	name = "Kanabo (+1 Steel, +2 Small Log)"
	appro_skill = /datum/skill/craft/weaponsmithing
	additional_items = list(/obj/item/ingot/steel, /obj/item/grown/log/tree/, /obj/item/grown/log/tree/small)
	i_type = "Weapons"
	req_blade = /obj/item/blade/steel_mace
	created_item = /obj/item/rogueweapon/mace/goden/kanabo
	display_category = ITEM_CAT_WEAPONS_MACES	

/datum/anvil_recipe/kazengunite/kodachi
	name = "Kodachi"
	appro_skill = /datum/skill/craft/weaponsmithing
	i_type = "Weapons"
	req_blade = /obj/item/blade/steel_sword
	created_item = /obj/item/rogueweapon/sword/short/kazengun
	display_category = ITEM_CAT_WEAPONS_SWORDS

/datum/anvil_recipe/kazengunite/hook
	name = "Hook Sword, Steel"
	appro_skill = /datum/skill/craft/weaponsmithing
	i_type = "Weapons"
	req_blade = /obj/item/blade/steel_sword
	created_item = /obj/item/rogueweapon/sword/sabre/hook
	display_category = ITEM_CAT_WEAPONS_SWORDS

/datum/anvil_recipe/kazengunite/ogremask
	name = "Ogre Mask"
	created_item = /obj/item/clothing/mask/rogue/facemask/steel/kazengun/full
	display_category = ITEM_CAT_ARMOR_MASKS

// Even more kazen stuff rejoice!

/datum/anvil_recipe/kazengunite/harayoroi
	name = "Hara-yoroi cuirass (+1 Steel, +2 Cloth)"
	additional_items = list(/obj/item/ingot/steel, /obj/item/natural/cloth, /obj/item/natural/cloth)
	created_item = /obj/item/clothing/suit/roguetown/armor/brigandine/harayoroi
	display_category = ITEM_CAT_ARMOR_CHESTPIECES

/datum/anvil_recipe/kazengunite/zunari
	name = "Zunari-kabuto (+1 Steel)"
	additional_items = list(/obj/item/ingot/steel)
	created_item = /obj/item/clothing/head/roguetown/helmet/heavy/kabuto/zunari
	display_category = ITEM_CAT_ARMOR_HELMETS

/datum/anvil_recipe/kazengunite/tetsubo
	name = "Tetsubo (+1 Steel, +1 Big Log)"
	additional_items = list(/obj/item/ingot/steel, /obj/item/grown/log/tree/)
	appro_skill = /datum/skill/craft/weaponsmithing
	i_type = "Weapons"
	req_blade = /obj/item/blade/steel_mace
	created_item = /obj/item/rogueweapon/mace/goden/steel/tetsubo
	display_category = ITEM_CAT_WEAPONS_MACES

/datum/anvil_recipe/kazengunite/yari
	name = "Yari (+1 Steel, +1 Big Log)"
	additional_items = list(/obj/item/ingot/steel, /obj/item/grown/log/tree/)
	appro_skill = /datum/skill/craft/weaponsmithing
	i_type = "Weapons"
	req_blade = /obj/item/blade/steel_polearm
	created_item = /obj/item/rogueweapon/spear/boar/kazengun
	display_category = ITEM_CAT_WEAPONS_POLEARMS

/datum/anvil_recipe/kazengunite/yoheihalfmask
	name = "Yohei Half-Mask"
	created_item = /obj/item/clothing/mask/rogue/facemask/steel/kazengun/yohei
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/kazengunite/yoheioni
	name = "Oni Mask"
	created_item = /obj/item/clothing/mask/rogue/facemask/steel/kazengun/full/yohei
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/kazengunite/yoheikitsune
	name = "Kitsune Mask"
	created_item = /obj/item/clothing/mask/rogue/facemask/steel/kazengun/full/yohei/kitsune
	display_category = ITEM_CAT_ARMOR_MASKS

/datum/anvil_recipe/kazengunite/soldierogremask
	name = "Soldier's Ogre Mask"
	created_item = /obj/item/clothing/mask/rogue/facemask/steel/kazengun/full/ogre
	display_category = ITEM_CAT_ARMOR_MASKS
