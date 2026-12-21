////The name of the recipe
/datum/alch_cauldron_recipe
	//// This is an abstract type, it should not be instantiated directly.
	abstract_type = /datum/alch_cauldron_recipe
	/// name of the recipe shown in the Alchemist Folio and recipe books.
	var/name = ""
	/// Recipe book category this recipe belongs to.
	var/category = "Potions"
	/// Minimum alchemy skill level required to brew this recipe without spoiling it.
	var/skill_required = SKILL_LEVEL_APPRENTICE
	/// List of reagent paths and amounts produced upon completion, [reagent = amnt].
	var/list/output_reagents = list()
	/// List of item paths spawned upon completion, [path = amount].
	var/list/output_items = list()
	/// Liquid base reagent type required in the vessel Water, Wine, or Milk.
	var/required_base = /datum/reagent/water
	/// Minimum amount of liquid base required to start distillation.
	var/required_base_amount = 60
	/// Associative list of rune colors and counts required from ingredients.
	var/list/required_runes = list()
	/// Whether this recipe requires a rainbow-mutated ingredient  only in the Grand Laboratory.
	var/requires_rainbow = FALSE
