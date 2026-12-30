/*
	The hud datum
	Used to show and hide huds for all the different mob types,
	including inventories and item quick actions.
*/

// The default UI style is the first one in the list
GLOBAL_LIST_INIT(available_ui_styles, sortList(list(
	"Rogue" = 'icons/mob/roguehud.dmi')))

/proc/ui_style2icon(ui_style, datum/preferences/prefs)
	if(ui_style == "Rogue" && prefs)
		return prefs.get_roguehud_icon()
	return GLOB.available_ui_styles[ui_style] || GLOB.available_ui_styles[GLOB.available_ui_styles[1]]

/proc/roguehud_icon_for_palette(palette)
	switch(palette)
		if(HUD_COLORBLIND_DEUTERANOPIA)
			return 'icons/mob/roguehud_deuten.dmi'
		if(HUD_COLORBLIND_PROTANOPIA)
			return 'icons/mob/roguehud_protan.dmi'
		if(HUD_COLORBLIND_TRITANOPIA)
			return 'icons/mob/roguehud_tritan.dmi'
	return 'icons/mob/roguehud.dmi'

/proc/rogueheat_icon_for_palette(palette)
	switch(palette)
		if(HUD_COLORBLIND_DEUTERANOPIA)
			return 'icons/mob/rogueheat_deuten.dmi'
		if(HUD_COLORBLIND_PROTANOPIA)
			return 'icons/mob/rogueheat_protan.dmi'
		if(HUD_COLORBLIND_TRITANOPIA)
			return 'icons/mob/rogueheat_tritan.dmi'
	return 'icons/mob/rogueheat.dmi'

/proc/is_hud_colorblind_palette(palette)
	switch(palette)
		if(HUD_COLORBLIND_NONE)
			return TRUE
		if(HUD_COLORBLIND_DEUTERANOPIA)
			return TRUE
		if(HUD_COLORBLIND_PROTANOPIA)
			return TRUE
		if(HUD_COLORBLIND_TRITANOPIA)
			return TRUE
	return FALSE

/proc/is_roguehud_palette_icon(hud_icon)
	return hud_icon == 'icons/mob/roguehud.dmi' \
		|| hud_icon == 'icons/mob/roguehud_deuten.dmi' \
		|| hud_icon == 'icons/mob/roguehud_protan.dmi' \
		|| hud_icon == 'icons/mob/roguehud_tritan.dmi'

/proc/is_rogueheat_palette_icon(hud_icon)
	return hud_icon == 'icons/mob/rogueheat.dmi' \
		|| hud_icon == 'icons/mob/rogueheat_deuten.dmi' \
		|| hud_icon == 'icons/mob/rogueheat_protan.dmi' \
		|| hud_icon == 'icons/mob/rogueheat_tritan.dmi'

/proc/hud_colorblind_palette_options()
	return list(
		list("value" = HUD_COLORBLIND_NONE, "label" = "Default"),
		list("value" = HUD_COLORBLIND_DEUTERANOPIA, "label" = "Deuteranopia"),
		list("value" = HUD_COLORBLIND_PROTANOPIA, "label" = "Protanopia"),
		list("value" = HUD_COLORBLIND_TRITANOPIA, "label" = "Tritanopia"),
	)

/datum/hud
	var/mob/mymob
	var/mob/living/carbon/human/human_owner

	var/hud_shown = TRUE			//Used for the HUD toggle (F12)
	var/hud_version = HUD_STYLE_STANDARD	//Current displayed version of the HUD
	var/inventory_shown = TRUE		//Equipped item inventory
	var/hotkey_ui_hidden = FALSE	//This is to hide the buttons that can be used via hotkeys. (hotkeybuttons list of buttons)

	var/atom/movable/screen/ling/chems/lingchemdisplay
	var/atom/movable/screen/ling/sting/lingstingdisplay

	var/atom/movable/screen/blobpwrdisplay

	var/atom/movable/screen/devil/soul_counter/devilsouldisplay

	var/atom/movable/screen/act_intent/action_intent
	var/atom/movable/screen/grain
	var/atom/movable/screen/scannies
	var/atom/movable/screen/act_intent/rogintent/magic/spell_intent
	var/atom/movable/screen/zone_sel/zone_select
	var/atom/movable/screen/pull_icon
	var/atom/movable/screen/rest_icon
	var/atom/movable/screen/throw_catch/throw_icon
	var/atom/movable/screen/module_store_icon
	var/atom/movable/screen/backhudl
	var/atom/movable/screen/hsover
	var/atom/movable/screen/tempover
	var/atom/movable/screen/quad_intents/quad_intents
	var/atom/movable/screen/give_intent/give_intent
	var/atom/movable/screen/def_intent/def_intent
	var/atom/movable/screen/fov
	var/atom/movable/screen/fov_blocker
	var/atom/movable/screen/clock
	var/atom/movable/screen/stress/stressies
	var/atom/movable/screen/cmode_button
	var/atom/movable/screen/rmbintent/rmb_intent
	var/atom/movable/screen/eye_intent/eye_intent

	var/list/static_inventory = list() //the screen objects which are static
	var/list/toggleable_inventory = list() //the screen objects which can be hidden
	var/list/atom/movable/screen/hotkeybuttons = list() //the buttons that can be used via hotkeys
	var/list/infodisplay = list() //the screen objects that display mob info (health, alien plasma, etc...)
	var/list/screenoverlays = list() //the screen objects used as whole screen overlays (flash, damageoverlay, etc...)
	var/list/inv_slots[SLOTS_AMT] // /atom/movable/screen/inventory objects, ordered by their slot ID.
	var/list/hand_slots // /atom/movable/screen/inventory/hand objects, assoc list of "[held_index]" = object
	var/list/atom/movable/screen/plane_master/plane_masters = list() // see "appearance_flags" in the ref, assoc list of "[plane]" = object
	/// Whether the world planes currently have the dichromatic palette applied.
	var/dichromatic_vision_enabled = FALSE

	var/atom/movable/screen/action_button_toggle
	var/action_buttons_hidden = FALSE
	var/rearrange_mode = FALSE
	var/next_rearrange_hint = 0

	var/atom/movable/screen/healths
	var/atom/movable/screen/bloods
	var/atom/movable/screen/healthdoll
	var/atom/movable/screen/internals
	var/atom/movable/screen/stamina/stamina
	var/atom/movable/screen/energy/energy
	var/atom/movable/screen/temperature
	var/atom/movable/screen/bloodpool/bloodpool
	var/atom/movable/screen/feint_bar

	var/image/object_overlay
	var/atom/movable/screen/overlay_curloc

	// subtypes can override this to force a specific UI style
	var/ui_style

	var/atom/movable/screen/read/reads
	var/atom/movable/screen/textl
	var/atom/movable/screen/textr
	var/atom/movable/screen/vis_holder/vis_holder

/datum/hud/New(mob/owner)
	mymob = owner
	action_button_toggle = new /atom/movable/screen/action_button_toggle(null, src)
	if(ishuman(owner))
		human_owner = owner

	if (!ui_style)
		// will fall back to the default if any of these are null
		ui_style = ui_style2icon(owner.client && owner.client.prefs && owner.client.prefs.UI_style, owner.client?.prefs)

	if(!hand_slots)
		hand_slots = list()
	else
		hand_slots.Cut()

	vis_holder = new(null, src)

	for(var/mytype in subtypesof(/atom/movable/screen/plane_master))
		var/atom/movable/screen/plane_master/instance = new mytype()
		plane_masters["[instance.plane]"] = instance
		instance.backdrop(mymob)
	RegisterSignal(mymob, list(SIGNAL_ADDTRAIT(TRAIT_DICHROMATIC), SIGNAL_REMOVETRAIT(TRAIT_DICHROMATIC)), PROC_REF(update_dichromatic_vision))
	update_dichromatic_vision()

/datum/hud/new_player/New(mob/owner)
	..()
	scannies = new /atom/movable/screen/scannies
	scannies.hud = src
	static_inventory += scannies
	if(owner.client?.prefs?.crt == TRUE)
		scannies.alpha = 70

/datum/hud/new_player/New(mob/owner)
	..()
	grain = new /atom/movable/screen/grain
	grain.hud = src
	static_inventory += grain
	if(owner.client?.prefs?.grain == TRUE)
		grain.alpha = 55

/datum/hud/Destroy()
	UnregisterSignal(mymob, list(SIGNAL_ADDTRAIT(TRAIT_DICHROMATIC), SIGNAL_REMOVETRAIT(TRAIT_DICHROMATIC)))
	if(mymob.hud_used == src)
		mymob.hud_used = null

	QDEL_NULL(bloodpool)
	QDEL_NULL(vis_holder)
	QDEL_NULL(module_store_icon)
	QDEL_LIST(static_inventory)

	inv_slots.Cut()
	action_intent = null
	zone_select = null
	pull_icon = null
	backhudl = null

	QDEL_LIST(toggleable_inventory)
	QDEL_LIST(hotkeybuttons)
	throw_icon = null
	QDEL_LIST(infodisplay)

	healths = null
	healthdoll = null
	internals = null
	devilsouldisplay = null
	blobpwrdisplay = null

	QDEL_NULL(action_button_toggle)
	QDEL_LIST_ASSOC_VAL(plane_masters)
	QDEL_LIST(screenoverlays)
	mymob = null
	human_owner = null

	return ..()

/datum/hud/proc/get_human_owner()
	return human_owner

/datum/hud/proc/claim_screen(atom/movable/screen/screen_object)
	if(screen_object)
		screen_object.set_new_hud(src)
	return screen_object

/mob/proc/create_mob_hud()
	if(!client || hud_used)
		return
	hud_used = new hud_type(src)
	update_sight()
	SEND_SIGNAL(src, COMSIG_MOB_HUD_CREATED)

//Version denotes which style should be displayed. blank or 0 means "next version"
/datum/hud/proc/show_hud(version = 0, mob/viewmob)
	if(!ismob(mymob))
		return FALSE
	var/mob/screenmob = viewmob || mymob
	if(!screenmob.client)
		return FALSE

	// Mutates the shared hud objects, so follow the owner's prefs, not the viewer's (observers would rewrite our UI)
	update_colorblind_hud_palette(mymob?.client?.prefs)

	screenmob.client.screen = list()
	screenmob.client.apply_clickcatcher()

	var/display_hud_version = version
	if(!display_hud_version)	//If 0 or blank, display the next hud version
		display_hud_version = hud_version + 1
	if(display_hud_version > HUD_VERSIONS)	//If the requested version number is greater than the available versions, reset back to the first version
		display_hud_version = 1

	if(vis_holder)
		screenmob.client.screen += vis_holder

	switch(display_hud_version)
		if(HUD_STYLE_STANDARD)	//Default HUD
			hud_shown = TRUE	//Governs behavior of other procs
			if(static_inventory.len)
				screenmob.client.screen += static_inventory
			if(toggleable_inventory.len && screenmob.hud_used && screenmob.hud_used.inventory_shown)
				screenmob.client.screen += toggleable_inventory
			if(hotkeybuttons.len && !hotkey_ui_hidden)
				screenmob.client.screen += hotkeybuttons
			if(infodisplay.len)
				screenmob.client.screen += infodisplay

			if(action_button_toggle && screenmob.actions.len)
				screenmob.client.screen += action_button_toggle

			if(action_intent)
				action_intent.screen_loc = initial(action_intent.screen_loc) //Restore intent selection to the original position

		if(HUD_STYLE_REDUCED)	//Reduced HUD
			hud_shown = FALSE	//Governs behavior of other procs
			if(static_inventory.len)
				screenmob.client.screen -= static_inventory
			if(toggleable_inventory.len)
				screenmob.client.screen -= toggleable_inventory
			if(hotkeybuttons.len)
				screenmob.client.screen -= hotkeybuttons
			if(infodisplay.len)
				screenmob.client.screen += infodisplay

			//These ones are a part of 'static_inventory', 'toggleable_inventory' or 'hotkeybuttons' but we want them to stay
			for(var/h in hand_slots)
				var/atom/movable/screen/hand = hand_slots[h]
				if(hand)
					screenmob.client.screen += hand
			if(action_intent)
				screenmob.client.screen += action_intent		//we want the intent switcher visible
				action_intent.screen_loc = ui_acti_alt	//move this to the alternative position, where zone_select usually is.

		if(HUD_STYLE_NOHUD)	//No HUD
			hud_shown = FALSE	//Governs behavior of other procs
			if(static_inventory.len)
				screenmob.client.screen -= static_inventory
			if(toggleable_inventory.len)
				screenmob.client.screen -= toggleable_inventory
			if(hotkeybuttons.len)
				screenmob.client.screen -= hotkeybuttons
			if(infodisplay.len)
				screenmob.client.screen -= infodisplay

	hud_version = display_hud_version
	persistent_inventory_update(screenmob)
	screenmob.update_action_buttons(1)
	reorganize_alerts()
	screenmob.reload_fullscreen()
	update_parallax_pref(screenmob)

	// ensure observers get an accurate and up-to-date view
	if (!viewmob)
		plane_masters_update()
		for(var/M in mymob.observers)
			show_hud(hud_version, M)
	else if (viewmob.hud_used)
		viewmob.hud_used.plane_masters_update()
		//A rebuild empties the screen of the watcher, so hand back the overlays and alerts we lend them.
		var/mob/dead/observer/watcher = viewmob
		if(istype(watcher) && watcher.observetarget == mymob)
			watcher.sync_observed_screens()

	return TRUE

/datum/hud/proc/plane_masters_update()
	//A watcher borrows the planes of the mob it observes. Filters, render targets and pulses on those planes then reach it too.
	var/mob/dead/observer/watcher = mymob
	if(istype(watcher) && watcher.observetarget?.hud_used)
		for(var/thing in plane_masters)
			mymob.client?.screen -= plane_masters[thing]
		watcher.sync_observed_planes()
		return

	// Plane masters are always shown to OUR mob, never to observers
	for(var/thing in plane_masters)
		var/atom/movable/screen/plane_master/PM = plane_masters[thing]
		PM.backdrop(mymob)
		mymob.client?.screen += PM
	update_dichromatic_vision()

/// Restrict this palette to the visible world planes; HUD, screen overlays and render masks are untouched.
/datum/hud/proc/update_dichromatic_vision()
	SIGNAL_HANDLER
	var/enabled = HAS_TRAIT(mymob, TRAIT_DICHROMATIC)
	// Supernatural blood sight must take precedence over ordinary colour perception.
	if(enabled)
		var/obj/item/organ/eyes/night_vision/vampire/eyes = mymob.getorganslot(ORGAN_SLOT_EYES)
		if(istype(eyes) && eyes.sight_owns_planes())
			enabled = FALSE
	if(enabled == dichromatic_vision_enabled)
		return
	dichromatic_vision_enabled = enabled
	for(var/plane_key in plane_masters)
		var/atom/movable/screen/plane_master/PM = plane_masters[plane_key]
		switch(PM.plane)
			if(PLANE_SPACE_PARALLAX, OPENSPACE_PLANE, OPENSPACE_BACKDROP_PLANE, FLOOR_PLANE, WALL_PLANE, GAME_PLANE_LOWER, GAME_PLANE, GAME_PLANE_FOV_HIDDEN, GAME_PLANE_UPPER, GAME_PLANE_HIGHEST, GAME_PLANE_FOV_SELF, WEATHER_PLANE, WEATHER_EFFECT_PLANE, LIGHTING_PLANE, O_LIGHTING_VISUAL_PLANE)
				PM.color = enabled ? DICHROMATIC_VISION_MATRIX : initial(PM.color)

/datum/hud/human/show_hud(version = 0,mob/viewmob)
	. = ..()
	if(!.)
		return
	var/mob/screenmob = viewmob || mymob
	hidden_inventory_update(screenmob)

/datum/hud/proc/hidden_inventory_update()
	return

/datum/hud/proc/persistent_inventory_update(mob/viewer)
	if(!mymob)
		return

/datum/hud/proc/update_ui_style(new_ui_style)
	// do nothing if overridden by a subtype or already on that style
	if (initial(ui_style) || ui_style == new_ui_style)
		return

	for(var/atom/item in static_inventory + toggleable_inventory + hotkeybuttons + infodisplay + screenoverlays + inv_slots)
		if (item.icon == ui_style)
			item.icon = new_ui_style

	ui_style = new_ui_style
	build_hand_slots()
//	hide_actions_toggle.InitialiseIcon(src)

/datum/hud/proc/update_colorblind_hud_palette(datum/preferences/prefs)
	if(!prefs)
		prefs = mymob?.client?.prefs
	if(!prefs)
		return

	var/list/screen_objects = static_inventory + toggleable_inventory + hotkeybuttons + infodisplay + screenoverlays + inv_slots
	if(hand_slots)
		for(var/held_index in hand_slots)
			screen_objects += hand_slots[held_index]
	if(mymob?.client)
		screen_objects += mymob.client.screen

	for(var/screen_item as anything in screen_objects)
		var/atom/movable/screen/screen_object = screen_item
		if(istype(screen_object))
			screen_object.apply_colorblind_hud_palette(prefs)

/client/proc/refresh_colorblind_hud_palette()
	if(!prefs || !mob?.hud_used)
		return
	var/datum/hud/used_hud = mob.hud_used
	used_hud.update_ui_style(ui_style2icon(prefs.UI_style, prefs))
	used_hud.update_colorblind_hud_palette(prefs)
	mob.update_a_intents()
	if(used_hud.rmb_intent)
		used_hud.rmb_intent.update_icon()
	used_hud.show_hud(used_hud.hud_version)

//Triggered when F12 is pressed (Unless someone changed something in the DMF)
/mob/verb/button_pressed_F12()
	set name = "F12"
	set hidden = TRUE

	if(hud_used && client)
		hud_used.show_hud() //Shows the next hud preset
		to_chat(usr, span_info("Switched HUD mode. Press F12 to toggle."))
	else
		to_chat(usr, span_warning("This mob type does not use a HUD."))


//(re)builds the hand ui slots, throwing away old ones
//not really worth jugglying existing ones so we just scrap+rebuild
//9/10 this is only called once per mob and only for 2 hands
/datum/hud/proc/build_hand_slots()
	for(var/h in hand_slots)
		var/atom/movable/screen/inventory/hand/H = hand_slots[h]
		if(H)
			static_inventory -= H
	if(hand_slots)
		hand_slots.Cut()
	else
		hand_slots = list()
	var/atom/movable/screen/inventory/hand/hand_box
	for(var/i in 1 to mymob.held_items.len)
		hand_box = new /atom/movable/screen/inventory/hand()
		hand_box.name = mymob.get_held_index_name(i)
		hand_box.icon = ui_style
		hand_box.icon_state = "hand_[mymob.held_index_to_dir(i)]"
		if(isliving(mymob))
			var/mob/living/liv_mymob = mymob
			if(i == liv_mymob.domhand)
				hand_box.icon_state += "_dom"
		hand_box.screen_loc = ui_hand_position(i)
		hand_box.held_index = i
		hand_slots["[i]"] = hand_box
		claim_screen(hand_box)
		static_inventory += hand_box
		hand_box.update_hand_vis()

	var/i = 1
	for(var/atom/movable/screen/swap_hand/SH in static_inventory)
		SH.screen_loc = ui_swaphand_position(mymob,!(i % 2) ? 2: 1)
		i++
	for(var/atom/movable/screen/human/equip/E in static_inventory)
		E.screen_loc = ui_equip_position(mymob)

	if(ismob(mymob) && mymob.hud_used == src)
		show_hud(hud_version)

/datum/hud/proc/update_locked_slots()
	return

/atom/movable/screen/vis_holder
	icon = ""
	invisibility = INVISIBILITY_MAXIMUM

/datum/hud/proc/initialize_bloodpool()
	bloodpool = new /atom/movable/screen/bloodpool(null, src)
	infodisplay += bloodpool
	show_hud(HUD_STYLE_STANDARD)

/datum/hud/proc/shutdown_bloodpool()
	infodisplay -= bloodpool
	QDEL_NULL(bloodpool)
