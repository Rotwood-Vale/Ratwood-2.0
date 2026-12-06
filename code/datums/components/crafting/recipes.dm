
/datum/crafting_recipe
	abstract_type = /datum/crafting_recipe
	var/name = "" //in-game display name
	var/reqs[] = list() //type paths of items consumed associated with how many are needed
	var/blacklist[] = list() //type paths of items explicitly not allowed as an ingredient
	var/result[] = list() //type path of item resulting from this craft
	/// String defines of items needed but not consumed. Lazy list.
	var/list/tool_behaviors
	var/tools[] = list() //type paths of items needed but not consumed
	var/time = 0 //time in deciseconds
	var/parts[] = list() //type paths of items that will be placed in the result
	var/chem_catalysts[] = list() //like tools but for reagents
	var/category = "Misc" // Where it shows in the recipe books
	var/subcategory = CAT_NONE
	var/always_availible = FALSE //Set to FALSE if it needs to be learned first.
	var/ontile = FALSE		//crafted on our tile instead of in front of us
	var/req_table = FALSE
	var/skillcraft = /datum/skill/craft/crafting
	var/verbage_simple = "craft"
	var/verbage = "crafts"
	var/craftsound = 'sound/foley/bandage.ogg'
	var/subtype_reqs = FALSE
	var/structurecraft = null
	var/buildsame = FALSE //allows palisades to be built on top of each other just not the same dir
	var/wallcraft = FALSE
	var/diagonal = FALSE //allows diagonal structures to have their direction chosen.
	var/ignoredensity = FALSE //if TRUE, allows crafting on top of dense structures (for curtains on walls/windows)
	/// Crafting diff, every diff removes 25% chance to craft
	var/craftdiff = 1
	var/sellprice = 0
	/// Whether this recipe will be hidden from recipe books
	var/hides_from_books = FALSE
	/// Whether this recipe will be hidden from the generic crafting menu UI.
	var/hides_from_crafting_menu = FALSE
	/// Assembly/disassembly recipes: skip the quality roll and inherit the lowest input quality instead.
	var/skip_quality = FALSE
	/// Whether this recipe will transmit a message in a 7x7 column around the source.
	var/loud = FALSE
	//crafting diff, every diff removes 25% chance to craft
	/// String ID of required tech node, or null if no tech required
	var/required_tech_node = null
	/// Set to TRUE when the required tech is unlocked
	var/tech_unlocked = TRUE
	/// Override the XP amount given on successful craft. -1 means use the default formula (STAINT*2 + craftdiff*10).
	var/craft_xp_override = -1
	var/list/cached_display_data
	var/cached_category
	var/display_category

/*
/datum/crafting_recipe/example
	name = ""
	result = /obj/item/stuff
	reqs = list(/obj/item/gun = 1)
	parts = list(/obj/item/gun = 1)
	tools = list(TOOL_WELDER, TOOL_SCREWDRIVER, TOOL_WIRECUTTER)
	time = 5 SECONDS
	category = CAT_NONE
	subcategory = CAT_NONE
*/

/datum/crafting_recipe/proc/build_display_cache()
	var/list/data = list()
	data["name"] = name
	data["ref"] = "[REF(src)]"
	data["path"] = type
	var/resolved_sellprice = sellprice
	var/result_path
	if(islist(result))
		var/list/result_list = result
		if(result_list.len)
			result_path = result_list[1]
	else if(ispath(result, /atom/movable))
		result_path = result
	if(!resolved_sellprice && result_path)
		resolved_sellprice = initial(result_path:sellprice)
		if(!resolved_sellprice && GLOB.derived_sellprices)
			resolved_sellprice = GLOB.derived_sellprices[result_path] || lookup_derived_subtype_price(result_path)
	data["sellprice"] = resolved_sellprice
	data["has_item_quality"] = result_path && ispath(result_path, /obj/item) ? initial(result_path:has_item_quality) : FALSE
	data["craftingdifficulty"] = skill_to_string(craftdiff)

	var/req_text = ""
	for(var/atom/requirement as anything in reqs)
		//We just need the name, so cheat-typecast to /atom for speed (even tho Reagents are /datum they DO have a "name" var)
		//Also these are typepaths so sadly we can't just do "[a]"
		req_text += " [reqs[requirement]] [initial(requirement.name)],"
	if(req_text)
		req_text = copytext(req_text, 1, length(req_text))
	data["req_text"] = req_text

	var/catalyst_text = ""
	for(var/atom/catalyst as anything in chem_catalysts) //cheat-typecast
		catalyst_text += " [chem_catalysts[catalyst]] [initial(catalyst.name)],"
	if(catalyst_text)
		catalyst_text = copytext(catalyst_text, 1, length(catalyst_text))
	data["catalyst_text"] = catalyst_text

	var/tool_text = ""
	for(var/a in tools)
		if(ispath(a, /obj/item))
			var/obj/item/b = a
			tool_text += " [initial(b.name)],"
		else
			tool_text += " [a],"
	tool_text = replacetext(tool_text,",","",-1)
	data["tool_text"] = tool_text

	if(skillcraft)
		var/datum/skill/S = skillcraft
		cached_category = initial(S.name)
	else
		cached_category = "Other"

	cached_display_data = data

/datum/crafting_recipe/proc/generate_html(mob/user)
	var/client/client = user
	if(!istype(client))
		client = user.client
	user << browse_rsc('html/book.png')
	var/uncrafted_sellprice = 0
	//var/atom/movable/created_item
	//var/obj/structure/created_structure
	//var/obj/machinery/created_machinery
	var/obj/created_stuff
	var/turf/created_stationary
	if(islist(result))
		var/list/result_list = result
		if(result_list.len)
			//created_item = result[1]
			//created_machinery = result[1]
			created_stuff = result[1]
			if(istype(/atom/movable, result[1]))
				var/atom/movable/AM = result[1]
				if(AM.sellprice)
					uncrafted_sellprice = AM.sellprice
	if(ispath(result, /obj))
		var/atom/movable/AM = result
		created_stuff = result
		created_stationary = result
		if(AM.sellprice)
			uncrafted_sellprice = AM.sellprice
	if(ispath(result, /turf))
		var/atom/movable/AM = result
		created_stationary = result
		if(AM.sellprice)
			uncrafted_sellprice = AM.sellprice
	var/final_sellprice = sellprice || uncrafted_sellprice
	var/html
	if (!isnull(created_stuff))
		html = {"
			<!DOCTYPE html>
			<html lang="en">
			<meta charset='UTF-8'>
			<meta http-equiv='X-UA-Compatible' content='IE=edge,chrome=1'/>
			<meta http-equiv='Content-Type' content='text/html; charset=UTF-8'/>
			<body>
			<div>
				<h1>[icon2html(created_stuff, user)][name]</h1>
				<h4>DESCRIPTION: [initial(created_stuff.desc)]</h4>
				<div>
			"}
	if (!isnull(created_stationary))
		html = {"
			<!DOCTYPE html>
			<html lang="en">
			<meta charset='UTF-8'>
			<meta http-equiv='X-UA-Compatible' content='IE=edge,chrome=1'/>
			<meta http-equiv='Content-Type' content='text/html; charset=UTF-8'/>
			<body>
			<div>
				<h1>[icon2html(created_stationary, user)][name]</h1>
				<h4>DESCRIPTION: [initial(created_stationary.desc)]</h4>
				<div>
			"}
	var/obj/item/clothing/suit/roguetown/armor/bookarmor = initial(created_stuff)
	var/obj/item/rogueweapon/bookweapon = initial(created_stuff)

	if(!(bookarmor?.armor == "")&&!isnull(bookarmor?.armor) )
		var/obj/item/clothing/C = initial(created_stuff)
		if(C.body_parts_covered)
			html += "\n<b>COVERAGE: </b>"
			html += " | "
			for(var/zone in body_parts_covered2organ_names(body_parts_covered2organ_names(C.body_parts_covered)))
				html += "<b>[capitalize(zone)]</b> | "
			html += "<br>"
		html += "INTEGRITY: [bookarmor.max_integrity]<br>"
		if(bookarmor.armor_class == ARMOR_CLASS_HEAVY)
			html += "<b>AC: </b>HEAVY<br>"
		if(bookarmor.armor_class == ARMOR_CLASS_MEDIUM)
			html += "<b>AC: </b>MEDIUM<br>"
		if(bookarmor.armor_class == ARMOR_CLASS_LIGHT)
			html += "<b>AC: </b> LIGHT<br>"
	else if (!isnull(bookweapon) && bookweapon.force>1)
		html += "Combat Properties<br>"
		if(bookweapon.minstr)
			html += "\n<b>MIN.STR:</b> [bookweapon.minstr]<br>"

		if(bookweapon.force)
			html += "\n<b>FORCE:</b> [bookweapon.force]<br>"
		if(bookweapon.gripped_intents && !bookweapon.wielded)
			if(bookweapon.force_wielded)
				html += "\n<b>WIELDED FORCE:</b> [bookweapon.force_wielded]<br>"

		if(bookweapon.wbalance)
			html += "\n<b>BALANCE: </b>"
			if(bookweapon.wbalance == WBALANCE_HEAVY)
				html += "Heavy<br>"
			if(bookweapon.wbalance == WBALANCE_SWIFT)
				html += "Swift<br>"


		if(bookweapon.wlength != WLENGTH_NORMAL)
			html += "\n<b>LENGTH:</b> "
			switch(bookweapon.wlength)
				if(WLENGTH_SHORT)
					html += "Short<br>"
				if(WLENGTH_LONG)
					html += "Long<br>"
				if(WLENGTH_GREAT)
					html += "Great<br>"

		if(length(initial(bookweapon.alt_grips)))
			html += "\n<b>GRIP: ALT-GRIP (RCLICK/HOTKEY(B)/CTRL+SCRLWHL)</b><br>"
		/* Disabled: needs a real item, bookweapon is only a type path here.
			var/list/alt_grip_lines = bookweapon.get_altgrip_lines(src, user)
			if(length(alt_grip_lines))
				for(var/alt_grip_line in alt_grip_lines)
					html += "[alt_grip_line]<br>"
		*/
		if(bookweapon.gripped_intents)
			html += "\n<b>TWO-HANDED: Yes</b><br>"

		var/shafttext = get_blade_dulling_text(bookweapon, verbose = TRUE)
		if(shafttext)
			html += "\n<b>SHAFT:</b> [shafttext] <br>"

		if(bookweapon.twohands_required)
			html += "\n<b>BULKY</b><br>"
		if(bookweapon.can_parry)
			html += "\n<b>DEFENSE:</b> [bookweapon.wdefense]<br>"
		if(bookweapon.associated_skill && bookweapon.associated_skill.name)
			html += "\n<b>SKILL:</b> [bookweapon.associated_skill.name]<br>"

		if(bookweapon.intdamage_factor != 1 && bookweapon.force >= 5)
			html += "\n<b>INTEGRITY DAMAGE:</b> [bookweapon.intdamage_factor * 100]%<br>"

	if(craftdiff > 0)
		html += "<h1></h1>For those of [SSskills.level_names_plain[craftdiff]] skills<br>"
	else
		html += "<h1></h1>Suitable for all skills<br>"

	html += {"<div>
			  <strong>Requirements</strong>
			  <br>"}

	for(var/path as anything in reqs)
		var/count = reqs[path]
		if(ispath(path, /datum/reagent))
			var/datum/reagent/R = path
			html += "- [FLOOR(count, 1)] [UNIT_FORM_STRING(FLOOR(count, 1))] of [initial(R.name)]<br>"
		else if(ispath(path, /obj)) // Prevent a runtime from happening w/ datum atm until it is
			var/atom/atom = path
			if(subtype_reqs)
				html += "- [count] of any [initial(atom.name)]<br>"
			else
				html += "- [count] [initial(atom.name)]<br>"

	html += {"
		</div>
		<div>
		"}

	if(length(tools))
		html += {"
		<br>
		<div>
			<strong>Required Tools</strong>
			<br>
			  "}
		for(var/atom/path as anything in tools)
			if(subtype_reqs)
				html += "[icon2html(new path, user)] any [initial(path.name)]<br>"
			else
				html += "[icon2html(new path, user)] [initial(path.name)]<br>"
		html += {"
			</div>
		<div>
		"}

	if(length(chem_catalysts))
		html += {"
		<br>
		<div>
			<strong>Required Liquids</strong>
			<br>
			  "}
		for(var/atom/path as anything in chem_catalysts)
			var/count = chem_catalysts[path]
			html += "[FLOOR(count, 1)] [UNIT_FORM_STRING(FLOOR(count, 1))] of [initial(path.name)]<br>"
		html += {"
			</div>
		<div>
		"}

	if(structurecraft)
		var/list/structs = islist(structurecraft) ? structurecraft : list(structurecraft)
		html += "<strong class=class='scroll'>start the process next to a</strong> <br>"
		var/first = TRUE
		for(var/path in structs)
			if(!ispath(path, /obj/))
				continue
			var/obj/structure = path
			if(!first)
				html += " OR <br>"
			first = FALSE
			html += "[icon2html(new structure, user)] <br> [initial(structure.name)]<br>"
	if(req_table)
		html += "<strong class=class='scroll'>start the process next to a table</strong> <br>"
	if(wallcraft)
		html += "<strong class=class='scroll'>start the process next to a wall</strong> <br>"

	if(final_sellprice)
		html += "<strong class=class='scroll'>You can sell this for [final_sellprice] mammons at a normal quality</strong> <br>"
	else(
		html += "<strong class=class='scroll'>This is worthless for export</strong> <br>"
	)

	html += {"
		</div>
		</div>
	</body>
	</html>
	"}
	return html

/datum/crafting_recipe/proc/get_altgrip_preview_item()
	var/result_path
	if(islist(result))
		var/list/result_list = result
		if(result_list.len)
			result_path = result_list[1]
	else
		result_path = result
	if(!ispath(result_path, /obj/item))
		return null
	var/obj/item/preview_item = new result_path()
	if(!preview_item.has_altgrip_modes())
		qdel(preview_item)
		return null
	return preview_item

/datum/crafting_recipe/Topic(href, href_list)
	. = ..()
	if(href_list["showaltgrip"])
		var/obj/item/preview_item = get_altgrip_preview_item()
		if(!preview_item)
			return
		preview_item.show_altgrip(usr, href_list["showaltgrip"])
		qdel(preview_item)

/datum/crafting_recipe/proc/show_menu(mob/user)
	user << browse(generate_html(user),"window=new_recipe;size=500x810")

/// Checks whether the given atom satisfies this recipe's required crafting structure.
/datum/crafting_recipe/proc/is_valid_structurecraft(atom/A)
	if(!structurecraft || !A)
		return FALSE
	if(islist(structurecraft))
		for(var/path in structurecraft)
			if(istype(A, path))
				return TRUE
		return FALSE
	return istype(A, structurecraft)

/// Checks whether a required crafting structure is present on the target turf including multi tile objects overlapping it.
/datum/crafting_recipe/proc/has_structurecraft_on(turf/T)
	if(!structurecraft)
		return TRUE
	if(!T)
		return FALSE
	for(var/obj/O in T)
		if(is_valid_structurecraft(O))
			return TRUE
	// Account for multi tile stations (alch workbench) whose loc is on an adjacent turf.
	for(var/obj/O in orange(1, T))
		if((T in O.locs) && is_valid_structurecraft(O))
			return TRUE
	return FALSE

/// Returns a formatted display string of the structure names required by this recipe.
/datum/crafting_recipe/proc/get_structurecraft_names()
	if(!structurecraft)
		return ""
	if(islist(structurecraft))
		var/list/names = list()
		for(var/path in structurecraft)
			if(ispath(path, /obj/))
				var/obj/O = path
				names += initial(O.name)
		return jointext(names, " or ")
	if(ispath(structurecraft, /obj/))
		var/obj/O = structurecraft
		return initial(O.name)
	return ""
