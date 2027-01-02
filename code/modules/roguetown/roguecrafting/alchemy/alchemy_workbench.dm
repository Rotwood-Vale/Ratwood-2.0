/datum/crafting_recipe/roguetown/engineering/alch_workbench
	name = "Great Alchemical Laboratory"
	category = "Machines"
	result = /obj/machinery/alch_workbench
	reqs = list(
		/obj/item/natural/wood/plank = 6,
		/obj/item/ingot/iron = 2,
		/obj/item/reagent_containers/glass/bottle/alchemical = 4
	)
	verbage_simple = "assemble"
	verbage = "assembles"
	skillcraft = /datum/skill/craft/alchemy
	craftdiff = 3

/// Advanced alchemical workstation supporting high-tier potion, rainbow mutations, and synthesis recipes.
/obj/machinery/alch_workbench
	name = "Great Alchemical Laboratory"
	desc = "A massive professional workstation for advanced distillation and high-tier alchemy."
	icon = 'icons/roguetown/misc/workbench.dmi'
	icon_state = "labs4"
	density = TRUE
	anchored = TRUE
	interaction_flags_atom = INTERACT_ATOM_ATTACK_HAND | INTERACT_ATOM_UI_INTERACT

	bound_width = 64
	bound_height = 32
	bound_x = 0
	bound_y = 0
	pixel_x = 0
	pixel_y = -16
	/// Whether the laboratory heating burners are currently active.
	var/on = TRUE
	/// Maximum number of ingredient items allowed
	var/maxingredients = 3
	/// Shared brewing controller handling recipes and distillation state.
	var/datum/alch_brewer/brewer
	/// Core catalyst item inserted into the synthesis slot.
	var/obj/item/synth_item = null
	/// First reagent container inserted into the synthesis infusion slot.
	var/obj/item/reagent_containers/synth_vessel_1 = null
	/// Second reagent container inserted into the synthesis infusion slot.
	var/obj/item/reagent_containers/synth_vessel_2 = null
	/// Finished item produced by synthesis waiting to be claimed.
	var/obj/item/synth_result_item = null

/obj/machinery/alch_workbench/Initialize(mapload)
	. = ..()
	create_reagents(500, DRAINABLE | AMOUNT_VISIBLE | REFILLABLE | TRANSPARENT)
	brewer = new(src, maxingredients, TRUE, TRUE, 4, TRUE)
	update_icon()

/obj/machinery/alch_workbench/Destroy()
	QDEL_NULL(brewer)
	QDEL_NULL(synth_item)
	QDEL_NULL(synth_vessel_1)
	QDEL_NULL(synth_vessel_2)
	QDEL_NULL(synth_result_item)
	return ..()

/obj/machinery/alch_workbench/on_reagent_change(changetype)
	. = ..()
	update_icon()

/obj/machinery/alch_workbench/update_icon()
	. = ..()
	cut_overlays()
	icon_state = "labs4"

	if(reagents && reagents.total_volume > 0)
		var/mutable_appearance/filling = mutable_appearance(icon, "cauldron_full")
		filling.color = mix_color_from_reagents(reagents.reagent_list)
		filling.alpha = mix_alpha_from_reagents(reagents.reagent_list)
		add_overlay(filling)

/obj/machinery/alch_workbench/proc/check_synthesis_recipe()
	for(var/datum/alch_synthesis_recipe/recipe in GLOB.alch_synthesis_recipes)
		if(!recipe.name)
			continue

		if(recipe.req_item)
			if(!synth_item || !istype(synth_item, recipe.req_item))
				continue
		else if(synth_item)
			continue

		var/match_direct = check_vessel_match(synth_vessel_1, recipe.req_reagents_1) && check_vessel_match(synth_vessel_2, recipe.req_reagents_2)
		var/match_swapped = check_vessel_match(synth_vessel_1, recipe.req_reagents_2) && check_vessel_match(synth_vessel_2, recipe.req_reagents_1)

		if(match_direct || match_swapped)
			return recipe

	return null

/obj/machinery/alch_workbench/proc/check_vessel_match(obj/item/reagent_containers/vessel, list/req_reagents)
	if(!length(req_reagents))
		return TRUE
	if(!vessel || !vessel.reagents)
		return FALSE
	for(var/reagent_path in req_reagents)
		if(vessel.reagents.get_reagent_amount(reagent_path) < req_reagents[reagent_path])
			return FALSE
	return TRUE

/obj/machinery/alch_workbench/proc/get_vessel_data(obj/item/reagent_containers/vessel)
	if(!vessel)
		return null
	var/list/reags = list()
	if(vessel.reagents)
		for(var/datum/reagent/reagent_datum in vessel.reagents.reagent_list)
			reags += list(list("name" = reagent_datum.name, "vol" = round(reagent_datum.volume, 0.1), "color" = reagent_datum.color || "#3498db"))
	return list(
		"name" = vessel.name,
		"cur" = vessel.reagents ? round(vessel.reagents.total_volume, 0.1) : 0,
		"max" = vessel.reagents ? vessel.reagents.maximum_volume : 30,
		"icon" = "[vessel.icon]",
		"icon_state" = vessel.icon_state,
		"contents" = reags
	)

/obj/machinery/alch_workbench/proc/format_reagent_reqs(list/req_list)
	var/list/out = list()
	if(!length(req_list))
		return out
	for(var/reag_path in req_list)
		var/datum/reagent/reagent_type = reag_path
		var/datum/reagent/proto = GLOB.chemical_reagents_list ? GLOB.chemical_reagents_list[reag_path] : null
		var/reag_name = proto ? proto.name : initial(reagent_type.name)
		var/reag_color = (proto ? proto.color : initial(reagent_type.color)) || "#527494"
		out += list(list(
			"name" = reag_name,
			"vol" = req_list[reag_path],
			"color" = reag_color
		))
	return out

/obj/machinery/alch_workbench/attackby(obj/item/item, mob/user, params)
	if(istype(item) && brewer?.try_insert(item, user))
		return TRUE
	return ..()

/obj/machinery/alch_workbench/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AlchemyWorkbench", name)
		ui.open()

/obj/machinery/alch_workbench/ui_assets(mob/user)
	return list(
		get_asset_datum(/datum/asset/simple/alchemy_ui)
	)

/obj/machinery/alch_workbench/process()
	..()
	brewer?.process_brewing(on)

/obj/machinery/alch_workbench/ui_data(mob/user)
	var/list/data = brewer.build_ui_data(user, on)
	data["upgrade_lvl"] = 4

	data["synth_item"] = synth_item ? list(
		"name" = synth_item.name,
		"icon" = "[synth_item.icon]",
		"icon_state" = synth_item.icon_state
	) : null

	data["synth_vessel_1"] = get_vessel_data(synth_vessel_1)
	data["synth_vessel_2"] = get_vessel_data(synth_vessel_2)

	data["synth_result"] = synth_result_item ? list(
		"name" = synth_result_item.name,
		"icon" = "[synth_result_item.icon]",
		"icon_state" = synth_result_item.icon_state
	) : null

	var/datum/alch_synthesis_recipe/matched_synth = check_synthesis_recipe()
	data["matched_synth_recipe"] = matched_synth ? matched_synth.name : null
	data["matched_synth_desc"] = matched_synth ? matched_synth.desc : null

	var/alch_skill = user.get_skill_level(/datum/skill/craft/alchemy)
	var/list/synth_recipes_data = list()
	for(var/datum/alch_synthesis_recipe/synth_recipe in GLOB.alch_synthesis_recipes)
		if(!synth_recipe.name || (!synth_recipe.result_item && !length(synth_recipe.result_reagents)))
			continue
		var/req_item_name = null
		if(synth_recipe.req_item)
			var/obj/item/req_proto = synth_recipe.req_item
			req_item_name = initial(req_proto.name)
		var/res_item_name = null
		if(synth_recipe.result_item)
			var/obj/item/res_proto = synth_recipe.result_item
			res_item_name = initial(res_proto.name)

		synth_recipes_data += list(list(
			"name" = synth_recipe.name,
			"desc" = synth_recipe.desc,
			"skill" = SSskills.level_names_plain[synth_recipe.skill_required],
			"skill_met" = (alch_skill >= synth_recipe.skill_required),
			"req_item" = req_item_name,
			"req_v1" = format_reagent_reqs(synth_recipe.req_reagents_1),
			"req_v2" = format_reagent_reqs(synth_recipe.req_reagents_2),
			"result_item" = res_item_name,
			"result_reagents" = format_reagent_reqs(synth_recipe.result_reagents)
		))
	data["synth_recipes"] = synth_recipes_data

	return data

/obj/machinery/alch_workbench/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return TRUE

	var/mob/user = usr
	if(brewer.handle_ui_act(action, params, user, on))
		return TRUE

	switch(action)
		if("toggle_fire")
			on = !on
			update_icon()
			return TRUE

		if("insert_synth_item")
			var/obj/item/held_item = user.get_active_held_item()
			if(!held_item || synth_item)
				return TRUE
			if(user.transferItemToLoc(held_item, src))
				synth_item = held_item
				update_icon()
			return TRUE

		if("remove_synth_item")
			if(synth_item)
				if(!user.put_in_hands(synth_item))
					synth_item.forceMove(get_turf(user))
				synth_item = null
				update_icon()
			return TRUE

		if("insert_synth_vessel")
			var/slot = params["slot"]
			if((slot == "1" && synth_vessel_1) || (slot != "1" && synth_vessel_2))
				return TRUE
			var/obj/item/reagent_containers/container = user.get_active_held_item()
			if(!istype(container))
				to_chat(user, span_warning("In your hand must be a reagent container"))
				return TRUE
			if(user.transferItemToLoc(container, src))
				if(slot == "1")
					synth_vessel_1 = container
				else
					synth_vessel_2 = container
				update_icon()
			return TRUE

		if("remove_synth_vessel")
			var/slot = params["slot"]
			var/obj/item/target = (slot == "1") ? synth_vessel_1 : synth_vessel_2
			if(target)
				if(!user.put_in_hands(target))
					target.forceMove(get_turf(user))
				if(slot == "1")
					synth_vessel_1 = null
				else
					synth_vessel_2 = null
				update_icon()
			return TRUE

		if("take_synth_result")
			if(synth_result_item)
				if(!user.put_in_hands(synth_result_item))
					synth_result_item.forceMove(get_turf(user))
				synth_result_item = null
				update_icon()
			return TRUE

		if("do_synthesis")
			if(synth_result_item)
				to_chat(user, span_warning("First, take the finished item from the result slot."))
				return TRUE

			var/datum/alch_synthesis_recipe/recipe = check_synthesis_recipe()
			if(!recipe)
				to_chat(user, span_warning("The components do not form any known synthesis"))
				return TRUE

			if(recipe.skill_required > user.get_skill_level(/datum/skill/craft/alchemy))
				to_chat(user, span_warning("You lack the alchemy skill to stabilize this complex synthesis"))
				return TRUE

			var/direct = check_vessel_match(synth_vessel_1, recipe.req_reagents_1)
			var/obj/item/reagent_containers/vessel_one = direct ? synth_vessel_1 : synth_vessel_2
			var/obj/item/reagent_containers/vessel_two = direct ? synth_vessel_2 : synth_vessel_1

			if(recipe.req_reagents_1)
				for(var/reagent_path in recipe.req_reagents_1)
					vessel_one.reagents.remove_reagent(reagent_path, recipe.req_reagents_1[reagent_path])
			if(recipe.req_reagents_2)
				for(var/reagent_path in recipe.req_reagents_2)
					vessel_two.reagents.remove_reagent(reagent_path, recipe.req_reagents_2[reagent_path])

			if(synth_item)
				qdel(synth_item)
				synth_item = null

			if(recipe.result_item)
				synth_result_item = new recipe.result_item(src)

			if(recipe.result_reagents && vessel_one)
				vessel_one.reagents.add_reagent_list(recipe.result_reagents)

			playsound(src, 'sound/effects/hood_ignite.ogg', 60, TRUE)
			user.visible_message(span_notice("[user] successfully completes the alchemical synthesis: [recipe.name]"))
			update_icon()
			return TRUE
