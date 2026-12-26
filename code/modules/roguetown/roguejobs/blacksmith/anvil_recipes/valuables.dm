/datum/anvil_recipe/valuables
	abstract_type = /datum/anvil_recipe/valuables
	appro_skill = /datum/skill/craft/blacksmithing
	craftdiff = SKILL_LEVEL_JOURNEYMAN // These are VALUABLES
	i_type = "Valuables"

/datum/anvil_recipe/valuables/gold
	name = "Statue, Gold"
	req_bar = /obj/item/ingot/gold
	created_item = /obj/item/roguestatue/gold
	display_category = ITEM_CAT_DECORATION
	craftdiff = SKILL_LEVEL_EXPERT

/datum/anvil_recipe/valuables/silver
	name = "Statue, Silver"
	req_bar = /obj/item/ingot/silver
	created_item = /obj/item/roguestatue/silver
	display_category = ITEM_CAT_DECORATION
	craftdiff = SKILL_LEVEL_EXPERT

/datum/anvil_recipe/valuables/iron
	name = "Statue, Iron"
	req_bar = /obj/item/ingot/iron
	created_item = /obj/item/roguestatue/iron
	display_category = ITEM_CAT_DECORATION

/datum/anvil_recipe/valuables/decrepit
	name = "Statue, Decrepit" // decrepit
	req_bar = /obj/item/ingot/decrepit
	created_item = /obj/item/roguestatue/decrepit
	display_category = ITEM_CAT_DECORATION

/datum/anvil_recipe/valuables/steel
	name = "Statue, Steel"
	req_bar = /obj/item/ingot/steel
	created_item = /obj/item/roguestatue/steel
	display_category = ITEM_CAT_DECORATION

/datum/anvil_recipe/valuables/blacksteel
	name = "Statue, Blacksteel"
	req_bar = /obj/item/ingot/blacksteel
	created_item = /obj/item/roguestatue/blacksteel
	display_category = ITEM_CAT_DECORATION
/*
/datum/anvil_recipe/valuables/eargol
	name = "gold earrings"
	req_bar = /obj/item/ingot/gold
	created_item = list(/obj/item/rogueacc/eargold,
						/obj/item/rogueacc/eargold,
						/obj/item/rogueacc/eargold)
	type = "Valuables"

/datum/anvil_recipe/valuables/earsil
	name = "silver earrings"
	req_bar = /obj/item/ingot/silver
	created_item = list(/obj/item/rogueacc/earsilver,
						/obj/item/rogueacc/earsilver,
						/obj/item/rogueacc/earsilver)*/
//	i_type = "Valuables"

/datum/anvil_recipe/valuables/ringg
	name = "Rings, Gold (x3)"
	req_bar = /obj/item/ingot/gold
	created_item = /obj/item/clothing/ring/gold
	display_category = ITEM_CAT_VALUABLES_RINGS
	craftdiff = SKILL_LEVEL_EXPERT
	createditem_num = 3

/datum/anvil_recipe/valuables/ringa
	name = "Rings, Decrepit (x3)"
	req_bar = /obj/item/ingot/decrepit
	created_item = /obj/item/clothing/ring/decrepit
	display_category = ITEM_CAT_VALUABLES_RINGS
	createditem_num = 3

/datum/anvil_recipe/valuables/rings
	name = "Rings, Silver (x3)"
	req_bar = /obj/item/ingot/silver
	created_item = /obj/item/clothing/ring/silver
	display_category = ITEM_CAT_VALUABLES_RINGS
	craftdiff = SKILL_LEVEL_EXPERT
	createditem_num = 3

/datum/anvil_recipe/valuables/ringbs
	name = "Rings, Blacksteel (x3)"
	req_bar = /obj/item/ingot/blacksteel
	created_item = /obj/item/clothing/ring/blacksteel
	display_category = ITEM_CAT_VALUABLES_RINGS
	createditem_num = 3

/datum/anvil_recipe/valuables/ornateamulet
	name = "Ornate Amulet"
	req_bar = /obj/item/ingot/gold
	created_item = /obj/item/clothing/neck/roguetown/ornateamulet
	display_category = ITEM_CAT_VALUABLES_HOLY
	craftdiff = SKILL_LEVEL_EXPERT

/datum/anvil_recipe/valuables/skullamulet
	name = "Skull Amulet"
	req_bar = /obj/item/ingot/gold
	created_item = /obj/item/clothing/neck/roguetown/skullamulet
	display_category = ITEM_CAT_VALUABLES_HOLY
	craftdiff = SKILL_LEVEL_EXPERT

//Gold Rings
/datum/anvil_recipe/valuables/emeringg
	name = "Gemerald Ring, Gold (+1 Gemerald)"
	req_bar = /obj/item/ingot/gold
	additional_items = list(/obj/item/roguegem/green)
	craftdiff = SKILL_LEVEL_EXPERT
	created_item = /obj/item/clothing/ring/emerald
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/rubyg
	name = "Rontz Ring, Gold (+1 Rontz)"
	req_bar = /obj/item/ingot/gold
	craftdiff = SKILL_LEVEL_EXPERT
	additional_items = list(/obj/item/roguegem/ruby)
	created_item = /obj/item/clothing/ring/ruby
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/topazg
	name = "Toper Ring, Gold (+1 Toper)"
	req_bar = /obj/item/ingot/gold
	craftdiff = SKILL_LEVEL_EXPERT
	additional_items = list(/obj/item/roguegem/yellow)
	created_item = /obj/item/clothing/ring/topaz
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/quartzg
	name = "Blortz Ring, Gold (+1 Blortz)"
	req_bar = /obj/item/ingot/gold
	craftdiff = SKILL_LEVEL_EXPERT
	additional_items = list(/obj/item/roguegem/blue)
	created_item = /obj/item/clothing/ring/quartz
	i_type = "Valuables"
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/sapphireg
	name = "Saffira Ring, Gold (+1 Saffira)"
	req_bar = /obj/item/ingot/gold
	craftdiff = SKILL_LEVEL_EXPERT
	additional_items = list(/obj/item/roguegem/violet)
	created_item = /obj/item/clothing/ring/sapphire
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/diamondg
	name = "Dorpel Ring, Gold (+1 Dorpel)"
	req_bar = /obj/item/ingot/gold
	craftdiff = SKILL_LEVEL_EXPERT
	additional_items = list(/obj/item/roguegem/diamond)
	created_item = /obj/item/clothing/ring/diamond
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/signet
	name = "Signet Ring"
	req_bar = /obj/item/ingot/gold
	craftdiff = SKILL_LEVEL_EXPERT
	created_item = /obj/item/clothing/ring/signet
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/signet/silver
	name = "Blessed Silver Signet Ring"
	craftdiff = SKILL_LEVEL_MASTER
	req_bar = /obj/item/ingot/silverblessed
	created_item = /obj/item/clothing/ring/signet/silver
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/signet/silver/inq
	name = "Blessed Silver Signet Ring"
	craftdiff = SKILL_LEVEL_MASTER
	req_bar = /obj/item/ingot/silverblessed/bullion
	created_item = /obj/item/clothing/ring/signet/silver
	display_category = ITEM_CAT_VALUABLES_RINGS

// Silver ingots are now in play, and as such, the steel rings have been converted to silver with their value adjusted accordingly. -Kyogon

/datum/anvil_recipe/valuables/emerings
	name = "Gemerald Ring, Silver (+1 Gemerald)"
	req_bar = /obj/item/ingot/silver
	craftdiff = SKILL_LEVEL_MASTER
	additional_items = list(/obj/item/roguegem/green)
	created_item = /obj/item/clothing/ring/emeralds
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/rubys
	name = "Rontz Ring, Silver (+1 Rontz)"
	req_bar = /obj/item/ingot/silver
	craftdiff = SKILL_LEVEL_MASTER
	additional_items = list(/obj/item/roguegem/ruby)
	created_item = /obj/item/clothing/ring/rubys
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/topazs
	name = "Toper Ring, Silver (+1 Toper)"
	req_bar = /obj/item/ingot/silver
	craftdiff = SKILL_LEVEL_MASTER
	additional_items = list(/obj/item/roguegem/yellow)
	created_item = /obj/item/clothing/ring/topazs
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/quartzs
	name = "Blortz Ring, Silver (+1 Blortz)"
	req_bar = /obj/item/ingot/silver
	craftdiff = SKILL_LEVEL_MASTER
	additional_items = list(/obj/item/roguegem/blue)
	created_item = /obj/item/clothing/ring/quartzs
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/sapphires
	name = "Saffira Ring, Silver (+1 Saffira)"
	req_bar = /obj/item/ingot/silver
	craftdiff = SKILL_LEVEL_MASTER
	additional_items = list(/obj/item/roguegem/violet)
	created_item = /obj/item/clothing/ring/sapphires
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/diamonds
	name = "Dorpel Ring, Silver (+1 Dorpel)"
	req_bar = /obj/item/ingot/silver
	craftdiff = SKILL_LEVEL_MASTER
	additional_items = list(/obj/item/roguegem/diamond)
	created_item = /obj/item/clothing/ring/diamonds
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/terminus
	name = "Terminus Est (+1 Gold Bar, +1 Steel, +1 Rontz)"
	req_bar = /obj/item/ingot/gold
	additional_items = list(/obj/item/ingot/gold, /obj/item/ingot/steel, /obj/item/roguegem/ruby)
	created_item = /obj/item/rogueweapon/sword/long/exe/cloth
	craftdiff = SKILL_LEVEL_MASTER
	appro_skill = /datum/skill/craft/weaponsmithing
	i_type = "Weapons"
	display_category = ITEM_CAT_WEAPONS_SWORDS

/datum/anvil_recipe/valuables/dragon
	name = "Dragonstone Ring (Secret!)"
	req_bar = /obj/item/ingot/blacksteel
	hides_from_books = TRUE
	additional_items = list(/obj/item/ingot/gold, /obj/item/roguegem/blue, /obj/item/roguegem/violet, /obj/item/clothing/neck/roguetown/psicross/silver)
	created_item = /obj/item/clothing/ring/dragon_ring
	craftdiff = SKILL_LEVEL_LEGENDARY
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/zcross_iron
	name = "Inverted Psycross"
	req_bar = /obj/item/ingot/iron
	created_item = /obj/item/clothing/neck/roguetown/psicross/inhumen
	display_category = ITEM_CAT_VALUABLES_HOLY
	craftdiff = 1

//Ornaments, teapots and jewellery

/datum/anvil_recipe/valuables/goldwork
	abstract_type = /datum/anvil_recipe/valuables/goldwork
	req_bar = /obj/item/ingot/gold
	display_category = ITEM_CAT_DECORATION
	craftdiff = SKILL_LEVEL_EXPERT

/datum/anvil_recipe/valuables/goldwork/volf
	name = "Volf Bust, Gold (+1 Gold)"
	additional_items = list(/obj/item/ingot/gold)
	created_item = /obj/item/roguestatue/ornament/gold/volf

/datum/anvil_recipe/valuables/goldwork/urn
	name = "Urn, Gold (+1 Gold)"
	additional_items = list(/obj/item/ingot/gold)
	created_item = /obj/item/roguestatue/ornament/gold/urn

/datum/anvil_recipe/valuables/goldwork/vasefancy
	name = "Fancy Vase, Gold (+1 Gold)"
	additional_items = list(/obj/item/ingot/gold)
	created_item = /obj/item/roguestatue/ornament/gold/vasefancy

/datum/anvil_recipe/valuables/goldwork/vase
	name = "Vase, Gold"
	created_item = /obj/item/roguestatue/ornament/gold/vase

/datum/anvil_recipe/valuables/goldwork/bust
	name = "Bust, Gold"
	created_item = /obj/item/roguestatue/ornament/gold/bust

/datum/anvil_recipe/valuables/goldwork/obelisk
	name = "Obelisk, Gold"
	created_item = /obj/item/roguestatue/ornament/gold/obelisk

/datum/anvil_recipe/valuables/goldwork/totem
	name = "Totem, Gold"
	created_item = /obj/item/roguestatue/ornament/gold/totem

/datum/anvil_recipe/valuables/goldwork/tablet
	name = "Tablet, Gold"
	created_item = /obj/item/roguestatue/ornament/gold/tablet

/datum/anvil_recipe/valuables/goldwork/finger
	name = "Middle Finger, Gold (+2 Gold)"
	additional_items = list(/obj/item/ingot/gold, /obj/item/ingot/gold)
	created_item = /obj/item/roguestatue/ornament/gold/finger

/datum/anvil_recipe/valuables/goldwork/comb
	name = "Combs, Gold (x2)"
	created_item = /obj/item/roguestatue/ornament/gold/comb
	createditem_num = 2

/datum/anvil_recipe/valuables/goldwork/figurine
	name = "Figurines, Gold (x2)"
	created_item = /obj/item/roguestatue/ornament/gold/figurine
	createditem_num = 2

/datum/anvil_recipe/valuables/goldwork/cameo
	name = "Cameos, Gold (x2)"
	created_item = /obj/item/roguestatue/ornament/gold/cameo
	createditem_num = 2

/datum/anvil_recipe/valuables/goldwork/fish
	name = "Fish Figurines, Gold (x2)"
	created_item = /obj/item/roguestatue/ornament/gold/fish
	createditem_num = 2

/datum/anvil_recipe/valuables/goldwork/teapot
	name = "Teapot, Gold"
	created_item = /obj/item/reagent_containers/glass/bucket/pot/teapot/gold

/datum/anvil_recipe/valuables/goldwork/diadem
	name = "Diadem, Gold"
	created_item = /obj/item/clothing/head/roguetown/circlet/diadem_gold
	display_category = ITEM_CAT_VALUABLES_JEWELLERY

/datum/anvil_recipe/valuables/goldwork/headdress
	name = "Headdress, Gold"
	created_item = /obj/item/clothing/head/roguetown/circlet/headdress_gold
	display_category = ITEM_CAT_VALUABLES_JEWELLERY

/datum/anvil_recipe/valuables/goldwork/tiara
	name = "Ornate Tiara, Gold"
	created_item = /obj/item/clothing/head/roguetown/circlet/tiara
	display_category = ITEM_CAT_VALUABLES_JEWELLERY

/datum/anvil_recipe/valuables/goldwork/tears_amulet
	name = "Tears of Love Amulet, Gold (+1 Dorpel)"
	additional_items = list(/obj/item/roguegem/diamond)
	created_item = /obj/item/clothing/neck/roguetown/metalamulet/gold/tears
	display_category = ITEM_CAT_VALUABLES_JEWELLERY

/datum/anvil_recipe/valuables/goldwork/nosechain
	name = "Nosechains, Gold (x2)"
	created_item = /obj/item/clothing/mask/rogue/nosechain/gold
	createditem_num = 2
	display_category = ITEM_CAT_VALUABLES_JEWELLERY

/datum/anvil_recipe/valuables/goldwork/chainveil
	name = "Face Veil, Gold"
	created_item = /obj/item/clothing/mask/rogue/chainveil/gold
	display_category = ITEM_CAT_VALUABLES_JEWELLERY

/datum/anvil_recipe/valuables/goldwork/bracelets
	name = "Bracelets, Gold (x2)"
	created_item = /obj/item/clothing/wrists/roguetown/metalbracelet/gold
	createditem_num = 2
	display_category = ITEM_CAT_VALUABLES_JEWELLERY

/datum/anvil_recipe/valuables/goldwork/amulet
	name = "Amulets, Gold (x2)"
	created_item = /obj/item/clothing/neck/roguetown/metalamulet/gold
	createditem_num = 2
	display_category = ITEM_CAT_VALUABLES_HOLY

/datum/anvil_recipe/valuables/goldwork/gem_amulet
	abstract_type = /datum/anvil_recipe/valuables/goldwork/gem_amulet
	display_category = ITEM_CAT_VALUABLES_JEWELLERY

/datum/anvil_recipe/valuables/goldwork/gem_amulet/amber
	name = "Amber Amulet, Gold (+1 Amber)"
	additional_items = list(/obj/item/roguegem/amber)
	created_item = /obj/item/clothing/neck/roguetown/metalamulet/gold/gem/amber

/datum/anvil_recipe/valuables/goldwork/gem_amulet/onyxa
	name = "Onyxa Amulet, Gold (+1 Onyxa)"
	additional_items = list(/obj/item/roguegem/onyxa)
	created_item = /obj/item/clothing/neck/roguetown/metalamulet/gold/gem/onyxa

/datum/anvil_recipe/valuables/goldwork/gem_amulet/jade
	name = "Jade Amulet, Gold (+1 Jade)"
	additional_items = list(/obj/item/roguegem/jade)
	created_item = /obj/item/clothing/neck/roguetown/metalamulet/gold/gem/jade

/datum/anvil_recipe/valuables/goldwork/gem_amulet/rose
	name = "Rosestone Amulet, Gold (+1 Rosestone)"
	additional_items = list(/obj/item/carvedgem/rose/rawrose)
	created_item = /obj/item/clothing/neck/roguetown/metalamulet/gold/gem/rose

/datum/anvil_recipe/valuables/goldwork/gem_amulet/shell
	name = "Shell Amulet, Gold (+1 Clamshell)"
	additional_items = list(/obj/item/carvedgem/shell/rawshell)
	created_item = /obj/item/clothing/neck/roguetown/metalamulet/gold/gem/shell

/datum/anvil_recipe/valuables/goldwork/gem_amulet/coral
	name = "Heartstone Amulet, Gold (+1 Heartstone)"
	additional_items = list(/obj/item/roguegem/coral)
	created_item = /obj/item/clothing/neck/roguetown/metalamulet/gold/gem/coral

/datum/anvil_recipe/valuables/goldwork/gem_amulet/opal
	name = "Opal Amulet, Gold (+1 Opal)"
	additional_items = list(/obj/item/roguegem/opal)
	created_item = /obj/item/clothing/neck/roguetown/metalamulet/gold/gem/opal

/datum/anvil_recipe/valuables/goldwork/gem_amulet/turq
	name = "Cerulite Amulet, Gold (+1 Cerulite)"
	additional_items = list(/obj/item/roguegem/turq)
	created_item = /obj/item/clothing/neck/roguetown/metalamulet/gold/gem/turq

/datum/anvil_recipe/valuables/goldwork/weddingband
	name = "Weddingbands, Gold (x2)"
	created_item = /obj/item/clothing/ring/band/gold
	createditem_num = 2
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/goldwork/circlet
	name = "Circlet, Gold"
	created_item = /obj/item/clothing/head/roguetown/circlet
	display_category = ITEM_CAT_VALUABLES_JEWELLERY

/datum/anvil_recipe/valuables/goldwork/halfmask
	name = "Halfmask, Gold"
	created_item = /obj/item/clothing/mask/rogue/lordmask
	display_category = ITEM_CAT_VALUABLES_JEWELLERY

/datum/anvil_recipe/valuables/goldwork/halfmask_left
	name = "Left Halfmask, Gold"
	created_item = /obj/item/clothing/mask/rogue/lordmask/l
	display_category = ITEM_CAT_VALUABLES_JEWELLERY

/datum/anvil_recipe/valuables/silverwork
	abstract_type = /datum/anvil_recipe/valuables/silverwork
	req_bar = /obj/item/ingot/silver
	display_category = ITEM_CAT_DECORATION
	craftdiff = SKILL_LEVEL_EXPERT

/datum/anvil_recipe/valuables/silverwork/volf
	name = "Volf Bust, Silver (+1 Silver)"
	additional_items = list(/obj/item/ingot/silver)
	created_item = /obj/item/roguestatue/ornament/silver/volf

/datum/anvil_recipe/valuables/silverwork/urn
	name = "Urn, Silver (+1 Silver)"
	additional_items = list(/obj/item/ingot/silver)
	created_item = /obj/item/roguestatue/ornament/silver/urn

/datum/anvil_recipe/valuables/silverwork/vasefancy
	name = "Fancy Vase, Silver (+1 Silver)"
	additional_items = list(/obj/item/ingot/silver)
	created_item = /obj/item/roguestatue/ornament/silver/vasefancy

/datum/anvil_recipe/valuables/silverwork/vase
	name = "Vase, Silver"
	created_item = /obj/item/roguestatue/ornament/silver/vase

/datum/anvil_recipe/valuables/silverwork/bust
	name = "Bust, Silver"
	created_item = /obj/item/roguestatue/ornament/silver/bust

/datum/anvil_recipe/valuables/silverwork/obelisk
	name = "Obelisk, Silver"
	created_item = /obj/item/roguestatue/ornament/silver/obelisk

/datum/anvil_recipe/valuables/silverwork/totem
	name = "Totem, Silver"
	created_item = /obj/item/roguestatue/ornament/silver/totem

/datum/anvil_recipe/valuables/silverwork/tablet
	name = "Tablet, Silver"
	created_item = /obj/item/roguestatue/ornament/silver/tablet

/datum/anvil_recipe/valuables/silverwork/finger
	name = "Middle Finger, Silver (+2 Silver)"
	additional_items = list(/obj/item/ingot/silver, /obj/item/ingot/silver)
	created_item = /obj/item/roguestatue/ornament/silver/finger

/datum/anvil_recipe/valuables/silverwork/comb
	name = "Combs, Silver (x2)"
	created_item = /obj/item/roguestatue/ornament/silver/comb
	createditem_num = 2

/datum/anvil_recipe/valuables/silverwork/figurine
	name = "Figurines, Silver (x2)"
	created_item = /obj/item/roguestatue/ornament/silver/figurine
	createditem_num = 2

/datum/anvil_recipe/valuables/silverwork/cameo
	name = "Cameos, Silver (x2)"
	created_item = /obj/item/roguestatue/ornament/silver/cameo
	createditem_num = 2

/datum/anvil_recipe/valuables/silverwork/fish
	name = "Fish Figurines, Silver (x2)"
	created_item = /obj/item/roguestatue/ornament/silver/fish
	createditem_num = 2

/datum/anvil_recipe/valuables/silverwork/teapot
	name = "Teapot, Silver"
	created_item = /obj/item/reagent_containers/glass/bucket/pot/teapot/silver

/datum/anvil_recipe/valuables/silverwork/diadem
	name = "Diadem, Silver"
	created_item = /obj/item/clothing/head/roguetown/circlet/diadem_silver
	display_category = ITEM_CAT_VALUABLES_JEWELLERY

/datum/anvil_recipe/valuables/silverwork/headdress
	name = "Headdress, Silver"
	created_item = /obj/item/clothing/head/roguetown/circlet/headdress_silver
	display_category = ITEM_CAT_VALUABLES_JEWELLERY

/datum/anvil_recipe/valuables/silverwork/nosechain
	name = "Nosechains, Silver (x2)"
	created_item = /obj/item/clothing/mask/rogue/nosechain/silver
	createditem_num = 2
	display_category = ITEM_CAT_VALUABLES_JEWELLERY

/datum/anvil_recipe/valuables/silverwork/chainveil
	name = "Face Veil, Silver"
	created_item = /obj/item/clothing/mask/rogue/chainveil/silver
	display_category = ITEM_CAT_VALUABLES_JEWELLERY

/datum/anvil_recipe/valuables/silverwork/monocle
	name = "Monocles, Silver (x2)"
	created_item = /obj/item/clothing/mask/rogue/spectacles/monocle
	createditem_num = 2
	display_category = ITEM_CAT_VALUABLES_JEWELLERY

/datum/anvil_recipe/valuables/silverwork/bracelets
	name = "Bracelets, Silver (x2)"
	created_item = /obj/item/clothing/wrists/roguetown/metalbracelet/silver
	createditem_num = 2
	display_category = ITEM_CAT_VALUABLES_JEWELLERY

/datum/anvil_recipe/valuables/silverwork/amulet
	name = "Amulets, Silver (x2)"
	created_item = /obj/item/clothing/neck/roguetown/metalamulet/silver
	createditem_num = 2
	display_category = ITEM_CAT_VALUABLES_HOLY

/datum/anvil_recipe/valuables/silverwork/gem_amulet
	abstract_type = /datum/anvil_recipe/valuables/silverwork/gem_amulet
	display_category = ITEM_CAT_VALUABLES_JEWELLERY

/datum/anvil_recipe/valuables/silverwork/gem_amulet/amber
	name = "Amber Amulet, Silver (+1 Amber)"
	additional_items = list(/obj/item/roguegem/amber)
	created_item = /obj/item/clothing/neck/roguetown/metalamulet/silver/gem/amber

/datum/anvil_recipe/valuables/silverwork/gem_amulet/onyxa
	name = "Onyxa Amulet, Silver (+1 Onyxa)"
	additional_items = list(/obj/item/roguegem/onyxa)
	created_item = /obj/item/clothing/neck/roguetown/metalamulet/silver/gem/onyxa

/datum/anvil_recipe/valuables/silverwork/gem_amulet/jade
	name = "Jade Amulet, Silver (+1 Jade)"
	additional_items = list(/obj/item/roguegem/jade)
	created_item = /obj/item/clothing/neck/roguetown/metalamulet/silver/gem/jade

/datum/anvil_recipe/valuables/silverwork/gem_amulet/rose
	name = "Rosestone Amulet, Silver (+1 Rosestone)"
	additional_items = list(/obj/item/carvedgem/rose/rawrose)
	created_item = /obj/item/clothing/neck/roguetown/metalamulet/silver/gem/rose

/datum/anvil_recipe/valuables/silverwork/gem_amulet/shell
	name = "Shell Amulet, Silver (+1 Clamshell)"
	additional_items = list(/obj/item/carvedgem/shell/rawshell)
	created_item = /obj/item/clothing/neck/roguetown/metalamulet/silver/gem/shell

/datum/anvil_recipe/valuables/silverwork/gem_amulet/coral
	name = "Heartstone Amulet, Silver (+1 Heartstone)"
	additional_items = list(/obj/item/roguegem/coral)
	created_item = /obj/item/clothing/neck/roguetown/metalamulet/silver/gem/coral

/datum/anvil_recipe/valuables/silverwork/gem_amulet/opal
	name = "Opal Amulet, Silver (+1 Opal)"
	additional_items = list(/obj/item/roguegem/opal)
	created_item = /obj/item/clothing/neck/roguetown/metalamulet/silver/gem/opal

/datum/anvil_recipe/valuables/silverwork/gem_amulet/turq
	name = "Cerulite Amulet, Silver (+1 Cerulite)"
	additional_items = list(/obj/item/roguegem/turq)
	created_item = /obj/item/clothing/neck/roguetown/metalamulet/silver/gem/turq

/datum/anvil_recipe/valuables/silverwork/weddingband
	name = "Weddingbands, Silver (x2)"
	created_item = /obj/item/clothing/ring/band
	createditem_num = 2
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/bronzework
	abstract_type = /datum/anvil_recipe/valuables/bronzework
	req_bar = /obj/item/ingot/bronze
	display_category = ITEM_CAT_DECORATION

/datum/anvil_recipe/valuables/bronzework/statue
	name = "Statue, Bronze"
	created_item = /obj/item/roguestatue/bronze

/datum/anvil_recipe/valuables/bronzework/volf
	name = "Volf Bust, Bronze (+1 Bronze)"
	additional_items = list(/obj/item/ingot/bronze)
	created_item = /obj/item/roguestatue/ornament/bronze/volf

/datum/anvil_recipe/valuables/bronzework/urn
	name = "Urn, Bronze (+1 Bronze)"
	additional_items = list(/obj/item/ingot/bronze)
	created_item = /obj/item/roguestatue/ornament/bronze/urn

/datum/anvil_recipe/valuables/bronzework/vasefancy
	name = "Fancy Vase, Bronze (+1 Bronze)"
	additional_items = list(/obj/item/ingot/bronze)
	created_item = /obj/item/roguestatue/ornament/bronze/vasefancy

/datum/anvil_recipe/valuables/bronzework/vase
	name = "Vase, Bronze"
	created_item = /obj/item/roguestatue/ornament/bronze/vase

/datum/anvil_recipe/valuables/bronzework/bust
	name = "Bust, Bronze"
	created_item = /obj/item/roguestatue/ornament/bronze/bust

/datum/anvil_recipe/valuables/bronzework/obelisk
	name = "Obelisk, Bronze"
	created_item = /obj/item/roguestatue/ornament/bronze/obelisk

/datum/anvil_recipe/valuables/bronzework/totem
	name = "Totem, Bronze"
	created_item = /obj/item/roguestatue/ornament/bronze/totem

/datum/anvil_recipe/valuables/bronzework/tablet
	name = "Tablet, Bronze"
	created_item = /obj/item/roguestatue/ornament/bronze/tablet

/datum/anvil_recipe/valuables/bronzework/comb
	name = "Combs, Bronze (x2)"
	created_item = /obj/item/roguestatue/ornament/bronze/comb
	createditem_num = 2

/datum/anvil_recipe/valuables/bronzework/figurine
	name = "Figurines, Bronze (x2)"
	created_item = /obj/item/roguestatue/ornament/bronze/figurine
	createditem_num = 2

/datum/anvil_recipe/valuables/bronzework/cameo
	name = "Cameos, Bronze (x2)"
	created_item = /obj/item/roguestatue/ornament/bronze/cameo
	createditem_num = 2

/datum/anvil_recipe/valuables/bronzework/fish
	name = "Fish Figurines, Bronze (x2)"
	created_item = /obj/item/roguestatue/ornament/bronze/fish
	createditem_num = 2

/datum/anvil_recipe/valuables/bronzework/teapot
	name = "Teapot, Bronze"
	created_item = /obj/item/reagent_containers/glass/bucket/pot/teapot/bronze

/datum/anvil_recipe/valuables/bronzework/weddingband
	name = "Weddingbands, Bronze (x2)"
	created_item = /obj/item/clothing/ring/band/bronze
	createditem_num = 2
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/bronzework/ring
	name = "Rings, Bronze (x2)"
	created_item = /obj/item/clothing/ring/bronze
	createditem_num = 2
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/tin_mask
	name = "Mask, Tin (Decorative)"
	req_bar = /obj/item/ingot/tin
	created_item = /obj/item/clothing/mask/rogue/facemask/silver/decorative
	display_category = ITEM_CAT_VALUABLES_JEWELLERY

/datum/anvil_recipe/valuables/weddingband_ancient
	name = "Weddingbands, Ancient (x2)"
	req_bar = /obj/item/ingot/gilbranze
	created_item = /obj/item/clothing/ring/band/ancient
	createditem_num = 2
	display_category = ITEM_CAT_VALUABLES_RINGS

//blacksteel Rings
/datum/anvil_recipe/valuables/emeringbs
	name = "Gemerald Ring, Blacksteel (+1 Gemerald)"
	req_bar = /obj/item/ingot/blacksteel
	additional_items = list(/obj/item/roguegem/green)
	created_item = /obj/item/clothing/ring/emeraldbs
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/rubybs
	name = "Rontz Ring, Blacksteel (+1 Rontz)"
	req_bar = /obj/item/ingot/blacksteel
	additional_items = list(/obj/item/roguegem/ruby)
	created_item = /obj/item/clothing/ring/rubybs
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/topazbs
	name = "Toper Ring, Blacksteel (+1 Toper)"
	req_bar = /obj/item/ingot/blacksteel
	additional_items = list(/obj/item/roguegem/yellow)
	created_item = /obj/item/clothing/ring/topazbs
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/quartzbs
	name = "Blortz Ring, Blacksteel (+1 Blortz)"
	req_bar = /obj/item/ingot/blacksteel
	additional_items = list(/obj/item/roguegem/blue)
	created_item = /obj/item/clothing/ring/quartzbs
	i_type = "Valuables"
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/sapphirebs
	name = "Saffira Ring, Blacksteel (+1 Saffira)"
	req_bar = /obj/item/ingot/blacksteel
	additional_items = list(/obj/item/roguegem/violet)
	created_item = /obj/item/clothing/ring/sapphirebs
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/diamondbs
	name = "Dorpel Ring, Blacksteel (+1 Dorpel)"
	req_bar = /obj/item/ingot/blacksteel
	additional_items = list(/obj/item/roguegem/diamond)
	created_item = /obj/item/clothing/ring/diamondbs
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/hope
	name = "Ring Of Omnipotence (Secret!)"
	req_bar = /obj/item/ingot/silver
	hides_from_books = TRUE
	additional_items = list(/obj/item/clothing/ring/statgemerald, /obj/item/clothing/ring/statonyx, /obj/item/clothing/ring/statamythortz, /obj/item/clothing/ring/statrontz)
	created_item = /obj/item/clothing/ring/statdorpel
	craftdiff = SKILL_LEVEL_LEGENDARY
	display_category = ITEM_CAT_VALUABLES_RINGS

/datum/anvil_recipe/valuables/anointedberserksword
	name = "Anointed Berserkers Sword (Secret!)"
	req_bar = /obj/item/ingot/component/glutcrystal
	hides_from_books = TRUE
	additional_items = list(/obj/item/rogueweapon/sword/long/exe/berserk)
	created_item = /obj/item/rogueweapon/sword/long/exe/berserk/gnoll
	craftdiff = SKILL_LEVEL_LEGENDARY
	display_category = ITEM_CAT_WEAPONS_SWORDS

/obj/item/rogueweapon/sword/long/exe/berserk/gnoll
	name = "anointed berserkers sword"
	desc = "A raw heap of iron, hewn into an intimidatingly massive cleaver. Most could never aspire to effectively swing such a laborsome blade about; those few that have the strength, however, can force even the strongest opponents to stagger back. </br>The thrummage of your heart matches the otherworldly aura that has overtaken this blade. Someone's smiling down upon you, but it certainly isn't who you think it is."
	max_blade_int = 666

/obj/item/rogueweapon/sword/long/exe/berserk/gnoll/Initialize(mapload)
	. = ..()
	add_filter("shadow_the_hedgehog", 2, list("type" = "outline", "color" = "#8B0000", "alpha" = 188, "size" = 1))

//

/datum/anvil_recipe/valuables/daemonslayer
	name = "Daemonslayer (Secret!)"
	req_bar = /obj/item/ingot/silver
	hides_from_books = TRUE
	additional_items = list(/obj/item/rogueweapon/sword/long/exe/berserk/gnoll, /obj/item/rogueweapon/sword/long/exe/silver, /obj/item/ingot/draconic, /obj/item/ingot/weeping, /obj/item/riddleofsteel)
	created_item = /obj/item/rogueweapon/sword/long/exe/berserk/dragonslayer
	appro_skill = /datum/skill/craft/weaponsmithing
	craftdiff = SKILL_LEVEL_LEGENDARY
	display_category = ITEM_CAT_WEAPONS_SWORDS
