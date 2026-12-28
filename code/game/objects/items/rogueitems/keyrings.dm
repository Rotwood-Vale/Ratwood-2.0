/////////////////// KEYRING ////////////////////

/obj/item/storage/keyring
	name = "keyring"
	desc = "Will help you organize your keys."
	icon_state = "keyring0"
	icon = 'icons/roguetown/items/keys.dmi'
	lefthand_file = 'icons/mob/inhands/misc/food_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/food_righthand.dmi'
	w_class = WEIGHT_CLASS_TINY
	dropshrink = 0.85
	throwforce = 0
	var/list/keys = list()
	slot_flags = ITEM_SLOT_HIP|ITEM_SLOT_NECK|ITEM_SLOT_MOUTH|ITEM_SLOT_WRISTS
	drop_sound = 'sound/foley/dropsound/chain_drop.ogg'
	anvilrepair = /datum/skill/craft/blacksmithing
	resistance_flags = FIRE_PROOF
	experimental_inhand = FALSE
	component_type = /datum/component/storage/concrete/roguetown/keyring

/obj/item/storage/keyring/show_examine_hover_tooltip()
	return FALSE

/obj/item/storage/keyring/Initialize(mapload)
	. = ..()
	for(var/X in keys)
		var/obj/item/new_item = new X(loc)
		if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, new_item, null, TRUE, TRUE))
			qdel(new_item)

	update_icon()
	update_desc()

/obj/item/storage/keyring/attack_right(mob/user)
	var/datum/component/storage/CP = GetComponent(/datum/component/storage)
	if(CP)
		CP.rmb_show(user)
		return TRUE

/obj/item/storage/keyring/update_icon()
	..()
	switch(contents.len)
		if(0)
			icon_state = "keyring0"
		if(1)
			icon_state = "keyring1"
		if(2)
			icon_state = "keyring2"
		if(3)
			icon_state = "keyring3"
		if(4)
			icon_state = "keyring4"
		else
			icon_state = "keyring5"

/obj/item/storage/keyring/proc/update_desc()
	if(contents.len)
		desc = span_info("Holds \Roman[contents.len] item\s, including:")
		for(var/obj/item/I in contents)
			desc += span_info("\n- [I.name ? "A [I.name]." : "\tAn unknown item."]")
	else
		desc = ""

/obj/item/storage/keyring/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	playsound(src, "sound/items/gems (1).ogg", 100, FALSE)
	update_desc()

/obj/item/storage/keyring/Exited(atom/movable/gone, direction)
	. = ..()

/obj/item/storage/keyring/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.4,
"sx" = -6,
"sy" = -3,
"nx" = 13,
"ny" = -3,
"wx" = -2,
"wy" = -3,
"ex" = 4,
"ey" = -5,
"northabove" = 0,
"southabove" = 1,
"eastabove" = 1,
"westabove" = 0,
"nturn" = 15,
"sturn" = 0,
"wturn" = 0,
"eturn" = 39,
"nflip" = 8,
"sflip" = 0,
"wflip" = 0,
"eflip" = 8)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/////////////////// LOCKPICKRING ////////////////////

/obj/item/lockpickring
	name = "lockpickring"
	desc = "A piece of bent wire to store lockpicking tools. Too bulky for fine work."
	icon_state = "pickring0"
	icon = 'icons/roguetown/items/keys.dmi'
	lefthand_file = 'icons/mob/inhands/misc/food_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/food_righthand.dmi'
	w_class = WEIGHT_CLASS_TINY
	throwforce = 0
	var/list/picks = list()
	slot_flags = ITEM_SLOT_HIP|ITEM_SLOT_NECK|ITEM_SLOT_MOUTH|ITEM_SLOT_WRISTS
	experimental_inhand = FALSE
	dropshrink = 0.7

/obj/item/lockpickring/Initialize(mapload)
	. = ..()
	if(picks.len)
		for(var/X in picks)
			addtoring(new X())
			picks -= X
	update_icon()

/obj/item/lockpickring/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.4,
"sx" = -6,
"sy" = -3,
"nx" = 13,
"ny" = -3,
"wx" = -2,
"wy" = -3,
"ex" = 4,
"ey" = -5,
"northabove" = 0,
"southabove" = 1,
"eastabove" = 1,
"westabove" = 0,
"nturn" = 15,
"sturn" = 0,
"wturn" = 0,
"eturn" = 39,
"nflip" = 8,
"sflip" = 0,
"wflip" = 0,
"eflip" = 8)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/lockpickring/proc/addtoring(obj/item/I)
	if(!I || !istype(I))
		return 0
	I.loc = src
	picks += I
	update_icon()
	update_desc()

/obj/item/lockpickring/proc/removefromring(mob/user)
	if(!picks.len)
		return
	var/obj/item/lockpick/K = picks[picks.len]
	picks -= K
	K.loc = user.loc
	update_icon()
	update_desc()
	return K

/obj/item/lockpickring/attackby(obj/item/I, mob/user)
	if(istype(I,/obj/item/lockpick))
		if(picks.len >= 3)
			to_chat(user, "<span class='warning'>Too many lockpicks.</span>")
			return
		user.dropItemToGround(I)
		addtoring(I)
	else
		return ..()

/obj/item/lockpickring/attack_right(mob/user)
	if(picks.len)
		to_chat(user, "<span class='notice'>I steal a pick off the ring.</span>")
		var/obj/item/lockpick/K = removefromring(user)
		user.put_in_active_hand(K)

/obj/item/lockpickring/update_icon()
	..()
	if(!picks.len)
		icon_state = "pickring0"
		return
	if(picks.len >= 3)
		icon_state = "pickring3"
		return
	switch(picks.len)
		if(1)
			icon_state = "pickring1"
		if(2)
			icon_state = "pickring2"
		if(3)
			icon_state = "pickring3"

/obj/item/lockpickring/proc/update_desc()
	if(picks.len)
		desc = initial(desc)
		desc += "<span class='info'>\n\Roman [picks.len] lockpicks.</span>"
	else
		desc = initial(desc)

/obj/item/lockpickring/mundane
	picks = list(/obj/item/lockpick, /obj/item/lockpick, /obj/item/lockpick)

/obj/item/lockpickring/one
	picks = list(/obj/item/lockpick)

/obj/item/storage/keyring/sheriff
	keys = list(/obj/item/roguekey/sheriff, /obj/item/roguekey/dungeon, /obj/item/roguekey/garrison, /obj/item/roguekey/walls, /obj/item/roguekey/manor, /obj/item/roguekey/armory, /obj/item/roguekey/sergeant, /obj/item/roguekey/knight, /obj/item/seal/marshal)


/obj/item/storage/keyring/watchcaptain
	keys = list(/obj/item/roguekey/sheriff, /obj/item/roguekey/dungeon, /obj/item/roguekey/garrison, /obj/item/roguekey/walls, /obj/item/roguekey/manor, /obj/item/roguekey/armory, /obj/item/roguekey/sergeant, /obj/item/roguekey/knight, /obj/item/seal/watchcaptain)

/obj/item/storage/keyring/kcaptain
	keys = list(/obj/item/roguekey/sheriff, /obj/item/roguekey/dungeon, /obj/item/roguekey/garrison, /obj/item/roguekey/walls, /obj/item/roguekey/manor, /obj/item/roguekey/armory, /obj/item/roguekey/sergeant, /obj/item/roguekey/knight, /obj/item/seal/knight_captain)

/obj/item/storage/keyring/judge
	keys = list(/obj/item/roguekey/sheriff, /obj/item/roguekey/armory, /obj/item/roguekey/dungeon, /obj/item/roguekey/garrison, /obj/item/roguekey/walls, /obj/item/roguekey/manor, /obj/item/roguekey/sergeant)

/obj/item/storage/keyring/councillor
	keys = list(/obj/item/roguekey/sheriff, /obj/item/roguekey/dungeon, /obj/item/roguekey/garrison, /obj/item/roguekey/walls, /obj/item/roguekey/manor, /obj/item/seal/councillor)

/obj/item/storage/keyring/squire
	keys = list(/obj/item/roguekey/dungeon, /obj/item/roguekey/garrison, /obj/item/roguekey/walls, /obj/item/roguekey/manor, /obj/item/roguekey/armory) //don't need to be poor

/obj/item/storage/keyring/guard
	keys = list(/obj/item/roguekey/warden, /obj/item/roguekey/walls)

/obj/item/storage/keyring/guardcastle
	keys = list(/obj/item/roguekey/dungeon, /obj/item/roguekey/garrison, /obj/item/roguekey/walls, /obj/item/roguekey/manor, /obj/item/roguekey/armory)

/obj/item/storage/keyring/guardsergeant
	keys = list(/obj/item/roguekey/dungeon, /obj/item/roguekey/garrison, /obj/item/roguekey/warden, /obj/item/roguekey/walls, /obj/item/roguekey/manor, /obj/item/roguekey/armory, /obj/item/roguekey/sergeant)

/obj/item/storage/keyring/guardknight
	keys = list(/obj/item/roguekey/dungeon, /obj/item/roguekey/garrison, /obj/item/roguekey/walls, /obj/item/roguekey/manor, /obj/item/roguekey/armory, /obj/item/roguekey/knight)

/obj/item/storage/keyring/vtavern
	keys = list(/obj/item/roguekey/tavern/village, /obj/item/roguekey/roomvi/village, /obj/item/roguekey/roomv/village, /obj/item/roguekey/roomiv/village, /obj/item/roguekey/roomiii/village, /obj/item/roguekey/roomii/village, /obj/item/roguekey/roomi/village)

/obj/item/storage/keyring/gatemaster
	keys = list(/obj/item/roguekey/dungeon, /obj/item/roguekey/garrison, /obj/item/roguekey/walls, /obj/item/roguekey/manor, /obj/item/roguekey/armory)

/obj/item/storage/keyring/merchant
	keys = list(/obj/item/roguekey/shop, /obj/item/roguekey/merchant, /obj/item/seal/merchant)

/obj/item/storage/keyring/mguard
	keys = list(/obj/item/roguekey/dungeon, /obj/item/roguekey/garrison, /obj/item/roguekey/walls, /obj/item/roguekey/manor, /obj/item/roguekey/armory)

/obj/item/storage/keyring/mage
	keys = list(/obj/item/roguekey/manor, /obj/item/roguekey/tower, /obj/item/roguekey/mage)

/obj/item/storage/keyring/innkeep
	keys = list(/obj/item/roguekey/tavern, /obj/item/roguekey/tavernkeep, /obj/item/roguekey/roomhunt, /obj/item/roguekey/roomix, /obj/item/roguekey/roomviii, /obj/item/roguekey/roomvii, /obj/item/roguekey/roomvi, /obj/item/roguekey/roomv, /obj/item/roguekey/roomiv, /obj/item/roguekey/roomiii, /obj/item/roguekey/roomii, /obj/item/roguekey/roomi, /obj/item/roguekey/fancyroomi, /obj/item/roguekey/fancyroomii, /obj/item/roguekey/fancyroomiii, /obj/item/roguekey/fancyroomiv, /obj/item/roguekey/fancyroomv)

/obj/item/storage/keyring/innfancyi // 5 Keys
	name = "luxury room I keyring"
	keys = list(/obj/item/roguekey/fancyroomi, /obj/item/roguekey/fancyroomi, /obj/item/roguekey/fancyroomi, /obj/item/roguekey/fancyroomi, /obj/item/roguekey/fancyroomi)

/obj/item/storage/keyring/innfancyii
	name = "luxury room II keyring"
	keys = list(/obj/item/roguekey/fancyroomii, /obj/item/roguekey/fancyroomii, /obj/item/roguekey/fancyroomii, /obj/item/roguekey/fancyroomii, /obj/item/roguekey/fancyroomii)

/obj/item/storage/keyring/innfancyiii
	name = "luxury room III keyring"
	keys = list(/obj/item/roguekey/fancyroomiii, /obj/item/roguekey/fancyroomiii, /obj/item/roguekey/fancyroomiii, /obj/item/roguekey/fancyroomiii, /obj/item/roguekey/fancyroomiii)

/obj/item/storage/keyring/innfancyiv
	name = "luxury room IV keyring"
	keys = list(/obj/item/roguekey/fancyroomiv, /obj/item/roguekey/fancyroomiv, /obj/item/roguekey/fancyroomiv, /obj/item/roguekey/fancyroomiv, /obj/item/roguekey/fancyroomiv)

/obj/item/storage/keyring/innfancyv
	name = "luxury room V keyring"
	keys = list(/obj/item/roguekey/fancyroomv, /obj/item/roguekey/fancyroomv, /obj/item/roguekey/fancyroomv)

/obj/item/storage/keyring/innhunt // 5 keys
	name = "HUNT room keyring"
	keys = list(/obj/item/roguekey/roomhunt, /obj/item/roguekey/roomhunt, /obj/item/roguekey/roomhunt, /obj/item/roguekey/roomhunt, /obj/item/roguekey/roomhunt)


/obj/item/storage/keyring/priest
	keys = list(/obj/item/roguekey/priest, /obj/item/roguekey/church, /obj/item/roguekey/graveyard, /obj/item/seal/prelate)

/obj/item/storage/keyring/churchie
	keys = list(/obj/item/roguekey/church, /obj/item/roguekey/graveyard, /obj/item/roguekey/keeper)

/obj/item/storage/keyring/painter
	keys = list(/obj/item/roguekey/painter, /obj/item/roguekey/paintervault)

/obj/item/storage/keyring/painterleader
	keys = list(/obj/item/roguekey/painter, /obj/item/roguekey/paintervault, /obj/item/roguekey/painterleader)

/obj/item/storage/keyring/keeper
	keys = list(/obj/item/roguekey/keeper)

/obj/item/storage/keyring/puritan
	keys = list(/obj/item/roguekey/puritan, /obj/item/roguekey/inquisition)

/obj/item/storage/keyring/nightman
	keys = list(/obj/item/roguekey/nightman, /obj/item/roguekey/nightmaiden, /obj/item/seal/nightmaster)

/obj/item/storage/keyring/bathsi // 4 Keys
	name = "baths room I keyring"
	keys = list(/obj/item/roguekey/nightmaiden/rooms/i, /obj/item/roguekey/nightmaiden/rooms/i, /obj/item/roguekey/nightmaiden/rooms/i, /obj/item/roguekey/nightmaiden/rooms/i)

/obj/item/storage/keyring/bathsii
	name = "baths room II keyring"
	keys = list(/obj/item/roguekey/nightmaiden/rooms/ii, /obj/item/roguekey/nightmaiden/rooms/ii, /obj/item/roguekey/nightmaiden/rooms/ii, /obj/item/roguekey/nightmaiden/rooms/ii)

/obj/item/storage/keyring/bathsiii
	name = "baths room III keyring"
	keys = list(/obj/item/roguekey/nightmaiden/rooms/iii, /obj/item/roguekey/nightmaiden/rooms/iii, /obj/item/roguekey/nightmaiden/rooms/iii, /obj/item/roguekey/nightmaiden/rooms/iii)

/obj/item/storage/keyring/bathsiv
	name = "baths room IV keyring"
	keys = list(/obj/item/roguekey/nightmaiden/rooms/iv, /obj/item/roguekey/nightmaiden/rooms/iv, /obj/item/roguekey/nightmaiden/rooms/iv, /obj/item/roguekey/nightmaiden/rooms/iv)

/obj/item/storage/keyring/bathsv
	name = "baths room V keyring"
	keys = list(/obj/item/roguekey/nightmaiden/rooms/v, /obj/item/roguekey/nightmaiden/rooms/v, /obj/item/roguekey/nightmaiden/rooms/v, /obj/item/roguekey/nightmaiden/rooms/v)

/obj/item/storage/keyring/bathspunish
	name = "baths punishment room keyring"
	keys = list(/obj/item/roguekey/nightmaiden/rooms/punish, /obj/item/roguekey/nightmaiden/rooms/punish, /obj/item/roguekey/nightmaiden/rooms/punish, /obj/item/roguekey/nightmaiden/rooms/punish)

/obj/item/storage/keyring/bathssteam
	name = "baths steam room keyring"
	keys = list(/obj/item/roguekey/nightmaiden/rooms/steam, /obj/item/roguekey/nightmaiden/rooms/steam, /obj/item/roguekey/nightmaiden/rooms/steam, /obj/item/roguekey/nightmaiden/rooms/steam)

/obj/item/storage/keyring/hand
	keys = list(/obj/item/roguekey/hand, /obj/item/roguekey/steward, /obj/item/roguekey/tavern, /obj/item/roguekey/church, /obj/item/roguekey/walls, /obj/item/roguekey/dungeon, /obj/item/roguekey/garrison, /obj/item/roguekey/manor, /obj/item/roguekey/graveyard, /obj/item/roguekey/armory, /obj/item/roguekey/sergeant, /obj/item/roguekey/knight, /obj/item/roguekey/servant, /obj/item/seal/hand)

/obj/item/storage/keyring/steward
	keys = list(/obj/item/roguekey/steward, /obj/item/roguekey/garrison, /obj/item/roguekey/manor, /obj/item/roguekey/servant, /obj/item/seal/steward)

/obj/item/storage/keyring/dungeoneer
	keys = list(/obj/item/roguekey/dungeon, /obj/item/roguekey/garrison, /obj/item/roguekey/walls, /obj/item/roguekey/manor, /obj/item/roguekey/armory)

/obj/item/storage/keyring/servant
	keys = list(/obj/item/roguekey/manor, /obj/item/roguekey/garrison, /obj/item/roguekey/servant)

/obj/item/storage/keyring/archivist
	keys = list(/obj/item/roguekey/manor, /obj/item/roguekey/archive, /obj/item/roguekey/tower)

/obj/item/storage/keyring/physician
	keys = list(/obj/item/roguekey/manor, /obj/item/roguekey/garrison, /obj/item/roguekey/physician, /obj/item/roguekey/courtphysician, /obj/item/roguekey/keeper)

/obj/item/storage/keyring/royal
	keys = list(/obj/item/roguekey/manor, /obj/item/roguekey/royal, /obj/item/roguekey/garrison, /obj/item/roguekey/servant)

/obj/item/storage/keyring/lord
	keys = list(/obj/item/roguekey/hand, /obj/item/roguekey/steward, /obj/item/roguekey/tavern, /obj/item/roguekey/church, /obj/item/roguekey/walls, /obj/item/roguekey/dungeon, /obj/item/roguekey/garrison, /obj/item/roguekey/manor, /obj/item/roguekey/graveyard, /obj/item/roguekey/royal, /obj/item/roguekey/armory, /obj/item/roguekey/sergeant, /obj/item/roguekey/knight, /obj/item/roguekey/servant, /obj/item/seal/crown)

/obj/item/storage/keyring/heir
	keys = list(/obj/item/roguekey/manor, /obj/item/roguekey/heir, /obj/item/roguekey/garrison, /obj/item/roguekey/servant)

/obj/item/storage/keyring/heir/nerd
	keys = list(/obj/item/roguekey/manor, /obj/item/roguekey/heir, /obj/item/roguekey/garrison, /obj/item/roguekey/servant, /obj/item/roguekey/tower)

/obj/item/storage/keyring/manor/guestroom/i // 2 Guestroom Keys + 2 Manor Keys
	name = "Manor Guestroom I Keyring"
	keys = list(/obj/item/roguekey/manor/guestroom/i, /obj/item/roguekey/manor/guestroom/i, /obj/item/roguekey/manor, /obj/item/roguekey/manor)

/obj/item/storage/keyring/manor/guestroom/ii
	name = "Manor Guestroom II Keyring"
	keys = list(/obj/item/roguekey/manor/guestroom/ii, /obj/item/roguekey/manor/guestroom/ii, /obj/item/roguekey/manor, /obj/item/roguekey/manor)

/obj/item/storage/keyring/manor/guestroom/iii
	name = "Manor Guestroom III Keyring"
	keys = list(/obj/item/roguekey/manor/guestroom/iii, /obj/item/roguekey/manor/guestroom/iii, /obj/item/roguekey/manor, /obj/item/roguekey/manor)

/obj/item/storage/keyring/manor/counsilroom/i // 2 Counsilroom Keys
	name = "Counsillor's Room I Keyring"
	keys = list(/obj/item/roguekey/manor/counsilroom/i, /obj/item/roguekey/manor/counsilroom/i)

/obj/item/storage/keyring/manor/counsilroom/ii // 2 Counsilroom Keys
	name = "Counsillor's Room II Keyring"
	keys = list(/obj/item/roguekey/manor/counsilroom/ii, /obj/item/roguekey/manor/counsilroom/ii)

/obj/item/storage/keyring/manor/counsilroom/iii // 2 Counsilroom Keys
	name = "Counsillor's Room III Keyring"
	keys = list(/obj/item/roguekey/manor/counsilroom/iii, /obj/item/roguekey/manor/counsilroom/iii)

/obj/item/storage/keyring/mageapprentice
	keys = list(/obj/item/roguekey/manor, /obj/item/roguekey/tower)

/obj/item/storage/keyring/soilson
	keys = list(/obj/item/roguekey/farm, /obj/item/roguekey/apartments/stable1, /obj/item/roguekey/apartments/stable2)

/obj/item/storage/keyring/guildmaster
	keys = list(/obj/item/roguekey/crafterguild, /obj/item/roguekey/tailor, /obj/item/roguekey/craftermaster, /obj/item/seal/guildmaster)

/obj/item/storage/keyring/tailor
	keys = list(/obj/item/roguekey/crafterguild, /obj/item/roguekey/tailor)

/obj/item/storage/keyring/vampire
	keys = list(/obj/item/roguekey/vampire, /obj/item/roguekey/vampire/guest, /obj/item/roguekey/vampire/maid)

/obj/item/storage/keyring/wardenmaster
	keys = list(/obj/item/roguekey/sheriff, /obj/item/roguekey/dungeon, /obj/item/roguekey/garrison, /obj/item/roguekey/walls, /obj/item/roguekey/manor, /obj/item/roguekey/armory, /obj/item/roguekey/sergeant, /obj/item/roguekey/warden, /obj/item/seal/master_warden)

/obj/item/storage/keyring/baron_manor/servant
	name = "baron's servant keyring"
	desc = "A keyring engraved with humble designs borrowed from the Baron of Lowtown's coat of arms. Issued to the baron's household staff."
	keys = list(/obj/item/roguekey/baron, /obj/item/roguekey/baronguest, /obj/item/roguekey/baronservant)

/obj/item/storage/keyring/baron_manor/retainer
	name = "baron's retainer keyring"
	desc = "A keyring engraved with martial designs borrowed from the Baron of Lowtown's coat of arms. Issued to the close protection and armsmen of the baron."
	keys = list(/obj/item/roguekey/baron, /obj/item/roguekey/baronguest, /obj/item/roguekey/baronretainer, /obj/item/roguekey/barondungeon, /obj/item/roguekey/warden, /obj/item/roguekey/walls, /obj/item/roguekey/slaverdungeon, /obj/item/roguekey/slaverpillory, /obj/item/roguekey/slaverhouse)

/obj/item/storage/keyring/baron_manor/baron
	name = "baron's keyring"
	desc = "A keyring engraved with lordly designs borrowed from the Baron of Lowtown's coat of arms. The personal keyring of the baron."
	keys = list(/obj/item/roguekey/baron, /obj/item/roguekey/baronguest, /obj/item/roguekey/baronservant, /obj/item/roguekey/baronretainer, /obj/item/roguekey/barondungeon, /obj/item/roguekey/warden, /obj/item/roguekey/walls, /obj/item/roguekey/slaverdungeon, /obj/item/roguekey/slaverpillory, /obj/item/roguekey/slaverhouse, /obj/item/roguekey/manor, /obj/item/inqarticles/tallowpot/prefilled/soft, /obj/item/seal/baron)

/obj/item/storage/keyring/baron_manor/spares
	name = "baron's spare keyring"
	desc = "A keyring engraved with repetitive designs borrowed from the Baron of Lowtown's coat of arms. The entrusted holder of the baron's spare house keys."
	keys = list(/obj/item/roguekey/baron, /obj/item/roguekey/baron, /obj/item/roguekey/baron, /obj/item/roguekey/baron, /obj/item/roguekey/baron, /obj/item/roguekey/baron, /obj/item/roguekey/baronguest, /obj/item/roguekey/baronguest, /obj/item/roguekey/baronservant, /obj/item/roguekey/baronservant, /obj/item/roguekey/baronretainer, /obj/item/roguekey/baronretainer)

/obj/item/storage/keyring/tribalchief
	keys = list(/obj/item/roguekey/tribal, /obj/item/roguekey/tribalchief)

/obj/item/storage/keyring/rockhillslaver
	keys = list(/obj/item/roguekey/slaverdungeon, /obj/item/roguekey/slaverpillory, /obj/item/roguekey/slaverhouse)

/obj/item/storage/keyring/rockhillslaves
	keys = list(/obj/item/roguekey/slaverhouse)

/obj/item/storage/keyring/heartfeltlord
	keys = list(/obj/item/seal/heartfelt_lord, /obj/item/inqarticles/tallowpot)

/obj/item/storage/keyring/heartfelthand
	keys = list(/obj/item/seal/heartfelt_hand, /obj/item/inqarticles/tallowpot)

/obj/item/storage/keyring/grenzelhoftenvoy
	keys = list(/obj/item/seal/grenzelhoft_envoy, /obj/item/inqarticles/tallowpot)

/obj/item/storage/keyring/zybantineenvoy
	keys = list(/obj/item/seal/zybantine_envoy, /obj/item/inqarticles/tallowpot)

/obj/item/storage/keyring/otavanenvoy
	keys = list(/obj/item/seal/otavan_envoy, /obj/item/inqarticles/tallowpot)

/obj/item/storage/keyring/czwartekilord
	keys = list(/obj/item/seal/czwarteki_lord, /obj/item/inqarticles/tallowpot)
