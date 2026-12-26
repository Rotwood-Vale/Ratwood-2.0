/datum/anvil_recipe
	abstract_type = /datum/anvil_recipe
	var/name
	var/category = "Misc"
	var/list/additional_items = list()
	var/material_quality = 0 // Quality of the bar(s) used. Accumulated per added ingot.
	var/num_of_materials = 1 // Total number of materials used. Quality divided among them.
	var/skill_quality = 0 // Accumulated per hit based on calculations, will decide final result.
	var/appro_skill = /datum/skill/craft/blacksmithing
	var/atom/req_bar
	var/atom/req_blade
	var/using_blade = FALSE
	var/atom/movable/created_item
	var/createditem_num = 1 // How many units to make.
	var/craftdiff = 0
	var/needed_item
	var/needed_item_text
	var/quality_mod = 0
	var/progress
	var/max_progress = 100
	var/i_type
	var/bar_health = 100 // Current material bar health, reduced by failures. At 0 HP it is deleted.
	var/numberofhits = 0 // Increased every time you hit the bar, the more you have to hit the bar the less quality of the product.
	var/numberofbreakthroughs = 0 // How many good hits we got on the metal, advances recipes 50% faster, reduces number of hits total, and restores bar_health
	var/smith_skill_level = 0 // Highest skill level of any smith who landed a hit on this bar. Used to clamp final tier.
	var/skip_quality = FALSE
	var/min_input_quality = null
	var/datum/parent
	// Whether this recipe will be hidden from recipe books
	var/hides_from_books = FALSE
	var/req_trait = null
	var/rotations_required = 1

/datum/anvil_recipe/New(datum/P, using_blade = FALSE, ...)
	. = ..()

/datum/anvil_recipe/proc/track_input_quality(obj/item/I)
	if(!istype(I) || !I.has_item_quality)
		return
	if(isnull(min_input_quality) || I.item_quality < min_input_quality)
		min_input_quality = I.item_quality
