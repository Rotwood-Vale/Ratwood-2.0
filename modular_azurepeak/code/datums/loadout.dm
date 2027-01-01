GLOBAL_LIST_INIT(loadout_items, init_subtypes(/datum/loadout_item))

/datum/loadout_item
	var/name = "Parent loadout datum"
	var/desc
	var/path
	var/donoritem			//autoset on new if null
	var/list/ckeywhitelist
	var/triumph_cost
	var/keep_loadout_stats = FALSE	// If TRUE, item keeps default values (not nerfed)
	var/requires_nobility = FALSE	// If TRUE, it will check whether the player has the nobility quirk or noble job preference on high

/datum/loadout_item/New()
	if(isnull(donoritem))
		if(ckeywhitelist)
			donoritem = TRUE
	if (triumph_cost)
		desc += "Costs [triumph_cost] Points."

/datum/loadout_item/proc/donator_ckey_check(key)
	if(ckeywhitelist && ckeywhitelist.Find(key))
		return TRUE
	return

/datum/loadout_item/proc/nobility_check(client/character)
	if(!requires_nobility)
		return TRUE
	var/datum/preferences/player = character.prefs
	if(!player)
		return FALSE
	// Check if user has the Nobility quirk
	if(player.has_quirk(/datum/quirk/noble))
		return TRUE
	// Check if user has high priority for any noble, courtier, or yeoman job
	for(var/job_title in GLOB.noble_positions)
		if(player.job_preferences[job_title] == JP_HIGH)
			return TRUE
	for(var/job_title in GLOB.courtier_positions)
		if(player.job_preferences[job_title] == JP_HIGH)
			return TRUE
	for(var/job_title in GLOB.yeoman_positions)
		if(player.job_preferences[job_title] == JP_HIGH)
			return TRUE
	return FALSE

//Miscellaneous

/datum/loadout_item/card_deck
	name = "Card Deck"
	path = /obj/item/toy/cards/deck

/datum/loadout_item/farkle_dice
	name = "Farkle Dice Container"
	path = /obj/item/storage/pill_bottle/dice/farkle

/datum/loadout_item/gaming_dice
	name = "Gaming Dice Container"
	path = /obj/item/storage/pill_bottle/dice

/datum/loadout_item/dwarven_dice
	name = "Dwarven Dice Container"
	path = /obj/item/storage/pill_bottle/dice/dwarven

/datum/loadout_item/bakers_dozen_dice
	name = "Baker's Dozen Dice Container"
	path = /obj/item/storage/pill_bottle/dice/bakers_dozen

/datum/loadout_item/threes_away_dice
	name = "Three's Away Dice Container"
	path = /obj/item/storage/pill_bottle/dice/threes_away

/datum/loadout_item/dice_war_dice
	name = "Dice War Container"
	path = /obj/item/storage/pill_bottle/dice/dice_war

/datum/loadout_item/liars_dice
	name = "Liar's Dice Container"
	path = /obj/item/storage/pill_bottle/dice/liars_dice

/datum/loadout_item/dice_poker
	name = "Dice Poker Container"
	path = /obj/item/storage/pill_bottle/dice/dice_poker

/datum/loadout_item/chess
	name = "Foldable Chessboard"
	path = /obj/item/chessboard_folded

/datum/loadout_item/arlette_azuria
	name = "Arlette Starter Deck (Rockhill)"
	path = /obj/item/ccg_deck/starter/azuria

/datum/loadout_item/arlette_enigma
	name = "Arlette Starter Deck (Enigma)"
	path = /obj/item/ccg_deck/starter/enigma

/datum/loadout_item/arlette_naledi
	name = "Arlette Starter Deck (Naledi)"
	path = /obj/item/ccg_deck/starter/naledi

/datum/loadout_item/arlette_grenzelhoft
	name = "Arlette Starter Deck (Grenzelhoft)"
	path = /obj/item/ccg_deck/starter/grenzelhoft

/datum/loadout_item/arlette_raneshi
	name = "Arlette Starter Deck (Raneshi)"
	path = /obj/item/ccg_deck/starter/raneshi

/datum/loadout_item/arlette_gronn
	name = "Arlette Starter Deck (Gronn)"
	path = /obj/item/ccg_deck/starter/gronn

/datum/loadout_item/arlette_kazengun
	name = "Arlette Starter Deck (Kazengun)"
	path = /obj/item/ccg_deck/starter/kazengun

/datum/loadout_item/tarot_deck
	name = "Tarot Deck"
	path = /obj/item/toy/cards/deck/tarot

/datum/loadout_item/tarot_deck_majorarcana
	name = "Tarot Deck (Major Arcana)"
	path = /obj/item/toy/cards/deck/tarot/majorarcana

/datum/loadout_item/custom_book
	name = "Custom Book"
	path = /obj/item/paper/scroll/custom

/datum/loadout_item/hand_mirror
	name = "Hand Mirror"
	path = /obj/item/handmirror

//TOOLS

/datum/loadout_item/bauernwehr
	name = "Bauernwehr"
	path = /obj/item/rogueweapon/huntingknife/throwingknife/bauernwehr
	triumph_cost = 3

/datum/loadout_item/broom
	name = "broom"
	path = /obj/item/broom
	triumph_cost = 1

/datum/loadout_item/soap
	name = "soap"
	path = /obj/item/soap
	triumph_cost = 3

/datum/loadout_item/candle
	name = "candle"
	path = /obj/item/candle/yellow
	triumph_cost = 1

/datum/loadout_item/keyring
	name = "keyring"
	path = /obj/item/storage/keyring
	triumph_cost = 3

/datum/loadout_item/wooden_bowl
	name = "bowl"
	path = /obj/item/reagent_containers/glass/bowl
	triumph_cost = 1

/datum/loadout_item/wooden_cup
	name = "cup"
	path = /obj/item/reagent_containers/glass/cup/wooden
	triumph_cost = 1

/datum/loadout_item/bottle
	name = "bottle"
	path = /obj/item/reagent_containers/glass/bottle/rogue
	triumph_cost = 1

/datum/loadout_item/waterskin
	name = "Waterskin"
	path = /obj/item/reagent_containers/glass/bottle/waterskin
	triumph_cost = 2

/datum/loadout_item/flint
	name = "Flint"
	path = /obj/item/flint
	triumph_cost = 2

/datum/loadout_item/aaneedle
	name = "Thorn Needle"
	path = /obj/item/needle/thorn
	triumph_cost = 2

/datum/loadout_item/bandage_roll
	name = "Roll of Bandages"
	path = /obj/item/natural/bundle/cloth/bandage/full
	triumph_cost = 3

/datum/loadout_item/sack
	name = "Sack"
	path = /obj/item/storage/roguebag
	triumph_cost = 2

/datum/loadout_item/bedroll
	name = "Bedroll"
	path = /obj/item/bedroll
	triumph_cost = 3

/datum/loadout_item/tent_kit
	name = "Small Tent Kit"
	path = /obj/item/tent_kit
	triumph_cost = 5

/datum/loadout_item/mallet
	name = "Wooden Mallet"
	path = /obj/item/rogueweapon/hammer/wood
	triumph_cost = 3

//ANCIENT TOOLS (Ancient Alloy)

/datum/loadout_item/ancient_hammer
	name = "Ancient Hammer"
	path = /obj/item/rogueweapon/hammer/ancient/decrepit
	triumph_cost = 3

/datum/loadout_item/ancient_tongs
	name = "Ancient Tongs"
	path = /obj/item/rogueweapon/tongs/ancient
	triumph_cost = 3

/datum/loadout_item/ancient_pick
	name = "Ancient Pick"
	path = /obj/item/rogueweapon/pick/decrepit
	triumph_cost = 3

/datum/loadout_item/ancient_shovel
	name = "Ancient Shovel"
	path = /obj/item/rogueweapon/shovel/decrepit
	triumph_cost = 3

/datum/loadout_item/ancient_hoe
	name = "Ancient Hoe"
	path = /obj/item/rogueweapon/hoe/decrepit
	triumph_cost = 3

/datum/loadout_item/ancient_sickle
	name = "Ancient Sickle"
	path = /obj/item/rogueweapon/sickle/decrepit
	triumph_cost = 3

/datum/loadout_item/ancient_thresher
	name = "Ancient Thresher"
	path = /obj/item/rogueweapon/thresher/decrepit
	triumph_cost = 3

/datum/loadout_item/ancient_pitchfork
	name = "Ancient Pitchfork"
	path = /obj/item/rogueweapon/pitchfork/decrepit
	triumph_cost = 3

//COOKWARE
/datum/loadout_item/ancient_pan
	name = "Ancient Pan"
	path = /obj/item/cooking/pan/decrepit
	triumph_cost = 2

/datum/loadout_item/ancient_pot
	name = "Ancient Pot"
	path = /obj/item/reagent_containers/glass/bucket/pot/decrepit
	triumph_cost = 2

/datum/loadout_item/ancient_platter
	name = "Ancient Platter"
	path = /obj/item/cooking/platter/decrepit
	triumph_cost = 2

/datum/loadout_item/ancient_bowl
	name = "Ancient Bowl"
	path = /obj/item/reagent_containers/glass/bowl/decrepit
	triumph_cost = 2

/datum/loadout_item/ancient_mug
	name = "Ancient Mug"
	path = /obj/item/reagent_containers/glass/cup/decrepitmug
	triumph_cost = 2

/datum/loadout_item/ancient_goblet
	name = "Ancient Goblet"
	path = /obj/item/reagent_containers/glass/cup/decrepitgob
	triumph_cost = 2

/datum/loadout_item/ancient_spoon
	name = "Ancient Spoon"
	path = /obj/item/kitchen/spoon/decrepit
	triumph_cost = 2

/datum/loadout_item/ancient_fork
	name = "Ancient Fork"
	path = /obj/item/kitchen/fork/decrepit
	triumph_cost = 2

// TENT KITS

/datum/loadout_item/small_tent
    name = "Small Tent"
    path = /obj/item/tent_kit
    triumph_cost = 4

/datum/loadout_item/ger_kit
    name = "Ger Tent"
    path = /obj/item/tent_kit/ger
    triumph_cost = 6

/datum/loadout_item/yurt_tent
     name = "Yurt Tent"
     path = /obj/item/tent_kit/yurt
     triumph_cost = 8

/datum/loadout_item/bedroll
     name = "Bedroll"
     path = /obj/item/bedroll
     triumph_cost = 2

//HATS
/datum/loadout_item/shalal
	name = "Keffiyeh"
	path = /obj/item/clothing/head/roguetown/roguehood/shalal

/datum/loadout_item/tricorn
	name = "Tricorn Hat"
	path = /obj/item/clothing/head/roguetown/helmet/tricorn

/datum/loadout_item/maidband
	name = "Maid's Headband"
	path = /obj/item/clothing/head/roguetown/maidband

/datum/loadout_item/nurseveil
	name = "Nurse's Veil"
	path = /obj/item/clothing/head/roguetown/veiled

/datum/loadout_item/archercap
	name = "Archer's cap"
	path = /obj/item/clothing/head/roguetown/archercap

/datum/loadout_item/articap
	name = "Artificer's Cap"
	path = /obj/item/clothing/head/roguetown/articap

/datum/loadout_item/strawhat
	name = "Straw Hat"
	path = /obj/item/clothing/head/roguetown/strawhat

/datum/loadout_item/witchhat
	name = "Witch Hat"
	path = /obj/item/clothing/head/roguetown/witchhat

/datum/loadout_item/witchhat/old
	name = "Witch Hat (Old)"
	path = /obj/item/clothing/head/roguetown/witchhat/old

/datum/loadout_item/bardhat
	name = "Bard Hat"
	path = /obj/item/clothing/head/roguetown/bardhat

/datum/loadout_item/duelhat
	name = "Duelist Hat"
	path = /obj/item/clothing/head/roguetown/duelisthat

/datum/loadout_item/fancyhat
	name = "Fancy Hat"
	path = /obj/item/clothing/head/roguetown/fancyhat

/datum/loadout_item/head_roguetown_rosa
	name = "Obsidian hat"
	path = /obj/item/clothing/head/roguetown/rosa

/datum/loadout_item/head_roguetown_rosa_three
	name = "Velvet hat"
	path = /obj/item/clothing/head/roguetown/rosa/three

/datum/loadout_item/head_roguetown_rosa_five
	name = "Sable hat"
	path = /obj/item/clothing/head/roguetown/rosa/five

/datum/loadout_item/head_roguetown_rosa_six
	name = "Maroon hat"
	path = /obj/item/clothing/head/roguetown/rosa/six

/datum/loadout_item/furhat
	name = "Fur Hat"
	path = /obj/item/clothing/head/roguetown/hatfur

/datum/loadout_item/bluehat
	name = "Blue Hat"
	path = /obj/item/clothing/head/roguetown/hatblu

/datum/loadout_item/smokingcap
	name = "Smoking Cap"
	path = /obj/item/clothing/head/roguetown/smokingcap

/datum/loadout_item/headband
	name = "Headband"
	path = /obj/item/clothing/head/roguetown/headband

/datum/loadout_item/buckled_hat
	name = "Buckled Hat"
	path = /obj/item/clothing/head/roguetown/puritan

/datum/loadout_item/folded_hat
	name = "Folded Hat"
	path = /obj/item/clothing/head/roguetown/bucklehat

/datum/loadout_item/duelist_hat
	name = "Duelist's Hat"
	path = /obj/item/clothing/head/roguetown/duelhat

/datum/loadout_item/hood
	name = "Hood"
	path = /obj/item/clothing/head/roguetown/roguehood

/datum/loadout_item/necromhood
    name = "Necromancer Hood"
    path = /obj/item/clothing/head/roguetown/necromhood

/datum/loadout_item/turban
	name = "Turban"
	path = /obj/item/clothing/head/roguetown/turban

/datum/loadout_item/fancypurple
	name = "Fancy Turban"
	path = /obj/item/clothing/head/roguetown/turban/fancypurple

/datum/loadout_item/hijab
	name = "Hijab"
	path = /obj/item/clothing/head/roguetown/roguehood/shalal/hijab

/datum/loadout_item/heavyhood
	name = "Heavy Hood"
	path = /obj/item/clothing/head/roguetown/roguehood/shalal/heavyhood

/datum/loadout_item/nunveil
	name = "Nun Veil"
	path = /obj/item/clothing/head/roguetown/nun

/datum/loadout_item/papakha
	name = "Papakha"
	path = /obj/item/clothing/head/roguetown/papakha

/datum/loadout_item/rosa_crown
	name = "Rosa Crown"
	path = /obj/item/flowercrown/rosa

/datum/loadout_item/thorn_rosa_crown
	name = "Rosa Crown with Thorns"
	path = /obj/item/flowercrown/rosa/thorns

/datum/loadout_item/dyeable_crown
	name = "Gray Flower Crown"
	path = /obj/item/flowercrown/rosa/dyecrown

/datum/loadout_item/salvia_crown
	name = "Salvia Crown"
	path = /obj/item/flowercrown/salvia

/datum/loadout_item/matricaria_crown
	name = "Matricaria Crown"
	path = /obj/item/flowercrown/matricaria

/datum/loadout_item/calendula_crown
	name = "Calendula Crown"
	path = /obj/item/flowercrown/calendula

/datum/loadout_item/manabloom_crown
	name = "Manabloom Crown"
	path = /obj/item/flowercrown/manabloom

/datum/loadout_item/tri_grenzelhoft_hat_capless
	name = "Capless Grenzelhoft Hat"
	path = /obj/item/clothing/head/roguetown/caplessgrenzelhofthat

/datum/loadout_item/loadoutpapakha
	name = "Soft-sided papakha"
	path = /obj/item/clothing/head/roguetown/loadoutpapakha

//CLOAKS
/datum/loadout_item/tabard
	name = "Tabard"
	path = /obj/item/clothing/cloak/tabard

/datum/loadout_item/tabard/astrata
	name = "Astrata Tabard"
	path = /obj/item/clothing/cloak/templar/astrata

/datum/loadout_item/tabard/noc
	name = "Noc Tabard"
	path = /obj/item/clothing/cloak/templar/noc

/datum/loadout_item/tabard/dendor
	name = "Dendor Tabard"
	path = /obj/item/clothing/cloak/templar/dendor

/datum/loadout_item/tabard/malum
	name = "Malum Tabard"
	path = /obj/item/clothing/cloak/templar/malum

/datum/loadout_item/tabard/eora
	name = "Eora Tabard"
	path = /obj/item/clothing/cloak/templar/eora

/datum/loadout_item/tabard/pestra
	name = "Pestra Tabard"
	path = /obj/item/clothing/cloak/templar/pestra

/datum/loadout_item/tabard/ravox
	name = "Ravox Tabard"
	path = /obj/item/clothing/cloak/cleric/ravox

/datum/loadout_item/tabard/abyssor
	name = "Abyssor Tabard"
	path = /obj/item/clothing/cloak/templar/abyssor

/datum/loadout_item/tabard/necra
	name = "Abyssor Tabard"
	path = /obj/item/clothing/cloak/templar/necra

/datum/loadout_item/tabard/psydon
	name = "Psydon Tabard"
	path = /obj/item/clothing/cloak/templar/psydon

/datum/loadout_item/surcoat
	name = "Surcoat"
	path = /obj/item/clothing/cloak/stabard

/datum/loadout_item/jupon
	name = "Jupon"
	path = /obj/item/clothing/cloak/stabard/surcoat

/datum/loadout_item/cape
	name = "Cape"
	path = /obj/item/clothing/cloak/cape

/datum/loadout_item/halfcloak
	name = "Halfcloak"
	path = /obj/item/clothing/cloak/half

/datum/loadout_item/duelcape
	name = "Duelist Cape"
	path = /obj/item/clothing/cloak/duelistcape

/datum/loadout_item/ridercloak
	name = "Rider Cloak"
	path = /obj/item/clothing/cloak/half/rider

/datum/loadout_item/raincloak
	name = "Rain Cloak"
	path = /obj/item/clothing/cloak/raincloak

/datum/loadout_item/furcloak
	name = "Fur Cloak"
	path = /obj/item/clothing/cloak/raincloak/furcloak

/datum/loadout_item/direcloak
	name = "direbear cloak"
	path = /obj/item/clothing/cloak/darkcloak/bear

/datum/loadout_item/lightdirecloak
	name = "light direbear cloak"
	path = /obj/item/clothing/cloak/darkcloak/bear/light

/datum/loadout_item/volfmantle
	name = "Volf Mantle"
	path = /obj/item/clothing/cloak/volfmantle

/datum/loadout_item/eastcloak2
	name = "Leather Cloak"
	path = /obj/item/clothing/cloak/eastcloak2

/datum/loadout_item/thief_cloak
	name = "Rapscallion's Shawl"
	path = /obj/item/clothing/cloak/thief_cloak

/datum/loadout_item/wicker_cloak
	name = "Wicker Cloak"
	path = /obj/item/clothing/cloak/wickercloak
/datum/loadout_item/tabardscarlet
	name = "Tabard, Scarlet"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/tabardscarlet

/datum/loadout_item/shroudscarlet
	name = "Tabard's Shroud, Scarlet"
	path = /obj/item/clothing/head/roguetown/roguehood/shroudscarlet

/datum/loadout_item/tabardblack
	name = "Tabard, Black"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/tabardblack

/datum/loadout_item/shroudblack
	name = "Tabard's Shroud, Black"
	path = /obj/item/clothing/head/roguetown/roguehood/shroudblack

/datum/loadout_item/tabardwhite
	name = "Tabard, White"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/tabardwhite

/datum/loadout_item/shroudwhite
	name = "Tabard's Shroud, White"
	path = /obj/item/clothing/head/roguetown/roguehood/shroudwhite

/datum/loadout_item/poncho
	name = "Poncho"
	path = /obj/item/clothing/cloak/poncho

/datum/loadout_item/guardhood
	name = "Guard's Hood"
	path = /obj/item/clothing/cloak/stabard/guardhood

//SHOES
/datum/loadout_item/darkboots
	name = "Dark Boots"
	path = /obj/item/clothing/shoes/roguetown/boots

/datum/loadout_item/babouche
	name = "Babouche"
	path = /obj/item/clothing/shoes/roguetown/shalal

/datum/loadout_item/nobleboots
	name = "Noble Boots"
	path = /obj/item/clothing/shoes/roguetown/boots/nobleboot

/datum/loadout_item/sandals
	name = "Sandals"
	path = /obj/item/clothing/shoes/roguetown/sandals

/datum/loadout_item/toga_sandals
	name = "Fancy Sandals"
	path = /obj/item/clothing/shoes/roguetown/sandals/toga_sandals

/datum/loadout_item/shortboots
	name = "Short Boots"
	path = /obj/item/clothing/shoes/roguetown/shortboots

/datum/loadout_item/gladsandals
	name = "Gladiatorial Sandals"
	path = /obj/item/clothing/shoes/roguetown/gladiator

/datum/loadout_item/ridingboots
	name = "Riding Boots"
	path = /obj/item/clothing/shoes/roguetown/ridingboots

/datum/loadout_item/ankletscloth
	name = "Cloth Anklets"
	path = /obj/item/clothing/shoes/roguetown/boots/clothlinedanklets

/datum/loadout_item/ankletsfur
	name = "Fur Anklets"
	path = /obj/item/clothing/shoes/roguetown/boots/furlinedanklets

/datum/loadout_item/exoticanklets
	name = "Exotic Anklets"
	path = /obj/item/clothing/shoes/roguetown/anklets

/datum/loadout_item/rumaclanshoes
	name = "Raised Sandals"
	path = /obj/item/clothing/shoes/roguetown/armor/rumaclan

/datum/loadout_item/simpleshoes
	name = "Simple Shoes"
	path = /obj/item/clothing/shoes/roguetown/simpleshoes

/datum/loadout_item/paddedfootwraps
	name = "Padded Footwraps"
	path = /obj/item/clothing/shoes/roguetown/boots/footwraps/padded
	triumph_cost = 2

/datum/loadout_item/heleatherfootwraps
	name = "Hardened Leather Footwraps"
	path = /obj/item/clothing/shoes/roguetown/boots/footwraps/hleather
	triumph_cost = 2

//SHIRTS
/datum/loadout_item/longcoat
	name = "Longcoat"
	path = /obj/item/clothing/suit/roguetown/armor/longcoat

/datum/loadout_item/robe
	name = "Robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe

/datum/loadout_item/Necromrobe
    name = "Necromancer Robes"
    path = /obj/item/clothing/suit/roguetown/shirt/robe/necromancer

/datum/loadout_item/guilder_jacket
	name = "Guilder Jacket"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/merchant

/datum/loadout_item/phys_robe
	name = "Physicker's Robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/phys

/datum/loadout_item/feld_robe
	name = "Feldsher's Robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/feld

/datum/loadout_item/formalsilks
	name = "Formal Silks"
	path = /obj/item/clothing/suit/roguetown/shirt/undershirt/puritan

/datum/loadout_item/longshirt
	name = "Shirt"
	path = /obj/item/clothing/suit/roguetown/shirt/undershirt/black

/datum/loadout_item/shortshirt
	name = "Short-sleeved Shirt"
	path = /obj/item/clothing/suit/roguetown/shirt/shortshirt

/datum/loadout_item/sailorshirt
	name = "Striped Shirt"
	path = /obj/item/clothing/suit/roguetown/shirt/undershirt/sailor

/datum/loadout_item/sailorshirt_colorable
	name = "Striped Shirt (Colorable)"
	path = /obj/item/clothing/suit/roguetown/shirt/undershirt/sailor/colored

/datum/loadout_item/sailorjacket
	name = "Leather Jacket"
	path = /obj/item/clothing/suit/roguetown/armor/leather/vest/sailor

/datum/loadout_item/artijacket
	name = "Artificer Jacket"
	path = /obj/item/clothing/suit/roguetown/armor/leather/jacket/artijacket

/datum/loadout_item/priestrobe
	name = "Undervestments"
	path = /obj/item/clothing/suit/roguetown/shirt/undershirt/priest

/datum/loadout_item/exoticsilkbra
	name = "Exotic Silk Bra"
	path = /obj/item/clothing/suit/roguetown/shirt/exoticsilkbra

/datum/loadout_item/greenbra
	name = "Green Exotic Silk Bra"
	path = /obj/item/clothing/suit/roguetown/shirt/exoticsilkbra/green

/datum/loadout_item/redbra
	name = "Red Exotic Silk Bra"
	path = /obj/item/clothing/suit/roguetown/shirt/exoticsilkbra/red

/datum/loadout_item/bisht
	name = "Bisht"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/bisht

/datum/loadout_item/bishtpurple
	name = "Purple Bisht"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/bisht/purple

/datum/loadout_item/thawb
	name = "Thawb"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/thawb

/datum/loadout_item/thawbgold
	name = "Golden Thawb"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/thawb/gold
	triumph_cost = 1

/datum/loadout_item/bottomtunic
	name = "Low-cut Tunic"
	path = /obj/item/clothing/suit/roguetown/shirt/undershirt/lowcut

/datum/loadout_item/tribalrag
	name = "Tribal Rag"
	path = /obj/item/clothing/suit/roguetown/shirt/tribalrag

/datum/loadout_item/tunic
	name = "Tunic"
	path = /obj/item/clothing/suit/roguetown/shirt/tunic

/datum/loadout_item/stripedtunic
	name = "Striped Tunic"
	path = /obj/item/clothing/suit/roguetown/armor/workervest

/datum/loadout_item/formalshirt
	name = "Formal Shirt"
	path = /obj/item/clothing/suit/roguetown/shirt/undershirt/formal

/datum/loadout_item/servantdress
	name = "Dress, Servant"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/maid/servant

/datum/loadout_item/maiddress
	name = "Dress, Maid"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/maid

/datum/loadout_item/dress
	name = "Dress"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/gen

/datum/loadout_item/dress/bardress
	name = "Dress, Barmaid"
	path = /obj/item/clothing/suit/roguetown/shirt/dress

/datum/loadout_item/dress/chemise
	name = "Chemise"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/silkdress

/datum/loadout_item/dress/sexydress
	name = "Dress, Sheer"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/gen/sexy

/datum/loadout_item/dress/straplessdress
	name = "Dress, Strapless"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/gen/strapless

/datum/loadout_item/dress/straplessdress/alt
	name = "Dress, Strapless (Alt)"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/gen/strapless/alt

/datum/loadout_item/dress/silkydress
	name = "Dress, Silky"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/silkydress

/datum/loadout_item/dress/nobledress
	name = "Dress, Noble"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/noble

/datum/loadout_item/dress/velvetdress
	name = "Dress, Velvet"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/velvet

/datum/loadout_item/dress/winterdress_light
	name = "Dress, Cold"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/winterdress_light

/datum/loadout_item/gown
	name = "Gown, Spring"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/gown

/datum/loadout_item/gown/summer
	name = "Gown, Summer"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/gown/summergown

/datum/loadout_item/gown/fall
	name = "Gown, Fall"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/gown/fallgown

/datum/loadout_item/gown/winter
	name = "Gown, Winter"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/gown/wintergown

/datum/loadout_item/gown/silkydress
	name = "Silky Dress"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/silkydress

/datum/loadout_item/noblecoat
	name = "Fancy Coat"
	path = /obj/item/clothing/suit/roguetown/shirt/tunic/noblecoat

/datum/loadout_item/tailcoat
	name = "Tailcoat"
	path = /obj/item/clothing/armor/gambeson/tailcoat

/datum/loadout_item/leathervest
	name = "Leather Vest"
	path = /obj/item/clothing/suit/roguetown/armor/leather/vest

/datum/loadout_item/nun_habit
	name = "Nun Habit"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/nun

/datum/loadout_item/eastshirt1
	name = "Black Foreign Shirt"
	path = /obj/item/clothing/suit/roguetown/shirt/undershirt/eastshirt1

/datum/loadout_item/eastshirt2
	name = "White Foreign Shirt"
	path = /obj/item/clothing/suit/roguetown/shirt/undershirt/eastshirt2
//PANTS
/datum/loadout_item/loincloth
	name = "Loincloth"
	path = /obj/item/clothing/under/roguetown/loincloth

/datum/loadout_item/tights
	name = "Cloth Tights"
	path = /obj/item/clothing/under/roguetown/tights/black

/datum/loadout_item/leathertights
	name = "Leather Tights"
	path = /obj/item/clothing/under/roguetown/trou/leathertights

/datum/loadout_item/formalshorts
	name = "Formal Shorts"
	path = /obj/item/clothing/under/roguetown/trou/formal/shorts

/datum/loadout_item/formaltrousers
	name = "Formal Trousers"
	path = /obj/item/clothing/under/roguetown/trou/formal

/datum/loadout_item/trou
	name = "Work Trousers"
	path = /obj/item/clothing/under/roguetown/trou

/datum/loadout_item/leathertrou
	name = "Leather Trousers"
	path = /obj/item/clothing/under/roguetown/trou/leather

/datum/loadout_item/leathershorts
	name = "Leather Shorts"
	path = /obj/item/clothing/under/roguetown/heavy_leather_pants/shorts

/datum/loadout_item/sailorpants
	name = "Seafaring Pants"
	path = /obj/item/clothing/under/roguetown/tights/sailor

/datum/loadout_item/skirt
	name = "Skirt"
	path = /obj/item/clothing/under/roguetown/skirt

/datum/loadout_item/sirwal
	name = "Sirwal"
	path = /obj/item/clothing/under/roguetown/sirwal

/datum/loadout_item/thong
	name = "Thong"
	path = /obj/item/clothing/under/roguetown/thong

//ACCESSORIES
/datum/loadout_item/wrappings
	name = "Handwraps"
	path = /obj/item/clothing/wrists/roguetown/wrappings


/datum/loadout_item/bronze_duelist_goggles
	name = "Bronze Duelist Goggles"
	path = /obj/item/clothing/mask/rogue/spectacles/duelist/bronze

/datum/loadout_item/golden_spectacles
	name = "Golden Spectacles"
	path = /obj/item/clothing/mask/rogue/spectacles/golden

/datum/loadout_item/fingerless_leather_gloves
	name = "Fingerless Leather Gloves"
	path = /obj/item/clothing/gloves/roguetown/fingerless_leather

/datum/loadout_item/allwrappings
	name = "Cloth Wrappings"
	path = /obj/item/clothing/wrists/roguetown/allwrappings

/datum/loadout_item/spectacles
	name = "Spectacles"
	path = /obj/item/clothing/mask/rogue/spectacles

/datum/loadout_item/tiara
	name = "Ornate Golden Tiara"
	path = /obj/item/clothing/head/roguetown/circlet/tiara
	triumph_cost = 3
	requires_nobility = TRUE

/datum/loadout_item/monocle
	name = "Silver Monocle"
	path = /obj/item/clothing/mask/rogue/spectacles/monocle

/datum/loadout_item/gloves
	name = "Leather Gloves"
	path = /obj/item/clothing/gloves/roguetown/leather

/datum/loadout_item/fingerless
	name = "Fingerless Gloves"
	path = /obj/item/clothing/gloves/roguetown/fingerless

/datum/loadout_item/bandages
	name = "Bandages, Gloves"
	path = /obj/item/clothing/gloves/roguetown/bandages

/datum/loadout_item/exoticsilkbelt
	name = "Exotic Silk Belt"
	path = /obj/item/storage/belt/rogue/leather/exoticsilkbelt

/datum/loadout_item/greenskirt
	name = "Green Exotic Silk Belt"
	path = /obj/item/storage/belt/rogue/leather/exoticsilkbelt/skirtgreen

/datum/loadout_item/redskirt
	name = "Red Exotic Silk Belt"
	path = /obj/item/storage/belt/rogue/leather/exoticsilkbelt/skirtred

/datum/loadout_item/butlersuspenders
	name = "Suspenders"
	path = /obj/item/storage/belt/rogue/leather/suspenders/butler

/datum/loadout_item/butlersuspenders_colorable
	name = "Suspenders (Colorable)"
	path = /obj/item/storage/belt/rogue/leather/suspenders/butler/colored

/datum/loadout_item/ragmask
	name = "Rag Mask"
	path = /obj/item/clothing/mask/rogue/ragmask

/datum/loadout_item/halfmask
	name = "Halfmask"
	path = /obj/item/clothing/mask/rogue/shepherd

/datum/loadout_item/golden_half_mask
	name = "Golden Half-Mask"
	path = /obj/item/clothing/mask/rogue/lordmask

/datum/loadout_item/exoticsilkmask
	name = "Exotic Silk Mask"
	path = /obj/item/clothing/mask/rogue/exoticsilkmask

/datum/loadout_item/maskgreen
	name = "Green Exotic Silk Mask"
	path = /obj/item/clothing/mask/rogue/exoticsilkmask/green

/datum/loadout_item/maskred
	name = "Red Exotic Silk Mask"
	path = /obj/item/clothing/mask/rogue/exoticsilkmask/red

/datum/loadout_item/duelmask
	name = "Duelist's Mask"
	path = /obj/item/clothing/mask/rogue/duelmask

/datum/loadout_item/pipe
	name = "Pipe"
	path = /obj/item/clothing/mask/cigarette/pipe

/datum/loadout_item/pipewestman
	name = "Westman Pipe"
	path = /obj/item/clothing/mask/cigarette/pipe/westman

/datum/loadout_item/feather
	name = "Feather"
	path = /obj/item/natural/feather

/datum/loadout_item/cursed_collar
	name = "Cursed Collar"
	path = /obj/item/clothing/neck/roguetown/cursed_collar

/datum/loadout_item/chastity_belt
	name = "Chastity Belt"
	path = /obj/item/chastity

/datum/loadout_item/chastity_cage
	name = "Chastity Cage"
	path = /obj/item/chastity/chastity_cage

/datum/loadout_item/chastity_cage_anal
	name = "Chastity Cage with Anal Shield"
	path = /obj/item/chastity/chastity_cage/anal

/datum/loadout_item/chastity_cage_spiked
	name = "Spiked Chastity Cage"
	path = /obj/item/chastity/chastity_cage/spiked

/datum/loadout_item/chastity_cage_spiked_anal
	name = "Spiked Chastity Cage with Anal Shield"
	path = /obj/item/chastity/chastity_cage/spiked_anal

/datum/loadout_item/chastity_cage_flat
	name = "Flat Chastity Cage"
	path = /obj/item/chastity/chastity_cage/flat

/datum/loadout_item/chastity_cage_flat_anal
	name = "Flat Chastity Cage with Anal Shield"
	path = /obj/item/chastity/chastity_cage/flat/anal

/datum/loadout_item/chastity_cage_flat_spiked
	name = "Spiked Flat Chastity Cage"
	path = /obj/item/chastity/chastity_cage/flat/spiked

/datum/loadout_item/chastity_cage_flat_spiked_anal
	name = "Spiked Flat Chastity Cage with Anal Shield"
	path = /obj/item/chastity/chastity_cage/flat/spiked_anal

/datum/loadout_item/chastity_insertable
	name = "Chastity Insertable"
	path = /obj/item/chastity/chastity_belt

/datum/loadout_item/chastity_insertable_anal
	name = "Chastity Insertable with Anal Shield"
	path = /obj/item/chastity/chastity_belt/anal

/datum/loadout_item/chastity_insertable_spiked
	name = "Spiked Chastity Insertable"
	path = /obj/item/chastity/chastity_belt/spiked

/datum/loadout_item/chastity_insertable_spiked_anal
	name = "Spiked Chastity Insertable with Anal Shield"
	path = /obj/item/chastity/chastity_belt/spiked_anal

/datum/loadout_item/chastity_combination
	name = "Combination Chastity Device"
	path = /obj/item/chastity/intersex

/datum/loadout_item/chastity_combination_spiked
	name = "Spiked Combination Chastity Device"
	path = /obj/item/chastity/intersex/spiked

/datum/loadout_item/chastity_cursed
	name = "Cursed Chastity Device"
	path = /obj/item/chastity/cursed

/datum/loadout_item/wooddildo
	name = "Wooden Dildo"
	path = /obj/item/dildo/wood

/datum/loadout_item/irondildo
	name = "Iron Dildo"
	path = /obj/item/dildo/iron

/datum/loadout_item/copperdildo
	name = "Copper Dildo"
	path = /obj/item/dildo/copper

/datum/loadout_item/cloth_blindfold
	name = "Blindfold"
	path = /obj/item/clothing/mask/rogue/blindfold

/datum/loadout_item/fake_blindfold
	name = "Fake Blindfold"
	path = /obj/item/clothing/mask/rogue/blindfold/fake

/datum/loadout_item/bases
	name = "Cloth military skirt"
	path = /obj/item/storage/belt/rogue/leather/battleskirt

/datum/loadout_item/fauldedbelt
	name = "Belt with faulds"
	path = /obj/item/storage/belt/rogue/leather/battleskirt/faulds

/datum/loadout_item/breechskirt
	name = "Belt with Breechcloth"
	path = /obj/item/storage/belt/rogue/leather/battleskirt/breechcloth

/datum/loadout_item/tri_cloth_belt
	name = "Cloth Belt"
	path = /obj/item/storage/belt/rogue/leather/cloth

/datum/loadout_item/tri_kazengun_scabbard
	name = "Kazengun Cerimonial Scabbard"
	path = /obj/item/rogueweapon/scabbard/sword/kazengun/noparry/loadout
	triumph_cost = 3
	requires_nobility = TRUE

/datum/loadout_item/tri_shalal_belt
	name = "Shalal Belt"
	path = /obj/item/storage/belt/rogue/leather/shalal

// BELTS
/datum/loadout_item/leather
	name = "Leather Belt"
	path = /obj/item/storage/belt/rogue/leather

/datum/loadout_item/leather_black
	name = "Black Leather Belt"
	path = /obj/item/storage/belt/rogue/leather/black

/datum/loadout_item/doublebelt
	name = "Paired slim belts"
	path = /obj/item/storage/belt/rogue/leather/double

/datum/loadout_item/belt_cloth
	name = "Cloth Sash"
	path = /obj/item/storage/belt/rogue/leather/sash

/datum/loadout_item/jafar
	name = "Large Sash"
	path = /obj/item/storage/belt/rogue/leather/jafar

/datum/loadout_item/belt_rope
	name = "Rope Belt"
	path = /obj/item/storage/belt/rogue/leather/rope

// Religious Amulets.

/datum/loadout_item/psicross
	name = "Psydonian Cross"
	path = /obj/item/clothing/neck/roguetown/psicross

/datum/loadout_item/psicross_reform
	name = "Reformist Psycross"
	path = /obj/item/clothing/neck/roguetown/psicross/reform

/datum/loadout_item/psicross/astrata
	name = "Amulet of Astrata"
	path = /obj/item/clothing/neck/roguetown/psicross/astrata

/datum/loadout_item/psicross/noc
	name = "Amulet of Noc"
	path = /obj/item/clothing/neck/roguetown/psicross/noc

/datum/loadout_item/psicross/abyssor
	name = "Amulet of Abyssor"
	path = /obj/item/clothing/neck/roguetown/psicross/abyssor

/datum/loadout_item/psicross/xylix
	name = "Amulet of Xylix"
	path = /obj/item/clothing/neck/roguetown/psicross/xylix

/datum/loadout_item/psicross/dendor
	name = "Amulet of Dendor"
	path = /obj/item/clothing/neck/roguetown/psicross/dendor

/datum/loadout_item/psicross/necra
	name = "Amulet of Necra"
	path = /obj/item/clothing/neck/roguetown/psicross/necra

/datum/loadout_item/psicross/pestra
	name = "Amulet of Pestra"
	path = /obj/item/clothing/neck/roguetown/psicross/pestra

/datum/loadout_item/psicross/ravox
	name = "Amulet of Ravox"
	path = /obj/item/clothing/neck/roguetown/psicross/ravox

/datum/loadout_item/psicross/malum
	name = "Amulet of Malum"
	path = /obj/item/clothing/neck/roguetown/psicross/malum

/datum/loadout_item/psicross/eora
	name = "Amulet of Eora"
	path = /obj/item/clothing/neck/roguetown/psicross/eora

/datum/loadout_item/psicross/zizo
	name = "Ancient Zcross"
	path = /obj/item/clothing/neck/roguetown/psicross/inhumen/ancient

/datum/loadout_item/psicross/matthios
	name = "Amulet of Matthios"
	path = /obj/item/clothing/neck/roguetown/psicross/inhumen/matthios

/datum/loadout_item/psicross/graggar
	name = "Amulet of Graggar"
	path = /obj/item/clothing/neck/roguetown/psicross/inhumen/graggar

/datum/loadout_item/psicross/baotha
	name = "Amulet of Baotha"
	path = /obj/item/clothing/neck/roguetown/psicross/inhumen/baotha

/datum/loadout_item/psicross/ten
	name = "Amulet of Ten"
	path = /obj/item/clothing/neck/roguetown/psicross/ten

/datum/loadout_item/psicross/pagangraggar
	name = "Amulet of the Moose"
	path = /obj/item/clothing/neck/roguetown/psicross/inhumen/graggar/pagan

/datum/loadout_item/psicross/paganmatthios
	name = "Amulet of the Bear"
	path = /obj/item/clothing/neck/roguetown/psicross/inhumen/matthios/pagan

/datum/loadout_item/psicross/paganzizo
	name = "Amulet of the Wolf"
	path = /obj/item/clothing/neck/roguetown/psicross/inhumen/pagan

/datum/loadout_item/psicross/paganmbaotha
	name = "Amulet of the Leopard"
	path = /obj/item/clothing/neck/roguetown/psicross/inhumen/baotha/pagan

/datum/loadout_item/psicross/paganabyssor
	name = "Amulet of the Kraken"
	path = /obj/item/clothing/neck/roguetown/psicross/abyssor/pagan

/datum/loadout_item/psicross/pagandendor
	name = "Amulet of the Volfskinned Man"
	path = /obj/item/clothing/neck/roguetown/psicross/dendor/pagan

/datum/loadout_item/wedding_band
	name = "silver wedding band"
	path = /obj/item/clothing/ring/band

/datum/loadout_item/bronze_wedding_band
	name = "bronze wedding band"
	path = /obj/item/clothing/ring/band/bronze

/datum/loadout_item/gold_wedding_band
	name = "gold wedding band"
	path = /obj/item/clothing/ring/band/gold

/datum/loadout_item/ancient_wedding_band
	name = "ancient wedding band"
	path = /obj/item/clothing/ring/band/ancient

/datum/loadout_item/porcelain_ring
	name = "Porcelain Ring"
	path = /obj/item/clothing/ring/porcelain

/datum/loadout_item/porcelain_amulet
	name = "Porcelain Amulet"
	path = /obj/item/clothing/neck/roguetown/carved/porcelainamulet

/datum/loadout_item/chaperon
	name = "Chaperon (Normal)"
	path = /obj/item/clothing/head/roguetown/chaperon

/datum/loadout_item/chaperon/alt
	name = "Chaperon (Alt)"
	path = /obj/item/clothing/head/roguetown/chaperon/greyscale

/datum/loadout_item/chaperon/burgher
	name = "Noble's Chaperon"
	path = /obj/item/clothing/head/roguetown/chaperon/noble

/datum/loadout_item/jesterhat
	name = "Jester's Hat"
	path = /obj/item/clothing/head/roguetown/jester

/datum/loadout_item/jestertunick
	name = "Jester's Tunick"
	path = /obj/item/clothing/suit/roguetown/shirt/jester

/datum/loadout_item/jestershoes
	name = "Jester's Shoes"
	path = /obj/item/clothing/shoes/roguetown/jester

/datum/loadout_item/jestermask
	name = "Jester's Mask"
	path = /obj/item/clothing/mask/rogue/xylixmask

/datum/loadout_item/cotehardie
	name = "Fitted Coat"
	path = /obj/item/clothing/cloak/cotehardie

/datum/loadout_item/zcross_iron
	name = "Zizo Cross"
	path = /obj/item/clothing/neck/roguetown/psicross/inhumen

// NECKLACES & AMULETS
/datum/loadout_item/skull_amulet
	name = "Skull Amulet"
	path = /obj/item/clothing/neck/roguetown/skullamulet

/datum/loadout_item/collar_feldcollar
	name = "Feldcollar"
	path = /obj/item/clothing/neck/roguetown/collar/feldcollar

/datum/loadout_item/collar_surgcollar
	name = "Surgcollar"
	path = /obj/item/clothing/neck/roguetown/collar/surgcollar

/datum/loadout_item/scarf
	name = "Scarf"
	path = /obj/item/clothing/head/roguetown/scarf

// MASKS
/datum/loadout_item/skullmask
	name = "Skull Mask"
	path = /obj/item/clothing/mask/rogue/skullmask

/datum/loadout_item/physician_mask
	name = "Physician Mask"
	path = /obj/item/clothing/mask/rogue/physician

/datum/loadout_item/kitsune_mask
	name = "Old Kitsune Mask"
	path = /obj/item/clothing/mask/rogue/facemask/yoruku_kitsune

/datum/loadout_item/oni_mask
	name = "Old Oni Mask"
	path = /obj/item/clothing/mask/rogue/facemask/yoruku_oni

/datum/loadout_item/decorative_silver_mask
	name = "Tin Mask (Decorative)"
	path = /obj/item/clothing/mask/rogue/facemask/silver/decorative

/datum/loadout_item/naledi_lordmask
	name = "Old Naledi Mask"
	path = /obj/item/clothing/mask/rogue/lordmask/naledi

// CLOAKS
/datum/loadout_item/darkcloak
	name = "Dark Cloak"
	path = /obj/item/clothing/cloak/darkcloak

/datum/loadout_item/apron
	name = "Apron"
	path = /obj/item/clothing/cloak/apron

/datum/loadout_item/apron_blacksmith
	name = "Blacksmith Apron"
	path = /obj/item/clothing/cloak/apron/blacksmith

/datum/loadout_item/apron_waist
	name = "Waist Apron"
	path = /obj/item/clothing/cloak/apron/waist

/datum/loadout_item/apron_cook
	name = "Cook's Apron"
	path = /obj/item/clothing/cloak/apron/cook

/datum/loadout_item/black_cloak
	name = "Fur Overcloak"
	path = /obj/item/clothing/cloak/black_cloak

/datum/loadout_item/tribal_cloak
	name = "Tribal Cloak"
	path = /obj/item/clothing/cloak/tribal

/datum/loadout_item/maidapron
	name = "Maid's Apron"
	path = /obj/item/clothing/cloak/apron/maid

/datum/loadout_item/battlenun_cloak
	name = "Nun Cloak"
	path = /obj/item/clothing/cloak/battlenun

/datum/loadout_item/hierophant_cloak
	name = "Hierophant Cloak"
	path = /obj/item/clothing/cloak/hierophant

/datum/loadout_item/forrester_snow
	name = "Snow Forrester Cloak"
	path = /obj/item/clothing/cloak/forrestercloak/snow

/datum/loadout_item/eastcloak1
	name = "Eastern Cloak"
	path = /obj/item/clothing/cloak/eastcloak1

/datum/loadout_item/kazengun_cloak
	name = "Jinbaori"
	path = /obj/item/clothing/cloak/kazengun

/datum/loadout_item/shoulderpad_metal
	name = "Plate spaulders"
	path = /obj/item/clothing/cloak/volfmantle/shoulderpad

/datum/loadout_item/shoulderpad_leatherheavy
	name = "Leather spaulders"
	path = /obj/item/clothing/cloak/volfmantle/shoulderpad/leather

/datum/loadout_item/shoulderpad_leatherlight
	name = "Light leather spaulders"
	path = /obj/item/clothing/cloak/volfmantle/shoulderpad/lightleather

// SHOES
/datum/loadout_item/sandals
	name = "Sandals"
	path = /obj/item/clothing/shoes/roguetown/sandals

// NECK/GORGETS
/datum/loadout_item/forlorn_collar
	name = "Old Forlorn Collar"
	path = /obj/item/clothing/neck/roguetown/gorget/forlorncollar

// EASTERN CLOTHING
/datum/loadout_item/captain_robe
	name = "Eastern Flowery Robe"
	path = /obj/item/clothing/suit/roguetown/armor/basiceast/captainrobe

/datum/loadout_item/decorative_captain_robe
	name = "Decorative Flowery Robe"
	path = /obj/item/clothing/suit/roguetown/armor/basiceast/captainrobe/decorative

/datum/loadout_item/mentor_suit
	name = "Eastern Mentor Suit"
	path = /obj/item/clothing/suit/roguetown/armor/basiceast/mentorsuit

/datum/loadout_item/decorative_mentor_suit
	name = "Decorative Mentor Robe"
	path = /obj/item/clothing/suit/roguetown/armor/basiceast/mentorsuit/decorative

/datum/loadout_item/crafteast
	name = "Eastern Craft Robe"
	path = /obj/item/clothing/suit/roguetown/armor/basiceast/crafteast

/datum/loadout_item/dopoeast
	name = "Eastern dopo Robe"
	path = /obj/item/clothing/suit/roguetown/armor/basiceast

// HEADWEAR
/datum/loadout_item/nochood
	name = "Noc Hood"
	path = /obj/item/clothing/head/roguetown/nochood

/datum/loadout_item/dendormask
	name = "Briar Mask"
	path = /obj/item/clothing/head/roguetown/dendormask

/datum/loadout_item/necrahood
	name = "Necra Hood"
	path = /obj/item/clothing/head/roguetown/necrahood

/datum/loadout_item/physhood
	name = "Pestra Hood"
	path = /obj/item/clothing/head/roguetown/roguehood/phys

// ROBES - ASTRATA

/datum/loadout_item/eoramask
	name = "Eora Mask"
	path = /obj/item/clothing/head/roguetown/eoramask

/datum/loadout_item/antlerhood
	name = "Antler Hood"
	path = /obj/item/clothing/head/roguetown/antlerhood

/datum/loadout_item/briarthorns
	name = "Briar Thorns Headpiece"
	path = /obj/item/clothing/head/roguetown/padded/briarthorns

/datum/loadout_item/mentorhat
	name = "conical mentor hat"
	path = /obj/item/clothing/head/roguetown/mentorhat

/datum/loadout_item/decorative_mentorhat
	name = "decorative bamboo hat"
	path = /obj/item/clothing/head/roguetown/mentorhat/decorative

// ROBES - ASTRATA
/datum/loadout_item/robe_astrata
	name = "Sun Robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/astrata

/datum/loadout_item/hood_astrata
	name = "Sun Hood"
	path = /obj/item/clothing/head/roguetown/roguehood/astrata

/datum/loadout_item/hood_astrata_stonekeep
	name = "Sunwrought Visage"
	path = /obj/item/clothing/head/roguetown/roguehood/astrata/stonekeep

// ROBES - NOC
/datum/loadout_item/robe_noc
	name = "Moon Robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/noc

// ROBES - DENDOR
/datum/loadout_item/robe_dendor
	name = "Briar Robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/dendor

// ROBES - ABYSSOR
/datum/loadout_item/robe_abyssor
	name = "Depths Robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/abyssor

/datum/loadout_item/hood_abyssor
	name = "Depths Hood"
	path = /obj/item/clothing/head/roguetown/roguehood/abyssor

// ROBES - NECRA
/datum/loadout_item/robe_necra
	name = "Mourning Robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/necra

// ROBES - RAVOX
/datum/loadout_item/hood_ravox
	name = "Ravox Tabard Gorget"
	path = /obj/item/clothing/head/roguetown/roguehood/ravoxgorget

// ROBES - EORA
/datum/loadout_item/robe_eora
	name = "Eoran Robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/eora

//==========================
// TRIUMPH LOADOUT ITEMS
//==========================
//
// IMPORTANT INFORMATION ABOUT LOADOUT ITEMS:
// All items selected from the loadout system receive the following automatic modifications:
// - ARMOR: Set to ARMOR_PADDED_BAD (basic padded values) and ARMOR_INT_CHEST_LIGHT_BASE max integrity
// - ARMOR CLASS: Set to LIGHT for all armor pieces
// - SELL PRICE: Set to 0 (cannot be sold for profit)
// - CRIT PREVENTION: Removed from clothing items (prevent_crits set to null)
// - WEAPON DAMAGE: Reduced by 30% (force reduced to 70% of original)
// - WEAPON DEFENSE: Reduced by 50% (wdefense halved)
// - SMELT RESULT: Set to ash (cannot be smelted for materials)
// - EXAMINATION: Items show as reproductions when examined
//
// These modifications ensure loadout items provide utility and customization
// without bypassing game progression or economy balance.
// without bypassing game progression or economy balance.
//
//─────────────────────────────────────────────────────────────
// 2 TRIUMPH - Mundane Tools & Basic Items
//─────────────────────────────────────────────────────────────

// TOOLS & OBJECTS
/datum/loadout_item/tri_shovel
	name = "Shovel"
	path = /obj/item/rogueweapon/shovel
	triumph_cost = 2

/datum/loadout_item/tri_sickle
	name = "Sickle"
	path = /obj/item/rogueweapon/sickle
	triumph_cost = 2

// BLUNT WEAPONS
/datum/loadout_item/tri_woodclub
	name = "Wooden Club"
	path = /obj/item/rogueweapon/mace/woodclub
	triumph_cost = 2
	keep_loadout_stats = TRUE

// AXES
/datum/loadout_item/tri_bone_axe
	name = "Bone Axe"
	path = /obj/item/rogueweapon/stoneaxe/boneaxe
	triumph_cost = 2
	keep_loadout_stats = TRUE

/datum/loadout_item/ancient_axe
	name = "Ancient Axe"
	path = /obj/item/rogueweapon/stoneaxe/woodcut/steel/ancient
	triumph_cost = 4

// SWORDS
/datum/loadout_item/tri_stone_sword
	name = "Stone Sword"
	path = /obj/item/rogueweapon/sword/stone
	triumph_cost = 2
	keep_loadout_stats = TRUE

/datum/loadout_item/ancient_gladius
	name = "Ancient Gladius"
	path = /obj/item/rogueweapon/sword/short/gladius/ancient
	triumph_cost = 4

/datum/loadout_item/ancient_khopesh
	name = "Ancient Khopesh"
	path = /obj/item/rogueweapon/sword/sabre/ancient
	triumph_cost = 4

// DAGGERS & KNIVES
/datum/loadout_item/tri_stone_knife
	name = "Stone Knife"
	path = /obj/item/rogueweapon/huntingknife/stoneknife
	triumph_cost = 2
	keep_loadout_stats = TRUE

// MACES & BLUNT
/datum/loadout_item/ancient_mace
	name = "Ancient Mace"
	path = /obj/item/rogueweapon/mace/goden/steel/ancient
	triumph_cost = 4

// POLEARMS & SPEARS
/datum/loadout_item/tri_stone_spear
	name = "Stone Spear"
	path = /obj/item/rogueweapon/spear/stone
	triumph_cost = 2
	keep_loadout_stats = TRUE

/datum/loadout_item/tri_bone_spear
	name = "Bone Spear"
	path = /obj/item/rogueweapon/spear/bonespear
	triumph_cost = 2
	keep_loadout_stats = TRUE

/datum/loadout_item/ancient_spear
	name = "Ancient Spear"
	path = /obj/item/rogueweapon/spear/ancient/decrepit
	triumph_cost = 4

// ARMOR & CLOTHING
/datum/loadout_item/ancient_mask
	name = "Ancient Mask"
	path = /obj/item/clothing/mask/rogue/facemask/ancient
	triumph_cost = 4

/datum/loadout_item/ancient_kilt
	name = "Ancient Kilt"
	path = /obj/item/clothing/under/roguetown/chainlegs/kilt/ancient
	triumph_cost = 4

//─────────────────────────────────────────────────────────────
// 3 TRIUMPH - Wooden Polearms & Noble Clothing
//─────────────────────────────────────────────────────────────

// POLEARMS & SPEARS
/datum/loadout_item/tri_quarterstaff
	name = "Quarterstaff"
	path = /obj/item/rogueweapon/woodstaff/quarterstaff
	triumph_cost = 3
	keep_loadout_stats = TRUE

/datum/loadout_item/tri_woodstaff
	name = "Woodstaff"
	path = /obj/item/rogueweapon/woodstaff
	triumph_cost = 3
	keep_loadout_stats = TRUE

/datum/loadout_item/tri_scythe
	name = "Peasant Scythe"
	path = /obj/item/rogueweapon/scythe
	triumph_cost = 3
	keep_loadout_stats = TRUE

// CLOTHING - TABARDS & RELIGIOUS CLOAKS
/datum/loadout_item/tri_astrata_tabard
	name = "Astratan Tabard"
	path = /obj/item/clothing/cloak/templar/astratan


/datum/loadout_item/tri_malum_tabard
	name = "Malumite Tabard"
	path = /obj/item/clothing/cloak/templar/malumite

/datum/loadout_item/tri_necra_tabard
	name = "Necran Tabard"
	path = /obj/item/clothing/cloak/templar/necran

/datum/loadout_item/tri_pestra_tabard
	name = "Pestran Tabard"
	path = /obj/item/clothing/cloak/templar/pestran

/datum/loadout_item/tri_eora_tabard
	name = "Eoran Tabard"
	path = /obj/item/clothing/cloak/templar/eoran

/datum/loadout_item/tri_xylix_cloak
	name = "Xylixian Cloak"
	path = /obj/item/clothing/cloak/templar/xylixian

/datum/loadout_item/tri_psydon_tabard
	name = "Psydonian Tabard"
	path = /obj/item/clothing/cloak/psydontabard

/datum/loadout_item/tri_reform_tabard
	name = "Reformist Tabard"
	path = /obj/item/clothing/cloak/reformtabard

/datum/loadout_item/tri_abyssor_tabard
	name = "Abyssorite Tabard"
	path = /obj/item/clothing/cloak/abyssortabard

/datum/loadout_item/tri_see_tabard
	name = "See Tabard"
	path = /obj/item/clothing/cloak/templar/undivided
	triumph_cost = 4

/datum/loadout_item/tri_see_cloak
	name = "See Cloak"
	path = /obj/item/clothing/cloak/undivided
	triumph_cost = 4

/datum/loadout_item/tri_justice_tabard
	name = "Justice Tabard (Ravox)"
	path = /obj/item/clothing/cloak/templar/ravox

// CLOTHING - DRESSES & ROBES
/datum/loadout_item/tri_ornate_dress
	name = "Ornate Dress"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/silkdress/steward
	triumph_cost = 3
	requires_nobility = TRUE

/datum/loadout_item/tri_ornate_tunic
	name = "Ornate Tunic"
	path = /obj/item/clothing/suit/roguetown/shirt/tunic/silktunic
	triumph_cost = 3
	requires_nobility = TRUE

/datum/loadout_item/tri_princess_dress
	name = "Princess Dress"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/royal/princess
	triumph_cost = 3
	requires_nobility = TRUE

/datum/loadout_item/tri_royal_dress
	name = "Royal Dress"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/royal
	triumph_cost = 3
	requires_nobility = TRUE

/datum/loadout_item/tri_royal_sleeves
	name = "Royal Sleeves"
	path = /obj/item/clothing/wrists/roguetown/royalsleeves
	triumph_cost = 3
	requires_nobility = TRUE

/datum/loadout_item/tri_lady_cloak
	name = "Lady's Cloak"
	path = /obj/item/clothing/cloak/lordcloak/ladycloak
	triumph_cost = 3
	requires_nobility = TRUE

/datum/loadout_item/wedding_dress
	name = "Wedding Silk Dress"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/silkdress/weddingdress

// CLOTHING - HEADWEAR
/datum/loadout_item/tri_circlet
	name = "Circlet"
	path = /obj/item/clothing/head/roguetown/circlet
	triumph_cost = 3
	requires_nobility = TRUE

/datum/loadout_item/tri_gold_diadem
	name = "Gold Diadem"
	path = /obj/item/clothing/head/roguetown/circlet/diadem_gold
	triumph_cost = 3
	requires_nobility = TRUE

/datum/loadout_item/tri_silver_diadem
	name = "Silver Diadem"
	path = /obj/item/clothing/head/roguetown/circlet/diadem_silver
	triumph_cost = 3
	requires_nobility = TRUE

/datum/loadout_item/tri_volfhelm
	name = "Volf Helm"
	path = /obj/item/clothing/head/roguetown/helmet/leather/volfhelm
	triumph_cost = 2

/datum/loadout_item/tri_saiga
	name = "Saiga Helm"
	path = /obj/item/clothing/head/roguetown/helmet/leather/saiga
	triumph_cost = 2

// CLOTHING - JEWELRY & ACCESSORIES
/datum/loadout_item/tri_noble_amulet
	name = "Noble Amulet"
	path = /obj/item/clothing/neck/roguetown/ornateamulet/noble
	triumph_cost = 4

/datum/loadout_item/tri_shell_bracelet
	name = "Shell Bracelet"
	path = /obj/item/clothing/neck/roguetown/psicross/shell/bracelet
	triumph_cost = 2

/datum/loadout_item/tri_shell_necklace
	name = "oyster shell necklace"
	path = /obj/item/clothing/neck/roguetown/psicross/shell
	triumph_cost = 2

/datum/loadout_item/tri_gold_amulet
	name = "Gold Amulet"
	path = /obj/item/clothing/neck/roguetown/metalamulet/gold
	triumph_cost = 2

/datum/loadout_item/tri_gold_bracelets
	name = "Gold Bracelets"
	path = /obj/item/clothing/wrists/roguetown/metalbracelet/gold
	triumph_cost = 2

/datum/loadout_item/tri_gold_nosechain
	name = "Gold Nosechain"
	path = /obj/item/clothing/mask/rogue/nosechain/gold
	triumph_cost = 2

/datum/loadout_item/tri_gold_face_veil
	name = "Gold Face Veil"
	path = /obj/item/clothing/mask/rogue/chainveil/gold
	triumph_cost = 3

/datum/loadout_item/tri_silver_amulet
	name = "Silver Amulet"
	path = /obj/item/clothing/neck/roguetown/metalamulet/silver
	triumph_cost = 2

/datum/loadout_item/tri_silver_bracelets
	name = "Silver Bracelets"
	path = /obj/item/clothing/wrists/roguetown/metalbracelet/silver
	triumph_cost = 2

/datum/loadout_item/tri_silver_nosechain
	name = "Silver Nosechain"
	path = /obj/item/clothing/mask/rogue/nosechain/silver
	triumph_cost = 2

/datum/loadout_item/tri_silver_face_veil
	name = "Silver Face Veil"
	path = /obj/item/clothing/mask/rogue/chainveil/silver
	triumph_cost = 3

// CLOTHING - ARMOR (Alphabetically Ordered)
/datum/loadout_item/tri_desert_coat
	name = "Desert Coat"
	path = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy/zyb
	triumph_cost = 3

/datum/loadout_item/tri_duelist_coat
	name = "Duelist Coat"
	path = /obj/item/clothing/armor/leather/jacket/leathercoat/duelcoat
	triumph_cost = 3

/datum/loadout_item/tri_fencing_gambeson
	name = "Fencing Gambeson (Otavan)"
	path = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy/otavan
	triumph_cost = 6

/datum/loadout_item/tri_fencing_shirt
	name = "Fencing Shirt (Padded)"
	path = /obj/item/clothing/suit/roguetown/shirt/freifechter
	triumph_cost = 3

/datum/loadout_item/tri_fencing_shirt_shepherd
	name = "Shepherd's Shirt (Padded)"
	path = /obj/item/clothing/suit/roguetown/shirt/freifechter/shepherd
	triumph_cost = 3

/datum/loadout_item/tri_fencing_vest_shepherd
	name = "Shepherd's Vest (Padded)"
	path = /obj/item/clothing/suit/roguetown/armor/leather/heavy/shepherd
	triumph_cost = 3

/datum/loadout_item/tri_gambeson
	name = "Gambeson"
	path = /obj/item/clothing/suit/roguetown/armor/gambeson
	triumph_cost = 3

/datum/loadout_item/tri_gambeson_light
	name = "Gambeson (Light)"
	path = /obj/item/clothing/suit/roguetown/armor/gambeson/light
	triumph_cost = 2

/datum/loadout_item/tri_gambeson_padded
	name = "Gambeson (Padded)"
	path = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy
	triumph_cost = 3

/datum/loadout_item/tri_grenzelhoft_hipshirt
	name = "Grenzelhoft Hip-Shirt"
	path = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy/grenzelhoft
	triumph_cost = 3

/datum/loadout_item/tri_hammerhold_byrine_chausses
	name = "Byrine Chausses"
	path = /obj/item/clothing/under/roguetown/chainlegs/hammerhold
	triumph_cost = 4

/datum/loadout_item/tri_hammerhold_byrine_gloves
	name = "Byrine Gloves"
	path = /obj/item/clothing/gloves/roguetown/chain/hammerhold
	triumph_cost = 4

/datum/loadout_item/tri_hammerhold_byrine_hauberk
	name = "Byrine"
	path = /obj/item/clothing/suit/roguetown/armor/brigandine/hammerhold
	triumph_cost = 6

/datum/loadout_item/tri_hammerhold_fur_pants
	name = "Fur Pants"
	path = /obj/item/clothing/under/roguetown/trou/leather/hammerhold
	triumph_cost = 4

/datum/loadout_item/tri_hammerhold_bone_gloves
	name = "Bone Gloves"
	path = /obj/item/clothing/gloves/roguetown/angle/hammerholdfur
	triumph_cost = 4

/datum/loadout_item/tri_hierophant_gambeson
	name = "Hierophant Gambeson"
	path = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy/hierophant
	triumph_cost = 6

/datum/loadout_item/tri_hammerhold_ravager_mantle
	name = "Ravager Mantle"
	path = /obj/item/clothing/suit/roguetown/armor/leather/heavy/hammerhold
	triumph_cost = 6

/datum/loadout_item/tri_huus_quyaq
	name = "Huus Quyaq (Northern)"
	path = /obj/item/clothing/suit/roguetown/armor/leather/Huus_quyaq
	triumph_cost = 3

/datum/loadout_item/tri_kurche
	name = "Kurche (Gronn)"
	path = /obj/item/clothing/suit/roguetown/armor/kurche
	triumph_cost = 6

/datum/loadout_item/tri_leather_cuirass
	name = "Leather Cuirass"
	path = /obj/item/clothing/suit/roguetown/armor/leather/cuirass
	triumph_cost = 3

/datum/loadout_item/tri_leather_corslet
	name = "Leather Corslet"
	path = /obj/item/clothing/suit/roguetown/armor/leather/bikini
	triumph_cost = 3

/datum/loadout_item/corset
	name = "Corset"
	path = /obj/item/clothing/suit/roguetown/armor/corset

/datum/loadout_item/tri_moose_hood
	name = "Moose Hood (Shaman)"
	path = /obj/item/clothing/head/roguetown/helmet/leather/shaman_hood
	triumph_cost = 4

/datum/loadout_item/tri_ornate_tailcoat
	name = "Ornate Tailcoat"
	path = /obj/item/clothing/suit/roguetown/shirt/coat/steward
	triumph_cost = 3
	requires_nobility = TRUE

/datum/loadout_item/tri_otavan_gambeson
	name = "Otavan Gambeson"
	path = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy/otavan
	triumph_cost = 6

/datum/loadout_item/tri_padded_caftan
	name = "Padded Caftan"
	path = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy/chargah
	triumph_cost = 3

/datum/loadout_item/padded_kini
	name = "Padded corslet"
	path = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy/bikini
	triumph_cost = 3

/datum/loadout_item/tri_pontifex_gambeson
	name = "Pontifex Gambeson"
	path = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy/pontifex
	triumph_cost = 3

/datum/loadout_item/tri_psyaltrist_leather
	name = "Psyaltrist Leather"
	path = /obj/item/clothing/suit/roguetown/armor/leather/studded/psyaltrist
	triumph_cost = 6

/datum/loadout_item/tri_zyb_coat
	name = "Desert Coat"
	path = /obj/item/clothing/suit/roguetown/armor/leather/heavy/coat/zyb
	triumph_cost = 3

/datum/loadout_item/tri_zyb_gambeson
	name = "Desert Gambeson"
	path = /obj/item/clothing/suit/roguetown/armor/gambeson/heavy/zyb
	triumph_cost = 3

/datum/loadout_item/tri_shamanic_coat
	name = "Shamanic Coat"
	path = /obj/item/clothing/suit/roguetown/armor/leather/heavy/coat/atgervi
	triumph_cost = 3

/datum/loadout_item/tri_spellcaster_hat
	name = "Spellcaster Hat"
	path = /obj/item/clothing/head/roguetown/spellcasterhat
	triumph_cost = 2

/datum/loadout_item/tri_steppe_coat
	name = "Steppe Coat"
	path = /obj/item/clothing/suit/roguetown/armor/leather/heavy/coat/steppe
	triumph_cost = 3

// HELMETS AND HEADWEAR (Alphabetically Ordered)
/datum/loadout_item/tri_grenzelhoft_hat
	name = "Grenzelhoft Hat"
	path = /obj/item/clothing/head/roguetown/grenzelhofthat
	triumph_cost = 2

/datum/loadout_item/tri_hierophant_hood
	name = "Hierophant Hood"
	path = /obj/item/clothing/head/roguetown/roguehood/hierophant
	triumph_cost = 2

/datum/loadout_item/tri_armorhood_hood
	name = "Studded Leather Hood"
	path = /obj/item/clothing/head/roguetown/helmet/leather/armorhood/advanced
	triumph_cost = 2

/datum/loadout_item/tri_pontifex_hood
	name = "Pontifex Hood"
	path = /obj/item/clothing/head/roguetown/roguehood/pontifex
	triumph_cost = 2

/datum/loadout_item/tri_zyb_hijab
	name = "Desert Hijab"
	path = /obj/item/clothing/head/roguetown/roguehood/shalal/hijab/zyb
	triumph_cost = 2


// GLOVES (Alphabetically Ordered)
/datum/loadout_item/tri_atgervi_gloves
	name = "Atgervi Gloves"
	path = /obj/item/clothing/gloves/roguetown/angle/atgervi
	triumph_cost = 2

/datum/loadout_item/tri_eastern_gloves
	name = "Eastern Gloves"
	path = /obj/item/clothing/gloves/roguetown/eastgloves2
	triumph_cost = 2

/datum/loadout_item/tri_grenzelhoft_gloves
	name = "Grenzelhoft Gloves"
	path = /obj/item/clothing/gloves/roguetown/angle/grenzelgloves
	triumph_cost = 2

/datum/loadout_item/tri_kote_gloves
	name = "Kote Gauntlets"
	path = /obj/item/clothing/gloves/roguetown/plate/kote
	triumph_cost = 2

/datum/loadout_item/tri_otavan_gloves
	name = "Otavan Gloves"
	path = /obj/item/clothing/gloves/roguetown/otavan
	triumph_cost = 4

/datum/loadout_item/tri_pontifex_gloves
	name = "Pontifex Gloves"
	path = /obj/item/clothing/gloves/roguetown/bandages/pontifex
	triumph_cost = 2

// BOOTS & SHOES (Alphabetically Ordered)
/datum/loadout_item/tri_atgervi_boots
	name = "Atgervi Boots"
	path = /obj/item/clothing/shoes/roguetown/boots/leather/reinforced/atgervi

/datum/loadout_item/tri_grenzelhoft_boots
	name = "Grenzelhoft Boots"
	path = /obj/item/clothing/shoes/roguetown/boots/grenzelhoft


/datum/loadout_item/tri_kazengun_boots
	name = "Kazengun Boots"
	path = /obj/item/clothing/shoes/roguetown/boots/leather/reinforced/kazengun


/datum/loadout_item/tri_otavan_boots
	name = "Otavan Boots"
	path = /obj/item/clothing/shoes/roguetown/boots/otavan
	triumph_cost = 3


/datum/loadout_item/tri_rumaclan_boots
	name = "Ruma Clan Boots"
	path = /obj/item/clothing/shoes/roguetown/armor/rumaclan


/datum/loadout_item/tri_shalal_boots
	name = "Shalal Boots"
	path = /obj/item/clothing/shoes/roguetown/shalal


// PANTS (Alphabetically Ordered)
/datum/loadout_item/tri_atgervi_pants
	name = "Atgervi Fur Pants"
	path = /obj/item/clothing/under/roguetown/trou/leather/atgervi
	triumph_cost = 4

/datum/loadout_item/tri_eastern_pants_1
	name = "Eastern Pants (Black)"
	path = /obj/item/clothing/under/roguetown/heavy_leather_pants/eastpants1
	triumph_cost = 2

/datum/loadout_item/tri_eastern_pants_2
	name = "Eastern Pants (White)"
	path = /obj/item/clothing/under/roguetown/heavy_leather_pants/eastpants2
	triumph_cost = 2

/datum/loadout_item/tri_grenzelhoft_pants
	name = "Grenzelhoft Pants"
	path = /obj/item/clothing/under/roguetown/heavy_leather_pants/grenzelpants
	triumph_cost = 2

/datum/loadout_item/tri_otavan_pants
	name = "Otavan Pants"
	path = /obj/item/clothing/under/roguetown/heavy_leather_pants/otavan
	triumph_cost = 4

/datum/loadout_item/tri_otavan_generic_pants
	name = "Otavan Pants (Generic)"
	path = /obj/item/clothing/under/roguetown/heavy_leather_pants/otavan/generic
	triumph_cost = 4

/datum/loadout_item/tri_kazengun_pants
	name = "Kazengun Pants"
	path = /obj/item/clothing/under/roguetown/heavy_leather_pants/kazengun
	triumph_cost = 2

/datum/loadout_item/tri_pontifex_pants
	name = "Pontifex Pants"
	path = /obj/item/clothing/under/roguetown/trou/leather/pontifex
	triumph_cost = 2

/datum/loadout_item/tri_zyb_pants
	name = "Zybantine Pants"
	path = /obj/item/clothing/under/roguetown/trou/leather/pontifex/zyb
	triumph_cost = 2


// CLOAKS & CAPES (Alphabetically Ordered)
/datum/loadout_item/tri_eastern_cloak_1
	name = "Eastern Cloak"
	path = /obj/item/clothing/cloak/eastcloak1


/datum/loadout_item/tri_hierophant_cloak
	name = "Hierophant Cloak"
	path = /obj/item/clothing/cloak/hierophant

/datum/loadout_item/tri_kazengun_cloak
	name = "Kazengun Cloak"
	path = /obj/item/clothing/cloak/kazengun



// NECK ACCESSORIES (Alphabetically Ordered)

/datum/loadout_item/tri_fencerguard
	name = "Fencerguard"
	path = /obj/item/clothing/neck/roguetown/fencerguard
	triumph_cost = 4

/datum/loadout_item/tri_naledi_cross
	name = "Naledi Psicross"
	path = /obj/item/clothing/neck/roguetown/psicross/naledi

/datum/loadout_item/woolencollar
	name = "Woolen Collar"
	path = /obj/item/clothing/neck/roguetown/collar/woolen

// MASKS (Alphabetically Ordered)

// SHIRTS & ROBES (Alphabetically Ordered)
/datum/loadout_item/tri_hierophant_robe
	name = "Hierophant Robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/hierophant
	triumph_cost = 2

/datum/loadout_item/tri_pontifex_robe
	name = "Pontifex Robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/pointfex
	triumph_cost = 2

/datum/loadout_item/slitteddress
	name = "Slitted dress"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/slit

/datum/loadout_item/spellsinger_robe
	name = "Spellsinger Robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/spellcasterrobe
	triumph_cost = 2

// POLEARMS & STAVES
/datum/loadout_item/tri_naledi_staff
	name = "Naledi Staff (Decorative)"
	path = /obj/item/rogueweapon/woodstaff/decorative
	triumph_cost = 3


//─────────────────────────────────────────────────────────────
// 10 TRIUMPH - Lord's Cloak
//─────────────────────────────────────────────────────────────

// CLOTHING - CLOAKS
/datum/loadout_item/tri_lord_cloak
	name = "Lord's Cloak"
	path = /obj/item/clothing/cloak/lordcloak
	triumph_cost = 10
	requires_nobility = TRUE

//==========================
//Donator Section
//==========================
//All these items are stored in the donator_fluff.dm in the azure modular folder for simplicity.
//All should be subtypes of existing weapons/clothes/armor/gear, whatever, to avoid balance issues I guess. Idk, I'm not your boss.

/datum/loadout_item/donator_plex
	name = "Donator Kit - Rapier di Aliseo"
	path = /obj/item/enchantingkit/plexiant
	ckeywhitelist = list("plexiant")

/datum/loadout_item/donator_sru
	name = "Donator Kit - Emerald Dress"
	path = /obj/item/enchantingkit/srusu
	ckeywhitelist = list("cheekycrenando")

/datum/loadout_item/donator_strudel
	name = "Donator Kit - Grenzelhoftian Mage Vest"
	path = /obj/item/enchantingkit/strudle
	ckeywhitelist = list("toasterstrudes")

/datum/loadout_item/donator_bat
	name = "Donator Kit - Handcarved Harp"
	path = /obj/item/enchantingkit/bat
	ckeywhitelist = list("kitchifox")

/datum/loadout_item/donator_mansa
	name = "Donator Kit - Wortträger"
	path = /obj/item/enchantingkit/ryebread
	ckeywhitelist = list("pepperoniplayboy")	//Byond maybe doesn't like spaces. If a name has a space, do it as one continious name.

/datum/loadout_item/donator_rebel
	name = "Donator Kit - Gilded Sallet"
	path = /obj/item/enchantingkit/rebel
	ckeywhitelist = list("rebel0")

/datum/loadout_item/donator_bigfoot
	name = "Donator Kit - Gilded Knight Helm"
	path = /obj/item/enchantingkit/bigfoot
	ckeywhitelist = list("bigfoot02")

/datum/loadout_item/donator_bigfoot_axe
	name = "Donator kit - Gilded Greataxe"
	path = /obj/item/enchantingkit/bigfoot_axe
	ckeywhitelist = list("bigfoot02")

/datum/loadout_item/donator_zydras
	name = "Donator Kit - Padded silky dress"
	path = /obj/item/enchantingkit/zydras
	ckeywhitelist = list("1ceres")

/datum/loadout_item/leather_collar
	name = "Leather Collar"
	path = /obj/item/clothing/neck/roguetown/collar/leather

/datum/loadout_item/cowbell_collar
	name = "Cowbell Collar"
	path = /obj/item/clothing/neck/roguetown/collar/cowbell

/datum/loadout_item/catbell_collar
	name = "Catbell Collar"
	path = /obj/item/clothing/neck/roguetown/collar/catbell

/datum/loadout_item/catbell
	name = "Catbell"
	path = /obj/item/catbell

/datum/loadout_item/cowbell
	name = "Cowbell"
	path = /obj/item/catbell/cow

/datum/loadout_item/rope_leash
	name = "Rope Leash"
	path = /obj/item/leash

/datum/loadout_item/leather_leash
	name = "Leather Leash"
	path = /obj/item/leash/leather

/datum/loadout_item/chain_leash
	name = "Chain Leash"
	path = /obj/item/leash/chain

/datum/loadout_item/magic_recipes
	name = "Guide to Arcyne"
	path = /obj/item/recipe_book/magic

/datum/loadout_item/alch_recipes
	name = "Guide to Alchemy"
	path = /obj/item/recipe_book/alchemy

/datum/loadout_item/leather_recipes
	name = "Guide to Leatherworking"
	path = /obj/item/recipe_book/leatherworking

/datum/loadout_item/sewing_recipes
	name = "Guide to Tailoring"
	path = /obj/item/recipe_book/sewing

/datum/loadout_item/smith_recipes
	name = "Guide to Smithing"
	path = /obj/item/recipe_book/blacksmithing

/datum/loadout_item/engi_recipes
	name = "Guide to Engineering"
	path = /obj/item/recipe_book/engineering

/datum/loadout_item/build_recipes
	name = "Guide to Building"
	path = /obj/item/recipe_book/builder

/datum/loadout_item/potter_recipes
	name = "Guide to Pottery"
	path = /obj/item/recipe_book/ceramics

/datum/loadout_item/survival_recipes
	name = "Guide to Survival"
	path = /obj/item/recipe_book/survival

/datum/loadout_item/cooking_recipes
	name = "Guide to Cooking"
	path = /obj/item/recipe_book/cooking

/datum/loadout_item/tenbibble
	name = "The Verses and Acts of the Ten"
	path = /obj/item/book/rogue/bibble

/datum/loadout_item/psybibble
	name = "Tome of Psydon"
	path = /obj/item/book/rogue/bibble/psy

/datum/loadout_item/zizobibble
	name = "Lexicon of Her Truth"
	path = /obj/item/book/rogue/bibble/zizo

/datum/loadout_item/baothabible
	name = "Book of Revelry"
	path = /obj/item/book/rogue/bibble/baotha

//COSMETICS (Perfumes & Lipsticks)

/datum/loadout_item/perfume_lavender
	name = "Lavender Perfume"
	path = /obj/item/perfume/lavender
	triumph_cost = 2

/datum/loadout_item/perfume_cherry
	name = "Cherry Perfume"
	path = /obj/item/perfume/cherry
	triumph_cost = 2

/datum/loadout_item/perfume_rose
	name = "Rose Perfume"
	path = /obj/item/perfume/rose
	triumph_cost = 2

/datum/loadout_item/perfume_jasmine
	name = "Jasmine Perfume"
	path = /obj/item/perfume/jasmine
	triumph_cost = 2

/datum/loadout_item/perfume_mint
	name = "Mint Perfume"
	path = /obj/item/perfume/mint
	triumph_cost = 2

/datum/loadout_item/perfume_vanilla
	name = "Vanilla Perfume"
	path = /obj/item/perfume/vanilla
	triumph_cost = 2

/datum/loadout_item/perfume_pear
	name = "Pear Perfume"
	path = /obj/item/perfume/pear
	triumph_cost = 2

/datum/loadout_item/perfume_strawberry
	name = "Strawberry Perfume"
	path = /obj/item/perfume/strawberry
	triumph_cost = 2

/datum/loadout_item/perfume_cinnamon
	name = "Cinnamon Perfume"
	path = /obj/item/perfume/cinnamon
	triumph_cost = 2

/datum/loadout_item/perfume_frankincense
	name = "Frankincense Perfume"
	path = /obj/item/perfume/frankincense
	triumph_cost = 2

/datum/loadout_item/perfume_sandalwood
	name = "Sandalwood Perfume"
	path = /obj/item/perfume/sandalwood
	triumph_cost = 2

/datum/loadout_item/perfume_myrrh
	name = "Myrrh Perfume"
	path = /obj/item/perfume/myrrh
	triumph_cost = 2

/datum/loadout_item/lipstick_red
	name = "Red Lipstick"
	path = /obj/item/azure_lipstick
	triumph_cost = 2

/datum/loadout_item/lipstick_jade
	name = "Jade Lipstick"
	path = /obj/item/azure_lipstick/jade
	triumph_cost = 2

/datum/loadout_item/lipstick_purple
	name = "Purple Lipstick"
	path = /obj/item/azure_lipstick/purple
	triumph_cost = 2

/datum/loadout_item/lipstick_black
	name = "Black Lipstick"
	path = /obj/item/azure_lipstick/black
	triumph_cost = 2

/datum/loadout_item/hair_dye
	name = "Hair Dye Cream"
	path = /obj/item/hair_dye_cream
	triumph_cost = 2

/datum/loadout_item/branding_stick
	name = "Crude Branding Stick"
	path = /obj/item/rogueweapon/surgery/cautery/branding/crude
	triumph_cost = 1

//ADDITIONAL ITEMS

/datum/loadout_item/backpack
	name = "Backpack"
	path = /obj/item/storage/backpack/rogue/backpack
	triumph_cost = 6

/datum/loadout_item/satchel
	name = "Satchel"
	path = /obj/item/storage/backpack/rogue/satchel
	triumph_cost = 5

/datum/loadout_item/otavansatchel
	name = "Otavan Satchel"
	path = /obj/item/storage/backpack/rogue/satchel/otavan
	triumph_cost = 5

/datum/loadout_item/shortsatchel
	name = "Short Satchel"
	path = /obj/item/storage/backpack/rogue/satchel/short
	triumph_cost = 4

/datum/loadout_item/saddle
	name = "Saddle"
	path = /obj/item/natural/saddle
	triumph_cost = 4

/datum/loadout_item/pouches
	name = "Pouche"
	path = /obj/item/storage/belt/rogue/pouch
	triumph_cost = 3

/datum/loadout_item/swatchbook
	name = "Tailor's Swatchbook"
	path = /obj/item/book/rogue/swatchbook
	triumph_cost = 3

/datum/loadout_item/parasol
	name = "Paper Parasol"
	path = /obj/item/rogueweapon/mace/parasol
	triumph_cost = 3

/datum/loadout_item/scabbard
	name = "Scabbard"
	path = /obj/item/rogueweapon/scabbard/sword
	triumph_cost = 1

/datum/loadout_item/scabbard/noble
	name = "Noble Scabbard"
	path = /obj/item/rogueweapon/scabbard/sword/noble
	triumph_cost = 2
	requires_nobility = TRUE

/datum/loadout_item/scabbard/royal
	name = "Royal Scabbard"
	path = /obj/item/rogueweapon/scabbard/sword/royal
	triumph_cost = 3
	requires_nobility = TRUE

/datum/loadout_item/scabbard/sheathe/noble
	name = "Noble Sheathe"
	path = /obj/item/rogueweapon/scabbard/sheath/noble
	triumph_cost = 1
	requires_nobility = TRUE

/datum/loadout_item/scabbard/sheathe/royal
	name = "Royal Sheathe"
	path = /obj/item/rogueweapon/scabbard/sheath/royal
	triumph_cost = 1
	requires_nobility = TRUE

/datum/loadout_item/greatweaponstrap
	name = "Great Weapon Strap"
	path = /obj/item/rogueweapon/scabbard/gwstrap
	triumph_cost = 2

//INSTRUMENTS

/datum/loadout_item/accordion
	name = "Accordion"
	path = /obj/item/rogue/instrument/accord
	triumph_cost = 1

/datum/loadout_item/bagpipe
	name = "Bagpipe"
	path = /obj/item/rogue/instrument/bagpipe
	triumph_cost = 1

/datum/loadout_item/banjo
	name = "Banjo"
	path = /obj/item/rogue/instrument/banjo
	triumph_cost = 1

/datum/loadout_item/drum
	name = "Drum"
	path = /obj/item/rogue/instrument/drum
	triumph_cost = 1

/datum/loadout_item/flute
	name = "Flute"
	path = /obj/item/rogue/instrument/flute
	triumph_cost = 1

/datum/loadout_item/guitar
	name = "Guitar"
	path = /obj/item/rogue/instrument/guitar
	triumph_cost = 1

/datum/loadout_item/harmonica
	name = "Harmonica"
	path = /obj/item/rogue/instrument/harmonica
	triumph_cost = 1

/datum/loadout_item/harp
	name = "Harp"
	path = /obj/item/rogue/instrument/harp
	triumph_cost = 1

/datum/loadout_item/hurdygurdy
	name = "Hurdy-Gurdy"
	path = /obj/item/rogue/instrument/hurdygurdy
	triumph_cost = 1

/datum/loadout_item/jawharp
	name = "Jaw Harp"
	path = /obj/item/rogue/instrument/jawharp
	triumph_cost = 1

/datum/loadout_item/lute
	name = "Lute"
	path = /obj/item/rogue/instrument/lute
	triumph_cost = 1

/datum/loadout_item/psyaltery
	name = "Psyaltery"
	path = /obj/item/rogue/instrument/psyaltery
	triumph_cost = 1

/datum/loadout_item/shamisen
	name = "Shamisen"
	path = /obj/item/rogue/instrument/shamisen
	triumph_cost = 1

/datum/loadout_item/trumpet
	name = "Trumpet"
	path = /obj/item/rogue/instrument/trumpet
	triumph_cost = 1

/datum/loadout_item/viola
	name = "Viola"
	path = /obj/item/rogue/instrument/viola
	triumph_cost = 1

/datum/loadout_item/vocaltalisman
	name = "Vocal Talisman"
	path = /obj/item/rogue/instrument/vocals
	triumph_cost = 1

// Unique stuff that doesn't quite fit anywhere else.

/datum/loadout_item/kazengunite_smithing_manual
	name = "Kajutsu no Densho"
	desc = "A Kazengunite smithing manual. Unlocks kazengunite armor and weapon recipes at the anvil when read — requires knowledge of Kazengunese. "
	path = /obj/item/book/granter/trait/kazengunite_smith
	triumph_cost = 3

//CAPARISONS

/datum/loadout_item/caparison
	name = "Caparison"
	path = /obj/item/caparison

/datum/loadout_item/caparison/psy
	name = "Psydonite Caparison"
	path = /obj/item/caparison/psy

/datum/loadout_item/caparison/astrata
	name = "Astratan Caparison"
	path = /obj/item/caparison/astrata

/datum/loadout_item/caparison/eora
	name = "Eoran Caparison"
	path = /obj/item/caparison/eora

/datum/loadout_item/caparison/azure
	name = "Ducal Caparison"
	path = /obj/item/caparison/azure

/datum/loadout_item/caparison/fogbeast
	name = "Fogbeast Caparison"
	path = /obj/item/caparison/fogbeast

/datum/loadout_item/caparison/fogbeast/azure
	name = "Ducal Caparison (Fogbeast)"
	path = /obj/item/caparison/fogbeast/azure

/datum/loadout_item/cloak_absolutionistrobe_black
	name = "Blessed robe"
	path = /obj/item/clothing/cloak/absolutionistrobe/black

/datum/loadout_item/cloak_apron_waist_maid
	name = "Maid apron"
	path = /obj/item/clothing/cloak/apron/waist/maid

/datum/loadout_item/cloak_bandolier
	name = "Bandolier"
	path = /obj/item/clothing/cloak/bandolier

/datum/loadout_item/cloak_bandolier_inq
	name = "Inquisitorial bandolier"
	path = /obj/item/clothing/cloak/bandolier/inq

/datum/loadout_item/cloak_bishop
	name = "Bishop cape"
	path = /obj/item/clothing/cloak/bishop

/datum/loadout_item/cloak_cape_inquisitorgold
	name = "Golden order cloak"
	path = /obj/item/clothing/cloak/cape/inquisitorgold

/datum/loadout_item/cloak_cape_inquisitorsilver
	name = "Silver order cloak"
	path = /obj/item/clothing/cloak/cape/inquisitorsilver

/datum/loadout_item/cloak_etrcape
	name = "Wanderer's cape"
	path = /obj/item/clothing/cloak/etrcape

/datum/loadout_item/cloak_half_duelcape
	name = "Duelist cape (duelcape)"
	path = /obj/item/clothing/cloak/half/duelcape

/datum/loadout_item/cloak_half_shadowcloak_spymaster
	name = "Hand's cloak"
	path = /obj/item/clothing/cloak/half/shadowcloak/spymaster

/datum/loadout_item/cloak_poncho_fancycoat
	name = "Fancy coat (fancycoat)"
	path = /obj/item/clothing/cloak/poncho/fancycoat

/datum/loadout_item/cloak_poncho_fancycoat_trimmed
	name = "Trimmed fancy coat"
	path = /obj/item/clothing/cloak/poncho/fancycoat/trimmed

/datum/loadout_item/cloak_rangercloak
	name = "Ranger cloak"
	path = /obj/item/clothing/cloak/rangercloak

/datum/loadout_item/cloak_rosa
	name = "Regal cloak"
	path = /obj/item/clothing/cloak/rosa

/datum/loadout_item/cloak_rosa_two
	name = "Courtly cloak"
	path = /obj/item/clothing/cloak/rosa/two

/datum/loadout_item/cloak_sash
	name = "Sash"
	path = /obj/item/clothing/cloak/sash

/datum/loadout_item/cloak_sash_dupatta
	name = "Dupatta"
	path = /obj/item/clothing/cloak/sash/dupatta

/datum/loadout_item/cloak_scaledcloak
	name = "Scaled cloak"
	path = /obj/item/clothing/cloak/scaledcloak

/datum/loadout_item/cloak_scout
	name = "Scout cloak"
	path = /obj/item/clothing/cloak/scout

/datum/loadout_item/cloak_sheriff
	name = "Sheriff's cloak"
	path = /obj/item/clothing/cloak/sheriff

/datum/loadout_item/cloak_sleevedtabard
	name = "Sleeved tabard"
	path = /obj/item/clothing/cloak/sleevedtabard

/datum/loadout_item/cloak_tabard_psydontabard_black
	name = "Blessed tabard"
	path = /obj/item/clothing/cloak/tabard/psydontabard/black

/datum/loadout_item/cloak_tabard_psydontabard_white
	name = "Traditional tabard"
	path = /obj/item/clothing/cloak/tabard/psydontabard/white

/datum/loadout_item/cloak_tabard_psydontabard_white_alt
	name = "Opened traditional tabard"
	path = /obj/item/clothing/cloak/tabard/psydontabard/white/alt

/datum/loadout_item/cloak_tabard_stabard_crusader
	name = "Surcoat of the golden order"
	path = /obj/item/clothing/cloak/tabard/stabard/crusader

/datum/loadout_item/cloak_tabard_stabard_crusader_astrata
	name = "Surcoat of the golden order (astrata)"
	path = /obj/item/clothing/cloak/tabard/stabard/crusader/astrata

/datum/loadout_item/cloak_tabard_stabard_crusader_bsteel
	name = "Surcoat of the blacksteel order"
	path = /obj/item/clothing/cloak/tabard/stabard/crusader/bsteel

/datum/loadout_item/cloak_tabard_stabard_crusader_heavy
	name = "Overvestments"
	path = /obj/item/clothing/cloak/tabard/stabard/crusader/heavy

/datum/loadout_item/cloak_tabard_stabard_crusader_t
	name = "Surcoat of the silver order"
	path = /obj/item/clothing/cloak/tabard/stabard/crusader/t

/datum/loadout_item/cloak_tabard_stabard_crusader_t_astrata
	name = "Surcoat of the silver order (astrata)"
	path = /obj/item/clothing/cloak/tabard/stabard/crusader/t/astrata

/datum/loadout_item/cloak_tabard_stabard_crusader_t_see
	name = "Surcoat of the silver order (see)"
	path = /obj/item/clothing/cloak/tabard/stabard/crusader/t/see

/datum/loadout_item/cloak_tabard_stabard_crusader_see
	name = "Surcoat of the golden order (see)"
	path = /obj/item/clothing/cloak/tabard/stabard/crusader/see

/datum/loadout_item/cloak_tabard_stabard_surcoat_short
	name = "Short jupon"
	path = /obj/item/clothing/cloak/tabard/stabard/surcoat/short

/datum/loadout_item/cloak_tabard_toga
	name = "Toga (toga)"
	path = /obj/item/clothing/cloak/tabard/toga

/datum/loadout_item/cloak_tabard_toga_alt
	name = "Bared toga"
	path = /obj/item/clothing/cloak/tabard/toga/alt

/datum/loadout_item/cloak_tabard_toga_dress
	name = "Toga (dress)"
	path = /obj/item/clothing/cloak/tabard/toga/dress

/datum/loadout_item/cloak_tabard_toga_dress_alt
	name = "Bared toga (alt)"
	path = /obj/item/clothing/cloak/tabard/toga/dress/alt

/datum/loadout_item/cloak_templar_astratancleric
	name = "Astratan cloak"
	path = /obj/item/clothing/cloak/templar/astratancleric

/datum/loadout_item/cloak_templar_astratancleric_grey
	name = "Frayed cloak"
	path = /obj/item/clothing/cloak/templar/astratancleric/grey

/datum/loadout_item/cloak_templar_eoran_alt
	name = "Eoran tabard (alt)"
	path = /obj/item/clothing/cloak/templar/eoran/alt

/datum/loadout_item/cloak_templar_necrancleric
	name = "Necran cloak"
	path = /obj/item/clothing/cloak/templar/necrancleric

/datum/loadout_item/cloak_templar_ravoxcleric
	name = "Justice cloak"
	path = /obj/item/clothing/cloak/templar/ravoxcleric

/datum/loadout_item/cloak_templar_see_alt
	name = "See templar tabard"
	path = /obj/item/clothing/cloak/templar/see_alt

/datum/loadout_item/cloak_templar_seecleric
	name = "See devotee tabard"
	path = /obj/item/clothing/cloak/templar/seecleric

/datum/loadout_item/cloak_desert
	name = "Desert cloak"
	path = /obj/item/clothing/cloak/desert

/datum/loadout_item/cloak_elven
	name = "Elven cloak"
	path = /obj/item/clothing/cloak/elven

/datum/loadout_item/cloak_elven_short
	name = "Elven shortcloak"
	path = /obj/item/clothing/cloak/elven/short

/datum/loadout_item/cloak_scarf
	name = "Scarf (elven)"
	path = /obj/item/clothing/cloak/scarf

/datum/loadout_item/gloves_roguetown_fingerless_shadowgloves_spymaster
	name = "Hand's gloves"
	path = /obj/item/clothing/gloves/roguetown/fingerless/shadowgloves/spymaster

/datum/loadout_item/gloves_roguetown_rosa
	name = "Ivory gloves"
	path = /obj/item/clothing/gloves/roguetown/rosa

/datum/loadout_item/gloves_roguetown_rosa_eight
	name = "Courtly gloves"
	path = /obj/item/clothing/gloves/roguetown/rosa/eight

/datum/loadout_item/gloves_roguetown_rosa_five
	name = "Sable gloves"
	path = /obj/item/clothing/gloves/roguetown/rosa/five

/datum/loadout_item/gloves_roguetown_rosa_four
	name = "Obsidian gloves"
	path = /obj/item/clothing/gloves/roguetown/rosa/four

/datum/loadout_item/gloves_roguetown_rosa_nine
	name = "Royal gloves"
	path = /obj/item/clothing/gloves/roguetown/rosa/nine

/datum/loadout_item/gloves_roguetown_rosa_seven
	name = "Regal gloves"
	path = /obj/item/clothing/gloves/roguetown/rosa/seven

/datum/loadout_item/gloves_roguetown_rosa_six
	name = "Maroon gloves"
	path = /obj/item/clothing/gloves/roguetown/rosa/six

/datum/loadout_item/gloves_roguetown_rosa_ten
	name = "Stately gloves"
	path = /obj/item/clothing/gloves/roguetown/rosa/ten

/datum/loadout_item/gloves_roguetown_rosa_three
	name = "Silvered gloves"
	path = /obj/item/clothing/gloves/roguetown/rosa/three

/datum/loadout_item/head_roguetown_antlers
	name = "Old antlers"
	path = /obj/item/clothing/head/roguetown/antlers

/datum/loadout_item/head_roguetown_circlet_carvedgem_porcelain
	name = "Porcelain circlet"
	path = /obj/item/clothing/head/roguetown/circlet/carvedgem/porcelain

/datum/loadout_item/head_roguetown_courtphysician
	name = "Sanguine hat"
	path = /obj/item/clothing/head/roguetown/courtphysician

/datum/loadout_item/head_roguetown_courtphysician_female
	name = "Sanguine cap"
	path = /obj/item/clothing/head/roguetown/courtphysician/female

/datum/loadout_item/head_roguetown_deserthood
	name = "Desert hood"
	path = /obj/item/clothing/head/roguetown/deserthood

/datum/loadout_item/head_roguetown_doublehennin
	name = "Dual hennin"
	path = /obj/item/clothing/head/roguetown/doublehennin

/datum/loadout_item/head_roguetown_duelhat_etrhat
	name = "Wanderer's hat"
	path = /obj/item/clothing/head/roguetown/duelhat/etrhat

/datum/loadout_item/head_roguetown_duelhat_etrusca
	name = "Etruscan duelist hat"
	path = /obj/item/clothing/head/roguetown/duelhat/etrusca

/datum/loadout_item/head_roguetown_durag
	name = "Durag"
	path = /obj/item/clothing/head/roguetown/durag

/datum/loadout_item/head_roguetown_eaststrawhat
	name = "Worn rice hat"
	path = /obj/item/clothing/head/roguetown/eaststrawhat

/datum/loadout_item/head_roguetown_explorerhat
	name = "Explorer's hat (explorerhat)"
	path = /obj/item/clothing/head/roguetown/explorerhat

/datum/loadout_item/head_roguetown_flamboyant
	name = "Flamboyant hat"
	path = /obj/item/clothing/head/roguetown/flamboyant

/datum/loadout_item/head_roguetown_flotsam
	name = "Flotsam bonnet"
	path = /obj/item/clothing/head/roguetown/flotsam

/datum/loadout_item/head_roguetown_gasa
	name = "Gasa"
	path = /obj/item/clothing/head/roguetown/gasa

/datum/loadout_item/head_roguetown_headband_fur
	name = "Fur headband"
	path = /obj/item/clothing/head/roguetown/headband/fur

/datum/loadout_item/head_roguetown_hscarf
	name = "Head scarf"
	path = /obj/item/clothing/head/roguetown/hscarf

/datum/loadout_item/head_roguetown_longveil
	name = "Long veil"
	path = /obj/item/clothing/head/roguetown/longveil

/datum/loadout_item/head_roguetown_maidhead
	name = "Maid headdress"
	path = /obj/item/clothing/head/roguetown/maidhead

/datum/loadout_item/head_roguetown_menacing_executioner
	name = "Executioners hood"
	path = /obj/item/clothing/head/roguetown/menacing/executioner

/datum/loadout_item/head_roguetown_nightcap
	name = "Nitecap"
	path = /obj/item/clothing/head/roguetown/nightcap

/datum/loadout_item/head_roguetown_nun_hood
	name = "Nun hood"
	path = /obj/item/clothing/head/roguetown/nun_hood

/datum/loadout_item/head_roguetown_onhelm_tw_d_basic
	name = "Helm's chaperon"
	path = /obj/item/clothing/head/roguetown/onhelm/tw_d_basic

/datum/loadout_item/head_roguetown_onhelm_tw_d_horns
	name = "Horns helmkleinod"
	path = /obj/item/clothing/head/roguetown/onhelm/tw_d_horns

/datum/loadout_item/head_roguetown_roguehood_bishop
	name = "Bishop hood"
	path = /obj/item/clothing/head/roguetown/roguehood/bishop

/datum/loadout_item/head_roguetown_roguehood_burgerhood
	name = "Noble hood"
	path = /obj/item/clothing/head/roguetown/roguehood/burgerhood

/datum/loadout_item/head_roguetown_roguehood_eorahood
	name = "Opera hood"
	path = /obj/item/clothing/head/roguetown/roguehood/eorahood

/datum/loadout_item/head_roguetown_roguehood_ravox
	name = "Ravox hood"
	path = /obj/item/clothing/head/roguetown/roguehood/ravox

/datum/loadout_item/head_roguetown_roguehood_see
	name = "See hood"
	path = /obj/item/clothing/head/roguetown/roguehood/see

/datum/loadout_item/head_roguetown_roningasa
	name = "Roningasa"
	path = /obj/item/clothing/head/roguetown/roningasa

/datum/loadout_item/head_roguetown_sandogasa
	name = "Sandogasa"
	path = /obj/item/clothing/head/roguetown/sandogasa

/datum/loadout_item/head_roguetown_stewardtophat
	name = "Top hat"
	path = /obj/item/clothing/head/roguetown/stewardtophat

/datum/loadout_item/head_roguetown_tiyon
	name = "Tiyon"
	path = /obj/item/clothing/head/roguetown/tiyon

/datum/loadout_item/head_roguetown_torioigasa
	name = "Torioigasa"
	path = /obj/item/clothing/head/roguetown/torioigasa

/datum/loadout_item/head_roguetown_elven_hat
	name = "Elven burka"
	path = /obj/item/clothing/head/roguetown/elven_hat

/datum/loadout_item/head_roguetown_hammerhold_hat
	name = "Kokoshnik"
	path = /obj/item/clothing/head/roguetown/hammerhold_hat

/datum/loadout_item/head_roguetown_hammerhold_hat_peasant
	name = "Hammerhold hat"
	path = /obj/item/clothing/head/roguetown/hammerhold_hat/peasant

/datum/loadout_item/head_roguetown_veiledhat
	name = "Veiled hat"
	path = /obj/item/clothing/head/roguetown/veiledhat

/datum/loadout_item/mask_rogue_blindfold_psydon
	name = "Blessed blindfold"
	path = /obj/item/clothing/mask/rogue/blindfold/psydon

/datum/loadout_item/mask_rogue_eyepatch_fake
	name = "Eyepatch"
	path = /obj/item/clothing/mask/rogue/eyepatch/fake

/datum/loadout_item/mask_rogue_eyepatch_left_fake
	name = "Eyepatch (fake)"
	path = /obj/item/clothing/mask/rogue/eyepatch/left/fake

/datum/loadout_item/mask_rogue_facemask_xylixmask
	name = "Xylixian mask"
	path = /obj/item/clothing/mask/rogue/facemask/xylixmask

/datum/loadout_item/mask_rogue_faceveil
	name = "Simple veil"
	path = /obj/item/clothing/mask/rogue/faceveil

/datum/loadout_item/mask_rogue_physician_feld
	name = "Feldsher's mask"
	path = /obj/item/clothing/mask/rogue/physician/feld

/datum/loadout_item/mask_rogue_physician_phys
	name = "Physicker's mask"
	path = /obj/item/clothing/mask/rogue/physician/phys

/datum/loadout_item/mask_rogue_shepherd_shadowmask_spymaster
	name = "Hand's halfmask"
	path = /obj/item/clothing/mask/rogue/shepherd/shadowmask/spymaster

/datum/loadout_item/mask_rogue_spectacles_sglasses
	name = "Smokey onyxa spectacles"
	path = /obj/item/clothing/mask/rogue/spectacles/sglasses

/datum/loadout_item/mask_rogue_spectacles_thin
	name = "Thin-lensed spectacles"
	path = /obj/item/clothing/mask/rogue/spectacles/thin

/datum/loadout_item/mask_rogue_xylixmask_ceramic
	name = "Ceramic mask"
	path = /obj/item/clothing/mask/rogue/xylixmask/ceramic

/datum/loadout_item/mask_rogue_xylixmask_weathered
	name = "Weathered mask"
	path = /obj/item/clothing/mask/rogue/xylixmask/weathered

/datum/loadout_item/neck_roguetown_collar_fur
	name = "Fur collar"
	path = /obj/item/clothing/neck/roguetown/collar/fur

/datum/loadout_item/neck_roguetown_cravat
	name = "Cravat"
	path = /obj/item/clothing/neck/roguetown/cravat

/datum/loadout_item/neck_roguetown_ruffle
	name = "Ruffled collar"
	path = /obj/item/clothing/neck/roguetown/ruffle

/datum/loadout_item/shoes_roguetown_boots_hammerhold_boots
	name = "Hammerhold boots"
	path = /obj/item/clothing/shoes/roguetown/boots/hammerhold_boots

/datum/loadout_item/shoes_roguetown_courtphysician
	name = "Sanguine shoes"
	path = /obj/item/clothing/shoes/roguetown/courtphysician

/datum/loadout_item/shoes_roguetown_courtphysician_female
	name = "Sanguine heels"
	path = /obj/item/clothing/shoes/roguetown/courtphysician/female

/datum/loadout_item/shoes_roguetown_hammerhold_shoes
	name = "Hammerhold shoes"
	path = /obj/item/clothing/shoes/roguetown/hammerhold_shoes

/datum/loadout_item/shoes_roguetown_rosa
	name = "Ivory shoes"
	path = /obj/item/clothing/shoes/roguetown/rosa

/datum/loadout_item/shoes_roguetown_rosa_eight
	name = "Courtly shoes"
	path = /obj/item/clothing/shoes/roguetown/rosa/eight

/datum/loadout_item/shoes_roguetown_rosa_five
	name = "Sable shoes"
	path = /obj/item/clothing/shoes/roguetown/rosa/five

/datum/loadout_item/shoes_roguetown_rosa_four
	name = "Obsidian shoes"
	path = /obj/item/clothing/shoes/roguetown/rosa/four

/datum/loadout_item/shoes_roguetown_rosa_nine
	name = "Royal shoes"
	path = /obj/item/clothing/shoes/roguetown/rosa/nine

/datum/loadout_item/shoes_roguetown_rosa_seven
	name = "Regal shoes"
	path = /obj/item/clothing/shoes/roguetown/rosa/seven

/datum/loadout_item/shoes_roguetown_rosa_ten
	name = "Stately shoes"
	path = /obj/item/clothing/shoes/roguetown/rosa/ten

/datum/loadout_item/shoes_roguetown_rosa_three
	name = "Silvered shoes"
	path = /obj/item/clothing/shoes/roguetown/rosa/three

/datum/loadout_item/suit_roguetown_shirt_courtphysician
	name = "Sanguine vest"
	path = /obj/item/clothing/suit/roguetown/shirt/courtphysician

/datum/loadout_item/suit_roguetown_shirt_courtphysician_female
	name = "Sanguine blouse"
	path = /obj/item/clothing/suit/roguetown/shirt/courtphysician/female

/datum/loadout_item/suit_roguetown_shirt_desertbra
	name = "Desert bra"
	path = /obj/item/clothing/suit/roguetown/shirt/desertbra

/datum/loadout_item/suit_roguetown_shirt_dress_blue
	name = "Light blue dress (blue)"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/blue

/datum/loadout_item/suit_roguetown_shirt_dress_etrdress
	name = "Low-cut dress"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/etrdress

/datum/loadout_item/suit_roguetown_shirt_dress_etrdress2
	name = "Embroidered dress"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/etrdress2

/datum/loadout_item/suit_roguetown_shirt_dress_etrdress3
	name = "Strapless gown"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/etrdress3

/datum/loadout_item/suit_roguetown_shirt_dress_green
	name = "Light green dress (green)"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/green

/datum/loadout_item/suit_roguetown_shirt_dress_maidfancy
	name = "Valorian maid dress"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/maidfancy

/datum/loadout_item/suit_roguetown_shirt_dress_nightgown
	name = "Nightgown (nightgown)"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/nightgown

/datum/loadout_item/suit_roguetown_shirt_dress_saree
	name = "Saree"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/saree

/datum/loadout_item/suit_roguetown_shirt_dress_silkdress_bishop
	name = "Bishop's cassock"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/silkdress/bishop

/datum/loadout_item/suit_roguetown_shirt_dress_tavern
	name = "Tavern dress"
	path = /obj/item/clothing/suit/roguetown/shirt/dress/tavern

/datum/loadout_item/suit_roguetown_shirt_explorer
	name = "Explorer's vest (explorer)"
	path = /obj/item/clothing/suit/roguetown/shirt/explorer

/datum/loadout_item/suit_roguetown_shirt_fancyjacket
	name = "Fancy jacket"
	path = /obj/item/clothing/suit/roguetown/shirt/fancyjacket

/datum/loadout_item/suit_roguetown_shirt_fancyjacket_triumph_padded
	name = "Dark jacket"
	path = /obj/item/clothing/suit/roguetown/shirt/fancyjacket/triumph_padded

/datum/loadout_item/suit_roguetown_shirt_haori
	name = "Haori"
	path = /obj/item/clothing/suit/roguetown/shirt/haori

/datum/loadout_item/suit_roguetown_shirt_kamishimo
	name = "Kamishimo"
	path = /obj/item/clothing/suit/roguetown/shirt/kamishimo

/datum/loadout_item/suit_roguetown_shirt_kazengun_jacket
	name = "Kazengun jacket"
	path = /obj/item/clothing/suit/roguetown/shirt/kazengun_jacket

/datum/loadout_item/suit_roguetown_shirt_kimono
	name = "Kimono"
	path = /obj/item/clothing/suit/roguetown/shirt/kimono

/datum/loadout_item/suit_roguetown_shirt_kimono2
	name = "Long sleeved kimono"
	path = /obj/item/clothing/suit/roguetown/shirt/kimono2

/datum/loadout_item/suit_roguetown_shirt_robe_abyssor_leader
	name = "Sylveric robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/abyssor_leader

/datum/loadout_item/suit_roguetown_shirt_robe_abyssor_painter
	name = "Rainfall robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/abyssor_painter

/datum/loadout_item/suit_roguetown_shirt_robe_abyssor_painter_sea
	name = "Sea robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/abyssor_painter_sea

/datum/loadout_item/suit_roguetown_shirt_robe_bared
	name = "Bared robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/bared

/datum/loadout_item/suit_roguetown_shirt_robe_eora_resprite
	name = "Eoran robe (resprite)"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/eora/resprite

/datum/loadout_item/suit_roguetown_shirt_robe_eora_resprite_pink
	name = "Eoran robe (pink)"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/eora/resprite/pink

/datum/loadout_item/suit_roguetown_shirt_robe_hag
	name = "Hedge robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/hag

/datum/loadout_item/suit_roguetown_shirt_robe_leopard
	name = "Leopard robe (leopard)"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/leopard

/datum/loadout_item/suit_roguetown_shirt_robe_leopard_alt
	name = "Open leopard robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/leopard/alt

/datum/loadout_item/suit_roguetown_shirt_robe_nun_dress
	name = "Nun dress"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/nun_dress

/datum/loadout_item/suit_roguetown_shirt_robe_ravox
	name = "Ravox robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/ravox

/datum/loadout_item/suit_roguetown_shirt_robe_see
	name = "See robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/see

/datum/loadout_item/suit_roguetown_shirt_robe_seecleric
	name = "See clerical robe"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/seecleric

/datum/loadout_item/suit_roguetown_shirt_silkbra
	name = "Giltsilk bra"
	path = /obj/item/clothing/suit/roguetown/shirt/silkbra

/datum/loadout_item/suit_roguetown_shirt_tunic_rosa
	name = "Ivory dress"
	path = /obj/item/clothing/suit/roguetown/shirt/tunic/rosa

/datum/loadout_item/suit_roguetown_shirt_tunic_rosa_five
	name = "Sable dress"
	path = /obj/item/clothing/suit/roguetown/shirt/tunic/rosa/five

/datum/loadout_item/suit_roguetown_shirt_tunic_rosa_four
	name = "Obsidian dress"
	path = /obj/item/clothing/suit/roguetown/shirt/tunic/rosa/four

/datum/loadout_item/suit_roguetown_shirt_tunic_rosa_six
	name = "Maroon dress"
	path = /obj/item/clothing/suit/roguetown/shirt/tunic/rosa/six

/datum/loadout_item/suit_roguetown_shirt_tunic_rosa_three
	name = "Velvet dress"
	path = /obj/item/clothing/suit/roguetown/shirt/tunic/rosa/three

/datum/loadout_item/suit_roguetown_shirt_tunic_rosacoat
	name = "Regal coat"
	path = /obj/item/clothing/suit/roguetown/shirt/tunic/rosacoat

/datum/loadout_item/suit_roguetown_shirt_tunic_rosacoat_four
	name = "Stately coat"
	path = /obj/item/clothing/suit/roguetown/shirt/tunic/rosacoat/four

/datum/loadout_item/suit_roguetown_shirt_tunic_rosacoat_two
	name = "Courtly coat"
	path = /obj/item/clothing/suit/roguetown/shirt/tunic/rosacoat/two

/datum/loadout_item/suit_roguetown_shirt_elven
	name = "Elven suit"
	path = /obj/item/clothing/suit/roguetown/shirt/elven

/datum/loadout_item/suit_roguetown_shirt_elven_coat
	name = "Elven coat"
	path = /obj/item/clothing/suit/roguetown/shirt/elven/coat

/datum/loadout_item/suit_roguetown_shirt_elven_coat_alt
	name = "Elven furcoat"
	path = /obj/item/clothing/suit/roguetown/shirt/elven/coat/alt

/datum/loadout_item/suit_roguetown_shirt_hammerhold
	name = "Hammerhold shirt"
	path = /obj/item/clothing/suit/roguetown/shirt/hammerhold

/datum/loadout_item/suit_roguetown_shirt_hammerhold_coat
	name = "Noble coat"
	path = /obj/item/clothing/suit/roguetown/shirt/hammerhold/coat

/datum/loadout_item/suit_roguetown_shirt_undershirt_etrdoublet
	name = "Doublet"
	path = /obj/item/clothing/suit/roguetown/shirt/undershirt/etrdoublet

/datum/loadout_item/suit_roguetown_shirt_yoroihitatare
	name = "Yoroihitatare"
	path = /obj/item/clothing/suit/roguetown/shirt/yoroihitatare

/datum/loadout_item/under_roguetown_loincloth_deprived
	name = "Large loincloth"
	path = /obj/item/clothing/under/roguetown/loincloth/deprived

/datum/loadout_item/under_roguetown_skirt_courtphysician
	name = "Sanguine skirt"
	path = /obj/item/clothing/under/roguetown/skirt/courtphysician

/datum/loadout_item/under_roguetown_skirt_desert
	name = "Desert skirt"
	path = /obj/item/clothing/under/roguetown/skirt/desert

/datum/loadout_item/under_roguetown_skirt_formal
	name = "Knee-high skirt (formal)"
	path = /obj/item/clothing/under/roguetown/skirt/formal

/datum/loadout_item/under_roguetown_skirt_short
	name = "Short skirt"
	path = /obj/item/clothing/under/roguetown/skirt/short

/datum/loadout_item/under_roguetown_tights_dhoti
	name = "Dhoti"
	path = /obj/item/clothing/under/roguetown/tights/dhoti

/datum/loadout_item/under_roguetown_tights_hose
	name = "Cloth hosen"
	path = /obj/item/clothing/under/roguetown/tights/hose

/datum/loadout_item/backpack_rogue_backpack_trader
	name = "Trader's pack"
	path = /obj/item/storage/backpack/rogue/backpack/trader
	triumph_cost = 6

/datum/loadout_item/belt_rogue_leather_battleskirt_loincloth
	name = "Cloth loincloth"
	path = /obj/item/storage/belt/rogue/leather/battleskirt/loincloth

/datum/loadout_item/belt_rogue_leather_belthooks
	name = "Belt hooks"
	path = /obj/item/storage/belt/rogue/leather/belthooks

/datum/loadout_item/belt_rogue_leather_beltshawl
	name = "Belt shawl"
	path = /obj/item/storage/belt/rogue/leather/beltshawl

/datum/loadout_item/belt_rogue_leather_hammerhold_sash
	name = "Hammerhold sash"
	path = /obj/item/storage/belt/rogue/leather/hammerhold_sash

/datum/loadout_item/belt_rogue_leather_iron
	name = "Iron belt"
	path = /obj/item/storage/belt/rogue/leather/iron

/datum/loadout_item/belt_rogue_leather_sash_maid
	name = "Cloth sash (maid)"
	path = /obj/item/storage/belt/rogue/leather/sash/maid

/datum/loadout_item/bellyriding_harness
	name = "Bellyriding Harness"
	path = /obj/item/clothing/suit/roguetown/armor/bellyriding_harness
	
/datum/loadout_item/windyscarf
	name = "Windy scarf"
	path = /obj/item/clothing/head/roguetown/scarf/windy
