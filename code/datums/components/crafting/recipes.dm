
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
