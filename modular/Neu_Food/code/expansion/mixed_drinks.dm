/datum/reagent/consumable/juice
	name = "juice"
	quality = DRINK_GOOD
	metabolization_rate = 0.5 * REAGENTS_METABOLISM
	overdose_threshold = null
	reagent_state = LIQUID
	hydration_factor = 10

/datum/reagent/consumable/juice/lemon
	name = "juice of lemon"
	description = "The sweet juice of a crushed lemon."
	color = "#FFFF00"
	quality = DRINK_NICE
	taste_description = "citrused sweetness"
	metabolization_rate = 0.8 * REAGENTS_METABOLISM
	hydration_factor = 8

/datum/reagent/consumable/juice/lime
	name = "juice of lime"
	description = "The sweetly tart juice of a crushed lime."
	color = "#00FF00"
	quality = DRINK_NICE
	taste_description = "citrused tartness"
	metabolization_rate = 0.8 * REAGENTS_METABOLISM
	hydration_factor = 8

/datum/reagent/consumable/juice/tomato
	name = "juice of tomato"
	description = "The tangy juice of a crushed tomato, better suited for mixing drinks over saucing meals."
	color = "#CD5320"
	quality = DRINK_NICE
	taste_description = "tangy tomatoness"
	metabolization_rate = 0.8 * REAGENTS_METABOLISM
	hydration_factor = 8

/datum/reagent/consumable/juice/strawberry
	name = "juice of strawberry"
	description = "The overwhelmingly sweet juice of a crushed strawberry."
	color = "#9A1B00"
	quality = DRINK_NICE
	taste_description = "extreme sweetness"

/datum/reagent/consumable/juice/pear
	name = "juice of pear"
	description = "The slightly tart and bittersweet juice of a crushed pear."
	color = "#D2B48C"
	taste_description = "tarty sweetness"

/datum/reagent/consumable/juice/apple
	name = "juice of apple"
	description = "The crisp and sweet juice of a crushed apple."
	color = "#E0BE6D"
	taste_description = "pleasantly crisp appleness"

/datum/reagent/consumable/juice/plum
	name = "juice of plum"
	description = "The very tart and bittersweet juice of a crushed plum."
	color = "#8B008B"
	taste_description = "very tart with a little sweet"

/datum/reagent/consumable/juice/blackberry
	name = "juice of blackberry"
	description = "The slightly sweet and tart juice of a crushed blackberry."
	color = "#272C3F"
	taste_description = "slightly tart and very sweet"

/datum/reagent/consumable/juice/raspberry
	name = "juice of raspberry"
	description = "The slightly tart and sweet juice of a crushed raspberry."
	color = "#A01600"
	taste_description = "slightly tart and a bit sweet"

/datum/reagent/consumable/juice/jackberry
	name = "juice of jacksberry"
	description = "Juiced jacksberries, churned from the Vale's favorite fruit."
	color = "#4A3D63"
	taste_description = "quintessential fruitiness"

/datum/reagent/consumable/juice/orange
	name = "juice of orange"
	description = "The tangy and energizing juice of a crushed tangerine."
	color = "#FFA500"
	taste_description = "citrused sweetness"
	hydration_factor = 12

/datum/reagent/consumable/virgin_drink
	name = "virgin drink"
	quality = DRINK_VERYGOOD
	metabolization_rate = 0.5 * REAGENTS_METABOLISM
	overdose_threshold = null
	reagent_state = LIQUID
	hydration_factor = 15

/datum/reagent/consumable/virgin_drink/lemonade
	name = "Lemonade"
	description = "A sweet and slightly tangy joy to the senses. Tastes like summer."
	color = "#FFFEEE"
	taste_description = "sweet tangy-ness"
	hydration_factor = 14

/datum/chemical_reaction/alch/lemonade
	name = "Lemonade"
	mix_sound = 'sound/items/fillbottle.ogg'
	id = /datum/reagent/consumable/virgin_drink/lemonade
	results = list(/datum/reagent/consumable/virgin_drink/lemonade = 4)
	required_reagents = list(/datum/reagent/water = 2, /datum/reagent/consumable/juice/lemon = 2, /datum/reagent/consumable/sugar = 1)

/datum/reagent/consumable/virgin_drink/strawberry_lemonade
	name = "Strawberry Lemonade"
	description = "A sweet, fruity, and slightly tangy joy to the senses. Tastes like a romantic summer."
	color = "#FFD1C9"
	quality = DRINK_FANTASTIC
	taste_description = "a sweet strawberry and lemon mix."

/datum/chemical_reaction/alch/strawlemonade
	name = "strawberry lemonade"
	mix_sound = 'sound/items/fillbottle.ogg'
	id = /datum/reagent/consumable/virgin_drink/strawberry_lemonade
	results = list(/datum/reagent/consumable/virgin_drink/strawberry_lemonade = 2)
	required_reagents = list(/datum/reagent/consumable/juice/strawberry = 1, /datum/reagent/consumable/virgin_drink/lemonade = 1)

/datum/reagent/consumable/virgin_drink/abyssors_rest
	name = "Abyssor's rest"
	description = "A soft mix of chamomilesque herbs, honey, and a little mint. You should probably not take this in the field."
	color = "#9FC4D6"
	quality = DRINK_GOOD
	taste_description = "a soft and minty herbaceous mix."
	metabolization_rate = 1 * REAGENTS_METABOLISM

/datum/reagent/consumable/virgin_drink/abyssors_rest/on_mob_metabolize(mob/living/carbon/drinker)
	drinker.apply_status_effect(/datum/status_effect/debuff/knockout)
	..()

/datum/chemical_reaction/alch/abyssorsrest
	name = "Abyssor's rest"
	mix_sound = 'sound/items/fillbottle.ogg'
	id = /datum/reagent/consumable/virgin_drink/abyssors_rest
	results = list(/datum/reagent/consumable/virgin_drink/abyssors_rest = 3)
	required_reagents = list(/datum/reagent/sleep_powder = 1, /datum/reagent/consumable/caffeine/tea = 1, /datum/reagent/consumable/honey = 1)

/datum/reagent/consumable/virgin_drink/fruit_punch
	name = "Fruit punch"
	description = "A testament to true peace, the most refreshing mix of all the fruits."
	color = "#8A0B0B"
	quality = DRINK_FANTASTIC
	taste_description = "an overwhelming fruitiness."
	hydration_factor = 20

/datum/chemical_reaction/alch/fruitpunch
	name = "Fruit punch"
	mix_sound = 'sound/items/fillbottle.ogg'
	id = /datum/reagent/consumable/virgin_drink/fruit_punch
	results = list(/datum/reagent/consumable/virgin_drink/fruit_punch = 10)
	required_reagents = list(/datum/reagent/consumable/juice/strawberry = 1, /datum/reagent/consumable/juice/lemon = 1, /datum/reagent/consumable/juice/lime = 1, /datum/reagent/consumable/juice/pear = 1, /datum/reagent/consumable/juice/plum = 1, /datum/reagent/consumable/juice/blackberry = 1, /datum/reagent/consumable/juice/raspberry = 1, /datum/reagent/consumable/juice/jackberry = 1, /datum/reagent/consumable/juice/orange = 1)

/datum/reagent/consumable/oil/seed
	name = "seed oil"
	description = "Tasteless, runny seed oil pressed from crushed seeds. Useful in dressings."
	color = "#FFC380"

/datum/reagent/consumable/vinaigrette
	name = "vinaigrette"
	description = "A runny salad dressing with a strong vinegary taste."
	color = "#EBE488"
	taste_description = "vinegary tang"
	nutriment_factor = 10
	hydration_factor = 5

/datum/chemical_reaction/alch/lemon_vinaigrette
	name = "vinaigrette"
	mix_sound = 'sound/items/fillbottle.ogg'
	id = /datum/reagent/consumable/vinaigrette
	results = list(/datum/reagent/consumable/vinaigrette = 5)
	required_reagents = list(/datum/reagent/consumable/oil/seed = 3, /datum/reagent/consumable/juice/lemon = 1)

/datum/chemical_reaction/alch/lime_vinaigrette
	name = "vinaigrette"
	mix_sound = 'sound/items/fillbottle.ogg'
	id = /datum/reagent/consumable/vinaigrette
	results = list(/datum/reagent/consumable/vinaigrette = 5)
	required_reagents = list(/datum/reagent/consumable/oil/seed = 3, /datum/reagent/consumable/juice/lime = 1)

/datum/reagent/consumable/ethanol/bloodymary
	name = "Bloody Mary"
	description = "Possibly the only way blood can be palatable for the normal non-Graggarite. How moral is it to drink? Still questionable."
	color = "#570000"
	quality = DRINK_FANTASTIC
	boozepwr = 30
	taste_description = "a bit of tang, a little citrus, and a little... iron."
	metabolization_rate = 1 * REAGENTS_METABOLISM
	overdose_threshold = null
	hydration_factor = 15

/datum/chemical_reaction/alch/bloodymary
	name = "Bloody Mary"
	mix_sound = 'sound/items/fillbottle.ogg'
	id = /datum/reagent/consumable/ethanol/bloodymary
	results = list(/datum/reagent/consumable/ethanol/bloodymary = 4)
	required_reagents = list(/datum/reagent/consumable/ethanol/voddena = 1, /datum/reagent/consumable/juice/tomato = 1, /datum/reagent/consumable/juice/lime = 1, /datum/reagent/blood = 1)

/datum/reagent/consumable/ethanol/dendors_favour
	name = "Dendor's Favour"
	description = "A very natural and very alcoholic mixture for a blessing from Dendor instead of a curse."
	color = "#628C58"
	quality = DRINK_FANTASTIC
	boozepwr = 40
	taste_description = "sweet taste of nature."
	metabolization_rate = 0.5 * REAGENTS_METABOLISM
	overdose_threshold = null
	hydration_factor = 15

/datum/chemical_reaction/alch/dfavour
	name = "Dendor's Favour"
	mix_sound = 'sound/items/fillbottle.ogg'
	id = /datum/reagent/consumable/ethanol/dendors_favour
	results = list(/datum/reagent/consumable/ethanol/dendors_favour = 2)
	required_reagents = list(/datum/reagent/consumable/ethanol/cider/pear = 1, /datum/reagent/consumable/ethanol/aurorian = 1)

/datum/reagent/consumable/ethanol/blackberry_sangria
	name = "Sangria D'Otavais"
	description = "A refreshingly sweet and tart blackberry mixture, screams Otavan. This alcohol is practically a dessert."
	color = "#2E2047"
	quality = DRINK_FANTASTIC
	boozepwr = 40
	taste_description = "slightly tart sweetness."
	metabolization_rate = 0.5 * REAGENTS_METABOLISM
	overdose_threshold = null

/datum/chemical_reaction/alch/bsangria
	name = "Sangria D'Otavais"
	mix_sound = 'sound/items/fillbottle.ogg'
	id = /datum/reagent/consumable/ethanol/blackberry_sangria
	results = list(/datum/reagent/consumable/ethanol/blackberry_sangria = 2)
	required_reagents = list(/datum/reagent/consumable/juice/blackberry = 1, /datum/reagent/consumable/ethanol/blackberry = 1)

/datum/reagent/consumable/ethanol/xylix_spice
	name = "Spice of Xylix"
	description = "A gamble to your senses, this drink is harsh and definitely an acquired taste."
	color = "#EBBD1C"
	quality = DRINK_FANTASTIC
	boozepwr = 40
	taste_description = "Spicy and acidic shock."
	metabolization_rate = 0.5 * REAGENTS_METABOLISM
	overdose_threshold = null

/datum/chemical_reaction/alch/xylix_spice
	name = "Spice of Xylix"
	mix_sound = 'sound/items/fillbottle.ogg'
	id = /datum/reagent/consumable/ethanol/xylix_spice
	results = list(/datum/reagent/consumable/ethanol/xylix_spice = 2)
	required_reagents = list(/datum/reagent/consumable/juice/orange = 1, /datum/reagent/consumable/ethanol/sazdistal = 1, /datum/reagent/allspice = 1)

/datum/reagent/consumable/caffeine/coffee/milk
	name = "etruccino"
	description = "Milk added to a wonderfully brewed coffee, savory and smooth."
	reagent_state = LIQUID
	color = "#7a5f49"
	taste_description = "savory caramelization"
	metabolization_rate = REAGENTS_METABOLISM
	alpha = 200
	quality = DRINK_FANTASTIC

/datum/chemical_reaction/alch/etruccino
	name = "Etruccino"
	mix_sound = 'sound/items/fillbottle.ogg'
	id = /datum/reagent/consumable/caffeine/coffee/milk
	results = list(/datum/reagent/consumable/caffeine/coffee/milk = 2)
	required_reagents = list(/datum/reagent/consumable/caffeine/coffee = 1, /datum/reagent/consumable/milk = 1)

/datum/reagent/consumable/caffeine/coffee/milk/on_mob_life(mob/living/carbon/drinker)
	. = ..()
	if(drinker.mob_biotypes & MOB_BEAST)
		drinker.adjustFireLoss(-0.1	* REAGENTS_EFFECT_MULTIPLIER)
	else
		drinker.adjustBruteLoss(-0.3	* REAGENTS_EFFECT_MULTIPLIER)
		drinker.adjustFireLoss(-0.3	* REAGENTS_EFFECT_MULTIPLIER)
		drinker.adjustOxyLoss(-0.15, 0)
		var/list/our_wounds = drinker.get_wounds()
		if(LAZYLEN(our_wounds))
			var/upd = drinker.heal_wounds(1)
			if(upd)
				drinker.update_damage_overlays()

/datum/reagent/consumable/caffeine/coffee/cheese
	name = "lumpy etruccino"
	description = "A thing of coffee with... with cheese in it. What. Who thought cheese was milk?"
	reagent_state = LIQUID
	color = "#aa894c"
	taste_description = "savory... lumpy caramelization- is that cheese?"
	metabolization_rate = REAGENTS_METABOLISM
	alpha = 200
	quality = DRINK_GOOD

/datum/chemical_reaction/alch/lumpyetruccino
	name = "Lumpy Etruccino"
	mix_sound = 'sound/items/fillbottle.ogg'
	id = /datum/reagent/consumable/caffeine/coffee/cheese
	results = list(/datum/reagent/consumable/caffeine/coffee/cheese = 2)
	required_reagents = list(/datum/reagent/consumable/caffeine/coffee = 1, /datum/reagent/consumable/soup/stew/thickcheese = 1)

/datum/reagent/consumable/caffeine/tea/milk
	name = "milk tea"
	description = "A hot tea mixture with the savoriness of milk added to it. Very refreshing."
	reagent_state = LIQUID
	color = "#768b70"
	taste_description = "smooth, savory grassiness"
	metabolization_rate = REAGENTS_METABOLISM
	alpha = 173
	quality = DRINK_FANTASTIC

/datum/chemical_reaction/alch/milktea
	name = "Milk Tea"
	mix_sound = 'sound/items/fillbottle.ogg'
	id = /datum/reagent/consumable/caffeine/tea/milk
	results = list(/datum/reagent/consumable/caffeine/tea/milk = 2)
	required_reagents = list(/datum/reagent/consumable/caffeine/tea = 1, /datum/reagent/consumable/milk = 1)

/datum/reagent/consumable/caffeine/tea/milk/on_mob_life(mob/living/carbon/drinker)
	. = ..()
	if(drinker.mob_biotypes & MOB_BEAST)
		drinker.adjustFireLoss(-0.1	* REAGENTS_EFFECT_MULTIPLIER)
	else
		drinker.adjustBruteLoss(-0.3	* REAGENTS_EFFECT_MULTIPLIER)
		drinker.adjustFireLoss(-0.3	* REAGENTS_EFFECT_MULTIPLIER)
		drinker.adjustOxyLoss(-0.15, 0)
		var/list/our_wounds = drinker.get_wounds()
		if(LAZYLEN(our_wounds))
			var/upd = drinker.heal_wounds(1)
			if(upd)
				drinker.update_damage_overlays()

/datum/reagent/consumable/ollie_oil
	name = "ollie oil"
	description = "A green, peppery oil pressed from ollies."
	color = "#555f41"
	taste_description = "peppery oil"

/datum/chemical_reaction/alch/ollie_vinaigrette
	name = "ollie vinaigrette"
	mix_sound = 'sound/items/fillbottle.ogg'
	id = /datum/reagent/consumable/vinaigrette
	results = list(/datum/reagent/consumable/vinaigrette = 5)
	required_reagents = list(/datum/reagent/consumable/ollie_oil = 3, /datum/reagent/consumable/juice/lemon = 1)
