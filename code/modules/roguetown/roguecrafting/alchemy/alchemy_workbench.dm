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

/obj/machinery/alch_workbench
	name = "Great Alchemical Laboratory"
	desc = "A massive professional workstation for advanced distillation and high-tier alchemy."
	icon = 'icons/roguetown/misc/workbench.dmi'
	icon_state = "labs4"
	density = TRUE
	anchored = TRUE

	bound_width = 64
	bound_height = 32
	bound_x = 0
	bound_y = 0
	pixel_x = 0
	pixel_y = -16

	var/on = TRUE
	var/maxingredients = 3
	var/datum/alch_brewer/brewer
	var/obj/item/synth_item = null
	var/obj/item/reagent_containers/synth_vessel_1 = null
	var/obj/item/reagent_containers/synth_vessel_2 = null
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
	for(var/datum/alch_synthesis_recipe/R in GLOB.alch_synthesis_recipes)
		if(!R.name)
			continue

		if(R.req_item)
			if(!synth_item || !istype(synth_item, R.req_item))
				continue
		else
			if(synth_item)
				continue

		var/match_direct = check_vessel_match(synth_vessel_1, R.req_reagents_1) && check_vessel_match(synth_vessel_2, R.req_reagents_2)
		var/match_swapped = check_vessel_match(synth_vessel_1, R.req_reagents_2) && check_vessel_match(synth_vessel_2, R.req_reagents_1)

		if(match_direct || match_swapped)
			return R

	return null

/obj/machinery/alch_workbench/proc/check_vessel_match(obj/item/reagent_containers/V, list/req_reagents)
	if(!req_reagents || !req_reagents.len)
		return TRUE
	if(!V || !V.reagents)
		return FALSE
	for(var/reagent_path in req_reagents)
		if(V.reagents.get_reagent_amount(reagent_path) < req_reagents[reagent_path])
			return FALSE
	return TRUE

/obj/machinery/alch_workbench/proc/get_vessel_data(obj/item/reagent_containers/V)
	if(!V)
		return null
	var/list/reags = list()
	if(V.reagents)
		for(var/datum/reagent/R in V.reagents.reagent_list)
			reags += list(list("name" = R.name, "vol" = round(R.volume, 0.1), "color" = R.color || "#3498db"))
	return list(
		"name" = V.name,
		"cur" = V.reagents ? round(V.reagents.total_volume, 0.1) : 0,
		"max" = V.reagents ? V.reagents.maximum_volume : 30,
		"icon" = "[V.icon]",
		"icon_state" = V.icon_state,
		"contents" = reags
	)

/obj/machinery/alch_workbench/attack_hand(mob/user)
	ui_interact(user)

/obj/machinery/alch_workbench/attackby(obj/item/I, mob/user, params)
	if(istype(I) && brewer?.try_insert(I, user))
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
	update_icon()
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

	var/datum/alch_synthesis_recipe/SR = check_synthesis_recipe()
	data["matched_synth_recipe"] = SR ? SR.name : null
	data["matched_synth_desc"] = SR ? SR.desc : null

	var/alch_skill = user.get_skill_level(/datum/skill/craft/alchemy)
	var/list/synth_recipes_data = list()
	for(var/datum/alch_synthesis_recipe/R in GLOB.alch_synthesis_recipes)
		if(!R.name || (!R.result_item && !length(R.result_reagents)))
			continue
		var/req_item_name = null
		if(R.req_item)
			var/obj/item/req_proto = R.req_item
			req_item_name = initial(req_proto.name)
		var/res_item_name = null
		if(R.result_item)
			var/obj/item/res_proto = R.result_item
			res_item_name = initial(res_proto.name)

		synth_recipes_data += list(list(
			"name" = R.name,
			"desc" = R.desc,
			"skill" = SSskills.level_names_plain[R.skill_required],
			"skill_met" = (alch_skill >= R.skill_required),
			"req_item" = req_item_name,
			"req_v1" = format_reagent_reqs(R.req_reagents_1),
			"req_v2" = format_reagent_reqs(R.req_reagents_2),
			"result_item" = res_item_name,
			"result_reagents" = format_reagent_reqs(R.result_reagents)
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
			var/obj/item/I = user.get_active_held_item()
			if(!I || synth_item)
				return TRUE
			if(user.transferItemToLoc(I, src))
				synth_item = I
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
			var/obj/item/reagent_containers/RC = user.get_active_held_item()
			if(!istype(RC))
				to_chat(user, span_warning("In your hand must be a reagent container"))
				return TRUE
			if(user.transferItemToLoc(RC, src))
				if(slot == "1")
					synth_vessel_1 = RC
				else
					synth_vessel_2 = RC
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

			var/datum/alch_synthesis_recipe/R = check_synthesis_recipe()
			if(!R)
				to_chat(user, span_warning("The components do not form any known synthesis"))
				return TRUE

			if(R.skill_required > user.get_skill_level(/datum/skill/craft/alchemy))
				to_chat(user, span_warning("You lack the alchemy skill to stabilize this complex synthesis"))
				return TRUE

			var/direct = check_vessel_match(synth_vessel_1, R.req_reagents_1)
			var/obj/item/reagent_containers/V1 = direct ? synth_vessel_1 : synth_vessel_2
			var/obj/item/reagent_containers/V2 = direct ? synth_vessel_2 : synth_vessel_1

			if(R.req_reagents_1)
				for(var/p in R.req_reagents_1)
					V1.reagents.remove_reagent(p, R.req_reagents_1[p])
			if(R.req_reagents_2)
				for(var/p in R.req_reagents_2)
					V2.reagents.remove_reagent(p, R.req_reagents_2[p])

			if(synth_item)
				qdel(synth_item)
				synth_item = null

			if(R.result_item)
				synth_result_item = new R.result_item(src)

			if(R.result_reagents && V1)
				V1.reagents.add_reagent_list(R.result_reagents)

			playsound(src, 'sound/effects/hood_ignite.ogg', 60, TRUE)
			user.visible_message(span_notice("[user] successfully completes the alchemical synthesis: [R.name]"))
			update_icon()
			return TRUE

/obj/machinery/alch_workbench/proc/format_reagent_reqs(list/req_list)
	var/list/out = list()
	if(!req_list || !req_list.len)
		return out
	for(var/reag_path in req_list)
		var/datum/reagent/R = reag_path
		var/datum/reagent/proto = GLOB.chemical_reagents_list ? GLOB.chemical_reagents_list[reag_path] : null
		var/r_name = proto ? proto.name : initial(R.name)
		var/r_color = (proto ? proto.color : initial(R.color)) || "#527494"
		out += list(list(
			"name" = r_name,
			"vol" = req_list[reag_path],
			"color" = r_color
		))
	return out
