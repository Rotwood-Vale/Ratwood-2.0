// Shared scroll state must be declared before any procs use it.
/obj/item/paper/scroll
	var/open = FALSE
	name = "scroll"
	icon_state = "scroll"
	slot_flags = null
	dropshrink = 0.6
	firefuel = 30 SECONDS
	sellprice = 2
	textper = 108
	maxlen = 5000
	throw_range = 3
	open_empty_icon_state = "scroll"
	open_written_icon_state = "scrollwrite"
	folded_icon_state = "scroll_folded"
	sealed_icon_state = "scroll_sealed"
	sealed_tint_icon_state = "scroll_sealed_tint"

// Only show the 'Read' prompt if the scroll is open and has info
/obj/item/paper/scroll/examine(mob/user)
	. = ..()
	if(!isobserver(user) || !IsAdminGhost(user))
		if(info && open)
			. += "<a href='?src=[REF(src)];read=1'>Read</a>"

/obj/item/paper/scroll/attackby(obj/item/P, mob/living/carbon/human/user, params)
	if(istype(P, /obj/item/natural/thorn) || istype(P, /obj/item/natural/feather))
		if(!open)
			to_chat(user, span_warning("Open me."))
			return
	if(P.get_sharpness())
		to_chat(user, span_warning("[user] tears [src]."))
		new /obj/item/paper(get_turf(src))
		new /obj/item/paper(get_turf(src))
		qdel(src)
		return
	..()

/obj/item/paper/scroll/getonmobprop(tag)
	. = ..()
	if(tag)
		if(open)
			switch(tag)
				if("gen")
					return list("shrink" = 0.3,"sx" = 0,"sy" = -1,"nx" = 13,"ny" = -1,"wx" = 4,"wy" = 0,"ex" = 7,"ey" = -1,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 2,"sflip" = 0,"wflip" = 0,"eflip" = 8)
				if("onbelt")
					return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)
		else
			switch(tag)
				if("gen")
					return list("shrink" = 0.4,"sx" = 0,"sy" = 0,"nx" = 13,"ny" = 1,"wx" = 0,"wy" = 2,"ex" = 5,"ey" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 63,"wturn" = -27,"eturn" = 63,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0)
				if("onbelt")
					return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/paper/scroll/attack_self(mob/user)
	if(mailer)
		user.visible_message(span_notice("[user] opens the missive from [mailer]."))
		mailer = null
		mailedto = null
		update_icon()
		return
	if(seal_label && !seal_broken)
		seal_broken = TRUE
		update_icon_state()
		to_chat(user, span_notice("I break the wax seal on [src]."))
		return
	if(!open)
		attack_right(user)
		return
	..()
	user.update_inv_hands()

/obj/item/paper/scroll/rmb_self(mob/user)
	attack_right(user)
	return

/obj/item/paper/scroll/attack_right(mob/user)
	if(seal_label && !seal_broken)
		to_chat(user, span_warning("The wax seal is still intact. I need to unseal it first."))
		return
	if(open)
		slot_flags |= ITEM_SLOT_HIP
		open = FALSE
		playsound(src, 'sound/items/scroll_close.ogg', 100, FALSE)
	else
		slot_flags &= ~ITEM_SLOT_HIP
		open = TRUE
		playsound(src, 'sound/items/scroll_open.ogg', 100, FALSE)
	update_icon_state()
	user.update_inv_hands()

/obj/item/paper/scroll/update_icon_state()
	if(mailer)
		icon_state = sealed_icon_state
		open = FALSE
		name = "missive"
		slot_flags |= ITEM_SLOT_HIP
		throw_range = 7
		apply_seal_tint()
		return
	throw_range = initial(throw_range)
	if(seal_label && !seal_broken)
		icon_state = sealed_icon_state
		open = FALSE
		name = "sealed scroll"
		slot_flags |= ITEM_SLOT_HIP
		apply_seal_tint()
		return
	clear_seal_tint()
	if(open)
		if(info)
			icon_state = open_written_icon_state
		else
			icon_state = open_empty_icon_state
		name = initial(name)
	else
		icon_state = folded_icon_state
		name = "folded scroll"

//Fake reskin of a scroll for the dwarf mercs -- just a fluffy toy
/obj/item/paper/scroll/grudge
	name = "Book of Grudges"
	desc = "A copy you've taken with you. Unfortunately the dampness of your travels made it unreadable. You can still add new entries, however. It looks bulky enough to act as a mild blunt weapon."
	icon_state ="grudge_closed"
	drop_sound = 'sound/foley/dropsound/book_drop.ogg'
	grid_width = 32
	grid_height = 32
	force = 10
	possible_item_intents = list(/datum/intent/mace/strike)

/obj/item/paper/scroll/grudge/update_icon_state()
	if(open)
		if(info)
			icon_state = "grudgewrite"
		else
			icon_state = "grudge"
	else
		icon_state = "grudge_closed"

/obj/item/paper/scroll/grudge/attack_right(mob/user)
	if(!open)
		slot_flags &= ~ITEM_SLOT_HIP
		open = TRUE
		playsound(loc, 'sound/items/book_open.ogg', 100, FALSE, -1)
	else
		slot_flags |= ITEM_SLOT_HIP
		open = FALSE
		playsound(loc, 'sound/items/book_close.ogg', 100, FALSE, -1)
	update_icon_state()
	user.update_inv_hands()

/obj/item/paper/scroll/custom
	name = "custom book"
	desc = "A writable book appearance. Use in hand to customize."
	icon = 'icons/roguetown/items/books.dmi'
	icon_state = "book_0"
	maxlen = 10000
	var/stage = 0
	var/base_icon_state = "book"
	var/customized = FALSE

/obj/item/paper/scroll/custom/attack_self(mob/user)
	if(stage == 0)
		var/name_input = stripped_input(user, "Name your book - Leave empty for default.", "Book", max_length = MAX_NAME_LEN)
		if(name_input)
			name = name_input
		stage++
		return

	if(stage == 1)
		var/desc_input = stripped_input(user, "Describe your book - Leave empty for default.", "Book", max_length = MAX_BROADCAST_LEN)
		if(desc_input)
			desc = desc_input
		stage++
		return

	if(stage == 2)
		var/icon/J = new('icons/roguetown/items/books.dmi')
		var/list/istates = J.IconStates()
		var/list/icon_choice = list()
		for(var/icon_s in istates)
			if(icon_s == icon_state)
				continue
			if(!findtext(icon_s, "_0"))
				continue
			icon_choice += list(
				"[icon_s]" = icon(icon = 'icons/roguetown/items/books.dmi', icon_state = icon_s)
			)

		var/icon_input = show_radial_menu(user, src, icon_choice, require_near = TRUE, tooltips = FALSE)
		if(icon_input)
			icon_state = icon_input
			base_icon_state = replacetextEx(icon_input, regex(@"_[0-1]"), "")
			if(alert(user, "Are you happy with this?", "Book Cover", "Yes", "No") != "Yes")
				icon_state = initial(icon_state)
				base_icon_state = initial(base_icon_state)
				return
		stage++
		customized = TRUE
		to_chat(user, span_notice("The book is ready. Right-click to open, use a feather to write."))
		return

	..()

/obj/item/paper/scroll/custom/update_icon_state()
	if(!customized)
		return
	if(open)
		icon_state = "[base_icon_state]_1"
	else
		icon_state = "[base_icon_state]_0"

/obj/item/paper/scroll/custom/attack_right(mob/user)
	if(open)
		slot_flags |= ITEM_SLOT_HIP
		open = FALSE
		playsound(src, 'sound/items/book_close.ogg', 100, FALSE)
	else
		slot_flags &= ~ITEM_SLOT_HIP
		open = TRUE
		playsound(src, 'sound/items/book_open.ogg', 100, FALSE)
	update_icon_state()
	user.update_inv_hands()


/obj/item/paper/scroll/cargo
	name = "shipping order"
	icon_state = "contractunsigned"
	var/signedname
	var/signedjob
	var/list/orders = list()
	open = TRUE
	textper = 150

/obj/item/paper/scroll/cargo/Destroy()
	for(var/datum/supply_pack/SO in orders)
		orders -= SO
	return ..()

/obj/item/paper/scroll/cargo/examine(mob/user)
	. = ..()
	. += span_notice(desc)

/obj/item/paper/scroll/cargo/update_icon_state()
	if(open)
		if(signedname)
			icon_state = "contractsigned"
		else
			icon_state = "contractunsigned"
		name = initial(name)
	else
		icon_state = "scroll_closed"
		name = "scroll"


/obj/item/paper/scroll/cargo/attackby(obj/item/P, mob/living/carbon/human/user, params)
	if(istype(P, /obj/item/natural/feather))
		if(user.is_literate() && open)
			if(signedname)
				to_chat(user, span_warning("[signedname]"))
				return
			switch(alert("Sign your name?",,"Yes","No"))
				if("Yes")
					if(user.mind && user.mind.assigned_role)
						if(do_after(user, 20, target = src))
							signedname = user.real_name
							signedjob = user.mind.assigned_role
							icon_state = "contractsigned"
							user.visible_message(span_notice("[user] signs the [src]."))
							update_icon_state()
							playsound(src, 'sound/items/write.ogg', 100, FALSE)
							rebuild_info()
				if("No")
					return

/obj/item/paper/scroll/cargo/proc/rebuild_info()
	info = null
	info += "<h2>Shipping Order</h2>"
	info += "<hr/>"
	var/realmname = SSmapping.map_adjustment.realm_name

	if(orders.len)
		info += "Orders: <br/>"
		info += "<ul>"
		for(var/datum/supply_pack/A in orders)
			info += "<li>[A.name]</li><br/>"
		info += "</ul>"

	info += "<br/></font>"

	if(signedname)
		info += "SIGNED,<br/>"
		info += "<font face=\"[FOUNTAIN_PEN_FONT]\" color=#27293f>[signedname] the [signedjob] of [realmname]</font>"

/obj/item/paper/inqslip
	name = "inquisition slip"
	var/base_icon_state = "slip"
	dropshrink = 0.75
	icon_state = "slip"
	obj_flags = CAN_BE_HIT
	var/signed
	var/mob/living/carbon/signee
	var/marquevalue = 2
	var/sealed
	var/waxed
	var/sliptype = 1
	var/obj/item/inqarticles/indexer/paired

/obj/item/paper/inqslip/accusation
	name = "accusation"
	desc = "A writ of religious suspicion, printed on Otavan parchment: one signed not in ink, but blood. Press the accusation against your own bleeding wound in order to obtain a signature. Then pair it with an INDEXER full of the accused's blood. Once done, it is ready to be mailed back to Otava. Fold and seal it, it's only proper."
	marquevalue = 4
	sliptype = 0

/obj/item/paper/inqslip/confession
	name = "confession"
	base_icon_state = "confession"
	marquevalue = 6
	desc = "A writ of religious guilt, printed on Otavan parchment: one signed not in ink, but blood. Press the confession against a suspect's bleeding wound, in order to obtain their signature. Once done, it is ready to be mailed back to Otava. Fold and seal it, it's only proper."
	sliptype = 2

/obj/item/paper/inqslip/arrival
	name = "arrival slip"
	desc = "A writ of arrival, printed on Otavan parchment: one signed not in ink, but blood. Intended for one person and one person only. Press the slip against one's own weeping wounds in order to obtain a fitting signature. Once done, it is ready to be mailed back to Otava."

/obj/item/paper/inqslip/arrival/ortho
	marquevalue = 8 //At least two Orthodoxists can afford one relic, should they be understaffed and outgunned.

/obj/item/paper/inqslip/arrival/inq
	marquevalue = 16 //Allows for the purchasing of one relic, or a couple lesser items from the Marquette.

/obj/item/paper/inqslip/arrival/abso
	marquevalue = 16 //Ditto.

/obj/item/paper/inqslip/read(mob/user)
	if(!user.client || !user.hud_used)
		return
	if(!user.hud_used.reads)
		return
	if(!user.can_read(src))
		return
	if(in_range(user, src) || isobserver(user))
		if(waxed)
			to_chat(user, span_notice("This writ has been signed by [signee.real_name], sealed with Inquisitorial Tallow, and can now be mailed back through the Hermes. The Archbishop will be pleased with this one."))
		if(signed)
			to_chat(user, span_notice("This writ has been signed by [signee.real_name], and can now be mailed back through the Hermes. Sealing it with Inquisitorial Tallow would garner more favor from the Archbishop."))
		else if(signee)
			to_chat(user, span_notice("This writ is intended to be signed by [signee.real_name]."))
		else
			to_chat(user, span_notice("This writ has not yet been signed."))


/obj/item/paper/inqslip/proc/attemptsign(mob/user, mob/living/carbon/human/M)
	if(sliptype == 2)
		if(paired)
			if(paired.subject != user)
				to_chat(M, span_warning("Why am I trying to make them sign this with the wrong [paired] paired with it?"))
				return
			else if(alert(user, "SIGN THE CONFESSION?", "CONFIRM OR DENY", "YES", "NO") != "NO")
				signed = TRUE
				signee = user
				update_icon()
		else if(alert(user, "SIGN THE CONFESSION?", "CONFIRM OR DENY", "YES", "NO") != "NO")
			signed = TRUE
			signee = user
			update_icon()
		else
			return
	else if(alert(user, "SIGN THE SLIP?", "CONFIRM OR DENY", "YES", "NO") != "NO")
		signed = TRUE
		signee = user
		update_icon()
	else
		return

/obj/item/paper/inqslip/attack(mob/living/carbon/human/M, mob/user)
	if(sealed)
		return
	if(signed)
		to_chat(user, span_warning("It's already been signed."))
		return
	if(paired && !paired.full)
		to_chat(user, span_warning("I should seperate [paired] from [src] before signing it."))
		return
	if(sliptype != 2)
		if(M != user)
			to_chat(user, span_warning("This is meant to be signed by the holder."))
			return
	if(!M.get_bleed_rate())
		to_chat(user, span_warning("It must be signed in blood."))
		return
	if(sliptype == 1)
		if(signee == M)
			attemptsign(user)
		else
			to_chat(user, span_warning("This slip isn't meant for me."))
	else if(!sliptype)
		attemptsign(user)
	else
		attemptsign(M, user)

/obj/item/paper/inqslip/attack_self(mob/user)
	if(!signed)
		to_chat(user, span_warning("It hasn't been signed yet. Why would I seal it?"))
		return
	if(waxed)
		to_chat(user, span_notice("It's been sealed. It's ready to send back to Otava."))
		return
	else if(!sealed)
		sealed = TRUE
		update_icon()
	else
		sealed = FALSE
		update_icon()

/obj/item/paper/inqslip/attack_right(mob/user)
	if(paired && !user.get_active_held_item())
		user.put_in_active_hand(paired, user.active_hand_index)
		paired = null
		update_icon()
		return TRUE
	attack_self(user)
	return TRUE

/obj/item/paper/inqslip/update_icon_state()
	. = ..()
	throw_range = initial(throw_range)
	if(!sealed)
		if(paired)
			if(!paired.full)
				icon_state = "[base_icon_state]_indexer"
			else
				icon_state = "[base_icon_state]_indexer[signed ? "_signed" : "_blood"]"
				if(paired.cursedblood)
					icon_state = "[icon_state]_c"
		else
			icon_state = "[base_icon_state][signed ? "_signed" : ""]"
	else
		if(!waxed)
			icon_state = "[base_icon_state]_unsealed"
		else
			icon_state = "[base_icon_state]_sealed"
	return

/obj/item/paper/inqslip/arrival/equipped(mob/user, slot, initial)
	. = ..()
	if(!signee)
		signee = user

/obj/item/paper/inqslip/attackby(obj/item/I, mob/living/carbon/human/user, params)
	if(istype(I, /obj/item/seal))
		to_chat(user, span_warning("I must use a Signet Ring for Inquisitorial Missives"))
		return

	if(istype(I, /obj/item/clothing/ring/signet))
		var/obj/item/clothing/ring/signet/S = I
		if(waxed)
			to_chat(user,  span_warning("It's already wax-sealed."))
			return
		if(S.tallowed && sealed)
			waxed = TRUE
			update_icon()
			S.tallowed = FALSE
			S.update_icon()
			playsound(src, 'sound/items/inqslip_sealed.ogg', 75, TRUE, 4)
			marquevalue += 2
			return
		else if(S.tallowed && !sealed)
			to_chat(user,  span_warning("I need to fold the [src] first."))
			return
		else
			to_chat(user,  span_warning("The ring hasn't been waxed."))
			return

	if(sliptype != 1)
		if(istype(I, /obj/item/inqarticles/indexer))
			var/obj/item/inqarticles/indexer/Q = I
			if(paired)
				return
			if(!Q.subject)
				if(signed)
					to_chat(user, span_warning("I should fill [Q] before pairing it with [src]."))
					return
				else
					paired = Q
					user.transferItemToLoc(Q, src, TRUE)
					update_icon()
			else if(Q.subject && Q.full)
				if(sliptype == 2)
					if(Q.subject == signee)
						paired = Q
						user.transferItemToLoc(Q, src, TRUE)
						update_icon()
					else
						if(signed)
							to_chat(user, span_warning("[Q] doesn't contain the blood of the one who signed [src]."))
						else
							to_chat(user, span_warning("I should get a signature before pairing [Q] with [src]."))
						return
				else
					paired = Q
					user.transferItemToLoc(Q, src, TRUE)
					update_icon()
			else
				to_chat(user,  span_warning("[Q] isn't completely full."))
			return

	return ..()

/obj/item/paper/scroll/sell_price_changes
	name = "updated purchasing prices"
	icon_state = "contractsigned"

	var/list/sell_prices
	var/writers_name
	var/faction

/obj/item/paper/scroll/sell_price_changes/Initialize(mapload, list/prices, faction_name)
	. = ..()
	faction = faction_name
	if(!faction)
		faction = pick("Heartfelt", "Hammerhold", "Grenzelhoft", "Kingsfield")		//add more as time goes, idk

	sell_prices = prices
	if(!length(sell_prices))
		sell_prices = generated_test_data()
	writers_name = random_human_name(MALE, TRUE)
	rebuild_info()

/obj/item/paper/scroll/sell_price_changes/update_icon_state()
	if(open)
		icon_state = "contractsigned"
		name = initial(name)
	else
		icon_state = "scroll_closed"
		name = "scroll"


/obj/item/paper/scroll/sell_price_changes/proc/rebuild_info()
	info = null
	info += "<div style='vertical-align:top'>"
	info += "<h2 style='color:#06080F;font-family:\"Segoe Script\"'>Purchasing Prices</h2>"
	info += "<hr/>"

	if(LAZYLEN(sell_prices))
		info += "<ul>"
		for(var/atom/type_path as anything in sell_prices)
			var/list/prices = sell_prices[type_path]
			info += "<li style='color:#06080F;font-size:9px;font-family:\"Segoe Script\"'>[initial(type_path.name)] [prices[1]] > [prices[2]] mammons</li><br/>"
		info += "</ul>"

	info += "<br/></font>"

	info += "<font size=\"2\" face=\"[FOUNTAIN_PEN_FONT]\" color=#27293f>[writers_name] Shipwright of [faction]</font>"

	info += "</div>"

/obj/item/paper/scroll/sell_price_changes/proc/generated_test_data()

	var/list/prices = list()
	for(var/i = 1 to rand(2, 4))
		var/datum/supply_pack/pack = pick(SSmerchant.supply_packs)
		if(islist(pack.contains))
			continue
		var/path = pack.contains
		if(!path)
			continue
		prices |= path
		var/starting_rand  = rand(100, 50)
		prices[path] = list("[starting_rand]", "[round(starting_rand * 0.5, 1)]")
	sell_prices = prices
/obj/item/paper/scroll/writ_of_esteem
	name = "Writ of Esteem"
	icon_state = "contractsigned"

/obj/item/paper/scroll/writ_of_esteem/update_icon_state()
	if(open)
		icon_state = "contractsigned"
		name = initial(name)
	else
		icon_state = "scroll_closed"
		name = initial(name)

/obj/item/paper/scroll/writ_of_esteem/zybantine
	desc = "A formal Writ of Esteem used to showcase an envoy's authenticity. This one bears the signet of the Zybantine Empress."
	info = "By Imperial Decree of the Calipha, Empress Sayjit Al-Halruik, Premier of Zybantium, Lady of the Gypsum Rose, in the name of PSYDON, the Most Gracious, the Most Merciful.\
	I, Empress of the Zybantine Empire, sovereign of desert and court, issue this edict. Bearer, my appointed commander of the journey, holds full covenant and safe-conduct to treat,\
	levy, pledge, and seal on behalf of my dominion and community. Let all governors and lords honor this writ, valid beneath my seal, witnessed by my vizier and scribe. Defiance \
	invites reckoning; assistance earns favor. Thus is spoken and decreed from the Court of the Empire of Zybantium."
	icon_state = "contractsigned"

/obj/item/paper/scroll/writ_of_esteem/grenzel
	desc = "A formal Writ of Esteem used to showcase an envoy's authenticity.This one bears the signet of the Grenzelhoft Holy See."
	info = "By the command of his Imperial Majesty, through the Council of Electors, does bestow this writ. Let it be known that the bearer of this writ is empowered to negotiate,\
	speak, and act in the Emperor's stead as if it were His Majesty's own words. None shall gainsay this authority, under seal and witness of the Electors assembled.\
	Verdinand III, Emperor of The Holy See of Grenzelhoft."
	icon_state = "contractsigned"

/obj/item/paper/scroll/writ_of_esteem/otavan
	desc = "A formal Writ of Esteem used to showcase an envoy's authenticity. This one bears the seal of the Principality of Otava."
	info = "By word of the Prince Henri the Silver-Blooded, and with the Seal of Approval by High Inquisitor Archibald, does this writ gain power only given to the men and women truly blessed by PSYDON. The bearer of this writ is empowered to speak, negotiate, and act in the Principality's name, and to act with the full support of the Otavan Holy See. Furthermore, any true believer of PSYDON and HIS name shall provide any aid to its bearer, for they bring forth HIS will and carry HIS strength. Let it be known that should this edict be honored, favor and respect is forever earned. Should any individual wrong the men and women of PSYDON and the Holy See, however, will have HIS wrath driven unto their land."
	icon_state = "contractsigned"

/// The Proxy's contract. The ruler or an heir signs it with a feather, and it has to survive the round.
/obj/item/paper/scroll/betrothal_contract
	name = "betrothal contract"
	desc = "A marriage contract on heavy parchment, drawn up on behalf of an absent suitor."
	icon_state = "contractunsigned"
	open = TRUE
	textper = 150
	info = "<center><b>Contract of Betrothal</b></center><hr/>\
	Let it be known that the undersigned, of the ducal house of these lands, does pledge their hand in marriage to the suitor represented by the bearer of this contract.<br/><br/>\
	The undersigned shall take no other spouse. The suitor shall arrive to be wed as soon as their health, their affairs and the condition of the roads permit.<br/><br/>\
	Any further terms agreed between the parties shall be written below, before signing.<hr/>"
	/// The Proxy this contract belongs to, who cant sign it
	var/datum/weakref/proxy_ref
	/// The ruler or heir who signed, null until then
	var/datum/weakref/signer_ref

/obj/item/paper/scroll/betrothal_contract/examine(mob/user)
	. = ..()
	if(!open)
		return
	if(signer_ref)
		. += span_notice("It has been signed. Tearing or burning it would void the match.")
	else
		. += span_notice("It awaits the signature of the ruler or one of their heirs. A feather would do, and terms may still be added.")

/obj/item/paper/scroll/betrothal_contract/update_icon_state()
	..()
	if(open)
		icon_state = signer_ref ? "contractsigned" : "contractunsigned"

/obj/item/paper/scroll/betrothal_contract/can_use_writer(mob/living/carbon/human/user, obj/item/P)
	if(signer_ref)
		return FALSE
	return ..()

/obj/item/paper/scroll/betrothal_contract/attackby(obj/item/tool, mob/living/carbon/human/user, params)
	if(mailer || !open || !(istype(tool, /obj/item/natural/feather) || istype(tool, /obj/item/natural/thorn)))
		return ..()
	if(signer_ref)
		to_chat(user, span_warning("The contract is already signed. Its terms are settled."))
		return
	if(!can_sign(user))
		return ..()
	switch(tgui_alert(user, "Pledge my hand to the absent suitor? Marrying anyone else would break this contract.", "Contract of Betrothal", list("Sign", "Add Terms", "Not Yet")))
		if("Sign")
			if(can_sign(user) && user.is_holding(tool))
				sign_contract(user)
		if("Add Terms")
			if(!signer_ref && open && user.is_holding(tool))
				return ..()

/// If this person is the unwed ruler or an unwed heir, and in reach of the open contract
/obj/item/paper/scroll/betrothal_contract/proc/can_sign(mob/living/carbon/human/user)
	if(signer_ref || !open || user == proxy_ref?.resolve())
		return FALSE
	if(user != SSticker.rulermob && user.job != "Prince")
		return FALSE
	if(user.incapacitated() || !user.Adjacent(src))
		return FALSE
	if(user.marriedto)
		to_chat(user, span_warning("I am already married. I cannot promise my hand twice."))
		return FALSE
	return TRUE

/// Signs the contract and locks its terms
/obj/item/paper/scroll/betrothal_contract/proc/sign_contract(mob/living/carbon/human/signer)
	signer_ref = WEAKREF(signer)
	var/realm = SSmapping.map_adjustment?.realm_name || "these lands"
	var/signer_title = signer == SSticker.rulermob ? "[SSticker.rulertype] of [realm]" : "heir to [realm]"
	info += "<br/><br/>SIGNED,<br/><i>[html_encode(signer.real_name)], [signer_title]</i>"
	playsound(src, 'sound/items/write.ogg', 100, FALSE)
	signer.visible_message(span_notice("[signer] signs [src]."), span_notice("I sign [src]. My hand is promised."))
	update_icon_state()
	var/mob/living/proxy = proxy_ref?.resolve()
	var/datum/antagonist/suitor/proxy/proxy_antag = proxy?.mind?.has_antag_datum(/datum/antagonist/suitor/proxy)
	if(proxy_antag)
		INVOKE_ASYNC(proxy_antag, TYPE_PROC_REF(/datum/antagonist/suitor/proxy, call_employer), signer)
