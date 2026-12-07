// Portal panties and the portal light: a linked pair for ERP at any distance.
// Ported from Rivermist Hollow (sheetofseaweed/Rivermist-Hollow-Vanderlin).
// Art (portal.dmi, portal_panties.dmi) by Rivermist Hollow, CC-BY-SA 3.0. The cock focus reuses the wearer's own body sprite.

#define PORTAL_KNOT_TRAIT "portal_knot"

/// Finds the portal light linking these two people (or one person to themselves), held by either of them.
/proc/find_portal_light_between(mob/living/carbon/human/first, mob/living/carbon/human/second)
	if(!ishuman(first) || !ishuman(second))
		return null
	for(var/mob/living/carbon/human/holder as anything in list(first, second))
		for(var/obj/item/portal_light/light in holder.held_items)
			var/mob/living/carbon/human/wearer = light.get_wearer()
			if(!wearer)
				continue
			if(first == second)
				if(wearer == first)
					return light
				continue
			if(wearer != holder && (wearer == first || wearer == second))
				return light
	return null

/// This player's preferences, found by ckey while they are disconnected so their choices still hold.
/mob/proc/get_portal_prefs()
	RETURN_TYPE(/datum/preferences)
	if(client)
		return client.prefs
	return ckey ? GLOB.preferences_datums[ckey] : null

/// Whether this player opted in to portal devices: using them, being used through them, and seeing what they show.
/mob/proc/wants_portal_devices()
	return get_portal_prefs()?.portal_devices

/**
 * Whether this person can be reached through a portal: their portal devices and ERP preferences are both on.
 * It also gates what passes through on its own: their body and arousal on the light, the examine line and the emote relay.
 */
/mob/living/carbon/human/proc/portal_erp_allowed()
	var/datum/preferences/prefs = get_portal_prefs()
	return prefs?.sexable && prefs.portal_devices

/// Every portal light, so a player who turns portal devices on, or logs in with it on, can be shown their views.
GLOBAL_LIST_EMPTY(portal_lights)

/// Shows this player every portal light's view if they have portal devices on, or hides them all.
/client/proc/sync_portal_views()
	for(var/obj/item/portal_light/light as anything in GLOB.portal_lights)
		sync_portal_view(light)

/client/proc/sync_portal_view(obj/item/portal_light/light)
	if(!prefs?.portal_devices)
		images -= light.portal_view
	else if(!(light.portal_view in images))
		images += light.portal_view

/// After the portal devices toggle: update what they see, redraw a light showing them, and end their portal knot if they opted out.
/client/proc/portal_devices_changed()
	sync_portal_views()
	var/mob/living/carbon/human/human_mob = mob
	if(!istype(human_mob))
		return
	human_mob.refresh_portal_light()
	if(!prefs.portal_devices && human_mob.sexcon?.knot_portal_light)
		human_mob.sexcon.knot_remove()

/// This person's portal panties, if they are wearing a pair right now.
/mob/living/carbon/human/proc/get_worn_portal_panties()
	RETURN_TYPE(/obj/item/undies/portal)
	var/obj/item/undies/portal/portal_undies = underwear
	if(!istype(portal_undies) || portal_undies.get_wearer() != src)
		return null
	return portal_undies

/**
 * PORTAL LIGHT
 */
/obj/item/portal_light
	name = "portal light"
	desc = "A softly pulsing arcane device."
	icon = 'modular/icons/obj/lewd/portal.dmi'
	icon_state = "unpaired"
	w_class = WEIGHT_CLASS_SMALL
	grid_width = 32
	grid_height = 32
	var/obj/item/undies/portal/linked_underwear
	/// The top's sex controller while a knot is tied through this light, which locks the light and panties.
	var/datum/sex_controller/knot_sexcon
	/// world.time after which the "can't let go" reason may show again, so one attempt doesn't print it twice.
	var/next_knot_lock_notice = 0
	/// Which portal_glow_[n] colour the view shows, from the wearer's arousal. 0 while no one wears the pair.
	var/glow_step = 0
	/// Drawn over the plain light for players with portal devices on: the wearer's arousal glow, flesh and focused part.
	var/image/portal_view

/obj/item/portal_light/Initialize(mapload)
	. = ..()
	portal_view = image(icon, src, icon_state)
	portal_view.override = TRUE
	GLOB.portal_lights += src
	for(var/client/viewer in GLOB.clients)
		viewer.sync_portal_view(src)

/obj/item/portal_light/Destroy()
	break_knot_on_destroy()
	if(linked_underwear?.linked_light == src)
		linked_underwear.linked_light = null
	linked_underwear = null
	GLOB.portal_lights -= src
	for(var/client/viewer in GLOB.clients)
		viewer.images -= portal_view
	portal_view = null
	return ..()

/// Destroy helper: unlock both items now, then yank the knot free async (knot_remove sleeps).
/obj/item/portal_light/proc/break_knot_on_destroy()
	if(!knot_sexcon)
		return
	var/datum/sex_controller/knot_controller = knot_sexcon
	set_knot_lock(null)
	INVOKE_ASYNC(knot_controller, TYPE_PROC_REF(/datum/sex_controller, knot_remove), TRUE)

/obj/item/portal_light/examine(mob/user)
	. = ..()
	if(!user.wants_portal_devices())
		return
	var/view_line = portal_view_line(user)
	if(view_line)
		var/list/lines = .
		var/desc_index = desc ? lines.Find(span_info("[desc]")) : 0 // /atom/examine adds desc wrapped like this
		if(desc_index)
			lines.Insert(desc_index + 1, view_line)
		else
			lines += view_line
	if(!linked_underwear)
		. += span_info("It isn't linked to anything. Touch it to a pair of portal panties to link them.")
		return
	if(!get_wearer())
		. += span_info("It is linked, but there's no one on the other side.")
		return
	. += span_info("It is focused on their [linked_underwear.focus.name]. Middle-click to refocus.")

/// The focused part seen through the light, via the wearer's own examine descriptor.
/obj/item/portal_light/proc/portal_view_line(mob/user)
	var/mob/living/carbon/human/wearer = get_wearer()
	if(!wearer?.portal_erp_allowed())
		return null
	var/datum/portal_focus/focus = linked_underwear.focus
	if(!focus.available_on(wearer))
		return null
	if(focus.organ_slot && (focus.organ_slot in wearer.sexcon?.hidden_genitals)) // their choice to keep it undescribed
		return span_info("Through it, you glimpse their [focus.name].")
	var/datum/mob_descriptor/descriptor = MOB_DESCRIPTOR(focus.descriptor_type)
	var/view = descriptor.get_description_for_watcher(wearer, user)
	var/color = descriptor.get_descriptor_color(wearer, user)
	if(color)
		view = "<span style='color:[color]'>[view]</span>"
	return span_info("Through it, you see [view].")

/obj/item/portal_light/on_blocked_unequip(mob/user)
	if(!knot_sexcon || world.time < next_knot_lock_notice)
		return
	next_knot_lock_notice = world.time + 1 SECONDS
	to_chat(user, span_warning("I can't let go of [src]! Something is knotted through the portal. (Click the knot alert to pull free.)"))

/obj/item/portal_light/proc/get_wearer()
	return linked_underwear?.get_wearer()

/// Whoever is holding the light, in either hand.
/obj/item/portal_light/proc/get_holder()
	if(!ishuman(loc))
		return null
	var/mob/living/carbon/human/holder = loc
	if(!(src in holder.held_items))
		return null
	return holder

/obj/item/portal_light/proc/set_linked_underwear(obj/item/undies/portal/new_underwear)
	if(linked_underwear == new_underwear)
		update_portal_icon()
		return
	if(linked_underwear?.linked_light == src)
		linked_underwear.linked_light = null
	if(new_underwear?.linked_light && new_underwear.linked_light != src)
		var/obj/item/portal_light/old_light = new_underwear.linked_light
		old_light.linked_underwear = null
		old_light.update_portal_icon()
	linked_underwear = new_underwear
	if(new_underwear)
		new_underwear.linked_light = src
	update_portal_icon()

/// Locks the light in hand while top_sexcon's knot is tied through it. Null unlocks.
/obj/item/portal_light/proc/set_knot_lock(datum/sex_controller/top_sexcon)
	knot_sexcon = top_sexcon
	if(top_sexcon)
		ADD_TRAIT(src, TRAIT_NODROP, PORTAL_KNOT_TRAIT)
	else
		REMOVE_TRAIT(src, TRAIT_NODROP, PORTAL_KNOT_TRAIT)

/// Arousal to glow colour: green, lime, yellow, orange, then red from the climax threshold.
/proc/portal_glow_step(arousal)
	return clamp(round(arousal / 25) + 1, 1, 5)

/// The wearer's groin colour, resolved the way their body's genitals resolve it: skin tone, fur or scale colour, or chest colour.
/proc/portal_flesh_color(mob/living/carbon/human/wearer)
	var/list/sources = color_key_source_list_from_carbon(wearer)
	return sanitize_hexcolor(sources[KEY_CHEST_COLOR], 6, TRUE, "#ffffff")

/// Redraws the light. Everyone sees the plain device: unpaired, or a dark, empty portal while the pair is worn.
/obj/item/portal_light/proc/update_portal_icon()
	cut_overlays()
	icon_state = "unpaired"
	var/mob/living/carbon/human/wearer = get_wearer()
	if(wearer)
		icon_state = "paired_body"
		add_overlay(mutable_appearance(icon, "portal_glow_1"))
	portal_view.icon_state = icon_state
	portal_view.overlays = portal_view_layers(wearer)

/// What players with portal devices on see over the brass body. Nothing of the wearer shows unless they can be reached.
/obj/item/portal_light/proc/portal_view_layers(mob/living/carbon/human/wearer)
	glow_step = 0
	if(!wearer)
		return list()
	if(!wearer.portal_erp_allowed())
		glow_step = 1
		return list(mutable_appearance(icon, "portal_glow_1"))
	glow_step = portal_glow_step(wearer.sexcon?.arousal)
	. = list(mutable_appearance(icon, "portal_glow_[glow_step]"))
	var/flesh = portal_flesh_color(wearer)
	var/mutable_appearance/sleeve = mutable_appearance(icon, "portal_sleeve_normal")
	sleeve.color = flesh
	. += sleeve
	var/datum/portal_focus/focus = linked_underwear.focus
	if(!focus.overlay_state)
		var/mutable_appearance/cock = portal_cock_overlay(wearer)
		if(cock) // no usable sprite leaves the sleeve bare
			. += cock
		return
	var/mutable_appearance/organ = mutable_appearance(icon, focus.overlay_state)
	organ.color = gradient("#f37272", flesh, 0.35) // pink, warmed toward their own flesh
	. += organ

/// The wearer's arousal changed; their light redraws only when that crosses into another glow colour.
/datum/sex_controller/proc/portal_arousal_changed()
	var/mob/living/carbon/human/wearer = user
	if(!istype(wearer))
		return
	var/obj/item/portal_light/light = wearer.get_worn_portal_panties()?.linked_light
	if(light && light.glow_step != portal_glow_step(arousal) && wearer.portal_erp_allowed())
		light.update_portal_icon()

/// Side-on portal cocks, built once per look: "[accessory type]-[icon state]-[colours]" = icon.
GLOBAL_LIST_EMPTY(portal_cock_icons)

/// Multiplied over the cock so its root darkens into the portal. Columns 13-15 hold the root in every side-on frame.
GLOBAL_DATUM(portal_cock_root_shade, /icon)

/proc/portal_get_root_shade()
	if(!GLOB.portal_cock_root_shade)
		var/icon/shade = icon('icons/blanks/32x32.dmi', "nothing")
		shade.DrawBox("#ffffff", 1, 1, 32, 32)
		shade.DrawBox("#e8e2ec", 13, 1, 13, 32)
		shade.DrawBox("#c3b6cd", 14, 1, 14, 32)
		shade.DrawBox("#9687aa", 15, 1, 15, 32)
		GLOB.portal_cock_root_shade = shade
	return GLOB.portal_cock_root_shade

/**
 * The wearer's own cock, drawn side-on poking out of the portal: their shape, size, colours and current
 * soft or hard state, from the same cached sprites as their body. Null if there's nothing to draw.
 */
/obj/item/portal_light/proc/portal_cock_overlay(mob/living/carbon/human/wearer)
	var/obj/item/organ/penis/cock = wearer.getorganslot(ORGAN_SLOT_PENIS)
	if(!cock?.accessory_type)
		return null
	var/datum/sprite_accessory/penis/accessory = SPRITE_ACCESSORY(cock.accessory_type)
	if(!accessory)
		return null
	// Skips get_appearance(), which hides the cock whenever underwear is worn.
	var/state = accessory.get_icon_state(cock, null, wearer)
	if(!state)
		return null
	var/key = "[accessory.type]-[state]-[cock.accessory_colors]"
	var/icon/side_on = GLOB.portal_cock_icons[key]
	if(!side_on)
		for(var/mutable_appearance/layer as anything in accessory.get_overlay(state, cock.accessory_colors))
			if(!findtext(layer.icon_state, "_FRONT"))
				continue
			side_on = icon(layer.icon, layer.icon_state, WEST)
			side_on.Blend(portal_get_root_shade(), ICON_MULTIPLY)
			break
		if(!side_on)
			return null
		GLOB.portal_cock_icons[key] = side_on
	var/mutable_appearance/overlay = mutable_appearance(side_on)
	// Moves the groin of the body-scale frame (15, 9) onto the portal opening (12, 14), in BYOND pixel coordinates.
	overlay.pixel_x = -3
	overlay.pixel_y = 5
	return overlay

/// The wearer toggled their ERP or portal devices preference; their light shows or hides them to match.
/mob/living/carbon/human/proc/refresh_portal_light()
	get_worn_portal_panties()?.linked_light?.update_portal_icon()

/// The wearer's cock changed state; a light focused on it redraws to match.
/mob/living/carbon/human/proc/refresh_portal_cock()
	var/obj/item/undies/portal/portal_undies = get_worn_portal_panties()
	if(istype(portal_undies?.focus, /datum/portal_focus/cock))
		portal_undies.linked_light?.update_portal_icon()

/obj/item/portal_light/attack_self(mob/user)
	. = ..()
	var/mob/living/carbon/human/holder = user
	if(!istype(holder))
		return
	if(holder.get_active_held_item() != src)
		to_chat(holder, span_info("I need to hold the portal in my active hand."))
		return
	if(!linked_underwear)
		to_chat(holder, span_info("The portal isn't connected to anything!"))
		return
	var/mob/living/carbon/human/wearer = get_wearer()
	if(!wearer)
		to_chat(holder, span_info("There's no one on the other side!"))
		return
	// Same gate as starting a session by dragging yourself onto someone.
	if(!holder.can_do_sex())
		to_chat(holder, span_warning("I can't do this."))
		return
	if(!holder.client?.prefs?.sexable)
		to_chat(holder, span_warning("I don't want to touch anyone. (Your ERP preference, in the options)"))
		return
	if(!holder.client.prefs.portal_devices)
		to_chat(holder, span_warning("I don't want to use this. (Your portal devices preference, in the options)"))
		return
	if(!wearer.client?.prefs)
		to_chat(holder, span_warning("No one answers on the other side."))
		log_combat(holder, wearer, "tried portal ERP menu against d/ced")
		return
	if(!wearer.client.prefs.sexable)
		to_chat(holder, span_warning("The portal won't open. (Their ERP preference, in the options)"))
		log_combat(holder, wearer, "tried unwanted portal ERP menu against")
		return
	if(!wearer.client.prefs.portal_devices)
		to_chat(holder, span_warning("The portal won't open. (Their portal devices preference, in the options)"))
		log_combat(holder, wearer, "tried portal ERP menu against portal-devices-off")
		return
	holder.sexcon.start(wearer)

/obj/item/portal_light/MiddleClick(mob/user, params)
	. = ..()
	if(!ishuman(user) || !user.is_holding(src))
		return
	var/mob/living/carbon/human/wearer = get_wearer()
	if(!wearer)
		to_chat(user, span_info("There's no one on the other side!"))
		return
	if(knot_sexcon)
		to_chat(user, span_warning("The portal won't shift while something is knotted through it!"))
		return
	var/list/foci = GLOB.portal_foci
	var/start = foci.Find(linked_underwear.focus)
	for(var/step in 1 to length(foci))
		var/datum/portal_focus/candidate = foci[((start + step - 1) % length(foci)) + 1]
		if(!candidate.available_on(wearer))
			continue
		if(candidate == linked_underwear.focus)
			to_chat(user, span_info("There's nothing else to focus on."))
			return
		linked_underwear.focus = candidate
		to_chat(user, span_info("I refocus the portal on their [candidate.name]."))
		update_portal_icon()
		return

/**
 * PORTAL PAIR CASE
 * A one-use case holding a light and panties that are already linked. Crafted by mages, sold by the brassface and taken from loadout.
 */
/obj/item/portal_pair_case
	name = "portal pair case"
	desc = "A small gilded case holding a portal light and a pair of portal panties, already bound to one another."
	icon = 'modular/icons/obj/lewd/portal.dmi'
	icon_state = "box"
	w_class = WEIGHT_CLASS_SMALL
	grid_width = 32
	grid_height = 32

/obj/item/portal_pair_case/attack_self(mob/user)
	. = ..()
	var/obj/item/portal_light/light = new(get_turf(user))
	var/obj/item/undies/portal/panties = new(get_turf(user))
	light.set_linked_underwear(panties)
	user.playsound_local(get_turf(user), 'sound/foley/latch.ogg', 50, TRUE)
	to_chat(user, span_notice("I open [src]; a portal light and a pair of portal panties, already linked."))
	qdel(src)
	user.put_in_hands(light)
	user.put_in_hands(panties)

/**
 * PORTAL PANTIES
 */
/obj/item/undies/portal
	name = "portal panties"
	desc = "Laced with unstable portal magic."
	icon = 'modular/icons/obj/lewd/portal.dmi'
	icon_state = "panties"
	sprite_acc = /datum/sprite_accessory/underwear/portal
	var/obj/item/portal_light/linked_light
	/// The part the portal opens onto.
	var/datum/portal_focus/focus
	/// world.time after which the next twitch line may show beside the wearer.
	var/next_twitch = 0

/obj/item/undies/portal/Initialize(mapload)
	. = ..()
	focus = locate(/datum/portal_focus/cunt) in GLOB.portal_foci
	// Build the feature here so /obj/item/undies/attack doesn't spawn a spare pair through set_accessory_type().
	undies_feature = new /datum/bodypart_feature/underwear()
	undies_feature.accessory_type = sprite_acc

/obj/item/undies/portal/Destroy()
	linked_light?.break_knot_on_destroy()
	var/obj/item/portal_light/old_light = linked_light
	if(old_light?.linked_underwear == src)
		old_light.linked_underwear = null
	linked_light = null
	old_light?.update_portal_icon()
	return ..()

/obj/item/undies/portal/examine(mob/user)
	. = ..()
	. += span_info((linked_light ? "It is linked to a portal light." : "It isn't linked. Touch a portal light to it to link them."))

/obj/item/undies/portal/proc/get_wearer()
	if(!ishuman(loc))
		return null
	var/mob/living/carbon/human/wearer = loc
	if(wearer.underwear != src)
		return null
	return wearer

/obj/item/undies/portal/attack(mob/M, mob/user, def_zone)
	. = ..()
	var/mob/living/carbon/human/wearer = get_wearer()
	if(wearer && wearer == M)
		on_worn(wearer)

/// Focuses on the first part the new wearer has.
/obj/item/undies/portal/proc/on_worn(mob/living/carbon/human/wearer)
	for(var/datum/portal_focus/candidate as anything in GLOB.portal_foci)
		if(candidate.available_on(wearer))
			focus = candidate
			break
	if(wearer.wants_portal_devices())
		to_chat(wearer, span_info(focus.worn_line))
	linked_light?.update_portal_icon()

/obj/item/undies/portal/can_be_worn_by(mob/living/carbon/human/new_wearer, mob/user)
	if(new_wearer.wants_portal_devices())
		return TRUE
	if(user == new_wearer)
		to_chat(user, span_warning("I don't want to wear these. (Your portal devices preference, in the options)"))
	else
		to_chat(user, span_warning("[new_wearer] can't wear these. (Their portal devices preference, in the options)"))
	return FALSE

/obj/item/undies/portal/can_be_removed(mob/user)
	if(linked_light?.knot_sexcon)
		to_chat(user, span_warning("[src] won't budge while something is knotted through the portal!"))
		return FALSE
	return TRUE

/obj/item/undies/portal/on_removed(mob/living/carbon/human/old_wearer)
	linked_light?.update_portal_icon()

/obj/item/undies/portal/attackby(obj/item/I, mob/user, params)
	if(!istype(I, /obj/item/portal_light))
		return ..()
	var/obj/item/portal_light/light = I
	if(light.knot_sexcon || linked_light?.knot_sexcon)
		to_chat(user, span_warning("The link won't change while something is knotted through it!"))
		return TRUE
	if(linked_light == light)
		light.set_linked_underwear(null)
		to_chat(user, span_notice("I unlink [light] from [src]."))
		return TRUE
	light.set_linked_underwear(src)
	to_chat(user, span_notice("I link [light] to [src]."))
	return TRUE

/datum/sprite_accessory/underwear/portal
	name = "Portal Panties"
	icon = 'modular/icons/mob/lewd/portal_panties.dmi'
	icon_state = "panties"
	underwear_type = /obj/item/undies/portal
	color_disabled = TRUE

/datum/sprite_accessory/underwear/portal/get_icon_state(obj/item/organ/organ, obj/item/bodypart/bodypart, mob/living/carbon/owner)
	if(owner.gender == FEMALE)
		return "panties_f"
	return "panties"

/**
 * EMOTE RELAY
 * The wearer's emotes reach whoever holds the linked light, names swapped for "someone".
 */
/mob/living/carbon/human/proc/relay_emote_through_portal(message)
	if(!message)
		return
	var/mob/living/carbon/human/holder = get_worn_portal_panties()?.linked_light?.get_holder()
	if(!holder || holder == src || !holder.client)
		return
	if(!portal_erp_allowed() || !holder.portal_erp_allowed())
		return
	if(holder in hearers(DEFAULT_MESSAGE_RANGE, src)) // close enough to have seen it anyway
		return
	var/list/names = list()
	for(var/candidate in list(real_name, name, get_visible_name(), get_face_name("")))
		if(istext(candidate) && length(candidate))
			names |= candidate
	// Longest first, so a full name is swapped before a shorter name inside it.
	sortTim(names, GLOBAL_PROC_REF(cmp_text_length_dsc))
	for(var/candidate in names)
		message = replacetext(message, candidate, "someone")
	to_chat(holder, span_love("<i>Through the portal,</i> someone [message]"))

#undef PORTAL_KNOT_TRAIT
