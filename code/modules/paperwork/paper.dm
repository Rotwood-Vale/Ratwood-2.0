/*
 * Paper
 * also scraps of paper
 *
 * lipstick wiping is in code/game/objects/items/weapons/cosmetics.dm!
 */

#ifdef TESTSERVER

/client/verb/textperp()
	set category = "IC.Paper"
	set name = "textper+"
	set desc = ""

	var/obj/item/I
	I = mob.get_active_held_item()
	if(I)
		if(istype(I,/obj/item/paper))
			var/obj/item/paper/P = I
			P.textper++
			P.read(mob)
		if(istype(I,/obj/item/book))
			var/obj/item/book/P = I
			P.textper++
			P.read(mob)

/client/verb/textperm()
	set category = "IC.Paper"
	set name = "textper-"
	set desc = ""

	var/obj/item/I
	I = mob.get_active_held_item()
	if(I)
		if(istype(I,/obj/item/paper))
			var/obj/item/paper/P = I
			P.textper--
			P.read(mob)
		if(istype(I,/obj/item/book))
			var/obj/item/book/P = I
			P.textper--
			P.read(mob)

#endif

/// Opening tag of a blank to fill in, as parsemarkdown() writes it for %f.
#define PAPER_BLANK_OPEN "<span class=\"paper_field\">"
/// Closing tag of a blank to fill in.
#define PAPER_BLANK_CLOSE "</span>"

/obj/item/paper
	name = "parchment"
	gender = NEUTER
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "paper"
	throwforce = 0
	w_class = WEIGHT_CLASS_TINY
	throw_range = 1
	throw_speed = 1
	slot_flags = ITEM_SLOT_HEAD
	body_parts_covered = HEAD
	resistance_flags = FLAMMABLE
	max_integrity = 30
	dog_fashion = /datum/dog_fashion/head
	drop_sound = 'sound/foley/dropsound/paper_drop.ogg'
	pickup_sound =  'sound/blank.ogg'
	grind_results = list(/datum/reagent/cellulose = 3)


	var/extra_headers //For additional styling or other js features.

	var/info		//What's actually written on the paper.
	/// Ckeys of everyone who wrote on the paper, so a book bound from it can be checked against the archive upload bans.
	var/list/writer_ckeys
	var/stamps		//The (text for the) stamps on the paper.
	var/list/stamped
	var/seal_label	//The label of the seal applied to this document (for examine text)
	var/seal_color = "#8b6914"	//The color used for the seal examine text
	var/seal_is_official = TRUE	//Official seals are rendered underlined on examine text
	var/seal_broken = FALSE	//Whether the seal has been broken (opened)
	var/rigged = 0
	var/spam_flag = 0
	var/contact_poison // Reagent ID to transfer on contact
	var/contact_poison_volume = 0
	dropshrink = 0.5
	var/textper = 100
	var/maxlen = 2000
	var/folded = FALSE
	var/open_empty_icon_state = "paper"
	var/open_written_icon_state = "paperwrite"
	var/folded_icon_state = "parchment_folded"
	var/sealed_icon_state = "parchment_sealed"
	var/sealed_tint_icon_state = "parchment_sealed_tint"
	var/mutable_appearance/seal_tint_overlay
	///CSS applied to <body> when reading — used by fax letters to show a rim on the window border.
	var/window_rim_style

	var/cached_mailer
	var/cached_mailedto
	var/trapped
	/// Letter editors by the ckey of their user, so everyone has a draft of their own.
	var/list/writers

/obj/item/paper/Destroy()
	QDEL_LIST_ASSOC_VAL(writers)
	return ..()

/// The feather or thorn the user holds to write with, if any.
/obj/item/paper/proc/get_writer_tool(mob/user)
	var/obj/item/P = user?.get_active_held_item()
	if(istype(P, /obj/item/natural/thorn) || istype(P, /obj/item/natural/feather))
		return P
	return null

/// Whether the page lies open: not posted, folded or sealed.
/obj/item/paper/proc/is_open()
	return !mailer && !folded && (!seal_label || seal_broken)

/// Whether the user can write on this paper right now.
/obj/item/paper/proc/can_use_writer(mob/user)
	if(!user || !get_writer_tool(user))
		return FALSE
	if(!is_open() || (resistance_flags & ON_FIRE))
		return FALSE
	if(!user.can_read(src))
		return FALSE
	return in_range(src, user) || user.contains(src)

/// Opens the letter editor for the user.
/obj/item/paper/proc/open_writer_panel(mob/user)
	if(!can_use_writer(user))
		return FALSE
	var/datum/paper_writer/writer = LAZYACCESS(writers, user.ckey)
	if(!writer)
		writer = new(src)
		LAZYSET(writers, user.ckey, writer)
	writer.ui_interact(user)
	return TRUE

/// Refreshes the icon and every open window after the text changed.
/obj/item/paper/proc/page_changed()
	update_icon_state()
	SStgui.update_uis(src)
	for(var/writer_ckey in writers)
		SStgui.update_uis(writers[writer_ckey])

/// Position just inside blank number `blank`, or 0 if there is no such blank or it is filled in.
/obj/item/paper/proc/find_blank(blank)
	if(!isnum(blank) || blank < 1)
		return 0
	var/start = 0
	for(var/i in 1 to blank)
		start = findtext(info, PAPER_BLANK_OPEN, start + 1)
		if(!start)
			return 0
	start += length(PAPER_BLANK_OPEN)
	return copytext(info, start, start + length(PAPER_BLANK_CLOSE)) == PAPER_BLANK_CLOSE ? start : 0

/// Writes the user's raw text into blank number `blank`. Returns TRUE if it was written.
/obj/item/paper/proc/fill_blank(mob/user, blank, text)
	if(!get_writer_tool(user))
		to_chat(user, span_warning("I need a feather or thorn in hand to write."))
		return FALSE
	if(!can_use_writer(user) || !istext(text))
		return FALSE
	var/start = find_blank(blank)
	if(!start)
		to_chat(user, span_warning("That blank is already filled in."))
		return FALSE
	text = copytext_char(text, 1, maxlen + 1)
	var/html = parsepencode(html_encode(text), get_writer_tool(user), user)
	if(!html)
		return FALSE
	if(length(info) + length(html) > maxlen)
		to_chat(user, span_warning("Too long. Try again."))
		return FALSE
	log_paper("[key_name(user)] filling in blank [blank] of [src] [REF(src)]: [text]")
	info = copytext(info, 1, start) + html + copytext(info, start)
	LAZYOR(writer_ckeys, user.ckey)
	playsound(src, 'sound/items/write.ogg', 100, FALSE)
	page_changed()
	return TRUE

/obj/item/paper/ui_host(mob/user)
	return istype(loc, /obj/item/smallDelivery) ? loc : src

/obj/item/paper/ui_status(mob/user, datum/ui_state/state)
	if(isobserver(user))
		return IsAdminGhost(user) ? UI_UPDATE : UI_CLOSE
	if(!is_open() || is_blind(user) || !user.is_literate())
		return UI_CLOSE
	if(user.contains(src))
		return user.shared_ui_interaction(src)
	return ..()

/obj/item/paper/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "PaperReader", name)
		ui.set_autoupdate(FALSE)
		ui.open()

/obj/item/paper/ui_data(mob/user)
	var/list/data = list()
	data["pages"] = list(window_rim_style ? "<div style='padding:12px;[window_rim_style]'>[info]</div>" : (info || ""))
	data["seal"] = seal_label ? list("label" = seal_label, "color" = seal_color, "official" = seal_is_official) : null
	data["can_fill"] = !isobserver(user)
	data["can_write"] = can_use_writer(user)
	return data

/obj/item/paper/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	switch(action)
		if("fill")
			return fill_blank(ui.user, text2num("[params["blank"]]"), params["text"])
		if("write")
			if(!open_writer_panel(ui.user))
				to_chat(ui.user, span_warning("I need a feather or thorn in hand to write."))
			return TRUE

/obj/item/paper/examine()
	. = ..()
	. += span_info("Use a feather to write on it. You can create a two-page manuscript that can be turned into a book by writing on it and applying it to another piece of paper that also have something written on it.")

/obj/item/paper/get_real_price()
	if(info)
		return 0
	else
		return sellprice

/obj/item/paper/spark_act()
	fire_act()

/obj/item/paper/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.3,"sx" = 0,"sy" = -1,"nx" = 13,"ny" = -1,"wx" = 4,"wy" = 0,"ex" = 7,"ey" = -1,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 2,"sflip" = 0,"wflip" = 0,"eflip" = 8)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/paper/pickup(user)
	if(contact_poison && ishuman(user))
		var/mob/living/carbon/human/H = user
		var/obj/item/clothing/gloves/G = H.gloves
		if(!istype(G) || G.transfer_prints)
			H.reagents.add_reagent(contact_poison,contact_poison_volume)
			contact_poison = null
	..()

/obj/item/paper/update_icon()
	. = ..()
	update_icon_state()

/obj/item/paper/Initialize(mapload)
	. = ..()
	pixel_y = rand(-8, 8)
	pixel_x = rand(-9, 9)
	update_icon_state()
	var/static/list/slapcraft_recipe_list = list(
		/datum/crafting_recipe/roguetown/survival/sigsweet,
		/datum/crafting_recipe/roguetown/survival/sigdry,
		/datum/crafting_recipe/roguetown/survival/rocknutdry,
		)

	AddElement(
		/datum/element/slapcrafting,\
		slapcraft_recipes = slapcraft_recipe_list,\
		)

/obj/item/paper/proc/apply_seal_tint()
	if(!seal_color)
		clear_seal_tint()
		return
	if(!seal_tint_overlay)
		seal_tint_overlay = mutable_appearance(icon, sealed_tint_icon_state)
		seal_tint_overlay.color = seal_color
		add_overlay(seal_tint_overlay)
		return
	if(seal_tint_overlay.color != seal_color)
		seal_tint_overlay.color = seal_color
		cut_overlay(seal_tint_overlay)
		add_overlay(seal_tint_overlay)

/obj/item/paper/proc/clear_seal_tint()
	if(seal_tint_overlay)
		cut_overlay(seal_tint_overlay)
		seal_tint_overlay = null

/obj/item/paper/update_icon_state()
	if(mailer)
		icon_state = sealed_icon_state
		folded = TRUE
		name = "letter"
		throw_range = 7
		apply_seal_tint()
		return
	name = initial(name)
	throw_range = initial(throw_range)
	if(seal_label && !seal_broken)
		icon_state = sealed_icon_state
		folded = TRUE
		apply_seal_tint()
		return
	clear_seal_tint()
	if(folded)
		icon_state = folded_icon_state
		name = "folded parchment"
		return
	if(info)
		icon_state = open_written_icon_state
		return
	icon_state = open_empty_icon_state

/obj/item/paper/examine(mob/user)
	. = ..()
	var/admin_observer = isobserver(user) && IsAdminGhost(user)
	var/is_scroll = istype(src, /obj/item/paper/scroll)
	if(seal_label)
		var/seal_style = "color:[seal_color]"
		if(seal_is_official)
			seal_style += ";text-decoration:underline"
		if(seal_broken)
			. += "<span style='[seal_style]'>It bears a broken wax seal of [seal_label].</span>"
		else
			. += "<span style='[seal_style]'>It bears an unbroken wax seal of [seal_label].</span>"
	if(mailer)
		. += "It's from [mailer], addressed to [mailedto]."
	if(admin_observer)
		. += "<a href='?src=[REF(src)];read=1'>Read</a>"
	else if(!mailer && !is_scroll)
		if(info && !folded)
			. += "<a href='?src=[REF(src)];read=1'>Read</a>"

/obj/item/paper/proc/read(mob/user)
	if(!user.client)
		return
	if(!isobserver(user))
		if(!user.can_read(src))
			if(info)
				user.adjust_experience(/datum/skill/misc/reading, 2, FALSE)
			return
		if(mailer)
			return
		if(folded)
			to_chat(user, span_warning("I need to unfold [src] first."))
			return
		if(seal_label && !seal_broken)
			to_chat(user, span_warning("The wax seal is still intact. I need to unseal it first."))
			return
	ui_interact(user)

/// The page as HTML with a line drawn in every blank that is not filled in.
/obj/item/paper/proc/build_read_info()
	return replacetext(info || "", PAPER_BLANK_OPEN + PAPER_BLANK_CLOSE, "[PAPER_BLANK_OPEN]_____[PAPER_BLANK_CLOSE]")

/obj/item/paper/proc/has_empty_fields()
	return !!findtext(info, PAPER_BLANK_OPEN + PAPER_BLANK_CLOSE)

/obj/item/paper/verb/rename()
	set name = "Rename paper"
	set hidden = 1
	set src in usr

	if(usr.incapacitated() || !usr.is_literate())
		return
	var/n_name = stripped_input(usr, "What would you like to label the paper?", "Paper Labelling", null, MAX_NAME_LEN)
	if((loc == usr && usr.stat == CONSCIOUS))
		name = "paper[(n_name ? text("- '[n_name]'") : null)]"
	add_fingerprint(usr)


/obj/item/paper/suicide_act(mob/user)
	user.visible_message("<span class='suicide'>[user] scratches a grid on [user.p_their()] wrist with the paper! It looks like [user.p_theyre()] trying to commit sudoku...</span>")
	return (BRUTELOSS)

/obj/item/paper/proc/reset_spamflag()
	spam_flag = FALSE

/obj/item/paper/attack_self(mob/user)
	if(mailer)
		user.visible_message("<span class='notice'>[user] opens the letter from [mailer].</span>")
		cached_mailer = mailer
		cached_mailedto = mailedto
		mailer = null
		mailedto = null
		folded = FALSE
		update_icon()
		return
	if(trapped)
		var/mob/living/victim = user
		victim.visible_message(span_notice("[user] opens the [src]."))
		to_chat(user, span_warning("This parchment is full of strange symbols that start to glow. How odd. Wait-"))
		sleep(5)
		victim.adjust_fire_stacks(15)
		victim.ignite_mob()
		victim.visible_message(span_danger("[user] bursts into flames upon reading [src]!"))
	if(seal_label && !seal_broken)
		seal_broken = TRUE
		update_icon_state()
		to_chat(user, span_notice("I break the wax seal on [src]."))
		return
	if(folded)
		attack_right(user)
		return
	read(user)
	if(rigged && (SSevents.holidays && SSevents.holidays[APRIL_FOOLS]))
		if(!spam_flag)
			spam_flag = TRUE
			playsound(loc, 'sound/blank.ogg', 50, TRUE)
			addtimer(CALLBACK(src, PROC_REF(reset_spamflag)), 20)

/obj/item/paper/rmb_self(mob/user)
	attack_right(user)
	return

/obj/item/paper/attack_right(mob/user)
	if(mailer)
		to_chat(user, span_warning("This letter is sealed for delivery and must be opened first."))
		return
	if(seal_label && !seal_broken)
		to_chat(user, span_warning("The wax seal is still intact. I need to unseal it first."))
		return
	folded = !folded
	playsound(src, folded ? 'sound/items/scroll_close.ogg' : 'sound/items/scroll_open.ogg', 100, FALSE)
	update_icon_state()
	user.update_inv_hands()

/obj/item/paper/proc/clearpaper()
	info = null
	writer_ckeys = null
	stamps = null
	seal_label = null
	seal_color = initial(seal_color)
	seal_is_official = initial(seal_is_official)
	seal_broken = initial(seal_broken)
	folded = initial(folded)
	LAZYCLEARLIST(stamped)
	cut_overlays()
	page_changed()


/obj/item/paper/proc/parsepencode(t, obj/item/P, mob/user, iscrayon = 0, custom_font = null)
	if(length(t) < 1)		//No input means nothing needs to be parsed
		return

	// Writer panel no longer supports large (^text^) tokens.
	t = replacetext(t, "^", "")

	t = parsemarkdown(t, user, iscrayon)
	var/pen_font = FOUNTAIN_PEN_FONT
	if(custom_font && custom_font != "default")
		pen_font = custom_font

	if(istype(P, /obj/item/natural/thorn))
		t = "<font face=\"[pen_font]\" color=#862f20>[t]</font>"
	else if(istype(P, /obj/item/natural/feather))
		t = "<font face=\"[pen_font]\" color=#14103f>[t]</font>"

	return t

/obj/item/paper/Topic(href, href_list)
	..()

	if(!usr)
		return

	var/literate = usr.is_literate()
	var/admin_observer = isobserver(usr) && IsAdminGhost(usr)
	if(!admin_observer && !usr.canUseTopic(src, BE_CLOSE, literate))
		return

	if(href_list["read"])
		if(trapped)
			var/mob/living/victim = usr
			victim.visible_message(span_notice("[usr] opens the [src]."))
			to_chat(usr, span_warning("This parchment is full of strange symbols that start to glow. How odd. Wait-"))
			sleep(5)
			victim.adjust_fire_stacks(15)
			victim.ignite_mob()
			victim.visible_message(span_danger("[usr] bursts into flames upon reading [src]!"))
		read(usr)

/obj/item/paper/attackby(obj/item/P, mob/living/carbon/human/user, params)
	if(resistance_flags & ON_FIRE)
		return ..()

	if(mailer)
		return ..()

	if(is_blind(user))
		return ..()

	if(istype(P, /obj/item/natural/feather/infernal))
		if(trapped)
			to_chat(user, span_warning("[src] is already trapped."))
		else
			to_chat(user, span_warning("I draw infernal symbols on this [src], rigging it to explode."))
			trapped = TRUE

	if(istype(P, /obj/item/natural/thorn)|| istype(P, /obj/item/natural/feather))
		if(length(info) > maxlen)
			to_chat(user, "<span class='warning'>[src] is full of verba.</span>")
			return
		if(user.can_read(src))
			if(has_empty_fields())
				read(user)
			else
				open_writer_panel(user)
			return
		else
			to_chat(user, "<span class='warning'>I can't write.</span>")
			return

	// Sealing logic for seal items
	if(istype(P, /obj/item/seal))
		var/obj/item/seal/seal = P
		if(istype(seal, /obj/item/seal/custom))
			var/obj/item/seal/custom/custom_seal = seal
			if(!custom_seal.customized)
				to_chat(user, span_warning("This custom seal is blank. Use it in-hand first to engrave text and pick a color."))
				return
		if(seal.tallowed && info && !seal_label)
			seal.tallowed = FALSE
			seal.update_icon()
			seal_label = seal.seal_label
			seal_color = seal.seal_color
			seal_is_official = seal.seal_is_official
			seal_broken = FALSE
			update_icon()
			user.visible_message(span_notice("[user] seals [src] with [seal]."))
			return
		else
			if(!seal.tallowed)
				to_chat(user, span_warning("[seal] has no tallow on it. Dip it in a heated tallowpot first."))
			else if(!info)
				to_chat(user, span_warning("The [src] has nothing written on it to seal."))
			else if(seal_label)
				to_chat(user, span_warning("[src] is already sealed."))
			return

	// Sealing logic for signet rings
	if(istype(P, /obj/item/clothing/ring/signet))
		var/obj/item/clothing/ring/signet/ring = P
		if(ring.tallowed && info && !seal_label)
			ring.tallowed = FALSE
			ring.update_icon()
			seal_label = ring.seal_label
			seal_color = ring.seal_color
			seal_is_official = ring.seal_is_official
			seal_broken = FALSE
			update_icon()
			user.visible_message(span_notice("[user] seals [src] with [ring]."))
			return
		else
			if(!ring.tallowed)
				to_chat(user, span_warning("[ring] has no tallow on it. Dip it in a heated tallowpot first."))
			else if(!info)
				to_chat(user, span_warning("The [src] has nothing written on it to seal."))
			else if(seal_label)
				to_chat(user, span_warning("[src] is already sealed."))
			return
	
	if(istype(P, /obj/item/paper))
		var/obj/item/paper/p = P
		if(info && p.info)
			var/obj/item/manuscript/M = new /obj/item/manuscript(get_turf(P.loc))
			M.page_texts = list(src.info, p.info)
			M.compiled_pages = "<p>[src.info]</p><p>[p.info]</p>"
			if(writer_ckeys || p.writer_ckeys)
				M.writer_ckeys = (writer_ckeys || list()) | (p.writer_ckeys || list())
			qdel(p)
			if(user.Adjacent(M))
				M.add_fingerprint(user)
				user.update_inv_hands()
				user.put_in_active_hand(src)
				user.put_in_inactive_hand(M)
			. = ..()
			return qdel(src)
	if(!P.can_be_package_wrapped())
		return ..()

	if(!istype(src, /obj/item/paper/inqslip))
		to_chat(user, span_info("I start to wrap [P] in [src]..."))
		if(do_after(user, 30, 0, target = src))
			if(user.is_holding(P))
				if(!user.dropItemToGround(P))
					return
			else if(!isturf(P.loc))
				return
			var/obj/item/smallDelivery/D = new /obj/item/smallDelivery(get_turf(P.loc))
			if(user.Adjacent(D))
				D.add_fingerprint(user)
				P.add_fingerprint(user)
				user.put_in_hands(D)
			P.forceMove(D)
			var/size = round(P.w_class)
			D.name = "[weightclass2text(size)] package"
			D.w_class = size
			size = min(size, 5)
			D.grid_height = P.grid_height
			D.grid_width = P.grid_width
			D.icon_state = "deliverypackage[size]"
			D.note = src
			forceMove(D)

		add_fingerprint(user)
		return ..()
	else
		return ..()	

/obj/item/paper/fire_act(added, maxstacks)
	..()
	if(!(resistance_flags & FIRE_PROOF))
		add_overlay("paper_onfire_overlay")
		info = "[stars(info)]"
		page_changed()


/obj/item/paper/extinguish()
	..()
	cut_overlay("paper_onfire_overlay")

/*
 * Construction paper
 */

/obj/item/paper/construction

/obj/item/paper/construction/Initialize(mapload)
	. = ..()
	color = pick("FF0000", "#33cc33", "#ffb366", "#551A8B", "#ff80d5", "#4d94ff")

/*
 * Natural paper
 */

/obj/item/paper/natural/Initialize(mapload)
	. = ..()
	color = "#FFF5ED"

/obj/item/paper/crumpled
	name = "paper scrap"
	icon_state = "scrap"
	slot_flags = null

/obj/item/paper/crumpled/update_icon_state()
	return

/obj/item/paper/crumpled/bloody
	icon_state = "scrap_bloodied"

/obj/item/paper/crumpled/muddy
	icon_state = "scrap_mud"

/obj/item/smallDelivery
	name = "package"
	desc = ""
	icon = 'icons/roguetown/clothing/storage.dmi'
	icon_state = "deliverypackage3"
	item_state = "deliverypackage"
	var/giftwrapped = 0
	var/sortTag = 0
	var/obj/item/paper/note

/obj/item/smallDelivery/contents_explosion(severity, target)
	for(var/atom/movable/AM in contents)
		AM.ex_act()


/obj/item/smallDelivery/proc/open_package(mob/user, activation_chance = 100)
	user.temporarilyRemoveItemFromInventory(src, TRUE)
	var/list/package_contents = contents.Copy()
	for(var/obj/item/contained_item in package_contents)
		user.put_in_hands(contained_item)
		if(prob(activation_chance))
			contained_item.on_package_opened(user)
	playsound(src.loc, 'sound/foley/dropsound/paper_drop.ogg', 50, TRUE)
	user.visible_message(span_warning("[user] opens [src]."))
	if(note)
		note.forceMove(user.loc)
	qdel(src)

/obj/item/smallDelivery/attack_self(mob/user)
	open_package(user)

/obj/item/smallDelivery/attack_self_tk(mob/user)
	if(ismob(loc))
		var/mob/M = loc
		M.temporarilyRemoveItemFromInventory(src, TRUE)
		var/list/package_contents = contents.Copy()
		for(var/obj/item/contained_item in package_contents)
			M.put_in_hands(contained_item)
			contained_item.on_package_opened(user)
	else
		var/list/package_contents = contents.Copy()
		for(var/obj/item/contained_item in package_contents)
			contained_item.forceMove(src.loc)
			contained_item.on_package_opened(user)
	if(note)
		note.forceMove(user.loc)
	playsound(src.loc, 'sound/blank.ogg', 50, TRUE)
	qdel(src)

/obj/item/smallDelivery/examine(mob/user)
	. = ..()
	if(note && length(note.info))
		if(!in_range(user, src))
			. += "There's a [note.name] attached to it. You can't read it from here."
		else
			. += "There's a [note.name] attached to it..."
			. += note.examine(user)
	if(mailer)
		. += "It's from [mailer], addressed to [mailedto].</a>"

/obj/item/smallDelivery/attackby(obj/item/W, mob/user, params)
	if(istype(W, /obj/item/rogueweapon/huntingknife))
		user.visible_message(span_warning("[user] starts cutting open [src]."))
		if(do_after(user, 5 SECONDS, target = src))
			open_package(user, 20)
		return
	if(istype(W, /obj/item/natural/feather))
		if(!user.is_literate())
			to_chat(user, span_notice("I scribble illegibly on the side of [src]!"))
			return
		var/str = copytext(sanitize(input(user,"Label text?","Set label","")),1,MAX_NAME_LEN)
		if(!user.canUseTopic(src, BE_CLOSE))
			return
		if(!str || !length(str))
			to_chat(user, span_warning("Invalid text!"))
			return
		user.visible_message(span_notice("[user] labels [src] as [str]."))
		name = "[name] ([str])"

/obj/item/proc/can_be_package_wrapped() //can the item be wrapped with package wrapper into a delivery package
	return !(item_flags & ABSTRACT) // abstract items (spell hands, grabs) delete themselves when dropped

/obj/item/storage/can_be_package_wrapped()
	return 0

/obj/item/storage/box/can_be_package_wrapped()
	return 1

/obj/item/storage/belt/rogue/pouch/can_be_package_wrapped()
	return 1

/obj/item/smallDelivery/can_be_package_wrapped()
	return 0

/obj/item/inqarticles/indexer/can_be_package_wrapped()
	return 0

#undef PAPER_BLANK_OPEN
#undef PAPER_BLANK_CLOSE
