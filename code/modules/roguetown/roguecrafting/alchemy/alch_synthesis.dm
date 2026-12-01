GLOBAL_LIST_INIT(alch_synthesis_recipes, init_subtypes(/datum/alch_synthesis_recipe))

/datum/alch_synthesis_recipe
	var/name = "Alchemy Synthesis" // name recipe 
	var/desc = ""
	var/req_item = null //solid item for recipe
	var/list/req_reagents_1 = list() //reagent in bottle 1
	var/list/req_reagents_2 = list() //reagent in bottle 2
	var/result_item = null // result item or reagent only one per recipe. mutually exclusive
	var/list/result_reagents = list()
	var/skill_required = SKILL_LEVEL_JOURNEYMAN //skill nedded to Synthesis


