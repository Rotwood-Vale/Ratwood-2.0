/obj/item/storage/belt/rogue/pouch
	name = "pouch"
	desc = "A small sack with a drawstring that allows it to be worn around the neck. Or at the hips, provided you have a belt."
	icon = 'icons/roguetown/clothing/storage.dmi'
	mob_overlay_icon = null
	icon_state = "pouch"
	item_state = "pouch"
	slot_flags = ITEM_SLOT_HIP|ITEM_SLOT_NECK|ITEM_SLOT_CLOAK
	w_class = WEIGHT_CLASS_NORMAL
	attack_verb = list("whips", "lashes")
	max_integrity = 300
	equip_sound = 'sound/blank.ogg'
	content_overlays = FALSE
	bloody_icon_state = "bodyblood"
	sewrepair = TRUE
	resistance_flags = FIRE_PROOF
	grid_height = 64
	grid_width = 32
	component_type = /datum/component/storage/concrete/roguetown/coin_pouch
	salvage_amount = 1
	salvage_result = /obj/item/natural/fibers

/obj/item/storage/belt/rogue/pouch/update_icon_state()
	if(length(contents))
		icon_state = "pouch"
		item_state = "pouch"
	else
		icon_state = "pouch_e"
		item_state = "pouch_e"

/obj/item/storage/belt/rogue/pouch/coins/poor/Initialize(mapload)
	. = ..()
	var/obj/item/roguecoin/copper/pile/H = new(loc)
	if(istype(H))
		if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, H, null, TRUE, TRUE))
			qdel(H)
	if(prob(50))
		H = new(loc)
		if(istype(H))
			if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, H, null, TRUE, TRUE))
				qdel(H)

/obj/item/storage/belt/rogue/pouch/coins/mid/Initialize(mapload)
	. = ..()
	var/obj/item/roguecoin/silver/pile/H = new(loc)
	if(istype(H))
		if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, H, null, TRUE, TRUE))
			qdel(H)
	var/obj/item/roguecoin/copper/pile/C = new(loc)
	if(istype(C))
		if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, C, null, TRUE, TRUE))
			qdel(C)

/obj/item/storage/belt/rogue/pouch/coins/rich/Initialize(mapload)
	. = ..()
	var/obj/item/roguecoin/silver/pile/H = new(loc)
	if(istype(H))
		if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, H, null, TRUE, TRUE))
			qdel(H)
	if(prob(50))
		H = new(loc)
		if(istype(H))
			if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, H, null, TRUE, TRUE))
				qdel(H)
	var/obj/item/roguecoin/gold/pile/G = new(loc)
	if(istype(G))
		if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, G, null, TRUE, TRUE))
			qdel(G)
	if(prob(50))
		G = new(loc)
		if(istype(G))
			if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, G, null, TRUE, TRUE))
				qdel(G)

/obj/item/storage/belt/rogue/pouch/coins/veryrich/Initialize(mapload)
	. = ..()
	var/obj/item/roguecoin/gold/pile/H = new(loc)
	if(istype(H))
		if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, H, null, TRUE, TRUE))
			qdel(H)
	H = new(loc)
	if(istype(H))
		if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, H, null, TRUE, TRUE))
			qdel(H)
	if(prob(50))
		H = new(loc)
		if(istype(H))
			if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, H, null, TRUE, TRUE))
				qdel(H)

/obj/item/storage/belt/rogue/pouch/coins/ultrarich/Initialize(mapload)
	. = ..()
	var/obj/item/roguecoin/gold/pile/max/max_gold_pile = new(loc)
	if(istype(max_gold_pile))
		if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, max_gold_pile, null, TRUE, TRUE))
			qdel(max_gold_pile)
	max_gold_pile = new(loc)
	if(istype(max_gold_pile))
		if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, max_gold_pile, null, TRUE, TRUE))
			qdel(max_gold_pile)
	var/obj/item/roguecoin/gold/pile/random_gold_pile = new(loc)
	if(istype(random_gold_pile))
		if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, random_gold_pile, null, TRUE, TRUE))
			qdel(random_gold_pile)
	if(prob(50))
		random_gold_pile = new(loc)
		if(istype(random_gold_pile))
			if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, random_gold_pile, null, TRUE, TRUE))
				qdel(random_gold_pile)

/obj/item/storage/belt/rogue/pouch/coins/max/Initialize(mapload)
	. = ..()
	for (var/i = 0, i < 4, i++)
		var/obj/item/roguecoin/gold/pile/max/max_gold_pile = new(loc)
		if(istype(max_gold_pile))
			if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, max_gold_pile, null, TRUE, TRUE))
				qdel(max_gold_pile)


/obj/item/storage/belt/rogue/pouch/coins/virtuepouch/Initialize(mapload)
	. = ..()
	var/obj/item/roguecoin/gold/virtuepile/H = new(loc)
	if(istype(H))
		if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, H, null, TRUE, TRUE))
			qdel(H)

/obj/item/storage/belt/rogue/pouch/coins/shrewdpouch/Initialize(mapload)
	. = ..()
	var/obj/item/roguecoin/gold/virtuepile/shrewd/shrewd_pile = new(loc)
	if(istype(shrewd_pile))
		if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, shrewd_pile, null, TRUE, TRUE))
			qdel(shrewd_pile)

/obj/item/storage/belt/rogue/pouch/coins/readyuppouch/Initialize(mapload)
	. = ..()
	var/obj/item/roguecoin/silver/pile/readyuppile/H = new(loc)
	if(istype(H))
		if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, H, null, TRUE, TRUE))
			qdel(H)

/obj/item/storage/belt/rogue/pouch/coins/gilbranze/Initialize(mapload)
	. = ..()
	var/obj/item/roguecoin/gilbranze/pile/H = new(loc)
	if(istype(H))
		if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, H, null, TRUE, TRUE))
			qdel(H)

/obj/item/storage/belt/rogue/pouch/food/PopulateContents()
	new /obj/effect/spawner/lootdrop/roguetown/dungeon/food(src)

/obj/item/storage/belt/rogue/pouch/treasure/PopulateContents()
	new /obj/effect/spawner/lootdrop/mobtreasure(src)
	new /obj/item/reagent_containers/food/snacks/rogue/crackerscooked(src)

/obj/item/storage/belt/rogue/pouch/healing

/obj/item/storage/belt/rogue/pouch/healing/PopulateContents()
	new /obj/item/reagent_containers/glass/bottle/alchemical/healthpot(src)
	new /obj/item/reagent_containers/glass/bottle/alchemical/healthpot(src)
	new /obj/item/needle(src)

/obj/item/storage/belt/rogue/pouch/alchemy

/obj/item/storage/belt/rogue/pouch/alchemy/PopulateContents()
	new /obj/item/reagent_containers/glass/bottle/alchemical(src)
	new /obj/item/reagent_containers/glass/bottle/alchemical(src)
	new /obj/item/reagent_containers/glass/bottle/alchemical(src)
	new /obj/item/needle(src)

/obj/item/storage/belt/rogue/pouch/zigarrete
	name = "zig box"
	desc = "Used to hold someone's zigs and flints."
	icon_state = "smokebox"
	item_state = "smokebox"
	component_type = /datum/component/storage/concrete/grid/zigbox

/obj/item/storage/belt/rogue/pouch/zigarrete/nicotine/PopulateContents()
	new /obj/item/clothing/mask/cigarette/rollie/nicotine(src)
	new /obj/item/clothing/mask/cigarette/rollie/nicotine(src)
	new /obj/item/clothing/mask/cigarette/rollie/nicotine(src)
	new /obj/item/clothing/mask/cigarette/rollie/nicotine(src)
	new /obj/item/clothing/mask/cigarette/rollie/nicotine(src)
	new /obj/item/clothing/mask/cigarette/rollie/nicotine(src)

/obj/item/storage/belt/rogue/pouch/zigarrete/trippy/PopulateContents()
	new /obj/item/clothing/mask/cigarette/rollie/trippy(src)
	new /obj/item/clothing/mask/cigarette/rollie/trippy(src)
	new /obj/item/clothing/mask/cigarette/rollie/trippy(src)
	new /obj/item/clothing/mask/cigarette/rollie/trippy(src)
	new /obj/item/clothing/mask/cigarette/rollie/trippy(src)
	new /obj/item/clothing/mask/cigarette/rollie/trippy(src)

/obj/item/storage/belt/rogue/pouch/treasure/lucky/PopulateContents()
	new /obj/effect/spawner/lootdrop/mobtreasure/lucky(src)
