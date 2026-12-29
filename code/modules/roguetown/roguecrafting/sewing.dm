/datum/crafting_recipe/roguetown/sewing
	abstract_type = /datum/crafting_recipe/roguetown/sewing
	display_category = ITEM_CAT_GARMENT_COMMON
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	subtype_reqs = TRUE		//For subtypes of fur

/* craftdif of 0 */

/datum/crafting_recipe/roguetown/sewing/headband
	name = "headband"
	result = list(/obj/item/clothing/head/roguetown/headband)
	reqs = list(/obj/item/natural/cloth = 1)
	craftdiff = 0

/datum/crafting_recipe/roguetown/sewing/allwrappings
	name = "cloth wrappings"
	result = list(/obj/item/clothing/wrists/roguetown/allwrappings)
	reqs = list(/obj/item/natural/cloth = 2)
	craftdiff = 0

/datum/crafting_recipe/roguetown/sewing/peasantcap
	name = "cap"
	result = list(/obj/item/clothing/head/roguetown/armingcap)
	reqs = list(/obj/item/natural/cloth = 1)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/apron_waist
	name = "apron"
	result = list(/obj/item/clothing/cloak/apron/waist)
	reqs = list(/obj/item/natural/cloth = 3) // 3 because it thas a storage, but it really just a apron.
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/apron/blacksmith
	name = "leather apron"
	result = list(/obj/item/clothing/cloak/apron/blacksmith)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/hide/cured = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/rags
	name = "rags"
	result = list(/obj/item/clothing/suit/roguetown/shirt/rags)
	reqs = list(/obj/item/natural/cloth = 2)
	craftdiff = 0

/datum/crafting_recipe/roguetown/sewing/burial_shroud
	display_category = ITEM_CAT_TAILOR_MISC
	name = "winding sheet"
	result = list(/obj/item/burial_shroud)
	reqs = list(/obj/item/natural/cloth = 2)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/loincloth
	name = "loincloth"
	result = list(/obj/item/clothing/under/roguetown/loincloth)
	reqs = list(/obj/item/natural/cloth = 1)
	craftdiff = 0

/datum/crafting_recipe/roguetown/sewing/brownloincloth
	name = "brown loincloth"
	result = list(/obj/item/clothing/under/roguetown/loincloth/brown)
	reqs = list(/obj/item/natural/cloth = 1)
	craftdiff = 0

/datum/crafting_recipe/roguetown/sewing/linedanklet
	display_category = ITEM_CAT_ARMOR_BOOTS
	name = "cloth lined anklet"
	result = list(/obj/item/clothing/shoes/roguetown/boots/clothlinedanklets)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 2)
	craftdiff = 0

/datum/crafting_recipe/roguetown/sewing/necramask
	name = "death mask, reassembled"
	result = list(/obj/item/clothing/head/roguetown/necramask)
	reqs = list(/obj/item/clothing/head/roguetown/necrahood = 1,
				/obj/item/natural/bone = 1)
	craftdiff = 0
	display_category = ITEM_CAT_CLOTH_MASK

/* craftdif of 1 */

/datum/crafting_recipe/roguetown/sewing/clothgloves
	display_category = ITEM_CAT_ARMOR_GLOVES
	name = "fingerless gloves"
	result = list(/obj/item/clothing/gloves/roguetown/fingerless)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/clothbedsheet
	display_category = ITEM_CAT_TAILOR_MISC
	name = "bedsheet, cloth"
	result = list(/obj/item/bedsheet/rogue/cloth)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/fabricbedsheet // cloth bedsheet's fancier looking cousin
	display_category = ITEM_CAT_TAILOR_MISC
	name = "bedsheet, fabric"
	result = list(/obj/item/bedsheet/rogue/fabric)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1,
				/obj/item/natural/silk = 1)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/doublefabricbedsheet
	display_category = ITEM_CAT_TAILOR_MISC
	name = "bedsheet, double fabric"
	result = list(/obj/item/bedsheet/rogue/fabric_double)
	reqs = list(/obj/item/natural/cloth = 4,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 2)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/brimmed
	name = "brimmed hat"
	result = list(/obj/item/clothing/head/roguetown/brimmed)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 2)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/tunic
	name = "tunic"
	result = list(/obj/item/clothing/suit/roguetown/shirt/tunic/white)
	reqs = list(/obj/item/natural/cloth = 2)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/lowcut_shirt
	name = "low cut tunic"
	reqs = list(
		/obj/item/natural/cloth = 2,
		/obj/item/natural/fibers = 1)
	result = /obj/item/clothing/suit/roguetown/shirt/undershirt/lowcut
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/noblecoat
	display_category = ITEM_CAT_GARMENT_FINE
	name = "fancy coat"
	result = /obj/item/clothing/suit/roguetown/shirt/tunic/noblecoat
	reqs = list(/obj/item/natural/cloth = 3,
			/obj/item/natural/silk = 1)
	craftdiff = 4

/datum/crafting_recipe/roguetown/sewing/shadowshirt
	display_category = ITEM_CAT_GARMENT_FINE
	name = "silk shirt"
	result = /obj/item/clothing/suit/roguetown/shirt/shadowshirt
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/silk = 3)
	craftdiff = 4

/datum/crafting_recipe/roguetown/sewing/clothshirt
	name = "shirt"
	result = list(/obj/item/clothing/suit/roguetown/shirt/undershirt)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/clothtrou
	name = "work trousers"
	result = list(/obj/item/clothing/under/roguetown/trou)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/longcoat
	display_category = ITEM_CAT_ARMOR_LIGHT
	name = "longcoat"
	result = list(/obj/item/clothing/suit/roguetown/armor/longcoat)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/workervest
	display_category = ITEM_CAT_ARMOR_LIGHT
	name = "striped tunic"
	result = list(/obj/item/clothing/suit/roguetown/armor/workervest)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 2)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/tights
	name = "tights"
	result = list(/obj/item/clothing/under/roguetown/tights/random)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/clothhosen
	name = "cloth hosen"
	category = "Pants"
	result = list(/obj/item/clothing/under/roguetown/tights/hose)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/Reyepatch
	display_category = ITEM_CAT_CLOTH_MASK
	name = "right eye patch"
	result = list(/obj/item/clothing/mask/rogue/eyepatch)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/Leyepatch
	display_category = ITEM_CAT_CLOTH_MASK
	name = "left eye patch"
	result = list(/obj/item/clothing/mask/rogue/eyepatch/left)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/knitcap
	name = "knit cap"
	result = list(/obj/item/clothing/head/roguetown/knitcap)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/strawhat
	name = "straw hat"
	result = list(/obj/item/clothing/head/roguetown/strawhat)
	reqs = list(/obj/item/natural/fibers = 3)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/sack
	display_category = ITEM_CAT_CLOTH_MASK
	name = "sack hood"
	result = list(/obj/item/clothing/head/roguetown/menacing)
	reqs = list(/obj/item/natural/cloth = 3,)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/paddedmask
	name = "padded mask"
	display_category = ITEM_CAT_CLOTH_MASK
	result = list(/obj/item/clothing/mask/rogue/facemask/padded)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/basichood
	name = "hood"
	result = list(/obj/item/clothing/head/roguetown/roguehood)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/lgambeson
	display_category = ITEM_CAT_ARMOR_LIGHT
	name = "light gambeson"
	result = list(/obj/item/clothing/suit/roguetown/armor/gambeson/light)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/larmingjacket
	name = "light arming jacket" //its a gambeson without leg cover
	category = "Gambesons"
	display_category = ITEM_CAT_ARMOR_LIGHT
	result = /obj/item/clothing/suit/roguetown/armor/gambeson/lord/light
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	craftdiff = 2 //because if it was 3, you'd just make the proper arming jacket

/datum/crafting_recipe/roguetown/sewing/clothblindfold
	display_category = ITEM_CAT_CLOTH_MASK
	name = "blindfold"
	result = list(/obj/item/clothing/mask/rogue/blindfold)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/duelmask
	display_category = ITEM_CAT_CLOTH_MASK
	name = "duelist's mask"
	result = list(/obj/item/clothing/mask/rogue/duelmask)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/paddedcoif
	name = "padded coif"
	result = list(/obj/item/clothing/neck/roguetown/coif/padded)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/woolencollar
	name = "wool collar"
	category = "Coifs"
	result = list(/obj/item/clothing/neck/roguetown/collar/woolen)
	reqs = list(/obj/item/natural/cloth = 1)
	craftdiff = 0

/datum/crafting_recipe/roguetown/sewing/gbandages
	name = "bandages, gloved"
	result = list(/obj/item/clothing/gloves/roguetown/bandages)
	reqs = list(/obj/item/natural/cloth = 3)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/scarf
	name = "scarf (1 fibers, 1 cloth)"
	result = list(/obj/item/clothing/head/roguetown/scarf)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/windyscarf
	name = "windy scarf (1 fibers, 1 cloth)"
	result = list(/obj/item/clothing/head/roguetown/scarf/windy)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/breechclothbelt
	name = "belt with breechcloth"
	result = list(/obj/item/storage/belt/rogue/leather/battleskirt/breechcloth)
	reqs = list(
		/obj/item/natural/cloth = 3,
		/obj/item/natural/hide/cured = 1
	)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/breechclothbeltalt
	name = "belt with breechcloth, black"
	result = list(/obj/item/storage/belt/rogue/leather/battleskirt/breechcloth/blackbelt)
	reqs = list(
		/obj/item/natural/cloth = 3,
		/obj/item/natural/hide/cured = 1
	)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/breechclothbeltimprovised
	name = "belt with breechcloth, improvised"
	result = list(/obj/item/storage/belt/rogue/leather/battleskirt/breechcloth)
	tools = list(/obj/item/rogueweapon/huntingknife)
	reqs = list(
		/obj/item/clothing/cloak/tabard = 1,
		/obj/item/storage/belt/rogue/leather = 1
	)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/breechclothbeltaltimprovised
	name = "belt with breechcloth, black, improvised"
	result = list(/obj/item/storage/belt/rogue/leather/battleskirt/breechcloth/blackbelt)
	tools = list(/obj/item/rogueweapon/huntingknife)
	reqs = list(
		/obj/item/clothing/cloak/tabard = 1,
		/obj/item/storage/belt/rogue/leather/black = 1
	)
	craftdiff = 1

/* craftdif of 2+ */

/datum/crafting_recipe/roguetown/sewing/clothpaddedgloves
	name = "padded gloves"
	category = "Gloves"
	result = list(/obj/item/clothing/gloves/roguetown/cloth)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/wrappings
	display_category = ITEM_CAT_ARMOR_BRACERS
	name = "solar wrappings"
	result = list(/obj/item/clothing/wrists/roguetown/wrappings)
	reqs = list(/obj/item/natural/cloth = 2)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/nocwrappings
	display_category = ITEM_CAT_ARMOR_BRACERS
	name = "moon wrappings"
	result = list(/obj/item/clothing/wrists/roguetown/nocwrappings)
	reqs = list(/obj/item/natural/cloth = 2)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/nunveil
	display_category = ITEM_CAT_CLOTH_MASK
	name = "nun veil"
	result = list(/obj/item/clothing/head/roguetown/nun)
	reqs = list(/obj/item/natural/cloth = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/nunhabit
	name = "nun habit"
	result = list(/obj/item/clothing/suit/roguetown/shirt/robe/nun)
	reqs = list(/obj/item/natural/cloth = 2)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/necramask
	display_category = ITEM_CAT_CLOTH_MASK
	name = "death mask"
	result = list(/obj/item/clothing/head/roguetown/necramask)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1,
				/obj/item/natural/bone = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/gweightedbandagesalt
	name = "bandages into weighted bandages, gloved"
	result = list(/obj/item/clothing/gloves/roguetown/bandages/weighted)
	reqs = list(/obj/item/clothing/gloves/roguetown/bandages = 1,
				/obj/item/natural/cloth = 2)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/bandage
	name = "bandages (sewing)"
	result = list(/obj/item/natural/cloth/bandage)
	reqs = list(/obj/item/natural/silk = 2,
				/obj/item/natural/cloth = 1)

/datum/crafting_recipe/roguetown/sewing/gweightedbandages
	name = "weighted bandages, gloved"
	result = list(/obj/item/clothing/gloves/roguetown/bandages/weighted)
	reqs = list(/obj/item/natural/cloth = 4,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/clothpaddedfootwraps
	name = "padded footwraps"
	category = "Boots"
	result = list(/obj/item/clothing/shoes/roguetown/boots/footwraps/padded)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/coif
	display_category = ITEM_CAT_ARMOR_NECK
	name = "coif"
	result = list(/obj/item/clothing/neck/roguetown/coif)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/tabard
	name = "tabard"
	result = list(/obj/item/clothing/cloak/tabard)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/whitetabard
	name = "tabard (alt)"
	result = list(/obj/item/clothing/suit/roguetown/shirt/robe/tabardwhite)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/stabard
	name = "surcoat"
	result = list(/obj/item/clothing/cloak/stabard)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/abyssortemplartabard
	name = "tabard, abyssorite templar"
	result = list(/obj/item/clothing/cloak/abyssortabard)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/psydon
	name = "tabard, psydon"
	result = list(/obj/item/clothing/cloak/templar/psydon)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/psydon
	name = "tabard, psydon orthodoxist"
	result = list(/obj/item/clothing/cloak/psydontabard)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/astrata
	name = "tabard, astrata"
	result = list(/obj/item/clothing/cloak/templar/astrata)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/noc
	name = "tabard, noc"
	result = list(/obj/item/clothing/cloak/templar/noc)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/dendor
	name = "tabard, dendor"
	result = list(/obj/item/clothing/cloak/templar/dendor)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/necra
	name = "tabard, necra"
	result = list(/obj/item/clothing/cloak/templar/necra)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/abyssor
	name = "tabard, abyssor"
	result = list(/obj/item/clothing/cloak/templar/abyssor)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/malum
	name = "tabard, malum"
	result = list(/obj/item/clothing/cloak/templar/malum)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/eora
	name = "tabard, eora"
	result = list(/obj/item/clothing/cloak/templar/eora)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/pestra
	name = "tabard, pestran templar"
	result = list(/obj/item/clothing/cloak/templar/pestra)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/pestran
	name = "tabard, pestran"
	result = list(/obj/item/clothing/cloak/templar/pestran)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/ravox
	name = "tabard, ravox"
	result = list(/obj/item/clothing/cloak/cleric/ravox)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/ravoxtemplar
	name = "tabard, ravox templar"
	result = list(/obj/item/clothing/cloak/templar/ravox)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/ravoxgorget
	name = "ravox gorget"
	result = list(/obj/item/clothing/head/roguetown/roguehood/ravoxgorget)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/xylix
	name = "tabard, xylix"
	result = list(/obj/item/clothing/cloak/templar/xylix)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/xylixian
	name = "tabard, xylix templar"
	result = list(/obj/item/clothing/cloak/templar/xylixian)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/stabard/guard
	name = "surcoat, guard"
	result = list(/obj/item/clothing/cloak/stabard/guard)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/stabard/bog
	name = "surcoat, bog"
	result = list(/obj/item/clothing/cloak/stabard/bog)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/stabard/guardhood
	name = "guard hood"
	result = list(/obj/item/clothing/cloak/stabard/guardhood)

/datum/crafting_recipe/roguetown/sewing/poncho
	name = "cloth poncho"
	result = /obj/item/clothing/cloak/poncho
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1,)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/robe
	name = "robe"
	result = list(/obj/item/clothing/suit/roguetown/shirt/robe)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/basiceast
	name = "simple dopo robe"
	result = list(/obj/item/clothing/suit/roguetown/armor/basiceast)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/decorative_mentorsuit
	name = "decorative mentor robe"
	result = list(/obj/item/clothing/suit/roguetown/armor/basiceast/mentorsuit/decorative)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/decorative_captainrobe
	name = "decorative flowery robe"
	result = list(/obj/item/clothing/suit/roguetown/armor/basiceast/captainrobe/decorative)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/jesterchest
	name = "jester's tunick"
	result = list(/obj/item/clothing/suit/roguetown/shirt/jester)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/jesterhead
	name = "jester's hat"
	result = list(/obj/item/clothing/head/roguetown/jester)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1,
				/obj/item/jingle_bells = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/jestershoes
	name = "jester's shoes"
	result = list(/obj/item/clothing/shoes/roguetown/jester)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1,
				/obj/item/jingle_bells = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/bardress
	name = "bar dress"
	result = list(/obj/item/clothing/suit/roguetown/shirt/dress)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 4

/datum/crafting_recipe/roguetown/sewing/stockdress
	name = "simple dress"
	result = list(/obj/item/clothing/suit/roguetown/shirt/dress/gen)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 2

//datum/crafting_recipe/roguetown/sewing/Bladress
//	name = "black dress"
//	result = list(/obj/item/clothing/suit/roguetown/shirt/dress/gen/black)
//	reqs = list(/obj/item/natural/cloth = 3,
//				/obj/item/natural/fibers = 1)
//	craftdiff = 4

//datum/crafting_recipe/roguetown/sewing/Bludress
//	name = "blue dress"
//	result = list(/obj/item/clothing/suit/roguetown/shirt/dress/gen/blue)
//	reqs = list(/obj/item/natural/cloth = 3,
//				/obj/item/natural/fibers = 1)
//	craftdiff = 4

//datum/crafting_recipe/roguetown/sewing/Purdress
//	name = "purple dress"
//	result = list(/obj/item/clothing/suit/roguetown/shirt/dress/gen/purple)
//	reqs = list(/obj/item/natural/cloth = 3,
//				/obj/item/natural/fibers = 1)
//	craftdiff = 4

/datum/crafting_recipe/roguetown/sewing/slitdress
	name = "slitted dress"
	category = "Dresses"
	result = list(/obj/item/clothing/suit/roguetown/shirt/dress/slit)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/fancyhat
	display_category = ITEM_CAT_GARMENT_FINE
	name = "fancy hat"
	result = list(/obj/item/clothing/head/roguetown/fancyhat)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 4
	sellprice = 14

/datum/crafting_recipe/roguetown/sewing/gambeson
	display_category = ITEM_CAT_ARMOR_LIGHT
	name = "gambeson"
	result = /obj/item/clothing/suit/roguetown/armor/gambeson
	reqs = list(/obj/item/natural/cloth = 4,
				/obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	craftdiff = 3
	sellprice = 20

/datum/crafting_recipe/roguetown/sewing/paddedchausses
	name = "padded chausses"
	category = "Pants"
	display_category = ITEM_CAT_ARMOR_LIGHT
	result = list(/obj/item/clothing/under/roguetown/tights/clothlegs)
	reqs = list(/obj/item/natural/cloth = 4,
				/obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	craftdiff = 3
	sellprice = 20

/datum/crafting_recipe/roguetown/sewing/paddedchaussesalt
	name = "padded chausses, alternate"
	category = "Pants"
	display_category = ITEM_CAT_ARMOR_LIGHT
	result = list(/obj/item/clothing/under/roguetown/tights/clothlegs)
	reqs = list(/obj/item/clothing/under/roguetown/tights/hose = 1,
				/obj/item/clothing/under/roguetown/trou/leather = 1,
				/obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	craftdiff = 3
	sellprice = 20

/datum/crafting_recipe/roguetown/sewing/armingjacket
	name = "arming jacket"
	category = "Gambesons"
	display_category = ITEM_CAT_ARMOR_LIGHT
	result = /obj/item/clothing/suit/roguetown/armor/gambeson/lord
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 3)
	tools = list(/obj/item/needle)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/paddedcap
	display_category = ITEM_CAT_ARMOR_HELMETS
	name = "padded cap"
	result = /obj/item/clothing/head/roguetown/paddedcap
	reqs = list(/obj/item/natural/fibers = 5)
	tools = list(/obj/item/needle)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/bardhat
	name = "bard hat"
	result = list(/obj/item/clothing/head/roguetown/bardhat)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 4
	sellprice = 14

/datum/crafting_recipe/roguetown/sewing/bucklehat
	name = "folded hat"
	result = list(/obj/item/clothing/head/roguetown/bucklehat)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 4
	sellprice = 14

/datum/crafting_recipe/roguetown/sewing/puritanhat
	name = "puritan's buckled hat"
	result = list(/obj/item/clothing/head/roguetown/puritan)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 4
	sellprice = 14

/datum/crafting_recipe/roguetown/sewing/nurseveil
	name = "nurse's veil"
	result = list(/obj/item/clothing/head/roguetown/veiled)
	reqs = list(
		/obj/item/natural/cloth = 2,
		/obj/item/natural/fibers = 1
	)
	craftdiff = 2
	sellprice = 5

/datum/crafting_recipe/roguetown/sewing/archer
	name = "archer cap"
	result = list(/obj/item/clothing/head/roguetown/archercap)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 4
	sellprice = 14

/datum/crafting_recipe/roguetown/sewing/duelist
	name = "duelist hat"
	result = list(/obj/item/clothing/head/roguetown/duelhat)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 4
	sellprice = 14

/datum/crafting_recipe/roguetown/sewing/witchhat
	name = "witch hat"
	result = list(/obj/item/clothing/head/roguetown/witchhat)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 4
	sellprice = 14

/datum/crafting_recipe/roguetown/sewing/harmingjacket
	name = "padded arming jacket"
	category = "Gambesons"
	display_category = ITEM_CAT_ARMOR_LIGHT
	result = list(/obj/item/clothing/suit/roguetown/armor/gambeson/lord/heavy)
	reqs = list(/obj/item/natural/cloth = 5,
				/obj/item/natural/fibers = 5)
	craftdiff = 4 //highest possible light-armor integ on a shirt layer, so should take some work

/datum/crafting_recipe/roguetown/sewing/hgambeson
	display_category = ITEM_CAT_ARMOR_LIGHT
	name = "padded gambeson"
	result = list(/obj/item/clothing/suit/roguetown/armor/gambeson/heavy)
	reqs = list(/obj/item/natural/cloth = 6,
				/obj/item/natural/fibers = 4)
	craftdiff = 5

/datum/crafting_recipe/roguetown/sewing/monkwraps
	name = "padded arm wrappings"
	result = list(/obj/item/clothing/wrists/roguetown/bracers/cloth/monk)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/monkheadband
	name = "padded headband"
	result = list(/obj/item/clothing/head/roguetown/headband/monk)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/heavypadded
	name = "heavy padded coif"
	result = list(/obj/item/clothing/neck/roguetown/coif/heavypadding)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2)
	craftdiff = 5

/datum/crafting_recipe/roguetown/sewing/hgambeson/fencer
	display_category = ITEM_CAT_ARMOR_LIGHT
	name = "fencing shirt"
	result = /obj/item/clothing/suit/roguetown/shirt/freifechter
	reqs = list(/obj/item/natural/cloth = 4,
				/obj/item/natural/silk = 2)
	craftdiff = 5

/datum/crafting_recipe/roguetown/sewing/chaperon
	name = "chaperon hat"
	result = list(/obj/item/clothing/head/roguetown/chaperon)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 3
	sellprice = 14

/datum/crafting_recipe/roguetown/sewing/chaperon/noble
	display_category = ITEM_CAT_GARMENT_FINE
	name = "noble's chaperon"
	result = list(/obj/item/clothing/head/roguetown/chaperon/noble)
	reqs = list(/obj/item/natural/cloth = 4,
				/obj/item/natural/fibers = 2)
	craftdiff = 4

/datum/crafting_recipe/roguetown/sewing/jupon
	name = "jupon"
	result = list(/obj/item/clothing/cloak/stabard/surcoat)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 4

/datum/crafting_recipe/roguetown/sewing/cotehardie
	name = "fitted coat"
	result = list(/obj/item/clothing/cloak/cotehardie)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/hide/cured = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/armordress
	display_category = ITEM_CAT_ARMOR_LIGHT
	name = "padded dress"
	result = list(/obj/item/clothing/suit/roguetown/armor/armordress)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 4
	sellprice = 30

/datum/crafting_recipe/roguetown/sewing/ragmask
	display_category = ITEM_CAT_CLOTH_MASK
	name = "rag mask"
	result = list(/obj/item/clothing/mask/rogue/ragmask)
	reqs = list(/obj/item/natural/cloth = 1)
	craftdiff = 0
	sellprice = 3

/datum/crafting_recipe/roguetown/sewing/cape
	name = "cape"
	result = list(/obj/item/clothing/cloak/cape)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 3
	sellprice = 12

/datum/crafting_recipe/roguetown/sewing/sexydress
	name = "sheer dress"
	result = list(/obj/item/clothing/suit/roguetown/shirt/dress/gen/sexy)
	reqs = list(/obj/item/natural/cloth = 6,
				/obj/item/natural/fibers = 3)
	craftdiff = 4
	sellprice = 20

/datum/crafting_recipe/roguetown/sewing/wizhatblue
	name = "blue wizard hat"
	result = list(/obj/item/clothing/head/roguetown/wizhat)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 3
	sellprice = 12

/datum/crafting_recipe/roguetown/sewing/wizhatred
	name = "red wizard hat"
	result = list(/obj/item/clothing/head/roguetown/wizhat/red)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 3
	sellprice = 12

/datum/crafting_recipe/roguetown/sewing/wizhatyellow
	name = "yellow wizard hat"
	result = list(/obj/item/clothing/head/roguetown/wizhat/yellow)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 3
	sellprice = 12

/datum/crafting_recipe/roguetown/sewing/wizhatgreen
	name = "green wizard hat"
	result = list(/obj/item/clothing/head/roguetown/wizhat/green)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 3
	sellprice = 12

/datum/crafting_recipe/roguetown/sewing/wizhatblack
	name = "black wizard hat"
	result = list(/obj/item/clothing/head/roguetown/wizhat/black)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 3
	sellprice = 12

/datum/crafting_recipe/roguetown/sewing/cape/desert
	name = "desert cape"
	result = list(/obj/item/clothing/cloak/cape/crusader)
	reqs = list(/obj/item/natural/cloth = 4,
				/obj/item/natural/fibers = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/cape/rider
	name = "rider cloak"
	result = list(/obj/item/clothing/cloak/half/rider)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/cape/half
	name = "half cloak"
	result = list(/obj/item/clothing/cloak/half)
	reqs = list(/obj/item/natural/silk = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/undervestments
	name = "undervestments"
	result = list(/obj/item/clothing/suit/roguetown/shirt/undershirt/priest)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/keffiyeh
	name = "keffiyeh"
	result = list(/obj/item/clothing/head/roguetown/roguehood/shalal)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/hijab
	name = "hijab"
	result = list(/obj/item/clothing/head/roguetown/roguehood/shalal/hijab)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/heavyhood
	name = "heavy hood"
	result = list(/obj/item/clothing/head/roguetown/roguehood/shalal/heavyhood)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/royalgown
	display_category = ITEM_CAT_GARMENT_FINE
	name = "royal gown"
	result = list(/obj/item/clothing/suit/roguetown/shirt/dress/royal)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 3)
	tools = list(/obj/item/needle)
	craftdiff = 6
	sellprice = 45

/datum/crafting_recipe/roguetown/sewing/royaldress
	display_category = ITEM_CAT_GARMENT_FINE
	name = "pristine dress"
	result = list(/obj/item/clothing/suit/roguetown/shirt/dress/royal/princess)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 2)
	tools = list(/obj/item/needle)
	craftdiff = 5
	sellprice = 30

/datum/crafting_recipe/roguetown/sewing/royalshirt
	display_category = ITEM_CAT_GARMENT_FINE
	name = "gilded dress shirt"
	result = list(/obj/item/clothing/suit/roguetown/shirt/dress/royal/prince)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 2)
	tools = list(/obj/item/needle)
	craftdiff = 5
	sellprice = 30

/datum/crafting_recipe/roguetown/sewing/regalrobes
	display_category = ITEM_CAT_GARMENT_FINE
	name = "regal silks"
	result = list(/obj/item/clothing/suit/roguetown/shirt/vampire)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 2)
	tools = list(/obj/item/needle)
	craftdiff = 5
	sellprice = 30

/datum/crafting_recipe/roguetown/sewing/grenzelshirt
	display_category = ITEM_CAT_ARMOR_LIGHT
	name = "grenzelhoftian hip-shirt"
	result = list(/obj/item/clothing/suit/roguetown/armor/gambeson/heavy/grenzelhoft)
	reqs = list(/obj/item/natural/cloth = 6,
				/obj/item/natural/fibers = 4,
				/obj/item/natural/silk = 1)
	tools = list(/obj/item/needle)
	craftdiff = 5

/datum/crafting_recipe/roguetown/sewing/silktunic
	display_category = ITEM_CAT_GARMENT_FINE
	name = "ornate silk tunic"
	result = list(/obj/item/clothing/suit/roguetown/shirt/tunic/silktunic)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 2)
	tools = list(/obj/item/needle)
	craftdiff = 5
	sellprice = 25

/datum/crafting_recipe/roguetown/sewing/silkdress
	display_category = ITEM_CAT_GARMENT_FINE
	name = "ornate silk dress"
	result = list(/obj/item/clothing/suit/roguetown/shirt/dress/silkdress/steward)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 2)
	tools = list(/obj/item/needle)
	craftdiff = 5
	sellprice = 30

/datum/crafting_recipe/roguetown/sewing/velvetdress
	name = "velvet dress"
	result = list(/obj/item/clothing/suit/roguetown/shirt/dress/velvet)
	reqs = list(/obj/item/natural/cloth = 4,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 2)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 25

/datum/crafting_recipe/roguetown/sewing/nobledress
	name = "noble dress"
	result = list(/obj/item/clothing/suit/roguetown/shirt/dress/noble)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 3)
	tools = list(/obj/item/needle)
	craftdiff = 5
	sellprice = 35

///Ported Steward and Hand sprites from vanderlin///
/datum/crafting_recipe/roguetown/sewing/stewarddress
	name = "ornate dark dress"
	result = list(/obj/item/clothing/suit/roguetown/shirt/dress/steward)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 1)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 30

/datum/crafting_recipe/roguetown/sewing/stewardtailcoat
	name = "ornate dark tailcoat"
	result = list(/obj/item/clothing/suit/roguetown/shirt/coat/steward)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 1)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 30

/datum/crafting_recipe/roguetown/sewing/handcoat
	name = "noble coat"
	result = list(/obj/item/clothing/suit/roguetown/shirt/coat/hand)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 2)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 40

/datum/crafting_recipe/roguetown/sewing/fancyshirt

	name= "noble shirt"
	result = list(/obj/item/clothing/suit/roguetown/shirt/noble/hand)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 3)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 45

/datum/crafting_recipe/roguetown/sewing/archivist
	name = "scholar's robes"
	result = list(/obj/item/clothing/suit/roguetown/shirt/robe/archivist)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 1)
	tools = list(/obj/item/needle)
	craftdiff = 5
	sellprice = 25

/datum/crafting_recipe/roguetown/sewing/apothshirt
	name = "apothecary shirt"
	result = list(/obj/item/clothing/suit/roguetown/shirt/apothshirt)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 15

/datum/crafting_recipe/roguetown/sewing/artificer
	name = "tinker doublet"
	result = list(/obj/item/clothing/suit/roguetown/shirt/undershirt/artificer)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/hide/cured = 1)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 20

/datum/crafting_recipe/roguetown/sewing/winterdress
	display_category = ITEM_CAT_ARMOR_LIGHT
	name = "winter dress"
	result = list(/obj/item/clothing/suit/roguetown/armor/armordress/winterdress)
	reqs = list(/obj/item/natural/cloth = 4,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 2)
	tools = list(/obj/item/needle)
	craftdiff = 5
	sellprice = 25

/datum/crafting_recipe/roguetown/sewing/winterdress_light
	name = "cold dress"
	result = list(/obj/item/clothing/suit/roguetown/shirt/dress/winterdress_light)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 1)
	tools = list(/obj/item/needle)
	craftdiff = 3
	sellprice = 10

/datum/crafting_recipe/roguetown/sewing/skirt
	name = "skirt"
	result = list(/obj/item/clothing/under/roguetown/skirt)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	craftdiff = 2
	sellprice = 10

/datum/crafting_recipe/roguetown/sewing/sailorspants
	name = "sailor's pants"
	result = list(/obj/item/clothing/under/roguetown/tights/sailor)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	craftdiff = 3
	sellprice = 5

/datum/crafting_recipe/roguetown/sewing/sailorshirt_colored
	name = "striped shirt (colorable)"
	result = list(/obj/item/clothing/suit/roguetown/shirt/undershirt/sailor/colored)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	craftdiff = 3
	sellprice = 5

/datum/crafting_recipe/roguetown/sewing/grenzelpants
	name = "grenzelhoftian paumpers"
	result = list(/obj/item/clothing/under/roguetown/heavy_leather_pants/grenzelpants)
	reqs = list(/obj/item/natural/cloth = 4,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/hide/cured = 1)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 25

/datum/crafting_recipe/roguetown/sewing/shadowpants
	display_category = ITEM_CAT_GARMENT_FINE
	name = "silk tights"
	result = list(/obj/item/clothing/under/roguetown/trou/shadowpants)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/silk = 2)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 18

/datum/crafting_recipe/roguetown/sewing/apothpants
	name = "apothecary trousers"
	result = list(/obj/item/clothing/under/roguetown/trou/apothecary)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 14

/datum/crafting_recipe/roguetown/sewing/royalsleeves
	display_category = ITEM_CAT_ARMOR_BRACERS
	name = "royal sleeves"
	result = list(/obj/item/clothing/wrists/roguetown/royalsleeves)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 1)
	tools = list(/obj/item/needle)
	craftdiff = 5
	sellprice = 19

/datum/crafting_recipe/roguetown/sewing/nemes
	name = "nemes"
	result = list(/obj/item/clothing/head/roguetown/headdress)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 10

/datum/crafting_recipe/roguetown/sewing/hatfur
	name = "fur hat"
	result = list(/obj/item/clothing/head/roguetown/hatfur)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1,
				/obj/item/natural/fur = 1)
	tools = list(/obj/item/needle)
	craftdiff = 2
	sellprice = 14

/datum/crafting_recipe/roguetown/sewing/shawl
	name = "shawl"
	result = list(/obj/item/clothing/head/roguetown/shawl)
	reqs = list(/obj/item/natural/cloth = 1)
	tools = list(/obj/item/needle)
	craftdiff = 2
	sellprice = 5

/datum/crafting_recipe/roguetown/sewing/grenzelhat
	name = "grenzelhoftian hat"
	result = list(/obj/item/clothing/head/roguetown/grenzelhofthat)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1,
				/obj/item/natural/silk = 2)
	tools = list(/obj/item/needle)
	craftdiff = 5
	sellprice = 15

/datum/crafting_recipe/roguetown/sewing/articap
	name = "artificer's cap"
	result = list(/obj/item/clothing/head/roguetown/articap)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1,
				/obj/item/natural/hide/cured = 1)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 14

/datum/crafting_recipe/roguetown/sewing/lordlycloak
	display_category = ITEM_CAT_GARMENT_FINE
	name = "lordly cloak"
	result = list(/obj/item/clothing/cloak/lordcloak)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/fur = 2,
				/obj/item/natural/silk = 2)
	tools = list(/obj/item/needle)
	craftdiff = 6
	sellprice = 35

/datum/crafting_recipe/roguetown/sewing/naledisash
	name = "hierophant's sash"
	result = list(/obj/item/clothing/cloak/hierophant)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 15

/datum/crafting_recipe/roguetown/sewing/ladycloak
	display_category = ITEM_CAT_GARMENT_FINE
	name = "ladylike shortcloak"
	result = list(/obj/item/clothing/cloak/lordcloak/ladycloak)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 2,
				/obj/item/natural/fur = 1)
	tools = list(/obj/item/needle)
	craftdiff = 6
	sellprice = 30

/datum/crafting_recipe/roguetown/sewing/furovercoat
	display_category = ITEM_CAT_GARMENT_FINE
	name = "fur overcoat"
	result = list(/obj/item/clothing/cloak/black_cloak)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1,
				/obj/item/natural/silk = 1,
				/obj/item/natural/fur = 1)
	tools = list(/obj/item/needle)
	craftdiff = 5
	sellprice = 22

/datum/crafting_recipe/roguetown/sewing/guildedjacket
	name = "guilder jacket"
	result = list(/obj/item/clothing/suit/roguetown/shirt/robe/merchant)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	craftdiff = 5
	sellprice = 19

/datum/crafting_recipe/roguetown/sewing/buttonedlongcoat
	name = "plague coat"
	result = list(/obj/item/clothing/suit/roguetown/shirt/robe/physician)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	craftdiff = 5
	sellprice = 20

/datum/crafting_recipe/roguetown/sewing/desertgown
	name = "hierophant's kandys"
	result = list(/obj/item/clothing/suit/roguetown/shirt/robe/hierophant)
	reqs = list(/obj/item/natural/cloth = 6,
				/obj/item/natural/fibers = 4)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 17

/datum/crafting_recipe/roguetown/sewing/halfrobe
	display_category = ITEM_CAT_ARMOR_LIGHT
	name = "hierophant's shawl"
	result = list(/obj/item/clothing/suit/roguetown/armor/gambeson/heavy/hierophant)
	reqs = list(/obj/item/natural/cloth = 6,
				/obj/item/natural/fibers = 5)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 15

/datum/crafting_recipe/roguetown/sewing/monkrobe
	name = "pontifex's qaba"
	result = list(/obj/item/clothing/suit/roguetown/shirt/robe/pointfex)
	reqs = list(/obj/item/natural/cloth = 6,
				/obj/item/natural/fibers = 5)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 15

/datum/crafting_recipe/roguetown/sewing/otavangambeson
	display_category = ITEM_CAT_ARMOR_LIGHT
	name = "otavan gambeson"
	result = list(/obj/item/clothing/suit/roguetown/armor/gambeson/heavy/otavan)
	reqs = list(/obj/item/natural/cloth = 5,
				/obj/item/natural/silk = 2,
				/obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	craftdiff = 6

/datum/crafting_recipe/roguetown/sewing/sleevelessrobephys
	name = "physicker's robe"
	result = list(/obj/item/clothing/suit/roguetown/shirt/robe/phys)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 13

/datum/crafting_recipe/roguetown/sewing/sleevelessrobefeld
	name = "feldsher's robe"
	result = list(/obj/item/clothing/suit/roguetown/shirt/robe/feld)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 13

/datum/crafting_recipe/roguetown/sewing/hoodphys
	name = "physicker's hood"
	result = list(/obj/item/clothing/head/roguetown/roguehood/phys)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 13

/datum/crafting_recipe/roguetown/sewing/hoodfeld
	name = "feldsher's hood"
	result = list(/obj/item/clothing/head/roguetown/roguehood/feld)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	craftdiff = 4
	sellprice = 13

/datum/crafting_recipe/roguetown/sewing/weddingdress
	display_category = ITEM_CAT_GARMENT_FINE
	name = "wedding silk dress"
	result = list(/obj/item/clothing/suit/roguetown/shirt/dress/silkdress/weddingdress)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 3)
	tools = list(/obj/item/needle)
	craftdiff = 5
	sellprice = 40

/datum/crafting_recipe/roguetown/sewing/silkydress
	display_category = ITEM_CAT_GARMENT_FINE
	name = "silky dress"
	result = /obj/item/clothing/suit/roguetown/shirt/dress/silkydress
	reqs = list(/obj/item/natural/cloth = 6,
				/obj/item/natural/fibers = 3)
	tools = list(/obj/item/needle)
	craftdiff = 6
	sellprice = 50

/datum/crafting_recipe/roguetown/sewing/weaving/springgown
	display_category = ITEM_CAT_GARMENT_FINE
	name = "gown (spring)"
	result = /obj/item/clothing/suit/roguetown/shirt/dress/gown
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/silk = 4)
	craftdiff = 6
	sellprice = 85

/datum/crafting_recipe/roguetown/sewing/weaving/summergown
	display_category = ITEM_CAT_GARMENT_FINE
	name = "gown (summer)"
	result = /obj/item/clothing/suit/roguetown/shirt/dress/gown/summergown
	reqs = list(/obj/item/natural/fibers = 2,
				/obj/item/natural/cloth = 1,
				/obj/item/natural/silk = 3)
	craftdiff = 6
	sellprice = 70

/datum/crafting_recipe/roguetown/sewing/weaving/fallgown
	display_category = ITEM_CAT_GARMENT_FINE
	name = "gown (fall, silk)"
	result = /obj/item/clothing/suit/roguetown/shirt/dress/gown/fallgown
	reqs = list(/obj/item/natural/fibers = 3,
				/obj/item/natural/silk = 2,
				/obj/item/natural/cloth = 2)
	craftdiff = 6
	sellprice = 75

/datum/crafting_recipe/roguetown/sewing/weaving/wintergown
	display_category = ITEM_CAT_GARMENT_FINE
	name = "gown (winter)"
	result = /obj/item/clothing/suit/roguetown/shirt/dress/gown/wintergown
	reqs = list(/obj/item/natural/fibers = 3,
				/obj/item/natural/silk = 2,
				/obj/item/natural/fur = 1)
	craftdiff = 6
	sellprice = 90

/datum/crafting_recipe/roguetown/sewing/exoticsilkbra
	display_category = ITEM_CAT_GARMENT_FINE
	name = "exotic silk bra"
	result = list (/obj/item/clothing/suit/roguetown/shirt/exoticsilkbra)
	reqs = list(/obj/item/natural/silk = 5)
	craftdiff = 6

/datum/crafting_recipe/roguetown/sewing/anklets
	display_category = ITEM_CAT_ARMOR_BOOTS
	name = "exotic silk anklets"
	result = list (/obj/item/clothing/shoes/roguetown/anklets)
	reqs = list(/obj/item/natural/silk = 5)
	craftdiff = 6

/datum/crafting_recipe/roguetown/sewing/exoticsilkbelt
	display_category = ITEM_CAT_ARMOR_BELTS
	name = "exotic silk belt"
	result = list (/obj/item/storage/belt/rogue/leather/exoticsilkbelt)
	reqs = list(/obj/item/natural/silk = 5)
	craftdiff = 6

/datum/crafting_recipe/roguetown/sewing/exoticsilkmask
	display_category = ITEM_CAT_CLOTH_MASK
	name = "exotic silk mask"
	result = list (/obj/item/clothing/mask/rogue/exoticsilkmask)
	reqs = list(/obj/item/natural/silk = 5)
	craftdiff = 6

/datum/crafting_recipe/roguetown/sewing/strapless_dress
	name = "strapless dress"
	result = list(/obj/item/clothing/suit/roguetown/shirt/dress/gen/strapless)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/strapless_dress_alt
	name = "strapless dress alt"
	result = list(/obj/item/clothing/suit/roguetown/shirt/dress/gen/strapless/alt)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

// -- Caparisons
/datum/crafting_recipe/roguetown/sewing/caparison
	name = "caparison"
	result = list(/obj/item/caparison)
	reqs = list(/obj/item/natural/cloth = 4,
				/obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/caparison/psy
	name = "psydonite caparison"
	result = list(/obj/item/caparison/psy)

/datum/crafting_recipe/roguetown/sewing/caparison/astrata
	name = "astratan caparison"
	result = list(/obj/item/caparison/astrata)

/datum/crafting_recipe/roguetown/sewing/caparison/eora
	name = "eoran caparison"
	result = list(/obj/item/caparison/eora)

/datum/crafting_recipe/roguetown/sewing/caparison/fogbeast
	name = "fogbeast caparison"
	result = list(/obj/item/caparison/fogbeast)

// -- Barding
/datum/crafting_recipe/roguetown/sewing/barding
	name = "padded barding (saiga)"
	category = "Misc"
	result = list(/obj/item/clothing/barding)
	reqs = list(/obj/item/natural/cloth = 4,
				/obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	craftdiff = 3
	sellprice = 20

/datum/crafting_recipe/roguetown/sewing/barding/fogbeast
	name = "padded barding (fogbeast)"
	result = list(/obj/item/clothing/barding/fogbeast)

/datum/crafting_recipe/roguetown/sewing/paperparasol
	name = "paper parasol"
	result = list(/obj/item/rogueweapon/mace/parasol)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 2,
				/obj/item/paper/scroll = 3)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/spellsingerrobes
	display_category = ITEM_CAT_GARMENT_FINE
	name = "spellsinger robes"
	result = list(/obj/item/clothing/suit/roguetown/shirt/robe/spellcasterrobe)
	reqs = list(/obj/item/natural/cloth = 6,
				/obj/item/natural/fibers = 4,
				/obj/item/natural/silk = 1)
	tools = list(/obj/item/needle)
	craftdiff = 6
	sellprice = 30

/datum/crafting_recipe/roguetown/sewing/spellsingerhat
	display_category = ITEM_CAT_GARMENT_FINE
	name = "spellsinger hat"
	result = list(/obj/item/clothing/head/roguetown/spellcasterhat)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1,
				/obj/item/natural/silk = 2)
	tools = list(/obj/item/needle)
	craftdiff = 6
	sellprice = 20

/datum/crafting_recipe/roguetown/sewing/beekeeper
	display_category = ITEM_CAT_CLOTH_MASK
	name = "beekeeper's hood"
	result = list(/obj/item/clothing/head/roguetown/beekeeper)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 4)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/bandithood
	name = "free man's shroud"
	result = list(/obj/item/clothing/head/roguetown/menacing/bandit)
	reqs = list(/obj/item/natural/cloth = 1)

/datum/crafting_recipe/roguetown/sewing/shroudwhite
	name = "white shroud"
	result = list(/obj/item/clothing/head/roguetown/roguehood/shroudwhite)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/surgicalbag
	display_category = ITEM_CAT_TAILOR_MISC
	name = "surgeon's bag"
	result = list(/obj/item/storage/belt/rogue/surgery_bag/empty)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 1,
				/obj/item/natural/hide/cured = 1)
	craftdiff = 4

/datum/crafting_recipe/roguetown/sewing/surgcollar
	display_category = ITEM_CAT_ARMOR_NECK
	name = "surgeon's collar"
	result = list(/obj/item/clothing/neck/roguetown/collar/surgcollar)
	reqs = list(/obj/item/natural/cloth = 1, /obj/item/natural/fibers = 1)
	craftdiff = 1

/datum/crafting_recipe/roguetown/sewing/battleskirt
	name = "cloth military skirt"
	result = list(/obj/item/storage/belt/rogue/leather/battleskirt)
	reqs = list(
		/obj/item/natural/cloth = 3,
		/obj/item/natural/hide/cured = 1
	)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/fauldedbelt
	name = "belt with faulds"
	result = list(/obj/item/storage/belt/rogue/leather/battleskirt/faulds)
	reqs = list(
		/obj/item/natural/cloth = 3,
		/obj/item/natural/hide/cured = 1
	)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/reinforced_hood
	name = "reinforced hood"
	result = list(/obj/item/clothing/head/roguetown/roguehood/reinforced)
	reqs = list(
		/obj/item/clothing/head/roguetown/roguehood = 1,
		/obj/item/natural/cloth = 6,
		/obj/item/natural/silk = 1,
		/obj/item/natural/hide/cured = 1
	)
	craftdiff = 5

/datum/crafting_recipe/roguetown/sewing/fineparasol
	name = "fine parasol"
	result = list(/obj/item/rogueweapon/mace/parasol/noble)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/silk = 4,
				/obj/item/paper/scroll = 2)
	craftdiff = 5
	sellprice = 45

// Maid Clothes //
/datum/crafting_recipe/roguetown/sewing/maidband
	name = "maid headband"
	result = list(/obj/item/clothing/head/roguetown/maidband)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 1)
	tools = list(/obj/item/needle)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/servantdress
	name = "servant dress"
	result = list(/obj/item/clothing/suit/roguetown/shirt/dress/maid/servant)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/maidapron
	name = "maid apron"
	result = /obj/item/clothing/cloak/apron/maid
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1,
				/obj/item/natural/silk = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/formalshirt
	display_category = ITEM_CAT_GARMENT_FINE
	name = "formal shirt"
	result = list(/obj/item/clothing/suit/roguetown/shirt/undershirt/formal)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/trousershorts
	name = "trouser shorts"
	result = list(/obj/item/clothing/under/roguetown/trou/formal/shorts)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/maiddress
	name = "maid dress"
	result = list(/obj/item/clothing/suit/roguetown/shirt/dress/maid)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 2)
	craftdiff = 4

/datum/crafting_recipe/roguetown/sewing/tailcoat
	display_category = ITEM_CAT_ARMOR_LIGHT
	name =  "tailcoat"
	result = list(/obj/item/clothing/armor/gambeson/tailcoat)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 2)
	craftdiff = 4

/datum/crafting_recipe/roguetown/sewing/formaltrousers
	display_category = ITEM_CAT_GARMENT_FINE
	name = "formal trousers"
	result = list(/obj/item/clothing/under/roguetown/trou/formal)
	reqs = list(/obj/item/natural/cloth = 3,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/silk = 2)
	craftdiff = 4

/datum/crafting_recipe/roguetown/sewing/cloak_absolutionistrobe_black
	name = "blessed robe"
	result = /obj/item/clothing/cloak/absolutionistrobe/black
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_apron_waist_maid
	name = "maid apron"
	result = /obj/item/clothing/cloak/apron/waist/maid
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_bishop
	name = "bishop cape"
	result = /obj/item/clothing/cloak/bishop
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/cloak_cape_inquisitorgold
	name = "golden order cloak"
	result = /obj/item/clothing/cloak/cape/inquisitorgold
	reqs = list(/obj/item/natural/cloth = 4, /obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_cape_inquisitorsilver
	name = "silver order cloak"
	result = /obj/item/clothing/cloak/cape/inquisitorsilver
	reqs = list(/obj/item/natural/cloth = 4, /obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_etrcape
	name = "wanderer's cape"
	result = /obj/item/clothing/cloak/etrcape
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/cloak_half_duelcape
	name = "duelist cape"
	result = /obj/item/clothing/cloak/half/duelcape
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/cloak_half_shadowcloak_spymaster
	name = "hand's cloak"
	result = /obj/item/clothing/cloak/half/shadowcloak/spymaster
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/cloak_poncho_fancycoat
	name = "fancy coat"
	result = /obj/item/clothing/cloak/poncho/fancycoat
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/cloak_poncho_fancycoat_trimmed
	name = "trimmed fancy coat"
	result = /obj/item/clothing/cloak/poncho/fancycoat/trimmed
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/cloak_rangercloak
	name = "ranger cloak"
	result = /obj/item/clothing/cloak/rangercloak
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_sash
	name = "sash"
	result = /obj/item/clothing/cloak/sash
	reqs = list(/obj/item/natural/cloth = 2)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 0
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_sash_dupatta
	name = "dupatta"
	result = /obj/item/clothing/cloak/sash/dupatta
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_scaledcloak
	name = "scaled cloak"
	result = /obj/item/clothing/cloak/scaledcloak
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_scout
	name = "scout cloak"
	result = /obj/item/clothing/cloak/scout
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_sheriff
	name = "sheriff's cloak"
	result = /obj/item/clothing/cloak/sheriff
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_sleevedtabard
	name = "sleeved tabard"
	result = /obj/item/clothing/cloak/sleevedtabard
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_tabard_psydontabard_black
	name = "blessed tabard"
	result = /obj/item/clothing/cloak/tabard/psydontabard/black
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_tabard_psydontabard_white
	name = "traditional tabard"
	result = /obj/item/clothing/cloak/tabard/psydontabard/white
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_tabard_psydontabard_white_alt
	name = "opened traditional tabard"
	result = /obj/item/clothing/cloak/tabard/psydontabard/white/alt
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_tabard_stabard_crusader
	name = "surcoat of the golden order"
	result = /obj/item/clothing/cloak/tabard/stabard/crusader
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_tabard_stabard_crusader_astrata
	name = "surcoat of the golden order (astrata)"
	result = /obj/item/clothing/cloak/tabard/stabard/crusader/astrata
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_tabard_stabard_crusader_bsteel
	name = "surcoat of the blacksteel order"
	result = /obj/item/clothing/cloak/tabard/stabard/crusader/bsteel
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_tabard_stabard_crusader_heavy
	name = "overvestments"
	result = /obj/item/clothing/cloak/tabard/stabard/crusader/heavy
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_tabard_stabard_crusader_t
	name = "surcoat of the silver order"
	result = /obj/item/clothing/cloak/tabard/stabard/crusader/t
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_tabard_stabard_crusader_t_astrata
	name = "surcoat of the silver order (astrata)"
	result = /obj/item/clothing/cloak/tabard/stabard/crusader/t/astrata
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_tabard_stabard_crusader_t_see
	name = "surcoat of the silver order (see)"
	result = /obj/item/clothing/cloak/tabard/stabard/crusader/t/see
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_tabard_stabard_crusader_see
	name = "surcoat of the golden order (see)"
	result = /obj/item/clothing/cloak/tabard/stabard/crusader/see
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_tabard_stabard_surcoat_short
	name = "short jupon"
	result = /obj/item/clothing/cloak/tabard/stabard/surcoat/short
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 4
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_tabard_toga
	name = "toga"
	result = /obj/item/clothing/cloak/tabard/toga
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_tabard_toga_alt
	name = "bared toga"
	result = /obj/item/clothing/cloak/tabard/toga/alt
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_tabard_toga_dress
	name = "toga (dress)"
	result = /obj/item/clothing/cloak/tabard/toga/dress
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_tabard_toga_dress_alt
	name = "bared toga (alt)"
	result = /obj/item/clothing/cloak/tabard/toga/dress/alt
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_templar_astratancleric
	name = "astratan cloak"
	result = /obj/item/clothing/cloak/templar/astratancleric
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 4
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_templar_astratancleric_grey
	name = "frayed cloak"
	result = /obj/item/clothing/cloak/templar/astratancleric/grey
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_templar_eoran_alt
	name = "eoran tabard"
	result = /obj/item/clothing/cloak/templar/eoran/alt
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_templar_necrancleric
	name = "necran cloak"
	result = /obj/item/clothing/cloak/templar/necrancleric
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 4
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_templar_ravoxcleric
	name = "justice cloak"
	result = /obj/item/clothing/cloak/templar/ravoxcleric
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 4
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_templar_see_alt
	name = "see templar tabard"
	result = /obj/item/clothing/cloak/templar/see_alt
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_templar_seecleric
	name = "see devotee tabard"
	result = /obj/item/clothing/cloak/templar/seecleric
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_desert
	name = "desert cloak"
	result = /obj/item/clothing/cloak/desert
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/cloak_elven
	name = "elven cloak"
	result = /obj/item/clothing/cloak/elven
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/cloak_elven_short
	name = "elven shortcloak"
	result = /obj/item/clothing/cloak/elven/short
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/cloak_scarf
	name = "scarf"
	result = /obj/item/clothing/cloak/scarf
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_antlers
	name = "old antlers"
	result = /obj/item/clothing/head/roguetown/antlers
	reqs = list(/obj/item/natural/bone = 2, /obj/item/natural/fibers = 1)
	craftdiff = 1
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_courtphysician
	name = "sanguine hat"
	result = /obj/item/clothing/head/roguetown/courtphysician
	reqs = list( /obj/item/natural/silk = 2 )
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_courtphysician_female
	name = "sanguine cap"
	result = /obj/item/clothing/head/roguetown/courtphysician/female
	reqs = list( /obj/item/natural/silk = 2 )
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_deserthood
	name = "desert hood"
	result = /obj/item/clothing/head/roguetown/deserthood
	reqs = list(/obj/item/natural/cloth = 1, /obj/item/natural/fibers = 1)
	craftdiff = 1
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_doublehennin
	name = "dual hennin"
	result = /obj/item/clothing/head/roguetown/doublehennin
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_duelhat_etrhat
	name = "wanderer's hat"
	result = /obj/item/clothing/head/roguetown/duelhat/etrhat
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/head_roguetown_duelhat_etrusca
	name = "etruscan duelist hat"
	result = /obj/item/clothing/head/roguetown/duelhat/etrusca
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/head_roguetown_durag
	name = "durag"
	result = /obj/item/clothing/head/roguetown/durag
	reqs = list(/obj/item/natural/cloth = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 0
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_eaststrawhat
	name = "worn rice hat"
	result = /obj/item/clothing/head/roguetown/eaststrawhat
	reqs = list(/obj/item/natural/fibers = 3)
	craftdiff = 1
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_explorerhat
	name = "explorer's hat"
	result = /obj/item/clothing/head/roguetown/explorerhat
	reqs = list(/obj/item/natural/cloth = 1, /obj/item/natural/fibers = 1)
	craftdiff = 1
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_flamboyant
	name = "flamboyant hat"
	result = /obj/item/clothing/head/roguetown/flamboyant
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/head_roguetown_flotsam
	name = "flotsam bonnet"
	result = /obj/item/clothing/head/roguetown/flotsam
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_gasa
	name = "gasa"
	result = /obj/item/clothing/head/roguetown/gasa
	reqs = list(/obj/item/natural/fibers = 3)
	craftdiff = 1
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_hscarf
	name = "head scarf"
	result = /obj/item/clothing/head/roguetown/hscarf
	reqs = list(/obj/item/natural/silk = 4)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_longveil
	name = "long veil"
	result = /obj/item/clothing/head/roguetown/longveil
	reqs = list(/obj/item/natural/cloth = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 0
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_maidhead
	name = "maid headdress"
	result = /obj/item/clothing/head/roguetown/maidhead
	reqs = list(/obj/item/natural/cloth = 1, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_menacing_executioner
	name = "executioners hood"
	result = /obj/item/clothing/head/roguetown/menacing/executioner
	reqs = list(/obj/item/natural/cloth = 1, /obj/item/natural/fibers = 1)
	craftdiff = 1
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_nightcap
	name = "nitecap"
	result = /obj/item/clothing/head/roguetown/nightcap
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 1
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_nun_hood
	name = "nun hood"
	result = /obj/item/clothing/head/roguetown/nun_hood
	reqs = list(/obj/item/natural/cloth = 1, /obj/item/natural/fibers = 1)
	craftdiff = 1
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_onhelm_tw_d_horns
	name = "horns helmkleinod"
	result = /obj/item/clothing/head/roguetown/onhelm/tw_d_horns
	reqs = list(/obj/item/natural/cloth = 1, /obj/item/natural/fibers = 1)
	craftdiff = 1
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_roguehood_bishop
	name = "bishop hood"
	result = /obj/item/clothing/head/roguetown/roguehood/bishop
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/head_roguetown_roguehood_burgerhood
	name = "noble hood"
	result = /obj/item/clothing/head/roguetown/roguehood/burgerhood
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/silk = 2)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_roningasa
	name = "roningasa"
	result = /obj/item/clothing/head/roguetown/roningasa
	reqs = list(/obj/item/natural/fibers = 3)
	craftdiff = 1
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_sandogasa
	name = "sandogasa"
	result = /obj/item/clothing/head/roguetown/sandogasa
	reqs = list(/obj/item/natural/fibers = 3)
	craftdiff = 1
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_stewardtophat
	name = "top hat"
	result = /obj/item/clothing/head/roguetown/stewardtophat
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/head_roguetown_tiyon
	name = "tiyon"
	result = /obj/item/clothing/head/roguetown/tiyon
	reqs = list(/obj/item/natural/cloth = 2)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 0
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_torioigasa
	name = "torioigasa"
	result = /obj/item/clothing/head/roguetown/torioigasa
	reqs = list(/obj/item/natural/fibers = 3)
	craftdiff = 1
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_elven_hat
	name = "elven burka"
	result = /obj/item/clothing/head/roguetown/elven_hat
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/head_roguetown_hammerhold_hat
	name = "kokoshnik"
	result = /obj/item/clothing/head/roguetown/hammerhold_hat
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/head_roguetown_hammerhold_hat_peasant
	name = "hammerhold hat"
	result = /obj/item/clothing/head/roguetown/hammerhold_hat/peasant
	reqs = list(/obj/item/natural/cloth = 1, /obj/item/natural/fibers = 1)
	craftdiff = 1
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/head_roguetown_veiledhat
	name = "veiled hat"
	result = /obj/item/clothing/head/roguetown/veiledhat
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/mask_rogue_blindfold_psydon
	name = "blessed blindfold"
	result = /obj/item/clothing/mask/rogue/blindfold/psydon
	reqs = list(/obj/item/natural/cloth = 1, /obj/item/natural/fibers = 1)
	craftdiff = 1
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/mask_rogue_eyepatch_fake
	name = "eyepatch"
	result = /obj/item/clothing/mask/rogue/eyepatch/fake
	reqs = list(/obj/item/natural/cloth = 1, /obj/item/natural/fibers = 1)
	craftdiff = 1
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/mask_rogue_eyepatch_left_fake
	name = "eyepatch (fake)"
	result = /obj/item/clothing/mask/rogue/eyepatch/left/fake
	reqs = list(/obj/item/natural/cloth = 1, /obj/item/natural/fibers = 1)
	craftdiff = 1
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/mask_rogue_faceveil
	name = "simple veil"
	result = /obj/item/clothing/mask/rogue/faceveil
	reqs = list(/obj/item/natural/cloth = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 0
	display_category = ITEM_CAT_CLOTH_MASK

/datum/crafting_recipe/roguetown/sewing/mask_rogue_physician_feld
	name = "feldsher's mask"
	result = /obj/item/clothing/mask/rogue/physician/feld
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/bouquet/calendula = 1, /obj/item/natural/bone = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 4
	display_category = ITEM_CAT_CLOTH_MASK

/datum/crafting_recipe/roguetown/sewing/mask_rogue_physician_phys
	name = "physicker's mask"
	result = /obj/item/clothing/mask/rogue/physician/phys
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/bouquet/calendula = 1, /obj/item/natural/bone = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_CLOTH_MASK

/datum/crafting_recipe/roguetown/sewing/mask_rogue_shepherd_shadowmask_spymaster
	name = "hand's halfmask"
	result = /obj/item/clothing/mask/rogue/shepherd/shadowmask/spymaster
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/neck_roguetown_collar_fur
	name = "fur collar"
	result = /obj/item/clothing/neck/roguetown/collar/fur
	reqs = list(/obj/item/natural/fur = 1, /obj/item/natural/fibers = 1)
	craftdiff = 1
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/neck_roguetown_cravat
	name = "cravat"
	result = /obj/item/clothing/neck/roguetown/cravat
	reqs = list(/obj/item/natural/cloth = 2)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/neck_roguetown_ruffle
	name = "ruffled collar"
	result = /obj/item/clothing/neck/roguetown/ruffle
	reqs = list(/obj/item/natural/cloth = 2)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_courtphysician
	name = "sanguine vest"
	result = /obj/item/clothing/suit/roguetown/shirt/courtphysician
	reqs = list( /obj/item/natural/silk = 3 )
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_courtphysician_female
	name = "sanguine blouse"
	result = /obj/item/clothing/suit/roguetown/shirt/courtphysician/female
	reqs = list( /obj/item/natural/silk = 3 )
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_desertbra
	name = "desert bra"
	result = /obj/item/clothing/suit/roguetown/shirt/desertbra
	reqs = list(/obj/item/natural/fibers = 5)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_dress_blue
	name = "light blue dress"
	result = /obj/item/clothing/suit/roguetown/shirt/dress/blue
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 4
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_dress_etrdress
	name = "low-cut dress"
	result = /obj/item/clothing/suit/roguetown/shirt/dress/etrdress
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_dress_etrdress2
	name = "embroidered dress"
	result = /obj/item/clothing/suit/roguetown/shirt/dress/etrdress2
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_dress_etrdress3
	name = "strapless gown"
	result = /obj/item/clothing/suit/roguetown/shirt/dress/etrdress3
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_dress_green
	name = "light green dress"
	result = /obj/item/clothing/suit/roguetown/shirt/dress/green
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 4
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_dress_maidfancy
	name = "valorian maid dress"
	result = /obj/item/clothing/suit/roguetown/shirt/dress/maidfancy
	reqs = list( /obj/item/natural/cloth = 3, /obj/item/natural/fibers = 2 )
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_dress_nightgown
	name = "nightgown"
	result = /obj/item/clothing/suit/roguetown/shirt/dress/nightgown
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_dress_saree
	name = "saree"
	result = /obj/item/clothing/suit/roguetown/shirt/dress/saree
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 4
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_dress_silkdress_bishop
	name = "bishop's cassock"
	result = /obj/item/clothing/suit/roguetown/shirt/dress/silkdress/bishop
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_dress_tavern
	name = "tavern dress"
	result = /obj/item/clothing/suit/roguetown/shirt/dress/tavern
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 4
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_explorer
	name = "explorer's vest"
	result = /obj/item/clothing/suit/roguetown/shirt/explorer
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_fancyjacket
	name = "fancy jacket"
	result = /obj/item/clothing/suit/roguetown/shirt/fancyjacket
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_fancyjacket_triumph_padded
	name = "dark jacket"
	result = /obj/item/clothing/suit/roguetown/shirt/fancyjacket/triumph_padded
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_haori
	name = "haori"
	result = /obj/item/clothing/suit/roguetown/shirt/haori
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_kamishimo
	name = "kamishimo"
	result = /obj/item/clothing/suit/roguetown/shirt/kamishimo
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_kazengun_jacket
	name = "kazengun jacket"
	result = /obj/item/clothing/suit/roguetown/shirt/kazengun_jacket
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_kimono
	name = "kimono"
	result = /obj/item/clothing/suit/roguetown/shirt/kimono
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_kimono2
	name = "long sleeved kimono"
	result = /obj/item/clothing/suit/roguetown/shirt/kimono2
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_robe_abyssor_leader
	name = "sylveric robe"
	result = /obj/item/clothing/suit/roguetown/shirt/robe/abyssor_leader
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_robe_abyssor_painter
	name = "rainfall robe"
	result = /obj/item/clothing/suit/roguetown/shirt/robe/abyssor_painter
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_robe_abyssor_painter_sea
	name = "sea robe"
	result = /obj/item/clothing/suit/roguetown/shirt/robe/abyssor_painter_sea
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_robe_bared
	name = "bared robe"
	result = /obj/item/clothing/suit/roguetown/shirt/robe/bared
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_robe_eora_resprite
	name = "eoran robe"
	result = /obj/item/clothing/suit/roguetown/shirt/robe/eora/resprite
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_robe_eora_resprite_pink
	name = "eoran robe (pink)"
	result = /obj/item/clothing/suit/roguetown/shirt/robe/eora/resprite/pink
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_robe_hag
	name = "hedge robe"
	result = /obj/item/clothing/suit/roguetown/shirt/robe/hag
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_robe_leopard
	name = "leopard robe"
	result = /obj/item/clothing/suit/roguetown/shirt/robe/leopard
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 4
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_robe_leopard_alt
	name = "open leopard robe"
	result = /obj/item/clothing/suit/roguetown/shirt/robe/leopard/alt
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_robe_nun_dress
	name = "nun dress"
	result = /obj/item/clothing/suit/roguetown/shirt/robe/nun_dress
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_silkbra
	name = "giltsilk bra"
	result = /obj/item/clothing/suit/roguetown/shirt/silkbra
	reqs = list(/obj/item/natural/silk = 5)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 6
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_elven
	name = "elven suit"
	result = /obj/item/clothing/suit/roguetown/shirt/elven
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_elven_coat
	name = "elven coat"
	result = /obj/item/clothing/suit/roguetown/shirt/elven/coat
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_elven_coat_alt
	name = "elven furcoat"
	result = /obj/item/clothing/suit/roguetown/shirt/elven/coat/alt
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_hammerhold
	name = "hammerhold shirt"
	result = /obj/item/clothing/suit/roguetown/shirt/hammerhold
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_hammerhold_coat
	name = "noble coat"
	result = /obj/item/clothing/suit/roguetown/shirt/hammerhold/coat
	reqs = list(/obj/item/natural/silk = 2, /obj/item/natural/cloth = 1)
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_FINE

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_undershirt_etrdoublet
	name = "doublet"
	result = /obj/item/clothing/suit/roguetown/shirt/undershirt/etrdoublet
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/suit_roguetown_shirt_yoroihitatare
	name = "yoroihitatare"
	result = /obj/item/clothing/suit/roguetown/shirt/yoroihitatare
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/under_roguetown_loincloth_deprived
	name = "large loincloth"
	result = /obj/item/clothing/under/roguetown/loincloth/deprived
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/fibers = 1)
	craftdiff = 2
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/under_roguetown_skirt_courtphysician
	name = "sanguine skirt"
	result = /obj/item/clothing/under/roguetown/skirt/courtphysician
	reqs = list( /obj/item/natural/silk = 3 )
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 3
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/under_roguetown_skirt_desert
	name = "desert skirt"
	result = /obj/item/clothing/under/roguetown/skirt/desert
	reqs = list(/obj/item/natural/cloth = 1, /obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 4
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/under_roguetown_skirt_formal
	name = "knee-high skirt"
	result = /obj/item/clothing/under/roguetown/skirt/formal
	reqs = list(/obj/item/natural/cloth = 1, /obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 4
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/under_roguetown_skirt_short
	name = "short skirt"
	result = /obj/item/clothing/under/roguetown/skirt/short
	reqs = list(/obj/item/natural/cloth = 1, /obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 4
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/under_roguetown_tights_dhoti
	name = "dhoti"
	result = /obj/item/clothing/under/roguetown/tights/dhoti
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 4
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/under_roguetown_tights_hose
	name = "cloth hosen"
	result = /obj/item/clothing/under/roguetown/tights/hose
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 1
	display_category = ITEM_CAT_GARMENT_COMMON

/datum/crafting_recipe/roguetown/sewing/belt_rogue_leather_battleskirt_loincloth
	name = "cloth loincloth"
	result = /obj/item/storage/belt/rogue/leather/battleskirt/loincloth
	reqs = list( /obj/item/natural/cloth = 3, /obj/item/natural/hide/cured = 1 )
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2
	display_category = ITEM_CAT_ARMOR_BELTS

/datum/crafting_recipe/roguetown/sewing/belt_rogue_leather_beltshawl
	name = "belt shawl"
	result = /obj/item/storage/belt/rogue/leather/beltshawl
	reqs = list( /obj/item/natural/cloth = 3 )
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2
	display_category = ITEM_CAT_ARMOR_BELTS

/datum/crafting_recipe/roguetown/sewing/belt_rogue_leather_sash_maid
	name = "cloth sash"
	result = /obj/item/storage/belt/rogue/leather/sash/maid
	reqs = list(/obj/item/natural/cloth = 1, /obj/item/natural/fibers = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2
	display_category = ITEM_CAT_ARMOR_BELTS

/datum/crafting_recipe/roguetown/sewing/pillow
	name = "small pillow"
	result = /obj/item/pillow
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/feather = 1)
	craftdiff = 2
	display_category = ITEM_CAT_DECORATION

/datum/crafting_recipe/roguetown/sewing/pillow/red
	name = "small pillow (red)"
	result = /obj/item/pillow/red

/datum/crafting_recipe/roguetown/sewing/pillow/red/regal
	name = "small pillow (regal red)"
	result = /obj/item/pillow/red/regal
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/feather = 2, /obj/item/alch/golddust = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/pillow/blue
	name = "small pillow (blue)"
	result = /obj/item/pillow/blue

/datum/crafting_recipe/roguetown/sewing/pillow/blue/regal
	name = "small pillow (regal blue)"
	result = /obj/item/pillow/blue/regal
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/feather = 2, /obj/item/alch/golddust = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/pillow/cyan
	name = "small pillow (cyan)"
	result = /obj/item/pillow/cyan

/datum/crafting_recipe/roguetown/sewing/pillow/cyan/regal
	name = "small pillow (regal cyan)"
	result = /obj/item/pillow/cyan/regal
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/feather = 2, /obj/item/alch/golddust = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/pillow/purple
	name = "small pillow (purple)"
	result = /obj/item/pillow/purple

/datum/crafting_recipe/roguetown/sewing/pillow/purple/regal
	name = "small pillow (regal purple)"
	result = /obj/item/pillow/purple/regal
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/feather = 2, /obj/item/alch/golddust = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/pillow/navy
	name = "small pillow (navy)"
	result = /obj/item/pillow/navy

/datum/crafting_recipe/roguetown/sewing/pillow/navy/regal
	name = "small pillow (regal navy)"
	result = /obj/item/pillow/navy/regal
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/feather = 2, /obj/item/alch/golddust = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/pillow/orange
	name = "small pillow (orange)"
	result = /obj/item/pillow/orange

/datum/crafting_recipe/roguetown/sewing/pillow/orange/regal
	name = "small pillow (regal orange)"
	result = /obj/item/pillow/orange/regal
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/feather = 2, /obj/item/alch/golddust = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/pillow/medium
	name = "hefty pillow"
	result = /obj/item/pillow/medium
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/feather = 1)

/datum/crafting_recipe/roguetown/sewing/pillow/medium/red
	name = "hefty pillow (red)"
	result = /obj/item/pillow/medium/red

/datum/crafting_recipe/roguetown/sewing/pillow/medium/red/regal
	name = "hefty pillow (regal red)"
	result = /obj/item/pillow/medium/red/regal
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/feather = 3, /obj/item/alch/golddust = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/pillow/medium/blue
	name = "hefty pillow (blue)"
	result = /obj/item/pillow/medium/blue

/datum/crafting_recipe/roguetown/sewing/pillow/medium/blue/regal
	name = "hefty pillow (regal blue)"
	result = /obj/item/pillow/medium/blue/regal
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/feather = 3, /obj/item/alch/golddust = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/pillow/medium/cyan
	name = "hefty pillow (cyan)"
	result = /obj/item/pillow/medium/cyan

/datum/crafting_recipe/roguetown/sewing/pillow/medium/cyan/regal
	name = "hefty pillow (regal cyan)"
	result = /obj/item/pillow/medium/cyan/regal
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/feather = 3, /obj/item/alch/golddust = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/pillow/medium/purple
	name = "hefty pillow (purple)"
	result = /obj/item/pillow/medium/purple

/datum/crafting_recipe/roguetown/sewing/pillow/medium/purple/regal
	name = "hefty pillow (regal purple)"
	result = /obj/item/pillow/medium/purple/regal
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/feather = 3, /obj/item/alch/golddust = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/pillow/medium/navy
	name = "hefty pillow (navy)"
	result = /obj/item/pillow/medium/navy

/datum/crafting_recipe/roguetown/sewing/pillow/medium/navy/regal
	name = "hefty pillow (regal navy)"
	result = /obj/item/pillow/medium/navy/regal
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/feather = 3, /obj/item/alch/golddust = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/pillow/medium/orange
	name = "hefty pillow (orange)"
	result = /obj/item/pillow/medium/orange

/datum/crafting_recipe/roguetown/sewing/pillow/medium/orange/regal
	name = "hefty pillow (regal orange)"
	result = /obj/item/pillow/medium/orange/regal
	reqs = list(/obj/item/natural/cloth = 3, /obj/item/natural/feather = 3, /obj/item/alch/golddust = 2)
	craftdiff = 3
