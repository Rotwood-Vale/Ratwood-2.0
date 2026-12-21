/datum/brewing_recipe
	abstract_type = /datum/brewing_recipe
	var/name = "Alcohols"
	var/category = "Other"
	///the type path of the reagent
	var/reagent_to_brew = /datum/reagent/consumable/ethanol
	///pre-reqs: Essentially do we need past recipes made of this, uses the reagent_to_brew var to know if this has been done
	var/datum/reagent/pre_reqs
	///the crops typepath we need goes typepath = amount. Amount is not just how many based on potency value up to a cap it adds values.
	var/list/needed_crops = list()
	///the type paths of needed reagents in typepath = amount
	var/list/needed_reagents = list()
	///if set, only this species can see and select this recipe
	var/req_species = null
	///list of items that aren't crops we need
	var/list/needed_items = list()
	///our brewing time in deci seconds should use the SECONDS MINUTES HOURS helpers
	var/brew_time = 1 SECONDS
	///the price this gets at cargo
	var/sell_value = 0
	///amount of brewed creations used when either canning or bottling
	var/brewed_amount = 1
	///each bottle or canning gives how this much reagents
	var/per_brew_amount = 50
	///helpful hints
	var/helpful_hints
	///if we have a secondary name some do if you want to hide the ugly info
	var/secondary_name
	///typepath of our output if set we also make this item
	var/atom/brewed_item
	///amount of brewed items
	var/brewed_item_count = 1
	///do we age afterwards?
	var/ages = FALSE
	///the reagent we get at different age times
	var/list/age_times = list()
	///the heat we need to be kept at
	var/heat_required
	// The name & description on the bottle, if any. Lowercase for the name.
	var/bottle_name = "generic brew"
	var/bottle_desc = null
	/// Typepath spawned by the keg when bottling. Override per recipe so the trade matcher can discriminate brews.
	/// Foreign trade bulk drinks: bottle type shipped when this recipe is drawn for a ship's
	/// drinks manifest (trade_ship.dm's build_drinks_lines).
	var/obj/item/reagent_containers/glass/bottle/brewing_bottle/output_bottle_type = /obj/item/reagent_containers/glass/bottle/brewing_bottle
/datum/brewing_recipe/proc/after_finish_attackby(mob/user, obj/item/attacked_item, atom/source)
	return FALSE
