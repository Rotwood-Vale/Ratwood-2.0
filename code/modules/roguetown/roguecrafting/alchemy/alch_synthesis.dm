GLOBAL_LIST_INIT(alch_synthesis_recipes, init_subtypes(/datum/alch_synthesis_recipe))

/datum/alch_synthesis_recipe
	/// name recipe 
	var/name = "Alchemy Synthesis"
	var/desc = ""
	///solid item for recipe
	var/req_item = null
	///reagent in bottle 1
	var/list/req_reagents_1 = list()
	///reagent in bottle 2
	var/list/req_reagents_2 = list()
	/// result item or reagent only one per recipe. mutually exclusive
	var/result_item = null
	var/list/result_reagents = list()
	///skill nedded to Synthesis
	var/skill_required = SKILL_LEVEL_JOURNEYMAN


