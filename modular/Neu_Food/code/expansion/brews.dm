/datum/reagent/consumable/maizewash
	name = "maize wash"
	color = "#7e7d70"

/datum/reagent/consumable/ethanol/whiskey
	name = "whiskey"
	description = "Ah, whiskey. Can it get any more local than this?"
	color = "#D59A6F"
	boozepwr = 60
	taste_description = "subtly sweet, woody spice and a lingering burn"
	quality = DRINK_VERYGOOD

/datum/reagent/consumable/ethanol/fyreball
	name = "fyreball"
	description = "A bold, brave or stupid take on whiskey, using the nectar of fyritius flowers and other spices to give the brew a kick that some argue it never needed."
	color = "#e6813a"
	boozepwr = 80
	taste_description = "well defined oaky-sweet, warmth, with a quickly ebbing intense sting"
	quality = DRINK_VERYGOOD

/datum/reagent/consumable/ethanol/fyreball/on_mob_life(mob/living/carbon/drinker)
	drinker.apply_status_effect(/datum/status_effect/buff/fyreball)
	if(HAS_TRAIT(drinker, TRAIT_CRACKHEAD))
		drinker.adjustToxLoss(0.2, 0)
	else
		drinker.adjustFireLoss(1, 0)
	..()
	. = 1

/datum/reagent/consumable/ethanol/fyreball/on_mob_end_metabolize(mob/living/drinker)
	drinker.remove_status_effect(/datum/status_effect/buff/fyreball)

/datum/reagent/consumable/ethanol/fyrmenty
	name = "fyrmenty"
	description = "An exotic herbal grain alcohol. It seems to retain the warmth of the fyritius, but lacks the hostile burn. Good for sleeping away a harsh winter night. Very, very flammable."
	color = "#e4a171"
	boozepwr = 100
	taste_description = "a light sweetness, quickly overwhelmed by warmth and an inability to taste"
	quality = DRINK_VERYGOOD

/datum/reagent/consumable/ethanol/spicedwine
	name = "spiced wine"
	boozepwr = 10
	taste_description = "overpoweringly aromatic, sweetening the tongue and numbing the lips"
	color = "#a11a00"
	quality = DRINK_GOOD

/datum/reagent/consumable/ethanol/spicedwine/on_mob_life(mob/living/carbon/drinker)
	if(volume > 0.99)
		drinker.adjustBruteLoss(-0.2	* REAGENTS_EFFECT_MULTIPLIER, 0)
		drinker.adjustFireLoss(-0.2	* REAGENTS_EFFECT_MULTIPLIER, 0)
	..()

/datum/reagent/consumable/ethanol/spicedwine/aged
	name = "aged spiced wine"
	boozepwr = 20
	taste_description = "richly aromatic spiciness, evoking the memory of a holidae's snow-speckled nite"
	color = "#961800"
	quality = DRINK_VERYGOOD

/datum/reagent/consumable/ethanol/spicedwine/aged/on_mob_life(mob/living/carbon/drinker)
	if(volume > 0.99)
		drinker.adjustBruteLoss(-0.4	* REAGENTS_EFFECT_MULTIPLIER, 0)
		drinker.adjustFireLoss(-0.4	* REAGENTS_EFFECT_MULTIPLIER, 0)
	..()

/datum/reagent/consumable/ethanol/spicedwine/delectable
	name = "delectable spiced wine"
	boozepwr = 40
	taste_description = "heavenly aromatic sweetness, followed by an ever-familiar warmness in the heart"
	color = "#821500"
	quality = DRINK_FANTASTIC

/datum/reagent/consumable/ethanol/spicedwine/delectable/on_mob_life(mob/living/carbon/drinker)
	if(volume > 0.99)
		drinker.adjustBruteLoss(-0.7	* REAGENTS_EFFECT_MULTIPLIER, 0)
		drinker.adjustFireLoss(-0.7	* REAGENTS_EFFECT_MULTIPLIER, 0)
	..()

/datum/reagent/consumable/ethanol/cider/ambrosia
	name = "Ambrosia"
	boozepwr = 100
	taste_description = "divine bliss with hints of appled crispness, followed by what feels like a greatmaul to the forehead"
	color = "#FFD700"
	quality = DRINK_FANTASTIC

/datum/reagent/consumable/ethanol/cider/ambrosia/on_mob_life(mob/living/carbon/drinker)
	if(ishuman(drinker))
		if(drinker.get_blood_volume() < BLOOD_VOLUME_NORMAL)
			drinker.set_blood_volume(min(drinker.get_blood_volume() + 20, BLOOD_VOLUME_NORMAL))
	var/list/wounds = drinker.get_wounds()
	if(length(wounds))
		drinker.heal_wounds(4)
	if(volume > 0.99)
		drinker.adjustBruteLoss(-5	* REAGENTS_EFFECT_MULTIPLIER, 0)
		drinker.adjustFireLoss(-5	* REAGENTS_EFFECT_MULTIPLIER, 0)
		drinker.adjustOxyLoss(-5, 0)
		drinker.adjustOrganLoss(ORGAN_SLOT_BRAIN, -5	* REAGENTS_EFFECT_MULTIPLIER)
		drinker.adjustCloneLoss(-5	* REAGENTS_EFFECT_MULTIPLIER, 0)
		drinker.adjustOrganLoss(ORGAN_SLOT_EYES, -5 * REAGENTS_EFFECT_MULTIPLIER)
	..()

/datum/reagent/consumable/ethanol/nocmash
	name = "Noc Mash"
	description = "A raw, grain-fortified distillate. Must be distilled with swampweed before it becomes the notorious Noc's Shine."
	boozepwr = 55
	taste_description = "undiluted alcohol with a faint hint of wheat"
	color = "#b8d4d6"

/datum/reagent/medicine/zarum/bog
	name = "honeyed zarum"
	description = "A fermented sauce of fish innards, vinegar and honey, which gradually regenerates all types of damage while remaining surprisingly pleasant to the tastebuds."
	color = "#dd9700"
	taste_description = "sweet-sour fish-glazed honey"
	scent_description = "sweet fermented pungency"

/datum/reagent/medicine/zarum
	name = "zarum"
	description = "A fermented sauce of fish innards and vinegar, which gradually regenerates all types of damage."
	reagent_state = LIQUID
	color = "#891305"
	metabolization_rate = 0.4
	taste_description = "lip-puckeringly rich fishiness"
	scent_description = "fermented pungency"
	taste_mult = 8

/datum/reagent/medicine/zarum/on_mob_life(mob/living/carbon/drinker)
	if(ishuman(drinker))
		if(drinker.get_blood_volume() < BLOOD_VOLUME_NORMAL)
			drinker.set_blood_volume(min(drinker.get_blood_volume() + 10, BLOOD_VOLUME_NORMAL))
	var/list/wounds = drinker.get_wounds()
	if(length(wounds))
		drinker.heal_wounds(4)
	if(volume > 0.99)
		drinker.adjustBruteLoss(-1.5	* REAGENTS_EFFECT_MULTIPLIER, 0)
		drinker.adjustFireLoss(-1.5	* REAGENTS_EFFECT_MULTIPLIER, 0)
		drinker.adjustOxyLoss(-1.25, 0)
		drinker.adjustOrganLoss(ORGAN_SLOT_BRAIN, -3	* REAGENTS_EFFECT_MULTIPLIER)
		drinker.adjustCloneLoss(-1.5	* REAGENTS_EFFECT_MULTIPLIER, 0)
		drinker.adjustOrganLoss(ORGAN_SLOT_EYES, -1 * REAGENTS_EFFECT_MULTIPLIER)
	..()

/obj/item/reagent_containers/glass/bottle/brewing_bottle/winespiced
/obj/item/reagent_containers/glass/bottle/brewing_bottle/nocmash
/obj/item/reagent_containers/glass/bottle/brewing_bottle/nocshine
/obj/item/reagent_containers/glass/bottle/brewing_bottle/fermentedcrab
/obj/item/reagent_containers/glass/bottle/brewing_bottle/whiskey
/obj/item/reagent_containers/glass/bottle/brewing_bottle/fyreball
/obj/item/reagent_containers/glass/bottle/brewing_bottle/fyrmenty

/datum/brewing_recipe/cider/ambrosia
	name = "Cider, Ambrosia"
	category = "Fruit"
	bottle_name = "ambrosia"
	bottle_desc = "A bottle of cider, faintly glowing with a golden hue. It holds the distilled essence of a divine fruit, made ludicrously intense for even the heartiest drinkers."
	reagent_to_brew = /datum/reagent/consumable/ethanol/cider/ambrosia
	output_bottle_type = /obj/item/reagent_containers/glass/bottle/brewing_bottle
	needed_reagents = list(/datum/reagent/water = 198)
	needed_crops = list(/obj/item/reagent_containers/food/snacks/grown/apple/gold = 1, /obj/item/reagent_containers/food/snacks/sugar = 5)
	brewed_amount = 2
	brew_time = 15 MINUTES
	sell_value = 200

/datum/brewing_recipe/fermentedcrab
	name = "Crab, Fermented"
	category = "Other"
	bottle_name = "fermented crab"
	bottle_desc = "Fermented. Crab. One barrel of this triples the brothel's earnings for the week. A man thinks he's done, drinks a mouthful of this. Five minutes later he's back in the race."
	reagent_to_brew = /datum/reagent/fermented_crab
	output_bottle_type = /obj/item/reagent_containers/glass/bottle/brewing_bottle/fermentedcrab
	needed_reagents = list(/datum/reagent/water = 198)
	needed_items = list(
		/obj/item/reagent_containers/food/snacks/rogue/meat/crab = 2,
		/obj/item/reagent_containers/food/snacks/sugar = 2,
		/obj/item/alch/viscera = 1,
		/obj/item/alch/valeriana = 1,
	)
	brewed_amount = 2
	brew_time = 7 MINUTES
	sell_value = 100

/datum/brewing_recipe/zarum
	name = "Medicinal Fish Vinegar, Fermented"
	category = "Other"
	bottle_name = "medicinal fish vinegar"
	bottle_desc = "Overpoweringly fishy, yet imbued with alchemical mirth. An ancient predecessor to refined lifeblood, more commonly diluted in the modern dae for use as a savory sauce. (Un)fortunately, this batch isn't destined for dilution."
	reagent_to_brew = /datum/reagent/medicine/zarum
	needed_reagents = list(/datum/reagent/water = 198)
	needed_items = list(
		/obj/item/reagent_containers/food/snacks/rogue/meat/fish = 3,
		/obj/item/reagent_containers/food/snacks/sugar = 1,
		/obj/item/reagent_containers/powder/salt = 1,
		/obj/item/alch/calendula = 1,
	)
	brewed_amount = 2
	brew_time = 15 MINUTES
	sell_value = 100

/datum/brewing_recipe/zarum/bog
	name = "Medicinal Fish Honeygar, Fermented"
	category = "Other"
	bottle_name = "medicinal fish honeygar"
	bottle_desc = "A Terrorbog-learned variation of the classic medicinal fish vinegar. Spider's honey softens the vinegar's bite into a richer, sweeter savor while hastening fermentation. Easier to drink, yet harder to procure and mass produce for obvious reasons."
	reagent_to_brew = /datum/reagent/medicine/zarum/bog
	needed_reagents = list(/datum/reagent/water = 198)
	needed_items = list(
		/obj/item/reagent_containers/food/snacks/rogue/meat/fish = 3,
		/obj/item/reagent_containers/food/snacks/rogue/honey/spider = 1,
		/obj/item/reagent_containers/powder/salt = 1,
		/obj/item/alch/calendula = 1,
	)
	brewed_amount = 3
	brew_time = 8 MINUTES
	sell_value = 100

/datum/brewing_recipe/fyritiusnectar
	name = "Fyritius Gruit"
	category = "Other"
	bottle_name = "fyritius nectar"
	bottle_desc = "A bottle of fyritius nectar, warm to the touch and smells like a smoker."
	reagent_to_brew = /datum/reagent/toxin/fyritiusnectar
	needed_reagents = list(/datum/reagent/water = 198)
	needed_items = list(/obj/item/reagent_containers/food/snacks/grown/rogue/fyritius = 6)
	brewed_amount = 3
	brew_time = 1 MINUTES
	sell_value = 60

/datum/brewing_recipe/fyrmenty
	name = "Fyrmenty"
	category = "Grain"
	bottle_name = "fyrmenty"
	bottle_desc = "A bottle of an exotic herbal grain alcohol. It seems to retain the heat of the fyritius, but lacks the literal burn. Very, very flammable."
	reagent_to_brew = /datum/reagent/consumable/ethanol/fyrmenty
	output_bottle_type = /obj/item/reagent_containers/glass/bottle/brewing_bottle/fyrmenty
	pre_reqs = /datum/reagent/toxin/fyritiusnectar
	needed_items = list(/obj/item/reagent_containers/food/snacks/grown/berries/rogue = 2,
						/obj/item/reagent_containers/food/snacks/grown/oat = 4)
	brewed_amount = 3
	brew_time = 2 MINUTES
	sell_value = 90
	heat_required = 380

/datum/brewing_recipe/maizewash
	name = "Maize Wash"
	category = "Other"
	bottle_name = "maize wash"
	bottle_desc = "A bottle of maize wash. Why did you bottle this? It's not even alcohol yet."
	reagent_to_brew = /datum/reagent/consumable/maizewash
	needed_reagents = list(/datum/reagent/water = 198)
	needed_items = list(/obj/item/reagent_containers/powder/cornmeal = 6)
	brewed_amount = 6
	brew_time = 2 MINUTES
	sell_value = 60

/datum/brewing_recipe/whiskey
	name = "Whiskey"
	category = "Liquor"
	bottle_name = "whiskey"
	bottle_desc = "A bottle of locally-distilled whiskey. Has a sweet, oakey flavor, with a kick."
	reagent_to_brew = /datum/reagent/consumable/ethanol/whiskey
	output_bottle_type = /obj/item/reagent_containers/glass/bottle/brewing_bottle/whiskey
	pre_reqs = /datum/reagent/consumable/maizewash
	brewed_amount = 4
	brew_time = 4 MINUTES
	sell_value = 100
	heat_required = 380

/datum/brewing_recipe/fyreball
	name = "Fyreball Whiskey"
	category = "Liquor"
	bottle_name = "fyreball"
	bottle_desc = "A maniac's take on a spiced spirit. Where whiskey promises to keep your belly warm, Fyreball delivers."
	reagent_to_brew = /datum/reagent/consumable/ethanol/fyreball
	output_bottle_type = /obj/item/reagent_containers/glass/bottle/brewing_bottle/fyreball
	pre_reqs = /datum/reagent/consumable/maizewash
	needed_items = list(/obj/item/reagent_containers/food/snacks/grown/rogue/fyritius = 4,
						/obj/item/reagent_containers/food/snacks/sugar = 1,
						/obj/item/reagent_containers/food/snacks/pumpkinspice = 1)
	brewed_amount = 4
	brew_time = 4 MINUTES
	sell_value = 150
	heat_required = 380

/datum/brewing_recipe/nocmash
	name = "Noc Mash"
	category = "Grain"
	bottle_name = "noc mash"
	bottle_desc = "A bottle of harsh, grain-fortified distillate. An unfinished step toward Noc's Shine."
	reagent_to_brew = /datum/reagent/consumable/ethanol/nocmash
	output_bottle_type = /obj/item/reagent_containers/glass/bottle/brewing_bottle/nocmash
	pre_reqs = /datum/reagent/consumable/ethanol/voddena
	needed_items = list(/obj/item/reagent_containers/food/snacks/grown/wheat = 6)
	brewed_amount = 4
	brew_time = 5 MINUTES
	sell_value = 20
	heat_required = 370
	helpful_hints = "Distill Voddena with wheat. The first of two distillations on the way to Noc's Shine"

/datum/brewing_recipe/nocshine
	name = "Noc's Shine"
	category = "Liquor"
	bottle_name = "noc's shine"
	bottle_desc = "An unmarked bottle with a distinctively blue-greenish liquor inside. Extremely potent, usable for cleaning wounds. Said to strengthen the body, and destroy the mind."
	reagent_to_brew = /datum/reagent/consumable/ethanol/nocshine
	output_bottle_type = /obj/item/reagent_containers/glass/bottle/brewing_bottle/nocshine
	pre_reqs = /datum/reagent/consumable/ethanol/nocmash
	needed_items = list(/obj/item/reagent_containers/food/snacks/grown/rogue/swampweed = 6)
	brewed_amount = 4
	brew_time = 6 MINUTES
	sell_value = 160
	heat_required = 370
	helpful_hints = "Distill Noc Mash with swampweed."

/datum/brewing_recipe/winespiced
	name = "Wine, Spiced"
	category = "Fruit"
	bottle_name = "spiced wine"
	bottle_desc = "A bottle of locally-brewed spiced jackberry wine. Traditionally reserved for the holidaes, it still remains deliciously rich and aromatic all yil-round. Championed as a remedy for childhood ailments and injuries, courtesy of dwarven mothers."
	reagent_to_brew = /datum/reagent/consumable/ethanol/spicedwine
	output_bottle_type = /obj/item/reagent_containers/glass/bottle/brewing_bottle/winespiced
	needed_reagents = list(/datum/reagent/water = 198)
	needed_crops = list(/obj/item/reagent_containers/food/snacks/grown/berries/rogue = 2, /obj/item/reagent_containers/food/snacks/grown/fruit/tangerine = 1,
						/obj/item/reagent_containers/food/snacks/sugar = 1, /obj/item/reagent_containers/food/snacks/pumpkinspice = 1, /obj/item/reagent_containers/food/snacks/grown/nut = 1)
	brewed_amount = 5
	brew_time = 5 MINUTES
	sell_value = 150

	ages = TRUE
	age_times = list(
		/datum/reagent/consumable/ethanol/spicedwine/aged = 15 MINUTES,
		/datum/reagent/consumable/ethanol/spicedwine/delectable = 30 MINUTES
	)

/datum/brewing_recipe/ollie_oil
	name = "Ollie Oil"
	category = "Other"
	bottle_name = "ollie oil"
	bottle_desc = "A bottle of green, peppery oil pressed from ollies."
	reagent_to_brew = /datum/reagent/consumable/ollie_oil
	needed_crops = list(/obj/item/reagent_containers/food/snacks/grown/fruit/ollie = 4)
	brewed_amount = 2
	brew_time = 1 MINUTES
	sell_value = 30
